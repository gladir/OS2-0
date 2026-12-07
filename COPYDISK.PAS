{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: COPYDISK - application Copie de disque d'OS2-Zero : copie
                une disquette sur une autre avec un seul lecteur, une
                partition sur une autre, un disque dans un fichier image ou
                un fichier image sur un disque, avec la progression du
                travail (dossier Systeme OS2-Zero du bureau, menu
                "Copier le disque..." des lecteurs).
}

{ Copie de disque pour OS2-Zero
  =============================

  Syntaxe : COPYDISK [source: [cible:]] [/?]

    source:  unite source choisie au demarrage (A:, D:...) ; c'est ainsi
             que le menu contextuel d'un lecteur ("Copier le disque...")
             de l'Explorateur OS2-Zero et du dossier Lecteurs lance le
             programme
    cible:   unite cible (par defaut : A: pour une disquette, sinon un
             fichier image)

  Fenetre (allure de la boite Copy Disk d'OS/2 Warp : Lecteur source,
  Lecteur cible, message, boutons Copier, Annuler et Aide ; menus Fichier,
  Options et Aide)
  -------------------------------------------------------------------
  - Lecteur source et Lecteur cible : listes deroulantes de ce qui peut
    etre copie :
      A:              la disquette (lecteur d'apres le CMOS) ;
      D:, E:...       les partitions principales des disques durs (IDE,
                      SATA) et des disques vus par le BIOS (cle USB) ;
      --              une partition qu'aucun pilote ne monte ;
      Fichier image   un fichier .IMG (image brute, secteur par secteur),
                      dont le nom se donne dans la zone Fichier image.
    Sous chaque liste : le disque, la position (secteurs), le systeme de
    fichiers, la taille et le nom de volume.
  - Verifier la copie : relire la cible et la comparer a la source.
  - Le cadre Copie montre les etapes (cochees au fur et a mesure), la
    carte de la surface (cases lues, ecrites, verifiees, illisibles), la
    barre de progression, la quantite copiee et le debit ; la ligne de
    message dit quoi faire (inserer la disquette source, puis la cible).

  Copies possibles
  ----------------
  - Disquette -> disquette, avec le seul lecteur A: : la disquette source
    est lue en memoire (format reconnu tout seul : 360 Ko, 720 Ko, 1,2 Mo,
    1,44 Mo, 2,88 Mo), le programme demande la disquette cible (bouton
    Continuer), puis l'ecrit ; une piste illisible a l'ecriture (disquette
    neuve) est formatee (KrnDiskCtl 20, commande 4Dh) puis ecrite.
  - Partition -> partition : la cible doit etre au moins aussi grande ; elle
    est demontee (KrnDiskCtl 8 puis 6), recoit les secteurs de la source,
    prend le type de partition qui convient au systeme copie (07h, 0Ch,
    06h, 04h, 01h) dans le MBR, puis est remontee sur sa lettre
    (KrnDiskCtl 21).
  - Disquette ou partition -> fichier image, et fichier image ->
    disquette (taille d'un format accepte par le lecteur) ou partition.
  - Interdit : une unite sur elle-meme, une image sur une image (utiliser
    COPY), l'unite C: du systeme en service comme cible.

  Fonctionnement : pas de souris figee
  ------------------------------------
  Comme Formatage, la copie se fait dans un fil d'execution a part
  (DosCreateThread) ; chaque appel au noyau ne porte que sur une piste
  (disquette) ou 64 secteurs (disque dur) et le fil cede le processeur
  (DosSleep(0)) toutes les 20 ms ; la fenetre lit l'etat du fil a la
  minuterie (150 ms) et ne redessine que ce qui a change. Pendant le
  changement de disquette, le fil attend sans tourner (DosSleep(100)).

  Secteurs illisibles de la source : remplaces par des zeros, comptes et
  marques en rouge ; la copie continue. Une erreur d'ecriture arrete la
  copie. Annuler (ou Echap) interrompt le travail apres la piste ou le
  bloc en cours ; la cible est alors incomplete.

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program CopyDisk;

{$R-,S-,I-}

Type
  TBA = Array[0..65535] Of Byte;
  PBytes = ^TBA;
  PLong = ^LongInt;
  TUnit = Record
    Kind, Disk, Start, Count, Letter, Slot, PType : LongInt;
    Fs   : String[8];     { systeme de fichiers ('' : inconnu) }
    Lbl  : String[32];    { nom de volume }
    Prot : Boolean;       { unite du systeme en service (pas comme cible) }
  End;

Const
  UK_FLOPPY = 1;   { disquette A: }
  UK_PART   = 2;   { partition principale, ou volume sans table (secteur 0) }
  UK_IMAGE  = 3;   { fichier image }
  MaxUnit   = 40;
  NO_ERROR                = 0;
  ERROR_NOT_ENOUGH_MEMORY = 8;
  ERROR_WRITE_PROTECT     = 19;
  ERROR_NOT_READY         = 21;
  ERROR_WRITE_FAULT       = 29;
  ERROR_READ_FAULT        = 30;
  ERROR_INVALID_PARAMETER = 87;
  ERROR_INTERRUPT         = 95;
  ERROR_OPEN_FAILED       = 110;
  ERROR_DISK_FULL         = 112;
  ERR_VERIFY   = 1001;      { la copie differe de la source }
  ERR_NOFLOPPY = 1002;      { disquette source illisible }
  ERR_FLFORMAT = 1003;      { taille qui n'est pas un format du lecteur }
  { formats de disquette : 360 Ko, 720 Ko, 1,2 Mo, 1,44 Mo, 2,88 Mo }
  FlCyl  : Array[0..4] Of LongInt = (40, 80, 80, 80, 80);
  FlSpt  : Array[0..4] Of LongInt = (9, 9, 15, 18, 36);
  FlRate : Array[0..4] Of LongInt = (2, 2, 0, 0, 3);
  FlKb   : Array[0..4] Of LongInt = (360, 720, 1200, 1440, 2880);
  { carte de la surface }
  MapW = 40; MapH = 6; MapCells = 240;
  MK_READ = 1; MK_WRITE = 2; MK_VERIFY = 3; MK_BAD = 255;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';

Var
  English : Boolean;
  Units   : Array[0..MaxUnit - 1] Of TUnit;
  NUnit   : LongInt;
  CmosT   : LongInt;
  HdBootF : Boolean;
  DkPar   : Array[0..7] Of LongInt;
  SecB    : Array[0..511] Of Byte;
  FPar    : Array[0..7] Of LongInt;
  { geometrie de la disquette en cours }
  FSpt, FHeads, FRate, FKind : LongInt;
  { travail en cours (fil d'execution) }
  WState  : LongInt;     { 0 rien, 1 en cours, 2 termine, 3 echec, 4 attente de la disquette cible }
  WStep   : LongInt;     { etape en cours }
  WRc     : LongInt;
  StepSt  : Array[0..5] Of LongInt;  { 0 a faire, 1 faite, 2 erreur, 3 sautee, 4 absente }
  WW      : Array[0..5] Of Double;   { poids des etapes }
  WDoneW  : Double;
  WStepMs : LongInt;
  WSrc, WDst : TUnit;
  WImg    : String;
  WVerify : Boolean;
  WSwap   : Boolean;     { disquette -> disquette : changement de disquette }
  WSwapGo : Boolean;     { la disquette cible est en place }
  WTot    : LongInt;     { secteurs copies }
  WLetter : LongInt;     { lettre de la cible remontee }
  WBad    : LongInt;     { secteurs illisibles de la source }
  WDiff   : LongInt;     { secteurs differents a la verification }
  WFsName : String[8];   { systeme de fichiers copie }
  CDone, CWork : LongInt;  { secteurs traites et prevus dans l'etape }
  CStop   : Boolean;
  LastY   : LongInt;
  Map     : Array[0..MapCells - 1] Of Byte;
  MapMark : LongInt;
  ImgF    : File;
  ImgOpen : Boolean;
  MemBuf  : LongInt;     { disquette entiere (copie avec un seul lecteur) }
  BlkA, BlkB : Array[0..32767] Of Byte;

Function TL(Const Fr, En : String) : String;
Begin
  If English Then TL := En Else TL := Fr;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Hex2(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  Hex2 := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

{ Taille en Ko, Mo ou Go (secteurs de 512 octets) }
Function SizeText(Secs : LongInt) : String;
Var M : LongInt;
Begin
  M := Secs Div 2048;
  If M >= 10240 Then
    SizeText := IStr(M Div 1024) + ',' + IStr((M Mod 1024) * 10 Div 1024) + TL(' Go', ' GB')
  Else If Secs >= 20480 Then SizeText := IStr(M) + TL(' Mo', ' MB')
  Else SizeText := IStr(Secs Div 2) + TL(' Ko', ' KB');
End;

{ Capacite d'un format de disquette }
Function FlCap(K : LongInt) : String;
Begin
  Case K Of
    0 : FlCap := TL('360 Ko', '360 KB');
    1 : FlCap := TL('720 Ko', '720 KB');
    2 : FlCap := TL('1,2 Mo', '1.2 MB');
    3 : FlCap := TL('1,44 Mo', '1.44 MB');
  Else
    FlCap := TL('2,88 Mo', '2.88 MB');
  End;
End;

{ Formats que le lecteur accepte, d'apres le type du CMOS (1 360 Ko,
  2 1,2 Mo, 3 720 Ko, 4 1,44 Mo, 5 et 6 2,88 Mo) }
Function FloppyAllowed(CT, Kind : LongInt) : Boolean;
Begin
  Case CT Of
    1 : FloppyAllowed := Kind = 0;
    2 : FloppyAllowed := (Kind = 0) Or (Kind = 2);
    3 : FloppyAllowed := Kind = 1;
    4 : FloppyAllowed := (Kind = 1) Or (Kind = 3);
    5, 6 : FloppyAllowed := (Kind = 1) Or (Kind = 3) Or (Kind = 4);
  Else
    FloppyAllowed := False;
  End;
End;

{ Format d'une disquette de Secs secteurs que le lecteur accepte (-1 : aucun) }
Function KindOfSize(Secs : LongInt) : LongInt;
Var I : LongInt;
Begin
  KindOfSize := -1;
  For I := 0 To 4 Do
    If (FlKb[I] * 2 = Secs) And FloppyAllowed(CmosT, I) Then KindOfSize := I;
End;

{ Plus grand format du lecteur }
Function MaxKind : LongInt;
Var I, K : LongInt;
Begin
  K := -1;
  For I := 0 To 4 Do
    If FloppyAllowed(CmosT, I) Then K := I;
  MaxKind := K;
End;

Function BusName(Base : LongInt) : String;
Begin
  If Base >= $20000 Then BusName := TL('vu par le BIOS', 'BIOS disk')
  Else If Base >= $10000 Then BusName := 'SATA'
  Else BusName := 'IDE';
End;

{ Systeme de fichiers d'apres un secteur d'amorce (dans SecB) }
Function FsOfBoot : String;
Var S : String; I : LongInt;
Begin
  FsOfBoot := '';
  If (SecB[510] <> $55) Or (SecB[511] <> $AA) Then Exit;
  S := '';
  For I := 3 To 6 Do S := S + Chr(SecB[I]);
  If S = 'NTFS' Then
  Begin
    FsOfBoot := 'NTFS';
    Exit;
  End;
  S := '';
  For I := 54 To 57 Do S := S + Chr(SecB[I]);
  If S = 'HPFS' Then
  Begin
    FsOfBoot := 'HPFS';
    Exit;
  End;
  If S = 'FAT1' Then
  Begin
    If SecB[58] = Ord('6') Then FsOfBoot := 'FAT16' Else FsOfBoot := 'FAT12';
    Exit;
  End;
  S := '';
  For I := 82 To 86 Do S := S + Chr(SecB[I]);
  If S = 'FAT32' Then FsOfBoot := 'FAT32';
End;

Function ProbeFs(D, St : LongInt) : String;
Begin
  ProbeFs := '';
  DkPar[0] := St; DkPar[1] := 1; DkPar[2] := LongInt(@SecB);
  If KDisk(2, D, LongInt(@DkPar)) <> 0 Then Exit;
  ProbeFs := FsOfBoot;
End;

{ Pilote (FSD) et taille de l'unite montee L (KrnDiskCtl 17) }
Function LetterInfo(L : LongInt; Var Kind, Count : LongInt) : String;
Var Info : Array[0..11] Of LongInt; S : String; I : LongInt; P : PBytes;
Begin
  LetterInfo := '';
  Kind := 0; Count := 0;
  If L < 2 Then Exit;
  FillChar(Info, SizeOf(Info), 0);
  If KDisk(17, L, LongInt(@Info)) <> 0 Then Exit;
  Kind := Info[0]; Count := Info[2];
  P := @Info;
  S := '';
  I := 16;
  While (I < 32) And (P^[I] <> 0) Do
  Begin
    S := S + Chr(P^[I]);
    Inc(I);
  End;
  LetterInfo := S;
End;

{ Nom du volume de l'unite L (DosQueryFSInfo, niveau 2) }
Function LabelOf(L : LongInt) : String;
Var Buf : Array[0..63] Of Byte; S : String; K : LongInt;
Begin
  LabelOf := '';
  If L < 0 Then Exit;
  FillChar(Buf, SizeOf(Buf), 0);
  If DosQueryFSInfo(L + 1, 2, LongInt(@Buf), SizeOf(Buf)) <> 0 Then Exit;
  S := '';
  For K := 1 To Buf[4] Do
    If K <= 32 Then S := S + Chr(Buf[4 + K]);
  LabelOf := Trim(S);
End;

{ Type de partition qui convient a un systeme de fichiers }
Function TypeOfFs(Const F : String; Secs : LongInt) : LongInt;
Begin
  If (F = 'HPFS') Or (F = 'NTFS') Then TypeOfFs := $07
  Else If F = 'FAT32' Then TypeOfFs := $0C
  Else If F = 'FAT16' Then
  Begin
    If Secs < 65536 Then TypeOfFs := $04 Else TypeOfFs := $06;
  End
  Else If F = 'FAT12' Then TypeOfFs := $01
  Else TypeOfFs := 0;
End;

{ ==================================================================== }
{ Unites                                                                }
{ ==================================================================== }

Procedure AddUnit(Kind, D, St, Cn, Lt, Sl, Pt : LongInt; Const F, L : String);
Begin
  If NUnit >= MaxUnit Then Exit;
  Units[NUnit].Kind := Kind; Units[NUnit].Disk := D; Units[NUnit].Start := St;
  Units[NUnit].Count := Cn; Units[NUnit].Letter := Lt; Units[NUnit].Slot := Sl;
  Units[NUnit].PType := Pt; Units[NUnit].Fs := F; Units[NUnit].Lbl := L;
  Units[NUnit].Prot := (Lt = 2) And HdBootF;
  Inc(NUnit);
End;

{ Table de partitions plausible }
Function MbrValid(Secs : LongInt) : Boolean;
Var I, E, T, S, C : LongInt;
Begin
  MbrValid := False;
  If (SecB[510] <> $55) Or (SecB[511] <> $AA) Then Exit;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    T := SecB[E + 4];
    If (SecB[E] <> 0) And (SecB[E] <> $80) Then Exit;
    If (T <> 0) And (T <> $EE) Then
    Begin
      S := RdL(LongInt(@SecB) + E + 8);
      C := RdL(LongInt(@SecB) + E + 12);
      If (S < 1) Or (C <= 0) Or (S >= Secs) Or (C > Secs - S) Then Exit;
    End;
  End;
  MbrValid := True;
End;

{ Partitions principales du disque D (ou son volume sans table) }
Procedure ScanOneDisk(D : LongInt);
Var
  Inf : Array[0..15] Of LongInt;
  Mbr : Array[0..63] Of Byte;
  Secs, I, E, T, S, C, L, K, Cnt : LongInt;
  F : String;
Begin
  FillChar(Inf, SizeOf(Inf), 0);
  If KDisk(1, D, LongInt(@Inf)) <> 1 Then Exit;
  Secs := Inf[0];
  If Secs <= 0 Then Exit;
  L := KDisk(4, D, 0);
  If L >= 0 Then
  Begin
    F := LetterInfo(L, K, Cnt);
    If Cnt <= 0 Then Cnt := Secs;
    AddUnit(UK_PART, D, 0, Cnt, L, -1, 0, F, LabelOf(L));
    Exit;
  End;
  F := ProbeFs(D, 0);
  If F <> '' Then
  Begin
    AddUnit(UK_PART, D, 0, Secs, -1, -1, 0, F, '');
    Exit;
  End;
  DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := LongInt(@SecB);
  If KDisk(2, D, LongInt(@DkPar)) <> 0 Then Exit;
  If Not MbrValid(Secs) Then Exit;
  { table copiee : ProbeFs relit SecB }
  For I := 0 To 63 Do Mbr[I] := SecB[446 + I];
  For I := 0 To 3 Do
  Begin
    E := I * 16;
    T := Mbr[E + 4];
    If (T <> 0) And (T <> $EE) And (T <> $05) And (T <> $0F) And (T <> $85) Then
    Begin
      S := RdL(LongInt(@Mbr) + E + 8);
      C := RdL(LongInt(@Mbr) + E + 12);
      L := KDisk(4, D, S);
      F := ProbeFs(D, S);
      If (F = '') And (L >= 0) Then F := LetterInfo(L, K, Cnt);
      AddUnit(UK_PART, D, S, C, L, I, T, F, LabelOf(L));
    End;
  End;
End;

Procedure ScanUnits;
Var D, N, K : LongInt;
Begin
  NUnit := 0;
  HdBootF := KDisk(10, 0, 0) = 1;
  CmosT := KDisk(20, 0, 0);
  K := MaxKind;
  If K >= 0 Then AddUnit(UK_FLOPPY, -1, 0, FlKb[K] * 2, 0, -1, 0, '', '');
  N := KDisk(0, 0, 0);
  For D := 0 To N - 1 Do ScanOneDisk(D);
  AddUnit(UK_IMAGE, -1, 0, 0, -1, -1, 0, '', '');
End;

{ Ligne de la liste deroulante }
Function UnitLine(Const U : TUnit) : String;
Var S : String;
Begin
  Case U.Kind Of
    UK_FLOPPY : S := 'A:  ' + TL('Disquette (', 'Diskette (') + FlCap(MaxKind) + ')';
    UK_IMAGE : S := TL('Fichier image (.IMG)', 'Image file (.IMG)');
  Else
    Begin
      If U.Letter >= 0 Then S := Chr(65 + U.Letter) + ':  ' Else S := '--  ';
      If U.Fs <> '' Then S := S + U.Fs Else S := S + TL('type ', 'type ') + Hex2(U.PType) + 'h';
      S := S + '  ' + SizeText(U.Count);
      If U.Lbl <> '' Then S := S + '  ' + U.Lbl;
      S := S + TL(' (disque ', ' (disk ') + IStr(U.Disk + 1) + ')';
    End;
  End;
  UnitLine := S;
End;

{ Description detaillee (sous la liste) }
Function UnitInfo(Const U : TUnit) : String;
Var S : String; Inf : Array[0..15] Of LongInt; I : LongInt;
Begin
  Case U.Kind Of
    UK_FLOPPY :
      Begin
        S := TL('Lecteur A: ; formats ', 'Drive A:; formats ');
        For I := 0 To 4 Do
          If FloppyAllowed(CmosT, I) Then
          Begin
            If S[Length(S)] <> ' ' Then S := S + ', ';
            S := S + FlCap(I);
          End;
      End;
    UK_IMAGE : S := TL('Image brute, secteur par secteur (nom ci-dessous)', 'Raw image, sector by sector (name below)');
  Else
    Begin
      FillChar(Inf, SizeOf(Inf), 0);
      KDisk(1, U.Disk, LongInt(@Inf));
      S := TL('Disque ', 'Disk ') + IStr(U.Disk + 1) + ' (' + BusName(Inf[1]) + ')' +
           TL(', secteurs ', ', sectors ') + IStr(U.Start) + TL(' '#133' ', ' to ') + IStr(U.Start + U.Count - 1);
      If U.Prot Then S := S + TL(' - syst'#138'me en service', ' - running system');
    End;
  End;
  UnitInfo := S;
End;

Function SameUnit(Const A, B : TUnit) : Boolean;
Begin
  SameUnit := (A.Kind = B.Kind) And (A.Disk = B.Disk) And (A.Start = B.Start);
End;

{ ==================================================================== }
{ Acces aux secteurs                                                    }
{ ==================================================================== }

{ Ceder le processeur toutes les 20 ms (un programme de PM n'est pas
  preempte : sans cela, la souris et le bureau figeraient) }
Procedure Yield;
Var T : LongInt;
Begin
  T := MsCount;
  If (T - LastY >= 20) Or (T < LastY) Then
  Begin
    DosSleep(0);
    LastY := MsCount;
  End;
End;

{ Marquer sur la carte les cases des secteurs Sec a Sec + N - 1 }
Procedure Touch(Sec, N, Mark : LongInt);
Var C1, C2, C : LongInt; R : Double;
Begin
  If (WTot <= 0) Or (N <= 0) Then Exit;
  R := Sec;
  C1 := Trunc(R * MapCells / WTot);
  R := Sec + N - 1;
  C2 := Trunc(R * MapCells / WTot);
  If C2 >= MapCells Then C2 := MapCells - 1;
  For C := C1 To C2 Do
    If (C >= 0) And ((Map[C] <> MK_BAD) Or (Mark = MK_BAD)) Then Map[C] := Mark;
End;

Procedure SetFloppy(K : LongInt);
Begin
  FKind := K;
  FSpt := FlSpt[K]; FHeads := 2; FRate := FlRate[K];
End;

{ Lire ou ecrire N secteurs (N petit : une piste au plus pour la
  disquette, 64 secteurs pour un disque) de l'unite U }
Function UnitIO(Const U : TUnit; Wr : Boolean; Sec, N, Addr : LongInt) : LongInt;
Var R, Got : LongInt;
Begin
  R := NO_ERROR;
  Case U.Kind Of
    UK_FLOPPY :
      Begin
        FPar[0] := Sec; FPar[1] := N; FPar[2] := Addr;
        FPar[3] := FSpt; FPar[4] := FHeads; FPar[5] := FRate;
        If Wr Then R := KDisk(20, 2, LongInt(@FPar)) Else R := KDisk(20, 1, LongInt(@FPar));
      End;
    UK_PART :
      Begin
        DkPar[0] := U.Start + Sec; DkPar[1] := N; DkPar[2] := Addr;
        If Wr Then R := KDisk(3, U.Disk, LongInt(@DkPar)) Else R := KDisk(2, U.Disk, LongInt(@DkPar));
      End;
  Else
    Begin
      Seek(ImgF, Sec * 512);
      Got := 0;
      If Wr Then BlockWrite(ImgF, Pointer(Addr)^, N * 512, Got)
      Else BlockRead(ImgF, Pointer(Addr)^, N * 512, Got);
      If (IOResult <> 0) Or (Got <> N * 512) Then
      Begin
        If Wr Then R := ERROR_DISK_FULL Else R := ERROR_READ_FAULT;
      End;
    End;
  End;
  UnitIO := R;
End;

{ Lecture de la source : 3 essais (disquette), puis secteur par secteur ;
  un secteur illisible devient des zeros (compte dans WBad) }
Function SrcRead(Sec, N, Addr : LongInt) : LongInt;
Var R, I, T : LongInt;
Begin
  T := 0;
  Repeat
    R := UnitIO(WSrc, False, Sec, N, Addr);
    Inc(T);
  Until (R = 0) Or (T >= 3) Or (WSrc.Kind <> UK_FLOPPY) Or CStop;
  If (R <> 0) And (WSrc.Kind <> UK_IMAGE) And Not CStop Then
  Begin
    For I := 0 To N - 1 Do
      If UnitIO(WSrc, False, Sec + I, 1, Addr + I * 512) <> 0 Then
      Begin
        FillChar(Pointer(Addr + I * 512)^, 512, 0);
        Inc(WBad);
        Touch(Sec + I, 1, MK_BAD);
      End;
    R := 0;
  End;
  SrcRead := R;
End;

{ Ecriture sur la cible ; disquette : une piste qui refuse l'ecriture
  (disquette neuve) est formatee, puis ecrite de nouveau }
Function DstWrite(Sec, N, Addr : LongInt) : LongInt;
Var R, R2 : LongInt;
Begin
  R := UnitIO(WDst, True, Sec, N, Addr);
  If (R <> 0) And (R <> ERROR_WRITE_PROTECT) And (WDst.Kind = UK_FLOPPY) And Not CStop Then
  Begin
    FPar[0] := Sec Div (FSpt * FHeads); FPar[1] := (Sec Div FSpt) Mod FHeads; FPar[2] := $F6;
    FPar[3] := FSpt; FPar[4] := FHeads; FPar[5] := FRate;
    R2 := KDisk(20, 3, LongInt(@FPar));
    If R2 = 0 Then R := UnitIO(WDst, True, Sec, N, Addr)
    Else If R2 = ERROR_WRITE_PROTECT Then R := ERROR_WRITE_PROTECT;
  End;
  DstWrite := R;
End;

{ Taille d'un bloc : 64 secteurs, une piste au plus si une disquette est
  en jeu (un appel au noyau ne dure ainsi que quelques millisecondes) }
Function Chunk(Sec, Left : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := Left;
  If K > 64 Then K := 64;
  If ((WSrc.Kind = UK_FLOPPY) Or (WDst.Kind = UK_FLOPPY)) And (K > FSpt - Sec Mod FSpt) Then
    K := FSpt - Sec Mod FSpt;
  Chunk := K;
End;

{ Format de la disquette du lecteur : le dernier secteur de la premiere
  piste se lit avec le bon nombre de secteurs par piste (formats essayes
  du plus grand au plus petit), puis le BPB confirme ; -1 : illisible }
Function DetectFloppy : LongInt;
Var I, J, K, T, R, Tot : LongInt;
Begin
  DetectFloppy := -1;
  For I := 4 DownTo 0 Do
    If FloppyAllowed(CmosT, I) Then
    Begin
      SetFloppy(I);
      T := 0;
      Repeat
        FPar[0] := FSpt - 1; FPar[1] := 1; FPar[2] := LongInt(@SecB);
        FPar[3] := FSpt; FPar[4] := FHeads; FPar[5] := FRate;
        R := KDisk(20, 1, LongInt(@FPar));
        Inc(T);
      Until (R = 0) Or (T >= 2) Or CStop;
      If R = 0 Then
      Begin
        { BPB du secteur 0 : un format accepte de meme taille l'emporte }
        J := I;
        FPar[0] := 0; FPar[1] := 1; FPar[2] := LongInt(@SecB);
        If KDisk(20, 1, LongInt(@FPar)) = 0 Then
        Begin
          Tot := SecB[19] + SecB[20] * 256;
          K := KindOfSize(Tot);
          If (K >= 0) And (FlSpt[K] = SecB[24]) Then J := K;
        End;
        SetFloppy(J);
        DetectFloppy := J;
        Exit;
      End;
      If CStop Then Exit;
    End;
End;

{ ==================================================================== }
{ Travail (fil d'execution)                                            }
{ ==================================================================== }

Procedure StepBegin(I, Work : LongInt);
Begin
  CDone := 0;
  CWork := Work;
  If CWork < 1 Then CWork := 1;
  WStepMs := MsCount;
  WStep := I;
End;

Procedure StepEnd(I, R : LongInt);
Begin
  If R = 0 Then StepSt[I] := 1 Else StepSt[I] := 2;
  WDoneW := WDoneW + WW[I];
End;

{ Etape 0 : format de la disquette, fichier image, taille, demontage }
Function Prepare : LongInt;
Var R, K : LongInt; Sz : LongInt;
Begin
  Prepare := 0;
  R := 0;
  If WSrc.Kind = UK_FLOPPY Then
  Begin
    K := DetectFloppy;
    If CStop Then
    Begin
      Prepare := ERROR_INTERRUPT;
      Exit;
    End;
    If K < 0 Then
    Begin
      Prepare := ERR_NOFLOPPY;
      Exit;
    End;
    WTot := FlCyl[K] * 2 * FlSpt[K];
  End
  Else If WSrc.Kind = UK_IMAGE Then
  Begin
    FileMode := 0;
    Assign(ImgF, WImg);
    Reset(ImgF, 1);
    FileMode := 2;
    If IOResult <> 0 Then
    Begin
      Prepare := ERROR_OPEN_FAILED;
      Exit;
    End;
    ImgOpen := True;
    Sz := FileSize(ImgF);
    WTot := Sz Div 512;
    If WTot <= 0 Then
    Begin
      Prepare := ERROR_READ_FAULT;
      Exit;
    End;
  End
  Else
  Begin
    WTot := WSrc.Count;
    { tampons des pilotes ecrits : la source est a jour sur le disque }
    KDisk(8, 0, 0);
  End;
  If WDst.Kind = UK_FLOPPY Then
  Begin
    If WSrc.Kind <> UK_FLOPPY Then
    Begin
      K := KindOfSize(WTot);
      If K < 0 Then
      Begin
        Prepare := ERR_FLFORMAT;
        Exit;
      End;
      SetFloppy(K);
    End;
  End
  Else If WDst.Kind = UK_PART Then
  Begin
    If WDst.Count < WTot Then
    Begin
      Prepare := ERROR_DISK_FULL;
      Exit;
    End;
    If WDst.Letter >= 0 Then
    Begin
      KDisk(8, 0, 0);
      R := KDisk(6, WDst.Disk, WDst.Start);
      If R <> 0 Then
      Begin
        Prepare := R;
        Exit;
      End;
    End;
  End
  Else
  Begin
    Assign(ImgF, WImg);
    Rewrite(ImgF, 1);
    If IOResult <> 0 Then
    Begin
      Prepare := ERROR_OPEN_FAILED;
      Exit;
    End;
    ImgOpen := True;
  End;
End;

{ Disquette -> disquette : lecture de toute la source en memoire }
Function ReadToMem : LongInt;
Var Sec, K, R : LongInt;
Begin
  R := DosAllocMem(LongInt(@MemBuf), WTot * 512, $13);
  If (R <> 0) Or (MemBuf = 0) Then
  Begin
    MemBuf := 0;
    ReadToMem := ERROR_NOT_ENOUGH_MEMORY;
    Exit;
  End;
  Sec := 0;
  While (R = 0) And (Sec < WTot) Do
  Begin
    If CStop Then R := ERROR_INTERRUPT
    Else
    Begin
      K := Chunk(Sec, WTot - Sec);
      R := SrcRead(Sec, K, MemBuf + Sec * 512);
      If R = 0 Then Touch(Sec, K, MK_READ);
      Sec := Sec + K;
      CDone := Sec;
      Yield;
    End;
  End;
  ReadToMem := R;
End;

{ Attendre la disquette cible (bouton Continuer) }
Function WaitSwap : LongInt;
Begin
  WSwapGo := False;
  WState := 4;
  While (Not WSwapGo) And (Not CStop) Do DosSleep(100);
  WState := 1;
  If CStop Then WaitSwap := ERROR_INTERRUPT Else WaitSwap := 0;
End;

{ Copie (ou ecriture de la memoire, disquette -> disquette) }
Function CopyAll : LongInt;
Var Sec, K, R : LongInt; A : LongInt;
Begin
  R := 0;
  Sec := 0;
  While (R = 0) And (Sec < WTot) Do
  Begin
    If CStop Then R := ERROR_INTERRUPT
    Else
    Begin
      K := Chunk(Sec, WTot - Sec);
      If WSwap Then A := MemBuf + Sec * 512
      Else
      Begin
        A := LongInt(@BlkA);
        R := SrcRead(Sec, K, A);
      End;
      If R = 0 Then R := DstWrite(Sec, K, A);
      If R = 0 Then Touch(Sec, K, MK_WRITE);
      Sec := Sec + K;
      CDone := Sec;
      Yield;
    End;
  End;
  CopyAll := R;
End;

Function SameBytes(A, B, N : LongInt) : Boolean;
Var P, Q : PBytes; I : LongInt;
Begin
  SameBytes := False;
  P := Pointer(A); Q := Pointer(B);
  For I := 0 To N - 1 Do
    If P^[I] <> Q^[I] Then Exit;
  SameBytes := True;
End;

{ Verification : la cible relue est comparee a la source (ou a la
  memoire) ; les blocs differents sont comptes et marques en rouge }
Function VerifyAll : LongInt;
Var Sec, K, R, A : LongInt;
Begin
  R := 0;
  Sec := 0;
  While (R = 0) And (Sec < WTot) Do
  Begin
    If CStop Then R := ERROR_INTERRUPT
    Else
    Begin
      K := Chunk(Sec, WTot - Sec);
      If WSwap Then A := MemBuf + Sec * 512
      Else
      Begin
        A := LongInt(@BlkA);
        R := SrcRead(Sec, K, A);
      End;
      If R = 0 Then
      Begin
        If (UnitIO(WDst, False, Sec, K, LongInt(@BlkB)) <> 0) Or Not SameBytes(A, LongInt(@BlkB), K * 512) Then
        Begin
          WDiff := WDiff + K;
          Touch(Sec, K, MK_BAD);
        End
        Else Touch(Sec, K, MK_VERIFY);
      End;
      Sec := Sec + K;
      CDone := Sec;
      Yield;
    End;
  End;
  If (R = 0) And (WDiff > 0) Then R := ERR_VERIFY;
  VerifyAll := R;
End;

{ Fin : disquette relue par le noyau ; partition : type dans le MBR et
  montage sur sa lettre ; fichier image ferme }
Function Finish : LongInt;
Var R, E, T : LongInt;
Begin
  R := 0;
  WLetter := -1;
  WFsName := '';
  Case WDst.Kind Of
    UK_FLOPPY :
      Begin
        KDisk(20, 4, 0);
        WLetter := 0;
        FPar[0] := 0; FPar[1] := 1; FPar[2] := LongInt(@SecB);
        FPar[3] := FSpt; FPar[4] := FHeads; FPar[5] := FRate;
        If KDisk(20, 1, LongInt(@FPar)) = 0 Then WFsName := FsOfBoot;
        KDisk(20, 4, 0);
      End;
    UK_PART :
      Begin
        WFsName := ProbeFs(WDst.Disk, WDst.Start);
        T := TypeOfFs(WFsName, WDst.Count);
        If (WDst.Start <> 0) And (WDst.Slot >= 0) And (T <> 0) And (T <> WDst.PType) Then
        Begin
          DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := LongInt(@SecB);
          If KDisk(2, WDst.Disk, LongInt(@DkPar)) = 0 Then
          Begin
            E := 446 + WDst.Slot * 16;
            If (SecB[510] = $55) And (SecB[511] = $AA) And (RdL(LongInt(@SecB) + E + 8) = WDst.Start) Then
            Begin
              SecB[E + 4] := T;
              DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := LongInt(@SecB);
              KDisk(3, WDst.Disk, LongInt(@DkPar));
            End;
          End;
        End;
        { montage, sur la meme lettre si elle en avait une }
        DkPar[0] := WDst.Start; DkPar[1] := WDst.Count; DkPar[2] := WDst.Letter; DkPar[3] := 0;
        If DkPar[2] < 3 Then DkPar[2] := 3;
        If WFsName <> '' Then
        Begin
          R := KDisk(21, WDst.Disk, LongInt(@DkPar));
          WLetter := DkPar[2];
          If (R = 0) And (WLetter < 0) Then R := 31;
        End;
      End;
  Else
    Begin
      Close(ImgF);
      If IOResult <> 0 Then R := ERROR_WRITE_FAULT;
      ImgOpen := False;
    End;
  End;
  Finish := R;
End;

Function Worker(Arg : LongInt) : LongInt;
Var R, I : LongInt;
Begin
  Worker := 0;
  StepBegin(0, 1);
  R := Prepare;
  StepEnd(0, R);
  { les poids des etapes ne sont connus qu'ici (taille de la source) }
  For I := 1 To 4 Do
    If StepSt[I] = 0 Then
    Begin
      If I = 2 Then WW[I] := 0 Else WW[I] := WTot;
    End;
  If (R = 0) And WSwap Then
  Begin
    StepBegin(1, WTot);
    MapMark := MK_READ;
    R := ReadToMem;
    StepEnd(1, R);
    If R = 0 Then
    Begin
      StepBegin(2, 1);
      R := WaitSwap;
      StepEnd(2, R);
    End;
  End;
  If R = 0 Then
  Begin
    StepBegin(3, WTot);
    R := CopyAll;
    StepEnd(3, R);
  End;
  If (R = 0) And WVerify Then
  Begin
    StepBegin(4, WTot);
    R := VerifyAll;
    StepEnd(4, R);
  End;
  If (R = 0) Or (R = ERR_VERIFY) Then
  Begin
    StepBegin(5, 1);
    I := Finish;
    StepEnd(5, I);
    If R = 0 Then R := I;
  End
  Else If WDst.Kind = UK_FLOPPY Then KDisk(20, 4, 0);
  If ImgOpen Then
  Begin
    Close(ImgF);
    I := IOResult;
    ImgOpen := False;
  End;
  If MemBuf <> 0 Then
  Begin
    DosFreeMem(MemBuf);
    MemBuf := 0;
  End;
  If (R = 0) And CStop Then R := ERROR_INTERRUPT;
  WRc := R;
  WStep := -1;
  If R = 0 Then WState := 2 Else WState := 3;
End;

{ ==================================================================== }
{ Presentation Manager                                                 }
{ ==================================================================== }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_ESC = $0F; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_CYAN = 5;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; CBS_DROPDOWNLIST = 4;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  CBN_LBSELECT = 3;
  { zone cliente (coordonnees de haut en bas) }
  CW = 560; CH = 404;
  MX = 300; MY = 186;          { carte : origine des cases (6 x 6 points) }
  MsgY = 314; BarY = 336; StatY = 356; BtnY = 376;
  { identificateurs }
  ID_SRC = 100; ID_DST = 101; ID_IMG = 102; ID_VERIFY = 103;
  ID_COPY = 110; ID_CANCEL = 111; ID_HELPB = 112;
  cmCopy = 201; cmStop = 202; cmRefresh = 203; cmQuit = 204;
  cmVerify = 211;
  cmHelp = 221; cmAbout = 222;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq, Frame, Client, MenuH, Dummy, Hps, Tid : LongInt;
  HSrc, HDst, HImg, HVerify, HCopy, HCancel, HHelpB : LongInt;
  Running, Filling : Boolean;
  SelS, SelD : LongInt;    { unites choisies }
  OVerify : Boolean;
  ShownState : LongInt;
  InitS, InitD : LongInt;  { lettres de la ligne de commande (-1 : aucune) }
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..255] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  DrawnMap : Array[0..MapCells - 1] Of Byte;
  DrawnSig : LongInt;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

{ Messages de plus de 255 caracteres : texte cumule dans MsgBuf }
Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShow := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(Cap, Fl);
End;

{ --- dessin (coordonnees de haut en bas, comme a l'ecran) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ Texte dans une zone de largeur fixe (le reste est efface) }
Procedure OutFix(X, Y, W : LongInt; S : String; Fg : LongInt);
Begin
  If Length(S) * 8 > W Then S := Copy(S, 1, W Div 8 - 3) + '...';
  FBar(X, Y, X + W - 1, Y + 15, CLR_PALEGRAY);
  OutTxt(X, Y, S, Fg, CLR_PALEGRAY);
End;

{ Cadre de groupe grave a l'OS/2 Warp, avec son titre }
Procedure GroupBox(X, Y, W, H : LongInt; T : String);
Begin
  Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  FBar(X + 2, Y + 10, X + W - 3, Y + H - 3, CLR_PALEGRAY);
  FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ Coche verte, croix rouge (erreur) ou fleche (etape en cours) }
Procedure DrawMark(X, Y, Kind : LongInt);
Var I : LongInt;
Begin
  FBar(X, Y, X + 15, Y + 15, CLR_PALEGRAY);
  Case Kind Of
    1 : Begin
          For I := 0 To 3 Do FBar(X + 2 + I, Y + 7 + I, X + 3 + I, Y + 8 + I, CLR_DARKGREEN);
          For I := 0 To 7 Do FBar(X + 6 + I, Y + 10 - I, X + 7 + I, Y + 11 - I, CLR_DARKGREEN);
        End;
    2 : For I := 0 To 9 Do
        Begin
          FBar(X + 3 + I, Y + 3 + I, X + 4 + I, Y + 4 + I, CLR_RED);
          FBar(X + 12 - I, Y + 3 + I, X + 13 - I, Y + 4 + I, CLR_RED);
        End;
    3 : For I := 0 To 5 Do FBar(X + 5 + I, Y + 2 + I, X + 5 + I, Y + 13 - I, CLR_DARKBLUE);
  End;
End;

Procedure Swatch(X, Y, C : LongInt; S : String);
Begin
  FBar(X, Y + 3, X + 9, Y + 12, C);
  Edge(X - 1, Y + 2, X + 10, Y + 13, CLR_DARKGRAY, CLR_DARKGRAY);
  OutTxt(X + 16, Y, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ --- unites choisies --- }

Function CurSrc : TUnit;
Begin
  If (SelS >= 0) And (SelS < NUnit) Then CurSrc := Units[SelS] Else CurSrc := Units[NUnit - 1];
End;

Function CurDst : TUnit;
Begin
  If (SelD >= 0) And (SelD < NUnit) Then CurDst := Units[SelD] Else CurDst := Units[NUnit - 1];
End;

{ Unites affichees : celles du travail pendant la copie }
Function ShowSrc : TUnit;
Begin
  If Running Or (WState >= 2) Then ShowSrc := WSrc Else ShowSrc := CurSrc;
End;

Function ShowDst : TUnit;
Begin
  If Running Or (WState >= 2) Then ShowDst := WDst Else ShowDst := CurDst;
End;

Function ImgName : String;
Var S : String; K : LongInt;
Begin
  FillChar(TxtBuf, SizeOf(TxtBuf), 0);
  Dummy := WinQueryWindowText(HImg, 250, LongInt(@TxtBuf));
  S := '';
  K := 0;
  While (K < 250) And (TxtBuf[K] <> 0) Do
  Begin
    S := S + Chr(TxtBuf[K]);
    Inc(K);
  End;
  ImgName := Trim(S);
End;

{ Nom court d'une unite (confirmation, resume) }
Function UnitName(Const U : TUnit; Const Img : String) : String;
Begin
  Case U.Kind Of
    UK_FLOPPY : UnitName := TL('la disquette A:', 'the diskette in A:');
    UK_IMAGE : UnitName := TL('le fichier ', 'the file ') + Img;
  Else
    If U.Letter >= 0 Then UnitName := TL('l''unit'#130' ', 'drive ') + Chr(65 + U.Letter) + ':'
    Else UnitName := TL('la partition de ', 'the partition of ') + SizeText(U.Count) + TL(' du disque ', ' on disk ') +
                     IStr(U.Disk + 1);
  End;
End;

{ --- etapes --- }

Function StepName(I : LongInt) : String;
Var S, D : TUnit;
Begin
  S := ShowSrc; D := ShowDst;
  Case I Of
    0 : If S.Kind = UK_FLOPPY Then StepName := TL('Format de la disquette source', 'Source diskette format')
        Else If D.Kind = UK_PART Then StepName := TL('D'#130'montage de l''unit'#130' cible', 'Target drive dismount')
        Else StepName := TL('Pr'#130'paration', 'Preparation');
    1 : StepName := TL('Lecture de la source en m'#130'moire', 'Source read into memory');
    2 : StepName := TL('Insertion de la disquette cible', 'Target diskette insertion');
    3 : If (S.Kind = UK_FLOPPY) And (D.Kind = UK_FLOPPY) Then
          StepName := TL(#144'criture de la disquette cible', 'Target diskette write')
        Else StepName := TL('Copie des secteurs', 'Sector copy');
    4 : StepName := TL('V'#130'rification de la copie', 'Copy verification');
  Else
    If D.Kind = UK_PART Then StepName := TL('Type de partition et montage', 'Partition type and mount')
    Else If D.Kind = UK_FLOPPY Then StepName := TL('Relecture de la disquette', 'Diskette re-read')
    Else StepName := TL('Fermeture du fichier image', 'Image file close');
  End;
End;

{ Etape prevue (0), sautee (3) ou absente (4) pour les choix actuels }
Function PlanStep(I : LongInt) : LongInt;
Var S, D : TUnit; Sw : Boolean;
Begin
  S := ShowSrc; D := ShowDst;
  Sw := (S.Kind = UK_FLOPPY) And (D.Kind = UK_FLOPPY);
  PlanStep := 0;
  Case I Of
    1, 2 : If Not Sw Then PlanStep := 4;
    4 : If Not OVerify Then PlanStep := 3;
  End;
End;

Function StepState(I : LongInt) : LongInt;
Begin
  If Running Or (WState >= 2) Then StepState := StepSt[I] Else StepState := PlanStep(I);
End;

Procedure DrawSteps(Force : Boolean);
Var I, Y, K, St, Fg, Sig : LongInt;
Begin
  Sig := WStep * 64;
  For I := 0 To 5 Do Sig := Sig + StepState(I) * (I + 1) * 7;
  If (Not Force) And (Sig = DrawnSig) Then Exit;
  DrawnSig := Sig;
  For I := 0 To 5 Do
  Begin
    Y := 182 + I * 18;
    St := StepState(I);
    If Running And (WStep = I) Then K := 3
    Else If St = 1 Then K := 1
    Else If St = 2 Then K := 2
    Else K := 0;
    DrawMark(22, Y, K);
    If (St = 3) Or (St = 4) Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
    OutFix(42, Y, 248, StepName(I), Fg);
  End;
End;

Function MapColor(M : LongInt) : LongInt;
Begin
  Case M Of
    MK_READ : MapColor := CLR_BLUE;
    MK_WRITE : MapColor := CLR_DARKGREEN;
    MK_VERIFY : MapColor := CLR_CYAN;
    MK_BAD : MapColor := CLR_RED;
  Else
    MapColor := CLR_WHITE;
  End;
End;

Procedure DrawMap(Full : Boolean);
Var C, X, Y : LongInt;
Begin
  If Full Then Edge(MX - 2, MY - 2, MX + MapW * 6, MY + MapH * 6, CLR_DARKGRAY, CLR_WHITE);
  For C := 0 To MapCells - 1 Do
    If Full Or (DrawnMap[C] <> Map[C]) Then
    Begin
      DrawnMap[C] := Map[C];
      X := MX + (C Mod MapW) * 6;
      Y := MY + (C Div MapW) * 6;
      FBar(X, Y, X + 4, Y + 4, MapColor(Map[C]));
      FBar(X + 5, Y, X + 5, Y + 5, CLR_PALEGRAY);
      FBar(X, Y + 5, X + 4, Y + 5, CLR_PALEGRAY);
    End;
End;

Function OverallPct : LongInt;
Var Tot, Part : Double; I, P : LongInt;
Begin
  OverallPct := 0;
  If WState = 2 Then
  Begin
    OverallPct := 100;
    Exit;
  End;
  If Not Running Then Exit;
  Tot := 0;
  For I := 0 To 5 Do Tot := Tot + WW[I];
  If Tot <= 0 Then Exit;
  Part := WDoneW;
  If (WStep >= 0) And (WStep <= 5) And (CWork > 0) Then Part := Part + WW[WStep] * CDone / CWork;
  P := Trunc(Part * 100 / Tot);
  If P > 100 Then P := 100;
  If P < 0 Then P := 0;
  OverallPct := P;
End;

Procedure DrawProgress;
Var W, F, P, K, Cx : LongInt; S : String;
Begin
  Edge(10, BarY - 2, CW - 11, BarY + 15, CLR_DARKGRAY, CLR_WHITE);
  Edge(11, BarY - 1, CW - 12, BarY + 14, CLR_BLACK, CLR_PALEGRAY);
  P := OverallPct;
  W := CW - 24;
  F := W * P Div 100;
  If F > 0 Then FBar(12, BarY, 12 + F - 1, BarY + 13, CLR_DARKBLUE);
  If F < W Then FBar(12 + F, BarY, 12 + W - 1, BarY + 13, CLR_WHITE);
  S := IStr(P) + ' %';
  Cx := 12 + (W - Length(S) * 8) Div 2;
  For K := 1 To Length(S) Do
    If Cx + (K - 1) * 8 + 4 < 12 + F Then OutTxt(Cx + (K - 1) * 8, BarY - 1, S[K], CLR_WHITE, CLR_DARKBLUE)
    Else OutTxt(Cx + (K - 1) * 8, BarY - 1, S[K], CLR_BLACK, CLR_WHITE);
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    ERROR_NOT_ENOUGH_MEMORY : ErrText := TL('m'#130'moire insuffisante', 'not enough memory');
    ERROR_WRITE_PROTECT : ErrText := TL('la disquette cible est prot'#130'g'#130'e en '#130'criture', 'the target diskette is write-protected');
    ERROR_NOT_READY, 15 : ErrText := TL('lecteur pas pr'#136't (pas de disquette ?)', 'drive not ready (no diskette?)');
    ERROR_WRITE_FAULT : ErrText := TL('erreur d'''#130'criture sur la cible', 'write error on the target');
    ERROR_READ_FAULT : ErrText := TL('erreur de lecture', 'read error');
    ERROR_INTERRUPT : ErrText := TL('copie interrompue', 'copy stopped');
    ERROR_OPEN_FAILED : ErrText := TL('le fichier image ne peut pas '#136'tre ouvert', 'the image file cannot be opened');
    ERROR_DISK_FULL : ErrText := TL('la cible est trop petite (ou pleine)', 'the target is too small (or full)');
    ERR_VERIFY : ErrText := TL('la cible ne correspond pas '#133' la source', 'the target does not match the source');
    ERR_NOFLOPPY : ErrText := TL('la disquette source est absente ou illisible', 'the source diskette is missing or unreadable');
    ERR_FLFORMAT : ErrText := TL('la taille de la source n''est pas un format de disquette du lecteur A:',
                                 'the source size is not a diskette format of drive A:');
  Else
    ErrText := TL('erreur ', 'error ') + IStr(R);
  End;
End;

Function RateText : String;
Var Ms, T : LongInt; R : Double;
Begin
  RateText := '';
  Ms := MsCount - WStepMs;
  If (Ms < 500) Or (CDone <= 0) Then Exit;
  R := CDone;
  R := R * 512 / 1048576 / (Ms / 1000);
  If (R > 100000) Or (R < 0) Then Exit;
  T := Trunc(R * 100);
  RateText := IStr(T Div 100) + ',' + Chr(48 + (T Mod 100) Div 10) + Chr(48 + T Mod 10) + TL(' Mo/s', ' MB/s');
End;

{ Ligne d'etat sous la barre }
Function StateText : String;
Var S, R : String;
Begin
  If Running And (WState = 4) Then S := TL('En attente de la disquette cible.', 'Waiting for the target diskette.')
  Else If Running And (WStep >= 1) And (WStep <> 2) Then
  Begin
    S := StepName(WStep) + ' : ' + SizeText(CDone) + TL(' sur ', ' of ') + SizeText(WTot);
    R := RateText;
    If R <> '' Then S := S + ' - ' + R;
    If WBad > 0 Then S := S + ' - ' + IStr(WBad) + TL(' illisible(s)', ' unreadable');
  End
  Else If Running Then S := StepName(0) + '...'
  Else If WState = 2 Then S := TL('Copie termin'#130'e : ', 'Copy complete: ') + SizeText(WTot) + TL(' copi'#130's.', ' copied.')
  Else If WState = 3 Then S := TL('Copie non termin'#130'e : ', 'Copy not completed: ') + ErrText(WRc) + '.'
  Else S := TL('Choisissez la source et la cible, puis Copier.', 'Choose the source and the target, then Copy.');
  StateText := S;
End;

{ Ligne de message (consigne), comme dans la boite Copy Disk de Warp }
Function MsgText(Var C : LongInt) : String;
Var S, D : TUnit;
Begin
  S := ShowSrc; D := ShowDst;
  C := CLR_DARKBLUE;
  If Running And (WState = 4) Then
  Begin
    C := CLR_DARKRED;
    MsgText := TL('Ins'#130'rez la disquette CIBLE dans A:, puis choisissez Continuer.',
                  'Insert the TARGET diskette in A:, then choose Continue.');
  End
  Else If Running Then
    MsgText := TL('Copie en cours : n''utilisez pas les unit'#130's source et cible.',
                  'Copy in progress: do not use the source and target drives.')
  Else If S.Kind = UK_FLOPPY Then
    MsgText := TL('Ins'#130'rez la disquette source dans le lecteur A:.', 'Insert the source diskette in drive A:.')
  Else If S.Kind = UK_IMAGE Then
    MsgText := TL('Donnez le nom du fichier image source ci-dessus.', 'Give the source image file name above.')
  Else If D.Kind = UK_PART Then
  Begin
    C := CLR_DARKRED;
    MsgText := TL('Le contenu de ', 'The contents of ') + UnitName(D, '') + TL(' sera remplac'#130'.', ' will be replaced.');
  End
  Else If D.Kind = UK_IMAGE Then
    MsgText := TL('Donnez le nom du fichier image cible ci-dessus.', 'Give the target image file name above.')
  Else
    MsgText := TL('Ins'#130'rez la disquette cible dans le lecteur A:.', 'Insert the target diskette in drive A:.');
End;

Procedure DrawStatus;
Var C : LongInt;
Begin
  OutFix(12, MsgY, CW - 24, MsgText(C), C);
  OutFix(12, StatY, CW - 24, StateText, CLR_BLACK);
End;

Procedure DrawInfos;
Var N : LongInt; S : String;
Begin
  OutFix(140, 34, CW - 152, UnitInfo(ShowSrc), CLR_DARKBLUE);
  OutFix(140, 86, CW - 152, UnitInfo(ShowDst), CLR_DARKBLUE);
  { taille d'une case de la carte (source connue) }
  If Running Or (WState >= 2) Then N := WTot Else N := ShowSrc.Count;
  If N > 0 Then S := TL('Chaque case : ', 'Each cell: ') + SizeText((N + MapCells - 1) Div MapCells) Else S := '';
  OutFix(300, 266, 260, S, CLR_DARKGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  OutTxt(12, 12, TL('Lecteur source :', 'Source drive:'), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(12, 64, TL('Lecteur cible :', 'Target drive:'), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(12, 114, TL('Fichier image :', 'Image file:'), CLR_BLACK, CLR_PALEGRAY);
  GroupBox(12, 162, CW - 24, 146, TL('Copie', 'Copy'));
  DrawInfos;
  DrawSteps(True);
  DrawMap(True);
  Swatch(300, 226, CLR_BLUE, TL('Lu', 'Read'));
  Swatch(420, 226, CLR_DARKGREEN, TL(#144'crit', 'Written'));
  Swatch(300, 244, CLR_CYAN, TL('V'#130'rifi'#130, 'Verified'));
  Swatch(420, 244, CLR_RED, TL('Illisible', 'Unreadable'));
  DrawProgress;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Refresh;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawSteps(False);
  DrawMap(False);
  DrawProgress;
  DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ --- menus (gabarit de PM) --- }

Procedure MAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, TL('~Fichier', '~File'));
  MAdd(cmCopy, TL('~Copier...'#9'Entr'#130'e', '~Copy...'#9'Enter'));
  MAdd(cmStop, TL('~Arr'#136'ter'#9'Echap', '~Stop'#9'Esc'));
  MAdd(0, '');
  MAdd(cmRefresh, TL('A~ctualiser la liste'#9'F5', '~Refresh the list'#9'F5'));
  MAdd(0, '');
  MAdd(cmQuit, TL('~Quitter'#9'F3', 'E~xit'#9'F3'));
  MSubEnd;
  MSubBegin(301, TL('~Options', '~Options'));
  MAdd(cmVerify, TL('~V'#130'rifier la copie', '~Verify the copy'));
  MSubEnd;
  MSubBegin(302, TL('~Aide', '~Help'));
  MAdd(cmHelp, TL('~Aide g'#130'n'#130'rale'#9'F1', '~General help'#9'F1'));
  MAdd(0, '');
  MAdd(cmAbout, TL('~Informations sur le produit', '~Product information'));
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

Function BoolL(B : Boolean) : LongInt;
Begin
  If B Then BoolL := 1 Else BoolL := 0;
End;

{ Controles et menus selon les choix et l'etat }
Procedure SyncUI;
Var Idle, Img : Boolean;
Begin
  Idle := Not Running;
  Img := (CurSrc.Kind = UK_IMAGE) Or (CurDst.Kind = UK_IMAGE);
  Dummy := WinEnableWindow(HSrc, BoolL(Idle));
  Dummy := WinEnableWindow(HDst, BoolL(Idle));
  Dummy := WinEnableWindow(HImg, BoolL(Idle And Img));
  Dummy := WinEnableWindow(HVerify, BoolL(Idle));
  If Running And (WState = 4) Then
  Begin
    Dummy := WinSetWindowText(HCopy, Z(TL('C~ontinuer', 'C~ontinue')));
    Dummy := WinEnableWindow(HCopy, 1);
  End
  Else
  Begin
    Dummy := WinSetWindowText(HCopy, Z(TL('~Copier', '~Copy')));
    Dummy := WinEnableWindow(HCopy, BoolL(Idle));
  End;
  If Running Then Dummy := WinSetWindowText(HCancel, Z(TL('~Arr'#136'ter', '~Stop')))
  Else Dummy := WinSetWindowText(HCancel, Z(TL('Annuler', 'Cancel')));
  MenuEnable(cmCopy, Idle);
  MenuEnable(cmStop, Running);
  MenuEnable(cmRefresh, Idle);
  MenuEnable(cmVerify, Idle);
  MenuCheck(cmVerify, OVerify);
  Dummy := WinSendMsg(HVerify, BM_SETCHECK, BoolL(OVerify), 0);
End;

{ Liste des unites ; garde les choix (meme unite) si possible }
Procedure FillUnits;
Var I, OS, OD : LongInt; PS, PD : TUnit;
Begin
  Filling := True;
  OS := -1; OD := -1;
  If NUnit > 0 Then
  Begin
    PS := CurSrc; PD := CurDst;
  End
  Else
  Begin
    PS.Kind := 0; PD.Kind := 0;
  End;
  ScanUnits;
  Dummy := WinSendMsg(HSrc, LM_DELETEALL, 0, 0);
  Dummy := WinSendMsg(HDst, LM_DELETEALL, 0, 0);
  For I := 0 To NUnit - 1 Do
  Begin
    Dummy := WinSendMsg(HSrc, LM_INSERTITEM, $FFFF, Z(UnitLine(Units[I])));
    Dummy := WinSendMsg(HDst, LM_INSERTITEM, $FFFF, Z(UnitLine(Units[I])));
    If (PS.Kind <> 0) And SameUnit(Units[I], PS) Then OS := I;
    If (PD.Kind <> 0) And SameUnit(Units[I], PD) Then OD := I;
    If (InitS >= 0) And (Units[I].Kind <> UK_IMAGE) And (Units[I].Letter = InitS) Then OS := I;
    If (InitD >= 0) And (Units[I].Kind <> UK_IMAGE) And (Units[I].Letter = InitD) Then OD := I;
  End;
  { par defaut : disquette -> disquette (comme Warp), sinon vers une image }
  If OS < 0 Then OS := 0;
  If OD < 0 Then
  Begin
    If Units[OS].Kind = UK_FLOPPY Then OD := OS Else OD := NUnit - 1;
  End;
  InitS := -1; InitD := -1;
  SelS := OS; SelD := OD;
  Dummy := WinSendMsg(HSrc, LM_SELECTITEM, SelS, 1);
  Dummy := WinSendMsg(HDst, LM_SELECTITEM, SelD, 1);
  Filling := False;
  If (WState = 2) Or (WState = 3) Then WState := 0;
  SyncUI;
  Redraw;
End;

{ Nom de fichier image propose : sur la premiere unite de disque dur }
Procedure DefaultImage;
Var I : LongInt; S : String;
Begin
  S := '';
  For I := 0 To NUnit - 1 Do
    If (S = '') And (Units[I].Kind = UK_PART) And (Units[I].Letter >= 2) And Not Units[I].Prot And
       (Units[I].Fs <> '') Then S := Chr(65 + Units[I].Letter) + ':\DISQUE.IMG';
  If S = '' Then S := 'DISQUE.IMG';
  Dummy := WinSetWindowText(HImg, Z(S));
End;

Procedure ShowHelp;
Begin
  MClr;
  MAddS(TL('Copie de disque copie une disquette, une partition d''un disque dur ou d''une cl'#130' USB, ou un fichier image, secteur par secteur.'#10#10,
           'Copy Disk copies a diskette, a partition of a hard disk or of a USB key, or an image file, sector by sector.'#10#10));
  MAddS(TL('1. Choisissez le lecteur source et le lecteur cible (Fichier image : donnez son nom).'#10,
           '1. Choose the source drive and the target drive (Image file: give its name).'#10));
  MAddS(TL('2. Copier. Avec un seul lecteur de disquettes, la disquette source est lue en m'#130'moire, puis le programme demande la disquette cible (Continuer).'#10,
           '2. Copy. With a single diskette drive, the source diskette is read into memory, then the program asks for the target diskette (Continue).'#10));
  MAddS(TL('3. Arr'#136'ter (ou Echap) interrompt la copie : la cible est alors incompl'#138'te.'#10#10,
           '3. Stop (or Esc) interrupts the copy: the target is then incomplete.'#10#10));
  MAddS(TL('Une disquette cible neuve est format'#130'e piste par piste pendant la copie. Une partition cible doit '#136'tre au moins aussi grande que la source ; ',
           'A new target diskette is formatted track by track during the copy. A target partition must be at least as large as the source; '));
  MAddS(TL('elle prend le type du syst'#138'me copi'#130' et est remont'#130'e sur sa lettre. V'#130'rifier la copie relit la cible et la compare '#133' la source.'#10#10,
           'it takes the type of the copied system and is mounted again on its letter. Verify the copy reads the target back and compares it with the source.'#10#10));
  MAddS(TL('L''unit'#130' C: du syst'#138'me en service ne peut pas '#136'tre une cible.',
           'Drive C: of the running system cannot be a target.'));
  Dummy := MShow(TL('Aide de Copie de disque', 'Copy Disk help'), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS(TL('Copie de disque pour OS2-Zero'#10'Version 1.0'#10#10, 'Copy Disk for OS2-Zero'#10'Version 1.0'#10#10));
  MAddS(TL('Copie les disquettes, les partitions et les images de disque, sans figer le bureau.'#10#10,
           'Copies diskettes, partitions and disk images, without freezing the desktop.'#10#10));
  MAddS(TL('Logiciel libre sous licence MIT.'#10, 'Free software under the MIT license.'#10));
  MAddS('Sylvain Maltais'#10'support@gladir.com'#10'https://www.gladir.com/os2-0');
  Dummy := MShow(TL('Informations sur le produit', 'Product information'), MB_OK Or MB_INFORMATION);
End;

Function Fail(S : String) : Boolean;
Begin
  Dummy := Ask(S, TL('Copie de disque', 'Copy Disk'), MB_OK Or MB_WARNING);
  Fail := False;
End;

Function FileThere(Const N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileMode := 0;
  Assign(F, N);
  Reset(F, 1);
  FileMode := 2;
  R := IOResult;
  If R = 0 Then Close(F);
  R := IOResult;
  FileThere := R = 0;
End;

{ Controle des choix avant la copie }
Function CheckChoice(Const S, D : TUnit; Const Img : String) : Boolean;
Begin
  CheckChoice := False;
  If (S.Kind = UK_IMAGE) And (D.Kind = UK_IMAGE) Then
  Begin
    CheckChoice := Fail(TL('Pour copier un fichier image dans un autre, utilisez la commande COPY.',
                           'To copy an image file into another, use the COPY command.'));
    Exit;
  End;
  If (S.Kind <> UK_IMAGE) And SameUnit(S, D) And (S.Kind <> UK_FLOPPY) Then
  Begin
    CheckChoice := Fail(TL('La source et la cible sont la m'#136'me unit'#130'.', 'The source and the target are the same drive.'));
    Exit;
  End;
  If D.Prot Then
  Begin
    CheckChoice := Fail(TL('L''unit'#130' C: porte le syst'#138'me en service : elle ne peut pas '#136'tre une cible.',
                           'Drive C: holds the running system: it cannot be a target.'));
    Exit;
  End;
  If ((S.Kind = UK_IMAGE) Or (D.Kind = UK_IMAGE)) And (Img = '') Then
  Begin
    CheckChoice := Fail(TL('Donnez le nom du fichier image.', 'Give the image file name.'));
    Exit;
  End;
  If (S.Kind = UK_IMAGE) And Not FileThere(Img) Then
  Begin
    CheckChoice := Fail(TL('Le fichier image ', 'The image file ') + Img + TL(' est introuvable.', ' cannot be found.'));
    Exit;
  End;
  If (D.Kind = UK_IMAGE) And (S.Kind = UK_PART) And (S.Count >= 4194304) Then
  Begin
    CheckChoice := Fail(TL('Une image de disque est limit'#130'e '#133' 2 Go.', 'A disk image is limited to 2 GB.'));
    Exit;
  End;
  If (D.Kind = UK_FLOPPY) And (S.Kind = UK_PART) And (KindOfSize(S.Count) < 0) Then
  Begin
    CheckChoice := Fail(TL('Cette partition n''a pas la taille d''une disquette : elle ne peut pas '#136'tre copi'#130'e sur la disquette A:.',
                           'This partition is not the size of a diskette: it cannot be copied to diskette A:.'));
    Exit;
  End;
  If (D.Kind = UK_PART) And (S.Kind = UK_PART) And (S.Count > D.Count) Then
  Begin
    CheckChoice := Fail(TL('La cible (', 'The target (') + SizeText(D.Count) + TL(') est plus petite que la source (', ') is smaller than the source (') +
                        SizeText(S.Count) + ').');
    Exit;
  End;
  CheckChoice := True;
End;

Procedure ResetMap;
Begin
  FillChar(Map, SizeOf(Map), 0);
End;

Procedure StartCopy;
Var I, R : LongInt; S, D : TUnit; Img : String;
Begin
  If Running Then Exit;
  S := CurSrc; D := CurDst;
  Img := ImgName;
  If Not CheckChoice(S, D, Img) Then Exit;
  MClr;
  MAddS(TL('Source : ', 'Source: ') + UnitName(S, Img) + #10);
  MAddS(TL('Cible : ', 'Target: ') + UnitName(D, Img) + #10#10);
  If D.Kind = UK_IMAGE Then
  Begin
    If FileThere(Img) Then MAddS(TL('Le fichier existe d'#130'j'#133' : il sera remplac'#130'.'#10#10,
                                    'The file already exists: it will be replaced.'#10#10));
  End
  Else
    MAddS(TL('AVERTISSEMENT ! Toutes les donn'#130'es de la cible seront remplac'#130'es par celles de la source.'#10#10,
             'WARNING! All data on the target will be replaced by the source data.'#10#10));
  If S.Kind = UK_FLOPPY Then
    MAddS(TL('Ins'#130'rez la disquette source dans le lecteur A:.'#10#10, 'Insert the source diskette in drive A:.'#10#10));
  MAddS(TL('Voulez-vous copier maintenant ?', 'Do you want to copy now?'));
  If MShow(TL('Copie de disque', 'Copy Disk'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  WSrc := S; WDst := D; WImg := Img;
  WVerify := OVerify;
  WSwap := (S.Kind = UK_FLOPPY) And (D.Kind = UK_FLOPPY);
  If S.Kind = UK_IMAGE Then WTot := 0 Else WTot := S.Count;
  For I := 0 To 5 Do
  Begin
    StepSt[I] := 0;
    WW[I] := 0;
  End;
  StepSt[0] := PlanStep(0);
  Running := True;    { (PlanStep lit les unites du travail) }
  For I := 0 To 5 Do StepSt[I] := PlanStep(I);
  WW[0] := 1; WW[5] := 1;
  WDoneW := 0;
  WStep := -1;
  WRc := 0;
  WLetter := -1;
  WBad := 0;
  WDiff := 0;
  CStop := False;
  CDone := 0;
  CWork := 1;
  ImgOpen := False;
  MemBuf := 0;
  ResetMap;
  WState := 1;
  ShownState := 1;
  SyncUI;
  Redraw;
  Tid := 0;
  R := DosCreateThread(LongInt(@Tid), LongInt(@Worker), 0, 0, 1048576);
  If R <> 0 Then
  Begin
    Running := False;
    WState := 3;
    WRc := R;
    SyncUI;
    Redraw;
  End;
End;

Procedure StopCopy;
Begin
  If Not Running Then Exit;
  CStop := True;
  Refresh;
End;

{ Fin du travail : resume, puis liste des unites relue }
Procedure Finished;
Var Keep : LongInt;
Begin
  Running := False;
  SyncUI;
  Redraw;
  If WState = 2 Then
  Begin
    MClr;
    MAddS(TL('La copie est termin'#130'e.'#10#10, 'The copy is complete.'#10#10));
    MAddS(TL('Source : ', 'Source: ') + UnitName(WSrc, WImg) + #10);
    MAddS(TL('Cible : ', 'Target: ') + UnitName(WDst, WImg) + #10);
    MAddS(TL('Copi'#130' : ', 'Copied: ') + SizeText(WTot) + ' (' + IStr(WTot) + TL(' secteurs)'#10, ' sectors)'#10));
    If WFsName <> '' Then MAddS(TL('Syst'#138'me de fichiers : ', 'File system: ') + WFsName + #10);
    If (WDst.Kind = UK_PART) And (WLetter >= 0) Then
      MAddS(TL('Unit'#130' cible mont'#130'e : ', 'Target drive mounted: ') + Chr(65 + WLetter) + ':'#10);
    If WVerify Then MAddS(TL('V'#130'rification : la cible est identique '#133' la source.'#10,
                             'Verification: the target is identical to the source.'#10));
    If WBad > 0 Then
      MAddS(#10 + IStr(WBad) + TL(' secteur(s) illisible(s) de la source ont '#130't'#130' remplac'#130's par des z'#130'ros.',
            ' unreadable source sector(s) were replaced by zeros.'));
    Dummy := MShow(TL('Copie de disque', 'Copy Disk'), MB_OK Or MB_INFORMATION);
  End
  Else
  Begin
    If WRc = ERROR_INTERRUPT Then
      Dummy := Ask(TL('La copie a '#130't'#130' interrompue : la cible est incompl'#138'te.',
                      'The copy was stopped: the target is incomplete.'), TL('Copie de disque', 'Copy Disk'), MB_OK Or MB_WARNING)
    Else
    Begin
      Dummy := WinAlarm(HWND_DESKTOP, 0);
      MClr;
      MAddS(TL('La copie a '#130'chou'#130' : ', 'The copy failed: ') + ErrText(WRc) + '.');
      If WRc = ERR_VERIFY Then MAddS(#10#10 + IStr(WDiff) + TL(' secteur(s) diff'#130'rent(s).', ' different sector(s).'));
      Dummy := MShow(TL('Copie de disque', 'Copy Disk'), MB_OK Or MB_ERROR);
    End;
  End;
  { la cible a change (systeme, nom, lettre) : liste relue, choix gardes ;
    le resultat (etapes, carte) reste affiche }
  Keep := WState;
  FillUnits;
  WState := Keep;
  SyncUI;
  Redraw;
End;

Procedure TimerTick;
Begin
  If Running And ((WState = 2) Or (WState = 3)) Then
  Begin
    ShownState := WState;
    Finished;
    Exit;
  End;
  If Running And (WState <> ShownState) Then
  Begin
    { attente de la disquette cible : bouton Continuer, message en rouge }
    ShownState := WState;
    SyncUI;
    If WState = 4 Then Dummy := WinAlarm(HWND_DESKTOP, 0);
  End;
  If Running Then Refresh;
End;

Procedure GoOn;
Begin
  If Running And (WState = 4) Then
  Begin
    WSwapGo := True;
    Refresh;
  End;
End;

Procedure ChoiceChanged;
Begin
  SyncUI;
  Hps := WinGetPS(Client);
  If Hps <> 0 Then
  Begin
    DrawInfos;
    DrawSteps(True);
    DrawStatus;
    Dummy := WinReleasePS(Hps);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_ESC Then Begin StopCopy; Exit; End;
    If Vk = VK_F1 Then Begin ShowHelp; Exit; End;
    If Vk = VK_F3 Then Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
    If (Vk = VK_F5) And Not Running Then Begin FillUnits; Exit; End;
  End;
  KeyChar := False;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    ID_COPY, cmCopy :
      If Running Then GoOn Else StartCopy;
    cmStop : StopCopy;
    ID_CANCEL :
      If Running Then StopCopy Else Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmRefresh : If Not Running Then FillUnits;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    ID_HELPB, cmHelp : ShowHelp;
    cmAbout : ShowAbout;
    cmVerify :
      If Not Running Then
      Begin
        OVerify := Not OVerify;
        ChoiceChanged;
      End;
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var K, Id : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1);
        Case Id Of
          ID_VERIFY :
            If (Hi16(Mp1) = BN_CLICKED) And Not Running Then
            Begin
              OVerify := WinSendMsg(HVerify, BM_QUERYCHECK, 0, 0) <> 0;
              ChoiceChanged;
            End;
          ID_SRC, ID_DST :
            If (Hi16(Mp1) = CBN_LBSELECT) And (Not Running) And (Not Filling) Then
            Begin
              If Id = ID_SRC Then
              Begin
                K := WinSendMsg(HSrc, LM_QUERYSELECTION, -1, 0);
                If (K >= 0) And (K < NUnit) Then SelS := K;
              End
              Else
              Begin
                K := WinSendMsg(HDst, LM_QUERYSELECTION, -1, 0);
                If (K >= 0) And (K < NUnit) Then SelD := K;
              End;
              If (WState = 2) Or (WState = 3) Then
              Begin
                WState := 0;
                FillChar(Map, SizeOf(Map), 0);
                Redraw;
              End;
              ChoiceChanged;
            End;
        End;
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If Running Then
        Begin
          If Ask(TL('Une copie est en cours. L''arr'#136'ter (la cible sera incompl'#138'te) et fermer ?',
                    'A copy is in progress. Stop it (the target will be incomplete) and close?'),
                 TL('Copie de disque', 'Copy Disk'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
          CStop := True;
          K := 0;
          While ((WState = 1) Or (WState = 4)) And (K < 100) Do
          Begin
            DosSleep(50);
            Inc(K);
          End;
        End;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ Controles de PM de la fenetre (coordonnees de PM : depuis le bas) }
Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, WS_VISIBLE Or Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

{ Fond gris (PP_BACKGROUNDCOLORINDEX) : comme dans une boite de dialogue }
Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure CreateControls;
Begin
  HSrc := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 140, 10, CW - 152, 22, ID_SRC);
  HDst := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 140, 62, CW - 152, 22, ID_DST);
  HImg := Ctl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN, 140, 112, CW - 152, 20, ID_IMG);
  Dummy := WinSendMsg(HImg, EM_SETTEXTLIMIT, 200, 0);
  HVerify := Ctl(WC_BUTTON, Z(TL('~V'#130'rifier la copie (relecture de la cible)',
                                 '~Verify the copy (target read back)')),
                 WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX, 140, 138, CW - 152, 20, ID_VERIFY);
  GrayBack(HVerify);
  HCopy := Ctl(WC_BUTTON, Z(TL('~Copier', '~Copy')), WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT,
               12, BtnY, 104, 26, ID_COPY);
  HCancel := Ctl(WC_BUTTON, Z(TL('Annuler', 'Cancel')), WS_TABSTOP Or BS_PUSHBUTTON, 124, BtnY, 104, 26, ID_CANCEL);
  HHelpB := Ctl(WC_BUTTON, Z(TL('Aide', 'Help')), WS_TABSTOP Or BS_PUSHBUTTON, 236, BtnY, 104, 26, ID_HELPB);
End;

{ Valeur d'une variable d'environnement }
Function GetEnvS(N : String) : String;
Var P : LongInt; S : String; Q : PBytes;
Begin
  S := '';
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then
    If P <> 0 Then
    Begin
      Q := Pointer(P);
      While (Q^[Length(S)] <> 0) And (Length(S) < 200) Do S := S + Chr(Q^[Length(S)]);
    End;
  GetEnvS := S;
End;

Var
  Fl, K, Sw, Sh, Fw, Fh, NArg : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, Lang : String;
  ShowUsage : Boolean;

BEGIN
  Lang := GetEnvS('LANGUAGE');
  If (Lang <> '') And (Lang[1] = '"') Then Delete(Lang, 1, 1);
  English := (Length(Lang) >= 2) And (UpCase(Lang[1]) = 'E') And (UpCase(Lang[2]) = 'N');
  Running := False; Filling := False; MenuH := 0; Client := 0;
  WState := 0; WStep := -1; DrawnSig := -1; NUnit := 0; SelS := -1; SelD := -1;
  WTot := 0; OVerify := False; ShownState := 0; ImgOpen := False; MemBuf := 0;
  FillChar(Map, SizeOf(Map), 0);
  FillChar(DrawnMap, SizeOf(DrawnMap), 0);
  InitS := -1; InitD := -1; NArg := 0;
  ShowUsage := False;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Then ShowUsage := True
    Else If (Length(S) >= 2) And (S[2] = ':') And (S[1] In ['A'..'Z']) Then
    Begin
      If NArg = 0 Then InitS := Ord(S[1]) - 65 Else InitD := Ord(S[1]) - 65;
      Inc(NArg);
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('CopyDiskMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CopyDiskMain'),
                              Z2(TL('Copie de disque - OS2-Zero', 'Copy Disk - OS2-Zero')), 0, 0, 0, LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := (Sw - Fw) Div 2; Rc[1] := (Sh - Fh) Div 2;
  If Rc[0] < 0 Then Rc[0] := 0;
  If Rc[1] < 0 Then Rc[1] := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  CreateControls;
  FillUnits;
  DefaultImage;
  Dummy := WinStartTimer(Hab, Client, 1, 150);
  Dummy := WinSetFocus(HWND_DESKTOP, HSrc);
  If ShowUsage Then
  Begin
    MClr;
    MAddS(TL('COPYDISK [source: [cible:]]'#10#10, 'COPYDISK [source: [target:]]'#10#10));
    MAddS(TL('  source:  unit'#130' '#133' copier (A: disquette, D:...)'#10, '  source:  drive to copy (A: diskette, D:...)'#10));
    MAddS(TL('  cible:   unit'#130' qui re'#135'oit la copie (par d'#130'faut : A: pour une disquette, sinon un fichier image)',
             '  target:  drive receiving the copy (default: A: for a diskette, otherwise an image file)'));
    Dummy := MShow(TL('Copie de disque', 'Copy Disk'), MB_OK Or MB_INFORMATION);
  End;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
