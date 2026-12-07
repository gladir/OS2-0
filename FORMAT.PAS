{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FORMAT - formate une disquette, une partition de disque
                dur, une cle USB, le disque virtuel ou un fichier image
                de disquette (FAT12, FAT16, FAT32, HPFS, NTFS).
}

{ FORMAT d'OS2-Zero
  =================

  Syntaxe :
    FORMAT unite: [/FS:systeme] [/V:nom] [/Q] [/F:taille] [/Y]
    FORMAT fichier [/F:taille] [/V:nom]
    FORMAT A: [360|720|1200|1440|2880] [NV]     (ancienne syntaxe)

    unite:      A: (disquette), une partition d'un disque dur ou d'une
                cle USB (D:, E:...) ou le disque virtuel
    fichier     fichier image de disquette (cree ou remplace)
    /FS:nom     systeme de fichiers : HPFS, NTFS, FAT32, FAT16, FAT12 ou
                FAT (FAT12, FAT16 ou FAT32 selon la taille) ; par defaut,
                celui de l'unite ; toujours FAT12 sur une disquette
    /V:nom      nom de volume (11 caracteres, 32 en NTFS)
    /Q          formatage rapide : seules les structures du systeme de
                fichiers sont ecrites (sur une disquette : sans formater
                les pistes)
    /F:taille   format de la disquette en Ko : 360, 720, 1200, 1440, 2880
    /Y          ne pas demander de confirmation
    NV          disquette : pas de lecture de controle des pistes

  Ce qui change par rapport a la premiere version
  -----------------------------------------------
  La premiere version de FORMAT (Turbo Pascal, 2022) appelait l'INT 13h
  du BIOS : elle ne savait formater qu'une disquette et ne fonctionnait
  plus sous OS2-Zero. Celle-ci passe par le noyau :

  - Disquette (A:) : KrnDiskCtl 20 du noyau, acces direct au controleur
    de disquettes (765) : type du lecteur d'apres le CMOS, formatage de
    chaque piste (commande 4Dh du controleur, octets F6h), lecture de
    controle, puis ecriture du secteur d'amorce, des deux FAT et du
    repertoire racine (FAT12, tables de DOS pour chaque format). Le noyau
    relit ensuite la disquette au prochain acces.
  - Disque dur ou cle USB : l'unite doit etre une partition montee par un
    pilote (HPFS.IFS, NTFS.IFS, FAT32.IFS) ; KrnDiskCtl 17 donne le disque
    et le premier secteur de la partition. Apres confirmation :
      1. les tampons des pilotes sont ecrits (KrnDiskCtl 8) et la
         partition est demontee (KrnDiskCtl 6) ;
      2. sans /Q, tout le volume est mis a zero puis relu, bloc par bloc
         (les secteurs illisibles sont comptes) ;
      3. les structures du systeme de fichiers sont ecrites par le code de
         formatage des pilotes d'OS2-Zero, repris dans le programme (voir
         "Moteur de formatage") ;
      4. le type de la partition est mis a jour dans le MBR (07h HPFS et
         NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) ;
      5. la partition est remontee sur la meme lettre (KrnDiskCtl 21).
    L'unite du systeme (C: apres un demarrage du disque dur) et le CD-ROM
    ne peuvent pas etre formates.
  - Disque virtuel : formate par son pilote (KrnDiskCtl 22), en memoire.
  - Fichier image : image de disquette de la taille choisie (1,44 Mo par
    defaut), ecrite comme une disquette (FAT12).

  Les ecritures se font par blocs de 64 secteurs au plus, en cedant le
  processeur entre deux blocs : le bureau reste utilisable pendant le
  formatage. La progression est affichee en pour cent.

  Codes de sortie : 0 formatage termine, 1 erreur pendant le formatage,
  2 format ou systeme de fichiers refuse, 3 unite introuvable ou interdite,
  4 abandon (reponse Non).

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program Format;

{$R-,S-,I-}

Uses DOS;

Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

Var
  English  : Boolean;
  CurPhase : String;
  LastPct  : LongInt;

Function TL(Const Fr, En : String) : String;
Begin
  If English Then TL := En Else TL := Fr;
End;

{ Progression de l'etape en cours : "  45 % Ecriture des zeros" }
Procedure EngProgress; Forward;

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
{ Commande FORMAT                                                      }
{ ==================================================================== }

Procedure EngProgress;
Var P : LongInt;
Begin
  If (CurPhase = '') Or (EngWork <= 0) Then Exit;
  If EngWork > 20000000 Then P := (EngDone Div 100) * 100 Div (EngWork Div 100)
  Else P := EngDone * 100 Div EngWork;
  If P > 100 Then P := 100;
  If P = LastPct Then Exit;
  LastPct := P;
  Write(#13'  ', P : 3, ' % ', CurPhase, '   ');
End;

Procedure Phase(Const S : String);
Begin
  If CurPhase <> '' Then WriteLn(#13'  100 % ', CurPhase, '   ');
  CurPhase := S;
  LastPct := -1;
  EngDone := 0;
  EngWork := 0;
  If S <> '' Then EngProgress;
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

{ Taille en octets, Ko ou Mo (secteurs de 512 octets) }
Function SizeStr(Secs : LongInt) : String;
Begin
  If Secs < 20480 Then SizeStr := IStr(Secs Div 2) + ' Ko'
  Else SizeStr := IStr(Secs Div 2048) + ' Mo';
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    19 : ErrText := TL('disque prot'#130'g'#130' en '#130'criture', 'write-protected disk');
    29 : ErrText := TL('erreur d'''#130'criture', 'write fault');
    30 : ErrText := TL('erreur de lecture', 'read fault');
    95 : ErrText := TL('interrompu', 'interrupted');
    15 : ErrText := TL('unit'#130' invalide', 'invalid drive');
    124 : ErrText := TL('pilote de syst'#138'me de fichiers absent', 'file system driver not loaded');
  Else
    ErrText := TL('erreur ', 'error ') + IStr(R);
  End;
End;

Procedure Help;
Begin
  WriteLn(TL('FORMAT - formate une disquette, une partition de disque dur, une cl'#130' USB,',
             'FORMAT - formats a diskette, a hard disk partition, a USB key,'));
  WriteLn(TL('         le disque virtuel ou un fichier image de disquette.',
             '         the RAM disk or a diskette image file.'));
  WriteLn;
  WriteLn(TL('Syntaxe : FORMAT unit'#130': [/FS:syst'#138'me] [/V:nom] [/Q] [/F:taille] [/Y]',
             'Syntax: FORMAT drive: [/FS:system] [/V:label] [/Q] [/F:size] [/Y]'));
  WriteLn(TL('          FORMAT fichier [/F:taille] [/V:nom]', '        FORMAT file [/F:size] [/V:label]'));
  WriteLn(TL('          FORMAT A: [360|720|1200|1440|2880] [NV]', '        FORMAT A: [360|720|1200|1440|2880] [NV]'));
  WriteLn;
  WriteLn(TL('  /FS:nom    HPFS, NTFS, FAT32, FAT16, FAT12 ou FAT (selon la taille)',
             '  /FS:name   HPFS, NTFS, FAT32, FAT16, FAT12 or FAT (by size)'));
  WriteLn(TL('  /V:nom     nom de volume', '  /V:label   volume label'));
  WriteLn(TL('  /Q         formatage rapide (structures du syst'#138'me de fichiers seulement)',
             '  /Q         quick format (file system structures only)'));
  WriteLn(TL('  /F:taille  disquette : 360, 720, 1200, 1440 ou 2880 Ko',
             '  /F:size    diskette: 360, 720, 1200, 1440 or 2880 KB'));
  WriteLn(TL('  /Y         sans confirmation', '  /Y         no confirmation'));
  WriteLn(TL('  NV         disquette : sans lecture de contr'#147'le des pistes',
             '  NV         diskette: no track verification'));
  WriteLn(TL('  fichier    fichier image de disquette (cr'#130#130' ou remplac'#130')',
             '  file       diskette image file (created or replaced)'));
End;

Var
  Target, FsWant, Lbl, A, U : String;
  Quick, NoAsk, NoVerify, HasLbl : Boolean;
  SizeKb, I, R, Drv, Kind, CmosT, Letter : LongInt;
  Info : Array[0..11] Of LongInt;
  Par : Array[0..3] Of LongInt;
  Fsi : Array[0..5] Of LongInt;
  Answer, FsdName : String;
  Env : String;

{ Demander confirmation (O/N) }
Function Confirm(Const Msg : String) : Boolean;
Begin
  Confirm := True;
  If NoAsk Then Exit;
  WriteLn(Msg);
  Write(TL('Voulez-vous continuer (O/N) ? ', 'Proceed with format (Y/N)? '));
  ReadLn(Answer);
  Answer := UpS(Answer);
  Confirm := (Answer <> '') And ((Answer[1] = 'O') Or (Answer[1] = 'Y'));
End;

Procedure Finish(Code : LongInt);
Begin
  Phase('');
  Halt(Code);
End;

{ Disquette dans le lecteur A: ou fichier image }
Procedure DoFloppy(ImageFile : Boolean);
Begin
  If ImageFile Then
  Begin
    If SizeKb = 0 Then SizeKb := 1440;
    Kind := FloppyKind(SizeKb);
    If Kind < 0 Then
    Begin
      WriteLn(TL('Format de disquette inconnu : ', 'Unknown diskette format: '), SizeKb, ' Ko');
      Halt(2);
    End;
    Assign(EngFile, Target);
    Rewrite(EngFile, 1);
    If IOResult <> 0 Then
    Begin
      WriteLn(TL('Impossible de cr'#130'er le fichier ', 'Cannot create file '), Target);
      Halt(3);
    End;
    EngFloppy(2, Kind);
    WriteLn(TL('Formatage du fichier d''image ', 'Formatting image file '), Target, ' (', FlKb[Kind], ' Ko)');
    Phase(TL('Ecriture de l''image', 'Writing the image'));
    R := EngWipe(False);
  End
  Else
  Begin
    CmosT := KDisk(20, 0, 0);
    If CmosT <= 0 Then
    Begin
      WriteLn(TL('Le lecteur de disquettes A: n''existe pas.', 'Diskette drive A: does not exist.'));
      Halt(3);
    End;
    If SizeKb = 0 Then
      Case CmosT Of
        1 : SizeKb := 360;
        2 : SizeKb := 1200;
        3 : SizeKb := 720;
        5, 6 : SizeKb := 2880;
      Else
        SizeKb := 1440;
      End;
    Kind := FloppyKind(SizeKb);
    If (Kind < 0) Or Not FloppyAllowed(CmosT, Kind) Then
    Begin
      WriteLn(TL('Le format demand'#130' ne peut pas '#136'tre utilis'#130' sur cette unit'#130' de disque !',
                 'The requested format cannot be used on this drive!'));
      Halt(2);
    End;
    If Not Confirm(TL('Ins'#130'rez une nouvelle disquette dans l''unit'#130' A: ; ' +
                      'toutes les donn'#130'es qu''elle contient seront perdues.',
                      'Insert a new diskette in drive A:; all data on it will be lost.')) Then Halt(4);
    EngFloppy(1, Kind);
    WriteLn(TL('Formatage de ', 'Formatting '), FlKb[Kind], TL(' Ko', ' KB'));
    R := 0;
    If Not Quick Then
    Begin
      If NoVerify Then Phase(TL('Formatage des pistes', 'Formatting tracks'))
      Else Phase(TL('Formatage et contr'#147'le des pistes', 'Formatting and verifying tracks'));
      R := FloppyTracks(Not NoVerify);
    End;
  End;
  If R = 0 Then
  Begin
    Phase(TL('Ecriture du secteur d''amorce et des FAT', 'Writing boot sector and FATs'));
    R := FloppyFormatVol(Kind, Lbl);
  End;
  Phase('');
  If ImageFile Then Close(EngFile) Else KDisk(20, 4, 0);
  If R <> 0 Then
  Begin
    WriteLn(TL('Une erreur a interrompu le formatage : ', 'Format failed: '), ErrText(R));
    Halt(1);
  End;
  WriteLn(TL('Formatage termin'#130'.', 'Format complete.'));
  WriteLn((EngTot - 1 - 2 * FlFat[Kind] - FlRoot[Kind] Div 16) * 512 : 12,
          TL(' octets d''espace disque total', ' bytes total disk space'));
  Halt(0);
End;

BEGIN
  Env := GetEnv('LANGUAGE');
  If (Env <> '') And (Env[1] = '"') Then Delete(Env, 1, 1);
  English := UpS(Copy(Env, 1, 2)) = 'EN';
  Target := ''; FsWant := ''; Lbl := '';
  Quick := False; NoAsk := False; NoVerify := False; HasLbl := False;
  SizeKb := 0;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := UpS(A);
    If (U = '/?') Or (U = '/H') Or (U = '-H') Or (U = '--HELP') Then
    Begin
      Help;
      Halt(0);
    End
    Else If Copy(U, 1, 4) = '/FS:' Then FsWant := Copy(U, 5, 8)
    Else If Copy(U, 1, 3) = '/V:' Then
    Begin
      Lbl := Copy(A, 4, 32);
      HasLbl := True;
    End
    Else If U = '/Q' Then Quick := True
    Else If U = '/Y' Then NoAsk := True
    Else If Copy(U, 1, 3) = '/F:' Then Val(Copy(U, 4, 5), SizeKb, R)
    Else If U = '/F' Then
    Else If U = 'NV' Then NoVerify := True
    Else If (U = '360') Or (U = '720') Or (U = '1200') Or (U = '1440') Or (U = '2880') Then Val(U, SizeKb, R)
    Else If Target = '' Then Target := A
    Else
    Begin
      WriteLn(TL('Param'#138'tre invalide : ', 'Invalid parameter: '), A);
      Halt(2);
    End;
  End;
  If Target = '' Then
  Begin
    WriteLn(TL('Param'#138'tre obligatoire absent (unit'#130' ou fichier).', 'Required parameter missing (drive or file).'));
    WriteLn(TL('Tapez FORMAT /? pour l''aide.', 'Type FORMAT /? for help.'));
    Halt(2);
  End;
  CurPhase := '';
  If FmBuf = 0 Then FmBuf := HAlloc(32768);
  InitUpper;
  If (Length(Target) <> 2) Or (Target[2] <> ':') Then DoFloppy(True);
  Drv := Ord(UpCase(Target[1])) - 65;
  If (Drv < 0) Or (Drv > 25) Then
  Begin
    WriteLn(TL('Unit'#130' invalide : ', 'Invalid drive: '), Target);
    Halt(3);
  End;
  If Drv = 1 Then
  Begin
    WriteLn(TL('Le lecteur de disquettes B: n''existe pas.', 'Diskette drive B: does not exist.'));
    Halt(3);
  End;
  If Drv = 0 Then DoFloppy(False);
  { partition d'un disque ou disque virtuel }
  FillChar(Info, SizeOf(Info), 0);
  If KDisk(17, Drv, LongInt(@Info)) <> 0 Then
  Begin
    If (Drv = 2) Or (Drv = KDisk(12, 0, 0)) Then
      WriteLn(TL('L''unit'#130' ', 'Drive '), Chr(65 + Drv), TL(': est le CD-ROM ou l''unit'#130' du syst'#138'me : elle ne peut pas '#136'tre format'#130'e.',
              ': is the CD-ROM or the system drive: it cannot be formatted.'))
    Else
      WriteLn(TL('L''unit'#130' ', 'Drive '), Chr(65 + Drv), TL(': n''est pas une partition locale d''un disque.',
              ': is not a local disk partition.'));
    Halt(3);
  End;
  FsdName := '';
  I := LongInt(@Info) + 16;
  While (Length(FsdName) < 15) And (RdB(I + Length(FsdName)) <> 0) Do
    FsdName := FsdName + Chr(RdB(I + Length(FsdName)));
  If (Drv = 2) And (KDisk(10, 0, 0) = 1) Then
  Begin
    WriteLn(TL('L''unit'#130' C: porte le syst'#138'me en service : elle ne peut pas '#136'tre format'#130'e.',
               'Drive C: holds the running system: it cannot be formatted.'));
    Halt(3);
  End;
  If FsWant = '' Then
  Begin
    FsWant := UpS(FsdName);
    If FsWant = 'FAT32' Then FsWant := 'FAT';
  End;
  If (FsWant <> 'HPFS') And (FsWant <> 'NTFS') And (FsWant <> 'FAT') And (FsWant <> 'FAT12') And
     (FsWant <> 'FAT16') And (FsWant <> 'FAT32') Then
  Begin
    WriteLn(TL('Syst'#138'me de fichiers inconnu : ', 'Unknown file system: '), FsWant);
    Halt(2);
  End;
  WriteLn(TL('Type du syst'#138'me de fichiers actuel : ', 'The type of the file system is '), FsdName, '.');
  WriteLn(TL('Nouveau syst'#138'me de fichiers : ', 'New file system: '), FsWant, ' (', SizeStr(Info[2]), ').');
  If Not Confirm(TL('AVERTISSEMENT ! Toutes les donn'#130'es de l''unit'#130' ', 'WARNING! All data on drive ') +
                 Chr(65 + Drv) + TL(': seront perdues.', ': will be lost.')) Then Halt(4);
  If Info[0] = 2 Then
  Begin
    { disque virtuel : formatage par le pilote, en memoire }
    If FsWant = 'FAT' Then FsWant := 'FAT32';
    If (FsWant = 'FAT12') Or (FsWant = 'FAT16') Then FsWant := 'FAT32';
    EngFsName := FsWant;
    FsWant := FsWant + #0;
    Lbl := Lbl + #0;
    Par[0] := LongInt(@FsWant[1]);
    If HasLbl Then Par[1] := LongInt(@Lbl[1]) Else Par[1] := 0;
    WriteLn(TL('Formatage du disque virtuel...', 'Formatting the RAM disk...'));
    R := KDisk(22, Drv, LongInt(@Par));
    If R <> 0 Then
    Begin
      WriteLn(TL('Une erreur a interrompu le formatage : ', 'Format failed: '), ErrText(R));
      Halt(1);
    End;
    Letter := Drv;
  End
  Else
  Begin
    EngMode := 0;
    EngStart := Info[1];
    EngTot := Info[2];
    EngDisk := Info[8];
    KDisk(8, 0, 0);
    R := KDisk(6, EngDisk, EngStart);
    If R <> 0 Then
    Begin
      WriteLn(TL('Impossible de d'#130'monter l''unit'#130' : ', 'Cannot dismount the drive: '), ErrText(R));
      Halt(3);
    End;
    R := 0;
    EngBad := 0;
    If Not Quick Then
    Begin
      Phase(TL('Effacement et contr'#147'le de la surface', 'Erasing and verifying the surface'));
      R := EngWipe(True);
    End;
    If R = 0 Then
    Begin
      Phase(TL('Ecriture des structures ', 'Writing the structures of ') + FsWant);
      R := EngFormat(FsWant, Lbl);
    End;
    Phase('');
    If R = 0 Then EngSetPartType;
    { remonter la partition sur la meme lettre }
    Par[0] := EngStart; Par[1] := EngTot; Par[2] := Drv; Par[3] := 0;
    I := KDisk(21, EngDisk, LongInt(@Par));
    Letter := Par[2];
    If R <> 0 Then
    Begin
      WriteLn(TL('Une erreur a interrompu le formatage : ', 'Format failed: '), ErrText(R));
      Halt(1);
    End;
    If (I <> 0) Or (Letter < 0) Then
    Begin
      WriteLn(TL('Le volume est format'#130' mais n''a pas pu '#136'tre remont'#130' (erreur ',
                 'The volume is formatted but could not be mounted (error '), I, ').');
      Halt(1);
    End;
  End;
  WriteLn(TL('Formatage termin'#130' : ', 'Format complete: '), EngFsName, TL(' sur l''unit'#130' ', ' on drive '),
          Chr(65 + Letter), ':');
  If Letter <> Drv Then
    WriteLn(TL('(la lettre ', '(drive letter '), Chr(65 + Drv), TL(': '#130'tait prise : le volume est mont'#130' sur ',
            ': was taken: the volume is mounted on '), Chr(65 + Letter), ':)');
  FillChar(Fsi, SizeOf(Fsi), 0);
  If DosQueryFSInfo(Letter + 1, 1, LongInt(@Fsi), SizeOf(Fsi)) = 0 Then
  Begin
    I := (Fsi[4] And $FFFF) Div 512;
    WriteLn(Fsi[2] * Fsi[1] * I Div 2 : 10, TL(' Ko d''espace disque total', ' KB total disk space'));
    WriteLn(Fsi[3] * Fsi[1] * I Div 2 : 10, TL(' Ko disponibles', ' KB available'));
  End;
  If EngBad > 0 Then
    WriteLn(EngBad * 512 : 12, TL(' octets dans des secteurs d'#130'fectueux', ' bytes in bad sectors'));
  Halt(0);
END.
