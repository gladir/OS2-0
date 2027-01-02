{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TAR - clone de la commande tar de GNU : creation, liste,
  extraction, comparaison, ajout, mise a jour, concatenation et
  suppression dans des archives tar (gnu, oldgnu, pax, ustar, v7),
  avec la compression gzip, bzip2, xz, lzma, lzip et compress integree.
}

{ TAR est une commande en mode texte d'OS2-Zero qui reprend la commande
  tar(1) de GNU tar 1.35 : memes modes, memes options (trois styles :
  traditionnel "tar cvf a.tar rep", court "-c -v -f a.tar", long
  "--create --file=a.tar", avec les abreviations sans ambiguite des
  options longues), memes formats d'archive et memes codes de sortie
  (0 succes, 1 fichiers differents ou modifies, 2 erreur fatale).

  Modes : -A (--catenate), -c (--create), -d (--diff), --delete,
  -r (--append), -t (--list), --test-label, -u (--update),
  -x (--extract), --show-defaults, --help, --usage, --version.

  Organisation du source (un seul fichier, aucune unite) :
  - le moteur de compression "Mt*" vient de APPS/ARCHIVE.PAS (Archiveur
    d'OS2-Zero) : entrees-sorties par DOSCALLS, Inflate et Deflate
    (gzip), bzip2, LZMA et LZMA2 (xz, lzma, lzip), LZW (compress),
    CRC-32, conversion page 850 <-> UTF-8 ;
  - la partie TAR : listes de chaines, messages, etat des fichiers,
    options, jokers et expressions regulieres (--transform),
    lecture et ecriture des en-tetes, compression, operations.

  Lecture d'une archive : le premier bloc dit si l'archive est
  compressee (gzip 1F 8B, compress 1F 9D, bzip2 "BZh", xz FD "7zXZ",
  lzip "LZIP", lzma 5D...) ; une archive compressee est decompressee
  dans un fichier temporaire, puis lue bloc par bloc (512 octets).
  Les en-tetes reconnus : ustar ("ustar" 00), GNU ("ustar  "), v7,
  noms longs GNU (././@LongLink, types L et K), en-tetes etendus pax
  (x et g : path, linkpath, size, mtime, uid, gid, uname, gname et les
  cles GNU.sparse.*), fichiers creux GNU (type S), etiquette de volume
  (type V), nombres en octal ou en base 256, somme de controle signee
  ou non signee. Les noms en UTF-8 sont convertis en page 850.

  Creation : l'archive est ecrite par enregistrements de -b x 512
  octets (20 par defaut), terminee par deux blocs nuls. Le format par
  defaut est gnu (comme GNU tar) ; un nom de plus de 100 caracteres
  passe dans un en-tete ././@LongLink (gnu, oldgnu), dans le prefixe
  (ustar) ou dans un en-tete pax. Avec -z, -j, -J, -Z, --lzma, --lzip
  ou -a, l'archive est d'abord ecrite dans un fichier temporaire puis
  compressee. -I PROG passe par un programme externe (PROG < entree >
  sortie, et PROG -d pour lire). zstd et lzop ne sont pas integres :
  message clair et code 2 (utiliser -I).

  -r, -u, -A et --delete modifient l'archive en place ; une archive
  compressee est decompressee, modifiee puis recompressee (GNU tar
  refuse ce cas).

  Noms : dans l'archive, les repertoires sont separes par '/' ; sur le
  disque d'OS2-Zero par '\'. A la creation, l'unite ("C:") et les '/'
  de tete sont retires (sauf -P) ; a l'extraction, un nom qui
  contient ".." est refuse et les '/' de tete sont retires, comme
  dans GNU tar : rien ne sort du repertoire de destination (-C).

  Ce qui n'a pas de sens sous OS2-Zero est accepte sans effet et
  documente : bandes et peripheriques distants (--rmt-command,
  --rsh-command, --force-local), ACL, SELinux, attributs etendus,
  proprietaires Unix (uid et gid 0, utilisateur et groupe "root",
  sauf --owner et --group). Les liens symboliques d'une archive sont
  remplaces a l'extraction par une copie de leur cible (ou un
  avertissement), les liens physiques par une copie. Les archives
  multivolumes (-M, -L, -F) sont refusees avec un message.

  Limites : noms de 255 caracteres au plus (chaines courtes), fichiers
  de moins de 2 Go. Les dates DOS sont lues comme du temps universel.

  Le programme se compile aussi avec Free Pascal sous Linux
  (fpc -O1 TAR.PAS) pour les essais d'echange avec GNU tar ; les
  messages en page 850 y sont convertis en UTF-8.

  Inspire aussi de KERNEL32/USR/TAR.PAS de LINUX-0 (depot de l'auteur).
}

Program Tar;

{$R-,S-,I-}
{$IFNDEF OS2PC}
Uses BaseUnix, Unix, TermIO;
{$ENDIF}
{$IFDEF OS2PC}
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCopy(PSrc, PDst, Opt : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}
Const AE_OK = 0; AE_OPEN = 1; AE_FORMAT = 2; AE_METHOD = 3; AE_CRC = 4; AE_WRITE = 5; AE_CANCEL = 6; AE_READONLY = 7; AE_MEM = 8;
Var ArcProgDone, ArcCancel : LongInt;
{ ---------------------------------------------------------------------
  Types et etat internes du moteur (prefixe Mt)
  --------------------------------------------------------------------- }

Const
  MtBufSz = 65536;
  MtNoLimit = $7FFFFFFF;
  { methodes internes (P3 des entrees, decodeur a employer) }
  MM_STORE = 0; MM_SHRINK = 1; MM_REDUCE = 2; MM_IMPLODE = 6;
  MM_DEFLATE = 8; MM_DEFLATE64 = 9; MM_BZIP2 = 12; MM_LZMA = 14;
  MM_LH1 = 101; MM_LH4 = 104; MM_LH5 = 105; MM_LH6 = 106; MM_LH7 = 107;
  MM_LZS = 110; MM_LZ5 = 111; MM_LZ4 = 112; MM_LHD = 113;
  MM_ARJ1 = 121; MM_ARJ2 = 122; MM_ARJ3 = 123; MM_ARJ4 = 124;
  MM_ARCPACK = 133; MM_ARCSQ = 134; MM_ARCCR5 = 135; MM_ARCCR6 = 136;
  MM_ARCCR7 = 137; MM_ARCCR8 = 138; MM_ARCSQSH = 139;
  MM_ZOOLZW = 151; MM_ZOOLZH = 152;
  MM_GZ = 160; MM_BZ2 = 161; MM_ZLZW = 162; MM_XZ = 163; MM_LZMAALONE = 164;
  MM_LINK = 170; MM_UNKNOWN = 199;

Type
  TMtBytes = Array[0..$7FFFFFF] Of Byte;
  PMtBytes = ^TMtBytes;
  TMtWords = Array[0..$3FFFFFF] Of Word;
  PMtWords = ^TMtWords;
  TMtLongs = Array[0..$1FFFFFF] Of LongInt;
  PMtLongs = ^TMtLongs;

  TMtFind = Record
    H     : LongInt;
    {$IFDEF OS2PC}
    Buf   : Array[0..319] Of Byte;
    {$ELSE}
    D     : Pointer;
    Dir   : String;
    {$ENDIF}
    Name  : String;
    IsDir : Boolean;
    Size, Time, Attr : LongInt;
  End;

Var
  MtErr      : LongInt;       { AE_* de l'operation en cours }
  MtReady    : Boolean;
  MtZBuf     : Array[0..299] Of Char;
  MtZBuf2    : Array[0..299] Of Char;
  MtCrcTab   : Array[0..255] Of LongInt;   { CRC-32 (ZIP, ARJ, GZIP...) }
  MtCrcBTab  : Array[0..255] Of LongInt;   { CRC-32 direct (BZIP2) }
  MtCrc16Tab : Array[0..255] Of Word;      { CRC-16 (ARC, LZH, ZOO) }
  MtC64Lo, MtC64Hi : Array[0..255] Of LongInt;  { CRC-64 (XZ) }
  MtTmpFile  : String;        { fichier temporaire de l'archive ouverte }
  MtArcH     : LongInt;       { archive ouverte (lecture), -1 sinon }
  MtSeed     : LongInt;

{ ---------------------------------------------------------------------
  Petits outils
  --------------------------------------------------------------------- }

Function MtNum(L : LongInt) : String;
Var S : String;
Begin
  Str(L, S);
  MtNum := S;
End;

Function MtUp(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  MtUp := S;
End;

{ noms de fichiers : page de code 850 (OS2-Zero) <-> UTF-8 (Linux, ZIP
  avec le drapeau 11, TAR et CPIO recents) }
Const
  MtCp850U : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7,
    $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA,
    $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE,
    $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE,
    $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

{ UTF-8 -> 850 ; S est rendue telle quelle si elle n'est pas en UTF-8
  valide ; un caractere absent de la page 850 devient '_' }
Function MtToCp850(Const S : String) : String;
Var T : String; K, C, U, N, J : LongInt; Hi : Boolean;
Begin
  MtToCp850 := S;
  Hi := False;
  For K := 1 To Length(S) Do If Ord(S[K]) >= 128 Then Hi := True;
  If Not Hi Then Exit;
  T := ''; K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then Begin T := T + S[K]; Inc(K); Continue; End;
    If (C And $E0) = $C0 Then Begin U := C And $1F; N := 1; End
    Else If (C And $F0) = $E0 Then Begin U := C And $0F; N := 2; End
    Else If (C And $F8) = $F0 Then Begin U := C And $07; N := 3; End
    Else Exit;
    If K + N > Length(S) Then Exit;
    For J := 1 To N Do
    Begin
      C := Ord(S[K + J]);
      If (C And $C0) <> $80 Then Exit;
      U := (U Shl 6) Or (C And $3F);
    End;
    Inc(K, N + 1);
    C := 0;
    For J := 128 To 255 Do If MtCp850U[J] = U Then Begin C := J; Break; End;
    If C = 0 Then T := T + '_' Else T := T + Chr(C);
  End;
  MtToCp850 := T;
End;

{ 850 -> UTF-8 }
Function MtToUtf8(Const S : String) : String;
Var T : String; K, U : LongInt;
Begin
  T := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then T := T + S[K]
    Else
    Begin
      U := MtCp850U[Ord(S[K])];
      If U < $800 Then T := T + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else T := T + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  End;
  MtToUtf8 := T;
End;

Function MtLow(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  MtLow := S;
End;

Function MtHex(L, N : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := Dg[(L And 15) + 1] + S;
    L := L Shr 4;
  End;
  MtHex := S;
End;

Function MtULess(A, B : LongInt) : Boolean;   { A < B sans signe }
Begin
  MtULess := (A Xor LongInt($80000000)) < (B Xor LongInt($80000000));
End;

Function MtRd16(P : PMtBytes; O : LongInt) : LongInt;
Begin
  MtRd16 := P^[O] Or (LongInt(P^[O + 1]) Shl 8);
End;

Function MtRd32(P : PMtBytes; O : LongInt) : LongInt;
Begin
  MtRd32 := P^[O] Or (LongInt(P^[O + 1]) Shl 8) Or (LongInt(P^[O + 2]) Shl 16) Or
            (LongInt(P^[O + 3]) Shl 24);
End;

Procedure MtWr16(P : PMtBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure MtWr32(P : PMtBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

{ nom en '\' sans '\' initial ni final, '/' convertis }
Function MtCleanName(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  While (Length(S) > 0) And (S[1] = '\') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  K := Pos('\\', S);
  While K > 0 Do
  Begin
    Delete(S, K, 1);
    K := Pos('\\', S);
  End;
  While (Length(S) >= 2) And (S[1] = '.') And (S[2] = '\') Do Delete(S, 1, 2);
  MtCleanName := S;
End;

Function MtBaseName(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  MtBaseName := Copy(S, K + 1, 255);
End;

Function MtDirName(Const S : String) : String;   { '' si aucun repertoire }
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  If K = 0 Then MtDirName := ''
  Else If S[K] = ':' Then MtDirName := Copy(S, 1, K)
  Else MtDirName := Copy(S, 1, K - 1);
End;

Function MtJoin(Const D, N : String) : String;
Begin
  If D = '' Then MtJoin := N
  Else If (D[Length(D)] = '\') Or (D[Length(D)] = '/') Or (D[Length(D)] = ':') Then MtJoin := D + N
  Else MtJoin := D + '\' + N;
End;

Function MtExt(Const S : String) : String;    { '.EXT' en majuscules }
Var K : LongInt; B : String;
Begin
  B := MtBaseName(S);
  K := Length(B);
  While (K > 0) And (B[K] <> '.') Do Dec(K);
  If K = 0 Then MtExt := '' Else MtExt := MtUp(Copy(B, K, 255));
End;

Function MtStripExt(Const S : String) : String;
Var K : LongInt; B : String;
Begin
  B := MtBaseName(S);
  K := Length(B);
  While (K > 0) And (B[K] <> '.') Do Dec(K);
  If K <= 1 Then MtStripExt := B Else MtStripExt := Copy(B, 1, K - 1);
End;

{ dates : format DOS (date Shl 16 Or heure) <-> temps Unix (UTC) }
Function MtDaysOfMonth(Y, M : LongInt) : LongInt;
Begin
  Case M Of
    4, 6, 9, 11 : MtDaysOfMonth := 30;
    2 : If ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Then MtDaysOfMonth := 29
        Else MtDaysOfMonth := 28;
  Else
    MtDaysOfMonth := 31;
  End;
End;

Function MtDosToUnix(D : LongInt) : LongInt;
Var Y, M, Dy, H, Mi, S, Days, K : LongInt;
Begin
  Y := 1980 + ((D Shr 25) And 127); M := (D Shr 21) And 15; Dy := (D Shr 16) And 31;
  H := (D Shr 11) And 31; Mi := (D Shr 5) And 63; S := (D And 31) * 2;
  If (M < 1) Or (M > 12) Then M := 1;
  If Dy < 1 Then Dy := 1;
  Days := 0;
  For K := 1970 To Y - 1 Do
    If ((K Mod 4 = 0) And (K Mod 100 <> 0)) Or (K Mod 400 = 0) Then Inc(Days, 366) Else Inc(Days, 365);
  For K := 1 To M - 1 Do Inc(Days, MtDaysOfMonth(Y, K));
  Inc(Days, Dy - 1);
  MtDosToUnix := Days * 86400 + H * 3600 + Mi * 60 + S;
End;

Function MtUnixToDos(T : LongInt) : LongInt;
Var Days, Secs, Y, M, N : LongInt;
Begin
  If T < 315532800 Then T := 315532800;           { 1er janvier 1980 }
  Days := T Div 86400; Secs := T Mod 86400;
  Y := 1970;
  Repeat
    If ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Then N := 366 Else N := 365;
    If Days >= N Then Begin Dec(Days, N); Inc(Y); End;
  Until Days < N;
  M := 1;
  While Days >= MtDaysOfMonth(Y, M) Do
  Begin
    Dec(Days, MtDaysOfMonth(Y, M));
    Inc(M);
  End;
  If Y > 2107 Then Y := 2107;
  MtUnixToDos := (((Y - 1980) Shl 25) Or (M Shl 21) Or ((Days + 1) Shl 16)) Or
                 ((Secs Div 3600) Shl 11) Or (((Secs Mod 3600) Div 60) Shl 5) Or ((Secs Mod 60) Div 2);
End;

{ ---------------------------------------------------------------------
  Sommes de controle
  --------------------------------------------------------------------- }

Procedure MtInitCrc;
Var I, J, C, Lo, Hi, T : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
    MtCrcTab[I] := C;
    C := I Shl 24;
    For J := 1 To 8 Do
      If (C And LongInt($80000000)) <> 0 Then C := (C Shl 1) Xor $04C11DB7 Else C := C Shl 1;
    MtCrcBTab[I] := C;
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor $A001 Else C := C Shr 1;
    MtCrc16Tab[I] := C;
    Lo := I; Hi := 0;
    For J := 1 To 8 Do
    Begin
      T := Lo And 1;
      Lo := (Lo Shr 1) Or (Hi Shl 31);
      Hi := Hi Shr 1;
      If T <> 0 Then
      Begin
        Lo := Lo Xor LongInt($D7870F42);
        Hi := Hi Xor LongInt($C96C5795);
      End;
    End;
    MtC64Lo[I] := Lo; MtC64Hi[I] := Hi;
  End;
End;

{ CRC-32 courant (registre deja inverse : depart $FFFFFFFF) }
Function MtCrc32Buf(C : LongInt; P : PMtBytes; N : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do C := MtCrcTab[(C Xor P^[K]) And 255] Xor (C Shr 8);
  MtCrc32Buf := C;
End;

Function MtCrc16Buf(C : LongInt; P : PMtBytes; N : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do C := MtCrc16Tab[(C Xor P^[K]) And 255] Xor (C Shr 8);
  MtCrc16Buf := C And $FFFF;
End;

Function MtRandom : LongInt;
Begin
  MtSeed := MtSeed * 1103515245 + 12345;
  MtRandom := (MtSeed Shr 16) And $7FFF;
End;

{ ---------------------------------------------------------------------
  Couche d'entrees-sorties (DOSCALLS sous OS2PC, BaseUnix sous Linux)
  Les chemins du moteur s'ecrivent avec '\' ; sous Linux ils deviennent '/'.
  --------------------------------------------------------------------- }

Function MtZ(Const S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    MtZBuf[K - 1] := S[K];
    {$IFNDEF OS2PC}
    If S[K] = '\' Then MtZBuf[K - 1] := '/';
    {$ENDIF}
  End;
  MtZBuf[Length(S)] := #0;
  MtZ := LongInt(@MtZBuf);
End;

Function MtZ2(Const S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    MtZBuf2[K - 1] := S[K];
    {$IFNDEF OS2PC}
    If S[K] = '\' Then MtZBuf2[K - 1] := '/';
    {$ENDIF}
  End;
  MtZBuf2[Length(S)] := #0;
  MtZ2 := LongInt(@MtZBuf2);
End;

{$IFNDEF OS2PC}
Function MtPC(Const S : String) : PChar;
Begin
  MtZ(S);
  MtPC := PChar(@MtZBuf);
End;
{$ENDIF}

Function FOpenRead(Const N : String) : LongInt;
Var H, A : LongInt;
Begin
  {$IFDEF OS2PC}
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then H := -1;
  FOpenRead := H;
  {$ELSE}
  H := fpOpen(MtPC(N), O_RDONLY);
  If H < 0 Then H := -1;
  A := 0;
  FOpenRead := H;
  {$ENDIF}
End;

Function FCreate(Const N : String) : LongInt;
Var H, A : LongInt;
Begin
  {$IFDEF OS2PC}
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then H := -1;
  FCreate := H;
  {$ELSE}
  H := fpOpen(MtPC(N), O_RDWR Or O_CREAT Or O_TRUNC, &644);
  If H < 0 Then H := -1;
  A := 0;
  FCreate := H;
  {$ENDIF}
End;

Function FRead(H : LongInt; P : Pointer; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  If N <= 0 Then Begin FRead := 0; Exit; End;
  {$IFDEF OS2PC}
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then A := -1;
  FRead := A;
  {$ELSE}
  A := fpRead(H, P, N);
  FRead := A;
  {$ENDIF}
End;

Function FWrite(H : LongInt; P : Pointer; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  If N <= 0 Then Begin FWrite := 0; Exit; End;
  {$IFDEF OS2PC}
  A := 0;
  If DosWrite(H, LongInt(P), N, LongInt(@A)) <> 0 Then A := -1;
  FWrite := A;
  {$ELSE}
  A := fpWrite(H, P, N);
  FWrite := A;
  {$ENDIF}
End;

Function FSeek(H, Pos : LongInt) : Boolean;
Var A : LongInt;
Begin
  {$IFDEF OS2PC}
  A := 0;
  FSeek := DosSetFilePtr(H, Pos, 0, LongInt(@A)) = 0;
  {$ELSE}
  A := fpLseek(H, Pos, Seek_Set);
  FSeek := A = Pos;
  {$ENDIF}
End;

Function FTell(H : LongInt) : LongInt;
Var A : LongInt;
Begin
  {$IFDEF OS2PC}
  A := 0;
  If DosSetFilePtr(H, 0, 1, LongInt(@A)) <> 0 Then A := -1;
  FTell := A;
  {$ELSE}
  FTell := fpLseek(H, 0, Seek_Cur);
  A := 0;
  {$ENDIF}
End;

Function FSize(H : LongInt) : LongInt;
Var Cur, Sz, A : LongInt;
Begin
  Cur := FTell(H);
  {$IFDEF OS2PC}
  Sz := 0; A := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@Sz)) <> 0 Then Sz := -1;
  DosSetFilePtr(H, Cur, 0, LongInt(@A));
  {$ELSE}
  Sz := fpLseek(H, 0, Seek_End);
  fpLseek(H, Cur, Seek_Set);
  A := 0;
  {$ENDIF}
  FSize := Sz;
End;

Function FTrunc(H, Size : LongInt) : Boolean;
Begin
  {$IFDEF OS2PC}
  FTrunc := DosSetFileSize(H, Size) = 0;
  {$ELSE}
  FTrunc := fpFTruncate(H, Size) = 0;
  {$ENDIF}
End;

Procedure FClose(H : LongInt);
Begin
  If H < 0 Then Exit;
  {$IFDEF OS2PC}
  DosClose(H);
  {$ELSE}
  fpClose(H);
  {$ENDIF}
End;

Function FDelete(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FDelete := DosDelete(MtZ(N)) = 0;
  {$ELSE}
  FDelete := fpUnlink(MtPC(N)) = 0;
  {$ENDIF}
End;

Function FRmDir(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FRmDir := DosDeleteDir(MtZ(N)) = 0;
  {$ELSE}
  FRmDir := fpRmdir(MtPC(N)) = 0;
  {$ENDIF}
End;

Function FRename(Const OldN, NewN : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FRename := DosMove(MtZ(OldN), MtZ2(NewN)) = 0;
  {$ELSE}
  MtZ(OldN); MtZ2(NewN);
  FRename := fpRename(PChar(@MtZBuf), PChar(@MtZBuf2)) = 0;
  {$ENDIF}
End;

Function FMkDir(Const N : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FMkDir := DosCreateDir(MtZ(N), 0) = 0;
  {$ELSE}
  FMkDir := fpMkdir(MtPC(N), &755) = 0;
  {$ENDIF}
End;

{ taille, date DOS et attributs DOS (10h = repertoire) ; Faux si absent }
Function FInfo(Const N : String; Var Size, DTime, Attr : LongInt) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..23] Of Byte;
Begin
  FInfo := False;
  If DosQueryPathInfo(MtZ(N), 1, LongInt(@B), 24) <> 0 Then Exit;
  DTime := (MtRd16(@B, 8) Shl 16) Or MtRd16(@B, 10);
  Size := MtRd32(@B, 12);
  Attr := MtRd32(@B, 20) And $37;
  FInfo := True;
End;
{$ELSE}
Var St : Stat;
Begin
  FInfo := False;
  If fpStat(MtPC(N), St) <> 0 Then Exit;
  Size := St.st_size;
  DTime := MtUnixToDos(St.st_mtime);
  Attr := $20;
  If fpS_ISDIR(St.st_mode) Then Attr := $10;
  If (St.st_mode And &200) = 0 Then Attr := Attr Or 1;
  FInfo := True;
End;
{$ENDIF}

Function FExists(Const N : String) : Boolean;
Var S, T, A : LongInt;
Begin
  FExists := FInfo(N, S, T, A);
End;

Function FIsDir(Const N : String) : Boolean;
Var S, T, A : LongInt;
Begin
  FIsDir := False;
  If FInfo(N, S, T, A) Then FIsDir := (A And $10) <> 0;
End;

Procedure FSetInfo(Const N : String; DTime, Attr : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..23] Of Byte; H, A : LongInt;
Begin
  If DosQueryPathInfo(MtZ(N), 1, LongInt(@B), 24) <> 0 Then Exit;
  If DTime <> 0 Then
  Begin
    MtWr16(@B, 8, DTime Shr 16);
    MtWr16(@B, 10, DTime And $FFFF);
  End;
  MtWr32(@B, 20, Attr And $27);
  { la date ne se change que par un handle (DosSetPathInfo d'OS2-Zero
    ne garde que les attributs) }
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, 1, $42, 0) = 0 Then
  Begin
    DosSetFileInfo(H, 1, LongInt(@B), 24);
    DosClose(H);
  End
  Else DosSetPathInfo(MtZ(N), 1, LongInt(@B), 24, 0);
End;
{$ELSE}
Var U : TUTimBuf; St : Stat; M : LongInt;
Begin
  If DTime <> 0 Then
  Begin
    U.actime := MtDosToUnix(DTime);
    U.modtime := U.actime;
    fpUtime(MtPC(N), @U);
  End;
  If fpStat(MtPC(N), St) = 0 Then
  Begin
    M := St.st_mode And &7777;
    If (Attr And 1) <> 0 Then M := M And Not &222 Else M := M Or &200;
    fpChmod(MtPC(N), M);
  End;
End;
{$ENDIF}

{ parcours d'un repertoire (sans . ni ..) }
Function MtFindFill(Var F : TMtFind) : Boolean;
{$IFDEF OS2PC}
Var K, L : LongInt;
Begin
  F.Attr := MtRd32(@F.Buf, 24);
  F.IsDir := (F.Attr And $10) <> 0;
  F.Size := MtRd32(@F.Buf, 16);
  F.Time := (MtRd16(@F.Buf, 12) Shl 16) Or MtRd16(@F.Buf, 14);
  L := F.Buf[28];
  F.Name := '';
  For K := 0 To L - 1 Do F.Name := F.Name + Chr(F.Buf[29 + K]);
  MtFindFill := (F.Name <> '.') And (F.Name <> '..') And (F.Name <> '');
End;
{$ELSE}
Begin
  MtFindFill := FInfo(F.Dir + '/' + F.Name, F.Size, F.Time, F.Attr);
  F.IsDir := (F.Attr And $10) <> 0;
  If (F.Name = '.') Or (F.Name = '..') Then MtFindFill := False;
End;
{$ENDIF}

Function MtFindNext(Var F : TMtFind) : Boolean;
Var N : LongInt;
{$IFNDEF OS2PC}
    E : PDirent; K : LongInt;
{$ENDIF}
Begin
  MtFindNext := False;
  {$IFDEF OS2PC}
  Repeat
    N := 1;
    If DosFindNext(F.H, LongInt(@F.Buf), 320, LongInt(@N)) <> 0 Then Exit;
    If N < 1 Then Exit;
  Until MtFindFill(F);
  MtFindNext := True;
  {$ELSE}
  N := 0;
  If F.D = Nil Then Exit;
  Repeat
    E := fpReadDir(PDir(F.D)^);
    If E = Nil Then Exit;
    F.Name := '';
    K := 0;
    While (K < 255) And (E^.d_name[K] <> #0) Do
    Begin
      F.Name := F.Name + E^.d_name[K];
      Inc(K);
    End;
  Until MtFindFill(F);
  MtFindNext := True;
  {$ENDIF}
End;

Function MtFindFirst(Const Dir : String; Var F : TMtFind) : Boolean;
Var N : LongInt;
Begin
  MtFindFirst := False;
  {$IFDEF OS2PC}
  F.H := -1; N := 1;
  If DosFindFirst(MtZ(MtJoin(Dir, '*')), LongInt(@F.H), $37, LongInt(@F.Buf), 320, LongInt(@N), 1) <> 0 Then
  Begin
    F.H := -1;
    Exit;
  End;
  If N < 1 Then Exit;
  If MtFindFill(F) Then MtFindFirst := True Else MtFindFirst := MtFindNext(F);
  {$ELSE}
  N := 0;
  F.Dir := Dir;
  F.D := fpOpenDir(MtPC(Dir));
  If F.D = Nil Then Exit;
  MtFindFirst := MtFindNext(F);
  {$ENDIF}
End;

Procedure MtFindClose(Var F : TMtFind);
Begin
  {$IFDEF OS2PC}
  If F.H <> -1 Then DosFindClose(F.H);
  F.H := -1;
  {$ELSE}
  If F.D <> Nil Then fpCloseDir(PDir(F.D)^);
  F.D := Nil;
  {$ENDIF}
End;

{ cree tous les repertoires d'un chemin }
Function MtMakePath(Const P : String) : Boolean;
Var D : String;
Begin
  MtMakePath := True;
  If (P = '') Or FIsDir(P) Then Exit;
  If (Length(P) = 2) And (P[2] = ':') Then Exit;
  D := MtDirName(P);
  If (D <> '') And (D <> P) Then MtMakePath(D);
  FMkDir(P);
  MtMakePath := FIsDir(P);
End;

{ repertoire des fichiers temporaires }
Function MtTempDir : String;
{$IFDEF OS2PC}
Var P : LongInt; S : String; B : PMtBytes; K : LongInt;
Begin
  S := '';
  P := 0;
  If DosScanEnv(MtZ('TEMP'), LongInt(@P)) = 0 Then
  Begin
    B := PMtBytes(P);
    K := 0;
    While (K < 200) And (B^[K] <> 0) Do
    Begin
      S := S + Chr(B^[K]);
      Inc(K);
    End;
  End;
  If (S = '') Or Not FIsDir(S) Then S := 'C:\TEMP';
  If Not FIsDir(S) Then FMkDir(S);
  If Not FIsDir(S) Then S := 'C:\';
  MtTempDir := S;
End;
{$ELSE}
Begin
  MtTempDir := '/tmp';
End;
{$ENDIF}

Function MtTempName(Const Dir, Ext : String) : String;
Var K : LongInt; N : String;
Begin
  K := 0;
  Repeat
    N := MtJoin(Dir, 'ARC' + MtHex(MtRandom * 7 + K, 5) + Ext);
    Inc(K);
  Until Not FExists(N) Or (K > 500);
  MtTempName := N;
End;

{ ---------------------------------------------------------------------
  Flux du moteur
  - lecteur d'entree (MtIn*) : l'archive (ou un fichier temporaire),
    par tampons de 64 Ko, avec une limite (taille compressee de l'entree)
    et le dechiffrement ZIP a la volee ;
  - sortie (MtOut*) : les donnees decompressees, vers un fichier ou vers
    rien (test), avec CRC, progression et annulation ;
  - ecrivain d'archive (MtAw*) : l'archive en cours d'ecriture ;
  - source (MtSrc*) : le fichier a compresser, avec CRC et progression.
  --------------------------------------------------------------------- }

Var
  MtInH, MtInPos, MtInLen, MtInLeft, MtInFPos : LongInt;
  MtInBuf : PMtBytes;
  MtInEnd : Boolean;
  MtInCrypt : Boolean;
  MtK0, MtK1, MtK2 : LongInt;           { cles du chiffrement PKWARE }

  MtOutH, MtOutCnt, MtOutN, MtOutCrc, MtOutKind : LongInt;
  MtOutBuf : PMtBytes;
  MtOutCHi : LongInt;                   { CRC-64 : moitie haute (MtOutCrc = basse) }
  MtOutMem : PMtBytes;                  { MtOutH = -2 : copie en memoire }
  MtOutMemMax, MtOutMemN : LongInt;

  MtAwH, MtAwCnt, MtAwPos : LongInt;    { MtAwPos : position du tampon }
  MtAwBuf : PMtBytes;
  MtAwCrypt : Boolean;

  MtSrcH, MtSrcPos, MtSrcLen, MtSrcN, MtSrcCrc, MtSrcCrc16 : LongInt;
  MtSrcBuf : PMtBytes;
  MtSrcEof : Boolean;

  { lecture de bits : poids faible d'abord (L) ou poids fort d'abord (M) }
  MtBB, MtBC, MtBOver : LongInt;
  { ecriture de bits }
  MtWB, MtWC : LongInt;

  MtLastYield : LongInt;

{ rend la main aux autres fils (PM n'est pas preemptif) toutes les 15 ms }
Procedure MtYield;
{$IFDEF OS2PC}
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  If (T - MtLastYield >= 15) Or (T < MtLastYield) Then
  Begin
    DosSleep(0);
    MtLastYield := T;
  End;
End;
{$ELSE}
Begin
End;
{$ENDIF}

{ --- chiffrement traditionnel PKWARE --- }

Procedure MtKeyUpd(C : LongInt);
Begin
  MtK0 := MtCrcTab[(MtK0 Xor C) And 255] Xor (MtK0 Shr 8);
  MtK1 := MtK1 + (MtK0 And 255);
  MtK1 := MtK1 * 134775813 + 1;
  MtK2 := MtCrcTab[(MtK2 Xor (MtK1 Shr 24)) And 255] Xor (MtK2 Shr 8);
End;

Function MtKeyByte : LongInt;
Var T : LongInt;
Begin
  T := (MtK2 And $FFFF) Or 2;
  MtKeyByte := ((T * (T Xor 1)) Shr 8) And 255;
End;

Procedure MtKeyInit(Const Pwd : String);
Var K : LongInt;
Begin
  MtK0 := 305419896; MtK1 := 591751049; MtK2 := 878082192;
  For K := 1 To Length(Pwd) Do MtKeyUpd(Ord(Pwd[K]));
End;

Function MtDecrypt(C : LongInt) : LongInt;
Begin
  C := (C Xor MtKeyByte) And 255;
  MtKeyUpd(C);
  MtDecrypt := C;
End;

Function MtEncrypt(C : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := MtKeyByte;
  MtKeyUpd(C);
  MtEncrypt := (C Xor T) And 255;
End;

{ --- lecteur d'entree --- }

Procedure MtInStart(H, Pos, Limit : LongInt);
Begin
  MtInH := H;
  If Pos >= 0 Then FSeek(H, Pos) Else Pos := FTell(H);
  MtInFPos := Pos;
  MtInPos := 0; MtInLen := 0;
  If Limit < 0 Then MtInLeft := MtNoLimit Else MtInLeft := Limit;
  MtInEnd := False;
  MtInCrypt := False;
  MtBB := 0; MtBC := 0; MtBOver := 0;
End;

Function MtInFill : Boolean;
Var N, K : LongInt;
Begin
  MtInFill := False;
  MtInPos := 0; MtInLen := 0;
  If MtInLeft <= 0 Then Exit;
  N := MtBufSz;
  If N > MtInLeft Then N := MtInLeft;
  N := FRead(MtInH, MtInBuf, N);
  If N <= 0 Then
  Begin
    MtInLeft := 0;
    Exit;
  End;
  If MtInCrypt Then
    For K := 0 To N - 1 Do MtInBuf^[K] := MtDecrypt(MtInBuf^[K]);
  MtInLen := N;
  Inc(MtInFPos, N);
  If MtInLeft <> MtNoLimit Then Dec(MtInLeft, N);
  MtYield;
  MtInFill := True;
End;

Function MtGetB : LongInt;
Begin
  If MtInPos >= MtInLen Then
    If Not MtInFill Then
    Begin
      MtInEnd := True;
      MtGetB := -1;
      Exit;
    End;
  MtGetB := MtInBuf^[MtInPos];
  Inc(MtInPos);
End;

{ position (dans le fichier) du prochain octet a lire }
Function MtInTell : LongInt;
Begin
  MtInTell := MtInFPos - (MtInLen - MtInPos);
End;

Function MtInRead(P : PMtBytes; N : LongInt) : LongInt;
Var Got, K : LongInt;
Begin
  Got := 0;
  While Got < N Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then Break;
    K := MtInLen - MtInPos;
    If K > N - Got Then K := N - Got;
    Move(MtInBuf^[MtInPos], P^[Got], K);
    Inc(MtInPos, K);
    Inc(Got, K);
  End;
  MtInRead := Got;
End;

Function MtGet16 : LongInt;
Var A : LongInt;
Begin
  A := MtGetB;
  MtGet16 := (A And 255) Or ((MtGetB And 255) Shl 8);
End;

Function MtGet32 : LongInt;
Var A : LongInt;
Begin
  A := MtGet16;
  MtGet32 := A Or (MtGet16 Shl 16);
End;

{ --- sortie des donnees decompressees --- }

{ Kind : 0 aucun controle, 1 CRC-32, 2 CRC-16, 3 CRC-64 (XZ) ;
  H : fichier, -1 rien (essai), -2 memoire (MtOutMem, MtOutMemMax) }
Procedure MtOutResetCrc;
Begin
  If MtOutKind = 2 Then MtOutCrc := 0 Else MtOutCrc := LongInt($FFFFFFFF);
  MtOutCHi := LongInt($FFFFFFFF);
End;

Procedure MtOutStart(H, Kind : LongInt);
Begin
  MtOutH := H; MtOutKind := Kind;
  MtOutCnt := 0; MtOutN := 0; MtOutMemN := 0;
  MtOutResetCrc;
End;

Procedure MtCrc64Buf(P : PMtBytes; N : LongInt);
Var K, I, Lo, Hi : LongInt;
Begin
  Lo := MtOutCrc; Hi := MtOutCHi;
  For K := 0 To N - 1 Do
  Begin
    I := (Lo Xor P^[K]) And 255;
    Lo := ((Lo Shr 8) Or (Hi Shl 24)) Xor MtC64Lo[I];
    Hi := (Hi Shr 8) Xor MtC64Hi[I];
  End;
  MtOutCrc := Lo; MtOutCHi := Hi;
End;

Procedure MtOutFlush;
Var K : LongInt;
Begin
  If MtOutCnt = 0 Then Exit;
  If MtOutKind = 1 Then MtOutCrc := MtCrc32Buf(MtOutCrc, MtOutBuf, MtOutCnt)
  Else If MtOutKind = 2 Then MtOutCrc := MtCrc16Buf(MtOutCrc, MtOutBuf, MtOutCnt)
  Else If MtOutKind = 3 Then MtCrc64Buf(MtOutBuf, MtOutCnt);
  If MtOutH = -2 Then
  Begin
    K := MtOutMemMax - MtOutMemN;
    If K > MtOutCnt Then K := MtOutCnt;
    If K > 0 Then Move(MtOutBuf^[0], MtOutMem^[MtOutMemN], K);
    If K > 0 Then Inc(MtOutMemN, K);
  End
  Else If MtOutH >= 0 Then
    If FWrite(MtOutH, MtOutBuf, MtOutCnt) <> MtOutCnt Then
      If MtErr = 0 Then MtErr := AE_WRITE;
  Inc(ArcProgDone, MtOutCnt);
  MtOutCnt := 0;
  MtYield;
  If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
End;

Procedure MtPutB(B : LongInt);
Begin
  MtOutBuf^[MtOutCnt] := B;
  Inc(MtOutCnt);
  Inc(MtOutN);
  If MtOutCnt >= MtBufSz Then MtOutFlush;
End;

Procedure MtPutBlk(P : PMtBytes; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := MtBufSz - MtOutCnt;
    If K > N Then K := N;
    Move(P^[0], MtOutBuf^[MtOutCnt], K);
    Inc(MtOutCnt, K); Inc(MtOutN, K);
    If MtOutCnt >= MtBufSz Then MtOutFlush;
    P := PMtBytes(@P^[K]);
    Dec(N, K);
  End;
End;

{ CRC final (CRC-32 inverse ou CRC-16) }
Function MtOutCrcVal : LongInt;
Begin
  MtOutFlush;
  If MtOutKind <> 2 Then MtOutCrcVal := MtOutCrc Xor LongInt($FFFFFFFF)
  Else MtOutCrcVal := MtOutCrc And $FFFF;
End;

{ --- ecrivain d'archive --- }

Procedure MtAwStart(H : LongInt);
Begin
  MtAwH := H; MtAwCnt := 0; MtAwPos := FTell(H); MtAwCrypt := False;
  MtWB := 0; MtWC := 0;
End;

Procedure MtAwFlush;
Begin
  If MtAwCnt = 0 Then Exit;
  If FWrite(MtAwH, MtAwBuf, MtAwCnt) <> MtAwCnt Then
    If MtErr = 0 Then MtErr := AE_WRITE;
  Inc(MtAwPos, MtAwCnt);
  MtAwCnt := 0;
  MtYield;
End;

Procedure MtAwB(B : LongInt);
Begin
  If MtAwCrypt Then B := MtEncrypt(B);
  MtAwBuf^[MtAwCnt] := B;
  Inc(MtAwCnt);
  If MtAwCnt >= MtBufSz Then MtAwFlush;
End;

Procedure MtAw16(V : LongInt);
Begin
  MtAwB(V And 255); MtAwB((V Shr 8) And 255);
End;

Procedure MtAw32(V : LongInt);
Begin
  MtAw16(V And $FFFF); MtAw16((V Shr 16) And $FFFF);
End;

Procedure MtAwBlk(P : PMtBytes; N : LongInt);
Var K : LongInt;
Begin
  If MtAwCrypt Then
  Begin
    For K := 0 To N - 1 Do MtAwB(P^[K]);
    Exit;
  End;
  While N > 0 Do
  Begin
    K := MtBufSz - MtAwCnt;
    If K > N Then K := N;
    Move(P^[0], MtAwBuf^[MtAwCnt], K);
    Inc(MtAwCnt, K);
    If MtAwCnt >= MtBufSz Then MtAwFlush;
    P := PMtBytes(@P^[K]);
    Dec(N, K);
  End;
End;

Procedure MtAwStr(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do MtAwB(Ord(S[K]));
End;

Function MtAwTell : LongInt;
Begin
  MtAwTell := MtAwPos + MtAwCnt;
End;

Procedure MtAwSeek(Pos : LongInt);
Begin
  MtAwFlush;
  FSeek(MtAwH, Pos);
  MtAwPos := Pos;
End;

{ recopie N octets de l'entree vers l'archive (copie brute) }
Procedure MtCopyRaw(N : LongInt);
Var K : LongInt;
Begin
  While (N > 0) And (MtErr = 0) Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then
      Begin
        MtErr := AE_FORMAT;
        Exit;
      End;
    K := MtInLen - MtInPos;
    If K > N Then K := N;
    MtAwBlk(PMtBytes(@MtInBuf^[MtInPos]), K);
    Inc(MtInPos, K);
    Dec(N, K);
    Inc(ArcProgDone, K);
    If ArcCancel <> 0 Then MtErr := AE_CANCEL;
  End;
End;

{ --- source a compresser --- }

Procedure MtSrcStart(H : LongInt);
Begin
  MtSrcH := H; MtSrcPos := 0; MtSrcLen := 0; MtSrcN := 0;
  MtSrcCrc := LongInt($FFFFFFFF); MtSrcCrc16 := 0;
  MtSrcEof := False;
  If H >= 0 Then FSeek(H, 0);
End;

Function MtSrcFill : Boolean;
Var N : LongInt;
Begin
  MtSrcFill := False;
  MtSrcPos := 0; MtSrcLen := 0;
  If MtSrcEof Then Exit;
  N := FRead(MtSrcH, MtSrcBuf, MtBufSz);
  If N <= 0 Then
  Begin
    MtSrcEof := True;
    Exit;
  End;
  MtSrcCrc := MtCrc32Buf(MtSrcCrc, MtSrcBuf, N);
  MtSrcCrc16 := MtCrc16Buf(MtSrcCrc16, MtSrcBuf, N);
  MtSrcLen := N;
  Inc(MtSrcN, N);
  Inc(ArcProgDone, N);
  MtYield;
  If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
  MtSrcFill := True;
End;

Function MtSrcGetB : LongInt;
Begin
  If MtSrcPos >= MtSrcLen Then
    If Not MtSrcFill Then
    Begin
      MtSrcGetB := -1;
      Exit;
    End;
  MtSrcGetB := MtSrcBuf^[MtSrcPos];
  Inc(MtSrcPos);
End;

Function MtSrcRead(P : PMtBytes; N : LongInt) : LongInt;
Var Got, K : LongInt;
Begin
  Got := 0;
  While (Got < N) And (MtErr = 0) Do
  Begin
    If MtSrcPos >= MtSrcLen Then
      If Not MtSrcFill Then Break;
    K := MtSrcLen - MtSrcPos;
    If K > N - Got Then K := N - Got;
    Move(MtSrcBuf^[MtSrcPos], P^[Got], K);
    Inc(MtSrcPos, K);
    Inc(Got, K);
  End;
  MtSrcRead := Got;
End;

Function MtSrcCrcVal : LongInt;
Begin
  MtSrcCrcVal := MtSrcCrc Xor LongInt($FFFFFFFF);
End;

{ --- lecture de bits, poids faible d'abord (Deflate, LZW...) --- }

Function MtLBits(N : LongInt) : LongInt;
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := MtBB Or (C Shl MtBC);
    Inc(MtBC, 8);
  End;
  MtLBits := MtBB And ((LongInt(1) Shl N) - 1);
  MtBB := MtBB Shr N;
  Dec(MtBC, N);
End;

Function MtLPeek(N : LongInt) : LongInt;
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := MtBB Or (C Shl MtBC);
    Inc(MtBC, 8);
  End;
  MtLPeek := MtBB And ((LongInt(1) Shl N) - 1);
End;

Procedure MtLDrop(N : LongInt);
Begin
  MtBB := MtBB Shr N;
  Dec(MtBC, N);
End;

Procedure MtLAlign;
Begin
  MtLDrop(MtBC And 7);
End;

{ --- lecture de bits, poids fort d'abord (LHA, ARJ, BZIP2...) --- }

Procedure MtMFill(N : LongInt);
Var C : LongInt;
Begin
  While MtBC < N Do
  Begin
    C := MtGetB;
    If C < 0 Then Begin C := 0; Inc(MtBOver); End;
    MtBB := (MtBB Shl 8) Or C;
    Inc(MtBC, 8);
  End;
End;

Function MtMPeek(N : LongInt) : LongInt;    { N <= 24 }
Begin
  If MtBC < N Then MtMFill(N);
  MtMPeek := (MtBB Shr (MtBC - N)) And ((LongInt(1) Shl N) - 1);
End;

Procedure MtMDrop(N : LongInt);
Begin
  Dec(MtBC, N);
End;

Function MtMBits(N : LongInt) : LongInt;   { N <= 24 }
Begin
  If N = 0 Then Begin MtMBits := 0; Exit; End;
  If MtBC < N Then MtMFill(N);
  Dec(MtBC, N);
  MtMBits := (MtBB Shr MtBC) And ((LongInt(1) Shl N) - 1);
End;

{ --- ecriture de bits vers l'archive --- }

Procedure MtLPut(V, N : LongInt);    { poids faible d'abord, N <= 24 }
Begin
  MtWB := MtWB Or ((V And ((LongInt(1) Shl N) - 1)) Shl MtWC);
  Inc(MtWC, N);
  While MtWC >= 8 Do
  Begin
    MtAwB(MtWB And 255);
    MtWB := MtWB Shr 8;
    Dec(MtWC, 8);
  End;
End;

Procedure MtLFlush;
Begin
  If MtWC > 0 Then MtAwB(MtWB And 255);
  MtWB := 0; MtWC := 0;
End;

Procedure MtMPut(V, N : LongInt);    { poids fort d'abord, N <= 24 }
Begin
  If N = 0 Then Exit;
  MtWB := (MtWB Shl N) Or (V And ((LongInt(1) Shl N) - 1));
  Inc(MtWC, N);
  While MtWC >= 8 Do
  Begin
    Dec(MtWC, 8);
    MtAwB((MtWB Shr MtWC) And 255);
  End;
End;

Procedure MtMPut32(V : LongInt);
Begin
  MtMPut((V Shr 16) And $FFFF, 16);
  MtMPut(V And $FFFF, 16);
End;

Procedure MtMFlush;
Begin
  If MtWC > 0 Then MtAwB((MtWB Shl (8 - MtWC)) And 255);
  MtWB := 0; MtWC := 0;
End;

{ ---------------------------------------------------------------------
  Huffman : longueurs limitees, codes canoniques, decodeur (poids fort)
  --------------------------------------------------------------------- }

Const
  MtHMax = 600;

Type
  THuffM = Record
    N, MaxLen, Single : LongInt;    { Single >= 0 : un seul symbole, sans bit }
    Count : Array[0..24] Of LongInt;
    Sym   : Array[0..MtHMax - 1] Of Word;
    Fast  : Array[0..1023] Of Word; { (sym Shl 5) Or longueur, $FFFF : plus long }
  End;

Var
  MtHFreq   : Array[0..2 * MtHMax] Of LongInt;
  MtHPar    : Array[0..2 * MtHMax] Of LongInt;
  MtHHeap   : Array[0..2 * MtHMax] Of LongInt;
  MtHOrd    : Array[0..MtHMax] Of LongInt;
  MtHW      : Array[0..MtHMax] Of LongInt;   { poids des feuilles }

{ longueurs de Huffman (au plus MaxLen bits) d'apres les frequences.
  Un symbole seul recoit la longueur 1. }
Procedure MtHuffLens(Freq : PMtLongs; N, MaxLen : LongInt; Lens : PMtBytes);
Var I, J, K, Nn, HN, A, B, NodeN, Overflow, D, T : LongInt;
    BlCount : Array[0..32] Of LongInt;

  Procedure Down(I : LongInt);
  Var J, V : LongInt;
  Begin
    V := MtHHeap[I];
    J := I * 2;
    While J <= HN Do
    Begin
      If (J < HN) And (MtHFreq[MtHHeap[J + 1]] < MtHFreq[MtHHeap[J]]) Then Inc(J);
      If MtHFreq[V] <= MtHFreq[MtHHeap[J]] Then Break;
      MtHHeap[I] := MtHHeap[J];
      I := J; J := I * 2;
    End;
    MtHHeap[I] := V;
  End;

Begin
  For I := 0 To N - 1 Do Lens^[I] := 0;
  Nn := 0;
  For I := 0 To N - 1 Do
    If Freq^[I] > 0 Then
    Begin
      MtHOrd[Nn] := I;
      Inc(Nn);
    End;
  If Nn = 0 Then Exit;
  If Nn = 1 Then
  Begin
    Lens^[MtHOrd[0]] := 1;
    Exit;
  End;
  { arbre de Huffman par un tas ; si une profondeur depasse MaxLen, les
    poids sont reduits de moitie et l'arbre refait (comme bzip2) : le code
    reste complet }
  For I := 0 To N - 1 Do MtHW[I] := Freq^[I];
  Repeat
    HN := 0;
    For I := 0 To N - 1 Do
    Begin
      MtHFreq[I] := MtHW[I];
      MtHPar[I] := -1;
      If MtHW[I] > 0 Then
      Begin
        Inc(HN);
        MtHHeap[HN] := I;
      End;
    End;
    For I := HN Div 2 DownTo 1 Do Down(I);
    NodeN := N;
    While HN > 1 Do
    Begin
      A := MtHHeap[1];
      MtHHeap[1] := MtHHeap[HN]; Dec(HN);
      Down(1);
      B := MtHHeap[1];
      MtHFreq[NodeN] := MtHFreq[A] + MtHFreq[B];
      MtHPar[NodeN] := -1;
      MtHPar[A] := NodeN; MtHPar[B] := NodeN;
      MtHHeap[1] := NodeN;
      Inc(NodeN);
      Down(1);
    End;
    { profondeurs }
    For I := 0 To 32 Do BlCount[I] := 0;
    Overflow := 0;
    For K := 0 To Nn - 1 Do
    Begin
      I := MtHOrd[K];
      D := 0; J := I;
      While MtHPar[J] >= 0 Do
      Begin
        Inc(D);
        J := MtHPar[J];
      End;
      If D > MaxLen Then Overflow := 1 Else Inc(BlCount[D]);
    End;
    If Overflow = 0 Then Break;
    For I := 0 To N - 1 Do
      If MtHW[I] > 0 Then MtHW[I] := 1 + MtHW[I] Div 2;
  Until False;
  { tri des symboles par frequence croissante (tri de Shell) }
  K := 1;
  While K < Nn Do K := K * 3 + 1;
  While K > 1 Do
  Begin
    K := K Div 3;
    For I := K To Nn - 1 Do
    Begin
      T := MtHOrd[I];
      J := I;
      While (J >= K) And ((Freq^[MtHOrd[J - K]] > Freq^[T]) Or
            ((Freq^[MtHOrd[J - K]] = Freq^[T]) And (MtHOrd[J - K] > T))) Do
      Begin
        MtHOrd[J] := MtHOrd[J - K];
        Dec(J, K);
      End;
      MtHOrd[J] := T;
    End;
  End;
  { les moins frequents recoivent les codes les plus longs }
  K := 0;
  For D := MaxLen DownTo 1 Do
    For J := 1 To BlCount[D] Do
    Begin
      Lens^[MtHOrd[K]] := D;
      Inc(K);
    End;
End;

{ codes canoniques (poids fort d'abord) }
Procedure MtHuffCodes(Lens : PMtBytes; N : LongInt; Codes : PMtLongs);
Var Cnt, Nxt : Array[0..32] Of LongInt; I, C : LongInt;
Begin
  For I := 0 To 32 Do Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(Cnt[Lens^[I]]);
  Cnt[0] := 0;
  C := 0;
  For I := 1 To 32 Do
  Begin
    C := ((C + Cnt[I - 1]) Shl 1) And $3FFFFFFF;
    Nxt[I] := C;
  End;
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      Codes^[I] := Nxt[Lens^[I]];
      Inc(Nxt[Lens^[I]]);
    End
    Else Codes^[I] := 0;
End;

{ table de decodage (poids fort d'abord) ; Faux si les longueurs sont
  incoherentes (sur-souscription) }
Function MtHuffBuild(Var H : THuffM; Lens : PMtBytes; N : LongInt) : Boolean;
Var I, L, K, C, Idx, Left, Fill, Code : LongInt;
    Offs : Array[0..25] Of LongInt;
Begin
  MtHuffBuild := False;
  H.N := N; H.Single := -1;
  For I := 0 To 24 Do H.Count[I] := 0;
  H.MaxLen := 0;
  For I := 0 To N - 1 Do
  Begin
    If Lens^[I] > 24 Then Exit;
    Inc(H.Count[Lens^[I]]);
    If Lens^[I] > H.MaxLen Then H.MaxLen := Lens^[I];
  End;
  H.Count[0] := 0;
  Left := 1;
  For L := 1 To 24 Do
  Begin
    Left := Left Shl 1;
    Dec(Left, H.Count[L]);
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 24 Do Offs[L + 1] := Offs[L] + H.Count[L];
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens^[I]]] := I;
      Inc(Offs[Lens^[I]]);
    End;
  For I := 0 To 1023 Do H.Fast[I] := $FFFF;
  Code := 0; Idx := 0;
  For L := 1 To 10 Do
  Begin
    For K := 0 To H.Count[L] - 1 Do
    Begin
      C := (Code + K) Shl (10 - L);
      Fill := LongInt(1) Shl (10 - L);
      For I := 0 To Fill - 1 Do H.Fast[C + I] := (H.Sym[Idx + K] Shl 5) Or L;
    End;
    Inc(Idx, H.Count[L]);
    Code := (Code + H.Count[L]) Shl 1;
  End;
  MtHuffBuild := True;
End;

Function MtHuffDec(Var H : THuffM) : LongInt;
Var E, L, Code, First, Idx, Cnt, P : LongInt;
Begin
  If H.Single >= 0 Then
  Begin
    MtHuffDec := H.Single;
    Exit;
  End;
  E := H.Fast[MtMPeek(10)];
  If E <> $FFFF Then
  Begin
    MtMDrop(E And 31);
    MtHuffDec := E Shr 5;
    Exit;
  End;
  P := MtMPeek(24);
  Code := 0; First := 0; Idx := 0;
  For L := 1 To 24 Do
  Begin
    Code := Code Or ((P Shr (24 - L)) And 1);
    Cnt := H.Count[L];
    If Code - First < Cnt Then
    Begin
      MtMDrop(L);
      MtHuffDec := H.Sym[Idx + Code - First];
      Exit;
    End;
    Inc(Idx, Cnt);
    Inc(First, Cnt);
    First := First Shl 1;
    Code := Code Shl 1;
  End;
  MtMDrop(1);
  MtHuffDec := 0;
  If MtErr = 0 Then MtErr := AE_FORMAT;
End;

{ ---------------------------------------------------------------------
  Inflate (Deflate et Deflate64) : decodeur a tables, fenetre de 64 Ko
  --------------------------------------------------------------------- }

Const
  MtLBase : Array[0..28] Of LongInt = (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
    35,43,51,59,67,83,99,115,131,163,195,227,258);
  MtLExt : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,
    4,4,5,5,5,5,0);
  MtDBase : Array[0..31] Of LongInt = (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,
    257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577,32769,49153);
  MtDExt : Array[0..31] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,
    10,10,11,11,12,12,13,13,14,14);
  MtClOrd : Array[0..18] Of LongInt = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,
    1,15);

Type
  THuffL = Record                { decodeur poids faible d'abord }
    Inv   : Boolean;                { bits inverses (Implode) }
    Count : Array[0..16] Of LongInt;
    Sym   : Array[0..319] Of Word;
    Fast  : Array[0..511] Of Word;  { (sym Shl 4) Or longueur ; $FFFF sinon }
  End;

Var
  MtWin : PMtBytes;              { fenetre glissante des decodeurs LZ77 }
  MtWinMask, MtWinPos : LongInt;
  MtHL, MtHD : THuffL;

Function MtRev(C, N : LongInt) : LongInt;
Var R, K : LongInt;
Begin
  R := 0;
  For K := 1 To N Do
  Begin
    R := (R Shl 1) Or (C And 1);
    C := C Shr 1;
  End;
  MtRev := R;
End;

Function MtHuffLBuild(Var H : THuffL; Lens : PMtBytes; N : LongInt) : Boolean;
Var I, L, K, Left, Code, Idx, R, Fill : LongInt; Offs : Array[0..17] Of LongInt;
Begin
  MtHuffLBuild := False;
  H.Inv := False;
  For I := 0 To 16 Do H.Count[I] := 0;
  For I := 0 To N - 1 Do
  Begin
    If Lens^[I] > 16 Then Exit;
    Inc(H.Count[Lens^[I]]);
  End;
  H.Count[0] := 0;
  Left := 1;
  For L := 1 To 16 Do
  Begin
    Left := Left Shl 1;
    Dec(Left, H.Count[L]);
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 16 Do Offs[L + 1] := Offs[L] + H.Count[L];
  For I := 0 To N - 1 Do
    If Lens^[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens^[I]]] := I;
      Inc(Offs[Lens^[I]]);
    End;
  For I := 0 To 511 Do H.Fast[I] := $FFFF;
  Code := 0; Idx := 0;
  For L := 1 To 9 Do
  Begin
    For K := 0 To H.Count[L] - 1 Do
    Begin
      R := MtRev(Code + K, L);
      Fill := 0;
      While Fill < 512 Do
      Begin
        H.Fast[R + Fill] := (H.Sym[Idx + K] Shl 4) Or L;
        Inc(Fill, LongInt(1) Shl L);
      End;
    End;
    Inc(Idx, H.Count[L]);
    Code := (Code + H.Count[L]) Shl 1;
  End;
  MtHuffLBuild := True;
End;

Function MtHuffLDec(Var H : THuffL) : LongInt;
Var E, L, Code, First, Idx, Cnt, P : LongInt;
Begin
  P := MtLPeek(9);
  If H.Inv Then P := (Not P) And 511;
  E := H.Fast[P];
  If E <> $FFFF Then
  Begin
    MtLDrop(E And 15);
    MtHuffLDec := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Idx := 0;
  For L := 1 To 16 Do
  Begin
    P := MtLBits(1);
    If H.Inv Then P := 1 - P;
    Code := Code Or P;
    Cnt := H.Count[L];
    If Code - First < Cnt Then
    Begin
      MtHuffLDec := H.Sym[Idx + Code - First];
      Exit;
    End;
    Inc(Idx, Cnt);
    Inc(First, Cnt);
    First := First Shl 1;
    Code := Code Shl 1;
  End;
  MtHuffLDec := 0;
  If MtErr = 0 Then MtErr := AE_FORMAT;
End;

Procedure MtWinPut(B : LongInt);
Begin
  MtWin^[MtWinPos] := B;
  MtWinPos := (MtWinPos + 1) And MtWinMask;
  MtPutB(B);
End;

Procedure MtWinCopy(Dist, Len : LongInt);
Var P : LongInt;
Begin
  P := (MtWinPos - Dist) And MtWinMask;
  While Len > 0 Do
  Begin
    MtWinPut(MtWin^[P]);
    P := (P + 1) And MtWinMask;
    Dec(Len);
  End;
End;

Function MtWinAlloc(Size : LongInt) : Boolean;
Begin
  GetMem(MtWin, Size);
  MtWinAlloc := MtWin <> Nil;
  If MtWin <> Nil Then FillChar(MtWin^, Size, 0);
  MtWinMask := Size - 1;
  MtWinPos := 0;
End;

Procedure MtWinFree(Size : LongInt);
Begin
  If MtWin <> Nil Then FreeMem(MtWin, Size);
  MtWin := Nil;
End;

{ decode un flux Deflate (D64 : Deflate64) ; Limit : arret apres Limit octets }
Procedure MtInflate(D64 : Boolean; Limit : LongInt);
Var Final, Typ, I, N, Sym, Len, Dist, NLen, NDist, NCode, Rep, Prev : LongInt;
    Lens : Array[0..319] Of Byte;
    CLens : Array[0..18] Of Byte;
    HC : THuffL;
Begin
  If Not MtWinAlloc(65536) Then Begin MtErr := AE_MEM; Exit; End;
  Repeat
    Final := MtLBits(1);
    Typ := MtLBits(2);
    If Typ = 0 Then
    Begin
      MtLAlign;
      N := MtLBits(16);
      I := MtLBits(16);
      If (N Xor $FFFF) <> I Then Begin MtErr := AE_FORMAT; Break; End;
      While (N > 0) And (MtErr = 0) Do
      Begin
        MtWinPut(MtLBits(8));
        Dec(N);
      End;
    End
    Else If Typ = 1 Then
    Begin
      For I := 0 To 143 Do Lens[I] := 8;
      For I := 144 To 255 Do Lens[I] := 9;
      For I := 256 To 279 Do Lens[I] := 7;
      For I := 280 To 287 Do Lens[I] := 8;
      MtHuffLBuild(MtHL, @Lens, 288);
      For I := 0 To 31 Do Lens[I] := 5;
      MtHuffLBuild(MtHD, @Lens, 32);
    End
    Else If Typ = 2 Then
    Begin
      NLen := MtLBits(5) + 257;
      NDist := MtLBits(5) + 1;
      NCode := MtLBits(4) + 4;
      For I := 0 To 18 Do CLens[I] := 0;
      For I := 0 To NCode - 1 Do CLens[MtClOrd[I]] := MtLBits(3);
      If Not MtHuffLBuild(HC, @CLens, 19) Then Begin MtErr := AE_FORMAT; Break; End;
      I := 0; Prev := 0;
      While (I < NLen + NDist) And (MtErr = 0) Do
      Begin
        Sym := MtHuffLDec(HC);
        If Sym < 16 Then
        Begin
          Lens[I] := Sym; Prev := Sym; Inc(I);
        End
        Else
        Begin
          If Sym = 16 Then Begin Rep := 3 + MtLBits(2); If I = 0 Then MtErr := AE_FORMAT; End
          Else If Sym = 17 Then Begin Rep := 3 + MtLBits(3); Prev := 0; End
          Else Begin Rep := 11 + MtLBits(7); Prev := 0; End;
          If I + Rep > NLen + NDist Then MtErr := AE_FORMAT;
          While (Rep > 0) And (MtErr = 0) Do
          Begin
            Lens[I] := Prev; Inc(I); Dec(Rep);
          End;
        End;
      End;
      If MtErr <> 0 Then Break;
      If Not MtHuffLBuild(MtHL, @Lens, NLen) Then Begin MtErr := AE_FORMAT; Break; End;
      If Not MtHuffLBuild(MtHD, PMtBytes(@Lens[NLen]), NDist) Then Begin MtErr := AE_FORMAT; Break; End;
    End
    Else
    Begin
      MtErr := AE_FORMAT;
      Break;
    End;
    If Typ <> 0 Then
      Repeat
        Sym := MtHuffLDec(MtHL);
        If Sym < 256 Then MtWinPut(Sym)
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Begin MtErr := AE_FORMAT; Break; End;
          If D64 And (Sym = 28) Then Len := 3 + MtLBits(16)
          Else Len := MtLBase[Sym] + MtLBits(MtLExt[Sym]);
          Sym := MtHuffLDec(MtHD);
          If (Sym > 31) Or ((Sym > 29) And Not D64) Then Begin MtErr := AE_FORMAT; Break; End;
          Dist := MtDBase[Sym] + MtLBits(MtDExt[Sym]);
          MtWinCopy(Dist, Len);
        End;
        If MtBOver > 8 Then MtErr := AE_FORMAT;
      Until (Sym = 256) Or (MtErr <> 0) Or ((Limit >= 0) And (MtOutN > Limit));
    If MtBOver > 8 Then MtErr := AE_FORMAT;
  Until (Final <> 0) Or (MtErr <> 0) Or ((Limit >= 0) And (MtOutN > Limit));
  MtWinFree(65536);
End;

{ ---------------------------------------------------------------------
  Deflate (compression) : zlib porte en Pascal, repris de TOOLS/MKZEXE.PAS
  (lui-meme repris de APPS/ANYMP4.PAS) ; flux brut (sans en-tete zlib).
  --------------------------------------------------------------------- }

Const
  ZLWSize = 32768;
  ZLWMask = 32767;
  ZLHashMask = 32767;
  ZLHashShift = 5;
  ZLLitBuf = 16384;
  ZLPendSize = 65536;
  ZLSymEnd = 49149;
  ZLWinSize = 65536;
  ZLMaxDist = 32506;
  ZLMinLook = 262;
  ZLHeapSize = 573;
  ZLCfg : Array[0..39] Of LongInt = (
    0,0,0,0, 4,4,8,4, 4,5,16,8, 4,6,32,32, 4,4,16,16, 8,16,32,32,
    8,16,128,128, 8,32,128,256, 32,128,258,1024, 32,258,258,4096);
  ZLExtraL : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,
    4,4,4,5,5,5,5,0);
  ZLExtraD : Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,
    9,10,10,11,11,12,12,13,13);
  ZLExtraBL : Array[0..18] Of LongInt = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,3,7);
  ZLBLOrder : Array[0..18] Of Byte = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,
    15);

Type
  ZLCt = Record
    Fc, Dl : Word;
  End;
  ZLTree = Array[0..572] Of ZLCt;
  ZLWArr = Array[0..65535] Of Word;
  PZLWArr = ^ZLWArr;

Var
  ZLIn, ZLOut, ZLWin, ZLPend : PMtBytes;
  ZLInPos, ZLAvailIn, ZLOutPos, ZLAvailOut : LongInt;
  ZLTotalIn, ZLTotalOut : LongInt;
  ZLPrev, ZLHead : PZLWArr;
  ZLDynL, ZLDynD, ZLBlT, ZLStL, ZLStD : ZLTree;
  ZLLMax, ZLDMax, ZLBMax : LongInt;
  ZLHeap : Array[0..572] Of LongInt;
  ZLDepth : Array[0..572] Of Byte;
  ZLBlCount : Array[0..15] Of Word;
  ZLLenCode : Array[0..255] Of Byte;
  ZLDistCode : Array[0..511] Of Byte;
  ZLBaseLen : Array[0..28] Of LongInt;
  ZLBaseDist : Array[0..29] Of LongInt;
  ZLStaticDone : Boolean;
  ZLHeapLen, ZLHeapMax : LongInt;
  ZLOptLen, ZLStaticLen : LongInt;
  ZLSymNext, ZLMatches, ZLPending, ZLPendOut : LongInt;
  ZLBiBuf, ZLBiValid : LongInt;
  ZLStatus, ZLLevel, ZLLastFlush : LongInt;
  ZLStrStart, ZLBlockStart, ZLLookahead, ZLInsert, ZLInsH : LongInt;
  ZLMatchLen, ZLPrevLen, ZLMatchStart, ZLPrevMatch, ZLMatchAvail : LongInt;
  ZLMaxLazy, ZLGood, ZLNice, ZLMaxChain : LongInt;
  ZLHighWater : LongInt;

Procedure ZLPutByte(C : LongInt);
Begin
  ZLPend^[ZLPending] := C And 255; Inc(ZLPending);
End;

Procedure ZLPutShort(W : LongInt);
Begin
  ZLPutByte(W And 255); ZLPutByte((W Shr 8) And 255);
End;

Procedure ZLSendBits(Value, Len : LongInt);
Begin
  Value := Value And $FFFF;
  If ZLBiValid > 16 - Len Then
  Begin
    ZLBiBuf := (ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
    ZLPutShort(ZLBiBuf);
    ZLBiBuf := Value Shr (16 - ZLBiValid);
    ZLBiValid := ZLBiValid + Len - 16;
  End
  Else
  Begin
    ZLBiBuf := (ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
    ZLBiValid := ZLBiValid + Len;
  End;
End;

Procedure ZLBiFlush;
Begin
  If ZLBiValid = 16 Then
  Begin
    ZLPutShort(ZLBiBuf); ZLBiBuf := 0; ZLBiValid := 0;
  End
  Else If ZLBiValid >= 8 Then
  Begin
    ZLPutByte(ZLBiBuf); ZLBiBuf := ZLBiBuf Shr 8; ZLBiValid := ZLBiValid - 8;
  End;
End;

Procedure ZLBiWindup;
Begin
  If ZLBiValid > 8 Then ZLPutShort(ZLBiBuf)
  Else If ZLBiValid > 0 Then ZLPutByte(ZLBiBuf);
  ZLBiBuf := 0; ZLBiValid := 0;
End;

Function ZLBiReverse(Code, Len : LongInt) : LongInt;
Var Res : LongInt;
Begin
  Res := 0;
  Repeat
    Res := Res Or (Code And 1); Code := Code Shr 1; Res := Res Shl 1; Dec(Len);
  Until Len <= 0;
  ZLBiReverse := Res Shr 1;
End;

Procedure ZLGenCodes(Var Tree : ZLTree; MaxCode : LongInt);
Var NextCode : Array[0..15] Of LongInt; Code, Bits, N, Len : LongInt;
Begin
  Code := 0;
  For Bits := 1 To 15 Do
  Begin
    Code := ((Code + ZLBlCount[Bits - 1]) Shl 1) And $FFFF; NextCode[Bits] := Code;
  End;
  For N := 0 To MaxCode Do
  Begin
    Len := Tree[N].Dl;
    If Len <> 0 Then
    Begin
      Tree[N].Fc := ZLBiReverse(NextCode[Len], Len);
      NextCode[Len] := (NextCode[Len] + 1) And $FFFF;
    End;
  End;
End;

Procedure ZLStaticInit;
Var N, Bits, Length, Code, Dist : LongInt;
Begin
  If ZLStaticDone Then Exit;
  Length := 0;
  For Code := 0 To 27 Do
  Begin
    ZLBaseLen[Code] := Length;
    For N := 0 To (1 Shl ZLExtraL[Code]) - 1 Do
    Begin
      ZLLenCode[Length] := Code; Inc(Length);
    End;
  End;
  ZLLenCode[Length - 1] := 28;
  Dist := 0;
  For Code := 0 To 15 Do
  Begin
    ZLBaseDist[Code] := Dist;
    For N := 0 To (1 Shl ZLExtraD[Code]) - 1 Do
    Begin
      ZLDistCode[Dist] := Code; Inc(Dist);
    End;
  End;
  Dist := Dist Shr 7;
  For Code := 16 To 29 Do
  Begin
    ZLBaseDist[Code] := Dist Shl 7;
    For N := 0 To (1 Shl (ZLExtraD[Code] - 7)) - 1 Do
    Begin
      ZLDistCode[256 + Dist] := Code; Inc(Dist);
    End;
  End;
  For Bits := 0 To 15 Do ZLBlCount[Bits] := 0;
  N := 0;
  While N <= 143 Do Begin ZLStL[N].Dl := 8; Inc(ZLBlCount[8]); Inc(N); End;
  While N <= 255 Do Begin ZLStL[N].Dl := 9; Inc(ZLBlCount[9]); Inc(N); End;
  While N <= 279 Do Begin ZLStL[N].Dl := 7; Inc(ZLBlCount[7]); Inc(N); End;
  While N <= 287 Do Begin ZLStL[N].Dl := 8; Inc(ZLBlCount[8]); Inc(N); End;
  ZLGenCodes(ZLStL, 287);
  For N := 0 To 29 Do
  Begin
    ZLStD[N].Dl := 5; ZLStD[N].Fc := ZLBiReverse(N, 5);
  End;
  ZLStaticDone := True;
End;

Function ZLDCode(Dist : LongInt) : LongInt;
Begin
  If Dist < 256 Then ZLDCode := ZLDistCode[Dist] Else ZLDCode := ZLDistCode[256 + (Dist Shr 7)];
End;

Procedure ZLInitBlock;
Var N : LongInt;
Begin
  For N := 0 To 285 Do ZLDynL[N].Fc := 0;
  For N := 0 To 29 Do ZLDynD[N].Fc := 0;
  For N := 0 To 18 Do ZLBlT[N].Fc := 0;
  ZLDynL[256].Fc := 1;
  ZLOptLen := 0; ZLStaticLen := 0; ZLSymNext := 0; ZLMatches := 0;
End;

Function ZLSmaller(Var Tree : ZLTree; N, M : LongInt) : Boolean;
Begin
  ZLSmaller := (Tree[N].Fc < Tree[M].Fc) Or ((Tree[N].Fc = Tree[M].Fc) And (ZLDepth[N] <= ZLDepth[M]));
End;

Procedure ZLPqDownHeap(Var Tree : ZLTree; K : LongInt);
Var V, J : LongInt;
Begin
  V := ZLHeap[K]; J := K Shl 1;
  While J <= ZLHeapLen Do
  Begin
    If (J < ZLHeapLen) And ZLSmaller(Tree, ZLHeap[J + 1], ZLHeap[J]) Then Inc(J);
    If ZLSmaller(Tree, V, ZLHeap[J]) Then Break;
    ZLHeap[K] := ZLHeap[J]; K := J; J := J Shl 1;
  End;
  ZLHeap[K] := V;
End;

Procedure ZLGenBitLen(Var Tree : ZLTree; Which, MaxCode : LongInt);
Var Base, MaxLength, H, N, M, Bits, XBits, Overflow, F : LongInt;
Begin
  Overflow := 0;
  Case Which Of
    0 : Begin Base := 257; MaxLength := 15; End;
    1 : Begin Base := 0; MaxLength := 15; End;
  Else
    Begin Base := 0; MaxLength := 7; End;
  End;
  For Bits := 0 To 15 Do ZLBlCount[Bits] := 0;
  Tree[ZLHeap[ZLHeapMax]].Dl := 0;
  For H := ZLHeapMax + 1 To ZLHeapSize - 1 Do
  Begin
    N := ZLHeap[H];
    Bits := Tree[Tree[N].Dl].Dl + 1;
    If Bits > MaxLength Then Begin Bits := MaxLength; Inc(Overflow); End;
    Tree[N].Dl := Bits;
    If N <= MaxCode Then
    Begin
      Inc(ZLBlCount[Bits]);
      XBits := 0;
      If N >= Base Then
      Begin
        Case Which Of
          0 : XBits := ZLExtraL[N - Base];
          1 : XBits := ZLExtraD[N - Base];
        Else
          XBits := ZLExtraBL[N - Base];
        End;
      End;
      F := Tree[N].Fc;
      ZLOptLen := ZLOptLen + F * (Bits + XBits);
      If Which = 0 Then ZLStaticLen := ZLStaticLen + F * (ZLStL[N].Dl + XBits)
      Else If Which = 1 Then ZLStaticLen := ZLStaticLen + F * (ZLStD[N].Dl + XBits);
    End;
  End;
  If Overflow = 0 Then Exit;
  H := ZLHeapSize;
  Repeat
    Bits := MaxLength - 1;
    While ZLBlCount[Bits] = 0 Do Dec(Bits);
    Dec(ZLBlCount[Bits]);
    ZLBlCount[Bits + 1] := ZLBlCount[Bits + 1] + 2;
    Dec(ZLBlCount[MaxLength]);
    Overflow := Overflow - 2;
  Until Overflow <= 0;
  Bits := MaxLength;
  While Bits <> 0 Do
  Begin
    N := ZLBlCount[Bits];
    While N <> 0 Do
    Begin
      Dec(H); M := ZLHeap[H];
      If M <= MaxCode Then
      Begin
        If Tree[M].Dl <> Bits Then
        Begin
          ZLOptLen := ZLOptLen + (Bits - Tree[M].Dl) * Tree[M].Fc;
          Tree[M].Dl := Bits;
        End;
        Dec(N);
      End;
    End;
    Dec(Bits);
  End;
End;

Procedure ZLBuildTree(Var Tree : ZLTree; Which : LongInt; Var MaxCodeOut : LongInt);
Var Elems, N, M, Node, MaxCode : LongInt;
Begin
  Case Which Of
    0 : Elems := 286;
    1 : Elems := 30;
  Else
    Elems := 19;
  End;
  MaxCode := -1; ZLHeapLen := 0; ZLHeapMax := ZLHeapSize;
  For N := 0 To Elems - 1 Do
  Begin
    If Tree[N].Fc <> 0 Then
    Begin
      Inc(ZLHeapLen); ZLHeap[ZLHeapLen] := N; MaxCode := N; ZLDepth[N] := 0;
    End
    Else Tree[N].Dl := 0;
  End;
  While ZLHeapLen < 2 Do
  Begin
    Inc(ZLHeapLen);
    If MaxCode < 2 Then Begin Inc(MaxCode); Node := MaxCode; End Else Node := 0;
    ZLHeap[ZLHeapLen] := Node;
    Tree[Node].Fc := 1; ZLDepth[Node] := 0;
    Dec(ZLOptLen);
    If Which = 0 Then ZLStaticLen := ZLStaticLen - ZLStL[Node].Dl
    Else If Which = 1 Then ZLStaticLen := ZLStaticLen - ZLStD[Node].Dl;
  End;
  MaxCodeOut := MaxCode;
  For N := ZLHeapLen Div 2 DownTo 1 Do ZLPqDownHeap(Tree, N);
  Node := Elems;
  Repeat
    N := ZLHeap[1];
    ZLHeap[1] := ZLHeap[ZLHeapLen]; Dec(ZLHeapLen);
    ZLPqDownHeap(Tree, 1);
    M := ZLHeap[1];
    Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := N;
    Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := M;
    Tree[Node].Fc := (Tree[N].Fc + Tree[M].Fc) And $FFFF;
    If ZLDepth[N] >= ZLDepth[M] Then ZLDepth[Node] := ZLDepth[N] + 1 Else ZLDepth[Node] := ZLDepth[M] + 1;
    Tree[N].Dl := Node; Tree[M].Dl := Node;
    ZLHeap[1] := Node; Inc(Node);
    ZLPqDownHeap(Tree, 1);
  Until ZLHeapLen < 2;
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax] := ZLHeap[1];
  ZLGenBitLen(Tree, Which, MaxCode);
  ZLGenCodes(Tree, MaxCode);
End;

Procedure ZLScanTree(Var Tree : ZLTree; MaxCode : LongInt);
Var N, PrevLen, CurLen, NextLen, Count, MaxCount, MinCount : LongInt;
Begin
  PrevLen := -1; NextLen := Tree[0].Dl; Count := 0; MaxCount := 7; MinCount := 4;
  If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End;
  Tree[MaxCode + 1].Dl := $FFFF;
  For N := 0 To MaxCode Do
  Begin
    CurLen := NextLen; NextLen := Tree[N + 1].Dl;
    Inc(Count);
    If (Count < MaxCount) And (CurLen = NextLen) Then Continue
    Else If Count < MinCount Then ZLBlT[CurLen].Fc := (ZLBlT[CurLen].Fc + Count) And $FFFF
    Else If CurLen <> 0 Then
    Begin
      If CurLen <> PrevLen Then ZLBlT[CurLen].Fc := (ZLBlT[CurLen].Fc + 1) And $FFFF;
      ZLBlT[16].Fc := (ZLBlT[16].Fc + 1) And $FFFF;
    End
    Else If Count <= 10 Then ZLBlT[17].Fc := (ZLBlT[17].Fc + 1) And $FFFF
    Else ZLBlT[18].Fc := (ZLBlT[18].Fc + 1) And $FFFF;
    Count := 0; PrevLen := CurLen;
    If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End
    Else If CurLen = NextLen Then Begin MaxCount := 6; MinCount := 3; End
    Else Begin MaxCount := 7; MinCount := 4; End;
  End;
End;

Procedure ZLSendCode(C : LongInt; Var Tree : ZLTree);
Begin
  ZLSendBits(Tree[C].Fc, Tree[C].Dl);
End;

Procedure ZLSendTree(Var Tree : ZLTree; MaxCode : LongInt);
Var N, PrevLen, CurLen, NextLen, Count, MaxCount, MinCount : LongInt;
Begin
  PrevLen := -1; NextLen := Tree[0].Dl; Count := 0; MaxCount := 7; MinCount := 4;
  If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End;
  For N := 0 To MaxCode Do
  Begin
    CurLen := NextLen; NextLen := Tree[N + 1].Dl;
    Inc(Count);
    If (Count < MaxCount) And (CurLen = NextLen) Then Continue
    Else If Count < MinCount Then
    Begin
      Repeat
        ZLSendCode(CurLen, ZLBlT); Dec(Count);
      Until Count = 0;
    End
    Else If CurLen <> 0 Then
    Begin
      If CurLen <> PrevLen Then
      Begin
        ZLSendCode(CurLen, ZLBlT); Dec(Count);
      End;
      ZLSendCode(16, ZLBlT); ZLSendBits(Count - 3, 2);
    End
    Else If Count <= 10 Then
    Begin
      ZLSendCode(17, ZLBlT); ZLSendBits(Count - 3, 3);
    End
    Else
    Begin
      ZLSendCode(18, ZLBlT); ZLSendBits(Count - 11, 7);
    End;
    Count := 0; PrevLen := CurLen;
    If NextLen = 0 Then Begin MaxCount := 138; MinCount := 3; End
    Else If CurLen = NextLen Then Begin MaxCount := 6; MinCount := 3; End
    Else Begin MaxCount := 7; MinCount := 4; End;
  End;
End;

Function ZLBuildBlTree : LongInt;
Var MaxBlIndex : LongInt;
Begin
  ZLScanTree(ZLDynL, ZLLMax);
  ZLScanTree(ZLDynD, ZLDMax);
  ZLBuildTree(ZLBlT, 2, ZLBMax);
  MaxBlIndex := 18;
  While MaxBlIndex >= 3 Do
  Begin
    If ZLBlT[ZLBLOrder[MaxBlIndex]].Dl <> 0 Then Break;
    Dec(MaxBlIndex);
  End;
  ZLOptLen := ZLOptLen + 3 * (MaxBlIndex + 1) + 5 + 5 + 4;
  ZLBuildBlTree := MaxBlIndex;
End;

Procedure ZLSendAllTrees(LCodes, DCodes, BlCodes : LongInt);
Var Rank : LongInt;
Begin
  ZLSendBits(LCodes - 257, 5);
  ZLSendBits(DCodes - 1, 5);
  ZLSendBits(BlCodes - 4, 4);
  For Rank := 0 To BlCodes - 1 Do ZLSendBits(ZLBlT[ZLBLOrder[Rank]].Dl, 3);
  ZLSendTree(ZLDynL, LCodes - 1);
  ZLSendTree(ZLDynD, DCodes - 1);
End;

Procedure ZLStoredBlock(BufAt : LongInt; StoredLen : LongInt; Last : LongInt);
Begin
  ZLSendBits(Last, 3);
  ZLBiWindup;
  ZLPutShort(StoredLen And $FFFF);
  ZLPutShort((Not StoredLen) And $FFFF);
  If StoredLen <> 0 Then Move(ZLWin^[BufAt], ZLPend^[ZLPending], StoredLen);
  Inc(ZLPending, StoredLen);
End;

Procedure ZLCompressBlock(Var LTree, DTree : ZLTree);
Var Dist, Lc, Sx, Code, Extra : LongInt;
Begin
  Sx := 0;
  If ZLSymNext <> 0 Then
    Repeat
      Dist := ZLPend^[ZLLitBuf + Sx]; Inc(Sx);
      Dist := Dist + ZLPend^[ZLLitBuf + Sx] * 256; Inc(Sx);
      Lc := ZLPend^[ZLLitBuf + Sx]; Inc(Sx);
      If Dist = 0 Then ZLSendCode(Lc, LTree)
      Else
      Begin
        Code := ZLLenCode[Lc];
        ZLSendCode(Code + 257, LTree);
        Extra := ZLExtraL[Code];
        If Extra <> 0 Then
        Begin
          Lc := Lc - ZLBaseLen[Code]; ZLSendBits(Lc, Extra);
        End;
        Dec(Dist);
        Code := ZLDCode(Dist);
        ZLSendCode(Code, DTree);
        Extra := ZLExtraD[Code];
        If Extra <> 0 Then
        Begin
          Dist := Dist - ZLBaseDist[Code]; ZLSendBits(Dist, Extra);
        End;
      End;
    Until Sx >= ZLSymNext;
  ZLSendCode(256, LTree);
End;

Procedure ZLFlushBlock(BufAt, StoredLen, Last : LongInt);
Var OptLenB, StaticLenB, MaxBlIndex : LongInt;
Begin
  MaxBlIndex := 0;
  If ZLLevel > 0 Then
  Begin
    ZLBuildTree(ZLDynL, 0, ZLLMax);
    ZLBuildTree(ZLDynD, 1, ZLDMax);
    MaxBlIndex := ZLBuildBlTree;
    OptLenB := (ZLOptLen + 3 + 7) Shr 3;
    StaticLenB := (ZLStaticLen + 3 + 7) Shr 3;
    If StaticLenB <= OptLenB Then OptLenB := StaticLenB;
  End
  Else
  Begin
    OptLenB := StoredLen + 5; StaticLenB := OptLenB;
  End;
  If (StoredLen + 4 <= OptLenB) And (BufAt >= 0) Then ZLStoredBlock(BufAt, StoredLen, Last)
  Else If StaticLenB = OptLenB Then
  Begin
    ZLSendBits(2 + Last, 3);
    ZLCompressBlock(ZLStL, ZLStD);
  End
  Else
  Begin
    ZLSendBits(4 + Last, 3);
    ZLSendAllTrees(ZLLMax + 1, ZLDMax + 1, MaxBlIndex + 1);
    ZLCompressBlock(ZLDynL, ZLDynD);
  End;
  ZLInitBlock;
  If Last <> 0 Then ZLBiWindup;
End;

Function ZLTallyLit(C : LongInt) : Boolean;
Begin
  ZLPend^[ZLLitBuf + ZLSymNext] := 0; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := 0; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := C; Inc(ZLSymNext);
  ZLDynL[C].Fc := (ZLDynL[C].Fc + 1) And $FFFF;
  ZLTallyLit := ZLSymNext = ZLSymEnd;
End;

Function ZLTallyDist(Dist, Len : LongInt) : Boolean;
Var Code : LongInt;
Begin
  Dist := Dist And $FFFF; Len := Len And 255;
  ZLPend^[ZLLitBuf + ZLSymNext] := Dist And 255; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := Dist Shr 8; Inc(ZLSymNext);
  ZLPend^[ZLLitBuf + ZLSymNext] := Len; Inc(ZLSymNext);
  Dec(Dist);
  Code := ZLLenCode[Len] + 257;
  ZLDynL[Code].Fc := (ZLDynL[Code].Fc + 1) And $FFFF;
  Code := ZLDCode(Dist);
  ZLDynD[Code].Fc := (ZLDynD[Code].Fc + 1) And $FFFF;
  ZLTallyDist := ZLSymNext = ZLSymEnd;
End;

Procedure ZLClearHash;
Begin
  FillChar(ZLHead^, ZLWSize * 2, 0);
End;

Procedure ZLSlideHash;
Var N, M : LongInt;
Begin
  For N := 0 To ZLWSize - 1 Do
  Begin
    M := ZLHead^[N];
    If M >= ZLWSize Then ZLHead^[N] := M - ZLWSize Else ZLHead^[N] := 0;
    M := ZLPrev^[N];
    If M >= ZLWSize Then ZLPrev^[N] := M - ZLWSize Else ZLPrev^[N] := 0;
  End;
End;

Function ZLReadBuf(Buf : PMtBytes; At, Size : LongInt) : LongInt;
Var Len : LongInt;
Begin
  Len := ZLAvailIn; If Len > Size Then Len := Size;
  If Len = 0 Then Begin ZLReadBuf := 0; Exit; End;
  Dec(ZLAvailIn, Len);
  Move(ZLIn^[ZLInPos], Buf^[At], Len);
  Inc(ZLInPos, Len); Inc(ZLTotalIn, Len);
  ZLReadBuf := Len;
End;

Procedure ZLUpdHash(C : LongInt);
Begin
  ZLInsH := ((ZLInsH Shl ZLHashShift) Xor C) And ZLHashMask;
End;

Function ZLInsertString(Str : LongInt) : LongInt;
Var H : LongInt;
Begin
  ZLUpdHash(ZLWin^[Str + 2]);
  H := ZLHead^[ZLInsH];
  ZLPrev^[Str And ZLWMask] := H;
  ZLHead^[ZLInsH] := Str;
  ZLInsertString := H;
End;

Procedure ZLFillWindow;
Var N, More, Str, Curr, Init : LongInt;
Begin
  Repeat
    More := ZLWinSize - ZLLookahead - ZLStrStart;
    If ZLStrStart >= ZLWSize + ZLMaxDist Then
    Begin
      Move(ZLWin^[ZLWSize], ZLWin^[0], ZLWSize - More);
      Dec(ZLMatchStart, ZLWSize);
      Dec(ZLStrStart, ZLWSize);
      Dec(ZLBlockStart, ZLWSize);
      If ZLInsert > ZLStrStart Then ZLInsert := ZLStrStart;
      ZLSlideHash;
      Inc(More, ZLWSize);
    End;
    If ZLAvailIn = 0 Then Break;
    N := ZLReadBuf(ZLWin, ZLStrStart + ZLLookahead, More);
    Inc(ZLLookahead, N);
    If ZLLookahead + ZLInsert >= 3 Then
    Begin
      Str := ZLStrStart - ZLInsert;
      ZLInsH := ZLWin^[Str];
      ZLUpdHash(ZLWin^[Str + 1]);
      While ZLInsert <> 0 Do
      Begin
        ZLUpdHash(ZLWin^[Str + 2]);
        ZLPrev^[Str And ZLWMask] := ZLHead^[ZLInsH];
        ZLHead^[ZLInsH] := Str;
        Inc(Str); Dec(ZLInsert);
        If ZLLookahead + ZLInsert < 3 Then Break;
      End;
    End;
  Until (ZLLookahead >= ZLMinLook) Or (ZLAvailIn = 0);
  If ZLHighWater < ZLWinSize Then
  Begin
    Curr := ZLStrStart + ZLLookahead;
    If ZLHighWater < Curr Then
    Begin
      Init := ZLWinSize - Curr; If Init > 258 Then Init := 258;
      FillChar(ZLWin^[Curr], Init, 0);
      ZLHighWater := Curr + Init;
    End
    Else If ZLHighWater < Curr + 258 Then
    Begin
      Init := Curr + 258 - ZLHighWater;
      If Init > ZLWinSize - ZLHighWater Then Init := ZLWinSize - ZLHighWater;
      FillChar(ZLWin^[ZLHighWater], Init, 0);
      Inc(ZLHighWater, Init);
    End;
  End;
End;

Function ZLLongestMatch(CurMatch : LongInt) : LongInt;
Var Chain, Scan, Match, S, M, Len, BestLen, NiceMatch, Limit, StrEnd : LongInt;
    End1, End0 : Byte;
Begin
  Chain := ZLMaxChain; Scan := ZLStrStart; BestLen := ZLPrevLen; NiceMatch := ZLNice;
  If ZLStrStart > ZLMaxDist Then Limit := ZLStrStart - ZLMaxDist Else Limit := 0;
  StrEnd := ZLStrStart + 258;
  End1 := ZLWin^[Scan + BestLen - 1]; End0 := ZLWin^[Scan + BestLen];
  If ZLPrevLen >= ZLGood Then Chain := Chain Shr 2;
  If NiceMatch > ZLLookahead Then NiceMatch := ZLLookahead;
  Repeat
    Match := CurMatch;
    If (ZLWin^[Match + BestLen] = End0) And (ZLWin^[Match + BestLen - 1] = End1)
       And (ZLWin^[Match] = ZLWin^[Scan]) And (ZLWin^[Match + 1] = ZLWin^[Scan + 1]) Then
    Begin
      S := Scan + 2; M := Match + 2;
      Repeat
        Inc(S); Inc(M);
      Until (ZLWin^[S] <> ZLWin^[M]) Or (S >= StrEnd);
      Len := 258 - (StrEnd - S);
      If Len > BestLen Then
      Begin
        ZLMatchStart := CurMatch; BestLen := Len;
        If Len >= NiceMatch Then Break;
        End1 := ZLWin^[Scan + BestLen - 1]; End0 := ZLWin^[Scan + BestLen];
      End;
    End;
    CurMatch := ZLPrev^[CurMatch And ZLWMask];
    If CurMatch <= Limit Then Break;
    Dec(Chain);
  Until Chain = 0;
  If BestLen <= ZLLookahead Then ZLLongestMatch := BestLen Else ZLLongestMatch := ZLLookahead;
End;

Procedure ZLFlushPending;
Var Len : LongInt;
Begin
  ZLBiFlush;
  Len := ZLPending; If Len > ZLAvailOut Then Len := ZLAvailOut;
  If Len = 0 Then Exit;
  Move(ZLPend^[ZLPendOut], ZLOut^[ZLOutPos], Len);
  Inc(ZLOutPos, Len); Inc(ZLPendOut, Len); Inc(ZLTotalOut, Len);
  Dec(ZLAvailOut, Len); Dec(ZLPending, Len);
  If ZLPending = 0 Then ZLPendOut := 0;
End;

Procedure ZLFlushBlockOnly(Last : LongInt);
Begin
  If ZLBlockStart >= 0 Then ZLFlushBlock(ZLBlockStart, ZLStrStart - ZLBlockStart, Last)
  Else ZLFlushBlock(-1, ZLStrStart - ZLBlockStart, Last);
  ZLBlockStart := ZLStrStart;
  ZLFlushPending;
End;

Function ZLDeflateFast(Flush : LongInt) : LongInt;
Var HashHead : LongInt; Fl : Boolean;
Begin
  Repeat
    If ZLLookahead < ZLMinLook Then
    Begin
      ZLFillWindow;
      If (ZLLookahead < ZLMinLook) And (Flush = 0) Then Begin ZLDeflateFast := 0; Exit; End;
      If ZLLookahead = 0 Then Break;
    End;
    HashHead := 0;
    If ZLLookahead >= 3 Then HashHead := ZLInsertString(ZLStrStart);
    If (HashHead <> 0) And (ZLStrStart - HashHead <= ZLMaxDist) Then ZLMatchLen := ZLLongestMatch(HashHead);
    If ZLMatchLen >= 3 Then
    Begin
      Fl := ZLTallyDist(ZLStrStart - ZLMatchStart, ZLMatchLen - 3);
      Dec(ZLLookahead, ZLMatchLen);
      If (ZLMatchLen <= ZLMaxLazy) And (ZLLookahead >= 3) Then
      Begin
        Dec(ZLMatchLen);
        Repeat
          Inc(ZLStrStart);
          HashHead := ZLInsertString(ZLStrStart);
          Dec(ZLMatchLen);
        Until ZLMatchLen = 0;
        Inc(ZLStrStart);
      End
      Else
      Begin
        Inc(ZLStrStart, ZLMatchLen);
        ZLMatchLen := 0;
        ZLInsH := ZLWin^[ZLStrStart];
        ZLUpdHash(ZLWin^[ZLStrStart + 1]);
      End;
    End
    Else
    Begin
      Fl := ZLTallyLit(ZLWin^[ZLStrStart]);
      Dec(ZLLookahead); Inc(ZLStrStart);
    End;
    If Fl Then
    Begin
      ZLFlushBlockOnly(0);
      If ZLAvailOut = 0 Then Begin ZLDeflateFast := 0; Exit; End;
    End;
  Until False;
  If ZLStrStart < 2 Then ZLInsert := ZLStrStart Else ZLInsert := 2;
  If Flush = 4 Then
  Begin
    ZLFlushBlockOnly(1);
    If ZLAvailOut = 0 Then ZLDeflateFast := 2 Else ZLDeflateFast := 3;
    Exit;
  End;
  If ZLSymNext <> 0 Then
  Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut = 0 Then Begin ZLDeflateFast := 0; Exit; End;
  End;
  ZLDeflateFast := 1;
End;

Function ZLDeflateSlow(Flush : LongInt) : LongInt;
Var HashHead, MaxInsert : LongInt; Fl : Boolean;
Begin
  Fl := False;
  Repeat
    If ZLLookahead < ZLMinLook Then
    Begin
      ZLFillWindow;
      If (ZLLookahead < ZLMinLook) And (Flush = 0) Then Begin ZLDeflateSlow := 0; Exit; End;
      If ZLLookahead = 0 Then Break;
    End;
    HashHead := 0;
    If ZLLookahead >= 3 Then HashHead := ZLInsertString(ZLStrStart);
    ZLPrevLen := ZLMatchLen; ZLPrevMatch := ZLMatchStart;
    ZLMatchLen := 2;
    If (HashHead <> 0) And (ZLPrevLen < ZLMaxLazy) And (ZLStrStart - HashHead <= ZLMaxDist) Then
    Begin
      ZLMatchLen := ZLLongestMatch(HashHead);
      If (ZLMatchLen <= 5) And (ZLMatchLen = 3) And (ZLStrStart - ZLMatchStart > 4096) Then ZLMatchLen := 2;
    End;
    If (ZLPrevLen >= 3) And (ZLMatchLen <= ZLPrevLen) Then
    Begin
      MaxInsert := ZLStrStart + ZLLookahead - 3;
      Fl := ZLTallyDist(ZLStrStart - 1 - ZLPrevMatch, ZLPrevLen - 3);
      Dec(ZLLookahead, ZLPrevLen - 1);
      Dec(ZLPrevLen, 2);
      Repeat
        Inc(ZLStrStart);
        If ZLStrStart <= MaxInsert Then HashHead := ZLInsertString(ZLStrStart);
        Dec(ZLPrevLen);
      Until ZLPrevLen = 0;
      ZLMatchAvail := 0;
      ZLMatchLen := 2;
      Inc(ZLStrStart);
      If Fl Then
      Begin
        ZLFlushBlockOnly(0);
        If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
      End;
    End
    Else If ZLMatchAvail <> 0 Then
    Begin
      Fl := ZLTallyLit(ZLWin^[ZLStrStart - 1]);
      If Fl Then ZLFlushBlockOnly(0);
      Inc(ZLStrStart); Dec(ZLLookahead);
      If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
    End
    Else
    Begin
      ZLMatchAvail := 1; Inc(ZLStrStart); Dec(ZLLookahead);
    End;
  Until False;
  If ZLMatchAvail <> 0 Then
  Begin
    Fl := ZLTallyLit(ZLWin^[ZLStrStart - 1]);
    ZLMatchAvail := 0;
  End;
  If ZLStrStart < 2 Then ZLInsert := ZLStrStart Else ZLInsert := 2;
  If Flush = 4 Then
  Begin
    ZLFlushBlockOnly(1);
    If ZLAvailOut = 0 Then ZLDeflateSlow := 2 Else ZLDeflateSlow := 3;
    Exit;
  End;
  If ZLSymNext <> 0 Then
  Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut = 0 Then Begin ZLDeflateSlow := 0; Exit; End;
  End;
  ZLDeflateSlow := 1;
End;

Procedure ZLLmInit;
Begin
  ZLClearHash;
  ZLMaxLazy := ZLCfg[ZLLevel * 4 + 1]; ZLGood := ZLCfg[ZLLevel * 4];
  ZLNice := ZLCfg[ZLLevel * 4 + 2]; ZLMaxChain := ZLCfg[ZLLevel * 4 + 3];
  ZLStrStart := 0; ZLBlockStart := 0; ZLLookahead := 0; ZLInsert := 0;
  ZLMatchLen := 2; ZLPrevLen := 2; ZLMatchAvail := 0; ZLInsH := 0;
End;

Function ZLDeflateInit(Level : LongInt) : Boolean;
Begin
  ZLDeflateInit := False;
  If (Level < 1) Or (Level > 9) Then Level := 6;
  ZLStaticInit;
  GetMem(ZLWin, ZLWinSize + 512);
  GetMem(ZLPend, ZLPendSize);
  GetMem(ZLPrev, ZLWSize * 2); GetMem(ZLHead, ZLWSize * 2);
  GetMem(ZLIn, MtBufSz); GetMem(ZLOut, MtBufSz);
  If (ZLWin = Nil) Or (ZLPend = Nil) Or (ZLPrev = Nil) Or (ZLHead = Nil) Or (ZLIn = Nil) Or (ZLOut = Nil) Then Exit;
  FillChar(ZLWin^, ZLWinSize + 512, 0);
  FillChar(ZLPrev^, ZLWSize * 2, 0);
  ZLHighWater := 0; ZLLevel := Level;
  ZLTotalIn := 0; ZLTotalOut := 0; ZLPending := 0; ZLPendOut := 0;
  ZLStatus := 113; ZLLastFlush := -2;
  ZLBiBuf := 0; ZLBiValid := 0;
  ZLInitBlock;
  ZLLmInit;
  ZLInPos := 0; ZLAvailIn := 0; ZLOutPos := 0; ZLAvailOut := 0;
  ZLDeflateInit := True;
End;

Procedure ZLDeflateEnd;
Begin
  If ZLWin <> Nil Then FreeMem(ZLWin, ZLWinSize + 512);
  If ZLPend <> Nil Then FreeMem(ZLPend, ZLPendSize);
  If ZLPrev <> Nil Then FreeMem(ZLPrev, ZLWSize * 2);
  If ZLHead <> Nil Then FreeMem(ZLHead, ZLWSize * 2);
  If ZLIn <> Nil Then FreeMem(ZLIn, MtBufSz);
  If ZLOut <> Nil Then FreeMem(ZLOut, MtBufSz);
  ZLWin := Nil; ZLPend := Nil; ZLPrev := Nil; ZLHead := Nil; ZLIn := Nil; ZLOut := Nil;
End;

Function ZLDeflate(Flush : LongInt) : LongInt;
Var BState : LongInt;
Begin
  If ZLAvailOut = 0 Then Begin ZLDeflate := -5; Exit; End;
  ZLLastFlush := Flush;
  If ZLPending <> 0 Then
  Begin
    ZLFlushPending;
    If ZLAvailOut = 0 Then Begin ZLLastFlush := -1; ZLDeflate := 0; Exit; End;
  End;
  If (ZLStatus = 666) And (ZLAvailIn <> 0) Then Begin ZLDeflate := -5; Exit; End;
  If (ZLAvailIn <> 0) Or (ZLLookahead <> 0) Or ((Flush <> 0) And (ZLStatus <> 666)) Then
  Begin
    If ZLLevel <= 3 Then BState := ZLDeflateFast(Flush)
    Else BState := ZLDeflateSlow(Flush);
    If (BState = 2) Or (BState = 3) Then ZLStatus := 666;
    If (BState = 0) Or (BState = 2) Then
    Begin
      If ZLAvailOut = 0 Then ZLLastFlush := -1;
      ZLDeflate := 0; Exit;
    End;
  End;
  If Flush <> 4 Then Begin ZLDeflate := 0; Exit; End;
  ZLDeflate := 1;
End;

{ compresse la source (MtSrc) vers l'archive (MtAw) en Deflate brut }
Procedure MtDeflate(Level : LongInt);
Var N, Fl, R : LongInt; Eof : Boolean;
Begin
  If Not ZLDeflateInit(Level) Then
  Begin
    ZLDeflateEnd;
    MtErr := AE_MEM;
    Exit;
  End;
  Eof := False;
  Repeat
    If (ZLAvailIn = 0) And Not Eof Then
    Begin
      N := MtSrcRead(ZLIn, MtBufSz);
      ZLInPos := 0; ZLAvailIn := N;
      If N = 0 Then Eof := True;
    End;
    If Eof Then Fl := 4 Else Fl := 0;
    ZLOutPos := 0; ZLAvailOut := MtBufSz;
    R := ZLDeflate(Fl);
    MtAwBlk(ZLOut, ZLOutPos);
    If R < 0 Then
    Begin
      If MtErr = 0 Then MtErr := AE_FORMAT;
    End;
  Until (Eof And (R = 1)) Or (MtErr <> 0);
  ZLDeflateEnd;
End;

{ ---------------------------------------------------------------------
  BZIP2 : decompression (blocs jusqu'a 900 Ko, plusieurs flux a la suite)
  et compression (transformee de Burrows-Wheeler par doublement de
  prefixes, MTF, RUNA/RUNB, 2 a 6 tables de Huffman). D'apres le format
  de bzip2 (Julian Seward) et BZIP2.PAS du depot LINUX-0.
  --------------------------------------------------------------------- }

Var
  MtBzTab : Array[0..5] Of THuffM;

Function MtBzCrcByte(C, B : LongInt) : LongInt;
Begin
  MtBzCrcByte := (C Shl 8) Xor MtCrcBTab[((C Shr 24) Xor B) And 255];
End;

{ decode les flux bzip2 de l'entree ; Faux si erreur (MtErr) }
Procedure MtBunzip(Limit : LongInt);
Var TT : PMtLongs; TTSize, Level, Magic1, Magic2, BlockCrc, CombCrc, MyComb, OrigPtr : LongInt;
    InUse16, I, J, T, NInUse, AlphaSize, NGroups, NSel, Curr, NBlock, Sym, Es, N, Uc, GroupNo, GroupPos : LongInt;
    SeqToUnseq : Array[0..255] Of Byte;
    Yy : Array[0..255] Of Byte;
    Cftab : Array[0..256] Of LongInt;
    Lens : Array[0..259] Of Byte;
    SelMtf : PMtBytes;
    Pos : Array[0..5] Of Byte;
    TPos, Ch, LastCh, RunCnt, Crc, K : LongInt;
    StreamOk : Boolean;
Begin
  TT := Nil; TTSize := 0;
  GetMem(SelMtf, 18010);
  StreamOk := False;
  Repeat
    { en-tete de flux BZh1..9 }
    If (MtMBits(8) <> Ord('B')) Or (MtMBits(8) <> Ord('Z')) Or (MtMBits(8) <> Ord('h')) Then
    Begin
      If Not StreamOk Then MtErr := AE_FORMAT;
      Break;
    End;
    Level := MtMBits(8) - Ord('0');
    If (Level < 1) Or (Level > 9) Then Begin MtErr := AE_FORMAT; Break; End;
    If TTSize < Level * 100000 Then
    Begin
      If TT <> Nil Then FreeMem(TT, TTSize * 4);
      TTSize := Level * 100000;
      GetMem(TT, TTSize * 4);
      If TT = Nil Then Begin MtErr := AE_MEM; TTSize := 0; Break; End;
    End;
    MyComb := 0;
    While MtErr = 0 Do
    Begin
      Magic1 := MtMBits(24); Magic2 := MtMBits(24);
      If (Magic1 = $177245) And (Magic2 = $385090) Then
      Begin
        CombCrc := MtMBits(16) Shl 16; CombCrc := CombCrc Or MtMBits(16);
        If CombCrc <> MyComb Then MtErr := AE_CRC;
        MtMDrop(MtBC And 7);
        Break;
      End;
      If (Magic1 <> $314159) Or (Magic2 <> $265359) Then Begin MtErr := AE_FORMAT; Break; End;
      BlockCrc := MtMBits(16) Shl 16; BlockCrc := BlockCrc Or MtMBits(16);
      If MtMBits(1) <> 0 Then Begin MtErr := AE_METHOD; Break; End;   { bloc "randomise" }
      OrigPtr := MtMBits(24);
      InUse16 := MtMBits(16);
      NInUse := 0;
      For I := 0 To 15 Do
        If (InUse16 And ($8000 Shr I)) <> 0 Then
        Begin
          J := MtMBits(16);
          For T := 0 To 15 Do
            If (J And ($8000 Shr T)) <> 0 Then
            Begin
              SeqToUnseq[NInUse] := I * 16 + T;
              Inc(NInUse);
            End;
        End;
      If NInUse = 0 Then Begin MtErr := AE_FORMAT; Break; End;
      AlphaSize := NInUse + 2;
      NGroups := MtMBits(3);
      NSel := MtMBits(15);
      If (NGroups < 2) Or (NGroups > 6) Or (NSel < 1) Or (NSel > 18002) Then Begin MtErr := AE_FORMAT; Break; End;
      For I := 0 To NGroups - 1 Do Pos[I] := I;
      For I := 0 To NSel - 1 Do
      Begin
        J := 0;
        While MtMBits(1) = 1 Do
        Begin
          Inc(J);
          If J >= NGroups Then Begin MtErr := AE_FORMAT; Break; End;
        End;
        If MtErr <> 0 Then Break;
        { MTF inverse des selecteurs }
        T := Pos[J];
        While J > 0 Do Begin Pos[J] := Pos[J - 1]; Dec(J); End;
        Pos[0] := T;
        SelMtf^[I] := T;
      End;
      If MtErr <> 0 Then Break;
      For T := 0 To NGroups - 1 Do
      Begin
        Curr := MtMBits(5);
        For I := 0 To AlphaSize - 1 Do
        Begin
          Repeat
            If (Curr < 1) Or (Curr > 20) Then Begin MtErr := AE_FORMAT; Break; End;
            If MtMBits(1) = 0 Then Break;
            If MtMBits(1) = 0 Then Inc(Curr) Else Dec(Curr);
          Until False;
          If MtErr <> 0 Then Break;
          Lens[I] := Curr;
        End;
        If MtErr <> 0 Then Break;
        If Not MtHuffBuild(MtBzTab[T], @Lens, AlphaSize) Then Begin MtErr := AE_FORMAT; Break; End;
      End;
      If MtErr <> 0 Then Break;
      { symboles MTF / RLE2 }
      For I := 0 To 255 Do Begin Yy[I] := I; Cftab[I] := 0; End;
      NBlock := 0; GroupNo := -1; GroupPos := 0;
      Es := 0; N := 1;
      While MtErr = 0 Do
      Begin
        If GroupPos = 0 Then
        Begin
          Inc(GroupNo);
          If GroupNo >= NSel Then Begin MtErr := AE_FORMAT; Break; End;
          GroupPos := 50;
        End;
        Dec(GroupPos);
        Sym := MtHuffDec(MtBzTab[SelMtf^[GroupNo]]);
        If Sym <= 1 Then
        Begin
          If Sym = 0 Then Inc(Es, N) Else Inc(Es, 2 * N);
          N := N * 2;
          If Es > TTSize Then Begin MtErr := AE_FORMAT; Break; End;
          Continue;
        End;
        If Es > 0 Then
        Begin
          Uc := SeqToUnseq[Yy[0]];
          Inc(Cftab[Uc], Es);
          If NBlock + Es > Level * 100000 Then Begin MtErr := AE_FORMAT; Break; End;
          While Es > 0 Do Begin TT^[NBlock] := Uc; Inc(NBlock); Dec(Es); End;
          N := 1;
        End;
        If Sym = NInUse + 1 Then Break;      { fin de bloc }
        J := Sym - 1;
        If J >= NInUse Then Begin MtErr := AE_FORMAT; Break; End;
        T := Yy[J];
        While J > 0 Do Begin Yy[J] := Yy[J - 1]; Dec(J); End;
        Yy[0] := T;
        Uc := SeqToUnseq[T];
        Inc(Cftab[Uc]);
        If NBlock >= Level * 100000 Then Begin MtErr := AE_FORMAT; Break; End;
        TT^[NBlock] := Uc; Inc(NBlock);
        If MtBOver > 8 Then MtErr := AE_FORMAT;
      End;
      If MtErr <> 0 Then Break;
      If (OrigPtr < 0) Or (OrigPtr >= NBlock) Then Begin MtErr := AE_FORMAT; Break; End;
      { transformee inverse }
      J := 0;
      For I := 0 To 255 Do Begin T := Cftab[I]; Cftab[I] := J; Inc(J, T); End;
      For I := 0 To NBlock - 1 Do
      Begin
        Uc := TT^[I] And 255;
        TT^[Cftab[Uc]] := TT^[Cftab[Uc]] Or (I Shl 8);
        Inc(Cftab[Uc]);
      End;
      TPos := TT^[OrigPtr] Shr 8;
      Crc := LongInt($FFFFFFFF);
      LastCh := -1; RunCnt := 0;
      For I := 0 To NBlock - 1 Do
      Begin
        TPos := TT^[TPos];
        Ch := TPos And 255;
        TPos := TPos Shr 8;
        If RunCnt = 4 Then
        Begin
          For K := 1 To Ch Do
          Begin
            MtPutB(LastCh);
            Crc := MtBzCrcByte(Crc, LastCh);
          End;
          RunCnt := 0; LastCh := -1;
          Continue;
        End;
        If Ch = LastCh Then Inc(RunCnt) Else Begin RunCnt := 1; LastCh := Ch; End;
        MtPutB(Ch);
        Crc := MtBzCrcByte(Crc, Ch);
        If MtErr <> 0 Then Break;
      End;
      Crc := Crc Xor LongInt($FFFFFFFF);
      If Crc <> BlockCrc Then MtErr := AE_CRC;
      MyComb := ((MyComb Shl 1) Or (MyComb Shr 31)) Xor Crc;
      If (Limit >= 0) And (MtOutN > Limit) Then MtErr := AE_FORMAT;
    End;
    StreamOk := True;
    { un autre flux concatene ? }
    If MtErr = 0 Then
      If (MtBC < 8) And (MtInPos >= MtInLen) And (MtInLeft <= 0) Then Break;
  Until MtErr <> 0;
  If TT <> Nil Then FreeMem(TT, TTSize * 4);
  FreeMem(SelMtf, 18010);
End;

{ --- compression --- }

Var
  MtBzBlk : PMtBytes;          { bloc apres RLE1 }
  MtBzSA, MtBzRk, MtBzTmp, MtBzCnt : PMtLongs;
  MtBzMtf : PMtWords;
  MtBzSel : PMtBytes;
  MtBzN, MtBzMax, MtBzCrc, MtBzComb : LongInt;

{ tri des rotations : doublement de prefixes avec tris par denombrement }
Procedure MtBzSort(N : LongInt);
Var I, J, K, R, M, Kk, A, B : LongInt;
Begin
  M := 256;
  For I := 0 To M - 1 Do MtBzCnt^[I] := 0;
  For I := 0 To N - 1 Do Inc(MtBzCnt^[MtBzBlk^[I]]);
  J := 0;
  For I := 0 To M - 1 Do Begin K := MtBzCnt^[I]; MtBzCnt^[I] := J; Inc(J, K); End;
  For I := 0 To N - 1 Do
  Begin
    MtBzSA^[MtBzCnt^[MtBzBlk^[I]]] := I;
    Inc(MtBzCnt^[MtBzBlk^[I]]);
  End;
  For I := 0 To N - 1 Do MtBzRk^[I] := MtBzBlk^[I];
  Kk := 1;
  While Kk < N Do
  Begin
    { ordre par la seconde cle : rotations decalees de Kk }
    For J := 0 To N - 1 Do
    Begin
      I := MtBzSA^[J] - Kk;
      If I < 0 Then Inc(I, N);
      MtBzTmp^[J] := I;
    End;
    { tri stable par la premiere cle }
    If M < N Then R := N Else R := M;
    For I := 0 To R - 1 Do MtBzCnt^[I] := 0;
    For I := 0 To N - 1 Do Inc(MtBzCnt^[MtBzRk^[I]]);
    J := 0;
    For I := 0 To R - 1 Do Begin K := MtBzCnt^[I]; MtBzCnt^[I] := J; Inc(J, K); End;
    For J := 0 To N - 1 Do
    Begin
      I := MtBzTmp^[J];
      MtBzSA^[MtBzCnt^[MtBzRk^[I]]] := I;
      Inc(MtBzCnt^[MtBzRk^[I]]);
    End;
    { nouveaux rangs }
    MtBzTmp^[MtBzSA^[0]] := 0;
    R := 0;
    For J := 1 To N - 1 Do
    Begin
      A := MtBzSA^[J]; B := MtBzSA^[J - 1];
      I := A + Kk; If I >= N Then Dec(I, N);
      K := B + Kk; If K >= N Then Dec(K, N);
      If (MtBzRk^[A] <> MtBzRk^[B]) Or (MtBzRk^[I] <> MtBzRk^[K]) Then Inc(R);
      MtBzTmp^[A] := R;
    End;
    For I := 0 To N - 1 Do MtBzRk^[I] := MtBzTmp^[I];
    M := R + 1;
    If M >= N Then Break;
    Kk := Kk * 2;
    MtYield;
    If (ArcCancel <> 0) And (MtErr = 0) Then MtErr := AE_CANCEL;
    If MtErr <> 0 Then Break;
  End;
End;

Procedure MtBzWriteBlock;
Var N, I, J, K, T, OrigPtr, NInUse, NMtf, ZPend, AlphaSize, NGroups, NSel, Iter : LongInt;
    InUse : Array[0..255] Of Boolean;
    Unseq : Array[0..255] Of Byte;
    Yy : Array[0..255] Of Byte;
    Freq : Array[0..259] Of LongInt;
    Lens : Array[0..1559] Of Byte;
    Codes : Array[0..259] Of LongInt;
    LensT : Array[0..259] Of Byte;
    TFreq : Array[0..1559] Of LongInt;
    Cost : Array[0..5] Of LongInt;
    Pos : Array[0..5] Of Byte;
    Gs, Ge, Bt, Bc, NPart, RemF, TFr, AFr, Lo, Hi, V, Curr : LongInt;
    Ch : Byte;
Begin
  N := MtBzN;
  If N = 0 Then Exit;
  MtBzSort(N);
  If MtErr <> 0 Then Exit;
  { BWT : derniere colonne, et position de la chaine d'origine }
  OrigPtr := 0;
  For I := 0 To 255 Do InUse[I] := False;
  For I := 0 To N - 1 Do InUse[MtBzBlk^[I]] := True;
  NInUse := 0;
  For I := 0 To 255 Do
    If InUse[I] Then Begin Unseq[I] := NInUse; Inc(NInUse); End;
  AlphaSize := NInUse + 2;
  For I := 0 To 255 Do Yy[I] := I;
  For I := 0 To AlphaSize - 1 Do Freq[I] := 0;
  NMtf := 0; ZPend := 0;
  For J := 0 To N - 1 Do
  Begin
    I := MtBzSA^[J];
    If I = 0 Then Begin OrigPtr := J; I := N; End;
    Ch := Unseq[MtBzBlk^[I - 1]];
    If Yy[0] = Ch Then Begin Inc(ZPend); Continue; End;
    If ZPend > 0 Then
    Begin
      Dec(ZPend);
      Repeat
        If (ZPend And 1) <> 0 Then T := 1 Else T := 0;
        MtBzMtf^[NMtf] := T; Inc(NMtf); Inc(Freq[T]);
        If ZPend < 2 Then Break;
        ZPend := (ZPend - 2) Div 2;
      Until False;
      ZPend := 0;
    End;
    K := 1;
    While Yy[K] <> Ch Do Inc(K);
    For T := K DownTo 1 Do Yy[T] := Yy[T - 1];
    Yy[0] := Ch;
    MtBzMtf^[NMtf] := K + 1; Inc(NMtf); Inc(Freq[K + 1]);
  End;
  If ZPend > 0 Then
  Begin
    Dec(ZPend);
    Repeat
      If (ZPend And 1) <> 0 Then T := 1 Else T := 0;
      MtBzMtf^[NMtf] := T; Inc(NMtf); Inc(Freq[T]);
      If ZPend < 2 Then Break;
      ZPend := (ZPend - 2) Div 2;
    Until False;
  End;
  MtBzMtf^[NMtf] := NInUse + 1; Inc(NMtf); Inc(Freq[NInUse + 1]);
  { nombre de tables }
  If NMtf < 200 Then NGroups := 2 Else If NMtf < 600 Then NGroups := 3
  Else If NMtf < 1200 Then NGroups := 4 Else If NMtf < 2400 Then NGroups := 5
  Else NGroups := 6;
  { tables de depart : partage des frequences }
  NPart := NGroups; RemF := NMtf; Gs := 0;
  While NPart > 0 Do
  Begin
    TFr := RemF Div NPart;
    Ge := Gs - 1; AFr := 0;
    While (AFr < TFr) And (Ge < AlphaSize - 1) Do
    Begin
      Inc(Ge);
      Inc(AFr, Freq[Ge]);
    End;
    If (Ge > Gs) And (NPart <> NGroups) And (NPart <> 1) And (((NGroups - NPart) Mod 2) = 1) Then
    Begin
      Dec(AFr, Freq[Ge]);
      Dec(Ge);
    End;
    For V := 0 To AlphaSize - 1 Do
      If (V >= Gs) And (V <= Ge) Then Lens[(NPart - 1) * 260 + V] := 0 Else Lens[(NPart - 1) * 260 + V] := 15;
    Dec(NPart);
    Gs := Ge + 1;
    Dec(RemF, AFr);
  End;
  NSel := (NMtf + 49) Div 50;
  { iterations d'amelioration }
  For Iter := 1 To 4 Do
  Begin
    For T := 0 To NGroups - 1 Do
      For V := 0 To AlphaSize - 1 Do TFreq[T * 260 + V] := 0;
    Gs := 0; K := 0;
    While Gs < NMtf Do
    Begin
      Ge := Gs + 49;
      If Ge >= NMtf Then Ge := NMtf - 1;
      For T := 0 To NGroups - 1 Do Cost[T] := 0;
      For I := Gs To Ge Do
      Begin
        V := MtBzMtf^[I];
        For T := 0 To NGroups - 1 Do Inc(Cost[T], Lens[(T) * 260 + V]);
      End;
      Bc := $7FFFFFFF; Bt := 0;
      For T := 0 To NGroups - 1 Do
        If Cost[T] < Bc Then Begin Bc := Cost[T]; Bt := T; End;
      MtBzSel^[K] := Bt; Inc(K);
      For I := Gs To Ge Do Inc(TFreq[Bt * 260 + MtBzMtf^[I]]);
      Gs := Ge + 1;
    End;
    For T := 0 To NGroups - 1 Do
    Begin
      For V := 0 To AlphaSize - 1 Do Freq[V] := TFreq[T * 260 + V] * 16 + 1;
      MtHuffLens(@Freq, AlphaSize, 17, @LensT);
      For V := 0 To AlphaSize - 1 Do Lens[(T) * 260 + V] := LensT[V];
    End;
  End;
  { ecriture du bloc }
  MtMPut($314159, 24); MtMPut($265359, 24);
  MtMPut32(MtBzCrc);
  MtMPut(0, 1);
  MtMPut(OrigPtr, 24);
  V := 0;
  For I := 0 To 15 Do
  Begin
    For J := 0 To 15 Do
      If InUse[I * 16 + J] Then Begin V := V Or ($8000 Shr I); Break; End;
  End;
  MtMPut(V, 16);
  For I := 0 To 15 Do
    If (V And ($8000 Shr I)) <> 0 Then
    Begin
      K := 0;
      For J := 0 To 15 Do If InUse[I * 16 + J] Then K := K Or ($8000 Shr J);
      MtMPut(K, 16);
    End;
  MtMPut(NGroups, 3);
  MtMPut(NSel, 15);
  For I := 0 To NGroups - 1 Do Pos[I] := I;
  For I := 0 To NSel - 1 Do
  Begin
    T := MtBzSel^[I];
    J := 0;
    While Pos[J] <> T Do Inc(J);
    For K := J DownTo 1 Do Pos[K] := Pos[K - 1];
    Pos[0] := T;
    For K := 1 To J Do MtMPut(1, 1);
    MtMPut(0, 1);
  End;
  For T := 0 To NGroups - 1 Do
  Begin
    Curr := Lens[T * 260];
    MtMPut(Curr, 5);
    For V := 0 To AlphaSize - 1 Do
    Begin
      While Curr < Lens[(T) * 260 + V] Do Begin MtMPut(2, 2); Inc(Curr); End;
      While Curr > Lens[(T) * 260 + V] Do Begin MtMPut(3, 2); Dec(Curr); End;
      MtMPut(0, 1);
    End;
  End;
  Gs := 0; K := 0;
  While Gs < NMtf Do
  Begin
    Ge := Gs + 49;
    If Ge >= NMtf Then Ge := NMtf - 1;
    T := MtBzSel^[K]; Inc(K);
    For V := 0 To AlphaSize - 1 Do LensT[V] := Lens[(T) * 260 + V];
    MtHuffCodes(@LensT, AlphaSize, @Codes);
    For I := Gs To Ge Do
    Begin
      V := MtBzMtf^[I];
      MtMPut(Codes[V], LensT[V]);
    End;
    Gs := Ge + 1;
  End;
  Lo := 0; Hi := 0;
  MtBzComb := ((MtBzComb Shl 1) Or (MtBzComb Shr 31)) Xor MtBzCrc;
End;

{ compresse la source en un flux bzip2 (Level : 1 a 9, centaines de Ko) }
Procedure MtBzip2(Level : LongInt);
Var C, RunCh, RunLen, K, Sz : LongInt;

  Procedure FlushRun;
  Var K : LongInt;
  Begin
    If RunLen = 0 Then Exit;
    For K := 1 To RunLen Do MtBzCrc := MtBzCrcByte(MtBzCrc, RunCh);
    If RunLen < 4 Then
      For K := 1 To RunLen Do Begin MtBzBlk^[MtBzN] := RunCh; Inc(MtBzN); End
    Else
    Begin
      For K := 1 To 4 Do Begin MtBzBlk^[MtBzN] := RunCh; Inc(MtBzN); End;
      MtBzBlk^[MtBzN] := RunLen - 4; Inc(MtBzN);
    End;
    RunLen := 0;
  End;

  Procedure EndBlock;
  Begin
    If MtBzN > 0 Then
    Begin
      MtBzCrc := MtBzCrc Xor LongInt($FFFFFFFF);
      MtBzWriteBlock;
    End;
    MtBzN := 0;
    MtBzCrc := LongInt($FFFFFFFF);
  End;

Begin
  If Level < 1 Then Level := 1;
  If Level > 9 Then Level := 9;
  MtBzMax := Level * 100000 - 19;
  Sz := Level * 100000 + 64;
  GetMem(MtBzBlk, Sz); GetMem(MtBzSA, Sz * 4); GetMem(MtBzRk, Sz * 4);
  GetMem(MtBzTmp, Sz * 4); GetMem(MtBzCnt, Sz * 4); GetMem(MtBzMtf, Sz * 2 + 16);
  GetMem(MtBzSel, 18010);
  If (MtBzBlk = Nil) Or (MtBzSA = Nil) Or (MtBzRk = Nil) Or (MtBzTmp = Nil) Or (MtBzCnt = Nil) Or
     (MtBzMtf = Nil) Or (MtBzSel = Nil) Then
    MtErr := AE_MEM;
  MtMPut(Ord('B'), 8); MtMPut(Ord('Z'), 8); MtMPut(Ord('h'), 8); MtMPut(Ord('0') + Level, 8);
  MtBzN := 0; MtBzCrc := LongInt($FFFFFFFF); MtBzComb := 0;
  RunLen := 0; RunCh := -1;
  While MtErr = 0 Do
  Begin
    C := MtSrcGetB;
    If C < 0 Then Break;
    If (C = RunCh) And (RunLen < 255) Then Inc(RunLen)
    Else
    Begin
      FlushRun;
      If MtBzN >= MtBzMax - 6 Then EndBlock;
      RunCh := C; RunLen := 1;
    End;
  End;
  FlushRun;
  EndBlock;
  MtMPut($177245, 24); MtMPut($385090, 24);
  MtMPut32(MtBzComb);
  MtMFlush;
  K := 0;
  FreeMem(MtBzBlk, Sz); FreeMem(MtBzSA, Sz * 4); FreeMem(MtBzRk, Sz * 4);
  FreeMem(MtBzTmp, Sz * 4); FreeMem(MtBzCnt, Sz * 4); FreeMem(MtBzMtf, Sz * 2 + 16);
  FreeMem(MtBzSel, 18010);
End;

{ ---------------------------------------------------------------------
  LZMA / LZMA2 : decodeur (ZIP methode 14, .lzma, .xz) et codeur LZMA2
  (glouton avec chaines de hachage, comme KERNEL32/USR/XZ.PAS du depot
  LINUX-0, mais en flux : fenetre glissante, blocs LZMA2 de 60 Ko).
  --------------------------------------------------------------------- }

Const
  LzIsMatch = 0; LzIsRep = 192; LzIsRepG0 = 204; LzIsRepG1 = 216; LzIsRepG2 = 228;
  LzIsRep0Long = 240; LzPosSlot = 432; LzSpecPos = 688; LzAlign = 816;
  LzLenC = 832; LzRepLenC = 1346; LzLit = 1860;

Var
  MtLzP : PMtWords;
  MtLzPSize : LongInt;
  MtLzLc, MtLzLp, MtLzPb : LongInt;
  MtLzState, MtLzRep0, MtLzRep1, MtLzRep2, MtLzRep3 : LongInt;
  MtLzRange, MtLzCode : LongInt;
  MtLzDict : PMtBytes;
  MtLzDictSize, MtLzDPos, MtLzFull, MtLzTotal : LongInt;

Function MtLzProps(B : LongInt) : Boolean;
Var N : LongInt;
Begin
  MtLzProps := False;
  If (B < 0) Or (B >= 225) Then Exit;
  MtLzLc := B Mod 9; B := B Div 9;
  MtLzLp := B Mod 5; MtLzPb := B Div 5;
  If MtLzLc + MtLzLp > 8 Then Exit;
  N := LzLit + ($300 Shl (MtLzLc + MtLzLp));
  If N > MtLzPSize Then
  Begin
    If MtLzP <> Nil Then FreeMem(MtLzP, MtLzPSize * 2);
    MtLzPSize := N;
    GetMem(MtLzP, N * 2);
    If MtLzP = Nil Then Begin MtLzPSize := 0; Exit; End;
  End;
  MtLzProps := True;
End;

Procedure MtLzReset;
Var I, N : LongInt;
Begin
  N := LzLit + ($300 Shl (MtLzLc + MtLzLp));
  For I := 0 To N - 1 Do MtLzP^[I] := 1024;
  MtLzState := 0; MtLzRep0 := 0; MtLzRep1 := 0; MtLzRep2 := 0; MtLzRep3 := 0;
End;

Procedure MtLzFreeAll;
Begin
  If MtLzP <> Nil Then FreeMem(MtLzP, MtLzPSize * 2);
  MtLzP := Nil; MtLzPSize := 0;
  If MtLzDict <> Nil Then FreeMem(MtLzDict, MtLzDictSize);
  MtLzDict := Nil; MtLzDictSize := 0;
End;

Function MtLzDictAlloc(Size : LongInt) : Boolean;
Begin
  If Size < 4096 Then Size := 4096;
  If (MtLzDict <> Nil) And (MtLzDictSize <> Size) Then
  Begin
    FreeMem(MtLzDict, MtLzDictSize);
    MtLzDict := Nil;
  End;
  If MtLzDict = Nil Then
  Begin
    GetMem(MtLzDict, Size);
    MtLzDictSize := Size;
  End;
  MtLzDPos := 0; MtLzFull := 0; MtLzTotal := 0;
  MtLzDictAlloc := MtLzDict <> Nil;
  If MtLzDict = Nil Then MtLzDictSize := 0;
End;

{ --- decodeur de plage --- }

Procedure MtRcInit;
Var K : LongInt;
Begin
  MtLzRange := LongInt($FFFFFFFF); MtLzCode := 0;
  MtGetB;
  For K := 1 To 4 Do MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
End;

Function MtRcBit(I : LongInt) : LongInt;
Var Bound, P : LongInt;
Begin
  P := MtLzP^[I];
  Bound := (MtLzRange Shr 11) * P;
  If MtULess(MtLzCode, Bound) Then
  Begin
    MtLzRange := Bound;
    MtLzP^[I] := P + ((2048 - P) Shr 5);
    MtRcBit := 0;
  End
  Else
  Begin
    MtLzRange := MtLzRange - Bound;
    MtLzCode := MtLzCode - Bound;
    MtLzP^[I] := P - (P Shr 5);
    MtRcBit := 1;
  End;
  If MtULess(MtLzRange, $01000000) Then
  Begin
    MtLzRange := MtLzRange Shl 8;
    MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
  End;
End;

Function MtRcDirect(N : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While N > 0 Do
  Begin
    MtLzRange := MtLzRange Shr 1;
    If MtULess(MtLzCode, MtLzRange) Then R := R Shl 1
    Else
    Begin
      MtLzCode := MtLzCode - MtLzRange;
      R := (R Shl 1) Or 1;
    End;
    If MtULess(MtLzRange, $01000000) Then
    Begin
      MtLzRange := MtLzRange Shl 8;
      MtLzCode := (MtLzCode Shl 8) Or (MtGetB And 255);
    End;
    Dec(N);
  End;
  MtRcDirect := R;
End;

Function MtRcTree(Base, Bits : LongInt) : LongInt;
Var M, K : LongInt;
Begin
  M := 1;
  For K := 1 To Bits Do M := (M Shl 1) Or MtRcBit(Base + M);
  MtRcTree := M - (LongInt(1) Shl Bits);
End;

Function MtRcRTree(Base, Bits : LongInt) : LongInt;
Var M, K, R, B : LongInt;
Begin
  M := 1; R := 0;
  For K := 0 To Bits - 1 Do
  Begin
    B := MtRcBit(Base + M);
    M := (M Shl 1) Or B;
    R := R Or (B Shl K);
  End;
  MtRcRTree := R;
End;

Function MtLzLenDec(Base, PosState : LongInt) : LongInt;
Begin
  If MtRcBit(Base) = 0 Then MtLzLenDec := MtRcTree(Base + 2 + PosState * 8, 3)
  Else If MtRcBit(Base + 1) = 0 Then MtLzLenDec := 8 + MtRcTree(Base + 130 + PosState * 8, 3)
  Else MtLzLenDec := 16 + MtRcTree(Base + 258, 8);
End;

Procedure MtLzPut(B : LongInt);
Begin
  MtLzDict^[MtLzDPos] := B;
  Inc(MtLzDPos);
  If MtLzDPos >= MtLzDictSize Then MtLzDPos := 0;
  If MtLzFull < MtLzDictSize Then Inc(MtLzFull);
  Inc(MtLzTotal);
  MtPutB(B);
End;

Function MtLzGet(Dist : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := MtLzDPos - Dist - 1;
  If P < 0 Then Inc(P, MtLzDictSize);
  MtLzGet := MtLzDict^[P];
End;

{ decode jusqu'a Limit octets (Limit < 0 : jusqu'au marqueur de fin) }
Procedure MtLzDecode(Limit : LongInt);
Var Done, PosState, PrevB, Off, Sym, MB, Bit, K, Len, Slot, NDir, Dist, LS : LongInt;
Begin
  Done := 0;
  While ((Limit < 0) Or (Done < Limit)) And (MtErr = 0) Do
  Begin
    PosState := MtLzTotal And ((LongInt(1) Shl MtLzPb) - 1);
    If MtRcBit(LzIsMatch + MtLzState * 16 + PosState) = 0 Then
    Begin
      PrevB := 0;
      If MtLzFull > 0 Then PrevB := MtLzGet(0);
      Off := LzLit + $300 * (((MtLzTotal And ((LongInt(1) Shl MtLzLp) - 1)) Shl MtLzLc) +
             (PrevB Shr (8 - MtLzLc)));
      Sym := 1;
      If MtLzState >= 7 Then
      Begin
        MB := MtLzGet(MtLzRep0);
        Repeat
          Bit := (MB Shr 7) And 1;
          MB := MB Shl 1;
          K := MtRcBit(Off + ((1 + Bit) Shl 8) + Sym);
          Sym := (Sym Shl 1) Or K;
        Until (K <> Bit) Or (Sym >= 256);
      End;
      While Sym < 256 Do Sym := (Sym Shl 1) Or MtRcBit(Off + Sym);
      MtLzPut(Sym And 255);
      Inc(Done);
      If MtLzState < 4 Then MtLzState := 0
      Else If MtLzState < 10 Then Dec(MtLzState, 3)
      Else Dec(MtLzState, 6);
      If MtInEnd Then MtErr := AE_FORMAT;
      Continue;
    End;
    If MtRcBit(LzIsRep + MtLzState) = 0 Then
    Begin
      MtLzRep3 := MtLzRep2; MtLzRep2 := MtLzRep1; MtLzRep1 := MtLzRep0;
      Len := MtLzLenDec(LzLenC, PosState);
      If MtLzState < 7 Then MtLzState := 7 Else MtLzState := 10;
      If Len < 4 Then LS := Len Else LS := 3;
      Slot := MtRcTree(LzPosSlot + LS * 64, 6);
      If Slot < 4 Then Dist := Slot
      Else
      Begin
        NDir := (Slot Shr 1) - 1;
        Dist := (2 Or (Slot And 1)) Shl NDir;
        If Slot < 14 Then Dist := Dist + MtRcRTree(LzSpecPos + Dist - Slot - 1, NDir)
        Else
        Begin
          Dist := Dist + (MtRcDirect(NDir - 4) Shl 4);
          Dist := Dist + MtRcRTree(LzAlign, 4);
        End;
      End;
      MtLzRep0 := Dist;
      If Dist = LongInt($FFFFFFFF) Then
      Begin
        If Limit >= 0 Then MtErr := AE_FORMAT;
        Exit;                         { marqueur de fin }
      End;
    End
    Else
    Begin
      If MtLzFull = 0 Then Begin MtErr := AE_FORMAT; Exit; End;
      If MtRcBit(LzIsRepG0 + MtLzState) = 0 Then
      Begin
        If MtRcBit(LzIsRep0Long + MtLzState * 16 + PosState) = 0 Then
        Begin
          If MtLzState < 7 Then MtLzState := 9 Else MtLzState := 11;
          MtLzPut(MtLzGet(MtLzRep0));
          Inc(Done);
          Continue;
        End;
      End
      Else
      Begin
        If MtRcBit(LzIsRepG1 + MtLzState) = 0 Then
        Begin
          Dist := MtLzRep1;
        End
        Else
        Begin
          If MtRcBit(LzIsRepG2 + MtLzState) = 0 Then Dist := MtLzRep2
          Else
          Begin
            Dist := MtLzRep3;
            MtLzRep3 := MtLzRep2;
          End;
          MtLzRep2 := MtLzRep1;
        End;
        MtLzRep1 := MtLzRep0;
        MtLzRep0 := Dist;
      End;
      Len := MtLzLenDec(LzRepLenC, PosState);
      If MtLzState < 7 Then MtLzState := 8 Else MtLzState := 11;
    End;
    Inc(Len, 2);
    If (MtLzRep0 < 0) Or (MtLzRep0 >= MtLzFull) Then Begin MtErr := AE_FORMAT; Exit; End;
    If (Limit >= 0) And (Done + Len > Limit) Then Begin MtErr := AE_FORMAT; Exit; End;
    For K := 1 To Len Do MtLzPut(MtLzGet(MtLzRep0));
    Inc(Done, Len);
    If MtInEnd Then MtErr := AE_FORMAT;
  End;
End;

{ flux LZMA2 (blocs) ; DictSize : taille du dictionnaire }
Procedure MtLzma2Dec(DictSize : LongInt);
Var Ctl, Un, Pk, Start, Props, Mode, K : LongInt; NeedProps : Boolean;
Begin
  If Not MtLzDictAlloc(DictSize) Then Begin MtErr := AE_MEM; Exit; End;
  NeedProps := True;
  While MtErr = 0 Do
  Begin
    Ctl := MtGetB;
    If Ctl < 0 Then Begin MtErr := AE_FORMAT; Exit; End;
    If Ctl = 0 Then Exit;
    If (Ctl = 1) Or (Ctl = 2) Then
    Begin
      Un := (MtGetB Shl 8) Or MtGetB;
      Inc(Un);
      If Ctl = 1 Then MtLzFull := 0;
      For K := 1 To Un Do
      Begin
        MtLzPut(MtGetB And 255);
        If MtInEnd Then Begin MtErr := AE_FORMAT; Exit; End;
      End;
      Continue;
    End;
    If Ctl < $80 Then Begin MtErr := AE_FORMAT; Exit; End;
    Un := ((Ctl And $1F) Shl 16) + (MtGetB Shl 8);
    Un := Un + MtGetB + 1;
    Pk := (MtGetB Shl 8);
    Pk := Pk + MtGetB + 1;
    Mode := (Ctl Shr 5) And 3;
    If Mode = 3 Then MtLzFull := 0;
    If Mode >= 2 Then
    Begin
      Props := MtGetB;
      If Not MtLzProps(Props) Then Begin MtErr := AE_FORMAT; Exit; End;
      If MtLzLc + MtLzLp > 4 Then Begin MtErr := AE_FORMAT; Exit; End;
      NeedProps := False;
    End;
    If NeedProps Then Begin MtErr := AE_FORMAT; Exit; End;
    If Mode >= 1 Then MtLzReset;
    Start := MtInTell;
    MtBOver := 0;
    MtRcInit;
    MtLzDecode(Un);
    If MtErr <> 0 Then Exit;
    If MtInTell <> Start + Pk Then Begin MtErr := AE_FORMAT; Exit; End;
  End;
End;

{ --- codeur LZMA2 --- }

Const
  LzChunk = 60000;               { octets bruts par bloc LZMA2 }
  LzHashSz = 65536;

Var
  MtEcLow, MtEcCarry, MtEcRange, MtEcCache, MtEcCSize : LongInt;
  MtEcBuf : PMtBytes;            { sortie du bloc en cours }
  MtEcLen : LongInt;
  MtLzW : PMtBytes;              { fenetre : octets absolus [MtLzWBase, MtLzWEnd) }
  MtLzWSize, MtLzWBase, MtLzWEnd : LongInt;
  MtLzHash : PMtLongs;
  MtLzPrev : PMtLongs;           { chaines : MtLzDictE entrees }
  MtLzDictE, MtLzChain : LongInt;

Procedure MtEcPut(B : LongInt);
Begin
  MtEcBuf^[MtEcLen] := B And 255;
  Inc(MtEcLen);
End;

Procedure MtEcShift;
Var T : LongInt;
Begin
  If MtULess(MtEcLow, LongInt($FF000000)) Or (MtEcCarry <> 0) Then
  Begin
    T := MtEcCache;
    Repeat
      MtEcPut(T + MtEcCarry);
      T := $FF;
      Dec(MtEcCSize);
    Until MtEcCSize = 0;
    MtEcCache := (MtEcLow Shr 24) And 255;
  End;
  Inc(MtEcCSize);
  MtEcLow := MtEcLow Shl 8;
  MtEcCarry := 0;
End;

Procedure MtEcInit;
Begin
  MtEcLow := 0; MtEcCarry := 0; MtEcRange := LongInt($FFFFFFFF);
  MtEcCache := 0; MtEcCSize := 1; MtEcLen := 0;
End;

Procedure MtEcFlush;
Var K : LongInt;
Begin
  For K := 1 To 5 Do MtEcShift;
End;

Procedure MtEcBit(I, Bit : LongInt);
Var Bound, P, NL : LongInt;
Begin
  P := MtLzP^[I];
  Bound := (MtEcRange Shr 11) * P;
  If Bit = 0 Then
  Begin
    MtEcRange := Bound;
    MtLzP^[I] := P + ((2048 - P) Shr 5);
  End
  Else
  Begin
    NL := MtEcLow + Bound;
    If MtULess(NL, MtEcLow) Then MtEcCarry := 1;
    MtEcLow := NL;
    MtEcRange := MtEcRange - Bound;
    MtLzP^[I] := P - (P Shr 5);
  End;
  While MtULess(MtEcRange, $01000000) Do
  Begin
    MtEcRange := MtEcRange Shl 8;
    MtEcShift;
  End;
End;

Procedure MtEcDirect(V, N : LongInt);
Var K, NL : LongInt;
Begin
  For K := N - 1 DownTo 0 Do
  Begin
    MtEcRange := MtEcRange Shr 1;
    If ((V Shr K) And 1) <> 0 Then
    Begin
      NL := MtEcLow + MtEcRange;
      If MtULess(NL, MtEcLow) Then MtEcCarry := 1;
      MtEcLow := NL;
    End;
    While MtULess(MtEcRange, $01000000) Do
    Begin
      MtEcRange := MtEcRange Shl 8;
      MtEcShift;
    End;
  End;
End;

Procedure MtEcTree(Base, Bits, Sym : LongInt);
Var M, K, B : LongInt;
Begin
  M := 1;
  For K := Bits - 1 DownTo 0 Do
  Begin
    B := (Sym Shr K) And 1;
    MtEcBit(Base + M, B);
    M := (M Shl 1) Or B;
  End;
End;

Procedure MtEcRTree(Base, Bits, Sym : LongInt);
Var M, K, B : LongInt;
Begin
  M := 1;
  For K := 0 To Bits - 1 Do
  Begin
    B := (Sym Shr K) And 1;
    MtEcBit(Base + M, B);
    M := (M Shl 1) Or B;
  End;
End;

Procedure MtEcLenC(Base, Len, PosState : LongInt);
Begin
  Len := Len - 2;
  If Len < 8 Then
  Begin
    MtEcBit(Base, 0);
    MtEcTree(Base + 2 + PosState * 8, 3, Len);
  End
  Else If Len < 16 Then
  Begin
    MtEcBit(Base, 1); MtEcBit(Base + 1, 0);
    MtEcTree(Base + 130 + PosState * 8, 3, Len - 8);
  End
  Else
  Begin
    MtEcBit(Base, 1); MtEcBit(Base + 1, 1);
    MtEcTree(Base + 258, 8, Len - 16);
  End;
End;

Function MtLzB(P : LongInt) : LongInt;    { octet a la position absolue P }
Begin
  MtLzB := MtLzW^[P - MtLzWBase];
End;

Function MtLzH(P : LongInt) : LongInt;
Begin
  MtLzH := ((MtLzB(P) * 251 + MtLzB(P + 1) * 31 + MtLzB(P + 2)) * 7) And (LzHashSz - 1);
End;

Procedure MtLzInsert(P : LongInt);
Var H : LongInt;
Begin
  If P + 3 > MtLzWEnd Then Exit;
  H := MtLzH(P);
  MtLzPrev^[P And (MtLzDictE - 1)] := MtLzHash^[H];
  MtLzHash^[H] := P;
End;

{ plus longue correspondance a la position P (au plus MaxL) }
Procedure MtLzFind(P, MaxL : LongInt; Var BestL, BestD : LongInt);
Var Cand, Chain, L, D, Lim : LongInt;
Begin
  BestL := 0; BestD := 0;
  If MaxL < 3 Then Exit;
  Cand := MtLzHash^[MtLzH(P)];
  Chain := MtLzChain;
  Lim := P - MtLzDictE + 16;
  If Lim < MtLzWBase Then Lim := MtLzWBase;
  While (Cand >= Lim) And (Cand < P) And (Chain > 0) Do
  Begin
    If (MtLzB(Cand + BestL) = MtLzB(P + BestL)) Or (BestL = 0) Then
    Begin
      L := 0;
      While (L < MaxL) And (MtLzB(Cand + L) = MtLzB(P + L)) Do Inc(L);
      If L > BestL Then
      Begin
        D := P - Cand - 1;
        If (L > 3) Or (D < 32768) Then
        Begin
          BestL := L; BestD := D;
          If L >= MaxL Then Break;
        End;
      End;
    End;
    Cand := MtLzPrev^[Cand And (MtLzDictE - 1)];
    Dec(Chain);
  End;
End;

Function MtLzRepLen(P, Dist, MaxL : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := 0;
  If P - Dist - 1 >= MtLzWBase Then
    While (L < MaxL) And (MtLzB(P - Dist - 1 + L) = MtLzB(P + L)) Do Inc(L);
  MtLzRepLen := L;
End;

Function MtLzSlot(Dist : LongInt) : LongInt;
Var K : LongInt;
Begin
  If Dist < 4 Then Begin MtLzSlot := Dist; Exit; End;
  K := 31;
  While ((Dist Shr K) And 1) = 0 Do Dec(K);
  MtLzSlot := (K * 2) + ((Dist Shr (K - 1)) And 1);
End;

Procedure MtLzEncLit(P : LongInt);
Var PosState, PrevB, Off, Sym, MB, K, Bit, Dst, MBit : LongInt; Matched : Boolean;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 0);
  PrevB := 0;
  If P > 0 Then PrevB := MtLzB(P - 1);
  Off := LzLit + $300 * (((P And ((LongInt(1) Shl MtLzLp) - 1)) Shl MtLzLc) + (PrevB Shr (8 - MtLzLc)));
  Sym := MtLzB(P);
  Dst := 1;
  Matched := MtLzState >= 7;
  If Matched Then MB := MtLzB(P - MtLzRep0 - 1) Else MB := 0;
  For K := 7 DownTo 0 Do
  Begin
    Bit := (Sym Shr K) And 1;
    If Matched Then
    Begin
      MBit := (MB Shr K) And 1;
      MtEcBit(Off + ((1 + MBit) Shl 8) + Dst, Bit);
      If MBit <> Bit Then Matched := False;
    End
    Else MtEcBit(Off + Dst, Bit);
    Dst := (Dst Shl 1) Or Bit;
  End;
  If MtLzState < 4 Then MtLzState := 0
  Else If MtLzState < 10 Then Dec(MtLzState, 3)
  Else Dec(MtLzState, 6);
End;

Procedure MtLzEncMatch(P, Len, Dist : LongInt);
Var PosState, LS, Sl, NDir, Base : LongInt;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 1);
  MtEcBit(LzIsRep + MtLzState, 0);
  MtEcLenC(LzLenC, Len, PosState);
  If Len - 2 < 4 Then LS := Len - 2 Else LS := 3;
  Sl := MtLzSlot(Dist);
  MtEcTree(LzPosSlot + LS * 64, 6, Sl);
  If Sl >= 4 Then
  Begin
    NDir := (Sl Shr 1) - 1;
    Base := (2 Or (Sl And 1)) Shl NDir;
    If Sl < 14 Then MtEcRTree(LzSpecPos + Base - Sl - 1, NDir, Dist - Base)
    Else
    Begin
      MtEcDirect((Dist - Base) Shr 4, NDir - 4);
      MtEcRTree(LzAlign, 4, (Dist - Base) And 15);
    End;
  End;
  MtLzRep3 := MtLzRep2; MtLzRep2 := MtLzRep1; MtLzRep1 := MtLzRep0; MtLzRep0 := Dist;
  If MtLzState < 7 Then MtLzState := 7 Else MtLzState := 10;
End;

{ Idx : 0 a 3 (rep0..rep3) ; Len = 1 : rep courte }
Procedure MtLzEncRep(P, Idx, Len : LongInt);
Var PosState, D : LongInt;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 1);
  MtEcBit(LzIsRep + MtLzState, 1);
  If Idx = 0 Then
  Begin
    MtEcBit(LzIsRepG0 + MtLzState, 0);
    If Len = 1 Then
    Begin
      MtEcBit(LzIsRep0Long + MtLzState * 16 + PosState, 0);
      If MtLzState < 7 Then MtLzState := 9 Else MtLzState := 11;
      Exit;
    End;
    MtEcBit(LzIsRep0Long + MtLzState * 16 + PosState, 1);
  End
  Else
  Begin
    MtEcBit(LzIsRepG0 + MtLzState, 1);
    If Idx = 1 Then
    Begin
      MtEcBit(LzIsRepG1 + MtLzState, 0);
      D := MtLzRep1;
    End
    Else
    Begin
      MtEcBit(LzIsRepG1 + MtLzState, 1);
      If Idx = 2 Then
      Begin
        MtEcBit(LzIsRepG2 + MtLzState, 0);
        D := MtLzRep2;
      End
      Else
      Begin
        MtEcBit(LzIsRepG2 + MtLzState, 1);
        D := MtLzRep3;
        MtLzRep3 := MtLzRep2;
      End;
      MtLzRep2 := MtLzRep1;
    End;
    MtLzRep1 := MtLzRep0;
    MtLzRep0 := D;
  End;
  MtEcLenC(LzRepLenC, Len, PosState);
  If MtLzState < 7 Then MtLzState := 8 Else MtLzState := 11;
End;

{ code les octets [P0, P1) : un bloc LZMA2 }
Procedure MtLzEncRange(P0, P1 : LongInt; Lazy : Boolean);
Var Pp, Mx, Bl2, Bd2, Nl2, Nd2, Rl2, Ri2, Kk, L2, U : LongInt;
    RepD : Array[0..3] Of LongInt;
Begin
  Pp := P0;
  While (Pp < P1) And (MtErr = 0) Do
  Begin
    Mx := P1 - Pp;
    If Mx > 273 Then Mx := 273;
    MtLzFind(Pp, Mx, Bl2, Bd2);
    RepD[0] := MtLzRep0; RepD[1] := MtLzRep1; RepD[2] := MtLzRep2; RepD[3] := MtLzRep3;
    Rl2 := 0; Ri2 := 0;
    If Pp > 0 Then
      For Kk := 0 To 3 Do
      Begin
        L2 := MtLzRepLen(Pp, RepD[Kk], Mx);
        If L2 > Rl2 Then Begin Rl2 := L2; Ri2 := Kk; End;
      End;
    U := 1;
    If (Rl2 >= 2) And ((Rl2 + 1 >= Bl2) Or ((Rl2 + 2 >= Bl2) And (Bd2 >= 512))) Then
    Begin
      MtLzEncRep(Pp, Ri2, Rl2);
      U := Rl2;
    End
    Else If Bl2 >= 3 Then
    Begin
      If Lazy And (Bl2 < Mx) And (Pp + 1 < P1) Then
      Begin
        MtLzInsert(Pp);
        Nl2 := P1 - Pp - 1; If Nl2 > 273 Then Nl2 := 273;
        MtLzFind(Pp + 1, Nl2, Nl2, Nd2);
        If (Nl2 > Bl2 + 1) Or ((Nl2 > Bl2) And (Nd2 Shr 7 < Bd2)) Then
        Begin
          { mieux vaut un litteral maintenant }
          If MtLzRepLen(Pp, MtLzRep0, 1) = 1 Then MtLzEncRep(Pp, 0, 1)
          Else MtLzEncLit(Pp);
          Inc(Pp);
          Continue;
        End;
        MtLzEncMatch(Pp, Bl2, Bd2);
        For Kk := 1 To Bl2 - 1 Do MtLzInsert(Pp + Kk);
        Inc(Pp, Bl2);
        Continue;
      End;
      MtLzEncMatch(Pp, Bl2, Bd2);
      U := Bl2;
    End
    Else If (Pp > MtLzRep0) And (MtLzRepLen(Pp, MtLzRep0, 1) = 1) Then
    Begin
      MtLzEncRep(Pp, 0, 1);
    End
    Else MtLzEncLit(Pp);
    For Kk := 0 To U - 1 Do MtLzInsert(Pp + Kk);
    Inc(Pp, U);
  End;
End;

{ compresse la source en flux LZMA2 (sans conteneur) ; rend le nombre
  d'octets bruts. DictLog : 18 a 22, Chain : profondeur de recherche }
Function MtLzma2Enc(DictLog, Chain : LongInt; Lazy : Boolean) : LongInt;
Var N, Got, P0, Ctl, Total, K, Keep : LongInt; First, NeedReset : Boolean;
Begin
  MtLzma2Enc := 0;
  MtLzDictE := LongInt(1) Shl DictLog;
  MtLzChain := Chain;
  MtLzWSize := MtLzDictE + 2 * LzChunk + 4096;
  GetMem(MtLzW, MtLzWSize); GetMem(MtLzHash, LzHashSz * 4);
  GetMem(MtLzPrev, MtLzDictE * 4); GetMem(MtEcBuf, 2 * LzChunk + 8192);
  If (MtLzW = Nil) Or (MtLzHash = Nil) Or (MtLzPrev = Nil) Or (MtEcBuf = Nil) Then MtErr := AE_MEM;
  If MtErr = 0 Then
  Begin
    For K := 0 To LzHashSz - 1 Do MtLzHash^[K] := -1;
    MtLzLc := 3; MtLzLp := 0; MtLzPb := 2;
    If Not MtLzProps(3 + 2 * 45) Then MtErr := AE_MEM;
  End;
  If MtErr = 0 Then MtLzReset;
  MtLzWBase := 0; MtLzWEnd := 0; Total := 0;
  First := True; NeedReset := False;
  While MtErr = 0 Do
  Begin
    { faire de la place : garder le dictionnaire }
    If MtLzWEnd - MtLzWBase + LzChunk > MtLzWSize Then
    Begin
      Keep := MtLzDictE;
      K := MtLzWEnd - Keep;            { nouvelle base }
      Move(MtLzW^[K - MtLzWBase], MtLzW^[0], Keep);
      MtLzWBase := K;
    End;
    Got := MtSrcRead(PMtBytes(@MtLzW^[MtLzWEnd - MtLzWBase]), LzChunk);
    If Got <= 0 Then Break;
    P0 := MtLzWEnd;
    Inc(MtLzWEnd, Got);
    Inc(Total, Got);
    If NeedReset Then MtLzReset;
    MtEcInit;
    MtLzEncRange(P0, P0 + Got, Lazy);
    MtEcFlush;
    If MtErr <> 0 Then Break;
    If MtEcLen >= Got Then
    Begin
      { incompressible : bloc non compresse }
      If First Then Ctl := 1 Else Ctl := 2;
      MtAwB(Ctl);
      MtAwB(((Got - 1) Shr 8) And 255); MtAwB((Got - 1) And 255);
      MtAwBlk(PMtBytes(@MtLzW^[P0 - MtLzWBase]), Got);
      NeedReset := True;
      First := False;
      { l'etat du decodeur reste celui d'avant ce bloc : on repart a zero }
      Continue;
    End;
    If First Then Ctl := $E0 Else If NeedReset Then Ctl := $C0 Else Ctl := $80;
    MtAwB(Ctl Or (((Got - 1) Shr 16) And $1F));
    MtAwB(((Got - 1) Shr 8) And 255); MtAwB((Got - 1) And 255);
    MtAwB(((MtEcLen - 1) Shr 8) And 255); MtAwB((MtEcLen - 1) And 255);
    If Ctl >= $C0 Then MtAwB((MtLzPb * 5 + MtLzLp) * 9 + MtLzLc);
    MtAwBlk(MtEcBuf, MtEcLen);
    First := False; NeedReset := False;
  End;
  MtAwB(0);
  If MtLzW <> Nil Then FreeMem(MtLzW, MtLzWSize);
  If MtLzHash <> Nil Then FreeMem(MtLzHash, LzHashSz * 4);
  If MtLzPrev <> Nil Then FreeMem(MtLzPrev, MtLzDictE * 4);
  If MtEcBuf <> Nil Then FreeMem(MtEcBuf, 2 * LzChunk + 8192);
  MtLzW := Nil; MtLzHash := Nil; MtLzPrev := Nil; MtEcBuf := Nil;
  MtLzma2Enc := Total;
End;

{ ---------------------------------------------------------------------
  Famille LZW et ARC
  - RLE90 (ARC : octet $90 = repetition) dans les deux sens ;
  - LZW de compress (.Z), d'ARC 8 (crunch, 12 bits) et d'ARC 9 (squash,
    13 bits), avec la particularite des groupes de N octets de compress ;
  - ancien "crunch" d'ARC 5 a 7 (12 bits fixes, table hachee) ;
  - "squeeze" d'ARC 4 (Huffman statique) ;
  - LZW de ZOO (methode 1, 9 a 13 bits, codes 256 = remise a zero,
    257 = fin).
  Ecrit d'apres les descriptions publiques des formats.
  --------------------------------------------------------------------- }

Var
  MtRleOn : Boolean;       { la sortie passe par le decodeur RLE90 }
  MtRleSt, MtRleLast : LongInt;
  MtEmitMax : LongInt;     { taille d'origine a ne pas depasser (-1 : libre) }
  { codeur RLE90 : file d'attente de sortie }
  MtRqBuf : Array[0..7] Of Byte;
  MtRqN, MtRqP, MtRqPend : LongInt;
  MtRqEof : Boolean;
  { les codeurs LZW lisent par MtPull : RLE90 ou source directe }
  MtPullRle : Boolean;
  MtPullN : LongInt;       { octets fournis au codeur }

Procedure MtRleReset;
Begin
  MtRleSt := 0; MtRleLast := 0; MtEmitMax := -1;
End;

{ octet decompresse : passe par le decodeur RLE90 si besoin }
Procedure MtEmit(B : LongInt);
Var K : LongInt;
Begin
  If Not MtRleOn Then
  Begin
    MtPutB(B);
    Exit;
  End;
  If MtRleSt = 0 Then
  Begin
    If B = $90 Then MtRleSt := 1
    Else
    Begin
      MtPutB(B); MtRleLast := B;
    End;
  End
  Else
  Begin
    If B = 0 Then MtPutB($90)
    Else
      For K := 2 To B Do
        If (MtEmitMax < 0) Or (MtOutN < MtEmitMax) Then MtPutB(MtRleLast);
    MtRleSt := 0;
  End;
End;

{ RLE90 en lecture : copie decodee de l'entree (ARC methode 3) }
Procedure MtUnRle(Limit : LongInt);
Var C : LongInt;
Begin
  MtRleOn := True; MtRleReset;
  While (MtErr = 0) Do
  Begin
    C := MtGetB;
    If C < 0 Then Break;
    MtEmit(C);
  End;
End;

{ codeur RLE90 : fournit l'octet suivant (-1 a la fin) }
Procedure MtRqStart;
Begin
  MtRqN := 0; MtRqP := 0; MtRqEof := False;
  MtRqPend := MtSrcGetB;
End;

Function MtRleGet : LongInt;
Var B, N : LongInt;
Begin
  If MtRqP >= MtRqN Then
  Begin
    MtRqN := 0; MtRqP := 0;
    B := MtRqPend;
    If B < 0 Then Begin MtRleGet := -1; Exit; End;
    N := 1;
    MtRqPend := MtSrcGetB;
    If B = $90 Then
    Begin
      MtRqBuf[0] := $90; MtRqBuf[1] := 0; MtRqN := 2;
    End
    Else
    Begin
      While (MtRqPend = B) And (N < 255) Do
      Begin
        Inc(N);
        MtRqPend := MtSrcGetB;
      End;
      MtRqBuf[0] := B;
      If N >= 3 Then
      Begin
        MtRqBuf[1] := $90; MtRqBuf[2] := N; MtRqN := 3;
      End
      Else If N = 2 Then
      Begin
        MtRqBuf[1] := B; MtRqN := 2;
      End
      Else MtRqN := 1;
    End;
  End;
  MtRleGet := MtRqBuf[MtRqP];
  Inc(MtRqP);
End;

Function MtPull : LongInt;
Var B : LongInt;
Begin
  If MtPullRle Then B := MtRleGet Else B := MtSrcGetB;
  If B >= 0 Then Inc(MtPullN);
  MtPull := B;
End;

{ ---------------------------------------------------------------------
  LZW de compress
  --------------------------------------------------------------------- }

Const
  MtLzHSize = 69001;

Var
  LwPrefix : PMtWords;
  LwSuffix, LwStack : PMtBytes;
  LwHTab : PMtLongs;
  LwCTab : PMtWords;
  LwNBits, LwMaxCode, LwMaxMax, LwNext, LwUsed, LwEp, LwAvail : LongInt;
  LwClear : Boolean;

Function LwAlloc(Enc : Boolean) : Boolean;
Begin
  If Enc Then
  Begin
    GetMem(LwHTab, MtLzHSize * 4);
    GetMem(LwCTab, MtLzHSize * 2);
    LwAlloc := (LwHTab <> Nil) And (LwCTab <> Nil);
  End
  Else
  Begin
    GetMem(LwPrefix, 65536 * 2);
    GetMem(LwSuffix, 65536);
    GetMem(LwStack, 65536);
    LwAlloc := (LwPrefix <> Nil) And (LwSuffix <> Nil) And (LwStack <> Nil);
  End;
End;

Procedure LwRelease;
Begin
  If LwHTab <> Nil Then FreeMem(LwHTab, MtLzHSize * 4);
  If LwCTab <> Nil Then FreeMem(LwCTab, MtLzHSize * 2);
  If LwPrefix <> Nil Then FreeMem(LwPrefix, 65536 * 2);
  If LwSuffix <> Nil Then FreeMem(LwSuffix, 65536);
  If LwStack <> Nil Then FreeMem(LwStack, 65536);
  LwHTab := Nil; LwCTab := Nil; LwPrefix := Nil; LwSuffix := Nil; LwStack := Nil;
End;

Procedure LwSkip(N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := N;
    If K > 16 Then K := 16;
    MtLBits(K);
    Inc(LwUsed, K);
    Dec(N, K);
  End;
End;

Function LwGetCode(MaxBits : LongInt) : LongInt;
Var R : LongInt;
Begin
  If LwClear Or (LwNext > LwMaxCode) Then
  Begin
    R := (LwUsed - LwEp) Mod (LwNBits * 8);
    If R <> 0 Then LwSkip(LwNBits * 8 - R);
    LwEp := LwUsed;
    If LwNext > LwMaxCode Then
    Begin
      Inc(LwNBits);
      If LwNBits = MaxBits Then LwMaxCode := LwMaxMax
      Else LwMaxCode := (LongInt(1) Shl LwNBits) - 1;
    End;
    If LwClear Then
    Begin
      LwNBits := 9; LwMaxCode := 511; LwClear := False;
    End;
  End;
  If LwAvail - LwUsed < LwNBits Then
  Begin
    LwGetCode := -1;
    Exit;
  End;
  Inc(LwUsed, LwNBits);
  LwGetCode := MtLBits(LwNBits);
End;

{ decode CompLen octets de LZW (compress) ; MaxBits de 9 a 16 }
Procedure MtLzwDecode(MaxBits, CompLen : LongInt; BlockMode : Boolean);
Var Code, OldCode, InCode, FinChar, Sp : LongInt;
Begin
  If (MaxBits < 9) Or (MaxBits > 16) Then Begin MtErr := AE_METHOD; Exit; End;
  If Not LwAlloc(False) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  LwNBits := 9; LwMaxCode := 511; LwMaxMax := LongInt(1) Shl MaxBits;
  If BlockMode Then LwNext := 257 Else LwNext := 256;
  LwClear := False; LwUsed := 0; LwEp := 0;
  If CompLen > $0FFFFFFF Then CompLen := $0FFFFFFF;
  LwAvail := CompLen * 8;
  For Code := 0 To 255 Do
  Begin
    LwPrefix^[Code] := 0; LwSuffix^[Code] := Code;
  End;
  OldCode := LwGetCode(MaxBits);
  FinChar := OldCode;
  If OldCode >= 0 Then
  Begin
    If OldCode > 255 Then MtErr := AE_FORMAT Else MtEmit(OldCode);
    While MtErr = 0 Do
    Begin
      Code := LwGetCode(MaxBits);
      If Code < 0 Then Break;
      If (Code = 256) And BlockMode Then
      Begin
        LwClear := True;
        LwNext := 256;
        Code := LwGetCode(MaxBits);
        If Code < 0 Then Break;
      End;
      InCode := Code;
      Sp := 0;
      If Code >= LwNext Then
      Begin
        If Code > LwNext Then Begin MtErr := AE_FORMAT; Break; End;
        LwStack^[Sp] := FinChar; Inc(Sp);
        Code := OldCode;
      End;
      While (Code >= 256) And (Sp < 65535) Do
      Begin
        LwStack^[Sp] := LwSuffix^[Code]; Inc(Sp);
        Code := LwPrefix^[Code];
      End;
      FinChar := LwSuffix^[Code];
      LwStack^[Sp] := FinChar; Inc(Sp);
      While Sp > 0 Do
      Begin
        Dec(Sp);
        MtEmit(LwStack^[Sp]);
      End;
      If LwNext < LwMaxMax Then
      Begin
        LwPrefix^[LwNext] := OldCode;
        LwSuffix^[LwNext] := FinChar;
        Inc(LwNext);
      End;
      OldCode := InCode;
    End;
  End;
  LwRelease;
End;

{ --- codeur LZW de compress --- }

Var
  LeEp, LeBitsOut : LongInt;

Procedure LeOutput(Code, MaxBits : LongInt);
Var R : LongInt;
Begin
  MtLPut(Code, LwNBits);
  Inc(LeEp, LwNBits); Inc(LeBitsOut, LwNBits);
  If (LwNext > LwMaxCode) Or LwClear Then
  Begin
    R := LeEp Mod (LwNBits * 8);
    If R <> 0 Then
    Begin
      R := LwNBits * 8 - R;
      Inc(LeBitsOut, R);
      While R > 0 Do
      Begin
        If R >= 16 Then Begin MtLPut(0, 16); Dec(R, 16); End
        Else Begin MtLPut(0, R); R := 0; End;
      End;
    End;
    LeEp := 0;
    If LwClear Then
    Begin
      LwNBits := 9; LwMaxCode := 511; LwClear := False;
    End
    Else
    Begin
      Inc(LwNBits);
      If LwNBits = MaxBits Then LwMaxCode := LwMaxMax
      Else LwMaxCode := (LongInt(1) Shl LwNBits) - 1;
    End;
  End;
End;

{ compresse les octets de MtPull ; ecrit par MtLPut (l'appelant ecrit
  l'en-tete et appelle MtLFlush) }
Procedure MtLzwEncode(MaxBits : LongInt);
Var Ent, C, FCode, I, Disp, InCount, Checkpoint, Ratio, Rat, BytesOut : LongInt;
    Found : Boolean;
Begin
  If Not LwAlloc(True) Then Begin LwRelease; MtErr := AE_MEM; Exit; End;
  For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
  LwNBits := 9; LwMaxCode := 511; LwMaxMax := LongInt(1) Shl MaxBits;
  LwNext := 257; LwClear := False; LeEp := 0; LeBitsOut := 24;
  Ratio := 0; Checkpoint := 10000;
  Ent := MtPull;
  If Ent >= 0 Then
  Begin
    InCount := 1;
    While MtErr = 0 Do
    Begin
      C := MtPull;
      If C < 0 Then Break;
      Inc(InCount);
      FCode := (C Shl MaxBits) + Ent;
      I := (C Shl 8) Xor Ent;
      Found := False;
      If LwHTab^[I] = FCode Then Found := True
      Else If LwHTab^[I] >= 0 Then
      Begin
        If I = 0 Then Disp := 1 Else Disp := MtLzHSize - I;
        Repeat
          Dec(I, Disp);
          If I < 0 Then Inc(I, MtLzHSize);
          If LwHTab^[I] = FCode Then Found := True;
        Until Found Or (LwHTab^[I] < 0);
      End;
      If Found Then
      Begin
        Ent := LwCTab^[I];
        Continue;
      End;
      LeOutput(Ent, MaxBits);
      Ent := C;
      If LwNext < LwMaxMax Then
      Begin
        LwCTab^[I] := LwNext;
        Inc(LwNext);
        LwHTab^[I] := FCode;
      End
      Else If InCount >= Checkpoint Then
      Begin
        Checkpoint := InCount + 10000;
        BytesOut := LeBitsOut Shr 3;
        If BytesOut < 1 Then BytesOut := 1;
        If InCount > $007FFFFF Then
        Begin
          Rat := BytesOut Shr 8;
          If Rat = 0 Then Rat := $7FFFFFFF Else Rat := InCount Div Rat;
        End
        Else Rat := (InCount Shl 8) Div BytesOut;
        If Rat > Ratio Then Ratio := Rat
        Else
        Begin
          Ratio := 0;
          For I := 0 To MtLzHSize - 1 Do LwHTab^[I] := -1;
          LwNext := 257;
          LwClear := True;
          LeOutput(256, MaxBits);
        End;
      End;
    End;
    LeOutput(Ent, MaxBits);
  End;
  LwRelease;
End;

Var
  MtHdr : Array[0..1023] Of Byte;   { en-tete en preparation }

Procedure MtInGoto(Pos : LongInt);
Var B : LongInt;
Begin
  B := MtInFPos - MtInLen;
  If (MtInH = MtArcH) And (MtInLeft = MtNoLimit) And Not MtInCrypt And (Pos >= B) And (Pos <= MtInFPos) Then
  Begin
    MtInPos := Pos - B;
    MtInEnd := False;
    MtBB := 0; MtBC := 0; MtBOver := 0;
  End
  Else MtInStart(MtArcH, Pos, -1);
End;

{ realigne le lecteur sur l'octet qui suit les bits deja consommes }
Procedure MtInSync;
Var P, L : LongInt;
Begin
  P := MtInTell - (MtBC Shr 3);
  If MtInLeft = MtNoLimit Then L := -1 Else L := MtInLeft + (MtInLen - MtInPos) + (MtBC Shr 3);
  MtInStart(MtInH, P, L);
End;

Function MtGetStr(N : LongInt) : String;    { N octets ; s'arrete au 0 }
Var S : String; K, C : LongInt; Z : Boolean;
Begin
  S := ''; Z := False;
  For K := 1 To N Do
  Begin
    C := MtGetB;
    If C <= 0 Then Z := True;
    If Not Z And (Length(S) < 255) Then S := S + Chr(C);
  End;
  MtGetStr := S;
End;

Function MtGetZStr : String;                 { chaine terminee par 0 }
Var S : String; C : LongInt;
Begin
  S := '';
  Repeat
    C := MtGetB;
    If C > 0 Then If Length(S) < 255 Then S := S + Chr(C);
  Until C <= 0;
  MtGetZStr := S;
End;

Procedure MtSkip(N : LongInt);
Begin
  While (N > 0) And Not MtInEnd Do
  Begin
    MtGetB;
    Dec(N);
  End;
End;
{ ---------------------------------------------------------------------
  Decompression d'une entree
  --------------------------------------------------------------------- }

{ recopie N octets de l'entree vers la sortie }
Procedure MtCopyOut(N : LongInt);
Var K : LongInt;
Begin
  While (N > 0) And (MtErr = 0) Do
  Begin
    If MtInPos >= MtInLen Then
      If Not MtInFill Then
      Begin
        MtErr := AE_FORMAT;
        Exit;
      End;
    K := MtInLen - MtInPos;
    If K > N Then K := N;
    MtPutBlk(PMtBytes(@MtInBuf^[MtInPos]), K);
    Inc(MtInPos, K);
    Dec(N, K);
  End;
End;

{ GZIP : tous les membres, CRC-32 et taille verifies pour chacun }
Procedure MtGunzip;
Var Fl, N0, Crc, ISz, B : LongInt; First : Boolean;
Begin
  MtInStart(MtArcH, 0, -1);
  First := True;
  While MtErr = 0 Do
  Begin
    B := MtGetB;
    If B < 0 Then Break;
    If (B <> $1F) Or (MtGetB <> $8B) Then
    Begin
      If First Then MtErr := AE_FORMAT;
      Break;
    End;
    If MtGetB <> 8 Then Begin MtErr := AE_METHOD; Break; End;
    Fl := MtGetB;
    MtSkip(6);
    If (Fl And 4) <> 0 Then MtSkip(MtGet16);
    If (Fl And 8) <> 0 Then MtGetZStr;
    If (Fl And 16) <> 0 Then MtGetZStr;
    If (Fl And 2) <> 0 Then MtGet16;
    MtOutFlush;
    MtOutResetCrc;
    N0 := MtOutN;
    MtBB := 0; MtBC := 0; MtBOver := 0;
    MtInflate(False, -1);
    If MtErr <> 0 Then Break;
    MtInSync;
    Crc := MtGet32; ISz := MtGet32;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If MtOutCrcVal <> Crc Then Begin MtErr := AE_CRC; Break; End;
    If (MtOutN - N0) <> ISz Then Begin MtErr := AE_CRC; Break; End;
    First := False;
  End;
End;

Function MtXzDict(B : LongInt) : LongInt;
Begin
  If B >= 40 Then MtXzDict := $4000000
  Else MtXzDict := (2 Or (B And 1)) Shl (B Div 2 + 11);
End;

{ XZ : blocs LZMA2, controle CRC-32 ou CRC-64 de chaque bloc }
Procedure MtUnXz;
Var K, Chk, CKind, CSz, B, HSize, Fl, P, NF, Id, PSz, Dict, DStart, V, W, USz : LongInt;

  Function HVli : LongInt;
  Var R, Sh, C : LongInt;
  Begin
    R := 0; Sh := 0;
    Repeat
      C := MtHdr[P]; Inc(P);
      If Sh < 28 Then R := R Or ((C And $7F) Shl Sh)
      Else If Sh = 28 Then R := R Or ((C And 7) Shl 28);
      Inc(Sh, 7);
    Until (C < $80) Or (P >= HSize);
    HVli := R;
  End;

Begin
  MtInStart(MtArcH, 0, -1);
  If (MtGetB <> $FD) Or (MtGetStr(5) <> '7zXZ') Then Begin MtErr := AE_FORMAT; Exit; End;
  MtGetB;
  Chk := MtGetB And 15;
  MtGet32;
  CKind := 0;
  If Chk = 1 Then CKind := 1 Else If Chk = 4 Then CKind := 3;
  If Chk = 0 Then CSz := 0 Else CSz := 4 Shl ((Chk - 1) Div 3);
  MtOutStart(MtOutH, CKind);
  While MtErr = 0 Do
  Begin
    B := MtGetB;
    If B = 0 Then Break;
    If B < 0 Then Begin MtErr := AE_FORMAT; Break; End;
    HSize := (B + 1) * 4 - 1;
    If MtInRead(@MtHdr, HSize) <> HSize Then Begin MtErr := AE_FORMAT; Break; End;
    Fl := MtHdr[0];
    P := 1;
    USz := -1;
    If (Fl And $40) <> 0 Then HVli;
    If (Fl And $80) <> 0 Then USz := HVli;
    NF := (Fl And 3) + 1;
    Id := HVli; PSz := HVli;
    If (NF <> 1) Or (Id <> $21) Or (PSz <> 1) Then Begin MtErr := AE_METHOD; Break; End;
    Dict := MtXzDict(MtHdr[P]);
    { un dictionnaire plus grand que les donnees est inutile (xz -9 : 64 Mo) }
    If (USz > 0) And (Dict > USz) Then Dict := USz;
    MtOutFlush;
    MtOutResetCrc;
    DStart := MtInTell;
    MtLzma2Dec(Dict);
    If MtErr <> 0 Then Break;
    K := (MtInTell - DStart) And 3;
    If K <> 0 Then MtSkip(4 - K);
    V := MtOutCrcVal;
    W := MtOutCHi Xor LongInt($FFFFFFFF);
    If CKind = 1 Then
    Begin
      If MtGet32 <> V Then MtErr := AE_CRC;
    End
    Else If CKind = 3 Then
    Begin
      If MtGet32 <> V Then MtErr := AE_CRC;
      If MtGet32 <> W Then MtErr := AE_CRC;
    End
    Else MtSkip(CSz);
  End;
  MtLzFreeAll;
End;

{ LZMA (ZIP methode 14 et .lzma) : proprietes deja lues }
Procedure MtUnLzma(Props, Dict, Size : LongInt);
Begin
  If Not MtLzProps(Props) Then Begin MtErr := AE_FORMAT; Exit; End;
  If (Size > 0) And (Dict > Size) Then Dict := Size;
  If Dict > $4000000 Then Dict := $4000000;
  If Not MtLzDictAlloc(Dict) Then Begin MtErr := AE_MEM; MtLzFreeAll; Exit; End;
  MtLzReset;
  MtRcInit;
  MtLzDecode(Size);
  MtLzFreeAll;
End;


{ =====================================================================
  ===== TAR : DEBUT =====
  Tout ce qui suit est propre a TAR : listes, messages, systeme,
  options, lecture et ecriture des en-tetes, operations.
  ===================================================================== }

{$IFDEF OS2PC}
Function DosQueryHType(H, PType, PAttr : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Const
  TarVer = '1.35';
  {$IFDEF OS2PC}
  EOL = #13#10;
  {$ELSE}
  EOL = #10;
  {$ENDIF}
  { types de compression }
  CZ_NONE = 0; CZ_GZIP = 1; CZ_BZIP2 = 2; CZ_XZ = 3; CZ_COMPRESS = 4;
  CZ_LZMA = 5; CZ_LZIP = 6; CZ_LZOP = 7; CZ_ZSTD = 8; CZ_PROG = 9;
  { formats d'archive }
  FM_DEFAULT = 0; FM_V7 = 1; FM_OLDGNU = 2; FM_GNU = 3; FM_USTAR = 4; FM_PAX = 5;

Type
  PStr = ^String;
  TPtrArr = Array[0..$FFFFFF] Of Pointer;
  PPtrArr = ^TPtrArr;
  TSList = Record
    N, Cap : LongInt;
    P : PPtrArr;
    V : PMtLongs;            { une valeur par chaine (compteurs...) }
  End;
  TBlk = Array[0..511] Of Byte;
  PBlk = ^TBlk;

Var
  ExitStat : LongInt;
  TmpList : TSList;          { fichiers temporaires (supprimes a la fin) }
  LstH : LongInt;            { flux de la liste (1, 2 ou --index-file) }
  LstBuf : Array[0..4095] Of Byte;
  LstN : LongInt;
  LstTty : Boolean;
  TmpSeq : LongInt;

{ --------------------------------------------------------------------
  Listes de chaines (memoire allouee a la demande)
  -------------------------------------------------------------------- }

Procedure SLInit(Var L : TSList);
Begin
  L.N := 0; L.Cap := 0; L.P := Nil; L.V := Nil;
End;

Procedure SLAdd(Var L : TSList; Const S : String);
Var NP : PPtrArr; NV : PMtLongs; NC, K : LongInt; Q : PStr;
Begin
  If L.N >= L.Cap Then
  Begin
    NC := L.Cap * 2;
    If NC < 32 Then NC := 32;
    GetMem(NP, NC * SizeOf(Pointer));
    GetMem(NV, NC * 4);
    For K := 0 To L.N - 1 Do
    Begin
      NP^[K] := L.P^[K];
      NV^[K] := L.V^[K];
    End;
    If L.P <> Nil Then
    Begin
      FreeMem(L.P, L.Cap * SizeOf(Pointer));
      FreeMem(L.V, L.Cap * 4);
    End;
    L.P := NP; L.V := NV; L.Cap := NC;
  End;
  GetMem(Q, Length(S) + 1);
  Move(S, Q^, Length(S) + 1);
  L.P^[L.N] := Q;
  L.V^[L.N] := 0;
  Inc(L.N);
End;

Function SLGet(Var L : TSList; I : LongInt) : String;
Begin
  If (I < 0) Or (I >= L.N) Then SLGet := '' Else SLGet := PStr(L.P^[I])^;
End;

Procedure SLFree(Var L : TSList);
Var K : LongInt; Q : PStr;
Begin
  For K := 0 To L.N - 1 Do
  Begin
    Q := PStr(L.P^[K]);
    FreeMem(Q, Length(Q^) + 1);
  End;
  If L.P <> Nil Then
  Begin
    FreeMem(L.P, L.Cap * SizeOf(Pointer));
    FreeMem(L.V, L.Cap * 4);
  End;
  SLInit(L);
End;

{ tri par insertion binaire (ordre des octets) }
Procedure SLSort(Var L : TSList);
Var I, J, Lo, Hi, M : LongInt; T : Pointer; TV : LongInt;
Begin
  For I := 1 To L.N - 1 Do
  Begin
    T := L.P^[I]; TV := L.V^[I];
    Lo := 0; Hi := I;
    While Lo < Hi Do
    Begin
      M := (Lo + Hi) Div 2;
      If PStr(L.P^[M])^ <= PStr(T)^ Then Lo := M + 1 Else Hi := M;
    End;
    For J := I DownTo Lo + 1 Do
    Begin
      L.P^[J] := L.P^[J - 1];
      L.V^[J] := L.V^[J - 1];
    End;
    L.P^[Lo] := T; L.V^[Lo] := TV;
  End;
End;

{ --------------------------------------------------------------------
  Petits outils
  -------------------------------------------------------------------- }

Function IStr(L : LongInt) : String;
Var S : String;
Begin
  Str(L, S);
  IStr := S;
End;

Function Pad0(L, N : LongInt) : String;
Var S : String;
Begin
  S := IStr(L);
  While Length(S) < N Do S := '0' + S;
  Pad0 := S;
End;

Function PadL(Const S : String; N : LongInt) : String;
Var T : String;
Begin
  T := S;
  While Length(T) < N Do T := ' ' + T;
  PadL := T;
End;

Function LowS(Const S : String) : String;
Begin
  LowS := MtLow(S);
End;

Function StartsWith(Const S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

Function EndsWith(Const S, P : String) : Boolean;
Begin
  EndsWith := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

{ valeur decimale ; Ok faux si S n'est pas un nombre }
Function SToI(Const S : String; Var Ok : Boolean) : LongInt;
Var K, V : LongInt; Neg : Boolean;
Begin
  V := 0; Ok := S <> ''; Neg := False; K := 1;
  If (S <> '') And ((S[1] = '-') Or (S[1] = '+')) Then
  Begin
    Neg := S[1] = '-';
    K := 2;
    If Length(S) = 1 Then Ok := False;
  End;
  While K <= Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Begin Ok := False; Break; End;
    If V > 214748363 Then Begin Ok := False; Break; End;
    V := V * 10 + Ord(S[K]) - 48;
    Inc(K);
  End;
  If Neg Then V := -V;
  SToI := V;
End;

Function OctS(V, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := Chr(48 + (V And 7)) + S;
    V := (V Shr 3) And $1FFFFFFF;
  End;
  OctS := S;
End;

{ chemins du disque : '\' (OS2-Zero) ; dans l'archive : '/' }
Function ToDisk(Const S : String) : String;
Var T : String; K : LongInt;
Begin
  T := S;
  For K := 1 To Length(T) Do If T[K] = '/' Then T[K] := '\';
  ToDisk := T;
End;

Function ToSlash(Const S : String) : String;
Var T : String; K : LongInt;
Begin
  T := S;
  {$IFDEF OS2PC}
  For K := 1 To Length(T) Do If T[K] = '\' Then T[K] := '/';
  {$ELSE}
  K := 0;
  {$ENDIF}
  ToSlash := T;
End;

Function IsAbsDisk(Const S : String) : Boolean;
Begin
  IsAbsDisk := False;
  If S = '' Then Exit;
  If (S[1] = '\') Or (S[1] = '/') Then IsAbsDisk := True;
  {$IFDEF OS2PC}
  If (Length(S) >= 2) And (S[2] = ':') Then IsAbsDisk := True;
  {$ENDIF}
End;

Function JoinDisk(Const Base, N : String) : String;
Begin
  If (Base = '') Or IsAbsDisk(N) Then JoinDisk := ToDisk(N)
  Else JoinDisk := MtJoin(Base, ToDisk(N));
End;

{ nom d'archive : dernier composant }
Function ArcBase(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '/') Do Dec(K);
  ArcBase := Copy(S, K + 1, 255);
End;

Function ArcDir(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '/') Do Dec(K);
  If K = 0 Then ArcDir := '' Else ArcDir := Copy(S, 1, K - 1);
End;

{ nom de l'archive sans '/' final ni './' initial (comparaisons) }
Function NormName(Const S : String) : String;
Var T : String;
Begin
  T := S;
  While (Length(T) >= 2) And (T[1] = '.') And (T[2] = '/') Do
  Begin
    Delete(T, 1, 2);
    While (T <> '') And (T[1] = '/') Do Delete(T, 1, 1);
  End;
  While (Length(T) > 1) And (T[Length(T)] = '/') Do Delete(T, Length(T), 1);
  NormName := T;
End;

{ --------------------------------------------------------------------
  Temps
  -------------------------------------------------------------------- }

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function MkTime(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Var Days, K : LongInt;
Begin
  Days := 0;
  If Y >= 1970 Then
    For K := 1970 To Y - 1 Do
      If IsLeap(K) Then Inc(Days, 366) Else Inc(Days, 365)
  Else
    For K := Y To 1969 Do
      If IsLeap(K) Then Dec(Days, 366) Else Dec(Days, 365);
  For K := 1 To Mo - 1 Do Inc(Days, MtDaysOfMonth(Y, K));
  Inc(Days, D - 1);
  MkTime := Days * 86400 + H * 3600 + Mi * 60 + S;
End;

Procedure SplitTime(T : LongInt; Var Y, Mo, D, H, Mi, S : LongInt);
Var Days, Secs, N : LongInt;
Begin
  Days := T Div 86400; Secs := T Mod 86400;
  If Secs < 0 Then Begin Inc(Secs, 86400); Dec(Days); End;
  Y := 1970;
  If Days >= 0 Then
  Begin
    Repeat
      If IsLeap(Y) Then N := 366 Else N := 365;
      If Days >= N Then Begin Dec(Days, N); Inc(Y); End;
    Until Days < N;
  End
  Else
  Begin
    Repeat
      Dec(Y);
      If IsLeap(Y) Then N := 366 Else N := 365;
      Inc(Days, N);
    Until Days >= 0;
  End;
  Mo := 1;
  While Days >= MtDaysOfMonth(Y, Mo) Do
  Begin
    Dec(Days, MtDaysOfMonth(Y, Mo));
    Inc(Mo);
  End;
  D := Days + 1;
  H := Secs Div 3600; Mi := (Secs Mod 3600) Div 60; S := Secs Mod 60;
End;

Function TimeStr(T : LongInt; Full : Boolean) : String;
Var Y, Mo, D, H, Mi, S : LongInt; R : String;
Begin
  SplitTime(T, Y, Mo, D, H, Mi, S);
  R := Pad0(Y, 4) + '-' + Pad0(Mo, 2) + '-' + Pad0(D, 2) + ' ' + Pad0(H, 2) + ':' + Pad0(Mi, 2);
  If Full Then R := R + ':' + Pad0(S, 2);
  TimeStr := R;
End;

Function NowTime : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..11] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  DosGetDateTime(LongInt(@B));
  NowTime := MkTime(B[6] Or (B[7] Shl 8), B[5], B[4], B[0], B[1], B[2]);
End;
{$ELSE}
Begin
  NowTime := fpTime;
End;
{$ENDIF}

{ millisecondes (debit de --totals) }
Function Ticks : LongInt;
{$IFDEF OS2PC}
Var T : LongInt;
Begin
  T := 0;
  DosQuerySysInfo(14, 14, LongInt(@T), 4);
  Ticks := T;
End;
{$ELSE}
Var Tv : TTimeVal;
Begin
  fpGetTimeOfDay(@Tv, Nil);
  Ticks := LongInt((Tv.tv_sec Mod 1000000) * 1000 + Tv.tv_usec Div 1000);
End;
{$ENDIF}

{ --------------------------------------------------------------------
  Environnement
  -------------------------------------------------------------------- }

Function GetEnvS(Const N : String) : String;
{$IFDEF OS2PC}
Var P : LongInt; S : String; B : PMtBytes; K : LongInt;
Begin
  S := '';
  P := 0;
  If DosScanEnv(MtZ(N), LongInt(@P)) = 0 Then
    If P <> 0 Then
    Begin
      B := PMtBytes(P);
      K := 0;
      While (K < 255) And (B^[K] <> 0) Do
      Begin
        S := S + Chr(B^[K]);
        Inc(K);
      End;
    End;
  GetEnvS := S;
End;
{$ELSE}
Var P : PChar; S : String;
Begin
  S := '';
  P := fpGetEnv(MtPC(N));
  If P <> Nil Then
    While (P^ <> #0) And (Length(S) < 255) Do
    Begin
      S := S + P^;
      Inc(P);
    End;
  GetEnvS := S;
End;
{$ENDIF}

{ --------------------------------------------------------------------
  Sorties : liste (sortie standard, sortie d'erreur ou --index-file)
  et messages d'erreur
  -------------------------------------------------------------------- }

Function IsTty(H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var T, A : LongInt;
Begin
  T := 0; A := 0;
  If DosQueryHType(H, LongInt(@T), LongInt(@A)) <> 0 Then IsTty := False
  Else IsTty := (T And 255) = 1;
End;
{$ELSE}
Begin
  IsTty := IsATTY(H) = 1;
End;
{$ENDIF}

Procedure LstFlush;
Begin
  If LstN > 0 Then FWrite(LstH, @LstBuf, LstN);
  LstN := 0;
End;

Procedure LstS(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    If LstN >= SizeOf(LstBuf) Then LstFlush;
    LstBuf[LstN] := Ord(S[K]);
    Inc(LstN);
  End;
End;

Procedure LstLn(Const S : String);
Begin
  LstS(S);
  LstS(EOL);
  If LstTty Then LstFlush;
End;

{ sous Linux (essais), les messages en page 850 passent en UTF-8 }
Function CpOut(Const S : String) : String;
{$IFNDEF OS2PC}
Var K, C, N : LongInt; Ok : Boolean;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  CpOut := S;
  {$ELSE}
  { UTF-8 valide (noms lus sur le disque) : tel quel ; sinon page 850 }
  CpOut := S;
  K := 1; Ok := True;
  While (K <= Length(S)) And Ok Do
  Begin
    C := Ord(S[K]);
    If C < $80 Then N := 0
    Else If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3
    Else Begin Ok := False; N := 0; End;
    Inc(K);
    While Ok And (N > 0) Do
    Begin
      If (K > Length(S)) Or ((Ord(S[K]) And $C0) <> $80) Then Ok := False;
      Inc(K); Dec(N);
    End;
  End;
  If Not Ok Then CpOut := MtToUtf8(S);
  {$ENDIF}
End;

Procedure RawErr(Const S : String);
Begin
  If Length(S) > 0 Then FWrite(2, @S[1], Length(S));
End;

Procedure ErrLine(Const S : String);
Begin
  LstFlush;
  RawErr('tar: ' + CpOut(S) + EOL);
End;

{ erreur : le code de sortie devient 2 }
Procedure Error(Const S : String);
Begin
  ErrLine(S);
  ExitStat := 2;
End;

{ avertissement : le code de sortie ne change pas }
Procedure Warn(Const S : String);
Begin
  ErrLine(S);
End;

{ difference (-d) ou fichier modifie pendant l'archivage : code 1 }
Procedure SetDiff;
Begin
  If ExitStat < 1 Then ExitStat := 1;
End;

Procedure Cleanup;
Var K : LongInt;
Begin
  LstFlush;
  If (LstH > 2) Then FClose(LstH);
  LstH := 1;
  For K := 0 To TmpList.N - 1 Do
    If TmpList.V^[K] = 0 Then FDelete(SLGet(TmpList, K));
End;

Procedure Quit(Code : LongInt);
Begin
  Cleanup;
  Halt(Code);
End;

Procedure TryHelp;
Begin
  RawErr(CpOut('Pour en savoir davantage, faites ' + #174 + 'tar --help' + #175 + ' ou ' + #174 + 'tar --usage' + #175 + '.') + EOL);
End;

{ erreur fatale : arret immediat (code 2) }
Procedure FailMsg;
Begin
  ErrLine('Arr'#136't avec code d'''#130'chec d'#150' aux erreurs pr'#130'c'#130'dentes');
End;

Procedure Fatal(Const S : String);
Begin
  ErrLine(S);
  ErrLine('Erreur non r'#130'cup'#130'rable : arr'#136't imm'#130'diat');
  Quit(2);
End;

{ erreur d'utilisation (options) }
Procedure UsageErr(Const S : String);
Begin
  ErrLine(S);
  TryHelp;
  Quit(2);
End;

Function Q(Const S : String) : String;    { citation a la francaise }
Begin
  Q := #174 + S + #175;
End;

{ --------------------------------------------------------------------
  Systeme de fichiers : etat d'un fichier (taille, date Unix, mode,
  proprietaire, type) et operations propres a TAR
  -------------------------------------------------------------------- }

Type
  TStat = Record
    Ok : Boolean;
    Kind : Char;          { '0' fichier, '5' repertoire, '2' lien
                            symbolique, '6' FIFO, '3' car., '4' bloc, 's' }
    Size, MTime, Mode, Uid, Gid, NLink, Ino, Dev, RDev : LongInt;
    Attr : LongInt;       { attributs DOS (OS2-Zero) }
  End;

Function DoStat(Const N : String; Follow : Boolean; Var St : TStat) : Boolean;
{$IFDEF OS2PC}
Var Sz, Tm, At : LongInt; E : String;
Begin
  FillChar(St, SizeOf(St), 0);
  St.Ok := FInfo(N, Sz, Tm, At);
  DoStat := St.Ok;
  If Not St.Ok Then Exit;
  St.Size := Sz; St.MTime := MtDosToUnix(Tm); St.Attr := At; St.NLink := 1;
  If (At And $10) <> 0 Then
  Begin
    St.Kind := '5'; St.Mode := $1ED; St.Size := 0;
  End
  Else
  Begin
    St.Kind := '0';
    E := MtExt(N);
    If (E = '.EXE') Or (E = '.COM') Or (E = '.CMD') Or (E = '.BAT') Then St.Mode := $1ED
    Else St.Mode := $1A4;
    If (At And 1) <> 0 Then St.Mode := St.Mode And Not $92;
  End;
End;
{$ELSE}
Var S : Stat; R : LongInt;
Begin
  FillChar(St, SizeOf(St), 0);
  If Follow Then R := fpStat(MtPC(N), S) Else R := fpLStat(MtPC(N), S);
  St.Ok := R = 0;
  DoStat := St.Ok;
  If Not St.Ok Then Exit;
  St.Size := LongInt(S.st_size);
  If S.st_size > $7FFFFFFF Then St.Size := -1;
  St.MTime := LongInt(S.st_mtime);
  St.Mode := S.st_mode And $FFF;
  St.Uid := S.st_uid; St.Gid := S.st_gid;
  St.NLink := S.st_nlink; St.Ino := LongInt(S.st_ino); St.Dev := LongInt(S.st_dev);
  St.RDev := LongInt(S.st_rdev);
  Case S.st_mode And S_IFMT Of
    S_IFDIR : St.Kind := '5';
    S_IFLNK : St.Kind := '2';
    S_IFIFO : St.Kind := '6';
    S_IFCHR : St.Kind := '3';
    S_IFBLK : St.Kind := '4';
    S_IFSOCK : St.Kind := 's';
  Else
    St.Kind := '0';
  End;
  If St.Kind <> '0' Then
    If St.Kind <> '2' Then St.Size := 0;
  St.Attr := $20;
  If St.Kind = '5' Then St.Attr := $10;
End;
{$ENDIF}

Function FOpenRW(Const N : String) : LongInt;
Var H, A : LongInt;
Begin
  {$IFDEF OS2PC}
  H := -1; A := 0;
  If DosOpen(MtZ(N), LongInt(@H), LongInt(@A), 0, 0, 1, $42, 0) <> 0 Then H := -1;
  FOpenRW := H;
  {$ELSE}
  H := fpOpen(MtPC(N), O_RDWR);
  If H < 0 Then H := -1;
  A := 0;
  FOpenRW := H;
  {$ENDIF}
End;

{ date de modification (temps Unix) et mode }
Procedure SetFileTime(Const N : String; T : LongInt);
{$IFDEF OS2PC}
Var Sz, Tm, At : LongInt;
Begin
  If Not FInfo(N, Sz, Tm, At) Then Exit;
  If (At And $10) <> 0 Then Exit;
  FSetInfo(N, MtUnixToDos(T), At);
End;
{$ELSE}
Var U : TUTimBuf;
Begin
  U.actime := T; U.modtime := T;
  fpUtime(MtPC(N), @U);
End;
{$ENDIF}

Procedure SetFileMode(Const N : String; M : LongInt);
{$IFDEF OS2PC}
Var Sz, Tm, At : LongInt;
Begin
  If Not FInfo(N, Sz, Tm, At) Then Exit;
  If (At And $10) <> 0 Then Exit;
  If (M And $80) = 0 Then At := At Or 1 Else At := At And Not 1;
  FSetInfo(N, 0, At);
End;
{$ELSE}
Begin
  fpChmod(MtPC(N), M And $FFF);
End;
{$ENDIF}

{ enleve la lecture seule (OS2-Zero) avant de supprimer ou d'ecraser }
Procedure ClearRO(Const N : String);
{$IFDEF OS2PC}
Var Sz, Tm, At : LongInt;
Begin
  If FInfo(N, Sz, Tm, At) Then
    If (At And 1) <> 0 Then FSetInfo(N, 0, At And Not 1);
End;
{$ELSE}
Begin
End;
{$ENDIF}

Function RemoveAny(Const N : String) : Boolean;
Var St : TStat;
Begin
  RemoveAny := True;
  If Not DoStat(N, False, St) Then Exit;
  ClearRO(N);
  If St.Kind = '5' Then RemoveAny := FRmDir(N) Else RemoveAny := FDelete(N);
End;

{ suppression d'une arborescence (--recursive-unlink) }
Function RemoveTree(Const N : String) : Boolean;
Var F : TMtFind; L : TSList; K : LongInt; St : TStat;
Begin
  If Not DoStat(N, False, St) Then Begin RemoveTree := True; Exit; End;
  If St.Kind = '5' Then
  Begin
    SLInit(L);
    If MtFindFirst(N, F) Then
    Begin
      Repeat
        SLAdd(L, F.Name);
      Until Not MtFindNext(F);
      MtFindClose(F);
    End;
    For K := 0 To L.N - 1 Do RemoveTree(MtJoin(N, SLGet(L, K)));
    SLFree(L);
  End;
  RemoveTree := RemoveAny(N);
End;

{$IFNDEF OS2PC}
Function ReadLinkS(Const N : String) : String;
Var B : Array[0..1023] Of Char; R, K : LongInt; S : String;
Begin
  S := '';
  R := fpReadLink(MtPC(N), @B, 1023);
  If R > 255 Then R := 255;
  For K := 0 To R - 1 Do S := S + B[K];
  ReadLinkS := S;
End;

{ noms des utilisateurs et des groupes (/etc/passwd, /etc/group) }
Var
  IdCacheN : LongInt;
  IdCacheK : Array[0..63] Of Char;
  IdCacheI : Array[0..63] Of LongInt;
  IdCacheS : Array[0..63] Of String[32];

Function LookupId(Const FN : String; Kind : Char; Id : LongInt; Const Nm : String; ByName : Boolean; Var ResId : LongInt) : String;
Var F : Text; L, A, B : String; K, P, V : LongInt; Ok : Boolean;
Begin
  LookupId := '';
  ResId := -1;
  If Not ByName Then
    For K := 0 To IdCacheN - 1 Do
      If (IdCacheK[K] = Kind) And (IdCacheI[K] = Id) Then
      Begin
        LookupId := IdCacheS[K];
        ResId := Id;
        Exit;
      End;
  Assign(F, FN);
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, L);
    P := Pos(':', L);
    If P = 0 Then Continue;
    A := Copy(L, 1, P - 1);
    Delete(L, 1, P);
    P := Pos(':', L);
    If P = 0 Then Continue;
    Delete(L, 1, P);
    P := Pos(':', L);
    If P = 0 Then B := L Else B := Copy(L, 1, P - 1);
    V := SToI(B, Ok);
    If Not Ok Then Continue;
    If (ByName And (A = Nm)) Or (Not ByName And (V = Id)) Then
    Begin
      LookupId := A;
      ResId := V;
      If IdCacheN < 64 Then
      Begin
        IdCacheK[IdCacheN] := Kind; IdCacheI[IdCacheN] := V; IdCacheS[IdCacheN] := A;
        Inc(IdCacheN);
      End;
      Break;
    End;
  End;
  Close(F);
End;
{$ENDIF}

Function UserName(Uid : LongInt) : String;
{$IFDEF OS2PC}
Begin
  If Uid = 0 Then UserName := 'root' Else UserName := '';
End;
{$ELSE}
Var R : LongInt;
Begin
  UserName := LookupId('/etc/passwd', 'u', Uid, '', False, R);
End;
{$ENDIF}

Function GroupName(Gid : LongInt) : String;
{$IFDEF OS2PC}
Begin
  If Gid = 0 Then GroupName := 'root' Else GroupName := '';
End;
{$ELSE}
Var R : LongInt;
Begin
  GroupName := LookupId('/etc/group', 'g', Gid, '', False, R);
End;
{$ENDIF}

{ identifiant d'un nom (-1 : inconnu) }
Function UserId(Const N : String) : LongInt;
{$IFDEF OS2PC}
Begin
  If N = 'root' Then UserId := 0 Else UserId := -1;
End;
{$ELSE}
Var R : LongInt;
Begin
  LookupId('/etc/passwd', 'u', 0, N, True, R);
  UserId := R;
End;
{$ENDIF}

Function GroupId(Const N : String) : LongInt;
{$IFDEF OS2PC}
Begin
  If N = 'root' Then GroupId := 0 Else GroupId := -1;
End;
{$ELSE}
Var R : LongInt;
Begin
  LookupId('/etc/group', 'g', 0, N, True, R);
  GroupId := R;
End;
{$ENDIF}

Function IsRoot : Boolean;
Begin
  {$IFDEF OS2PC}
  IsRoot := True;
  {$ELSE}
  IsRoot := fpGetEUid = 0;
  {$ENDIF}
End;

{ chemin absolu (comparaison avec l'archive elle-meme) }
Function FullPath(Const N : String) : String;
{$IFDEF OS2PC}
Var D, L : LongInt; B : Array[0..259] Of Char; S, R : String; K : LongInt;
Begin
  S := ToDisk(N);
  If (Length(S) >= 2) And (S[2] = ':') And (Length(S) >= 3) And (S[3] = '\') Then
  Begin
    FullPath := MtUp(S);
    Exit;
  End;
  D := 0; L := 0;
  DosQueryCurrentDisk(LongInt(@D), LongInt(@L));
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    D := Ord(UpCase(S[1])) - 64;
    S := Copy(S, 3, 255);
  End;
  R := Chr(64 + D) + ':\';
  If (S = '') Or (S[1] <> '\') Then
  Begin
    L := 259;
    FillChar(B, SizeOf(B), 0);
    If DosQueryCurrentDir(D, LongInt(@B), LongInt(@L)) = 0 Then
    Begin
      K := 0;
      While (K < 255) And (B[K] <> #0) Do
      Begin
        R := R + B[K];
        Inc(K);
      End;
    End;
    R := MtJoin(R, S);
  End
  Else R := Chr(64 + D) + ':' + S;
  FullPath := MtUp(R);
End;
{$ELSE}
Begin
  FullPath := N;
End;
{$ENDIF}

{ fichier temporaire ; Dir : repertoire prefere ('' : TMPDIR, TEMP...) }
Function TempName(Const Dir : String) : String;
Var D, N : String; K : LongInt;
Begin
  D := Dir;
  If D = '' Then
  Begin
    D := GetEnvS('TMPDIR');
    If (D = '') Or Not FIsDir(D) Then D := GetEnvS('TEMP');
    If (D = '') Or Not FIsDir(D) Then D := GetEnvS('TMP');
    {$IFNDEF OS2PC}
    If (D = '') Or Not FIsDir(D) Then D := '/tmp';
    {$ENDIF}
    If (D <> '') And Not FIsDir(D) Then D := '';
  End;
  K := 0;
  Repeat
    Inc(TmpSeq);
    N := MtJoin(D, 'TAR' + MtHex(MtRandom * 31 + TmpSeq + K, 5) + '.TMP');
    {$IFNDEF OS2PC}
    While Pos('\', N) > 0 Do N[Pos('\', N)] := '/';
    {$ENDIF}
    Inc(K);
  Until Not FExists(N) Or (K > 1000);
  SLAdd(TmpList, N);
  TempName := N;
End;

{ cree un fichier temporaire ; essaie plusieurs repertoires }
Function TempCreate(Const Pref : String; Var Name : String) : LongInt;
Var H : LongInt;
Begin
  H := -1;
  If Pref <> '' Then
  Begin
    Name := TempName(Pref);
    H := FCreate(Name);
  End;
  If H < 0 Then
  Begin
    Name := TempName('');
    H := FCreate(Name);
  End;
  If H < 0 Then
  Begin
    Name := TempName('.');
    H := FCreate(Name);
  End;
  If H < 0 Then Fatal('Impossible de cr'#130'er un fichier temporaire (variable TEMP ?)');
  TempCreate := H;
End;

Procedure TempDone(Const Name : String);
Var K : LongInt;
Begin
  FDelete(Name);
  For K := 0 To TmpList.N - 1 Do
    If SLGet(TmpList, K) = Name Then TmpList.V^[K] := 1;
End;

{ copie d'un fichier (liens d'OS2-Zero, sans liens du systeme) }
Function CopyFile(Const Src, Dst : String) : Boolean;
Var H, G, N : LongInt;
Begin
  CopyFile := False;
  H := FOpenRead(Src);
  If H < 0 Then Exit;
  G := FCreate(Dst);
  If G < 0 Then Begin FClose(H); Exit; End;
  CopyFile := True;
  Repeat
    N := FRead(H, MtSrcBuf, MtBufSz);
    If N > 0 Then
      If FWrite(G, MtSrcBuf, N) <> N Then Begin CopyFile := False; Break; End;
  Until N <= 0;
  FClose(G); FClose(H);
End;

Function SysErrText : String;
Begin
  SysErrText := 'Aucun fichier ou dossier de ce type';
End;

{ --------------------------------------------------------------------
  Options
  -------------------------------------------------------------------- }

Const
  NLong = 203;
  { nom:argument:code ; argument 0 aucun, 1 obligatoire, 2 facultatif ;
    code d'une lettre = l'option courte equivalente }
  LongOpt : Array[1..NLong] Of String[44] = (
    'catenate:0:A', 'concatenate:0:A', 'create:0:c', 'diff:0:d', 'compare:0:d',
    'delete:0:delete', 'append:0:r', 'list:0:t', 'test-label:0:testlabel',
    'update:0:u', 'extract:0:x', 'get:0:x', 'show-defaults:0:showdef',
    'help:0:?', 'usage:0:usage', 'version:0:version',
    'check-device:0:nop', 'no-check-device:0:nop', 'listed-incremental:1:g',
    'incremental:0:G', 'hole-detection:1:nop', 'ignore-failed-read:0:ignfail',
    'level:1:level', 'seek:0:n', 'no-seek:0:noseek', 'occurrence:2:occur',
    'restrict:0:restrict', 'sparse:0:S', 'sparse-version:1:sparsever',
    'keep-directory-symlink:0:nop', 'keep-newer-files:0:keepnewer',
    'keep-old-files:0:k', 'no-overwrite-dir:0:nooverdir', 'one-top-level:2:onetop',
    'overwrite:0:overwrite', 'overwrite-dir:0:overdir', 'recursive-unlink:0:recunlink',
    'remove-files:0:removefiles', 'skip-old-files:0:skipold', 'unlink-first:0:U',
    'verify:0:W', 'ignore-command-error:0:ignorecmd', 'no-ignore-command-error:0:noignorecmd',
    'to-stdout:0:O', 'to-command:1:tocmd', 'atime-preserve:2:nop',
    'delay-directory-restore:0:nop', 'no-delay-directory-restore:0:nop',
    'group:1:group', 'group-map:1:groupmap', 'mode:1:mode', 'mtime:1:mtime',
    'touch:0:m', 'no-same-owner:0:nosameowner', 'no-same-permissions:0:nosameperm',
    'numeric-owner:0:numeric', 'owner:1:owner', 'owner-map:1:ownermap',
    'preserve-permissions:0:p', 'same-permissions:0:p', 'same-owner:0:sameowner',
    'sort:1:sort', 'preserve-order:0:s', 'same-order:0:s', 'preserve:0:preserve',
    'clamp-mtime:0:clamp', 'acls:0:nop', 'no-acls:0:nop', 'selinux:0:nop',
    'no-selinux:0:nop', 'xattrs:0:nop', 'no-xattrs:0:nop', 'xattrs-exclude:1:nop',
    'xattrs-include:1:nop', 'file:1:f', 'force-local:0:nop', 'info-script:1:F',
    'new-volume-script:1:F', 'tape-length:1:L', 'multi-volume:0:M',
    'rmt-command:1:nop', 'rsh-command:1:nop', 'volno-file:1:volno',
    'blocking-factor:1:b', 'read-full-records:0:B', 'ignore-zeros:0:i',
    'record-size:1:recsize', 'format:1:H', 'old-archive:0:oldarc', 'portability:0:oldarc',
    'pax-option:1:paxopt', 'posix:0:posix', 'label:1:V', 'auto-compress:0:a',
    'use-compress-program:1:I', 'bzip2:0:j', 'xz:0:J', 'lzip:0:lzip', 'lzma:0:lzma',
    'lzop:0:lzop', 'no-auto-compress:0:noauto', 'gzip:0:z', 'gunzip:0:z', 'ungzip:0:z',
    'compress:0:Z', 'uncompress:0:Z', 'zstd:0:zstd', 'add-file:1:addfile',
    'backup:2:backup', 'directory:1:C', 'exclude:1:exclude', 'exclude-backups:0:exbackups',
    'exclude-caches:0:excaches', 'exclude-caches-all:0:excachesall',
    'exclude-caches-under:0:excachesunder', 'exclude-ignore:1:exignore',
    'exclude-ignore-recursive:1:exignorerec', 'exclude-tag:1:extag',
    'exclude-tag-all:1:extagall', 'exclude-tag-under:1:extagunder',
    'exclude-vcs:0:exvcs', 'exclude-vcs-ignores:0:exvcsign', 'dereference:0:h',
    'hard-dereference:0:hardderef', 'starting-file:1:K', 'newer-mtime:1:newermtime',
    'no-null:0:nonull', 'no-recursion:0:norec', 'no-unquote:0:nounquote',
    'no-verbatim-files-from:0:noverbatim', 'null:0:null', 'newer:1:N', 'after-date:1:N',
    'one-file-system:0:onefs', 'absolute-names:0:P', 'recursion:0:rec', 'suffix:1:suffix',
    'files-from:1:T', 'unquote:0:unquote', 'verbatim-files-from:0:verbatim',
    'exclude-from:1:X', 'strip-components:1:strip', 'transform:1:xform', 'xform:1:xform',
    'anchored:0:anchored', 'ignore-case:0:igncase', 'no-anchored:0:noanchored',
    'no-ignore-case:0:noigncase', 'no-wildcards:0:nowild', 'no-wildcards-match-slash:0:nowildslash',
    'wildcards:0:wild', 'wildcards-match-slash:0:wildslash', 'checkpoint:2:checkpoint',
    'checkpoint-action:1:ckaction', 'full-time:0:fulltime', 'index-file:1:indexfile',
    'check-links:0:l', 'no-quote-chars:1:nop', 'quote-chars:1:nop', 'quoting-style:1:quoting',
    'block-number:0:R', 'show-omitted-dirs:0:nop', 'show-transformed-names:0:showxf',
    'show-stored-names:0:showxf', 'totals:2:totals', 'utc:0:utc', 'verbose:0:v',
    'warning:1:warning', 'interactive:0:w', 'confirmation:0:w', 'one-top-level-dir:1:onetop',
    'no-same-permission:0:nosameperm', 'numeric-owners:0:numeric', 'zstd-program:1:nop',
    'set-mtime-command:1:nop', 'set-mtime-format:1:nop', 'no-check-links:0:nop',
    'no-ignore-zeros:0:noignzero', 'no-sparse:0:nosparse', 'block-compress:0:nop',
    'read-full-blocks:0:B', 'unlink:0:nop', 'compare-files:0:d', 'no-xattrs-include:1:nop',
    'xattrs-exclude-default:0:nop', 'checkpoints:2:checkpoint', 'new-volume:1:F',
    'no-keep-old-files:0:nokeepold', 'no-overwrite:0:nooverwrite', 'keep-newer:0:keepnewer',
    'one-top:2:onetop', 'gnu-sparse:0:S', 'no-totals:0:nototals', 'no-utc:0:noutc',
    'no-full-time:0:nofulltime', 'no-block-number:0:noR', 'no-verbose:0:nov',
    'no-interactive:0:now', 'no-dereference:0:noh', 'no-absolute-names:0:noP',
    'no-remove-files:0:noremove', 'no-to-stdout:0:noO', 'exclude-vcs-ignore:0:exvcsign');

  { options courtes qui prennent un argument }
  ShortArg = 'bCfFgHIKLNTVX';
  ShortAll = 'AcdrtuxGnSkUWOmpsMBiajJzZhPlRvwo?bCfFgHIKLNTVX';

Var
  Mode : String[12];          { c x t d r u A delete testlabel showdef }
  OptHelp, OptUsage, OptVersion : Boolean;
  ArchName : String;
  ArchGiven : Boolean;
  Verbose : LongInt;
  Compress : LongInt;
  CompProg : String;
  AutoComp, NoAutoComp : Boolean;
  Format : LongInt;
  BlockFactor, RecSize : LongInt;
  IgnoreZeros : Boolean;
  OptKeepOld, OptSkipOld, OptKeepNewer, OptUnlinkFirst, OptRecUnlink : Boolean;
  OptOverwrite, OptNoOverDir, OptRemoveFiles, OptVerify, OptToStdout : Boolean;
  OptTouch, OptSamePerm, OptSameOwner, OptNoSameOwner, OptNoSamePerm, OptNumeric : Boolean;
  OptAbsolute, OptDeref, OptHardDeref, OptRecursion, OptNull, OptUnquote, OptVerbatim : Boolean;
  OptOneFS, OptIgnFail, OptSeek, OptNoSeek, OptRestrict, OptSparse : Boolean;
  OptFullTime, OptUtc, OptBlockNum, OptInteractive, OptTotals, OptShowXf : Boolean;
  OptCheckLinks, OptIgnCmdErr, OptOneTop, OptClamp, OptPosixOpt, OptOldO : Boolean;
  OneTopDir : String;
  OptAnchored, OptIgnCase, OptWild, OptWildSlash : LongInt;   { -1 par defaut }
  ToCommand : String;
  OwnerName, GroupNameOpt : String;
  OwnerId, GroupIdOpt : LongInt;
  ModeSpec : String;
  MTimeOpt : LongInt;
  MTimeSet : Boolean;
  NewerTime : LongInt;
  NewerSet, NewerMTimeOnly : Boolean;
  StripComp : LongInt;
  Occurrence : LongInt;
  StartFile : String;
  LabelOpt : String;
  SortOrder : LongInt;            { 0 none, 1 name, 2 inode }
  IndexFile : String;
  CkEvery : LongInt;
  CkActions : TSList;
  ExcludeL : TSList;              { motifs d'exclusion }
  ExcludeTagL : TSList;           { V : 0 tag, 1 under, 2 all }
  ExCaches : LongInt;             { 0 non, 1 caches, 2 under, 3 all }
  ExVcsIgn : Boolean;
  ExIgnoreL : TSList;             { V : 0 ce repertoire, 1 recursif }
  BackupMode : LongInt;           { 0 aucune, 1 simple, 2 numerotee, 3 existante }
  BackupSuffix : String;
  ListedInc : String;
  IncLevel : LongInt;
  OptIncremental : Boolean;
  VolnoFile : String;
  XformL : TSList;
  OwnerMapL, GroupMapL : TSList;
  QuotingLiteral : Boolean;
  WarnOff : TSList;               { mots de --warning=no-... }
  WarnAllOff : Boolean;
  ArgOps : TSList;                { noms (V=0), -C (V=1), -T (V=2) dans l'ordre }
  MemberCnt : PMtLongs;           { occurrences trouvees par nom de membre }
  BaseDir : String;               { -C cumule (lecture, extraction) }
  PaxExtName : String;

Function WarnEnabled(Const K : String) : Boolean;
Var I : LongInt;
Begin
  WarnEnabled := True;
  If WarnAllOff Then Begin WarnEnabled := False; Exit; End;
  For I := 0 To WarnOff.N - 1 Do
    If SLGet(WarnOff, I) = K Then WarnEnabled := False;
End;

{ taille avec suffixe (b, B, c, G, K, k, M, P, T, w) ; Def : unite par defaut }
Function ParseSize(Const S : String; Def : LongInt; Var Ok : Boolean) : LongInt;
Var T : String; U, V : LongInt;
Begin
  T := S; U := Def;
  If T <> '' Then
    Case T[Length(T)] Of
      'b' : U := 512;
      'B', 'K', 'k' : U := 1024;
      'c' : U := 1;
      'w' : U := 2;
      'M' : U := 1048576;
      'G' : U := 1073741824;
      'T', 'P' : U := -1;
    End;
  If (T <> '') And Not (T[Length(T)] In ['0'..'9']) Then Delete(T, Length(T), 1);
  V := SToI(T, Ok);
  If U < 0 Then Begin Ok := False; U := 1; End;
  If Ok And (V > $7FFFFFFF Div U) Then Ok := False;
  ParseSize := V * U;
End;

{ date : AAAA-MM-JJ[ HH:MM[:SS]], @secondes, ou nom de fichier }
Function ParseDate(Const S : String; Var Ok : Boolean) : LongInt;
Var T : String; Y, Mo, D, H, Mi, Sc, K : LongInt; St : TStat; Ok2 : Boolean;

  Function Num(Var P : LongInt; N : LongInt) : LongInt;
  Var V, C : LongInt;
  Begin
    V := 0; C := 0;
    While (P <= Length(T)) And (T[P] >= '0') And (T[P] <= '9') And (C < N) Do
    Begin
      V := V * 10 + Ord(T[P]) - 48;
      Inc(P); Inc(C);
    End;
    If C = 0 Then Ok := False;
    Num := V;
  End;

Begin
  Ok := True;
  ParseDate := 0;
  T := S;
  If T = '' Then Begin Ok := False; Exit; End;
  If (T[1] = '/') Or (T[1] = '.') Or (T[1] = '\') Or ((Length(T) >= 2) And (T[2] = ':')) Then
  Begin
    If DoStat(ToDisk(T), True, St) Then ParseDate := St.MTime Else Ok := False;
    Exit;
  End;
  If T[1] = '@' Then
  Begin
    ParseDate := SToI(Copy(T, 2, 255), Ok);
    Exit;
  End;
  If (LowS(T) = 'now') Or (LowS(T) = 'maintenant') Then Begin ParseDate := NowTime; Exit; End;
  K := 1;
  Y := Num(K, 4);
  If (K <= Length(T)) And (T[K] = '-') Then Inc(K);
  Mo := Num(K, 2);
  If (K <= Length(T)) And (T[K] = '-') Then Inc(K);
  D := Num(K, 2);
  H := 0; Mi := 0; Sc := 0;
  If Ok And (K <= Length(T)) And ((T[K] = ' ') Or (T[K] = 'T') Or (T[K] = 't')) Then
  Begin
    Inc(K);
    H := Num(K, 2);
    If (K <= Length(T)) And (T[K] = ':') Then Begin Inc(K); Mi := Num(K, 2); End;
    If (K <= Length(T)) And (T[K] = ':') Then Begin Inc(K); Sc := Num(K, 2); End;
    If (K <= Length(T)) And (T[K] = '.') Then
      While (K <= Length(T)) And (T[K] <> ' ') And (T[K] <> 'Z') Do Inc(K);
    If (K <= Length(T)) And ((T[K] = 'Z') Or (T[K] = 'z')) Then Inc(K);
  End;
  If K <= Length(T) Then Ok := False;
  If Ok And ((Mo < 1) Or (Mo > 12) Or (D < 1) Or (D > 31) Or (H > 23) Or (Mi > 59) Or (Sc > 60)) Then Ok := False;
  If Not Ok Then
  Begin
    { dernier recours : un fichier existant }
    If DoStat(ToDisk(S), True, St) Then
    Begin
      Ok := True;
      ParseDate := St.MTime;
    End;
    Exit;
  End;
  Ok2 := True;
  ParseDate := MkTime(Y, Mo, D, H, Mi, Sc);
  If Not Ok2 Then Ok := False;
End;

Procedure SetMode(Const M : String);
Begin
  If (Mode <> '') And (Mode <> M) Then
    UsageErr('Vous ne pouvez pas sp'#130'cifier plus d''une des options ' + Q('-Acdtrux') + ', ' + Q('--delete') + ' ou ' + Q('--test-label'));
  Mode := M;
End;

Function FormatCode(Const S : String) : LongInt;
Var T : String;
Begin
  T := LowS(S);
  FormatCode := -1;
  If T = 'v7' Then FormatCode := FM_V7
  Else If T = 'oldgnu' Then FormatCode := FM_OLDGNU
  Else If T = 'gnu' Then FormatCode := FM_GNU
  Else If T = 'ustar' Then FormatCode := FM_USTAR
  Else If (T = 'pax') Or (T = 'posix') Then FormatCode := FM_PAX;
End;

Procedure AddExclude(Const P : String);
Begin
  If P <> '' Then SLAdd(ExcludeL, P);
End;

{ lit un fichier de noms (-T, -X) : une ligne par nom, ou separes par NUL
  (--null) ; '-' : entree standard }
Procedure ReadNameFile(Const FN : String; Var L : TSList; Unq : Boolean);
Var H, N, K : LongInt; S : String; B : Array[0..4095] Of Byte; C : Char; Esc : LongInt;
    LastCR : Boolean;

  Procedure Emit;
  Var T : String; I, V, J : LongInt;
  Begin
    If S = '' Then Exit;
    T := S;
    If Unq And (Pos('\', T) > 0) Then
    Begin
      T := ''; I := 1;
      While I <= Length(S) Do
      Begin
        If (S[I] = '\') And (I < Length(S)) Then
        Begin
          Inc(I);
          Case S[I] Of
            'n' : T := T + #10;
            't' : T := T + #9;
            'r' : T := T + #13;
            'a' : T := T + #7;
            'b' : T := T + #8;
            'f' : T := T + #12;
            'v' : T := T + #11;
            '\' : T := T + '\';
            '0'..'7' :
              Begin
                V := 0; J := 0;
                While (I <= Length(S)) And (J < 3) And (S[I] >= '0') And (S[I] <= '7') Do
                Begin
                  V := V * 8 + Ord(S[I]) - 48; Inc(I); Inc(J);
                End;
                T := T + Chr(V And 255);
                Continue;
              End;
          Else
            T := T + '\' + S[I];
          End;
          Inc(I);
        End
        Else
        Begin
          T := T + S[I];
          Inc(I);
        End;
      End;
    End;
    SLAdd(L, T);
    S := '';
  End;

Begin
  If FN = '-' Then H := 0 Else H := FOpenRead(ToDisk(FN));
  If H < 0 Then
  Begin
    Error(FN + ' : Impossible d''ouvrir : ' + SysErrText);
    Quit(2);
  End;
  S := ''; Esc := 0; LastCR := False;
  Repeat
    N := FRead(H, @B, SizeOf(B));
    For K := 0 To N - 1 Do
    Begin
      C := Chr(B[K]);
      If OptNull Then
      Begin
        If C = #0 Then Emit Else If Length(S) < 255 Then S := S + C;
      End
      Else If (C = #10) Or (C = #13) Then Emit
      Else If Length(S) < 255 Then S := S + C;
    End;
  Until N <= 0;
  Emit;
  If H > 0 Then FClose(H);
  K := Esc;
  If LastCR Then K := 0;
End;

Procedure AddVcs;
Const
  N = 19;
  P : Array[1..N] Of String[16] = ('CVS', 'RCS', 'SCCS', '.git', '.gitignore',
    '.gitattributes', '.gitmodules', '.arch-ids', '{arch}', '=RELEASE-ID',
    '=meta-update', '=update', '.bzr', '.bzrignore', '.bzrtags', '.hg',
    '.hgignore', '.hgtags', '_darcs');
Var K : LongInt;
Begin
  For K := 1 To N Do AddExclude(P[K]);
End;

{ applique une option ; Arg : son argument }
Procedure DoOpt(Const Code, Arg, Shown : String);
Var Ok : Boolean; V : LongInt; S : String;
Begin
  If Length(Code) = 1 Then
  Begin
    Case Code[1] Of
      'A' : SetMode('A');
      'c' : SetMode('c');
      'd' : SetMode('d');
      'r' : SetMode('r');
      't' : SetMode('t');
      'u' : SetMode('u');
      'x' : SetMode('x');
      '?' : OptHelp := True;
      'g' : ListedInc := Arg;
      'G' : OptIncremental := True;
      'n' : OptSeek := True;
      'S' : OptSparse := True;
      'k' : OptKeepOld := True;
      'U' : OptUnlinkFirst := True;
      'W' : OptVerify := True;
      'O' : OptToStdout := True;
      'm' : OptTouch := True;
      'p' : OptSamePerm := True;
      's' : ;
      'M' : UsageErr('les archives multivolumes (' + Q('-M') + ') ne sont pas prises en charge par ce tar');
      'L' : UsageErr('les archives multivolumes (' + Q('-L') + ') ne sont pas prises en charge par ce tar');
      'F' : UsageErr('les archives multivolumes (' + Q('-F') + ') ne sont pas prises en charge par ce tar');
      'B' : ;
      'i' : IgnoreZeros := True;
      'a' : AutoComp := True;
      'j' : Compress := CZ_BZIP2;
      'J' : Compress := CZ_XZ;
      'z' : Compress := CZ_GZIP;
      'Z' : Compress := CZ_COMPRESS;
      'h' : OptDeref := True;
      'P' : OptAbsolute := True;
      'l' : OptCheckLinks := True;
      'R' : OptBlockNum := True;
      'v' : Inc(Verbose);
      'w' : OptInteractive := True;
      'o' : OptOldO := True;
      'b' :
        Begin
          V := SToI(Arg, Ok);
          If Not Ok Or (V < 1) Or (V > 4096) Then UsageErr(Q(Arg) + ' : facteur de blocage invalide');
          BlockFactor := V; RecSize := V * 512;
        End;
      'C' : SLAdd(ArgOps, Arg);
      'f' : Begin ArchName := Arg; ArchGiven := True; End;
      'H' :
        Begin
          V := FormatCode(Arg);
          If V < 0 Then UsageErr(Q(Arg) + ' : format d''archive invalide');
          Format := V;
        End;
      'I' : Begin Compress := CZ_PROG; CompProg := Arg; End;
      'K' : StartFile := Arg;
      'N' :
        Begin
          NewerTime := ParseDate(Arg, Ok);
          If Not Ok Then UsageErr('Date invalide : ' + Q(Arg));
          NewerSet := True; NewerMTimeOnly := False;
        End;
      'T' : SLAdd(ArgOps, Arg);
      'V' : LabelOpt := Arg;
      'X' : ReadNameFile(Arg, ExcludeL, False);
    End;
    { -C et -T sont marques dans ArgOps (V = 1 ou 2) }
    If Code = 'C' Then ArgOps.V^[ArgOps.N - 1] := 1;
    If Code = 'T' Then ArgOps.V^[ArgOps.N - 1] := 2;
    Exit;
  End;
  If Code = 'nop' Then Exit;
  If Code = 'delete' Then SetMode('delete')
  Else If Code = 'testlabel' Then SetMode('testlabel')
  Else If Code = 'showdef' Then SetMode('showdef')
  Else If Code = 'usage' Then OptUsage := True
  Else If Code = 'version' Then OptVersion := True
  Else If Code = 'ignfail' Then OptIgnFail := True
  Else If Code = 'level' Then
  Begin
    IncLevel := SToI(Arg, Ok);
    If Not Ok Then UsageErr(Q(Arg) + ' : niveau incr'#130'mental invalide');
  End
  Else If Code = 'noseek' Then OptNoSeek := True
  Else If Code = 'occur' Then
  Begin
    If Arg = '' Then Occurrence := 1
    Else
    Begin
      Occurrence := SToI(Arg, Ok);
      If Not Ok Or (Occurrence < 1) Then UsageErr(Q(Arg) + ' : nombre d''occurrences invalide');
    End;
  End
  Else If Code = 'restrict' Then OptRestrict := True
  Else If Code = 'sparsever' Then OptSparse := True
  Else If Code = 'nosparse' Then OptSparse := False
  Else If Code = 'keepnewer' Then OptKeepNewer := True
  Else If Code = 'nooverdir' Then OptNoOverDir := True
  Else If Code = 'overdir' Then OptNoOverDir := False
  Else If Code = 'onetop' Then Begin OptOneTop := True; OneTopDir := Arg; End
  Else If Code = 'overwrite' Then OptOverwrite := True
  Else If Code = 'nooverwrite' Then OptOverwrite := False
  Else If Code = 'nokeepold' Then OptKeepOld := False
  Else If Code = 'recunlink' Then OptRecUnlink := True
  Else If Code = 'removefiles' Then OptRemoveFiles := True
  Else If Code = 'noremove' Then OptRemoveFiles := False
  Else If Code = 'skipold' Then OptSkipOld := True
  Else If Code = 'ignorecmd' Then OptIgnCmdErr := True
  Else If Code = 'noignorecmd' Then OptIgnCmdErr := False
  Else If Code = 'tocmd' Then ToCommand := Arg
  Else If Code = 'noO' Then OptToStdout := False
  Else If Code = 'group' Then
  Begin
    S := Arg; GroupIdOpt := -1;
    V := Pos(':', S);
    If V > 0 Then
    Begin
      GroupIdOpt := SToI(Copy(S, V + 1, 255), Ok);
      S := Copy(S, 1, V - 1);
    End
    Else If (S <> '') And (S[1] >= '0') And (S[1] <= '9') Then
    Begin
      GroupIdOpt := SToI(S, Ok);
      If Ok Then S := GroupName(GroupIdOpt);
    End;
    If S <> '' Then If S[1] = '+' Then Delete(S, 1, 1);
    GroupNameOpt := S;
    If GroupIdOpt < 0 Then GroupIdOpt := GroupId(S);
    If GroupIdOpt < 0 Then GroupIdOpt := 0;
    If GroupNameOpt = '' Then GroupNameOpt := '-';
  End
  Else If Code = 'owner' Then
  Begin
    S := Arg; OwnerId := -1;
    V := Pos(':', S);
    If V > 0 Then
    Begin
      OwnerId := SToI(Copy(S, V + 1, 255), Ok);
      S := Copy(S, 1, V - 1);
    End
    Else If (S <> '') And (S[1] >= '0') And (S[1] <= '9') Then
    Begin
      OwnerId := SToI(S, Ok);
      If Ok Then S := UserName(OwnerId);
    End;
    If S <> '' Then If S[1] = '+' Then Delete(S, 1, 1);
    OwnerName := S;
    If OwnerId < 0 Then OwnerId := UserId(S);
    If OwnerId < 0 Then OwnerId := 0;
    If OwnerName = '' Then OwnerName := '-';
  End
  Else If Code = 'groupmap' Then ReadNameFile(Arg, GroupMapL, False)
  Else If Code = 'ownermap' Then ReadNameFile(Arg, OwnerMapL, False)
  Else If Code = 'mode' Then ModeSpec := Arg
  Else If Code = 'mtime' Then
  Begin
    MTimeOpt := ParseDate(Arg, Ok);
    If Not Ok Then UsageErr('Date invalide : ' + Q(Arg));
    MTimeSet := True;
  End
  Else If Code = 'clamp' Then OptClamp := True
  Else If Code = 'nosameowner' Then OptNoSameOwner := True
  Else If Code = 'sameowner' Then OptSameOwner := True
  Else If Code = 'nosameperm' Then OptNoSamePerm := True
  Else If Code = 'numeric' Then OptNumeric := True
  Else If Code = 'preserve' Then OptSamePerm := True
  Else If Code = 'sort' Then
  Begin
    S := LowS(Arg);
    If S = 'none' Then SortOrder := 0
    Else If S = 'name' Then SortOrder := 1
    Else If S = 'inode' Then SortOrder := 2
    Else UsageErr(Q(Arg) + ' : argument invalide pour ' + Q('--sort') + ' (none, name, inode)');
  End
  Else If Code = 'volno' Then VolnoFile := Arg
  Else If Code = 'recsize' Then
  Begin
    V := ParseSize(Arg, 1, Ok);
    If Not Ok Or (V < 512) Or (V Mod 512 <> 0) Then UsageErr(Q(Arg) + ' : taille d''enregistrement invalide (multiple de 512)');
    RecSize := V; BlockFactor := V Div 512;
  End
  Else If Code = 'oldarc' Then Format := FM_V7
  Else If Code = 'paxopt' Then
  Begin
    If StartsWith(Arg, 'exthdr.name=') Then PaxExtName := Copy(Arg, 13, 255);
    If Format = FM_DEFAULT Then Format := FM_PAX;
  End
  Else If Code = 'posix' Then Format := FM_PAX
  Else If Code = 'lzip' Then Compress := CZ_LZIP
  Else If Code = 'lzma' Then Compress := CZ_LZMA
  Else If Code = 'lzop' Then Compress := CZ_LZOP
  Else If Code = 'zstd' Then Compress := CZ_ZSTD
  Else If Code = 'noauto' Then Begin AutoComp := False; NoAutoComp := True; End
  Else If Code = 'addfile' Then SLAdd(ArgOps, Arg)
  Else If Code = 'backup' Then
  Begin
    S := LowS(Arg);
    If S = '' Then S := LowS(GetEnvS('VERSION_CONTROL'));
    If (S = '') Or (S = 'existing') Or (S = 'nil') Then BackupMode := 3
    Else If (S = 'numbered') Or (S = 't') Then BackupMode := 2
    Else If (S = 'simple') Or (S = 'never') Then BackupMode := 1
    Else If (S = 'none') Or (S = 'off') Then BackupMode := 0
    Else UsageErr(Q(Arg) + ' : type de sauvegarde invalide');
  End
  Else If Code = 'suffix' Then Begin BackupSuffix := Arg; If BackupMode = 0 Then BackupMode := 1; End
  Else If Code = 'exclude' Then AddExclude(Arg)
  Else If Code = 'exbackups' Then
  Begin
    AddExclude('.#*'); AddExclude('*~'); AddExclude('#*#');
  End
  Else If Code = 'excaches' Then ExCaches := 1
  Else If Code = 'excachesunder' Then ExCaches := 2
  Else If Code = 'excachesall' Then ExCaches := 3
  Else If Code = 'exignore' Then SLAdd(ExIgnoreL, Arg)
  Else If Code = 'exignorerec' Then
  Begin
    SLAdd(ExIgnoreL, Arg);
    ExIgnoreL.V^[ExIgnoreL.N - 1] := 1;
  End
  Else If Code = 'extag' Then SLAdd(ExcludeTagL, Arg)
  Else If Code = 'extagunder' Then
  Begin
    SLAdd(ExcludeTagL, Arg);
    ExcludeTagL.V^[ExcludeTagL.N - 1] := 1;
  End
  Else If Code = 'extagall' Then
  Begin
    SLAdd(ExcludeTagL, Arg);
    ExcludeTagL.V^[ExcludeTagL.N - 1] := 2;
  End
  Else If Code = 'exvcs' Then AddVcs
  Else If Code = 'exvcsign' Then
  Begin
    ExVcsIgn := True;
    SLAdd(ExIgnoreL, '.cvsignore');
    SLAdd(ExIgnoreL, '.gitignore'); ExIgnoreL.V^[ExIgnoreL.N - 1] := 1;
    SLAdd(ExIgnoreL, '.bzrignore'); ExIgnoreL.V^[ExIgnoreL.N - 1] := 1;
    SLAdd(ExIgnoreL, '.hgignore'); ExIgnoreL.V^[ExIgnoreL.N - 1] := 1;
  End
  Else If Code = 'hardderef' Then OptHardDeref := True
  Else If Code = 'noh' Then OptDeref := False
  Else If Code = 'newermtime' Then
  Begin
    NewerTime := ParseDate(Arg, Ok);
    If Not Ok Then UsageErr('Date invalide : ' + Q(Arg));
    NewerSet := True; NewerMTimeOnly := True;
  End
  Else If Code = 'nonull' Then OptNull := False
  Else If Code = 'null' Then OptNull := True
  Else If Code = 'norec' Then OptRecursion := False
  Else If Code = 'rec' Then OptRecursion := True
  Else If Code = 'nounquote' Then OptUnquote := False
  Else If Code = 'unquote' Then OptUnquote := True
  Else If Code = 'verbatim' Then OptVerbatim := True
  Else If Code = 'noverbatim' Then OptVerbatim := False
  Else If Code = 'onefs' Then OptOneFS := True
  Else If Code = 'noP' Then OptAbsolute := False
  Else If Code = 'strip' Then
  Begin
    StripComp := SToI(Arg, Ok);
    If Not Ok Or (StripComp < 0) Then UsageErr(Q(Arg) + ' : nombre de composants invalide');
  End
  Else If Code = 'xform' Then SLAdd(XformL, Arg)
  Else If Code = 'anchored' Then OptAnchored := 1
  Else If Code = 'noanchored' Then OptAnchored := 0
  Else If Code = 'igncase' Then OptIgnCase := 1
  Else If Code = 'noigncase' Then OptIgnCase := 0
  Else If Code = 'wild' Then OptWild := 1
  Else If Code = 'nowild' Then OptWild := 0
  Else If Code = 'wildslash' Then OptWildSlash := 1
  Else If Code = 'nowildslash' Then OptWildSlash := 0
  Else If Code = 'checkpoint' Then
  Begin
    If Arg = '' Then CkEvery := 10
    Else
    Begin
      CkEvery := SToI(Arg, Ok);
      If Not Ok Or (CkEvery < 1) Then UsageErr(Q(Arg) + ' : valeur de point de contr'#147'le invalide');
    End;
  End
  Else If Code = 'ckaction' Then
  Begin
    SLAdd(CkActions, Arg);
    If CkEvery = 0 Then CkEvery := 10;
  End
  Else If Code = 'fulltime' Then OptFullTime := True
  Else If Code = 'nofulltime' Then OptFullTime := False
  Else If Code = 'indexfile' Then IndexFile := Arg
  Else If Code = 'quoting' Then QuotingLiteral := (LowS(Arg) = 'literal') Or (LowS(Arg) = 'shell')
  Else If Code = 'showxf' Then OptShowXf := True
  Else If Code = 'totals' Then OptTotals := True
  Else If Code = 'nototals' Then OptTotals := False
  Else If Code = 'utc' Then OptUtc := True
  Else If Code = 'noutc' Then OptUtc := False
  Else If Code = 'noR' Then OptBlockNum := False
  Else If Code = 'nov' Then Verbose := 0
  Else If Code = 'now' Then OptInteractive := False
  Else If Code = 'noignzero' Then IgnoreZeros := False
  Else If Code = 'warning' Then
  Begin
    S := LowS(Arg);
    If S = 'none' Then WarnAllOff := True
    Else If S = 'all' Then Begin WarnAllOff := False; SLFree(WarnOff); End
    Else If StartsWith(S, 'no-') Then SLAdd(WarnOff, Copy(S, 4, 255));
  End
  Else UsageErr('option interne inconnue ' + Q(Shown));
End;

{ option longue : nom exact ou abreviation sans ambiguite }
Procedure LongOption(Const A : String; Var I : LongInt);
Var Nm, Arg, E, Code, Hit : String; P, K, Kind, NHit, Exact : LongInt; HasArg : Boolean;

  Procedure Split(Const E : String; Var N : String; Var Kd : LongInt; Var C : String);
  Var P1, P2 : LongInt;
  Begin
    P1 := Pos(':', E);
    N := Copy(E, 1, P1 - 1);
    Kd := Ord(E[P1 + 1]) - 48;
    P2 := P1 + 2;
    C := Copy(E, P2 + 1, 255);
  End;

Begin
  Nm := Copy(A, 3, 255);
  HasArg := False; Arg := '';
  P := Pos('=', Nm);
  If P > 0 Then
  Begin
    Arg := Copy(Nm, P + 1, 255);
    Nm := Copy(Nm, 1, P - 1);
    HasArg := True;
  End;
  NHit := 0; Exact := 0; Hit := '';
  For K := 1 To NLong Do
  Begin
    Split(LongOpt[K], E, Kind, Code);
    If E = Nm Then Begin Exact := K; Break; End;
    If StartsWith(E, Nm) And (Nm <> '') Then
    Begin
      { deux noms pour le meme code ne sont pas ambigus }
      If (NHit = 0) Or (Code <> Hit) Then Inc(NHit);
      Hit := Code;
      If NHit = 1 Then Exact := -K;
    End;
  End;
  If (Exact <= 0) And (NHit > 1) Then
  Begin
    { liste des possibilites, comme GNU tar }
    Arg := ''; Hit := '';
    For K := 1 To NLong Do
    Begin
      Split(LongOpt[K], E, Kind, Code);
      If StartsWith(E, Nm) And (Code <> Hit) And (Length(Arg) + Length(E) < 180) Then
      Begin
        Arg := Arg + ' ' + Q('--' + E);
        Hit := Code;
      End;
    End;
    UsageErr('l''option ' + Q('--' + Nm) + ' est ambigu'#137' ; possibilit'#130's :' + Arg);
  End;
  If Exact = 0 Then UsageErr('option non reconnue ' + Q('--' + Nm));
  If Exact < 0 Then Exact := -Exact;
  Split(LongOpt[Exact], E, Kind, Code);
  If (Kind = 0) And HasArg Then UsageErr('l''option ' + Q('--' + E) + ' ne prend pas d''argument');
  If (Kind = 1) And Not HasArg Then
  Begin
    If I >= ParamCount Then UsageErr('l''option ' + Q('--' + E) + ' requiert un argument');
    Inc(I);
    Arg := ParamStr(I);
  End;
  DoOpt(Code, Arg, '--' + E);
End;

Function ShortNeedsArg(C : Char) : Boolean;
Begin
  ShortNeedsArg := Pos(C, ShortArg) > 0;
End;

Procedure ParseArgs;
Var I, K, NextArg : LongInt; A, Arg : String; C : Char; EndOpts : Boolean;
Begin
  I := 1; EndOpts := False;
  { style traditionnel : premier argument sans tiret = lettres groupees }
  If ParamCount >= 1 Then
  Begin
    A := ParamStr(1);
    If (A <> '') And (A[1] <> '-') Then
    Begin
      NextArg := 2;
      For K := 1 To Length(A) Do
      Begin
        C := A[K];
        If Pos(C, ShortAll) = 0 Then
          UsageErr('option invalide -- ' + Q(C));
        Arg := '';
        If ShortNeedsArg(C) Then
        Begin
          If NextArg > ParamCount Then UsageErr('l''option requiert un argument -- ' + Q(C));
          Arg := ParamStr(NextArg);
          Inc(NextArg);
        End;
        DoOpt(C, Arg, '-' + C);
      End;
      { les arguments consommes sont sautes }
      I := NextArg;
    End;
  End;
  While I <= ParamCount Do
  Begin
    A := ParamStr(I);
    If EndOpts Or (A = '') Or (A = '-') Or (A[1] <> '-') Then
    Begin
      SLAdd(ArgOps, A);
      Inc(I);
      Continue;
    End;
    If A = '--' Then
    Begin
      EndOpts := True;
      Inc(I);
      Continue;
    End;
    If (Length(A) > 2) And (A[2] = '-') Then
    Begin
      LongOption(A, I);
      Inc(I);
      Continue;
    End;
    { options courtes groupees : -cvf a.tar, -f-, -C/tmp }
    K := 2;
    While K <= Length(A) Do
    Begin
      C := A[K];
      If Pos(C, ShortAll) = 0 Then UsageErr('option invalide -- ' + Q(C));
      If ShortNeedsArg(C) Then
      Begin
        If K < Length(A) Then Arg := Copy(A, K + 1, 255)
        Else
        Begin
          If I >= ParamCount Then UsageErr('l''option requiert un argument -- ' + Q(C));
          Inc(I);
          Arg := ParamStr(I);
        End;
        DoOpt(C, Arg, '-' + C);
        Break;
      End;
      DoOpt(C, '', '-' + C);
      Inc(K);
    End;
    Inc(I);
  End;
End;

{ --------------------------------------------------------------------
  Jokers (*, ?, [...]) a la maniere de fnmatch
  -------------------------------------------------------------------- }

Function CharEq(A, B : Char; ICase : Boolean) : Boolean;
Begin
  If ICase Then
  Begin
    If (A >= 'A') And (A <= 'Z') Then A := Chr(Ord(A) + 32);
    If (B >= 'A') And (B <= 'Z') Then B := Chr(Ord(B) + 32);
  End;
  CharEq := A = B;
End;

Function WildMatch(Const P, S : String; PI, SI : LongInt; ICase, Slash : Boolean) : Boolean;
Var C : Char; Neg, Ok : Boolean; Lo, Hi : Char; K : LongInt;
Begin
  WildMatch := False;
  While PI <= Length(P) Do
  Begin
    C := P[PI];
    If C = '*' Then
    Begin
      While (PI <= Length(P)) And (P[PI] = '*') Do Inc(PI);
      If PI > Length(P) Then
      Begin
        If Slash Then WildMatch := True
        Else
        Begin
          For K := SI To Length(S) Do If S[K] = '/' Then Exit;
          WildMatch := True;
        End;
        Exit;
      End;
      While SI <= Length(S) + 1 Do
      Begin
        If WildMatch(P, S, PI, SI, ICase, Slash) Then Begin WildMatch := True; Exit; End;
        If SI > Length(S) Then Exit;
        If Not Slash And (S[SI] = '/') Then Exit;
        Inc(SI);
      End;
      Exit;
    End;
    If SI > Length(S) Then Exit;
    If C = '?' Then
    Begin
      If Not Slash And (S[SI] = '/') Then Exit;
      Inc(PI); Inc(SI);
      Continue;
    End;
    If (C = '[') And (Pos(']', Copy(P, PI + 2, 255)) > 0) Then
    Begin
      Inc(PI);
      Neg := False;
      If (P[PI] = '!') Or (P[PI] = '^') Then Begin Neg := True; Inc(PI); End;
      Ok := False;
      K := 0;
      Repeat
        Lo := P[PI];
        If (Lo = '\') And (PI < Length(P)) Then Begin Inc(PI); Lo := P[PI]; End;
        Hi := Lo;
        If (PI + 2 <= Length(P)) And (P[PI + 1] = '-') And (P[PI + 2] <> ']') Then
        Begin
          Hi := P[PI + 2];
          Inc(PI, 2);
        End;
        If ICase Then
        Begin
          If ((S[SI] >= Lo) And (S[SI] <= Hi)) Or
             ((UpCase(S[SI]) >= Lo) And (UpCase(S[SI]) <= Hi)) Or
             ((LowS(S[SI])[1] >= Lo) And (LowS(S[SI])[1] <= Hi)) Then Ok := True;
        End
        Else If (S[SI] >= Lo) And (S[SI] <= Hi) Then Ok := True;
        Inc(PI);
        Inc(K);
      Until (PI > Length(P)) Or (P[PI] = ']');
      Inc(PI);
      If Ok = Neg Then Exit;
      If Not Slash And (S[SI] = '/') Then Exit;
      Inc(SI);
      Continue;
    End;
    If (C = '\') And (PI < Length(P)) Then
    Begin
      Inc(PI);
      C := P[PI];
    End;
    If Not CharEq(C, S[SI], ICase) Then Exit;
    Inc(PI); Inc(SI);
  End;
  WildMatch := SI > Length(S);
End;

Function HasWild(Const S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0) Or (Pos('[', S) > 0);
End;

Function StrEqI(Const A, B : String; ICase : Boolean) : Boolean;
Begin
  If ICase Then StrEqI := LowS(A) = LowS(B) Else StrEqI := A = B;
End;

{ un motif correspond-il au nom ou a un de ses repertoires de tete ? }
Function MatchLead(Const P, N : String; Wild, ICase, Slash : Boolean) : Boolean;
Var K : LongInt;
Begin
  MatchLead := True;
  If Wild Then
  Begin
    If WildMatch(P, N, 1, 1, ICase, Slash) Then Exit;
  End
  Else If StrEqI(P, N, ICase) Then Exit;
  For K := Length(N) DownTo 1 Do
    If N[K] = '/' Then
    Begin
      If Wild Then
      Begin
        If WildMatch(P, Copy(N, 1, K - 1), 1, 1, ICase, Slash) Then Exit;
      End
      Else If StrEqI(P, Copy(N, 1, K - 1), ICase) Then Exit;
    End;
  MatchLead := False;
End;

{ exclusion (--exclude, -X, --exclude-vcs...) : par defaut sans ancrage,
  jokers actifs et '*' qui traverse les '/' }
Function ExcludedBy(Var L : TSList; Const Name : String) : Boolean;
Var K, J : LongInt; P, N : String; Wild, ICase, Slash, Anch : Boolean;
Begin
  ExcludedBy := False;
  If L.N = 0 Then Exit;
  N := NormName(Name);
  Wild := OptWild <> 0;
  ICase := OptIgnCase = 1;
  Slash := OptWildSlash <> 0;
  Anch := OptAnchored = 1;
  For K := 0 To L.N - 1 Do
  Begin
    P := NormName(SLGet(L, K));
    If P = '' Then Continue;
    If MatchLead(P, N, Wild And HasWild(P), ICase, Slash) Then
    Begin
      ExcludedBy := True;
      Exit;
    End;
    If Not Anch Then
      For J := 1 To Length(N) Do
        If N[J] = '/' Then
          If MatchLead(P, Copy(N, J + 1, 255), Wild And HasWild(P), ICase, Slash) Then
          Begin
            ExcludedBy := True;
            Exit;
          End;
  End;
End;

{ --------------------------------------------------------------------
  Expressions rationnelles (--transform s/regexp/remplacement/drapeaux)
  Petit moteur a retour arriere : compilation en instructions
  (caractere, point, classe, branchement, saut, capture, debut, fin,
  reference arriere), expressions de base (BRE) ou etendues (ERE, x).
  -------------------------------------------------------------------- }

Const
  RX_CHAR = 1; RX_ANY = 2; RX_CLASS = 3; RX_SPLIT = 4; RX_JMP = 5;
  RX_SAVE = 6; RX_BOL = 7; RX_EOL = 8; RX_MATCH = 9; RX_BREF = 10;
  RxMaxIns = 1200;
  RxMaxCls = 64;

Type
  TRxIns = Record
    Op, A, B : LongInt;
  End;
  TRxCls = Array[0..31] Of Byte;
  TRx = Record
    N, NCls, NGrp : LongInt;
    Ins : Array[0..RxMaxIns - 1] Of TRxIns;
    Cls : Array[0..RxMaxCls - 1] Of TRxCls;
    ICase, Ok : Boolean;
  End;
  PRx = ^TRx;

Var
  RxCap : Array[0..19] Of LongInt;
  RxDepth : LongInt;

Procedure RxEmit(Var R : TRx; Op, A, B : LongInt);
Begin
  If R.N >= RxMaxIns Then Begin R.Ok := False; Exit; End;
  R.Ins[R.N].Op := Op; R.Ins[R.N].A := A; R.Ins[R.N].B := B;
  Inc(R.N);
End;

Procedure RxInsert(Var R : TRx; At, Op, A, B : LongInt);
Var K : LongInt;
Begin
  If R.N >= RxMaxIns Then Begin R.Ok := False; Exit; End;
  For K := R.N DownTo At + 1 Do R.Ins[K] := R.Ins[K - 1];
  Inc(R.N);
  { les adresses posterieures se decalent }
  { avant At : une cible egale a At designe la nouvelle instruction }
  For K := 0 To R.N - 1 Do
    If (K <> At) And ((R.Ins[K].Op = RX_SPLIT) Or (R.Ins[K].Op = RX_JMP)) Then
    Begin
      If (R.Ins[K].A > At) Or ((K > At) And (R.Ins[K].A = At)) Then Inc(R.Ins[K].A);
      If R.Ins[K].Op = RX_SPLIT Then
        If (R.Ins[K].B > At) Or ((K > At) And (R.Ins[K].B = At)) Then Inc(R.Ins[K].B);
    End;
  R.Ins[At].Op := Op; R.Ins[At].A := A; R.Ins[At].B := B;
End;

Procedure ClsSet(Var C : TRxCls; B : LongInt);
Begin
  C[B Shr 3] := C[B Shr 3] Or (1 Shl (B And 7));
End;

Function ClsHas(Var C : TRxCls; B : LongInt) : Boolean;
Begin
  ClsHas := (C[B Shr 3] And (1 Shl (B And 7))) <> 0;
End;

Var
  RcR : PRx;
  RcP : String;
  RcI : LongInt;
  RcExt, RcICase : Boolean;

Procedure RcAlt; Forward;


{ copie des instructions [S, E) a la fin (repetitions n a m fois) }
Procedure RcDup(S, E : LongInt);
Var K, D : LongInt;
Begin
  D := RcR^.N - S;
  For K := S To E - 1 Do
  Begin
    RxEmit(RcR^, RcR^.Ins[K].Op, RcR^.Ins[K].A, RcR^.Ins[K].B);
    If (RcR^.Ins[K].Op = RX_SPLIT) Or (RcR^.Ins[K].Op = RX_JMP) Then
    Begin
      RcR^.Ins[RcR^.N - 1].A := RcR^.Ins[K].A + D;
      If RcR^.Ins[K].Op = RX_SPLIT Then RcR^.Ins[RcR^.N - 1].B := RcR^.Ins[K].B + D;
    End;
  End;
End;

Procedure RcAtom(Var AStart : LongInt; Var Ok : Boolean);
Var C : Char; G, K, Lo, Hi : LongInt; Neg : Boolean; Cl : TRxCls; Nm : String;
Begin
  Ok := True;
  AStart := RcR^.N;
  C := RcP[RcI];
  If (RcExt And (C = '(')) Or (Not RcExt And (C = '\') And (RcI < Length(RcP)) And (RcP[RcI + 1] = '(')) Then
  Begin
    If RcExt Then Inc(RcI) Else Inc(RcI, 2);
    Inc(RcR^.NGrp);
    G := RcR^.NGrp;
    RxEmit(RcR^, RX_SAVE, G * 2, 0);
    RcAlt;
    If RcExt And (RcI <= Length(RcP)) And (RcP[RcI] = ')') Then Inc(RcI)
    Else If Not RcExt And (RcI < Length(RcP)) And (RcP[RcI] = '\') And (RcP[RcI + 1] = ')') Then Inc(RcI, 2)
    Else RcR^.Ok := False;
    RxEmit(RcR^, RX_SAVE, G * 2 + 1, 0);
    Exit;
  End;
  If C = '.' Then Begin RxEmit(RcR^, RX_ANY, 0, 0); Inc(RcI); Exit; End;
  If C = '^' Then Begin RxEmit(RcR^, RX_BOL, 0, 0); Inc(RcI); Exit; End;
  If (C = '$') And ((RcI = Length(RcP)) Or (RcExt And (RcP[RcI + 1] = ')')) Or (RcExt And (RcP[RcI + 1] = '|'))
     Or (Not RcExt And (RcP[RcI + 1] = '\') And (RcI + 1 < Length(RcP)) And ((RcP[RcI + 2] = ')') Or (RcP[RcI + 2] = '|')))) Then
  Begin
    RxEmit(RcR^, RX_EOL, 0, 0); Inc(RcI); Exit;
  End;
  If C = '[' Then
  Begin
    FillChar(Cl, SizeOf(Cl), 0);
    Inc(RcI);
    Neg := False;
    If (RcI <= Length(RcP)) And (RcP[RcI] = '^') Then Begin Neg := True; Inc(RcI); End;
    K := 0;
    While (RcI <= Length(RcP)) And ((RcP[RcI] <> ']') Or (K = 0)) Do
    Begin
      If (RcP[RcI] = '[') And (RcI < Length(RcP)) And (RcP[RcI + 1] = ':') Then
      Begin
        Nm := '';
        Inc(RcI, 2);
        While (RcI <= Length(RcP)) And (RcP[RcI] <> ':') Do Begin Nm := Nm + RcP[RcI]; Inc(RcI); End;
        Inc(RcI, 2);
        For G := 0 To 255 Do
          If ((Nm = 'alpha') And (Chr(G) In ['A'..'Z', 'a'..'z'])) Or
             ((Nm = 'digit') And (Chr(G) In ['0'..'9'])) Or
             ((Nm = 'alnum') And (Chr(G) In ['A'..'Z', 'a'..'z', '0'..'9'])) Or
             ((Nm = 'upper') And (Chr(G) In ['A'..'Z'])) Or
             ((Nm = 'lower') And (Chr(G) In ['a'..'z'])) Or
             ((Nm = 'space') And (Chr(G) In [' ', #9, #10, #11, #12, #13])) Or
             ((Nm = 'punct') And (G > 32) And (G < 127) And Not (Chr(G) In ['A'..'Z', 'a'..'z', '0'..'9'])) Or
             ((Nm = 'xdigit') And (Chr(G) In ['0'..'9', 'A'..'F', 'a'..'f'])) Then ClsSet(Cl, G);
        Inc(K);
        Continue;
      End;
      Lo := Ord(RcP[RcI]);
      Hi := Lo;
      If (RcI + 2 <= Length(RcP)) And (RcP[RcI + 1] = '-') And (RcP[RcI + 2] <> ']') Then
      Begin
        Hi := Ord(RcP[RcI + 2]);
        Inc(RcI, 2);
      End;
      For G := Lo To Hi Do
      Begin
        ClsSet(Cl, G);
        If RcICase Then
        Begin
          If (G >= 65) And (G <= 90) Then ClsSet(Cl, G + 32);
          If (G >= 97) And (G <= 122) Then ClsSet(Cl, G - 32);
        End;
      End;
      Inc(RcI);
      Inc(K);
    End;
    Inc(RcI);
    If Neg Then For G := 0 To 31 Do Cl[G] := Not Cl[G];
    If RcR^.NCls >= RxMaxCls Then Begin RcR^.Ok := False; Exit; End;
    RcR^.Cls[RcR^.NCls] := Cl;
    RxEmit(RcR^, RX_CLASS, RcR^.NCls, 0);
    Inc(RcR^.NCls);
    Exit;
  End;
  If (C = '\') And (RcI < Length(RcP)) Then
  Begin
    Inc(RcI);
    C := RcP[RcI];
    Inc(RcI);
    If (C >= '1') And (C <= '9') Then Begin RxEmit(RcR^, RX_BREF, Ord(C) - 48, 0); Exit; End;
    If C = 'n' Then C := #10 Else If C = 't' Then C := #9;
    If C = 'w' Then
    Begin
      FillChar(Cl, SizeOf(Cl), 0);
      For G := 0 To 255 Do If Chr(G) In ['A'..'Z', 'a'..'z', '0'..'9', '_'] Then ClsSet(Cl, G);
      RcR^.Cls[RcR^.NCls] := Cl; RxEmit(RcR^, RX_CLASS, RcR^.NCls, 0); Inc(RcR^.NCls);
      Exit;
    End;
    RxEmit(RcR^, RX_CHAR, Ord(C), 0);
    Exit;
  End;
  RxEmit(RcR^, RX_CHAR, Ord(C), 0);
  Inc(RcI);
End;

Procedure RcPiece;
Var S, E, Mn, Mx, K, L, Ok2 : LongInt; Ok : Boolean; C : Char; Q : String;
    IsStar, IsPlus, IsQ, IsBrace : Boolean;
Begin
  RcAtom(S, Ok);
  While (RcI <= Length(RcP)) And RcR^.Ok Do
  Begin
    C := RcP[RcI];
    IsStar := C = '*';
    IsPlus := (RcExt And (C = '+')) Or (Not RcExt And (C = '\') And (RcI < Length(RcP)) And (RcP[RcI + 1] = '+'));
    IsQ := (RcExt And (C = '?')) Or (Not RcExt And (C = '\') And (RcI < Length(RcP)) And (RcP[RcI + 1] = '?'));
    IsBrace := (RcExt And (C = '{')) Or (Not RcExt And (C = '\') And (RcI < Length(RcP)) And (RcP[RcI + 1] = '{'));
    If Not (IsStar Or IsPlus Or IsQ Or IsBrace) Then Exit;
    E := RcR^.N;
    If IsStar Then
    Begin
      Inc(RcI);
      { L1: SPLIT L2, L3 ; L2: atome ; JMP L1 ; L3: }
      RxInsert(RcR^, S, RX_SPLIT, S + 1, 0);
      RxEmit(RcR^, RX_JMP, S, 0);
      RcR^.Ins[S].B := RcR^.N;
    End
    Else If IsPlus Then
    Begin
      If RcExt Then Inc(RcI) Else Inc(RcI, 2);
      RxEmit(RcR^, RX_SPLIT, S, RcR^.N + 1);
    End
    Else If IsQ Then
    Begin
      If RcExt Then Inc(RcI) Else Inc(RcI, 2);
      RxInsert(RcR^, S, RX_SPLIT, S + 1, 0);
      RcR^.Ins[S].B := RcR^.N;
    End
    Else
    Begin
      If RcExt Then Inc(RcI) Else Inc(RcI, 2);
      Q := '';
      While (RcI <= Length(RcP)) And (RcP[RcI] <> '}') And (RcP[RcI] <> '\') Do Begin Q := Q + RcP[RcI]; Inc(RcI); End;
      If RcExt Then Inc(RcI) Else Inc(RcI, 2);
      K := Pos(',', Q);
      If K = 0 Then Begin Mn := SToI(Q, Ok); Mx := Mn; End
      Else
      Begin
        Mn := SToI(Copy(Q, 1, K - 1), Ok);
        If K = Length(Q) Then Mx := -1 Else Mx := SToI(Copy(Q, K + 1, 255), Ok);
      End;
      If Mn > 50 Then Mn := 50;
      If Mx > 50 Then Mx := 50;
      { atome deja la une fois : Mn - 1 copies, puis les facultatives }
      If Mn = 0 Then
      Begin
        { comme ? (puis * si illimite) }
        If Mx < 0 Then
        Begin
          RxInsert(RcR^, S, RX_SPLIT, S + 1, 0);
          RxEmit(RcR^, RX_JMP, S, 0);
          RcR^.Ins[S].B := RcR^.N;
        End
        Else
        Begin
          RxInsert(RcR^, S, RX_SPLIT, S + 1, 0);
          RcR^.Ins[S].B := RcR^.N;
          E := RcR^.N;
          For L := 2 To Mx Do
          Begin
            Ok2 := RcR^.N;
            RxEmit(RcR^, RX_SPLIT, RcR^.N + 1, 0);
            RcDup(S + 1, E);
            RcR^.Ins[Ok2].B := RcR^.N;
          End;
        End;
      End
      Else
      Begin
        For L := 2 To Mn Do RcDup(S, E);
        If Mx < 0 Then RxEmit(RcR^, RX_SPLIT, RcR^.N - (E - S), RcR^.N + 1)
        Else
          For L := Mn + 1 To Mx Do
          Begin
            Ok2 := RcR^.N;
            RxEmit(RcR^, RX_SPLIT, RcR^.N + 1, 0);
            RcDup(S, E);
            RcR^.Ins[Ok2].B := RcR^.N;
          End;
      End;
    End;
  End;
End;

Function RcAtAltEnd : Boolean;
Begin
  RcAtAltEnd := (RcI > Length(RcP)) Or
    (RcExt And ((RcP[RcI] = '|') Or (RcP[RcI] = ')'))) Or
    (Not RcExt And (RcP[RcI] = '\') And (RcI < Length(RcP)) And ((RcP[RcI + 1] = '|') Or (RcP[RcI + 1] = ')')));
End;

Procedure RcAlt;
Var S, J : LongInt;
Begin
  S := RcR^.N;
  While Not RcAtAltEnd And RcR^.Ok Do RcPiece;
  If (RcI <= Length(RcP)) And ((RcExt And (RcP[RcI] = '|')) Or (Not RcExt And (RcP[RcI] = '\') And (RcP[RcI + 1] = '|'))) Then
  Begin
    If RcExt Then Inc(RcI) Else Inc(RcI, 2);
    { SPLIT S+1, L2 ; branche 1 ; JMP fin ; L2: branche 2 }
    RxInsert(RcR^, S, RX_SPLIT, S + 1, 0);
    J := RcR^.N;
    RxEmit(RcR^, RX_JMP, 0, 0);
    RcR^.Ins[S].B := RcR^.N;
    RcAlt;
    RcR^.Ins[J].A := RcR^.N;
  End;
End;

{ compile P ; Ext : ERE }
Procedure RxCompile(Var R : TRx; Const P : String; Ext, ICase : Boolean);
Begin
  RcR := @R; RcP := P; RcExt := Ext; RcICase := ICase;
  R.N := 0; R.NCls := 0; R.NGrp := 0; R.Ok := True; R.ICase := ICase;
  RcI := 1;
  RxEmit(R, RX_SAVE, 0, 0);
  RcAlt;
  If RcI <= Length(P) Then R.Ok := False;
  RxEmit(R, RX_SAVE, 1, 0);
  RxEmit(R, RX_MATCH, 0, 0);
End;

Function RxRun(Var R : TRx; Const S : String; PC, SP : LongInt) : Boolean;
Var Old, K, L : LongInt; C : Char;
Begin
  RxRun := False;
  Inc(RxDepth);
  If RxDepth > 4000 Then Begin Dec(RxDepth); Exit; End;
  While True Do
  Begin
    Case R.Ins[PC].Op Of
      RX_MATCH : Begin RxRun := True; Break; End;
      RX_CHAR :
        Begin
          If SP > Length(S) Then Break;
          If Not CharEq(Chr(R.Ins[PC].A), S[SP], R.ICase) Then Break;
          Inc(SP); Inc(PC);
        End;
      RX_ANY :
        Begin
          If SP > Length(S) Then Break;
          Inc(SP); Inc(PC);
        End;
      RX_CLASS :
        Begin
          If SP > Length(S) Then Break;
          If Not ClsHas(R.Cls[R.Ins[PC].A], Ord(S[SP])) Then Break;
          Inc(SP); Inc(PC);
        End;
      RX_BOL :
        Begin
          If SP <> 1 Then Break;
          Inc(PC);
        End;
      RX_EOL :
        Begin
          If SP <> Length(S) + 1 Then Break;
          Inc(PC);
        End;
      RX_JMP : PC := R.Ins[PC].A;
      RX_SPLIT :
        Begin
          If RxRun(R, S, R.Ins[PC].A, SP) Then Begin RxRun := True; Break; End;
          PC := R.Ins[PC].B;
        End;
      RX_SAVE :
        Begin
          K := R.Ins[PC].A;
          If K > 19 Then Begin Inc(PC); Continue; End;
          Old := RxCap[K];
          RxCap[K] := SP;
          If RxRun(R, S, PC + 1, SP) Then Begin RxRun := True; Break; End;
          RxCap[K] := Old;
          Break;
        End;
      RX_BREF :
        Begin
          K := R.Ins[PC].A;
          If (K * 2 + 1 > 19) Or (RxCap[K * 2] <= 0) Or (RxCap[K * 2 + 1] <= 0) Then Break;
          L := RxCap[K * 2 + 1] - RxCap[K * 2];
          If SP + L - 1 > Length(S) Then Break;
          If Not StrEqI(Copy(S, RxCap[K * 2], L), Copy(S, SP, L), R.ICase) Then Break;
          Inc(SP, L); Inc(PC);
        End;
    Else
      Break;
    End;
  End;
  C := ' ';
  Dec(RxDepth);
End;

{ recherche a partir de From ; rend la position du debut (0 : aucune) }
Function RxSearch(Var R : TRx; Const S : String; From : LongInt) : Boolean;
Var K, J : LongInt;
Begin
  RxSearch := False;
  For K := From To Length(S) + 1 Do
  Begin
    For J := 0 To 19 Do RxCap[J] := 0;
    RxDepth := 0;
    If RxRun(R, S, 0, K) Then
    Begin
      RxSearch := True;
      Exit;
    End;
    If (R.N > 1) And (R.Ins[1].Op = RX_BOL) Then Exit;
  End;
End;

Type
  TXform = Record
    Rx : PRx;
    Repl : String;
    Global : Boolean;
    Nth : LongInt;
    Flags : String[8];     { r s h : a quoi s'applique la substitution }
  End;

Var
  Xf : Array[0..31] Of TXform;
  NXf : LongInt;

{ analyse une expression s/re/rempl/drapeaux[;s/.../] }
Procedure ParseXform(Const E : String);
Var I, K : LongInt; D : Char; Re, Rp, Fl : String; Ext, ICase : Boolean; Ok : Boolean;

  Function Part : String;
  Var T : String;
  Begin
    T := '';
    While (I <= Length(E)) And (E[I] <> D) Do
    Begin
      If (E[I] = '\') And (I < Length(E)) And (E[I + 1] = D) Then
      Begin
        T := T + D;
        Inc(I, 2);
        Continue;
      End;
      If (E[I] = '\') And (I < Length(E)) Then
      Begin
        T := T + E[I] + E[I + 1];
        Inc(I, 2);
        Continue;
      End;
      T := T + E[I];
      Inc(I);
    End;
    If I > Length(E) Then Ok := False;
    Inc(I);
    Part := T;
  End;

Begin
  I := 1;
  While I <= Length(E) Do
  Begin
    While (I <= Length(E)) And ((E[I] = ' ') Or (E[I] = ';')) Do Inc(I);
    If I > Length(E) Then Break;
    If (E[I] <> 's') Or (I >= Length(E)) Then UsageErr(Q(E) + ' : expression de transformation invalide');
    D := E[I + 1];
    Inc(I, 2);
    Ok := True;
    Re := Part;
    Rp := Part;
    If Not Ok Then UsageErr(Q(E) + ' : expression de transformation incompl'#138'te');
    Fl := '';
    While (I <= Length(E)) And (E[I] <> ';') Do
    Begin
      Fl := Fl + E[I];
      Inc(I);
    End;
    If NXf > 31 Then UsageErr('trop d''expressions de transformation');
    Ext := Pos('x', Fl) > 0;
    ICase := Pos('i', Fl) > 0;
    GetMem(Xf[NXf].Rx, SizeOf(TRx));
    RxCompile(Xf[NXf].Rx^, Re, Ext, ICase);
    If Not Xf[NXf].Rx^.Ok Then UsageErr(Q(Re) + ' : expression rationnelle invalide');
    Xf[NXf].Repl := Rp;
    Xf[NXf].Global := Pos('g', Fl) > 0;
    Xf[NXf].Nth := 0;
    For K := 1 To Length(Fl) Do
      If (Fl[K] >= '0') And (Fl[K] <= '9') Then Xf[NXf].Nth := Xf[NXf].Nth * 10 + Ord(Fl[K]) - 48;
    Xf[NXf].Flags := 'rsh';
    If (Pos('R', Fl) > 0) Then Delete(Xf[NXf].Flags, Pos('r', Xf[NXf].Flags), 1);
    If (Pos('S', Fl) > 0) Then Delete(Xf[NXf].Flags, Pos('s', Xf[NXf].Flags), 1);
    If (Pos('H', Fl) > 0) Then Delete(Xf[NXf].Flags, Pos('h', Xf[NXf].Flags), 1);
    Inc(NXf);
  End;
End;

Function ApplyCase(Const S : String; Mode : LongInt) : String;
Begin
  If Mode = 1 Then ApplyCase := MtUp(S)
  Else If Mode = 2 Then ApplyCase := LowS(S)
  Else ApplyCase := S;
End;

{ remplacement : & (tout), \1 a \9, \U \L \E \u \l, \n }
Function XfRepl(Const Rp, S : String) : String;
Var T, Piece : String; K, G, CaseM, OneM : LongInt;

  Procedure Add(Const X : String);
  Var Y : String;
  Begin
    Y := ApplyCase(X, CaseM);
    If (OneM <> 0) And (Y <> '') Then
    Begin
      If OneM = 1 Then Y[1] := UpCase(Y[1]) Else Y := LowS(Copy(Y, 1, 1)) + Copy(Y, 2, 255);
      OneM := 0;
    End;
    T := T + Y;
  End;

Begin
  T := ''; K := 1; CaseM := 0; OneM := 0;
  While K <= Length(Rp) Do
  Begin
    If Rp[K] = '&' Then
    Begin
      Add(Copy(S, RxCap[0], RxCap[1] - RxCap[0]));
      Inc(K);
      Continue;
    End;
    If (Rp[K] = '\') And (K < Length(Rp)) Then
    Begin
      Inc(K);
      Case Rp[K] Of
        '0'..'9' :
          Begin
            G := Ord(Rp[K]) - 48;
            If (G * 2 + 1 <= 19) And (RxCap[G * 2] > 0) And (RxCap[G * 2 + 1] >= RxCap[G * 2]) Then
            Begin
              Piece := Copy(S, RxCap[G * 2], RxCap[G * 2 + 1] - RxCap[G * 2]);
              Add(Piece);
            End;
          End;
        'U' : CaseM := 1;
        'L' : CaseM := 2;
        'E' : CaseM := 0;
        'u' : OneM := 1;
        'l' : OneM := 2;
        'n' : T := T + #10;
        't' : T := T + #9;
      Else
        Add(Rp[K]);
      End;
      Inc(K);
      Continue;
    End;
    Add(Rp[K]);
    Inc(K);
  End;
  XfRepl := T;
End;

{ applique les --transform ; Kind : 'r' nom ordinaire, 's' cible de lien
  symbolique, 'h' cible de lien physique }
Function Transform(Const Name : String; Kind : Char) : String;
Var K, From, Cnt, MS, ME : LongInt; S, T : String; Done : Boolean;
Begin
  S := Name;
  For K := 0 To NXf - 1 Do
  Begin
    If Pos(Kind, Xf[K].Flags) = 0 Then Continue;
    T := ''; From := 1; Cnt := 0; Done := False;
    While (From <= Length(S) + 1) And Not Done Do
    Begin
      If Not RxSearch(Xf[K].Rx^, S, From) Then Break;
      MS := RxCap[0]; ME := RxCap[1];
      Inc(Cnt);
      If (Xf[K].Nth = 0) Or (Cnt >= Xf[K].Nth) Then
      Begin
        T := T + Copy(S, From, MS - From) + XfRepl(Xf[K].Repl, S);
        If Not Xf[K].Global Then Done := True;
      End
      Else T := T + Copy(S, From, ME - From);
      If ME = MS Then
      Begin
        If ME <= Length(S) Then T := T + S[ME];
        From := ME + 1;
      End
      Else From := ME;
    End;
    If From <= Length(S) Then T := T + Copy(S, From, 255);
    S := T;
  End;
  Transform := S;
End;

{ --------------------------------------------------------------------
  Noms des membres
  -------------------------------------------------------------------- }

Var
  WarnedLead : TSList;

Procedure WarnStripped(Const P : String);
Var K : LongInt;
Begin
  For K := 0 To WarnedLead.N - 1 Do If SLGet(WarnedLead, K) = P Then Exit;
  SLAdd(WarnedLead, P);
  Warn('Suppression de ' + Q(P) + ' au d'#130'but des noms des membres');
End;

{ comme safer_name_suffix de GNU tar : enleve l'unite, les '/' de tete et
  tout ce qui precede le dernier '..' }
Function SaferName(Const N : String; LinkTarget : Boolean) : String;
Var S, Pre : String; K, P, Last : LongInt;
Begin
  S := N;
  If OptAbsolute Then Begin SaferName := S; Exit; End;
  Pre := '';
  If (Length(S) >= 2) And (S[2] = ':') And (UpCase(S[1]) In ['A'..'Z']) Then
  Begin
    Pre := Copy(S, 1, 2);
    Delete(S, 1, 2);
  End;
  { dernier composant '..' }
  Last := 0; K := 1;
  While K <= Length(S) Do
  Begin
    P := K;
    While (K <= Length(S)) And (S[K] <> '/') Do Inc(K);
    If (K - P = 2) And (S[P] = '.') And (S[P + 1] = '.') Then Last := K;
    Inc(K);
  End;
  If Last > 0 Then
  Begin
    Pre := Pre + Copy(S, 1, Last);
    Delete(S, 1, Last);
  End;
  While (S <> '') And (S[1] = '/') Do
  Begin
    Pre := Pre + '/';
    Delete(S, 1, 1);
  End;
  If (Pre <> '') And Not LinkTarget Then
  Begin
    If Last > 0 Then WarnStripped(Pre) Else WarnStripped(Pre);
  End;
  If S = '' Then
  Begin
    If Pre <> '' Then S := '.';
  End;
  SaferName := S;
End;

Function HasDotDot(Const S : String) : Boolean;
Var K, P : LongInt;
Begin
  HasDotDot := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    P := K;
    While (K <= Length(S)) And (S[K] <> '/') And (S[K] <> '\') Do Inc(K);
    If (K - P = 2) And (S[P] = '.') And (S[P + 1] = '.') Then Begin HasDotDot := True; Exit; End;
    Inc(K);
  End;
End;

Function StripName(Const S : String; N : LongInt) : String;
Var T : String; K : LongInt;
Begin
  T := S;
  For K := 1 To N Do
  Begin
    While (T <> '') And (T[1] = '/') Do Delete(T, 1, 1);
    If Pos('/', T) = 0 Then Begin StripName := ''; Exit; End;
    Delete(T, 1, Pos('/', T));
  End;
  StripName := T;
End;

{ nom affiche : caracteres de controle echappes (--quoting-style=escape) }
Function QuoteName(Const S : String) : String;
Var T : String; K : LongInt; C : Char;
Begin
  If QuotingLiteral Then Begin QuoteName := S; Exit; End;
  T := '';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    Case C Of
      #7 : T := T + '\a';
      #8 : T := T + '\b';
      #9 : T := T + '\t';
      #10 : T := T + '\n';
      #11 : T := T + '\v';
      #12 : T := T + '\f';
      #13 : T := T + '\r';
      '\' : T := T + '\\';
    Else
      If (Ord(C) < 32) Or (Ord(C) = 127) Then T := T + '\' + OctS(Ord(C), 3)
      Else T := T + C;
    End;
  End;
  QuoteName := T;
End;

{ --------------------------------------------------------------------
  Noms demandes (membres) : t, x, d, --delete
  -------------------------------------------------------------------- }

Var
  Members : TSList;              { V : nombre de correspondances }

Function MemberWild : Boolean;
Begin
  MemberWild := OptWild <> 0;
End;

{ rend l'indice du nom demande qui correspond (-1 : aucun) }
Function MatchMember(Const Name : String) : LongInt;
Var K : LongInt; N, P : String; ICase, Wild : Boolean;
Begin
  MatchMember := -1;
  N := NormName(Name);
  ICase := OptIgnCase = 1;
  For K := 0 To Members.N - 1 Do
  Begin
    P := NormName(SLGet(Members, K));
    Wild := MemberWild And HasWild(P);
    If OptRecursion Then
    Begin
      If MatchLead(P, N, Wild, ICase, True) Then Begin MatchMember := K; Exit; End;
    End
    Else If Wild Then
    Begin
      If WildMatch(P, N, 1, 1, ICase, True) Then Begin MatchMember := K; Exit; End;
    End
    Else If StrEqI(P, N, ICase) Then Begin MatchMember := K; Exit; End;
  End;
End;

{ --------------------------------------------------------------------
  Points de controle (--checkpoint, --checkpoint-action)
  -------------------------------------------------------------------- }

Var
  CkNext : LongInt;
  CkCount : LongInt;
  TotalRead, TotalWritten : LongInt;
  StartTicks : LongInt;

Procedure DoCheckpoint(IsWrite : Boolean);
Var K : LongInt; A, What : String; Ok : Boolean;
Begin
  Inc(CkCount);
  If IsWrite Then What := 'd'''#130'criture' Else What := 'de lecture';
  If CkActions.N = 0 Then
  Begin
    Warn('Point de contr'#147'le ' + What + ' ' + IStr(CkCount * CkEvery));
    Exit;
  End;
  For K := 0 To CkActions.N - 1 Do
  Begin
    A := SLGet(CkActions, K);
    If A = 'dot' Then Begin LstFlush; RawErr('.'); End
    Else If A = 'bell' Then RawErr(#7)
    Else If (A = 'echo') Then Warn('Point de contr'#147'le ' + What + ' ' + IStr(CkCount * CkEvery))
    Else If StartsWith(A, 'echo=') Then Warn(Copy(A, 6, 255))
    Else If StartsWith(A, 'ttyout=') Then RawErr(Copy(A, 8, 255))
    Else If StartsWith(A, 'sleep=') Then
    Begin
      {$IFDEF OS2PC}
      DosSleep(SToI(Copy(A, 7, 255), Ok) * 1000);
      {$ELSE}
      fpSleep(SToI(Copy(A, 7, 255), Ok));
      {$ENDIF}
    End
    Else If A = 'totals' Then
    Begin
      If IsWrite Then Warn('Octets ' + #130'crits : ' + IStr(TotalWritten))
      Else Warn('Octets lus : ' + IStr(TotalRead));
    End;
  End;
End;

Procedure CkTick(Total : LongInt; IsWrite : Boolean);
Begin
  If CkEvery <= 0 Then Exit;
  While Total Div RecSize >= CkNext Do
  Begin
    DoCheckpoint(IsWrite);
    Inc(CkNext, CkEvery);
  End;
End;

{ --------------------------------------------------------------------
  Lecteur de l'archive (TR) : tampon de 64 Ko, saut par FSeek quand
  l'archive est un fichier
  -------------------------------------------------------------------- }

Var
  TrH : LongInt;
  TrBuf : PMtBytes;
  TrPos, TrLen, TrBase : LongInt;     { TrBase : position de TrBuf[0] }
  TrSeekable, TrEof : Boolean;

Procedure TrStart(H : LongInt; Seekable : Boolean);
Begin
  TrH := H; TrPos := 0; TrLen := 0; TrBase := 0;
  TrSeekable := Seekable; TrEof := False;
End;

Function TrFill : Boolean;
Var N : LongInt;
Begin
  Inc(TrBase, TrLen);
  TrPos := 0; TrLen := 0;
  TrFill := False;
  If TrEof Then Exit;
  N := FRead(TrH, TrBuf, MtBufSz);
  If N <= 0 Then Begin TrEof := True; Exit; End;
  TrLen := N;
  Inc(TotalRead, N);
  CkTick(TrBase + TrLen, False);
  TrFill := True;
End;

Function TrRead(P : PMtBytes; N : LongInt) : LongInt;
Var Got, K : LongInt;
Begin
  Got := 0;
  While Got < N Do
  Begin
    If TrPos >= TrLen Then
      If Not TrFill Then Break;
    K := TrLen - TrPos;
    If K > N - Got Then K := N - Got;
    Move(TrBuf^[TrPos], P^[Got], K);
    Inc(TrPos, K);
    Inc(Got, K);
  End;
  TrRead := Got;
End;

Function TrTell : LongInt;
Begin
  TrTell := TrBase + TrPos;
End;

Procedure TrSkip(N : LongInt);
Var K, Target : LongInt;
Begin
  If N <= 0 Then Exit;
  K := TrLen - TrPos;
  If N <= K Then Begin Inc(TrPos, N); Exit; End;
  If TrSeekable And Not OptNoSeek And (N - K > MtBufSz) Then
  Begin
    Target := TrTell + N;
    If FSeek(TrH, Target) Then
    Begin
      TrBase := Target; TrPos := 0; TrLen := 0;
      Exit;
    End;
  End;
  While N > 0 Do
  Begin
    If TrPos >= TrLen Then
      If Not TrFill Then Exit;
    K := TrLen - TrPos;
    If K > N Then K := N;
    Inc(TrPos, K);
    Dec(N, K);
  End;
End;

{ --------------------------------------------------------------------
  Ecrivain de l'archive (TW)
  -------------------------------------------------------------------- }

Var
  TwH, TwCnt, TwBase : LongInt;
  TwBuf : PMtBytes;
  TwToStd : Boolean;

Procedure TwStart(H, Pos : LongInt);
Begin
  TwH := H; TwCnt := 0; TwBase := Pos;
  If Pos > 0 Then FSeek(H, Pos);
End;

Procedure TwFlush;
Begin
  If TwCnt = 0 Then Exit;
  If FWrite(TwH, TwBuf, TwCnt) <> TwCnt Then
    Fatal('Impossible d'''#130'crire l''archive : disque plein ?');
  Inc(TwBase, TwCnt);
  Inc(TotalWritten, TwCnt);
  TwCnt := 0;
  CkTick(TwBase, True);
End;

Procedure TwPut(P : PMtBytes; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := MtBufSz - TwCnt;
    If K > N Then K := N;
    Move(P^[0], TwBuf^[TwCnt], K);
    Inc(TwCnt, K);
    If TwCnt >= MtBufSz Then TwFlush;
    P := PMtBytes(@P^[K]);
    Dec(N, K);
  End;
End;

Procedure TwZeros(N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := MtBufSz - TwCnt;
    If K > N Then K := N;
    FillChar(TwBuf^[TwCnt], K, 0);
    Inc(TwCnt, K);
    If TwCnt >= MtBufSz Then TwFlush;
    Dec(N, K);
  End;
End;

Function TwTell : LongInt;
Begin
  TwTell := TwBase + TwCnt;
End;

{ deux blocs nuls puis completer l'enregistrement }
Procedure TwFinish;
Var R : LongInt;
Begin
  TwZeros(1024);
  R := TwTell Mod RecSize;
  If R <> 0 Then TwZeros(RecSize - R);
  TwFlush;
End;

{ --------------------------------------------------------------------
  En-tetes
  -------------------------------------------------------------------- }

Type
  TEnt = Record
    Name, Link : String;
    Typ : Char;
    Size, MTime, Mode, Uid, Gid, DevMaj, DevMin : LongInt;
    UName, GName : String;
    RealSize : LongInt;      { taille du fichier creux }
    Sparse : LongInt;        { 0 non, 1 GNU 'S', 2 pax 0.x, 3 pax 1.0 }
    HdrPos : LongInt;        { premier bloc du groupe d'en-tetes }
    DataPos : LongInt;
    Fmt : LongInt;
    TooLong : Boolean;       { nom de plus de 255 caracteres }
  End;

Var
  Hdr : TBlk;
  HdrRaw : PMtBytes;         { blocs bruts du groupe (copie : -A, --delete) }
  HdrRawN, HdrRawCap : LongInt;
  SpOff, SpLen : PMtLongs;   { carte d'un fichier creux }
  SpN, SpCap : LongInt;
  EntCount : LongInt;
  EofPos : LongInt;          { position du bloc nul de fin }
  LoneZero : Boolean;
  { en-tetes etendus globaux (pax 'g') }
  GPath, GLink, GUName, GGName : String;
  GUid, GGid, GMTime : LongInt;
  GHave : String[16];

Procedure RawAdd(P : PMtBytes; N : LongInt);
Var NP : PMtBytes; NC : LongInt;
Begin
  If HdrRawN + N > HdrRawCap Then
  Begin
    NC := HdrRawCap * 2;
    If NC < HdrRawN + N Then NC := HdrRawN + N + 4096;
    GetMem(NP, NC);
    If HdrRawN > 0 Then Move(HdrRaw^[0], NP^[0], HdrRawN);
    If HdrRaw <> Nil Then FreeMem(HdrRaw, HdrRawCap);
    HdrRaw := NP; HdrRawCap := NC;
  End;
  Move(P^[0], HdrRaw^[HdrRawN], N);
  Inc(HdrRawN, N);
End;

Procedure SpAdd(O, L : LongInt);
Var NO, NL : PMtLongs; NC, K : LongInt;
Begin
  If SpN >= SpCap Then
  Begin
    NC := SpCap * 2;
    If NC < 64 Then NC := 64;
    GetMem(NO, NC * 4); GetMem(NL, NC * 4);
    For K := 0 To SpN - 1 Do Begin NO^[K] := SpOff^[K]; NL^[K] := SpLen^[K]; End;
    If SpOff <> Nil Then Begin FreeMem(SpOff, SpCap * 4); FreeMem(SpLen, SpCap * 4); End;
    SpOff := NO; SpLen := NL; SpCap := NC;
  End;
  SpOff^[SpN] := O; SpLen^[SpN] := L;
  Inc(SpN);
End;

{ champ numerique : octal ou base 256 ; Ok faux si trop grand }
Function GetNum(Var B : TBlk; O, N : LongInt; Var Ok : Boolean) : LongInt;
Var V, K, C : LongInt;
Begin
  Ok := True;
  GetNum := 0;
  If (B[O] = $80) Or (B[O] = $FF) Then
  Begin
    { base 256 (GNU) ; negatif si $FF }
    V := 0;
    For K := O + 1 To O + N - 1 Do
    Begin
      If (B[O] = $80) And (V > $7FFFFF) Then Begin Ok := False; Exit; End;
      V := (V Shl 8) Or B[K];
    End;
    GetNum := V;
    Exit;
  End;
  V := 0; K := O;
  While (K < O + N) And (B[K] = 32) Do Inc(K);
  While K < O + N Do
  Begin
    C := B[K];
    If (C < 48) Or (C > 55) Then Break;
    If V > $0FFFFFFF Then Begin Ok := False; Exit; End;
    V := V * 8 + C - 48;
    Inc(K);
  End;
  GetNum := V;
End;

Function GetStrF(Var B : TBlk; O, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := O To O + N - 1 Do
  Begin
    If B[K] = 0 Then Break;
    S := S + Chr(B[K]);
  End;
  GetStrF := S;
End;

Function BlockZero(Var B : TBlk) : Boolean;
Var K : LongInt;
Begin
  BlockZero := False;
  For K := 0 To 511 Do If B[K] <> 0 Then Exit;
  BlockZero := True;
End;

{ somme de controle : non signee et signee (anciens tar) }
Function ChecksumOk(Var B : TBlk) : Boolean;
Var K, U, S, V : LongInt; Ok : Boolean;
Begin
  U := 0; S := 0;
  For K := 0 To 511 Do
    If (K >= 148) And (K < 156) Then Begin Inc(U, 32); Inc(S, 32); End
    Else
    Begin
      Inc(U, B[K]);
      If B[K] >= 128 Then Inc(S, B[K] - 256) Else Inc(S, B[K]);
    End;
  V := GetNum(B, 148, 8, Ok);
  ChecksumOk := Ok And ((V = U) Or (V = S));
End;

{ lit Size octets de donnees (en-tetes L, K, x, g) ; garde jusqu'a Max }
Function ReadExtData(Size : LongInt; Var Buf : PMtBytes; Var Cap : LongInt) : LongInt;
Var Pad, N, K : LongInt; B : TBlk;
Begin
  Pad := (Size + 511) And Not 511;
  If Pad > Cap Then
  Begin
    If Buf <> Nil Then FreeMem(Buf, Cap);
    Cap := Pad + 1;
    GetMem(Buf, Cap);
  End;
  N := 0;
  While N < Pad Do
  Begin
    K := TrRead(@B, 512);
    If K < 512 Then Break;
    Move(B, Buf^[N], 512);
    RawAdd(@B, 512);
    Inc(N, 512);
  End;
  If N < Size Then Size := N;
  ReadExtData := Size;
End;

Var
  ExtBuf : PMtBytes;
  ExtCap : LongInt;
  { valeurs d'un en-tete etendu 'x' pour le membre qui suit }
  XHave : String[16];        { p l s m u g U G r n }
  XPath, XLink, XUName, XGName, XSpName : String;
  XSize, XMTime, XUid, XGid, XRealSize, XSpMajor : LongInt;
  LongName, LongLink : String;
  HaveLongName, HaveLongLink : Boolean;

Procedure XSet(Const Key, Val : String; Glob : Boolean);
Var V, P, K : LongInt; Ok : Boolean; S : String;

  Procedure Mark(C : Char);
  Begin
    If Glob Then
    Begin
      If Pos(C, GHave) = 0 Then GHave := GHave + C;
    End
    Else If Pos(C, XHave) = 0 Then XHave := XHave + C;
  End;

Begin
  If Key = 'path' Then
  Begin
    If Glob Then GPath := Val Else XPath := Val;
    Mark('p');
  End
  Else If Key = 'linkpath' Then
  Begin
    If Glob Then GLink := Val Else XLink := Val;
    Mark('l');
  End
  Else If Key = 'size' Then
  Begin
    V := SToI(Val, Ok);
    If Not Ok Then Fatal('Taille de membre invalide ou sup'#130'rieure ' + #133 + ' 2 Go dans l''en-t'#136'te ' + Q(Val));
    XSize := V; Mark('s');
  End
  Else If Key = 'mtime' Then
  Begin
    S := Val;
    P := Pos('.', S);
    If P > 0 Then S := Copy(S, 1, P - 1);
    V := SToI(S, Ok);
    If Ok Then
    Begin
      If Glob Then GMTime := V Else XMTime := V;
      Mark('m');
    End;
  End
  Else If Key = 'uid' Then
  Begin
    V := SToI(Val, Ok);
    If Ok Then Begin If Glob Then GUid := V Else XUid := V; Mark('u'); End;
  End
  Else If Key = 'gid' Then
  Begin
    V := SToI(Val, Ok);
    If Ok Then Begin If Glob Then GGid := V Else XGid := V; Mark('g'); End;
  End
  Else If Key = 'uname' Then
  Begin
    If Glob Then GUName := Val Else XUName := Val;
    Mark('U');
  End
  Else If Key = 'gname' Then
  Begin
    If Glob Then GGName := Val Else XGName := Val;
    Mark('G');
  End
  Else If (Key = 'GNU.sparse.realsize') Or (Key = 'GNU.sparse.size') Then
  Begin
    XRealSize := SToI(Val, Ok); Mark('r');
  End
  Else If Key = 'GNU.sparse.name' Then
  Begin
    XSpName := Val; Mark('n');
  End
  Else If Key = 'GNU.sparse.major' Then
  Begin
    XSpMajor := SToI(Val, Ok); Mark('M');
  End
  Else If Key = 'GNU.sparse.offset' Then
  Begin
    SpAdd(SToI(Val, Ok), 0); Mark('o');
  End
  Else If Key = 'GNU.sparse.numbytes' Then
  Begin
    If SpN > 0 Then SpLen^[SpN - 1] := SToI(Val, Ok);
    Mark('o');
  End
  Else If Key = 'GNU.sparse.map' Then
  Begin
    S := Val; K := 0;
    While S <> '' Do
    Begin
      P := Pos(',', S);
      If P = 0 Then P := Length(S) + 1;
      V := SToI(Copy(S, 1, P - 1), Ok);
      Delete(S, 1, P);
      If K Mod 2 = 0 Then SpAdd(V, 0) Else SpLen^[SpN - 1] := V;
      Inc(K);
    End;
    Mark('o');
  End;
End;

{ enregistrements pax "longueur cle=valeur\n" }
Procedure ParsePax(P : PMtBytes; N : LongInt; Glob : Boolean);
Var K, L, C, E : LongInt; Key, Val : String;
Begin
  K := 0;
  While K < N Do
  Begin
    L := 0; C := K;
    While (C < N) And (P^[C] >= 48) And (P^[C] <= 57) Do
    Begin
      L := L * 10 + P^[C] - 48;
      Inc(C);
    End;
    If (L <= 0) Or (C >= N) Or (P^[C] <> 32) Or (K + L > N) Then Break;
    Inc(C);
    Key := '';
    While (C < K + L) And (P^[C] <> Ord('=')) Do
    Begin
      If Length(Key) < 255 Then Key := Key + Chr(P^[C]);
      Inc(C);
    End;
    Inc(C);
    Val := '';
    E := K + L - 1;          { le LF final }
    While C < E Do
    Begin
      If Length(Val) < 255 Then Val := Val + Chr(P^[C]);
      Inc(C);
    End;
    XSet(Key, Val, Glob);
    Inc(K, L);
  End;
End;

Function ExtString(N : LongInt; Var TooLong : Boolean) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  TooLong := False;
  For K := 0 To N - 1 Do
  Begin
    If ExtBuf^[K] = 0 Then Break;
    If Length(S) < 255 Then S := S + Chr(ExtBuf^[K]) Else TooLong := True;
  End;
  ExtString := S;
End;

{ ancien format creux de GNU : 4 descripteurs dans l'en-tete, puis des
  blocs d'extension de 21 descripteurs }
Procedure ReadGnuSparse(Var E : TEnt);
Var K, O, L : LongInt; Ok, More : Boolean; B : TBlk;
Begin
  SpN := 0;
  For K := 0 To 3 Do
  Begin
    O := GetNum(Hdr, 386 + K * 24, 12, Ok);
    L := GetNum(Hdr, 386 + K * 24 + 12, 12, Ok);
    If (O = 0) And (L = 0) And (Hdr[386 + K * 24] = 0) Then Break;
    SpAdd(O, L);
  End;
  More := Hdr[482] <> 0;
  E.RealSize := GetNum(Hdr, 483, 12, Ok);
  While More Do
  Begin
    If TrRead(@B, 512) < 512 Then Break;
    RawAdd(@B, 512);
    For K := 0 To 20 Do
    Begin
      If B[K * 24] = 0 Then Break;
      O := GetNum(B, K * 24, 12, Ok);
      L := GetNum(B, K * 24 + 12, 12, Ok);
      SpAdd(O, L);
    End;
    More := B[504] <> 0;
  End;
  E.Sparse := 1;
End;

{ lit le membre suivant ; Faux a la fin de l'archive }
Var
  RdAllowEmpty : Boolean;     { -r, -u, -A : archive vide permise }

Function ReadEntry(Var E : TEnt) : Boolean;
Var N, K : LongInt; Ok, TL, Skipping : Boolean; Magic : String; Pref : String;
Begin
  ReadEntry := False;
  XHave := ''; HaveLongName := False; HaveLongLink := False;
  HdrRawN := 0; SpN := 0; Skipping := False;
  FillChar(E, SizeOf(E), 0);
  E.HdrPos := TrTell;
  While True Do
  Begin
    K := TrRead(@Hdr, 512);
    If K < 512 Then
    Begin
      EofPos := TrTell - K;
      If (EntCount = 0) And (HdrRawN = 0) And ((K > 0) Or ((TrTell = 0) And Not RdAllowEmpty)) Then
      Begin
        Error('Ceci ne ressemble pas ' + #133 + ' une archive tar');
        FailMsg;
        Quit(2);
      End;
      If (K > 0) Or (HdrRawN > 0) Then Error('Fin de fichier inattendue dans l''archive');
      Exit;
    End;
    If BlockZero(Hdr) Then
    Begin
      If IgnoreZeros Then
      Begin
        HdrRawN := 0; E.HdrPos := TrTell;
        Continue;
      End;
      EofPos := TrTell - 512;
      If OptBlockNum Then LstLn('bloc ' + IStr(EofPos Div 512) + ' : ** Bloc de NUL **');
      { bloc nul isole ? }
      K := TrRead(@Hdr, 512);
      If (K = 512) And Not BlockZero(Hdr) Then
        If WarnEnabled('alone-zero-block') Then
          Warn('Un bloc nul isol'#130' ' + #133 + ' ' + IStr(EofPos Div 512));
      Exit;
    End;
    If Not ChecksumOk(Hdr) Then
    Begin
      If EntCount = 0 Then
      Begin
        Error('Ceci ne ressemble pas ' + #133 + ' une archive tar');
        FailMsg;
        Quit(2);
      End;
      If Not Skipping Then Error('Passage ' + #133 + ' l''en-t'#136'te suivant');
      Skipping := True;
      HdrRawN := 0; E.HdrPos := TrTell;
      Continue;
    End;
    Skipping := False;
    RawAdd(@Hdr, 512);
    E.Typ := Chr(Hdr[156]);
    N := GetNum(Hdr, 124, 12, Ok);
    If Not Ok Then Fatal('Taille de membre sup'#130'rieure ' + #133 + ' 2 Go : non pris en charge');
    Case E.Typ Of
      'L' :
        Begin
          N := ReadExtData(N, ExtBuf, ExtCap);
          LongName := ExtString(N, TL);
          HaveLongName := True;
          E.TooLong := TL;
          Continue;
        End;
      'K' :
        Begin
          N := ReadExtData(N, ExtBuf, ExtCap);
          LongLink := ExtString(N, TL);
          HaveLongLink := True;
          Continue;
        End;
      'x', 'X' :
        Begin
          N := ReadExtData(N, ExtBuf, ExtCap);
          ParsePax(ExtBuf, N, False);
          Continue;
        End;
      'g' :
        Begin
          N := ReadExtData(N, ExtBuf, ExtCap);
          ParsePax(ExtBuf, N, True);
          Continue;
        End;
    End;
    Break;
  End;
  Inc(EntCount);
  E.Size := N;
  E.Mode := GetNum(Hdr, 100, 8, Ok) And $FFF;
  E.Uid := GetNum(Hdr, 108, 8, Ok);
  E.Gid := GetNum(Hdr, 116, 8, Ok);
  E.MTime := GetNum(Hdr, 136, 12, Ok);
  If Not Ok Then E.MTime := $7FFFFFFF;
  E.Link := GetStrF(Hdr, 157, 100);
  Magic := GetStrF(Hdr, 257, 8);
  E.Name := GetStrF(Hdr, 0, 100);
  If Magic = 'ustar' Then
  Begin
    E.Fmt := FM_USTAR;
    Pref := GetStrF(Hdr, 345, 155);
    If Pref <> '' Then E.Name := Pref + '/' + E.Name;
  End
  Else If Magic = 'ustar  ' Then E.Fmt := FM_GNU
  Else E.Fmt := FM_V7;
  If E.Fmt <> FM_V7 Then
  Begin
    E.UName := GetStrF(Hdr, 265, 32);
    E.GName := GetStrF(Hdr, 297, 32);
    E.DevMaj := GetNum(Hdr, 329, 8, Ok);
    E.DevMin := GetNum(Hdr, 337, 8, Ok);
  End;
  { valeurs globales puis etendues }
  If Pos('p', GHave) > 0 Then E.Name := GPath;
  If Pos('l', GHave) > 0 Then E.Link := GLink;
  If Pos('m', GHave) > 0 Then E.MTime := GMTime;
  If Pos('u', GHave) > 0 Then E.Uid := GUid;
  If Pos('g', GHave) > 0 Then E.Gid := GGid;
  If Pos('U', GHave) > 0 Then E.UName := GUName;
  If Pos('G', GHave) > 0 Then E.GName := GGName;
  If XHave <> '' Then E.Fmt := FM_PAX;
  If HaveLongName Then E.Name := LongName;
  If HaveLongLink Then E.Link := LongLink;
  If Pos('p', XHave) > 0 Then E.Name := XPath;
  If Pos('l', XHave) > 0 Then E.Link := XLink;
  If Pos('s', XHave) > 0 Then E.Size := XSize;
  If Pos('m', XHave) > 0 Then E.MTime := XMTime;
  If Pos('u', XHave) > 0 Then E.Uid := XUid;
  If Pos('g', XHave) > 0 Then E.Gid := XGid;
  If Pos('U', XHave) > 0 Then E.UName := XUName;
  If Pos('G', XHave) > 0 Then E.GName := XGName;
  E.RealSize := E.Size;
  If E.Typ = 'S' Then ReadGnuSparse(E)
  Else If (Pos('o', XHave) > 0) Or (Pos('M', XHave) > 0) Then
  Begin
    If Pos('n', XHave) > 0 Then E.Name := XSpName;
    If Pos('r', XHave) > 0 Then E.RealSize := XRealSize;
    If (Pos('M', XHave) > 0) And (XSpMajor = 1) Then E.Sparse := 3 Else E.Sparse := 2;
  End;
  If (E.Typ = #0) And (E.Name <> '') And (E.Name[Length(E.Name)] = '/') Then E.Typ := '5';
  If E.Typ = #0 Then E.Typ := '0';
  If (E.Typ = '1') Or (E.Typ = '2') Or (E.Typ = '3') Or (E.Typ = '4') Or (E.Typ = '5') Or (E.Typ = '6') Then
    If (E.Typ <> '5') Or (E.Fmt <> FM_PAX) Then
      If E.Typ <> '5' Then E.Size := 0;
  If E.Typ = '5' Then E.Size := 0;
  If E.Typ = 'D' Then E.RealSize := 0;
  E.DataPos := TrTell;
  {$IFDEF OS2PC}
  E.Name := MtToCp850(E.Name);
  E.Link := MtToCp850(E.Link);
  {$ENDIF}
  ReadEntry := True;
End;

{ saute les donnees du membre }
Procedure SkipData(Var E : TEnt);
Begin
  TrSkip((E.Size + 511) And Not 511);
End;

{ --------------------------------------------------------------------
  Ecriture des en-tetes
  -------------------------------------------------------------------- }

Procedure PutStrF(Var B : TBlk; O, N : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
    If K < Length(S) Then B[O + K] := Ord(S[K + 1]) Else B[O + K] := 0;
End;

{ octal sur N-1 chiffres + NUL ; base 256 si trop grand (GNU) ;
  Faux si la valeur ne tient pas }
Function PutNum(Var B : TBlk; O, N, V : LongInt; Allow256 : Boolean) : Boolean;
Var S : String; K, Max : LongInt;
Begin
  PutNum := True;
  If N - 1 >= 11 Then Max := $7FFFFFFF Else Max := (LongInt(1) Shl (3 * (N - 1))) - 1;
  If (V >= 0) And (V <= Max) Then
  Begin
    S := OctS(V, N - 1);
    PutStrF(B, O, N, S);
    Exit;
  End;
  If Not Allow256 Then Begin PutNum := False; Exit; End;
  For K := O To O + N - 1 Do B[K] := 0;
  If V < 0 Then For K := O To O + N - 1 Do B[K] := $FF;
  B[O + N - 1] := V And 255; B[O + N - 2] := (V Shr 8) And 255;
  B[O + N - 3] := (V Shr 16) And 255; B[O + N - 4] := (V Shr 24) And 255;
  If V < 0 Then B[O] := $FF Else B[O] := $80;
End;

Procedure SetChecksum(Var B : TBlk);
Var K, S : LongInt;
Begin
  For K := 148 To 155 Do B[K] := 32;
  S := 0;
  For K := 0 To 511 Do Inc(S, B[K]);
  PutStrF(B, 148, 7, OctS(S, 6));
  B[155] := 32;
End;

{ en-tete simple (sans nom long) }
Procedure BuildHdr(Var B : TBlk; Const Name, Link : String; Typ : Char; Size, MTime, Mode, Uid, Gid : LongInt;
                   Const UN, GN : String; DMaj, DMin, Fmt : LongInt);
Var G : Boolean;
Begin
  FillChar(B, 512, 0);
  G := (Fmt = FM_GNU) Or (Fmt = FM_OLDGNU);
  PutStrF(B, 0, 100, Name);
  PutNum(B, 100, 8, Mode, G);
  PutNum(B, 108, 8, Uid, G);
  PutNum(B, 116, 8, Gid, G);
  PutNum(B, 124, 12, Size, G);
  PutNum(B, 136, 12, MTime, G);
  B[156] := Ord(Typ);
  PutStrF(B, 157, 100, Link);
  If Fmt = FM_V7 Then
  Begin
    If Typ = '0' Then B[156] := 0;
    SetChecksum(B);
    Exit;
  End;
  If G Then PutStrF(B, 257, 8, 'ustar  ')
  Else
  Begin
    PutStrF(B, 257, 6, 'ustar');
    B[263] := Ord('0'); B[264] := Ord('0');
  End;
  PutStrF(B, 265, 32, UN);
  PutStrF(B, 297, 32, GN);
  If (Typ = '3') Or (Typ = '4') Then
  Begin
    PutNum(B, 329, 8, DMaj, G);
    PutNum(B, 337, 8, DMin, G);
  End;
  SetChecksum(B);
End;

Procedure WriteBlk(Var B : TBlk);
Begin
  TwPut(@B, 512);
End;

{ donnees d'un en-tete L ou K }
Procedure WriteLongLink(Const S : String; Typ : Char; Fmt : LongInt);
Var B : TBlk; N : LongInt;
Begin
  N := Length(S) + 1;
  BuildHdr(B, '././@LongLink', '', Typ, N, 0, $1A4, 0, 0, 'root', 'root', 0, 0, Fmt);
  WriteBlk(B);
  FillChar(B, 512, 0);
  PutStrF(B, 0, 512, S);
  { les noms tiennent dans un bloc (255 caracteres au plus) }
  WriteBlk(B);
End;

Var
  PaxBuf : String;
  PaxRecs : TSList;

Procedure PaxAdd(Const Key, Val : String);
Var L, D : LongInt; R : String;
Begin
  L := Length(Key) + Length(Val) + 3;
  D := Length(IStr(L));
  While Length(IStr(L + D)) <> D Do Inc(D);
  R := IStr(L + D) + ' ' + Key + '=' + Val + #10;
  SLAdd(PaxRecs, R);
End;

Procedure WritePax(Const Name : String; MTime : LongInt);
Var B : TBlk; Tot, K, N, P : LongInt; R, HN, D : String;
Begin
  Tot := 0;
  For K := 0 To PaxRecs.N - 1 Do Inc(Tot, Length(SLGet(PaxRecs, K)));
  D := ArcDir(Name);
  If PaxExtName <> '' Then HN := PaxExtName Else
  Begin
    If D = '' Then D := '.';
    HN := D + '/PaxHeaders/' + ArcBase(Name);
  End;
  If Length(HN) > 100 Then HN := Copy(HN, 1, 100);
  BuildHdr(B, HN, '', 'x', Tot, MTime, $1A4, 0, 0, '', '', 0, 0, FM_USTAR);
  WriteBlk(B);
  FillChar(B, 512, 0);
  P := 0;
  For K := 0 To PaxRecs.N - 1 Do
  Begin
    R := SLGet(PaxRecs, K);
    For N := 1 To Length(R) Do
    Begin
      B[P] := Ord(R[N]);
      Inc(P);
      If P = 512 Then Begin WriteBlk(B); FillChar(B, 512, 0); P := 0; End;
    End;
  End;
  If P > 0 Then WriteBlk(B);
  SLFree(PaxRecs);
End;

{ ecrit l'en-tete complet d'un membre (noms longs, pax) ; Faux si le
  membre ne peut pas etre archive dans ce format }
Function WriteHeader(Const Name0, Link0 : String; Typ : Char; Size, MTime, Mode, Uid, Gid : LongInt;
                     Const UN, GN : String; DMaj, DMin : LongInt) : Boolean;
Var B : TBlk; Name, Link, Pre, Nm : String; K, Fmt : LongInt; Split : Boolean;
Begin
  WriteHeader := False;
  Name := Name0; Link := Link0;
  {$IFDEF OS2PC}
  Name := MtToUtf8(Name);
  Link := MtToUtf8(Link);
  {$ENDIF}
  Fmt := Format;
  Pre := ''; Nm := Name;
  Case Fmt Of
    FM_GNU, FM_OLDGNU :
      Begin
        If Length(Link) > 100 Then WriteLongLink(Link, 'K', Fmt);
        If (Length(Name) > 100) Or ((Fmt = FM_OLDGNU) And (Length(Name) = 100)) Then WriteLongLink(Name, 'L', Fmt);
        { oldgnu (tar 1.12) : 99 caracteres et un NUL quand le nom est long }
        If Fmt = FM_OLDGNU Then
        Begin
          If Length(Name) >= 100 Then Name := Copy(Name, 1, 99);
          If Length(Link) >= 100 Then Link := Copy(Link, 1, 99);
        End;
        BuildHdr(B, Copy(Name, 1, 100), Copy(Link, 1, 100), Typ, Size, MTime, Mode, Uid, Gid, UN, GN, DMaj, DMin, Fmt);
        WriteBlk(B);
      End;
    FM_V7 :
      Begin
        If Length(Name) > 99 Then
        Begin
          Error(Name0 + ' : nom de fichier trop long (99 caract'#138'res au plus) ; non archiv'#130);
          Exit;
        End;
        If Length(Link) > 99 Then
        Begin
          Error(Name0 + ' : nom de lien trop long (99 caract'#138'res au plus) ; non archiv'#130);
          Exit;
        End;
        If (Typ <> '0') And (Typ <> '1') And (Typ <> '2') And (Typ <> '5') Then
        Begin
          Error(Name0 + ' : type de fichier non pris en charge par le format v7 ; non archiv'#130);
          Exit;
        End;
        BuildHdr(B, Name, Link, Typ, Size, MTime, Mode, Uid, Gid, UN, GN, DMaj, DMin, Fmt);
        WriteBlk(B);
      End;
  Else
    Begin
      { ustar, pax : prefixe (155) + nom (100) }
      Split := Length(Name) <= 100;
      If Not Split Then
        For K := Length(Name) DownTo 1 Do
          If (Name[K] = '/') And (K - 1 <= 155) And (Length(Name) - K <= 100) And (K > 1) And (K < Length(Name)) Then
          Begin
            Pre := Copy(Name, 1, K - 1);
            Nm := Copy(Name, K + 1, 255);
            Split := True;
            Break;
          End;
      If Fmt = FM_PAX Then
      Begin
        If Not Split Then Begin PaxAdd('path', Name); Pre := ''; Nm := Copy(Name, 1, 100); End;
        If Length(Link) > 100 Then PaxAdd('linkpath', Link);
        If Length(UN) > 32 Then PaxAdd('uname', UN);
        If Length(GN) > 32 Then PaxAdd('gname', GN);
        If (Uid < 0) Or (Uid > 2097151) Then PaxAdd('uid', IStr(Uid));
        If (Gid < 0) Or (Gid > 2097151) Then PaxAdd('gid', IStr(Gid));
        If MTime < 0 Then PaxAdd('mtime', IStr(MTime));
        If PaxRecs.N > 0 Then WritePax(Name, MTime);
      End
      Else
      Begin
        If Not Split Then
        Begin
          Error(Name0 + ' : nom de fichier trop long (256 caract'#138'res au plus) ; non archiv'#130);
          Exit;
        End;
        If Length(Link) > 100 Then
        Begin
          Error(Name0 + ' : nom de lien trop long (100 caract'#138'res au plus) ; non archiv'#130);
          Exit;
        End;
        If (Uid < 0) Or (Uid > 2097151) Or (Gid < 0) Or (Gid > 2097151) Or (MTime < 0) Then
        Begin
          Error(Name0 + ' : valeur hors des limites du format ustar ; non archiv'#130);
          Exit;
        End;
      End;
      BuildHdr(B, Nm, Copy(Link, 1, 100), Typ, Size, MTime, Mode, Uid, Gid, Copy(UN, 1, 32), Copy(GN, 1, 32), DMaj, DMin, Fmt);
      PutStrF(B, 345, 155, Pre);
      SetChecksum(B);
      WriteBlk(B);
    End;
  End;
  WriteHeader := True;
End;

{ --------------------------------------------------------------------
  Compression : detection, decompression d'un fichier dans un autre,
  compression d'un fichier vers un handle, programme externe (-I)
  -------------------------------------------------------------------- }

Function CompName(C : LongInt) : String;
Begin
  Case C Of
    CZ_GZIP : CompName := 'gzip';
    CZ_BZIP2 : CompName := 'bzip2';
    CZ_XZ : CompName := 'xz';
    CZ_COMPRESS : CompName := 'compress';
    CZ_LZMA : CompName := 'lzma';
    CZ_LZIP : CompName := 'lzip';
    CZ_LZOP : CompName := 'lzop';
    CZ_ZSTD : CompName := 'zstd';
    CZ_PROG : CompName := CompProg;
  Else
    CompName := '';
  End;
End;

{ compression d'apres le debut des donnees }
Function DetectComp(P : PMtBytes; N : LongInt) : LongInt;
Begin
  DetectComp := CZ_NONE;
  If N < 4 Then Exit;
  If (P^[0] = $1F) And (P^[1] = $8B) Then DetectComp := CZ_GZIP
  Else If (P^[0] = $1F) And (P^[1] = $9D) Then DetectComp := CZ_COMPRESS
  Else If (P^[0] = Ord('B')) And (P^[1] = Ord('Z')) And (P^[2] = Ord('h')) And (P^[3] >= Ord('1')) And (P^[3] <= Ord('9')) Then DetectComp := CZ_BZIP2
  Else If (N >= 6) And (P^[0] = $FD) And (P^[1] = Ord('7')) And (P^[2] = Ord('z')) And (P^[3] = Ord('X')) And (P^[4] = Ord('Z')) And (P^[5] = 0) Then DetectComp := CZ_XZ
  Else If (P^[0] = Ord('L')) And (P^[1] = Ord('Z')) And (P^[2] = Ord('I')) And (P^[3] = Ord('P')) Then DetectComp := CZ_LZIP
  Else If (P^[0] = $89) And (P^[1] = Ord('L')) And (P^[2] = Ord('Z')) And (P^[3] = Ord('O')) Then DetectComp := CZ_LZOP
  Else If (P^[0] = $28) And (P^[1] = $B5) And (P^[2] = $2F) And (P^[3] = $FD) Then DetectComp := CZ_ZSTD
  Else If (N >= 13) And (P^[0] = $5D) And (P^[1] = 0) And (P^[2] = 0) And ((P^[12] = 0) Or (P^[12] = $FF)) Then DetectComp := CZ_LZMA;
End;

{ compression d'apres le suffixe du nom (-a) ; sous OS2-Zero les noms ne
  distinguent pas les majuscules : .Z (compress) et .TAZ (gzip) }
Function SuffixComp(Const N : String) : LongInt;
Var S : String;
Begin
  S := N;
  {$IFDEF OS2PC}
  S := LowS(N);
  {$ENDIF}
  SuffixComp := CZ_NONE;
  If EndsWith(S, '.gz') Or EndsWith(S, '.tgz') Or EndsWith(S, '.taz') Then SuffixComp := CZ_GZIP
  Else If EndsWith(N, '.Z') Or EndsWith(N, '.taZ') Or EndsWith(S, '.z') Then SuffixComp := CZ_COMPRESS
  Else If EndsWith(S, '.bz2') Or EndsWith(S, '.tbz') Or EndsWith(S, '.tbz2') Or EndsWith(S, '.tz2') Then SuffixComp := CZ_BZIP2
  Else If EndsWith(S, '.lzma') Or EndsWith(S, '.tlz') Then SuffixComp := CZ_LZMA
  Else If EndsWith(S, '.lz') Then SuffixComp := CZ_LZIP
  Else If EndsWith(S, '.lzo') Or EndsWith(S, '.tzo') Then SuffixComp := CZ_LZOP
  Else If EndsWith(S, '.xz') Or EndsWith(S, '.txz') Then SuffixComp := CZ_XZ
  Else If EndsWith(S, '.zst') Or EndsWith(S, '.tzst') Then SuffixComp := CZ_ZSTD;
End;

Function CompMsg(C : LongInt) : String;
Begin
  CompMsg := 'la compression ' + CompName(C) + ' n''est pas prise en charge (essayez -I PROGRAMME)';
End;

{ --- LZMA (format .lzma et lzip) : flux continu, sans blocs LZMA2 --- }

{ marqueur de fin : distance $FFFFFFFF }
Procedure MtLzEncEnd(P : LongInt);
Var PosState : LongInt;
Begin
  PosState := P And ((LongInt(1) Shl MtLzPb) - 1);
  MtEcBit(LzIsMatch + MtLzState * 16 + PosState, 1);
  MtEcBit(LzIsRep + MtLzState, 0);
  MtEcLenC(LzLenC, 2, PosState);
  MtEcTree(LzPosSlot, 6, 63);
  MtEcDirect($3FFFFFF, 26);
  MtEcRTree(LzAlign, 4, 15);
End;

Function MtLzma1Enc(DictLog, Chain : LongInt; Lazy, EndMark : Boolean) : LongInt;
Var Got, P0, Total, K, Keep : LongInt;
Begin
  MtLzma1Enc := 0;
  MtLzDictE := LongInt(1) Shl DictLog;
  MtLzChain := Chain;
  MtLzWSize := MtLzDictE + 2 * LzChunk + 4096;
  GetMem(MtLzW, MtLzWSize); GetMem(MtLzHash, LzHashSz * 4);
  GetMem(MtLzPrev, MtLzDictE * 4); GetMem(MtEcBuf, 2 * LzChunk + 8192);
  If (MtLzW = Nil) Or (MtLzHash = Nil) Or (MtLzPrev = Nil) Or (MtEcBuf = Nil) Then MtErr := AE_MEM;
  If MtErr = 0 Then
  Begin
    For K := 0 To LzHashSz - 1 Do MtLzHash^[K] := -1;
    MtLzLc := 3; MtLzLp := 0; MtLzPb := 2;
    If Not MtLzProps(3 + 2 * 45) Then MtErr := AE_MEM;
  End;
  If MtErr = 0 Then MtLzReset;
  MtLzWBase := 0; MtLzWEnd := 0; Total := 0;
  MtEcInit;
  While MtErr = 0 Do
  Begin
    If MtLzWEnd - MtLzWBase + LzChunk > MtLzWSize Then
    Begin
      Keep := MtLzDictE;
      K := MtLzWEnd - Keep;
      Move(MtLzW^[K - MtLzWBase], MtLzW^[0], Keep);
      MtLzWBase := K;
    End;
    Got := MtSrcRead(PMtBytes(@MtLzW^[MtLzWEnd - MtLzWBase]), LzChunk);
    If Got <= 0 Then Break;
    P0 := MtLzWEnd;
    Inc(MtLzWEnd, Got);
    Inc(Total, Got);
    MtLzEncRange(P0, P0 + Got, Lazy);
    { les octets sortis du codeur de plage sont definitifs }
    MtAwBlk(MtEcBuf, MtEcLen);
    MtEcLen := 0;
  End;
  If MtErr = 0 Then
  Begin
    If EndMark Then MtLzEncEnd(MtLzWEnd);
    MtEcFlush;
    MtAwBlk(MtEcBuf, MtEcLen);
    MtEcLen := 0;
  End;
  If MtLzW <> Nil Then FreeMem(MtLzW, MtLzWSize);
  If MtLzHash <> Nil Then FreeMem(MtLzHash, LzHashSz * 4);
  If MtLzPrev <> Nil Then FreeMem(MtLzPrev, MtLzDictE * 4);
  If MtEcBuf <> Nil Then FreeMem(MtEcBuf, 2 * LzChunk + 8192);
  MtLzW := Nil; MtLzHash := Nil; MtLzPrev := Nil; MtEcBuf := Nil;
  MtLzma1Enc := Total;
End;

{ lzip : membres "LZIP" 1 dict, flux LZMA avec marqueur, CRC, tailles }
Procedure MtUnLzip;
Var B, Dict, Crc, Lo, Hi, K, N0 : LongInt; First : Boolean;
Begin
  MtInStart(MtArcH, 0, -1);
  First := True;
  While MtErr = 0 Do
  Begin
    B := MtGetB;
    If B < 0 Then Break;
    If (B <> Ord('L')) Or (MtGetB <> Ord('Z')) Or (MtGetB <> Ord('I')) Or (MtGetB <> Ord('P')) Then
    Begin
      If First Then MtErr := AE_FORMAT;
      Break;
    End;
    If MtGetB <> 1 Then Begin MtErr := AE_METHOD; Break; End;
    B := MtGetB;
    Dict := LongInt(1) Shl (B And 31);
    Dec(Dict, (Dict Div 16) * ((B Shr 5) And 7));
    MtOutFlush;
    MtOutResetCrc;
    N0 := MtOutN;
    MtUnLzma($5D, Dict, -1);
    If MtErr <> 0 Then Break;
    Crc := MtGet32;
    Lo := MtGet32; Hi := MtGet32;
    For K := 1 To 8 Do MtGetB;
    If MtInEnd Then Begin MtErr := AE_FORMAT; Break; End;
    If MtOutCrcVal <> Crc Then Begin MtErr := AE_CRC; Break; End;
    If (Hi <> 0) Or (Lo <> MtOutN - N0) Then Begin MtErr := AE_CRC; Break; End;
    First := False;
  End;
End;

{ format .lzma : proprietes, dictionnaire, taille (8 octets, -1 inconnue) }
Procedure MtUnLzmaAlone;
Var Props, Dict, Lo, Hi : LongInt;
Begin
  MtInStart(MtArcH, 0, -1);
  Props := MtGetB;
  Dict := MtGet32;
  Lo := MtGet32; Hi := MtGet32;
  If (Lo = -1) And (Hi = -1) Then Lo := -1
  Else If Hi <> 0 Then Begin MtErr := AE_MEM; Exit; End;
  MtUnLzma(Props, Dict, Lo);
End;

{ decompresse le fichier InH (lisible et positionnable) dans OutH }
Function Decompress(C, InH, OutH : LongInt) : Boolean;
Var B, Sz : LongInt;
Begin
  MtErr := 0;
  MtArcH := InH;
  MtOutStart(OutH, 1);
  Case C Of
    CZ_GZIP : MtGunzip;
    CZ_BZIP2 :
      Begin
        MtInStart(InH, 0, -1);
        MtBunzip(-1);
      End;
    CZ_XZ : MtUnXz;
    CZ_COMPRESS :
      Begin
        Sz := FSize(InH);
        MtInStart(InH, 0, -1);
        MtGetB; MtGetB;
        B := MtGetB;
        MtRleOn := False; MtRleReset;
        MtLzwDecode(B And $1F, Sz - 3, (B And $80) <> 0);
      End;
    CZ_LZMA : MtUnLzmaAlone;
    CZ_LZIP : MtUnLzip;
  Else
    MtErr := AE_METHOD;
  End;
  MtOutFlush;
  Decompress := MtErr = 0;
End;

{ compresse le fichier SrcH vers OutH }
Function CompressTo(C, SrcH, OutH : LongInt) : Boolean;
Var K, DS, P0, CSz, IPos, Unp, Sz, Crc : LongInt;
Begin
  MtErr := 0;
  MtSrcStart(SrcH);
  MtAwStart(OutH);
  Case C Of
    CZ_GZIP :
      Begin
        MtAwB($1F); MtAwB($8B); MtAwB(8); MtAwB(0);
        MtAw32(0);
        MtAwB(0); MtAwB(3);
        MtDeflate(6);
        MtAw32(MtSrcCrcVal);
        MtAw32(MtSrcN);
      End;
    CZ_BZIP2 :
      Begin
        MtWB := 0; MtWC := 0;
        MtBzip2(9);
      End;
    CZ_COMPRESS :
      Begin
        MtAwB($1F); MtAwB($9D); MtAwB($80 Or 16);
        MtWB := 0; MtWC := 0;
        MtPullRle := False;
        MtLzwEncode(16);
        MtLFlush;
      End;
    CZ_XZ :
      Begin
        DS := (20 - 12) * 2;
        MtAwB($FD); MtAwStr('7zXZ'); MtAwB(0);
        MtAwB(0); MtAwB(1);
        MtHdr[0] := 0; MtHdr[1] := 1;
        MtAw32(MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, 2) Xor LongInt($FFFFFFFF));
        MtHdr[0] := 2; MtHdr[1] := 0; MtHdr[2] := $21; MtHdr[3] := 1; MtHdr[4] := DS;
        MtHdr[5] := 0; MtHdr[6] := 0; MtHdr[7] := 0;
        MtWr32(@MtHdr, 8, MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, 8) Xor LongInt($FFFFFFFF));
        MtAwBlk(@MtHdr, 12);
        P0 := MtAwTell;
        Unp := MtLzma2Enc(20, 24, True);
        CSz := MtAwTell - P0;
        K := CSz And 3;
        If K <> 0 Then For K := K To 3 Do MtAwB(0);
        MtAw32(MtSrcCrcVal);
        IPos := MtAwTell;
        DS := 0;
        MtHdr[DS] := 0; Inc(DS);
        MtHdr[DS] := 1; Inc(DS);
        K := 12 + CSz + 4;
        Repeat
          MtHdr[DS] := K And $7F; K := K Shr 7;
          If K <> 0 Then MtHdr[DS] := MtHdr[DS] Or $80;
          Inc(DS);
        Until K = 0;
        K := Unp;
        Repeat
          MtHdr[DS] := K And $7F; K := K Shr 7;
          If K <> 0 Then MtHdr[DS] := MtHdr[DS] Or $80;
          Inc(DS);
        Until K = 0;
        While (DS And 3) <> 0 Do Begin MtHdr[DS] := 0; Inc(DS); End;
        MtWr32(@MtHdr, DS, MtCrc32Buf(LongInt($FFFFFFFF), @MtHdr, DS) Xor LongInt($FFFFFFFF));
        Inc(DS, 4);
        MtAwBlk(@MtHdr, DS);
        MtWr32(@MtHdr, 4, DS Div 4 - 1);
        MtHdr[8] := 0; MtHdr[9] := 1;
        MtWr32(@MtHdr, 0, MtCrc32Buf(LongInt($FFFFFFFF), PMtBytes(@MtHdr[4]), 6) Xor LongInt($FFFFFFFF));
        MtHdr[10] := Ord('Y'); MtHdr[11] := Ord('Z');
        MtAwBlk(@MtHdr, 12);
        If IPos = 0 Then ;
      End;
    CZ_LZMA :
      Begin
        Sz := FSize(SrcH);
        MtSrcStart(SrcH);
        MtAwB($5D); MtAw32(LongInt(1) Shl 20);
        MtAw32(Sz); MtAw32(0);
        MtLzma1Enc(20, 24, True, False);
      End;
    CZ_LZIP :
      Begin
        MtAwStr('LZIP'); MtAwB(1); MtAwB(20);
        P0 := MtAwTell;
        MtLzma1Enc(20, 24, True, True);
        CSz := MtAwTell - P0;
        Crc := MtSrcCrcVal;
        MtAw32(Crc);
        MtAw32(MtSrcN); MtAw32(0);
        MtAw32(CSz + 26); MtAw32(0);
      End;
  Else
    MtErr := AE_METHOD;
  End;
  MtAwFlush;
  CompressTo := MtErr = 0;
End;

{ --- programmes externes (-I, --to-command) --- }

{ lance Cmd avec l'entree standard InH et la sortie standard OutH (-1 :
  inchangees) et les variables Env ("NOM=VALEUR" dans une liste) ; rend
  le code de sortie (-1 : lancement impossible) }
Function RunCmd(Const Cmd, InName, OutName : String; Var Env : TSList) : LongInt;
{$IFDEF OS2PC}
Var Obj : Array[0..259] Of Char; Arg : Array[0..767] Of Char; EnvB : PMtBytes;
    Res : Array[0..1] Of LongInt; Prog, Args, S : String; K, P, R, InH, OutH, SaveIn, SaveOut, EnvSz : LongInt;
Begin
  RunCmd := -1;
  Prog := GetEnvS('COMSPEC');
  If Prog = '' Then Prog := 'CMD.EXE';
  Args := '/C ' + Cmd;
  FillChar(Arg, SizeOf(Arg), 0);
  For K := 1 To Length(Prog) Do Arg[K - 1] := Prog[K];
  P := Length(Prog) + 1;
  For K := 1 To Length(Args) Do Arg[P + K - 1] := Args[K];
  EnvSz := 2;
  For K := 0 To Env.N - 1 Do Inc(EnvSz, Length(SLGet(Env, K)) + 1);
  GetMem(EnvB, EnvSz);
  P := 0;
  For K := 0 To Env.N - 1 Do
  Begin
    S := SLGet(Env, K);
    For R := 1 To Length(S) Do Begin EnvB^[P] := Ord(S[R]); Inc(P); End;
    EnvB^[P] := 0; Inc(P);
  End;
  EnvB^[P] := 0; EnvB^[P + 1] := 0;
  InH := -1; OutH := -1;
  SaveIn := KrnTaskCtl(144, -10, 0, 0);
  SaveOut := KrnTaskCtl(144, -11, 0, 0);
  If InName <> '' Then
  Begin
    InH := FOpenRead(InName);
    If InH >= 0 Then SetStdHandle(-10, InH);
  End;
  If OutName <> '' Then
  Begin
    OutH := FCreate(OutName);
    If OutH >= 0 Then SetStdHandle(-11, OutH);
  End;
  Res[0] := 0; Res[1] := 0;
  FillChar(Obj, SizeOf(Obj), 0);
  If Env.N > 0 Then R := DosExecPgm(LongInt(@Obj), 256, 0, LongInt(@Arg), LongInt(EnvB), LongInt(@Res), MtZ(Prog))
  Else R := DosExecPgm(LongInt(@Obj), 256, 0, LongInt(@Arg), 0, LongInt(@Res), MtZ(Prog));
  If InName <> '' Then SetStdHandle(-10, SaveIn);
  If OutName <> '' Then SetStdHandle(-11, SaveOut);
  If InH >= 0 Then FClose(InH);
  If OutH >= 0 Then FClose(OutH);
  FreeMem(EnvB, EnvSz);
  If R = 0 Then RunCmd := Res[1];
End;
{$ELSE}
Var C : AnsiString; S, V : String; K, P, R : LongInt;

  Function ShQ(Const X : String) : String;
  Var T : String; I : LongInt;
  Begin
    T := '''';
    For I := 1 To Length(X) Do
      If X[I] = '''' Then T := T + '''\''''' Else T := T + X[I];
    ShQ := T + '''';
  End;

Begin
  C := '';
  For K := 0 To Env.N - 1 Do
  Begin
    S := SLGet(Env, K);
    P := Pos('=', S);
    V := Copy(S, P + 1, 255);
    C := C + 'export ' + Copy(S, 1, P - 1) + '=' + ShQ(V) + '; ';
  End;
  C := C + '( ' + Cmd + ' )';
  If InName <> '' Then C := C + ' < ' + ShQ(InName);
  If OutName <> '' Then C := C + ' > ' + ShQ(OutName);
  R := fpSystem(C);
  If R = -1 Then RunCmd := -1 Else RunCmd := (R Shr 8) And 255;
End;
{$ENDIF}

{ ouverture de l'archive en lecture : decompression automatique dans un
  fichier temporaire ; rend le handle du TAR et dit s'il est positionnable }
Var
  ArcComp : LongInt;        { compression detectee }

Function OpenArchiveRead(Const Name : String; Var Seekable : Boolean) : LongInt;
Var H, N, C, T, Tmp2H, K : LongInt; TN, TN2 : String; Peek : TBlk; Empty : TSList;
Begin
  Seekable := True;
  ArcComp := CZ_NONE;
  If Name = '-' Then
  Begin
    H := 0;
    If IsTty(0) Then
    Begin
      Error('Refus de lire l''archive depuis le terminal (option -f manquante ?)');
      FailMsg;
      Quit(2);
    End;
    { l'entree standard est recopiee dans un fichier temporaire }
    T := TempCreate('', TN);
    Repeat
      N := FRead(0, MtSrcBuf, MtBufSz);
      If N > 0 Then
        If FWrite(T, MtSrcBuf, N) <> N Then Fatal('Impossible d'''#130'crire le fichier temporaire ' + TN);
    Until N <= 0;
    FClose(T);
    H := FOpenRead(TN);
  End
  Else
  Begin
    H := FOpenRead(ToDisk(Name));
    If H < 0 Then
    Begin
      If FIsDir(ToDisk(Name)) Then Error(Name + ' : Impossible de lire : C''est un r'#130'pertoire')
      Else Error(Name + ' : Impossible d''ouvrir : ' + SysErrText);
      FailMsg;
      Quit(2);
    End;
  End;
  If Compress = CZ_PROG Then
  Begin
    FClose(H);
    If OptRestrict Then Fatal('l''option -I n''est pas permise avec --restrict');
    T := TempCreate('', TN2);
    FClose(T);
    SLInit(Empty);
    If Name = '-' Then K := RunCmd(CompProg + ' -d', TN, TN2, Empty)
    Else K := RunCmd(CompProg + ' -d', ToDisk(Name), TN2, Empty);
    If K <> 0 Then
    Begin
      Error('Le programme de d'#130'compression ' + Q(CompProg) + ' a '#130'chou'#130' (code ' + IStr(K) + ')');
      FailMsg;
      Quit(2);
    End;
    H := FOpenRead(TN2);
    ArcComp := CZ_PROG;
    OpenArchiveRead := H;
    Exit;
  End;
  N := FRead(H, @Peek, 512);
  FSeek(H, 0);
  C := DetectComp(@Peek, N);
  If (C = CZ_ZSTD) Or (C = CZ_LZOP) Then
  Begin
    Error(CompMsg(C));
    FailMsg;
    Quit(2);
  End;
  If C <> CZ_NONE Then
  Begin
    ArcComp := C;
    Tmp2H := TempCreate('', TN2);
    If Not Decompress(C, H, Tmp2H) Then
    Begin
      FClose(Tmp2H);
      Case MtErr Of
        AE_CRC : Error('Archive ' + CompName(C) + ' endommag'#130'e (contr'#147'le CRC ou taille incorrects)');
        AE_MEM : Error('M'#130'moire insuffisante pour d'#130'compresser l''archive');
        AE_WRITE : Error('Impossible d'''#130'crire le fichier temporaire (disque plein ?)');
      Else
        Error('Archive ' + CompName(C) + ' invalide ou tronqu'#130'e');
      End;
      FailMsg;
      Quit(2);
    End;
    FClose(Tmp2H);
    FClose(H);
    H := FOpenRead(TN2);
  End;
  OpenArchiveRead := H;
End;

{ --------------------------------------------------------------------
  Affichage (-t, -v)
  -------------------------------------------------------------------- }

Var
  LastReadPos : LongInt;
  UgsWidth : LongInt;
  SubCmd : String[12];
  VerifyPass : Boolean;

Function ModeStr(Typ : Char; M : LongInt) : String;
Var S : String;

  Function Bit(V : LongInt; C : Char) : Char;
  Begin
    If (M And V) <> 0 Then Bit := C Else Bit := '-';
  End;

Begin
  Case Typ Of
    '0', 'S', #0 : S := '-';
    '7' : S := 'C';
    '1' : S := 'h';
    '2' : S := 'l';
    '3' : S := 'c';
    '4' : S := 'b';
    '5', 'D' : S := 'd';
    '6' : S := 'p';
    'V' : S := 'V';
    'M' : S := 'M';
    'N' : S := 'N';
  Else
    S := '?';
  End;
  S := S + Bit($100, 'r') + Bit($80, 'w') + Bit($40, 'x');
  S := S + Bit($20, 'r') + Bit($10, 'w') + Bit($8, 'x');
  S := S + Bit($4, 'r') + Bit($2, 'w') + Bit($1, 'x');
  If (M And $800) <> 0 Then If S[4] = 'x' Then S[4] := 's' Else S[4] := 'S';
  If (M And $400) <> 0 Then If S[7] = 'x' Then S[7] := 's' Else S[7] := 'S';
  If (M And $200) <> 0 Then If S[10] = 'x' Then S[10] := 't' Else S[10] := 'T';
  ModeStr := S;
End;

Procedure PrintLong(Var E : TEnt; Const Shown : String);
Var Us, Gs, Sz, L : String; Pad : LongInt; M : LongInt;
Begin
  M := E.Mode;
  If (E.Typ = 'V') Or (E.Typ = 'M') Then M := 0;
  If OptNumeric Or (E.UName = '') Then Us := IStr(E.Uid) Else Us := E.UName;
  If OptNumeric Or (E.GName = '') Then Gs := IStr(E.Gid) Else Gs := E.GName;
  If (E.Typ = '3') Or (E.Typ = '4') Then Sz := IStr(E.DevMaj) + ',' + IStr(E.DevMin)
  Else If E.Sparse <> 0 Then Sz := IStr(E.RealSize)
  Else Sz := IStr(E.Size);
  Pad := Length(Us) + 1 + Length(Gs) + 1 + Length(Sz);
  If Pad > UgsWidth Then UgsWidth := Pad;
  L := ModeStr(E.Typ, M) + ' ' + Us + '/' + Gs + ' ' + PadL(Sz, UgsWidth - Pad + Length(Sz)) + ' ' +
       TimeStr(E.MTime, OptFullTime) + ' ' + QuoteName(Shown);
  Case E.Typ Of
    '1' : L := L + ' lien vers ' + QuoteName(E.Link);
    '2' : L := L + ' -> ' + QuoteName(E.Link);
    'V' : L := L + '--En-t'#136'te de volume--';
    'M' : L := L + '--Suite ' + #133 + ' l''octet ' + IStr(E.Size) + '--';
  End;
  LstLn(CpOut(L));
End;

Procedure BlockPrefix(Var E : TEnt);
Begin
  If OptBlockNum Then LstS('bloc ' + IStr(E.HdrPos Div 512) + ' : ');
End;

{ nom de membre tel qu'affiche apres -v en creation et extraction }
Procedure VerboseName(Var E : TEnt; Const Shown : String);
Var S : String;
Begin
  If Verbose = 0 Then Exit;
  BlockPrefix(E);
  If VerifyPass Then LstS(CpOut('V'#130'rifier '));
  If Verbose >= 2 Then PrintLong(E, Shown)
  Else
  Begin
    S := QuoteName(Shown);
    LstLn(S);
  End;
End;

{ --------------------------------------------------------------------
  Donnees d'un membre : lecture logique (fichiers creux reconstitues)
  -------------------------------------------------------------------- }

Var
  LrStored : LongInt;       { octets stockes restants }
  LrPad : LongInt;          { bourrage apres les donnees }
  LrSparse : Boolean;
  LrIdx : LongInt;          { region courante de la carte }
  LrLogical : LongInt;      { position logique }
  LrReal : LongInt;
  LrRegLeft : LongInt;      { octets restants dans la region courante }

Procedure LrStart(Var E : TEnt);
Var B : TBlk; S : String; K, N, V, Cnt, Got : LongInt; Ok : Boolean; Nums : TSList;
Begin
  LrStored := E.Size;
  LrPad := ((E.Size + 511) And Not 511) - E.Size;
  LrSparse := E.Sparse <> 0;
  LrLogical := 0; LrIdx := 0; LrRegLeft := 0;
  LrReal := E.RealSize;
  If E.Sparse = 3 Then
  Begin
    { pax 1.0 : carte en tete des donnees, nombres decimaux et LF }
    SpN := 0;
    SLInit(Nums);
    S := ''; Cnt := -1; Got := 0;
    While LrStored >= 512 Do
    Begin
      If TrRead(@B, 512) < 512 Then Break;
      Dec(LrStored, 512);
      For K := 0 To 511 Do
        If B[K] = 10 Then
        Begin
          V := SToI(S, Ok);
          S := '';
          If Cnt < 0 Then Cnt := V * 2 Else Begin SLAdd(Nums, IStr(V)); Inc(Got); End;
        End
        Else S := S + Chr(B[K]);
      If (Cnt >= 0) And (Got >= Cnt) Then Break;
    End;
    N := 0;
    While N + 1 < Nums.N Do
    Begin
      SpAdd(SToI(SLGet(Nums, N), Ok), SToI(SLGet(Nums, N + 1), Ok));
      Inc(N, 2);
    End;
    SLFree(Nums);
  End;
  If LrSparse And (SpN = 0) Then LrSparse := False;
  If Not LrSparse Then LrReal := LrStored;
End;

{ lit jusqu'a N octets logiques ; 0 a la fin }
Function LrRead(P : PMtBytes; N : LongInt) : LongInt;
Var K, Z : LongInt;
Begin
  LrRead := 0;
  If Not LrSparse Then
  Begin
    If N > LrStored Then N := LrStored;
    If N <= 0 Then Exit;
    K := TrRead(P, N);
    Dec(LrStored, K);
    Inc(LrLogical, K);
    If K < N Then
    Begin
      Error('Fin de fichier inattendue dans l''archive');
      LrStored := 0;
    End;
    LrRead := K;
    Exit;
  End;
  If LrLogical >= LrReal Then Exit;
  If LrRegLeft > 0 Then
  Begin
    If N > LrRegLeft Then N := LrRegLeft;
    K := TrRead(P, N);
    Dec(LrStored, K); Dec(LrRegLeft, K); Inc(LrLogical, K);
    If K < N Then Begin Error('Fin de fichier inattendue dans l''archive'); LrReal := LrLogical; End;
    LrRead := K;
    Exit;
  End;
  { zeros jusqu'a la region suivante (ou la fin) }
  While (LrIdx < SpN) And (SpLen^[LrIdx] = 0) And (SpOff^[LrIdx] <= LrLogical) Do Inc(LrIdx);
  If (LrIdx < SpN) And (SpOff^[LrIdx] <= LrLogical) Then
  Begin
    LrRegLeft := SpLen^[LrIdx];
    Inc(LrIdx);
    LrRead := LrRead(P, N);
    Exit;
  End;
  If LrIdx < SpN Then Z := SpOff^[LrIdx] - LrLogical Else Z := LrReal - LrLogical;
  If Z > N Then Z := N;
  If Z <= 0 Then Exit;
  FillChar(P^[0], Z, 0);
  Inc(LrLogical, Z);
  LrRead := Z;
End;

Procedure LrFinish;
Begin
  TrSkip(LrStored + LrPad);
  LrStored := 0; LrPad := 0;
End;

{ --------------------------------------------------------------------
  Lecture de l'archive : -t, -x, -d
  -------------------------------------------------------------------- }

Type
  TDelay = Record
    Name : String;
    MTime, Mode : LongInt;
  End;

Var
  DelayDirs : TSList;          { "mtime mode nom" }
  DelayLinks : TSList;         { "nom" + #0 + "cible" (OS2-Zero) }

Function AskUser(Const Prompt : String) : Boolean;
Var B : Array[0..0] Of Byte; S : String; N : LongInt;
Begin
  LstFlush;
  RawErr(CpOut(Prompt) + ' ');
  S := '';
  Repeat
    N := FRead(0, @B, 1);
    If N <= 0 Then Break;
    If (B[0] = 10) Or (B[0] = 13) Then
    Begin
      If S <> '' Then Break;
      If B[0] = 10 Then Break;
      Continue;
    End;
    S := S + Chr(B[0]);
  Until Length(S) > 80;
  AskUser := (S <> '') And (UpCase(S[1]) In ['Y', 'O']);
End;

Function FmtName(F : LongInt) : String;
Begin
  Case F Of
    FM_V7 : FmtName := 'v7';
    FM_OLDGNU : FmtName := 'oldgnu';
    FM_GNU : FmtName := 'gnu';
    FM_USTAR : FmtName := 'ustar';
    FM_PAX : FmtName := 'posix';
  Else
    FmtName := 'gnu';
  End;
End;

{ nom sur le disque d'un membre a extraire ('' : sauter) }
Function TargetName(Const N0 : String; Kind : Char; Var Disk : String) : Boolean;
Var N : String;
Begin
  TargetName := False;
  N := N0;
  If StripComp > 0 Then
  Begin
    N := StripName(N, StripComp);
    If N = '' Then Exit;
  End;
  If NXf > 0 Then N := Transform(N, Kind);
  If N = '' Then Exit;
  If Not OptAbsolute And HasDotDot(N) Then
  Begin
    { comme GNU tar : prefixe signale, puis le membre est refuse }
    N := SaferName(N, Kind <> 'r');
    Error(N0 + ' : le nom du membre contient ' + Q('..'));
    Exit;
  End;
  N := SaferName(N, Kind <> 'r');
  If OptOneTop And Not OptToStdout Then
    If Not StartsWith(N, OneTopDir + '/') And (N <> OneTopDir) Then N := OneTopDir + '/' + N;
  Disk := JoinDisk(BaseDir, N);
  { "rep/" -> "rep" }
  While (Length(Disk) > 1) And ((Disk[Length(Disk)] = '\') Or (Disk[Length(Disk)] = '/')) Do Delete(Disk, Length(Disk), 1);
  TargetName := True;
End;

Procedure MakeParents(Const Disk : String);
Var D : String;
Begin
  D := MtDirName(Disk);
  If (D <> '') And Not FIsDir(D) Then MtMakePath(D);
End;

{ nom de sauvegarde (--backup) }
Function BackupName(Const N : String) : String;
Var K : LongInt; S, Sfx : String; Num : Boolean;
Begin
  Sfx := BackupSuffix;
  If Sfx = '' Then Sfx := GetEnvS('SIMPLE_BACKUP_SUFFIX');
  If Sfx = '' Then Sfx := '~';
  Num := BackupMode = 2;
  If BackupMode = 3 Then Num := FExists(N + '.~1~');
  If Not Num Then Begin BackupName := N + Sfx; Exit; End;
  K := 1;
  Repeat
    S := N + '.~' + IStr(K) + '~';
    Inc(K);
  Until Not FExists(S) Or (K > 9999);
  BackupName := S;
End;

{ prepare l'ecriture de Disk ; Faux : ne pas extraire }
Function PrepareTarget(Const Disk, Shown : String; Var E : TEnt) : Boolean;
Var St : TStat; B : String;
Begin
  PrepareTarget := True;
  If Not DoStat(Disk, False, St) Then
  Begin
    MakeParents(Disk);
    Exit;
  End;
  If (E.Typ = '5') And (St.Kind = '5') Then Exit;
  If OptKeepOld Then
  Begin
    If St.Kind <> '5' Then
    Begin
      Error(Shown + ' : Impossible d''ouvrir : Le fichier existe');
      PrepareTarget := False;
      Exit;
    End;
  End;
  If OptSkipOld Then
  Begin
    If WarnEnabled('existing-file') And (Verbose > 0) Then Warn(Shown + ' : fichier existant non remplac'#130);
    PrepareTarget := False;
    Exit;
  End;
  If OptKeepNewer And (St.Kind <> '5') And (St.MTime >= E.MTime) Then
  Begin
    If WarnEnabled('ignore-newer') Then Warn('Le fichier actuel ' + Q(Shown) + ' est plus r'#130'cent ou de m'#136'me date');
    PrepareTarget := False;
    Exit;
  End;
  If St.Kind = '5' Then
  Begin
    If OptRecUnlink Then RemoveTree(Disk)
    Else
    Begin
      Error(Shown + ' : Impossible d''ouvrir : C''est un r'#130'pertoire');
      PrepareTarget := False;
    End;
    Exit;
  End;
  If BackupMode > 0 Then
  Begin
    B := BackupName(Disk);
    FDelete(B);
    ClearRO(Disk);
    If Not FRename(Disk, B) Then
    Begin
      Error(Shown + ' : Impossible de renommer en ' + Q(B));
      PrepareTarget := False;
    End;
    Exit;
  End;
  If Not RemoveAny(Disk) Then
  Begin
    { --keep-old-files non demande : on essaie d'ecraser quand meme }
    ClearRO(Disk);
  End;
End;

{ proprietaire, mode et date d'un fichier extrait }
Procedure SetAttrs(Const Disk : String; Var E : TEnt; IsDir : Boolean);
Var M, U, G, Um : LongInt;
Begin
  {$IFNDEF OS2PC}
  If IsRoot And Not OptNoSameOwner Or OptSameOwner Then
  Begin
    U := E.Uid; G := E.Gid;
    If Not OptNumeric Then
    Begin
      If (E.UName <> '') And (UserId(E.UName) >= 0) Then U := UserId(E.UName);
      If (E.GName <> '') And (GroupId(E.GName) >= 0) Then G := GroupId(E.GName);
    End;
    fpChown(MtPC(Disk), U, G);
  End;
  M := E.Mode;
  If Not (OptSamePerm Or (IsRoot And Not OptNoSamePerm)) Then
  Begin
    Um := fpUmask(0);
    fpUmask(Um);
    M := M And Not Um;
  End;
  SetFileMode(Disk, M);
  {$ELSE}
  U := 0; G := 0; Um := 0;
  M := E.Mode;
  If Not IsDir Then SetFileMode(Disk, M);
  {$ENDIF}
  If Not OptTouch And Not IsDir Then SetFileTime(Disk, E.MTime);
End;

Procedure EnvAdd(Var L : TSList; Const K, V : String);
Begin
  SLAdd(L, K + '=' + V);
End;

{ nom du membre apres --strip-components et --transform }
Function XfName(Const N0 : String) : String;
Var N : String;
Begin
  N := N0;
  If StripComp > 0 Then N := StripName(N, StripComp);
  If (N <> '') And (NXf > 0) Then N := Transform(N, 'r');
  XfName := N;
End;

Procedure CommandEntry(Var E : TEnt; Const Name : String);
Var T, K : LongInt; TN, TmpN : String; Env : TSList; B : PMtBytes; N : LongInt;
Begin
  If OptRestrict Then Fatal('l''option --to-command n''est pas permise avec --restrict');
  T := TempCreate('', TN);
  B := MtSrcBuf;
  LrStart(E);
  Repeat
    N := LrRead(B, MtBufSz);
    If N > 0 Then FWrite(T, B, N);
  Until N <= 0;
  LrFinish;
  FClose(T);
  SLInit(Env);
  EnvAdd(Env, 'TAR_FILETYPE', 'f');
  EnvAdd(Env, 'TAR_MODE', OctS(E.Mode, 4));
  EnvAdd(Env, 'TAR_FILENAME', Name);
  EnvAdd(Env, 'TAR_REALNAME', E.Name);
  EnvAdd(Env, 'TAR_UNAME', E.UName);
  EnvAdd(Env, 'TAR_GNAME', E.GName);
  EnvAdd(Env, 'TAR_ATIME', IStr(E.MTime));
  EnvAdd(Env, 'TAR_MTIME', IStr(E.MTime));
  EnvAdd(Env, 'TAR_CTIME', IStr(E.MTime));
  If E.Sparse <> 0 Then EnvAdd(Env, 'TAR_SIZE', IStr(E.RealSize)) Else EnvAdd(Env, 'TAR_SIZE', IStr(E.Size));
  EnvAdd(Env, 'TAR_UID', IStr(E.Uid));
  EnvAdd(Env, 'TAR_GID', IStr(E.Gid));
  EnvAdd(Env, 'TAR_VERSION', TarVer);
  EnvAdd(Env, 'TAR_ARCHIVE', ArchName);
  EnvAdd(Env, 'TAR_BLOCKING_FACTOR', IStr(BlockFactor));
  EnvAdd(Env, 'TAR_VOLUME', '1');
  EnvAdd(Env, 'TAR_FORMAT', FmtName(E.Fmt));
  EnvAdd(Env, 'TAR_SUBCOMMAND', SubCmd);
  {$IFDEF OS2PC}
  { le bloc d'environnement remplace celui du parent : on y recopie
    les variables utiles a CMD.EXE }
  For K := 1 To 9 Do
  Begin
    Case K Of
      1 : TmpN := 'PATH'; 2 : TmpN := 'DPATH'; 3 : TmpN := 'COMSPEC'; 4 : TmpN := 'TEMP';
      5 : TmpN := 'TMP'; 6 : TmpN := 'HOME'; 7 : TmpN := 'USER'; 8 : TmpN := 'PROMPT';
      9 : TmpN := 'TZ';
    End;
    If GetEnvS(TmpN) <> '' Then EnvAdd(Env, TmpN, GetEnvS(TmpN));
  End;
  {$ENDIF}
  LstFlush;
  K := RunCmd(ToCommand, TN, '', Env);
  SLFree(Env);
  TempDone(TN);
  If K <> 0 Then
  Begin
    If K < 0 Then Error(Q(ToCommand) + ' : impossible de lancer la commande')
    Else If Not OptIgnCmdErr Then Error(Name + ' : la commande ' + Q(ToCommand) + ' s''est termin'#130'e avec le code ' + IStr(K));
  End;
End;

{ extraction d'un membre }
Procedure ExtractEntry(Var E : TEnt);
Var Disk, LDisk, Shown, Tgt : String; H, N, W : LongInt; B : PMtBytes; Ok : Boolean; St : TStat;
Begin
  Shown := E.Name;
  If OptShowXf Then
  Begin
    Shown := E.Name;
    If StripComp > 0 Then Shown := StripName(Shown, StripComp);
    If NXf > 0 Then Shown := Transform(Shown, 'r');
  End;
  If E.Typ = 'V' Then
  Begin
    VerboseName(E, E.Name);
    SkipData(E);
    Exit;
  End;
  If E.Typ = 'M' Then
  Begin
    Warn(E.Name + ' : suite d''un volume pr'#130'c'#130'dent ignor'#130'e (archives multivolumes non prises en charge)');
    SkipData(E);
    Exit;
  End;
  If Not TargetName(E.Name, 'r', Disk) Then Begin SkipData(E); Exit; End;
  If OptInteractive Then
    If Not AskUser('extraire ' + Q(Shown) + ' ?') Then Begin SkipData(E); Exit; End;
  VerboseName(E, Shown);
  B := MtSrcBuf;
  { -O : contenu vers la sortie standard }
  If OptToStdout Then
  Begin
    If (E.Typ = '0') Or (E.Typ = '7') Or (E.Typ = 'S') Then
    Begin
      LstFlush;
      LrStart(E);
      Repeat
        N := LrRead(B, MtBufSz);
        If N > 0 Then FWrite(1, B, N);
      Until N <= 0;
      LrFinish;
    End
    Else SkipData(E);
    Exit;
  End;
  If ToCommand <> '' Then
  Begin
    If (E.Typ = '0') Or (E.Typ = '7') Or (E.Typ = 'S') Then CommandEntry(E, XfName(E.Name))
    Else SkipData(E);
    Exit;
  End;
  Case E.Typ Of
    '5', 'D' :
      Begin
        SkipData(E);
        If Not PrepareTarget(Disk, Shown, E) Then Exit;
        If Not FIsDir(Disk) Then
          If Not MtMakePath(Disk) Then
          Begin
            Error(Shown + ' : Impossible de cr'#130'er le r'#130'pertoire : ' + SysErrText);
            Exit;
          End;
        If Not OptNoOverDir Or (DelayDirs.N >= 0) Then
          SLAdd(DelayDirs, IStr(E.MTime) + ' ' + IStr(E.Mode) + ' ' + Disk);
      End;
    '1' :
      Begin
        SkipData(E);
        If Not TargetName(E.Link, 'h', LDisk) Then
        Begin
          Error(Shown + ' : Impossible de cr'#130'er le lien physique : cible vide');
          Exit;
        End;
        If Not PrepareTarget(Disk, Shown, E) Then Exit;
        {$IFNDEF OS2PC}
        MtZ2(Disk);
        If fpLink(MtPC(LDisk), PChar(@MtZBuf2)) = 0 Then Exit;
        {$ENDIF}
        If Not CopyFile(LDisk, Disk) Then
          Error(Shown + ' : Impossible de cr'#130'er un lien vers ' + Q(E.Link) + ' : ' + SysErrText)
        Else If DoStat(LDisk, True, St) Then SetFileTime(Disk, St.MTime);
      End;
    '2' :
      Begin
        SkipData(E);
        If Not PrepareTarget(Disk, Shown, E) Then Exit;
        {$IFNDEF OS2PC}
        MtZ2(E.Link);
        If fpSymlink(PChar(@MtZBuf2), MtPC(Disk)) <> 0 Then
          Error(Shown + ' : Impossible de cr'#130'er le lien symbolique vers ' + Q(E.Link));
        {$ELSE}
        SLAdd(DelayLinks, Disk + #0 + E.Link + #0 + Shown);
        DelayLinks.V^[DelayLinks.N - 1] := E.MTime;
        {$ENDIF}
      End;
    '3', '4', '6' :
      Begin
        SkipData(E);
        If Not PrepareTarget(Disk, Shown, E) Then Exit;
        {$IFNDEF OS2PC}
        If E.Typ = '6' Then Ok := fpMkFifo(MtPC(Disk), E.Mode) = 0
        Else Ok := False;
        If Not Ok Then Error(Shown + ' : Impossible de cr'#130'er le fichier sp'#130'cial')
        Else SetAttrs(Disk, E, False);
        {$ELSE}
        Ok := False;
        Warn(Shown + ' : fichier sp'#130'cial (p'#130'riph'#130'rique ou tube) non extrait sous OS2-Zero');
        {$ENDIF}
      End;
  Else
    Begin
      If Not ((E.Typ = '0') Or (E.Typ = '7') Or (E.Typ = 'S')) Then
        Warn(Shown + ' : type de fichier inconnu ' + Q(E.Typ) + ', extrait comme un fichier ordinaire');
      If Not PrepareTarget(Disk, Shown, E) Then Begin SkipData(E); Exit; End;
      H := FCreate(Disk);
      If H < 0 Then
      Begin
        ClearRO(Disk);
        H := FCreate(Disk);
      End;
      If H < 0 Then
      Begin
        Error(Shown + ' : Impossible d''ouvrir : ' + SysErrText);
        SkipData(E);
        Exit;
      End;
      LrStart(E);
      Ok := True;
      Repeat
        N := LrRead(B, MtBufSz);
        If N > 0 Then
        Begin
          W := FWrite(H, B, N);
          If (W <> N) And Ok Then
          Begin
            Error(Shown + ' : Impossible d'''#130'crire : disque plein ?');
            Ok := False;
          End;
        End;
      Until N <= 0;
      LrFinish;
      FClose(H);
      SetAttrs(Disk, E, False);
    End;
  End;
  Tgt := '';
End;

{ fin de l'extraction : dates des repertoires, liens symboliques }
Procedure FinishExtract;
Var K, P, Q2 : LongInt; S, Nm, Tg, Shown, Src : String; T, M : LongInt; Ok : Boolean; St : TStat; E : TEnt;
Begin
  {$IFDEF OS2PC}
  For K := 0 To DelayLinks.N - 1 Do
  Begin
    S := SLGet(DelayLinks, K);
    P := Pos(#0, S);
    Nm := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    Q2 := Pos(#0, S);
    Tg := Copy(S, 1, Q2 - 1);
    Shown := Copy(S, Q2 + 1, 255);
    If IsAbsDisk(Tg) Then Src := ToDisk(Tg) Else Src := JoinDisk(MtDirName(Nm), Tg);
    If DoStat(Src, True, St) And (St.Kind = '0') Then
    Begin
      If CopyFile(Src, Nm) Then
      Begin
        SetFileTime(Nm, St.MTime);
        If Verbose > 1 Then Warn(Shown + ' : lien symbolique remplac'#130' par une copie de ' + Q(Tg));
      End
      Else Error(Shown + ' : Impossible de copier ' + Q(Tg));
    End
    Else If WarnEnabled('symlink-cast') Then
      Warn(Shown + ' : lien symbolique vers ' + Q(Tg) + ' non recr'#130#130' (OS2-Zero n''a pas de liens symboliques)');
  End;
  {$ENDIF}
  If OptTouch Then Exit;
  For K := DelayDirs.N - 1 DownTo 0 Do
  Begin
    S := SLGet(DelayDirs, K);
    P := Pos(' ', S);
    T := SToI(Copy(S, 1, P - 1), Ok);
    Delete(S, 1, P);
    P := Pos(' ', S);
    M := SToI(Copy(S, 1, P - 1), Ok);
    Delete(S, 1, P);
    {$IFNDEF OS2PC}
    FillChar(E, SizeOf(E), 0);
    E.Mode := M; E.MTime := T;
    SetAttrs(S, E, True);
    SetFileTime(S, T);
    {$ELSE}
    E.Mode := M;
    SetFileTime(S, T);
    {$ENDIF}
  End;
End;

{ comparaison (-d) }
Procedure DiffMsg(Const Name, What : String);
Begin
  LstLn(CpOut(QuoteName(Name) + ' : ' + What));
  SetDiff;
End;

Function TimesDiffer(A, B : LongInt) : Boolean;
Begin
  {$IFDEF OS2PC}
  TimesDiffer := Abs(A - B) > 2;     { dates DOS : 2 secondes }
  {$ELSE}
  TimesDiffer := A <> B;
  {$ENDIF}
End;

Procedure DiffEntry(Var E : TEnt);
Var Disk, LDisk : String; St, St2 : TStat; H, N, M, K : LongInt; Diff : Boolean; B, C : PMtBytes;
Begin
  If (E.Typ = 'V') Or (E.Typ = 'M') Then Begin VerboseName(E, E.Name); SkipData(E); Exit; End;
  If Not TargetName(E.Name, 'r', Disk) Then Begin SkipData(E); Exit; End;
  VerboseName(E, E.Name);
  If Not DoStat(Disk, False, St) Then
  Begin
    Warn(E.Name + ' : Avertissement : Impossible de stat : ' + SysErrText);
    SetDiff;
    SkipData(E);
    Exit;
  End;
  Case E.Typ Of
    '5', 'D' :
      Begin
        SkipData(E);
        If St.Kind <> '5' Then Begin DiffMsg(E.Name, 'Le type de fichier diff'#138're'); Exit; End;
        {$IFNDEF OS2PC}
        If (St.Mode And $FFF) <> (E.Mode And $FFF) Then DiffMsg(E.Name, 'Le mode diff'#138're');
        {$ENDIF}
      End;
    '2' :
      Begin
        SkipData(E);
        {$IFNDEF OS2PC}
        If St.Kind <> '2' Then Begin DiffMsg(E.Name, 'Le type de fichier diff'#138're'); Exit; End;
        If ReadLinkS(Disk) <> E.Link Then DiffMsg(E.Name, 'Le lien symbolique diff'#138're');
        {$ELSE}
        If St.Kind = '5' Then DiffMsg(E.Name, 'Le type de fichier diff'#138're');
        {$ENDIF}
      End;
    '1' :
      Begin
        SkipData(E);
        If TargetName(E.Link, 'h', LDisk) Then
        Begin
          If Not DoStat(LDisk, False, St2) Then DiffMsg(E.Name, 'N''est pas li'#130' ' + #133 + ' ' + QuoteName(E.Link))
          {$IFNDEF OS2PC}
          Else If (St2.Ino <> St.Ino) Or (St2.Dev <> St.Dev) Then DiffMsg(E.Name, 'N''est pas li'#130' ' + #133 + ' ' + QuoteName(E.Link))
          {$ENDIF}
          ;
        End;
      End;
    '3', '4', '6' :
      Begin
        SkipData(E);
        If St.Kind <> E.Typ Then DiffMsg(E.Name, 'Le type de fichier diff'#138're');
      End;
  Else
    Begin
      If St.Kind <> '0' Then
      Begin
        DiffMsg(E.Name, 'Le type de fichier diff'#138're');
        SkipData(E);
        Exit;
      End;
      {$IFNDEF OS2PC}
      If (St.Mode And $FFF) <> (E.Mode And $FFF) Then DiffMsg(E.Name, 'Le mode diff'#138're');
      If St.Uid <> E.Uid Then DiffMsg(E.Name, 'L''uid diff'#138're');
      If St.Gid <> E.Gid Then DiffMsg(E.Name, 'Le gid diff'#138're');
      {$ENDIF}
      If TimesDiffer(St.MTime, E.MTime) Then DiffMsg(E.Name, 'La date de modification diff'#138're');
      If ((E.Sparse = 0) And (St.Size <> E.Size)) Or ((E.Sparse <> 0) And (E.Sparse <> 3) And (St.Size <> E.RealSize)) Then
      Begin
        DiffMsg(E.Name, 'La taille diff'#138're');
        SkipData(E);
        Exit;
      End;
      H := FOpenRead(Disk);
      If H < 0 Then
      Begin
        Warn(E.Name + ' : Impossible d''ouvrir : ' + SysErrText);
        SetDiff;
        SkipData(E);
        Exit;
      End;
      B := MtSrcBuf; C := MtOutBuf;
      LrStart(E);
      If LrReal <> St.Size Then
      Begin
        FClose(H);
        LrFinish;
        DiffMsg(E.Name, 'La taille diff'#138're');
        Exit;
      End;
      Diff := False;
      Repeat
        N := LrRead(B, MtBufSz);
        If N > 0 Then
          If Not Diff Then
          Begin
            M := FRead(H, C, N);
            If M <> N Then Diff := True
            Else
              For K := 0 To N - 1 Do
                If B^[K] <> C^[K] Then Begin Diff := True; Break; End;
          End;
      Until N <= 0;
      LrFinish;
      FClose(H);
      If Diff Then DiffMsg(E.Name, 'Le contenu diff'#138're');
    End;
  End;
End;

Procedure ListEntry(Var E : TEnt);
Var S : String;
Begin
  S := E.Name;
  If OptShowXf Then
  Begin
    If StripComp > 0 Then S := StripName(S, StripComp);
    If NXf > 0 Then S := Transform(S, 'r');
    If S = '' Then Begin SkipData(E); Exit; End;
  End;
  BlockPrefix(E);
  If Verbose > 0 Then PrintLong(E, S)
  Else LstLn(CpOut(QuoteName(S)));
  SkipData(E);
End;

{ -t, -x, -d ; VerifyH : archive deja ecrite a verifier (-W) }
Procedure ReadArchive(Op : Char; VerifyH : LongInt);
Var H, K, Left : LongInt; E : TEnt; Seekable, Started, Labeled : Boolean; S : String;
Begin
  If VerifyH >= 0 Then
  Begin
    H := VerifyH;
    FSeek(H, 0);
    Seekable := True;
  End
  Else H := OpenArchiveRead(ArchName, Seekable);
  TrStart(H, Seekable);
  EntCount := 0;
  Started := StartFile = '';
  Labeled := False;
  While ReadEntry(E) Do
  Begin
    If (LabelOpt <> '') And Not Labeled And (VerifyH < 0) Then
    Begin
      Labeled := True;
      If (E.Typ <> 'V') Or Not WildMatch(LabelOpt, E.Name, 1, 1, False, True) Then
      Begin
        If E.Typ = 'V' Then Error('Le volume ' + Q(E.Name) + ' ne correspond pas ' + #133 + ' ' + Q(LabelOpt))
        Else Error('L''archive n''a pas d'''#130'tiquette correspondant ' + #133 + ' ' + Q(LabelOpt));
        FailMsg;
        Quit(2);
      End;
    End;
    If E.TooLong Then
    Begin
      Error(E.Name + '... : nom de membre de plus de 255 caract'#138'res : non pris en charge');
      SkipData(E);
      Continue;
    End;
    If (ExcludeL.N > 0) And (E.Typ <> 'V') And ExcludedBy(ExcludeL, E.Name) Then
    Begin
      SkipData(E);
      Continue;
    End;
    If Not Started Then
    Begin
      If NormName(E.Name) = NormName(StartFile) Then Started := True
      Else Begin SkipData(E); Continue; End;
    End;
    If (Members.N > 0) And (E.Typ <> 'V') Then
    Begin
      K := MatchMember(E.Name);
      If K < 0 Then Begin SkipData(E); Continue; End;
      Members.V^[K] := Members.V^[K] + 1;
      If (Occurrence > 0) And (Members.V^[K] <> Occurrence) Then Begin SkipData(E); Continue; End;
    End;
    Case Op Of
      't' : ListEntry(E);
      'x' : ExtractEntry(E);
      'd' : DiffEntry(E);
    End;
    If (Occurrence > 0) And (Members.N > 0) Then
    Begin
      Left := 0;
      For K := 0 To Members.N - 1 Do If Members.V^[K] < Occurrence Then Inc(Left);
      If Left = 0 Then Break;
    End;
  End;
  LastReadPos := TrTell;
  If Op = 'x' Then FinishExtract;
  If VerifyH < 0 Then FClose(H);
  For K := 0 To Members.N - 1 Do
  Begin
    S := SLGet(Members, K);
    If Members.V^[K] = 0 Then Error(S + ' : non trouv'#130' dans l''archive')
    Else If (Occurrence > 0) And (Members.V^[K] < Occurrence) Then
      Error(S + ' : nombre d''occurrences demand'#130' non trouv'#130' dans l''archive');
  End;
End;

{ --test-label }
Procedure TestLabel;
Var H, K : LongInt; E : TEnt; Seekable, Hit : Boolean;
Begin
  H := OpenArchiveRead(ArchName, Seekable);
  TrStart(H, Seekable);
  EntCount := 0;
  Hit := False;
  If ReadEntry(E) And (E.Typ = 'V') Then
  Begin
    If Members.N = 0 Then LstLn(CpOut(QuoteName(E.Name)))
    Else
    Begin
      For K := 0 To Members.N - 1 Do
        If WildMatch(SLGet(Members, K), E.Name, 1, 1, OptIgnCase = 1, True) Then Hit := True;
      If Hit And (Verbose > 0) Then LstLn(CpOut(QuoteName(E.Name)));
      If Not Hit Then ExitStat := 1;
    End;
  End
  Else If Members.N > 0 Then ExitStat := 1;
  FClose(H);
End;

{ --------------------------------------------------------------------
  Creation : -c, -r, -u
  -------------------------------------------------------------------- }

Var
  CurBase : String;                { -C courant pendant la creation }
  OwnPaths : TSList;               { archive et fichiers temporaires }
  OwnDev, OwnIno : Array[0..7] Of LongInt;
  NOwn : LongInt;
  TopDev : LongInt;
  HlDev, HlIno : PMtLongs;         { liens physiques deja archives }
  HlNames : TSList;
  HlCap : LongInt;
  UpdNames : TSList;               { -u : membres deja dans l'archive (V = date) }
  UpdHead : Array[0..4095] Of LongInt;
  UpdNext : PMtLongs;
  UpdCap : LongInt;
  DynEx : TSList;                  { motifs des fichiers d'exclusion (V = profondeur) }
  DynBase : TSList;
  NAdded : LongInt;
  ModeAnd, ModeOr : LongInt;
  ModeParsed : Boolean;

Function HashName(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := ((H * 31) + Ord(S[K])) And $FFFFFF;
  HashName := H And 4095;
End;

Procedure UpdAdd(Const N : String; T : LongInt);
Var NN : PMtLongs; NC, K, H : LongInt; S : String;
Begin
  S := NormName(N);
  If UpdNames.N >= UpdCap Then
  Begin
    NC := UpdCap * 2;
    If NC < 256 Then NC := 256;
    GetMem(NN, NC * 4);
    For K := 0 To UpdNames.N - 1 Do NN^[K] := UpdNext^[K];
    If UpdNext <> Nil Then FreeMem(UpdNext, UpdCap * 4);
    UpdNext := NN; UpdCap := NC;
  End;
  H := HashName(S);
  SLAdd(UpdNames, S);
  UpdNames.V^[UpdNames.N - 1] := T;
  UpdNext^[UpdNames.N - 1] := UpdHead[H];
  UpdHead[H] := UpdNames.N;
End;

{ date du membre dans l'archive (-u) ; Faux s'il n'y est pas }
Function UpdFind(Const N : String; Var T : LongInt) : Boolean;
Var K : LongInt; S : String;
Begin
  UpdFind := False;
  S := NormName(N);
  K := UpdHead[HashName(S)];
  While K > 0 Do
  Begin
    If SLGet(UpdNames, K - 1) = S Then
    Begin
      If Not UpdFind Or (UpdNames.V^[K - 1] > T) Then T := UpdNames.V^[K - 1];
      UpdFind := True;
    End;
    K := UpdNext^[K - 1];
  End;
End;

Procedure OwnAdd(Const N : String; H : LongInt);
{$IFNDEF OS2PC}
Var S : Stat;
{$ENDIF}
Begin
  SLAdd(OwnPaths, FullPath(N));
  {$IFNDEF OS2PC}
  If (NOwn < 8) And (H >= 0) And (fpFStat(H, S) = 0) Then
  Begin
    OwnDev[NOwn] := LongInt(S.st_dev); OwnIno[NOwn] := LongInt(S.st_ino);
    Inc(NOwn);
  End;
  {$ENDIF}
End;

Function IsOwnFile(Const Disk : String; Var St : TStat) : Boolean;
Var K : LongInt; F : String;
Begin
  IsOwnFile := False;
  {$IFDEF OS2PC}
  F := FullPath(Disk);
  For K := 0 To OwnPaths.N - 1 Do
    If SLGet(OwnPaths, K) = F Then IsOwnFile := True;
  {$ELSE}
  F := '';
  For K := 0 To NOwn - 1 Do
    If (OwnDev[K] = St.Dev) And (OwnIno[K] = St.Ino) Then IsOwnFile := True;
  {$ENDIF}
End;

{ --mode : octal ou symbolique (u+x,go-w,a=r...) applique au mode }
Function ApplyModeSpec(M : LongInt; IsDir : Boolean) : LongInt;
Var S, P : String; K, Who, Perm, V : LongInt; Op : Char; Ok : Boolean;
Begin
  ApplyModeSpec := M;
  If ModeSpec = '' Then Exit;
  If (ModeSpec[1] >= '0') And (ModeSpec[1] <= '7') Then
  Begin
    V := 0;
    For K := 1 To Length(ModeSpec) Do V := V * 8 + Ord(ModeSpec[K]) - 48;
    ApplyModeSpec := V And $FFF;
    Exit;
  End;
  S := ModeSpec + ',';
  Ok := True;
  While S <> '' Do
  Begin
    K := Pos(',', S);
    P := Copy(S, 1, K - 1);
    Delete(S, 1, K);
    Who := 0; K := 1;
    While (K <= Length(P)) And (P[K] In ['u', 'g', 'o', 'a']) Do
    Begin
      Case P[K] Of
        'u' : Who := Who Or $9C0;
        'g' : Who := Who Or $438;
        'o' : Who := Who Or $207;
        'a' : Who := Who Or $FFF;
      End;
      Inc(K);
    End;
    If Who = 0 Then Who := $FFF;
    While K <= Length(P) Do
    Begin
      Op := P[K];
      Inc(K);
      Perm := 0;
      While (K <= Length(P)) And (P[K] In ['r', 'w', 'x', 'X', 's', 't']) Do
      Begin
        Case P[K] Of
          'r' : Perm := Perm Or $124;
          'w' : Perm := Perm Or $92;
          'x' : Perm := Perm Or $49;
          'X' : If IsDir Or ((M And $49) <> 0) Then Perm := Perm Or $49;
          's' : Perm := Perm Or $C00;
          't' : Perm := Perm Or $200;
        End;
        Inc(K);
      End;
      Perm := Perm And Who;
      Case Op Of
        '+' : M := M Or Perm;
        '-' : M := M And Not Perm;
        '=' : M := (M And Not Who) Or Perm;
      Else
        Ok := False;
      End;
    End;
  End;
  If Ok Then ApplyModeSpec := M;
End;

{ correspondances --owner-map / --group-map : "ANCIEN NOUVEAU[:ID]" }
Procedure MapName(Var L : TSList; Var Nm : String; Var Id : LongInt);
Var K, P : LongInt; S, A, B : String; Ok : Boolean;
Begin
  For K := 0 To L.N - 1 Do
  Begin
    S := SLGet(L, K);
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    If (S = '') Or (S[1] = '#') Then Continue;
    P := Pos(' ', S);
    If P = 0 Then P := Pos(#9, S);
    If P = 0 Then Continue;
    A := Copy(S, 1, P - 1);
    B := Copy(S, P + 1, 255);
    While (B <> '') And ((B[1] = ' ') Or (B[1] = #9)) Do Delete(B, 1, 1);
    If A[1] = '+' Then
    Begin
      If SToI(Copy(A, 2, 255), Ok) <> Id Then Continue;
    End
    Else If A <> Nm Then Continue;
    P := Pos(':', B);
    If P > 0 Then
    Begin
      Id := SToI(Copy(B, P + 1, 255), Ok);
      B := Copy(B, 1, P - 1);
    End;
    If (B <> '') And (B[1] = '+') Then Id := SToI(Copy(B, 2, 255), Ok)
    Else Nm := B;
    Exit;
  End;
End;

{ en-tete d'un membre a partir de l'etat du fichier }
Procedure StatToEnt(Var St : TStat; Const Arc : String; Var E : TEnt);
Begin
  FillChar(E, SizeOf(E), 0);
  E.Name := Arc;
  E.Typ := St.Kind;
  E.Size := St.Size;
  E.RealSize := St.Size;
  E.MTime := St.MTime;
  If MTimeSet Then
    If Not OptClamp Or (E.MTime > MTimeOpt) Then E.MTime := MTimeOpt;
  E.Mode := ApplyModeSpec(St.Mode, St.Kind = '5');
  E.Uid := St.Uid; E.Gid := St.Gid;
  E.UName := UserName(St.Uid);
  E.GName := GroupName(St.Gid);
  If OwnerName <> '' Then
  Begin
    E.Uid := OwnerId;
    If OwnerName = '-' Then E.UName := '' Else E.UName := OwnerName;
  End;
  If GroupNameOpt <> '' Then
  Begin
    E.Gid := GroupIdOpt;
    If GroupNameOpt = '-' Then E.GName := '' Else E.GName := GroupNameOpt;
  End;
  If OwnerMapL.N > 0 Then MapName(OwnerMapL, E.UName, E.Uid);
  If GroupMapL.N > 0 Then MapName(GroupMapL, E.GName, E.Gid);
  If OptNumeric Then Begin E.UName := ''; E.GName := ''; End;
  {$IFNDEF OS2PC}
  E.DevMaj := (St.RDev Shr 8) And $FFF;
  E.DevMin := (St.RDev And $FF) Or ((St.RDev Shr 12) And $FFF00);
  {$ENDIF}
  E.Fmt := Format;
End;

Function PutEntryHdr(Var E : TEnt) : Boolean;
Begin
  PutEntryHdr := WriteHeader(E.Name, E.Link, E.Typ, E.Size, E.MTime, E.Mode, E.Uid, E.Gid,
                             E.UName, E.GName, E.DevMaj, E.DevMin);
End;

{ motifs des fichiers d'exclusion d'un repertoire (--exclude-vcs-ignores,
  --exclude-ignore) }
Procedure LoadIgnores(Const Disk, Arc : String; Depth : LongInt);
Var K, J : LongInt; L : TSList; F : String;
Begin
  For K := 0 To ExIgnoreL.N - 1 Do
  Begin
    F := MtJoin(Disk, SLGet(ExIgnoreL, K));
    If Not FExists(F) Then Continue;
    SLInit(L);
    ReadNameFile(F, L, False);
    For J := 0 To L.N - 1 Do
    Begin
      If (SLGet(L, J) = '') Or (SLGet(L, J)[1] = '#') Then Continue;
      SLAdd(DynEx, SLGet(L, J));
      { V : profondeur ; signe negatif : ce repertoire seulement }
      If ExIgnoreL.V^[K] = 1 Then DynEx.V^[DynEx.N - 1] := Depth
      Else DynEx.V^[DynEx.N - 1] := -Depth - 1;
      SLAdd(DynBase, Arc);
    End;
    SLFree(L);
  End;
End;

Procedure PopIgnores(Depth : LongInt);
Var Q : PStr;
Begin
  While (DynEx.N > 0) And ((DynEx.V^[DynEx.N - 1] = Depth) Or (DynEx.V^[DynEx.N - 1] = -Depth - 1)) Do
  Begin
    Q := PStr(DynEx.P^[DynEx.N - 1]); FreeMem(Q, Length(Q^) + 1);
    Dec(DynEx.N);
    Q := PStr(DynBase.P^[DynBase.N - 1]); FreeMem(Q, Length(Q^) + 1);
    Dec(DynBase.N);
  End;
End;

Function DynExcluded(Const Arc : String) : Boolean;
Var K : LongInt; B, Rel, P : String;
Begin
  DynExcluded := False;
  For K := 0 To DynEx.N - 1 Do
  Begin
    B := SLGet(DynBase, K);
    If Not StartsWith(Arc, B + '/') Then Continue;
    Rel := Copy(Arc, Length(B) + 2, 255);
    If (DynEx.V^[K] < 0) And (Pos('/', Rel) > 0) Then Continue;
    P := SLGet(DynEx, K);
    If (P <> '') And (P[1] = '/') Then
    Begin
      Delete(P, 1, 1);
      If WildMatch(P, Rel, 1, 1, False, False) Then DynExcluded := True;
    End
    Else If WildMatch(P, ArcBase(Arc), 1, 1, False, False) Or WildMatch(P, Rel, 1, 1, False, False) Then
      DynExcluded := True;
    If DynExcluded Then Exit;
  End;
End;

{ etiquette de cache (CACHEDIR.TAG) }
Function IsCacheDir(Const Disk : String) : Boolean;
Const Sig = 'Signature: 8a477f597d28d172789f06886806bc55';
Var H, N, K : LongInt; B : Array[0..63] Of Byte; S : String;
Begin
  IsCacheDir := False;
  H := FOpenRead(MtJoin(Disk, 'CACHEDIR.TAG'));
  If H < 0 Then Exit;
  N := FRead(H, @B, Length(Sig));
  FClose(H);
  S := '';
  For K := 0 To N - 1 Do S := S + Chr(B[K]);
  IsCacheDir := S = Sig;
End;

Procedure DumpFile(Const Disk, Arc, Disp : String; Depth : LongInt); Forward;

Procedure DumpData(Const Disk, Disp : String; Var E : TEnt; Var St : TStat);
Var H, N, Want, Left, Got : LongInt; St2 : TStat; Short : Boolean;
Begin
  H := FOpenRead(Disk);
  If H < 0 Then
  Begin
    If OptIgnFail Then Warn(Disp + ' : Avertissement : Impossible d''ouvrir : ' + SysErrText)
    Else Error(Disp + ' : Impossible d''ouvrir : ' + SysErrText);
    Exit;
  End;
  If Not PutEntryHdr(E) Then Begin FClose(H); Exit; End;
  Inc(NAdded);
  Left := E.Size; Short := False;
  While Left > 0 Do
  Begin
    Want := MtBufSz;
    If Want > Left Then Want := Left;
    Got := 0;
    If Not Short Then
    Begin
      N := FRead(H, MtSrcBuf, Want);
      If N < 0 Then N := 0;
      Got := N;
      If N < Want Then Short := True;
    End;
    If Got > 0 Then TwPut(MtSrcBuf, Got);
    If Got < Want Then
    Begin
      If Short And (Got < Want) And (Left > 0) Then
      Begin
        If WarnEnabled('file-shrank') Then
          Warn(Disp + ' : le fichier a r'#130'tr'#130'ci de ' + IStr(Left - Got) + ' octets ; compl'#130't'#130' avec des z'#130'ros');
        SetDiff;
        TwZeros(Left - Got);
        Left := 0;
        Break;
      End;
    End;
    Dec(Left, Got);
  End;
  N := E.Size And 511;
  If N <> 0 Then TwZeros(512 - N);
  FClose(H);
  If DoStat(Disk, OptDeref, St2) Then
    If (St2.MTime <> St.MTime) Or (St2.Size <> St.Size) Then
    Begin
      If WarnEnabled('file-changed') Then Warn(Disp + ' : le fichier a '#130't'#130' modifi'#130' pendant sa lecture');
      SetDiff;
    End;
  If OptRemoveFiles Then
  Begin
    ClearRO(Disk);
    If Not FDelete(Disk) Then Error(Disp + ' : Impossible de supprimer : ' + SysErrText);
  End;
End;

{ fichier creux (-S) : regions non nulles par blocs de 512 octets }
Function DumpSparse(Const Disk, Disp : String; Var E : TEnt) : Boolean;
Var H, N, K, Pos0, RStart, Stored, Left, Got : LongInt; InData, Zero : Boolean; B : TBlk; Ok : Boolean;
    Ext : Boolean; Idx : LongInt;
Begin
  DumpSparse := False;
  If (Format <> FM_GNU) And (Format <> FM_OLDGNU) Then Exit;
  H := FOpenRead(Disk);
  If H < 0 Then Exit;
  SpN := 0; Pos0 := 0; InData := False; RStart := 0;
  Repeat
    N := FRead(H, MtSrcBuf, MtBufSz);
    K := 0;
    While K < N Do
    Begin
      Zero := True;
      For Got := K To K + 511 Do
        If (Got < N) And (MtSrcBuf^[Got] <> 0) Then Begin Zero := False; Break; End;
      If Zero And InData Then Begin SpAdd(RStart, Pos0 + K - RStart); InData := False; End
      Else If Not Zero And Not InData Then Begin RStart := Pos0 + K; InData := True; End;
      Inc(K, 512);
    End;
    If N > 0 Then Inc(Pos0, N);
  Until N <= 0;
  If InData Then SpAdd(RStart, E.Size - RStart);
  { aucun trou : fichier ordinaire }
  Stored := 0;
  For K := 0 To SpN - 1 Do Inc(Stored, SpLen^[K]);
  If (Stored >= E.Size) Or (SpN > 10000) Then Begin FClose(H); Exit; End;
  { la carte se termine par une region vide en fin de fichier }
  If (SpN = 0) Or (SpOff^[SpN - 1] + SpLen^[SpN - 1] < E.Size) Then SpAdd(E.Size, 0);
  DumpSparse := True;
  E.Typ := 'S';
  E.RealSize := E.Size;
  { en-tete 'S' }
  If Length(E.Name) > 100 Then WriteLongLink(E.Name, 'L', Format);
  BuildHdr(B, Copy(E.Name, 1, 100), '', 'S', Stored, E.MTime, E.Mode, E.Uid, E.Gid, E.UName, E.GName, 0, 0, Format);
  For K := 0 To 3 Do
    If K < SpN Then
    Begin
      PutNum(B, 386 + K * 24, 12, SpOff^[K], True);
      PutNum(B, 386 + K * 24 + 12, 12, SpLen^[K], True);
    End;
  If SpN > 4 Then B[482] := 1;
  PutNum(B, 483, 12, E.Size, True);
  SetChecksum(B);
  WriteBlk(B);
  Idx := 4;
  While Idx < SpN Do
  Begin
    FillChar(B, 512, 0);
    For K := 0 To 20 Do
      If Idx + K < SpN Then
      Begin
        PutNum(B, K * 24, 12, SpOff^[Idx + K], True);
        PutNum(B, K * 24 + 12, 12, SpLen^[Idx + K], True);
      End;
    Inc(Idx, 21);
    Ext := Idx < SpN;
    If Ext Then B[504] := 1;
    WriteBlk(B);
  End;
  Inc(NAdded);
  { donnees des regions }
  For K := 0 To SpN - 1 Do
  Begin
    If SpLen^[K] = 0 Then Continue;
    FSeek(H, SpOff^[K]);
    Left := SpLen^[K];
    While Left > 0 Do
    Begin
      N := MtBufSz;
      If N > Left Then N := Left;
      Got := FRead(H, MtSrcBuf, N);
      If Got < N Then
      Begin
        If Got < 0 Then Got := 0;
        FillChar(MtSrcBuf^[Got], N - Got, 0);
      End;
      TwPut(MtSrcBuf, N);
      Dec(Left, N);
    End;
  End;
  If Stored And 511 <> 0 Then TwZeros(512 - (Stored And 511));
  FClose(H);
  Ok := True;
  If OptRemoveFiles And Ok Then Begin ClearRO(Disk); FDelete(Disk); End;
End;

Procedure DumpDir(Const Disk, Arc, Disp : String; Depth : LongInt; Var E : TEnt; SkipHdr : Boolean);
Var F : TMtFind; L : TSList; K, Tag, J : LongInt; Child, CArc, TagName : String; Ok : Boolean;
    InoL : PMtLongs; St : TStat;
Begin
  { etiquettes d'exclusion }
  Tag := -1; TagName := '';
  If OptRecursion Then
  Begin
    For K := 0 To ExcludeTagL.N - 1 Do
      If FExists(MtJoin(Disk, SLGet(ExcludeTagL, K))) Then
      Begin
        Tag := ExcludeTagL.V^[K];
        TagName := SLGet(ExcludeTagL, K);
        Break;
      End;
    If (Tag < 0) And (ExCaches > 0) And IsCacheDir(Disk) Then
    Begin
      Tag := ExCaches - 1;
      TagName := 'CACHEDIR.TAG';
    End;
  End;
  If Tag = 2 Then
  Begin
    If WarnEnabled('cachedir') Then
      Warn(Disp + '/ : contient l'''#130'tiquette ' + TagName + ' ; r'#130'pertoire non archiv'#130);
    Exit;
  End;
  If Not SkipHdr Then
  Begin
    If OptInteractive Then
      If Not AskUser('ajouter ' + Q(Disp + '/') + ' ?') Then Exit;
    E.Name := E.Name + '/';
    E.Size := 0;
    If Verbose > 0 Then
    Begin
      If Verbose >= 2 Then PrintLong(E, E.Name)
      Else If OptShowXf Then LstLn(CpOut(QuoteName(E.Name)))
      Else LstLn(CpOut(QuoteName(Disp + '/')));
    End;
    If PutEntryHdr(E) Then Inc(NAdded);
  End;
  If Not OptRecursion Then Exit;
  If Tag >= 0 Then
    If WarnEnabled('cachedir') Then
      Warn(Disp + '/ : contient l'''#130'tiquette ' + TagName + ' ; contenu non archiv'#130);
  SLInit(L);
  If MtFindFirst(Disk, F) Then
  Begin
    Repeat
      SLAdd(L, F.Name);
    Until Not MtFindNext(F);
    MtFindClose(F);
  End;
  If SortOrder = 1 Then SLSort(L);
  {$IFNDEF OS2PC}
  If SortOrder = 2 Then
  Begin
    For K := 0 To L.N - 1 Do
      If DoStat(MtJoin(Disk, SLGet(L, K)), False, St) Then L.V^[K] := St.Ino;
    { tri par insertion sur le numero d'inode }
    For K := 1 To L.N - 1 Do
    Begin
      J := K;
      While (J > 0) And (L.V^[J - 1] > L.V^[J]) Do
      Begin
        InoL := L.P^[J]; L.P^[J] := L.P^[J - 1]; L.P^[J - 1] := InoL;
        Ok := True;
        CArc := ''; TagName := TagName;
        F.H := L.V^[J]; L.V^[J] := L.V^[J - 1]; L.V^[J - 1] := F.H;
        Dec(J);
      End;
    End;
  End;
  {$ENDIF}
  If ExIgnoreL.N > 0 Then LoadIgnores(Disk, Arc, Depth);
  For K := 0 To L.N - 1 Do
  Begin
    Child := SLGet(L, K);
    If (Tag = 0) And (Child <> TagName) Then Continue;
    If Tag = 1 Then Continue;
    If (Arc = '') Or (Arc[Length(Arc)] = '/') Then CArc := Arc + Child Else CArc := Arc + '/' + Child;
    DumpFile(MtJoin(Disk, Child), CArc, Disp + '/' + Child, Depth + 1);
  End;
  If ExIgnoreL.N > 0 Then PopIgnores(Depth);
  SLFree(L);
  If OptRemoveFiles And Not SkipHdr Then FRmDir(Disk);
End;

Procedure DumpFile(Const Disk, Arc, Disp : String; Depth : LongInt);
Var St : TStat; E : TEnt; K, T : LongInt; Skip : Boolean;
Begin
  If ExcludedBy(ExcludeL, Arc) Then Exit;
  If (DynEx.N > 0) And DynExcluded(Arc) Then Exit;
  If Not DoStat(Disk, OptDeref, St) Then
  Begin
    If OptIgnFail Then Warn(Disp + ' : Avertissement : Impossible de stat : ' + SysErrText)
    Else Error(Disp + ' : Impossible de stat : ' + SysErrText);
    Exit;
  End;
  If IsOwnFile(Disk, St) Then
  Begin
    If WarnEnabled('ignore-archive') Then Warn(Disp + ' : le fichier est l''archive ; non archiv'#130);
    Exit;
  End;
  If Depth = 0 Then TopDev := St.Dev
  Else If OptOneFS And (St.Dev <> TopDev) Then
  Begin
    If WarnEnabled('xdev') Then Warn(Disp + ' : le fichier est sur un autre syst'#136'me de fichiers ; non archiv'#130);
    Exit;
  End;
  If (St.Kind = '0') And (St.Size < 0) Then
  Begin
    Error(Disp + ' : fichier de plus de 2 Go : non pris en charge');
    Exit;
  End;
  StatToEnt(St, Arc, E);
  If NXf > 0 Then E.Name := Transform(E.Name, 'r');
  { -u : deja dans l'archive avec une date plus recente ou egale ? }
  Skip := False;
  If Mode = 'u' Then
  Begin
    T := 0;
    If UpdFind(E.Name, T) Then
      If T >= St.MTime Then Skip := True;
  End;
  If St.Kind = '5' Then
  Begin
    DumpDir(Disk, Arc, Disp, Depth, E, Skip);
    Exit;
  End;
  If Skip Then Exit;
  If NewerSet And (St.MTime < NewerTime) Then Exit;
  If OptInteractive Then
    If Not AskUser('ajouter ' + Q(Disp) + ' ?') Then Exit;
  Case St.Kind Of
    '0' :
      Begin
        {$IFNDEF OS2PC}
        { liens physiques }
        If (St.NLink > 1) And Not OptHardDeref Then
        Begin
          For K := 0 To HlNames.N - 1 Do
            If (HlDev^[K] = St.Dev) And (HlIno^[K] = St.Ino) Then
            Begin
              E.Typ := '1'; E.Link := SLGet(HlNames, K); E.Size := 0;
              If Verbose > 0 Then
                If Verbose >= 2 Then PrintLong(E, E.Name) Else If OptShowXf Then LstLn(QuoteName(E.Name)) Else LstLn(QuoteName(Disp));
              If PutEntryHdr(E) Then Inc(NAdded);
              Exit;
            End;
          If HlNames.N >= HlCap Then
          Begin
            K := HlCap;
            If HlCap = 0 Then HlCap := 64 Else HlCap := HlCap * 2;
            ReallocMem(HlDev, HlCap * 4);
            ReallocMem(HlIno, HlCap * 4);
          End;
          HlDev^[HlNames.N] := St.Dev; HlIno^[HlNames.N] := St.Ino;
          SLAdd(HlNames, E.Name);
        End;
        {$ENDIF}
        If Verbose > 0 Then
          If Verbose >= 2 Then PrintLong(E, E.Name)
          Else If OptShowXf Then LstLn(CpOut(QuoteName(E.Name)))
          Else LstLn(CpOut(QuoteName(Disp)));
        If OptSparse And (E.Size >= 1024) Then
          If DumpSparse(Disk, Disp, E) Then Exit;
        DumpData(Disk, Disp, E, St);
      End;
    '2' :
      Begin
        {$IFNDEF OS2PC}
        E.Link := ReadLinkS(Disk);
        If NXf > 0 Then E.Link := Transform(E.Link, 's');
        {$ENDIF}
        E.Size := 0;
        If Verbose > 0 Then
          If Verbose >= 2 Then PrintLong(E, E.Name) Else If OptShowXf Then LstLn(QuoteName(E.Name)) Else LstLn(QuoteName(Disp));
        If PutEntryHdr(E) Then Inc(NAdded);
        If OptRemoveFiles Then FDelete(Disk);
      End;
    '3', '4', '6' :
      Begin
        E.Size := 0;
        If Verbose > 0 Then
          If Verbose >= 2 Then PrintLong(E, E.Name) Else If OptShowXf Then LstLn(QuoteName(E.Name)) Else LstLn(QuoteName(Disp));
        If PutEntryHdr(E) Then Inc(NAdded);
      End;
    's' :
      Warn(Disp + ' : socket ignor'#130);
  End;
End;

{ un nom de la ligne de commande (jokers developpes sous OS2-Zero) }
Procedure AddArg(Const A : String);
Var S, Arc, Disk, Dir, Pat, Nm : String; F : TMtFind; L : TSList; K, N : LongInt;
Begin
  S := ToSlash(A);
  While (Length(S) > 1) And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
  Disk := JoinDisk(CurBase, A);
  {$IFDEF OS2PC}
  { un nom d'OS2-Zero ne contient ni '*' ni '?' : jokers developpes
    (CMD.EXE les laisse au programme) }
  If HasWild(A) Then
  {$ELSE}
  If HasWild(A) And Not FExists(Disk) Then
  {$ENDIF}
  Begin
    { developpement des jokers dans le dernier composant }
    Dir := MtDirName(Disk);
    Pat := MtBaseName(Disk);
    {$IFNDEF OS2PC}
    If Dir = '' Then Dir := '.';
    {$ENDIF}
    SLInit(L);
    If MtFindFirst(Dir, F) Then
    Begin
      Repeat
        {$IFDEF OS2PC}
        If WildMatch(Pat, F.Name, 1, 1, True, False) Then SLAdd(L, F.Name);
        {$ELSE}
        If WildMatch(Pat, F.Name, 1, 1, False, False) Then SLAdd(L, F.Name);
        {$ENDIF}
      Until Not MtFindNext(F);
      MtFindClose(F);
    End;
    SLSort(L);
    If L.N = 0 Then Error(A + ' : Impossible de stat : aucun fichier ne correspond');
    N := Length(A) - Length(Pat);
    For K := 0 To L.N - 1 Do
    Begin
      Nm := Copy(A, 1, N) + SLGet(L, K);
      AddArg(Nm);
    End;
    SLFree(L);
    Exit;
  End;
  Arc := SaferName(S, False);
  If Arc = '' Then Arc := '.';
  DumpFile(Disk, Arc, S, 0);
End;

Procedure SetBase(Var B : String; Const D : String);
Begin
  If IsAbsDisk(D) Or (B = '') Then B := ToDisk(D) Else B := MtJoin(B, ToDisk(D));
End;

{ parcourt les noms, -C et -T dans l'ordre }
Procedure AddAll;
Var K, J : LongInt; S, T : String; L : TSList;
Begin
  CurBase := '';
  For K := 0 To ArgOps.N - 1 Do
  Begin
    S := SLGet(ArgOps, K);
    Case ArgOps.V^[K] Of
      1 :
        Begin
          SetBase(CurBase, S);
          If Not FIsDir(CurBase) Then
            Fatal(S + ' : Impossible de changer de r'#130'pertoire de travail : ' + SysErrText);
        End;
      2 :
        Begin
          SLInit(L);
          ReadNameFile(JoinDisk('', S), L, OptUnquote And Not OptNull);
          J := 0;
          While J < L.N Do
          Begin
            T := SLGet(L, J);
            If Not OptVerbatim And (T <> '') And (T[1] = '-') Then
            Begin
              If T = '-C' Then
              Begin
                Inc(J);
                SetBase(CurBase, SLGet(L, J));
              End
              Else If StartsWith(T, '-C') Then SetBase(CurBase, Copy(T, 3, 255))
              Else If StartsWith(T, '--directory=') Then SetBase(CurBase, Copy(T, 13, 255))
              Else If StartsWith(T, '--add-file=') Then AddArg(Copy(T, 12, 255))
              Else Error(Q(T) + ' : option non prise en charge dans une liste de fichiers (-T)');
            End
            Else If T <> '' Then AddArg(T);
            Inc(J);
          End;
          SLFree(L);
        End;
    Else
      AddArg(S);
    End;
  End;
End;

Function HasNames : Boolean;
Var K : LongInt;
Begin
  HasNames := False;
  For K := 0 To ArgOps.N - 1 Do If ArgOps.V^[K] <> 1 Then HasNames := True;
End;

Procedure WriteLabel;
Var E : TEnt;
Begin
  If LabelOpt = '' Then Exit;
  FillChar(E, SizeOf(E), 0);
  WriteHeader(LabelOpt, '', 'V', 0, NowTime, 0, 0, 0, '', '', 0, 0);
End;

{ --listed-incremental : date de reference lue dans le fichier instantane
  (format de GNU tar 2 : "GNU tar-x.y-2" LF secondes NUL nanosecondes NUL) }
Var
  IncStart : LongInt;

Procedure IncBegin;
Var H, N, K, P : LongInt; B : Array[0..511] Of Byte; S : String; Ok : Boolean; V : LongInt;
Begin
  IncStart := NowTime;
  If ListedInc = '' Then Exit;
  If IncLevel = 0 Then Exit;
  H := FOpenRead(ToDisk(ListedInc));
  If H < 0 Then Exit;
  N := FRead(H, @B, SizeOf(B));
  FClose(H);
  S := '';
  For K := 0 To N - 1 Do If B[K] = 0 Then S := S + #1 Else S := S + Chr(B[K]);
  P := Pos(#10, S);
  If P = 0 Then Exit;
  If StartsWith(S, 'GNU tar-') Then
  Begin
    Delete(S, 1, P);
    P := Pos(#1, S);
    If P > 0 Then S := Copy(S, 1, P - 1);
  End
  Else
  Begin
    { format 0 / 1 : premiere ligne = secondes }
    S := Copy(S, 1, P - 1);
    P := Pos(' ', S);
    If P > 0 Then S := Copy(S, 1, P - 1);
  End;
  V := SToI(S, Ok);
  If Ok Then
  Begin
    NewerTime := V; NewerSet := True; NewerMTimeOnly := True;
  End;
End;

Procedure IncEnd;
Var H : LongInt; S : String;
Begin
  If ListedInc = '' Then Exit;
  H := FCreate(ToDisk(ListedInc));
  If H < 0 Then
  Begin
    Error(ListedInc + ' : Impossible d'''#130'crire le fichier instantan'#130);
    Exit;
  End;
  S := 'GNU tar-' + TarVer + '-2' + #10 + IStr(IncStart) + #0 + '0' + #0;
  FWrite(H, @S[1], Length(S));
  FClose(H);
End;

Procedure PrintTotals(IsWrite : Boolean; N : LongInt);
Var T, R : LongInt; S : String;

  Function Human(V : LongInt) : String;
  Const U : Array[0..3] Of String[3] = ('B', 'KiB', 'MiB', 'GiB');
  Var I, W, F : LongInt;
  Begin
    I := 0; W := V; F := 0;
    While (W >= 1024) And (I < 3) Do
    Begin
      F := W Mod 1024;
      W := W Div 1024;
      Inc(I);
    End;
    If I = 0 Then Begin Human := IStr(V) + 'B'; Exit; End;
    If W < 10 Then
    Begin
      F := (F * 10 + 1023) Div 1024;
      If F >= 10 Then Begin Inc(W); F := 0; End;
      If W >= 10 Then Human := IStr(W) + U[I]
      Else Human := IStr(W) + '.' + IStr(F) + U[I];
    End
    Else
    Begin
      If F > 0 Then Inc(W);
      Human := IStr(W) + U[I];
    End;
  End;

Begin
  T := Ticks - StartTicks;
  If T <= 0 Then T := 1;
  If N >= 2000000 Then R := (N Div T) * 1000 Else R := (N * 1000) Div T;
  If IsWrite Then S := 'Nombre total d''octets '#130'crits : ' Else S := 'Nombre total d''octets lus : ';
  LstFlush;
  RawErr(CpOut(S) + IStr(N) + ' (' + Human(N) + ', ' + Human(R) + '/s)' + EOL);
End;

{ sortie de l'archive : fichier, sortie standard ou temporaire (compression) }
Var
  OutName, OutTmp : String;
  OutH : LongInt;

Procedure OpenOutput;
Var D : String;
Begin
  OutTmp := '';
  If (Compress = CZ_LZOP) Or (Compress = CZ_ZSTD) Then
  Begin
    Error(CompMsg(Compress));
    FailMsg;
    Quit(2);
  End;
  If ArchName = '-' Then
  Begin
    If IsTty(1) Then
    Begin
      Error('Refus d'''#130'crire l''archive sur le terminal (option -f manquante ?)');
      FailMsg;
      Quit(2);
    End;
  End;
  If Compress <> CZ_NONE Then
  Begin
    If ArchName = '-' Then D := '' Else D := MtDirName(ToDisk(ArchName));
    If D = '' Then D := '.';
    OutH := TempCreate(D, OutTmp);
    OwnAdd(OutTmp, OutH);
    If ArchName <> '-' Then OwnAdd(ToDisk(ArchName), -1);
    Exit;
  End;
  If ArchName = '-' Then OutH := 1
  Else
  Begin
    OutH := FCreate(ToDisk(ArchName));
    If OutH < 0 Then
    Begin
      Error(ArchName + ' : Impossible d''ouvrir : ' + SysErrText);
      FailMsg;
      Quit(2);
    End;
    OwnAdd(ToDisk(ArchName), OutH);
  End;
End;

{ compresse le temporaire vers l'archive finale }
Procedure FinishOutput;
Var H, F : LongInt; Empty : TSList;
Begin
  If OutTmp = '' Then
  Begin
    If OutH > 2 Then FClose(OutH);
    Exit;
  End;
  FClose(OutH);
  If Compress = CZ_PROG Then
  Begin
    If OptRestrict Then Fatal('l''option -I n''est pas permise avec --restrict');
    SLInit(Empty);
    LstFlush;
    If ArchName = '-' Then F := RunCmd(CompProg, OutTmp, '', Empty)
    Else F := RunCmd(CompProg, OutTmp, ToDisk(ArchName), Empty);
    If F <> 0 Then Error('Le programme de compression ' + Q(CompProg) + ' a '#130'chou'#130' (code ' + IStr(F) + ')');
    TempDone(OutTmp);
    Exit;
  End;
  H := FOpenRead(OutTmp);
  If ArchName = '-' Then F := 1
  Else F := FCreate(ToDisk(ArchName));
  If F < 0 Then
  Begin
    Error(ArchName + ' : Impossible d''ouvrir : ' + SysErrText);
    FClose(H);
    TempDone(OutTmp);
    Exit;
  End;
  If Not CompressTo(Compress, H, F) Then
  Begin
    If MtErr = AE_MEM Then Error('M'#130'moire insuffisante pour la compression ' + CompName(Compress))
    Else Error('Erreur de compression ' + CompName(Compress) + ' (disque plein ?)');
  End;
  FClose(H);
  If F > 2 Then FClose(F);
  TempDone(OutTmp);
End;

Procedure CreateArchive;
Var VH : LongInt;
Begin
  If Not HasNames And (ListedInc = '') Then
  Begin
    Error('Refus peureux de cr'#130'er une archive vide');
    TryHelp;
    Quit(2);
  End;
  If OptVerify And ((Compress <> CZ_NONE) Or (ArchName = '-')) Then
  Begin
    If ArchName = '-' Then Error('Impossible de v'#130'rifier une archive sur l''entr'#130'e ou la sortie standard')
    Else Error('Impossible de v'#130'rifier une archive compress'#130'e');
    FailMsg;
    Quit(2);
  End;
  IncBegin;
  OpenOutput;
  TwStart(OutH, 0);
  WriteLabel;
  AddAll;
  TwFinish;
  If OptTotals Then PrintTotals(True, TwTell);
  IncEnd;
  If OptVerify Then
  Begin
    FClose(OutH);
    VH := FOpenRead(ToDisk(ArchName));
    If VH >= 0 Then
    Begin
      VerifyPass := True;
      SLFree(Members);
      { les noms sont relatifs au dernier -C }
      BaseDir := CurBase;
      ReadArchive('d', VH);
      FClose(VH);
      VerifyPass := False;
    End;
    OutH := -1;
    Exit;
  End;
  FinishOutput;
End;

{ --------------------------------------------------------------------
  Modification d'une archive existante : -r, -u, -A, --delete
  Une archive compressee est decompressee dans un temporaire, modifiee,
  puis recompressee.
  -------------------------------------------------------------------- }

Var
  WorkName : String;        { TAR modifie (archive ou temporaire) }
  WorkComp : LongInt;

{ prepare le fichier de travail ; Faux si l'archive n'existe pas }
Function OpenWork(MustExist : Boolean) : Boolean;
Var H, T, N, C : LongInt; Peek : TBlk; TN : String; Seek0 : Boolean;
Begin
  OpenWork := False;
  WorkComp := CZ_NONE;
  WorkName := ToDisk(ArchName);
  If Not FExists(WorkName) Then
  Begin
    If MustExist Then
    Begin
      Error(ArchName + ' : Impossible d''ouvrir : ' + SysErrText);
      FailMsg;
      Quit(2);
    End;
    Exit;
  End;
  H := FOpenRead(WorkName);
  If H < 0 Then
  Begin
    Error(ArchName + ' : Impossible d''ouvrir : ' + SysErrText);
    FailMsg;
    Quit(2);
  End;
  N := FRead(H, @Peek, 512);
  C := DetectComp(@Peek, N);
  If Compress = CZ_PROG Then C := CZ_PROG;
  If (C = CZ_ZSTD) Or (C = CZ_LZOP) Then
  Begin
    FClose(H);
    Error(CompMsg(C));
    FailMsg;
    Quit(2);
  End;
  If C <> CZ_NONE Then
  Begin
    FClose(H);
    H := OpenArchiveRead(ArchName, Seek0);
    { OpenArchiveRead a deja tout decompresse : recopie dans un temporaire
      du meme repertoire, qui sera recompresse }
    T := TempCreate(MtDirName(WorkName), TN);
    Repeat
      N := FRead(H, MtSrcBuf, MtBufSz);
      If N > 0 Then FWrite(T, MtSrcBuf, N);
    Until N <= 0;
    FClose(T);
    FClose(H);
    WorkName := TN;
    WorkComp := C;
    If C = CZ_PROG Then WorkComp := CZ_PROG Else Compress := C;
  End
  Else FClose(H);
  OpenWork := True;
End;

Procedure CloseWork;
Var H, F : LongInt; TN : String; Empty : TSList;
Begin
  If WorkComp = CZ_NONE Then Exit;
  { recompression dans un temporaire puis remplacement }
  If WorkComp = CZ_PROG Then
  Begin
    SLInit(Empty);
    F := TempCreate(MtDirName(ToDisk(ArchName)), TN);
    FClose(F);
    If RunCmd(CompProg, WorkName, TN, Empty) <> 0 Then
    Begin
      Error('Le programme de compression ' + Q(CompProg) + ' a '#130'chou'#130);
      Exit;
    End;
  End
  Else
  Begin
    H := FOpenRead(WorkName);
    F := TempCreate(MtDirName(ToDisk(ArchName)), TN);
    If Not CompressTo(WorkComp, H, F) Then
    Begin
      FClose(H); FClose(F);
      Error('Erreur de compression ' + CompName(WorkComp) + ' ; archive inchang'#130'e');
      Exit;
    End;
    FClose(H); FClose(F);
  End;
  ClearRO(ToDisk(ArchName));
  FDelete(ToDisk(ArchName));
  If Not FRename(TN, ToDisk(ArchName)) Then Error(ArchName + ' : Impossible de remplacer l''archive (copie dans ' + TN + ')')
  Else TempDone(TN);
  TempDone(WorkName);
End;

{ cherche la fin de l'archive ; -u : note les membres }
Function FindEnd(H : LongInt) : LongInt;
Var E : TEnt;
Begin
  TrStart(H, True);
  EntCount := 0;
  EofPos := 0;
  RdAllowEmpty := True;
  While ReadEntry(E) Do
  Begin
    If Mode = 'u' Then UpdAdd(E.Name, E.MTime);
    SkipData(E);
    EofPos := TrTell;
  End;
  FindEnd := EofPos;
End;

Procedure AppendArchive;
Var H, P : LongInt; Exists : Boolean;
Begin
  If ArchName = '-' Then
  Begin
    Error('Les options ' + Q('-Aru') + ' sont incompatibles avec ' + Q('-f -'));
    TryHelp;
    Quit(2);
  End;
  Exists := OpenWork(Mode = 'A');
  If Not Exists Then
  Begin
    { -r ou -u sur une archive absente : creation }
    If AutoComp And (Compress = CZ_NONE) Then Compress := SuffixComp(ArchName);
    IncBegin;
    OpenOutput;
    TwStart(OutH, 0);
    WriteLabel;
    AddAll;
    TwFinish;
    IncEnd;
    If OptTotals Then PrintTotals(True, TwTell);
    FinishOutput;
    Exit;
  End;
  H := FOpenRW(WorkName);
  If H < 0 Then
  Begin
    Error(ArchName + ' : Impossible d''ouvrir en '#130'criture : ' + SysErrText);
    FailMsg;
    Quit(2);
  End;
  OwnAdd(WorkName, H);
  OwnAdd(ToDisk(ArchName), -1);
  P := FindEnd(H);
  TwStart(H, P);
  IncBegin;
  AddAll;
  TwFinish;
  FTrunc(H, TwTell);
  IncEnd;
  FClose(H);
  If OptTotals Then PrintTotals(True, TwTell);
  CloseWork;
End;

{ -A : membres des autres archives ajoutes a la fin }
Procedure CatenateArchive;
Var H, K, G, N : LongInt; E : TEnt; S : String; Seek : Boolean; Left : LongInt;
Begin
  If ArchName = '-' Then
  Begin
    Error('Les options ' + Q('-Aru') + ' sont incompatibles avec ' + Q('-f -'));
    TryHelp;
    Quit(2);
  End;
  OpenWork(True);
  H := FOpenRW(WorkName);
  If H < 0 Then Fatal(ArchName + ' : Impossible d''ouvrir en '#130'criture : ' + SysErrText);
  TwStart(H, FindEnd(H));
  For K := 0 To ArgOps.N - 1 Do
  Begin
    If ArgOps.V^[K] <> 0 Then Continue;
    S := SLGet(ArgOps, K);
    If FullPath(ToDisk(S)) = FullPath(ToDisk(ArchName)) Then
    Begin
      Error(S + ' : impossible d''ajouter une archive ' + #133 + ' elle-m'#136'me');
      Continue;
    End;
    G := OpenArchiveRead(S, Seek);
    TrStart(G, Seek);
    EntCount := 0;
    While ReadEntry(E) Do
    Begin
      VerboseName(E, E.Name);
      TwPut(HdrRaw, HdrRawN);
      Left := (E.Size + 511) And Not 511;
      While Left > 0 Do
      Begin
        N := MtBufSz;
        If N > Left Then N := Left;
        N := TrRead(MtSrcBuf, N);
        If N <= 0 Then Break;
        TwPut(MtSrcBuf, N);
        Dec(Left, N);
      End;
    End;
    FClose(G);
  End;
  TwFinish;
  FTrunc(H, TwTell);
  FClose(H);
  If OptTotals Then PrintTotals(True, TwTell);
  CloseWork;
End;

Procedure DeleteMembers;
Var H, G, K, N, Left : LongInt; E : TEnt; Seek, Del : Boolean; TN : String;
Begin
  If ArchName = '-' Then
  Begin
    H := OpenArchiveRead('-', Seek);
    If IsTty(1) Then
    Begin
      Error('Refus d'''#130'crire l''archive sur le terminal (option -f manquante ?)');
      FailMsg;
      Quit(2);
    End;
    G := 1;
    TN := '';
  End
  Else
  Begin
    OpenWork(True);
    H := FOpenRead(WorkName);
    G := TempCreate(MtDirName(WorkName), TN);
  End;
  TrStart(H, True);
  TwStart(G, 0);
  EntCount := 0;
  While ReadEntry(E) Do
  Begin
    Del := False;
    If (Members.N > 0) And (E.Typ <> 'V') Then
    Begin
      K := MatchMember(E.Name);
      If K >= 0 Then
      Begin
        Members.V^[K] := Members.V^[K] + 1;
        Del := (Occurrence = 0) Or (Members.V^[K] = Occurrence);
      End;
    End;
    If Del Then
    Begin
      VerboseName(E, E.Name);
      SkipData(E);
      Continue;
    End;
    TwPut(HdrRaw, HdrRawN);
    Left := (E.Size + 511) And Not 511;
    While Left > 0 Do
    Begin
      N := MtBufSz;
      If N > Left Then N := Left;
      N := TrRead(MtSrcBuf, N);
      If N <= 0 Then Break;
      TwPut(MtSrcBuf, N);
      Dec(Left, N);
    End;
  End;
  TwFinish;
  FClose(H);
  For K := 0 To Members.N - 1 Do
    If Members.V^[K] = 0 Then Error(SLGet(Members, K) + ' : non trouv'#130' dans l''archive');
  If TN = '' Then Exit;
  FClose(G);
  { remplacement de l'archive (ou du TAR de travail) }
  ClearRO(WorkName);
  FDelete(WorkName);
  If Not FRename(TN, WorkName) Then Error(WorkName + ' : Impossible de remplacer l''archive (copie dans ' + TN + ')')
  Else TempDone(TN);
  If WorkComp <> CZ_NONE Then CloseWork;
End;

{ --------------------------------------------------------------------
  Aide, utilisation, version, valeurs par defaut
  -------------------------------------------------------------------- }

Procedure HL(Const S : String);
Begin
  LstLn(CpOut(S));
End;

Procedure ShowHelp;
Begin
  HL('Utilisation : tar [OPTION...] [FICHIER]...');
  HL(#174' tar '#175' enregistre plusieurs fichiers dans une seule archive sur disque (ou');
  HL('sur bande) et peut restaurer des fichiers individuels de l''archive.');
  HL('');
  HL('Exemples :');
  HL('  tar -cf archive.tar foo bar  # Cr'#130'er archive.tar '#133' partir de foo et bar.');
  HL('  tar -tvf archive.tar         # Lister en d'#130'tail les fichiers de archive.tar.');
  HL('  tar -xf archive.tar          # Extraire tous les fichiers de archive.tar.');
  HL('  tar -czf src.tgz src         # Cr'#130'er une archive compress'#130'e par gzip.');
  HL('  tar xvf src.tgz -C D:\TMP    # Style traditionnel ; extraire dans D:\TMP.');
  HL('');
  HL(' Mode principal d''op'#130'ration :');
  HL('  -A, --catenate, --concatenate   ajouter des archives tar '#133' une archive');
  HL('  -c, --create               cr'#130'er une nouvelle archive');
  HL('      --delete               supprimer des membres de l''archive');
  HL('  -d, --diff, --compare      trouver les diff'#130'rences entre l''archive et le');
  HL('                             syst'#138'me de fichiers');
  HL('  -r, --append               ajouter des fichiers '#133' la fin de l''archive');
  HL('      --test-label           tester l'''#130'tiquette de volume et sortir');
  HL('  -t, --list                 lister le contenu de l''archive');
  HL('  -u, --update               n''ajouter que les fichiers plus r'#130'cents que leur');
  HL('                             copie dans l''archive');
  HL('  -x, --extract, --get       extraire des fichiers de l''archive');
  HL('');
  HL(' Modificateurs d''op'#130'ration :');
  HL('');
  HL('      --check-device         (accept'#130', sans effet sous OS2-Zero)');
  HL('  -g, --listed-incremental=FICHIER   sauvegarde incr'#130'mentale (fichier');
  HL('                             instantan'#130' au format de GNU tar ; seule la date');
  HL('                             de r'#130'f'#130'rence est utilis'#130'e)');
  HL('  -G, --incremental          ancienne sauvegarde incr'#130'mentale (accept'#130'e)');
  HL('      --hole-detection=TYPE  (accept'#130') m'#130'thode de d'#130'tection des trous');
  HL('      --ignore-failed-read   ne pas sortir en erreur sur les fichiers');
  HL('                             illisibles');
  HL('      --level=NOMBRE         niveau de sauvegarde (0 : sauvegarde compl'#138'te)');
  HL('      --no-check-device      (accept'#130', sans effet)');
  HL('      --no-seek              l''archive n''est pas positionnable');
  HL('  -n, --seek                 l''archive est positionnable (par d'#130'faut pour un');
  HL('                             fichier)');
  HL('      --occurrence[=NOMBRE]  ne traiter que la NOMBRE-i'#138'me occurrence de');
  HL('                             chaque fichier nomm'#130' (--delete, -d, -x, -t) ;');
  HL('                             1 par d'#130'faut');
  HL('      --sparse-version=MAJ[.MIN]   version du format creux (implique -S)');
  HL('  -S, --sparse               traiter efficacement les fichiers creux');
  HL('');
  HL(' S'#130'lection des fichiers locaux :');
  HL('      --add-file=FICHIER     ajouter FICHIER (utile s''il commence par un tiret)');
  HL('  -C, --directory=R'#144'P        aller dans le r'#130'pertoire R'#144'P');
  HL('      --exclude=MOTIF        exclure les fichiers correspondant '#133' MOTIF');
  HL('      --exclude-backups      exclure les fichiers de sauvegarde et de verrou');
  HL('      --exclude-caches       exclure le contenu des r'#130'pertoires qui');
  HL('                             contiennent CACHEDIR.TAG, sauf ce fichier');
  HL('      --exclude-caches-all   exclure les r'#130'pertoires qui contiennent');
  HL('                             CACHEDIR.TAG');
  HL('      --exclude-caches-under exclure tout ce qui est sous les r'#130'pertoires qui');
  HL('                             contiennent CACHEDIR.TAG');
  HL('      --exclude-ignore=FICHIER   lire les motifs d''exclusion de chaque');
  HL('                             r'#130'pertoire dans FICHIER, s''il existe');
  HL('      --exclude-ignore-recursive=FICHIER   idem, pour le r'#130'pertoire et ses');
  HL('                             sous-r'#130'pertoires');
  HL('      --exclude-tag=FICHIER  exclure le contenu des r'#130'pertoires qui');
  HL('                             contiennent FICHIER, sauf FICHIER lui-m'#136'me');
  HL('      --exclude-tag-all=FICHIER   exclure les r'#130'pertoires qui contiennent');
  HL('                             FICHIER');
  HL('      --exclude-tag-under=FICHIER   exclure tout ce qui est sous les');
  HL('                             r'#130'pertoires qui contiennent FICHIER');
  HL('      --exclude-vcs          exclure les r'#130'pertoires des gestionnaires de');
  HL('                             versions (.git, CVS, .svn...)');
  HL('      --exclude-vcs-ignores  lire les motifs des fichiers .gitignore,');
  HL('                             .cvsignore, .hgignore et .bzrignore');
  HL('      --no-null              annuler l''effet de --null');
  HL('      --no-recursion         ne pas descendre dans les r'#130'pertoires');
  HL('      --no-unquote           ne pas interpr'#130'ter les '#130'chappements des noms');
  HL('      --no-verbatim-files-from   -T traite les noms qui commencent par un');
  HL('                             tiret comme des options (par d'#130'faut)');
  HL('      --null                 -T lit des noms termin'#130's par NUL');
  HL('      --recursion            descendre dans les r'#130'pertoires (par d'#130'faut)');
  HL('  -T, --files-from=FICHIER   lire dans FICHIER les noms '#133' archiver ou '#133);
  HL('                             extraire');
  HL('      --unquote              interpr'#130'ter les '#130'chappements des noms (par');
  HL('                             d'#130'faut)');
  HL('      --verbatim-files-from  -T lit les noms tels quels');
  HL('  -X, --exclude-from=FICHIER exclure les motifs list'#130's dans FICHIER');
  HL('');
  HL(' Correspondance des noms (exclusion et inclusion) :');
  HL('');
  HL('      --anchored             les motifs correspondent au d'#130'but du nom');
  HL('      --ignore-case          ignorer la casse');
  HL('      --no-anchored          les motifs correspondent apr'#138's n''importe quel');
  HL('                             '#174' / '#175' (par d'#130'faut pour l''exclusion)');
  HL('      --no-ignore-case       distinguer la casse (par d'#130'faut)');
  HL('      --no-wildcards         correspondance exacte des cha'#140'nes');
  HL('      --no-wildcards-match-slash   les jokers ne correspondent pas '#133' '#174' / '#175);
  HL('      --wildcards            utiliser les jokers (par d'#130'faut)');
  HL('      --wildcards-match-slash   les jokers correspondent '#133' '#174' / '#175);
  HL('                             (par d'#130'faut pour l''exclusion)');
  HL('');
  HL(' Contr'#147'le de l'''#130'crasement :');
  HL('');
  HL('      --keep-directory-symlink   (accept'#130', sans effet sous OS2-Zero)');
  HL('      --keep-newer-files     ne pas remplacer les fichiers plus r'#130'cents que');
  HL('                             leur copie dans l''archive');
  HL('  -k, --keep-old-files       ne pas remplacer les fichiers existants (erreur)');
  HL('      --no-overwrite-dir     garder les attributs des r'#130'pertoires existants');
  HL('      --one-top-level[=R'#144'P]  extraire dans un sous-r'#130'pertoire (par d'#130'faut :');
  HL('                             le nom de l''archive sans suffixe)');
  HL('      --overwrite            '#130'craser les fichiers existants');
  HL('      --overwrite-dir        changer les attributs des r'#130'pertoires existants');
  HL('                             (par d'#130'faut)');
  HL('      --recursive-unlink     vider une arborescence avant d''extraire '#133' sa');
  HL('                             place');
  HL('      --remove-files         supprimer les fichiers apr'#138's les avoir archiv'#130's');
  HL('      --skip-old-files       ne pas remplacer les fichiers existants, sans');
  HL('                             message');
  HL('  -U, --unlink-first         supprimer chaque fichier avant de l''extraire');
  HL('  -W, --verify               v'#130'rifier l''archive apr'#138's l''avoir '#130'crite');
  HL('');
  HL(' Choix du flux de sortie :');
  HL('');
  HL('      --ignore-command-error ignorer les codes de sortie des commandes');
  HL('      --no-ignore-command-error   un code de sortie non nul est une erreur');
  HL('  -O, --to-stdout            extraire les fichiers vers la sortie standard');
  HL('      --to-command=COMMANDE  passer chaque fichier extrait '#133' COMMANDE (entr'#130'e');
  HL('                             standard ; variables TAR_FILENAME, TAR_SIZE...)');
  HL('');
  HL(' Attributs des fichiers :');
  HL('');
  HL('      --atime-preserve[=M'#144'THODE]   (accept'#130', sans effet)');
  HL('      --clamp-mtime          ne changer la date que si le fichier est plus');
  HL('                             r'#130'cent que --mtime');
  HL('      --delay-directory-restore   dates des r'#130'pertoires '#133' la fin (toujours)');
  HL('      --group=NOM            imposer NOM comme groupe des fichiers ajout'#130's');
  HL('      --group-map=FICHIER    correspondance des groupes (lignes '#174' ANCIEN');
  HL('                             NOUVEAU[:GID] '#175')');
  HL('      --mode=CHANGEMENTS     imposer le mode (octal ou u+x,go-w...)');
  HL('      --mtime=DATE-OU-FICHIER   imposer la date des fichiers ajout'#130's');
  HL('  -m, --touch                ne pas restaurer la date des fichiers extraits');
  HL('      --no-delay-directory-restore   (accept'#130')');
  HL('      --no-same-owner        extraire les fichiers '#133' son propre nom');
  HL('      --no-same-permissions  appliquer le umask (sans effet sous OS2-Zero)');
  HL('      --numeric-owner        toujours utiliser les num'#130'ros d''utilisateur et');
  HL('                             de groupe');
  HL('      --owner=NOM            imposer NOM comme propri'#130'taire des fichiers');
  HL('                             ajout'#130's ('#174' root '#175' par d'#130'faut sous OS2-Zero)');
  HL('      --owner-map=FICHIER    correspondance des propri'#130'taires');
  HL('  -p, --preserve-permissions, --same-permissions');
  HL('                             extraire les permissions (lecture seule sous');
  HL('                             OS2-Zero)');
  HL('      --same-owner           extraire avec le propri'#130'taire de l''archive');
  HL('      --sort=ORDRE           ordre des r'#130'pertoires : none (par d'#130'faut), name');
  HL('                             ou inode');
  HL('  -s, --preserve-order, --same-order');
  HL('                             (accept'#130') noms dans l''ordre de l''archive');
  HL('');
  HL(' Attributs '#130'tendus (accept'#130's, sans effet sous OS2-Zero) :');
  HL('');
  HL('      --acls, --no-acls, --selinux, --no-selinux, --xattrs, --no-xattrs,');
  HL('      --xattrs-exclude=MASQUE, --xattrs-include=MASQUE');
  HL('');
  HL(' Choix du p'#130'riph'#130'rique :');
  HL('');
  HL('      --force-local          (accept'#130') l''archive est toujours locale');
  HL('  -f, --file=ARCHIVE         utiliser le fichier ARCHIVE ('#174' - '#175' : entr'#130'e ou');
  HL('                             sortie standard)');
  HL('  -F, --info-script=NOM      archives multivolumes : non prises en charge');
  HL('  -L, --tape-length=NOMBRE   archives multivolumes : non prises en charge');
  HL('  -M, --multi-volume         archives multivolumes : non prises en charge');
  HL('      --rmt-command=COMMANDE (accept'#130', sans effet : pas de bande distante)');
  HL('      --rsh-command=COMMANDE (accept'#130', sans effet)');
  HL('      --volno-file=FICHIER   '#130'crire le num'#130'ro de volume (1) dans FICHIER');
  HL('');
  HL(' Blocage :');
  HL('');
  HL('  -b, --blocking-factor=BLOCS   BLOCS x 512 octets par enregistrement (20)');
  HL('  -B, --read-full-records    (accept'#130') relire des enregistrements complets');
  HL('  -i, --ignore-zeros         ignorer les blocs nuls de l''archive');
  HL('      --record-size=NOMBRE   NOMBRE d''octets par enregistrement (multiple de');
  HL('                             512)');
  HL('');
  HL(' Format de l''archive :');
  HL('');
  HL('  -H, --format=FORMAT        cr'#130'er une archive du format indiqu'#130);
  HL('');
  HL(' FORMAT est l''un des suivants :');
  HL('    gnu                      format de GNU tar 1.13.x (par d'#130'faut)');
  HL('    oldgnu                   format GNU de tar 1.12 et avant');
  HL('    pax                      format POSIX 1003.1-2001 (pax)');
  HL('    posix                    identique '#133' pax');
  HL('    ustar                    format POSIX 1003.1-1988 (ustar)');
  HL('    v7                       ancien format de tar V7');
  HL('');
  HL('      --old-archive, --portability   identique '#133' --format=v7');
  HL('      --pax-option=MOT[[:]=VALEUR],...   options du format pax');
  HL('      --posix                identique '#133' --format=posix');
  HL('  -V, --label=TEXTE          cr'#130'er l''archive avec le nom de volume TEXTE ; '#133);
  HL('                             la lecture, TEXTE est un motif du nom de volume');
  HL('');
  HL(' Compression :');
  HL('');
  HL('  -a, --auto-compress        choisir la compression d''apr'#138's le suffixe');
  HL('  -I, --use-compress-program=PROG   filtrer par PROG (qui accepte -d)');
  HL('  -j, --bzip2                compression bzip2');
  HL('  -J, --xz                   compression xz');
  HL('      --lzip                 compression lzip');
  HL('      --lzma                 compression lzma');
  HL('      --lzop                 lzop : non pris en charge (utiliser -I)');
  HL('      --no-auto-compress     ne pas utiliser le suffixe de l''archive');
  HL('      --zstd                 zstd : non pris en charge (utiliser -I)');
  HL('  -z, --gzip, --gunzip, --ungzip   compression gzip');
  HL('  -Z, --compress, --uncompress   compression compress (LZW, .Z)');
  HL('');
  HL(' La compression d''une archive lue est reconnue automatiquement.');
  HL('');
  HL(' S'#130'lection des fichiers locaux :');
  HL('');
  HL('      --backup[=CONTR'#226'LE]    sauvegarder avant de remplacer');
  HL('      --hard-dereference     (Linux) archiver les fichiers des liens physiques');
  HL('  -h, --dereference          suivre les liens symboliques');
  HL('  -K, --starting-file=MEMBRE commencer au membre MEMBRE');
  HL('      --newer-mtime=DATE     ne comparer que la date de modification');
  HL('  -N, --newer=DATE-OU-FICHIER, --after-date=DATE-OU-FICHIER');
  HL('                             n''archiver que les fichiers plus r'#130'cents');
  HL('      --one-file-system      rester sur le m'#136'me syst'#138'me de fichiers');
  HL('  -P, --absolute-names       garder l''unit'#130' et les '#174' / '#175' de t'#136'te des noms');
  HL('      --suffix=CHA'#215'NE        suffixe des sauvegardes ('#174' ~ '#175' par d'#130'faut)');
  HL('');
  HL(' Transformation des noms :');
  HL('');
  HL('      --strip-components=NOMBRE   enlever NOMBRE composants en t'#136'te des noms');
  HL('                             '#133' l''extraction');
  HL('      --transform=EXPRESSION, --xform=EXPRESSION');
  HL('                             transformer les noms par une expression sed');
  HL('                             s/RE/REMPLACEMENT/[g][i][x][NOMBRE][rRsShH]');
  HL('');
  HL(' Sortie informative :');
  HL('');
  HL('      --checkpoint[=NOMBRE]  message de progression tous les NOMBRE');
  HL('                             enregistrements (10)');
  HL('      --checkpoint-action=ACTION   action '#133' chaque point de contr'#147'le (echo,');
  HL('                             echo=TEXTE, dot, bell, ttyout=TEXTE, sleep=N,');
  HL('                             totals)');
  HL('      --full-time            afficher les dates avec les secondes');
  HL('      --index-file=FICHIER   '#130'crire la sortie d'#130'taill'#130'e dans FICHIER');
  HL('  -l, --check-links          (accept'#130')');
  HL('      --quoting-style=STYLE  style de citation des noms (escape, literal...)');
  HL('  -R, --block-number         afficher le num'#130'ro de bloc de chaque membre');
  HL('      --show-defaults        afficher les valeurs par d'#130'faut de tar');
  HL('      --show-omitted-dirs    (accept'#130')');
  HL('      --show-transformed-names, --show-stored-names');
  HL('                             afficher les noms apr'#138's transformation');
  HL('      --totals[=SIGNAL]      afficher le total des octets '#133' la fin');
  HL('      --utc                  dates en temps universel');
  HL('  -v, --verbose              lister les fichiers trait'#130's (-vv : en d'#130'tail)');
  HL('      --warning=MOT          contr'#147'le des avertissements (none, all, no-MOT)');
  HL('  -w, --interactive, --confirmation');
  HL('                             demander une confirmation pour chaque fichier');
  HL('');
  HL(' Options de compatibilit'#130' :');
  HL('');
  HL('  -o                         en cr'#130'ation, identique '#133' --old-archive ; en');
  HL('                             extraction, identique '#133' --no-same-owner');
  HL('');
  HL(' Autres options :');
  HL('');
  HL('  -?, --help                 afficher cette aide');
  HL('      --restrict             interdire les options qui lancent des programmes');
  HL('      --usage                afficher un court message d''utilisation');
  HL('      --version              afficher la version du programme');
  HL('');
  HL('Les arguments obligatoires ou facultatifs des options longues le sont aussi');
  HL('pour les options courtes correspondantes.');
  HL('');
  HL('Suffixe de sauvegarde : '#174' ~ '#175', sauf avec --suffix ou SIMPLE_BACKUP_SUFFIX.');
  HL('Le contr'#147'le de version se r'#138'gle avec --backup ou VERSION_CONTROL :');
  HL('');
  HL('  none, off       jamais de sauvegarde');
  HL('  t, numbered     sauvegardes num'#130'rot'#130'es');
  HL('  nil, existing   num'#130'rot'#130'es s''il en existe d'#130'j'#133', simples sinon');
  HL('  never, simple   toujours des sauvegardes simples');
  HL('');
  HL('Codes de sortie : 0 succ'#138's, 1 fichiers diff'#130'rents (-d) ou modifi'#130's pendant');
  HL('l''archivage, 2 erreur fatale.');
  HL('');
  HL('*Ce* tar utilise par d'#130'faut :');
  HL('--format=gnu -f- -b20 --quoting-style=escape');
End;

Procedure ShowUsage;
Begin
  HL('Utilisation : tar [-AcdrtuxGnSkUWOmpsMBiajJzZhPlRvwo?] [-g FICHIER] [-C R'#144'P]');
  HL('                  [-T FICHIER] [-X FICHIER] [-f ARCHIVE] [-F NOM] [-L NOMBRE]');
  HL('                  [-b BLOCS] [-H FORMAT] [-V TEXTE] [-I PROG] [-K MEMBRE]');
  HL('                  [-N DATE-OU-FICHIER] [--catenate] [--concatenate] [--create]');
  HL('                  [--delete] [--diff] [--compare] [--append] [--test-label]');
  HL('                  [--list] [--update] [--extract] [--get] [--check-device]');
  HL('                  [--listed-incremental=FICHIER] [--incremental]');
  HL('                  [--hole-detection=TYPE] [--ignore-failed-read]');
  HL('                  [--level=NOMBRE] [--no-check-device] [--no-seek] [--seek]');
  HL('                  [--occurrence[=NOMBRE]] [--sparse-version=MAJ[.MIN]]');
  HL('                  [--sparse] [--add-file=FICHIER] [--directory=R'#144'P]');
  HL('                  [--exclude=MOTIF] [--exclude-backups] [--exclude-caches]');
  HL('                  [--exclude-caches-all] [--exclude-caches-under]');
  HL('                  [--exclude-ignore=FICHIER]');
  HL('                  [--exclude-ignore-recursive=FICHIER] [--exclude-tag=FICHIER]');
  HL('                  [--exclude-tag-all=FICHIER] [--exclude-tag-under=FICHIER]');
  HL('                  [--exclude-vcs] [--exclude-vcs-ignores] [--no-null]');
  HL('                  [--no-recursion] [--no-unquote] [--no-verbatim-files-from]');
  HL('                  [--null] [--recursion] [--files-from=FICHIER] [--unquote]');
  HL('                  [--verbatim-files-from] [--exclude-from=FICHIER]');
  HL('                  [--anchored] [--ignore-case] [--no-anchored]');
  HL('                  [--no-ignore-case] [--no-wildcards]');
  HL('                  [--no-wildcards-match-slash] [--wildcards]');
  HL('                  [--wildcards-match-slash] [--keep-directory-symlink]');
  HL('                  [--keep-newer-files] [--keep-old-files] [--no-overwrite-dir]');
  HL('                  [--one-top-level[=R'#144'P]] [--overwrite] [--overwrite-dir]');
  HL('                  [--recursive-unlink] [--remove-files] [--skip-old-files]');
  HL('                  [--unlink-first] [--verify] [--ignore-command-error]');
  HL('                  [--no-ignore-command-error] [--to-stdout]');
  HL('                  [--to-command=COMMANDE] [--atime-preserve[=M'#144'THODE]]');
  HL('                  [--clamp-mtime] [--delay-directory-restore] [--group=NOM]');
  HL('                  [--group-map=FICHIER] [--mode=CHANGEMENTS]');
  HL('                  [--mtime=DATE-OU-FICHIER] [--touch]');
  HL('                  [--no-delay-directory-restore] [--no-same-owner]');
  HL('                  [--no-same-permissions] [--numeric-owner] [--owner=NOM]');
  HL('                  [--owner-map=FICHIER] [--preserve-permissions]');
  HL('                  [--same-permissions] [--same-owner] [--sort=ORDRE]');
  HL('                  [--preserve-order] [--same-order] [--acls] [--no-acls]');
  HL('                  [--no-selinux] [--no-xattrs] [--selinux] [--xattrs]');
  HL('                  [--xattrs-exclude=MASQUE] [--xattrs-include=MASQUE]');
  HL('                  [--force-local] [--file=ARCHIVE] [--info-script=NOM]');
  HL('                  [--new-volume-script=NOM] [--tape-length=NOMBRE]');
  HL('                  [--multi-volume] [--rmt-command=COMMANDE]');
  HL('                  [--rsh-command=COMMANDE] [--volno-file=FICHIER]');
  HL('                  [--blocking-factor=BLOCS] [--read-full-records]');
  HL('                  [--ignore-zeros] [--record-size=NOMBRE] [--format=FORMAT]');
  HL('                  [--old-archive] [--portability] [--pax-option=keyword[[:]');
  HL('                  =value][,keyword[[:]=value]]...] [--posix] [--label=TEXTE]');
  HL('                  [--auto-compress] [--use-compress-program=PROG] [--bzip2]');
  HL('                  [--xz] [--lzip] [--lzma] [--lzop] [--no-auto-compress]');
  HL('                  [--zstd] [--gzip] [--gunzip] [--ungzip] [--compress]');
  HL('                  [--uncompress] [--backup[=CONTR'#226'LE]] [--hard-dereference]');
  HL('                  [--dereference] [--starting-file=MEMBRE]');
  HL('                  [--newer-mtime=DATE] [--newer=DATE-OU-FICHIER]');
  HL('                  [--after-date=DATE-OU-FICHIER] [--one-file-system]');
  HL('                  [--absolute-names] [--suffix=CHA'#215'NE]');
  HL('                  [--strip-components=NOMBRE] [--transform=EXPRESSION]');
  HL('                  [--xform=EXPRESSION] [--checkpoint[=NOMBRE]]');
  HL('                  [--checkpoint-action=ACTION] [--full-time]');
  HL('                  [--index-file=FICHIER] [--check-links]');
  HL('                  [--no-quote-chars=CHA'#215'NE] [--quote-chars=CHA'#215'NE]');
  HL('                  [--quoting-style=STYLE] [--block-number] [--show-defaults]');
  HL('                  [--show-omitted-dirs] [--show-transformed-names]');
  HL('                  [--show-stored-names] [--totals[=SIGNAL]] [--utc]');
  HL('                  [--verbose] [--warning=MOT] [--interactive] [--confirmation]');
  HL('                  [--help] [--restrict] [--usage] [--version] [FICHIER]...');
End;

Procedure ShowVersion;
Begin
  HL('tar (OS2-Zero) ' + TarVer);
  HL('Clone de GNU tar ' + TarVer + ' pour OS2-Zero, '#130'crit en Pascal (OS2PC).');
  HL('Formats : gnu, oldgnu, pax, ustar, v7. Compression int'#130'gr'#130'e : gzip,');
  HL('bzip2, xz, lzma, lzip et compress (lecture et '#130'criture).');
  HL('');
  HL('Auteur : Sylvain Maltais (support@gladir.com)');
  HL('https://www.gladir.com/os2-0');
End;

Procedure ShowDefaults;
Begin
  HL('--format=gnu -f- -b20 --quoting-style=escape');
End;

{ --------------------------------------------------------------------
  Programme principal
  -------------------------------------------------------------------- }

Procedure InitAll;
Begin
  ExitStat := 0;
  LstH := 1; LstN := 0;
  SLInit(TmpList); SLInit(CkActions); SLInit(ExcludeL); SLInit(ExcludeTagL);
  SLInit(ExIgnoreL); SLInit(XformL); SLInit(OwnerMapL); SLInit(GroupMapL);
  SLInit(WarnOff); SLInit(ArgOps); SLInit(Members); SLInit(WarnedLead);
  SLInit(DelayDirs); SLInit(DelayLinks); SLInit(OwnPaths); SLInit(HlNames);
  SLInit(UpdNames); SLInit(DynEx); SLInit(DynBase); SLInit(PaxRecs);
  FillChar(UpdHead, SizeOf(UpdHead), 0);
  UpdNext := Nil; UpdCap := 0; HlDev := Nil; HlIno := Nil; HlCap := 0;
  HdrRaw := Nil; HdrRawN := 0; HdrRawCap := 0;
  SpOff := Nil; SpLen := Nil; SpN := 0; SpCap := 0;
  ExtBuf := Nil; ExtCap := 0;
  NOwn := 0; NXf := 0;
  MtInitCrc;
  GetMem(MtInBuf, MtBufSz); GetMem(MtOutBuf, MtBufSz);
  GetMem(MtAwBuf, MtBufSz); GetMem(MtSrcBuf, MtBufSz);
  GetMem(TrBuf, MtBufSz); GetMem(TwBuf, MtBufSz);
  MtArcH := -1;
  ArcProgDone := 0; ArcCancel := 0;
  StartTicks := Ticks;
  MtSeed := StartTicks Xor NowTime;
  Mode := '';
  ArchName := GetEnvS('TAPE');
  If ArchName = '' Then ArchName := '-';
  BlockFactor := 20; RecSize := 10240;
  OptRecursion := True; OptUnquote := True;
  Format := FM_DEFAULT;
  OptAnchored := -1; OptIgnCase := -1; OptWild := -1; OptWildSlash := -1;
  OwnerId := 0; GroupIdOpt := 0;
  IncLevel := -1;
  VerifyPass := False;
  UgsWidth := 19;
  SubCmd := '';
  CkNext := 1;
End;

{ nom de l'archive sans repertoire ni suffixe (--one-top-level) }
Function ArcStem(Const N : String) : String;
Const NS = 18;
  Sfx : Array[1..NS] Of String[9] = ('.tar.gz', '.tar.bz2', '.tar.xz', '.tar.lzma',
    '.tar.lz', '.tar.Z', '.tar.zst', '.tar.lzo', '.tgz', '.taz', '.tbz', '.tbz2',
    '.txz', '.tlz', '.taZ', '.tzst', '.tar', '.tz2');
Var S : String; K : LongInt;
Begin
  S := MtBaseName(ToDisk(N));
  For K := 1 To NS Do
    If EndsWith(LowS(S), LowS(Sfx[K])) And (Length(S) > Length(Sfx[K])) Then
    Begin
      ArcStem := Copy(S, 1, Length(S) - Length(Sfx[K]));
      Exit;
    End;
  ArcStem := S;
End;

Procedure CollectMembers;
Var K, J : LongInt; L : TSList; S : String;
Begin
  BaseDir := '';
  For K := 0 To ArgOps.N - 1 Do
  Begin
    S := SLGet(ArgOps, K);
    Case ArgOps.V^[K] Of
      1 : SetBase(BaseDir, S);
      2 :
        Begin
          SLInit(L);
          ReadNameFile(S, L, OptUnquote And Not OptNull);
          For J := 0 To L.N - 1 Do
            If SLGet(L, J) <> '' Then
            Begin
              SLAdd(Members, SLGet(L, J));
              Members.V^[Members.N - 1] := 0;
            End;
          SLFree(L);
        End;
    Else
      Begin
        SLAdd(Members, S);
        Members.V^[Members.N - 1] := 0;
      End;
    End;
  End;
  { comme GNU tar, le nom de -K s'ajoute aux membres demandes }
  If StartFile <> '' Then
  Begin
    SLAdd(Members, StartFile);
    Members.V^[Members.N - 1] := 0;
  End;
  If (BaseDir <> '') And Not FIsDir(BaseDir) And (Mode <> 'A') Then
    Fatal(BaseDir + ' : Impossible de changer de r'#130'pertoire de travail : ' + SysErrText);
End;

Procedure WriteVolno;
Var H : LongInt; S : String;
Begin
  If VolnoFile = '' Then Exit;
  H := FCreate(ToDisk(VolnoFile));
  If H < 0 Then
  Begin
    Error(VolnoFile + ' : Impossible d'''#130'crire le num'#130'ro de volume');
    Exit;
  End;
  S := '1' + EOL;
  FWrite(H, @S[1], Length(S));
  FClose(H);
End;

Var
  MainK : LongInt;
  MainVH : LongInt;

Begin
  InitAll;
  LstTty := IsTty(1);
  { HELP TAR de CMD.EXE lance "TAR /?" : l'aide, comme les autres commandes }
  If (ParamCount = 1) And (ParamStr(1) = '/?') Then Begin ShowHelp; Quit(0); End;
  ParseArgs;
  If OptHelp Then Begin ShowHelp; Quit(0); End;
  If OptUsage Then Begin ShowUsage; Quit(0); End;
  If OptVersion Then Begin ShowVersion; Quit(0); End;
  If Mode = 'showdef' Then Begin ShowDefaults; Quit(0); End;
  If Mode = '' Then
    UsageErr('Vous devez sp'#130'cifier l''une des options ' + Q('-Acdtrux') + ', ' + Q('--delete') + ' ou ' + Q('--test-label'));
  If OptOldO Then
  Begin
    If (Mode = 'c') Or (Mode = 'r') Or (Mode = 'u') Then
    Begin
      If Format = FM_DEFAULT Then Format := FM_V7;
    End
    Else OptNoSameOwner := True;
  End;
  If Format = FM_DEFAULT Then Format := FM_GNU;
  If (OptSkipOld And OptKeepOld) Then OptSkipOld := False;
  If (ToCommand <> '') And OptToStdout Then
    UsageErr('Les options ' + Q('--to-command') + ' et ' + Q('-O') + ' sont incompatibles');
  If OptRestrict And (ToCommand <> '') Then
    Fatal('l''option --to-command n''est pas permise avec --restrict');
  If OptRestrict And (Compress = CZ_PROG) Then
    Fatal('l''option -I n''est pas permise avec --restrict');
  If (OptIncremental Or (ListedInc <> '')) And Not ((Mode = 'c') Or (Mode = 'r') Or (Mode = 'u') Or (Mode = 'x') Or (Mode = 't') Or (Mode = 'd')) Then
    UsageErr('Les options incr'#130'mentales ne s''emploient qu''avec -c, -r, -u, -x, -t ou -d');
  For MainK := 0 To XformL.N - 1 Do ParseXform(SLGet(XformL, MainK));
  If (Mode = 'c') And AutoComp And (Compress = CZ_NONE) Then Compress := SuffixComp(ArchName);
  If OptOneTop And (OneTopDir = '') Then OneTopDir := ArcStem(ArchName);
  If OptOneTop Then OneTopDir := ToSlash(OneTopDir);
  { flux de la liste }
  If IndexFile <> '' Then
  Begin
    LstH := FCreate(ToDisk(IndexFile));
    If LstH < 0 Then
    Begin
      LstH := 1;
      Fatal(IndexFile + ' : Impossible d''ouvrir : ' + SysErrText);
    End;
    LstTty := False;
  End
  Else If OptToStdout Or ((ArchName = '-') And ((Mode = 'c') Or (Mode = 'delete'))) Then
  Begin
    LstH := 2;
    LstTty := True;
  End;
  { la date de debut sert de reference aux messages de --totals }
  StartTicks := Ticks;
  If Mode = 'testlabel' Then
  Begin
    SubCmd := '--test-label';
    CollectMembers;
    TestLabel;
  End
  Else If Mode = 'delete' Then
  Begin
    SubCmd := '--delete';
    CollectMembers;
    { sans nom, GNU tar ne fait rien }
    If Members.N > 0 Then DeleteMembers;
  End
  Else
    Case Mode[1] Of
      'c' : Begin SubCmd := '-c'; CreateArchive; End;
      'r' : Begin SubCmd := '-r'; AppendArchive; End;
      'u' : Begin SubCmd := '-u'; AppendArchive; End;
      'A' : Begin SubCmd := '-A'; CatenateArchive; End;
      't', 'x', 'd' :
        Begin
          SubCmd := '-' + Mode[1];
          CollectMembers;
          ReadArchive(Mode[1], -1);
          If OptTotals Then
          Begin
            { comme GNU tar : enregistrements entiers lus }
            MainK := ((LastReadPos + RecSize - 1) Div RecSize) * RecSize;
            If MainK < TotalRead Then MainK := TotalRead;
            PrintTotals(False, MainK);
          End;
        End;
    End;
  MainVH := 0;
  WriteVolno;
  If ExitStat = 2 Then FailMsg;
  Quit(ExitStat);
End.
