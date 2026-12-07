{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CREATEDD - prepare une disquette de vidage (dump) pour
                le vidage autonome de la memoire ("stand-alone dump"),
                comme la commande CREATEDD d'OS/2.
}

{ CREATEDD d'OS2-Zero
  ===================

  Syntaxe : CREATEDD [unite:] [/F:taille] [/Y]

    unite:      A: (seul lecteur de disquettes gere par le noyau
                d'OS2-Zero ; c'est aussi la valeur par defaut)
    /F:taille   formater la disquette a cette taille (360, 720, 1200,
                1440 ou 2880 Ko) ; sans /F, une disquette deja formatee
                garde son format, une disquette vierge ou illisible est
                formatee a la taille du lecteur (type du CMOS)
    /Y          ne pas demander de confirmation

  Sous OS/2, CREATEDD prepare une disquette sur laquelle le noyau ecrit,
  apres un arret brutal (TRAP), le contenu de la memoire : le "vidage
  autonome" (Ctrl+Alt+Verr Num deux fois, puis la disquette de vidage
  dans le lecteur A:).

  Ce que fait CREATEDD d'OS2-Zero
  -------------------------------
  Le noyau d'OS2-Zero lit la disquette A: (FAT12) mais ne l'ecrit pas par
  le systeme de fichiers : CREATEDD ecrit donc lui-meme, en secteurs
  bruts, par l'acces direct au lecteur (KrnDiskCtl 20, comme FORMAT,
  Copie de disque et BACKUP) :
    1. apres confirmation (tout le contenu de la disquette est perdu), le
       secteur 0 est lu (debits 500, 1000, 250 puis 300 kbit/s) ; une
       disquette sans BPB valide, ou /F, est formatee piste par piste
       (commande 4Dh du controleur) avec les tables de DOS ;
    2. le secteur d'amorce (BPB, et un petit programme qui affiche
       "Disquette de vidage OS2-Zero : non amorcable" si on demarre
       dessus), les deux FAT et la racine sont ecrits ; le nom de
       volume est "DUMP DISK 1" ;
    3. le fichier DUMPDATA.001 recoit TOUT l'espace libre de la
       disquette, en amas consecutifs : un vidage pourra donc etre
       ecrit en secteurs bruts consecutifs, sans toucher a la FAT ni a
       la racine. Seul son premier secteur (l'en-tete) est ecrit :
         0    8 car. 'OS2ZDUMP'        signature
         8    mot    1                 version du format
         10   mot    1                 numero de la disquette de vidage
         12   dmot   0                 etat : 0 vide, 1 vidage commence,
                                       2 vidage termine
         16   dmot   date et heure DOS de la preparation (date shl 16)
         20   dmot   LBA du premier secteur de donnees (juste apres
                     l'en-tete)
         24   dmot   nombre de secteurs de donnees disponibles
         28   dmot   capacite en octets (secteurs * 512)
         32   dmot   octets deja ecrits par un vidage (0)
         36   mot    secteurs par piste ; 38 mot faces ; 40 mot
                     cylindres ; 42 octet debit (0 500 kbit/s, 1 300,
                     2 250, 3 1 Mbit/s)
         44   dmot   somme de controle : somme des dmots 0..10
         64   texte  description lisible (ASCII), terminee par 1Ah
       Le reste du fichier n'est pas ecrit (il garde les octets F6h du
       formatage, ou l'ancien contenu) : c'est la place du vidage.
    4. la disquette est "demontee" (KrnDiskCtl 20, sous-operation 4) :
       DIR A: montre ensuite DUMP DISK 1 et DUMPDATA.001.

  Ce qu'il faudrait au noyau pour ecrire un vidage
  ------------------------------------------------
  Le noyau d'OS2-Zero ne sait pas (encore) ecrire un vidage. Il lui
  faudrait :
    - une touche ou un appel qui declenche le vidage (apres un TRAP,
      dans le gestionnaire d'exceptions, ou Ctrl+Alt+Verr Num deux
      fois), avec les interruptions coupees et l'ordonnanceur arrete ;
    - un pilote de disquette en scrutation, sans IRQ ni
      ordonnanceur (FdIo d'aujourd'hui attend l'IRQ 6 par FdWaitIrq) :
      ecriture d'un secteur par DMA puis attente du bit RQM du
      registre d'etat principal (3F4h) ;
    - lire le secteur 0 pour la geometrie, trouver DUMPDATA.001 dans
      la racine (ou lire directement l'en-tete), verifier 'OS2ZDUMP'
      et la somme de controle, puis ecrire la memoire physique
      (en-tete de vidage : registres, CR0/CR2/CR3, pile, numero
      d'exception ; puis les pages) en secteurs consecutifs a partir
      du LBA indique, en mettant l'etat a 1 puis a 2 et le nombre
      d'octets ecrits dans l'en-tete ;
    - demander la disquette suivante (DUMPDATA.002 sur une autre
      disquette preparee par CREATEDD) quand celle-ci est pleine ;
    - un outil de lecture du vidage (DUMPFMT) pour l'analyser.

  Codes de sortie : 0 disquette prete, 1 erreur d'ecriture, 2 format
  refuse, 3 unite introuvable, 4 abandon.
}

Program CreateDD;

{$R-,S-,I-}

Uses DOS;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Type
  PByte = ^Byte;

Const
  FlCyl   : Array[0..4] Of LongInt = (40, 80, 80, 80, 80);
  FlSpt   : Array[0..4] Of LongInt = (9, 9, 15, 18, 36);
  FlMedia : Array[0..4] Of LongInt = ($FD, $F9, $F9, $F0, $F0);
  FlSpc   : Array[0..4] Of LongInt = (2, 2, 1, 1, 2);
  FlRoot  : Array[0..4] Of LongInt = (112, 112, 224, 224, 240);
  FlFat   : Array[0..4] Of LongInt = (2, 3, 7, 9, 9);
  FlRate  : Array[0..4] Of LongInt = (2, 2, 0, 0, 3);
  FlKb    : Array[0..4] Of LongInt = (360, 720, 1200, 1440, 2880);
  RateTry : Array[0..3] Of LongInt = (0, 3, 2, 1);
  FatMax  = 8192;
  RootMax = 16384;
  DumpLabel = 'DUMP DISK 1';

Var
  Par : Array[0..7] Of LongInt;
  FSpt, FHeads, FRate, FTot, FKind : LongInt;
  FSpc, FRsvd, FNFats, FRootEnt, FFatSz, FRootLba, FDataLba, FNClus, FClus, FMedia : LongInt;
  BootBuf : Array[0..511] Of Byte;
  FatBuf  : Array[0..FatMax - 1] Of Byte;
  RootBuf : Array[0..RootMax - 1] Of Byte;
  HdrBuf  : Array[0..511] Of Byte;
  OptF : LongInt;
  OptY : Boolean;
  Answer : String;

Function RdB(A : LongInt) : LongInt;
Var P : PByte;
Begin
  P := Pointer(A);
  RdB := P^;
End;

Procedure WrB(A, V : LongInt);
Var P : PByte;
Begin
  P := Pointer(A);
  P^ := V And $FF;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V); WrB(A + 1, V Shr 8);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdW(A) Or (RdW(A + 2) Shl 16);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF); WrW(A + 2, (V Shr 16) And $FFFF);
End;

Procedure PutStr(A : LongInt; Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do WrB(A + I - 1, Ord(S[I]));
End;

Function UpS(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpS := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Z2(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  If Length(S) < 2 Then S := '0' + S;
  Z2 := S;
End;

Function NowDos : LongInt;
Var Y, Mo, D, W, H, Mi, Se, Hu : Word; DT : DateTime; T : LongInt;
Begin
  GetDate(Y, Mo, D, W);
  GetTime(H, Mi, Se, Hu);
  DT.Year := Y; DT.Month := Mo; DT.Day := D;
  DT.Hour := H; DT.Min := Mi; DT.Sec := Se;
  PackTime(DT, T);
  NowDos := T;
End;

Function DateTimeStr(T : LongInt) : String;
Var D : LongInt;
Begin
  D := (T Shr 16) And $FFFF;
  DateTimeStr := Z2(D And 31) + '-' + Z2((D Shr 5) And 15) + '-' + IStr((D Shr 9) + 1980) + ' ' +
                 Z2((T Shr 11) And 31) + ':' + Z2((T Shr 5) And 63) + ':' + Z2((T And 31) * 2);
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    19 : ErrText := 'SYS0019: Le support est prot'#130'g'#130' en '#130'criture.';
    21 : ErrText := 'SYS0021: L''unit'#130' n''est pas pr'#136'te.';
    29 : ErrText := 'SYS0029: Erreur d'''#130'criture sur la disquette.';
    30 : ErrText := 'SYS0030: Erreur de lecture sur la disquette.';
  Else
    ErrText := 'Erreur ' + IStr(R) + ' sur la disquette.';
  End;
End;

Procedure Fail(R : LongInt);
Begin
  WriteLn(ErrText(R));
  WriteLn('La disquette de vidage n''a pas pu '#136'tre pr'#130'par'#130'e.');
  KDisk(20, 4, 0);
  Halt(1);
End;

Function FdIO(Wr : Boolean; Lba, N, Addr : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0;
  While (R = 0) And (N > 0) Do
  Begin
    K := FSpt - Lba Mod FSpt;
    If K > N Then K := N;
    Par[0] := Lba; Par[1] := K; Par[2] := Addr;
    Par[3] := FSpt; Par[4] := FHeads; Par[5] := FRate;
    If Wr Then R := KDisk(20, 2, LongInt(@Par)) Else R := KDisk(20, 1, LongInt(@Par));
    Lba := Lba + K; N := N - K; Addr := Addr + K * 512;
  End;
  FdIO := R;
End;

Procedure FdMust(R : LongInt);
Begin
  If R <> 0 Then Fail(R);
End;

Function KindOfKb(Kb : LongInt) : LongInt;
Var I : LongInt;
Begin
  KindOfKb := -1;
  For I := 0 To 4 Do
    If FlKb[I] = Kb Then KindOfKb := I;
End;

Function KindAllowed(CmosType, Kind : LongInt) : Boolean;
Begin
  Case CmosType Of
    1 : KindAllowed := Kind = 0;
    2 : KindAllowed := (Kind = 0) Or (Kind = 2);
    3 : KindAllowed := Kind = 1;
    4 : KindAllowed := (Kind = 1) Or (Kind = 3);
    5, 6 : KindAllowed := (Kind = 1) Or (Kind = 3) Or (Kind = 4);
  Else
    KindAllowed := False;
  End;
End;

Function DefaultKb : LongInt;
Begin
  Case KDisk(20, 0, 0) Of
    1 : DefaultKb := 360;
    2 : DefaultKb := 1200;
    3 : DefaultKb := 720;
    5, 6 : DefaultKb := 2880;
  Else
    DefaultKb := 1440;
  End;
End;

Function UseBpb : Boolean;
Var A, Bps, Tot, Sys : LongInt;
Begin
  UseBpb := False;
  A := LongInt(@BootBuf);
  Bps := RdW(A + 11);
  FSpc := RdB(A + 13);
  FRsvd := RdW(A + 14);
  FNFats := RdB(A + 16);
  FRootEnt := RdW(A + 17);
  Tot := RdW(A + 19);
  FMedia := RdB(A + 21);
  FFatSz := RdW(A + 22);
  If (Bps <> 512) Or (FSpc < 1) Or (FSpc > 8) Or (FRsvd < 1) Or (FNFats < 1) Or (FNFats > 2) Then Exit;
  If (FRootEnt < 16) Or (FRootEnt * 32 > RootMax) Or (FFatSz < 1) Or (FFatSz * 512 > FatMax) Then Exit;
  If (RdW(A + 24) < 8) Or (RdW(A + 24) > 36) Or (RdW(A + 26) < 1) Or (RdW(A + 26) > 2) Then Exit;
  If (Tot < 320) Or (Tot > 5760) Then Exit;
  FSpt := RdW(A + 24); FHeads := RdW(A + 26);
  FTot := Tot;
  FRootLba := FRsvd + FNFats * FFatSz;
  Sys := FRootLba + (FRootEnt * 32 + 511) Div 512;
  FDataLba := Sys;
  FNClus := (Tot - Sys) Div FSpc;
  If (FNClus < 16) Or (FNClus >= 4085) Then Exit;
  If (FNClus + 2) * 3 Div 2 + 2 > FFatSz * 512 Then Exit;
  FClus := FSpc * 512;
  UseBpb := True;
End;

Function FdProbe : Boolean;
Var I, R : LongInt;
Begin
  FdProbe := False;
  For I := 0 To 3 Do
  Begin
    FSpt := 18; FHeads := 2; FRate := RateTry[I];
    R := FdIO(False, 0, 1, LongInt(@BootBuf));
    If R = 0 Then
    Begin
      FdProbe := UseBpb;
      FKind := KindOfKb(FTot Div 2);
      If FKind >= 0 Then FRate := FlRate[FKind];
      Exit;
    End;
  End;
End;

{ secteur d'amorce d'une disquette de vidage (BPB du format Kind) }
Procedure MakeBoot(Kind : LongInt);
Var A, I : LongInt; S : String;
Begin
  A := LongInt(@BootBuf);
  FillChar(BootBuf, 512, 0);
  WrB(A, $EB); WrB(A + 1, $3C); WrB(A + 2, $90);
  PutStr(A + 3, 'OS2-ZERO');
  WrW(A + 11, 512);
  WrB(A + 13, FlSpc[Kind]);
  WrW(A + 14, 1);
  WrB(A + 16, 2);
  WrW(A + 17, FlRoot[Kind]);
  WrW(A + 19, FlCyl[Kind] * 2 * FlSpt[Kind]);
  WrB(A + 21, FlMedia[Kind]);
  WrW(A + 22, FlFat[Kind]);
  WrW(A + 24, FlSpt[Kind]);
  WrW(A + 26, 2);
  WrB(A + 38, $29);
  WrL(A + 39, NowDos Xor $44554D50);
  PutStr(A + 43, DumpLabel);
  PutStr(A + 54, 'FAT12   ');
  { afficher un message, attendre une touche, redemarrer }
  S := #$FA#$31#$C0#$8E#$D8#$8E#$D0#$BC#$00#$7C#$FB#$BE#$62#$7C#$AC#$0A#$C0#$74#$09#$B4#$0E#$BB#$07#$00#$CD#$10#$EB#$F2#$31#$C0#$CD#$16#$CD#$19;
  PutStr(A + $3E, S);
  S := 'Disquette de vidage OS2-Zero : non amorcable.'#13#10'Changez de disquette et appuyez sur une touche.'#13#10;
  PutStr(A + $62, S);
  WrW(A + 510, $AA55);
  I := 0;
End;

Procedure FdFormat(Kind : LongInt);
Var C, H, R : LongInt;
Begin
  FKind := Kind;
  FSpt := FlSpt[Kind]; FHeads := 2; FRate := FlRate[Kind];
  WriteLn('Formatage de la disquette (', FlKb[Kind], ' Ko)...');
  For C := 0 To FlCyl[Kind] - 1 Do
  Begin
    For H := 0 To 1 Do
    Begin
      Par[0] := C; Par[1] := H; Par[2] := $F6;
      Par[3] := FSpt; Par[4] := FHeads; Par[5] := FRate;
      R := KDisk(20, 3, LongInt(@Par));
      If R <> 0 Then Fail(R);
    End;
    If (C Mod 10 = 9) Or (C = FlCyl[Kind] - 1) Then Write(#13, (C + 1) * 100 Div FlCyl[Kind], ' % format'#130's');
  End;
  WriteLn;
End;

Procedure FatSet(N, V : LongInt);
Var O : LongInt;
Begin
  O := N * 3 Div 2;
  If Odd(N) Then
  Begin
    FatBuf[O] := (FatBuf[O] And $0F) Or ((V Shl 4) And $F0);
    FatBuf[O + 1] := (V Shr 4) And $FF;
  End
  Else
  Begin
    FatBuf[O] := V And $FF;
    FatBuf[O + 1] := (FatBuf[O + 1] And $F0) Or ((V Shr 8) And $0F);
  End;
End;

Procedure Help;
Begin
  WriteLn('CREATEDD - pr'#130'pare une disquette de vidage (vidage autonome de la m'#130'moire)');
  WriteLn;
  WriteLn('Syntaxe : CREATEDD [unit'#130':] [/F:taille] [/Y]');
  WriteLn;
  WriteLn('  unit'#130':      A: (seul lecteur de disquettes g'#130'r'#130' par OS2-Zero)');
  WriteLn('  /F:taille   formater '#133' cette taille : 360, 720, 1200, 1440 ou 2880 Ko');
  WriteLn('              (une disquette non format'#130'e est toujours format'#130'e)');
  WriteLn('  /Y          sans confirmation');
  WriteLn;
  WriteLn('La disquette re'#135'oit le nom de volume DUMP DISK 1 et le fichier DUMPDATA.001,');
  WriteLn('qui occupe toute la place libre : un vidage du noyau y sera '#130'crit en secteurs');
  WriteLn('cons'#130'cutifs. Tout le contenu de la disquette est effac'#130'.');
End;

Var
  I, Code, Kind, A, T, Need, First, NSec, Sum : LongInt;
  U, Drv, S : String;
  Fmt : Boolean;

Begin
  OptF := 0; OptY := False; Drv := 'A:';
  For I := 1 To ParamCount Do
  Begin
    U := UpS(ParamStr(I));
    If (U = '/?') Or (U = '-?') Or (U = '/H') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/Y' Then OptY := True
    Else If Copy(U, 1, 3) = '/F:' Then
    Begin
      Val(Copy(U, 4, 255), OptF, Code);
      If KindOfKb(OptF) < 0 Then
      Begin
        WriteLn('SYS0087: Taille de disquette incorrecte : ', Copy(U, 4, 255), ' (360, 720, 1200, 1440 ou 2880).');
        Halt(2);
      End;
    End
    Else If (Length(U) = 2) And (U[2] = ':') Then Drv := U
    Else
    Begin
      WriteLn('SYS1003: La syntaxe de la commande est incorrecte.');
      WriteLn('Tapez CREATEDD /? pour l''aide.');
      Halt(3);
    End;
  End;
  If Drv <> 'A:' Then
  Begin
    WriteLn('SYS0015: CREATEDD ne pr'#130'pare qu''une disquette de l''unit'#130' A: (', Drv, ' refus'#130').');
    Halt(3);
  End;
  If KDisk(20, 0, 0) <= 0 Then
  Begin
    WriteLn('SYS0015: Le lecteur de disquettes A: n''existe pas.');
    Halt(3);
  End;
  If (OptF > 0) And Not KindAllowed(KDisk(20, 0, 0), KindOfKb(OptF)) Then
  Begin
    WriteLn('Le format demand'#130' ne peut pas '#136'tre utilis'#130' sur cette unit'#130' de disque !');
    Halt(2);
  End;
  WriteLn('Ins'#130'rez une disquette dans l''unit'#130' A:.');
  WriteLn('Attention ! Toutes les donn'#130'es de cette disquette seront effac'#130'es.');
  If Not OptY Then
  Begin
    Write('Voulez-vous continuer (O/N) ? ');
    ReadLn(Answer);
    Answer := UpS(Answer);
    If (Answer = '') Or Not ((Answer[1] = 'O') Or (Answer[1] = 'Y')) Then
    Begin
      WriteLn('Abandon : la disquette n''a pas '#130't'#130' modifi'#130'e.');
      Halt(4);
    End;
  End;
  { 1. formatage si necessaire }
  Fmt := OptF > 0;
  If Not Fmt Then
    If Not FdProbe Then
    Begin
      WriteLn('La disquette n''est pas format'#130'e.');
      Fmt := True;
    End
    Else If FKind < 0 Then
    Begin
      WriteLn('Format de disquette inhabituel : la disquette est reformat'#130'e.');
      Fmt := True;
    End;
  If Fmt Then
  Begin
    If OptF > 0 Then Kind := KindOfKb(OptF) Else Kind := KindOfKb(DefaultKb);
    FdFormat(Kind);
  End
  Else Kind := FKind;
  { 2. secteur d'amorce, FAT, racine }
  MakeBoot(Kind);
  FSpt := FlSpt[Kind]; FHeads := 2; FRate := FlRate[Kind]; FKind := Kind;
  If Not UseBpb Then
  Begin
    WriteLn('Format de disquette refus'#130'.');
    Halt(2);
  End;
  WriteLn('Ecriture du secteur d''amorce, des FAT et du r'#130'pertoire racine...');
  FdMust(FdIO(True, 0, 1, LongInt(@BootBuf)));
  T := NowDos;
  { 3. DUMPDATA.001 : tous les amas, de 2 a FNClus + 1 }
  FillChar(FatBuf, FatMax, 0);
  FatSet(0, $F00 Or FMedia);
  FatSet(1, $FFF);
  First := 2;
  For I := 2 To FNClus + 1 Do
    If I = FNClus + 1 Then FatSet(I, $FFF) Else FatSet(I, I + 1);
  NSec := FNClus * FSpc - 1;
  FillChar(RootBuf, RootMax, 0);
  A := LongInt(@RootBuf);
  PutStr(A, DumpLabel);
  WrB(A + 11, 8);
  WrW(A + 22, T And $FFFF);
  WrW(A + 24, (T Shr 16) And $FFFF);
  A := A + 32;
  PutStr(A, 'DUMPDATA001');
  WrB(A + 11, $20);
  WrW(A + 22, T And $FFFF);
  WrW(A + 24, (T Shr 16) And $FFFF);
  WrW(A + 26, First);
  WrL(A + 28, FNClus * FClus);
  { en-tete du vidage }
  FillChar(HdrBuf, 512, 0);
  A := LongInt(@HdrBuf);
  PutStr(A, 'OS2ZDUMP');
  WrW(A + 8, 1);
  WrW(A + 10, 1);
  WrL(A + 12, 0);
  WrL(A + 16, T);
  WrL(A + 20, FDataLba + 1);
  WrL(A + 24, NSec);
  WrL(A + 28, NSec * 512);
  WrL(A + 32, 0);
  WrW(A + 36, FSpt);
  WrW(A + 38, FHeads);
  WrW(A + 40, FTot Div (FSpt * FHeads));
  WrB(A + 42, FRate);
  Sum := 0;
  For I := 0 To 10 Do Sum := Sum + RdL(A + I * 4);
  WrL(A + 44, Sum);
  S := 'OS2-Zero - disquette de vidage n. 1 (CREATEDD), preparee le ' + DateTimeStr(T) + '.'#13#10 +
       'Capacite : ' + IStr(NSec * 512) + ' octets, a partir du secteur ' + IStr(FDataLba + 1) + '.'#13#10 +
       'Etat : vide (aucun vidage).'#13#10#26;
  PutStr(A + 64, S);
  FdMust(FdIO(True, FDataLba, 1, A));
  For I := 0 To FNFats - 1 Do
    FdMust(FdIO(True, FRsvd + I * FFatSz, FFatSz, LongInt(@FatBuf)));
  FdMust(FdIO(True, FRootLba, (FRootEnt * 32 + 511) Div 512, LongInt(@RootBuf)));
  { 4. le noyau relira la disquette }
  KDisk(20, 4, 0);
  WriteLn;
  WriteLn('La disquette de vidage est pr'#130'te (nom de volume ', DumpLabel, ').');
  WriteLn('DUMPDATA.001 : ', NSec * 512, ' octets disponibles pour un vidage,');
  WriteLn('               '#133' partir du secteur ', FDataLba + 1, ' (', FlKb[Kind], ' Ko, ', FSpt, ' secteurs par piste).');
  WriteLn('Remarque : le noyau d''OS2-Zero n'''#130'crit pas encore de vidage sur cette disquette.');
  Halt(0);
End.
