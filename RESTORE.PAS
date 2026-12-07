{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: RESTORE - restaure les fichiers sauvegardes par BACKUP
                (format CONTROL.nnn et BACKUP.nnn de DOS 3.3+ et
                d'OS/2), depuis des disquettes ou un disque dur.
}

{ RESTORE d'OS2-Zero
  ==================

  Inspire de RESTORE.PAS de MSDOS-0 (meme auteur) ; le format BACKUP.DAT
  de MSDOS-0 n'est pas repris : ce programme lit le vrai format de BACKUP
  de DOS 3.3 et suivants et d'OS/2 (voir BACKUP.PAS pour la description
  octet par octet de CONTROL.nnn), ecrit par BACKUP d'OS2-Zero ou par le
  BACKUP d'un DOS ou d'un OS/2 d'origine.

  Syntaxe
  -------
    RESTORE unitesource: [unitecible:][chemin]nomfic [/S] [/P] [/M] [/N]
            [/B:jj-mm-aa] [/A:jj-mm-aa] [/E:hh:mm:ss] [/L:hh:mm:ss]

    unitesource:  A: (disquettes de sauvegarde) ou l'unite de disque dur
                  qui contient \BACKUP\CONTROL.001 et \BACKUP\BACKUP.001
    nomfic        fichiers a restaurer (* et ?), avec leur chemin
                  d'origine : les fichiers sont toujours remis a leur
                  place d'origine, sur l'unite cible (comme DOS et OS/2) ;
                  sans nom de fichier : chemin\*.* ; par defaut, la racine
                  de l'unite courante
    /S            restaurer aussi les sous-repertoires
    /P            demander confirmation avant de remplacer un fichier en
                  lecture seule ou modifie apres la sauvegarde
    /M            seulement les fichiers modifies (bit archive mis) ou
                  effaces depuis la sauvegarde
    /N            seulement les fichiers absents de l'unite cible
    /B:jj-mm-aa   seulement les fichiers modifies a cette date ou avant
    /A:jj-mm-aa   seulement les fichiers modifies a cette date ou apres
    /E:hh:mm:ss   seulement les fichiers modifies a cette heure ou avant
    /L:hh:mm:ss   seulement les fichiers modifies a cette heure ou apres

    L'option /F d'OS/2 (rapports avec le gestionnaire de fichiers
    "Disquettes BACKUP") n'est pas geree.

  Fonctionnement
  --------------
  Pour chaque disquette (ou pour \BACKUP d'un disque dur) :
    1. sur A:, la disquette n est demandee :
         Inserez la disquette de sauvegarde n<o> 1 dans l'unite A:
         Appuyez sur une touche pour continuer...
       puis la disquette est "demontee" (KrnDiskCtl 20, sous-operation 4)
       pour que le noyau relise la nouvelle (le noyau lit la disquette A:
       en FAT12 ; RESTORE la lit par les routines de fichiers de Pascal) ;
    2. CONTROL.nnn est lu en memoire ; son en-tete (8Bh, 'BACKUP  ',
       numero de la disquette, FFh si derniere) est verifie : si ce n'est
       pas la disquette attendue, elle est redemandee ;
    3. les blocs repertoire et leurs entrees de fichier sont parcourus ;
       pour chaque fichier retenu (chemin, nom, options), les repertoires
       sont crees, le fichier est recree puis rempli avec sa partie de
       BACKUP.nnn (Seek au deplacement de l'entree) ;
    4. un fichier coupe sur plusieurs disquettes reste ouvert : la
       partie suivante (meme chemin, numero de partie + 1) est ajoutee
       depuis la disquette suivante ;
    5. a la derniere partie, la date et l'heure de la sauvegarde sont
       remises (SetFTime) puis l'attribut (SetFAttr).
  Une entree dont le bit "copie reussie" n'est pas mis est restauree
  quand meme, avec un avertissement.

  Codes de sortie (comme DOS) : 0 restauration terminee, 1 aucun fichier
  a restaurer, 2 des fichiers n'ont pas pu etre restaures, 3 abandon,
  4 erreur (unite, syntaxe, sauvegarde endommagee).
}

Program Restore;

{$R-,S-,I-}

Uses Crt, DOS;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Type
  PByte = ^Byte;

Const
  CtlHdr  = 139;
  DirBlk  = 70;
  FileEnt = 34;
  BufSz   = 32768;

Var
  OptS, OptP, OptM, OptN : Boolean;
  OptB, OptA, OptE, OptL : LongInt;
  SrcDrv, TgtDrv : Char;
  SrcFloppy : Boolean;
  SrcBase : String;            { 'A:\' ou 'D:\BACKUP\' }
  SpecDir, SpecPat : String;   { 'TRAVAIL' (sans \ de tete) et '*.*' }
  Ctl : LongInt;
  CtlLen, CtlCap : LongInt;
  BkF : File;
  OutF : File;
  OutOpen : Boolean;           { fichier coupe en cours de restauration }
  OutPath : String;            { chemin complet du fichier ouvert }
  OutKey : String;             { chemin de la sauvegarde (REP\NOM) }
  OutPart : LongInt;
  Buf : Array[0..BufSz - 1] Of Byte;
  NDone, NFail, NSeen : LongInt;
  Answer : String;
  DiskNo : LongInt;

Function RdB(A : LongInt) : LongInt;
Var P : PByte;
Begin
  P := Pointer(A);
  RdB := P^;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdW(A) Or (RdW(A + 2) Shl 16);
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

Function Z3(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < 3 Do S := '0' + S;
  Z3 := S;
End;

Function DateStr(T : LongInt) : String;
Var D : LongInt;
Begin
  D := (T Shr 16) And $FFFF;
  DateStr := Z2(D And 31) + '-' + Z2((D Shr 5) And 15) + '-' + IStr((D Shr 9) + 1980);
End;

Function TimeStr(T : LongInt) : String;
Begin
  TimeStr := Z2((T Shr 11) And 31) + ':' + Z2((T Shr 5) And 63) + ':' + Z2((T And 31) * 2);
End;

Function ParseDate(S : String) : LongInt;
Var N : Array[0..2] Of LongInt; I, K : LongInt;
Begin
  ParseDate := -1;
  N[0] := 0; N[1] := 0; N[2] := 0; K := 0;
  For I := 1 To Length(S) Do
    If S[I] In ['0'..'9'] Then N[K] := N[K] * 10 + Ord(S[I]) - 48
    Else If (S[I] In ['-', '/', '.']) And (K < 2) Then Inc(K)
    Else Exit;
  If K <> 2 Then Exit;
  If N[2] < 80 Then N[2] := N[2] + 2000
  Else If N[2] < 100 Then N[2] := N[2] + 1900;
  If (N[0] < 1) Or (N[0] > 31) Or (N[1] < 1) Or (N[1] > 12) Or (N[2] < 1980) Or (N[2] > 2107) Then Exit;
  ParseDate := ((N[2] - 1980) Shl 9) Or (N[1] Shl 5) Or N[0];
End;

Function ParseTime(S : String) : LongInt;
Var N : Array[0..2] Of LongInt; I, K : LongInt;
Begin
  ParseTime := -1;
  N[0] := 0; N[1] := 0; N[2] := 0; K := 0;
  For I := 1 To Length(S) Do
    If S[I] In ['0'..'9'] Then N[K] := N[K] * 10 + Ord(S[I]) - 48
    Else If (S[I] In [':', '.']) And (K < 2) Then Inc(K)
    Else Exit;
  If (N[0] > 23) Or (N[1] > 59) Or (N[2] > 59) Then Exit;
  ParseTime := (N[0] Shl 11) Or (N[1] Shl 5) Or (N[2] Div 2);
End;

Function MatchPart(P, N : String) : Boolean;
Var I : LongInt;
Begin
  MatchPart := False;
  I := 1;
  While I <= Length(P) Do
  Begin
    If P[I] = '*' Then
    Begin
      MatchPart := True;
      Exit;
    End;
    If I > Length(N) Then
    Begin
      If P[I] <> '?' Then Exit;
    End
    Else If (P[I] <> '?') And (UpCase(P[I]) <> UpCase(N[I])) Then Exit;
    Inc(I);
  End;
  MatchPart := Length(N) <= Length(P);
End;

Function Match(P, N : String) : Boolean;
Var PB, PE, NB, NE : String; I : LongInt;
Begin
  I := Pos('.', P);
  If I > 0 Then
  Begin
    PB := Copy(P, 1, I - 1); PE := Copy(P, I + 1, 255);
  End
  Else
  Begin
    PB := P; PE := '';
  End;
  I := Pos('.', N);
  If I > 0 Then
  Begin
    NB := Copy(N, 1, I - 1); NE := Copy(N, I + 1, 255);
  End
  Else
  Begin
    NB := N; NE := '';
  End;
  Match := MatchPart(PB, NB) And MatchPart(PE, NE);
End;

Procedure Fatal(Const Msg : String; Code : LongInt);
Begin
  WriteLn(Msg);
  If OutOpen Then Close(OutF);
  Halt(Code);
End;

Procedure WaitKey;
Var C : Char;
Begin
  C := ReadKey;
  If C = #0 Then C := ReadKey;
  If C = #3 Then Fatal('Restauration abandonn'#130'e.', 3);
  WriteLn;
End;

Function AskYes(Const Q : String) : Boolean;
Begin
  Write(Q);
  ReadLn(Answer);
  Answer := UpS(Answer);
  AskYes := (Answer <> '') And ((Answer[1] = 'O') Or (Answer[1] = 'Y'));
End;

{ chaine ASCIIZ de longueur Max a l'adresse A }
Function CStr(A, Max : LongInt) : String;
Var S : String; I, C : LongInt;
Begin
  S := '';
  I := 0;
  While I < Max Do
  Begin
    C := RdB(A + I);
    If C = 0 Then I := Max Else S := S + Chr(C);
    Inc(I);
  End;
  CStr := S;
End;

{ creer chaque repertoire du chemin P ('C:\A\B') }
Procedure MakeDirs(P : String);
Var I : LongInt;
Begin
  For I := 4 To Length(P) + 1 Do
    If (I > Length(P)) Or (P[I] = '\') Then
    Begin
      MkDir(Copy(P, 1, I - 1));
      If IOResult <> 0 Then;
    End;
End;

{ lire CONTROL.nnn de la disquette (ou du disque) ; rend False s'il manque }
Function ReadControl(Var Nm : String; Var BkTime : LongInt) : Boolean;
Var SR : SearchRec; F : File; Sz, Got : LongInt; P : Pointer;
Begin
  ReadControl := False;
  FindFirst(SrcBase + 'CONTROL.*', AnyFile, SR);
  If DosError <> 0 Then
  Begin
    FindClose(SR);
    Exit;
  End;
  Nm := SR.Name;
  BkTime := SR.Time;
  FindClose(SR);
  Assign(F, SrcBase + Nm);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  If Sz + 16 > CtlCap Then
  Begin
    If Ctl <> 0 Then FreeMem(Pointer(Ctl), CtlCap);
    CtlCap := Sz + 4096;
    GetMem(P, CtlCap);
    Ctl := LongInt(P);
  End;
  BlockRead(F, Pointer(Ctl)^, Sz, Got);
  Close(F);
  If (IOResult <> 0) Or (Got <> Sz) Then Exit;
  CtlLen := Sz;
  ReadControl := True;
End;

{ l'entree (repertoire D, nom N) est-elle demandee ? }
Function Selected(Const D, N : String) : Boolean;
Begin
  Selected := False;
  If D = SpecDir Then Selected := Match(SpecPat, N)
  Else If OptS Then
  Begin
    If SpecDir = '' Then Selected := Match(SpecPat, N)
    Else If Copy(D, 1, Length(SpecDir) + 1) = SpecDir + '\' Then Selected := Match(SpecPat, N);
  End;
  { "RESTORE A: C:\TRAVAIL" : TRAVAIL est un repertoire de la sauvegarde }
  If (Pos('*', SpecPat) = 0) And (Pos('?', SpecPat) = 0) Then
  Begin
    If SpecDir = '' Then
    Begin
      If D = SpecPat Then Selected := True
      Else If OptS And (Copy(D, 1, Length(SpecPat) + 1) = SpecPat + '\') Then Selected := True;
    End
    Else
    Begin
      If D = SpecDir + '\' + SpecPat Then Selected := True
      Else If OptS And (Copy(D, 1, Length(SpecDir) + Length(SpecPat) + 2) = SpecDir + '\' + SpecPat + '\') Then Selected := True;
    End;
  End;
End;

Function DateOk(T : LongInt) : Boolean;
Var D, H : LongInt;
Begin
  DateOk := False;
  D := (T Shr 16) And $FFFF;
  H := T And $FFFF;
  If (OptB >= 0) And (D > OptB) Then Exit;
  If (OptA >= 0) And (D < OptA) Then Exit;
  If (OptE >= 0) And (H > OptE) Then Exit;
  If (OptL >= 0) And (H < OptL) Then Exit;
  DateOk := True;
End;

{ copier Len octets de BACKUP.nnn (deplacement Off) dans OutF }
Function CopyPart(Off, Len : LongInt) : Boolean;
Var K, Got, W : LongInt;
Begin
  CopyPart := False;
  Seek(BkF, Off);
  If IOResult <> 0 Then Exit;
  While Len > 0 Do
  Begin
    K := Len;
    If K > BufSz Then K := BufSz;
    BlockRead(BkF, Buf, K, Got);
    If (IOResult <> 0) Or (Got <> K) Then
    Begin
      WriteLn('SYS0030: Erreur de lecture dans la sauvegarde.');
      Exit;
    End;
    BlockWrite(OutF, Buf, K, W);
    If (IOResult <> 0) Or (W <> K) Then
    Begin
      WriteLn('SYS0029: Erreur d'''#130'criture (', OutPath, ').');
      Exit;
    End;
    Len := Len - K;
  End;
  CopyPart := True;
End;

{ fin d'un fichier : date, heure, attribut }
Procedure CloseOut(T, Attr : LongInt);
Begin
  SetFTime(OutF, T);
  Close(OutF);
  If IOResult <> 0 Then;
  If (Attr And $27) <> 0 Then
  Begin
    SetFAttr(OutF, Attr And $27);
    If IOResult <> 0 Then;
  End;
  OutOpen := False;
End;

Procedure DoEntry(Const D : String; E : LongInt);
Var N, Key, Path : String; Fl, Part, Off, Len, Attr, T : LongInt;
    SR : SearchRec; Exists : Boolean; TA, TT : LongInt;
Begin
  N := CStr(E + 1, 12);
  Fl := RdB(E + 13);
  Part := RdW(E + 18);
  Off := RdL(E + 20);
  Len := RdL(E + 24);
  Attr := RdB(E + 28);
  T := (RdW(E + 32) Shl 16) Or RdW(E + 30);
  Key := D + '\' + N;
  If D = '' Then Path := TgtDrv + ':\' + N Else Path := TgtDrv + ':\' + D + '\' + N;
  If Part > 1 Then
  Begin
    { suite d'un fichier coupe }
    If OutOpen And (Key = OutKey) And (Part = OutPart + 1) Then
    Begin
      If Not CopyPart(Off, Len) Then
      Begin
        Close(OutF); OutOpen := False; Inc(NFail);
        Exit;
      End;
      OutPart := Part;
      If (Fl And 1) <> 0 Then CloseOut(T, Attr);
    End;
    Exit;
  End;
  If OutOpen Then
  Begin
    WriteLn('Avertissement : la fin de ', OutPath, ' manque dans la sauvegarde.');
    Close(OutF); OutOpen := False; Inc(NFail);
  End;
  If Not Selected(D, N) Then Exit;
  If Not DateOk(T) Then Exit;
  Inc(NSeen);
  FindFirst(Path, AnyFile, SR);
  Exists := (DosError = 0) And ((SR.Attr And (Directory Or VolumeID)) = 0);
  TA := SR.Attr; TT := SR.Time;
  FindClose(SR);
  If OptN And Exists Then Exit;
  If OptM And Exists And ((TA And Archive) = 0) Then Exit;
  If OptP And Exists Then
  Begin
    If (TA And ReadOnly) <> 0 Then
    Begin
      If Not AskYes('Attention ! Le fichier ' + Path + ' est en lecture seule. Le remplacer (O/N) ? ') Then Exit;
    End
    Else If TT > T Then
      If Not AskYes('Attention ! Le fichier ' + Path + ' a '#130't'#130' modifi'#130' apr'#138's la sauvegarde. Le remplacer (O/N) ? ') Then Exit;
  End;
  If (Fl And 2) = 0 Then WriteLn('Avertissement : ', N, ' n''a pas '#130't'#130' sauvegard'#130' enti'#138'rement.');
  WriteLn('\', D, Copy('\', 1, Ord(D <> '')), N);
  MakeDirs(Copy(Path, 1, Length(Path) - Length(N) - 1));
  Assign(OutF, Path);
  If Exists And ((TA And ReadOnly) <> 0) Then
  Begin
    SetFAttr(OutF, 0);
    If IOResult <> 0 Then;
  End;
  Rewrite(OutF, 1);
  If IOResult <> 0 Then
  Begin
    WriteLn('SYS0005: Impossible de cr'#130'er ', Path, '.');
    Inc(NFail);
    Exit;
  End;
  OutOpen := True; OutPath := Path; OutKey := Key; OutPart := Part;
  If Not CopyPart(Off, Len) Then
  Begin
    Close(OutF); OutOpen := False; Inc(NFail);
    Exit;
  End;
  Inc(NDone);
  If (Fl And 1) <> 0 Then CloseOut(T, Attr);
End;

{ parcourir les blocs repertoire de CONTROL.nnn }
Procedure DoDisk;
Var B, Cnt, E, I, K : LongInt; D : String;
Begin
  B := CtlHdr; K := 0;
  While (B >= CtlHdr) And (B + DirBlk <= CtlLen) And (K < 100000) Do
  Begin
    If RdB(Ctl + B) <> $46 Then Fatal('SYS1045: CONTROL.' + Z3(DiskNo) + ' est endommag'#130'.', 4);
    D := UpS(CStr(Ctl + B + 1, 63));
    While (D <> '') And (D[1] = '\') Do Delete(D, 1, 1);
    Cnt := RdW(Ctl + B + 64);
    E := B + DirBlk;
    I := 0;
    While (I < Cnt) And (E + FileEnt <= CtlLen) Do
    Begin
      If RdB(Ctl + E) <> $22 Then Fatal('SYS1045: CONTROL.' + Z3(DiskNo) + ' est endommag'#130'.', 4);
      DoEntry(D, Ctl + E);
      E := E + FileEnt;
      Inc(I);
    End;
    B := RdL(Ctl + B + 66);
    Inc(K);
  End;
End;

Procedure Help;
Begin
  WriteLn('RESTORE - restaure les fichiers sauvegard'#130's par BACKUP');
  WriteLn;
  WriteLn('Syntaxe : RESTORE unit'#130'source: [unit'#130'cible:][chemin]nomfic [/S] [/P] [/M] [/N]');
  WriteLn('                  [/B:jj-mm-aa] [/A:jj-mm-aa] [/E:hh:mm:ss] [/L:hh:mm:ss]');
  WriteLn;
  WriteLn('  unit'#130'source:  A: (disquettes) ou unit'#130' de disque dur (sauvegarde dans \BACKUP)');
  WriteLn('  nomfic        fichiers '#133' restaurer (* et ? admis), remis '#133' leur place');
  WriteLn('                d''origine sur l''unit'#130' cible');
  WriteLn('  /S            restaurer aussi les sous-r'#130'pertoires');
  WriteLn('  /P            confirmer avant de remplacer un fichier en lecture seule ou');
  WriteLn('                modifi'#130' apr'#138's la sauvegarde');
  WriteLn('  /M            seulement les fichiers modifi'#130's ou effac'#130's depuis la sauvegarde');
  WriteLn('  /N            seulement les fichiers absents de l''unit'#130' cible');
  WriteLn('  /B:jj-mm-aa   seulement les fichiers modifi'#130's '#133' cette date ou avant');
  WriteLn('  /A:jj-mm-aa   seulement les fichiers modifi'#130's '#133' cette date ou apr'#138's');
  WriteLn('  /E:hh:mm:ss   seulement les fichiers modifi'#130's '#133' cette heure ou avant');
  WriteLn('  /L:hh:mm:ss   seulement les fichiers modifi'#130's '#133' cette heure ou apr'#138's');
  WriteLn;
  WriteLn('L''option /F d''OS/2 n''est pas g'#130'r'#130'e.');
End;

Procedure Syntax;
Begin
  WriteLn('SYS1003: La syntaxe de la commande est incorrecte.');
  WriteLn('Tapez RESTORE /? pour l''aide.');
  Halt(4);
End;

Var
  I, V, Seq, BkT : LongInt;
  A, U, Src, Tgt, CurD, Nm : String;
  Last, Got : Boolean;

Begin
  OptS := False; OptP := False; OptM := False; OptN := False;
  OptB := -1; OptA := -1; OptE := -1; OptL := -1;
  Src := ''; Tgt := '';
  Ctl := 0; CtlCap := 0; CtlLen := 0;
  OutOpen := False;
  NDone := 0; NFail := 0; NSeen := 0;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := UpS(A);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/S' Then OptS := True
    Else If U = '/P' Then OptP := True
    Else If U = '/M' Then OptM := True
    Else If U = '/N' Then OptN := True
    Else If (Copy(U, 1, 3) = '/B:') Or (Copy(U, 1, 3) = '/A:') Then
    Begin
      V := ParseDate(Copy(U, 4, 255));
      If V < 0 Then
      Begin
        WriteLn('SYS0087: Date incorrecte : ', Copy(A, 4, 255), ' (format jj-mm-aa).');
        Halt(4);
      End;
      If U[2] = 'B' Then OptB := V Else OptA := V;
    End
    Else If (Copy(U, 1, 3) = '/E:') Or (Copy(U, 1, 3) = '/L:') Then
    Begin
      V := ParseTime(Copy(U, 4, 255));
      If V < 0 Then
      Begin
        WriteLn('SYS0087: Heure incorrecte : ', Copy(A, 4, 255), ' (format hh:mm:ss).');
        Halt(4);
      End;
      If U[2] = 'E' Then OptE := V Else OptL := V;
    End
    Else If (U <> '') And (U[1] = '/') Then
    Begin
      WriteLn('SYS0087: Param'#138'tre incorrect : ', A);
      Halt(4);
    End
    Else If Src = '' Then Src := U
    Else If Tgt = '' Then Tgt := U
    Else Syntax;
  End;
  If (Length(Src) <> 2) Or (Src[2] <> ':') Or Not (Src[1] In ['A'..'Z']) Then Syntax;
  SrcDrv := Src[1];
  If SrcDrv = 'B' Then
  Begin
    WriteLn('SYS0015: L''unit'#130' B: n''est pas g'#130'r'#130'e par OS2-Zero (seul le lecteur A: l''est).');
    Halt(4);
  End;
  SrcFloppy := SrcDrv = 'A';
  If SrcFloppy Then
  Begin
    If KDisk(20, 0, 0) <= 0 Then
    Begin
      WriteLn('SYS0015: L''unit'#130' indiqu'#130'e n''est pas valide.');
      Halt(4);
    End;
    SrcBase := 'A:\';
  End
  Else SrcBase := SrcDrv + ':\BACKUP\';
  { cible : unite, repertoire, motif }
  GetDir(0, CurD);
  If Tgt = '' Then Tgt := Copy(CurD, 1, 2) + '\*.*';
  If (Length(Tgt) >= 2) And (Tgt[2] = ':') Then
  Begin
    TgtDrv := Tgt[1];
    Delete(Tgt, 1, 2);
  End
  Else TgtDrv := UpCase(CurD[1]);
  If TgtDrv = SrcDrv Then
  Begin
    WriteLn('SYS0087: L''unit'#130' source et l''unit'#130' cible doivent '#136'tre diff'#130'rentes.');
    Halt(4);
  End;
  If (Tgt = '') Or (Tgt[1] <> '\') Then
  Begin
    { chemin relatif au repertoire courant de l'unite cible }
    GetDir(Ord(TgtDrv) - 64, CurD);
    CurD := UpS(CurD);
    If CurD[Length(CurD)] <> '\' Then CurD := CurD + '\';
    Tgt := Copy(CurD, 3, 255) + Tgt;
  End;
  If (Tgt = '') Or (Tgt[Length(Tgt)] = '\') Then Tgt := Tgt + '*.*';
  I := Length(Tgt);
  While (I > 0) And (Tgt[I] <> '\') Do Dec(I);
  SpecDir := Copy(Tgt, 2, I - 2);
  SpecPat := Copy(Tgt, I + 1, 255);
  If SpecPat = '' Then SpecPat := '*.*';
  If DiskSize(Ord(TgtDrv) - 64) <= 0 Then
  Begin
    WriteLn('SYS0015: L''unit'#130' cible ', TgtDrv, ': n''est pas valide.');
    Halt(4);
  End;
  { disquettes (ou \BACKUP) l'une apres l'autre }
  DiskNo := 1;
  Last := False;
  While Not Last Do
  Begin
    Got := False;
    While Not Got Do
    Begin
      If SrcFloppy Then
      Begin
        WriteLn;
        WriteLn('Ins'#130'rez la disquette de sauvegarde n'#248' ', DiskNo, ' dans l''unit'#130' A:');
        Write('Appuyez sur une touche pour continuer...');
        WaitKey;
        KDisk(20, 4, 0);
      End;
      If Not ReadControl(Nm, BkT) Then
      Begin
        If Not SrcFloppy Then Fatal('SYS0002: Aucune sauvegarde dans ' + SrcBase + ' (CONTROL.001 introuvable).', 4);
        WriteLn('Cette disquette n''est pas une disquette de sauvegarde (CONTROL.nnn introuvable).');
      End
      Else If (CtlLen < CtlHdr) Or (RdB(Ctl) <> $8B) Or (CStr(Ctl + 1, 8) <> 'BACKUP  ') Then
      Begin
        If Not SrcFloppy Then Fatal('SYS1045: ' + SrcBase + Nm + ' est endommag'#130'.', 4);
        WriteLn(Nm, ' est endommag'#130'.');
      End
      Else
      Begin
        Seq := RdB(Ctl + 9);
        If Seq <> DiskNo Then
        Begin
          If Not SrcFloppy Then Fatal('SYS1045: ' + SrcBase + Nm + ' : sauvegarde incompl'#138'te.', 4);
          WriteLn('Cette disquette est la n'#248' ', Seq, ' ; il faut la n'#248' ', DiskNo, '.');
        End
        Else Got := True;
      End;
    End;
    If DiskNo = 1 Then
    Begin
      WriteLn('*** Fichiers sauvegard'#130's le ', DateStr(BkT), ' ***');
      WriteLn('*** Restauration des fichiers de l''unit'#130' ', SrcDrv, ': ***');
    End;
    If SrcFloppy Then WriteLn('*** Disquette n'#248' ', DiskNo, ' ***');
    Last := RdB(Ctl + 138) = $FF;
    Assign(BkF, SrcBase + 'BACKUP.' + Z3(DiskNo));
    FileMode := 0;
    Reset(BkF, 1);
    FileMode := 2;
    If IOResult <> 0 Then Fatal('SYS0002: ' + SrcBase + 'BACKUP.' + Z3(DiskNo) + ' est introuvable.', 4);
    DoDisk;
    Close(BkF);
    Inc(DiskNo);
  End;
  If OutOpen Then
  Begin
    WriteLn('Avertissement : la fin de ', OutPath, ' manque dans la sauvegarde.');
    Close(OutF); OutOpen := False; Inc(NFail);
  End;
  If SrcFloppy Then KDisk(20, 4, 0);
  WriteLn;
  If NDone = 0 Then
  Begin
    WriteLn('Aucun fichier '#133' restaurer.');
    Halt(1);
  End;
  WriteLn(NDone, ' fichier(s) restaur'#130'(s).');
  If NFail > 0 Then
  Begin
    WriteLn(NFail, ' fichier(s) n''ont pas pu '#136'tre restaur'#130's.');
    Halt(2);
  End;
  Halt(0);
End.
