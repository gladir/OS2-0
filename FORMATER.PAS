{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FORMATER - application Formatage d'OS2-Zero : formate une
                disquette, une partition d'un disque dur ou d'une cle USB,
                l'espace libre d'un disque ou le disque virtuel, avec un
                apercu du disque cible et la progression du traitement
                (dossier Systeme OS2-Zero du bureau).
}

{ Formatage pour OS2-Zero
  =======================

  Syntaxe : FORMATER [unite:] [/?]

    unite:  unite choisie au demarrage (A:, D:...) ; c'est ainsi que le
            menu contextuel d'un lecteur ("Formater le disque...") de
            l'Explorateur OS2-Zero et du dossier Lecteurs lance le
            programme

  Fenetre (allure d'OS/2 Warp 3 : menus Fichier, Options et Aide, cadres
  graves, boutons de PM)
  -------------------------------------------------------------------
  - Disque cible : la liste de tout ce qui peut etre formate :
      A:            la disquette (type du lecteur d'apres le CMOS) ;
      D:, E:...     les partitions principales des disques durs (IDE,
                    SATA) et des disques vus par le BIOS (cle USB), avec
                    leur systeme de fichiers, leur taille et leur nom ;
      --            une partition qu'aucun pilote ne monte (autre
                    systeme de fichiers) ;
      Espace libre  l'espace non partitionne d'un disque (une partition
                    principale y est creee) ;
      Disque entier un disque sans table de partitions (cle USB neuve) ;
      le disque virtuel (RAMDISK).
    L'unite C: d'un systeme demarre du disque dur est affichee mais
    protegee ; le CD-ROM n'est pas propose.
  - Options : systeme de fichiers (HPFS, FAT - FAT12, FAT16 ou FAT32
    selon la taille, comme le pilote FAT32.IFS - ou NTFS ; pour une
    disquette, sa capacite), nom de volume, Formatage rapide (sans
    effacer la surface) et Verifier la surface (relecture de tous les
    secteurs).
  - Apercu du disque cible : le disque entier en une barre, ses
    partitions a l'echelle et en couleur selon leur systeme de fichiers,
    l'espace libre en blanc ; la cible est encadree et designee par une
    fleche. Dessous : le disque, la position de la cible (secteurs), son
    contenu actuel et ce qu'elle deviendra.
  - Traitement : la liste des etapes qui seront faites pour cette cible et
    ces options (les etapes sautees sont grisees), cochees au fur et a
    mesure ; la carte de la surface (cases du volume : effacees,
    controlees, structures ecrites, defectueuses) ; la barre de
    progression, l'etape en cours, la quantite traitee et le debit.
  - Boutons Formater (Arreter pendant le travail), Actualiser, Fermer et
    Aide.

  Fonctionnement : pas de souris figee
  ------------------------------------
  Un programme de PM n'est pas preempte et un appel au noyau ne l'est
  jamais : un formatage fait d'un seul appel (comme le formatage d'un
  pilote IFS) bloquerait le bureau et le pointeur de la souris, que PMWIN
  dessine lui-meme, jusqu'a la fin. Ici :
  1. le travail se fait dans un fil d'execution a part (DosCreateThread) ;
     la fenetre lit son etat a la minuterie (150 ms) et ne redessine que
     ce qui a change (barre, cases de la carte, etapes) ;
  2. les structures du systeme de fichiers sont ecrites par le programme
     lui-meme, avec le code de formatage des pilotes d'OS2-Zero (FormatVol
     de DLL/FAT32.PAS, DLL/HPFS.PAS et DLL/NTFS.PAS, repris dans le
     "Moteur de formatage" ci-dessous, le meme que celui de la commande
     FORMAT) ;
  3. chaque ecriture passe par KrnDiskCtl 3 (disque dur, cle USB) ou 20
     (disquette, une piste au plus) par blocs de 64 secteurs au plus, et
     le fil cede le processeur (DosSleep(0)) toutes les 20 ms : aucun
     appel au noyau ne dure plus que quelques millisecondes.

  Etapes
  ------
  Partition existante : demontage de l'unite (KrnDiskCtl 6, apres ecriture
  des tampons des pilotes) ; effacement de la surface (zeros sur tout le
  volume, sauf en formatage rapide) ; verification de la surface (lecture
  de tout le volume, les secteurs illisibles sont comptes et marques en
  rouge) ; ecriture du systeme de fichiers ; type de la partition dans le
  MBR (07h HPFS et NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) ; montage de
  l'unite sur la meme lettre (KrnDiskCtl 21).
  Espace libre ou disque entier : la premiere etape cree la partition dans
  la table du MBR (un nouveau MBR pour un disque entier), alignee sur 1 Mo.
  Disquette : formatage des pistes (KrnDiskCtl 20, commande 4Dh du
  controleur), controle des pistes, systeme FAT12, puis le noyau relit la
  disquette.
  Disque virtuel : il est en memoire ; son pilote le formate (KrnDiskCtl
  22), ce qui ne prend qu'un instant.

  Arreter interrompt le travail apres le bloc en cours ; le volume est alors
  incomplet (il faut le formater de nouveau).

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program Formater;

{$R-,S-,I-}

Var
  English : Boolean;

Function TL(Const Fr, En : String) : String;
Begin
  If English Then TL := En Else TL := Fr;
End;

{ La fenetre lit EngDone, EngWork et EngMap a la minuterie : rien a faire
  ici (la commande FORMAT, elle, affiche le pourcentage) }
Procedure EngProgress;
Begin
End;

{ ==================================================================== }
{ Moteur de formatage                                                  }
{ ==================================================================== }
{ Les structures des systemes de fichiers sont ecrites par le programme
  lui-meme, avec le code des pilotes d'OS2-Zero : FormatVol de
  DLL/FAT32.PAS (FAT12, FAT16, FAT32), de DLL/HPFS.PAS et de DLL/NTFS.PAS,
  repris tels quels. Seul l'acces au disque change : DevIO ecrit les
  secteurs par KrnDiskCtl 3 (disque dur, cle USB), KrnDiskCtl 20
  (disquette) ou dans un fichier image, par morceaux de 64 secteurs au
  plus, et cede le processeur (DosSleep(0)) toutes les 20 ms environ.
  Le formatage d'un pilote, lui, se fait d'un seul appel au noyau : la
  souris et le bureau resteraient figes pendant tout ce temps. Le volume
  est demonte (KrnDiskCtl 6) avant le formatage et remonte (KrnDiskCtl 21)
  ensuite. }

Const
  NO_ERROR                = 0;
  ERROR_NOT_ENOUGH_MEMORY = 8;
  ERROR_WRITE_FAULT       = 29;
  ERROR_INVALID_PARAMETER = 87;
  ERROR_INTERRUPT         = 95;
  DVIO_OPREAD  = 0;
  DVIO_OPWRITE = 1;

  { attributs DOS }
  ATTR_LABEL     = $08;
  ATTR_DIRECTORY = $10;

  { signatures du format HPFS }
  SB_MAGIC     = $F995E849;
  SB_MAGIC1    = $FA53E9C5;
  SP_MAGIC     = $F9911849;
  SP_MAGIC1    = $FA5229C5;
  FNODE_MAGIC  = $F7E40AAE;
  DNODE_MAGIC  = $77E40AAE;
  CPDIR_MAGIC  = $494521F7;
  CPDATA_MAGIC = $894521F7;
  BAND_SECS    = 16384;     { 8 Mo par bande, 4 secteurs de bitmap }
  DNODE_SIZE   = 2048;
  DN_HDR       = 20;        { en-tete d'un dnode }
  DE_LEN    = 0;  DE_FLAGS  = 2;  DE_ATTR  = 3;  DE_FNODE = 4;
  DE_WDATE  = 8;  DE_SIZE   = 12; DE_RDATE = 16; DE_CDATE = 20;
  DE_NLEN   = 30; DE_NAME   = 31;
  DF_FIRST  = $01;
  DF_DOWN   = $04;
  DF_LAST   = $08;
  FN_LEN    = 12;  FN_NAME = 13;  FN_UP = 28; FN_FLAGS = 54;
  FN_BTREE  = 56;  FN_EAOFS = 184; FN_EAAREA = 196;
  FNF_DIR   = $0100;
  MaxBands  = 256;          { volumes HPFS jusqu'a 2 Go }

  { NTFS }
  REC_MAGIC   = $454C4946;  { 'FILE' }
  INDX_MAGIC  = $58444E49;  { 'INDX' }
  AT_STDINFO  = $10;
  AT_FILENAME = $30;
  AT_VOLNAME  = $60;
  AT_VOLINFO  = $70;
  AT_DATA     = $80;
  AT_IDXROOT  = $90;
  AT_IDXALLOC = $A0;
  AT_BITMAP   = $B0;
  FA_DIR      = $10000000;

Type
  PLong = ^LongInt;
  PWord = ^Word;
  PByte = ^Byte;
  TFmtVol = Record
    TotSec, NBands, Root, DirStart, DirEnd, DirBmp, Serial, PVpfsi : LongInt;
  End;

Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function KGetLocalTime(P : LongInt) : LongInt; External 'DOSCALLS' Name 'GetLocalTime';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

Var
  { volume en cours de formatage (un seul : V = 0) }
  Vols      : Array[0..0] Of TFmtVol;
  EngMode   : LongInt;     { 0 disque (KrnDiskCtl 2/3), 1 disquette (KrnDiskCtl 20), 2 fichier }
  EngDisk   : LongInt;     { disque du noyau (KrnDiskCtl 1) }
  EngStart  : LongInt;     { premier secteur du volume sur le disque }
  EngTot    : LongInt;     { secteurs du volume }
  EngSpt, EngHeads, EngCyl, EngRate : LongInt;   { geometrie de la disquette }
  EngFile   : File;
  EngDone   : LongInt;     { secteurs traites dans l'etape en cours }
  EngWork   : LongInt;     { secteurs prevus pour l'etape en cours }
  EngStop   : Boolean;     { arret demande }
  EngBad    : LongInt;     { secteurs illisibles (verification de surface) }
  EngLastY  : LongInt;
  EngPar    : Array[0..7] Of LongInt;
  EngFsName : String[8];   { systeme de fichiers ecrit : FAT12, FAT16, FAT32, HPFS, NTFS }
  { carte de la surface (Formatage) : EngMapN cases pour tout le volume ;
    chaque acces reussi donne a ses cases la marque EngMapMark, un secteur
    defectueux la marque 255 (EngMapN = 0 : pas de carte) }
  EngMap    : Array[0..639] Of Byte;
  EngMapN   : LongInt;
  EngMapMark : LongInt;
  IoErr     : LongInt;
  TimeBuf   : Array[0..7] Of Word;
  Upper     : Array[0..255] Of Byte;
  { HPFS }
  BandTab   : Array[0..MaxBands - 1] Of LongInt;
  BmpBuf    : Array[0..2047] Of Byte;
  DbBuf     : Array[0..2047] Of Byte;
  SecBuf    : Array[0..511] Of Byte;
  ZeroBuf   : Array[0..511] Of Byte;
  FnBuf     : Array[0..511] Of Byte;
  DnBuf     : Array[0..0] Of Array[0..2047] Of Byte;
  BmpVol, DbVol : LongInt;
  { FAT }
  FmBuf     : LongInt;     { 32 Ko }
  { tas : tampons du formatage NTFS (gardes d'un formatage a l'autre) }
  HPool     : Array[0..7] Of LongInt;
  HPoolSz   : Array[0..7] Of LongInt;
  HPoolUse  : Array[0..7] Of Boolean;

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

{ Ceder le processeur toutes les 20 ms environ : un programme de PM
  n'est pas preempte ; sans cela, la souris et le bureau figeraient }
Procedure EngYield;
Var T : LongInt;
Begin
  T := MsCount;
  If (T - EngLastY >= 20) Or (T < EngLastY) Then
  Begin
    EngProgress;
    DosSleep(0);
    EngLastY := MsCount;
  End;
End;

Function HAlloc(N : LongInt) : LongInt;
Var I : LongInt; P : Pointer;
Begin
  HAlloc := 0;
  For I := 0 To 7 Do
    If (HPool[I] <> 0) And (Not HPoolUse[I]) And (HPoolSz[I] = N) Then
    Begin
      HPoolUse[I] := True;
      HAlloc := HPool[I];
      Exit;
    End;
  For I := 0 To 7 Do
    If HPool[I] = 0 Then
    Begin
      GetMem(P, N);
      HPool[I] := LongInt(P); HPoolSz[I] := N; HPoolUse[I] := True;
      HAlloc := HPool[I];
      Exit;
    End;
End;

Procedure HFree(A : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 7 Do
    If HPool[I] = A Then HPoolUse[I] := False;
End;

Procedure CacheDropVol(V : LongInt);
Begin
End;

{ Marquer sur la carte les cases des secteurs Sec a Sec + N - 1 }
Procedure EngTouch(Sec, N, Mark : LongInt);
Var C1, C2, C : LongInt; R : Double;
Begin
  If (EngMapN <= 0) Or (EngTot <= 0) Or (N <= 0) Then Exit;
  { case = secteur * EngMapN / EngTot (en virgule flottante : pas de
    depassement sur un grand disque) }
  R := Sec;
  C1 := Trunc(R * EngMapN / EngTot);
  R := Sec + N - 1;
  C2 := Trunc(R * EngMapN / EngTot);
  If C2 >= EngMapN Then C2 := EngMapN - 1;
  For C := C1 To C2 Do
    If (C >= 0) And ((EngMap[C] <> 255) Or (Mark = 255)) Then EngMap[C] := Mark;
End;

{ Lire (Wr False) ou ecrire N secteurs du volume a partir de Sec }
Function EngIO(Wr : Boolean; Sec, N, Addr : LongInt) : LongInt;
Var K, R, Got : LongInt;
Begin
  R := NO_ERROR;
  While (R = NO_ERROR) And (N > 0) Do
  Begin
    If EngStop Then
    Begin
      EngIO := ERROR_INTERRUPT;
      Exit;
    End;
    K := N;
    If K > 64 Then K := 64;
    Case EngMode Of
      0 : Begin
            EngPar[0] := EngStart + Sec; EngPar[1] := K; EngPar[2] := Addr;
            If Wr Then R := KDisk(3, EngDisk, LongInt(@EngPar)) Else R := KDisk(2, EngDisk, LongInt(@EngPar));
          End;
      1 : Begin
            { une piste au plus par appel : le noyau ne cede pas la main }
            If K > EngSpt - Sec Mod EngSpt Then K := EngSpt - Sec Mod EngSpt;
            EngPar[0] := Sec; EngPar[1] := K; EngPar[2] := Addr;
            EngPar[3] := EngSpt; EngPar[4] := EngHeads; EngPar[5] := EngRate;
            If Wr Then R := KDisk(20, 2, LongInt(@EngPar)) Else R := KDisk(20, 1, LongInt(@EngPar));
          End;
    Else
      Begin
        Seek(EngFile, Sec * 512);
        Got := 0;
        If Wr Then BlockWrite(EngFile, Pointer(Addr)^, K * 512, Got)
        Else BlockRead(EngFile, Pointer(Addr)^, K * 512, Got);
        If (IOResult <> 0) Or (Got <> K * 512) Then
        Begin
          If Wr Then R := 29 Else R := 30;
        End;
      End;
    End;
    If R = NO_ERROR Then
    Begin
      If EngMapMark > 0 Then EngTouch(Sec, K, EngMapMark);
      Sec := Sec + K; N := N - K; Addr := Addr + K * 512;
      EngDone := EngDone + K;
    End;
    EngYield;
  End;
  EngIO := R;
End;

{ Service d'entree/sortie des pilotes (FSH_DOVOLIO), ici sur le volume
  en cours de formatage }
Function DevIO(V, Op, Sec, N, Addr : LongInt) : LongInt;
Begin
  If (Sec < 0) Or (N < 0) Or (Sec + N > EngTot) Then
  Begin
    DevIO := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  DevIO := EngIO(Op = DVIO_OPWRITE, Sec, N, Addr);
End;

Const
  { page de codes 850 -> UNICODE (caracteres 128 a 255) }
  Cp850Hi : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9,
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Const
  Ft1970 : Array[0..3] Of LongInt = ($9100, $B610, $0002, 0);  { 11644473600 s }

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Procedure WrL(A, V : LongInt);
Var P : PLong;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V;
End;

Function RdW(A : LongInt) : LongInt;
Var P : PWord;
Begin
  P := Pointer(A);
  RdW := P^;
End;

Procedure WrW(A, V : LongInt);
Var P : PWord;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V And $FFFF;
End;

Function RdB(A : LongInt) : LongInt;
Var P : PByte;
Begin
  P := Pointer(A);
  RdB := P^;
End;

Procedure WrB(A, V : LongInt);
Var P : PByte;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V And $FF;
End;

Procedure MoveB(Src, Dst, N : LongInt);
Var PS, PD : PByte;
Begin
  If (N <= 0) Or (Src = 0) Or (Dst = 0) Then Exit;
  PS := Pointer(Src);
  PD := Pointer(Dst);
  Move(PS^, PD^, N);
End;

Procedure FillB(Dst, N, V : LongInt);
Var PD : PByte;
Begin
  If (N <= 0) Or (Dst = 0) Then Exit;
  PD := Pointer(Dst);
  FillChar(PD^, N, V);
End;

Procedure MoveMem(Src, Dst, N : LongInt);
Var PS, PD : PByte;
Begin
  If (N <= 0) Or (Src = 0) Or (Dst = 0) Then Exit;
  PS := Pointer(Src);
  PD := Pointer(Dst);
  Move(PS^, PD^, N);
End;

Procedure FillMem(Dst, N, V : LongInt);
Var PD : PByte;
Begin
  If (N <= 0) Or (Dst = 0) Then Exit;
  PD := Pointer(Dst);
  FillChar(PD^, N, V);
End;

Function Min(A, B : LongInt) : LongInt;
Begin
  If A < B Then Min := A Else Min := B;
End;

{ Table des majuscules : ASCII et page de codes 850 }
Procedure InitUpper;
Var I : LongInt;
Begin
  For I := 0 To 255 Do Upper[I] := I;
  For I := 97 To 122 Do Upper[I] := I - 32;
  Upper[129] := 154; Upper[130] := 144; Upper[131] := 182; Upper[132] := 142;
  Upper[133] := 183; Upper[134] := 143; Upper[135] := 128; Upper[136] := 210;
  Upper[137] := 211; Upper[138] := 212; Upper[139] := 216; Upper[140] := 215;
  Upper[141] := 222; Upper[145] := 146; Upper[147] := 226; Upper[148] := 153;
  Upper[149] := 227; Upper[150] := 234; Upper[151] := 235; Upper[155] := 157;
  Upper[160] := 181; Upper[161] := 214; Upper[162] := 224; Upper[163] := 233;
  Upper[164] := 165; Upper[198] := 199; Upper[208] := 209; Upper[213] := 73;
  Upper[228] := 229; Upper[231] := 232; Upper[236] := 237;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := Chr(Upper[Ord(S[I])]);
  UpStr := S;
End;

Function DaysFrom(Y, M, D : LongInt) : LongInt;
Var A, Era, Yoe, Doy, Doe : LongInt;
Begin
  { algorithme "days from civil" (calendrier gregorien) }
  If M <= 2 Then Y := Y - 1;
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then A := M - 3 Else A := M + 9;
  Doy := (153 * A + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFrom := Era * 146097 + Doe - 719468;
End;

Function NowUnix : LongInt;
Begin
  KGetLocalTime(LongInt(@TimeBuf));
  NowUnix := DaysFrom(TimeBuf[0], TimeBuf[1], TimeBuf[3]) * 86400 +
             TimeBuf[4] * 3600 + TimeBuf[5] * 60 + TimeBuf[6];
End;

{ Secondes depuis 1970 -> date et heure DOS (date shl 16 or heure) }
Function UnixToDos(T : LongInt) : LongInt;
Var Days, Secs, Z, Era, Doe, Yoe, Y, Doy, Mp, D, M : LongInt;
Begin
  If T < 315532800 Then T := 315532800;     { 1er janvier 1980 }
  Days := T Div 86400;
  Secs := T Mod 86400;
  Z := Days + 719468;
  Era := Z Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  If Y > 2107 Then Y := 2107;
  UnixToDos := ((((Y - 1980) Shl 9) Or (M Shl 5) Or D) Shl 16) Or
               (((Secs Div 3600) Shl 11) Or (((Secs Div 60) Mod 60) Shl 5) Or ((Secs Mod 60) Div 2));
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ Secondes depuis 1970 -> FILETIME en A (8 octets) }
Procedure UnixToFt(T, A : LongInt);
Var W : Array[0..3] Of LongInt; I, C, X, M, K : LongInt;
Begin
  If T < 0 Then T := 0;
  W[0] := T And $FFFF; W[1] := (T Shr 16) And $FFFF; W[2] := 0; W[3] := 0;
  C := 0;
  For I := 0 To 3 Do
  Begin
    X := W[I] + Ft1970[I] + C;
    W[I] := X And $FFFF;
    C := X Shr 16;
  End;
  For K := 0 To 1 Do
  Begin
    If K = 0 Then M := 10000 Else M := 1000;
    C := 0;
    For I := 0 To 3 Do
    Begin
      X := W[I] * M + C;
      W[I] := X And $FFFF;
      C := X Shr 16;
    End;
  End;
  WrL(A, W[0] Or (W[1] Shl 16));
  WrL(A + 4, W[2] Or (W[3] Shl 16));
End;

Function Al8(N : LongInt) : LongInt;
Begin
  Al8 := (N + 7) And Not 7;
End;

Function C2U(C : LongInt) : LongInt;
Begin
  C := C And $FF;
  If C < 128 Then C2U := C Else C2U := Cp850Hi[C - 128];
End;

{ Chaine (page 850) -> UTF-16 en A ; rend le nombre de caracteres }
Function PutUName(A : LongInt; S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrW(A + (K - 1) * 2, C2U(Ord(S[K])));
  PutUName := Length(S);
End;

Const
  BootCode : Array[0..419] Of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7C, $FB, $FC, $88, $16,
    $40, $7C, $66, $0F, $B7, $06, $0E, $7C, $66, $03, $06, $1C, $7C, $66, $A3, $BF,
    $7D, $66, $0F, $B6, $0E, $10, $7C, $66, $8B, $1E, $24, $7C, $66, $01, $D8, $E2,
    $FB, $66, $A3, $C3, $7D, $66, $A1, $2C, $7C, $66, $50, $E8, $C0, $00, $0F, $B6,
    $0E, $0D, $7C, $66, $50, $51, $C7, $06, $CD, $7D, $00, $00, $C7, $06, $CB, $7D,
    $00, $7E, $E8, $F4, $00, $BF, $00, $7E, $80, $3D, $00, $74, $29, $BE, $D7, $7D,
    $B9, $0B, $00, $57, $F3, $A6, $5F, $74, $31, $83, $C7, $20, $81, $FF, $00, $80,
    $72, $E6, $59, $66, $58, $66, $40, $E2, $CA, $66, $58, $E8, $93, $00, $66, $3D,
    $F8, $FF, $FF, $0F, $72, $B3, $BE, $E2, $7D, $AC, $08, $C0, $74, $09, $B4, $0E,
    $BB, $07, $00, $CD, $10, $EB, $F2, $F4, $EB, $FD, $8B, $45, $14, $66, $C1, $E0,
    $10, $8B, $45, $1A, $C7, $06, $CD, $7D, $00, $20, $66, $50, $E8, $4F, $00, $0F,
    $B6, $0E, $0D, $7C, $C7, $06, $CB, $7D, $00, $00, $E8, $8C, $00, $83, $06, $CD,
    $7D, $20, $66, $40, $E2, $EE, $66, $58, $E8, $46, $00, $66, $3D, $F8, $FF, $FF,
    $0F, $72, $D7, $BF, $00, $05, $B9, $50, $00, $30, $C0, $F3, $AA, $C7, $06, $00,
    $05, $4F, $42, $8A, $16, $40, $7C, $88, $16, $02, $05, $C7, $06, $34, $05, $46,
    $54, $66, $A1, $1C, $7C, $66, $A3, $38, $05, $EA, $00, $00, $00, $20, $66, $83,
    $E8, $02, $66, $0F, $B6, $0E, $0D, $7C, $66, $F7, $E1, $66, $03, $06, $C3, $7D,
    $C3, $66, $C1, $E0, $02, $89, $C3, $81, $E3, $FF, $01, $66, $C1, $E8, $09, $66,
    $03, $06, $BF, $7D, $53, $FF, $36, $CD, $7D, $C7, $06, $CD, $7D, $00, $00, $C7,
    $06, $CB, $7D, $00, $80, $E8, $11, $00, $8F, $06, $CD, $7D, $5B, $66, $8B, $87,
    $00, $80, $66, $25, $FF, $FF, $FF, $0F, $C3, $66, $60, $66, $A3, $CF, $7D, $BE,
    $C7, $7D, $8A, $16, $40, $7C, $B4, $42, $CD, $13, $72, $03, $66, $61, $C3, $BE,
    $EB, $7D, $E9, $24, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $10, $00, $01,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $4F, $53, $32,
    $4C, $44, $52, $20, $20, $20, $20, $20, $4F, $53, $32, $4C, $44, $52, $20, $3F,
    $00, $45, $72, $72, $65, $75, $72, $20, $45, $2F, $53, $00, $00, $00, $00, $00,
    $00, $00, $00, $00);

{ Ecrire N secteurs de zeros a partir de S (ecriture directe) }
Function FmZero(V, S, N : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := NO_ERROR;
  FillMem(FmBuf, 32768, 0);
  While (R = NO_ERROR) And (N > 0) Do
  Begin
    K := Min(N, 64);
    R := DevIO(V, DVIO_OPWRITE, S, K, FmBuf);
    S := S + K; N := N - K;
  End;
  FmZero := R;
End;

{ Copier le code d'amorcage FAT32 dans le secteur d'amorce en A }
Procedure PutBootCode(A : LongInt);
Var I : LongInt;
Begin
  WrB(A, $EB); WrB(A + 1, $58); WrB(A + 2, $90);
  For I := 0 To 419 Do WrB(A + $5A + I, BootCode[I]);
  WrB(A + 510, $55); WrB(A + 511, $AA);
End;

Function FatFormatVol(V : LongInt; Lbl : String; Hid : LongInt) : LongInt;
Var Tot, Ft, Spc, Rsvd, RootCnt, RootSecs, FatSz, NCl, T1, T2, R, A, I, Heads, Ser, Now : LongInt;
    U : String;
Begin
  R := NO_ERROR;
  IoErr := NO_ERROR;
  Tot := Vols[V].TotSec;
  If (Tot < 128) Or (FmBuf = 0) Then
  Begin
    If FmBuf = 0 Then FatFormatVol := ERROR_NOT_ENOUGH_MEMORY Else FatFormatVol := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  If Hid < 0 Then Hid := 0;
  Heads := 16;
  If Vols[V].PVpfsi <> 0 Then
    If (RdL(Vols[V].PVpfsi + 20) > 0) And (RdL(Vols[V].PVpfsi + 20) <= 255) Then Heads := RdL(Vols[V].PVpfsi + 20);
  { FAT32 : taille de cluster de Microsoft }
  Ft := 32;
  If Tot <= 532480 Then Spc := 1
  Else If Tot <= 16777216 Then Spc := 8
  Else If Tot <= 33554432 Then Spc := 16
  Else If Tot <= 67108864 Then Spc := 32
  Else Spc := 64;
  Rsvd := 32;
  RootCnt := 0;
  T1 := Tot - Rsvd;
  T2 := (256 * Spc + 2) Div 2;
  FatSz := (T1 + T2 - 1) Div T2;
  NCl := (Tot - Rsvd - 2 * FatSz) Div Spc;
  If NCl < 65525 Then
  Begin
    { FAT16 (racine fixe de 512 entrees), FAT12 sous 4085 clusters }
    Rsvd := 1;
    RootCnt := 512;
    RootSecs := 32;
    Spc := 1;
    Repeat
      T1 := Tot - Rsvd - RootSecs;
      NCl := T1 Div Spc;
      If NCl < 4085 Then Ft := 12 Else Ft := 16;
      If Ft = 16 Then FatSz := ((NCl + 2) * 2 + 511) Div 512
      Else FatSz := ((NCl + 2) * 3 Div 2 + 1 + 511) Div 512;
      NCl := (T1 - 2 * FatSz) Div Spc;
      If NCl > 65524 Then Spc := Spc * 2;
    Until (NCl <= 65524) Or (Spc > 64);
    If (Ft = 16) And (NCl < 4085) Then Ft := 12;
    If Ft = 12 Then FatSz := ((NCl + 2) * 3 Div 2 + 1 + 511) Div 512;
    If (NCl < 16) Or (Spc > 64) Then
    Begin
      FatFormatVol := ERROR_INVALID_PARAMETER;
      Exit;
    End;
  End
  Else
    RootSecs := 0;
  Now := NowUnix;
  Ser := Now Xor (Tot Shl 7) Xor $4F53325A;
  U := UpStr(Copy(Trim(Lbl), 1, 11));
  { zones systeme a zero : secteurs reserves, FAT, racine fixe, premier
    cluster (racine FAT32) }
  R := FmZero(V, 0, Rsvd + 2 * FatSz + RootSecs);
  If (R = NO_ERROR) And (Ft = 32) Then R := FmZero(V, Rsvd + 2 * FatSz, Spc);
  { secteur d'amorce }
  If R = NO_ERROR Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    WrB(A, $EB); WrB(A + 2, $90);
    If Ft = 32 Then WrB(A + 1, $58) Else WrB(A + 1, $3C);
    For I := 0 To 7 Do WrB(A + 3 + I, Ord('OS2-ZERO'[I + 1]));
    WrW(A + 11, 512);
    WrB(A + 13, Spc);
    WrW(A + 14, Rsvd);
    WrB(A + 16, 2);
    WrW(A + 17, RootCnt);
    If (Ft <> 32) And (Tot < 65536) Then WrW(A + 19, Tot) Else WrL(A + 32, Tot);
    WrB(A + 21, $F8);
    WrW(A + 24, 63);
    WrW(A + 26, Heads);
    WrL(A + 28, Hid);
    If Ft = 32 Then
    Begin
      WrL(A + 36, FatSz);
      WrL(A + 44, 2);
      WrW(A + 48, 1);
      WrW(A + 50, 6);
      I := 64;
    End
    Else
    Begin
      WrW(A + 22, FatSz);
      I := 36;
    End;
    WrB(A + I, $80);
    WrB(A + I + 2, $29);
    WrL(A + I + 3, Ser);
    FillMem(A + I + 7, 11, 32);
    If U = '' Then
    Begin
      For T1 := 1 To 7 Do WrB(A + I + 6 + T1, Ord('NO NAME'[T1]));
    End
    Else
      For T1 := 1 To Length(U) Do WrB(A + I + 6 + T1, Ord(U[T1]));
    If Ft = 32 Then
    Begin
      For T1 := 1 To 8 Do WrB(A + I + 17 + T1, Ord('FAT32   '[T1]));
      PutBootCode(A);
    End
    Else
    Begin
      If Ft = 16 Then U := 'FAT16   ' Else U := 'FAT12   ';
      For T1 := 1 To 8 Do WrB(A + I + 17 + T1, Ord(U[T1]));
      { pas de code d'amorcage : INT 18h (le BIOS essaie l'unite suivante) }
      WrB(A + $3E, $CD); WrB(A + $3F, $18);
      WrB(A + 510, $55); WrB(A + 511, $AA);
    End;
    R := DevIO(V, DVIO_OPWRITE, 0, 1, A);
    If (R = NO_ERROR) And (Ft = 32) Then R := DevIO(V, DVIO_OPWRITE, 6, 1, A);
  End;
  { FSInfo (FAT32) et sa copie }
  If (R = NO_ERROR) And (Ft = 32) Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    WrL(A, $41615252);
    WrL(A + 484, $61417272);
    WrL(A + 488, NCl - 1);
    WrL(A + 492, 3);
    WrL(A + 508, LongInt($AA550000));
    R := DevIO(V, DVIO_OPWRITE, 1, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 7, 1, A);
    { secteur 2 : fin du code d'amorcage de Windows (signature seule) }
    FillMem(A, 512, 0);
    WrL(A + 508, LongInt($AA550000));
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 2, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 8, 1, A);
  End;
  { debut des deux FAT : support, etat propre, fin de chaine de la racine }
  If R = NO_ERROR Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    Case Ft Of
      32 :
        Begin
          WrL(A, $0FFFFFF8);
          WrL(A + 4, $0FFFFFFF);
          WrL(A + 8, $0FFFFFFF);
        End;
      16 :
        Begin
          WrW(A, $FFF8);
          WrW(A + 2, $FFFF);
        End;
    Else
      WrB(A, $F8); WrB(A + 1, $FF); WrB(A + 2, $FF);
    End;
    R := DevIO(V, DVIO_OPWRITE, Rsvd, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, Rsvd + FatSz, 1, A);
  End;
  { nom de volume dans la racine }
  If (R = NO_ERROR) And (Trim(Lbl) <> '') Then
  Begin
    U := UpStr(Copy(Trim(Lbl), 1, 11));
    A := FmBuf;
    FillMem(A, 512, 0);
    FillMem(A, 11, 32);
    For I := 1 To Length(U) Do WrB(A + I - 1, Ord(U[I]));
    WrB(A + 11, ATTR_LABEL);
    T1 := UnixToDos(Now);
    WrW(A + 22, T1 And $FFFF);
    WrW(A + 24, (T1 Shr 16) And $FFFF);
    R := DevIO(V, DVIO_OPWRITE, Rsvd + 2 * FatSz, 1, A);
  End;
  FatFormatVol := R;
End;

{ Construire un fnode neuf dans Fn }
Procedure BuildFnode(Fn, Up : LongInt; Name : String; IsDir : Boolean);
Var I, L : LongInt;
Begin
  FillB(Fn, 512, 0);
  WrL(Fn, FNODE_MAGIC);
  L := Length(Name);
  WrB(Fn + FN_LEN, L);
  If L > 15 Then L := 15;
  For I := 1 To L Do WrB(Fn + FN_NAME + I - 1, Ord(Name[I]));
  WrL(Fn + FN_UP, Up);
  If IsDir Then WrW(Fn + FN_FLAGS, FNF_DIR);
  WrB(Fn + FN_BTREE + 4, 8);
  WrB(Fn + FN_BTREE + 5, 0);
  WrW(Fn + FN_BTREE + 6, 8);
  WrW(Fn + FN_EAOFS, FN_EAAREA);
End;

{ Construire une entree en E ; rend sa longueur }
Function BuildDe(E : LongInt; Name : String; Attr, Fnode, Size, WDate, RDate, CDate : LongInt) : LongInt;
Var I, L, Len : LongInt;
Begin
  L := Length(Name);
  Len := (DE_NAME + L + 3) And Not 3;
  FillB(E, Len, 0);
  WrW(E, Len);
  WrB(E + DE_ATTR, Attr);
  WrL(E + DE_FNODE, Fnode);
  WrL(E + DE_WDATE, WDate);
  WrL(E + DE_SIZE, Size);
  WrL(E + DE_RDATE, RDate);
  WrL(E + DE_CDATE, CDate);
  WrB(E + DE_NLEN, L);
  For I := 1 To L Do WrB(E + DE_NAME + I - 1, Ord(Name[I]));
  BuildDe := Len;
End;

{ Entree finale (nom FFh) en E, avec pointeur Down si Down <> 0 }
Function BuildLast(E, Down : LongInt) : LongInt;
Var Len : LongInt;
Begin
  FillB(E, 36, 0);
  Len := 32;
  WrB(E + DE_FLAGS, DF_LAST);
  WrB(E + DE_NLEN, 1);
  WrB(E + DE_NAME, 255);
  If Down <> 0 Then
  Begin
    Len := 36;
    WrB(E + DE_FLAGS, DF_LAST Or DF_DOWN);
    WrL(E + 32, Down);
  End;
  WrW(E, Len);
  BuildLast := Len;
End;

Procedure InitDnode(D, Self, Up : LongInt; IsRoot : Boolean);
Begin
  FillB(D, DNODE_SIZE, 0);
  WrL(D, DNODE_MAGIC);
  WrL(D + 4, DN_HDR);
  If IsRoot Then WrB(D + 8, 1);
  WrL(D + 12, Up);
  WrL(D + 16, Self);
End;

Function BandBitmapSec(B, TotSec : LongInt) : LongInt;
Var S : LongInt;
Begin
  If B = 0 Then S := 18
  Else If Odd(B) Then
  Begin
    S := B * BAND_SECS + BAND_SECS - 4;
    If S + 4 > TotSec Then S := TotSec - 4;
  End
  Else
    S := B * BAND_SECS;
  BandBitmapSec := S;
End;

Procedure PutAscii(A : LongInt; S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do WrB(A + I - 1, Ord(S[I]));
End;

{ Formater le volume V (TotSec deja connu) avec le nom Lbl }
Function HpfsFormatVol(V : LongInt; Lbl : String) : LongInt;
Var Tot, NB, NDir, DirStart, DirEnd, B, I, S, R, A, Bit, Used, Now, Serial, MaxDir : LongInt;
Begin
  R := NO_ERROR;
  Tot := Vols[V].TotSec;
  If Tot < 1024 Then
  Begin
    HpfsFormatVol := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  NB := (Tot + BAND_SECS - 1) Div BAND_SECS;
  { une derniere bande trop petite pour sa bitmap est abandonnee }
  If (NB > 1) And (Tot - (NB - 1) * BAND_SECS < 64) Then
  Begin
    Dec(NB);
    Tot := NB * BAND_SECS;
  End;
  If NB > MaxBands Then
  Begin
    NB := MaxBands;
    Tot := NB * BAND_SECS;
  End;
  Vols[V].TotSec := Tot;
  Vols[V].NBands := NB;
  NDir := Tot Div 512;
  If NDir < 16 Then NDir := 16;
  MaxDir := (Min(Tot, BAND_SECS) - 64) Div 8;
  If NDir > MaxDir Then NDir := MaxDir;
  If NDir > 2000 Then NDir := 2000;
  DirStart := 52;
  DirEnd := DirStart + NDir * 4 - 1;
  Vols[V].Root := 44;
  Vols[V].DirStart := DirStart;
  Vols[V].DirEnd := DirEnd;
  Vols[V].DirBmp := 45;
  Now := NowUnix;
  Serial := (Now Xor (Tot * 40503)) And $7FFFFFFF;
  Vols[V].Serial := Serial;
  CacheDropVol(V);
  { zone systeme }
  FillB(LongInt(@ZeroBuf), 512, 0);
  For S := 0 To DirStart - 1 Do
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, S, 1, LongInt(@ZeroBuf));
  { bitmaps des bandes }
  For B := 0 To NB - 1 Do
  Begin
    BandTab[V * MaxBands + B] := BandBitmapSec(B, Tot);
    FillB(LongInt(@BmpBuf), 2048, 0);
    For I := 0 To BAND_SECS - 1 Do
    Begin
      S := B * BAND_SECS + I;
      Used := 0;
      If (S >= Tot) Or (S <= 48) Or ((S >= DirStart) And (S <= DirEnd)) Then Used := 1
      Else If (S >= BandBitmapSec(B, Tot)) And (S < BandBitmapSec(B, Tot) + 4) Then Used := 1;
      If Used = 0 Then BmpBuf[I Shr 3] := BmpBuf[I Shr 3] Or (1 Shl (I And 7));
    End;
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, BandBitmapSec(B, Tot), 4, LongInt(@BmpBuf));
  End;
  BmpVol := -1;
  { repertoire des bitmaps }
  FillB(LongInt(@BmpBuf), 2048, 0);
  For B := 0 To NB - 1 Do WrL(LongInt(@BmpBuf) + B * 4, BandTab[V * MaxBands + B]);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 22, 4, LongInt(@BmpBuf));
  { bitmap de la bande des repertoires : dnode 0 (racine) occupe }
  FillB(LongInt(@DbBuf), 2048, 0);
  For I := 1 To NDir - 1 Do DbBuf[I Shr 3] := DbBuf[I Shr 3] Or (1 Shl (I And 7));
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 45, 4, LongInt(@DbBuf));
  DbVol := -1;
  { pages de codes (850) }
  A := LongInt(@SecBuf);
  FillB(A, 512, 0);
  WrL(A, CPDIR_MAGIC);
  WrL(A + 4, 1);
  WrW(A + 18, 850);
  WrL(A + 24, 35);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 34, 1, A);
  FillB(A, 512, 0);
  WrL(A, CPDATA_MAGIC);
  WrL(A + 4, 1);
  WrW(A + 20, 26);
  WrW(A + 28, 850);
  For I := 0 To 127 Do WrB(A + 32 + I, Upper[128 + I]);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 35, 1, A);
  { superbloc }
  FillB(A, 512, 0);
  WrL(A, SB_MAGIC);
  WrL(A + 4, SB_MAGIC1);
  WrB(A + 8, 2);
  WrB(A + 9, 2);
  WrL(A + 12, 44);
  WrL(A + 16, Tot);
  WrL(A + 24, 22);
  WrL(A + 32, 26);
  WrL(A + 48, NDir * 4);
  WrL(A + 52, DirStart);
  WrL(A + 56, DirEnd);
  WrL(A + 60, 45);
  WrL(A + 96, 36);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 16, 1, A);
  { bloc de reserve }
  FillB(A, 512, 0);
  WrL(A, SP_MAGIC);
  WrL(A + 4, SP_MAGIC1);
  WrL(A + 12, 30);
  WrL(A + 32, 34);
  WrL(A + 36, 1);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 17, 1, A);
  { fnode et dnode de la racine }
  BuildFnode(LongInt(@FnBuf), 44, '', True);
  WrB(LongInt(@FnBuf) + FN_BTREE + 4, 7);
  WrB(LongInt(@FnBuf) + FN_BTREE + 5, 1);
  WrW(LongInt(@FnBuf) + FN_BTREE + 6, 20);
  WrL(LongInt(@FnBuf) + FN_BTREE + 8, 0);
  WrL(LongInt(@FnBuf) + FN_BTREE + 12, 4);
  WrL(LongInt(@FnBuf) + FN_BTREE + 16, DirStart);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 44, 1, LongInt(@FnBuf));
  A := LongInt(@DnBuf[0]);
  InitDnode(A, DirStart, 44, True);
  I := DN_HDR + BuildDe(A + DN_HDR, #1#1, ATTR_DIRECTORY, 44, 0, Now, Now, Now);
  WrB(A + DN_HDR + DE_FLAGS, DF_FIRST);
  I := I + BuildLast(A + I, 0);
  WrL(A + 4, I);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, DirStart, 4, A);
  { secteur d'amorce }
  A := LongInt(@SecBuf);
  FillB(A, 512, 0);
  WrB(A, $EB); WrB(A + 1, $3C); WrB(A + 2, $90);
  PutAscii(A + 3, 'OS2-0 20');
  WrW(A + 11, 512);
  WrB(A + 13, 1);
  If Tot < 65536 Then WrW(A + 19, Tot) Else WrL(A + 32, Tot);
  WrB(A + 21, $F8);
  WrW(A + 24, 63);
  WrW(A + 26, 16);
  WrB(A + 36, $80);
  WrB(A + 38, $28);
  WrL(A + 39, Serial);
  For I := 0 To 10 Do WrB(A + 43 + I, 32);
  PutAscii(A + 43, Copy(UpStr(Lbl), 1, 11));
  PutAscii(A + 54, 'HPFS    ');
  { code : afficher un message et s'arreter }
  PutAscii(A + $3E, #$31#$C0#$8E#$D8#$BE#$5A#$7C#$AC#$0A#$C0#$74#$09#$B4#$0E#$BB#$07#$00#$CD#$10#$EB#$F2#$F4#$EB#$FD);
  PutAscii(A + $5A, 'Volume HPFS de OS/2-0 non amorcable.');
  WrB(A + $5A + 36, 13); WrB(A + $5A + 37, 10);
  WrW(A + 510, $AA55);
  If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 0, 1, A);
  CacheDropVol(V);
  HpfsFormatVol := R;
End;

Const
  { table $UpCase : plages (debut, nombre, decalage, pas) (Pasdows 95, SETUP/INSTALL.PAS) }
  FmUpRuns : Array[0..535] Of LongInt = (
    97, 26, -32, 1, 224, 23, -32, 1, 248, 7, -32, 1, 255, 1, 121, 1, 257, 24,
    -1, 2, 307, 3, -1, 2, 314, 8, -1, 2, 331, 23, -1, 2, 378, 3, -1, 2, 384,
    1, 195, 1, 387, 2, -1, 2, 392, 1, -1, 1, 396, 1, -1, 1, 402, 1, -1, 1,
    405, 1, 97, 1, 409, 1, -1, 1, 410, 1, 163, 1, 414, 1, 130, 1, 417, 3, -1,
    2, 424, 1, -1, 1, 429, 1, -1, 1, 432, 1, -1, 1, 436, 2, -1, 2, 441, 1,
    -1, 1, 445, 1, -1, 1, 447, 1, 56, 1, 454, 1, -2, 1, 457, 1, -2, 1, 460,
    1, -2, 1, 462, 8, -1, 2, 477, 1, -79, 1, 479, 9, -1, 2, 499, 1, -2, 1,
    501, 1, -1, 1, 505, 20, -1, 2, 547, 9, -1, 2, 572, 1, -1, 1, 578, 1, -1,
    1, 583, 5, -1, 2, 592, 1, 10783, 1, 593, 1, 10780, 1, 595, 1, -210, 1,
    596, 1, -206, 1, 598, 2, -205, 1, 601, 1, -202, 1, 603, 1, -203, 1, 608,
    1, -205, 1, 611, 1, -207, 1, 616, 1, -209, 1, 617, 1, -211, 1, 619, 1,
    10743, 1, 623, 1, -211, 1, 625, 1, 10749, 1, 626, 1, -213, 1, 629, 1,
    -214, 1, 637, 1, 10727, 1, 640, 1, -218, 1, 643, 1, -218, 1, 648, 1,
    -218, 1, 649, 1, -69, 1, 650, 2, -217, 1, 652, 1, -71, 1, 658, 1, -219,
    1, 881, 2, -1, 2, 887, 1, -1, 1, 891, 3, 130, 1, 940, 1, -38, 1, 941, 3,
    -37, 1, 945, 17, -32, 1, 963, 9, -32, 1, 972, 1, -64, 1, 973, 2, -63, 1,
    983, 1, -8, 1, 985, 12, -1, 2, 1010, 1, 7, 1, 1016, 1, -1, 1, 1019, 1,
    -1, 1, 1072, 32, -32, 1, 1104, 16, -80, 1, 1121, 17, -1, 2, 1163, 27, -1,
    2, 1218, 7, -1, 2, 1231, 1, -15, 1, 1233, 42, -1, 2, 1377, 38, -48, 1,
    7545, 1, 35332, 1, 7549, 1, 3814, 1, 7681, 75, -1, 2, 7841, 48, -1, 2,
    7936, 8, 8, 1, 7952, 6, 8, 1, 7968, 8, 8, 1, 7984, 8, 8, 1, 8000, 6, 8,
    1, 8017, 4, 8, 2, 8032, 8, 8, 1, 8048, 2, 74, 1, 8050, 4, 86, 1, 8054, 2,
    100, 1, 8056, 2, 128, 1, 8058, 2, 112, 1, 8060, 2, 126, 1, 8064, 8, 8, 1,
    8080, 8, 8, 1, 8096, 8, 8, 1, 8112, 2, 8, 1, 8115, 1, 9, 1, 8131, 1, 9,
    1, 8144, 2, 8, 1, 8160, 2, 8, 1, 8165, 1, 7, 1, 8179, 1, 9, 1, 8526, 1,
    -28, 1, 8560, 16, -16, 1, 8580, 1, -1, 1, 9424, 26, -26, 1, 11312, 47,
    -48, 1, 11361, 1, -1, 1, 11365, 1, -10795, 1, 11366, 1, -10792, 1, 11368,
    3, -1, 2, 11379, 1, -1, 1, 11382, 1, -1, 1, 11393, 50, -1, 2, 11520, 38,
    -7264, 1, 42561, 16, -1, 2, 42595, 6, -1, 2, 42625, 12, -1, 2, 42787, 7,
    -1, 2, 42803, 31, -1, 2, 42874, 2, -1, 2, 42879, 5, -1, 2, 42892, 1, -1,
    1, 65345, 26, -32, 1);
  { $Secure : descripteurs ($SDS) et index $SDH, $SII (comme mkntfs) }
  FmSds : Array[0..255] Of Byte = (
    $F0, $12, $03, $F8, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $7C, $00, $00, $00, $01, $00, $04, $80, $48, $00, $00, $00,
    $58, $00, $00, $00, $00, $00, $00, $00, $14, $00, $00, $00, $02, $00,
    $34, $00, $02, $00, $00, $00, $00, $00, $14, $00, $89, $00, $12, $00,
    $01, $01, $00, $00, $00, $00, $00, $05, $12, $00, $00, $00, $00, $00,
    $18, $00, $89, $00, $12, $00, $01, $02, $00, $00, $00, $00, $00, $05,
    $20, $00, $00, $00, $20, $02, $00, $00, $01, $02, $00, $00, $00, $00,
    $00, $05, $20, $00, $00, $00, $20, $02, $00, $00, $01, $02, $00, $00,
    $00, $00, $00, $05, $20, $00, $00, $00, $20, $02, $00, $00, $00, $00,
    $00, $00, $51, $24, $B3, $00, $01, $01, $00, $00, $80, $00, $00, $00,
    $00, $00, $00, $00, $7C, $00, $00, $00, $01, $00, $04, $80, $48, $00,
    $00, $00, $58, $00, $00, $00, $00, $00, $00, $00, $14, $00, $00, $00,
    $02, $00, $34, $00, $02, $00, $00, $00, $00, $00, $14, $00, $9F, $01,
    $12, $00, $01, $01, $00, $00, $00, $00, $00, $05, $12, $00, $00, $00,
    $00, $00, $18, $00, $9F, $01, $12, $00, $01, $02, $00, $00, $00, $00,
    $00, $05, $20, $00, $00, $00, $20, $02, $00, $00, $01, $02, $00, $00,
    $00, $00, $00, $05, $20, $00, $00, $00, $20, $02, $00, $00, $01, $02,
    $00, $00, $00, $00, $00, $05, $20, $00, $00, $00, $20, $02, $00, $00,
    $00, $00, $00, $00);
  FmSdh : Array[0..143] Of Byte = (
    $00, $00, $00, $00, $12, $00, $00, $00, $00, $10, $00, $00, $01, $00,
    $00, $00, $10, $00, $00, $00, $80, $00, $00, $00, $80, $00, $00, $00,
    $00, $00, $00, $00, $18, $00, $14, $00, $00, $00, $00, $00, $30, $00,
    $08, $00, $00, $00, $00, $00, $51, $24, $B3, $00, $01, $01, $00, $00,
    $51, $24, $B3, $00, $01, $01, $00, $00, $80, $00, $00, $00, $00, $00,
    $00, $00, $7C, $00, $00, $00, $49, $00, $49, $00, $18, $00, $14, $00,
    $00, $00, $00, $00, $30, $00, $08, $00, $00, $00, $00, $00, $F0, $12,
    $03, $F8, $00, $01, $00, $00, $F0, $12, $03, $F8, $00, $01, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $7C, $00, $00, $00, $49, $00,
    $49, $00, $00, $00, $00, $00, $00, $00, $00, $00, $10, $00, $00, $00,
    $02, $00, $00, $00);
  FmSii : Array[0..127] Of Byte = (
    $00, $00, $00, $00, $10, $00, $00, $00, $00, $10, $00, $00, $01, $00,
    $00, $00, $10, $00, $00, $00, $70, $00, $00, $00, $70, $00, $00, $00,
    $00, $00, $00, $00, $14, $00, $14, $00, $00, $00, $00, $00, $28, $00,
    $04, $00, $00, $00, $00, $00, $00, $01, $00, $00, $F0, $12, $03, $F8,
    $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $7C, $00,
    $00, $00, $14, $00, $14, $00, $00, $00, $00, $00, $28, $00, $04, $00,
    $00, $00, $00, $00, $01, $01, $00, $00, $51, $24, $B3, $00, $01, $01,
    $00, $00, $80, $00, $00, $00, $00, $00, $00, $00, $7C, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $10, $00, $00, $00, $02, $00,
    $00, $00);
  { $Quota ($O, $Q) et index vides ($ObjId:$O, $Reparse:$R) }
  FmQo : Array[0..87] Of Byte = (
    $00, $00, $00, $00, $11, $00, $00, $00, $00, $10, $00, $00, $01, $00,
    $00, $00, $10, $00, $00, $00, $48, $00, $00, $00, $48, $00, $00, $00,
    $00, $00, $00, $00, $20, $00, $04, $00, $00, $00, $00, $00, $28, $00,
    $10, $00, $00, $00, $00, $00, $01, $02, $00, $00, $00, $00, $00, $05,
    $20, $00, $00, $00, $20, $02, $00, $00, $00, $01, $00, $00, $20, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $10, $00, $00, $00,
    $02, $00, $00, $00);
  FmQq : Array[0..207] Of Byte = (
    $00, $00, $00, $00, $10, $00, $00, $00, $00, $10, $00, $00, $01, $00,
    $00, $00, $10, $00, $00, $00, $C0, $00, $00, $00, $C0, $00, $00, $00,
    $00, $00, $00, $00, $14, $00, $30, $00, $00, $00, $00, $00, $48, $00,
    $04, $00, $00, $00, $00, $00, $01, $00, $00, $00, $02, $00, $00, $00,
    $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $6B,
    $6A, $AB, $7C, $73, $DD, $01, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $14, $00, $40, $00, $00, $00, $00, $00,
    $58, $00, $04, $00, $00, $00, $00, $00, $00, $01, $00, $00, $02, $00,
    $00, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $6B, $6A, $AB, $7C, $73, $DD, $01, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00, $00, $00,
    $00, $00, $00, $00, $01, $02, $00, $00, $00, $00, $00, $05, $20, $00,
    $00, $00, $20, $02, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $10, $00, $00, $00, $02, $00, $00, $00);
  FmEmptyIx : Array[0..47] Of Byte = (
    $00, $00, $00, $00, $13, $00, $00, $00, $00, $10, $00, $00, $01, $00,
    $00, $00, $10, $00, $00, $00, $20, $00, $00, $00, $20, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $10, $00,
    $00, $00, $02, $00, $00, $00);

Var
  { mise en page (LCN) du volume en cours de formatage }
  FmV, FmTot, FmC, FmNext, FmMftL, FmMBmpL, FmLogL, FmLogN, FmAdL, FmUpL, FmSdsL,
  FmSdsN, FmBmpL, FmBmpN, FmBmpLen, FmRootIx, FmMirr : LongInt;
  FmFt      : Array[0..1] Of LongInt;  { date de formatage (FILETIME) }
  FmMft     : LongInt;                 { 64 enregistrements (64 Ko, tas) }
  FmVal     : LongInt;                 { valeur d'attribut en construction (4 Ko) }
  FmCopy    : LongInt;                 { tampon d'ecriture (32 Ko) }
  FmIdx     : LongInt;                 { bloc d'index (4 Ko) }
  RBase, RPos, RId : LongInt;
  { entrees d'un repertoire en construction }
  KN        : LongInt;
  KRec, KSeq, KPar, KPSeq, KAll, KSiz, KFl : Array[0..23] Of LongInt;
  KNm       : Array[0..23] Of String[12];

{ Ecrire N secteurs (a partir du secteur S du volume) }
Function FmWrite(S, N, Addr : LongInt) : Boolean;
Var K, C : LongInt; Ok : Boolean;
Begin
  Ok := True;
  K := 0;
  While Ok And (K < N) Do
  Begin
    C := Min(N - K, 64);
    Ok := DevIO(FmV, DVIO_OPWRITE, S + K, C, Addr + K * 512) = NO_ERROR;
    K := K + C;
  End;
  FmWrite := Ok;
End;

Procedure PutFt(A : LongInt);
Begin
  WrL(A, FmFt[0]);
  WrL(A + 4, FmFt[1]);
End;

Function FmSigBytes(V : LongInt) : LongInt;
Begin
  If (V >= -128) And (V < 128) Then FmSigBytes := 1
  Else If (V >= -32768) And (V < 32768) Then FmSigBytes := 2
  Else If (V >= -8388608) And (V < 8388608) Then FmSigBytes := 3
  Else FmSigBytes := 4;
End;

{ ----- construction des enregistrements (en FmMft) ----- }

Procedure RInit(N, Seq, Flags, Links : LongInt);
Begin
  RBase := FmMft + N * 1024;
  FillMem(RBase, 1024, 0);
  WrL(RBase, REC_MAGIC);
  WrW(RBase + 4, $30); WrW(RBase + 6, 3);
  WrW(RBase + $10, Seq); WrW(RBase + $12, Links);
  WrW(RBase + $14, $38); WrW(RBase + $16, Flags);
  WrL(RBase + $1C, 1024);
  WrL(RBase + $2C, N);
  RPos := $38; RId := 0;
End;

Procedure RHdr(Typ : LongInt; Const Nm : String; Len : LongInt; NonRes : Boolean; HdrLen : LongInt);
Var I, P : LongInt;
Begin
  P := RBase + RPos;
  WrL(P, Typ); WrL(P + 4, Len);
  WrB(P + 8, Ord(NonRes));
  WrB(P + 9, Length(Nm));
  WrW(P + 10, HdrLen);
  WrW(P + 14, RId);
  For I := 1 To Length(Nm) Do WrW(P + HdrLen + (I - 1) * 2, Ord(Nm[I]));
End;

{ Attribut resident : valeur en FmVal (VLen octets) }
Procedure RRes(Typ : LongInt; Const Nm : String; VLen, Ix : LongInt);
Var VO, Len, P : LongInt;
Begin
  VO := Al8($18 + Length(Nm) * 2);
  Len := Al8(VO + VLen);
  RHdr(Typ, Nm, Len, False, $18);
  P := RBase + RPos;
  WrL(P + $10, VLen); WrW(P + $14, VO);
  WrB(P + $16, Ix);
  MoveMem(FmVal, P + VO, VLen);
  RPos := RPos + Len; Inc(RId);
End;

{ Attribut non resident a un run (Lcn < 0 : creux) ; tailles en octets
  (Hi : poids forts) }
Procedure RNonRes(Typ : LongInt; Const Nm : String; Lcn, Clus, AllocLo, AllocHi, SizeLo, SizeHi : LongInt);
Var RO, Len, P, Q, NL, NO, K : LongInt;
Begin
  RO := Al8($40 + Length(Nm) * 2);
  NL := FmSigBytes(Clus);
  If Lcn < 0 Then NO := 0 Else NO := FmSigBytes(Lcn);
  Len := Al8(RO + 1 + NL + NO + 1);
  RHdr(Typ, Nm, Len, True, $40);
  P := RBase + RPos;
  WrL(P + $18, Clus - 1);
  WrW(P + $20, RO);
  WrL(P + $28, AllocLo); WrL(P + $2C, AllocHi);
  WrL(P + $30, SizeLo); WrL(P + $34, SizeHi);
  WrL(P + $38, SizeLo); WrL(P + $3C, SizeHi);
  Q := P + RO;
  WrB(Q, NL Or (NO Shl 4));
  For K := 0 To NL - 1 Do WrB(Q + 1 + K, (Clus Shr (8 * K)) And $FF);
  For K := 0 To NO - 1 Do WrB(Q + 1 + NL + K, (Lcn Shr (8 * K)) And $FF);
  RPos := RPos + Len; Inc(RId);
End;

Procedure RDone;
Begin
  WrL(RBase + RPos, -1); WrL(RBase + RPos + 4, 0);
  WrL(RBase + $18, RPos + 8);
  WrW(RBase + $28, RId);
End;

{ $STANDARD_INFORMATION en FmVal ; longueur }
Function VSi(Fl, SecId : LongInt; Long : Boolean) : LongInt;
Var I : LongInt;
Begin
  FillMem(FmVal, 72, 0);
  For I := 0 To 3 Do PutFt(FmVal + I * 8);
  WrL(FmVal + $20, Fl);
  WrL(FmVal + $34, SecId);
  If Long Then VSi := 72 Else VSi := 48;
End;

{ $FILE_NAME (aussi cle d'index) en A ; longueur }
Function VFn(A, Parent, PSeq, AllocLo, SizeLo, Fl : LongInt; Const Nm : String; Ns : LongInt) : LongInt;
Var I : LongInt;
Begin
  FillMem(A, $42 + Length(Nm) * 2, 0);
  WrL(A, Parent); WrW(A + 6, PSeq);
  For I := 0 To 3 Do PutFt(A + 8 + I * 8);
  WrL(A + $28, AllocLo); WrL(A + $30, SizeLo);
  WrL(A + $38, Fl);
  WrB(A + $40, Length(Nm)); WrB(A + $41, Ns);
  For I := 1 To Length(Nm) Do WrW(A + $42 + (I - 1) * 2, Ord(Nm[I]));
  VFn := $42 + Length(Nm) * 2;
End;

{ ----- entrees des repertoires ----- }

Procedure KAdd(Rec, Seq, Parent, PSeq, AllocLo, SizeLo, Fl : LongInt; Const Nm : String);
Begin
  If KN > 23 Then Exit;
  KRec[KN] := Rec; KSeq[KN] := Seq; KPar[KN] := Parent; KPSeq[KN] := PSeq;
  KAll[KN] := AllocLo; KSiz[KN] := SizeLo; KFl[KN] := Fl; KNm[KN] := Nm;
  Inc(KN);
End;

{ Ordre $I30 : majuscules puis longueur puis casse exacte }
Function KLess(A, B : LongInt) : Boolean;
Var I, N, CA, CB : LongInt; R, Done : Boolean;
Begin
  R := False; Done := False;
  N := Min(Length(KNm[A]), Length(KNm[B]));
  I := 1;
  While (I <= N) And Not Done Do
  Begin
    CA := Upper[Ord(KNm[A][I])]; CB := Upper[Ord(KNm[B][I])];
    If CA <> CB Then
    Begin
      R := CA < CB;
      Done := True;
    End;
    Inc(I);
  End;
  If Not Done Then
  Begin
    If Length(KNm[A]) <> Length(KNm[B]) Then R := Length(KNm[A]) < Length(KNm[B])
    Else R := KNm[A] < KNm[B];
  End;
  KLess := R;
End;

{ Entrees triees de K* en Dst (avec l'entree de fin) ; longueur }
Function KPut(Dst : LongInt) : LongInt;
Var Ord0 : Array[0..23] Of LongInt; I, J, T, K, P, KL, L : LongInt;
Begin
  For I := 0 To KN - 1 Do Ord0[I] := I;
  For I := 1 To KN - 1 Do
  Begin
    J := I;
    While (J > 0) And KLess(Ord0[J], Ord0[J - 1]) Do
    Begin
      T := Ord0[J]; Ord0[J] := Ord0[J - 1]; Ord0[J - 1] := T;
      Dec(J);
    End;
  End;
  P := Dst;
  For I := 0 To KN - 1 Do
  Begin
    K := Ord0[I];
    KL := VFn(P + 16, KPar[K], KPSeq[K], KAll[K], KSiz[K], KFl[K], KNm[K], 3);
    L := Al8(16 + KL);
    WrL(P, KRec[K]); WrW(P + 4, 0); WrW(P + 6, KSeq[K]);
    WrW(P + 8, L); WrW(P + 10, KL); WrL(P + 12, 0);
    P := P + L;
  End;
  FillMem(P, 16, 0);
  WrW(P + 8, 16); WrL(P + 12, 2);
  KPut := P + 16 - Dst;
End;

{ $INDEX_ROOT d'un grand index (entree de fin -> bloc 0) en FmVal }
Function VBigRoot : LongInt;
Begin
  FillMem(FmVal, $38, 0);
  WrL(FmVal, AT_FILENAME); WrL(FmVal + 4, 1); WrL(FmVal + 8, 4096);
  WrB(FmVal + 12, 1);
  WrL(FmVal + $10, $10); WrL(FmVal + $14, $28); WrL(FmVal + $18, $28);
  WrB(FmVal + $1C, 1);
  WrW(FmVal + $28, 24); WrL(FmVal + $2C, 3); WrL(FmVal + $30, 0);
  VBigRoot := $38;
End;

{ Correctifs de secteurs du bloc B de Size octets (USN 1) }
Procedure Protect(B, Size : LongInt);
Var UO, I : LongInt;
Begin
  UO := B + RdW(B + 4);
  WrW(UO, 1);
  For I := 1 To Size Div 512 Do
  Begin
    WrW(UO + I * 2, RdW(B + I * 512 - 2));
    WrW(B + I * 512 - 2, 1);
  End;
End;

{ Bloc INDX (VCN 0) des entrees K* en FmIdx, ecrit au cluster Lcn }
Function WriteIndx(Lcn : LongInt) : Boolean;
Var L : LongInt;
Begin
  FillMem(FmIdx, 4096, 0);
  WrL(FmIdx, INDX_MAGIC);
  WrW(FmIdx + 4, $28); WrW(FmIdx + 6, 9);
  L := KPut(FmIdx + $40);
  WrL(FmIdx + $18, $28); WrL(FmIdx + $1C, $28 + L);
  WrL(FmIdx + $20, 4096 - $18);
  Protect(FmIdx, 4096);
  WriteIndx := FmWrite(Lcn * 8, 8, FmIdx);
End;

{ ----- donnees ----- }

Function FmAlloc(Clus : LongInt) : LongInt;
Begin
  FmAlloc := FmNext;
  FmNext := FmNext + Clus;
End;

{ Ecrire Clus clusters remplis de B a partir de Lcn }
Function FmFill(Lcn, Clus, B : LongInt) : Boolean;
Var N : LongInt; Ok : Boolean;
Begin
  FillMem(FmCopy, 32768, B);
  Ok := True;
  While Ok And (Clus > 0) Do
  Begin
    N := Min(Clus, 8);
    Ok := FmWrite(Lcn * 8, N * 8, FmCopy);
    Lcn := Lcn + N; Clus := Clus - N;
  End;
  FmFill := Ok;
End;

{ $AttrDef (2560 octets) en FmCopy }
Procedure GenAttrDef;
Var I, K, P, T, Fl, Mn, Mx : LongInt; Nm : String;
Begin
  FillMem(FmCopy, 4096, 0);
  For K := 0 To 14 Do
  Begin
    Case K Of
      0 : Begin Nm := '$STANDARD_INFORMATION'; T := $10; Fl := $40; Mn := 48; Mx := 72; End;
      1 : Begin Nm := '$ATTRIBUTE_LIST'; T := $20; Fl := $80; Mn := 0; Mx := -1; End;
      2 : Begin Nm := '$FILE_NAME'; T := $30; Fl := $42; Mn := 68; Mx := 578; End;
      3 : Begin Nm := '$OBJECT_ID'; T := $40; Fl := $40; Mn := 0; Mx := 256; End;
      4 : Begin Nm := '$SECURITY_DESCRIPTOR'; T := $50; Fl := $80; Mn := 0; Mx := -1; End;
      5 : Begin Nm := '$VOLUME_NAME'; T := $60; Fl := $40; Mn := 2; Mx := 256; End;
      6 : Begin Nm := '$VOLUME_INFORMATION'; T := $70; Fl := $40; Mn := 12; Mx := 12; End;
      7 : Begin Nm := '$DATA'; T := $80; Fl := 0; Mn := 0; Mx := -1; End;
      8 : Begin Nm := '$INDEX_ROOT'; T := $90; Fl := $40; Mn := 0; Mx := -1; End;
      9 : Begin Nm := '$INDEX_ALLOCATION'; T := $A0; Fl := $80; Mn := 0; Mx := -1; End;
      10 : Begin Nm := '$BITMAP'; T := $B0; Fl := $80; Mn := 0; Mx := -1; End;
      11 : Begin Nm := '$REPARSE_POINT'; T := $C0; Fl := $80; Mn := 0; Mx := 16384; End;
      12 : Begin Nm := '$EA_INFORMATION'; T := $D0; Fl := $40; Mn := 8; Mx := 8; End;
      13 : Begin Nm := '$EA'; T := $E0; Fl := 0; Mn := 0; Mx := 65536; End;
    Else
      Begin Nm := '$LOGGED_UTILITY_STREAM'; T := $100; Fl := $80; Mn := 0; Mx := 65536; End;
    End;
    P := FmCopy + K * 160;
    For I := 1 To Length(Nm) Do WrW(P + (I - 1) * 2, Ord(Nm[I]));
    WrL(P + 128, T); WrL(P + 140, Fl);
    WrL(P + 144, Mn); WrL(P + 152, Mx);
    If Mx = -1 Then WrL(P + 156, -1);
  End;
End;

{ $UpCase : 128 Ko, ecrits par blocs de 32 Ko (16384 caracteres) }
Function WriteUpCase(Lcn : LongInt) : Boolean;
Var B, I, R, K, C0, C, X : LongInt; Ok : Boolean;
Begin
  Ok := True;
  B := 0;
  While Ok And (B < 4) Do
  Begin
    C0 := B * 16384;
    For I := 0 To 16383 Do WrW(FmCopy + I * 2, C0 + I);
    For R := 0 To 133 Do
      For K := 0 To FmUpRuns[R * 4 + 1] - 1 Do
      Begin
        C := FmUpRuns[R * 4] + K * FmUpRuns[R * 4 + 3];
        If (C >= C0) And (C < C0 + 16384) Then
        Begin
          X := (C + FmUpRuns[R * 4 + 2]) And $FFFF;
          WrW(FmCopy + (C - C0) * 2, X);
        End;
      End;
    Ok := FmWrite((Lcn + B * 8) * 8, 64, FmCopy);
    Inc(B);
  End;
  WriteUpCase := Ok;
End;

{ $Bitmap : clusters 0..FmNext-1, $MFTMirr et ceux au-dela du volume }
Function WriteNtBitmap : Boolean;
Var Ch, I, C, N, X : LongInt; Ok : Boolean;
Begin
  Ok := True;
  Ch := 0;
  While Ok And (Ch < (FmBmpN + 7) Div 8) Do
  Begin
    FillMem(FmCopy, 32768, 0);
    For I := 0 To 32767 Do
    Begin
      C := Ch * 262144 + I * 8;                  { 32 Ko = 262144 bits }
      If C + 8 <= FmNext Then X := $FF
      Else If C >= FmC Then X := $FF
      Else
      Begin
        X := 0;
        For N := 0 To 7 Do
          If (C + N < FmNext) Or (C + N = FmMirr) Or (C + N >= FmC) Then X := X Or (1 Shl N);
      End;
      If (C <= FmMirr) And (FmMirr < C + 8) Then X := X Or (1 Shl (FmMirr - C));
      WrB(FmCopy + I, X);
    End;
    N := Min(8, FmBmpN - Ch * 8);
    Ok := FmWrite((FmBmpL + Ch * 8) * 8, N * 8, FmCopy);
    Inc(Ch);
  End;
  WriteNtBitmap := Ok;
End;

{ Enregistrement d'un fichier systeme de la racine (parent 5) }
Procedure SysRec(N, Seq : LongInt; Const Nm : String; Fl, SecId, Flags, AllocLo, SizeLo : LongInt);
Begin
  RInit(N, Seq, Flags, 1);
  RRes(AT_STDINFO, '', VSi(Fl, SecId, True), 0);
  If (Flags And 2) <> 0 Then Fl := Fl Or FA_DIR;
  RRes(AT_FILENAME, '', VFn(FmVal, 5, 5, AllocLo, SizeLo, Fl, Nm, 3), 1);
  KAdd(N, Seq, 5, 5, AllocLo, SizeLo, Fl, Nm);
End;


Function NtfsFormatVol(V : LongInt; Lbl : String) : LongInt;
Var I, K, Ln, N, BadLo, BadHi, Hidden, Spt, Heads, Bytes : LongInt; Ok : Boolean; Tx : String;
Begin
  NtfsFormatVol := ERROR_INVALID_PARAMETER;
  FmV := V;
  FmTot := Vols[V].TotSec;
  FmC := (FmTot - 1) Div 8;
  If FmC < 512 Then Exit;
  NtfsFormatVol := ERROR_NOT_ENOUGH_MEMORY;
  FmMft := HAlloc(65536);
  FmVal := HAlloc(4096);
  FmCopy := HAlloc(32768);
  FmIdx := HAlloc(4096);
  Ok := (FmMft <> 0) And (FmVal <> 0) And (FmCopy <> 0) And (FmIdx <> 0);
  If Ok Then
  Begin
    NtfsFormatVol := ERROR_WRITE_FAULT;
    CacheDropVol(V);
    { ancien secteur d'amorce : secteurs caches et geometrie }
    Hidden := 0; Spt := 63; Heads := 16;
    If DevIO(V, DVIO_OPREAD, 0, 1, FmIdx) = NO_ERROR Then
      If (RdW(FmIdx + 11) = 512) And (RdW(FmIdx + 510) = $AA55) Then
      Begin
        Hidden := RdL(FmIdx + $1C);
        If (RdW(FmIdx + $18) > 0) And (RdW(FmIdx + $18) <= 63) Then Spt := RdW(FmIdx + $18);
        If (RdW(FmIdx + $1A) > 0) And (RdW(FmIdx + $1A) <= 255) Then Heads := RdW(FmIdx + $1A);
      End;
    If Vols[V].PVpfsi <> 0 Then
    Begin
      If (RdL(Vols[V].PVpfsi + 16) > 0) And (RdL(Vols[V].PVpfsi + 16) <= 63) Then
        Spt := RdL(Vols[V].PVpfsi + 16);
      If (RdL(Vols[V].PVpfsi + 20) > 0) And (RdL(Vols[V].PVpfsi + 20) <= 255) Then
        Heads := RdL(Vols[V].PVpfsi + 20);
    End;
    UnixToFt(NowUnix, LongInt(@FmFt));
    { mise en page }
    FmNext := 2;
    FmMftL := FmAlloc(16); FmMBmpL := FmAlloc(1);
    Bytes := FmTot Div 2;                         { Ko }
    If Bytes < 2048 Then FmLogN := 64             { 256 Ko }
    Else If Bytes < 3907 Then FmLogN := 128       { 512 Ko }
    Else If Bytes <= 204800 Then FmLogN := 512    { 2 Mo }
    Else
    Begin
      FmLogN := FmTot Div 1600;                   { 1/200 du volume }
      If FmLogN > 16384 Then FmLogN := 16384;     { 64 Mo }
    End;
    FmLogL := FmAlloc(FmLogN);
    FmAdL := FmAlloc(1); FmUpL := FmAlloc(32);
    FmSdsN := (262144 + 256 + 4095) Div 4096; FmSdsL := FmAlloc(FmSdsN);
    FmBmpLen := ((FmC + 7) Div 8 + 7) And Not 7;
    FmBmpN := (FmBmpLen + 4095) Div 4096; FmBmpL := FmAlloc(FmBmpN);
    FmRootIx := FmAlloc(1);
    FmMirr := FmC Div 2;
    If FmNext >= FmMirr Then
    Begin
      Ok := False;
      NtfsFormatVol := ERROR_INVALID_PARAMETER;
    End;
  End;
  { donnees fixes }
  If Ok Then Ok := FmFill(FmLogL, FmLogN, $FF);
  If Ok Then
  Begin
    GenAttrDef;
    Ok := FmWrite(FmAdL * 8, 8, FmCopy);
  End;
  If Ok Then Ok := WriteUpCase(FmUpL);
  If Ok Then Ok := FmFill(FmSdsL, FmSdsN, 0);
  If Ok Then
  Begin
    { $SDS : descripteurs, puis leur copie 256 Ko plus loin }
    FillMem(FmCopy, 512, 0);
    For I := 0 To 255 Do WrB(FmCopy + I, FmSds[I]);
    Ok := FmWrite(FmSdsL * 8, 1, FmCopy);
    If Ok Then Ok := FmWrite((FmSdsL + 64) * 8, 1, FmCopy);
  End;
  If Ok Then
  Begin
    { index de $Extend : $ObjId, $Quota, $Reparse (petit index), prepare
      en FmCopy avant la liste de la racine }
    KN := 0;
    KAdd(25, 1, 11, 11, 0, 0, $20000026, '$ObjId');
    KAdd(24, 1, 11, 11, 0, 0, $20000026, '$Quota');
    KAdd(26, 1, 11, 11, 0, 0, $20000026, '$Reparse');
    FillMem(FmCopy, 4096, 0);
    WrL(FmCopy, AT_FILENAME); WrL(FmCopy + 4, 1); WrL(FmCopy + 8, 4096);
    WrB(FmCopy + 12, 1);
    Ln := KPut(FmCopy + $20);
    WrL(FmCopy + $10, $10); WrL(FmCopy + $14, $10 + Ln);
    WrL(FmCopy + $18, $10 + Ln); WrB(FmCopy + $1C, 0);
    K := $20 + Ln;
    KN := 0;
    SysRec(0, 1, '$MFT', 6, $100, 1, 65536, 65536);
    RNonRes(AT_DATA, '', FmMftL, 16, 65536, 0, 65536, 0);
    RNonRes(AT_BITMAP, '', FmMBmpL, 1, 4096, 0, 8, 0);
    RDone;
    SysRec(1, 1, '$MFTMirr', 6, $100, 1, 4096, 4096);
    RNonRes(AT_DATA, '', FmMirr, 1, 4096, 0, 4096, 0);
    RDone;
    SysRec(2, 2, '$LogFile', 6, $100, 1, FmLogN * 4096, FmLogN * 4096);
    RNonRes(AT_DATA, '', FmLogL, FmLogN, FmLogN * 4096, 0, FmLogN * 4096, 0);
    RDone;
    SysRec(3, 3, '$Volume', 6, $100, 1, 0, 0);
    Tx := Copy(Lbl, 1, 32);
    FillMem(FmVal, 64, 0);
    PutUName(FmVal, Tx);
    RRes(AT_VOLNAME, '', Length(Tx) * 2, 0);
    FillMem(FmVal, 12, 0);
    WrB(FmVal + 8, 3); WrB(FmVal + 9, 1);
    RRes(AT_VOLINFO, '', 12, 0);
    RRes(AT_DATA, '', 0, 0);
    RDone;
    SysRec(4, 4, '$AttrDef', 6, $100, 1, 4096, 2560);
    RNonRes(AT_DATA, '', FmAdL, 1, 4096, 0, 2560, 0);
    RDone;
    SysRec(6, 6, '$Bitmap', 6, $100, 1, FmBmpN * 4096, FmBmpLen);
    RNonRes(AT_DATA, '', FmBmpL, FmBmpN, FmBmpN * 4096, 0, FmBmpLen, 0);
    RDone;
    SysRec(7, 7, '$Boot', 6, $100, 1, 8192, 8192);
    RNonRes(AT_DATA, '', 0, 2, 8192, 0, 8192, 0);
    RDone;
    SysRec(8, 8, '$BadClus', 6, $100, 1, 0, 0);
    RRes(AT_DATA, '', 0, 0);
    BadLo := FmC Shl 12; BadHi := FmC Shr 20;
    RNonRes(AT_DATA, '$Bad', -1, FmC, BadLo, BadHi, BadLo, BadHi);
    RDone;
    SysRec(9, 9, '$Secure', $20000006, $101, 9, 0, 0);
    RNonRes(AT_DATA, '$SDS', FmSdsL, FmSdsN, FmSdsN * 4096, 0, 262144 + 256, 0);
    For I := 0 To 143 Do WrB(FmVal + I, FmSdh[I]);
    RRes(AT_IDXROOT, '$SDH', 144, 0);
    For I := 0 To 127 Do WrB(FmVal + I, FmSii[I]);
    RRes(AT_IDXROOT, '$SII', 128, 0);
    RDone;
    SysRec(10, 10, '$UpCase', 6, $100, 1, 131072, 131072);
    RNonRes(AT_DATA, '', FmUpL, 32, 131072, 0, 131072, 0);
    RDone;
    SysRec(11, 11, '$Extend', 6, $101, 3, 0, 0);
    MoveMem(FmCopy, FmVal, K);
    RRes(AT_IDXROOT, '$I30', K, 0);
    RDone;
    For N := 12 To 15 Do
    Begin
      RInit(N, N, 1, 0);
      RRes(AT_STDINFO, '', VSi(6, $100, True), 0);
      RRes(AT_DATA, '', 0, 0);
      RDone;
    End;
    For N := 16 To 23 Do
    Begin
      RInit(N, N, 0, 0);
      RRes(AT_STDINFO, '', VSi(0, 0, False), 0);
      RDone;
    End;
    { fichiers de $Extend }
    For N := 24 To 26 Do
    Begin
      RInit(N, 1, 13, 1);
      RRes(AT_STDINFO, '', VSi($20000026, $101, True), 0);
      If N = 24 Then Ln := VFn(FmVal, 11, 11, 0, 0, $20000026, '$Quota', 3)
      Else If N = 25 Then Ln := VFn(FmVal, 11, 11, 0, 0, $20000026, '$ObjId', 3)
      Else Ln := VFn(FmVal, 11, 11, 0, 0, $20000026, '$Reparse', 3);
      RRes(AT_FILENAME, '', Ln, 1);
      If N = 24 Then
      Begin
        For I := 0 To 87 Do WrB(FmVal + I, FmQo[I]);
        RRes(AT_IDXROOT, '$O', 88, 0);
        For I := 0 To 207 Do WrB(FmVal + I, FmQq[I]);
        RRes(AT_IDXROOT, '$Q', 208, 0);
      End
      Else
      Begin
        For I := 0 To 47 Do WrB(FmVal + I, FmEmptyIx[I]);
        If N = 25 Then RRes(AT_IDXROOT, '$O', 48, 0) Else RRes(AT_IDXROOT, '$R', 48, 0);
      End;
      RDone;
    End;
    { racine (5) : '.' et les fichiers systeme }
    KAdd(5, 5, 5, 5, 0, 0, $10000026, '.');
    Ok := WriteIndx(FmRootIx);
  End;
  If Ok Then
  Begin
    RInit(5, 5, 3, 1);
    RRes(AT_STDINFO, '', VSi($26, $101, True), 0);
    RRes(AT_FILENAME, '', VFn(FmVal, 5, 5, 0, 0, $10000026, '.', 3), 1);
    RRes(AT_IDXROOT, '$I30', VBigRoot, 0);
    RNonRes(AT_IDXALLOC, '$I30', FmRootIx, 1, 4096, 0, 4096, 0);
    FillMem(FmVal, 8, 0);
    WrB(FmVal, 1);
    RRes(AT_BITMAP, '$I30', 8, 0);
    RDone;
    { enregistrements libres }
    For N := 27 To 63 Do
    Begin
      RInit(N, 1, 0, 0);
      RDone;
    End;
    { correctifs et ecriture : MFT (64 Ko) et miroir (4 enregistrements) }
    For N := 0 To 63 Do Protect(FmMft + N * 1024, 1024);
    Ok := FmWrite(FmMftL * 8, 128, FmMft);
    If Ok Then Ok := FmWrite(FmMirr * 8, 8, FmMft);
  End;
  If Ok Then
  Begin
    { bitmap de la MFT : 0-15, 24-26 }
    FillMem(FmCopy, 4096, 0);
    For N := 0 To 26 Do
      If (N < 16) Or (N >= 24) Then
        WrB(FmCopy + N Shr 3, RdB(FmCopy + N Shr 3) Or (1 Shl (N And 7)));
    Ok := FmWrite(FmMBmpL * 8, 8, FmCopy);
  End;
  If Ok Then Ok := WriteNtBitmap;
  If Ok Then
  Begin
    { secteur d'amorce (sans programme d'amorcage : INT 18h), secteurs
      1-15 vides, et copie au dernier secteur }
    FillMem(FmCopy, 8192, 0);
    WrB(FmCopy, $EB); WrB(FmCopy + 1, $52); WrB(FmCopy + 2, $90);
    Tx := 'NTFS    ';
    For I := 1 To 8 Do WrB(FmCopy + 2 + I, Ord(Tx[I]));
    WrW(FmCopy + 11, 512); WrB(FmCopy + 13, 8);
    WrB(FmCopy + $15, $F8);
    WrW(FmCopy + $18, Spt); WrW(FmCopy + $1A, Heads);
    WrL(FmCopy + $1C, Hidden);
    WrB(FmCopy + $24, $80); WrB(FmCopy + $26, $80);
    WrL(FmCopy + $28, FmTot - 1);
    WrL(FmCopy + $30, FmMftL); WrL(FmCopy + $38, FmMirr);
    WrB(FmCopy + $40, $F6); WrB(FmCopy + $44, 1);
    WrL(FmCopy + $48, FmFt[0] Xor NowUnix);
    WrL(FmCopy + $4C, FmFt[1] Xor $5095);
    { programme : CD 18 (INT 18h : pas de systeme) puis boucle }
    WrB(FmCopy + $54, $CD); WrB(FmCopy + $55, $18);
    WrB(FmCopy + $56, $EB); WrB(FmCopy + $57, $FE);
    WrW(FmCopy + 510, $AA55);
    Ok := FmWrite(0, 16, FmCopy);
    If Ok Then Ok := FmWrite(FmTot - 1, 1, FmCopy);
  End;
  If Ok Then NtfsFormatVol := NO_ERROR;
  HFree(FmMft); HFree(FmVal); HFree(FmCopy); HFree(FmIdx);
  FmMft := 0; FmVal := 0; FmCopy := 0; FmIdx := 0;
  CacheDropVol(V);
End;

{ ----- disquettes ----- }

{ Formats de disquette : 0 360 Ko, 1 720 Ko, 2 1,2 Mo, 3 1,44 Mo, 4 2,88 Mo }
Const
  FlCyl   : Array[0..4] Of LongInt = (40, 80, 80, 80, 80);
  FlSpt   : Array[0..4] Of LongInt = (9, 9, 15, 18, 36);
  FlMedia : Array[0..4] Of LongInt = ($FD, $F9, $F9, $F0, $F0);
  FlSpc   : Array[0..4] Of LongInt = (2, 2, 1, 1, 2);
  FlRoot  : Array[0..4] Of LongInt = (112, 112, 224, 224, 240);
  FlFat   : Array[0..4] Of LongInt = (2, 3, 7, 9, 9);
  FlRate  : Array[0..4] Of LongInt = (2, 2, 0, 0, 3);   { 250, 250, 500, 500 kbit/s, 1 Mbit/s }
  FlKb    : Array[0..4] Of LongInt = (360, 720, 1200, 1440, 2880);

{ Format choisi d'apres la taille en Ko (-1 : inconnue) }
Function FloppyKind(Kb : LongInt) : LongInt;
Var I : LongInt;
Begin
  FloppyKind := -1;
  For I := 0 To 4 Do
    If FlKb[I] = Kb Then FloppyKind := I;
End;

{ Formats que le lecteur accepte, d'apres le type du CMOS (1 360 Ko,
  2 1,2 Mo, 3 720 Ko, 4 1,44 Mo, 5 et 6 2,88 Mo) }
Function FloppyAllowed(CmosType, Kind : LongInt) : Boolean;
Begin
  Case CmosType Of
    1 : FloppyAllowed := Kind = 0;
    2 : FloppyAllowed := (Kind = 0) Or (Kind = 2);
    3 : FloppyAllowed := Kind = 1;
    4 : FloppyAllowed := (Kind = 1) Or (Kind = 3);
    5, 6 : FloppyAllowed := (Kind = 1) Or (Kind = 3) Or (Kind = 4);
  Else
    FloppyAllowed := False;
  End;
End;

{ Preparer le moteur pour une disquette du format Kind (Mode 1 lecteur
  A:, 2 fichier image deja ouvert) }
Procedure EngFloppy(Mode, Kind : LongInt);
Begin
  EngMode := Mode;
  EngDisk := -1;
  EngStart := 0;
  EngCyl := FlCyl[Kind]; EngSpt := FlSpt[Kind]; EngHeads := 2;
  EngRate := FlRate[Kind];
  EngTot := EngCyl * EngHeads * EngSpt;
End;

{ Formatage physique (pistes) puis lecture de controle de chaque piste ;
  rend 0, 19 (disquette protegee en ecriture) ou 29/30 }
Function FloppyTracks(Verify : Boolean) : LongInt;
Var C, H, R : LongInt; P : Pointer;
Begin
  R := 0;
  GetMem(P, 36 * 512);
  EngDone := 0;
  EngWork := EngTot;
  C := 0;
  While (R = 0) And (C < EngCyl) Do
  Begin
    H := 0;
    While (R = 0) And (H < EngHeads) Do
    Begin
      If EngStop Then R := ERROR_INTERRUPT
      Else
      Begin
        EngPar[0] := C; EngPar[1] := H; EngPar[2] := $F6;
        EngPar[3] := EngSpt; EngPar[4] := EngHeads; EngPar[5] := EngRate;
        R := KDisk(20, 3, LongInt(@EngPar));
        If (R = 0) And Verify Then
        Begin
          EngPar[0] := (C * EngHeads + H) * EngSpt; EngPar[1] := EngSpt; EngPar[2] := LongInt(P);
          EngPar[3] := EngSpt; EngPar[4] := EngHeads; EngPar[5] := EngRate;
          R := KDisk(20, 1, LongInt(@EngPar));
        End;
        If (R = 0) And (EngMapMark > 0) Then EngTouch((C * EngHeads + H) * EngSpt, EngSpt, EngMapMark);
        EngDone := EngDone + EngSpt;
        EngYield;
      End;
      Inc(H);
    End;
    Inc(C);
  End;
  FreeMem(P, 36 * 512);
  FloppyTracks := R;
End;

{ Systeme de fichiers FAT12 d'une disquette (format Kind) }
Function FloppyFormatVol(Kind : LongInt; Lbl : String) : LongInt;
Var A, I, R, Ser, Sys : LongInt; U : String;
Begin
  If FmBuf = 0 Then FmBuf := HAlloc(32768);
  A := FmBuf;
  Sys := 1 + 2 * FlFat[Kind] + FlRoot[Kind] Div 16;
  EngDone := 0;
  EngWork := Sys;
  { secteurs systeme a zero }
  FillB(A, 32768, 0);
  R := DevIO(0, DVIO_OPWRITE, 0, Sys, A);
  If R <> NO_ERROR Then
  Begin
    FloppyFormatVol := R;
    Exit;
  End;
  { secteur d'amorce : BPB de la disquette, message si on l'amorce }
  FillB(A, 512, 0);
  WrB(A, $EB); WrB(A + 1, $3C); WrB(A + 2, $90);
  For I := 0 To 7 Do WrB(A + 3 + I, Ord('OS2-ZERO'[I + 1]));
  WrW(A + 11, 512);
  WrB(A + 13, FlSpc[Kind]);
  WrW(A + 14, 1);
  WrB(A + 16, 2);
  WrW(A + 17, FlRoot[Kind]);
  WrW(A + 19, EngTot);
  WrB(A + 21, FlMedia[Kind]);
  WrW(A + 22, FlFat[Kind]);
  WrW(A + 24, EngSpt);
  WrW(A + 26, EngHeads);
  WrB(A + 36, 0);
  WrB(A + 38, $29);
  Ser := NowUnix Xor (EngTot Shl 9) Xor $4F53325A;
  WrL(A + 39, Ser);
  U := UpStr(Copy(Trim(Lbl), 1, 11));
  FillB(A + 43, 11, 32);
  If U = '' Then PutAscii(A + 43, 'NO NAME') Else PutAscii(A + 43, U);
  PutAscii(A + 54, 'FAT12   ');
  { code : afficher un message, attendre une touche, redemarrer }
  PutAscii(A + $3E, #$FA#$31#$C0#$8E#$D8#$8E#$D0#$BC#$00#$7C#$FB#$BE#$62#$7C#$AC#$0A#$C0#$74#$09#$B4#$0E#$BB#$07#$00#$CD#$10#$EB#$F2#$31#$C0#$CD#$16#$CD#$19);
  PutAscii(A + $62, 'Disquette non amorcable (OS2-Zero).');
  WrB(A + $62 + 35, 13); WrB(A + $62 + 36, 10);
  PutAscii(A + $62 + 37, 'Changez de disquette et appuyez sur une touche.');
  WrB(A + $62 + 84, 13); WrB(A + $62 + 85, 10);
  WrW(A + 510, $AA55);
  R := DevIO(0, DVIO_OPWRITE, 0, 1, A);
  { debut des deux FAT }
  If R = NO_ERROR Then
  Begin
    FillB(A, 512, 0);
    WrB(A, FlMedia[Kind]); WrB(A + 1, $FF); WrB(A + 2, $FF);
    R := DevIO(0, DVIO_OPWRITE, 1, 1, A);
    If R = NO_ERROR Then R := DevIO(0, DVIO_OPWRITE, 1 + FlFat[Kind], 1, A);
  End;
  { nom de volume dans la racine }
  If (R = NO_ERROR) And (U <> '') Then
  Begin
    FillB(A, 512, 0);
    FillB(A, 11, 32);
    PutAscii(A, U);
    WrB(A + 11, ATTR_LABEL);
    I := UnixToDos(NowUnix);
    WrW(A + 22, I And $FFFF);
    WrW(A + 24, (I Shr 16) And $FFFF);
    R := DevIO(0, DVIO_OPWRITE, 1 + 2 * FlFat[Kind], 1, A);
  End;
  EngFsName := 'FAT12';
  FloppyFormatVol := R;
End;

{ ----- disques ----- }

{ Ecrire des zeros sur tout le volume (formatage complet) ; avec Verify,
  chaque bloc est relu ; les blocs illisibles sont comptes dans EngBad }
Function EngWipe(Verify : Boolean) : LongInt;
Var P, Q : Pointer; S, K, R, I : LongInt;
Begin
  GetMem(P, 32768);
  GetMem(Q, 32768);
  FillB(LongInt(P), 32768, 0);
  R := NO_ERROR;
  EngDone := 0;
  EngWork := EngTot;
  If Verify Then EngWork := EngTot * 2;
  S := 0;
  While (R = NO_ERROR) And (S < EngTot) Do
  Begin
    K := EngTot - S;
    If K > 64 Then K := 64;
    R := EngIO(True, S, K, LongInt(P));
    If (R = NO_ERROR) And Verify Then
      If EngIO(False, S, K, LongInt(Q)) <> NO_ERROR Then
      Begin
        If EngStop Then R := ERROR_INTERRUPT
        Else
          For I := 0 To K - 1 Do
            If EngIO(False, S + I, 1, LongInt(Q)) <> NO_ERROR Then
            Begin
              Inc(EngBad);
              EngTouch(S + I, 1, 255);
            End;
      End;
    If (R <> NO_ERROR) And (R <> ERROR_INTERRUPT) And Verify Then
    Begin
      { bloc qu'on ne peut pas ecrire : secteurs defectueux }
      EngBad := EngBad + K;
      EngTouch(S, K, 255);
      R := NO_ERROR;
      EngDone := EngDone + K;
    End;
    S := S + K;
  End;
  FreeMem(P, 32768);
  FreeMem(Q, 32768);
  EngWipe := R;
End;

{ Lire tout le volume (verification de surface apres un formatage
  rapide) ; les secteurs illisibles sont comptes dans EngBad }
Function EngVerify : LongInt;
Var P : Pointer; S, K, R, I : LongInt;
Begin
  GetMem(P, 32768);
  R := NO_ERROR;
  EngDone := 0;
  EngWork := EngTot;
  S := 0;
  While (R = NO_ERROR) And (S < EngTot) Do
  Begin
    K := EngTot - S;
    If K > 64 Then K := 64;
    If EngIO(False, S, K, LongInt(P)) <> NO_ERROR Then
    Begin
      If EngStop Then R := ERROR_INTERRUPT
      Else
        For I := 0 To K - 1 Do
          If EngIO(False, S + I, 1, LongInt(P)) <> NO_ERROR Then
          Begin
            Inc(EngBad);
            EngTouch(S + I, 1, 255);
          End;
    End;
    S := S + K;
  End;
  FreeMem(P, 32768);
  EngVerify := R;
End;

{ Type de partition (MBR) du systeme de fichiers ecrit }
Function EngPartType : LongInt;
Begin
  If EngFsName = 'FAT12' Then EngPartType := $01
  Else If EngFsName = 'FAT16' Then
  Begin
    If EngTot < 65536 Then EngPartType := $04 Else EngPartType := $06;
  End
  Else If EngFsName = 'FAT32' Then EngPartType := $0C
  Else EngPartType := $07;
End;

{ Mettre a jour le type de la partition dans la table du MBR (partitions
  principales seulement) ; rend True si l'entree a ete trouvee }
Function EngSetPartType : Boolean;
Var B : Array[0..511] Of Byte; I, E, T : LongInt;
Begin
  EngSetPartType := False;
  { volume sans table de partitions (debut au secteur 0) : le secteur 0
    est son propre secteur d'amorce, pas un MBR }
  If (EngMode <> 0) Or (EngStart = 0) Then Exit;
  EngPar[0] := 0; EngPar[1] := 1; EngPar[2] := LongInt(@B);
  If KDisk(2, EngDisk, LongInt(@EngPar)) <> 0 Then Exit;
  If (B[510] <> $55) Or (B[511] <> $AA) Then Exit;
  T := EngPartType;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    If (B[E + 4] <> 0) And (B[E + 4] <> $EE) And (B[E + 4] <> $05) And (B[E + 4] <> $0F) And
       (RdL(LongInt(@B) + E + 8) = EngStart) Then
    Begin
      If B[E + 4] <> T Then
      Begin
        B[E + 4] := T;
        EngPar[0] := 0; EngPar[1] := 1; EngPar[2] := LongInt(@B);
        If KDisk(3, EngDisk, LongInt(@EngPar)) <> 0 Then Exit;
      End;
      EngSetPartType := True;
    End;
  End;
End;

{ Ecrire le systeme de fichiers Fs (HPFS, NTFS, FAT, FAT12, FAT16, FAT32)
  sur le volume prepare (EngMode, EngDisk, EngStart, EngTot) ; rend un
  code d'erreur ; EngFsName dit ce qui a ete ecrit }
Function EngFormat(Fs, Lbl : String) : LongInt;
Var R, A : LongInt;
Begin
  If Upper[97] <> 65 Then InitUpper;
  If FmBuf = 0 Then FmBuf := HAlloc(32768);
  FillB(LongInt(@Vols[0]), SizeOf(TFmtVol), 0);
  Vols[0].TotSec := EngTot;
  Fs := UpStr(Fs);
  EngDone := 0;
  EngWork := 1;
  EngFsName := Fs;
  If Fs = 'HPFS' Then
  Begin
    EngWork := 64 + EngTot Div BAND_SECS * 4;
    R := HpfsFormatVol(0, Lbl);
  End
  Else If Fs = 'NTFS' Then
  Begin
    EngWork := 2560 + EngTot Div 4096;
    If EngTot Div 2 > 204800 Then EngWork := EngWork + EngTot Div 200
    Else EngWork := EngWork + 4096;
    R := NtfsFormatVol(0, Copy(Lbl, 1, 32));
  End
  Else If (Fs = 'FAT') Or (Fs = 'FAT12') Or (Fs = 'FAT16') Or (Fs = 'FAT32') Then
  Begin
    EngWork := 64 + EngTot Div 256;
    R := FatFormatVol(0, Lbl, EngStart);
    { type reellement ecrit (d'apres la taille) }
    If R = NO_ERROR Then
    Begin
      A := FmBuf;
      If DevIO(0, DVIO_OPREAD, 0, 1, A) = NO_ERROR Then
      Begin
        If RdW(A + 22) = 0 Then EngFsName := 'FAT32'
        Else If RdB(A + 58) = Ord('6') Then EngFsName := 'FAT16'
        Else EngFsName := 'FAT12';
      End;
    End;
  End
  Else
    R := ERROR_INVALID_PARAMETER;
  EngFormat := R;
End;


{ ==================================================================== }
{ Cibles du formatage                                                  }
{ ==================================================================== }

Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

Const
  TK_FLOPPY = 1;   { disquette A: }
  TK_PART   = 2;   { partition principale (ou volume sans table, au secteur 0) }
  TK_FREE   = 3;   { espace libre d'un disque : une partition y sera creee }
  TK_WHOLE  = 4;   { disque sans table de partitions : nouveau MBR }
  TK_RAM    = 5;   { disque virtuel }
  MaxTgt   = 48;
  MaxDsk   = 8;
  MaxSeg   = 12;
  SEG_FREE    = -1;
  SEG_UNKNOWN = -2;
  { carte de la surface }
  MapW = 44; MapH = 8; MapCells = 352;

Type
  TBA = Array[0..65535] Of Byte;
  PBytes = ^TBA;
  TTarget = Record
    Kind, Disk, Start, Count, Letter, Slot, PType : LongInt;
    Fs   : String[8];     { systeme de fichiers actuel ('' : inconnu) }
    Lbl  : String[32];    { nom de volume actuel }
    Prot : Boolean;       { unite du systeme en service : protegee }
  End;
  { disque et ses segments, pour l'apercu }
  TDiskInf = Record
    Num, Secs, Base, NSeg : LongInt;
    Model : String[40];
    SStart, SCount, SType, SLetter : Array[0..MaxSeg - 1] Of LongInt;
    SFs : Array[0..MaxSeg - 1] Of String[8];
  End;

Var
  Tgt     : Array[0..MaxTgt - 1] Of TTarget;
  NTgt    : LongInt;
  Dsk     : Array[0..MaxDsk - 1] Of TDiskInf;
  NDsk    : LongInt;
  CmosT   : LongInt;
  HdBootF : Boolean;
  MbrB    : Array[0..511] Of Byte;
  ProbeB  : Array[0..511] Of Byte;
  DkPar   : Array[0..7] Of LongInt;
  FlOpt   : Array[0..2] Of LongInt;   { formats de disquette du lecteur }
  FlOptN  : LongInt;
  { travail en cours (fil d'execution) }
  WState  : LongInt;     { 0 rien, 1 en cours, 2 termine, 3 echec }
  WStep   : LongInt;     { etape en cours }
  WRc     : LongInt;     { code d'erreur }
  StepSt  : Array[0..5] Of LongInt;  { 0 a faire, 1 faite, 2 erreur, 3 sautee, 4 absente }
  WW      : Array[0..5] Of Double;   { poids des etapes (progression) }
  WDoneW  : Double;
  WStepMs : LongInt;
  WT      : TTarget;
  WFs     : String[8];
  WLbl    : String[32];
  WQuick, WVerify : Boolean;
  WFlKind : LongInt;
  WLetter : LongInt;
  WFsPar  : Array[0..3] Of LongInt;
  WFsZ, WLblZ : Array[0..39] Of Byte;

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

Function Pad(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  Pad := S;
End;

Function Shorten(S : String; Max : LongInt) : String;
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max - 3) + '...';
  Shorten := S;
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

{ Genre du disque d'apres ses ports (KrnDiskCtl 1) }
Function BusName(Base : LongInt) : String;
Begin
  If Base >= $20000 Then BusName := TL('vu par le BIOS (cl'#130' USB)', 'BIOS disk (USB key)')
  Else If Base >= $10000 Then BusName := 'SATA'
  Else BusName := 'IDE';
End;

{ Systeme de fichiers d'apres le secteur d'amorce du volume }
Function ProbeFs(D, St : LongInt) : String;
Var S : String; I : LongInt;
Begin
  ProbeFs := '';
  DkPar[0] := St; DkPar[1] := 1; DkPar[2] := LongInt(@ProbeB);
  If KDisk(2, D, LongInt(@DkPar)) <> 0 Then Exit;
  If (ProbeB[510] <> $55) Or (ProbeB[511] <> $AA) Then Exit;
  S := '';
  For I := 3 To 6 Do S := S + Chr(ProbeB[I]);
  If S = 'NTFS' Then
  Begin
    ProbeFs := 'NTFS';
    Exit;
  End;
  S := '';
  For I := 54 To 57 Do S := S + Chr(ProbeB[I]);
  If S = 'HPFS' Then
  Begin
    ProbeFs := 'HPFS';
    Exit;
  End;
  If S = 'FAT1' Then
  Begin
    If ProbeB[58] = Ord('6') Then ProbeFs := 'FAT16' Else ProbeFs := 'FAT12';
    Exit;
  End;
  S := '';
  For I := 82 To 86 Do S := S + Chr(ProbeB[I]);
  If S = 'FAT32' Then ProbeFs := 'FAT32';
End;

{ Pilote (FSD) de l'unite montee L, et sa taille (KrnDiskCtl 17) }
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

Procedure AddSeg(N, St, Cn, Ty, Lt : LongInt; Const F : String);
Var K : LongInt;
Begin
  K := Dsk[N].NSeg;
  If K >= MaxSeg Then Exit;
  Dsk[N].SStart[K] := St; Dsk[N].SCount[K] := Cn; Dsk[N].SType[K] := Ty;
  Dsk[N].SLetter[K] := Lt; Dsk[N].SFs[K] := F;
  Dsk[N].NSeg := K + 1;
End;

Procedure AddTgt(Kind, D, St, Cn, Lt, Sl, Pt : LongInt; Const F, L : String);
Begin
  If NTgt >= MaxTgt Then Exit;
  Tgt[NTgt].Kind := Kind; Tgt[NTgt].Disk := D; Tgt[NTgt].Start := St; Tgt[NTgt].Count := Cn;
  Tgt[NTgt].Letter := Lt; Tgt[NTgt].Slot := Sl; Tgt[NTgt].PType := Pt;
  Tgt[NTgt].Fs := F; Tgt[NTgt].Lbl := L;
  Tgt[NTgt].Prot := (Lt = 2) And HdBootF;
  Inc(NTgt);
End;

{ Table de partitions plausible (sinon : disque sans table) }
Function MbrValid(Secs : LongInt) : Boolean;
Var I, E, T, S, C : LongInt;
Begin
  MbrValid := False;
  If (MbrB[510] <> $55) Or (MbrB[511] <> $AA) Then Exit;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    T := MbrB[E + 4];
    If (MbrB[E] <> 0) And (MbrB[E] <> $80) Then Exit;
    If (T <> 0) And (T <> $EE) Then
    Begin
      S := RdL(LongInt(@MbrB) + E + 8);
      C := RdL(LongInt(@MbrB) + E + 12);
      If (S < 1) Or (C <= 0) Or (S >= Secs) Or (C > Secs - S) Then Exit;
    End;
  End;
  MbrValid := True;
End;

{ Le disque D : partitions principales, espaces libres ou disque entier }
Procedure ScanOneDisk(D : LongInt);
Var
  Inf : Array[0..15] Of LongInt;
  P : PBytes;
  N, Secs, I, J, E, T, S, C, L, K, Cnt, NS, Cur, Nx, A, FreeSlot : LongInt;
  F, M : String;
  Gpt : Boolean;
Begin
  If NDsk >= MaxDsk Then Exit;
  FillChar(Inf, SizeOf(Inf), 0);
  If KDisk(1, D, LongInt(@Inf)) <> 1 Then Exit;
  Secs := Inf[0];
  If Secs <= 0 Then Exit;
  N := NDsk;
  Inc(NDsk);
  Dsk[N].Num := D; Dsk[N].Secs := Secs; Dsk[N].Base := Inf[1]; Dsk[N].NSeg := 0;
  P := @Inf;
  M := '';
  I := 12;
  While (I < 52) And (P^[I] <> 0) Do
  Begin
    M := M + Chr(P^[I]);
    Inc(I);
  End;
  M := Trim(M);
  If M = '' Then M := TL('Disque', 'Disk');
  Dsk[N].Model := Copy(M, 1, 40);
  { volume sur tout le disque, sans table (cle USB "superdisquette") }
  L := KDisk(4, D, 0);
  If L >= 0 Then
  Begin
    F := LetterInfo(L, K, Cnt);
    If Cnt <= 0 Then Cnt := Secs;
    AddSeg(N, 0, Cnt, 0, L, F);
    AddTgt(TK_PART, D, 0, Cnt, L, -1, 0, F, LabelOf(L));
    Exit;
  End;
  F := ProbeFs(D, 0);
  If F <> '' Then
  Begin
    AddSeg(N, 0, Secs, 0, -1, F);
    AddTgt(TK_PART, D, 0, Secs, -1, -1, 0, F, '');
    Exit;
  End;
  DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := LongInt(@MbrB);
  If KDisk(2, D, LongInt(@DkPar)) <> 0 Then Exit;
  If Not MbrValid(Secs) Then
  Begin
    AddSeg(N, 0, Secs, SEG_UNKNOWN, -1, '');
    If Secs > 8192 Then AddTgt(TK_WHOLE, D, 2048, Secs - 2048, -1, 0, 0, '', '');
    Exit;
  End;
  Gpt := False;
  FreeSlot := -1;
  For I := 0 To 3 Do
    If MbrB[446 + I * 16 + 4] = $EE Then Gpt := True;
  For I := 0 To 3 Do
  Begin
    E := 446 + I * 16;
    T := MbrB[E + 4];
    If T = 0 Then
    Begin
      If FreeSlot < 0 Then FreeSlot := I;
    End
    Else
    Begin
      S := RdL(LongInt(@MbrB) + E + 8);
      C := RdL(LongInt(@MbrB) + E + 12);
      If T = $EE Then
      Begin
        S := 1;
        C := Secs - 1;
      End;
      If Gpt Or (T = $05) Or (T = $0F) Or (T = $85) Then AddSeg(N, S, C, T, -1, '')
      Else
      Begin
        L := KDisk(4, D, S);
        F := ProbeFs(D, S);
        If (F = '') And (L >= 0) Then F := LetterInfo(L, K, Cnt);
        AddSeg(N, S, C, T, L, F);
        AddTgt(TK_PART, D, S, C, L, I, T, F, LabelOf(L));
      End;
    End;
  End;
  If Gpt Then Exit;
  { segments tries par debut }
  NS := Dsk[N].NSeg;
  For I := 0 To NS - 2 Do
    For J := 0 To NS - 2 - I Do
      If Dsk[N].SStart[J] > Dsk[N].SStart[J + 1] Then
      Begin
        A := Dsk[N].SStart[J]; Dsk[N].SStart[J] := Dsk[N].SStart[J + 1]; Dsk[N].SStart[J + 1] := A;
        A := Dsk[N].SCount[J]; Dsk[N].SCount[J] := Dsk[N].SCount[J + 1]; Dsk[N].SCount[J + 1] := A;
        A := Dsk[N].SType[J]; Dsk[N].SType[J] := Dsk[N].SType[J + 1]; Dsk[N].SType[J + 1] := A;
        A := Dsk[N].SLetter[J]; Dsk[N].SLetter[J] := Dsk[N].SLetter[J + 1]; Dsk[N].SLetter[J + 1] := A;
        F := Dsk[N].SFs[J]; Dsk[N].SFs[J] := Dsk[N].SFs[J + 1]; Dsk[N].SFs[J + 1] := F;
      End;
  { espaces libres : avant, entre et apres les partitions (alignes sur 1 Mo) }
  Cur := 1;
  For I := 0 To NS Do
  Begin
    If I < NS Then Nx := Dsk[N].SStart[I] Else Nx := Secs;
    If Nx - Cur >= 2048 Then
    Begin
      AddSeg(N, Cur, Nx - Cur, SEG_FREE, -1, '');
      A := ((Cur + 2047) Div 2048) * 2048;
      If (FreeSlot >= 0) And (Nx - A >= 4096) Then AddTgt(TK_FREE, D, A, Nx - A, -1, FreeSlot, 0, '', '');
    End;
    If (I < NS) And (Dsk[N].SStart[I] + Dsk[N].SCount[I] > Cur) Then Cur := Dsk[N].SStart[I] + Dsk[N].SCount[I];
  End;
End;

Function DskIdx(D : LongInt) : LongInt;
Var I : LongInt;
Begin
  DskIdx := 0;
  For I := 0 To NDsk - 1 Do
    If Dsk[I].Num = D Then DskIdx := I;
End;

{ Tout ce qui peut etre formate }
Procedure ScanTargets;
Var I, D, N, Kind, Cnt : LongInt; F : String;
Begin
  NTgt := 0;
  NDsk := 0;
  HdBootF := KDisk(10, 0, 0) = 1;
  { disquette : formats acceptes par le lecteur (type du CMOS) }
  CmosT := KDisk(20, 0, 0);
  FlOptN := 0;
  For I := 0 To 4 Do
    If (FlOptN < 3) And FloppyAllowed(CmosT, I) Then
    Begin
      FlOpt[FlOptN] := I;
      Inc(FlOptN);
    End;
  If FlOptN > 0 Then
    AddTgt(TK_FLOPPY, -1, 0, FlCyl[FlOpt[FlOptN - 1]] * 2 * FlSpt[FlOpt[FlOptN - 1]], 0, -1, 0, '', '');
  { disques durs, SATA et cles USB }
  N := KDisk(0, 0, 0);
  For D := 0 To N - 1 Do ScanOneDisk(D);
  { disque virtuel }
  For D := 3 To 25 Do
  Begin
    F := LetterInfo(D, Kind, Cnt);
    If (F <> '') And (Kind = 2) Then AddTgt(TK_RAM, -1, 0, Cnt, D, -1, 0, F, LabelOf(D));
  End;
End;

{ ==================================================================== }
{ Travail (fil d'execution)                                            }
{ ==================================================================== }

Procedure StepBegin(I : LongInt);
Begin
  EngDone := 0;
  EngWork := 1;
  EngMapMark := 0;
  WStepMs := MsCount;
  WStep := I;
End;

Procedure StepEnd(I, R : LongInt);
Begin
  If R = 0 Then StepSt[I] := 1 Else StepSt[I] := 2;
  WDoneW := WDoneW + WW[I];
End;

{ Ecrire C, H, S (adresse Lba) dans une entree de la table }
Procedure PutChs(A, Lba : LongInt);
Var C, H, S : LongInt;
Begin
  If Lba >= 1024 * 255 * 63 Then
  Begin
    WrB(A, $FE); WrB(A + 1, $FF); WrB(A + 2, $FF);
    Exit;
  End;
  C := Lba Div (255 * 63);
  H := (Lba Div 63) Mod 255;
  S := Lba Mod 63 + 1;
  WrB(A, H);
  WrB(A + 1, S Or ((C Shr 2) And $C0));
  WrB(A + 2, C And $FF);
End;

{ Creer la partition de la cible dans la table du MBR (Whole : nouveau
  MBR pour un disque qui n'en a pas) }
Function CreatePart(Whole : Boolean) : LongInt;
Var A, E, T, R : LongInt;
Begin
  A := LongInt(@MbrB);
  If Whole Then
  Begin
    FillB(A, 512, 0);
    { code : pas de systeme amorcable sur ce disque, INT 18h (BIOS) }
    PutAscii(A, #$FA#$33#$C0#$8E#$D0#$BC#$00#$7C#$FB#$CD#$18#$EB#$FE);
    WrL(A + 440, NowUnix Xor (WT.Count Shl 3) Xor $4F53325A);
  End
  Else
  Begin
    DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := A;
    R := KDisk(2, WT.Disk, LongInt(@DkPar));
    If R <> 0 Then
    Begin
      CreatePart := R;
      Exit;
    End;
    If (MbrB[510] <> $55) Or (MbrB[511] <> $AA) Or (MbrB[446 + WT.Slot * 16 + 4] <> 0) Then
    Begin
      CreatePart := ERROR_INVALID_PARAMETER;
      Exit;
    End;
  End;
  { type provisoire (corrige apres le formatage d'apres le systeme ecrit) }
  If WFs = 'FAT' Then T := $0C Else T := $07;
  E := A + 446 + WT.Slot * 16;
  FillB(E, 16, 0);
  PutChs(E + 1, WT.Start);
  WrB(E + 4, T);
  PutChs(E + 5, WT.Start + WT.Count - 1);
  WrL(E + 8, WT.Start);
  WrL(E + 12, WT.Count);
  If Whole Then WrB(E, $80);
  WrW(A + 510, $AA55);
  DkPar[0] := 0; DkPar[1] := 1; DkPar[2] := A;
  R := KDisk(3, WT.Disk, LongInt(@DkPar));
  CreatePart := R;
End;

Function DoFloppy : LongInt;
Var R : LongInt;
Begin
  EngFloppy(1, WFlKind);
  R := 0;
  If Not WQuick Then
  Begin
    StepBegin(0);
    EngMapMark := 1;
    R := FloppyTracks(False);
    StepEnd(0, R);
  End;
  If (R = 0) And WVerify Then
  Begin
    StepBegin(1);
    EngMapMark := 2;
    R := EngVerify;
    StepEnd(1, R);
  End;
  If R = 0 Then
  Begin
    StepBegin(2);
    EngMapMark := 3;
    R := FloppyFormatVol(WFlKind, WLbl);
    StepEnd(2, R);
  End;
  { le noyau relira la disquette au prochain acces }
  StepBegin(3);
  KDisk(20, 4, 0);
  StepEnd(3, 0);
  WLetter := 0;
  DoFloppy := R;
End;

Function DoRam : LongInt;
Var R : LongInt; F : String;
Begin
  StepBegin(0);
  F := WFs;
  If F = 'FAT' Then F := 'FAT32';
  PutAscii(LongInt(@WFsZ), F);
  WFsZ[Length(F)] := 0;
  PutAscii(LongInt(@WLblZ), WLbl);
  WLblZ[Length(WLbl)] := 0;
  WFsPar[0] := LongInt(@WFsZ);
  If WLbl <> '' Then WFsPar[1] := LongInt(@WLblZ) Else WFsPar[1] := 0;
  R := KDisk(22, WT.Letter, LongInt(@WFsPar));
  EngFsName := F;
  EngTouch(0, EngTot, 3);
  StepEnd(0, R);
  WLetter := WT.Letter;
  DoRam := R;
End;

Function DoDisk : LongInt;
Var R, I : LongInt;
Begin
  EngMode := 0;
  EngDisk := WT.Disk;
  EngStart := WT.Start;
  EngTot := WT.Count;
  R := 0;
  StepBegin(0);
  Case WT.Kind Of
    TK_FREE : R := CreatePart(False);
    TK_WHOLE : R := CreatePart(True);
  Else
    If WT.Letter >= 0 Then
    Begin
      KDisk(8, 0, 0);
      R := KDisk(6, WT.Disk, WT.Start);
    End;
  End;
  If StepSt[0] <> 3 Then StepEnd(0, R);
  If (R = 0) And Not WQuick Then
  Begin
    StepBegin(1);
    EngMapMark := 1;
    R := EngWipe(False);
    StepEnd(1, R);
  End;
  If (R = 0) And WVerify Then
  Begin
    StepBegin(2);
    EngMapMark := 2;
    R := EngVerify;
    StepEnd(2, R);
  End;
  If R = 0 Then
  Begin
    StepBegin(3);
    EngMapMark := 3;
    R := EngFormat(WFs, WLbl);
    StepEnd(3, R);
  End;
  If (R = 0) And (WT.Start <> 0) Then
  Begin
    StepBegin(4);
    If EngSetPartType Then StepEnd(4, 0) Else StepEnd(4, 1);
  End;
  WLetter := -1;
  If R = 0 Then
  Begin
    { monter le volume, sur la meme lettre s'il en avait une }
    StepBegin(5);
    DkPar[0] := WT.Start; DkPar[1] := WT.Count; DkPar[2] := WT.Letter; DkPar[3] := 0;
    If DkPar[2] < 3 Then DkPar[2] := 3;
    I := KDisk(21, WT.Disk, LongInt(@DkPar));
    WLetter := DkPar[2];
    If (I = 0) And (WLetter < 0) Then I := 31;
    StepEnd(5, I);
    If I <> 0 Then R := I;
  End;
  DoDisk := R;
End;

Function Worker(Arg : LongInt) : LongInt;
Var R : LongInt;
Begin
  Worker := 0;
  Case WT.Kind Of
    TK_FLOPPY : R := DoFloppy;
    TK_RAM : R := DoRam;
  Else
    R := DoDisk;
  End;
  If (R = 0) And EngStop Then R := ERROR_INTERRUPT;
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
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_ESC = $0F; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_CYAN = 5;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  { zone cliente (coordonnees de haut en bas) }
  CW = 600; CH = 418;
  MX = 316; MY = 238;          { carte : origine des cases }
  BX1 = 24; BX2 = 575; BY = 166; { apercu : barre du disque }
  BarY = 346; StatY = 368; BtnY = 390;
  { identificateurs }
  ID_LIST = 100; ID_R0 = 101; ID_R1 = 102; ID_R2 = 103; ID_LBL = 104; ID_QUICK = 105; ID_VERIFY = 106;
  ID_FORMAT = 110; ID_REFRESH = 111; ID_CLOSE = 112; ID_HELPB = 113;
  cmFormat = 201; cmStop = 202; cmRefresh = 203; cmQuit = 204;
  cmFs0 = 211; cmFs1 = 212; cmFs2 = 213; cmQuick = 214; cmVerify = 215;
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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq, Frame, Client, MenuH, Dummy, Hps, Tid : LongInt;
  HList, HLbl, HQuick, HVerify, HFormat, HRefresh, HClose, HHelpB : LongInt;
  HRad : Array[0..2] Of LongInt;
  Running, Filling : Boolean;
  SelT : LongInt;          { cible choisie (-1 : aucune) }
  ShowT : TTarget;         { cible affichee (celle du travail pendant le formatage) }
  SelOpt : LongInt;        { 0..2 : HPFS, FAT, NTFS (disquette : format) }
  OQuick, OVerify : Boolean;
  InitLetter : LongInt;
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

{ --- etapes du traitement --- }

Function OptFs(O : LongInt) : String;
Begin
  Case O Of
    0 : OptFs := 'HPFS';
    2 : OptFs := 'NTFS';
  Else
    OptFs := 'FAT';
  End;
End;

{ Systeme de fichiers qui sera (ou a ete) ecrit }
Function NewFsText : String;
Begin
  If ShowT.Kind = TK_FLOPPY Then NewFsText := 'FAT12'
  Else If Running Or (WState >= 2) Then
  Begin
    If (WState = 2) And (EngFsName <> '') Then NewFsText := EngFsName Else NewFsText := WFs;
  End
  Else NewFsText := OptFs(SelOpt);
End;

Function StepName(I : LongInt) : String;
Var L : String;
Begin
  StepName := '';
  If ShowT.Letter >= 0 Then L := Chr(65 + ShowT.Letter) + ':' Else L := '';
  Case ShowT.Kind Of
    TK_FLOPPY :
      Case I Of
        0 : StepName := TL('Formatage des pistes', 'Formatting the tracks');
        1 : StepName := TL('V'#130'rification des pistes', 'Verifying the tracks');
        2 : StepName := TL('Syst'#138'me de fichiers FAT12', 'FAT12 file system');
        3 : StepName := TL('Relecture de la disquette', 'Reading the diskette again');
      End;
    TK_RAM :
      If I = 0 Then StepName := TL('Formatage par le pilote (', 'Format by the driver (') + NewFsText + ')';
  Else
    Case I Of
      0 : Case ShowT.Kind Of
            TK_FREE : StepName := TL('Cr'#130'ation de la partition (MBR)', 'Creating the partition (MBR)');
            TK_WHOLE : StepName := TL('Nouvelle table de partitions', 'New partition table');
          Else
            If L <> '' Then StepName := TL('D'#130'montage de l''unit'#130' ', 'Dismounting drive ') + L
            Else StepName := TL('Partition non mont'#130'e', 'Partition not mounted');
          End;
      1 : StepName := TL('Effacement de la surface', 'Erasing the surface');
      2 : StepName := TL('V'#130'rification de la surface', 'Verifying the surface');
      3 : StepName := TL('Ecriture du syst'#138'me ', 'Writing the file system ') + NewFsText;
      4 : StepName := TL('Type de partition dans le MBR', 'Partition type in the MBR');
      5 : If (ShowT.Kind = TK_PART) And (L <> '') And (WState <> 2) Then
            StepName := TL('Montage de l''unit'#130' ', 'Mounting drive ') + L
          Else If (WState = 2) And (WLetter >= 0) And (ShowT.Kind <> TK_FLOPPY) Then
            StepName := TL('Montage de l''unit'#130' ', 'Mounting drive ') + Chr(65 + WLetter) + ':'
          Else StepName := TL('Montage du nouveau volume', 'Mounting the new volume');
    End;
  End;
End;

{ Etat prevu de l'etape I pour la cible et les options choisies :
  0 a faire, 3 sautee, 4 absente }
Function PlanStep(I : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  Case ShowT.Kind Of
    TK_FLOPPY :
      Case I Of
        0 : If OQuick Then R := 3;
        1 : If Not OVerify Then R := 3;
        4, 5 : R := 4;
      End;
    TK_RAM : If I > 0 Then R := 4;
  Else
    Case I Of
      0 : If (ShowT.Kind = TK_PART) And (ShowT.Letter < 0) Then R := 3;
      1 : If OQuick Then R := 3;
      2 : If Not OVerify Then R := 3;
      4 : If ShowT.Start = 0 Then R := 3;
    End;
  End;
  PlanStep := R;
End;

Function StepState(I : LongInt) : LongInt;
Begin
  If Running Or (WState >= 2) Then StepState := StepSt[I] Else StepState := PlanStep(I);
End;

Procedure DrawSteps(Force : Boolean);
Var I, Y, K, St, Fg, Sig : LongInt;
Begin
  Sig := WStep + 1;
  For I := 0 To 5 Do Sig := Sig * 5 + StepState(I);
  If Running Then Sig := Sig + 1000000;
  If (Not Force) And (Sig = DrawnSig) Then Exit;
  DrawnSig := Sig;
  For I := 0 To 5 Do
  Begin
    Y := 236 + I * 16;
    FBar(22, Y, 306, Y + 15, CLR_PALEGRAY);
    St := StepState(I);
    If (SelT >= 0) And (St <> 4) Then
    Begin
      K := 0;
      If St = 1 Then K := 1
      Else If St = 2 Then K := 2
      Else If Running And (WStep = I) Then K := 3;
      DrawMark(24, Y, K);
      If St = 3 Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
      OutTxt(44, Y, Shorten(StepName(I), 32), Fg, CLR_PALEGRAY);
    End;
  End;
End;

{ --- carte de la surface --- }

Procedure DrawCell(C : LongInt);
Var X, Y, Col : LongInt;
Begin
  X := MX + (C Mod MapW) * 6;
  Y := MY + (C Div MapW) * 8;
  Case EngMap[C] Of
    0 : Col := CLR_PALEGRAY;
    1 : Col := CLR_CYAN;
    2 : Col := CLR_DARKCYAN;
    3 : Col := CLR_DARKBLUE;
  Else
    Col := CLR_RED;
  End;
  FBar(X, Y, X + 4, Y + 6, Col);
  DrawnMap[C] := EngMap[C];
End;

Procedure DrawMap(Full : Boolean);
Var C : LongInt;
Begin
  If Full Then
  Begin
    Edge(MX - 3, MY - 3, MX + MapW * 6 + 1, MY + MapH * 8 + 1, CLR_DARKGRAY, CLR_WHITE);
    FBar(MX - 2, MY - 2, MX + MapW * 6, MY + MapH * 8, CLR_WHITE);
  End;
  For C := 0 To MapCells - 1 Do
    If Full Or (DrawnMap[C] <> EngMap[C]) Then DrawCell(C);
End;

Procedure ResetMap;
Begin
  FillChar(EngMap, SizeOf(EngMap), 0);
End;

{ --- apercu du disque cible --- }

Function XOf(Sec, Tot : LongInt) : LongInt;
Var R : Double;
Begin
  If Tot <= 0 Then
  Begin
    XOf := BX1;
    Exit;
  End;
  R := Sec;
  R := R / Tot * (BX2 - BX1 + 1);
  XOf := BX1 + Trunc(R);
End;

Function FsColor(Const F : String; T : LongInt) : LongInt;
Begin
  If T = SEG_FREE Then FsColor := CLR_WHITE
  Else If F = 'HPFS' Then FsColor := CLR_BLUE
  Else If F = 'NTFS' Then FsColor := CLR_DARKRED
  Else If Copy(F, 1, 3) = 'FAT' Then FsColor := CLR_DARKGREEN
  Else If (T = $05) Or (T = $0F) Or (T = $85) Or (T = $EE) Or (T = SEG_UNKNOWN) Then FsColor := CLR_DARKGRAY
  Else FsColor := CLR_DARKCYAN;
End;

Procedure DrawSeg(X1, X2, C : LongInt; Const Txt : String);
Var Fg : LongInt;
Begin
  If X2 < X1 + 2 Then X2 := X1 + 2;
  If X2 > BX2 Then X2 := BX2;
  FBar(X1, BY, X2, BY + 17, C);
  If X1 > BX1 Then FBar(X1, BY, X1, BY + 17, CLR_BLACK);
  If C = CLR_WHITE Then Fg := CLR_BLACK Else Fg := CLR_WHITE;
  If (Txt <> '') And (X2 - X1 + 1 >= Length(Txt) * 8 + 4) Then
    OutTxt(X1 + (X2 - X1 + 1 - Length(Txt) * 8) Div 2, BY + 1, Txt, Fg, C);
End;

{ Ce qu'est la cible maintenant, et ce qu'elle deviendra }
Function InfoLine : String;
Var S, Cur : String; K : LongInt;
Begin
  Case ShowT.Kind Of
    TK_FLOPPY :
      Begin
        If Running Or (WState >= 2) Then K := WFlKind Else K := FlOpt[SelOpt];
        S := FlCap(K) + ' : ' + IStr(FlCyl[K]) + TL(' pistes x 2 faces x ', ' tracks x 2 sides x ') + IStr(FlSpt[K]) +
             TL(' secteurs -> FAT12', ' sectors -> FAT12');
      End;
    TK_RAM :
      S := TL('En m'#130'moire, ', 'In memory, ') + SizeText(ShowT.Count) + ' : ' + ShowT.Fs + ' -> ' + NewFsText;
  Else
    Case ShowT.Kind Of
      TK_FREE : Cur := TL('libre', 'free');
      TK_WHOLE : Cur := TL('sans table de partitions', 'no partition table');
    Else
      If ShowT.Fs <> '' Then Cur := ShowT.Fs
      Else Cur := TL('type ', 'type ') + Hex2(ShowT.PType) + 'h';
    End;
    S := TL('Secteurs ', 'Sectors ') + IStr(ShowT.Start) + '-' + IStr(ShowT.Start + ShowT.Count - 1) + ' (' +
         SizeText(ShowT.Count) + ') : ' + Cur + ' -> ' + NewFsText;
    If (NewFsText = 'HPFS') And (ShowT.Count > MaxBands * BAND_SECS) Then S := S + TL(' (2 Go)', ' (2 GB)');
  End;
  InfoLine := S;
End;

Procedure DrawPreview;
Var D, I, X1, X2, Tot, Cx : LongInt; S, Txt : String;
Begin
  FBar(20, 148, 580, 211, CLR_PALEGRAY);
  If SelT < 0 Then
  Begin
    OutTxt(24, 150, TL('Aucun disque '#133' formater.', 'No disk to format.'), CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  Edge(BX1 - 1, BY - 1, BX2 + 1, BY + 18, CLR_DARKGRAY, CLR_WHITE);
  FBar(BX1, BY, BX2, BY + 17, CLR_WHITE);
  Tot := 1;
  Case ShowT.Kind Of
    TK_FLOPPY :
      Begin
        S := TL('Lecteur de disquettes A: (', 'Diskette drive A: (') + FlCap(FlOpt[FlOptN - 1]) + ')';
        DrawSeg(BX1, BX2, CLR_DARKGREEN, 'A:');
      End;
    TK_RAM :
      Begin
        S := TL('Disque virtuel (RAMDISK)', 'RAM disk (RAMDISK)');
        DrawSeg(BX1, BX2, FsColor(ShowT.Fs, 7), Chr(65 + ShowT.Letter) + ':');
      End;
  Else
    D := DskIdx(ShowT.Disk);
    S := TL('Disque ', 'Disk ') + IStr(ShowT.Disk + 1) + ' : ' + Dsk[D].Model + ', ' + BusName(Dsk[D].Base) + ', ' +
         SizeText(Dsk[D].Secs);
    Tot := Dsk[D].Secs;
    For I := 0 To Dsk[D].NSeg - 1 Do
    Begin
      X1 := XOf(Dsk[D].SStart[I], Tot);
      X2 := XOf(Dsk[D].SStart[I] + Dsk[D].SCount[I], Tot) - 1;
      If Dsk[D].SLetter[I] >= 0 Then Txt := Chr(65 + Dsk[D].SLetter[I]) + ':'
      Else If Dsk[D].SType[I] = SEG_FREE Then Txt := ''
      Else Txt := Dsk[D].SFs[I];
      DrawSeg(X1, X2, FsColor(Dsk[D].SFs[I], Dsk[D].SType[I]), Txt);
    End;
  End;
  { la cible : encadree et designee par une fleche }
  If (ShowT.Kind = TK_FLOPPY) Or (ShowT.Kind = TK_RAM) Then
  Begin
    X1 := BX1;
    X2 := BX2;
  End
  Else
  Begin
    X1 := XOf(ShowT.Start, Tot);
    X2 := XOf(ShowT.Start + ShowT.Count, Tot) - 1;
    If X2 < X1 + 2 Then X2 := X1 + 2;
    If X2 > BX2 Then X2 := BX2;
  End;
  Edge(X1 - 1, BY - 2, X2 + 1, BY + 19, CLR_BLACK, CLR_BLACK);
  Edge(X1, BY - 1, X2, BY + 18, CLR_BLACK, CLR_BLACK);
  Cx := (X1 + X2) Div 2;
  For I := 0 To 4 Do FBar(Cx - I, BY + 21 + I, Cx + I, BY + 21 + I, CLR_BLACK);
  OutTxt(24, 148, Shorten(S, 68), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(24, 193, Shorten(InfoLine, 68), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ --- progression et etat --- }

Function OverallPct : LongInt;
Var Tot, Part, F : Double; I, P : LongInt;
Begin
  OverallPct := 0;
  If WState = 2 Then
  Begin
    OverallPct := 100;
    Exit;
  End;
  If WState = 0 Then Exit;
  Tot := 0;
  For I := 0 To 5 Do Tot := Tot + WW[I];
  If Tot <= 0 Then Exit;
  Part := 0;
  I := WStep;
  If Running And (I >= 0) And (I <= 5) And (EngWork > 0) Then
  Begin
    F := EngDone;
    F := F / EngWork;
    If F > 1 Then F := 1;
    If F < 0 Then F := 0;
    Part := WW[I] * F;
  End;
  P := Trunc((WDoneW + Part) * 100 / Tot);
  If P > 100 Then P := 100;
  If P < 0 Then P := 0;
  OverallPct := P;
End;

Procedure DrawProgress;
Var W, F, P, K, Cx : LongInt; S : String;
Begin
  Edge(10, BarY - 2, CW - 11, BarY + 17, CLR_DARKGRAY, CLR_WHITE);
  Edge(11, BarY - 1, CW - 12, BarY + 16, CLR_BLACK, CLR_PALEGRAY);
  P := OverallPct;
  W := CW - 24;
  F := W * P Div 100;
  If F > 0 Then FBar(12, BarY, 12 + F - 1, BarY + 15, CLR_DARKBLUE);
  If F < W Then FBar(12 + F, BarY, 12 + W - 1, BarY + 15, CLR_WHITE);
  S := IStr(P) + ' %';
  Cx := 12 + (W - Length(S) * 8) Div 2;
  For K := 1 To Length(S) Do
    If Cx + (K - 1) * 8 + 4 < 12 + F Then OutTxt(Cx + (K - 1) * 8, BarY, S[K], CLR_WHITE, CLR_DARKBLUE)
    Else OutTxt(Cx + (K - 1) * 8, BarY, S[K], CLR_BLACK, CLR_WHITE);
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    5 : ErrText := TL('acc'#138's refus'#130, 'access denied');
    8 : ErrText := TL('m'#130'moire insuffisante', 'not enough memory');
    15 : ErrText := TL('unit'#130' invalide', 'invalid drive');
    19 : ErrText := TL('la disquette est prot'#130'g'#130'e en '#130'criture', 'the diskette is write-protected');
    21 : ErrText := TL('le lecteur n''est pas pr'#136't (pas de disquette ?)', 'the drive is not ready (no diskette?)');
    27 : ErrText := TL('secteur hors du disque', 'sector not found');
    29 : ErrText := TL('erreur d'''#130'criture', 'write fault');
    30 : ErrText := TL('erreur de lecture', 'read fault');
    31 : ErrText := TL('le volume n''a pas pu '#136'tre mont'#130, 'the volume could not be mounted');
    87 : ErrText := TL('param'#138'tre invalide (volume trop petit ?)', 'invalid parameter (volume too small?)');
    95 : ErrText := TL('interrompu', 'interrupted');
    124 : ErrText := TL('pilote de syst'#138'me de fichiers absent', 'file system driver not loaded');
  Else
    ErrText := TL('erreur ', 'error ') + IStr(R);
  End;
End;

{ Debit de l'etape en cours (Mo/s, une decimale) }
Function RateText : String;
Var Ms : LongInt; R : Double; T : LongInt;
Begin
  RateText := '';
  Ms := MsCount - WStepMs;
  If (Ms < 500) Or (EngDone <= 0) Then Exit;
  R := EngDone;
  R := R * 512 / 1048576 / (Ms / 1000);
  If (R > 100000) Or (R < 0) Then Exit;
  T := Trunc(R * 10);
  RateText := IStr(T Div 10) + ',' + IStr(T Mod 10) + TL(' Mo/s', ' MB/s');
End;

Function StateText(Var C : LongInt) : String;
Var S, L : String; Big : Boolean;
Begin
  C := CLR_BLACK;
  If Running Then
  Begin
    If EngStop Then S := TL('Arr'#136't en cours...', 'Stopping...')
    Else If (WStep >= 0) And (WStep <= 5) Then
    Begin
      S := StepName(WStep);
      If ShowT.Kind = TK_FLOPPY Then Big := WStep <= 1 Else Big := (WStep = 1) Or (WStep = 2);
      If Big Then
      Begin
        S := S + ' : ' + SizeText(EngDone) + TL(' sur ', ' of ') + SizeText(EngWork);
        L := RateText;
        If L <> '' Then S := S + ' (' + L + ')';
      End
      Else S := S + '...';
    End
    Else S := TL('Pr'#130'paration...', 'Preparing...');
  End
  Else
    Case WState Of
      2 : Begin
            If WLetter >= 0 Then L := Chr(65 + WLetter) + ': ' Else L := '';
            S := TL('Formatage termin'#130' : ', 'Format complete: ') + L + NewFsText + ', ' + SizeText(EngTot);
            If EngBad > 0 Then S := S + ', ' + IStr(EngBad) + TL(' secteur(s) d'#130'fectueux', ' bad sector(s)');
            C := CLR_DARKGREEN;
          End;
      3 : Begin
            If WRc = ERROR_INTERRUPT Then
              S := TL('Formatage interrompu : le volume est incomplet.', 'Format stopped: the volume is incomplete.')
            Else S := TL('Le formatage a '#130'chou'#130' : ', 'The format failed: ') + ErrText(WRc);
            C := CLR_DARKRED;
          End;
    Else
      If SelT < 0 Then S := TL('Aucune cible : ni disquette, ni disque dur.', 'No target: no diskette, no hard disk.')
      Else If ShowT.Prot Then
      Begin
        S := TL('L''unit'#130' C: porte le syst'#138'me en service : prot'#130'g'#130'e.', 'Drive C: holds the running system: protected.');
        C := CLR_DARKRED;
      End
      Else S := TL('Choisissez la cible et les options, puis Formater.', 'Choose the target and the options, then Format.');
    End;
  StateText := Shorten(S, 72);
End;

Procedure DrawStatus;
Var C : LongInt; S : String;
Begin
  S := StateText(C);
  FBar(10, StatY, CW - 10, StatY + 17, CLR_PALEGRAY);
  OutTxt(12, StatY + 1, S, C, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  OutTxt(12, 4, TL('Disque cible :', 'Target disk:'), CLR_BLACK, CLR_PALEGRAY);
  GroupBox(320, 4, 268, 122, TL('Options', 'Options'));
  OutTxt(332, 52, TL('Nom de volume :', 'Volume label:'), CLR_BLACK, CLR_PALEGRAY);
  GroupBox(12, 132, 576, 82, TL('Aper'#135'u du disque cible', 'Target disk preview'));
  GroupBox(12, 218, 576, 122, TL('Traitement', 'Processing'));
  DrawPreview;
  DrawSteps(True);
  Swatch(318, 306, CLR_CYAN, TL('Effac'#130, 'Erased'));
  Swatch(450, 306, CLR_DARKCYAN, TL('V'#130'rifi'#130, 'Verified'));
  Swatch(318, 322, CLR_DARKBLUE, TL('Structures', 'Structures'));
  Swatch(450, 322, CLR_RED, TL('D'#130'fectueux', 'Bad'));
  DrawMap(True);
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
  MAdd(cmFormat, TL('~Formater...'#9'Entr'#130'e', '~Format...'#9'Enter'));
  MAdd(cmStop, TL('~Arr'#136'ter'#9'Echap', '~Stop'#9'Esc'));
  MAdd(0, '');
  MAdd(cmRefresh, TL('A~ctualiser la liste'#9'F5', '~Refresh the list'#9'F5'));
  MAdd(0, '');
  MAdd(cmQuit, TL('~Quitter'#9'F3', 'E~xit'#9'F3'));
  MSubEnd;
  MSubBegin(301, TL('~Options', '~Options'));
  MAdd(cmFs0, TL('Syst'#138'me ~HPFS', '~HPFS file system'));
  MAdd(cmFs1, TL('Syst'#138'me ~FAT', '~FAT file system'));
  MAdd(cmFs2, TL('Syst'#138'me ~NTFS', '~NTFS file system'));
  MAdd(0, '');
  MAdd(cmQuick, TL('Formatage ~rapide', '~Quick format'));
  MAdd(cmVerify, TL('~V'#130'rifier la surface', '~Verify the surface'));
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

{ Controles et menus selon la cible et l'etat }
Procedure SyncUI;
Var E, I, N : LongInt; Fl, Ram, Ok : Boolean;
Begin
  Ok := (Not Running) And (SelT >= 0);
  Fl := ShowT.Kind = TK_FLOPPY;
  Ram := ShowT.Kind = TK_RAM;
  If Fl Then N := FlOptN Else N := 3;
  Dummy := WinEnableWindow(HList, Ord(Not Running));
  For I := 0 To 2 Do Dummy := WinEnableWindow(HRad[I], Ord(Ok And (I < N)));
  Dummy := WinEnableWindow(HLbl, Ord(Ok));
  Dummy := WinEnableWindow(HQuick, Ord(Ok And Not Ram));
  Dummy := WinEnableWindow(HVerify, Ord(Ok And Not Ram));
  Dummy := WinEnableWindow(HRefresh, Ord(Not Running));
  If Running Then E := 1 Else E := Ord(SelT >= 0);
  Dummy := WinEnableWindow(HFormat, E);
  If Running Then Dummy := WinSetWindowText(HFormat, Z(TL('~Arr'#136'ter', '~Stop')))
  Else Dummy := WinSetWindowText(HFormat, Z(TL('~Formater', '~Format')));
  MenuEnable(cmFormat, Ok);
  MenuEnable(cmStop, Running);
  MenuEnable(cmRefresh, Not Running);
  MenuEnable(cmFs0, Ok And Not Fl);
  MenuEnable(cmFs1, Ok And Not Fl);
  MenuEnable(cmFs2, Ok And Not Fl);
  MenuEnable(cmQuick, Ok And Not Ram);
  MenuEnable(cmVerify, Ok And Not Ram);
  MenuCheck(cmFs0, (Not Fl) And (SelOpt = 0));
  MenuCheck(cmFs1, (Not Fl) And (SelOpt = 1));
  MenuCheck(cmFs2, (Not Fl) And (SelOpt = 2));
  MenuCheck(cmQuick, OQuick);
  MenuCheck(cmVerify, OVerify);
End;

{ Boutons radio : systemes de fichiers, ou formats de la disquette }
Procedure SetRadios;
Var I : LongInt;
Begin
  If ShowT.Kind = TK_FLOPPY Then
  Begin
    For I := 0 To 2 Do
      If I < FlOptN Then
      Begin
        Dummy := WinSetWindowText(HRad[I], Z(FlCap(FlOpt[I])));
        Dummy := WinShowWindow(HRad[I], 1);
      End
      Else Dummy := WinShowWindow(HRad[I], 0);
  End
  Else
  Begin
    Dummy := WinSetWindowText(HRad[0], Z('~HPFS'));
    Dummy := WinSetWindowText(HRad[1], Z('F~AT'));
    Dummy := WinSetWindowText(HRad[2], Z('~NTFS'));
    For I := 0 To 2 Do Dummy := WinShowWindow(HRad[I], 1);
  End;
  For I := 0 To 2 Do Dummy := WinSendMsg(HRad[I], BM_SETCHECK, Ord(I = SelOpt), 0);
  Dummy := WinSendMsg(HQuick, BM_SETCHECK, Ord(OQuick), 0);
  Dummy := WinSendMsg(HVerify, BM_SETCHECK, Ord(OVerify), 0);
  { nom de volume : 11 caracteres, 32 en NTFS }
  If (ShowT.Kind <> TK_FLOPPY) And (SelOpt = 2) Then Dummy := WinSendMsg(HLbl, EM_SETTEXTLIMIT, 32, 0)
  Else Dummy := WinSendMsg(HLbl, EM_SETTEXTLIMIT, 11, 0);
End;

Procedure ReadOptions;
Var I : LongInt;
Begin
  For I := 0 To 2 Do
    If WinSendMsg(HRad[I], BM_QUERYCHECK, 0, 0) <> 0 Then SelOpt := I;
  OQuick := WinSendMsg(HQuick, BM_QUERYCHECK, 0, 0) <> 0;
  OVerify := WinSendMsg(HVerify, BM_QUERYCHECK, 0, 0) <> 0;
End;

Function LabelText : String;
Var S : String; K : LongInt;
Begin
  FillChar(TxtBuf, SizeOf(TxtBuf), 0);
  Dummy := WinQueryWindowText(HLbl, 33, LongInt(@TxtBuf));
  S := '';
  K := 0;
  While (K < 32) And (TxtBuf[K] <> 0) Do
  Begin
    S := S + Chr(TxtBuf[K]);
    Inc(K);
  End;
  LabelText := Trim(S);
End;

{ Nouvelle cible choisie : options par defaut, apercu, etapes (Keep :
  apres un formatage, le resultat reste affiche : etapes, carte, options) }
Procedure SelectTarget(I : LongInt; Keep : Boolean);
Begin
  If Keep And (I >= 0) And (I < NTgt) Then
  Begin
    SelT := I;
    SyncUI;
    Redraw;
    Exit;
  End;
  If (I < 0) Or (I >= NTgt) Then
  Begin
    SelT := -1;
    FillChar(ShowT, SizeOf(ShowT), 0);
    ShowT.Letter := -1;
  End
  Else
  Begin
    SelT := I;
    ShowT := Tgt[I];
  End;
  WState := 0;
  WStep := -1;
  EngBad := 0;
  ResetMap;
  If ShowT.Kind = TK_FLOPPY Then
  Begin
    SelOpt := FlOptN - 1;
    OQuick := False;
  End
  Else
  Begin
    If ShowT.Fs = 'NTFS' Then SelOpt := 2
    Else If Copy(ShowT.Fs, 1, 3) = 'FAT' Then SelOpt := 1
    Else SelOpt := 0;
    OQuick := True;
  End;
  OVerify := False;
  Dummy := WinSetWindowText(HLbl, Z(Copy(ShowT.Lbl, 1, 32)));
  SetRadios;
  SyncUI;
  Redraw;
End;

{ Liste des cibles ; garder celle qui correspond a (Kind, Disk, Start,
  Letter) si elle existe encore }
Procedure FillTargets(PKind, PDisk, PStart, PLetter : LongInt; Keep : Boolean);
Var I, Sel : LongInt; T : TTarget; S : String;
Begin
  Filling := True;
  ScanTargets;
  Dummy := WinSendMsg(HList, LM_DELETEALL, 0, 0);
  Sel := -1;
  For I := 0 To NTgt - 1 Do
  Begin
    T := Tgt[I];
    If T.Letter >= 0 Then S := Chr(65 + T.Letter) + ':  ' Else S := '--  ';
    Case T.Kind Of
      TK_FLOPPY : S := S + TL('Disquette ', 'Diskette ') + FlCap(FlOpt[FlOptN - 1]);
      TK_FREE : S := '    ' + TL('Libre  ', 'Free   ') + Pad(SizeText(T.Count), 8) + TL(' (disque ', ' (disk ') +
                     IStr(T.Disk + 1) + ')';
      TK_WHOLE : S := '    ' + TL('Disque ', 'Disk ') + IStr(T.Disk + 1) + TL(' entier, ', ', whole, ') +
                      SizeText(T.Count + T.Start);
      TK_RAM : S := S + Pad(T.Fs, 6) + ' ' + Pad(SizeText(T.Count), 8) + ' ' + TL('virtuel', 'RAM disk');
    Else
      If T.Fs <> '' Then S := S + Pad(T.Fs, 6) Else S := S + Pad(Hex2(T.PType) + 'h', 6);
      S := S + ' ' + Pad(SizeText(T.Count), 8) + ' ' + T.Lbl;
      If T.Prot Then S := S + TL(' (syst'#138'me)', ' (system)');
    End;
    Dummy := WinSendMsg(HList, LM_INSERTITEM, -1, Z(Shorten(S, 34)));
    If Sel < 0 Then
    Begin
      If (PKind = TK_FLOPPY) Or (PKind = TK_RAM) Then
      Begin
        If (T.Kind = PKind) And (T.Letter = PLetter) Then Sel := I;
      End
      Else If PKind > 0 Then
      Begin
        If (T.Kind = TK_PART) And (T.Disk = PDisk) And (T.Start = PStart) Then Sel := I;
      End
      Else If (PLetter >= 0) And (T.Letter = PLetter) Then Sel := I;
    End;
  End;
  If Sel < 0 Then
    For I := NTgt - 1 DownTo 0 Do
      If Not Tgt[I].Prot Then Sel := I;
  If Sel >= 0 Then Dummy := WinSendMsg(HList, LM_SELECTITEM, Sel, 1);
  Filling := False;
  SelectTarget(Sel, Keep And (Sel >= 0));
End;

{ --- commandes --- }

Procedure ShowHelp;
Begin
  MClr;
  MAddS(TL('Formatage pr'#130'pare une disquette, une partition d''un disque dur ou d''une cl'#130' USB, l''espace libre d''un disque ou le disque virtuel.'#10#10,
           'Format prepares a diskette, a partition of a hard disk or of a USB key, the free space of a disk or the RAM disk.'#10#10));
  MAddS(TL('1. Choisissez la cible. L''aper'#135'u montre le disque entier, ses partitions et la cible (encadr'#130'e).'#10,
           '1. Choose the target. The preview shows the whole disk, its partitions and the target (framed).'#10));
  MAddS(TL('2. Choisissez le syst'#138'me de fichiers (HPFS, FAT ou NTFS ; pour une disquette, sa capacit'#130') et le nom de volume.'#10,
           '2. Choose the file system (HPFS, FAT or NTFS; for a diskette, its capacity) and the volume label.'#10));
  MAddS(TL('3. Formater. Arr'#136'ter interrompt le travail (le volume devra '#136'tre format'#130' de nouveau).'#10#10,
           '3. Format. Stop interrupts the work (the volume must then be formatted again).'#10#10));
  MAddS(TL('Formatage rapide : seules les structures du syst'#138'me de fichiers sont '#130'crites. Sinon, toute la surface est effac'#130'e. ',
           'Quick format: only the file system structures are written. Otherwise, the whole surface is erased. '));
  MAddS(TL('V'#130'rifier la surface : tous les secteurs sont relus ; les secteurs illisibles sont compt'#130's et marqu'#130's en rouge.'#10#10,
           'Verify the surface: every sector is read back; unreadable sectors are counted and shown in red.'#10#10));
  MAddS(TL('FAT donne FAT12, FAT16 ou FAT32 selon la taille. Un espace libre devient une partition principale (align'#130'e sur 1 Mo). ',
           'FAT gives FAT12, FAT16 or FAT32 depending on the size. Free space becomes a primary partition (1 MB aligned). '));
  MAddS(TL('L''unit'#130' C: du syst'#138'me en service est prot'#130'g'#130'e. En ligne de commande : FORMAT unit'#130': /FS:syst'#138'me.',
           'Drive C: of the running system is protected. From the command line: FORMAT drive: /FS:system.'));
  Dummy := MShow(TL('Aide de Formatage', 'Format help'), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS(TL('Formatage pour OS2-Zero'#10'Version 1.0'#10#10, 'Format for OS2-Zero'#10'Version 1.0'#10#10));
  MAddS(TL('Formate les disquettes, les disques durs et les cl'#130's USB en HPFS, FAT ou NTFS, sans figer le bureau.'#10#10,
           'Formats diskettes, hard disks and USB keys with HPFS, FAT or NTFS, without freezing the desktop.'#10#10));
  MAddS(TL('Logiciel libre sous licence MIT.'#10, 'Free software under the MIT license.'#10));
  MAddS('Sylvain Maltais'#10'support@gladir.com'#10'https://www.gladir.com/os2-0');
  Dummy := MShow(TL('Informations sur le produit', 'Product information'), MB_OK Or MB_INFORMATION);
End;

{ Description de la cible pour la confirmation }
Function TargetText : String;
Begin
  Case ShowT.Kind Of
    TK_FLOPPY : TargetText := TL('la disquette du lecteur A:', 'the diskette in drive A:');
    TK_RAM : TargetText := TL('le disque virtuel ', 'the RAM disk ') + Chr(65 + ShowT.Letter) + ':';
    TK_WHOLE : TargetText := TL('tout le disque ', 'the whole disk ') + IStr(ShowT.Disk + 1) + ' (' +
                             SizeText(ShowT.Count + ShowT.Start) + ')';
  Else
    If ShowT.Letter >= 0 Then
      TargetText := TL('l''unit'#130' ', 'drive ') + Chr(65 + ShowT.Letter) + ': (' + SizeText(ShowT.Count) +
                    TL(', disque ', ', disk ') + IStr(ShowT.Disk + 1) + ')'
    Else
      TargetText := TL('la partition de ', 'the partition of ') + SizeText(ShowT.Count) + TL(' du disque ', ' on disk ') +
                    IStr(ShowT.Disk + 1);
  End;
End;

Procedure StartFormat;
Var I, R : LongInt; Lb : String; Tot : Double;
Begin
  If Running Then Exit;
  If SelT < 0 Then
  Begin
    Dummy := Ask(TL('Aucune cible : choisissez d''abord le disque '#133' formater.', 'No target: first choose the disk to format.'),
                 TL('Formatage', 'Format'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ReadOptions;
  ShowT := Tgt[SelT];
  If ShowT.Prot Then
  Begin
    Dummy := Ask(TL('L''unit'#130' C: porte le syst'#138'me en service : elle ne peut pas '#136'tre format'#130'e.',
                    'Drive C: holds the running system: it cannot be formatted.'), TL('Formatage', 'Format'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If (ShowT.Kind <> TK_FLOPPY) And (SelOpt = 2) And (ShowT.Count < 8192) Then
  Begin
    Dummy := Ask(TL('Le volume est trop petit pour NTFS (4 Mo au moins).', 'The volume is too small for NTFS (4 MB at least).'),
                 TL('Formatage', 'Format'), MB_OK Or MB_WARNING);
    Exit;
  End;
  Lb := LabelText;
  MClr;
  If ShowT.Kind = TK_FREE Then
    MAddS(TL('Une partition principale de ', 'A primary partition of ') + SizeText(ShowT.Count) +
          TL(' sera cr'#130#130'e dans l''espace libre du disque ', ' will be created in the free space of disk ') +
          IStr(ShowT.Disk + 1) + TL(', puis format'#130'e.'#10#10, ', then formatted.'#10#10))
  Else
  Begin
    MAddS(TL('AVERTISSEMENT ! Toutes les donn'#130'es de ', 'WARNING! All data on ') + TargetText +
          TL(' seront perdues.'#10#10, ' will be lost.'#10#10));
    If ShowT.Kind = TK_WHOLE Then
      MAddS(TL('Ce disque n''a pas de table de partitions : une nouvelle table sera '#130'crite, avec une seule partition.'#10#10,
               'This disk has no partition table: a new table will be written, with a single partition.'#10#10));
    If ShowT.Kind = TK_FLOPPY Then
      MAddS(TL('Ins'#130'rez la disquette dans le lecteur A:.'#10#10, 'Insert the diskette in drive A:.'#10#10));
  End;
  If ShowT.Kind = TK_FLOPPY Then
    MAddS(TL('Format : ', 'Format: ') + FlCap(FlOpt[SelOpt]) + ', FAT12')
  Else
    MAddS(TL('Syst'#138'me de fichiers : ', 'File system: ') + OptFs(SelOpt));
  If Lb <> '' Then MAddS(TL(', nom de volume : ', ', volume label: ') + Lb);
  If OQuick And (ShowT.Kind <> TK_RAM) Then MAddS(TL(' (formatage rapide)', ' (quick format)'));
  MAddS(TL('.'#10#10'Voulez-vous formater maintenant ?', '.'#10#10'Do you want to format now?'));
  If MShow(TL('Formatage', 'Format'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  { travail confie au fil }
  WT := ShowT;
  WFs := OptFs(SelOpt);
  WLbl := Lb;
  WQuick := OQuick;
  WVerify := OVerify;
  If WT.Kind = TK_FLOPPY Then WFlKind := FlOpt[SelOpt] Else WFlKind := 0;
  If WT.Kind = TK_RAM Then
  Begin
    WQuick := True;
    WVerify := False;
  End;
  If WT.Kind = TK_FLOPPY Then EngTot := FlCyl[WFlKind] * 2 * FlSpt[WFlKind] Else EngTot := WT.Count;
  Tot := EngTot;
  For I := 0 To 5 Do
  Begin
    StepSt[I] := PlanStep(I);
    WW[I] := 0;
    If StepSt[I] = 0 Then
    Begin
      If WT.Kind = TK_FLOPPY Then
      Begin
        If I <= 1 Then WW[I] := Tot Else WW[I] := 40;
      End
      Else If WT.Kind = TK_RAM Then WW[I] := 1
      Else
        Case I Of
          1, 2 : WW[I] := Tot;
          3 : WW[I] := Tot / 50 + 2000;
          5 : WW[I] := 50;
        Else
          WW[I] := 1;
        End;
    End;
  End;
  WDoneW := 0;
  WStep := -1;
  WRc := 0;
  WLetter := -1;
  EngStop := False;
  EngBad := 0;
  EngDone := 0;
  EngWork := 1;
  EngMapMark := 0;
  EngFsName := '';
  ResetMap;
  EngMapN := MapCells;
  WState := 1;
  Running := True;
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

Procedure StopFormat;
Begin
  If Not Running Then Exit;
  EngStop := True;
  Refresh;
End;

{ Fin du travail : rapport, puis liste des cibles relue }
Procedure Finished;
Var Fsi : Array[0..4] Of LongInt; I, Tk, Fk : LongInt;
Begin
  Running := False;
  SyncUI;
  Redraw;
  If WState = 2 Then
  Begin
    MClr;
    MAddS(TL('Le formatage est termin'#130'.'#10#10, 'Format complete.'#10#10));
    If WLetter >= 0 Then MAddS(TL('Unit'#130' : ', 'Drive: ') + Chr(65 + WLetter) + ':'#10);
    MAddS(TL('Syst'#138'me de fichiers : ', 'File system: ') + NewFsText + #10);
    If WLbl <> '' Then MAddS(TL('Nom de volume : ', 'Volume label: ') + WLbl + #10);
    FillChar(Fsi, SizeOf(Fsi), 0);
    { (disquette : le noyau ne compte pas l'espace libre de A:) }
    If (WLetter >= 1) And (DosQueryFSInfo(WLetter + 1, 1, LongInt(@Fsi), SizeOf(Fsi)) = 0) Then
    Begin
      I := (Fsi[4] And $FFFF) Div 512;
      If I < 1 Then I := 1;
      Tk := Fsi[2] Div 2 * Fsi[1] * I + (Fsi[2] Mod 2) * Fsi[1] * I Div 2;
      Fk := Fsi[3] Div 2 * Fsi[1] * I + (Fsi[3] Mod 2) * Fsi[1] * I Div 2;
      MAddS(#10 + IStr(Tk) + TL(' Ko d''espace disque total'#10, ' KB total disk space'#10));
      MAddS(IStr(Fk) + TL(' Ko disponibles'#10, ' KB available'#10));
    End;
    If EngBad > 0 Then
      MAddS(#10 + IStr(EngBad) + TL(' secteur(s) illisible(s) : ce disque est peut-'#136'tre en mauvais '#130'tat.',
            ' unreadable sector(s): this disk may be failing.'));
    Dummy := MShow(TL('Formatage', 'Format'), MB_OK Or MB_INFORMATION);
  End
  Else
  Begin
    If WRc = ERROR_INTERRUPT Then
      Dummy := Ask(TL('Le formatage a '#130't'#130' interrompu : le volume est incomplet et doit '#136'tre format'#130' de nouveau.',
                      'The format was stopped: the volume is incomplete and must be formatted again.'),
                   TL('Formatage', 'Format'), MB_OK Or MB_WARNING)
    Else
    Begin
      Dummy := WinAlarm(HWND_DESKTOP, 0);
      Dummy := Ask(TL('Le formatage a '#130'chou'#130' : ', 'The format failed: ') + ErrText(WRc) + '.',
                   TL('Formatage', 'Format'), MB_OK Or MB_ERROR);
    End;
  End;
  { la liste change (nouvelle partition, systeme de fichiers, nom) ; le
    resultat reste affiche }
  Tk := WT.Kind;
  If (Tk = TK_FREE) Or (Tk = TK_WHOLE) Then Tk := TK_PART;
  FillTargets(Tk, WT.Disk, WT.Start, WLetter, True);
End;

Procedure TimerTick;
Begin
  If Running And ((WState = 2) Or (WState = 3)) Then
  Begin
    Finished;
    Exit;
  End;
  If Running Then Refresh;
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
    If Vk = VK_ESC Then Begin StopFormat; Exit; End;
    If Vk = VK_F1 Then Begin ShowHelp; Exit; End;
    If Vk = VK_F3 Then Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
    If (Vk = VK_F5) And Not Running Then Begin FillTargets(0, 0, 0, ShowT.Letter, False); Exit; End;
  End;
  KeyChar := False;
End;

Procedure OptionsChanged;
Begin
  SetRadios;
  SyncUI;
  Hps := WinGetPS(Client);
  If Hps <> 0 Then
  Begin
    DrawPreview;
    DrawSteps(True);
    DrawStatus;
    Dummy := WinReleasePS(Hps);
  End;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    ID_FORMAT, cmFormat, cmStop :
      If Running Then StopFormat Else If Id <> cmStop Then StartFormat;
    ID_REFRESH, cmRefresh : If Not Running Then FillTargets(0, 0, 0, ShowT.Letter, False);
    ID_CLOSE, cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    ID_HELPB, cmHelp : ShowHelp;
    cmAbout : ShowAbout;
    cmFs0, cmFs1, cmFs2 :
      If (Not Running) And (ShowT.Kind <> TK_FLOPPY) And (SelT >= 0) Then
      Begin
        ReadOptions;
        SelOpt := Id - cmFs0;
        OptionsChanged;
      End;
    cmQuick : If Not Running Then Begin ReadOptions; OQuick := Not OQuick; OptionsChanged; End;
    cmVerify : If Not Running Then Begin ReadOptions; OVerify := Not OVerify; OptionsChanged; End;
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
          ID_R0, ID_R1, ID_R2, ID_QUICK, ID_VERIFY :
            If (Hi16(Mp1) = BN_CLICKED) And Not Running Then
            Begin
              { boutons radio dans la zone cliente (pas dans une boite de
                dialogue) : decocher les autres soi-meme }
              If (Id >= ID_R0) And (Id <= ID_R2) Then
                For K := 0 To 2 Do
                  If ID_R0 + K <> Id Then Dummy := WinSendMsg(HRad[K], BM_SETCHECK, 0, 0);
              ReadOptions;
              OptionsChanged;
            End;
          ID_LIST :
            If (Hi16(Mp1) = LN_ENTER) And Not Running Then StartFormat
            Else If (Hi16(Mp1) = LN_SELECT) And (Not Running) And (Not Filling) Then
            Begin
              K := WinSendMsg(HList, LM_QUERYSELECTION, -1, 0);
              If (K >= 0) And (K < NTgt) And ((K <> SelT) Or (WState >= 2)) Then SelectTarget(K, False);
            End;
        End;
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If Running Then
        Begin
          If Ask(TL('Un formatage est en cours. L''arr'#136'ter (le volume sera incomplet) et fermer ?',
                    'A format is in progress. Stop it (the volume will be incomplete) and close?'),
                 TL('Formatage', 'Format'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
          EngStop := True;
          K := 0;
          While (WState = 1) And (K < 100) Do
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
Var I : LongInt;
Begin
  HList := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 12, 22, 296, 104, ID_LIST);
  HRad[0] := Ctl(WC_BUTTON, Z('~HPFS'), WS_TABSTOP Or WS_GROUP Or BS_AUTORADIOBUTTON, 332, 24, 78, 20, ID_R0);
  HRad[1] := Ctl(WC_BUTTON, Z('F~AT'), BS_AUTORADIOBUTTON, 414, 24, 78, 20, ID_R1);
  HRad[2] := Ctl(WC_BUTTON, Z('~NTFS'), BS_AUTORADIOBUTTON, 496, 24, 84, 20, ID_R2);
  HLbl := Ctl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN, 460, 50, 116, 20, ID_LBL);
  Dummy := WinSendMsg(HLbl, EM_SETTEXTLIMIT, 11, 0);
  HQuick := Ctl(WC_BUTTON, Z(TL('Formatage ~rapide', '~Quick format')), WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX,
                332, 78, 240, 20, ID_QUICK);
  HVerify := Ctl(WC_BUTTON, Z(TL('~V'#130'rifier la surface', '~Verify the surface')), WS_TABSTOP Or BS_AUTOCHECKBOX,
                 332, 100, 240, 20, ID_VERIFY);
  For I := 0 To 2 Do GrayBack(HRad[I]);
  GrayBack(HQuick);
  GrayBack(HVerify);
  HFormat := Ctl(WC_BUTTON, Z(TL('~Formater', '~Format')), WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT,
                 12, BtnY, 104, 26, ID_FORMAT);
  HRefresh := Ctl(WC_BUTTON, Z(TL('A~ctualiser', '~Refresh')), WS_TABSTOP Or BS_PUSHBUTTON, 124, BtnY, 104, 26, ID_REFRESH);
  HClose := Ctl(WC_BUTTON, Z(TL('Fermer', 'Close')), WS_TABSTOP Or BS_PUSHBUTTON, 236, BtnY, 104, 26, ID_CLOSE);
  HHelpB := Ctl(WC_BUTTON, Z(TL('Aide', 'Help')), WS_TABSTOP Or BS_PUSHBUTTON, 484, BtnY, 104, 26, ID_HELPB);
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
  Fl, K, Sw, Sh, Fw, Fh : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, Lang : String;
  ShowUsage : Boolean;

BEGIN
  Lang := GetEnvS('LANGUAGE');
  If (Lang <> '') And (Lang[1] = '"') Then Delete(Lang, 1, 1);
  English := (Length(Lang) >= 2) And (UpCase(Lang[1]) = 'E') And (UpCase(Lang[2]) = 'N');
  InitUpper;
  Running := False; Filling := False; MenuH := 0; Client := 0;
  WState := 0; WStep := -1; SelT := -1; DrawnSig := -1;
  EngMapN := MapCells;
  FillChar(ShowT, SizeOf(ShowT), 0);
  ShowT.Letter := -1;
  InitLetter := -1;
  ShowUsage := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For Fl := 1 To Length(S) Do S[Fl] := UpCase(S[Fl]);
    If (S = '/?') Or (S = '-?') Then ShowUsage := True
    Else If (Length(S) >= 2) And (S[2] = ':') And (S[1] In ['A'..'Z']) Then InitLetter := Ord(S[1]) - 65;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('FormaterMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FormaterMain'), Z2(TL('Formatage - OS2-Zero', 'Format - OS2-Zero')),
                              0, 0, 0, LongInt(@Client));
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
  If InitLetter = 0 Then FillTargets(TK_FLOPPY, 0, 0, 0, False)
  Else FillTargets(0, 0, 0, InitLetter, False);
  Dummy := WinStartTimer(Hab, Client, 1, 150);
  Dummy := WinSetFocus(HWND_DESKTOP, HList);
  If ShowUsage Then
  Begin
    MClr;
    MAddS(TL('FORMATER [unit'#130':]'#10#10, 'FORMATER [drive:]'#10#10));
    MAddS(TL('  unit'#130':  unit'#130' choisie au d'#130'marrage (A: disquette, D:...)'#10#10,
             '  drive:  drive chosen at startup (A: diskette, D:...)'#10#10));
    MAddS(TL('En ligne de commande : FORMAT unit'#130': [/FS:syst'#138'me] [/V:nom] [/Q]',
             'From the command line: FORMAT drive: [/FS:system] [/V:label] [/Q]'));
    Dummy := MShow(TL('Formatage', 'Format'), MB_OK Or MB_INFORMATION);
  End;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
