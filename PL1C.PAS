{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PL1C - compilateur PL/I (PL/1) pour OS/2, Windows et DOS :
  lit un ou plusieurs sources PL/I (.PLI, .PL1) et ecrit directement un
  executable LX (OS/2), PE (Windows, console) ou MZ (MS-DOS 8086), sans
  assembleur ni editeur de liens.
}

{ PL1C - compilateur PL/I d'OS2-Zero
  ===================================

  Origine : les compilateurs PL/I du depot DEV-COOLS de l'auteur
  (PLI86.PAS, compilateur PL/I pour 8086 ; PL1CW32.PAS, PL/I vers Win32 ;
  PAS2PLI.PAS, traducteur Pascal -> PL/I), sa description du langage
  (DOC/PLI_SPEC_LANG.txt) et ses exemples (SAMPLES/PL1) ; le moteur de
  production du code est celui de MODULA2C et de COBOLC (OS2-Zero).

  Usage :
    PL1C [options] programme.pli [autres sources .pli/.pl1]
    /T:OS2 (defaut), /T:WIN, /T:DOS    cible
    /O:fichier                         nom de l'executable
    /I:rep                             repertoire des %INCLUDE
    /MARGINS:g,d                       colonnes lues (ex. 2,72)
    /SYNTAX, /ERRLIMIT:n, /FULLPATHS, /NOLOGO, /NOCHECKS, /NOWARN,
    /STACK:octets, /PRG, /M2, /V, /TIME, /MAP, /VERSION, /?
    Codes de sortie : 0 reussite, 1 erreurs, 2 usage, 3 erreur interne.

  Messages : fichier(ligne,colonne): erreur: texte (ou avertissement),
  comme les autres compilateurs d'OS2-Zero ; une erreur d'execution
  donne aussi le fichier et la ligne PL/I de l'instruction en cours.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZPL1C.PRG de 4096
  octets, lue par PL/1 Developer : +0 signature 5053435Ah, +4 etape
  (0 debut, 1 lecture, 2 syntaxe, 3 traduction, 4 code, 5 bibliotheque,
  6 fichier, 7 termine, 8 echec), +8 ligne, +12 lignes du fichier,
  +16 pourcentage, +20 erreurs, +24 avertissements, +28 fichier n,
  +32 sur m, +36 compteur, +40 nom du fichier (ASCIIZ).

  Langage accepte (sous-ensemble realiste, proche du PL/I Subset G et
  du PL/I d'IBM) :
  - format libre, commentaires / * ... * /, chaines '...' et "..."
    (apostrophe doublee), constantes de bits '1011'B, '0F'B4 (BX),
    caracteres en hexadecimal 'C1'X, binaires 1011B, decimales et
    flottantes (1.5E3) ; signe "non" : caractere 170 (page 850), 172
    (Latin-1), U+00AC (UTF-8), ^, ~ ou \ ; || et !! ; prefixes de
    conditions (SUBRG): acceptes et ignores ;
  - preprocesseur : %INCLUDE nom ; %INCLUDE 'fichier' ; %INCLUDE
    BIB(nom) ; %REPLACE nom BY valeur ; %PAGE, %SKIP... ignores ;
  - plusieurs procedures externes par source (et plusieurs sources),
    PROCEDURE OPTIONS(MAIN) (sinon la premiere), procedures internes
    imbriquees, fonctions RETURNS(...), RECURSIVE (la recursion est aussi
    detectee dans le graphe des appels), parametres par reference (une
    expression ou un argument d'un autre type passe par une copie), CHAR(*)
    et tableaux (*) a une dimension en parametre, ENTRY pour une procedure
    d'un autre source, OPTIONS(MAIN) avec un parametre CHAR VARYING (la
    ligne de commande) ;
  - DECLARE / DCL : FIXED BIN(p), FIXED DEC(p,q), FLOAT BIN/DEC(p),
    CHAR(n), CHAR(n) VARYING, BIT(n), PICTURE '...', POINTER, LABEL,
    FILE (STREAM, RECORD, INPUT, OUTPUT, UPDATE, PRINT), CONDITION, ENTRY,
    BUILTIN ; tableaux a 8 dimensions, bornes (lo:hi), DIMENSION ;
    structures a niveaux, LIKE ; INITIAL avec facteurs de repetition (n)
    et (*) ; VALUE ; STATIC, AUTOMATIC, EXTERNAL, BASED(p) avec
    ALLOCATE ... SET(p) et FREE ; factorisation DCL (A, B) FIXED ; regles
    par defaut : FIXED seul -> FIXED DEC(5,0), FLOAT seul -> FLOAT DEC(6),
    BIN seul -> FIXED BIN(15), DECLARE X; -> FIXED BIN(15), nom non
    declare -> regle I a N (FIXED BIN(15), sinon FLOAT DEC(6)), avec un
    avertissement ;
  - instructions : affectation (cibles multiples A, B = 0 ; tableau
    entier A = 0, A = B + C ; structure BY NAME ; += -= *= /= ||=),
    IF/THEN/ELSE, DO (groupe simple, WHILE, UNTIL, TO/BY, UPTHRU,
    DOWNTHRU, REPEAT, specifications multiples, DO LOOP/FOREVER), SELECT/
    WHEN/OTHERWISE, GOTO et etiquettes, LEAVE, ITERATE, CALL, RETURN, STOP,
    EXIT, BEGIN/END (blocs), PUT LIST/EDIT/DATA (FILE, STRING, SKIP, PAGE,
    LINE), GET LIST/EDIT (FILE, STRING, SKIP), formats A, B, F, E, X,
    SKIP, COLUMN, LINE, PAGE, P'image', groupes avec repetition, donnees
    repetees (A(I) DO I = 1 TO N), DISPLAY ... REPLY, OPEN (TITLE,
    LINESIZE, PAGESIZE), CLOSE, READ INTO, WRITE FROM, ON/REVERT/SIGNAL
    (ERROR, ENDFILE, ZERODIVIDE, CONVERSION, UNDEFINEDFILE, OVERFLOW,
    FIXEDOVERFLOW, SIZE, SUBSCRIPTRANGE, STRINGRANGE, ENDPAGE, KEY,
    RECORD, TRANSMIT, FINISH, CONDITION(nom)... ; ON-unit avec GOTO,
    ON ... SYSTEM), DELAY ;
  - fonctions predefinies : SUBSTR (et pseudo-variable), INDEX, LENGTH,
    MAXLENGTH, TRIM, LTRIM, RTRIM, VERIFY, SEARCH, TALLY, TRANSLATE,
    REPEAT, COPY, REVERSE, UPPERCASE, LOWERCASE, CHAR, BIT, CENTER, LEFT,
    RIGHT, HIGH, LOW, BOOL, STRING, RANK, BYTE, DATE, TIME, DATETIME, ABS,
    MOD, REM, MAX, MIN, SIGN, ROUND, TRUNC, FLOOR, CEIL, FIXED, FLOAT,
    BINARY, DECIMAL, PRECISION, MULTIPLY, DIVIDE, ADD, SUBTRACT, SQRT,
    EXP, LOG, LOG10, LOG2, SIN, COS, TAN, ASIN, ACOS, ATAN, SINH, COSH,
    TANH, SIND, COSD, TAND, ATAND, ATANH, RANDOM, HBOUND, LBOUND, DIM,
    SUM, PROD, ADDR, NULL, SYSNULL, SIZE, STORAGE, ONCODE, ONFILE,
    SYSPARM (ligne de commande).
  Non pris en charge : COMPLEX, CONTROLLED, DEFINED, AREA, GENERIC,
  ENTRY secondaires, GOTO non local, variables LABEL ou ENTRY, formats
  distants R(...), fichiers KEYED/DIRECT (KEY, KEYTO...), taches, GET
  DATA, tableaux ajustables (bornes non constantes, sauf (*) en
  parametre), sections de tableaux A(*,1).

  Semantique (comme le PL/I d'IBM) : PUT LIST ecrit sur SYSPRINT (fichier
  PRINT de 80 colonnes) aux taquets de 24 colonnes ; une valeur FIXED BIN
  ou FIXED DEC(p,q) est ecrite sur p+3 colonnes, une valeur flottante en
  forme E (3.14159E+00) ; les precisions suivent les regles du PL/I
  (FIXED DEC(5,2) + FIXED DEC(3) -> FIXED DEC(7,2), division de deux
  FIXED -> FIXED DEC(15,q)) ; la conversion d'un nombre en chaine garde
  les blancs de tete (CHAR(5) donne '    5'). La condition ENDFILE sans
  ON-unit, ZERODIVIDE, CONVERSION... terminent le programme avec un
  message (fichier, ligne).

  Fonctionnement : PL1C est fait de deux etages dans ce seul fichier :
  - parties 1 a 11 et 8 : le moteur de MODULA2C (lexeur Modula-2, types,
    portees, representation intermediaire, generateurs 80386 et 8086,
    ecriture des formats LX, PE, MZ et ELF) et la bibliotheque
    d'execution integree, en texte Modula-2 : M2RTS (couche du systeme :
    DOSCALLS sous OS/2, KERNEL32 sous Windows, INT 21h sous MS-DOS) et
    PL1LIB (PL/I : pile des chaines temporaires, chaines de caracteres et
    de bits, conversions, PUT/GET LIST/EDIT, fichiers, conditions et
    ON-units, images PICTURE, fonctions mathematiques) ;
  - parties P1 a P5 : le compilateur PL/I proprement dit : lexeur et
    preprocesseur (P1), analyse syntaxique et arbre (P2), attributs,
    types et rangement des variables (P3), expressions et fonctions
    predefinies (P4), instructions, procedures et module (P5). Le
    programme PL/I est traduit en un module Modula-2 en memoire (avec des
    reperes @fichier ligne colonne pour les messages), compile ensuite
    par le moteur avec M2RTS et PL1LIB ; /M2 garde ce texte
    intermediaire (programme.M2).

  Partie 12 : ligne de commande, enchainement, aide.

  Compilation : OS2PC -Q PL1C.PAS PL1C.EXE (cible -COS2 par defaut) ;
  le meme source se compile avec Free Pascal (fpc -Mtp PL1C.PAS) pour
  des essais sous Linux, ou PL1C accepte en plus la cible cachee
  /T:LINUX (ELF i386, appels systeme int 80h).
}

Program PL1C;

{$IFDEF FPC}
  {$MODE TP}
  {$H-}
{$ENDIF}
{$R-,S-,I-}
{$M 16777216}

Uses Dos;
{ Partie 1 - Constantes, types de base et utilitaires                  }
{ ==================================================================== }

Const
  M2C_VERSION = '1.0';
  M2C_DATE    = '2026';

  EXIT_OK      = 0;
  EXIT_ERRORS  = 1;
  EXIT_CMDLINE = 2;
  EXIT_INTERNAL = 1;

Type
  TByteArr = Array[0..$7FFFFFF] Of Byte;
  PByteArr = ^TByteArr;
  TWordArr = Array[0..$3FFFFFF] Of Word;
  PWordArr = ^TWordArr;
  TLongArr = Array[0..$3FFFFFF] Of LongInt;
  PLongArr = ^TLongArr;
  TPtrArr = Array[0..$1FFFFFF] Of Pointer;
  PPtrArr = ^TPtrArr;
  PStr = ^String;
  TStrArr = Array[0..$FFFFFF] Of PStr;
  PStrArr = ^TStrArr;

  { tampon d'octets extensible }
  TBuf = Record
    P : PByteArr;
    Len, Cap : LongInt;
  End;

Var
  OutOfMem : Boolean;

{ agrandit un tableau alloue par GetMem (Cap elements de Sz octets) }
Procedure Grow(Var P : Pointer; Var Cap : LongInt; Need, Sz : LongInt);
Var Q : Pointer; NC : LongInt;
Begin
  If Need <= Cap Then Exit;
  NC := Cap * 2;
  If NC < 64 Then NC := 64;
  While NC < Need Do NC := NC * 2;
  GetMem(Q, NC * Sz);
  FillChar(Q^, NC * Sz, 0);
  If (P <> Nil) And (Cap > 0) Then
  Begin
    Move(P^, Q^, Cap * Sz);
    FreeMem(P, Cap * Sz);
  End;
  P := Q;
  Cap := NC;
End;

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Procedure BufNeed(Var B : TBuf; N : LongInt);
Begin
  If B.Len + N > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + N, 1);
End;

Procedure BufB(Var B : TBuf; V : LongInt);
Begin
  If B.Len + 1 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 1, 1);
  B.P^[B.Len] := Byte(V);
  Inc(B.Len);
End;

Procedure BufW(Var B : TBuf; V : LongInt);
Begin
  If B.Len + 2 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 2, 1);
  B.P^[B.Len] := Byte(V); B.P^[B.Len + 1] := Byte(V Shr 8);
  Inc(B.Len, 2);
End;

Procedure BufD(Var B : TBuf; V : LongInt);
Begin
  If B.Len + 4 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 4, 1);
  B.P^[B.Len] := Byte(V); B.P^[B.Len + 1] := Byte(V Shr 8);
  B.P^[B.Len + 2] := Byte(V Shr 16); B.P^[B.Len + 3] := Byte(V Shr 24);
  Inc(B.Len, 4);
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do BufB(B, Ord(S[I]));
End;

Procedure BufZero(Var B : TBuf; N : LongInt);
Var I : LongInt;
Begin
  BufNeed(B, N);
  For I := 0 To N - 1 Do B.P^[B.Len + I] := 0;
  Inc(B.Len, N);
End;

Procedure BufAlign(Var B : TBuf; A : LongInt);
Begin
  While (B.Len Mod A) <> 0 Do BufB(B, 0);
End;

Procedure BufPutD(Var B : TBuf; Ofs, V : LongInt);
Begin
  B.P^[Ofs] := Byte(V); B.P^[Ofs + 1] := Byte(V Shr 8);
  B.P^[Ofs + 2] := Byte(V Shr 16); B.P^[Ofs + 3] := Byte(V Shr 24);
End;

Function BufGetD(Var B : TBuf; Ofs : LongInt) : LongInt;
Begin
  BufGetD := LongInt(B.P^[Ofs]) Or (LongInt(B.P^[Ofs + 1]) Shl 8) Or
    (LongInt(B.P^[Ofs + 2]) Shl 16) Or (LongInt(B.P^[Ofs + 3]) Shl 24);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function I64Str(V : Int64) : String;
Var S : String;
Begin
  Str(V, S);
  I64Str := S;
End;

Function HexStr8(V : LongInt) : String;
Const HX : String[16] = '0123456789ABCDEF';
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To 8 Do Begin R := HX[(V And 15) + 1] + R; V := V Shr 4 End;
  HexStr8 := R;
End;

Function HexStrN(V : LongInt; N : LongInt) : String;
Var R : String;
Begin
  R := HexStr8(V);
  HexStrN := Copy(R, 9 - N, N);
End;

Function UpStr(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := S;
  For I := 1 To Length(R) Do
    If (R[I] >= 'a') And (R[I] <= 'z') Then R[I] := Chr(Ord(R[I]) - 32);
  UpStr := R;
End;

Function LoStr(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := S;
  For I := 1 To Length(R) Do
    If (R[I] >= 'A') And (R[I] <= 'Z') Then R[I] := Chr(Ord(R[I]) + 32);
  LoStr := R;
End;

{ nombre avec separateur des milliers (espace), pour le bilan }
Function GroupStr(V : LongInt) : String;
Var S, R : String; I, K : LongInt;
Begin
  S := IStr(V); R := ''; K := 0;
  For I := Length(S) DownTo 1 Do
  Begin
    If (K > 0) And (K Mod 3 = 0) And (S[I] <> '-') Then R := ' ' + R;
    R := S[I] + R;
    Inc(K);
  End;
  GroupStr := R;
End;

Function FileBase(Const P : String) : String;
Var I : LongInt; R : String;
Begin
  R := P;
  For I := Length(R) DownTo 1 Do
    If (R[I] = '\') Or (R[I] = '/') Or (R[I] = ':') Then
    Begin
      R := Copy(R, I + 1, 255);
      Break;
    End;
  FileBase := R;
End;

Function FileDir(Const P : String) : String;
Var I : LongInt;
Begin
  FileDir := '';
  For I := Length(P) DownTo 1 Do
    If (P[I] = '\') Or (P[I] = '/') Or (P[I] = ':') Then
    Begin
      FileDir := Copy(P, 1, I);
      Exit;
    End;
End;

Function ChangeExt(Const P, E : String) : String;
Var I : LongInt;
Begin
  For I := Length(P) DownTo 1 Do
  Begin
    If (P[I] = '\') Or (P[I] = '/') Or (P[I] = ':') Then Break;
    If P[I] = '.' Then
    Begin
      ChangeExt := Copy(P, 1, I - 1) + E;
      Exit;
    End;
  End;
  ChangeExt := P + E;
End;

Function FileExists(Const P : String) : Boolean;
Var F : File;
Begin
  Assign(F, P);
  FileMode := 0;
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End
  Else FileExists := False;
  FileMode := 2;
End;

{ lit un fichier entier dans un tampon (un seul BlockRead) }
Function LoadFile(Const P : String; Var B : TBuf) : Boolean;
Var F : File; N, Got : LongInt;
Begin
  LoadFile := False;
  BufInit(B);
  Assign(F, P);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  N := FileSize(F);
  BufNeed(B, N + 4);
  Got := 0;
  If N > 0 Then BlockRead(F, B.P^[0], N, Got);
  Close(F);
  If IOResult <> 0 Then ;
  B.Len := Got;
  LoadFile := True;
End;

{ ecrit un tampon par blocs de 32 Ko au moins }
Function SaveFile(Const P : String; Var B : TBuf) : Boolean;
Var F : File; K, N, W : LongInt;
Begin
  SaveFile := False;
  Assign(F, P);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  K := 0;
  While K < B.Len Do
  Begin
    N := B.Len - K;
    If N > 65536 Then N := 65536;
    W := 0;
    BlockWrite(F, B.P^[K], N, W);
    If W <> N Then
    Begin
      Close(F);
      If IOResult <> 0 Then ;
      Exit;
    End;
    K := K + N;
  End;
  Close(F);
  SaveFile := IOResult = 0;
End;

Procedure DelFile(Const P : String);
Var F : File;
Begin
  Assign(F, P);
  Erase(F);
  If IOResult <> 0 Then ;
End;

{ ==================================================================== }
{ Noms (identificateurs) : table de hachage, un numero par nom          }
{ ==================================================================== }

Const
  NAME_HASH = 8192;

Var
  NameStr : PStrArr;
  NameNext : PLongArr;
  NameCnt, NameCap, NameNCap : LongInt;
  NameHead : Array[0..NAME_HASH - 1] Of LongInt;

Function NameHashOf(Const S : String) : LongInt;
Var H, I : LongInt;
Begin
  H := 5381;
  For I := 1 To Length(S) Do H := ((H Shl 5) + H + Ord(S[I])) And $FFFFFF;
  NameHashOf := H And (NAME_HASH - 1);
End;

Function NameId(Const S : String) : LongInt;
Var H, K : LongInt; P : PStr; B : PByteArr;
Begin
  H := NameHashOf(S);
  K := NameHead[H];
  While K > 0 Do
  Begin
    If NameStr^[K]^ = S Then Begin NameId := K; Exit; End;
    K := NameNext^[K];
  End;
  Inc(NameCnt);
  If NameCnt >= NameCap Then Grow(Pointer(NameStr), NameCap, NameCnt + 1, SizeOf(PStr));
  If NameCnt >= NameNCap Then Grow(Pointer(NameNext), NameNCap, NameCnt + 1, 4);
  { OS2PC lit aussi les chaines jusqu'au zero final : on le range }
  GetMem(B, Length(S) + 2);
  Move(S, B^, Length(S) + 1);
  B^[Length(S) + 1] := 0;
  P := Pointer(B);
  NameStr^[NameCnt] := P;
  NameNext^[NameCnt] := NameHead[H];
  NameHead[H] := NameCnt;
  NameId := NameCnt;
End;

Function NameOf(K : LongInt) : String;
Begin
  If (K <= 0) Or (K > NameCnt) Then NameOf := '' Else NameOf := NameStr^[K]^;
End;

Type
  TInt64Arr = Array[0..$FFFFFF] Of Int64;
  TDblArr = Array[0..$FFFFFF] Of Double;

{ ==================================================================== }
{ Chaines litterales (octets, Latin-1)                                 }
{ ==================================================================== }

Var
  SPool : PByteArr;
  SPoolLen, SPoolCap : LongInt;
  SLitStart, SLitLen : PLongArr;
  SLitCnt, SLitCap, SLitCap2 : LongInt;
  SCur : Array[0..8191] Of Byte;   { chaine en construction (lexeur) }
  SCurLen : LongInt;

Function SLitAdd : LongInt;
Var I : LongInt;
Begin
  { doublon recent ? (les petites chaines sont souvent repetees) }
  Inc(SLitCnt);
  If SLitCnt >= SLitCap Then Grow(Pointer(SLitStart), SLitCap, SLitCnt + 1, 4);
  If SLitCnt >= SLitCap2 Then Grow(Pointer(SLitLen), SLitCap2, SLitCnt + 1, 4);
  If SPoolLen + SCurLen + 1 > SPoolCap Then Grow(Pointer(SPool), SPoolCap, SPoolLen + SCurLen + 1, 1);
  SLitStart^[SLitCnt] := SPoolLen;
  SLitLen^[SLitCnt] := SCurLen;
  For I := 0 To SCurLen - 1 Do SPool^[SPoolLen + I] := SCur[I];
  Inc(SPoolLen, SCurLen);
  SLitAdd := SLitCnt;
End;

{ chaine Pascal -> litteral }
Function SLitOf(Const S : String) : LongInt;
Var I : LongInt;
Begin
  SCurLen := Length(S);
  For I := 1 To Length(S) Do SCur[I - 1] := Ord(S[I]);
  SLitOf := SLitAdd;
End;

{ litteral -> chaine courte (tronquee a 250) }
Function SLitStr(K : LongInt) : String;
Var R : String; I, N : LongInt;
Begin
  R := '';
  N := SLitLen^[K];
  If N > 250 Then N := 250;
  For I := 0 To N - 1 Do R := R + Chr(SPool^[SLitStart^[K] + I]);
  SLitStr := R;
End;

Function SameLit(A, B : LongInt) : Boolean;
Var I : LongInt;
Begin
  SameLit := False;
  If SLitLen^[A] <> SLitLen^[B] Then Exit;
  For I := 0 To SLitLen^[A] - 1 Do
    If SPool^[SLitStart^[A] + I] <> SPool^[SLitStart^[B] + I] Then Exit;
  SameLit := True;
End;

{ ==================================================================== }
{ Options de la ligne de commande                                      }
{ ==================================================================== }

Const
  PL_OS2 = 1; PL_WIN32 = 2; PL_DOS = 3; PL_LINUX = 4;
  MAX_INCDIRS = 32;

Type
  TOptions = Record
    OutFile : String;
    Platform : LongInt;
    ErrorLimit : LongInt;
    FullPaths, NoLogo, Quiet, Verbose, ShowTime : Boolean;
    Listing, AsmOut, MapFile : Boolean;
    StackSize : LongInt;
    SyntaxOnly, Prg, Version, Help, Test, NoChecks, NoWarn : Boolean;
    HelpTopic : String;
    IncCnt : LongInt;
    IncDirs : Array[1..MAX_INCDIRS] Of String[127];
  End;

Var
  Opt : TOptions;

{ ==================================================================== }
{ Fichiers sources                                                     }
{ ==================================================================== }

Const
  MAX_FILES = 250;

Var
  SrcName : Array[0..MAX_FILES] Of String[127];   { 0 : bibliotheque integree }
  SrcLines : Array[0..MAX_FILES] Of LongInt;
  SrcCnt : LongInt;

{ ==================================================================== }
{ Messages et progression                                              }
{ ==================================================================== }

Var
  ErrCnt, WarnCnt : LongInt;
  Suppress : LongInt;        { > 0 : passe a blanc, aucun message }
  SupErrs : LongInt;         { erreurs tues pendant une passe a blanc }
  ErrLimitHit : Boolean;
  PrgMem : PLongArr;         { \SHAREMEM\ZPL1C.PRG (ou Nil) }
  PrgCounter : LongInt;
  LastErrLn, LastErrCl : LongInt;
  LibErrors : LongInt;

{$IFDEF OS2PC}
Function DosAllocSharedMem(PPB, PName, Cb, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'DosAllocSharedMem';
Function DosGetNamedSharedMem(PPB, PName, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'DosGetNamedSharedMem';
{$ENDIF}

Procedure PrgOpen;
{$IFDEF OS2PC}
Var M : LongInt; Nm : Array[0..31] Of Char; S : String; I : LongInt;
{$ENDIF}
Begin
  PrgMem := Nil;
{$IFDEF OS2PC}
  S := '\SHAREMEM\ZPL1C.PRG';
  For I := 1 To Length(S) Do Nm[I - 1] := S[I];
  Nm[Length(S)] := #0;
  M := 0;
  If DosAllocSharedMem(LongInt(@M), LongInt(@Nm[0]), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@M), LongInt(@Nm[0]), 3) <> 0 Then M := 0;
  If M <> 0 Then PrgMem := PLongArr(Pointer(M));
{$ENDIF}
End;

Function BufLines(Var B : TBuf) : LongInt;
Var I, N : LongInt;
Begin
  N := 1;
  For I := 0 To B.Len - 1 Do If B.P^[I] = 10 Then Inc(N);
  BufLines := N;
End;

Procedure PrgSet(Step, Pct : LongInt);
Begin
  If PrgMem = Nil Then Exit;
  PrgMem^[1] := Step;
  If Pct > PrgMem^[4] Then PrgMem^[4] := Pct;
  PrgMem^[5] := ErrCnt;
  PrgMem^[6] := WarnCnt;
  Inc(PrgCounter);
  PrgMem^[9] := PrgCounter;
End;

Procedure PrgFile(FileNo, FileCnt, Lines : LongInt; Const Nm : String);
Var I, N : LongInt; P : PByteArr;
Begin
  If PrgMem = Nil Then Exit;
  PrgMem^[7] := FileNo;
  PrgMem^[8] := FileCnt;
  PrgMem^[3] := Lines;
  PrgMem^[2] := 0;
  P := PByteArr(Pointer(PrgMem));
  N := Length(Nm);
  If N > 62 Then N := 62;
  For I := 0 To N - 1 Do P^[40 + I] := Ord(Nm[I + 1]);
  P^[40 + N] := 0;
  Inc(PrgCounter);
  PrgMem^[9] := PrgCounter;
End;

Procedure PrgLine(Ln : LongInt);
Begin
  If PrgMem = Nil Then Exit;
  PrgMem^[2] := Ln;
  Inc(PrgCounter);
  PrgMem^[9] := PrgCounter;
End;

{ position : Cl = numero de fichier * 65536 + colonne }
Function PosText(Ln, Cl : LongInt) : String;
Var F : LongInt; N : String;
Begin
  F := (Cl Shr 16) And $FF;
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'PL1C'; Exit; End;
  N := SrcName[F];
  If (F > 0) And Not Opt.FullPaths Then N := FileBase(N);
  PosText := N + '(' + IStr(Ln) + ',' + IStr(Cl And $FFFF) + ')';
End;

Procedure OutLine(Const S : String);
Begin
  WriteLn(S);
End;

Procedure ErrorAt(Ln, Cl : LongInt; Const Msg : String);
Begin
  If Suppress > 0 Then Begin Inc(SupErrs); Exit; End;
  If ErrLimitHit Then Exit;
  { une seule erreur par position }
  If (Ln > 0) And (Ln = LastErrLn) And (Cl = LastErrCl) Then Exit;
  LastErrLn := Ln; LastErrCl := Cl;
  Inc(ErrCnt);
  If ((Cl Shr 16) And $FF) = 0 Then If Ln > 0 Then Inc(LibErrors);
  If (Ln > 0) And (((Cl Shr 16) And $FF) <= SrcCnt) Then
    OutLine(PosText(Ln, Cl) + ': erreur: ' + Msg)
  Else
    OutLine('PL1C: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('PL1C: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('PL1C: erreur: ' + Msg);
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure WarnAt(Ln, Cl : LongInt; Const Msg : String);
Begin
  If Suppress > 0 Then Exit;
  If Opt.NoWarn Then Exit;
  If ((Cl Shr 16) And $FF) = 0 Then Exit;   { pas d'avertissement dans la bibliotheque }
  Inc(WarnCnt);
  OutLine(PosText(Ln, Cl) + ': avertissement: ' + Msg);
  If PrgMem <> Nil Then PrgMem^[6] := WarnCnt;
End;

Procedure Fatal(Const Msg : String);
Begin
  OutLine('PL1C: erreur: erreur interne : ' + Msg);
  Halt(EXIT_INTERNAL);
End;

{ ---------------- lecture exacte des nombres reels ----------------
  StrToDbl lit un litteral decimal ("123.45E-6") et rend le double le
  plus proche (arrondi au pair), sans passer par Val/strtod (le strtod
  du systeme n'est pas toujours exact) : grands entiers en base 65536,
  quotient de 58 bits obtenu par division binaire, puis arrondi. }
Const
  BGL = 440;
Type
  TBig = Record
    N : LongInt;
    L : Array[0..BGL - 1] Of LongInt;
  End;
Var
  BgNum, BgDen, BgTmp : TBig;

Procedure BigSet(Var A : TBig; V : LongInt);
Begin
  A.N := 0;
  While V > 0 Do Begin A.L[A.N] := V And $FFFF; Inc(A.N); V := V Shr 16; End;
End;

Procedure BigMulAdd(Var A : TBig; M, Ad : LongInt);
Var I, T, C : LongInt;
Begin
  C := Ad;
  For I := 0 To A.N - 1 Do
  Begin
    T := A.L[I] * M + C;
    A.L[I] := T And $FFFF;
    C := T Shr 16;
  End;
  While (C > 0) And (A.N < BGL) Do Begin A.L[A.N] := C And $FFFF; Inc(A.N); C := C Shr 16; End;
End;

Procedure BigPow10(Var A : TBig; E : LongInt);
Begin
  While E >= 4 Do Begin BigMulAdd(A, 10000, 0); Dec(E, 4); End;
  While E > 0 Do Begin BigMulAdd(A, 10, 0); Dec(E); End;
End;

Function BigBits(Var A : TBig) : LongInt;
Var V, B : LongInt;
Begin
  While (A.N > 0) And (A.L[A.N - 1] = 0) Do Dec(A.N);
  If A.N = 0 Then Begin BigBits := 0; Exit; End;
  V := A.L[A.N - 1]; B := 0;
  While V > 0 Do Begin Inc(B); V := V Shr 1; End;
  BigBits := (A.N - 1) * 16 + B;
End;

{ D := S * 2^Bits }
Procedure BigShl(Var D, S : TBig; Bits : LongInt);
Var W, B, I, V, C : LongInt;
Begin
  W := Bits Div 16; B := Bits Mod 16;
  D.N := 0;
  For I := 0 To W - 1 Do If I < BGL Then D.L[I] := 0;
  C := 0;
  For I := 0 To S.N - 1 Do
  Begin
    If I + W >= BGL Then Break;
    V := (S.L[I] Shl B) Or C;
    D.L[I + W] := V And $FFFF;
    C := V Shr 16;
  End;
  D.N := S.N + W;
  If D.N > BGL Then D.N := BGL;
  If (C > 0) And (D.N < BGL) Then Begin D.L[D.N] := C; Inc(D.N); End;
End;

Function BigCmp(Var A, B : TBig) : LongInt;
Var I : LongInt;
Begin
  While (A.N > 0) And (A.L[A.N - 1] = 0) Do Dec(A.N);
  While (B.N > 0) And (B.L[B.N - 1] = 0) Do Dec(B.N);
  If A.N <> B.N Then Begin If A.N > B.N Then BigCmp := 1 Else BigCmp := -1; Exit; End;
  For I := A.N - 1 DownTo 0 Do
    If A.L[I] <> B.L[I] Then
    Begin
      If A.L[I] > B.L[I] Then BigCmp := 1 Else BigCmp := -1;
      Exit;
    End;
  BigCmp := 0;
End;

{ A := A - B (A >= B) }
Procedure BigSub(Var A, B : TBig);
Var I, T, Br : LongInt;
Begin
  Br := 0;
  For I := 0 To A.N - 1 Do
  Begin
    T := A.L[I] - Br;
    If I < B.N Then T := T - B.L[I];
    If T < 0 Then Begin T := T + 65536; Br := 1; End Else Br := 0;
    A.L[I] := T;
  End;
End;

{ rend False si le nombre depasse la capacite d'un double }
Function StrToDbl(Const S : String; Var D : Double) : Boolean;
Var
  I, Nd, E10, Ev, Sh, Lq, Ebin, B, Grp, GrpN : LongInt;
  Dot, Neg, Trunc1, Sticky, Up : Boolean;
  Q, M, Dropped, Half, Bits : Int64;
  Dg : Array[0..767] Of Byte;
Begin
  StrToDbl := True;
  Bits := 0;
  Move(Bits, D, 8);
  Nd := 0; E10 := 0; Dot := False; Trunc1 := False;
  I := 1;
  While I <= Length(S) Do
  Begin
    If (S[I] >= '0') And (S[I] <= '9') Then
    Begin
      If (Nd = 0) And (S[I] = '0') Then
      Begin
        If Dot Then Dec(E10);
      End
      Else If Nd < 760 Then
      Begin
        Dg[Nd] := Ord(S[I]) - 48; Inc(Nd);
        If Dot Then Dec(E10);
      End
      Else
      Begin
        If S[I] <> '0' Then Trunc1 := True;
        If Not Dot Then Inc(E10);
      End;
    End
    Else If S[I] = '.' Then Dot := True
    Else Break;
    Inc(I);
  End;
  If Trunc1 Then Begin Dg[Nd] := 1; Inc(Nd); Dec(E10); End;
  If (I <= Length(S)) And ((S[I] = 'E') Or (S[I] = 'e')) Then
  Begin
    Inc(I); Neg := False;
    If (I <= Length(S)) And ((S[I] = '+') Or (S[I] = '-')) Then Begin Neg := S[I] = '-'; Inc(I); End;
    Ev := 0;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
    Begin
      If Ev < 100000 Then Ev := Ev * 10 + Ord(S[I]) - 48;
      Inc(I);
    End;
    If Neg Then E10 := E10 - Ev Else E10 := E10 + Ev;
  End;
  While (Nd > 0) And (Dg[Nd - 1] = 0) Do Begin Dec(Nd); Inc(E10); End;
  If Nd = 0 Then Exit;
  If Nd + E10 > 310 Then Begin StrToDbl := False; Exit; End;
  If Nd + E10 < -326 Then Exit;
  { numerateur : les chiffres, par groupes de 4 }
  BigSet(BgNum, 0); Grp := 0; GrpN := 0;
  For I := 0 To Nd - 1 Do
  Begin
    Grp := Grp * 10 + Dg[I]; Inc(GrpN);
    If GrpN = 4 Then Begin BigMulAdd(BgNum, 10000, Grp); Grp := 0; GrpN := 0; End;
  End;
  If GrpN > 0 Then
  Begin
    B := 1; For I := 1 To GrpN Do B := B * 10;
    BigMulAdd(BgNum, B, Grp);
  End;
  BigSet(BgDen, 1);
  If E10 >= 0 Then BigPow10(BgNum, E10) Else BigPow10(BgDen, -E10);
  Sh := 57 - (BigBits(BgNum) - BigBits(BgDen));
  If Sh > 0 Then Begin BigShl(BgTmp, BgNum, Sh); BgNum := BgTmp; End
  Else If Sh < 0 Then Begin BigShl(BgTmp, BgDen, -Sh); BgDen := BgTmp; End;
  { quotient binaire (au plus 59 bits) }
  Q := 0;
  For B := 59 DownTo 0 Do
  Begin
    BigShl(BgTmp, BgDen, B);
    If BigCmp(BgNum, BgTmp) >= 0 Then
    Begin
      BigSub(BgNum, BgTmp);
      Q := Q Or (Int64(1) Shl B);
    End;
  End;
  Sticky := BigBits(BgNum) > 0;
  Lq := 0; M := Q;
  While M > 0 Do Begin Inc(Lq); M := M Shr 1; End;
  Ebin := Lq - 1 - Sh;
  B := Lq - 53;
  If Ebin < -1022 Then B := B + (-1022 - Ebin);
  If B >= 62 Then Exit;
  M := Q Shr B;
  Dropped := Q And ((Int64(1) Shl B) - 1);
  Half := Int64(1) Shl (B - 1);
  Up := (Dropped > Half) Or ((Dropped = Half) And (Sticky Or Odd(M)));
  If Up Then M := M + 1;
  If Ebin >= -1022 Then
  Begin
    If M = (Int64(1) Shl 53) Then Begin M := M Shr 1; Inc(Ebin); End;
    If Ebin > 1023 Then Begin StrToDbl := False; Exit; End;
    Bits := (Int64(Ebin + 1023) Shl 52) Or (M And ((Int64(1) Shl 52) - 1));
  End
  Else Bits := M;
  Move(Bits, D, 8);
End;
{ ==================================================================== }
{ ==================================================================== }
{ Partie 2 - Lexeur Modula-2                                           }
{ ==================================================================== }
{ Les jetons de tous les fichiers sont ranges dans des tableaux        }
{ communs (TokK, TokLn, TokCl...) : un module se relit en revenant a   }
{ son premier jeton, ce qui permet de traduire le corps d'une          }
{ procedure apres toutes les declarations de son bloc. Modula-2        }
{ distingue majuscules et minuscules ; les mots reserves (en           }
{ majuscules) sont les premiers noms (KW_FIRST + numero). Litteraux :  }
{ entiers decimaux, octaux (17B), hexadecimaux (0FFH), caracteres      }
{ (101C), reels (1.5E3, lus exactement par StrToDbl), chaines '...' ou }
{ "..." ; commentaires (* ... *) emboites, pragmas <* ... *> ignores.  }
{ Preprocesseur de la bibliotheque integree (fichier 0 seulement), en  }
{ debut de ligne : #IF [NOT] SYMBOLE / #ELSIF / #ELSE / #END, avec les }
{ symboles OS2, WIN32, DOS et LINUX.                                   }
{ ==================================================================== }

Const
  T_EOF = 0; T_ID = 1; T_INT = 2; T_REAL = 3; T_STR = 4; T_CHR = 5;
  T_PLUS = 10; T_MINUS = 11; T_STAR = 12; T_SLASH = 13; T_ASSIGN = 14;
  T_AMP = 15; T_DOT = 16; T_COMMA = 17; T_SEMI = 18; T_LPAR = 19;
  T_RPAR = 20; T_LBRACK = 21; T_RBRACK = 22; T_LBRACE = 23; T_RBRACE = 24;
  T_CARET = 25; T_EQ = 26; T_NE = 27; T_LT = 28; T_GT = 29; T_LE = 30;
  T_GE = 31; T_DOTDOT = 32; T_COLON = 33; T_BAR = 34; T_TILDE = 35;

  KW_COUNT = 40;
  KW_FIRST = 50;
  KW_NAMES : Array[1..KW_COUNT] Of String[14] = (
    'AND', 'ARRAY', 'BEGIN', 'BY', 'CASE', 'CONST', 'DEFINITION', 'DIV',
    'DO', 'ELSE', 'ELSIF', 'END', 'EXIT', 'EXPORT', 'FOR', 'FROM', 'IF',
    'IMPLEMENTATION', 'IMPORT', 'IN', 'LOOP', 'MOD', 'MODULE', 'NOT', 'OF',
    'OR', 'POINTER', 'PROCEDURE', 'QUALIFIED', 'RECORD', 'REPEAT', 'RETURN',
    'SET', 'THEN', 'TO', 'TYPE', 'UNTIL', 'VAR', 'WHILE', 'WITH');

  K_AND = 51; K_ARRAY = 52; K_BEGIN = 53; K_BY = 54; K_CASE = 55;
  K_CONST = 56; K_DEFINITION = 57; K_DIV = 58; K_DO = 59; K_ELSE = 60;
  K_ELSIF = 61; K_END = 62; K_EXIT = 63; K_EXPORT = 64; K_FOR = 65;
  K_FROM = 66; K_IF = 67; K_IMPLEMENTATION = 68; K_IMPORT = 69; K_IN = 70;
  K_LOOP = 71; K_MOD = 72; K_MODULE = 73; K_NOT = 74; K_OF = 75; K_OR = 76;
  K_POINTER = 77; K_PROCEDURE = 78; K_QUALIFIED = 79; K_RECORD = 80;
  K_REPEAT = 81; K_RETURN = 82; K_SET = 83; K_THEN = 84; K_TO = 85;
  K_TYPE = 86; K_UNTIL = 87; K_VAR = 88; K_WHILE = 89; K_WITH = 90;

Var
  TokK, TokLn, TokCl, TokN : PLongArr;
  TokV : ^TInt64Arr;
  TokR : ^TDblArr;
  TokCnt, TokCap : LongInt;
  LxBuf : TBuf;
  LxPos, LxLine, LxLineStart, LxFile, LxEnd : LongInt;
  PpSyms : String;             { ;OS2;M2C; }
  LxGen : Boolean;             { texte produit par le traducteur COBOL : reperes @f l c }
  LxGenCol : LongInt;

Procedure TokGrow;
Var C1, C2, C3, C4, C5, C6 : LongInt;
Begin
  If TokCnt + 1 < TokCap Then Exit;
  C1 := TokCap; C2 := TokCap; C3 := TokCap; C4 := TokCap; C5 := TokCap; C6 := TokCap;
  Grow(Pointer(TokK), C1, TokCnt + 2, 4);
  Grow(Pointer(TokLn), C2, TokCnt + 2, 4);
  Grow(Pointer(TokCl), C3, TokCnt + 2, 4);
  Grow(Pointer(TokN), C4, TokCnt + 2, 4);
  Grow(Pointer(TokV), C5, TokCnt + 2, 8);
  Grow(Pointer(TokR), C6, TokCnt + 2, 8);
  TokCap := C1;
End;

Procedure LexInitNames;
Var I : LongInt;
Begin
  For I := 1 To KW_COUNT Do
    If NameId(KW_NAMES[I]) <> I Then Fatal('mots r' + #130 + 'serv' + #130 + 's');
End;

Function LxCh(Ofs : LongInt) : LongInt;
Begin
  If LxPos + Ofs < LxEnd Then LxCh := LxBuf.P^[LxPos + Ofs] Else LxCh := 0;
End;

Procedure LxErr(Const Msg : String);
Begin
  ErrorAt(LxLine, (LxFile Shl 16) Or (LxPos - LxLineStart + 1), Msg);
End;

Function IsIdCh(C : LongInt) : Boolean;
Begin
  IsIdCh := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
    ((C >= 48) And (C <= 57)) Or (C = 95);
End;

Function IsLetter(C : LongInt) : Boolean;
Begin
  IsLetter := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C = 95);
End;

Function DigVal(C : LongInt) : LongInt;
Begin
  If (C >= 48) And (C <= 57) Then DigVal := C - 48
  Else If (C >= 65) And (C <= 70) Then DigVal := C - 55
  Else DigVal := 99;
End;

Procedure AddTok(K, Col : LongInt);
Begin
  TokGrow;
  TokK^[TokCnt] := K;
  TokLn^[TokCnt] := LxLine;
  If LxGen Then Col := LxGenCol;
  TokCl^[TokCnt] := (LxFile Shl 16) Or Col;
  TokN^[TokCnt] := 0;
  TokV^[TokCnt] := 0;
  TokR^[TokCnt] := 0;
  Inc(TokCnt);
End;

{ ---------------- preprocesseur de la bibliotheque ---------------- }

Var
  PpStack : Array[0..31] Of LongInt;   { 0 actif, 1 inactif (branche a venir), 2 inactif (deja pris) }
  PpTop : LongInt;

Function PpActive : Boolean;
Var I : LongInt;
Begin
  PpActive := True;
  For I := 1 To PpTop Do If PpStack[I] <> 0 Then Begin PpActive := False; Exit; End;
End;

Function PpEval(S : String) : Boolean;
Var Neg, R : Boolean; W : String; I : LongInt;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  Neg := False;
  If Copy(S, 1, 4) = 'NOT ' Then Begin Neg := True; Delete(S, 1, 4); End;
  W := '';
  I := 1;
  While (I <= Length(S)) And IsIdCh(Ord(S[I])) Do Begin W := W + S[I]; Inc(I); End;
  R := Pos(';' + W + ';', PpSyms) > 0;
  If Neg Then R := Not R;
  PpEval := R;
End;

{ ligne de directive (LxPos sur '#') : rend la ligne lue }
Procedure PpDirective;
Var S, W : String; C : LongInt;
Begin
  S := '';
  While (LxPos < LxEnd) And (LxBuf.P^[LxPos] <> 10) Do
  Begin
    C := LxBuf.P^[LxPos];
    If (C <> 13) And (Length(S) < 200) Then S := S + Chr(C);
    Inc(LxPos);
  End;
  W := UpStr(Copy(S, 2, 255));
  If Copy(W, 1, 3) = 'IF ' Then
  Begin
    If PpTop >= 31 Then Begin LxErr('#IF trop imbriqu' + #130 + 's'); Exit; End;
    Inc(PpTop);
    If PpEval(Copy(W, 4, 255)) Then PpStack[PpTop] := 0 Else PpStack[PpTop] := 1;
  End
  Else If Copy(W, 1, 6) = 'ELSIF ' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#ELSIF sans #IF'); Exit; End;
    If PpStack[PpTop] = 0 Then PpStack[PpTop] := 2
    Else If (PpStack[PpTop] = 1) And PpEval(Copy(W, 7, 255)) Then PpStack[PpTop] := 0;
  End
  Else If Copy(W, 1, 4) = 'ELSE' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#ELSE sans #IF'); Exit; End;
    If PpStack[PpTop] = 1 Then PpStack[PpTop] := 0 Else PpStack[PpTop] := 2;
  End
  Else If Copy(W, 1, 3) = 'END' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#END sans #IF'); Exit; End;
    Dec(PpTop);
  End
  Else LxErr('directive inconnue : ' + S);
End;

{ saute une ligne entiere (branche inactive) }
Procedure PpSkipLine;
Begin
  While (LxPos < LxEnd) And (LxBuf.P^[LxPos] <> 10) Do Inc(LxPos);
End;

{ ---------------- nombres ---------------- }

Procedure LexNumber;
Var Col, St, I, C, D, Base : LongInt; S : String; V : Int64; R : Double;
    IsReal, Bad, Ovf : Boolean; Last : Char;
Begin
  Col := LxPos - LxLineStart + 1;
  St := LxPos;
  S := '';
  { chiffres hexadecimaux possibles (suffixes H, B, C) }
  While ((LxCh(0) >= 48) And (LxCh(0) <= 57)) Or ((LxCh(0) >= 65) And (LxCh(0) <= 70)) Do
  Begin
    If Length(S) < 250 Then S := S + Chr(LxCh(0));
    Inc(LxPos);
  End;
  IsReal := False;
  If LxCh(0) = Ord('H') Then
  Begin
    Inc(LxPos);
    Base := 16;
  End
  Else
  Begin
    Last := S[Length(S)];
    Base := 10;
    If (Last = 'B') Or (Last = 'C') Then
    Begin
      Bad := False;
      For I := 1 To Length(S) - 1 Do If Not (S[I] In ['0'..'7']) Then Bad := True;
      If Not Bad Then
      Begin
        Base := 8;
        Delete(S, Length(S), 1);
        If Last = 'C' Then Base := -8;
      End;
    End;
    If (Base = 10) And (LxCh(0) = Ord('.')) And (LxCh(1) <> Ord('.')) Then
    Begin
      { reel : chiffres . chiffres [E [+-] chiffres] }
      IsReal := True;
      S := S + '.';
      Inc(LxPos);
      While (LxCh(0) >= 48) And (LxCh(0) <= 57) Do
      Begin
        If Length(S) < 250 Then S := S + Chr(LxCh(0));
        Inc(LxPos);
      End;
      If (LxCh(0) = Ord('E')) Or (LxCh(0) = Ord('D')) Then
      Begin
        If ((LxCh(1) >= 48) And (LxCh(1) <= 57)) Or
           (((LxCh(1) = Ord('+')) Or (LxCh(1) = Ord('-'))) And (LxCh(2) >= 48) And (LxCh(2) <= 57)) Then
        Begin
          S := S + 'E';
          Inc(LxPos);
          If (LxCh(0) = Ord('+')) Or (LxCh(0) = Ord('-')) Then Begin S := S + Chr(LxCh(0)); Inc(LxPos); End;
          While (LxCh(0) >= 48) And (LxCh(0) <= 57) Do
          Begin
            If Length(S) < 250 Then S := S + Chr(LxCh(0));
            Inc(LxPos);
          End;
        End;
      End;
    End;
  End;
  If IsReal Then
  Begin
    AddTok(T_REAL, Col);
    If Not StrToDbl(S, R) Then
    Begin
      LxErr('nombre r' + #130 + 'el trop grand : ' + S);
      R := 0;
    End;
    TokR^[TokCnt - 1] := R;
    Exit;
  End;
  If IsIdCh(LxCh(0)) Then
  Begin
    LxErr('nombre incorrect');
    While IsIdCh(LxCh(0)) Do Inc(LxPos);
  End;
  V := 0; Ovf := False; Bad := False;
  For I := 1 To Length(S) Do
  Begin
    D := DigVal(Ord(S[I]));
    If D >= Abs(Base) Then Bad := True
    Else
    Begin
      V := V * Abs(Base) + D;
      If V > $FFFFFFFF Then Begin Ovf := True; V := 0; End;
    End;
  End;
  If Bad Then LxErr('chiffre incorrect dans le nombre ' + S)
  Else If Ovf Then LxErr('nombre trop grand (32 bits au plus) : ' + S);
  If Base = -8 Then
  Begin
    AddTok(T_CHR, Col);
    If V > 255 Then LxErr('code de caract' + #138 + 're trop grand : ' + S + 'C');
    TokV^[TokCnt - 1] := V And 255;
  End
  Else
  Begin
    AddTok(T_INT, Col);
    TokV^[TokCnt - 1] := V;
  End;
  C := St;
End;

{ ---------------- analyse d'un texte ---------------- }

{ jetons du texte B[From..To-1] (fichier FileNo, premiere ligne Line0) }
Procedure LexText(Var B : TBuf; From, To_, FileNo, Line0 : LongInt);
Var C, Col, St, K, Depth, Q, N, SL : LongInt; S : String; AtLineStart : Boolean;
Begin
  LxBuf := B;
  LxPos := From; LxEnd := To_;
  LxLine := Line0; LxLineStart := From;
  LxFile := FileNo;
  PpTop := 0;
  AtLineStart := True;
  While LxPos < LxEnd Do
  Begin
    C := LxBuf.P^[LxPos];
    If C = 10 Then
    Begin
      Inc(LxPos);
      If Not LxGen Then Inc(LxLine);
      LxLineStart := LxPos;
      AtLineStart := True;
      Continue;
    End;
    If LxGen And AtLineStart And (C = Ord('@')) Then
    Begin
      { repere de position : @fichier ligne colonne }
      Inc(LxPos);
      K := 0;
      While (LxPos < LxEnd) And (LxBuf.P^[LxPos] >= 48) And (LxBuf.P^[LxPos] <= 57) Do Begin K := K * 10 + LxBuf.P^[LxPos] - 48; Inc(LxPos); End;
      LxFile := K;
      Inc(LxPos);
      K := 0;
      While (LxPos < LxEnd) And (LxBuf.P^[LxPos] >= 48) And (LxBuf.P^[LxPos] <= 57) Do Begin K := K * 10 + LxBuf.P^[LxPos] - 48; Inc(LxPos); End;
      LxLine := K;
      Inc(LxPos);
      K := 0;
      While (LxPos < LxEnd) And (LxBuf.P^[LxPos] >= 48) And (LxBuf.P^[LxPos] <= 57) Do Begin K := K * 10 + LxBuf.P^[LxPos] - 48; Inc(LxPos); End;
      LxGenCol := K;
      Continue;
    End;
    If (FileNo = 0) And AtLineStart And (C = Ord('#')) Then
    Begin
      PpDirective;
      Continue;
    End;
    If (FileNo = 0) And AtLineStart And Not PpActive Then
    Begin
      PpSkipLine;
      Continue;
    End;
    AtLineStart := False;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 26) Then Begin Inc(LxPos); Continue; End;
    Col := LxPos - LxLineStart + 1;
    { commentaires (* *) emboites et pragmas <* *> }
    If ((C = Ord('(')) Or (C = Ord('<'))) And (LxCh(1) = Ord('*')) Then
    Begin
      Depth := 1;
      St := LxLine;
      Inc(LxPos, 2);
      While (LxPos < LxEnd) And (Depth > 0) Do
      Begin
        C := LxBuf.P^[LxPos];
        If C = 10 Then Begin Inc(LxPos); Inc(LxLine); LxLineStart := LxPos; Continue; End;
        If ((C = Ord('(')) Or (C = Ord('<'))) And (LxCh(1) = Ord('*')) Then Begin Inc(Depth); Inc(LxPos, 2); Continue; End;
        If (C = Ord('*')) And ((LxCh(1) = Ord(')')) Or (LxCh(1) = Ord('>'))) Then Begin Dec(Depth); Inc(LxPos, 2); Continue; End;
        Inc(LxPos);
      End;
      If Depth > 0 Then ErrorAt(St, (FileNo Shl 16) Or Col, 'commentaire non termin' + #130 + ' (*');
      Continue;
    End;
    If IsLetter(C) Then
    Begin
      S := '';
      While IsIdCh(LxCh(0)) Do
      Begin
        If Length(S) < 250 Then S := S + Chr(LxCh(0));
        Inc(LxPos);
      End;
      K := NameId(S);
      If K <= KW_COUNT Then AddTok(KW_FIRST + K, Col)
      Else Begin AddTok(T_ID, Col); TokN^[TokCnt - 1] := K; End;
      Continue;
    End;
    If (C >= 48) And (C <= 57) Then Begin LexNumber; Continue; End;
    If (C = 39) Or (C = 34) Then
    Begin
      Q := C;
      Inc(LxPos);
      SCurLen := 0;
      While (LxPos < LxEnd) And (LxBuf.P^[LxPos] <> Q) And (LxBuf.P^[LxPos] <> 10) Do
      Begin
        If SCurLen < 8000 Then Begin SCur[SCurLen] := LxBuf.P^[LxPos]; Inc(SCurLen); End;
        Inc(LxPos);
      End;
      If (LxPos < LxEnd) And (LxBuf.P^[LxPos] = Q) Then Inc(LxPos)
      Else ErrorAt(LxLine, (FileNo Shl 16) Or Col, 'cha' + #140 + 'ne non termin' + #130 + 'e');
      { retours de ligne avant la fin : ne pas compter le CR }
      If (SCurLen > 0) And (SCur[SCurLen - 1] = 13) Then Dec(SCurLen);
      N := SCurLen;
      SL := SLitAdd;
      AddTok(T_STR, Col);
      TokN^[TokCnt - 1] := SL;
      TokV^[TokCnt - 1] := N;
      Continue;
    End;
    Inc(LxPos);
    Case Chr(C) Of
      '+' : AddTok(T_PLUS, Col);
      '-' : AddTok(T_MINUS, Col);
      '*' : AddTok(T_STAR, Col);
      '/' : AddTok(T_SLASH, Col);
      '&' : AddTok(T_AMP, Col);
      ',' : AddTok(T_COMMA, Col);
      ';' : AddTok(T_SEMI, Col);
      '(' : AddTok(T_LPAR, Col);
      ')' : AddTok(T_RPAR, Col);
      '[' : AddTok(T_LBRACK, Col);
      ']' : AddTok(T_RBRACK, Col);
      '{' : AddTok(T_LBRACE, Col);
      '}' : AddTok(T_RBRACE, Col);
      '^', '@' : AddTok(T_CARET, Col);
      '=' : AddTok(T_EQ, Col);
      '#' : AddTok(T_NE, Col);
      '|', '!' : AddTok(T_BAR, Col);
      '~' : AddTok(T_TILDE, Col);
      '.' : If LxCh(0) = Ord('.') Then Begin Inc(LxPos); AddTok(T_DOTDOT, Col); End Else AddTok(T_DOT, Col);
      ':' : If LxCh(0) = Ord('=') Then Begin Inc(LxPos); AddTok(T_ASSIGN, Col); End Else AddTok(T_COLON, Col);
      '<' : If LxCh(0) = Ord('=') Then Begin Inc(LxPos); AddTok(T_LE, Col); End
            Else If LxCh(0) = Ord('>') Then Begin Inc(LxPos); AddTok(T_NE, Col); End
            Else AddTok(T_LT, Col);
      '>' : If LxCh(0) = Ord('=') Then Begin Inc(LxPos); AddTok(T_GE, Col); End Else AddTok(T_GT, Col);
    Else
      ErrorAt(LxLine, (FileNo Shl 16) Or Col, 'caract' + #138 + 're inattendu (code ' + IStr(C) + ')');
    End;
  End;
  If (FileNo = 0) And (PpTop <> 0) Then LxErr('#IF sans #END');
  AddTok(T_EOF, LxPos - LxLineStart + 1);
End;

{ nom affichable d'un jeton }
Function TokName(K : LongInt) : String;
Begin
  Case K Of
    T_EOF : TokName := 'fin du fichier';
    T_ID : TokName := 'identificateur';
    T_INT, T_CHR : TokName := 'nombre';
    T_REAL : TokName := 'nombre r' + #130 + 'el';
    T_STR : TokName := 'cha' + #140 + 'ne';
    T_PLUS : TokName := '+';
    T_MINUS : TokName := '-';
    T_STAR : TokName := '*';
    T_SLASH : TokName := '/';
    T_ASSIGN : TokName := ':=';
    T_AMP : TokName := '&';
    T_DOT : TokName := '.';
    T_COMMA : TokName := ',';
    T_SEMI : TokName := ';';
    T_LPAR : TokName := '(';
    T_RPAR : TokName := ')';
    T_LBRACK : TokName := '[';
    T_RBRACK : TokName := ']';
    T_LBRACE : TokName := '{';
    T_RBRACE : TokName := '}';
    T_CARET : TokName := '^';
    T_EQ : TokName := '=';
    T_NE : TokName := '#';
    T_LT : TokName := '<';
    T_GT : TokName := '>';
    T_LE : TokName := '<=';
    T_GE : TokName := '>=';
    T_DOTDOT : TokName := '..';
    T_COLON : TokName := ':';
    T_BAR : TokName := '|';
    T_TILDE : TokName := '~';
  Else
    If (K > KW_FIRST) And (K <= KW_FIRST + KW_COUNT) Then TokName := KW_NAMES[K - KW_FIRST]
    Else TokName := '?';
  End;
End;
{ Partie 9 - Representation intermediaire (IR), fonctions, donnees     }
{ ==================================================================== }
{ IR : machine a pile. Les valeurs de la pile d'evaluation sont des     }
{ mots de 32 bits : I4 (un mot), I8 et R8 (deux mots, mot de poids      }
{ faible a l'adresse basse), structures (N octets, N multiple de 4).    }
{ Le generateur 80386 (partie 10) traduit chaque operation ; le        }
{ generateur 8086 (partie 10 bis, /T:DOS) traduit la meme liste.       }
{                                                                      }
{  Operation      A        B        C        D     effet               }
{  IR_LINE        ligne                             (listage)           }
{  IR_LABEL       etiq                                                  }
{  IR_JMP         etiq                                                  }
{  IR_JT/IR_JF    etiq                              I4 ->               }
{  IR_JCMP        etiq     cc       sorte           a b ->              }
{  IR_PUSHI       valeur                            -> I4               }
{  IR_PUSHL       faible   fort                     -> I8               }
{  IR_PUSHR       faible   fort                     -> R8 (bits IEEE)   }
{  IR_PUSHDATA    depl.                             -> adresse donnees  }
{  IR_PUSHBSS     depl.                             -> adresse bss      }
{  IR_PUSHFN      fonction                          -> adresse          }
{  IR_PUSHVT      type                              -> table virtuelle  }
{  IR_PUSHTI      type                              -> infos du type    }
{  IR_LDLOC       depl.    memoire  taille          -> v  ([EBP+depl.]) }
{  IR_STLOC       depl.    memoire  taille          v ->                }
{  IR_LDLOCA      depl.                             -> adresse          }
{  IR_LDIND       memoire  taille                   a -> v              }
{  IR_STIND       memoire  taille                   a v ->              }
{  IR_LDFLD       depl.    memoire  taille          a -> v ([a+depl.])  }
{  IR_STFLD       depl.    memoire  taille          a v ->              }
{  IR_LDBSS/STBSS depl.    memoire  taille                              }
{  IR_ADDI        valeur                            I4 -> I4 + valeur   }
{  IR_DUP         taille                            v -> v v            }
{  IR_POP         taille                            v ->                }
{  IR_SWAP                                          a b -> b a (I4)     }
{  IR_BIN         op       sorte    controle        a b -> r            }
{  IR_UN          op       sorte                    a -> r              }
{  IR_CMP         cc       sorte                    a b -> I4 (0/1)     }
{  IR_CONV        de       vers     controle        a -> r              }
{  IR_BOOLNOT                                       I4 -> I4            }
{  IR_CALL        fonction sorte r. taille r.       args -> r           }
{  IR_CALLV       case     sorte r. taille r. arg.  args this -> r      }
{  IR_CALLI       type i.  case     sorte r. tr.    args this -> r      }
{  IR_CALLP       sorte r. taille r.                args fn -> r        }
{  IR_RET         sorte    taille                   v -> (fin)          }
{  IR_NULLCHK                                       a -> a              }
{  IR_ELEMA       taille e.                         tab i -> adresse    }
{  IR_ARRLEN                                        tab -> I4           }
{  IR_NEWOBJ      type                              -> ref              }
{  IR_NEWARR      type     taille e.                n -> ref            }
{  IR_BOX         type     taille                   v -> ref            }
{  IR_INTR        numero                            (voir IntrinsicId)  }
{  IR_TRYENTER    depl.    etiq                     (gestionnaire)      }
{  IR_TRYLEAVE    depl.                                                 }
{  IR_CATCH                                         -> exception        }
{  IR_CALLFIN     etiq                              (sous-programme)    }
{  IR_RETFIN                                                            }
{  IR_GUARD       type                              (init. statique)    }
{  IR_STRUCTFLD   taille   depl.    taille champ    s -> champ          }
{  IR_ALLOCD      type                              -> ref (fermeture)  }
{  IR_SWITCH      table    nombre   etiq. defaut    I4 ->               }
{  IR_CALLIMP     import   nb args  convention sorte r.                 }
{ ==================================================================== }

Const
  IR_NOP = 0; IR_LINE = 1; IR_LABEL = 2; IR_JMP = 3; IR_JT = 4; IR_JF = 5;
  IR_JCMP = 6; IR_PUSHI = 7; IR_PUSHL = 8; IR_PUSHR = 9; IR_PUSHDATA = 10;
  IR_PUSHBSS = 11; IR_PUSHFN = 12; IR_PUSHVT = 13; IR_PUSHTI = 14;
  IR_LDLOC = 15; IR_STLOC = 16; IR_LDLOCA = 17; IR_LDIND = 18; IR_STIND = 19;
  IR_LDFLD = 20; IR_STFLD = 21; IR_LDBSS = 22; IR_STBSS = 23; IR_ADDI = 24;
  IR_DUP = 25; IR_POP = 26; IR_SWAP = 27; IR_BIN = 28; IR_UN = 29; IR_CMP = 30;
  IR_CONV = 31; IR_BOOLNOT = 32; IR_CALL = 33; IR_CALLV = 34; IR_CALLI = 35;
  IR_CALLP = 36; IR_RET = 37; IR_NULLCHK = 38; IR_ELEMA = 39; IR_ARRLEN = 40;
  IR_NEWOBJ = 41; IR_NEWARR = 42; IR_BOX = 43; IR_INTR = 44; IR_TRYENTER = 45;
  IR_TRYLEAVE = 46; IR_CATCH = 47; IR_CALLFIN = 48; IR_RETFIN = 49;
  IR_GUARD = 50; IR_STRUCTFLD = 51; IR_ALLOCD = 52; IR_SWITCH = 53;
  IR_CALLIMP = 54; IR_PUSHBIG = 55; IR_UNBOXCHK = 56; IR_DUP2 = 57;
  IR_ENTRYOS = 58; IR_ELEMAM = 59; IR_NEWARRM = 60; IR_SPACE = 61;
  IR_LDFN = 62; IR_CALLFN = 63; IR_MEMZERO = 64;

  IR_NAMES : Array[0..64] Of String[10] = (
    'NOP', 'LINE', 'LABEL', 'JMP', 'JT', 'JF', 'JCMP', 'PUSHI', 'PUSHL',
    'PUSHR', 'PUSHDATA', 'PUSHBSS', 'PUSHFN', 'PUSHVT', 'PUSHTI', 'LDLOC',
    'STLOC', 'LDLOCA', 'LDIND', 'STIND', 'LDFLD', 'STFLD', 'LDBSS', 'STBSS',
    'ADDI', 'DUP', 'POP', 'SWAP', 'BIN', 'UN', 'CMP', 'CONV', 'BOOLNOT',
    'CALL', 'CALLV', 'CALLI', 'CALLP', 'RET', 'NULLCHK', 'ELEMA', 'ARRLEN',
    'NEWOBJ', 'NEWARR', 'BOX', 'INTR', 'TRYENTER', 'TRYLEAVE', 'CATCH',
    'CALLFIN', 'RETFIN', 'GUARD', 'STRUCTFLD', 'ALLOCD', 'SWITCH', 'CALLIMP',
    'PUSHBIG', 'UNBOXCHK', 'DUP2', 'ENTRYOS', 'ELEMAM', 'NEWARRM', 'SPACE',
    'LDFN', 'CALLFN', 'MEMZERO');

  { sortes de valeurs }
  VK_NONE = 0; VK_I4 = 1; VK_I8 = 2; VK_R8 = 3; VK_ST = 4;
  { sortes pour les operations }
  OK_I4 = 1; OK_U4 = 2; OK_I8 = 3; OK_U8 = 4; OK_R8 = 5;
  { memoire }
  M_I1 = 1; M_U1 = 2; M_I2 = 3; M_U2 = 4; M_I4 = 5; M_I8 = 6; M_R4 = 7;
  M_R8 = 8; M_ST = 9;
  { operations binaires }
  BO_ADD = 1; BO_SUB = 2; BO_MUL = 3; BO_DIV = 4; BO_REM = 5; BO_AND = 6;
  BO_OR = 7; BO_XOR = 8; BO_SHL = 9; BO_SHR = 10;
  UO_NEG = 1; UO_NOT = 2;
  { comparaisons }
  CC_EQ = 1; CC_NE = 2; CC_LT = 3; CC_LE = 4; CC_GT = 5; CC_GE = 6;
  { conversions }
  C_I1 = 1; C_U1 = 2; C_I2 = 3; C_U2 = 4; C_I4 = 5; C_U4 = 6; C_I8 = 7;
  C_U8 = 8; C_R4 = 9; C_R8 = 10;

Type
  TIR = Record
    Op, A, B, C, D : LongInt;
  End;
  TIRArr = Array[0..$FFFFF] Of TIR;
  PIRArr = ^TIRArr;

Var
  IR : PIRArr;
  IRCnt, IRCap : LongInt;
  NoEmit : LongInt;
  LabelCnt : LongInt;
  LastLine : LongInt;

Procedure Emit(Op, A, B, C : LongInt);
Begin
  If NoEmit > 0 Then Exit;
  If IRCnt >= IRCap Then Grow(Pointer(IR), IRCap, IRCnt + 1, SizeOf(TIR));
  IR^[IRCnt].Op := Op; IR^[IRCnt].A := A; IR^[IRCnt].B := B; IR^[IRCnt].C := C;
  IR^[IRCnt].D := 0;
  Inc(IRCnt);
End;

Procedure Emit4(Op, A, B, C, D : LongInt);
Begin
  If NoEmit > 0 Then Exit;
  Emit(Op, A, B, C);
  IR^[IRCnt - 1].D := D;
End;

Function NewLabel : LongInt;
Begin
  Inc(LabelCnt);
  NewLabel := LabelCnt;
End;

Procedure EmitLabel(L : LongInt);
Begin
  Emit(IR_LABEL, L, 0, 0);
End;

{ ---------------- fonctions (unites de code) ---------------- }

Const
  FK_SUB = 1; FK_ELAB = 2; FK_ENTRY = 8; FK_RT = 11; FK_THUNK = 12;

Type
  TFunc = Record
    Kind : LongInt;
    Sub : Pointer;          { entite du sous-programme (PEnt) }
    Code, CodeEnd : LongInt;
    Done, Queued : Boolean;
    Name : String[63];
    Target : LongInt;
    Frame, ArgBytes, RetVK : LongInt;
    Node : Pointer;         { (inutilise) }
    Region : Pointer;       { region de declaration (PRegion) }
    Level : LongInt;        { niveau d'imbrication (0 : bibliotheque) }
  End;
  PFunc = ^TFunc;
  TFuncArr = Array[0..$FFFFF] Of PFunc;
  PFuncArr = ^TFuncArr;

Var
  Fn : PFuncArr;
  FnCnt, FnCap : LongInt;
  CurFn : LongInt;

Function FuncNew(Kind : LongInt) : LongInt;
Var P : PFunc;
Begin
  Inc(FnCnt);
  If FnCnt >= FnCap Then Grow(Pointer(Fn), FnCap, FnCnt + 1, SizeOf(PFunc));
  New(P);
  FillChar(P^, SizeOf(TFunc), 0);
  P^.Kind := Kind;
  P^.Code := -1;
  Fn^[FnCnt] := P;
  FuncNew := FnCnt;
End;

{ ---------------- importations (DllImport) ---------------- }

Var
  ImpDll, ImpName : PLongArr;
  ImpCnt, ImpCap1, ImpCap2 : LongInt;

Function ImportIndex(Dll, Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To ImpCnt - 1 Do
    If (ImpDll^[I] = Dll) And (ImpName^[I] = Name) Then Begin ImportIndex := I; Exit; End;
  If ImpCnt >= ImpCap1 Then Grow(Pointer(ImpDll), ImpCap1, ImpCnt + 1, 4);
  If ImpCnt >= ImpCap2 Then Grow(Pointer(ImpName), ImpCap2, ImpCnt + 1, 4);
  ImpDll^[ImpCnt] := Dll;
  ImpName^[ImpCnt] := Name;
  ImportIndex := ImpCnt;
  Inc(ImpCnt);
End;

{ ---------------- corrections (adresses absolues et relatives) ---------------- }

Const
  FX_REL32 = 1;     { appel relatif vers une fonction (code) }
  FX_FUNC = 2;      { adresse absolue d'une fonction }
  FX_DATA = 3;      { adresse absolue dans les donnees }
  FX_BSS = 4;       { adresse absolue dans la zone a zero }
  FX_IMP = 5;       { adresse absolue d'une case de l'IAT }
  FX_CODE = 6;      { adresse absolue dans le code (deplacement) }

Type
  TFix = Record
    InData : Boolean;
    Ofs, Kind, Target : LongInt;
  End;
  TFixArr = Array[0..$FFFFF] Of TFix;
  PFixArr = ^TFixArr;

Var
  Fix : PFixArr;
  FixCnt, FixCap : LongInt;
  CodeB : TBuf;
  DataB : TBuf;            { donnees initialisees }
  BssSize : LongInt;       { donnees a zero, apres DataB }
  HandlerTopB : LongInt;   { BSS : sommet de la chaine des gestionnaires }

Function BssAlloc(Size, Align : LongInt) : LongInt;
Begin
  BssSize := (BssSize + Align - 1) And Not (Align - 1);
  BssAlloc := BssSize;
  BssSize := BssSize + Size;
End;

Function DataAlloc(Size, Align : LongInt) : LongInt;
Begin
  BufAlign(DataB, Align);
  DataAlloc := DataB.Len;
  BufZero(DataB, Size);
End;

Procedure AddFix(InData : Boolean; Ofs, Kind, Target : LongInt);
Begin
  If FixCnt >= FixCap Then Grow(Pointer(Fix), FixCap, FixCnt + 1, SizeOf(TFix));
  Fix^[FixCnt].InData := InData;
  Fix^[FixCnt].Ofs := Ofs;
  Fix^[FixCnt].Kind := Kind;
  Fix^[FixCnt].Target := Target;
  Inc(FixCnt);
End;

{ mot de 32 bits dans les donnees, avec correction }
Procedure DataRef(Kind, Target : LongInt);
Begin
  AddFix(True, DataB.Len, Kind, Target);
  { donnees et BSS : le deplacement est range a l'emplacement corrige }
  If (Kind = FX_DATA) Or (Kind = FX_BSS) Then BufD(DataB, Target) Else BufD(DataB, 0);
End;

{ ---------------- fonctions intrinseques ---------------- }

Const
  INX_PEEK = 1; INX_POKE = 2; INX_PEEKW = 3; INX_POKEW = 4; INX_PEEKB = 5;
  INX_POKEB = 6; INX_MEMMOVE = 9; INX_ALLOC = 10;
  INX_THROWRAW = 11; INX_GETEBP = 13; INX_STARTUP = 14;
  INX_SQRT = 15; INX_ATAN2 = 20; INX_FABS = 27;
  INX_MEMSET = 37; INX_HASH8 = 40;
  INX_CMPI4 = 41; INX_CMPU4 = 42; INX_CMPI8 = 43; INX_CMPU8 = 44; INX_CMPR8 = 45;
  INX_CALLFN = 46; INX_HALT = 47; INX_RETADDR = 48;
  INX_ISNAN = 51; INX_FMOD = 52; INX_SETHEAP = 53; INX_STARTADDR = 54; INX_COSWITCH = 55;
  INX_SCALER = 56; INX_SCALEX = 57; INX_INTR86 = 58; INX_SYSCALL = 59;
  INX_LAST = 59;

  INX_NAMES : Array[1..INX_LAST] Of String[12] = (
    'PEEK', 'POKE', 'PEEKW', 'POKEW', 'PEEKB', 'POKEB', '', '',
    'MEMMOVE', 'ALLOC', 'THROWRAW', '', 'GETEBP', 'STARTUPINFO',
    'SQRT', 'SIN', 'COS', 'TAN', 'ATAN', 'ATAN2', 'EXP', 'LOG', 'FLOOR',
    'CEILING', 'ROUNDEVEN', 'TRUNCATE', 'FABS', '', '', '',
    '', '', '', '', '', '',
    'MEMSET', '', '', 'HASH8', 'CMPI4', 'CMPU4', 'CMPI8',
    'CMPU8', 'CMPR8', 'CALLFN', 'HALT', 'RETADDR', '', '', 'ISNAN',
    'FMOD', 'SETHEAP', 'STARTUPADDR', 'COSWITCH', 'SCALEROUND', 'SCALEX', 'INTR', 'SYSCALL');

Function IntrinsicByName(Const S : String) : LongInt;
Var I : LongInt; U : String;
Begin
  U := UpStr(S);
  IntrinsicByName := 0;
  For I := 1 To INX_LAST Do
    If (INX_NAMES[I] <> '') And (INX_NAMES[I] = U) Then Begin IntrinsicByName := I; Exit; End;
End;

{ ==================================================================== }
{ ==================================================================== }
{ Partie 3 - Types, objets, portees                                    }
{ ==================================================================== }
{ Types (TType) : entiers (INTEGER signe, CARDINAL non signe, 32 bits),}
{ BOOLEAN et CHAR (1 octet), REAL (4 octets, calcule en double),       }
{ LONGREAL (8), enumerations, intervalles (taille du type de base),    }
{ ensembles (jusqu'a 32 elements : un mot ; jusqu'a 256 : 32 octets),  }
{ tableaux, tableaux ouverts (parametres), articles (avec variantes),  }
{ pointeurs, types procedure, types opaques, ADDRESS, WORD, BYTE.      }
{ Objets (TObj) : constantes, types, variables, champs, procedures,    }
{ modules, procedures standard, alias (noms importes). Portees         }
{ (TScope) : universelle, module (fermee : on passe directement a la   }
{ portee universelle), procedure (ouverte), article (champs).          }
{ ==================================================================== }

Const
  TF_NONE = 0; TF_INT = 1; TF_CARD = 2; TF_BOOL = 3; TF_CHAR = 4;
  TF_REAL = 5; TF_LREAL = 6; TF_ENUM = 7; TF_SUBR = 8; TF_SET = 9;
  TF_ARRAY = 10; TF_OPEN = 11; TF_RECORD = 12; TF_POINTER = 13;
  TF_PROC = 14; TF_OPAQUE = 15; TF_NIL = 16; TF_STR = 17; TF_ADDR = 18;
  TF_WORD = 19; TF_BYTE = 20; TF_ZINT = 21; TF_ZREAL = 22; TF_LINT = 23;
  TF_LCARD = 24;

  OB_CONST = 1; OB_TYPE = 2; OB_VAR = 3; OB_FIELD = 4; OB_PROC = 5;
  OB_MODULE = 6; OB_STD = 7; OB_ALIAS = 8;

  SK_UNIV = 0; SK_MODULE = 1; SK_PROC = 2; SK_LOCMOD = 3; SK_RECORD = 4;

  { procedures standard }
  SP_ABS = 1; SP_CAP = 2; SP_CHR = 3; SP_FLOAT = 4; SP_HALT = 5; SP_HIGH = 6;
  SP_INC = 7; SP_DEC = 8; SP_INCL = 9; SP_EXCL = 10; SP_MAX = 11; SP_MIN = 12;
  SP_ODD = 13; SP_ORD = 14; SP_SIZE = 15; SP_TRUNC = 16; SP_VAL = 17;
  SP_NEW = 18; SP_DISPOSE = 19; SP_LFLOAT = 20; SP_LONG = 21; SP_SHORT = 22;
  SP_INT = 23; SP_LENGTH = 24; SP_TSIZE = 25; SP_ADR = 26; SP_NEWPROCESS = 27;
  SP_TRANSFER = 28; SP_CAST = 29; SP_ADDADR = 30; SP_SUBADR = 31;
  SP_DIFADR = 32; SP_SHIFT = 33; SP_ROTATE = 34; SP_ROUND = 35;
  SP_ENTIER = 36; SP_IOTRANSFER = 37; SP_LISTEN = 38; SP_ASSERT = 39;
  SP_BITAND = 40; SP_BITOR = 41; SP_BITXOR = 42; SP_SHL = 43; SP_SHR = 44;

Type
  PObj = ^TObj;
  PType = ^TType;
  PScope = ^TScope;

  TType = Record
    Form, Size, Align : LongInt;
    Base : PType;          { intervalle : type de base ; pointeur : cible ; tableau : element ; ensemble : elements }
    Index : PType;         { tableau : type de l'indice }
    Lo, Hi : LongInt;      { bornes (intervalle, enumeration, indice, ensemble) ; chaine : longueur }
    Fields : PObj;         { article : champs ; procedure : parametres }
    NPar : LongInt;
    Ret : PType;           { type procedure : resultat }
    Name : LongInt;        { nom (type nomme) }
    Consts : PObj;         { enumeration : premiere constante }
    FwdName, FwdLn, FwdCl : LongInt;   { pointeur vers un type pas encore declare }
    FwdScope : PScope;
    ModName : LongInt;     { module de declaration (messages) }
  End;

  TObj = Record
    Kind, Name : LongInt;
    Typ : PType;
    Next : PObj;
    Lev, Ofs, Ofs2 : LongInt;
    Indir : Boolean;       { la case contient l'adresse de la variable }
    IsPar, VarPar, R8Par : Boolean;
    CopyPar : Boolean;     { parametre valeur structure : copie locale }
    IV : Int64;
    RV : Double;
    SL : LongInt;          { constante chaine : litteral }
    Fn, PLev : LongInt;    { procedure : fonction, niveau }
    Defined, InDef : Boolean;
    ExtImp, ExtConv, Intr : LongInt;
    Scope : PScope;        { module : sa portee ; procedure : portee des parametres }
    Std : LongInt;
    Ln, Cl : LongInt;
    Used, Exported, Qualified, ReadOnly : Boolean;
    Orig : PObj;           { alias }
    Owner : PObj;          { module proprietaire }
    BodyTok : LongInt;     { procedure : premier jeton du corps (declarations) }
    Unit_ : LongInt;       { module : numero d'unite }
    NeedCopy : Boolean;    { parametre ouvert valeur modifie : copie a l'entree }
    DeclScope : PScope;    { procedure : portee de declaration }
    IsModBody : Boolean;   { corps d'un module local }
    BodyTyp : PType;       { procedure : en-tete du corps (noms des parametres) }
    PendNext : PObj;       { corps en attente dans le bloc }
    Compiled, IsFwd : Boolean;
  End;

  TScope = Record
    First, Last : PObj;
    Parent : PScope;
    Kind, Lev : LongInt;
    ModObj : PObj;
  End;

Var
  Universe, CurScope : PScope;
  TyInt, TyCard, TyBool, TyChar, TyReal, TyLReal, TyBitset, TyProc, TyNil,
  TyAddr, TyWord, TyByte, TyZInt, TyZReal, TyLInt, TyLCard, TyNone, TyStr1,
  TyProcess, TyShortInt, TyShortCard, TyInt8, TyCard8, TyInt16, TyCard16 : PType;
  SysScope : PScope;     { module SYSTEM }
  SysMod : PObj;

Function NewType(Form, Size : LongInt) : PType;
Var T : PType;
Begin
  New(T);
  FillChar(T^, SizeOf(TType), 0);
  T^.Form := Form;
  T^.Size := Size;
  If Size >= 4 Then T^.Align := 4 Else If Size >= 2 Then T^.Align := 2 Else T^.Align := 1;
  NewType := T;
End;

Function NewObj(Kind, Name : LongInt; T : PType) : PObj;
Var O : PObj;
Begin
  New(O);
  FillChar(O^, SizeOf(TObj), 0);
  O^.Kind := Kind;
  O^.Name := Name;
  O^.Typ := T;
  NewObj := O;
End;

Function NewScope(Kind, Lev : LongInt; Parent : PScope) : PScope;
Var S : PScope;
Begin
  New(S);
  FillChar(S^, SizeOf(TScope), 0);
  S^.Kind := Kind;
  S^.Lev := Lev;
  S^.Parent := Parent;
  NewScope := S;
End;

Function FindIn(S : PScope; Name : LongInt) : PObj;
Var O : PObj;
Begin
  FindIn := Nil;
  If S = Nil Then Exit;
  O := S^.First;
  While O <> Nil Do
  Begin
    If O^.Name = Name Then Begin FindIn := O; Exit; End;
    O := O^.Next;
  End;
End;

Function Resolve(O : PObj) : PObj;
Var K : LongInt;
Begin
  K := 0;
  While (O <> Nil) And (O^.Kind = OB_ALIAS) And (K < 32) Do Begin O := O^.Orig; Inc(K); End;
  Resolve := O;
End;

Procedure AddToScope(S : PScope; O : PObj);
Begin
  O^.Next := Nil;
  If S^.Last = Nil Then S^.First := O Else S^.Last^.Next := O;
  S^.Last := O;
End;

{ graphie d'un nom pour les messages }
Function DispOf(K : LongInt) : String;
Begin
  DispOf := NameOf(K);
End;

{ nom d'un type pour les messages }
Function TypeName(T : PType) : String;
Begin
  If T = Nil Then Begin TypeName := '?'; Exit; End;
  If T^.Name > 0 Then Begin TypeName := DispOf(T^.Name); Exit; End;
  Case T^.Form Of
    TF_INT : TypeName := 'INTEGER';
    TF_CARD : TypeName := 'CARDINAL';
    TF_BOOL : TypeName := 'BOOLEAN';
    TF_CHAR : TypeName := 'CHAR';
    TF_REAL : TypeName := 'REAL';
    TF_LREAL : TypeName := 'LONGREAL';
    TF_ENUM : TypeName := '(' + #130 + 'num' + #130 + 'ration)';
    TF_SUBR : TypeName := '[' + IStr(T^.Lo) + '..' + IStr(T^.Hi) + ']';
    TF_SET : TypeName := 'SET OF ' + TypeName(T^.Base);
    TF_ARRAY : TypeName := 'ARRAY OF ' + TypeName(T^.Base);
    TF_OPEN : TypeName := 'ARRAY OF ' + TypeName(T^.Base);
    TF_RECORD : TypeName := 'RECORD';
    TF_POINTER : TypeName := 'POINTER TO ' + TypeName(T^.Base);
    TF_PROC : TypeName := 'PROCEDURE';
    TF_OPAQUE : TypeName := '(type opaque)';
    TF_NIL : TypeName := 'NIL';
    TF_STR : TypeName := 'cha' + #140 + 'ne';
    TF_ADDR : TypeName := 'ADDRESS';
    TF_WORD : TypeName := 'WORD';
    TF_BYTE : TypeName := 'BYTE';
    TF_ZINT : TypeName := 'constante enti' + #138 + 're';
    TF_ZREAL : TypeName := 'constante r' + #130 + 'elle';
    TF_LINT : TypeName := 'LONGINT';
    TF_LCARD : TypeName := 'LONGCARD';
  Else TypeName := '?';
  End;
End;

{ ---------------- categories de types ---------------- }

{ type de base d'un intervalle }
Function BaseOf(T : PType) : PType;
Begin
  While (T <> Nil) And (T^.Form = TF_SUBR) Do T := T^.Base;
  BaseOf := T;
End;

Function IsIntF(F : LongInt) : Boolean;
Begin
  IsIntF := F In [TF_INT, TF_CARD, TF_ZINT, TF_LINT, TF_LCARD];
End;

Function IsInt(T : PType) : Boolean;
Begin
  T := BaseOf(T);
  IsInt := (T <> Nil) And IsIntF(T^.Form);
End;

Function IsSignedT(T : PType) : Boolean;
Begin
  T := BaseOf(T);
  IsSignedT := (T <> Nil) And (T^.Form In [TF_INT, TF_ZINT, TF_LINT]);
End;

Function IsRealT(T : PType) : Boolean;
Begin
  IsRealT := (T <> Nil) And (T^.Form In [TF_REAL, TF_LREAL, TF_ZREAL]);
End;

{ type ordinal (enumere, entier, caractere, booleen, intervalle) }
Function IsOrdinal(T : PType) : Boolean;
Begin
  T := BaseOf(T);
  IsOrdinal := (T <> Nil) And (T^.Form In [TF_INT, TF_CARD, TF_BOOL, TF_CHAR, TF_ENUM, TF_ZINT, TF_LINT, TF_LCARD]);
End;

Function IsStructT(T : PType) : Boolean;
Begin
  IsStructT := (T <> Nil) And ((T^.Form In [TF_ARRAY, TF_RECORD, TF_OPEN, TF_STR]) Or
    ((T^.Form = TF_SET) And (T^.Size > 4)));
End;

Function IsPtrLike(T : PType) : Boolean;
Begin
  IsPtrLike := (T <> Nil) And (T^.Form In [TF_POINTER, TF_ADDR, TF_NIL, TF_OPAQUE]);
End;

{ bornes d'un type ordinal }
Procedure OrdBounds(T : PType; Var Lo, Hi : Int64);
Begin
  Lo := 0; Hi := 0;
  If T = Nil Then Exit;
  Case T^.Form Of
    TF_SUBR, TF_ENUM : Begin Lo := T^.Lo; Hi := T^.Hi; End;
    TF_INT, TF_LINT, TF_ZINT : Begin Lo := -2147483647 - 1; Hi := 2147483647; End;
    TF_CARD, TF_LCARD, TF_WORD, TF_ADDR : Begin Lo := 0; Hi := $FFFFFFFF; End;
    TF_BOOL : Begin Lo := 0; Hi := 1; End;
    TF_CHAR, TF_BYTE : Begin Lo := 0; Hi := 255; End;
  End;
  If (T^.Form = TF_SUBR) And (BaseOf(T) <> Nil) And (BaseOf(T)^.Form In [TF_CARD, TF_LCARD]) Then
  Begin
    { bornes d'un intervalle de CARDINAL : non signees }
    If Lo < 0 Then Lo := Lo + $100000000;
    If Hi < 0 Then Hi := Hi + $100000000;
  End;
End;

{ nombre d'elements d'un type ordinal (indice, ensemble) }
Function OrdCount(T : PType) : Int64;
Var Lo, Hi : Int64;
Begin
  OrdBounds(T, Lo, Hi);
  OrdCount := Hi - Lo + 1;
End;

{ ---------------- representation en memoire ---------------- }

Function MemOfT(T : PType) : LongInt;
Begin
  MemOfT := M_I4;
  If T = Nil Then Exit;
  Case T^.Form Of
    TF_SUBR : MemOfT := MemOfT(T^.Base);
    TF_BOOL, TF_CHAR, TF_BYTE : MemOfT := M_U1;
    TF_ENUM : If T^.Size = 1 Then MemOfT := M_U1 Else If T^.Size = 2 Then MemOfT := M_U2 Else MemOfT := M_I4;
    TF_REAL : MemOfT := M_R4;
    TF_LREAL, TF_ZREAL : MemOfT := M_R8;
    TF_ARRAY, TF_RECORD, TF_OPEN, TF_STR : MemOfT := M_ST;
    TF_SET : If T^.Size > 4 Then MemOfT := M_ST Else MemOfT := M_I4;
  End;
  If (T^.Form = TF_SUBR) And (T^.Size = 1) Then
  Begin
    If T^.Lo < 0 Then MemOfT := M_I1 Else MemOfT := M_U1;
  End
  Else If (T^.Form = TF_SUBR) And (T^.Size = 2) Then
  Begin
    If T^.Lo < 0 Then MemOfT := M_I2 Else MemOfT := M_U2;
  End;
  If (T^.Form In [TF_INT, TF_CARD]) And (T^.Size = 2) Then
  Begin
    If T^.Form = TF_INT Then MemOfT := M_I2 Else MemOfT := M_U2;
  End
  Else If (T^.Form In [TF_INT, TF_CARD]) And (T^.Size = 1) Then
  Begin
    If T^.Form = TF_INT Then MemOfT := M_I1 Else MemOfT := M_U1;
  End;
End;

{ sorte de valeur de l'IR (I4, R8 ; structures : adresse) }
Function VKOf(T : PType) : LongInt;
Begin
  If IsRealT(T) Then VKOf := VK_R8 Else VKOf := VK_I4;
End;

{ ---------------- portees : declaration et recherche ---------------- }

Var
  WithN : LongInt;
  WithTyp : Array[1..16] Of PType;
  WithLev, WithOfs : Array[1..16] Of LongInt;     { case de l'adresse de l'article }
  WithStatic : Array[1..16] Of Boolean;            { article statique : (Lev, Ofs) designe l'article }

Procedure ScopeOpen(Kind, Lev : LongInt);
Begin
  CurScope := NewScope(Kind, Lev, CurScope);
End;

Procedure ScopeClose;
Begin
  If CurScope <> Nil Then CurScope := CurScope^.Parent;
End;

{ declaration dans la portee courante (doublon : message) }
Function Declare(Kind, Name : LongInt; T : PType; Ln, Cl : LongInt) : PObj;
Var O, P : PObj;
Begin
  P := FindIn(CurScope, Name);
  If P <> Nil Then
  Begin
    ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' dans cette port' + #130 + 'e');
  End;
  O := NewObj(Kind, Name, T);
  O^.Ln := Ln; O^.Cl := Cl;
  If CurScope <> Nil Then O^.Lev := CurScope^.Lev;
  AddToScope(CurScope, O);
  Declare := O;
End;

{ champ d'un article (recherche dans la liste) }
Function FindField(T : PType; Name : LongInt) : PObj;
Var F : PObj;
Begin
  FindField := Nil;
  If (T = Nil) Or (T^.Form <> TF_RECORD) Then Exit;
  F := T^.Fields;
  While F <> Nil Do
  Begin
    If F^.Name = Name Then Begin FindField := F; Exit; End;
    F := F^.Next;
  End;
End;

{ recherche d'un nom : portees ouvertes, puis la portee universelle }
Function Lookup(Name : LongInt) : PObj;
Var S : PScope; O : PObj;
Begin
  S := CurScope;
  While S <> Nil Do
  Begin
    O := FindIn(S, Name);
    If O <> Nil Then Begin Lookup := O; Exit; End;
    If (S^.Kind = SK_MODULE) Or (S^.Kind = SK_LOCMOD) Then S := Universe
    Else If S = Universe Then S := Nil
    Else S := S^.Parent;
  End;
  Lookup := Nil;
End;

{ ---------------- types predefinis ---------------- }

Procedure DeclType(Const Nm : String; T : PType);
Var O : PObj;
Begin
  O := NewObj(OB_TYPE, NameId(Nm), T);
  If T^.Name = 0 Then T^.Name := O^.Name;
  AddToScope(CurScope, O);
End;

Procedure DeclStd(Const Nm : String; Id : LongInt);
Var O : PObj;
Begin
  O := NewObj(OB_STD, NameId(Nm), Nil);
  O^.Std := Id;
  AddToScope(CurScope, O);
End;

Procedure DeclConstI(Const Nm : String; T : PType; V : Int64);
Var O : PObj;
Begin
  O := NewObj(OB_CONST, NameId(Nm), T);
  O^.IV := V;
  AddToScope(CurScope, O);
End;

Procedure InitUniverse;
Var T : PType;
Begin
  Universe := NewScope(SK_UNIV, 0, Nil);
  CurScope := Universe;
  TyNone := NewType(TF_NONE, 4);
  TyInt := NewType(TF_INT, 4);
  TyCard := NewType(TF_CARD, 4);
  TyLInt := TyInt;
  TyLCard := TyCard;
  TyBool := NewType(TF_BOOL, 1);
  TyBool^.Lo := 0; TyBool^.Hi := 1;
  TyChar := NewType(TF_CHAR, 1);
  TyChar^.Lo := 0; TyChar^.Hi := 255;
  TyReal := NewType(TF_REAL, 4);
  TyLReal := NewType(TF_LREAL, 8);
  TyNil := NewType(TF_NIL, 4);
  TyByte := NewType(TF_BYTE, 1);
  TyAddr := NewType(TF_ADDR, 4);
  TyAddr^.Base := TyByte;
  TyWord := NewType(TF_WORD, 4);
  TyZInt := NewType(TF_ZINT, 4);
  TyZReal := NewType(TF_ZREAL, 8);
  TyStr1 := NewType(TF_STR, 1);
  TyProc := NewType(TF_PROC, 4);
  TyBitset := NewType(TF_SET, 4);
  TyBitset^.Lo := 0; TyBitset^.Hi := 31;
  T := NewType(TF_SUBR, 4);
  T^.Base := TyCard; T^.Lo := 0; T^.Hi := 31;
  TyBitset^.Base := T;
  TyShortInt := NewType(TF_INT, 2);
  TyShortCard := NewType(TF_CARD, 2);
  TyInt8 := NewType(TF_INT, 1);
  TyCard8 := NewType(TF_CARD, 1);
  TyInt16 := TyShortInt;
  TyCard16 := TyShortCard;
  DeclType('INTEGER', TyInt);
  DeclType('CARDINAL', TyCard);
  DeclType('LONGINT', TyInt);
  DeclType('LONGCARD', TyCard);
  DeclType('SHORTINT', TyShortInt);
  DeclType('SHORTCARD', TyShortCard);
  DeclType('BOOLEAN', TyBool);
  DeclType('CHAR', TyChar);
  DeclType('REAL', TyReal);
  DeclType('LONGREAL', TyLReal);
  DeclType('BITSET', TyBitset);
  DeclType('PROC', TyProc);
  DeclConstI('TRUE', TyBool, 1);
  DeclConstI('FALSE', TyBool, 0);
  DeclConstI('NIL', TyNil, 0);
  DeclStd('ABS', SP_ABS); DeclStd('CAP', SP_CAP); DeclStd('CHR', SP_CHR);
  DeclStd('FLOAT', SP_FLOAT); DeclStd('HALT', SP_HALT); DeclStd('HIGH', SP_HIGH);
  DeclStd('INC', SP_INC); DeclStd('DEC', SP_DEC); DeclStd('INCL', SP_INCL);
  DeclStd('EXCL', SP_EXCL); DeclStd('MAX', SP_MAX); DeclStd('MIN', SP_MIN);
  DeclStd('ODD', SP_ODD); DeclStd('ORD', SP_ORD); DeclStd('SIZE', SP_SIZE);
  DeclStd('TRUNC', SP_TRUNC); DeclStd('VAL', SP_VAL); DeclStd('NEW', SP_NEW);
  DeclStd('DISPOSE', SP_DISPOSE); DeclStd('LFLOAT', SP_LFLOAT);
  DeclStd('LONG', SP_LONG); DeclStd('SHORT', SP_SHORT); DeclStd('INT', SP_INT);
  DeclStd('LENGTH', SP_LENGTH); DeclStd('ROUND', SP_ROUND); DeclStd('ENTIER', SP_ENTIER);
  DeclStd('ASSERT', SP_ASSERT);
  { module SYSTEM (pseudo-module du compilateur) }
  SysScope := NewScope(SK_MODULE, 0, Nil);
  SysMod := NewObj(OB_MODULE, NameId('SYSTEM'), Nil);
  SysMod^.Scope := SysScope;
  SysScope^.ModObj := SysMod;
  CurScope := SysScope;
  DeclType('ADDRESS', TyAddr);
  DeclType('WORD', TyWord);
  DeclType('BYTE', TyByte);
  DeclType('LOC', TyByte);
  TyProcess := NewType(TF_ADDR, 4);
  TyProcess^.Name := NameId('PROCESS');
  DeclType('PROCESS', TyProcess);
  DeclType('INTEGER8', TyInt8);
  DeclType('CARDINAL8', TyCard8);
  DeclType('INTEGER16', TyInt16);
  DeclType('CARDINAL16', TyCard16);
  DeclType('INTEGER32', TyInt);
  DeclType('CARDINAL32', TyCard);
  DeclStd('ADR', SP_ADR); DeclStd('TSIZE', SP_TSIZE); DeclStd('SIZE', SP_SIZE);
  DeclStd('NEWPROCESS', SP_NEWPROCESS); DeclStd('TRANSFER', SP_TRANSFER);
  DeclStd('IOTRANSFER', SP_IOTRANSFER); DeclStd('LISTEN', SP_LISTEN);
  DeclStd('CAST', SP_CAST); DeclStd('ADDADR', SP_ADDADR); DeclStd('SUBADR', SP_SUBADR);
  DeclStd('DIFADR', SP_DIFADR); DeclStd('SHIFT', SP_SHIFT); DeclStd('ROTATE', SP_ROTATE);
  DeclStd('BITAND', SP_BITAND); DeclStd('BITOR', SP_BITOR); DeclStd('BITXOR', SP_BITXOR);
  DeclStd('SHL', SP_SHL); DeclStd('SHR', SP_SHR);
  DeclConstI('BITSPERLOC', TyZInt, 8);
  DeclConstI('LOCSPERWORD', TyZInt, 4);
  DeclConstI('LOCSPERBYTE', TyZInt, 1);
  CurScope := Universe;
End;
{ ==================================================================== }
{ Partie 4 - Production du code : contexte, cadres, unites, jetons     }
{ ==================================================================== }
{ Chaque procedure est traduite quand toutes les declarations de son   }
{ bloc sont connues : le contexte de la fonction en cours (IR deja     }
{ produite, niveau) est mis de cote (SaveCtx), le corps est produit et }
{ traduit en code machine, puis le contexte est repris. Niveaux :      }
{ 0 = variables de module (BSS), 1 = procedures de module (sans lien   }
{ statique), k > 1 = procedure imbriquee, qui recoit en dernier        }
{ argument ([EBP+8]) le cadre de la procedure englobante.              }
{ Valeurs : scalaires en I4, reels en R8 ; tableaux, articles et       }
{ grands ensembles sont manipules par leur adresse.                    }
{ ==================================================================== }

Const
  MAX_LOOPS = 64;

Type
  TGenCtx = Record
    IRP : PIRArr;
    IRN : LongInt;
    Fn_, Level : LongInt;
    Proc : PObj;
    RetSlot, ReturnLab, SSMark : LongInt;
    RetTyp : PType;
    LoopN : LongInt;
    LoopExit : Array[1..MAX_LOOPS] Of LongInt;
    Restart : Boolean;
    WithN : LongInt;
    Checks : Boolean;
    RetHid : LongInt;           { parametre cache : adresse du resultat structure }
  End;

Var
  G : TGenCtx;
  RtsScope : PScope;          { portee du module M2RTS }
  NoChecks : Boolean;
  CurPosOfs, SSPtrOfs : LongInt;
  StackLoOfs : LongInt;       { M2RTS.StackLo : limite basse de la pile (controle) }
  UnitChecks : Boolean;       { controles dans l'unite en cours }

Procedure SaveCtx(Var C : TGenCtx);
Begin
  C := G;
  C.WithN := WithN;
  If IRCnt > 0 Then
  Begin
    GetMem(C.IRP, IRCnt * SizeOf(TIR));
    Move(IR^[0], C.IRP^[0], IRCnt * SizeOf(TIR));
  End
  Else C.IRP := Nil;
  C.IRN := IRCnt;
  IRCnt := 0;
  FillChar(G, SizeOf(G), 0);
  G.Checks := C.Checks;
  WithN := 0;
End;

Procedure RestoreCtx(Var C : TGenCtx);
Begin
  G := C;
  WithN := C.WithN;
  IRCnt := 0;
  If C.IRN > 0 Then
  Begin
    If C.IRN >= IRCap Then Grow(Pointer(IR), IRCap, C.IRN + 1, SizeOf(TIR));
    Move(C.IRP^[0], IR^[0], C.IRN * SizeOf(TIR));
    FreeMem(C.IRP, C.IRN * SizeOf(TIR));
  End;
  IRCnt := C.IRN;
  CurFn := G.Fn_;
End;

{ case locale de la fonction en cours (deplacement negatif) }
Function LocalAlloc(Size, Align : LongInt) : LongInt;
Var F : LongInt;
Begin
  If G.Fn_ <= 0 Then Begin LocalAlloc := 0; Exit; End;
  F := Fn^[G.Fn_]^.Frame + Size;
  F := (F + 3) And Not 3;
  If Align > 4 Then F := (F + Align - 1) And Not (Align - 1);
  Fn^[G.Fn_]^.Frame := F;
  LocalAlloc := -F;
End;

{ ---------------- routines de la bibliotheque (M2RTS) ---------------- }

Function RtSub(Const Nm : String) : PObj;
Var O : PObj;
Begin
  RtSub := Nil;
  If RtsScope = Nil Then Exit;
  O := FindIn(RtsScope, NameId(Nm));
  If (O <> Nil) And (O^.Kind = OB_PROC) Then RtSub := O;
End;

{ numero de fonction d'une routine de M2RTS (aussi appele par la partie 9) }
Function RtLibFn(Const Nm : String) : LongInt;
Var O : PObj;
Begin
  O := RtSub(Nm);
  If (O = Nil) Or (O^.Fn = 0) Then Fatal('routine M2RTS.' + Nm + ' absente de la biblioth' + #138 + 'que');
  RtLibFn := O^.Fn;
End;

Procedure CallRtIR(Const Nm : String; VK : LongInt);
Begin
  If NoEmit > 0 Then Exit;
  Emit(IR_CALL, RtLibFn(Nm), VK, 0);
End;

{ ---------------- cadres et cases ---------------- }

{ adresse du cadre du niveau L }
Procedure PushFrame(L : LongInt);
Var K : LongInt;
Begin
  If L >= G.Level Then Begin Emit(IR_INTR, INX_GETEBP, 0, 0); Exit; End;
  Emit(IR_LDLOC, 8, M_I4, 4);
  K := G.Level - 1;
  While K > L Do
  Begin
    Emit(IR_LDIND, 8, M_I4, 4);
    Dec(K);
  End;
End;

{ adresse d'une case (Lev : 0 BSS, -1 donnees, k cadre) }
Procedure PushSlotAddr(Lev, Ofs : LongInt);
Begin
  If Lev = 0 Then Emit(IR_PUSHBSS, Ofs, 0, 0)
  Else If Lev < 0 Then Emit(IR_PUSHDATA, Ofs, 0, 0)
  Else If Lev = G.Level Then Emit(IR_LDLOCA, Ofs, 0, 0)
  Else
  Begin
    PushFrame(Lev);
    Emit(IR_ADDI, Ofs, 0, 0);
  End;
End;

Function MemSize(Mem, Size : LongInt) : LongInt;
Begin
  Case Mem Of
    M_I1, M_U1 : MemSize := 1;
    M_I2, M_U2 : MemSize := 2;
    M_I8, M_R8 : MemSize := 8;
  Else
    If Mem = M_ST Then MemSize := Size Else MemSize := 4;
  End;
End;

Procedure LoadSlot(Lev, Ofs, Mem, Size : LongInt);
Begin
  Size := MemSize(Mem, Size);
  If Lev = 0 Then Emit(IR_LDBSS, Ofs, Mem, Size)
  Else If Lev = G.Level Then Emit(IR_LDLOC, Ofs, Mem, Size)
  Else
  Begin
    If Lev < 0 Then Emit(IR_PUSHDATA, 0, 0, 0) Else PushFrame(Lev);
    Emit(IR_LDIND, Ofs, Mem, Size);
  End;
End;

{ valeur sur la pile -> case }
Procedure StoreSlot(Lev, Ofs, Mem, Size : LongInt);
Var T, TM : LongInt;
Begin
  Size := MemSize(Mem, Size);
  If Lev = 0 Then Emit(IR_STBSS, Ofs, Mem, Size)
  Else If Lev = G.Level Then Emit(IR_STLOC, Ofs, Mem, Size)
  Else
  Begin
    If (Mem = M_R8) Or (Mem = M_R4) Then TM := M_R8 Else TM := M_I4;
    T := LocalAlloc(8, 4);
    Emit(IR_STLOC, T, TM, MemSize(TM, 4));
    If Lev < 0 Then Emit(IR_PUSHDATA, Ofs, 0, 0) Else Begin PushFrame(Lev); Emit(IR_ADDI, Ofs, 0, 0); End;
    Emit(IR_LDLOC, T, TM, MemSize(TM, 4));
    Emit(IR_STIND, 0, Mem, Size);
  End;
End;

{ constante reelle sur la pile }
Procedure PushReal(D : Double);
Var B : Array[0..1] Of LongInt;
Begin
  Move(D, B, 8);
  Emit(IR_PUSHR, B[0], B[1], 0);
End;

{ ---------------- chaines dans les donnees ---------------- }

Var
  StrOfs : PLongArr;
  StrOfsCap : LongInt;

{ adresse (dans les donnees) d'un litteral, termine par 0 }
Function StrData(SL : LongInt) : LongInt;
Var I, N, O : LongInt;
Begin
  If SL >= StrOfsCap Then
  Begin
    I := StrOfsCap;
    Grow(Pointer(StrOfs), StrOfsCap, SL + 64, 4);
    While I < StrOfsCap Do Begin StrOfs^[I] := -1; Inc(I); End;
  End;
  If StrOfs^[SL] >= 0 Then Begin StrData := StrOfs^[SL]; Exit; End;
  N := SLitLen^[SL];
  BufAlign(DataB, 4);
  O := DataB.Len;
  For I := 0 To N - 1 Do BufB(DataB, SPool^[SLitStart^[SL] + I]);
  BufB(DataB, 0);
  BufAlign(DataB, 4);
  StrOfs^[SL] := O;
  StrData := O;
End;

{ ---------------- curseur de jetons ---------------- }

Var
  TP : LongInt;            { jeton courant }
  ErrTok : LongInt;        { dernier jeton signale (une erreur par jeton) }

Function TK : LongInt;
Begin
  TK := TokK^[TP];
End;

Function TKAt(I : LongInt) : LongInt;
Begin
  If (TP + I >= 0) And (TP + I < TokCnt) Then TKAt := TokK^[TP + I] Else TKAt := T_EOF;
End;

Function CurLn : LongInt;
Begin
  CurLn := TokLn^[TP];
End;

Function CurCl : LongInt;
Begin
  CurCl := TokCl^[TP];
End;

Procedure NextTok;
Begin
  If TokK^[TP] <> T_EOF Then Inc(TP);
End;

Procedure Err(Const Msg : String);
Begin
  If ErrTok = TP Then Exit;
  ErrTok := TP;
  ErrorAt(CurLn, CurCl, Msg);
End;

Procedure ErrTokAt(T : LongInt; Const Msg : String);
Begin
  ErrorAt(TokLn^[T], TokCl^[T], Msg);
End;

Function Accept(K : LongInt) : Boolean;
Begin
  If TK = K Then Begin NextTok; Accept := True; End Else Accept := False;
End;

Function Found(K : LongInt) : String;
Begin
  If TK = T_ID Then Found := '''' + DispOf(TokN^[TP]) + ''''
  Else If TK = T_EOF Then Found := 'la fin du fichier'
  Else Found := '''' + TokName(TK) + '''';
End;

Procedure Expect(K : LongInt);
Begin
  If TK = K Then Begin NextTok; Exit; End;
  Err('''' + TokName(K) + ''' attendu au lieu de ' + Found(TK));
End;

Function ExpectId : LongInt;
Begin
  If TK = T_ID Then
  Begin
    ExpectId := TokN^[TP];
    NextTok;
  End
  Else
  Begin
    Err('identificateur attendu au lieu de ' + Found(TK));
    ExpectId := 0;
  End;
End;

{ saute jusqu'a un jeton de synchronisation (fin d'instruction ou de declaration) }
Procedure SkipToSync;
Begin
  While Not (TK In [T_EOF, T_SEMI, K_END, K_ELSE, K_ELSIF, K_UNTIL, K_BEGIN, K_CONST, K_TYPE, K_VAR, K_PROCEDURE, T_BAR]) Do
    NextTok;
End;

{ ---------------- unites (modules de bibliotheque) ---------------- }

Const
  MAX_UNITS = 200;
  US_NONE = 0; US_DEF = 1; US_DEFDONE = 2; US_IMP = 3; US_IMPDONE = 4;

Type
  TUnit = Record
    Name : LongInt;
    Obj : PObj;                   { module (portee) }
    DefTok, ImpTok : LongInt;     { premier jeton de la definition / de l'implementation }
    DefFile, ImpFile : LongInt;
    State : LongInt;
    ElabFn : LongInt;
    IsLib, ImpSearched, IsMain, HasProcs : Boolean;
    NDeps : LongInt;
    Deps : Array[1..64] Of LongInt;
    Visit : LongInt;
  End;
  PUnit = ^TUnit;

Var
  Units : Array[1..MAX_UNITS] Of PUnit;
  UnitCnt : LongInt;
  CurUnit : LongInt;
  MainUnit : LongInt;
  ElabOrder : Array[1..MAX_UNITS] Of LongInt;
  ElabCnt : LongInt;

Function FindUnit(Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  FindUnit := 0;
  For I := 1 To UnitCnt Do If Units[I]^.Name = Name Then Begin FindUnit := I; Exit; End;
End;

Function NewUnit(Name : LongInt) : LongInt;
Var U : PUnit;
Begin
  If UnitCnt >= MAX_UNITS Then Fatal('trop de modules');
  Inc(UnitCnt);
  New(U);
  FillChar(U^, SizeOf(TUnit), 0);
  U^.Name := Name;
  U^.DefTok := -1; U^.ImpTok := -1;
  Units[UnitCnt] := U;
  NewUnit := UnitCnt;
End;

Procedure AddDep(U, D : LongInt);
Var I : LongInt;
Begin
  If (U <= 0) Or (D <= 0) Or (U = D) Then Exit;
  For I := 1 To Units[U]^.NDeps Do If Units[U]^.Deps[I] = D Then Exit;
  If Units[U]^.NDeps < 64 Then
  Begin
    Inc(Units[U]^.NDeps);
    Units[U]^.Deps[Units[U]^.NDeps] := D;
  End;
End;
{ Partie 10 - Generateur de code 80386 (IR -> code machine)            }
{ ==================================================================== }
{ La pile d'evaluation de l'IR est la pile du processeur : chaque      }
{ valeur de 32 bits est un mot empile, une valeur de 64 bits (long,    }
{ double) deux mots (poids faible a l'adresse basse), une structure    }
{ sa taille arrondie a 4. Les float sont des double sur la pile.       }
{ EAX, ECX, EDX, EBX, ESI, EDI sont libres entre deux instructions IR. }
{ Les routines d'execution (allocation, arithmetique 64 bits, appels  }
{ du systeme) sont des fonctions FK_RT ecrites ici en code machine ;   }
{ les erreurs d'execution (indice, NIL, division par zero,            }
{ debordement, pile) appellent les procedures de M2RTS (bibliotheque  }
{ integree, partie 11) qui ecrivent le message et arretent.            }
{ Cet arriere vient d'ADAC (compilateur Ada d'OS2-Zero).               }
{ ==================================================================== }

Const
  R_EAX = 0; R_ECX = 1; R_EDX = 2; R_EBX = 3; R_ESP = 4; R_EBP = 5; R_ESI = 6; R_EDI = 7;
  { conditions x86 }
  X_O = 0; X_NO = 1; X_B = 2; X_AE = 3; X_E = 4; X_NE = 5; X_BE = 6; X_A = 7;
  X_S = 8; X_NS = 9; X_P = 10; X_NP = 11; X_L = 12; X_GE = 13; X_LE = 14; X_G = 15;


  RT_ALLOC = 1; RT_THROW = 2; RT_IFLOOKUP = 3; RT_LMUL = 4; RT_LDIV = 5; RT_LREM = 6;
  RT_ULDIV = 7; RT_ULREM = 8; RT_D2L = 9; RT_D2UL = 10; RT_LMULOVF = 11;
  { 8086 (partie 9 bis) }
  RT_UDIV32 = 12; RT_SDIV32 = 13; RT_STKOVF = 14; RT_INTR = 15;
  RT_LAST = 15;

Var
  RtFn : Array[1..RT_LAST] Of LongInt;
  LabPos : PLongArr;
  LabCap : LongInt;
  JPat : PLongArr;          { paires (position, etiquette) }
  JPatCnt, JPatCap : LongInt;
  HeapPtrB, HeapEndB, ExcVarB, StartB, LineB : LongInt;
  BackInit : Boolean;
  { table des lignes : (deplacement du code, ligne, fichier) }
  LnTab : PLongArr;
  LnCnt, LnCap : LongInt;
  CurFnStart : LongInt;

Procedure CB(V : LongInt);
Begin
  BufB(CodeB, V);
End;

Procedure CD(V : LongInt);
Begin
  BufD(CodeB, V);
End;

Procedure CW(V : LongInt);
Begin
  BufW(CodeB, V);
End;

{ octet ModRM (+SIB, +deplacement) pour [Base + Disp] }
Procedure ModRM(Reg, Base, Disp : LongInt);
Var Md : LongInt;
Begin
  If (Disp = 0) And (Base <> R_EBP) Then Md := 0
  Else If (Disp >= -128) And (Disp <= 127) Then Md := 1
  Else Md := 2;
  CB((Md Shl 6) Or (Reg Shl 3) Or Base);
  If Base = R_ESP Then CB($24);
  If Md = 1 Then CB(Disp And $FF)
  Else If Md = 2 Then CD(Disp);
End;

{ [disp32] absolu avec correction }
Procedure ModAbs(Reg, Kind, Target, Value : LongInt);
Begin
  CB((Reg Shl 3) Or 5);
  AddFix(False, CodeB.Len, Kind, Target);
  CD(Value);
End;

Procedure OpM(Opc, Reg, Base, Disp : LongInt);
Begin
  CB(Opc);
  ModRM(Reg, Base, Disp);
End;

Procedure OpRR(Opc, Dst, Src : LongInt);
Begin
  CB(Opc);
  CB($C0 Or (Src Shl 3) Or Dst);
End;

Procedure PushR(R : LongInt); Begin CB($50 + R); End;
Procedure PopR(R : LongInt); Begin CB($58 + R); End;

Procedure PushImm(V : LongInt);
Begin
  If (V >= -128) And (V <= 127) Then Begin CB($6A); CB(V And $FF); End
  Else Begin CB($68); CD(V); End;
End;

Procedure PushFix(Kind, Target, Value : LongInt);
Begin
  CB($68);
  AddFix(False, CodeB.Len, Kind, Target);
  CD(Value);
End;

Procedure MovRIFix(R, Kind, Target, Value : LongInt);
Begin
  CB($B8 + R);
  AddFix(False, CodeB.Len, Kind, Target);
  CD(Value);
End;

Procedure PushM(Base, Disp : LongInt); Begin OpM($FF, 6, Base, Disp); End;
Procedure PopM(Base, Disp : LongInt); Begin OpM($8F, 0, Base, Disp); End;
Procedure MovRM(R, Base, Disp : LongInt); Begin OpM($8B, R, Base, Disp); End;
Procedure MovMR(Base, Disp, R : LongInt); Begin OpM($89, R, Base, Disp); End;
Procedure MovRR(Dst, Src : LongInt); Begin If Dst <> Src Then OpRR($89, Dst, Src); End;
Procedure LeaR(R, Base, Disp : LongInt); Begin OpM($8D, R, Base, Disp); End;

Procedure MovRI(R, V : LongInt);
Begin
  If V = 0 Then OpRR($31, R, R)
  Else Begin CB($B8 + R); CD(V); End;
End;

{ ALU : 0 ADD 1 OR 2 ADC 3 SBB 4 AND 5 SUB 6 XOR 7 CMP }
Procedure AluRR(N, Dst, Src : LongInt); Begin OpRR(N * 8 + 1, Dst, Src); End;
Procedure AluMR(N, Base, Disp, Src : LongInt); Begin OpM(N * 8 + 1, Src, Base, Disp); End;
Procedure AluRM(N, Dst, Base, Disp : LongInt); Begin OpM(N * 8 + 3, Dst, Base, Disp); End;

Procedure AluRI(N, R, V : LongInt);
Begin
  If (V >= -128) And (V <= 127) Then Begin CB($83); CB($C0 Or (N Shl 3) Or R); CB(V And $FF); End
  Else Begin CB($81); CB($C0 Or (N Shl 3) Or R); CD(V); End;
End;

Procedure AluMI(N, Base, Disp, V : LongInt);
Begin
  If (V >= -128) And (V <= 127) Then Begin OpM($83, N, Base, Disp); CB(V And $FF); End
  Else Begin OpM($81, N, Base, Disp); CD(V); End;
End;

Procedure AddEsp(N : LongInt);
Begin
  If N <> 0 Then AluRI(0, R_ESP, N);
End;

Procedure SubEsp(N : LongInt);
Begin
  If N <> 0 Then AluRI(5, R_ESP, N);
End;

Procedure TestRR(A, B : LongInt); Begin OpRR($85, A, B); End;

{ 0F xx /r }
Procedure Op2M(Opc, Reg, Base, Disp : LongInt);
Begin
  CB($0F);
  OpM(Opc, Reg, Base, Disp);
End;

Procedure SetCC(CC, R : LongInt);
Begin
  CB($0F); CB($90 + CC); CB($C0 + R);
  CB($0F); CB($B6); CB($C0 Or (R Shl 3) Or R);   { movzx r, r8 }
End;

Procedure FpuM(Opc, N, Base, Disp : LongInt); Begin OpM(Opc, N, Base, Disp); End;
Procedure Fld8(Base, Disp : LongInt); Begin OpM($DD, 0, Base, Disp); End;
Procedure Fstp8(Base, Disp : LongInt); Begin OpM($DD, 3, Base, Disp); End;
Procedure Fld4(Base, Disp : LongInt); Begin OpM($D9, 0, Base, Disp); End;
Procedure Fstp4(Base, Disp : LongInt); Begin OpM($D9, 3, Base, Disp); End;

{ ---------------- etiquettes ---------------- }

Procedure LabNeed(L : LongInt);
Var I : LongInt;
Begin
  If L >= LabCap Then
  Begin
    I := LabCap;
    Grow(Pointer(LabPos), LabCap, L + 256, 4);
    While I < LabCap Do Begin LabPos^[I] := -1; Inc(I); End;
  End;
End;

Procedure LabDef(L : LongInt);
Begin
  LabNeed(L);
  LabPos^[L] := CodeB.Len;
End;

{ deplacement de 32 bits vers une etiquette (resolu en fin de fonction) }
Procedure LabRef(L : LongInt);
Begin
  If JPatCnt + 2 > JPatCap Then Grow(Pointer(JPat), JPatCap, JPatCnt + 2, 4);
  JPat^[JPatCnt] := CodeB.Len;
  JPat^[JPatCnt + 1] := L;
  Inc(JPatCnt, 2);
  CD(0);
End;

Procedure JmpL(L : LongInt); Begin CB($E9); LabRef(L); End;
Procedure JccL(CC, L : LongInt); Begin CB($0F); CB($80 + CC); LabRef(L); End;

{ adresse absolue d'une etiquette (gestionnaire d'exception) }
Procedure LabAbs(L : LongInt);
Begin
  If JPatCnt + 2 > JPatCap Then Grow(Pointer(JPat), JPatCap, JPatCnt + 2, 4);
  AddFix(False, CodeB.Len, FX_CODE, 0);
  JPat^[JPatCnt] := CodeB.Len Or $40000000;
  JPat^[JPatCnt + 1] := L;
  Inc(JPatCnt, 2);
  CD(0);
End;

Procedure ResolveLabels;
Var I, P, L : LongInt;
Begin
  I := 0;
  While I < JPatCnt Do
  Begin
    P := JPat^[I]; L := JPat^[I + 1];
    If P And $40000000 <> 0 Then
      BufPutD(CodeB, P And $3FFFFFFF, LabPos^[L])
    Else If (L < LabCap) And (LabPos^[L] >= 0) Then
      BufPutD(CodeB, P, LabPos^[L] - (P + 4))
    Else
      Fatal('etiquette ' + IStr(L) + ' non definie dans ' + Fn^[CurFn]^.Name);
    Inc(I, 2);
  End;
  JPatCnt := 0;
End;

{ ---------------- appels ---------------- }

Procedure CallFn(F : LongInt);
Begin
  CB($E8);
  AddFix(False, CodeB.Len, FX_REL32, F);
  CD(0);
End;

Function RtFunc(Id : LongInt) : LongInt;
Begin
  If RtFn[Id] = 0 Then
  Begin
    RtFn[Id] := FuncNew(FK_RT);
    Fn^[RtFn[Id]]^.Target := Id;
    Fn^[RtFn[Id]]^.Name := 'rt' + IStr(Id);
  End;
  RtFunc := RtFn[Id];
End;

Procedure CallRt(Id : LongInt);
Begin
  CallFn(RtFunc(Id));
End;

Procedure CallLib(Const Nm : String);
Begin
  CallFn(RtLibFn(Nm));
End;

{ saut conditionnel court par-dessus un appel de __Rt.Nm : si la condition CC est fausse }
Procedure ThrowIfNot(CC : LongInt; Const Nm : String);
Begin
  CB($70 + CC); CB(5);
  CallLib(Nm);
End;

Procedure NullChkR(R : LongInt);
Begin
  TestRR(R, R);
  ThrowIfNot(X_NE, 'ThrowNull');
End;

{ resultat d'un appel empile }
Procedure PushResult(VK : LongInt);
Begin
  Case VK Of
    VK_I4 : PushR(R_EAX);
    VK_I8, VK_R8 : Begin PushR(R_EDX); PushR(R_EAX); End;
  End;
End;

{ ---------------- copies de blocs ---------------- }

{ copie N octets de [SB+SD] vers [DB+DD] (bases differentes d'EAX, ESI, EDI) }
Procedure CopyBlock(DB, DD, SB, SD, N : LongInt);
Var I : LongInt;
Begin
  If N > 32 Then
  Begin
    LeaR(R_ESI, SB, SD);
    LeaR(R_EDI, DB, DD);
    MovRI(R_ECX, N Shr 2);
    CB($F3); CB($A5);
    If N And 2 <> 0 Then Begin CB($66); CB($A5); End;
    If N And 1 <> 0 Then CB($A4);
    Exit;
  End;
  I := 0;
  While I + 4 <= N Do
  Begin
    MovRM(R_EAX, SB, SD + I);
    MovMR(DB, DD + I, R_EAX);
    Inc(I, 4);
  End;
  If I + 2 <= N Then
  Begin
    CB($66); MovRM(R_EAX, SB, SD + I);
    CB($66); MovMR(DB, DD + I, R_EAX);
    Inc(I, 2);
  End;
  If I < N Then
  Begin
    OpM($8A, R_EAX, SB, SD + I);
    OpM($88, R_EAX, DB, DD + I);
  End;
End;

Function Round4(N : LongInt) : LongInt;
Begin
  Round4 := (N + 3) And Not 3;
End;

{ charge une valeur de [Base+Disp] sur la pile }
Procedure LoadMem(Base, Disp, Mem, Size : LongInt);
Begin
  Case Mem Of
    M_I1 : Begin Op2M($BE, R_EAX, Base, Disp); PushR(R_EAX); End;
    M_U1 : Begin Op2M($B6, R_EAX, Base, Disp); PushR(R_EAX); End;
    M_I2 : Begin Op2M($BF, R_EAX, Base, Disp); PushR(R_EAX); End;
    M_U2 : Begin Op2M($B7, R_EAX, Base, Disp); PushR(R_EAX); End;
    M_I8, M_R8 :
      Begin
        If Base = R_ESP Then
        Begin
          PushM(R_ESP, Disp + 4);
          PushM(R_ESP, Disp + 4);
        End
        Else
        Begin
          PushM(Base, Disp + 4);
          PushM(Base, Disp);
        End;
      End;
    M_R4 :
      Begin
        Fld4(Base, Disp);
        SubEsp(8);
        Fstp8(R_ESP, 0);
      End;
    M_ST :
      Begin
        If Base = R_ESP Then
        Begin
          LeaR(R_EDX, R_ESP, Disp);
          Base := R_EDX; Disp := 0;
        End;
        SubEsp(Round4(Size));
        CopyBlock(R_ESP, 0, Base, Disp, Size);
      End;
  Else
    PushM(Base, Disp);
  End;
End;

{ depile une valeur vers [Base+Disp] (Base different d'EAX, ECX, EDX) }
Procedure StoreMem(Base, Disp, Mem, Size : LongInt);
Begin
  Case Mem Of
    M_I1, M_U1 : Begin PopR(R_EAX); OpM($88, R_EAX, Base, Disp); End;
    M_I2, M_U2 : Begin PopR(R_EAX); CB($66); OpM($89, R_EAX, Base, Disp); End;
    M_I8, M_R8 : Begin PopM(Base, Disp); PopM(Base, Disp + 4); End;
    M_R4 : Begin Fld8(R_ESP, 0); AddEsp(8); Fstp4(Base, Disp); End;
    M_ST :
      Begin
        CopyBlock(Base, Disp, R_ESP, 0, Size);
        AddEsp(Round4(Size));
      End;
  Else
    PopM(Base, Disp);
  End;
End;

{ ---------------- comparaisons ---------------- }

Function XccOf(CC : LongInt; Signed : Boolean) : LongInt;
Begin
  Case CC Of
    CC_EQ : XccOf := X_E;
    CC_NE : XccOf := X_NE;
    CC_LT : If Signed Then XccOf := X_L Else XccOf := X_B;
    CC_LE : If Signed Then XccOf := X_LE Else XccOf := X_BE;
    CC_GT : If Signed Then XccOf := X_G Else XccOf := X_A;
  Else If Signed Then XccOf := X_GE Else XccOf := X_AE;
  End;
End;

{ compare les deux valeurs du sommet et saute en L si la condition est vraie }
Procedure CmpJump(CC, Kind, L, NanJump : LongInt);
Var Lend : LongInt;
Begin
  Case Kind Of
    OK_I8, OK_U8 :
      Begin
        PopR(R_EAX); PopR(R_EDX);     { b }
        PopR(R_ECX); PopR(R_EBX);     { a }
        AluRR(7, R_EBX, R_EDX);
        Lend := NewLabel;
        Case CC Of
          CC_EQ : Begin JccL(X_NE, Lend); AluRR(7, R_ECX, R_EAX); JccL(X_E, L); End;
          CC_NE : Begin JccL(X_NE, L); AluRR(7, R_ECX, R_EAX); JccL(X_NE, L); End;
          CC_LT, CC_LE :
            Begin
              If Kind = OK_I8 Then JccL(X_L, L) Else JccL(X_B, L);
              JccL(X_NE, Lend);
              AluRR(7, R_ECX, R_EAX);
              JccL(XccOf(CC, False), L);
            End;
        Else
          Begin
            If Kind = OK_I8 Then JccL(X_G, L) Else JccL(X_A, L);
            JccL(X_NE, Lend);
            AluRR(7, R_ECX, R_EAX);
            JccL(XccOf(CC, False), L);
          End;
        End;
        LabDef(Lend);
      End;
    OK_R8 :
      Begin
        Fld8(R_ESP, 0);       { b }
        Fld8(R_ESP, 8);       { a }
        CB($DE); CB($D9);     { fcompp : a ? b }
        CB($DF); CB($E0);     { fnstsw ax }
        AddEsp(16);           { avant sahf : add change les drapeaux }
        CB($9E);              { sahf }
        Lend := NewLabel;
        If NanJump <> 0 Then JccL(X_P, L) Else JccL(X_P, Lend);
        JccL(XccOf(CC, False), L);
        LabDef(Lend);
      End;
  Else
    PopR(R_ECX); PopR(R_EAX);
    AluRR(7, R_EAX, R_ECX);
    JccL(XccOf(CC, Kind = OK_I4), L);
  End;
End;

Procedure CmpValue(CC, Kind : LongInt);
Var L1, L2 : LongInt;
Begin
  If (Kind = OK_I4) Or (Kind = OK_U4) Then
  Begin
    PopR(R_ECX); PopR(R_EAX);
    AluRR(7, R_EAX, R_ECX);
    SetCC(XccOf(CC, Kind = OK_I4), R_EAX);
    PushR(R_EAX);
    Exit;
  End;
  L1 := NewLabel; L2 := NewLabel;
  CmpJump(CC, Kind, L1, Ord(CC = CC_NE));
  PushImm(0);
  JmpL(L2);
  LabDef(L1);
  PushImm(1);
  LabDef(L2);
End;

{ ---------------- arithmetique ---------------- }

Procedure GenBin(Op, Kind, Checked : LongInt);
Var Lx, Ly : LongInt;
Begin
  Case Kind Of
    OK_I4, OK_U4 :
      Begin
        PopR(R_ECX); PopR(R_EAX);
        Case Op Of
          BO_ADD : Begin AluRR(0, R_EAX, R_ECX); If Checked <> 0 Then If Kind = OK_I4 Then ThrowIfNot(X_NO, 'ThrowOverflow') Else ThrowIfNot(X_AE, 'ThrowOverflow'); End;
          BO_SUB : Begin AluRR(5, R_EAX, R_ECX); If Checked <> 0 Then If Kind = OK_I4 Then ThrowIfNot(X_NO, 'ThrowOverflow') Else ThrowIfNot(X_AE, 'ThrowOverflow'); End;
          BO_MUL :
            If (Checked <> 0) And (Kind = OK_U4) Then
            Begin
              CB($F7); CB($E1);          { mul ecx }
              ThrowIfNot(X_NO, 'ThrowOverflow');
            End
            Else
            Begin
              CB($0F); CB($AF); CB($C1); { imul eax, ecx }
              If Checked <> 0 Then ThrowIfNot(X_NO, 'ThrowOverflow');
            End;
          BO_DIV, BO_REM :
            Begin
              TestRR(R_ECX, R_ECX);
              ThrowIfNot(X_NE, 'ThrowDivZero');
              If Kind = OK_I4 Then
              Begin
                Lx := NewLabel; Ly := NewLabel;
                AluRI(7, R_ECX, -1);
                JccL(X_NE, Lx);
                If Op = BO_REM Then MovRI(R_EAX, 0)
                Else
                Begin
                  AluRI(7, R_EAX, LongInt($80000000));
                  If Checked <> 0 Then ThrowIfNot(X_NE, 'ThrowOverflow');
                  CB($F7); CB($D8);                 { neg eax }
                End;
                JmpL(Ly);
                LabDef(Lx);
                CB($99);                          { cdq }
                CB($F7); CB($F9);                 { idiv ecx }
                If Op = BO_REM Then MovRR(R_EAX, R_EDX);
                LabDef(Ly);
              End
              Else
              Begin
                OpRR($31, R_EDX, R_EDX);
                CB($F7); CB($F1);                 { div ecx }
                If Op = BO_REM Then MovRR(R_EAX, R_EDX);
              End;
            End;
          BO_AND : AluRR(4, R_EAX, R_ECX);
          BO_OR : AluRR(1, R_EAX, R_ECX);
          BO_XOR : AluRR(6, R_EAX, R_ECX);
          BO_SHL : Begin CB($D3); CB($E0); End;
          BO_SHR : If Kind = OK_I4 Then Begin CB($D3); CB($F8); End Else Begin CB($D3); CB($E8); End;
        End;
        PushR(R_EAX);
      End;
    OK_I8, OK_U8 :
      Begin
        Case Op Of
          BO_ADD, BO_SUB, BO_AND, BO_OR, BO_XOR :
            Begin
              PopR(R_EAX); PopR(R_EDX);
              Case Op Of
                BO_ADD : Begin AluMR(0, R_ESP, 0, R_EAX); AluMR(2, R_ESP, 4, R_EDX); End;
                BO_SUB : Begin AluMR(5, R_ESP, 0, R_EAX); AluMR(3, R_ESP, 4, R_EDX); End;
                BO_AND : Begin AluMR(4, R_ESP, 0, R_EAX); AluMR(4, R_ESP, 4, R_EDX); End;
                BO_OR : Begin AluMR(1, R_ESP, 0, R_EAX); AluMR(1, R_ESP, 4, R_EDX); End;
                BO_XOR : Begin AluMR(6, R_ESP, 0, R_EAX); AluMR(6, R_ESP, 4, R_EDX); End;
              End;
              If (Checked <> 0) And (Op In [BO_ADD, BO_SUB]) Then
                If Kind = OK_I8 Then ThrowIfNot(X_NO, 'ThrowOverflow') Else ThrowIfNot(X_AE, 'ThrowOverflow');
            End;
          BO_MUL, BO_DIV, BO_REM :
            Begin
              Case Op Of
                BO_MUL : If Checked <> 0 Then CallRt(RT_LMULOVF) Else CallRt(RT_LMUL);
                BO_DIV : If Kind = OK_I8 Then CallRt(RT_LDIV) Else CallRt(RT_ULDIV);
              Else If Kind = OK_I8 Then CallRt(RT_LREM) Else CallRt(RT_ULREM);
              End;
              PushR(R_EDX); PushR(R_EAX);
            End;
          BO_SHL, BO_SHR :
            Begin
              PopR(R_ECX); PopR(R_EAX); PopR(R_EDX);
              AluRI(4, R_ECX, 63);
              Lx := NewLabel; Ly := NewLabel;
              AluRI(7, R_ECX, 32);
              JccL(X_AE, Lx);
              If Op = BO_SHL Then
              Begin
                CB($0F); CB($A5); CB($C2);   { shld edx, eax, cl }
                CB($D3); CB($E0);            { shl eax, cl }
                JmpL(Ly);
                LabDef(Lx);
                MovRR(R_EDX, R_EAX); OpRR($31, R_EAX, R_EAX);
                CB($D3); CB($E2);            { shl edx, cl }
              End
              Else If Kind = OK_U8 Then
              Begin
                CB($0F); CB($AD); CB($D0);   { shrd eax, edx, cl }
                CB($D3); CB($EA);            { shr edx, cl }
                JmpL(Ly);
                LabDef(Lx);
                MovRR(R_EAX, R_EDX); OpRR($31, R_EDX, R_EDX);
                CB($D3); CB($E8);            { shr eax, cl }
              End
              Else
              Begin
                CB($0F); CB($AD); CB($D0);   { shrd eax, edx, cl }
                CB($D3); CB($FA);            { sar edx, cl }
                JmpL(Ly);
                LabDef(Lx);
                MovRR(R_EAX, R_EDX);
                CB($C1); CB($FA); CB(31);    { sar edx, 31 }
                CB($D3); CB($F8);            { sar eax, cl }
              End;
              LabDef(Ly);
              PushR(R_EDX); PushR(R_EAX);
            End;
        End;
      End;
    OK_R8 :
      Begin
        Case Op Of
          BO_ADD, BO_SUB, BO_MUL, BO_DIV :
            Begin
              Fld8(R_ESP, 8);
              Case Op Of
                BO_ADD : FpuM($DC, 0, R_ESP, 0);
                BO_SUB : FpuM($DC, 4, R_ESP, 0);
                BO_MUL : FpuM($DC, 1, R_ESP, 0);
                BO_DIV : FpuM($DC, 6, R_ESP, 0);
              End;
              AddEsp(8);
              Fstp8(R_ESP, 0);
            End;
          BO_REM :
            Begin
              Fld8(R_ESP, 0);
              Fld8(R_ESP, 8);
              CB($D9); CB($F8);     { fprem }
              CB($DF); CB($E0);     { fnstsw ax }
              CB($9E);              { sahf }
              CB($7A); CB($F9);     { jp -7 }
              CB($DD); CB($D9);     { fstp st1 }
              AddEsp(8);
              Fstp8(R_ESP, 0);
            End;
        End;
      End;
  End;
End;

Procedure GenUn(Op, Kind, Checked : LongInt);
Begin
  Case Kind Of
    OK_I4, OK_U4 :
      If Op = UO_NEG Then
      Begin
        If Checked <> 0 Then
        Begin
          AluMI(7, R_ESP, 0, LongInt($80000000));
          ThrowIfNot(X_NE, 'ThrowOverflow');
        End;
        OpM($F7, 3, R_ESP, 0);
      End
      Else OpM($F7, 2, R_ESP, 0);
    OK_I8, OK_U8 :
      If Op = UO_NEG Then
      Begin
        OpM($F7, 3, R_ESP, 0);          { neg [esp] }
        AluMI(2, R_ESP, 4, 0);          { adc [esp+4], 0 }
        OpM($F7, 3, R_ESP, 4);          { neg [esp+4] }
      End
      Else
      Begin
        OpM($F7, 2, R_ESP, 0);
        OpM($F7, 2, R_ESP, 4);
      End;
    OK_R8 :
      If Op = UO_NEG Then Begin OpM($80, 6, R_ESP, 7); CB($80); End;
  End;
End;

{ ---------------- conversions numeriques ---------------- }

Function CIs64(C : LongInt) : Boolean; Begin CIs64 := (C = C_I8) Or (C = C_U8); End;
Function CIsR(C : LongInt) : Boolean; Begin CIsR := (C = C_R4) Or (C = C_R8); End;
Function CIsSigned(C : LongInt) : Boolean; Begin CIsSigned := C In [C_I1, C_I2, C_I4, C_I8]; End;

{ EAX (32 bits) ramene au type To ; controle si Checked (valeur source signee : SrcSigned) }
Procedure Narrow32(Dst : LongInt; Checked : Boolean; SrcSigned : Boolean);
Var Lo, Hi : LongInt;
Begin
  If Checked Then
  Begin
    Lo := 0; Hi := 0;
    Case Dst Of
      C_I1 : Begin Lo := -128; Hi := 127; End;
      C_U1 : Begin Lo := 0; Hi := 255; End;
      C_I2 : Begin Lo := -32768; Hi := 32767; End;
      C_U2 : Begin Lo := 0; Hi := 65535; End;
    End;
    If Dst In [C_I1, C_U1, C_I2, C_U2] Then
    Begin
      If SrcSigned Then
      Begin
        AluRI(7, R_EAX, Lo); ThrowIfNot(X_GE, 'ThrowOverflow');
        AluRI(7, R_EAX, Hi); ThrowIfNot(X_LE, 'ThrowOverflow');
      End
      Else
      Begin
        AluRI(7, R_EAX, Hi); ThrowIfNot(X_BE, 'ThrowOverflow');
      End;
    End
    Else If (Dst = C_U4) And SrcSigned Then
    Begin
      TestRR(R_EAX, R_EAX); ThrowIfNot(X_NS, 'ThrowOverflow');
    End
    Else If (Dst = C_I4) And Not SrcSigned Then
    Begin
      TestRR(R_EAX, R_EAX); ThrowIfNot(X_NS, 'ThrowOverflow');
    End;
  End;
  Case Dst Of
    C_I1 : Begin CB($0F); CB($BE); CB($C0); End;   { movsx eax, al }
    C_U1 : Begin CB($0F); CB($B6); CB($C0); End;
    C_I2 : Begin CB($0F); CB($BF); CB($C0); End;
    C_U2 : Begin CB($0F); CB($B7); CB($C0); End;
  End;
End;

{ double au sommet -> entier 64 bits tronque (EDX:EAX), pile nettoyee }
Procedure R8ToI8(Dst : LongInt; Checked : Boolean);
Begin
  If Checked Then
  Begin
    { bornes : -2^63 <= x < 2^63 (ou 0 <= x < 2^64) }
    Fld8(R_ESP, 0);
    If Dst = C_U8 Then PushImm(LongInt($5F800000)) Else PushImm(LongInt($5F000000));
    FpuM($D8, 3, R_ESP, 0);      { fcomp dword [esp] : x ? 2^63 }
    CB($DF); CB($E0);
    AddEsp(4); CB($9E);
    ThrowIfNot(X_B, 'ThrowOverflow');
    Fld8(R_ESP, 0);
    If Dst = C_U8 Then
    Begin
      PushImm(LongInt($BF800000));   { -1.0 }
      FpuM($D8, 3, R_ESP, 0);
    End
    Else
    Begin
      PushImm(LongInt($DF000000));   { -2^63 }
      FpuM($D8, 3, R_ESP, 0);
    End;
    CB($DF); CB($E0);
    AddEsp(4); CB($9E);
    If Dst = C_U8 Then ThrowIfNot(X_A, 'ThrowOverflow') Else ThrowIfNot(X_AE, 'ThrowOverflow');
  End;
  If Dst = C_U8 Then CallRt(RT_D2UL) Else CallRt(RT_D2L);
  AddEsp(8);
End;

Procedure GenConvX(Src, Dst, Checked : LongInt);
Var Ck : Boolean;
Begin
  Ck := Checked <> 0;
  If Src = Dst Then Exit;
  If CIsR(Src) Then
  Begin
    If Dst = C_R4 Then
    Begin
      Fld8(R_ESP, 0); Fstp4(R_ESP, 0); Fld4(R_ESP, 0); Fstp8(R_ESP, 0);
      Exit;
    End;
    If Dst = C_R8 Then Exit;
    If CIs64(Dst) Then
    Begin
      R8ToI8(Dst, Ck);
      PushR(R_EDX); PushR(R_EAX);
      Exit;
    End;
    { vers 32 bits : par 64 bits }
    R8ToI8(C_I8, Ck);
    If Ck Then
    Begin
      { la partie haute doit etre l'extension de signe de la basse }
      CB($89); CB($C1);                 { mov ecx, eax }
      CB($C1); CB($F9); CB(31);         { sar ecx, 31 }
      If Dst In [C_U1, C_U2, C_U4] Then
      Begin
        TestRR(R_EDX, R_EDX); ThrowIfNot(X_E, 'ThrowOverflow');
      End
      Else
      Begin
        AluRR(7, R_EDX, R_ECX); ThrowIfNot(X_E, 'ThrowOverflow');
      End;
    End;
    Narrow32(Dst, Ck, Dst In [C_I1, C_I2, C_I4]);
    PushR(R_EAX);
    Exit;
  End;
  If CIsR(Dst) Then
  Begin
    If CIs64(Src) Then
    Begin
      FpuM($DF, 5, R_ESP, 0);           { fild qword [esp] }
      If Src = C_U8 Then
      Begin
        OpM($F6, 0, R_ESP, 7); CB($80);  { test byte [esp+7], 80h }
        CB($74); CB(11);                 { jz +11 }
        PushImm(LongInt($5F800000));     { 5 }
        FpuM($D8, 0, R_ESP, 0);          { fadd dword [esp] : 3 }
        AddEsp(4);                       { 3 -> 11 ? }
      End;
      Fstp8(R_ESP, 0);
    End
    Else
    Begin
      If CIsSigned(Src) Then
      Begin
        FpuM($DB, 0, R_ESP, 0);         { fild dword [esp] }
        SubEsp(4);
      End
      Else
      Begin
        PopR(R_EAX); PushImm(0); PushR(R_EAX);
        FpuM($DF, 5, R_ESP, 0);
      End;
      Fstp8(R_ESP, 0);
    End;
    If Dst = C_R4 Then Begin Fld8(R_ESP, 0); Fstp4(R_ESP, 0); Fld4(R_ESP, 0); Fstp8(R_ESP, 0); End;
    Exit;
  End;
  If CIs64(Src) And CIs64(Dst) Then
  Begin
    If Ck Then Begin OpM($F7, 0, R_ESP, 4); CD(LongInt($80000000)); ThrowIfNot(X_E, 'ThrowOverflow'); End;
    Exit;
  End;
  If CIs64(Src) Then
  Begin
    PopR(R_EAX); PopR(R_EDX);
    If Ck Then
    Begin
      If (Src = C_U8) Or (Dst In [C_U1, C_U2, C_U4]) Then
      Begin
        If Src = C_I8 Then Begin TestRR(R_EDX, R_EDX); ThrowIfNot(X_E, 'ThrowOverflow'); End
        Else Begin TestRR(R_EDX, R_EDX); ThrowIfNot(X_E, 'ThrowOverflow'); End;
        Narrow32(Dst, True, False);
      End
      Else
      Begin
        CB($89); CB($C1);
        CB($C1); CB($F9); CB(31);
        AluRR(7, R_EDX, R_ECX); ThrowIfNot(X_E, 'ThrowOverflow');
        Narrow32(Dst, True, True);
      End;
    End
    Else Narrow32(Dst, False, True);
    PushR(R_EAX);
    Exit;
  End;
  If CIs64(Dst) Then
  Begin
    PopR(R_EAX);
    If CIsSigned(Src) Then
    Begin
      If Ck And (Dst = C_U8) Then Begin TestRR(R_EAX, R_EAX); ThrowIfNot(X_NS, 'ThrowOverflow'); End;
      CB($99); PushR(R_EDX);
    End
    Else PushImm(0);
    PushR(R_EAX);
    Exit;
  End;
  { 32 -> 32 }
  PopR(R_EAX);
  Narrow32(Dst, Ck, CIsSigned(Src));
  PushR(R_EAX);
End;

{ ---------------- fonctions intrinseques ---------------- }

Procedure FpuRound(Mode : LongInt);
Begin
  SubEsp(4);
  OpM($D9, 7, R_ESP, 0);                 { fnstcw [esp] }
  CB($66); MovRM(R_EAX, R_ESP, 0);       { mov ax, [esp] }
  CB($66); CB($25); CW($F3FF);           { and ax, F3FFh }
  CB($66); CB($0D); CW(Mode);            { or ax, mode }
  CB($66); MovMR(R_ESP, 2, R_EAX);       { mov [esp+2], ax }
  OpM($D9, 5, R_ESP, 2);                 { fldcw [esp+2] }
  Fld8(R_ESP, 4);
  CB($D9); CB($FC);                      { frndint }
  Fstp8(R_ESP, 4);
  OpM($D9, 5, R_ESP, 0);                 { fldcw [esp] }
  AddEsp(4);
End;

Procedure GenScale10(Round : Boolean);
Var L1, L2, L3 : LongInt;
Begin
  { ScaleRound(double v, int k) : long (Round) ou ScaleX(long m, int k) :
    double ; [esp] = k, [esp+4] = v ou m ; le resultat prend sa place }
  L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
  PopR(R_ECX);
  SubEsp(4);
  OpM($D9, 7, R_ESP, 0);                   { fnstcw [esp] }
  CB($66); CB($C7); CB($44); CB($24); CB(2); CW($037F);  { mov word [esp+2], 037Fh }
  OpM($D9, 5, R_ESP, 2);                   { fldcw [esp+2] : 64 bits, au plus proche }
  CB($31); CB($D2);                        { xor edx, edx }
  CB($85); CB($C9);                        { test ecx, ecx }
  JccL(X_NS, L1);
  CB($F7); CB($D9);                        { neg ecx }
  CB($42);                                 { inc edx }
  LabDef(L1);
  CB($D9); CB($E8);                        { fld1 : r }
  PushImm(10);
  OpM($DB, 0, R_ESP, 0);                   { fild dword [esp] : b }
  AddEsp(4);
  LabDef(L2);
  CB($85); CB($C9);                        { test ecx, ecx }
  JccL(X_E, L3);
  CB($F6); CB($C1); CB(1);                 { test cl, 1 }
  CB($74); CB(2);                          { jz +2 }
  CB($DC); CB($C9);                        { fmul st1, st0 }
  CB($D8); CB($C8);                        { fmul st0, st0 }
  CB($D1); CB($E9);                        { shr ecx, 1 }
  JmpL(L2);
  LabDef(L3);
  CB($DD); CB($D8);                        { fstp st0 : st0 = 10^|k| }
  If Round Then Fld8(R_ESP, 4)             { st0 = v, st1 = 10^|k| }
  Else OpM($DF, 5, R_ESP, 4);              { fild qword [esp+4] }
  CB($85); CB($D2);                        { test edx, edx }
  CB($74); CB(4);                          { jz +4 }
  CB($DE); CB($F1);                        { fdivrp st1, st0 : v / 10^|k| }
  CB($EB); CB(2);                          { jmp +2 }
  CB($DE); CB($C9);                        { fmulp }
  If Round Then
  Begin
    CB($D9); CB($FC);                      { frndint }
    OpM($DF, 7, R_ESP, 4);                 { fistp qword [esp+4] }
  End
  Else OpM($DD, 3, R_ESP, 4);              { fstp qword [esp+4] }
  OpM($D9, 5, R_ESP, 0);                   { fldcw [esp] }
  AddEsp(4);
End;

Procedure GenIntr(Id : LongInt);
Var L1, L2, L3 : LongInt;
Begin
  Case Id Of
    INX_PEEK : Begin PopR(R_EAX); PushM(R_EAX, 0); End;
    INX_POKE : Begin PopR(R_ECX); PopR(R_EAX); MovMR(R_EAX, 0, R_ECX); End;
    INX_PEEKW : Begin PopR(R_EAX); Op2M($B7, R_EAX, R_EAX, 0); PushR(R_EAX); End;
    INX_POKEW : Begin PopR(R_ECX); PopR(R_EAX); CB($66); MovMR(R_EAX, 0, R_ECX); End;
    INX_PEEKB : Begin PopR(R_EAX); Op2M($B6, R_EAX, R_EAX, 0); PushR(R_EAX); End;
    INX_POKEB : Begin PopR(R_ECX); PopR(R_EAX); OpM($88, R_ECX, R_EAX, 0); End;
    INX_MEMMOVE :
      Begin
        PopR(R_ECX); PopR(R_ESI); PopR(R_EDI);
        L1 := NewLabel; L2 := NewLabel;
        AluRR(7, R_EDI, R_ESI);
        JccL(X_BE, L1);
        LeaR(R_ESI, R_ESI, -1); CB($01); CB($CE);   { add esi, ecx }
        LeaR(R_EDI, R_EDI, -1); CB($01); CB($CF);   { add edi, ecx }
        CB($FD); CB($F3); CB($A4); CB($FC);         { std ; rep movsb ; cld }
        JmpL(L2);
        LabDef(L1);
        CB($F3); CB($A4);
        LabDef(L2);
      End;
    INX_MEMSET :
      Begin
        PopR(R_ECX); PopR(R_EAX); PopR(R_EDI);
        CB($F3); CB($AA);                           { rep stosb }
      End;
    INX_ALLOC : Begin PopR(R_ECX); CallRt(RT_ALLOC); PushR(R_EAX); End;
    INX_THROWRAW : Begin PopR(R_EAX); CallRt(RT_THROW); End;
    INX_GETEBP : PushR(R_EBP);
    INX_STARTUP :
      Begin
        PopR(R_EAX);
        CB($8B); CB($04); CB($85); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB);  { mov eax, [StartB + eax*4] }
        PushR(R_EAX);
      End;
    15 : Begin Fld8(R_ESP, 0); CB($D9); CB($FA); Fstp8(R_ESP, 0); End;   { sqrt }
    16 : Begin Fld8(R_ESP, 0); CB($D9); CB($FE); Fstp8(R_ESP, 0); End;   { sin }
    17 : Begin Fld8(R_ESP, 0); CB($D9); CB($FF); Fstp8(R_ESP, 0); End;   { cos }
    18 : Begin Fld8(R_ESP, 0); CB($D9); CB($F2); CB($DD); CB($D8); Fstp8(R_ESP, 0); End;  { tan }
    19 : Begin Fld8(R_ESP, 0); CB($D9); CB($E8); CB($D9); CB($F3); Fstp8(R_ESP, 0); End;  { atan }
    INX_ATAN2 : Begin Fld8(R_ESP, 8); Fld8(R_ESP, 0); CB($D9); CB($F3); AddEsp(8); Fstp8(R_ESP, 0); End;
    21 :
      Begin  { exp }
        Fld8(R_ESP, 0);
        CB($D9); CB($EA);          { fldl2e }
        CB($DE); CB($C9);          { fmulp }
        CB($D9); CB($C0);          { fld st0 }
        CB($D9); CB($FC);          { frndint }
        CB($DC); CB($E9);          { fsub st1, st0 }
        CB($D9); CB($C9);          { fxch }
        CB($D9); CB($F0);          { f2xm1 }
        CB($D9); CB($E8);          { fld1 }
        CB($DE); CB($C1);          { faddp }
        CB($D9); CB($FD);          { fscale }
        CB($DD); CB($D9);          { fstp st1 }
        Fstp8(R_ESP, 0);
      End;
    22 : Begin CB($D9); CB($ED); Fld8(R_ESP, 0); CB($D9); CB($F1); Fstp8(R_ESP, 0); End;  { ln }
    23 : FpuRound($0400);
    24 : FpuRound($0800);
    25 : Begin Fld8(R_ESP, 0); CB($D9); CB($FC); Fstp8(R_ESP, 0); End;
    26 : FpuRound($0C00);
    INX_FABS : Begin OpM($80, 4, R_ESP, 7); CB($7F); End;
    INX_HASH8 : Begin PopR(R_EAX); PopR(R_EDX); AluRR(6, R_EAX, R_EDX); PushR(R_EAX); End;
    INX_CMPI4, INX_CMPU4 :
      Begin
        PopR(R_ECX); PopR(R_EAX);
        AluRR(7, R_EAX, R_ECX);
        If Id = INX_CMPI4 Then Begin CB($0F); CB($9F); CB($C2); CB($0F); CB($9C); CB($C1); End
        Else Begin CB($0F); CB($97); CB($C2); CB($0F); CB($92); CB($C1); End;
        CB($0F); CB($B6); CB($D2);       { movzx edx, dl }
        CB($0F); CB($B6); CB($C9);       { movzx ecx, cl }
        AluRR(5, R_EDX, R_ECX);
        PushR(R_EDX);
      End;
    INX_CMPI8, INX_CMPU8, INX_CMPR8 :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        If Id = INX_CMPR8 Then
        Begin
          Fld8(R_ESP, 0); Fld8(R_ESP, 8);
          CB($DE); CB($D9); CB($DF); CB($E0);
          AddEsp(16); CB($9E);
          JccL(X_P, L3);
          JccL(X_B, L1);
          JccL(X_A, L2);
        End
        Else
        Begin
          PopR(R_EAX); PopR(R_EDX); PopR(R_ECX); PopR(R_EBX);
          AluRR(7, R_EBX, R_EDX);
          If Id = INX_CMPI8 Then Begin JccL(X_L, L1); JccL(X_G, L2); End
          Else Begin JccL(X_B, L1); JccL(X_A, L2); End;
          AluRR(7, R_ECX, R_EAX);
          JccL(X_B, L1); JccL(X_A, L2);
        End;
        LabDef(L3);
        PushImm(0);
        L3 := NewLabel;
        JmpL(L3);
        LabDef(L1); PushImm(-1); JmpL(L3);
        LabDef(L2); PushImm(1);
        LabDef(L3);
      End;
    INX_CALLFN : Begin PopR(R_EAX); PopR(R_ECX); PushR(R_EAX); CB($FF); CB($D1); PushR(R_EAX); End;
    INX_RETADDR : PushM(R_EBP, 4);
    INX_ISNAN :
      Begin
        Fld8(R_ESP, 0);
        CB($DD); CB($E8);                { fucomp st0 }
        CB($DF); CB($E0);
        AddEsp(8); CB($9E);
        SetCC(X_P, R_EAX);
        PushR(R_EAX);
      End;
    INX_FMOD : GenBin(BO_REM, OK_R8, 0);
    INX_SETHEAP :
      Begin
        PopR(R_ECX); PopR(R_EAX);
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HeapPtrB);
        CB($89); ModAbs(R_ECX, FX_BSS, 0, HeapEndB);
      End;
    INX_STARTADDR :
      Begin
        PopR(R_EAX);
        CB($8D); CB($04); CB($85); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB);  { lea eax, [StartB + eax*4] }
        PushR(R_EAX);
      End;
    INX_SCALER : GenScale10(True);
    INX_SCALEX : GenScale10(False);
    INX_COSWITCH :
      Begin
        { [esp] pile cible, [esp+4] adresse ou ranger ESP }
        PopR(R_EDX); PopR(R_EAX);
        L1 := NewLabel; L2 := NewLabel;
        CB($E8); LabRef(L1);                              { call L1 : adresse de reprise }
        JmpL(L2);
        LabDef(L1);
        PushR(R_EBP); PushR(R_EBX); PushR(R_ESI); PushR(R_EDI);
        CB($FF); ModAbs(6, FX_BSS, 0, HandlerTopB);       { push [HandlerTop] }
        MovMR(R_EAX, 0, R_ESP);                           { mov [eax], esp }
        CB($89); CB($D4);                                 { mov esp, edx }
        CB($8F); ModAbs(0, FX_BSS, 0, HandlerTopB);       { pop [HandlerTop] }
        PopR(R_EDI); PopR(R_ESI); PopR(R_EBX); PopR(R_EBP);
        CB($C3);
        LabDef(L2);
      End;
    INX_HALT : ;
    INX_SYSCALL :
      Begin
        { Linux : [esp] edx, [esp+4] ecx, [esp+8] ebx, [esp+12] eax }
        PopR(R_EDX); PopR(R_ECX); PopR(R_EBX); PopR(R_EAX);
        CB($CD); CB($80);
        PushR(R_EAX);
      End;
  End;
End;

{ ---------------- traduction d'une fonction ---------------- }

Procedure LineAdd(Ln, FileNo : LongInt);
Begin
  If LnCnt + 3 > LnCap Then Grow(Pointer(LnTab), LnCap, LnCnt + 3, 4);
  LnTab^[LnCnt] := CodeB.Len;
  LnTab^[LnCnt + 1] := Ln;
  LnTab^[LnCnt + 2] := FileNo;
  Inc(LnCnt, 3);
End;

Procedure GenIR(Var I : TIR);
Var N, K, F, Sz : LongInt;
Begin
  Case I.Op Of
    IR_NOP : ;
    IR_LINE : LineAdd(I.A, I.B);
    IR_LABEL : LabDef(I.A);
    IR_JMP : JmpL(I.A);
    IR_JT : Begin PopR(R_EAX); TestRR(R_EAX, R_EAX); JccL(X_NE, I.A); End;
    IR_JF : Begin PopR(R_EAX); TestRR(R_EAX, R_EAX); JccL(X_E, I.A); End;
    IR_JCMP : CmpJump(I.B, I.C, I.A, I.D);
    IR_PUSHI : PushImm(I.A);
    IR_PUSHL, IR_PUSHR : Begin PushImm(I.B); PushImm(I.A); End;
    IR_PUSHDATA : PushFix(FX_DATA, 0, I.A);
    IR_PUSHBSS : PushFix(FX_BSS, 0, I.A);
    IR_PUSHFN : PushFix(FX_FUNC, I.A, 0);
    IR_LDLOC : LoadMem(R_EBP, I.A, I.B, I.C);
    IR_STLOC : StoreMem(R_EBP, I.A, I.B, I.C);
    IR_LDLOCA : Begin LeaR(R_EAX, R_EBP, I.A); PushR(R_EAX); End;
    IR_LDIND :
      Begin
        If I.B = M_ST Then
        Begin
          PopR(R_EDX);
          LoadMem(R_EDX, I.A, I.B, I.C);
        End
        Else Begin PopR(R_ECX); LoadMem(R_ECX, I.A, I.B, I.C); End;
      End;
    IR_STIND :
      Begin
        Sz := 4;
        Case I.B Of
          M_I8, M_R8 : Sz := 8;
          M_R4 : Sz := 8;
          M_ST : Sz := Round4(I.C);
        End;
        MovRM(R_EBX, R_ESP, Sz);
        StoreMem(R_EBX, I.A, I.B, I.C);
        AddEsp(4);
      End;
    IR_LDBSS :
      Begin
        MovRIFix(R_EBX, FX_BSS, 0, I.A);
        LoadMem(R_EBX, 0, I.B, I.C);
      End;
    IR_STBSS :
      Begin
        MovRIFix(R_EBX, FX_BSS, 0, I.A);
        StoreMem(R_EBX, 0, I.B, I.C);
      End;
    IR_ADDI : If I.A <> 0 Then AluMI(0, R_ESP, 0, I.A);
    IR_DUP :
      If I.A = 4 Then PushM(R_ESP, 0)
      Else If I.A = 8 Then Begin PushM(R_ESP, 4); PushM(R_ESP, 4); End
      Else
      Begin
        MovRR(R_EDX, R_ESP);
        SubEsp(I.A);
        CopyBlock(R_ESP, 0, R_EDX, 0, I.A);
      End;
    IR_POP : AddEsp(I.A);
    IR_SWAP : Begin PopR(R_EAX); PopR(R_ECX); PushR(R_EAX); PushR(R_ECX); End;
    IR_BIN : GenBin(I.A, I.B, I.C);
    IR_UN : GenUn(I.A, I.B, I.C);
    IR_CMP : CmpValue(I.A, I.B);
    IR_CONV : GenConvX(I.A, I.B, I.C);
    IR_BOOLNOT : AluMI(6, R_ESP, 0, 1);
    IR_CALL : Begin CallFn(I.A); PushResult(I.B); End;
    IR_CALLP : Begin PopR(R_EAX); CB($FF); CB($D0); PushResult(I.A); End;
    IR_RET :
      Begin
        Case I.B Of
          VK_I4 : MovRM(R_EAX, R_EBP, I.C);
          VK_I8, VK_R8 : Begin MovRM(R_EAX, R_EBP, I.C); MovRM(R_EDX, R_EBP, I.C + 4); End;
        End;
        MovRR(R_ESP, R_EBP);
        PopR(R_EBP);
        If I.A = 0 Then CB($C3) Else Begin CB($C2); CW(I.A); End;
      End;
    IR_NULLCHK : Begin MovRM(R_EAX, R_ESP, 0); NullChkR(R_EAX); End;
    IR_INTR : GenIntr(I.A);
    IR_TRYENTER :
      Begin
        CB($A1); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HandlerTopB);    { mov eax, [HandlerTop] }
        MovMR(R_EBP, I.A, R_EAX);
        OpM($C7, 0, R_EBP, I.A + 4); LabAbs(I.B);
        MovMR(R_EBP, I.A + 8, R_EBP);
        MovMR(R_EBP, I.A + 12, R_ESP);
        LeaR(R_EAX, R_EBP, I.A);
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HandlerTopB);    { mov [HandlerTop], eax }
      End;
    IR_TRYLEAVE :
      Begin
        MovRM(R_EAX, R_EBP, I.A);
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HandlerTopB);
      End;
    IR_CATCH : Begin CB($FF); ModAbs(6, FX_BSS, 0, ExcVarB); End;
    IR_CALLFIN : Begin CB($E8); LabRef(I.A); End;
    IR_RETFIN : CB($C3);
    IR_CALLIMP :
      Begin
        N := I.B;
        For K := 0 To N - 1 Do PushM(R_ESP, 8 * K);
        CB($FF); ModAbs(2, FX_IMP, I.A, 0);
        If I.C = 1 Then AddEsp(4 * N) Else AddEsp(8 * N);
        PushResult(I.D);
      End;
    IR_ENTRYOS :
      Begin
        CB($FC);                                  { cld }
        CB($DB); CB($E3);                         { fninit }
        PushImm($027F);
        OpM($D9, 5, R_ESP, 0);                    { fldcw [esp] }
        AddEsp(4);
        If Opt.Platform = PL_OS2 Then
        Begin
          { OS/2 : [ebp+8] module, [ebp+16] environnement, [ebp+20] ligne de commande }
          MovRM(R_EAX, R_EBP, 20); CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB);
          MovRM(R_EAX, R_EBP, 16); CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB + 4);
          MovRM(R_EAX, R_EBP, 8); CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB + 8);
        End;
        If Opt.Platform = PL_LINUX Then
        Begin
          { Linux : [ebp+4] argc, puis argv[], 0, envp[] }
          LeaR(R_EAX, R_EBP, 4); CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB);
        End;
        LeaR(R_EAX, R_EBP, 0);
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(StartB + 12);       { haut de la pile }
      End;
    IR_MEMZERO :
      Begin
        PopR(R_EDI);
        OpRR($31, R_EAX, R_EAX);
        MovRI(R_ECX, I.A);
        CB($F3); CB($AA);
      End;
  Else
    Fatal('IR non traduite : ' + IStr(I.Op));
  End;
End;

{ ---------------- routines d'execution ---------------- }

Procedure GenRt(Id : LongInt);
Var L1, L2, L3 : LongInt;
Begin
  Case Id Of
    RT_ALLOC :
      Begin
        { ECX = taille -> EAX = bloc a zero }
        L1 := NewLabel; L2 := NewLabel;
        LabDef(L2);
        AluRI(0, R_ECX, 7); AluRI(4, R_ECX, -8);
        CB($A1); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HeapPtrB);
        LeaR(R_EDX, R_EAX, 0); AluRR(0, R_EDX, R_ECX);
        CB($3B); ModAbs(R_EDX, FX_BSS, 0, HeapEndB);       { cmp edx, [HeapEnd] }
        JccL(X_A, L1);
        CB($89); ModAbs(R_EDX, FX_BSS, 0, HeapPtrB);       { mov [HeapPtr], edx }
        CB($C3);
        LabDef(L1);
        PushR(R_ECX);
        PushR(R_ECX);
        CallLib('MoreHeap');
        PopR(R_ECX);
        JmpL(L2);
      End;
    RT_THROW :
      Begin
        { EAX = exception }
        L1 := NewLabel;
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(ExcVarB);
        CB($8B); ModAbs(R_ECX, FX_BSS, 0, HandlerTopB);
        TestRR(R_ECX, R_ECX);
        JccL(X_E, L1);
        MovRM(R_EAX, R_ECX, 0);
        CB($A3); AddFix(False, CodeB.Len, FX_BSS, 0); CD(HandlerTopB);
        MovRM(R_EBP, R_ECX, 8);
        MovRM(R_ESP, R_ECX, 12);
        OpM($FF, 4, R_ECX, 4);                    { jmp [ecx+4] }
        LabDef(L1);
        CB($FF); ModAbs(6, FX_BSS, 0, ExcVarB);   { push [ExcVar] }
        CallLib('Unhandled');
        CB($C3);
      End;
    RT_IFLOOKUP :
      Begin
        { [esp+4] objet, [esp+8] interface -> EAX table }
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        MovRM(R_EAX, R_ESP, 4);
        MovRM(R_EAX, R_EAX, 0);
        MovRM(R_EAX, R_EAX, 0);
        MovRM(R_EAX, R_EAX, 16);
        MovRM(R_EDX, R_ESP, 8);
        TestRR(R_EAX, R_EAX);
        JccL(X_E, L2);
        LabDef(L1);
        MovRM(R_ECX, R_EAX, 0);
        TestRR(R_ECX, R_ECX);
        JccL(X_E, L2);
        AluRR(7, R_ECX, R_EDX);
        JccL(X_E, L3);
        AluRI(0, R_EAX, 8);
        JmpL(L1);
        LabDef(L3);
        MovRM(R_EAX, R_EAX, 4);
        CB($C2); CW(8);
        LabDef(L2);
        CallLib('ThrowCast');
      End;
    RT_LMUL, RT_LMULOVF :
      Begin
        { [esp+4] b (8), [esp+12] a (8) -> EDX:EAX ; ret 16 }
        If Id = RT_LMULOVF Then
        Begin
          { par le double : debordement si hors de [-2^63, 2^63[ }
          L1 := NewLabel; L2 := NewLabel;
          FpuM($DF, 5, R_ESP, 4);
          FpuM($DF, 5, R_ESP, 12);
          CB($DE); CB($C9);                 { fmulp }
          PushImm(LongInt($5F000000));
          FpuM($D8, 2, R_ESP, 0);           { fcom dword [esp] }
          CB($DF); CB($E0); CB($9E);
          PopR(R_EAX);
          JccL(X_AE, L1);
          PushImm(LongInt($DF000000));
          FpuM($D8, 2, R_ESP, 0);
          CB($DF); CB($E0); CB($9E);
          PopR(R_EAX);
          JccL(X_B, L1);
          CB($DD); CB($D8);                 { fstp st0 }
          JmpL(L2);
          LabDef(L1);
          CB($DD); CB($D8);
          CallLib('ThrowOverflow');
          LabDef(L2);
        End;
        MovRM(R_EAX, R_ESP, 4);              { b.lo }
        OpM($F7, 4, R_ESP, 12);              { mul a.lo -> edx:eax }
        MovRR(R_ECX, R_EDX);
        MovRR(R_EBX, R_EAX);
        MovRM(R_EAX, R_ESP, 4);
        Op2M($AF, R_EAX, R_ESP, 16);         { imul eax, a.hi }
        AluRR(0, R_ECX, R_EAX);
        MovRM(R_EAX, R_ESP, 8);
        Op2M($AF, R_EAX, R_ESP, 12);         { imul eax(b.hi), a.lo }
        AluRR(0, R_ECX, R_EAX);
        MovRR(R_EDX, R_ECX);
        MovRR(R_EAX, R_EBX);
        CB($C2); CW(16);
      End;
    RT_LDIV, RT_LREM, RT_ULDIV, RT_ULREM :
      Begin
        { division longue par decalages (non signee), signes traites a part }
        { [esp+4] b, [esp+12] a }
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        PushR(R_EBP); MovRR(R_EBP, R_ESP);
        { [ebp+8] b, [ebp+16] a }
        MovRM(R_EAX, R_EBP, 8); AluRM(1, R_EAX, R_EBP, 12);
        TestRR(R_EAX, R_EAX);
        ThrowIfNot(X_NE, 'ThrowDivZero');
        OpRR($31, R_ESI, R_ESI);             { esi : signe du resultat }
        MovRM(R_EAX, R_EBP, 16); MovRM(R_EDX, R_EBP, 20);   { a }
        MovRM(R_EBX, R_EBP, 8); MovRM(R_ECX, R_EBP, 12);    { b }
        If (Id = RT_LDIV) Or (Id = RT_LREM) Then
        Begin
          TestRR(R_EDX, R_EDX);
          CB($79); CB(10);                   { jns +10 }
          CB($F7); CB($D8);                  { neg eax }
          CB($83); CB($D2); CB(0);           { adc edx, 0 }
          CB($F7); CB($DA);                  { neg edx }
          CB($83); CB($F6); CB(1);           { xor esi, 1 }
          TestRR(R_ECX, R_ECX);
          If Id = RT_LDIV Then
          Begin
            CB($79); CB(10);
            CB($F7); CB($DB);                { neg ebx }
            CB($83); CB($D1); CB(0);         { adc ecx, 0 }
            CB($F7); CB($D9);                { neg ecx }
            CB($83); CB($F6); CB(1);
          End
          Else
          Begin
            CB($79); CB(7);
            CB($F7); CB($DB);
            CB($83); CB($D1); CB(0);
            CB($F7); CB($D9);
          End;
        End;
        { EDX:EAX / ECX:EBX -> quotient EDX:EAX, reste dans EDI:ECX (par 64 iterations) }
        PushR(R_ECX); PushR(R_EBX);          { diviseur [ebp-8] lo, [ebp-4] hi }
        OpRR($31, R_EDI, R_EDI);             { reste hi }
        OpRR($31, R_EBX, R_EBX);             { reste lo }
        MovRI(R_ECX, 64);
        LabDef(L1);
        { decalage du dividende et du reste }
        CB($D1); CB($E0);                    { shl eax, 1 }
        CB($D1); CB($D2);                    { rcl edx, 1 }
        CB($D1); CB($D3);                    { rcl ebx, 1 }
        CB($D1); CB($D7);                    { rcl edi, 1 }
        { reste >= diviseur ? }
        AluRM(7, R_EDI, R_EBP, -4);
        L2 := NewLabel;
        JccL(X_B, L2);
        L3 := NewLabel;
        JccL(X_A, L3);
        AluRM(7, R_EBX, R_EBP, -8);
        JccL(X_B, L2);
        LabDef(L3);
        AluRM(5, R_EBX, R_EBP, -8);
        AluRM(3, R_EDI, R_EBP, -4);
        CB($0C); CB(1);                      { or al, 1 }
        LabDef(L2);
        CB($49);                             { dec ecx }
        JccL(X_NE, L1);
        If (Id = RT_LREM) Or (Id = RT_ULREM) Then
        Begin
          MovRR(R_EAX, R_EBX); MovRR(R_EDX, R_EDI);
        End;
        If (Id = RT_LDIV) Or (Id = RT_LREM) Then
        Begin
          TestRR(R_ESI, R_ESI);
          CB($74); CB(7);
          CB($F7); CB($D8);
          CB($83); CB($D2); CB(0);
          CB($F7); CB($DA);
        End;
        MovRR(R_ESP, R_EBP); PopR(R_EBP);
        CB($C2); CW(16);
      End;
    RT_D2L, RT_D2UL :
      Begin
        { double en [esp+4] -> EDX:EAX tronque }
        SubEsp(12);
        { [esp] cw, [esp+4] entier, [esp+16] double }
        OpM($D9, 7, R_ESP, 0);
        MovRM(R_EAX, R_ESP, 0);
        CB($0D); CD($0C00);                  { or eax, 0C00h }
        MovMR(R_ESP, 2, R_EAX);
        OpM($D9, 5, R_ESP, 2);
        Fld8(R_ESP, 16);
        If Id = RT_D2UL Then
        Begin
          L1 := NewLabel; L2 := NewLabel;
          PushImm(LongInt($5F000000));
          FpuM($D8, 2, R_ESP, 0);            { fcom 2^63 }
          CB($DF); CB($E0); CB($9E);
          JccL(X_B, L1);
          FpuM($D8, 4, R_ESP, 0);            { fsub 2^63 }
          PopR(R_EAX);
          FpuM($DF, 7, R_ESP, 4);
          OpM($81, 6, R_ESP, 8); CD(LongInt($80000000));   { xor hi, 80000000h }
          JmpL(L2);
          LabDef(L1);
          PopR(R_EAX);
          FpuM($DF, 7, R_ESP, 4);
          LabDef(L2);
        End
        Else FpuM($DF, 7, R_ESP, 4);         { fistp qword [esp+4] }
        OpM($D9, 5, R_ESP, 0);
        MovRM(R_EAX, R_ESP, 4);
        MovRM(R_EDX, R_ESP, 8);
        AddEsp(12);
        CB($C3);
      End;
  End;
End;

{ ---------------- liste (/listing, /asm) ---------------- }

Var
  ListB : TBuf;
  ListOn : Boolean;

Procedure ListStr(Const S : String);
Begin
  BufStr(ListB, S);
  BufB(ListB, 13); BufB(ListB, 10);
End;

Function IRText(Var I : TIR) : String;
Var S : String;
Begin
  If (I.Op >= 0) And (I.Op <= 64) Then S := IR_NAMES[I.Op] Else S := '?';
  While Length(S) < 10 Do S := S + ' ';
  Case I.Op Of
    IR_LABEL : S := 'L' + IStr(I.A) + ':';
    IR_JMP, IR_JT, IR_JF, IR_CALLFIN : S := S + 'L' + IStr(I.A);
    IR_JCMP : S := S + 'L' + IStr(I.A) + ', cc' + IStr(I.B) + ', k' + IStr(I.C);
    IR_CALL : S := S + Fn^[I.A]^.Name;
    IR_PUSHFN : S := S + Fn^[I.A]^.Name;
    IR_CALLIMP : S := S + NameOf(ImpName^[I.A]);
    IR_LDLOC, IR_STLOC, IR_LDLOCA : If I.A < 0 Then S := S + '[ebp-' + IStr(-I.A) + ']' Else S := S + '[ebp+' + IStr(I.A) + ']';
  Else
    S := S + IStr(I.A) + ', ' + IStr(I.B) + ', ' + IStr(I.C);
  End;
  IRText := S;
End;

Procedure ListCode(From : LongInt; Const Txt : String);
Var S : String; I, N : LongInt;
Begin
  N := CodeB.Len - From;
  S := '  ' + HexStr8(From) + '  ';
  For I := 0 To N - 1 Do
  Begin
    If I >= 10 Then Begin S := S + '..'; Break; End;
    S := S + HexStrN(CodeB.P^[From + I], 2);
  End;
  While Length(S) < 36 Do S := S + ' ';
  ListStr(S + Txt);
End;

{ ==================================================================== }
{ Partie 10 bis - Generateur de code 8086 (cible DOS, MZ 16 bits)      }
{ ==================================================================== }
{ La meme IR que pour le 80386, traduite pour un 8086 en mode reel.    }
{ Modele de memoire (voir l'en-tete, section 8) :                      }
{  - une valeur de 32 bits de l'IR occupe deux mots sur la pile        }
{    (poids faible a l'adresse basse) ; un pointeur est un pointeur    }
{    long segment:deplacement range dans ces 32 bits (deplacement en   }
{    poids faible) ; null = 0000:0000, seul le segment est controle ;  }
{  - chaque fonction a son propre segment de code (debut aligne sur   }
{    16, IP = 0) ; tous les appels sont longs (CALL FAR, RETF n) ;     }
{  - DS designe toujours la zone a zero (variables statiques, au plus  }
{    64 Ko) : une statique est lue par [deplacement] sans correction ; }
{  - SS:BP les variables locales ; le cadre garde la disposition du    }
{    80386 : [BP] et [BP+2] ancien BP, [BP+4] retour long, [BP+8]      }
{    premier argument ;                                                }
{  - le tas est fait de paragraphes : un objet commence en seg:0000 et }
{    fait moins de 64 Ko (sinon OutOfMemoryException) ;                }
{  - les donnees constantes (chaines, tables de types) sont designees  }
{    par des pointeurs normalises (deplacement < 16) ;                 }
{  - resultat d'une fonction : DX:AX (32 bits), DX:CX:BX:AX (64 bits); }
{  - double : coprocesseur 8087 (ou mieux), instructions du 8087       }
{    seulement, precedees de WAIT ; le programme verifie au demarrage  }
{    la presence du coprocesseur s'il contient du calcul flottant.     }
{ AX, BX, CX, DX, SI, DI et ES sont libres entre deux instructions IR. }
{ ==================================================================== }

Const
  A_AX = 0; A_CX = 1; A_DX = 2; A_BX = 3; A_SP = 4; A_BP = 5; A_SI = 6; A_DI = 7;
  A_AH = 4;
  SG_ES = 0; SG_CS = 1; SG_SS = 2; SG_DS = 3;
  BA_SI = 4; BA_DI = 5; BA_BP = 6; BA_BX = 7; BA_ABS = 8;
  { corrections d'un seul mot : partie basse (deplacement) ou haute (segment) }
  FXW_LO = 32; FXW_HI = 64;
  STACK_MARGIN86 = 1024;

Var
  FpSWB, FpCW1B, FpCW2B, FpTmpB, CallScrB : LongInt;
  Fpu86 : Boolean;

Procedure BufPutW(Var B : TBuf; Ofs, V : LongInt);
Begin
  B.P^[Ofs] := V And $FF;
  B.P^[Ofs + 1] := (V Shr 8) And $FF;
End;

Function BufGetW(Var B : TBuf; Ofs : LongInt) : LongInt;
Begin
  BufGetW := B.P^[Ofs] Or (B.P^[Ofs + 1] Shl 8);
End;

{ ---------------- adressage 16 bits ---------------- }

Procedure SegPfx(Sg, Ba : LongInt);
Var Df : LongInt;
Begin
  If Ba = BA_BP Then Df := SG_SS Else Df := SG_DS;
  If Sg <> Df Then CB($26 + 8 * Sg);
End;

Procedure MRM(Reg, Ba, D : LongInt);
Begin
  If Ba = BA_ABS Then Begin CB((Reg Shl 3) Or 6); CW(D And $FFFF); End
  Else If (D = 0) And (Ba <> BA_BP) Then CB((Reg Shl 3) Or Ba)
  Else If (D >= -128) And (D <= 127) Then Begin CB($40 Or (Reg Shl 3) Or Ba); CB(D And $FF); End
  Else Begin CB($80 Or (Reg Shl 3) Or Ba); CW(D And $FFFF); End;
End;

Procedure OpX(Opc, Reg, Sg, Ba, D : LongInt);
Begin
  SegPfx(Sg, Ba);
  CB(Opc);
  MRM(Reg, Ba, D);
End;

{ operande sur la pile d'evaluation (SI = SP) }
Procedure OpS(Opc, Reg, D : LongInt); Begin OpX(Opc, Reg, SG_SS, BA_SI, D); End;
{ operande dans la zone a zero (DS:[deplacement]) }
Procedure OpZ(Opc, Reg, D : LongInt); Begin OpX(Opc, Reg, SG_DS, BA_ABS, D); End;

Procedure RR(Opc, Dst, Src : LongInt);
Begin
  CB(Opc);
  CB($C0 Or (Src Shl 3) Or Dst);
End;

Procedure Mov16(D, S : LongInt); Begin If D <> S Then RR($89, D, S); End;
{ ALU : 0 ADD 1 OR 2 ADC 3 SBB 4 AND 5 SUB 6 XOR 7 CMP }
Procedure Alu16(N, D, S : LongInt); Begin RR(N * 8 + 1, D, S); End;
Procedure Xor0(R : LongInt); Begin RR($31, R, R); End;
Procedure Test16(A, B : LongInt); Begin RR($85, A, B); End;

Procedure AluI16(N, R, V : LongInt);
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  If (V >= -128) And (V <= 127) Then Begin CB($83); CB($C0 Or (N Shl 3) Or R); CB(V And $FF); End
  Else Begin CB($81); CB($C0 Or (N Shl 3) Or R); CW(V And $FFFF); End;
End;

Procedure AluMI16(N, Sg, Ba, D, V : LongInt);
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  If (V >= -128) And (V <= 127) Then Begin OpX($83, N, Sg, Ba, D); CB(V And $FF); End
  Else Begin OpX($81, N, Sg, Ba, D); CW(V And $FFFF); End;
End;

Procedure MovI16(R, V : LongInt); Begin CB($B8 + R); CW(V And $FFFF); End;
Procedure Psh(R : LongInt); Begin CB($50 + R); End;
Procedure Pp(R : LongInt); Begin CB($58 + R); End;
Procedure PshM(Sg, Ba, D : LongInt); Begin OpX($FF, 6, Sg, Ba, D); End;
Procedure PpM(Sg, Ba, D : LongInt); Begin OpX($8F, 0, Sg, Ba, D); End;
Procedure SpSi; Begin CB($89); CB($E6); End;
Procedure SpDi; Begin CB($89); CB($E7); End;
Procedure AddSp(N : LongInt); Begin If N <> 0 Then AluI16(0, A_SP, N); End;
Procedure SubSp(N : LongInt); Begin If N <> 0 Then AluI16(5, A_SP, N); End;
{ lea sp, [si+N] : ne change pas les indicateurs }
Procedure LeaSpSi(N : LongInt); Begin CB($8D); MRM(A_SP, BA_SI, N); End;
Procedure Lea16(R, Ba, D : LongInt);
Begin
  If Ba = BA_ABS Then MovI16(R, D)
  Else Begin CB($8D); MRM(R, Ba, D); End;
End;
{ mov ax, registre de segment }
Procedure MovRSeg(R, S : LongInt); Begin CB($8C); CB($C0 Or (S Shl 3) Or R); End;
Procedure MovSegR(S, R : LongInt); Begin CB($8E); CB($C0 Or (S Shl 3) Or R); End;
Procedure Push32(Lo, Hi : LongInt); Begin Psh(Hi); Psh(Lo); End;
Procedure Pop32(Lo, Hi : LongInt); Begin Pp(Lo); Pp(Hi); End;
Procedure Shl1(R : LongInt); Begin CB($D1); CB($E0 + R); End;
{ rol r,1 ; sbb r,r : extension du signe de r dans r }
Procedure SignW(R : LongInt); Begin CB($D1); CB($C0 + R); RR($19, R, R); End;
{ neg (hi:lo) }
Procedure Neg32(Lo, Hi : LongInt);
Begin
  CB($F7); CB($D8 + Hi);
  CB($F7); CB($D8 + Lo);
  AluI16(3, Hi, 0);
End;

Procedure PushI32(V : LongInt);
Var Lo, Hi : LongInt;
Begin
  Lo := V And $FFFF;
  Hi := (V Shr 16) And $FFFF;
  MovI16(A_AX, Hi);
  Psh(A_AX);
  If Lo <> Hi Then MovI16(A_AX, Lo);
  Psh(A_AX);
End;

{ ---------------- coprocesseur (8087 : WAIT avant chaque instruction) ---------------- }

Procedure FOpM(Opc, N, Sg, Ba, D : LongInt);
Begin
  Fpu86 := True;
  CB($9B);
  OpX(Opc, N, Sg, Ba, D);
End;

Procedure FOpR(B1, B2 : LongInt);
Begin
  Fpu86 := True;
  CB($9B); CB(B1); CB(B2);
End;

Procedure FWt; Begin CB($9B); End;

{ mot d'etat -> indicateurs (C0 -> CF, C2 -> PF, C3 -> ZF) ; AX modifie }
Procedure FStsw;
Begin
  FOpM($DD, 7, SG_DS, BA_ABS, FpSWB);
  FWt;
End;

Procedure FSahf;
Begin
  OpZ($8A, A_AH, FpSWB + 1);
  CB($9E);
End;

{ ---------------- corrections, appels ---------------- }

Procedure FixW(Kind, Target : LongInt);
Begin
  AddFix(False, CodeB.Len, Kind, Target);
  CW(0);
End;

{ empile un pointeur long corrige a l'edition des liens }
Procedure PushFar(Kind, Target : LongInt);
Begin
  CB($B8 + A_AX); FixW(FXW_HI + Kind, Target); Psh(A_AX);
  CB($B8 + A_AX); FixW(FXW_LO + Kind, Target); Psh(A_AX);
End;

{ es:[bx] = table virtuelle du type T }
Procedure CallFar(F : LongInt);
Begin
  CB($9A);
  AddFix(False, CodeB.Len, FX_FUNC, F);
  CD(0);
End;

Procedure CallRt86(Id : LongInt); Begin CallFar(RtFunc(Id)); End;
Procedure CallLib86(Const Nm : String); Begin CallFar(RtLibFn(Nm)); End;

Procedure ThrowIfNot86(CC : LongInt; Const Nm : String);
Begin
  CB($70 + CC); CB(5);
  CallLib86(Nm);
End;

{ pointeur nul : seul le segment est examine }
Procedure NullChkSeg(R : LongInt);
Begin
  Test16(R, R);
  ThrowIfNot86(X_NE, 'ThrowNull');
End;

Procedure NullChkES;
Begin
  MovRSeg(A_AX, SG_ES);
  NullChkSeg(A_AX);
End;

Procedure PushResult86(VK : LongInt);
Begin
  Case VK Of
    VK_I4 : Push32(A_AX, A_DX);
    VK_I8, VK_R8 : Begin Psh(A_DX); Psh(A_CX); Psh(A_BX); Psh(A_AX); End;
  End;
End;

{ ---------------- etiquettes (deplacements de 16 bits) ---------------- }

Procedure JPatAdd(P, L : LongInt);
Begin
  If JPatCnt + 2 > JPatCap Then Grow(Pointer(JPat), JPatCap, JPatCnt + 2, 4);
  JPat^[JPatCnt] := P;
  JPat^[JPatCnt + 1] := L;
  Inc(JPatCnt, 2);
End;

Procedure LabRef16(L : LongInt); Begin JPatAdd(CodeB.Len Or $20000000, L); CW(0); End;
{ deplacement de l'etiquette depuis le debut de la fonction (IP) }
Procedure LabOfs16(L : LongInt); Begin JPatAdd(CodeB.Len Or $40000000, L); CW(0); End;
Procedure Jmp86(L : LongInt); Begin CB($E9); LabRef16(L); End;
Procedure Jcc86(CC, L : LongInt); Begin CB($70 + (CC Xor 1)); CB(3); Jmp86(L); End;

Procedure ResolveLabels86;
Var I, P, L, Q : LongInt;
Begin
  I := 0;
  While I < JPatCnt Do
  Begin
    P := JPat^[I]; L := JPat^[I + 1];
    Q := P And $0FFFFFFF;
    If (L >= LabCap) Or (LabPos^[L] < 0) Then
      Fatal('etiquette ' + IStr(L) + ' non definie dans ' + Fn^[CurFn]^.Name);
    If P And $40000000 <> 0 Then BufPutW(CodeB, Q, LabPos^[L] - CurFnStart)
    Else BufPutW(CodeB, Q, LabPos^[L] - (Q + 2));
    Inc(I, 2);
  End;
  JPatCnt := 0;
End;

{ ---------------- copies, chargements, rangements ---------------- }

Function SegOfBase(Ba : LongInt) : LongInt;
Begin
  If Ba = BA_BP Then SegOfBase := SG_SS Else SegOfBase := SG_DS;
End;

{ copie N octets de Ss:[Sb+Sd] vers Ds_:[Db+Dd] (AX, CX, DX, SI, DI modifies) }
Procedure Copy86(SSg, SBa, SD, DSg, DBa, DD, N : LongInt);
Var I : LongInt;
Begin
  If N <= 64 Then
  Begin
    I := 0;
    While I + 2 <= N Do
    Begin
      OpX($8B, A_AX, SSg, SBa, SD + I);
      OpX($89, A_AX, DSg, DBa, DD + I);
      Inc(I, 2);
    End;
    If I < N Then
    Begin
      OpX($8A, A_AX, SSg, SBa, SD + I);
      OpX($88, A_AX, DSg, DBa, DD + I);
    End;
    Exit;
  End;
  Lea16(A_DI, DBa, DD);
  Lea16(A_SI, SBa, SD);
  MovRSeg(A_AX, SSg);
  MovRSeg(A_DX, DSg);
  CB($1E);                         { push ds }
  MovSegR(SG_DS, A_AX);
  MovSegR(SG_ES, A_DX);
  MovI16(A_CX, N Shr 1);
  CB($F3); CB($A5);                { rep movsw }
  If N And 1 <> 0 Then CB($A4);
  CB($1F);                         { pop ds }
End;

Function Round4_86(N : LongInt) : LongInt;
Begin
  Round4_86 := (N + 3) And Not 3;
End;

{ empile la valeur de Sg:[Ba+D] }
Procedure LoadMem86(Sg, Ba, D, Mem, Size : LongInt);
Begin
  Case Mem Of
    M_I1 : Begin OpX($8A, A_AX, Sg, Ba, D); CB($98); CB($99); Push32(A_AX, A_DX); End;
    M_U1 : Begin OpX($8A, A_AX, Sg, Ba, D); CB($30); CB($E4); Xor0(A_DX); Push32(A_AX, A_DX); End;
    M_I2 : Begin OpX($8B, A_AX, Sg, Ba, D); CB($99); Push32(A_AX, A_DX); End;
    M_U2 : Begin OpX($8B, A_AX, Sg, Ba, D); Xor0(A_DX); Push32(A_AX, A_DX); End;
    M_I8, M_R8 :
      Begin
        PshM(Sg, Ba, D + 6); PshM(Sg, Ba, D + 4);
        PshM(Sg, Ba, D + 2); PshM(Sg, Ba, D);
      End;
    M_R4 :
      Begin
        FOpM($D9, 0, Sg, Ba, D);
        SubSp(8);
        SpDi;
        FOpM($DD, 3, SG_SS, BA_DI, 0);
        FWt;
      End;
    M_ST :
      Begin
        SubSp(Round4_86(Size));
        SpDi;
        Copy86(Sg, Ba, D, SG_SS, BA_DI, 0, Size);
      End;
  Else
    PshM(Sg, Ba, D + 2); PshM(Sg, Ba, D);
  End;
End;

{ depile une valeur vers Sg:[Ba+D] (Ba different de SI) }
Procedure StoreMem86(Sg, Ba, D, Mem, Size : LongInt);
Begin
  Case Mem Of
    M_I1, M_U1 : Begin Pop32(A_AX, A_DX); OpX($88, A_AX, Sg, Ba, D); End;
    M_I2, M_U2 : Begin Pop32(A_AX, A_DX); OpX($89, A_AX, Sg, Ba, D); End;
    M_I8, M_R8 :
      Begin
        PpM(Sg, Ba, D); PpM(Sg, Ba, D + 2);
        PpM(Sg, Ba, D + 4); PpM(Sg, Ba, D + 6);
      End;
    M_R4 :
      Begin
        SpSi;
        FOpM($DD, 0, SG_SS, BA_SI, 0);
        AddSp(8);
        FOpM($D9, 3, Sg, Ba, D);
        FWt;
      End;
    M_ST :
      Begin
        SpSi;
        Copy86(SG_SS, BA_SI, 0, Sg, Ba, D, Size);
        AddSp(Round4_86(Size));
      End;
  Else
    PpM(Sg, Ba, D); PpM(Sg, Ba, D + 2);
  End;
End;

{ ---------------- comparaisons ---------------- }

Procedure CmpJump86(CC, Kind, L, NanJump : LongInt);
Var Lend : LongInt; Sg : Boolean;
Begin
  Sg := (Kind = OK_I4) Or (Kind = OK_I8);
  Case Kind Of
    OK_I8, OK_U8 :
      Begin
        Pp(A_AX); Pp(A_BX); Pp(A_CX); Pp(A_DX);     { b }
        SpSi;                                       { a en ss:[si] }
        If (CC = CC_EQ) Or (CC = CC_NE) Then
        Begin
          OpS($33, A_AX, 0); OpS($33, A_BX, 2); OpS($33, A_CX, 4); OpS($33, A_DX, 6);
          Alu16(1, A_AX, A_BX); Alu16(1, A_AX, A_CX); Alu16(1, A_AX, A_DX);
          LeaSpSi(8);
          If CC = CC_EQ Then Jcc86(X_E, L) Else Jcc86(X_NE, L);
        End
        Else If (CC = CC_LT) Or (CC = CC_GE) Then
        Begin
          { a - b }
          OpS($29, A_AX, 0); OpS($19, A_BX, 2); OpS($19, A_CX, 4); OpS($19, A_DX, 6);
          LeaSpSi(8);
          If CC = CC_LT Then Begin If Sg Then Jcc86(X_L, L) Else Jcc86(X_B, L); End
          Else Begin If Sg Then Jcc86(X_GE, L) Else Jcc86(X_AE, L); End;
        End
        Else
        Begin
          { b - a }
          OpS($2B, A_AX, 0); OpS($1B, A_BX, 2); OpS($1B, A_CX, 4); OpS($1B, A_DX, 6);
          LeaSpSi(8);
          If CC = CC_GT Then Begin If Sg Then Jcc86(X_L, L) Else Jcc86(X_B, L); End
          Else Begin If Sg Then Jcc86(X_GE, L) Else Jcc86(X_AE, L); End;
        End;
      End;
    OK_R8 :
      Begin
        SpSi;
        FOpM($DD, 0, SG_SS, BA_SI, 0);       { b }
        FOpM($DD, 0, SG_SS, BA_SI, 8);       { a }
        FOpR($DE, $D9);                      { fcompp : a ? b }
        FStsw;
        AddSp(16);
        FSahf;
        Lend := NewLabel;
        If NanJump <> 0 Then Jcc86(X_P, L) Else Jcc86(X_P, Lend);
        Jcc86(XccOf(CC, False), L);
        LabDef(Lend);
      End;
  Else
    Pop32(A_CX, A_BX);       { b }
    Pop32(A_AX, A_DX);       { a }
    If (CC = CC_EQ) Or (CC = CC_NE) Then
    Begin
      Alu16(6, A_AX, A_CX); Alu16(6, A_DX, A_BX); Alu16(1, A_AX, A_DX);
      If CC = CC_EQ Then Jcc86(X_E, L) Else Jcc86(X_NE, L);
    End
    Else If (CC = CC_LT) Or (CC = CC_GE) Then
    Begin
      Alu16(5, A_AX, A_CX); Alu16(3, A_DX, A_BX);
      If CC = CC_LT Then Begin If Sg Then Jcc86(X_L, L) Else Jcc86(X_B, L); End
      Else Begin If Sg Then Jcc86(X_GE, L) Else Jcc86(X_AE, L); End;
    End
    Else
    Begin
      Alu16(5, A_CX, A_AX); Alu16(3, A_BX, A_DX);
      If CC = CC_GT Then Begin If Sg Then Jcc86(X_L, L) Else Jcc86(X_B, L); End
      Else Begin If Sg Then Jcc86(X_GE, L) Else Jcc86(X_AE, L); End;
    End;
  End;
End;

Procedure Push01(L1 : LongInt);
Var L2 : LongInt;
Begin
  L2 := NewLabel;
  MovI16(A_AX, 0); Psh(A_AX); Psh(A_AX);
  Jmp86(L2);
  LabDef(L1);
  MovI16(A_AX, 0); Psh(A_AX); MovI16(A_AX, 1); Psh(A_AX);
  LabDef(L2);
End;

Procedure CmpValue86(CC, Kind : LongInt);
Var L1 : LongInt;
Begin
  L1 := NewLabel;
  CmpJump86(CC, Kind, L1, Ord(CC = CC_NE));
  Push01(L1);
End;

{ ---------------- arithmetique ---------------- }

{ decalage de DX:AX de CX positions (0..31) }
Procedure Shift32(Op, Kind : LongInt);
Var L0, P : LongInt;
Begin
  AluI16(4, A_CX, 31);
  P := CodeB.Len;
  CB($E3); CB(0);                    { jcxz fin }
  L0 := CodeB.Len;
  If Op = BO_SHL Then Begin CB($D1); CB($E0); CB($D1); CB($D2); End      { shl ax,1 ; rcl dx,1 }
  Else If Kind = OK_I4 Then Begin CB($D1); CB($FA); CB($D1); CB($D8); End  { sar dx,1 ; rcr ax,1 }
  Else Begin CB($D1); CB($EA); CB($D1); CB($D8); End;                     { shr dx,1 ; rcr ax,1 }
  CB($E2); CB((L0 - (CodeB.Len + 1)) And $FF);   { loop }
  CodeB.P^[P + 1] := CodeB.Len - (P + 2);
End;

Procedure GenBin86(Op, Kind, Checked : LongInt);
Var L0, P : LongInt;
Begin
  Case Kind Of
    OK_I4, OK_U4 :
      Begin
        If (Op = BO_MUL) And (Checked <> 0) Then
        Begin
          If Kind = OK_I4 Then CallLib86('MulOvf4') Else CallLib86('MulOvfU4');
          Push32(A_AX, A_DX);
          Exit;
        End;
        Pop32(A_CX, A_BX);     { b }
        Pop32(A_AX, A_DX);     { a }
        Case Op Of
          BO_ADD, BO_SUB :
            Begin
              If Op = BO_ADD Then Begin Alu16(0, A_AX, A_CX); Alu16(2, A_DX, A_BX); End
              Else Begin Alu16(5, A_AX, A_CX); Alu16(3, A_DX, A_BX); End;
              If Checked <> 0 Then
                If Kind = OK_I4 Then ThrowIfNot86(X_NO, 'ThrowOverflow') Else ThrowIfNot86(X_AE, 'ThrowOverflow');
            End;
          BO_MUL :
            Begin
              Mov16(A_SI, A_AX);
              Mov16(A_AX, A_DX);
              CB($F7); CB($E1);           { mul cx : a.hi * b.lo }
              Mov16(A_DI, A_AX);
              Mov16(A_AX, A_SI);
              CB($F7); CB($E3);           { mul bx : a.lo * b.hi }
              Alu16(0, A_DI, A_AX);
              Mov16(A_AX, A_SI);
              CB($F7); CB($E1);           { mul cx : a.lo * b.lo }
              Alu16(0, A_DX, A_DI);
            End;
          BO_DIV, BO_REM :
            Begin
              If Kind = OK_I4 Then CallRt86(RT_SDIV32) Else CallRt86(RT_UDIV32);
              If Op = BO_REM Then Begin Mov16(A_AX, A_CX); Mov16(A_DX, A_BX); End;
            End;
          BO_AND : Begin Alu16(4, A_AX, A_CX); Alu16(4, A_DX, A_BX); End;
          BO_OR : Begin Alu16(1, A_AX, A_CX); Alu16(1, A_DX, A_BX); End;
          BO_XOR : Begin Alu16(6, A_AX, A_CX); Alu16(6, A_DX, A_BX); End;
          BO_SHL, BO_SHR : Shift32(Op, Kind);
        End;
        Push32(A_AX, A_DX);
      End;
    OK_I8, OK_U8 :
      Begin
        Case Op Of
          BO_ADD, BO_SUB, BO_AND, BO_OR, BO_XOR :
            Begin
              Pp(A_AX); Pp(A_BX); Pp(A_CX); Pp(A_DX);
              SpSi;
              Case Op Of
                BO_ADD : Begin OpS($01, A_AX, 0); OpS($11, A_BX, 2); OpS($11, A_CX, 4); OpS($11, A_DX, 6); End;
                BO_SUB : Begin OpS($29, A_AX, 0); OpS($19, A_BX, 2); OpS($19, A_CX, 4); OpS($19, A_DX, 6); End;
                BO_AND : Begin OpS($21, A_AX, 0); OpS($21, A_BX, 2); OpS($21, A_CX, 4); OpS($21, A_DX, 6); End;
                BO_OR : Begin OpS($09, A_AX, 0); OpS($09, A_BX, 2); OpS($09, A_CX, 4); OpS($09, A_DX, 6); End;
                BO_XOR : Begin OpS($31, A_AX, 0); OpS($31, A_BX, 2); OpS($31, A_CX, 4); OpS($31, A_DX, 6); End;
              End;
              If (Checked <> 0) And (Op In [BO_ADD, BO_SUB]) Then
                If Kind = OK_I8 Then ThrowIfNot86(X_NO, 'ThrowOverflow') Else ThrowIfNot86(X_AE, 'ThrowOverflow');
            End;
          BO_MUL, BO_DIV, BO_REM :
            Begin
              Case Op Of
                BO_MUL : If Checked <> 0 Then CallLib86('MulOvf8') Else CallRt86(RT_LMUL);
                BO_DIV : If Kind = OK_I8 Then CallLib86('Div8') Else CallLib86('UDiv8');
              Else If Kind = OK_I8 Then CallLib86('Rem8') Else CallLib86('URem8');
              End;
              PushResult86(VK_I8);
            End;
          BO_SHL, BO_SHR :
            Begin
              Pop32(A_CX, A_AX);
              AluI16(4, A_CX, 63);
              P := CodeB.Len;
              CB($E3); CB(0);                  { jcxz fin }
              SpSi;
              L0 := CodeB.Len;
              If Op = BO_SHL Then
              Begin
                OpS($D1, 4, 0); OpS($D1, 2, 2); OpS($D1, 2, 4); OpS($D1, 2, 6);
              End
              Else
              Begin
                If Kind = OK_I8 Then OpS($D1, 7, 6) Else OpS($D1, 5, 6);
                OpS($D1, 3, 4); OpS($D1, 3, 2); OpS($D1, 3, 0);
              End;
              CB($E2); CB((L0 - (CodeB.Len + 1)) And $FF);
              CodeB.P^[P + 1] := CodeB.Len - (P + 2);
            End;
        End;
      End;
    OK_R8 :
      Begin
        Case Op Of
          BO_ADD, BO_SUB, BO_MUL, BO_DIV :
            Begin
              SpSi;
              FOpM($DD, 0, SG_SS, BA_SI, 8);
              Case Op Of
                BO_ADD : FOpM($DC, 0, SG_SS, BA_SI, 0);
                BO_SUB : FOpM($DC, 4, SG_SS, BA_SI, 0);
                BO_MUL : FOpM($DC, 1, SG_SS, BA_SI, 0);
                BO_DIV : FOpM($DC, 6, SG_SS, BA_SI, 0);
              End;
              FOpM($DD, 3, SG_SS, BA_SI, 8);
              FWt;
              AddSp(8);
            End;
          BO_REM :
            Begin
              SpSi;
              FOpM($DD, 0, SG_SS, BA_SI, 0);
              FOpM($DD, 0, SG_SS, BA_SI, 8);
              L0 := CodeB.Len;
              FOpR($D9, $F8);                  { fprem }
              FStsw;
              FSahf;
              CB($7A); CB((L0 - (CodeB.Len + 1)) And $FF);   { jp }
              FOpR($DD, $D9);                  { fstp st1 }
              FOpM($DD, 3, SG_SS, BA_SI, 8);
              FWt;
              AddSp(8);
            End;
        End;
      End;
  End;
End;

Procedure GenUn86(Op, Kind, Checked : LongInt);
Begin
  Case Kind Of
    OK_I4, OK_U4 :
      If Op = UO_NEG Then
      Begin
        Pop32(A_AX, A_DX);
        If Checked <> 0 Then
        Begin
          AluI16(7, A_DX, $8000);
          CB($75); CB(9);                   { jne ok }
          Test16(A_AX, A_AX);               { 2 }
          ThrowIfNot86(X_NE, 'ThrowOverflow');   { 7 }
        End;
        Neg32(A_AX, A_DX);
        Push32(A_AX, A_DX);
      End
      Else
      Begin
        SpSi;
        OpS($F7, 2, 0); OpS($F7, 2, 2);
      End;
    OK_I8, OK_U8 :
      If Op = UO_NEG Then
      Begin
        SpSi;
        Xor0(A_AX); Xor0(A_BX); Xor0(A_CX); Xor0(A_DX);
        OpS($2B, A_AX, 0); OpS($1B, A_BX, 2); OpS($1B, A_CX, 4); OpS($1B, A_DX, 6);
        OpS($89, A_AX, 0); OpS($89, A_BX, 2); OpS($89, A_CX, 4); OpS($89, A_DX, 6);
      End
      Else
      Begin
        SpSi;
        OpS($F7, 2, 0); OpS($F7, 2, 2); OpS($F7, 2, 4); OpS($F7, 2, 6);
      End;
    OK_R8 :
      If Op = UO_NEG Then Begin SpSi; OpS($80, 6, 7); CB($80); End;
  End;
End;

{ ---------------- conversions ---------------- }

{ DX:AX ramene au type Dst }
Procedure Narrow86(Dst : LongInt; Checked, SrcSigned : Boolean);
Var Lo, Hi : LongInt;
Begin
  If Checked Then
  Begin
    Lo := 0; Hi := 0;
    Case Dst Of
      C_I1 : Begin Lo := -128; Hi := 127; End;
      C_U1 : Begin Lo := 0; Hi := 255; End;
      C_I2 : Begin Lo := -32768; Hi := 32767; End;
      C_U2 : Begin Lo := 0; Hi := 65535; End;
    End;
    If Dst In [C_I1, C_U1, C_I2, C_U2] Then
    Begin
      If SrcSigned Then
      Begin
        Mov16(A_CX, A_AX); Mov16(A_BX, A_DX);
        AluI16(5, A_CX, Lo And $FFFF); AluI16(3, A_BX, (Lo Shr 16) And $FFFF);
        ThrowIfNot86(X_GE, 'ThrowOverflow');
        MovI16(A_CX, Hi And $FFFF); MovI16(A_BX, 0);
        Alu16(5, A_CX, A_AX); Alu16(3, A_BX, A_DX);
        ThrowIfNot86(X_GE, 'ThrowOverflow');
      End
      Else
      Begin
        MovI16(A_CX, Hi And $FFFF); MovI16(A_BX, 0);
        Alu16(5, A_CX, A_AX); Alu16(3, A_BX, A_DX);
        ThrowIfNot86(X_AE, 'ThrowOverflow');
      End;
    End
    Else If ((Dst = C_U4) And SrcSigned) Or ((Dst = C_I4) And Not SrcSigned) Then
    Begin
      Test16(A_DX, A_DX); ThrowIfNot86(X_NS, 'ThrowOverflow');
    End;
  End;
  Case Dst Of
    C_I1 : Begin CB($98); CB($99); End;
    C_U1 : Begin CB($30); CB($E4); Xor0(A_DX); End;
    C_I2 : CB($99);
    C_U2 : Xor0(A_DX);
  End;
End;

Procedure FCmpConst(K, Fl : LongInt);
Begin
  { compare st0 a la constante (float) K, depile st0 ; indicateurs }
  PushI32(K);
  SpDi;
  FOpM($D8, 3, SG_SS, BA_DI, 0);       { fcomp dword }
  FStsw;
  AddSp(4);
  FSahf;
End;

{ double au sommet -> AX,BX,CX,DX (64 bits tronque), pile nettoyee }
Procedure R8ToI8_86(Dst : LongInt; Checked : Boolean);
Begin
  If Checked Then
  Begin
    SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0);
    If Dst = C_U8 Then FCmpConst(LongInt($5F800000), 0) Else FCmpConst(LongInt($5F000000), 0);
    ThrowIfNot86(X_B, 'ThrowOverflow');
    SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0);
    If Dst = C_U8 Then
    Begin
      FCmpConst(LongInt($BF800000), 0);
      ThrowIfNot86(X_A, 'ThrowOverflow');
    End
    Else
    Begin
      FCmpConst(LongInt($DF000000), 0);
      ThrowIfNot86(X_AE, 'ThrowOverflow');
    End;
  End;
  If Dst = C_U8 Then CallRt86(RT_D2UL) Else CallRt86(RT_D2L);
  AddSp(8);
End;

Procedure RoundR4_86;
Begin
  SpSi;
  FOpM($DD, 0, SG_SS, BA_SI, 0);
  FOpM($D9, 3, SG_SS, BA_SI, 0);
  FOpM($D9, 0, SG_SS, BA_SI, 0);
  FOpM($DD, 3, SG_SS, BA_SI, 0);
  FWt;
End;

Procedure GenConv86(Src, Dst, Checked : LongInt);
Var Ck : Boolean; L : LongInt;
Begin
  Ck := Checked <> 0;
  If Src = Dst Then Exit;
  If CIsR(Src) Then
  Begin
    If Dst = C_R4 Then Begin RoundR4_86; Exit; End;
    If Dst = C_R8 Then Exit;
    If CIs64(Dst) Then
    Begin
      R8ToI8_86(Dst, Ck);
      PushResult86(VK_I8);
      Exit;
    End;
    R8ToI8_86(C_I8, Ck);
    If Ck Then
    Begin
      If Dst In [C_U1, C_U2, C_U4] Then
      Begin
        Mov16(A_SI, A_CX); Alu16(1, A_SI, A_DX);
        ThrowIfNot86(X_E, 'ThrowOverflow');
      End
      Else
      Begin
        Mov16(A_SI, A_BX); SignW(A_SI);
        Alu16(7, A_CX, A_SI); ThrowIfNot86(X_E, 'ThrowOverflow');
        Alu16(7, A_DX, A_SI); ThrowIfNot86(X_E, 'ThrowOverflow');
      End;
    End;
    Mov16(A_DX, A_BX);
    Narrow86(Dst, Ck, Dst In [C_I1, C_I2, C_I4]);
    Push32(A_AX, A_DX);
    Exit;
  End;
  If CIsR(Dst) Then
  Begin
    If CIs64(Src) Then
    Begin
      SpSi;
      FOpM($DF, 5, SG_SS, BA_SI, 0);           { fild qword }
      If Src = C_U8 Then
      Begin
        L := NewLabel;
        OpS($F6, 0, 7); CB($80);              { test byte ss:[si+7], 80h }
        Jcc86(X_E, L);
        PushI32(LongInt($5F800000));
        SpDi;
        FOpM($D8, 0, SG_SS, BA_DI, 0);         { fadd dword }
        AddSp(4);
        LabDef(L);
      End;
      SpSi;
      FOpM($DD, 3, SG_SS, BA_SI, 0);
      FWt;
    End
    Else
    Begin
      If CIsSigned(Src) Then
      Begin
        SpSi;
        FOpM($DB, 0, SG_SS, BA_SI, 0);         { fild dword }
        SubSp(4);
      End
      Else
      Begin
        Pop32(A_AX, A_DX); Xor0(A_CX);
        Psh(A_CX); Psh(A_CX); Push32(A_AX, A_DX);
        SpSi;
        FOpM($DF, 5, SG_SS, BA_SI, 0);
      End;
      SpSi;
      FOpM($DD, 3, SG_SS, BA_SI, 0);
      FWt;
    End;
    If Dst = C_R4 Then RoundR4_86;
    Exit;
  End;
  If CIs64(Src) And CIs64(Dst) Then
  Begin
    If Ck Then
    Begin
      SpSi; OpS($F7, 0, 6); CW($8000);          { test word ss:[si+6], 8000h }
      ThrowIfNot86(X_E, 'ThrowOverflow');
    End;
    Exit;
  End;
  If CIs64(Src) Then
  Begin
    Pp(A_AX); Pp(A_DX); Pp(A_CX); Pp(A_BX);
    If Ck Then
    Begin
      If (Src = C_U8) Or (Dst In [C_U1, C_U2, C_U4]) Then
      Begin
        Alu16(1, A_CX, A_BX); ThrowIfNot86(X_E, 'ThrowOverflow');
        Narrow86(Dst, True, False);
      End
      Else
      Begin
        Mov16(A_SI, A_DX); SignW(A_SI);
        Alu16(7, A_CX, A_SI); ThrowIfNot86(X_E, 'ThrowOverflow');
        Alu16(7, A_BX, A_SI); ThrowIfNot86(X_E, 'ThrowOverflow');
        Narrow86(Dst, True, True);
      End;
    End
    Else Narrow86(Dst, False, True);
    Push32(A_AX, A_DX);
    Exit;
  End;
  If CIs64(Dst) Then
  Begin
    Pop32(A_AX, A_DX);
    If CIsSigned(Src) Then
    Begin
      If Ck And (Dst = C_U8) Then Begin Test16(A_DX, A_DX); ThrowIfNot86(X_NS, 'ThrowOverflow'); End;
      Mov16(A_CX, A_DX); SignW(A_CX);
    End
    Else Xor0(A_CX);
    Psh(A_CX); Psh(A_CX);
    Push32(A_AX, A_DX);
    Exit;
  End;
  Pop32(A_AX, A_DX);
  Narrow86(Dst, Ck, CIsSigned(Src));
  Push32(A_AX, A_DX);
End;

{ ---------------- fonctions intrinseques ---------------- }

{ arrondi du double au sommet selon le mode (0400h vers le bas, 0800h vers le haut, 0C00h vers zero) }
Procedure FpuRound86(Mode : LongInt);
Begin
  FOpM($D9, 7, SG_DS, BA_ABS, FpCW1B);         { fstcw }
  FWt;
  OpZ($8B, A_AX, FpCW1B);
  AluI16(4, A_AX, $F3FF);
  AluI16(1, A_AX, Mode);
  OpZ($89, A_AX, FpCW2B);
  FOpM($D9, 5, SG_DS, BA_ABS, FpCW2B);         { fldcw }
  SpSi;
  FOpM($DD, 0, SG_SS, BA_SI, 0);
  FOpR($D9, $FC);                              { frndint }
  FOpM($DD, 3, SG_SS, BA_SI, 0);
  FOpM($D9, 5, SG_DS, BA_ABS, FpCW1B);
  FWt;
End;

Procedure GenScale86(Round : Boolean);
Var L1, L2, L3 : LongInt;
Begin
  { [sp] = k, [sp+4] = v (double) ou m (long) ; le resultat prend la place de v }
  L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
  Pop32(A_CX, A_AX);
  FOpM($D9, 7, SG_DS, BA_ABS, FpCW1B);
  FWt;
  OpZ($C7, 0, FpCW2B); CW($037F);
  FOpM($D9, 5, SG_DS, BA_ABS, FpCW2B);
  Xor0(A_DX);
  Test16(A_CX, A_CX);
  Jcc86(X_NS, L1);
  CB($F7); CB($D9);                            { neg cx }
  CB($42);                                     { inc dx }
  LabDef(L1);
  FOpR($D9, $E8);                              { fld1 }
  OpZ($C7, 0, FpTmpB); CW(10);
  FOpM($DF, 0, SG_DS, BA_ABS, FpTmpB);         { fild word : 10 }
  LabDef(L2);
  Test16(A_CX, A_CX);
  Jcc86(X_E, L3);
  CB($F6); CB($C1); CB(1);                     { test cl, 1 }
  CB($74); CB(3);                              { jz +3 }
  FOpR($DC, $C9);                              { fmul st1, st0 }
  FOpR($D8, $C8);                              { fmul st0, st0 }
  CB($D1); CB($E9);                            { shr cx, 1 }
  Jmp86(L2);
  LabDef(L3);
  FOpR($DD, $D8);                              { fstp st0 }
  SpSi;
  If Round Then FOpM($DD, 0, SG_SS, BA_SI, 0) Else FOpM($DF, 5, SG_SS, BA_SI, 0);
  Test16(A_DX, A_DX);
  CB($74); CB(5);                              { jz +5 }
  FOpR($DE, $F1);                              { fdivrp }
  CB($EB); CB(3);
  FOpR($DE, $C9);                              { fmulp }
  If Round Then
  Begin
    FOpR($D9, $FC);
    FOpM($DF, 7, SG_SS, BA_SI, 0);             { fistp qword }
  End
  Else FOpM($DD, 3, SG_SS, BA_SI, 0);
  FOpM($D9, 5, SG_DS, BA_ABS, FpCW1B);
  FWt;
End;

{ resultat de comparaison -1 / 0 / 1 : saute en Lm (-1), Lp (1), sinon 0 }
Procedure Push3(Lm, Lp, Lz : LongInt);
Var Le : LongInt;
Begin
  Le := NewLabel;
  LabDef(Lz);
  MovI16(A_AX, 0); Psh(A_AX); Psh(A_AX);
  Jmp86(Le);
  LabDef(Lm);
  MovI16(A_AX, -1); Psh(A_AX); Psh(A_AX);
  Jmp86(Le);
  LabDef(Lp);
  MovI16(A_AX, 0); Psh(A_AX); MovI16(A_AX, 1); Psh(A_AX);
  LabDef(Le);
End;

Procedure GenIntr86(Id : LongInt);
Var L1, L2, L3, L0 : LongInt;
Begin
  Case Id Of
    INX_PEEK : Begin Pp(A_BX); CB($07); PshM(SG_ES, BA_BX, 2); PshM(SG_ES, BA_BX, 0); End;
    INX_POKE :
      Begin
        Pop32(A_AX, A_DX);
        Pp(A_BX); CB($07);                   { pop es }
        OpX($89, A_AX, SG_ES, BA_BX, 0);
        OpX($89, A_DX, SG_ES, BA_BX, 2);
      End;
    INX_PEEKW, INX_PEEKB :
      Begin
        Pp(A_BX); CB($07);
        If Id = INX_PEEKW Then OpX($8B, A_AX, SG_ES, BA_BX, 0)
        Else Begin OpX($8A, A_AX, SG_ES, BA_BX, 0); CB($30); CB($E4); End;
        Xor0(A_DX);
        Push32(A_AX, A_DX);
      End;
    INX_POKEW, INX_POKEB :
      Begin
        Pop32(A_AX, A_DX);
        Pp(A_BX); CB($07);
        If Id = INX_POKEW Then OpX($89, A_AX, SG_ES, BA_BX, 0)
        Else OpX($88, A_AX, SG_ES, BA_BX, 0);
      End;
    INX_MEMMOVE :
      Begin
        { (dst, src, n) : copie a l'envers si meme segment et dst > src }
        Pop32(A_CX, A_AX);
        Pop32(A_SI, A_DX);
        Pp(A_DI); CB($07);
        L1 := NewLabel; L2 := NewLabel;
        CB($1E);                                { push ds }
        MovRSeg(A_BX, SG_ES);
        Alu16(7, A_BX, A_DX);
        Jcc86(X_NE, L1);
        Alu16(7, A_DI, A_SI);
        Jcc86(X_BE, L1);
        MovSegR(SG_DS, A_DX);
        Alu16(0, A_SI, A_CX); CB($4E);          { add si, cx ; dec si }
        Alu16(0, A_DI, A_CX); CB($4F);
        CB($FD); CB($F3); CB($A4); CB($FC);     { std ; rep movsb ; cld }
        Jmp86(L2);
        LabDef(L1);
        MovSegR(SG_DS, A_DX);
        CB($F3); CB($A4);
        LabDef(L2);
        CB($1F);                                { pop ds }
      End;
    INX_MEMSET :
      Begin
        Pop32(A_CX, A_AX);
        Pop32(A_AX, A_DX);
        Pp(A_DI); CB($07);
        CB($F3); CB($AA);
      End;
    INX_ALLOC : Begin Pop32(A_AX, A_DX); CallRt86(RT_ALLOC); Push32(A_AX, A_DX); End;
    INX_THROWRAW : Begin Pop32(A_AX, A_DX); CallRt86(RT_THROW); End;
    INX_GETEBP : Begin CB($16); Psh(A_BP); End;
    INX_STARTUP, INX_STARTADDR :
      Begin
        Pop32(A_BX, A_DX);
        Shl1(A_BX); Shl1(A_BX);
        If Id = INX_STARTUP Then
        Begin
          OpX($FF, 6, SG_DS, BA_BX, StartB + 2);
          OpX($FF, 6, SG_DS, BA_BX, StartB);
        End
        Else
        Begin
          AluI16(0, A_BX, StartB);
          CB($1E); Psh(A_BX);                   { push ds ; push bx }
        End;
      End;
    15 : Begin SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0); FOpR($D9, $FA); FOpM($DD, 3, SG_SS, BA_SI, 0); FWt; End;
    16, 17 :
      Begin
        SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0);
        If Id = 16 Then FOpR($D9, $FE) Else FOpR($D9, $FF);       { 80387 }
        FOpM($DD, 3, SG_SS, BA_SI, 0); FWt;
      End;
    18 : Begin SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0); FOpR($D9, $F2); FOpR($DD, $D8); FOpM($DD, 3, SG_SS, BA_SI, 0); FWt; End;
    19 : Begin SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0); FOpR($D9, $E8); FOpR($D9, $F3); FOpM($DD, 3, SG_SS, BA_SI, 0); FWt; End;
    INX_ATAN2 :
      Begin
        SpSi; FOpM($DD, 0, SG_SS, BA_SI, 8); FOpM($DD, 0, SG_SS, BA_SI, 0);
        FOpR($D9, $F3); FOpM($DD, 3, SG_SS, BA_SI, 8); FWt; AddSp(8);
      End;
    21 :
      Begin
        SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0);
        FOpR($D9, $EA); FOpR($DE, $C9); FOpR($D9, $C0); FOpR($D9, $FC);
        FOpR($DC, $E9); FOpR($D9, $C9); FOpR($D9, $F0); FOpR($D9, $E8);
        FOpR($DE, $C1); FOpR($D9, $FD); FOpR($DD, $D9);
        FOpM($DD, 3, SG_SS, BA_SI, 0); FWt;
      End;
    22 :
      Begin
        SpSi; FOpR($D9, $ED); FOpM($DD, 0, SG_SS, BA_SI, 0); FOpR($D9, $F1);
        FOpM($DD, 3, SG_SS, BA_SI, 0); FWt;
      End;
    23 : FpuRound86($0400);
    24 : FpuRound86($0800);
    25 : Begin SpSi; FOpM($DD, 0, SG_SS, BA_SI, 0); FOpR($D9, $FC); FOpM($DD, 3, SG_SS, BA_SI, 0); FWt; End;
    26 : FpuRound86($0C00);
    INX_FABS : Begin SpSi; OpS($80, 4, 7); CB($7F); End;
    INX_HASH8 :
      Begin
        Pp(A_AX); Pp(A_BX); Pp(A_CX); Pp(A_DX);
        Alu16(6, A_AX, A_CX); Alu16(6, A_BX, A_DX);
        Push32(A_AX, A_BX);
      End;
    INX_CMPI4, INX_CMPU4 :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        Pop32(A_CX, A_BX); Pop32(A_AX, A_DX);
        Mov16(A_SI, A_AX); Alu16(6, A_SI, A_CX);
        Mov16(A_DI, A_DX); Alu16(6, A_DI, A_BX);
        Alu16(1, A_SI, A_DI);
        Jcc86(X_E, L3);
        Alu16(5, A_AX, A_CX); Alu16(3, A_DX, A_BX);
        If Id = INX_CMPI4 Then Jcc86(X_L, L1) Else Jcc86(X_B, L1);
        Jmp86(L2);
        Push3(L1, L2, L3);
      End;
    INX_CMPI8, INX_CMPU8 :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel; L0 := NewLabel;
        Pp(A_AX); Pp(A_BX); Pp(A_CX); Pp(A_DX);   { b }
        SpSi;                                     { a }
        OpS($3B, A_AX, 0); Jcc86(X_NE, L0);
        OpS($3B, A_BX, 2); Jcc86(X_NE, L0);
        OpS($3B, A_CX, 4); Jcc86(X_NE, L0);
        OpS($3B, A_DX, 6); Jcc86(X_NE, L0);
        LeaSpSi(8);
        Jmp86(L3);
        LabDef(L0);
        { b - a < 0 : a > b }
        OpS($2B, A_AX, 0); OpS($1B, A_BX, 2); OpS($1B, A_CX, 4); OpS($1B, A_DX, 6);
        LeaSpSi(8);
        If Id = INX_CMPI8 Then Jcc86(X_L, L2) Else Jcc86(X_B, L2);
        Jmp86(L1);
        Push3(L1, L2, L3);
      End;
    INX_CMPR8 :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        SpSi;
        FOpM($DD, 0, SG_SS, BA_SI, 0); FOpM($DD, 0, SG_SS, BA_SI, 8);
        FOpR($DE, $D9);
        FStsw;
        AddSp(16);
        FSahf;
        Jcc86(X_P, L3);
        Jcc86(X_B, L1);
        Jcc86(X_A, L2);
        Jmp86(L3);
        Push3(L1, L2, L3);
      End;
    INX_CALLFN :
      Begin
        Pop32(A_AX, A_DX);
        PpM(SG_DS, BA_ABS, CallScrB); PpM(SG_DS, BA_ABS, CallScrB + 2);
        Push32(A_AX, A_DX);
        OpZ($FF, 3, CallScrB);                  { call far [CallScr] }
        Push32(A_AX, A_DX);
      End;
    INX_RETADDR : Begin PshM(SG_SS, BA_BP, 6); PshM(SG_SS, BA_BP, 4); End;
    INX_ISNAN :
      Begin
        SpSi;
        FOpM($DD, 0, SG_SS, BA_SI, 0);
        FOpR($D8, $D8);                         { fcomp st0 }
        FStsw;
        AddSp(8);
        FSahf;
        MovI16(A_AX, 0);
        CB($7B); CB(1);                         { jnp +1 }
        CB($40);                                { inc ax }
        MovI16(A_DX, 0);
        Push32(A_AX, A_DX);
      End;
    INX_FMOD : GenBin86(BO_REM, OK_R8, 0);
    INX_SETHEAP :
      Begin
        PpM(SG_DS, BA_ABS, HeapEndB); PpM(SG_DS, BA_ABS, HeapEndB + 2);
        PpM(SG_DS, BA_ABS, HeapPtrB); PpM(SG_DS, BA_ABS, HeapPtrB + 2);
      End;
    INX_SCALER : GenScale86(True);
    INX_SCALEX : GenScale86(False);
    INX_COSWITCH :
      Begin
        { [sp] pile cible (SS:SP), [sp+4] adresse ou ranger SS:SP }
        Pop32(A_AX, A_DX);
        Pp(A_BX); CB($07);
        L1 := NewLabel; L2 := NewLabel;
        CB($0E);                                { push cs }
        CB($E8); LabRef16(L1);                  { call near L1 : retour long }
        Jmp86(L2);
        LabDef(L1);
        Psh(A_BP); Psh(A_BP); Psh(A_SI); Psh(A_DI);
        Psh(A_BX); Psh(A_BX); Psh(A_BX); Psh(A_BX);
        PshM(SG_DS, BA_ABS, HandlerTopB + 2); PshM(SG_DS, BA_ABS, HandlerTopB);
        OpX($89, A_SP, SG_ES, BA_BX, 0);        { mov es:[bx], sp }
        OpX($8C, SG_SS, SG_ES, BA_BX, 2);       { mov es:[bx+2], ss }
        MovSegR(SG_SS, A_DX);
        Mov16(A_SP, A_AX);
        PpM(SG_DS, BA_ABS, HandlerTopB); PpM(SG_DS, BA_ABS, HandlerTopB + 2);
        Pp(A_BX); Pp(A_BX); Pp(A_BX); Pp(A_BX);
        Pp(A_DI); Pp(A_SI); Pp(A_BP); Pp(A_BP);
        CB($CB);                                { retf }
        LabDef(L2);
      End;
    INX_INTR86 : CallRt86(RT_INTR);
    INX_HALT : ;
  Else
    Fatal('intrinseque non traduite (8086) : ' + IStr(Id));
  End;
End;

{ ---------------- traduction d'une instruction IR ---------------- }

Procedure GenIR86(Var I : TIR);
Var N, K, F, Sz, L1 : LongInt;
Begin
  Case I.Op Of
    IR_NOP : ;
    IR_LINE : LineAdd(I.A, I.B);
    IR_LABEL : LabDef(I.A);
    IR_JMP : Jmp86(I.A);
    IR_JT, IR_JF :
      Begin
        Pop32(A_AX, A_DX);
        Alu16(1, A_AX, A_DX);
        If I.Op = IR_JT Then Jcc86(X_NE, I.A) Else Jcc86(X_E, I.A);
      End;
    IR_JCMP : CmpJump86(I.B, I.C, I.A, I.D);
    IR_PUSHI : PushI32(I.A);
    IR_PUSHL, IR_PUSHR : Begin PushI32(I.B); PushI32(I.A); End;
    IR_PUSHDATA : PushFar(FX_DATA, I.A);
    IR_PUSHBSS : Begin CB($1E); MovI16(A_AX, I.A); Psh(A_AX); End;
    IR_PUSHFN : PushFar(FX_FUNC, I.A);
    IR_LDLOC : LoadMem86(SG_SS, BA_BP, I.A, I.B, I.C);
    IR_STLOC : StoreMem86(SG_SS, BA_BP, I.A, I.B, I.C);
    IR_LDLOCA : Begin Lea16(A_AX, BA_BP, I.A); CB($16); Psh(A_AX); End;
    IR_LDIND :
      Begin
        Pp(A_BX); CB($07);
        LoadMem86(SG_ES, BA_BX, I.A, I.B, I.C);
      End;
    IR_STIND :
      Begin
        Sz := 4;
        Case I.B Of
          M_I8, M_R8, M_R4 : Sz := 8;
          M_ST : Sz := Round4_86(I.C);
        End;
        SpSi;
        OpS($C4, A_BX, Sz);                     { les bx, ss:[si+Sz] }
        StoreMem86(SG_ES, BA_BX, I.A, I.B, I.C);
        AddSp(4);
      End;
    IR_LDBSS : LoadMem86(SG_DS, BA_ABS, I.A, I.B, I.C);
    IR_STBSS : StoreMem86(SG_DS, BA_ABS, I.A, I.B, I.C);
    IR_ADDI :
      If I.A <> 0 Then
      Begin
        SpSi;
        AluMI16(0, SG_SS, BA_SI, 0, I.A And $FFFF);
        AluMI16(2, SG_SS, BA_SI, 2, (I.A Shr 16) And $FFFF);
      End;
    IR_DUP :
      Begin
        SpSi;
        K := I.A - 2;
        While K >= 0 Do Begin PshM(SG_SS, BA_SI, K); Dec(K, 2); End;
      End;
    IR_POP : AddSp(I.A);
    IR_SWAP : Begin Pop32(A_AX, A_DX); Pop32(A_BX, A_CX); Push32(A_AX, A_DX); Push32(A_BX, A_CX); End;
    IR_BIN : GenBin86(I.A, I.B, I.C);
    IR_UN : GenUn86(I.A, I.B, I.C);
    IR_CMP : CmpValue86(I.A, I.B);
    IR_CONV : GenConv86(I.A, I.B, I.C);
    IR_BOOLNOT : Begin SpSi; AluMI16(6, SG_SS, BA_SI, 0, 1); End;
    IR_CALL : Begin CallFar(I.A); PushResult86(I.B); End;
    IR_CALLP :
      Begin
        PpM(SG_DS, BA_ABS, CallScrB); PpM(SG_DS, BA_ABS, CallScrB + 2);
        OpZ($FF, 3, CallScrB);
        PushResult86(I.A);
      End;
    IR_RET :
      Begin
        Case I.B Of
          VK_I4 : Begin OpX($8B, A_AX, SG_SS, BA_BP, I.C); OpX($8B, A_DX, SG_SS, BA_BP, I.C + 2); End;
          VK_I8, VK_R8 :
            Begin
              OpX($8B, A_AX, SG_SS, BA_BP, I.C); OpX($8B, A_BX, SG_SS, BA_BP, I.C + 2);
              OpX($8B, A_CX, SG_SS, BA_BP, I.C + 4); OpX($8B, A_DX, SG_SS, BA_BP, I.C + 6);
            End;
        End;
        Mov16(A_SP, A_BP);
        Pp(A_BP); Pp(A_BP);
        If I.A = 0 Then CB($CB) Else Begin CB($CA); CW(I.A); End;
      End;
    IR_NULLCHK : Begin SpSi; OpS($8B, A_AX, 2); NullChkSeg(A_AX); End;
    IR_INTR : GenIntr86(I.A);
    IR_TRYENTER :
      Begin
        { [bp+A] : precedent (4), gestionnaire IP:CS (4), BP, SS, SP }
        OpZ($8B, A_AX, HandlerTopB); OpX($89, A_AX, SG_SS, BA_BP, I.A);
        OpZ($8B, A_AX, HandlerTopB + 2); OpX($89, A_AX, SG_SS, BA_BP, I.A + 2);
        OpX($C7, 0, SG_SS, BA_BP, I.A + 4); LabOfs16(I.B);
        OpX($C7, 0, SG_SS, BA_BP, I.A + 6); FixW(FXW_HI + FX_FUNC, CurFn);
        OpX($89, A_BP, SG_SS, BA_BP, I.A + 8);
        OpX($8C, SG_SS, SG_SS, BA_BP, I.A + 10);
        OpX($89, A_SP, SG_SS, BA_BP, I.A + 12);
        Lea16(A_AX, BA_BP, I.A);
        OpZ($89, A_AX, HandlerTopB);
        OpZ($8C, SG_SS, HandlerTopB + 2);
      End;
    IR_TRYLEAVE :
      Begin
        OpX($8B, A_AX, SG_SS, BA_BP, I.A); OpZ($89, A_AX, HandlerTopB);
        OpX($8B, A_AX, SG_SS, BA_BP, I.A + 2); OpZ($89, A_AX, HandlerTopB + 2);
      End;
    IR_CATCH : Begin PshM(SG_DS, BA_ABS, ExcVarB + 2); PshM(SG_DS, BA_ABS, ExcVarB); End;
    IR_CALLFIN :
      Begin
        Psh(A_AX);                              { 4 octets comme un retour du 80386 }
        CB($E8); LabRef16(I.A);
        Pp(A_AX);
      End;
    IR_RETFIN : CB($C3);
    IR_CALLIMP : ErrorNoPos('les importations de DLL n''existent pas sous MS-DOS (cible /T:DOS)');
    IR_ENTRYOS :
      Begin
        CB($FC);
        OpZ($89, A_BP, StartB + 12);
        OpZ($8C, SG_SS, StartB + 14);
      End;
    IR_MEMZERO :
      Begin
        Pp(A_DI); CB($07);
        Xor0(A_AX);
        MovI16(A_CX, I.A);
        CB($F3); CB($AA);
      End;
  Else
    Fatal('IR non traduite (8086) : ' + IStr(I.Op));
  End;
End;

{ ---------------- routines d'execution (8086) ---------------- }

Procedure GenRt86(Id : LongInt);
Var L1, L2, L3, L4, I, J, K, W : LongInt;
Begin
  Case Id Of
    RT_ALLOC :
      Begin
        { DX:AX = taille -> DX:AX = bloc seg:0000 a zero }
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel; L4 := NewLabel;
        LabDef(L1);
        Push32(A_AX, A_DX);
        Test16(A_DX, A_DX);
        Jcc86(X_NE, L3);
        AluI16(7, A_AX, $FFF0);
        Jcc86(X_A, L3);
        AluI16(0, A_AX, 15);
        CB($B1); CB(4); CB($D3); CB($E8);          { mov cl, 4 ; shr ax, cl }
        OpZ($8B, A_BX, HeapPtrB + 2);
        Mov16(A_DX, A_BX);
        Alu16(0, A_DX, A_AX);
        Jcc86(X_B, L4);                            { retenue : memoire epuisee }
        OpZ($3B, A_DX, HeapEndB + 2);
        Jcc86(X_A, L4);
        OpZ($89, A_DX, HeapPtrB + 2);
        MovSegR(SG_ES, A_BX);
        Xor0(A_DI);
        Mov16(A_CX, A_AX);
        Shl1(A_CX); Shl1(A_CX); Shl1(A_CX);
        Xor0(A_AX);
        CB($F3); CB($AB);                          { rep stosw }
        Mov16(A_DX, A_BX);
        AddSp(4);
        CB($CB);
        LabDef(L4);
        SpSi;
        OpS($FF, 6, 2); OpS($FF, 6, 0);
        CallLib86('MoreHeap');
        Pop32(A_AX, A_DX);
        Jmp86(L1);
        LabDef(L3);
        AddSp(4);
        CallLib86('ThrowTooBig');
        CB($CB);
      End;
    RT_THROW :
      Begin
        { DX:AX = exception }
        L1 := NewLabel;
        OpZ($89, A_AX, ExcVarB); OpZ($89, A_DX, ExcVarB + 2);
        OpZ($C4, A_BX, HandlerTopB);               { les bx, [HandlerTop] }
        MovRSeg(A_AX, SG_ES);
        Test16(A_AX, A_AX);
        Jcc86(X_E, L1);
        OpX($8B, A_AX, SG_ES, BA_BX, 0); OpZ($89, A_AX, HandlerTopB);
        OpX($8B, A_AX, SG_ES, BA_BX, 2); OpZ($89, A_AX, HandlerTopB + 2);
        OpX($8B, A_BP, SG_ES, BA_BX, 8);
        OpX($8B, A_AX, SG_ES, BA_BX, 10);
        OpX($8B, A_CX, SG_ES, BA_BX, 12);
        MovSegR(SG_SS, A_AX);
        Mov16(A_SP, A_CX);
        OpX($FF, 5, SG_ES, BA_BX, 4);              { jmp far es:[bx+4] }
        LabDef(L1);
        PshM(SG_DS, BA_ABS, ExcVarB + 2); PshM(SG_DS, BA_ABS, ExcVarB);
        CallLib86('Unhandled');
        CB($CB);
      End;
    RT_IFLOOKUP :
      Begin
        { [sp+4] objet, [sp+8] interface -> DX:AX table ; retf 8 }
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        Psh(A_BP); Mov16(A_BP, A_SP);
        OpX($C4, A_BX, SG_SS, BA_BP, 6);
        OpX($C4, A_BX, SG_ES, BA_BX, 0);
        OpX($C4, A_BX, SG_ES, BA_BX, 0);
        OpX($C4, A_BX, SG_ES, BA_BX, 16);
        MovRSeg(A_AX, SG_ES);
        Test16(A_AX, A_AX);
        Jcc86(X_E, L2);
        OpX($8B, A_AX, SG_SS, BA_BP, 10);
        OpX($8B, A_DX, SG_SS, BA_BP, 12);
        LabDef(L1);
        OpX($8B, A_CX, SG_ES, BA_BX, 0);
        OpX($0B, A_CX, SG_ES, BA_BX, 2);
        Jcc86(X_E, L2);
        OpX($3B, A_AX, SG_ES, BA_BX, 0);
        Jcc86(X_NE, L3);
        OpX($3B, A_DX, SG_ES, BA_BX, 2);
        Jcc86(X_NE, L3);
        OpX($8B, A_AX, SG_ES, BA_BX, 4);
        OpX($8B, A_DX, SG_ES, BA_BX, 6);
        Pp(A_BP);
        CB($CA); CW(8);
        LabDef(L3);
        AluI16(0, A_BX, 8);
        Jmp86(L1);
        LabDef(L2);
        Pp(A_BP);
        CallLib86('ThrowCast');
      End;
    RT_LMUL :
      Begin
        { [bp+6] b (4 mots), [bp+14] a ; produit (64 bits faibles) -> AX,BX,CX,DX ; retf 16 }
        Psh(A_BP); Mov16(A_BP, A_SP);
        Xor0(A_AX);
        Psh(A_AX); Psh(A_AX); Psh(A_AX); Psh(A_AX);   { r0..r3 en [bp-8..-2] }
        For I := 0 To 3 Do
          For J := 0 To 3 - I Do
          Begin
            K := I + J;
            OpX($8B, A_AX, SG_SS, BA_BP, 14 + 2 * I);
            OpX($F7, 4, SG_SS, BA_BP, 6 + 2 * J);     { mul word b_j }
            OpX($01, A_AX, SG_SS, BA_BP, -8 + 2 * K);
            If K < 3 Then
            Begin
              OpX($11, A_DX, SG_SS, BA_BP, -8 + 2 * (K + 1));
              W := K + 2;
              While W <= 3 Do
              Begin
                AluMI16(2, SG_SS, BA_BP, -8 + 2 * W, 0);
                Inc(W);
              End;
            End;
          End;
        OpX($8B, A_AX, SG_SS, BA_BP, -8);
        OpX($8B, A_BX, SG_SS, BA_BP, -6);
        OpX($8B, A_CX, SG_SS, BA_BP, -4);
        OpX($8B, A_DX, SG_SS, BA_BP, -2);
        Mov16(A_SP, A_BP); Pp(A_BP);
        CB($CA); CW(16);
      End;
    RT_D2L, RT_D2UL :
      Begin
        { double en [bp+6] -> AX,BX,CX,DX tronque ; retf (l'appelant depile) }
        Psh(A_BP); Mov16(A_BP, A_SP);
        SubSp(12);
        FOpM($D9, 7, SG_SS, BA_BP, -2);           { fstcw }
        FWt;
        OpX($8B, A_AX, SG_SS, BA_BP, -2);
        AluI16(1, A_AX, $0C00);
        OpX($89, A_AX, SG_SS, BA_BP, -4);
        FOpM($D9, 5, SG_SS, BA_BP, -4);
        FOpM($DD, 0, SG_SS, BA_BP, 6);
        If Id = RT_D2UL Then
        Begin
          L1 := NewLabel; L2 := NewLabel;
          PushI32(LongInt($5F000000));
          SpSi;
          FOpM($D8, 2, SG_SS, BA_SI, 0);          { fcom 2^63 }
          FStsw; FSahf;
          Jcc86(X_B, L1);
          FOpM($D8, 4, SG_SS, BA_SI, 0);          { fsub 2^63 }
          AddSp(4);
          FOpM($DF, 7, SG_SS, BA_BP, -12);
          FWt;
          AluMI16(6, SG_SS, BA_BP, -6, $8000);
          Jmp86(L2);
          LabDef(L1);
          AddSp(4);
          FOpM($DF, 7, SG_SS, BA_BP, -12);
          LabDef(L2);
        End
        Else FOpM($DF, 7, SG_SS, BA_BP, -12);
        FWt;
        FOpM($D9, 5, SG_SS, BA_BP, -2);
        FWt;
        OpX($8B, A_AX, SG_SS, BA_BP, -12);
        OpX($8B, A_BX, SG_SS, BA_BP, -10);
        OpX($8B, A_CX, SG_SS, BA_BP, -8);
        OpX($8B, A_DX, SG_SS, BA_BP, -6);
        Mov16(A_SP, A_BP); Pp(A_BP);
        CB($CB);
      End;
    RT_UDIV32 :
      Begin
        { DX:AX / BX:CX -> quotient DX:AX, reste BX:CX }
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel; L4 := NewLabel;
        Test16(A_BX, A_BX);
        Jcc86(X_NE, L1);
        Test16(A_CX, A_CX);
        ThrowIfNot86(X_NE, 'ThrowDivZero');
        Mov16(A_SI, A_AX);
        Mov16(A_AX, A_DX);
        Xor0(A_DX);
        CB($F7); CB($F1);                         { div cx }
        Mov16(A_DI, A_AX);
        Mov16(A_AX, A_SI);
        CB($F7); CB($F1);
        Mov16(A_CX, A_DX);
        Xor0(A_BX);
        Mov16(A_DX, A_DI);
        CB($CB);
        LabDef(L1);
        { diviseur >= 65536 : 32 tours de decalage et soustraction }
        Xor0(A_SI); Xor0(A_DI);
        Psh(A_BP);
        MovI16(A_BP, 32);
        LabDef(L2);
        Shl1(A_AX); CB($D1); CB($D2);             { shl ax ; rcl dx }
        CB($D1); CB($D6); CB($D1); CB($D7);       { rcl si ; rcl di }
        Jcc86(X_B, L3);
        Alu16(7, A_DI, A_BX);
        Jcc86(X_B, L4);
        Jcc86(X_A, L3);
        Alu16(7, A_SI, A_CX);
        Jcc86(X_B, L4);
        LabDef(L3);
        Alu16(5, A_SI, A_CX); Alu16(3, A_DI, A_BX);
        CB($0C); CB(1);                           { or al, 1 }
        LabDef(L4);
        CB($4D);                                  { dec bp }
        Jcc86(X_NE, L2);
        Pp(A_BP);
        Mov16(A_CX, A_SI); Mov16(A_BX, A_DI);
        CB($CB);
      End;
    RT_SDIV32 :
      Begin
        { division signee : quotient tronque, reste du signe du dividende }
        Mov16(A_DI, A_DX); Alu16(6, A_DI, A_BX);
        Psh(A_DI); Psh(A_DX);
        Test16(A_DX, A_DX); CB($79); CB(7); Neg32(A_AX, A_DX);
        Test16(A_BX, A_BX); CB($79); CB(7); Neg32(A_CX, A_BX);
        CallRt86(RT_UDIV32);
        Pp(A_SI); Test16(A_SI, A_SI); CB($79); CB(7); Neg32(A_CX, A_BX);
        Pp(A_SI); Test16(A_SI, A_SI); CB($79); CB(7); Neg32(A_AX, A_DX);
        CB($CB);
      End;
    RT_STKOVF :
      Begin
        OpZ($8E, SG_SS, StartB + 14);
        OpZ($8B, A_SP, StartB + 12);
        CallLib86('StackOverflow');
        CB($CB);
      End;
    RT_INTR :
      Begin
        { [bp+6] registres (ax bx cx dx si di ds es indicateurs), [bp+10] numero ; retf 8 }
        L1 := NewLabel;
        Psh(A_BP); Mov16(A_BP, A_SP);
        CB($1E); Psh(A_SI); Psh(A_DI);
        OpX($C4, A_DI, SG_SS, BA_BP, 6);
        OpX($8B, A_AX, SG_ES, BA_DI, 0); OpX($8B, A_BX, SG_ES, BA_DI, 2);
        OpX($8B, A_CX, SG_ES, BA_DI, 4); OpX($8B, A_DX, SG_ES, BA_DI, 6);
        OpX($8B, A_SI, SG_ES, BA_DI, 8);
        PshM(SG_ES, BA_DI, 12); PshM(SG_ES, BA_DI, 14); PshM(SG_ES, BA_DI, 10);
        Pp(A_DI); CB($07); CB($1F);               { pop di ; pop es ; pop ds }
        For K := 1 To 9 Do
        Begin
          Case K Of
            1 : W := $21; 2 : W := $10; 3 : W := $16; 4 : W := $1A; 5 : W := $15;
            6 : W := $33; 7 : W := $2F; 8 : W := $11; 9 : W := $12;
          End;
          L2 := NewLabel;
          OpX($80, 7, SG_SS, BA_BP, 10); CB(W);  { cmp byte [bp+10], n }
          Jcc86(X_NE, L2);
          Psh(A_BP); CB($CD); CB(W); Pp(A_BP);
          Jmp86(L1);
          LabDef(L2);
        End;
        LabDef(L1);
        CB($1E); CB($06); Psh(A_DI); CB($9C);    { push ds ; push es ; push di ; pushf }
        OpX($C4, A_DI, SG_SS, BA_BP, 6);
        OpX($89, A_AX, SG_ES, BA_DI, 0); OpX($89, A_BX, SG_ES, BA_DI, 2);
        OpX($89, A_CX, SG_ES, BA_DI, 4); OpX($89, A_DX, SG_ES, BA_DI, 6);
        OpX($89, A_SI, SG_ES, BA_DI, 8);
        PpM(SG_ES, BA_DI, 16); PpM(SG_ES, BA_DI, 10); PpM(SG_ES, BA_DI, 14); PpM(SG_ES, BA_DI, 12);
        Pp(A_DI); Pp(A_SI); CB($1F); Pp(A_BP);
        CB($CA); CW(8);
      End;
  Else
    Fatal('routine d''execution 8086 absente : ' + IStr(Id));
  End;
End;

{ ---------------- traduction d'une fonction (8086) ---------------- }

Procedure BackendFunc86(F : LongInt);
Var P : PFunc; I, K, Pos : LongInt;
Begin
  P := Fn^[F];
  While CodeB.Len And 15 <> 0 Do CB($90);
  P^.Code := CodeB.Len;
  CurFnStart := P^.Code;
  If ListOn Then ListStr('; ' + P^.Name);
  Case P^.Kind Of
    FK_RT : GenRt86(P^.Target);
    FK_THUNK :
      Begin
        Pop32(A_AX, A_DX);                        { retour long }
        Pp(A_SI); Pp(A_SI);                       { lien statique }
        Push32(A_AX, A_DX);
        CB($EA); AddFix(False, CodeB.Len, FX_FUNC, P^.Target); CD(0);
      End;
  Else
    If P^.Frame > 60000 Then ErrorNoPos('Variables locales trop grandes pour MS-DOS dans ' + P^.Name);
    Psh(A_BP); Psh(A_BP);
    Mov16(A_BP, A_SP);
    SubSp(P^.Frame);
    { controle de la pile }
    CB($81); CB($FC); CW(STACK_MARGIN86);         { cmp sp, marge }
    CB($73); CB(5);                               { jae +5 }
    CallRt86(RT_STKOVF);
    If P^.Frame > 0 Then
    Begin
      Xor0(A_AX);
      If P^.Frame <= 32 Then
      Begin
        K := 2;
        While K <= P^.Frame Do Begin OpX($89, A_AX, SG_SS, BA_BP, -K); Inc(K, 2); End;
      End
      Else
      Begin
        CB($16); CB($07);                         { push ss ; pop es }
        SpDi;
        MovI16(A_CX, P^.Frame Shr 1);
        CB($F3); CB($AB);
      End;
    End;
    If ListOn Then ListCode(P^.Code, 'prologue');
    For I := 0 To IRCnt - 1 Do
    Begin
      Pos := CodeB.Len;
      If (IR^[I].Op = IR_LINE) And ListOn Then
        ListStr('@L' + IStr(IR^[I].A) + ',' + IStr(IR^[I].B));
      GenIR86(IR^[I]);
      If ListOn And (IR^[I].Op <> IR_LINE) Then ListCode(Pos, IRText(IR^[I]));
    End;
  End;
  ResolveLabels86;
  P^.CodeEnd := CodeB.Len;
  If P^.CodeEnd - P^.Code > 65000 Then
    ErrorNoPos('Fonction trop grande pour MS-DOS (64 Ko au plus) : ' + P^.Name);
  IRCnt := 0;
End;
{ ==================================================================== }
{ Partie 10 ter - Traduction d'une fonction (80386 ou 8086)            }
{ ==================================================================== }

{ ---------------- traduction d'une fonction ---------------- }

Procedure BackendInit;
Begin
  If BackInit Then Exit;
  BackInit := True;
  HeapPtrB := BssAlloc(4, 4);
  HeapEndB := BssAlloc(4, 4);
  ExcVarB := BssAlloc(4, 4);
  HandlerTopB := BssAlloc(4, 4);
  StartB := BssAlloc(64, 4);
  If Opt.Platform = PL_DOS Then
  Begin
    FpSWB := BssAlloc(4, 4);
    FpCW1B := BssAlloc(4, 4);
    FpCW2B := BssAlloc(4, 4);
    FpTmpB := BssAlloc(4, 4);
    CallScrB := BssAlloc(4, 4);
  End;
  ListOn := Opt.Listing Or Opt.AsmOut;
End;

Procedure BackendFunc(F : LongInt);
Var P : PFunc; I, K, Pos : LongInt;
Begin
  BackendInit;
  CurFn := F;
  If Opt.Platform = PL_DOS Then Begin BackendFunc86(F); Exit; End;
  P := Fn^[F];
  While CodeB.Len And 3 <> 0 Do CB($90);
  P^.Code := CodeB.Len;
  If ListOn Then ListStr('; ' + P^.Name);
  Case P^.Kind Of
    FK_RT : GenRt(P^.Target);
    FK_THUNK :
      Begin
        PopR(R_EAX);                              { retour }
        PopR(R_ECX);                              { lien statique }
        PushR(R_EAX);
        CB($E9); AddFix(False, CodeB.Len, FX_REL32, P^.Target); CD(0);
      End;
  Else
    PushR(R_EBP);
    MovRR(R_EBP, R_ESP);
    If P^.Frame > 0 Then
    Begin
      SubEsp(P^.Frame);
      OpRR($31, R_EAX, R_EAX);
      If P^.Frame <= 32 Then
      Begin
        K := 4;
        While K <= P^.Frame Do Begin MovMR(R_EBP, -K, R_EAX); Inc(K, 4); End;
      End
      Else
      Begin
        MovRR(R_EDI, R_ESP);
        MovRI(R_ECX, P^.Frame Shr 2);
        CB($F3); CB($AB);
      End;
    End;
    If ListOn Then ListCode(P^.Code, 'prologue');
    For I := 0 To IRCnt - 1 Do
    Begin
      Pos := CodeB.Len;
      If (IR^[I].Op = IR_LINE) And ListOn Then
        ListStr('@L' + IStr(IR^[I].A) + ',' + IStr(IR^[I].B));
      GenIR(IR^[I]);
      If ListOn And (IR^[I].Op <> IR_LINE) Then ListCode(Pos, IRText(IR^[I]));
    End;
  End;
  ResolveLabels;
  P^.CodeEnd := CodeB.Len;
  IRCnt := 0;
End;
{ ==================================================================== }
{ Partie 10 quater - Edition des liens, fichiers LX, PE et MZ          }
{ ==================================================================== }
{ Informations de type (48 octets, dans les donnees) :                 }
{   +0 type parent   +4 nom complet (String)   +8 taille               }
{   +12 drapeaux (1 valeur, 2 tableau, 4 interface, 8 enum, 16         }
{       delegue, 32 chaine, 64 Nullable, 128 [Flags])                  }
{   +16 table des interfaces : paires (interface, table de fonctions)  }
{       terminees par 0      +20 type des elements / sous-jacent       }
{   +24 taille d'un element  +28 noms d'une enumeration :              }
{       [nombre] puis (nom, valeur basse, valeur haute)                }
{   +32 table virtuelle      +36 nom court   +40 rang   +44 numero     }
{ Table virtuelle : [informations de type][fonctions...]               }
{ ==================================================================== }

Const
  DOS_ORD_CNT = 149;
  DOS_ORD_NAMES : Array[1..DOS_ORD_CNT] Of String[31] = (
    'DosAcknowledgeSignalException', 'DosAddMuxWaitSem', 'DosAliasMem', 'DosAllocMem',
    'DosAllocSharedMem', 'DosAllocThreadLocalMemory', 'DosAsyncTimer', 'DosBeep', 'DosCallNPipe',
    'DosCancelLockRequest', 'DosClose', 'DosCloseEventSem', 'DosCloseMutexSem', 'DosCloseMuxWaitSem',
    'DosCloseVDD', 'DosConnectNPipe', 'DosCopy', 'DosCreateDir', 'DosCreateEventSem',
    'DosCreateMutexSem', 'DosCreateMuxWaitSem', 'DosCreateNPipe', 'DosCreatePipe', 'DosCreateThread',
    'DosDebug', 'DosDelete', 'DosDeleteDir', 'DosDeleteMuxWaitSem', 'DosDevConfig', 'DosDevIOCtl',
    'DosDisConnectNPipe', 'DosDupHandle', 'DosEditName', 'DosEnterCritSec', 'DosEnterMustComplete',
    'DosEnumAttribute', 'DosErrClass', 'DosError', 'DosExecPgm', 'DosExit', 'DosExitCritSec',
    'DosExitList', 'DosExitMustComplete', 'DosFindClose', 'DosFindFirst', 'DosFindNext',
    'DosForceDelete', 'DosFreeMem', 'DosFreeModule', 'DosFreeResource', 'DosFreeThreadLocalMemory',
    'DosFSAttach', 'DosFSCtl', 'DosGetDateTime', 'DosGetInfoBlocks', 'DosGetNamedSharedMem',
    'DosGetResource', 'DosGetSharedMem', 'DosGiveSharedMem', 'DosKillProcess', 'DosKillThread',
    'DosLoadModule', 'DosMove', 'DosOpen', 'DosOpenEventSem', 'DosOpenMutexSem', 'DosOpenMuxWaitSem',
    'DosOpenVDD', 'DosPeekNPipe', 'DosPhysicalDisk', 'DosPostEventSem', 'DosQueryAppType',
    'DosQueryCp', 'DosQueryCurrentDir', 'DosQueryCurrentDisk', 'DosQueryEventSem', 'DosQueryFHState',
    'DosQueryFileInfo', 'DosQueryFSAttach', 'DosQueryFSInfo', 'DosQueryHType', 'DosQueryMem',
    'DosQueryMemState', 'DosQueryModuleHandle', 'DosQueryModuleName', 'DosQueryMutexSem',
    'DosQueryMuxWaitSem', 'DosQueryNPHState', 'DosQueryNPipeInfo', 'DosQueryNPipeSemState',
    'DosQueryPathInfo', 'DosQueryProcAddr', 'DosQueryProcType', 'DosQueryResourceSize',
    'DosQuerySysInfo', 'DosQueryVerify', 'DosRaiseException', 'DosRead', 'DosReleaseMutexSem',
    'DosReplaceModule', 'DosRequestMutexSem', 'DosRequestVDD', 'DosResetBuffer', 'DosResetEventSem',
    'DosResumeThread', 'DosScanEnv', 'DosSearchPath', 'DosSendSignalException', 'DosSetCP',
    'DosSetCurrentDir', 'DosSetDateTime', 'DosSetDefaultDisk', 'DosSetExceptionHandler',
    'DosSetFHState', 'DosSetFileInfo', 'DosSetFileLocks', 'DosSetFilePtr', 'DosSetFileSize',
    'DosSetFSInfo', 'DosSetMaxFH', 'DosSetMem', 'DosSetNPHState', 'DosSetNPipeSem', 'DosSetPathInfo',
    'DosSetPriority', 'DosSetProcessCp', 'DosSetRelMaxFH', 'DosSetSignalExceptionFocus',
    'DosSetVerify', 'DosShutdown', 'DosSleep', 'DosStartTimer', 'DosStopTimer', 'DosSubAllocMem',
    'DosSubFreeMem', 'DosSubSetMem', 'DosSubUnsetMem', 'DosSuspendThread', 'DosTmrQueryFreq',
    'DosTmrQueryTime', 'DosTransactNPipe', 'DosUnsetExceptionHandler', 'DosUnwindException',
    'DosWaitChild', 'DosWaitEventSem', 'DosWaitMuxWaitSem', 'DosWaitNPipe', 'DosWaitThread',
    'DosWrite');
  DOS_ORD_VALS : Array[1..DOS_ORD_CNT] Of LongInt = (
    418, 341, 298, 299, 300, 454, 350, 286, 240, 429, 257, 326, 333, 339, 310, 241, 258, 270, 324,
    331, 337, 243, 239, 311, 317, 259, 226, 342, 231, 284, 242, 260, 261, 232, 380, 372, 211, 212,
    283, 234, 233, 296, 381, 263, 264, 265, 110, 304, 322, 353, 455, 269, 285, 230, 312, 301, 352,
    302, 303, 235, 111, 318, 271, 273, 325, 332, 338, 308, 244, 287, 328, 323, 291, 274, 275, 330,
    276, 279, 277, 278, 224, 306, 307, 319, 320, 336, 343, 245, 248, 249, 223, 321, 586, 572, 348,
    225, 356, 281, 335, 417, 334, 309, 254, 327, 237, 227, 228, 379, 288, 255, 292, 220, 354, 221,
    218, 428, 256, 272, 222, 209, 305, 250, 251, 219, 236, 289, 382, 378, 210, 415, 229, 351, 290,
    345, 346, 344, 347, 238, 362, 363, 252, 355, 357, 280, 329, 340, 253, 349, 282);

Const
  TI_SIZE = 48;

Var
  TIReq : PLongArr;        { 1 : informations demandees }
  TIReqCap : LongInt;
  FixScan : LongInt;
  CodeVA, DataVA, BssVA, ImpVA, ImpLen : LongInt;
  OutB : TBuf;
  EntryCode : LongInt;

Function DosOrdinal(Const N : String) : LongInt;
Var I : LongInt; U : String;
Begin
  DosOrdinal := 0;
  U := UpStr(N);
  For I := 1 To DOS_ORD_CNT Do
    If UpStr(DOS_ORD_NAMES[I]) = U Then Begin DosOrdinal := DOS_ORD_VALS[I]; Exit; End;
End;

{ ---------------- edition des liens ---------------- }

Function AlignUp(X, A : LongInt) : LongInt;
Begin
  AlignUp := (X + A - 1) And Not (A - 1);
End;

{ adresse (virtuelle) d'une cible de correction }
Function FixTarget(Var F : TFix; Stored : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := F.Target;
  Case F.Kind Of
    FX_DATA : FixTarget := DataVA + Stored;
    FX_BSS : FixTarget := BssVA + Stored;
    FX_FUNC :
      Begin
        If (T <= 0) Or (T > FnCnt) Or (Fn^[T]^.Code < 0) Then Fatal('fonction non produite : ' + IStr(T));
        FixTarget := CodeVA + Fn^[T]^.Code + Stored;
      End;
    FX_CODE : FixTarget := CodeVA + Stored;
    FX_IMP : FixTarget := ImpVA + 4 * T + Stored;
  Else FixTarget := 0;
  End;
End;

{ appels relatifs dans le code }
Procedure ApplyRel;
Var I, T, P : LongInt;
Begin
  For I := 0 To FixCnt - 1 Do
    If Fix^[I].Kind = FX_REL32 Then
    Begin
      T := Fix^[I].Target;
      P := Fix^[I].Ofs;
      If (T <= 0) Or (T > FnCnt) Or (Fn^[T]^.Code < 0) Then Fatal('fonction non produite : ' + IStr(T) + ' ' + Fn^[T]^.Name);
      BufPutD(CodeB, P, Fn^[T]^.Code - (P + 4));
    End;
End;

{ ---------------- fichier PE (Win32) ---------------- }

Procedure OB(V : LongInt); Begin BufB(OutB, V); End;
Procedure OW(V : LongInt); Begin BufW(OutB, V); End;
Procedure OD(V : LongInt); Begin BufD(OutB, V); End;
Procedure OPad(N : LongInt); Begin While OutB.Len < N Do BufB(OutB, 0); End;
Procedure OStr(Const S : String); Begin BufStr(OutB, S); End;

Procedure WritePE;
Var CodeRVA, DataRVA, IdRVA, ImgSize, I, J, K, V, P, NDll, HdrSize : LongInt;
    CodeRaw, DataRaw, IdRaw, CodeFile, DataFile, IdFile : LongInt;
    IdB : TBuf; DllNames : Array[0..15] Of LongInt; DllOf : PLongArr;
    DescOfs, IltOfs, IatOfs, NameOfs : LongInt; HintOfs : PLongArr; IatPos : PLongArr;
    DataLen : LongInt;
Begin
  { DLL importees }
  NDll := 0;
  GetMem(DllOf, (ImpCnt + 1) * 4);
  GetMem(HintOfs, (ImpCnt + 1) * 4);
  GetMem(IatPos, (ImpCnt + 1) * 4);
  For I := 0 To ImpCnt - 1 Do
  Begin
    K := -1;
    For J := 0 To NDll - 1 Do If DllNames[J] = ImpDll^[I] Then K := J;
    If K < 0 Then Begin DllNames[NDll] := ImpDll^[I]; K := NDll; Inc(NDll); End;
    DllOf^[I] := K;
  End;
  CodeRVA := $1000;
  DataLen := AlignUp(DataB.Len, 16) + BssSize;
  DataRVA := CodeRVA + AlignUp(CodeB.Len + 1, $1000);
  IdRVA := DataRVA + AlignUp(DataLen + 16, $1000);
  { section des importations : descripteurs, ILT, IAT, noms }
  BufInit(IdB);
  DescOfs := 0;
  BufZero(IdB, (NDll + 1) * 20);
  IltOfs := IdB.Len;
  BufZero(IdB, (ImpCnt + NDll) * 4);
  IatOfs := IdB.Len;
  BufZero(IdB, (ImpCnt + NDll) * 4);
  { noms des fonctions }
  For I := 0 To ImpCnt - 1 Do
  Begin
    BufAlign(IdB, 2);
    HintOfs^[I] := IdB.Len;
    BufW(IdB, 0);
    BufStr(IdB, NameOf(ImpName^[I]));
    BufB(IdB, 0);
  End;
  { tables par DLL }
  P := 0;
  For J := 0 To NDll - 1 Do
  Begin
    BufAlign(IdB, 2);
    NameOfs := IdB.Len;
    BufStr(IdB, NameOf(DllNames[J]) + '.DLL');
    BufB(IdB, 0);
    BufPutD(IdB, DescOfs + J * 20, IdRVA + IltOfs + P * 4);
    BufPutD(IdB, DescOfs + J * 20 + 12, IdRVA + NameOfs);
    BufPutD(IdB, DescOfs + J * 20 + 16, IdRVA + IatOfs + P * 4);
    For I := 0 To ImpCnt - 1 Do
      If DllOf^[I] = J Then
      Begin
        BufPutD(IdB, IltOfs + P * 4, IdRVA + HintOfs^[I]);
        BufPutD(IdB, IatOfs + P * 4, IdRVA + HintOfs^[I]);
        IatPos^[I] := IatOfs + P * 4;
        Inc(P);
      End;
    Inc(P);   { zero de fin }
  End;
  ImgSize := IdRVA + AlignUp(IdB.Len + 1, $1000);
  CodeVA := $400000 + CodeRVA;
  DataVA := $400000 + DataRVA;
  BssVA := DataVA + AlignUp(DataB.Len, 16);
  ImpVA := 0;
  { corrections absolues }
  ApplyRel;
  For I := 0 To FixCnt - 1 Do
  Begin
    If Fix^[I].Kind = FX_REL32 Then Continue;
    If Fix^[I].Kind = FX_IMP Then
    Begin
      V := $400000 + IdRVA + IatPos^[Fix^[I].Target];
      If Fix^[I].InData Then BufPutD(DataB, Fix^[I].Ofs, V) Else BufPutD(CodeB, Fix^[I].Ofs, V);
      Continue;
    End;
    If Fix^[I].InData Then
      BufPutD(DataB, Fix^[I].Ofs, FixTarget(Fix^[I], BufGetD(DataB, Fix^[I].Ofs)))
    Else
      BufPutD(CodeB, Fix^[I].Ofs, FixTarget(Fix^[I], BufGetD(CodeB, Fix^[I].Ofs)));
  End;
  HdrSize := $400;
  CodeRaw := AlignUp(CodeB.Len + 1, $200);
  DataRaw := AlignUp(DataB.Len + 1, $200);
  IdRaw := AlignUp(IdB.Len + 1, $200);
  CodeFile := HdrSize;
  DataFile := CodeFile + CodeRaw;
  IdFile := DataFile + DataRaw;
  BufInit(OutB);
  { en-tete MZ }
  OW($5A4D); OW($90); OW(3); OW(0); OW(4); OW(0); OW($FFFF); OW(0); OW($B8); OW(0);
  OW(0); OW(0); OW($40); OW(0);
  OPad($3C); OD($80);
  OPad($40);
  OB($0E); OB($1F); OB($BA); OW($000E); OB($B4); OB($09); OB($CD); OB($21);
  OB($B8); OW($4C01); OB($CD); OB($21);
  OStr('Ce programme exige Windows ou OS2-Zero.'#13#10'$');
  OPad($80);
  { PE }
  OD($00004550);
  OW($14C); OW(3); OD(0); OD(0); OD(0); OW($E0); OW($0103);
  { en-tete optionnel }
  OW($10B); OB(1); OB(0);
  OD(CodeRaw); OD(DataRaw + IdRaw); OD(0);
  OD(CodeRVA + EntryCode); OD(CodeRVA); OD(DataRVA);
  OD($400000); OD($1000); OD($200);
  OW(4); OW(0); OW(0); OW(0); OW(4); OW(0); OD(0);
  OD(ImgSize); OD(HdrSize); OD(0);
  OW(3); OW(0);
  OD(Opt.StackSize); OD($1000); OD($100000); OD($1000);
  OD(0); OD(16);
  OD(0); OD(0);                                     { exportations }
  OD(IdRVA + DescOfs); OD((NDll + 1) * 20);         { importations }
  For I := 2 To 11 Do Begin OD(0); OD(0); End;
  OD(IdRVA + IatOfs); OD((ImpCnt + NDll) * 4);      { IAT }
  For I := 13 To 15 Do Begin OD(0); OD(0); End;
  { sections }
  OStr('.text'); OB(0); OB(0); OB(0);
  OD(CodeB.Len); OD(CodeRVA); OD(CodeRaw); OD(CodeFile); OD(0); OD(0); OW(0); OW(0); OD($60000020);
  OStr('.data'); OB(0); OB(0); OB(0);
  OD(DataLen); OD(DataRVA); OD(DataRaw); OD(DataFile); OD(0); OD(0); OW(0); OW(0); OD($C0000040);
  OStr('.idata'); OB(0); OB(0);
  OD(IdB.Len); OD(IdRVA); OD(IdRaw); OD(IdFile); OD(0); OD(0); OW(0); OW(0); OD($C0000040);
  OPad(HdrSize);
  BufNeed(OutB, CodeRaw + DataRaw + IdRaw);
  Move(CodeB.P^[0], OutB.P^[OutB.Len], CodeB.Len); OutB.Len := OutB.Len + CodeB.Len;
  OPad(DataFile);
  If DataB.Len > 0 Then Begin Move(DataB.P^[0], OutB.P^[OutB.Len], DataB.Len); OutB.Len := OutB.Len + DataB.Len; End;
  OPad(IdFile);
  Move(IdB.P^[0], OutB.P^[OutB.Len], IdB.Len); OutB.Len := OutB.Len + IdB.Len;
  OPad(IdFile + IdRaw);
End;

{ ---------------- fichier LX (OS/2) ---------------- }

Type
  TLxFix = Record
    Pg, Off, Kind, A, B : LongInt;
  End;
  TLxFixArr = Array[0..$FFFFF] Of TLxFix;
  PLxFixArr = ^TLxFixArr;

Var
  LxF : PLxFixArr;
  LxN, LxCap, NCodePg, LxMaxData : LongInt;

Procedure LxAdd(Obj, SrcOfs, Kind, A, B : LongInt);
Var P, O : LongInt;
Begin
  If Obj = 1 Then P := SrcOfs Div 4096 Else P := NCodePg + SrcOfs Div 4096;
  O := SrcOfs Mod 4096;
  If LxN + 2 > LxCap Then Grow(Pointer(LxF), LxCap, LxN + 2, SizeOf(TLxFix));
  LxF^[LxN].Pg := P; LxF^[LxN].Off := O; LxF^[LxN].Kind := Kind; LxF^[LxN].A := A; LxF^[LxN].B := B;
  Inc(LxN);
  If O > 4092 Then
  Begin
    LxF^[LxN].Pg := P + 1; LxF^[LxN].Off := O - 4096; LxF^[LxN].Kind := Kind; LxF^[LxN].A := A; LxF^[LxN].B := B;
    Inc(LxN);
  End;
  If (Obj = 2) And (SrcOfs + 4 > LxMaxData) Then LxMaxData := SrcOfs + 4;
End;

Function LxRecLen(Var F : TLxFix) : LongInt;
Begin
  Case F.Kind Of
    0 : LxRecLen := 9;
    1 : If F.B < 256 Then LxRecLen := 6 Else LxRecLen := 7;
  Else LxRecLen := 7;
  End;
End;

Procedure WriteLX(Const ModName : String);
Var CodeBase, DataBase, StackBase, CodeLen, DataLen, DataUsed, IatSz, StackSz, IatOfs : LongInt;
    NDataPg, NPages, I, J, K, V, Obj, Pg, Tgt : LongInt;
    PgCnt, PgStart, Order : PLongArr;
    H, ObjTabOfs, PgTabOfs, ResNameOfs, EntOfs, FixPgOfs, FixRecOfs, ImpModOfs, ImpProcOfs : LongInt;
    LoaderEnd, FixEnd, DataPagesOfs, NonResOfs, FixRecLen : LongInt;
    ModNames : Array[0..15] Of LongInt; NMods : LongInt; ModIdx : PLongArr;
    ImpTab : TBuf; ProcOfs : PLongArr; U, NoLx : String; Ord_ : LongInt;
Begin
  LxN := 0; LxMaxData := 0;
  CodeLen := CodeB.Len;
  If CodeLen < 1 Then CodeLen := 1;
  CodeBase := $10000;
  IatSz := AlignUp(4 * (ImpCnt + 1), 16);
  DataBase := CodeBase + AlignUp(CodeLen, 65536);
  { objet 2 : IAT, donnees, zone a zero }
  IatOfs := 0;
  DataLen := IatSz + AlignUp(DataB.Len, 16) + BssSize;
  StackSz := AlignUp(Opt.StackSize, 4096);
  If StackSz < $10000 Then StackSz := $10000;
  StackBase := DataBase + AlignUp(DataLen + 16, 65536);
  NCodePg := AlignUp(CodeLen, 4096) Div 4096;
  CodeVA := CodeBase;
  DataVA := DataBase + IatSz;
  BssVA := DataVA + AlignUp(DataB.Len, 16);
  ImpVA := DataBase;
  ApplyRel;
  { corrections : valeur absolue, puis enregistrement LX interne }
  For I := 0 To FixCnt - 1 Do
  Begin
    If Fix^[I].Kind = FX_REL32 Then Continue;
    If Fix^[I].InData Then V := FixTarget(Fix^[I], BufGetD(DataB, Fix^[I].Ofs))
    Else V := FixTarget(Fix^[I], BufGetD(CodeB, Fix^[I].Ofs));
    If (Fix^[I].Kind = FX_FUNC) Or (Fix^[I].Kind = FX_CODE) Then Begin Obj := 1; Tgt := V - CodeBase; End
    Else Begin Obj := 2; Tgt := V - DataBase; End;
    If Fix^[I].InData Then
    Begin
      BufPutD(DataB, Fix^[I].Ofs, V);
      LxAdd(2, IatSz + Fix^[I].Ofs, 0, Obj, Tgt);
    End
    Else
    Begin
      BufPutD(CodeB, Fix^[I].Ofs, V);
      LxAdd(1, Fix^[I].Ofs, 0, Obj, Tgt);
    End;
  End;
  { importations : modules, ordinaux ou noms }
  NMods := 0;
  GetMem(ModIdx, (ImpCnt + 1) * 4);
  GetMem(ProcOfs, (ImpCnt + 1) * 4);
  BufInit(ImpTab);
  BufB(ImpTab, 0);
  NoLx := '';
  For I := 0 To ImpCnt - 1 Do
  Begin
    K := -1;
    For J := 0 To NMods - 1 Do If ModNames[J] = ImpDll^[I] Then K := J;
    If K < 0 Then Begin ModNames[NMods] := ImpDll^[I]; K := NMods; Inc(NMods); End;
    ModIdx^[I] := K + 1;
    Ord_ := 0;
    If NameOf(ImpDll^[I]) = 'DOSCALLS' Then Ord_ := DosOrdinal(NameOf(ImpName^[I]));
    If Ord_ > 0 Then LxAdd(2, I * 4, 1, K + 1, Ord_)
    Else
    Begin
      ProcOfs^[I] := ImpTab.Len;
      BufB(ImpTab, Length(NameOf(ImpName^[I])));
      BufStr(ImpTab, NameOf(ImpName^[I]));
      LxAdd(2, I * 4, 2, K + 1, ProcOfs^[I]);
      If NameOf(ImpDll^[I]) = 'DOSCALLS' Then NoLx := NoLx + ' ' + NameOf(ImpName^[I]);
    End;
  End;
  If (NoLx <> '') And Opt.Verbose Then OutLine('PL1C: importations absentes d''OS/2 :' + NoLx);
  { pages de donnees utiles }
  DataUsed := DataB.Len;
  While (DataUsed > 0) And (DataB.P^[DataUsed - 1] = 0) Do Dec(DataUsed);
  DataUsed := IatSz + DataUsed;
  If DataUsed < LxMaxData Then DataUsed := LxMaxData;
  If DataUsed < 4 Then DataUsed := 4;
  NDataPg := AlignUp(DataUsed, 4096) Div 4096;
  NPages := NCodePg + NDataPg;
  { tri par page }
  GetMem(PgCnt, (NPages + 2) * 4); GetMem(PgStart, (NPages + 2) * 4); GetMem(Order, (LxN + 1) * 4);
  For I := 0 To NPages + 1 Do PgCnt^[I] := 0;
  For I := 0 To LxN - 1 Do If (LxF^[I].Pg >= 0) And (LxF^[I].Pg < NPages) Then Inc(PgCnt^[LxF^[I].Pg]);
  K := 0;
  For I := 0 To NPages - 1 Do Begin PgStart^[I] := K; K := K + PgCnt^[I]; PgCnt^[I] := 0; End;
  For I := 0 To LxN - 1 Do
    If (LxF^[I].Pg >= 0) And (LxF^[I].Pg < NPages) Then
    Begin
      Order^[PgStart^[LxF^[I].Pg] + PgCnt^[LxF^[I].Pg]] := I;
      Inc(PgCnt^[LxF^[I].Pg]);
    End;
  { tables }
  H := $80;
  ObjTabOfs := $C4;
  PgTabOfs := ObjTabOfs + 3 * 24;
  ResNameOfs := PgTabOfs + NPages * 8;
  U := UpStr(ModName);
  If Length(U) > 8 Then U := Copy(U, 1, 8);
  EntOfs := ResNameOfs + 1 + Length(U) + 2 + 1;
  LoaderEnd := EntOfs + 1;
  FixPgOfs := LoaderEnd;
  FixRecOfs := FixPgOfs + (NPages + 1) * 4;
  FixRecLen := 0;
  For I := 0 To LxN - 1 Do FixRecLen := FixRecLen + LxRecLen(LxF^[I]);
  ImpModOfs := FixRecOfs + FixRecLen;
  ImpProcOfs := ImpModOfs;
  For I := 0 To NMods - 1 Do ImpProcOfs := ImpProcOfs + 1 + Length(NameOf(ModNames[I]));
  FixEnd := ImpProcOfs + ImpTab.Len;
  DataPagesOfs := AlignUp(H + FixEnd, 512);
  NonResOfs := DataPagesOfs + CodeLen + DataUsed;
  BufInit(OutB);
  { MZ }
  OW($5A4D); OW($80); OW(1); OW(0); OW(4); OW($10); OW($FFFF);
  OW(0); OW($B8); OW(0); OW(0); OW(0); OW($40); OW(0);
  OPad($3C); OD(H);
  OPad($40);
  OB($0E); OB($1F); OB($BA); OW($000E); OB($B4); OB($09); OB($CD); OB($21);
  OB($B8); OW($4C01); OB($CD); OB($21);
  OStr('Ce programme exige OS/2.'#13#10'$');
  OPad(H);
  { LX }
  OB(Ord('L')); OB(Ord('X')); OB(0); OB(0);
  OD(0); OW(2); OW(1); OD(0);
  OD($00000200);
  OD(NPages);
  OD(1); OD(EntryCode);
  OD(3); OD(StackSz);
  OD(4096); OD(0);
  OD(FixEnd - FixPgOfs); OD(0);
  OD(LoaderEnd - ObjTabOfs); OD(0);
  OD(ObjTabOfs); OD(3);
  OD(PgTabOfs); OD(0);
  OD(ResNameOfs); OD(0);
  OD(ResNameOfs); OD(EntOfs);
  OD(0); OD(0);
  OD(FixPgOfs); OD(FixRecOfs);
  OD(ImpModOfs); OD(NMods);
  OD(ImpProcOfs); OD(0);
  OD(DataPagesOfs); OD(0);
  OD(NonResOfs); OD(1 + 8 + 2 + 1); OD(0);
  OD(2);
  OD(0); OD(0); OD(0); OD(0);
  OD(0); OD(StackSz);
  OPad(H + ObjTabOfs);
  { objets }
  OD(CodeLen); OD(CodeBase); OD($2005); OD(1); OD(NCodePg); OD(0);
  OD(AlignUp(DataLen + 16, 4096)); OD(DataBase); OD($2003); OD(NCodePg + 1); OD(NDataPg); OD(0);
  OD(StackSz); OD(StackBase); OD($2003); OD(NPages); OD(0); OD(0);
  { pages }
  For I := 0 To NCodePg - 1 Do
  Begin
    OD(I * 4096);
    If I < NCodePg - 1 Then OW(4096) Else OW(CodeLen - I * 4096);
    OW(0);
  End;
  For I := 0 To NDataPg - 1 Do
  Begin
    OD(CodeLen + I * 4096);
    If I < NDataPg - 1 Then OW(4096) Else OW(DataUsed - I * 4096);
    OW(0);
  End;
  { noms residents, points d'entree }
  OB(Length(U)); OStr(U); OW(0); OB(0);
  OB(0);
  { corrections }
  K := 0;
  For Pg := 0 To NPages Do
  Begin
    OD(K);
    If Pg < NPages Then
      For J := PgStart^[Pg] To PgStart^[Pg] + PgCnt^[Pg] - 1 Do K := K + LxRecLen(LxF^[Order^[J]]);
  End;
  For Pg := 0 To NPages - 1 Do
    For J := PgStart^[Pg] To PgStart^[Pg] + PgCnt^[Pg] - 1 Do
    Begin
      I := Order^[J];
      OB($07);
      Case LxF^[I].Kind Of
        0 : Begin OB($10); OW(LxF^[I].Off And $FFFF); OB(LxF^[I].A); OD(LxF^[I].B); End;
        1 :
          If LxF^[I].B < 256 Then Begin OB($81); OW(LxF^[I].Off And $FFFF); OB(LxF^[I].A); OB(LxF^[I].B); End
          Else Begin OB($01); OW(LxF^[I].Off And $FFFF); OB(LxF^[I].A); OW(LxF^[I].B); End;
      Else
        Begin OB($02); OW(LxF^[I].Off And $FFFF); OB(LxF^[I].A); OW(LxF^[I].B); End;
      End;
    End;
  For I := 0 To NMods - 1 Do Begin OB(Length(NameOf(ModNames[I]))); OStr(NameOf(ModNames[I])); End;
  For I := 0 To ImpTab.Len - 1 Do OB(ImpTab.P^[I]);
  OPad(DataPagesOfs);
  { pages : code, puis IAT et donnees }
  BufNeed(OutB, CodeLen + DataUsed + 64);
  Move(CodeB.P^[0], OutB.P^[OutB.Len], CodeB.Len); OutB.Len := OutB.Len + CodeB.Len;
  OPad(DataPagesOfs + CodeLen);
  OPad(DataPagesOfs + CodeLen + IatSz);
  For I := 0 To DataUsed - IatSz - 1 Do
    If I < DataB.Len Then OB(DataB.P^[I]) Else OB(0);
  { noms non residents }
  OB(8); OStr('OS2-Zero'); OW(0); OB(0);
End;

{ ---------------- fichier MZ (MS-DOS, 8086) ---------------- }
{ Image : amorce (a 0), code (chaque fonction alignee sur 16), donnees.  }
{ Apres l'image (memoire minimale demandee) : zone a zero (DS), pile     }
{ (SS), puis le tas jusqu'au sommet de la memoire (PSP:[2]).             }
{ Chaque mot de segment (pointeur long, appel long) a une relocation.    }

Var
  MzRel : PLongArr;
  MzRelCnt, MzRelCap : LongInt;
  MzCodeOfs, MzDataOfs, MzBssSeg : LongInt;

Procedure MzRelAdd(P : LongInt);
Begin
  If MzRelCnt >= MzRelCap Then Grow(Pointer(MzRel), MzRelCap, MzRelCnt + 1, 4);
  MzRel^[MzRelCnt] := P;
  Inc(MzRelCnt);
End;

{ pointeur long (segment:deplacement, segment relatif a l'image) }
Function FarTarget(Kind, T, Stored : LongInt) : LongInt;
Var Lin, Sg, Of_ : LongInt;
Begin
  Sg := 0; Of_ := 0;
  Case Kind Of
    FX_FUNC :
      Begin
        If (T <= 0) Or (T > FnCnt) Or (Fn^[T]^.Code < 0) Then Fatal('fonction non produite : ' + IStr(T));
        Sg := (MzCodeOfs + Fn^[T]^.Code) Shr 4;
        Of_ := Stored;
      End;
    FX_DATA :
      Begin
        Lin := MzDataOfs + Stored;
        Sg := Lin Shr 4;
        Of_ := Lin And 15;
      End;
    FX_BSS : Begin Sg := MzBssSeg; Of_ := Stored; End;
  Else
    Fatal('correction impossible pour la cible DOS : ' + IStr(Kind));
  End;
  FarTarget := (Sg Shl 16) Or (Of_ And $FFFF);
End;

Var
  Stub : TBuf;
  SRel : Array[0..15] Of LongInt;
  NSRel : LongInt;

Procedure SB(X : LongInt); Begin BufB(Stub, X); End;
Procedure SW(X : LongInt); Begin BufW(Stub, X); End;
Procedure SRelW(X : LongInt); Begin SRel[NSRel] := Stub.Len; Inc(NSRel); SW(X); End;

Procedure WriteMZ;
Var I, K, V, P, Base, Kind, Stored : LongInt;
    ImgLen, BssPar, StkSz, StkSeg, HeapSeg, HdrLen, FileLen, MinAlloc, PNoFpu, PMsg : LongInt;
    InD : Boolean;
Begin
  MzRelCnt := 0;
  If BssSize > 65536 Then
  Begin
    ErrorNoPos('Trop de variables statiques pour MS-DOS : ' + IStr(BssSize) + ' octets (64 Ko au plus)');
    Exit;
  End;
  StkSz := Opt.StackSize;
  If StkSz > 65520 Then StkSz := 65520;
  StkSz := StkSz And Not 15;
  { emplacements : l'amorce est ecrite deux fois (tailles, puis valeurs) }
  MzCodeOfs := 0; MzBssSeg := 0; HeapSeg := 0; MzDataOfs := 0;
  For K := 1 To 2 Do
  Begin
    BufInit(Stub);
    NSRel := 0;
    SB($8C); SB($C3);                                  { mov bx, es (PSP) }
    SB($B8); SRelW(MzBssSeg);                          { mov ax, zone a zero }
    SB($8E); SB($D8); SB($8E); SB($C0);                { mov ds, ax ; mov es, ax }
    SB($31); SB($FF);                                  { xor di, di }
    SB($B9); SW((AlignUp(BssSize, 2) Shr 1) And $FFFF); { mov cx, mots }
    SB($31); SB($C0); SB($FC);                         { xor ax, ax ; cld }
    If BssSize > 0 Then Begin SB($F3); SB($AB); End;  { rep stosw }
    SB($89); SB($1E); SW(StartB + 2);                  { mov [StartB+2], bx : PSP:0000 }
    SB($8E); SB($C3);                                  { mov es, bx }
    SB($26); SB($A1); SW(2);                           { mov ax, es:[2] : sommet }
    SB($A3); SW(HeapEndB + 2);
    SB($C7); SB($06); SW(HeapPtrB + 2); SRelW(HeapSeg);
    PNoFpu := 0;
    If Fpu86 Then
    Begin
      SB($DB); SB($E3);                                { fninit }
      SB($B9); SW(64); SB($E2); SB($FE);               { attente }
      SB($C7); SB($06); SW(FpTmpB); SW($5A5A);
      SB($DD); SB($3E); SW(FpTmpB);                    { fnstsw [tmp] }
      SB($B9); SW(64); SB($E2); SB($FE);
      SB($80); SB($3E); SW(FpTmpB); SB(0);             { cmp byte [tmp], 0 }
      SB($75); PNoFpu := Stub.Len; SB(0);              { jne pas de coprocesseur }
      SB($C7); SB($06); SW(FpTmpB); SW($027F);
      SB($9B); SB($D9); SB($2E); SW(FpTmpB);           { fldcw [tmp] }
    End;
    SB($EA); SW(0); SRelW((MzCodeOfs + EntryCode) Shr 4);   { jmp far entree }
    If PNoFpu > 0 Then
    Begin
      Stub.P^[PNoFpu] := Stub.Len - (PNoFpu + 1);
      SB($0E); SB($1F);                                { push cs ; pop ds }
      SB($BA); PMsg := Stub.Len; SW(0);                { mov dx, message }
      SB($B4); SB($09); SB($CD); SB($21);
      SB($B8); SW($4C01); SB($CD); SB($21);
      BufPutW(Stub, PMsg, Stub.Len);
      BufStr(Stub, 'Ce programme demande un coprocesseur arithm' + #130 + 'tique (8087 ou mieux).' + #13#10'$');
    End;
    MzCodeOfs := AlignUp(Stub.Len, 16);
    MzDataOfs := AlignUp(MzCodeOfs + CodeB.Len, 16);
    ImgLen := MzDataOfs + DataB.Len;
    MzBssSeg := AlignUp(ImgLen, 16) Shr 4;
    BssPar := AlignUp(BssSize, 16) Shr 4;
    StkSeg := MzBssSeg + BssPar;
    HeapSeg := StkSeg + (StkSz Shr 4);
  End;
  If HeapSeg > $9000 Then
  Begin
    ErrorNoPos('Programme trop gros pour MS-DOS : ' + IStr(HeapSeg * 16) + ' octets sans le tas (576 Ko au plus)');
    Exit;
  End;
  CodeVA := MzCodeOfs; DataVA := MzDataOfs; BssVA := MzBssSeg * 16;
  { corrections }
  For I := 0 To FixCnt - 1 Do
  Begin
    Kind := Fix^[I].Kind;
    InD := Fix^[I].InData;
    If InD Then Base := MzDataOfs Else Base := MzCodeOfs;
    P := Fix^[I].Ofs;
    If Kind >= FXW_LO Then
    Begin
      If (Kind And 31 = FX_DATA) Or (Kind And 31 = FX_BSS) Then V := FarTarget(Kind And 31, 0, Fix^[I].Target)
      Else V := FarTarget(Kind And 31, Fix^[I].Target, 0);
      If Kind >= FXW_HI Then
      Begin
        If InD Then BufPutW(DataB, P, V Shr 16) Else BufPutW(CodeB, P, V Shr 16);
        MzRelAdd(Base + P);
      End
      Else If InD Then BufPutW(DataB, P, V And $FFFF) Else BufPutW(CodeB, P, V And $FFFF);
    End
    Else
    Begin
      If InD Then Stored := BufGetD(DataB, P) Else Stored := BufGetD(CodeB, P);
      V := FarTarget(Kind, Fix^[I].Target, Stored);
      If InD Then BufPutD(DataB, P, V) Else BufPutD(CodeB, P, V);
      MzRelAdd(Base + P + 2);
    End;
  End;
  For I := 0 To NSRel - 1 Do MzRelAdd(SRel[I]);
  If MzRelCnt > 65535 Then
  Begin
    ErrorNoPos('Programme trop gros pour MS-DOS : ' + IStr(MzRelCnt) + ' relocations (65535 au plus)');
    Exit;
  End;
  HdrLen := AlignUp(28 + 4 * MzRelCnt, 16);
  FileLen := HdrLen + ImgLen;
  MinAlloc := (AlignUp(ImgLen, 16) - ImgLen) Div 16 + BssPar + (StkSz Shr 4) + 256;
  BufInit(OutB);
  OW($5A4D); OW(FileLen Mod 512); OW((FileLen + 511) Div 512); OW(MzRelCnt);
  OW(HdrLen Shr 4); OW(MinAlloc); OW($FFFF); OW(StkSeg); OW(StkSz);
  OW(0); OW(0); OW(0); OW($1C); OW(0);
  For I := 0 To MzRelCnt - 1 Do Begin OW(MzRel^[I] And 15); OW(MzRel^[I] Shr 4); End;
  OPad(HdrLen);
  BufNeed(OutB, ImgLen + 16);
  Move(Stub.P^[0], OutB.P^[OutB.Len], Stub.Len); OutB.Len := OutB.Len + Stub.Len;
  OPad(HdrLen + MzCodeOfs);
  Move(CodeB.P^[0], OutB.P^[OutB.Len], CodeB.Len); OutB.Len := OutB.Len + CodeB.Len;
  OPad(HdrLen + MzDataOfs);
  If DataB.Len > 0 Then Begin Move(DataB.P^[0], OutB.P^[OutB.Len], DataB.Len); OutB.Len := OutB.Len + DataB.Len; End;
End;
{ ==================================================================== }
{ Partie 5 - Expressions : designateurs, operateurs, appels            }
{ ==================================================================== }
{ Une expression produit un element (TItem) : constante (valeur        }
{ connue, pliee a la compilation), valeur sur la pile, variable dont   }
{ la case est connue (IM_VAR : niveau, deplacement), variable dont     }
{ l'adresse est sur la pile (IM_REF), procedure, type ou procedure     }
{ standard. Le chargement est retarde (Load / LoadAddr) pour produire  }
{ le moins d'operations possible. Ordre d'evaluation : de gauche a     }
{ droite ; une constante a gauche d'une operation non commutative est  }
{ chargee apres l'operande de droite (case temporaire).                }
{ ==================================================================== }

Const
  IM_NONE = 0; IM_CONST = 1; IM_VAL = 2; IM_VAR = 3; IM_REF = 4; IM_PROC = 5;
  IM_TYPE = 6; IM_STD = 7;

  CL_OTHER = 0; CL_INT = 1; CL_REAL = 2; CL_SET = 3; CL_BOOL = 4; CL_CHAR = 5;
  CL_ENUM = 6; CL_PTR = 7; CL_ADDR = 8; CL_STR = 9; CL_PROC = 10;

  BIG_SET = 32;          { taille d'un grand ensemble (256 elements) }

Type
  TItem = Record
    Mode : LongInt;
    Typ : PType;
    IV : Int64;
    RV : Double;
    SL : LongInt;
    Lev, Ofs : LongInt;
    Obj : PObj;
    IsOpen : Boolean;      { tableau ouvert : case de HIGH }
    HLev, HOfs : LongInt;
    Ln, Cl : LongInt;
  End;

Var
  DesigWrite : Boolean;    { le designateur en cours sera modifie }
  StrTypes : Array[0..255] Of PType;

Procedure Expression(Var X : TItem); Forward;
Procedure CallProc(Var X : TItem; WantResult : Boolean); Forward;
Procedure StdProc(Var X : TItem; IsFunc : Boolean); Forward;

{ type d'un litteral chaine de longueur N }
Function StrType(N : LongInt) : PType;
Var T : PType;
Begin
  If (N <= 255) And (StrTypes[N] <> Nil) Then Begin StrType := StrTypes[N]; Exit; End;
  T := NewType(TF_STR, N + 1);
  T^.Lo := N;
  T^.Base := TyChar;
  If N <= 255 Then StrTypes[N] := T;
  StrType := T;
End;

Procedure ItemInit(Var X : TItem);
Begin
  FillChar(X, SizeOf(X), 0);
  X.Typ := TyNone;
  X.Ln := CurLn; X.Cl := CurCl;
End;

Procedure ConstInt(Var X : TItem; T : PType; V : Int64);
Begin
  X.Mode := IM_CONST;
  X.Typ := T;
  X.IV := V;
  X.SL := 0;
End;

Function TClass(T : PType) : LongInt;
Begin
  T := BaseOf(T);
  TClass := CL_OTHER;
  If T = Nil Then Exit;
  Case T^.Form Of
    TF_INT, TF_CARD, TF_ZINT, TF_LINT, TF_LCARD : TClass := CL_INT;
    TF_REAL, TF_LREAL, TF_ZREAL : TClass := CL_REAL;
    TF_SET : TClass := CL_SET;
    TF_BOOL : TClass := CL_BOOL;
    TF_CHAR : TClass := CL_CHAR;
    TF_ENUM : TClass := CL_ENUM;
    TF_POINTER, TF_NIL, TF_OPAQUE : TClass := CL_PTR;
    TF_ADDR, TF_WORD : TClass := CL_ADDR;
    TF_STR : TClass := CL_STR;
    TF_PROC : TClass := CL_PROC;
  End;
End;

Function IsBigSet(T : PType) : Boolean;
Begin
  IsBigSet := (T <> Nil) And (T^.Form = TF_SET) And (T^.Size > 4);
End;

Function IsStrConst(Var X : TItem) : Boolean;
Begin
  IsStrConst := (X.Mode = IM_CONST) And (X.Typ <> Nil) And (X.Typ^.Form = TF_STR);
End;

{ caractere constant : CHAR ou chaine d'un caractere }
Function IsCharConst(Var X : TItem) : Boolean;
Begin
  IsCharConst := (X.Mode = IM_CONST) And ((TClass(X.Typ) = CL_CHAR) Or
    (IsStrConst(X) And (X.Typ^.Lo <= 1)));
End;

Function IsCharArray(T : PType) : Boolean;
Begin
  IsCharArray := (T <> Nil) And (T^.Form In [TF_ARRAY, TF_OPEN]) And (BaseOf(T^.Base) <> Nil) And
    (BaseOf(T^.Base)^.Form = TF_CHAR);
End;

{ ---------------- compatibilite des types ---------------- }

Function SameProcSig(A, B : PType) : Boolean; Forward;

{ memes types (au sens de l'identite, ou equivalents) }
Function SameType(A, B : PType) : Boolean;
Begin
  SameType := False;
  If (A = Nil) Or (B = Nil) Then Begin SameType := True; Exit; End;
  If A = B Then Begin SameType := True; Exit; End;
  If (A^.Form = TF_OPEN) And (B^.Form = TF_OPEN) Then Begin SameType := SameType(A^.Base, B^.Base); Exit; End;
  If (A^.Form = TF_PROC) And (B^.Form = TF_PROC) Then Begin SameType := SameProcSig(A, B); Exit; End;
  If (A^.Form In [TF_INT, TF_CARD, TF_BOOL, TF_CHAR, TF_REAL, TF_LREAL, TF_ADDR, TF_WORD, TF_BYTE]) And
     (A^.Form = B^.Form) And (A^.Size = B^.Size) And (A^.Name = B^.Name) Then SameType := True;
  If (A^.Form = TF_ADDR) And (B^.Form = TF_ADDR) Then SameType := True;
End;

Function SameProcSig(A, B : PType) : Boolean;
Var P, Q : PObj;
Begin
  SameProcSig := False;
  If A^.NPar <> B^.NPar Then Exit;
  If (A^.Ret = Nil) <> (B^.Ret = Nil) Then Exit;
  If (A^.Ret <> Nil) And Not SameType(A^.Ret, B^.Ret) Then Exit;
  P := A^.Fields; Q := B^.Fields;
  While (P <> Nil) And (Q <> Nil) Do
  Begin
    If P^.VarPar <> Q^.VarPar Then Exit;
    If Not SameType(P^.Typ, Q^.Typ) Then Exit;
    P := P^.Next; Q := Q^.Next;
  End;
  SameProcSig := True;
End;

{ compatibilite d'expression (operandes d'un operateur) }
Function ExprCompat(A, B : PType) : Boolean;
Var CA, CB : LongInt;
Begin
  ExprCompat := True;
  If (A = Nil) Or (B = Nil) Or (A = TyNone) Or (B = TyNone) Then Exit;
  A := BaseOf(A); B := BaseOf(B);
  If SameType(A, B) Then Exit;
  CA := TClass(A); CB := TClass(B);
  If (CA = CL_INT) And (CB = CL_INT) Then Exit;
  If (CA = CL_REAL) And (CB = CL_REAL) Then Exit;
  If (CA = CL_REAL) And (B^.Form = TF_ZINT) Then Exit;
  If (CB = CL_REAL) And (A^.Form = TF_ZINT) Then Exit;
  If (CA = CL_CHAR) And (CB = CL_STR) And (B^.Lo <= 1) Then Exit;
  If (CB = CL_CHAR) And (CA = CL_STR) And (A^.Lo <= 1) Then Exit;
  If (CA = CL_STR) And (CB = CL_STR) Then Exit;
  If (CA In [CL_PTR, CL_ADDR, CL_PROC]) And (B^.Form = TF_NIL) Then Exit;
  If (CB In [CL_PTR, CL_ADDR, CL_PROC]) And (A^.Form = TF_NIL) Then Exit;
  If (CA = CL_ADDR) And (CB In [CL_PTR, CL_INT, CL_ADDR]) Then Exit;
  If (CB = CL_ADDR) And (CA In [CL_PTR, CL_INT, CL_ADDR]) Then Exit;
  ExprCompat := False;
End;

{ ---------------- chargement ---------------- }

Procedure LocalSlotFor(VK : LongInt; Var Ofs, Mem, Sz : LongInt);
Begin
  If VK = VK_R8 Then Begin Mem := M_R8; Sz := 8; End Else Begin Mem := M_I4; Sz := 4; End;
  Ofs := LocalAlloc(8, 4);
End;

{ donnees constantes d'un grand ensemble (32 octets) }
Function BigSetData(Var Bits : Array Of LongInt) : LongInt;
Var I, O : LongInt;
Begin
  BufAlign(DataB, 4);
  O := DataB.Len;
  For I := 0 To 7 Do BufD(DataB, Bits[I]);
  BigSetData := O;
End;

{ valeur scalaire sur la pile }
Procedure Load(Var X : TItem);
Var T : PType; F : LongInt;
Begin
  T := X.Typ;
  Case X.Mode Of
    IM_CONST :
      Begin
        If IsRealT(T) Then PushReal(X.RV)
        Else If IsStrConst(X) Then
        Begin
          If T^.Lo <= 1 Then Emit(IR_PUSHI, LongInt(X.IV), 0, 0)
          Else Begin ErrorAt(X.Ln, X.Cl, 'cha' + #140 + 'ne utilis' + #130 + 'e comme valeur scalaire'); Emit(IR_PUSHI, 0, 0, 0); End;
        End
        Else If IsBigSet(T) Then
        Begin
          ErrorAt(X.Ln, X.Cl, 'ensemble utilis' + #130 + ' comme valeur scalaire');
          Emit(IR_PUSHI, 0, 0, 0);
        End
        Else Emit(IR_PUSHI, LongInt(X.IV And $FFFFFFFF), 0, 0);
      End;
    IM_VAR :
      Begin
        If IsStructT(T) Then
        Begin
          ErrorAt(X.Ln, X.Cl, 'tableau ou article utilis' + #130 + ' comme valeur scalaire');
          Emit(IR_PUSHI, 0, 0, 0);
        End
        Else LoadSlot(X.Lev, X.Ofs, MemOfT(T), T^.Size);
      End;
    IM_REF :
      Begin
        If IsStructT(T) Then
        Begin
          ErrorAt(X.Ln, X.Cl, 'tableau ou article utilis' + #130 + ' comme valeur scalaire');
          Emit(IR_POP, 4, 0, 0);
          Emit(IR_PUSHI, 0, 0, 0);
        End
        Else Emit(IR_LDIND, 0, MemOfT(T), MemSize(MemOfT(T), T^.Size));
      End;
    IM_PROC :
      Begin
        If X.Obj^.PLev > 1 Then ErrorAt(X.Ln, X.Cl, 'une proc' + #130 + 'dure locale ne peut pas servir de valeur');
        If (X.Obj^.ExtImp > 0) Or (X.Obj^.Intr > 0) Then
          ErrorAt(X.Ln, X.Cl, 'une proc' + #130 + 'dure externe ne peut pas servir de valeur');
        F := X.Obj^.Fn;
        Emit(IR_PUSHFN, F, 0, 0);
        X.Typ := X.Obj^.Typ;
      End;
    IM_VAL : ;
    IM_TYPE : Begin ErrorAt(X.Ln, X.Cl, 'type utilis' + #130 + ' comme valeur'); Emit(IR_PUSHI, 0, 0, 0); End;
    IM_STD : Begin ErrorAt(X.Ln, X.Cl, 'proc' + #130 + 'dure standard utilis' + #130 + 'e comme valeur'); Emit(IR_PUSHI, 0, 0, 0); End;
  Else
    Emit(IR_PUSHI, 0, 0, 0);
  End;
  X.Mode := IM_VAL;
End;

{ adresse sur la pile }
Procedure LoadAddr(Var X : TItem);
Var T, VK, Mem, Sz : LongInt;
Begin
  Case X.Mode Of
    IM_VAR : PushSlotAddr(X.Lev, X.Ofs);
    IM_REF : ;
    IM_CONST :
      Begin
        If IsStrConst(X) Then Emit(IR_PUSHDATA, StrData(X.SL), 0, 0)
        Else If IsBigSet(X.Typ) Then Emit(IR_PUSHDATA, X.Ofs, 0, 0)
        Else
        Begin
          { constante scalaire : dans une case temporaire }
          VK := VKOf(X.Typ);
          LocalSlotFor(VK, T, Mem, Sz);
          Load(X);
          Emit(IR_STLOC, T, Mem, Sz);
          Emit(IR_LDLOCA, T, 0, 0);
        End;
      End;
    IM_VAL :
      Begin
        VK := VKOf(X.Typ);
        LocalSlotFor(VK, T, Mem, Sz);
        If X.Typ^.Form = TF_REAL Then
        Begin
          Emit(IR_STLOC, T, M_R4, 4);
        End
        Else Emit(IR_STLOC, T, Mem, Sz);
        Emit(IR_LDLOCA, T, 0, 0);
      End;
  Else
    ErrorAt(X.Ln, X.Cl, 'variable attendue');
    Emit(IR_PUSHI, 0, 0, 0);
  End;
  X.Mode := IM_REF;
End;

{ ---------------- controles a l'execution ---------------- }

Function ChecksOn : Boolean;
Begin
  ChecksOn := G.Checks And (NoEmit = 0);
End;

{ valeur (I4) au sommet : (v - Lo) non signe <= (Hi - Lo), sinon routine Nm }
Procedure RangeCheckIR(Lo, Hi : Int64; Const Nm : String);
Var L : LongInt;
Begin
  If Not ChecksOn Then Exit;
  L := NewLabel;
  Emit(IR_DUP, 4, 0, 0);
  If Lo <> 0 Then Emit(IR_ADDI, LongInt(-Lo), 0, 0);
  Emit(IR_PUSHI, LongInt((Hi - Lo) And $FFFFFFFF), 0, 0);
  Emit4(IR_JCMP, L, CC_LE, OK_U4, 0);
  CallRtIR(Nm, VK_NONE);
  EmitLabel(L);
End;

{ controle d'affectation d'une valeur de type S a une case de type T }
Procedure AssignCheck(S, T : PType);
Var SLo, SHi, TLo, THi : Int64; BS, BT : PType;
Begin
  If Not ChecksOn Then Exit;
  BS := BaseOf(S); BT := BaseOf(T);
  If (BS = Nil) Or (BT = Nil) Then Exit;
  If Not IsOrdinal(T) Then Exit;
  If Not IsOrdinal(S) Then Exit;
  OrdBounds(S, SLo, SHi);
  OrdBounds(T, TLo, THi);
  If (T^.Form <> TF_SUBR) And (BT^.Form In [TF_INT, TF_CARD]) And (BT^.Size = 4) Then
  Begin
    { INTEGER <- CARDINAL ou CARDINAL <- INTEGER : 0 <= v <= 7FFFFFFFh }
    If (BT^.Form = TF_CARD) And (BS^.Form In [TF_INT]) Then RangeCheckIR(0, $7FFFFFFF, 'RangeError')
    Else If (BT^.Form = TF_INT) And (BS^.Form In [TF_CARD]) Then RangeCheckIR(0, $7FFFFFFF, 'RangeError');
    Exit;
  End;
  If (SLo >= TLo) And (SHi <= THi) And ((BS^.Form = BT^.Form) Or (SLo >= 0)) Then Exit;
  RangeCheckIR(TLo, THi, 'RangeError');
End;

{ ---------------- conversions de constantes ---------------- }

Function ConstReal(Var X : TItem) : Double;
Begin
  If IsRealT(X.Typ) Then ConstReal := X.RV Else ConstReal := X.IV;
End;

{ constante entiere -> reelle }
Procedure ToRealConst(Var X : TItem; T : PType);
Begin
  If (X.Mode = IM_CONST) And Not IsRealT(X.Typ) Then
  Begin
    X.RV := X.IV;
    X.Typ := T;
  End;
End;

Function InRange32(V : Int64; T : PType) : Boolean;
Var Lo, Hi : Int64;
Begin
  If BaseOf(T)^.Form = TF_ZINT Then Begin InRange32 := (V >= -2147483647 - 1) And (V <= $FFFFFFFF); Exit; End;
  OrdBounds(T, Lo, Hi);
  InRange32 := (V >= Lo) And (V <= Hi);
End;

{ ---------------- compatibilite d'affectation et conversion ---------------- }

{ X (expression) affectable a une case de type T ? }
Function AssignOK(T : PType; Var X : TItem) : Boolean;
Var S : PType; CT, CS : LongInt;
Begin
  AssignOK := True;
  S := X.Typ;
  If (T = Nil) Or (S = Nil) Or (T = TyNone) Or (S = TyNone) Then Exit;
  If X.Mode = IM_PROC Then
  Begin
    AssignOK := ((T^.Form = TF_PROC) And SameProcSig(T, X.Obj^.Typ)) Or (T^.Form In [TF_ADDR, TF_WORD]);
    Exit;
  End;
  If SameType(T, S) Then Exit;
  If SameType(BaseOf(T), BaseOf(S)) Then Exit;
  CT := TClass(T); CS := TClass(S);
  If (CT = CL_INT) And (CS = CL_INT) Then Exit;
  If (CT = CL_REAL) And (CS = CL_REAL) Then Exit;
  If (CT = CL_REAL) And (BaseOf(S)^.Form = TF_ZINT) Then Exit;
  If (CT = CL_CHAR) And IsCharConst(X) Then Exit;
  If (CT In [CL_PTR, CL_PROC]) And (S^.Form = TF_NIL) Then Exit;
  If (CT = CL_ADDR) And (CS In [CL_PTR, CL_ADDR, CL_INT, CL_PROC]) Then Exit;
  If (CT = CL_PTR) And (CS = CL_ADDR) Then Exit;
  If (T^.Form = TF_WORD) And (S^.Size = 4) And Not IsStructT(S) Then Exit;
  If (T^.Form = TF_BYTE) And (S^.Size = 1) Then Exit;
  If (T^.Form In [TF_ARRAY]) And IsCharArray(T) And IsStrConst(X) And (X.Typ^.Lo <= T^.Size) Then Exit;
  If (T^.Form = TF_ARRAY) And IsCharArray(T) And IsCharConst(X) Then Exit;
  If (CT = CL_SET) And (CS = CL_SET) And (X.Mode = IM_CONST) And (T^.Size = S^.Size) And (S = TyBitset) Then Exit;
  AssignOK := False;
End;

{ X -> valeur de type T sur la pile (affectation, parametre valeur, RETURN) }
Procedure CoerceLoad(Var X : TItem; T : PType);
Var BT : PType;
Begin
  If Not AssignOK(T, X) Then
    ErrorAt(X.Ln, X.Cl, 'types incompatibles : ' + TypeName(X.Typ) + ' au lieu de ' + TypeName(T));
  BT := BaseOf(T);
  If X.Mode = IM_CONST Then
  Begin
    If IsRealT(T) Then
    Begin
      ToRealConst(X, T);
      If (T^.Form = TF_REAL) And ((X.RV > 3.4028235E38) Or (X.RV < -3.4028235E38)) Then
        ErrorAt(X.Ln, X.Cl, 'constante trop grande pour REAL');
      PushReal(X.RV);
    End
    Else If IsStrConst(X) And (TClass(T) = CL_CHAR) Then
      Emit(IR_PUSHI, LongInt(X.IV), 0, 0)
    Else
    Begin
      If IsOrdinal(T) And IsOrdinal(X.Typ) Then
      Begin
        If Not InRange32(X.IV, T) Then
          ErrorAt(X.Ln, X.Cl, 'valeur ' + I64Str(X.IV) + ' hors de l''intervalle de ' + TypeName(T));
      End;
      Load(X);
    End;
    X.Mode := IM_VAL;
    X.Typ := T;
    Exit;
  End;
  Load(X);
  If IsOrdinal(T) Then AssignCheck(X.Typ, T);
  X.Typ := T;
End;

{ ---------------- designateurs ---------------- }

{ element pour une variable }
Procedure VarItem(O : PObj; Var X : TItem);
Begin
  X.Typ := O^.Typ;
  X.Obj := O;
  X.IsOpen := False;
  If (O^.Typ <> Nil) And (O^.Typ^.Form = TF_OPEN) Then
  Begin
    X.IsOpen := True;
    X.HLev := O^.Lev; X.HOfs := O^.Ofs2;
    If DesigWrite And O^.IsPar And Not O^.VarPar And Not O^.CopyPar And (O^.Orig <> Nil) Then
    Begin
      O^.Orig^.NeedCopy := True;
      G.Restart := True;
    End;
  End;
  If O^.Indir Then
  Begin
    LoadSlot(O^.Lev, O^.Ofs, M_I4, 4);
    X.Mode := IM_REF;
  End
  Else
  Begin
    X.Mode := IM_VAR;
    X.Lev := O^.Lev; X.Ofs := O^.Ofs;
  End;
End;

{ l'indice qui suit est-il une constante evidente ? }
Function ConstIndexAhead : Boolean;
Var O : PObj;
Begin
  ConstIndexAhead := False;
  If Not (TKAt(1) In [T_RBRACK, T_COMMA]) Then Exit;
  If TK In [T_INT, T_CHR] Then Begin ConstIndexAhead := True; Exit; End;
  If (TK = T_STR) And (TokV^[TP] <= 1) Then Begin ConstIndexAhead := True; Exit; End;
  If TK = T_ID Then
  Begin
    O := Resolve(Lookup(TokN^[TP]));
    If (O <> Nil) And (O^.Kind = OB_CONST) Then ConstIndexAhead := True;
  End;
End;

Procedure ConstantOf(O : PObj; Var X : TItem);
Begin
  X.Mode := IM_CONST;
  X.Typ := O^.Typ;
  X.IV := O^.IV;
  X.RV := O^.RV;
  X.SL := O^.SL;
  X.Ofs := O^.Ofs;
  X.Obj := O;
End;

Procedure Selectors(Var X : TItem);
Var F : PObj; Y : TItem; T, ET : PType; Lo, Hi, Esz, L : LongInt; SaveW, CI : Boolean;
Begin
  While TK In [T_DOT, T_LBRACK, T_CARET] Do
  Begin
    If (X.Mode <> IM_VAR) And (X.Mode <> IM_REF) Then
    Begin
      If X.Mode <> IM_NONE Then Err('s' + #130 + 'lecteur sur une valeur qui n''est pas une variable');
      NextTok;
      If TK = T_ID Then NextTok;
      X.Mode := IM_NONE;
      Continue;
    End;
    T := X.Typ;
    If Accept(T_DOT) Then
    Begin
      L := ExpectId;
      If (T = Nil) Or (T^.Form <> TF_RECORD) Then
      Begin
        If T <> TyNone Then Err('''.'' sur une variable qui n''est pas un article');
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      F := FindField(T, L);
      If F = Nil Then
      Begin
        ErrorAt(TokLn^[TP - 1], TokCl^[TP - 1], 'champ ''' + DispOf(L) + ''' inconnu dans ' + TypeName(T));
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      If X.Mode = IM_VAR Then X.Ofs := X.Ofs + F^.Ofs
      Else If F^.Ofs <> 0 Then Emit(IR_ADDI, F^.Ofs, 0, 0);
      X.Typ := F^.Typ;
      X.IsOpen := False;
    End
    Else If Accept(T_CARET) Then
    Begin
      If (T = Nil) Or Not (T^.Form In [TF_POINTER, TF_ADDR]) Then
      Begin
        If T <> TyNone Then Err('''^'' sur une variable qui n''est pas un pointeur');
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      Load(X);
      If ChecksOn Then Emit(IR_NULLCHK, 0, 0, 0);
      X.Mode := IM_REF;
      If T^.Base = Nil Then X.Typ := TyByte Else X.Typ := T^.Base;
      X.IsOpen := False;
    End
    Else
    Begin
      NextTok;   { [ }
      Repeat
        T := X.Typ;
        If (T = Nil) Or Not (T^.Form In [TF_ARRAY, TF_OPEN]) Then
        Begin
          If T <> TyNone Then Err('''['' sur une variable qui n''est pas un tableau');
          SaveW := DesigWrite; DesigWrite := False;
          Inc(NoEmit);
          Expression(Y);
          Dec(NoEmit);
          DesigWrite := SaveW;
          X.Mode := IM_NONE; X.Typ := TyNone;
          Continue;
        End;
        ET := T^.Base;
        Esz := ET^.Size;
        CI := (T^.Form = TF_ARRAY) And ConstIndexAhead;
        If Not CI And (X.Mode = IM_VAR) Then LoadAddr(X);
        SaveW := DesigWrite; DesigWrite := False;
        ItemInit(Y);
        Expression(Y);
        DesigWrite := SaveW;
        If T^.Form = TF_ARRAY Then
        Begin
          Lo := T^.Lo; Hi := T^.Hi;
          If Not ExprCompat(Y.Typ, T^.Index) And Not (IsCharConst(Y) And (TClass(T^.Index) = CL_CHAR)) Then
            ErrorAt(Y.Ln, Y.Cl, 'type d''indice incorrect : ' + TypeName(Y.Typ) + ' au lieu de ' + TypeName(T^.Index));
          If Y.Mode = IM_CONST Then
          Begin
            If (Y.IV < Lo) Or (Y.IV > Hi) Then
              ErrorAt(Y.Ln, Y.Cl, 'indice ' + I64Str(Y.IV) + ' hors des bornes [' + IStr(Lo) + '..' + IStr(Hi) + ']');
            If X.Mode = IM_VAR Then X.Ofs := X.Ofs + LongInt(Y.IV - Lo) * Esz
            Else Emit(IR_ADDI, LongInt(Y.IV - Lo) * Esz, 0, 0);
          End
          Else
          Begin
            If X.Mode = IM_VAR Then
            Begin
              { indice constant prevu mais non constant : adresse sous l'indice }
              Load(Y);
              L := LocalAlloc(4, 4);
              Emit(IR_STLOC, L, M_I4, 4);
              LoadAddr(X);
              Emit(IR_LDLOC, L, M_I4, 4);
            End
            Else Load(Y);
            If Lo <> 0 Then Emit(IR_ADDI, -Lo, 0, 0);
            If ChecksOn Then RangeCheckIR(0, Int64(Hi) - Lo, 'IndexError');
            If Esz <> 1 Then
            Begin
              Emit(IR_PUSHI, Esz, 0, 0);
              Emit(IR_BIN, BO_MUL, OK_U4, 0);
            End;
            Emit(IR_BIN, BO_ADD, OK_U4, 0);
          End;
        End
        Else
        Begin
          { tableau ouvert : 0 <= i <= HIGH }
          If Not IsInt(Y.Typ) And Not ExprCompat(Y.Typ, TyCard) Then
            ErrorAt(Y.Ln, Y.Cl, 'indice entier attendu');
          Load(Y);
          If ChecksOn Then
          Begin
            L := NewLabel;
            Emit(IR_DUP, 4, 0, 0);
            LoadSlot(X.HLev, X.HOfs, M_I4, 4);
            Emit4(IR_JCMP, L, CC_LE, OK_U4, 0);
            CallRtIR('IndexError', VK_NONE);
            EmitLabel(L);
          End;
          If Esz <> 1 Then
          Begin
            Emit(IR_PUSHI, Esz, 0, 0);
            Emit(IR_BIN, BO_MUL, OK_U4, 0);
          End;
          Emit(IR_BIN, BO_ADD, OK_U4, 0);
        End;
        X.Typ := ET;
        X.IsOpen := False;
      Until Not Accept(T_COMMA);
      Expect(T_RBRACK);
    End;
  End;
End;

{ objet designe par un nom (eventuellement qualifie : M.x) }
Function QualObj(Var Name : LongInt) : PObj;
Var O, P : PObj; Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  Name := ExpectId;
  O := Resolve(Lookup(Name));
  If O = Nil Then
  Begin
    If Name > 0 Then ErrorAt(Ln, Cl, 'identificateur inconnu : ''' + DispOf(Name) + '''');
    QualObj := Nil;
    Exit;
  End;
  O^.Used := True;
  While (O^.Kind = OB_MODULE) And (TK = T_DOT) And (TKAt(1) = T_ID) Do
  Begin
    NextTok;
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    P := FindIn(O^.Scope, Name);
    If (P <> Nil) And (O <> SysMod) And Not P^.Exported And
       Not ((CurUnit > 0) And (Units[CurUnit]^.Obj = O)) Then P := Nil;
    If P = Nil Then
    Begin
      ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' n''est pas export' + #130 + ' par ' + DispOf(O^.Name));
      QualObj := Nil;
      Exit;
    End;
    O := Resolve(P);
    O^.Used := True;
  End;
  QualObj := O;
End;

Procedure Designator(Var X : TItem);
Var Name, K : LongInt; O, F : PObj;
Begin
  ItemInit(X);
  If TK <> T_ID Then
  Begin
    Err('identificateur attendu au lieu de ' + Found(TK));
    Exit;
  End;
  Name := TokN^[TP];
  { champs des instructions WITH ouvertes }
  For K := WithN DownTo 1 Do
  Begin
    F := FindField(WithTyp[K], Name);
    If F <> Nil Then
    Begin
      NextTok;
      If WithStatic[K] Then
      Begin
        X.Mode := IM_VAR;
        X.Lev := WithLev[K]; X.Ofs := WithOfs[K] + F^.Ofs;
      End
      Else
      Begin
        LoadSlot(WithLev[K], WithOfs[K], M_I4, 4);
        If F^.Ofs <> 0 Then Emit(IR_ADDI, F^.Ofs, 0, 0);
        X.Mode := IM_REF;
      End;
      X.Typ := F^.Typ;
      Selectors(X);
      Exit;
    End;
  End;
  O := QualObj(Name);
  If O = Nil Then
  Begin
    X.Mode := IM_NONE;
    Selectors(X);
    Exit;
  End;
  X.Obj := O;
  Case O^.Kind Of
    OB_CONST : ConstantOf(O, X);
    OB_TYPE : Begin X.Mode := IM_TYPE; X.Typ := O^.Typ; End;
    OB_VAR : VarItem(O, X);
    OB_PROC : Begin X.Mode := IM_PROC; X.Typ := O^.Typ; End;
    OB_STD : X.Mode := IM_STD;
    OB_MODULE :
      Begin
        Err('module ''' + DispOf(O^.Name) + ''' utilis' + #130 + ' comme valeur');
        X.Mode := IM_NONE;
      End;
  Else X.Mode := IM_NONE;
  End;
  Selectors(X);
End;

{ ---------------- ensembles ---------------- }

{ ensemble constant : element V (verifie) }
Procedure SetBitConst(Var Bits : Array Of LongInt; V : Int64; Var Ok : Boolean);
Begin
  If (V < 0) Or (V > 255) Then Begin Ok := False; Exit; End;
  Bits[V Shr 5] := Bits[V Shr 5] Or (LongInt(1) Shl (V And 31));
End;

{ constructeur d'ensemble (accolades) de type T (TK = accolade ouvrante) }
Procedure SetConstructor(Var X : TItem; T : PType);
Var Bits : Array[0..7] Of LongInt; Y, Z : TItem; Big, AnyVar, Ok : Boolean;
    I, Tmp, BLo, BHi : LongInt; Lo, Hi : Int64; V : Int64;
Begin
  ItemInit(X);
  For I := 0 To 7 Do Bits[I] := 0;
  Big := IsBigSet(T);
  AnyVar := False;
  Tmp := 0;
  OrdBounds(T^.Base, Lo, Hi);
  BLo := LongInt(Lo); BHi := LongInt(Hi);
  Expect(T_LBRACE);
  If Not Big Then Emit(IR_PUSHI, 0, 0, 0)
  Else
  Begin
    Tmp := LocalAlloc(BIG_SET, 4);
    Emit(IR_LDLOCA, Tmp, 0, 0);
    Emit(IR_MEMZERO, BIG_SET, 0, 0);
  End;
  If TK <> T_RBRACE Then
  Repeat
    ItemInit(Y);
    Expression(Y);
    If Not ExprCompat(Y.Typ, T^.Base) And Not (IsCharConst(Y) And (TClass(T^.Base) = CL_CHAR)) Then
      ErrorAt(Y.Ln, Y.Cl, 'type d''' + #130 + 'l' + #130 + 'ment incorrect : ' + TypeName(Y.Typ));
    If Accept(T_DOTDOT) Then
    Begin
      ItemInit(Z);
      If Y.Mode <> IM_CONST Then
      Begin
        If Not Big Then Load(Y) Else Begin Emit(IR_LDLOCA, Tmp, 0, 0); Load(Y); End;
      End;
      Expression(Z);
      If (Y.Mode = IM_CONST) And (Z.Mode = IM_CONST) Then
      Begin
        If (Y.IV < BLo) Or (Z.IV > BHi) Then ErrorAt(Y.Ln, Y.Cl, #130 + 'l' + #130 + 'ment hors de l''intervalle de l''ensemble');
        Ok := True;
        V := Y.IV;
        While (V <= Z.IV) And Ok Do Begin SetBitConst(Bits, V, Ok); Inc(V); End;
      End
      Else
      Begin
        AnyVar := True;
        If Y.Mode = IM_CONST Then
        Begin
          { a..b : a constant charge apres b }
          Load(Z);
          I := LocalAlloc(4, 4);
          Emit(IR_STLOC, I, M_I4, 4);
          If Big Then Emit(IR_LDLOCA, Tmp, 0, 0);
          Load(Y);
          Emit(IR_LDLOC, I, M_I4, 4);
        End
        Else Load(Z);
        If Not Big Then
        Begin
          CallRtIR('SetRange', VK_I4);
          Emit(IR_BIN, BO_OR, OK_U4, 0);
        End
        Else CallRtIR('BigInclRange', VK_NONE);
      End;
    End
    Else If Y.Mode = IM_CONST Then
    Begin
      If (Y.IV < BLo) Or (Y.IV > BHi) Then ErrorAt(Y.Ln, Y.Cl, #130 + 'l' + #130 + 'ment hors de l''intervalle de l''ensemble')
      Else Begin Ok := True; SetBitConst(Bits, Y.IV, Ok); End;
    End
    Else
    Begin
      AnyVar := True;
      If Not Big Then
      Begin
        Load(Y);
        If ChecksOn Then RangeCheckIR(BLo, BHi, 'RangeError');
        I := LocalAlloc(4, 4);
        Emit(IR_STLOC, I, M_I4, 4);
        Emit(IR_PUSHI, 1, 0, 0);
        Emit(IR_LDLOC, I, M_I4, 4);
        Emit(IR_BIN, BO_SHL, OK_U4, 0);
        Emit(IR_BIN, BO_OR, OK_U4, 0);
      End
      Else
      Begin
        I := LocalAlloc(4, 4);
        Load(Y);
        Emit(IR_STLOC, I, M_I4, 4);
        Emit(IR_LDLOCA, Tmp, 0, 0);
        Emit(IR_LDLOC, I, M_I4, 4);
        CallRtIR('BigIncl', VK_NONE);
      End;
    End;
  Until Not Accept(T_COMMA);
  Expect(T_RBRACE);
  X.Typ := T;
  If Not AnyVar Then
  Begin
    { tout est constant : rien a produire }
    If Not Big Then Emit(IR_POP, 4, 0, 0);
    X.Mode := IM_CONST;
    If Big Then
    Begin
      X.Ofs := BigSetData(Bits);
      X.Lev := -1;
    End
    Else X.IV := Int64(Bits[0]) And $FFFFFFFF;
    Exit;
  End;
  If Not Big Then
  Begin
    If Bits[0] <> 0 Then
    Begin
      Emit(IR_PUSHI, Bits[0], 0, 0);
      Emit(IR_BIN, BO_OR, OK_U4, 0);
    End;
    X.Mode := IM_VAL;
  End
  Else
  Begin
    For I := 0 To 7 Do
      If Bits[I] <> 0 Then
      Begin
        Emit(IR_LDLOCA, Tmp + 4 * I, 0, 0);
        Emit(IR_DUP, 4, 0, 0);
        Emit(IR_LDIND, 0, M_I4, 4);
        Emit(IR_PUSHI, Bits[I], 0, 0);
        Emit(IR_BIN, BO_OR, OK_U4, 0);
        Emit(IR_STIND, 0, M_I4, 4);
      End;
    Emit(IR_LDLOCA, Tmp, 0, 0);
    X.Mode := IM_REF;
  End;
End;

{ suppression du NoEmit pour les constantes inutiles : rien }

{ ---------------- operateurs ---------------- }

Function ResultIntType(A, B : PType) : PType;
Begin
  A := BaseOf(A); B := BaseOf(B);
  If A^.Form = TF_ZINT Then ResultIntType := B
  Else If B^.Form = TF_ZINT Then ResultIntType := A
  Else If A = B Then ResultIntType := A
  Else If (A^.Form = TF_ADDR) Or (B^.Form = TF_ADDR) Then ResultIntType := TyAddr
  Else If (A^.Form = TF_INT) Or (B^.Form = TF_INT) Then ResultIntType := TyInt
  Else ResultIntType := A;
End;

Function OpKindOf(T : PType) : LongInt;
Begin
  T := BaseOf(T);
  If IsRealT(T) Then OpKindOf := OK_R8
  Else If (T^.Form In [TF_INT, TF_ZINT]) Or ((T^.Form = TF_ENUM) And False) Then OpKindOf := OK_I4
  Else OpKindOf := OK_U4;
End;

{ plie une operation entiere sur des constantes }
Function FoldInt(Op : LongInt; A, B : Int64; T : PType; Var R : Int64; Ln, Cl : LongInt) : Boolean;
Var Q : Int64;
Begin
  FoldInt := True;
  Case Op Of
    T_PLUS : R := A + B;
    T_MINUS : R := A - B;
    T_STAR : R := A * B;
    K_DIV, K_MOD :
      Begin
        If B = 0 Then
        Begin
          ErrorAt(Ln, Cl, 'division par z' + #130 + 'ro dans une expression constante');
          R := 0; Exit;
        End;
        Q := A Div B;
        If ((A Mod B) <> 0) And ((A < 0) <> (B < 0)) Then Q := Q - 1;
        If Op = K_DIV Then R := Q Else R := A - Q * B;
      End;
  End;
  If (R < -2147483647 - 1) Or (R > $FFFFFFFF) Then
  Begin
    ErrorAt(Ln, Cl, 'd' + #130 + 'bordement dans une expression constante');
    R := 0;
    FoldInt := False;
  End
  Else If (BaseOf(T)^.Form = TF_INT) And (R > 2147483647) Then
    ErrorAt(Ln, Cl, 'd' + #130 + 'bordement (INTEGER) dans une expression constante')
  Else If (BaseOf(T)^.Form = TF_CARD) And (R < 0) Then
    ErrorAt(Ln, Cl, 'r' + #130 + 'sultat n' + #130 + 'gatif (CARDINAL) dans une expression constante');
End;

Function FoldReal(Op : LongInt; A, B : Double; Var R : Double; Ln, Cl : LongInt) : Boolean;
Begin
  FoldReal := True;
  R := 0;
  If (Abs(A) > 1.0E300) Or (Abs(B) > 1.0E300) Then
  Begin
    If (Op = T_STAR) Or ((Op = T_SLASH) And (Abs(B) < 1)) Or (Op = T_PLUS) Or (Op = T_MINUS) Then
    Begin
      ErrorAt(Ln, Cl, 'd' + #130 + 'bordement dans une expression constante r' + #130 + 'elle');
      FoldReal := False;
      Exit;
    End;
  End;
  Case Op Of
    T_PLUS : R := A + B;
    T_MINUS : R := A - B;
    T_STAR :
      If (Abs(A) > 1) And (Abs(B) > 1.0E308 / Abs(A)) Then
      Begin
        ErrorAt(Ln, Cl, 'd' + #130 + 'bordement dans une expression constante r' + #130 + 'elle');
        FoldReal := False;
      End
      Else R := A * B;
    T_SLASH :
      If B = 0 Then
      Begin
        ErrorAt(Ln, Cl, 'division par z' + #130 + 'ro dans une expression constante');
        FoldReal := False;
      End
      Else If (Abs(B) < 1) And (Abs(A) > Abs(B) * 1.0E308) Then
      Begin
        ErrorAt(Ln, Cl, 'd' + #130 + 'bordement dans une expression constante r' + #130 + 'elle');
        FoldReal := False;
      End
      Else R := A / B;
  End;
End;

{ operation sur des grands ensembles (adresses a, b sur la pile) : resultat dans une case }
Procedure BigSetOp(Op : LongInt; Var X : TItem);
Var Tmp : LongInt;
Begin
  Tmp := LocalAlloc(BIG_SET, 4);
  Emit(IR_LDLOCA, Tmp, 0, 0);
  Emit(IR_PUSHI, Op, 0, 0);
  CallRtIR('BigSetOp', VK_NONE);
  Emit(IR_LDLOCA, Tmp, 0, 0);
  X.Mode := IM_REF;
End;

{ empile l'operande gauche (s'il n'est pas constant) avant de lire la droite }
Procedure PrepLeft(Var X : TItem);
Begin
  If X.Mode = IM_CONST Then Exit;
  If X.Mode In [IM_NONE] Then Exit;
  If IsBigSet(X.Typ) Then LoadAddr(X)
  Else If X.Mode = IM_PROC Then Load(X)
  Else If Not IsStructT(X.Typ) Then Load(X);
End;

{ X op Y (X prepare par PrepLeft) }
Procedure BinOp(Op : LongInt; Var X, Y : TItem);
Var CX, CY, Kind, BO, T1, Mem, Sz : LongInt; RT : PType; R : Int64; D : Double;
    Commut, Big : Boolean; Ln, Cl : LongInt;
Begin
  Ln := X.Ln; Cl := X.Cl;
  If (X.Mode = IM_NONE) Or (Y.Mode = IM_NONE) Or (X.Typ = TyNone) Or (Y.Typ = TyNone) Then
  Begin
    If Y.Mode In [IM_CONST] Then Inc(NoEmit);
    If Y.Mode In [IM_CONST] Then Dec(NoEmit);
    X.Mode := IM_NONE; X.Typ := TyNone;
    Exit;
  End;
  CX := TClass(X.Typ); CY := TClass(Y.Typ);
  { types }
  RT := Nil;
  If (CX = CL_INT) And (CY = CL_INT) Then RT := ResultIntType(X.Typ, Y.Typ)
  Else If ((CX = CL_ADDR) And (CY In [CL_INT, CL_ADDR])) Or ((CY = CL_ADDR) And (CX = CL_INT)) Then
  Begin
    RT := TyAddr;
    If (CX = CL_ADDR) And (CY = CL_ADDR) And (Op = T_MINUS) Then RT := TyInt;
  End
  Else If (CX = CL_REAL) And (CY = CL_REAL) Then
  Begin
    If (BaseOf(X.Typ)^.Form = TF_LREAL) Or (BaseOf(Y.Typ)^.Form = TF_LREAL) Then RT := TyLReal
    Else If (BaseOf(X.Typ)^.Form = TF_REAL) Or (BaseOf(Y.Typ)^.Form = TF_REAL) Then RT := TyReal
    Else RT := TyZReal;
  End
  Else If (CX = CL_REAL) And (BaseOf(Y.Typ)^.Form = TF_ZINT) Then RT := BaseOf(X.Typ)
  Else If (CY = CL_REAL) And (BaseOf(X.Typ)^.Form = TF_ZINT) Then RT := BaseOf(Y.Typ)
  Else If (CX = CL_SET) And (CY = CL_SET) Then
  Begin
    If Not SameType(X.Typ, Y.Typ) Then ErrorAt(Ln, Cl, 'ensembles de types diff' + #130 + 'rents');
    RT := X.Typ;
  End;
  If RT = Nil Then
  Begin
    ErrorAt(Ln, Cl, 'op' + #130 + 'rande incompatible avec ''' + TokName(Op) + ''' : ' + TypeName(X.Typ) + ' et ' + TypeName(Y.Typ));
    If Y.Mode <> IM_CONST Then
    Begin
      { equilibrer la pile }
    End;
    X.Mode := IM_NONE; X.Typ := TyNone;
    Exit;
  End;
  If (Op In [K_DIV, K_MOD]) And Not (TClass(RT) In [CL_INT, CL_ADDR]) Then
  Begin
    ErrorAt(Ln, Cl, 'DIV et MOD demandent des entiers');
    X.Mode := IM_NONE; X.Typ := TyNone;
    Exit;
  End;
  If (Op = T_SLASH) And Not (TClass(RT) In [CL_REAL, CL_SET]) Then
  Begin
    ErrorAt(Ln, Cl, '''/'' demande des r' + #130 + 'els (utiliser DIV pour les entiers)');
    X.Mode := IM_NONE; X.Typ := TyNone;
    Exit;
  End;
  Big := IsBigSet(RT);
  { constantes }
  If (X.Mode = IM_CONST) And (Y.Mode = IM_CONST) And Not Big Then
  Begin
    If TClass(RT) = CL_REAL Then
    Begin
      If FoldReal(Op, ConstReal(X), ConstReal(Y), D, Ln, Cl) Then ;
      X.RV := D;
    End
    Else If TClass(RT) = CL_SET Then
    Begin
      Case Op Of
        T_PLUS : X.IV := X.IV Or Y.IV;
        T_STAR : X.IV := X.IV And Y.IV;
        T_MINUS : X.IV := X.IV And Not Y.IV;
        T_SLASH : X.IV := X.IV Xor Y.IV;
      End;
      X.IV := X.IV And $FFFFFFFF;
    End
    Else
    Begin
      If FoldInt(Op, X.IV, Y.IV, RT, R, Ln, Cl) Then ;
      X.IV := R;
    End;
    X.Typ := RT;
    Exit;
  End;
  If Big Then
  Begin
    If X.Mode = IM_CONST Then
    Begin
      { constante a gauche : adresse apres celle de droite }
      LoadAddr(Y);
      T1 := LocalAlloc(4, 4);
      Emit(IR_STLOC, T1, M_I4, 4);
      LoadAddr(X);
      Emit(IR_LDLOC, T1, M_I4, 4);
    End
    Else LoadAddr(Y);
    Case Op Of
      T_PLUS : BigSetOp(1, X);
      T_STAR : BigSetOp(2, X);
      T_MINUS : BigSetOp(3, X);
      T_SLASH : BigSetOp(4, X);
    End;
    X.Typ := RT;
    Exit;
  End;
  Kind := OpKindOf(RT);
  If TClass(RT) = CL_REAL Then Begin ToRealConst(X, RT); ToRealConst(Y, RT); End;
  Commut := Op In [T_PLUS, T_STAR];
  If X.Mode = IM_CONST Then
  Begin
    Load(Y);
    If Commut Then Load(X)
    Else
    Begin
      LocalSlotFor(VKOf(RT), T1, Mem, Sz);
      Emit(IR_STLOC, T1, Mem, Sz);
      Load(X);
      Emit(IR_LDLOC, T1, Mem, Sz);
    End;
  End
  Else Load(Y);
  If TClass(RT) = CL_SET Then
  Begin
    Case Op Of
      T_PLUS : Emit(IR_BIN, BO_OR, OK_U4, 0);
      T_STAR : Emit(IR_BIN, BO_AND, OK_U4, 0);
      T_MINUS : Begin Emit(IR_UN, UO_NOT, OK_U4, 0); Emit(IR_BIN, BO_AND, OK_U4, 0); End;
      T_SLASH : Emit(IR_BIN, BO_XOR, OK_U4, 0);
    End;
  End
  Else If Kind = OK_R8 Then
  Begin
    Case Op Of
      T_PLUS : BO := BO_ADD;
      T_MINUS : BO := BO_SUB;
      T_STAR : BO := BO_MUL;
    Else BO := BO_DIV;
    End;
    Emit(IR_BIN, BO, OK_R8, 0);
  End
  Else
  Begin
    If (Op In [K_DIV, K_MOD]) And (Kind = OK_I4) Then
    Begin
      If Op = K_DIV Then CallRtIR('DivI', VK_I4) Else CallRtIR('ModI', VK_I4);
    End
    Else
    Begin
      Case Op Of
        T_PLUS : BO := BO_ADD;
        T_MINUS : BO := BO_SUB;
        T_STAR : BO := BO_MUL;
        K_DIV : BO := BO_DIV;
      Else BO := BO_REM;
      End;
      If (RT = TyAddr) Or Not ChecksOn Then Emit(IR_BIN, BO, Kind, 0)
      Else Emit(IR_BIN, BO, Kind, 1);
    End;
  End;
  X.Mode := IM_VAL;
  X.Typ := RT;
End;

{ - X }
Procedure Negate(Var X : TItem);
Var C : LongInt;
Begin
  C := TClass(X.Typ);
  If X.Mode = IM_CONST Then
  Begin
    If C = CL_REAL Then X.RV := -X.RV
    Else If C = CL_INT Then
    Begin
      X.IV := -X.IV;
      If BaseOf(X.Typ)^.Form = TF_CARD Then X.Typ := TyZInt;
      If X.IV < -2147483647 - 1 Then ErrorAt(X.Ln, X.Cl, 'd' + #130 + 'bordement dans une expression constante');
    End
    Else If C = CL_SET Then X.IV := (Not X.IV) And $FFFFFFFF
    Else ErrorAt(X.Ln, X.Cl, 'moins unaire sur un op' + #130 + 'rande non num' + #130 + 'rique');
    Exit;
  End;
  Load(X);
  If C = CL_REAL Then Emit(IR_UN, UO_NEG, OK_R8, 0)
  Else If C = CL_INT Then
  Begin
    If BaseOf(X.Typ)^.Form = TF_CARD Then X.Typ := TyInt;
    If ChecksOn Then Emit(IR_UN, UO_NEG, OK_I4, 1) Else Emit(IR_UN, UO_NEG, OK_I4, 0);
  End
  Else If C = CL_SET Then Emit(IR_UN, UO_NOT, OK_U4, 0)
  Else ErrorAt(X.Ln, X.Cl, 'moins unaire sur un op' + #130 + 'rande non num' + #130 + 'rique');
End;

{ ---------------- facteurs ---------------- }

{ T(x) : transfert de type }
Procedure TypeTransfer(T : PType; Var X : TItem);
Var Y : TItem; S : PType; Tmp : LongInt;
Begin
  Expect(T_LPAR);
  ItemInit(Y);
  Expression(Y);
  Expect(T_RPAR);
  S := Y.Typ;
  If IsStructT(T) Or IsStructT(S) Then
  Begin
    ErrorAt(Y.Ln, Y.Cl, 'transfert de type impossible vers ou depuis un type structur' + #130);
    X.Mode := IM_NONE; X.Typ := TyNone;
    Exit;
  End;
  X := Y;
  If Y.Mode = IM_CONST Then
  Begin
    If IsRealT(T) And Not IsRealT(S) Then Begin X.RV := Y.IV; End
    Else If Not IsRealT(T) And IsRealT(S) Then
    Begin
      ErrorAt(Y.Ln, Y.Cl, 'transfert d''une constante r' + #130 + 'elle vers ' + TypeName(T) + ' (utiliser TRUNC)');
      X.IV := 0;
    End
    Else If IsOrdinal(T) Or (TClass(T) In [CL_SET, CL_PTR, CL_ADDR]) Then
    Begin
      If IsStrConst(Y) Then X.SL := 0;
      X.IV := Y.IV And $FFFFFFFF;
      If (BaseOf(T)^.Form = TF_INT) And (X.IV > $7FFFFFFF) Then X.IV := X.IV - $100000000
      Else If T^.Size = 1 Then X.IV := X.IV And $FF
      Else If T^.Size = 2 Then X.IV := X.IV And $FFFF;
    End;
    X.Typ := T;
    Exit;
  End;
  Load(X);
  If IsRealT(T) <> IsRealT(S) Then
  Begin
    If IsRealT(S) And (T^.Size = 4) And (S^.Form = TF_REAL) Then
    Begin
      { bits d'un REAL }
      Tmp := LocalAlloc(4, 4);
      Emit(IR_STLOC, Tmp, M_R4, 4);
      Emit(IR_LDLOC, Tmp, M_I4, 4);
    End
    Else If IsRealT(T) And (T^.Form = TF_REAL) And (S^.Size = 4) Then
    Begin
      Tmp := LocalAlloc(4, 4);
      Emit(IR_STLOC, Tmp, M_I4, 4);
      Emit(IR_LDLOC, Tmp, M_R4, 4);
    End
    Else ErrorAt(Y.Ln, Y.Cl, 'transfert de type entre tailles diff' + #130 + 'rentes : ' + TypeName(S) + ' -> ' + TypeName(T));
  End
  Else If Not IsRealT(T) Then
  Begin
    If T^.Size = 1 Then Begin Emit(IR_PUSHI, $FF, 0, 0); Emit(IR_BIN, BO_AND, OK_U4, 0); End
    Else If T^.Size = 2 Then Begin Emit(IR_PUSHI, $FFFF, 0, 0); Emit(IR_BIN, BO_AND, OK_U4, 0); End;
  End
  Else If (T^.Form = TF_REAL) Then Emit(IR_CONV, C_R8, C_R4, 0);
  X.Mode := IM_VAL;
  X.Typ := T;
End;

Procedure Factor(Var X : TItem);
Var T : PType; N : LongInt; Ln, Cl : LongInt;
Begin
  ItemInit(X);
  Ln := CurLn; Cl := CurCl;
  Case TK Of
    T_INT : Begin ConstInt(X, TyZInt, TokV^[TP]); NextTok; End;
    T_CHR : Begin ConstInt(X, TyChar, TokV^[TP]); NextTok; End;
    T_REAL : Begin X.Mode := IM_CONST; X.Typ := TyZReal; X.RV := TokR^[TP]; NextTok; End;
    T_STR :
      Begin
        N := TokV^[TP];
        X.Mode := IM_CONST;
        X.SL := TokN^[TP];
        X.Typ := StrType(N);
        If N >= 1 Then X.IV := SPool^[SLitStart^[X.SL]] Else X.IV := 0;
        NextTok;
      End;
    T_LBRACE : SetConstructor(X, TyBitset);
    T_LPAR :
      Begin
        NextTok;
        Expression(X);
        Expect(T_RPAR);
      End;
    K_NOT, T_TILDE :
      Begin
        NextTok;
        Factor(X);
        If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(Ln, Cl, 'NOT demande un BOOLEAN');
        If X.Mode = IM_CONST Then X.IV := 1 - X.IV
        Else Begin Load(X); Emit(IR_BOOLNOT, 0, 0, 0); End;
      End;
    T_ID :
      Begin
        Designator(X);
        If X.Mode = IM_TYPE Then
        Begin
          T := X.Typ;
          If TK = T_LBRACE Then
          Begin
            If T^.Form <> TF_SET Then ErrorAt(Ln, Cl, TypeName(T) + ' n''est pas un type ensemble');
            If T^.Form = TF_SET Then SetConstructor(X, T) Else SetConstructor(X, TyBitset);
          End
          Else If TK = T_LPAR Then TypeTransfer(T, X)
          Else If Not (TK In [T_COMMA, T_RPAR]) Then Err('type utilis' + #130 + ' comme valeur');
        End
        Else If X.Mode = IM_STD Then StdProc(X, True)
        Else If (TK = T_LPAR) And ((X.Mode = IM_PROC) Or ((X.Mode In [IM_VAR, IM_REF]) And (X.Typ <> Nil) And (X.Typ^.Form = TF_PROC))) Then
          CallProc(X, True);
      End;
  Else
    Err('expression attendue au lieu de ' + Found(TK));
    If Not (TK In [T_SEMI, K_END, T_RPAR, T_RBRACK, K_THEN, K_DO, K_OF]) Then NextTok;
    X.Mode := IM_NONE;
  End;
  X.Ln := Ln; X.Cl := Cl;
End;

Procedure Term(Var X : TItem);
Var Y : TItem; Op, L1, L2 : LongInt;
Begin
  Factor(X);
  While TK In [T_STAR, T_SLASH, K_DIV, K_MOD, K_AND, T_AMP] Do
  Begin
    Op := TK;
    NextTok;
    If (Op = K_AND) Or (Op = T_AMP) Then
    Begin
      If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(X.Ln, X.Cl, 'AND demande des BOOLEAN');
      If X.Mode = IM_CONST Then
      Begin
        If X.IV = 0 Then
        Begin
          Inc(NoEmit); Factor(Y); Dec(NoEmit);
          X.Mode := IM_CONST; X.IV := 0;
        End
        Else
        Begin
          Factor(Y);
          If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, 'AND demande des BOOLEAN');
          Y.Typ := TyBool;
          X := Y;
        End;
      End
      Else
      Begin
        Load(X);
        L1 := NewLabel; L2 := NewLabel;
        Emit(IR_JF, L1, 0, 0);
        Factor(Y);
        If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, 'AND demande des BOOLEAN');
        Load(Y);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        Emit(IR_PUSHI, 0, 0, 0);
        EmitLabel(L2);
        X.Mode := IM_VAL;
      End;
      X.Typ := TyBool;
      Continue;
    End;
    PrepLeft(X);
    Factor(Y);
    BinOp(Op, X, Y);
  End;
End;

Procedure SimpleExpr(Var X : TItem);
Var Y : TItem; Op, L1, L2 : LongInt; Neg : Boolean;
Begin
  Neg := False;
  If TK = T_MINUS Then Begin Neg := True; NextTok; End
  Else If TK = T_PLUS Then NextTok;
  Term(X);
  If Neg Then Negate(X);
  While TK In [T_PLUS, T_MINUS, K_OR] Do
  Begin
    Op := TK;
    NextTok;
    If Op = K_OR Then
    Begin
      If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(X.Ln, X.Cl, 'OR demande des BOOLEAN');
      If X.Mode = IM_CONST Then
      Begin
        If X.IV <> 0 Then
        Begin
          Inc(NoEmit); Term(Y); Dec(NoEmit);
          X.Mode := IM_CONST; X.IV := 1;
        End
        Else
        Begin
          Term(Y);
          If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, 'OR demande des BOOLEAN');
          X := Y;
        End;
      End
      Else
      Begin
        Load(X);
        L1 := NewLabel; L2 := NewLabel;
        Emit(IR_JT, L1, 0, 0);
        Term(Y);
        If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, 'OR demande des BOOLEAN');
        Load(Y);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        Emit(IR_PUSHI, 1, 0, 0);
        EmitLabel(L2);
        X.Mode := IM_VAL;
      End;
      X.Typ := TyBool;
      Continue;
    End;
    PrepLeft(X);
    Term(Y);
    BinOp(Op, X, Y);
  End;
End;

Function RevCC(CC : LongInt) : LongInt;
Begin
  Case CC Of
    CC_LT : RevCC := CC_GT;
    CC_LE : RevCC := CC_GE;
    CC_GT : RevCC := CC_LT;
    CC_GE : RevCC := CC_LE;
  Else RevCC := CC;
  End;
End;

{ X rel Y }
Procedure Relation(Op : LongInt; Var X, Y : TItem);
Var CC, Kind, CX, CY, T1 : LongInt; R : Boolean; A, B : Double; Ln, Cl : LongInt; ST : PType;
Begin
  Ln := X.Ln; Cl := X.Cl;
  Case Op Of
    T_EQ : CC := CC_EQ;
    T_NE : CC := CC_NE;
    T_LT : CC := CC_LT;
    T_LE : CC := CC_LE;
    T_GT : CC := CC_GT;
  Else CC := CC_GE;
  End;
  If (X.Mode = IM_NONE) Or (Y.Mode = IM_NONE) Or (X.Typ = TyNone) Or (Y.Typ = TyNone) Then
  Begin
    X.Mode := IM_NONE; X.Typ := TyBool;
    Exit;
  End;
  If Op = K_IN Then
  Begin
    { element IN ensemble }
    ST := Y.Typ;
    If TClass(ST) <> CL_SET Then
    Begin
      ErrorAt(Y.Ln, Y.Cl, 'IN demande un ensemble');
      X.Mode := IM_NONE; X.Typ := TyBool;
      Exit;
    End;
    If Not ExprCompat(X.Typ, ST^.Base) And Not (IsCharConst(X) And (TClass(ST^.Base) = CL_CHAR)) Then
      ErrorAt(Ln, Cl, 'type d''' + #130 + 'l' + #130 + 'ment incompatible avec l''ensemble');
    If (X.Mode = IM_CONST) And (Y.Mode = IM_CONST) And Not IsBigSet(ST) Then
    Begin
      If (X.IV >= 0) And (X.IV <= 31) Then R := ((Y.IV Shr X.IV) And 1) <> 0 Else R := False;
      ConstInt(X, TyBool, Ord(R));
      Exit;
    End;
    If IsBigSet(ST) Then
    Begin
      If X.Mode = IM_CONST Then
      Begin
        LoadAddr(Y);
        Load(X);
        CallRtIR('BigInR', VK_I4);
      End
      Else
      Begin
        LoadAddr(Y);
        CallRtIR('BigIn', VK_I4);
      End;
    End
    Else
    Begin
      If X.Mode = IM_CONST Then
      Begin
        Load(Y);
        Load(X);
        Emit(IR_SWAP, 0, 0, 0);
      End
      Else Load(Y);
      CallRtIR('SmallIn', VK_I4);
    End;
    X.Mode := IM_VAL; X.Typ := TyBool;
    Exit;
  End;
  CX := TClass(X.Typ); CY := TClass(Y.Typ);
  If Not ExprCompat(X.Typ, Y.Typ) And Not ((CX = CL_PROC) And (Y.Mode = IM_PROC)) And
     Not ((CY = CL_PROC) And (X.Mode = IM_PROC)) And Not ((CX = CL_PROC) And (CY = CL_PROC)) Then
  Begin
    ErrorAt(Ln, Cl, 'comparaison de types incompatibles : ' + TypeName(X.Typ) + ' et ' + TypeName(Y.Typ));
    X.Mode := IM_NONE; X.Typ := TyBool;
    Exit;
  End;
  If (CX = CL_STR) And (CY = CL_STR) And IsCharConst(X) And IsCharConst(Y) Then Begin CX := CL_CHAR; CY := CL_CHAR; End;
  If (CX In [CL_STR]) Or (CY In [CL_STR]) Then
  Begin
    If Not (IsCharConst(X) Or IsCharConst(Y)) Or (CX = CY) Then
    Begin
      ErrorAt(Ln, Cl, 'comparaison de cha' + #140 + 'nes : utiliser Strings.Compare');
      X.Mode := IM_NONE; X.Typ := TyBool;
      Exit;
    End;
  End;
  If (CX = CL_SET) Or (CY = CL_SET) Then
  Begin
    If (CC In [CC_LT, CC_GT]) Then ErrorAt(Ln, Cl, '< et > ne s''appliquent pas aux ensembles');
    If IsBigSet(X.Typ) Then
    Begin
      If X.Mode = IM_CONST Then
      Begin
        LoadAddr(Y);
        T1 := LocalAlloc(4, 4);
        Emit(IR_STLOC, T1, M_I4, 4);
        LoadAddr(X);
        Emit(IR_LDLOC, T1, M_I4, 4);
      End
      Else LoadAddr(Y);
      Emit(IR_PUSHI, CC, 0, 0);
      CallRtIR('BigSetCmp', VK_I4);
      X.Mode := IM_VAL; X.Typ := TyBool;
      Exit;
    End;
    If (X.Mode = IM_CONST) And (Y.Mode = IM_CONST) Then
    Begin
      Case CC Of
        CC_EQ : R := X.IV = Y.IV;
        CC_NE : R := X.IV <> Y.IV;
        CC_LE : R := (X.IV And Not Y.IV) = 0;
      Else R := (Y.IV And Not X.IV) = 0;
      End;
      ConstInt(X, TyBool, Ord(R));
      Exit;
    End;
    If X.Mode = IM_CONST Then
    Begin
      Load(Y); Load(X); Emit(IR_SWAP, 0, 0, 0);
    End
    Else Load(Y);
    Case CC Of
      CC_EQ, CC_NE : Emit(IR_CMP, CC, OK_U4, 0);
      CC_LE :
        Begin
          Emit(IR_UN, UO_NOT, OK_U4, 0);
          Emit(IR_BIN, BO_AND, OK_U4, 0);
          Emit(IR_PUSHI, 0, 0, 0);
          Emit(IR_CMP, CC_EQ, OK_U4, 0);
        End;
    Else
      Emit(IR_SWAP, 0, 0, 0);
      Emit(IR_UN, UO_NOT, OK_U4, 0);
      Emit(IR_BIN, BO_AND, OK_U4, 0);
      Emit(IR_PUSHI, 0, 0, 0);
      Emit(IR_CMP, CC_EQ, OK_U4, 0);
    End;
    X.Mode := IM_VAL; X.Typ := TyBool;
    Exit;
  End;
  If ((CX In [CL_PTR, CL_ADDR, CL_PROC]) Or (CY In [CL_PTR, CL_ADDR, CL_PROC])) And Not (CC In [CC_EQ, CC_NE]) And
     Not ((CX = CL_ADDR) And (CY In [CL_ADDR, CL_INT])) And Not ((CY = CL_ADDR) And (CX In [CL_ADDR, CL_INT])) Then
    ErrorAt(Ln, Cl, 'seuls = et # s''appliquent aux pointeurs');
  If (CX = CL_REAL) Or (CY = CL_REAL) Then
  Begin
    Kind := OK_R8;
    ToRealConst(X, TyLReal); ToRealConst(Y, TyLReal);
  End
  Else If IsSignedT(X.Typ) And (IsSignedT(Y.Typ) Or (BaseOf(Y.Typ)^.Form = TF_ZINT)) Then Kind := OK_I4
  Else If IsSignedT(Y.Typ) And (BaseOf(X.Typ)^.Form = TF_ZINT) Then Kind := OK_I4
  Else If (BaseOf(X.Typ)^.Form = TF_INT) Or (BaseOf(Y.Typ)^.Form = TF_INT) Then Kind := OK_I4
  Else Kind := OK_U4;
  If (BaseOf(X.Typ)^.Form = TF_ZINT) And (BaseOf(Y.Typ)^.Form = TF_ZINT) Then Kind := OK_I4;
  If (X.Mode = IM_CONST) And (Y.Mode = IM_CONST) Then
  Begin
    If Kind = OK_R8 Then
    Begin
      A := X.RV; B := Y.RV;
      Case CC Of
        CC_EQ : R := A = B; CC_NE : R := A <> B; CC_LT : R := A < B;
        CC_LE : R := A <= B; CC_GT : R := A > B;
      Else R := A >= B;
      End;
    End
    Else
    Begin
      Case CC Of
        CC_EQ : R := X.IV = Y.IV; CC_NE : R := X.IV <> Y.IV; CC_LT : R := X.IV < Y.IV;
        CC_LE : R := X.IV <= Y.IV; CC_GT : R := X.IV > Y.IV;
      Else R := X.IV >= Y.IV;
      End;
    End;
    ConstInt(X, TyBool, Ord(R));
    Exit;
  End;
  If X.Mode = IM_CONST Then
  Begin
    Load(Y);
    Load(X);
    CC := RevCC(CC);
  End
  Else Load(Y);
  Emit(IR_CMP, CC, Kind, 0);
  X.Mode := IM_VAL; X.Typ := TyBool;
End;

Procedure Expression(Var X : TItem);
Var Y : TItem; Op : LongInt;
Begin
  SimpleExpr(X);
  If TK In [T_EQ, T_NE, T_LT, T_LE, T_GT, T_GE, K_IN] Then
  Begin
    Op := TK;
    NextTok;
    If Op = K_IN Then
    Begin
      If X.Mode <> IM_CONST Then Load(X);
    End
    Else If IsBigSet(X.Typ) Then
    Begin
      If X.Mode <> IM_CONST Then LoadAddr(X);
    End
    Else PrepLeft(X);
    SimpleExpr(Y);
    Relation(Op, X, Y);
  End;
End;

{ expression constante (sans code) }
Procedure ConstExpr(Var X : TItem);
Var Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  Inc(NoEmit);
  Expression(X);
  Dec(NoEmit);
  If (X.Mode <> IM_CONST) And (X.Mode <> IM_NONE) Then
  Begin
    ErrorAt(Ln, Cl, 'expression constante attendue');
    X.Mode := IM_NONE;
  End;
End;
{ ==================================================================== }
{ Partie 6 - Appels, procedures standard, instructions                 }
{ ==================================================================== }
{ Appel : les arguments sont empiles de gauche a droite (valeur I4 ou  }
{ R8 ; adresse pour VAR et pour les tableaux et articles passes par    }
{ valeur, que l'appele recopie ; adresse puis HIGH pour un tableau     }
{ ouvert), puis le lien statique d'une procedure imbriquee ; l'appele  }
{ depile ses arguments (RET n). Procedures externes (EXTERNAL) :       }
{ IR_CALLIMP (convention C sous OS/2, stdcall sous Windows).           }
{ ==================================================================== }

{ un argument pour le parametre formel F }
Procedure PassArg(F : PObj);
Var A : TItem; T, ET, AT : PType; Esz, Tmp, I, N, SL : LongInt; SaveW : Boolean;
Begin
  T := F^.Typ;
  ItemInit(A);
  SaveW := DesigWrite;
  If T^.Form = TF_OPEN Then
  Begin
    ET := T^.Base;
    DesigWrite := F^.VarPar;
    Expression(A);
    DesigWrite := SaveW;
    AT := A.Typ;
    If (ET^.Form In [TF_BYTE, TF_WORD]) Or ((ET^.Form = TF_ADDR) And False) Then
    Begin
      { ARRAY OF BYTE / WORD : n'importe quelle variable }
      If A.Mode = IM_NONE Then Begin Emit(IR_PUSHI, 0, 0, 0); Emit(IR_PUSHI, 0, 0, 0); Exit; End;
      If A.IsOpen Then
      Begin
        { tableau ouvert : (HIGH + 1) * taille de l'element / taille }
        LoadAddr(A);
        LoadSlot(A.HLev, A.HOfs, M_I4, 4);
        Emit(IR_ADDI, 1, 0, 0);
        If AT^.Base^.Size <> 1 Then Begin Emit(IR_PUSHI, AT^.Base^.Size, 0, 0); Emit(IR_BIN, BO_MUL, OK_U4, 0); End;
        If ET^.Size <> 1 Then Begin Emit(IR_PUSHI, ET^.Size, 0, 0); Emit(IR_BIN, BO_DIV, OK_U4, 0); End;
        Emit(IR_ADDI, -1, 0, 0);
        Exit;
      End;
      If IsStrConst(A) Then N := A.Typ^.Lo + 1 Else N := AT^.Size;
      If F^.VarPar And Not (A.Mode In [IM_VAR, IM_REF]) Then
        ErrorAt(A.Ln, A.Cl, 'variable attendue (param' + #138 + 'tre VAR)');
      LoadAddr(A);
      N := (N + ET^.Size - 1) Div ET^.Size;
      If N < 1 Then N := 1;
      Emit(IR_PUSHI, N - 1, 0, 0);
      Exit;
    End;
    If IsCharConst(A) And Not IsStrConst(A) And (TClass(ET) = CL_CHAR) Then
    Begin
      { caractere constant -> chaine d'un caractere }
      SCurLen := 1; SCur[0] := Byte(A.IV);
      SL := SLitAdd;
      A.SL := SL;
      A.Typ := StrType(1);
      AT := A.Typ;
    End;
    If IsStrConst(A) Then
    Begin
      If TClass(ET) <> CL_CHAR Then ErrorAt(A.Ln, A.Cl, 'cha' + #140 + 'ne pass' + #130 + 'e ' + #133 + ' un ARRAY OF ' + TypeName(ET));
      If F^.VarPar Then ErrorAt(A.Ln, A.Cl, 'une cha' + #140 + 'ne ne peut pas ' + #136 + 'tre pass' + #130 + 'e ' + #133 + ' un param' + #138 + 'tre VAR');
      Emit(IR_PUSHDATA, StrData(A.SL), 0, 0);
      N := A.Typ^.Lo - 1;
      If N < 0 Then N := 0;
      Emit(IR_PUSHI, N, 0, 0);
      Exit;
    End;
    If A.Mode = IM_NONE Then Begin Emit(IR_PUSHI, 0, 0, 0); Emit(IR_PUSHI, 0, 0, 0); Exit; End;
    If Not (A.Mode In [IM_VAR, IM_REF]) Then
    Begin
      ErrorAt(A.Ln, A.Cl, 'tableau attendu pour le param' + #138 + 'tre ARRAY OF ' + TypeName(ET));
      Load(A); Emit(IR_PUSHI, 0, 0, 0);
      Exit;
    End;
    If (AT^.Form = TF_ARRAY) And SameType(AT^.Base, ET) Then
    Begin
      LoadAddr(A);
      Emit(IR_PUSHI, AT^.Hi - AT^.Lo, 0, 0);
    End
    Else If (AT^.Form = TF_OPEN) And SameType(AT^.Base, ET) Then
    Begin
      LoadAddr(A);
      LoadSlot(A.HLev, A.HOfs, M_I4, 4);
    End
    Else
    Begin
      ErrorAt(A.Ln, A.Cl, 'types incompatibles : ' + TypeName(AT) + ' au lieu de ARRAY OF ' + TypeName(ET));
      LoadAddr(A); Emit(IR_PUSHI, 0, 0, 0);
    End;
    Exit;
  End;
  If F^.VarPar Then
  Begin
    DesigWrite := True;
    Expression(A);
    DesigWrite := SaveW;
    If A.Mode = IM_NONE Then Begin Emit(IR_PUSHI, 0, 0, 0); Exit; End;
    If Not (A.Mode In [IM_VAR, IM_REF]) Then
    Begin
      ErrorAt(A.Ln, A.Cl, 'variable attendue (param' + #138 + 'tre VAR ' + DispOf(F^.Name) + ')');
      Load(A);
      Exit;
    End;
    AT := A.Typ;
    If Not SameType(T, AT) And Not SameType(BaseOf(T), BaseOf(AT)) And
       Not ((T^.Form = TF_WORD) And (AT^.Size = 4)) And Not ((T^.Form = TF_BYTE) And (AT^.Size = 1)) And
       Not ((T^.Form = TF_ADDR) And (TClass(AT) In [CL_PTR, CL_ADDR])) And
       Not ((TClass(T) = CL_INT) And (TClass(AT) = CL_INT) And (BaseOf(T)^.Size = BaseOf(AT)^.Size)) Then
      ErrorAt(A.Ln, A.Cl, 'types incompatibles pour le param' + #138 + 'tre VAR ' + DispOf(F^.Name) + ' : ' + TypeName(AT) + ' au lieu de ' + TypeName(T));
    LoadAddr(A);
    Exit;
  End;
  { valeur }
  Expression(A);
  If A.Mode = IM_NONE Then
  Begin
    If IsRealT(T) Then PushReal(0) Else Emit(IR_PUSHI, 0, 0, 0);
    Exit;
  End;
  If IsStructT(T) Then
  Begin
    If IsStrConst(A) And IsCharArray(T) Then
    Begin
      { chaine constante -> copie a la taille du parametre }
      If A.Typ^.Lo > T^.Size Then ErrorAt(A.Ln, A.Cl, 'cha' + #140 + 'ne trop longue pour ' + TypeName(T));
      Tmp := LocalAlloc(T^.Size, 4);
      Emit(IR_LDLOCA, Tmp, 0, 0);
      Emit(IR_MEMZERO, T^.Size, 0, 0);
      N := A.Typ^.Lo;
      If N > T^.Size Then N := T^.Size;
      Emit(IR_LDLOCA, Tmp, 0, 0);
      Emit(IR_PUSHDATA, StrData(A.SL), 0, 0);
      Emit(IR_PUSHI, N, 0, 0);
      Emit(IR_INTR, INX_MEMMOVE, 0, 0);
      Emit(IR_LDLOCA, Tmp, 0, 0);
      Exit;
    End;
    If Not SameType(T, A.Typ) Then
      ErrorAt(A.Ln, A.Cl, 'types incompatibles : ' + TypeName(A.Typ) + ' pass' + #130 + ' pour ' + TypeName(T));
    LoadAddr(A);
    Exit;
  End;
  CoerceLoad(A, T);
End;

{ arguments d'un appel ; rend le nombre d'octets empiles }
Function PassArgs(PT : PType; Ln, Cl : LongInt) : LongInt;
Var F : PObj; N, B : LongInt; ArgDummy : TItem;
Begin
  F := PT^.Fields;
  N := 0; B := 0;
  If Accept(T_LPAR) Then
  Begin
    If TK <> T_RPAR Then
    Repeat
      If F = Nil Then
      Begin
        Err('trop d''arguments');
        Inc(NoEmit);
        ItemInit(ArgDummy);
        Expression(ArgDummy);
        Dec(NoEmit);
      End
      Else
      Begin
        PassArg(F);
        If F^.Typ^.Form = TF_OPEN Then Inc(B, 8)
        Else If IsRealT(F^.Typ) And Not F^.VarPar Then Inc(B, 8)
        Else Inc(B, 4);
        F := F^.Next;
      End;
      Inc(N);
    Until Not Accept(T_COMMA);
    Expect(T_RPAR);
  End;
  If F <> Nil Then ErrorAt(Ln, Cl, 'arguments manquants (' + IStr(PT^.NPar) + ' attendus)');
  PassArgs := B;
End;

Procedure CallProc(Var X : TItem; WantResult : Boolean);
Var O : PObj; PT : PType; Tmp, VK, NB, Ln, Cl : LongInt; IsVar : Boolean;
Begin
  Ln := X.Ln; Cl := X.Cl;
  IsVar := X.Mode <> IM_PROC;
  Tmp := 0;
  If IsVar Then
  Begin
    PT := X.Typ;
    O := Nil;
    If X.Mode = IM_REF Then
    Begin
      Load(X);
      Tmp := LocalAlloc(4, 4);
      Emit(IR_STLOC, Tmp, M_I4, 4);
    End;
  End
  Else
  Begin
    O := X.Obj;
    PT := O^.Typ;
  End;
  If PT^.Ret <> Nil Then VK := VKOf(PT^.Ret) Else VK := VK_NONE;
  If WantResult And (PT^.Ret = Nil) Then ErrorAt(Ln, Cl, 'la proc' + #130 + 'dure ne renvoie pas de valeur');
  NB := PassArgs(PT, Ln, Cl);
  If (PT^.Ret <> Nil) And IsStructT(PT^.Ret) Then
  Begin
    { resultat structure : zone temporaire de l'appelant, adresse cachee }
    If (O <> Nil) And ((O^.Intr > 0) Or (O^.ExtImp > 0)) Then
      ErrorAt(Ln, Cl, 'r' + #130 + 'sultat structur' + #130 + ' impossible pour une proc' + #130 + 'dure externe');
    Emit(IR_LDLOCA, LocalAlloc(PT^.Ret^.Size, PT^.Ret^.Align), 0, 0);
    NB := NB + 4;
  End;
  If IsVar Then
  Begin
    If Tmp <> 0 Then Emit(IR_LDLOC, Tmp, M_I4, 4)
    Else LoadSlot(X.Lev, X.Ofs, M_I4, 4);
    If ChecksOn Then Emit(IR_NULLCHK, 0, 0, 0);
    Emit(IR_CALLP, VK, 0, 0);
  End
  Else If O^.Intr > 0 Then Emit(IR_INTR, O^.Intr, 0, 0)
  Else If O^.ExtImp > 0 Then
  Begin
    If Opt.Platform = PL_DOS Then ErrorAt(Ln, Cl, 'les proc' + #130 + 'dures externes (DLL) n''existent pas sous MS-DOS')
    Else Emit4(IR_CALLIMP, O^.ExtImp - 1, NB Div 4, O^.ExtConv, VK);
  End
  Else
  Begin
    If O^.PLev > 1 Then PushFrame(O^.PLev - 1);
    Emit(IR_CALL, O^.Fn, VK, 0);
  End;
  If PT^.Ret <> Nil Then
  Begin
    X.Mode := IM_VAL;
    If IsStructT(PT^.Ret) Then X.Mode := IM_REF;
    X.Typ := PT^.Ret;
    If Not WantResult Then
    Begin
      WarnAt(Ln, Cl, 'r' + #130 + 'sultat de la fonction ignor' + #130);
      If VK = VK_R8 Then Emit(IR_POP, 8, 0, 0) Else Emit(IR_POP, 4, 0, 0);
    End;
  End
  Else
  Begin
    X.Mode := IM_NONE;
    X.Typ := TyNone;
  End;
End;

{ ---------------- procedures standard ---------------- }

Procedure StdArg(Var A : TItem);
Begin
  ItemInit(A);
  Expression(A);
End;

{ argument type (TSIZE, MAX, MIN, VAL...) }
Function TypeArg : PType;
Var A : TItem;
Begin
  ItemInit(A);
  Expression(A);
  If A.Mode <> IM_TYPE Then
  Begin
    If A.Mode <> IM_NONE Then ErrorAt(A.Ln, A.Cl, 'type attendu');
    TypeArg := TyNone;
  End
  Else TypeArg := A.Typ;
End;

{ lecture-modification-ecriture d'une variable (INC, DEC, INCL, EXCL) : }
{ empile la valeur courante, et prepare l'ecriture (rend l'element)    }
Procedure RmwLoad(Var V : TItem);
Begin
  If V.Mode = IM_REF Then
  Begin
    Emit(IR_DUP, 4, 0, 0);
    Emit(IR_LDIND, 0, MemOfT(V.Typ), MemSize(MemOfT(V.Typ), V.Typ^.Size));
  End
  Else LoadSlot(V.Lev, V.Ofs, MemOfT(V.Typ), V.Typ^.Size);
End;

Procedure RmwStore(Var V : TItem);
Begin
  If V.Mode = IM_REF Then Emit(IR_STIND, 0, MemOfT(V.Typ), MemSize(MemOfT(V.Typ), V.Typ^.Size))
  Else StoreSlot(V.Lev, V.Ofs, MemOfT(V.Typ), V.Typ^.Size);
End;

Procedure MaxMin(T : PType; IsMax : Boolean; Var X : TItem);
Var Lo, Hi : Int64;
Begin
  X.Mode := IM_CONST;
  X.Typ := T;
  If IsRealT(T) Then
  Begin
    If BaseOf(T)^.Form = TF_REAL Then X.RV := 3.40282347E38 Else X.RV := 1.7976931348623157E308;
    If Not IsMax Then X.RV := -X.RV;
    Exit;
  End;
  If TClass(T) = CL_SET Then
  Begin
    ErrorAt(X.Ln, X.Cl, 'MAX et MIN demandent un type ordinal ou r' + #130 + 'el');
    X.IV := 0;
    Exit;
  End;
  OrdBounds(T, Lo, Hi);
  If IsMax Then X.IV := Hi Else X.IV := Lo;
End;

Procedure StdProc(Var X : TItem; IsFunc : Boolean);
Var Id, Ln, Cl, L, Tmp, Esz : LongInt; A, B, C, D : TItem; T, AT : PType; O : PObj;
    HasB : Boolean; Lo, Hi : Int64; SaveW : Boolean; R : Double;

  Procedure NeedFunc;
  Begin
    If Not IsFunc Then ErrorAt(Ln, Cl, 'la fonction standard ' + DispOf(X.Obj^.Name) + ' ne peut pas servir d''instruction');
  End;

  Procedure NeedProc;
  Begin
    If IsFunc Then ErrorAt(Ln, Cl, 'la proc' + #130 + 'dure standard ' + DispOf(X.Obj^.Name) + ' ne renvoie pas de valeur');
  End;

Begin
  Id := X.Obj^.Std;
  Ln := X.Ln; Cl := X.Cl;
  ItemInit(A);
  If (Id = SP_HALT) And (TK <> T_LPAR) Then
  Begin
    NeedProc;
    Emit(IR_PUSHI, 0, 0, 0);
    CallRtIR('Halt', VK_NONE);
    X.Mode := IM_NONE;
    Exit;
  End;
  Expect(T_LPAR);
  X.Mode := IM_VAL;
  Case Id Of
    SP_ABS :
      Begin
        NeedFunc;
        StdArg(A);
        X.Typ := A.Typ;
        If A.Mode = IM_CONST Then
        Begin
          X := A;
          If IsRealT(A.Typ) Then X.RV := Abs(A.RV) Else X.IV := Abs(A.IV);
        End
        Else If IsRealT(A.Typ) Then Begin Load(A); Emit(IR_INTR, INX_FABS, 0, 0); End
        Else If IsInt(A.Typ) Then
        Begin
          Load(A);
          If IsSignedT(A.Typ) Then
          Begin
            L := NewLabel;
            Emit(IR_DUP, 4, 0, 0);
            Emit(IR_PUSHI, 0, 0, 0);
            Emit4(IR_JCMP, L, CC_GE, OK_I4, 0);
            If ChecksOn Then Emit(IR_UN, UO_NEG, OK_I4, 1) Else Emit(IR_UN, UO_NEG, OK_I4, 0);
            EmitLabel(L);
          End;
        End
        Else ErrorAt(A.Ln, A.Cl, 'ABS demande un nombre');
      End;
    SP_CAP :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsCharConst(A) And (TClass(A.Typ) <> CL_CHAR) Then ErrorAt(A.Ln, A.Cl, 'CAP demande un CHAR');
        X.Typ := TyChar;
        If A.Mode = IM_CONST Then
        Begin
          ConstInt(X, TyChar, A.IV);
          If (A.IV >= 97) And (A.IV <= 122) Then X.IV := A.IV - 32;
        End
        Else Begin Load(A); CallRtIR('Cap', VK_I4); End;
      End;
    SP_CHR :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsInt(A.Typ) And (TClass(A.Typ) <> CL_CHAR) Then ErrorAt(A.Ln, A.Cl, 'CHR demande un entier');
        If A.Mode = IM_CONST Then
        Begin
          If (A.IV < 0) Or (A.IV > 255) Then ErrorAt(A.Ln, A.Cl, 'CHR : valeur hors de 0..255');
          ConstInt(X, TyChar, A.IV And 255);
        End
        Else Begin Load(A); RangeCheckIR(0, 255, 'RangeError'); X.Typ := TyChar; End;
      End;
    SP_FLOAT, SP_LFLOAT :
      Begin
        NeedFunc;
        StdArg(A);
        If Id = SP_FLOAT Then X.Typ := TyReal Else X.Typ := TyLReal;
        If A.Mode = IM_CONST Then
        Begin
          X.Mode := IM_CONST;
          X.RV := ConstReal(A);
        End
        Else If IsRealT(A.Typ) Then
        Begin
          Load(A);
          If Id = SP_FLOAT Then Emit(IR_CONV, C_R8, C_R4, 0);
        End
        Else If IsInt(A.Typ) Then
        Begin
          Load(A);
          If IsSignedT(A.Typ) Then Emit(IR_CONV, C_I4, C_R8, 0) Else Emit(IR_CONV, C_U4, C_R8, 0);
        End
        Else ErrorAt(A.Ln, A.Cl, 'FLOAT demande un entier');
      End;
    SP_HALT :
      Begin
        NeedProc;
        If TK <> T_RPAR Then
        Begin
          StdArg(A);
          CoerceLoad(A, TyInt);
        End
        Else Emit(IR_PUSHI, 0, 0, 0);
        CallRtIR('Halt', VK_NONE);
        X.Mode := IM_NONE;
      End;
    SP_HIGH :
      Begin
        NeedFunc;
        StdArg(A);
        T := A.Typ;
        If A.IsOpen Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          LoadSlot(A.HLev, A.HOfs, M_I4, 4);
          X.Typ := TyCard;
        End
        Else If (T <> Nil) And (T^.Form = TF_ARRAY) Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          ConstInt(X, T^.Index, T^.Hi);
          If T^.Index = Nil Then X.Typ := TyCard;
        End
        Else If IsStrConst(A) Then ConstInt(X, TyCard, A.Typ^.Lo - 1)
        Else
        Begin
          ErrorAt(A.Ln, A.Cl, 'HIGH demande un tableau');
          ConstInt(X, TyCard, 0);
        End;
      End;
    SP_INC, SP_DEC :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        If Not (A.Mode In [IM_VAR, IM_REF]) Then ErrorAt(A.Ln, A.Cl, 'variable attendue')
        Else If Not IsOrdinal(A.Typ) And (TClass(A.Typ) <> CL_ADDR) Then ErrorAt(A.Ln, A.Cl, 'INC et DEC demandent une variable ordinale')
        Else
        Begin
          RmwLoad(A);
          If Accept(T_COMMA) Then
          Begin
            StdArg(B);
            If Not IsInt(B.Typ) And Not ExprCompat(B.Typ, A.Typ) Then ErrorAt(B.Ln, B.Cl, 'incr' + #130 + 'ment entier attendu');
            Load(B);
          End
          Else Emit(IR_PUSHI, 1, 0, 0);
          If ChecksOn And (TClass(A.Typ) <> CL_ADDR) Then
          Begin
            If Id = SP_INC Then Emit(IR_BIN, BO_ADD, OpKindOf(A.Typ), 1) Else Emit(IR_BIN, BO_SUB, OpKindOf(A.Typ), 1);
            If (A.Typ^.Form In [TF_SUBR, TF_ENUM, TF_CHAR, TF_BOOL]) Or (A.Typ^.Size < 4) Then
            Begin
              OrdBounds(A.Typ, Lo, Hi);
              RangeCheckIR(Lo, Hi, 'RangeError');
            End;
          End
          Else If Id = SP_INC Then Emit(IR_BIN, BO_ADD, OK_U4, 0) Else Emit(IR_BIN, BO_SUB, OK_U4, 0);
          RmwStore(A);
        End;
        X.Mode := IM_NONE;
      End;
    SP_INCL, SP_EXCL :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        Expect(T_COMMA);
        If Not (A.Mode In [IM_VAR, IM_REF]) Or (TClass(A.Typ) <> CL_SET) Then
        Begin
          ErrorAt(A.Ln, A.Cl, 'variable ensemble attendue');
          StdArg(B);
        End
        Else If IsBigSet(A.Typ) Then
        Begin
          LoadAddr(A);
          StdArg(B);
          Load(B);
          If Id = SP_INCL Then CallRtIR('BigIncl', VK_NONE) Else CallRtIR('BigExcl', VK_NONE);
        End
        Else
        Begin
          RmwLoad(A);
          StdArg(B);
          If Not ExprCompat(B.Typ, A.Typ^.Base) And Not (IsCharConst(B) And (TClass(A.Typ^.Base) = CL_CHAR)) Then
            ErrorAt(B.Ln, B.Cl, 'type d''' + #130 + 'l' + #130 + 'ment incorrect');
          If B.Mode = IM_CONST Then
          Begin
            If (B.IV < 0) Or (B.IV > 31) Then ErrorAt(B.Ln, B.Cl, #130 + 'l' + #130 + 'ment hors de l''ensemble');
            If Id = SP_INCL Then
            Begin
              Emit(IR_PUSHI, LongInt(1) Shl (B.IV And 31), 0, 0);
              Emit(IR_BIN, BO_OR, OK_U4, 0);
            End
            Else
            Begin
              Emit(IR_PUSHI, Not (LongInt(1) Shl (B.IV And 31)), 0, 0);
              Emit(IR_BIN, BO_AND, OK_U4, 0);
            End;
          End
          Else
          Begin
            Load(B);
            If Id = SP_INCL Then CallRtIR('SetIncl', VK_I4) Else CallRtIR('SetExcl', VK_I4);
          End;
          RmwStore(A);
        End;
        X.Mode := IM_NONE;
      End;
    SP_MAX, SP_MIN :
      Begin
        NeedFunc;
        StdArg(A);
        If A.Mode = IM_TYPE Then MaxMin(A.Typ, Id = SP_MAX, X)
        Else If TK = T_COMMA Then
        Begin
          { MAX(a, b) : extension }
          NextTok;
          StdArg(B);
          If IsRealT(A.Typ) Or IsRealT(B.Typ) Then
          Begin
            ToRealConst(A, TyLReal); ToRealConst(B, TyLReal);
            Load(A); Load(B);
            If Id = SP_MAX Then CallRtIR('MaxR', VK_R8) Else CallRtIR('MinR', VK_R8);
            X.Typ := TyLReal;
          End
          Else
          Begin
            Load(A); Load(B);
            If IsSignedT(A.Typ) Or IsSignedT(B.Typ) Then
            Begin
              If Id = SP_MAX Then CallRtIR('MaxI', VK_I4) Else CallRtIR('MinI', VK_I4);
            End
            Else If Id = SP_MAX Then CallRtIR('MaxC', VK_I4) Else CallRtIR('MinC', VK_I4);
            X.Typ := ResultIntType(A.Typ, B.Typ);
          End;
        End
        Else
        Begin
          ErrorAt(A.Ln, A.Cl, 'MAX et MIN demandent un type');
          ConstInt(X, TyInt, 0);
        End;
      End;
    SP_ODD :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsInt(A.Typ) Then ErrorAt(A.Ln, A.Cl, 'ODD demande un entier');
        If A.Mode = IM_CONST Then ConstInt(X, TyBool, A.IV And 1)
        Else
        Begin
          Load(A);
          Emit(IR_PUSHI, 1, 0, 0);
          Emit(IR_BIN, BO_AND, OK_U4, 0);
          X.Typ := TyBool;
        End;
      End;
    SP_ORD, SP_INT :
      Begin
        NeedFunc;
        StdArg(A);
        If (Id = SP_INT) And IsRealT(A.Typ) Then
        Begin
          If A.Mode = IM_CONST Then
          Begin
            If Abs(A.RV) < 2147483647.0 Then ConstInt(X, TyInt, Trunc(A.RV))
            Else Begin ErrorAt(A.Ln, A.Cl, 'valeur trop grande pour INT'); ConstInt(X, TyInt, 0); End;
          End
          Else
          Begin
            Load(A);
            If ChecksOn Then Emit(IR_CONV, C_R8, C_I4, 1) Else Emit(IR_CONV, C_R8, C_I4, 0);
            X.Typ := TyInt;
          End;
        End
        Else
        Begin
          If Not IsOrdinal(A.Typ) And Not IsCharConst(A) Then ErrorAt(A.Ln, A.Cl, 'ORD demande une valeur ordinale');
          If Id = SP_ORD Then T := TyCard Else T := TyInt;
          If A.Mode = IM_CONST Then ConstInt(X, T, A.IV)
          Else Begin Load(A); X.Typ := T; End;
          If (A.Mode = IM_CONST) And (Id = SP_ORD) Then X.Typ := TyZInt;
        End;
      End;
    SP_SIZE, SP_TSIZE :
      Begin
        NeedFunc;
        StdArg(A);
        While Accept(T_COMMA) Do StdArg(B);   { etiquettes de variantes : ignorees }
        If A.Mode = IM_TYPE Then ConstInt(X, TyZInt, A.Typ^.Size)
        Else If A.IsOpen Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          LoadSlot(A.HLev, A.HOfs, M_I4, 4);
          Emit(IR_ADDI, 1, 0, 0);
          Esz := A.Typ^.Base^.Size;
          If Esz <> 1 Then Begin Emit(IR_PUSHI, Esz, 0, 0); Emit(IR_BIN, BO_MUL, OK_U4, 0); End;
          X.Typ := TyCard;
        End
        Else If A.Mode In [IM_VAR, IM_REF] Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          ConstInt(X, TyZInt, A.Typ^.Size);
        End
        Else If IsStrConst(A) Then ConstInt(X, TyZInt, A.Typ^.Lo)
        Else
        Begin
          If A.Mode <> IM_NONE Then ErrorAt(A.Ln, A.Cl, 'SIZE demande une variable ou un type');
          ConstInt(X, TyZInt, 0);
        End;
      End;
    SP_TRUNC, SP_ENTIER, SP_ROUND :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsRealT(A.Typ) Then ErrorAt(A.Ln, A.Cl, DispOf(X.Obj^.Name) + ' demande un r' + #130 + 'el');
        X.Typ := TyInt;
        If A.Mode = IM_CONST Then
        Begin
          R := ConstReal(A);
          If Abs(R) >= 2147483647.0 Then Begin ErrorAt(A.Ln, A.Cl, 'valeur trop grande'); R := 0; End;
          Case Id Of
            SP_TRUNC : ConstInt(X, TyInt, Trunc(R));
            SP_ENTIER : Begin If (R < 0) And (Frac(R) <> 0) Then ConstInt(X, TyInt, Trunc(R) - 1) Else ConstInt(X, TyInt, Trunc(R)); End;
          Else
            If R >= 0 Then ConstInt(X, TyInt, Trunc(R + 0.5)) Else ConstInt(X, TyInt, -Trunc(-R + 0.5));
          End;
        End
        Else
        Begin
          Load(A);
          If Id = SP_ENTIER Then Emit(IR_INTR, 23, 0, 0)
          Else If Id = SP_ROUND Then CallRtIR('RoundR', VK_R8);
          If ChecksOn Then Emit(IR_CONV, C_R8, C_I4, 1) Else Emit(IR_CONV, C_R8, C_I4, 0);
        End;
      End;
    SP_VAL, SP_CAST :
      Begin
        NeedFunc;
        T := TypeArg;
        Expect(T_COMMA);
        If Id = SP_CAST Then
        Begin
          ItemInit(B);
          { CAST(T, x) : transfert de type }
          Expression(B);
          If B.Mode = IM_CONST Then
          Begin
            X := B;
            If Not IsRealT(T) Then X.IV := B.IV And $FFFFFFFF;
            X.Typ := T;
          End
          Else
          Begin
            If IsStructT(B.Typ) Or IsStructT(T) Then ErrorAt(B.Ln, B.Cl, 'CAST : types structur' + #130 + 's non pris en charge');
            Load(B);
            If IsRealT(B.Typ) And Not IsRealT(T) Then
            Begin
              If B.Typ^.Form = TF_REAL Then
              Begin
                Tmp := LocalAlloc(4, 4);
                Emit(IR_STLOC, Tmp, M_R4, 4);
                Emit(IR_LDLOC, Tmp, M_I4, 4);
              End
              Else ErrorAt(B.Ln, B.Cl, 'CAST : tailles diff' + #130 + 'rentes');
            End
            Else If IsRealT(T) And Not IsRealT(B.Typ) Then
            Begin
              Tmp := LocalAlloc(4, 4);
              Emit(IR_STLOC, Tmp, M_I4, 4);
              Emit(IR_LDLOC, Tmp, M_R4, 4);
            End;
            X.Typ := T;
          End;
        End
        Else
        Begin
          StdArg(B);
          X.Typ := T;
          If IsRealT(T) Then
          Begin
            If B.Mode = IM_CONST Then Begin X.Mode := IM_CONST; X.RV := ConstReal(B); End
            Else
            Begin
              Load(B);
              If IsInt(B.Typ) Then
              Begin
                If IsSignedT(B.Typ) Then Emit(IR_CONV, C_I4, C_R8, 0) Else Emit(IR_CONV, C_U4, C_R8, 0);
              End;
              If T^.Form = TF_REAL Then Emit(IR_CONV, C_R8, C_R4, 0);
            End;
          End
          Else If IsRealT(B.Typ) Then
          Begin
            If B.Mode = IM_CONST Then ConstInt(X, T, Trunc(B.RV))
            Else
            Begin
              Load(B);
              If ChecksOn Then Emit(IR_CONV, C_R8, C_I4, 1) Else Emit(IR_CONV, C_R8, C_I4, 0);
              AssignCheck(TyInt, T);
            End;
          End
          Else
          Begin
            If Not IsOrdinal(T) Or (Not IsOrdinal(B.Typ) And Not IsCharConst(B)) Then
              ErrorAt(B.Ln, B.Cl, 'VAL demande des types ordinaux ou r' + #130 + 'els');
            If B.Mode = IM_CONST Then
            Begin
              ConstInt(X, T, B.IV);
              If IsOrdinal(T) And Not InRange32(B.IV, T) Then ErrorAt(B.Ln, B.Cl, 'VAL : valeur hors de l''intervalle de ' + TypeName(T));
            End
            Else
            Begin
              Load(B);
              If ChecksOn Then
              Begin
                OrdBounds(T, Lo, Hi);
                If Not ((BaseOf(T)^.Form In [TF_INT, TF_CARD]) And (T^.Form <> TF_SUBR)) Then RangeCheckIR(Lo, Hi, 'RangeError')
                Else AssignCheck(B.Typ, T);
              End;
            End;
          End;
        End;
      End;
    SP_NEW, SP_DISPOSE :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        While Accept(T_COMMA) Do StdArg(B);
        T := A.Typ;
        If Not (A.Mode In [IM_VAR, IM_REF]) Or (T^.Form <> TF_POINTER) Then
          ErrorAt(A.Ln, A.Cl, 'variable pointeur attendue')
        Else
        Begin
          LoadAddr(A);
          Emit(IR_PUSHI, T^.Base^.Size, 0, 0);
          If Id = SP_NEW Then O := Resolve(Lookup(NameId('ALLOCATE'))) Else O := Resolve(Lookup(NameId('DEALLOCATE')));
          If (O <> Nil) And (O^.Kind = OB_PROC) And (O^.Typ^.NPar = 2) Then
          Begin
            If O^.PLev > 1 Then PushFrame(O^.PLev - 1);
            Emit(IR_CALL, O^.Fn, VK_NONE, 0);
          End
          Else If Id = SP_NEW Then CallRtIR('Allocate', VK_NONE)
          Else CallRtIR('Deallocate', VK_NONE);
        End;
        X.Mode := IM_NONE;
      End;
    SP_LONG, SP_SHORT :
      Begin
        NeedFunc;
        StdArg(A);
        If IsRealT(A.Typ) Then
        Begin
          If A.Mode = IM_CONST Then X := A
          Else
          Begin
            Load(A);
            If Id = SP_SHORT Then Emit(IR_CONV, C_R8, C_R4, 0);
          End;
          If Id = SP_LONG Then X.Typ := TyLReal Else X.Typ := TyReal;
        End
        Else If IsInt(A.Typ) Then X := A
        Else If Not IsInt(A.Typ) Then ErrorAt(A.Ln, A.Cl, 'LONG et SHORT demandent un nombre');
      End;
    SP_LENGTH :
      Begin
        NeedFunc;
        StdArg(A);
        If IsStrConst(A) Then ConstInt(X, TyZInt, A.Typ^.Lo)
        Else If IsCharArray(A.Typ) And (A.Mode In [IM_VAR, IM_REF]) Then
        Begin
          LoadAddr(A);
          If A.IsOpen Then LoadSlot(A.HLev, A.HOfs, M_I4, 4) Else Emit(IR_PUSHI, A.Typ^.Hi - A.Typ^.Lo, 0, 0);
          CallRtIR('StrLen', VK_I4);
          X.Typ := TyCard;
        End
        Else
        Begin
          ErrorAt(A.Ln, A.Cl, 'LENGTH demande une cha' + #140 + 'ne');
          ConstInt(X, TyCard, 0);
        End;
      End;
    SP_ASSERT :
      Begin
        NeedProc;
        StdArg(A);
        If TClass(A.Typ) <> CL_BOOL Then ErrorAt(A.Ln, A.Cl, 'ASSERT demande un BOOLEAN');
        L := NewLabel;
        Load(A);
        Emit(IR_JT, L, 0, 0);
        If Accept(T_COMMA) Then
        Begin
          ItemInit(B);
          Expression(B);
          If IsStrConst(B) Then
          Begin
            Emit(IR_PUSHDATA, StrData(B.SL), 0, 0);
          End
          Else Begin Load(B); Emit(IR_POP, 4, 0, 0); Emit(IR_PUSHI, 0, 0, 0); End;
        End
        Else Emit(IR_PUSHI, 0, 0, 0);
        CallRtIR('AssertFail', VK_NONE);
        EmitLabel(L);
        X.Mode := IM_NONE;
      End;
    SP_ADR :
      Begin
        NeedFunc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        If (A.Mode = IM_PROC) Then
        Begin
          Load(A);
        End
        Else If Not (A.Mode In [IM_VAR, IM_REF]) And Not IsStrConst(A) Then ErrorAt(A.Ln, A.Cl, 'ADR demande une variable')
        Else LoadAddr(A);
        X.Mode := IM_VAL;
        X.Typ := TyAddr;
      End;
    SP_NEWPROCESS :
      Begin
        NeedProc;
        StdArg(A);
        If A.Mode = IM_PROC Then Load(A)
        Else Begin CoerceLoad(A, TyProc); End;
        Expect(T_COMMA); StdArg(B); CoerceLoad(B, TyAddr);
        Expect(T_COMMA); StdArg(C); CoerceLoad(C, TyCard);
        Expect(T_COMMA);
        DesigWrite := True; StdArg(D); DesigWrite := False;
        If Not (D.Mode In [IM_VAR, IM_REF]) Then ErrorAt(D.Ln, D.Cl, 'variable PROCESS attendue');
        LoadAddr(D);
        CallRtIR('NewProcess', VK_NONE);
        X.Mode := IM_NONE;
      End;
    SP_TRANSFER :
      Begin
        NeedProc;
        DesigWrite := True; StdArg(A); DesigWrite := False;
        If Not (A.Mode In [IM_VAR, IM_REF]) Then ErrorAt(A.Ln, A.Cl, 'variable PROCESS attendue');
        LoadAddr(A);
        Expect(T_COMMA);
        StdArg(B);
        If B.Mode In [IM_VAR, IM_REF] Then
        Begin
          { la cible est lue avant le changement (TRANSFER(p, p)) }
          LoadAddr(B);
        End
        Else Begin ErrorAt(B.Ln, B.Cl, 'variable PROCESS attendue'); Load(B); End;
        CallRtIR('Transfer', VK_NONE);
        X.Mode := IM_NONE;
      End;
    SP_IOTRANSFER, SP_LISTEN :
      Begin
        ErrorAt(Ln, Cl, DispOf(X.Obj^.Name) + ' n''est pas pris en charge (pas d''interruptions dans un programme)');
        While TK <> T_RPAR Do Begin Inc(NoEmit); StdArg(A); Dec(NoEmit); If Not Accept(T_COMMA) Then Break; End;
        X.Mode := IM_NONE;
      End;
    SP_ADDADR, SP_SUBADR, SP_DIFADR :
      Begin
        NeedFunc;
        StdArg(A);
        CoerceLoad(A, TyAddr);
        Expect(T_COMMA);
        StdArg(B);
        If Id = SP_DIFADR Then CoerceLoad(B, TyAddr) Else CoerceLoad(B, TyCard);
        If Id = SP_ADDADR Then Emit(IR_BIN, BO_ADD, OK_U4, 0) Else Emit(IR_BIN, BO_SUB, OK_U4, 0);
        If Id = SP_DIFADR Then X.Typ := TyInt Else X.Typ := TyAddr;
      End;
    SP_SHIFT, SP_ROTATE, SP_SHL, SP_SHR :
      Begin
        NeedFunc;
        StdArg(A);
        If IsStructT(A.Typ) Or IsRealT(A.Typ) Then ErrorAt(A.Ln, A.Cl, 'valeur de 32 bits attendue');
        Load(A);
        Expect(T_COMMA);
        StdArg(B);
        CoerceLoad(B, TyInt);
        Case Id Of
          SP_SHIFT : CallRtIR('Shift', VK_I4);
          SP_ROTATE : CallRtIR('Rotate', VK_I4);
          SP_SHL : Emit(IR_BIN, BO_SHL, OK_U4, 0);
        Else Emit(IR_BIN, BO_SHR, OK_U4, 0);
        End;
        X.Typ := A.Typ;
      End;
    SP_BITAND, SP_BITOR, SP_BITXOR :
      Begin
        NeedFunc;
        StdArg(A);
        Load(A);
        Expect(T_COMMA);
        StdArg(B);
        Load(B);
        Case Id Of
          SP_BITAND : Emit(IR_BIN, BO_AND, OK_U4, 0);
          SP_BITOR : Emit(IR_BIN, BO_OR, OK_U4, 0);
        Else Emit(IR_BIN, BO_XOR, OK_U4, 0);
        End;
        X.Typ := ResultIntType(A.Typ, B.Typ);
      End;
  Else
    ErrorAt(Ln, Cl, 'proc' + #130 + 'dure standard non prise en charge');
  End;
  Expect(T_RPAR);
  If (X.Mode = IM_VAL) Or (X.Mode = IM_CONST) Then
  Begin
    If Not IsFunc Then
    Begin
      If X.Mode = IM_VAL Then
      Begin
        If VKOf(X.Typ) = VK_R8 Then Emit(IR_POP, 8, 0, 0) Else Emit(IR_POP, 4, 0, 0);
      End;
      X.Mode := IM_NONE;
    End;
  End;
  X.Ln := Ln; X.Cl := Cl;
End;

{ ---------------- instructions ---------------- }

Procedure StatSeq; Forward;

Procedure StmtPos;
Begin
  Emit(IR_LINE, CurLn, (CurCl Shr 16) And $FF, 0);
  If ChecksOn And (CurPosOfs >= 0) Then
  Begin
    Emit(IR_PUSHI, ((CurCl Shr 16) And $FF) * 65536 + (CurLn And $FFFF), 0, 0);
    Emit(IR_STBSS, CurPosOfs, M_I4, 4);
  End;
End;

{ condition booleenne -> saut si faux }
Procedure CondJumpFalse(L : LongInt);
Var X : TItem;
Begin
  ItemInit(X);
  Expression(X);
  If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(X.Ln, X.Cl, 'condition BOOLEAN attendue');
  If X.Mode = IM_CONST Then
  Begin
    If X.IV = 0 Then Emit(IR_JMP, L, 0, 0);
    Exit;
  End;
  If X.Mode = IM_NONE Then Exit;
  Load(X);
  Emit(IR_JF, L, 0, 0);
End;

Procedure AssignStmt(Var D : TItem);
Var X : TItem; T : PType; N, Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  T := D.Typ;
  If (D.Mode <> IM_VAR) And (D.Mode <> IM_REF) Then
  Begin
    If D.Mode <> IM_NONE Then ErrorAt(D.Ln, D.Cl, 'variable attendue ' + #133 + ' gauche de :=');
    NextTok;
    Inc(NoEmit);
    ItemInit(X);
    Expression(X);
    Dec(NoEmit);
    Exit;
  End;
  NextTok;   { := }
  If IsStructT(T) Then
  Begin
    If D.Mode = IM_VAR Then LoadAddr(D);
    ItemInit(X);
    Expression(X);
    If X.Mode = IM_NONE Then Begin Emit(IR_POP, 4, 0, 0); Exit; End;
    If IsStrConst(X) And IsCharArray(T) And (T^.Form = TF_ARRAY) Then
    Begin
      N := X.Typ^.Lo;
      If N > T^.Size Then
      Begin
        ErrorAt(X.Ln, X.Cl, 'cha' + #140 + 'ne trop longue (' + IStr(N) + ' caract' + #138 + 'res) pour ' + TypeName(T) + ' (' + IStr(T^.Size) + ')');
        N := T^.Size;
      End
      Else If N < T^.Size Then Inc(N);
      Emit(IR_PUSHDATA, StrData(X.SL), 0, 0);
      Emit(IR_PUSHI, N, 0, 0);
      Emit(IR_INTR, INX_MEMMOVE, 0, 0);
      Exit;
    End;
    If IsCharConst(X) And IsCharArray(T) And (T^.Form = TF_ARRAY) Then
    Begin
      { un caractere : c 0C }
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_PUSHI, LongInt(X.IV), 0, 0);
      Emit(IR_STIND, 0, M_U1, 1);
      If T^.Size > 1 Then
      Begin
        Emit(IR_PUSHI, 0, 0, 0);
        Emit(IR_STIND, 1, M_U1, 1);
      End
      Else Emit(IR_POP, 4, 0, 0);
      Exit;
    End;
    If Not SameType(T, X.Typ) And Not ((TClass(T) = CL_SET) And (TClass(X.Typ) = CL_SET) And (T^.Size = X.Typ^.Size)) Then
      ErrorAt(X.Ln, X.Cl, 'types incompatibles : ' + TypeName(X.Typ) + ' au lieu de ' + TypeName(T));
    If X.Mode = IM_VAL Then
    Begin
      ErrorAt(X.Ln, X.Cl, 'valeur structur' + #130 + 'e attendue');
      Emit(IR_POP, 4, 0, 0); Emit(IR_POP, 4, 0, 0);
      Exit;
    End;
    LoadAddr(X);
    Emit(IR_PUSHI, T^.Size, 0, 0);
    Emit(IR_INTR, INX_MEMMOVE, 0, 0);
    Exit;
  End;
  ItemInit(X);
  Expression(X);
  If X.Mode = IM_NONE Then
  Begin
    If D.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
    Exit;
  End;
  CoerceLoad(X, T);
  If D.Mode = IM_REF Then Emit(IR_STIND, 0, MemOfT(T), MemSize(MemOfT(T), T^.Size))
  Else StoreSlot(D.Lev, D.Ofs, MemOfT(T), T^.Size);
End;

Procedure IfStmt;
Var LEnd, LNext : LongInt;
Begin
  LEnd := NewLabel;
  NextTok;   { IF }
  LNext := NewLabel;
  CondJumpFalse(LNext);
  Expect(K_THEN);
  StatSeq;
  While TK = K_ELSIF Do
  Begin
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    NextTok;
    LNext := NewLabel;
    CondJumpFalse(LNext);
    Expect(K_THEN);
    StatSeq;
  End;
  If TK = K_ELSE Then
  Begin
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    NextTok;
    StatSeq;
  End
  Else EmitLabel(LNext);
  EmitLabel(LEnd);
  Expect(K_END);
End;

Procedure WhileStmt;
Var LTop, LEnd : LongInt;
Begin
  NextTok;
  LTop := NewLabel; LEnd := NewLabel;
  EmitLabel(LTop);
  CondJumpFalse(LEnd);
  Expect(K_DO);
  StatSeq;
  Emit(IR_JMP, LTop, 0, 0);
  EmitLabel(LEnd);
  Expect(K_END);
End;

Procedure RepeatStmt;
Var LTop : LongInt;
Begin
  NextTok;
  LTop := NewLabel;
  EmitLabel(LTop);
  StatSeq;
  Expect(K_UNTIL);
  CondJumpFalse(LTop);
End;

Procedure LoopStmt;
Var LTop, LEnd : LongInt;
Begin
  NextTok;
  LTop := NewLabel; LEnd := NewLabel;
  EmitLabel(LTop);
  If G.LoopN >= MAX_LOOPS Then Err('boucles LOOP trop imbriqu' + #130 + 'es')
  Else Begin Inc(G.LoopN); G.LoopExit[G.LoopN] := LEnd; End;
  StatSeq;
  Emit(IR_JMP, LTop, 0, 0);
  EmitLabel(LEnd);
  If G.LoopN > 0 Then Dec(G.LoopN);
  Expect(K_END);
End;

Procedure ForStmt;
Var V, A, B : TItem; T : PType; Name, LimSlot, LTop, LEnd, Kind, Ln, Cl : LongInt;
    Step : Int64; S : TItem; O : PObj; LimConst : Boolean; LimV : Int64;
Begin
  NextTok;
  Ln := CurLn; Cl := CurCl;
  ItemInit(V);
  Designator(V);
  T := V.Typ;
  If V.Mode <> IM_VAR Then
  Begin
    If V.Mode <> IM_NONE Then ErrorAt(Ln, Cl, 'la variable de contr' + #147 + 'le doit ' + #136 + 'tre une variable simple');
    V.Mode := IM_NONE;
  End
  Else If Not IsOrdinal(T) Then
  Begin
    ErrorAt(Ln, Cl, 'la variable de contr' + #147 + 'le doit ' + #136 + 'tre ordinale');
    V.Mode := IM_NONE;
  End;
  Expect(T_ASSIGN);
  ItemInit(A);
  Expression(A);
  If V.Mode = IM_VAR Then
  Begin
    CoerceLoad(A, T);
    StoreSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
  End
  Else If A.Mode = IM_VAL Then Emit(IR_POP, 4, 0, 0);
  Expect(K_TO);
  ItemInit(B);
  Expression(B);
  LimConst := False; LimV := 0; LimSlot := 0;
  If V.Mode = IM_VAR Then
  Begin
    If Not AssignOK(T, B) Then ErrorAt(B.Ln, B.Cl, 'borne de type incompatible : ' + TypeName(B.Typ));
    If B.Mode = IM_CONST Then
    Begin
      LimConst := True;
      If IsStrConst(B) Then LimV := B.IV Else LimV := B.IV;
    End
    Else
    Begin
      Load(B);
      LimSlot := LocalAlloc(4, 4);
      Emit(IR_STLOC, LimSlot, M_I4, 4);
    End;
  End
  Else If B.Mode = IM_VAL Then Emit(IR_POP, 4, 0, 0);
  Step := 1;
  If Accept(K_BY) Then
  Begin
    ItemInit(S);
    ConstExpr(S);
    If (S.Mode = IM_CONST) And IsInt(S.Typ) Then Step := S.IV
    Else ErrorAt(S.Ln, S.Cl, 'pas (BY) constant entier attendu');
    If Step = 0 Then ErrorAt(S.Ln, S.Cl, 'pas (BY) nul');
    If Step = 0 Then Step := 1;
  End;
  Expect(K_DO);
  LTop := NewLabel; LEnd := NewLabel;
  If IsSignedT(T) Then Kind := OK_I4 Else Kind := OK_U4;
  If V.Mode = IM_VAR Then
  Begin
    { premier test }
    LoadSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
    If LimConst Then Emit(IR_PUSHI, LongInt(LimV), 0, 0) Else Emit(IR_LDLOC, LimSlot, M_I4, 4);
    If Step > 0 Then Emit4(IR_JCMP, LEnd, CC_GT, Kind, 0) Else Emit4(IR_JCMP, LEnd, CC_LT, Kind, 0);
  End;
  EmitLabel(LTop);
  StatSeq;
  If V.Mode = IM_VAR Then
  Begin
    { fin : (lim - v) ou (v - lim), non signe, < |pas| }
    If Step > 0 Then
    Begin
      If LimConst Then Emit(IR_PUSHI, LongInt(LimV), 0, 0) Else Emit(IR_LDLOC, LimSlot, M_I4, 4);
      LoadSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
    End
    Else
    Begin
      LoadSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
      If LimConst Then Emit(IR_PUSHI, LongInt(LimV), 0, 0) Else Emit(IR_LDLOC, LimSlot, M_I4, 4);
    End;
    Emit(IR_BIN, BO_SUB, OK_U4, 0);
    Emit(IR_PUSHI, LongInt(Abs(Step)), 0, 0);
    Emit4(IR_JCMP, LEnd, CC_LT, OK_U4, 0);
    LoadSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
    Emit(IR_ADDI, LongInt(Step), 0, 0);
    StoreSlot(V.Lev, V.Ofs, MemOfT(T), T^.Size);
    Emit(IR_JMP, LTop, 0, 0);
  End;
  EmitLabel(LEnd);
  Expect(K_END);
End;

Const
  MAX_CASE_LAB = 2048;

Procedure CaseStmt;
Var X, A, B : TItem; T : PType; Sel, LEnd, LBody, LNext, Kind, I, N : LongInt;
    LoV, HiV : Array[0..MAX_CASE_LAB - 1] Of LongInt;
    LoI, HiI : Int64; HasElse, Dup : Boolean;
Begin
  NextTok;
  ItemInit(X);
  Expression(X);
  T := X.Typ;
  If Not IsOrdinal(T) And Not IsCharConst(X) And (X.Typ <> TyNone) Then ErrorAt(X.Ln, X.Cl, 'CASE demande une expression ordinale');
  If IsSignedT(T) Then Kind := OK_I4 Else Kind := OK_U4;
  Load(X);
  Sel := LocalAlloc(4, 4);
  Emit(IR_STLOC, Sel, M_I4, 4);
  Expect(K_OF);
  LEnd := NewLabel;
  N := 0;
  HasElse := False;
  Repeat
    If TK In [T_BAR, K_ELSE, K_END] Then Continue;
    LBody := NewLabel; LNext := NewLabel;
    Repeat
      ItemInit(A);
      ConstExpr(A);
      If (A.Mode = IM_CONST) And Not ExprCompat(A.Typ, T) And Not (IsCharConst(A) And (TClass(T) = CL_CHAR)) Then
        ErrorAt(A.Ln, A.Cl, #130 + 'tiquette de type incompatible : ' + TypeName(A.Typ));
      LoI := A.IV; HiI := A.IV;
      If Accept(T_DOTDOT) Then
      Begin
        ItemInit(B);
        ConstExpr(B);
        HiI := B.IV;
        If HiI < LoI Then ErrorAt(B.Ln, B.Cl, 'intervalle d''' + #130 + 'tiquettes vide');
      End;
      Dup := False;
      For I := 0 To N - 1 Do
        If (LoI <= HiV[I]) And (HiI >= LoV[I]) Then Dup := True;
      If Dup Then ErrorAt(A.Ln, A.Cl, #130 + 'tiquette de CASE en double');
      If N < MAX_CASE_LAB Then Begin LoV[N] := LongInt(LoI); HiV[N] := LongInt(HiI); Inc(N); End;
      If LoI = HiI Then
      Begin
        Emit(IR_LDLOC, Sel, M_I4, 4);
        Emit(IR_PUSHI, LongInt(LoI), 0, 0);
        Emit4(IR_JCMP, LBody, CC_EQ, OK_I4, 0);
      End
      Else
      Begin
        Emit(IR_LDLOC, Sel, M_I4, 4);
        If LoI <> 0 Then Emit(IR_ADDI, LongInt(-LoI), 0, 0);
        Emit(IR_PUSHI, LongInt(HiI - LoI), 0, 0);
        Emit4(IR_JCMP, LBody, CC_LE, OK_U4, 0);
      End;
    Until Not Accept(T_COMMA);
    Expect(T_COLON);
    Emit(IR_JMP, LNext, 0, 0);
    EmitLabel(LBody);
    StatSeq;
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
  Until Not Accept(T_BAR);
  If Accept(K_ELSE) Then
  Begin
    HasElse := True;
    StatSeq;
  End;
  If Not HasElse Then CallRtIR('CaseError', VK_NONE);
  EmitLabel(LEnd);
  Expect(K_END);
End;

Procedure WithStmt;
Var D : TItem; T : PType; Slot : LongInt;
Begin
  NextTok;
  ItemInit(D);
  Designator(D);
  T := D.Typ;
  If (D.Mode In [IM_VAR, IM_REF]) And (T <> Nil) And (T^.Form = TF_RECORD) And (WithN < 16) Then
  Begin
    Inc(WithN);
    WithTyp[WithN] := T;
    If D.Mode = IM_VAR Then
    Begin
      WithStatic[WithN] := True;
      WithLev[WithN] := D.Lev; WithOfs[WithN] := D.Ofs;
    End
    Else
    Begin
      Slot := LocalAlloc(4, 4);
      Emit(IR_STLOC, Slot, M_I4, 4);
      WithStatic[WithN] := False;
      WithLev[WithN] := G.Level; WithOfs[WithN] := Slot;
    End;
    Expect(K_DO);
    StatSeq;
    Dec(WithN);
  End
  Else
  Begin
    If D.Mode <> IM_NONE Then ErrorAt(D.Ln, D.Cl, 'WITH demande une variable article');
    If D.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
    Expect(K_DO);
    StatSeq;
  End;
  Expect(K_END);
End;

Procedure ReturnStmt;
Var X : TItem;
Begin
  NextTok;
  If G.RetTyp <> Nil Then
  Begin
    If TK In [T_SEMI, K_END, K_ELSE, K_ELSIF, K_UNTIL, T_BAR] Then
      Err('RETURN d''une fonction sans valeur')
    Else
    Begin
      ItemInit(X);
      Expression(X);
      If IsStructT(G.RetTyp) Then
      Begin
        { copie dans la zone fournie par l'appelant ; son adresse est le resultat }
        If (X.Typ <> G.RetTyp) And Not ((X.Mode In [IM_VAR, IM_REF]) And SameType(X.Typ, G.RetTyp)) Then
          ErrorAt(X.Ln, X.Cl, 'type du r' + #130 + 'sultat incompatible : ' + TypeName(X.Typ) + ' au lieu de ' + TypeName(G.RetTyp));
        If X.Mode In [IM_VAR, IM_REF] Then
        Begin
          LoadAddr(X);
          Emit(IR_LDLOC, G.RetHid, M_I4, 4);
          Emit(IR_SWAP, 0, 0, 0);
          Emit(IR_PUSHI, G.RetTyp^.Size, 0, 0);
          Emit(IR_INTR, INX_MEMMOVE, 0, 0);
        End
        Else ErrorAt(X.Ln, X.Cl, 'valeur structur' + #130 + 'e attendue');
        Emit(IR_LDLOC, G.RetHid, M_I4, 4);
        Emit(IR_STLOC, G.RetSlot, M_I4, 4);
      End
      Else
      Begin
        CoerceLoad(X, G.RetTyp);
        If VKOf(G.RetTyp) = VK_R8 Then Emit(IR_STLOC, G.RetSlot, M_R8, 8)
        Else Emit(IR_STLOC, G.RetSlot, M_I4, 4);
      End;
    End;
  End
  Else If Not (TK In [T_SEMI, K_END, K_ELSE, K_ELSIF, K_UNTIL, T_BAR]) Then
  Begin
    Err('RETURN avec une valeur dans une proc' + #130 + 'dure');
    ItemInit(X);
    Inc(NoEmit); Expression(X); Dec(NoEmit);
  End;
  Emit(IR_JMP, G.ReturnLab, 0, 0);
End;

Procedure Statement;
Var D : TItem; Start : LongInt;
Begin
  Start := TP;
  Case TK Of
    T_ID :
      Begin
        StmtPos;
        ItemInit(D);
        If TKAt(1) In [T_ASSIGN, T_LBRACK, T_DOT, T_CARET] Then DesigWrite := True;
        Designator(D);
        DesigWrite := False;
        If TK = T_ASSIGN Then AssignStmt(D)
        Else If TK = T_EQ Then
        Begin
          Err(''':='' attendu au lieu de ''=''');
          NextTok;
          Inc(NoEmit); ItemInit(D); Expression(D); Dec(NoEmit);
        End
        Else If D.Mode = IM_STD Then StdProc(D, False)
        Else If (D.Mode = IM_PROC) Or ((D.Mode In [IM_VAR, IM_REF]) And (D.Typ <> Nil) And (D.Typ^.Form = TF_PROC)) Then
          CallProc(D, False)
        Else If D.Mode <> IM_NONE Then
        Begin
          ErrorAt(D.Ln, D.Cl, 'instruction attendue (affectation ou appel de proc' + #130 + 'dure)');
          If D.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
        End;
      End;
    K_IF : Begin StmtPos; IfStmt; End;
    K_WHILE : Begin StmtPos; WhileStmt; End;
    K_REPEAT : Begin StmtPos; RepeatStmt; End;
    K_LOOP : Begin StmtPos; LoopStmt; End;
    K_FOR : Begin StmtPos; ForStmt; End;
    K_CASE : Begin StmtPos; CaseStmt; End;
    K_WITH : Begin StmtPos; WithStmt; End;
    K_EXIT :
      Begin
        StmtPos;
        NextTok;
        If G.LoopN = 0 Then ErrTokAt(Start, 'EXIT hors d''une boucle LOOP')
        Else Emit(IR_JMP, G.LoopExit[G.LoopN], 0, 0);
      End;
    K_RETURN : Begin StmtPos; ReturnStmt; End;
  Else
    If Not (TK In [T_SEMI, K_END, K_ELSE, K_ELSIF, K_UNTIL, T_BAR, T_EOF]) Then
    Begin
      Err('instruction attendue au lieu de ' + Found(TK));
      SkipToSync;
    End;
  End;
End;

Procedure StatSeq;
Var Last : LongInt;
Begin
  Repeat
    Last := TP;
    Statement;
    If TK = T_SEMI Then NextTok
    Else If TK In [K_END, K_ELSE, K_ELSIF, K_UNTIL, T_BAR, T_EOF] Then Break
    Else
    Begin
      Err(''';'' attendu au lieu de ' + Found(TK));
      If TP = Last Then NextTok;
    End;
  Until TK In [K_END, K_ELSE, K_ELSIF, K_UNTIL, T_BAR, T_EOF];
End;
{ ==================================================================== }
{ Partie 7 - Declarations : constantes, types, variables, procedures,  }
{ modules locaux ; traduction differee des corps                       }
{ ==================================================================== }
{ Le corps d'une procedure est saute a la lecture de son en-tete       }
{ (SkipBody) et traduit quand toutes les declarations du bloc sont     }
{ connues (CompilePending) : un appel a une procedure declaree plus    }
{ loin dans le bloc est donc permis. Parametres dans le cadre :        }
{ [EBP+8] lien statique (procedure imbriquee), puis le dernier         }
{ argument ... jusqu'au premier ; tableau ouvert : adresse et HIGH ;   }
{ parametre valeur structure : adresse, copie par l'appele ; un        }
{ tableau ouvert passe par valeur et modifie est recopie dans la pile  }
{ secondaire de M2RTS (passe d'essai muette des instructions).         }
{ ==================================================================== }

Var
  DeclLev : LongInt;             { niveau des variables : 0 module (BSS), k procedure }
  PendHead, PendTail : PObj;     { corps en attente du bloc courant }
  InitN : LongInt;               { modules locaux du bloc courant : corps a appeler }
  InitFn, InitLev : Array[1..64] Of LongInt;
  InDefMod : Boolean;            { module de definition en cours }
  CurModName : LongInt;          { module (unite) en cours }
  CurIsLib : Boolean;            { unite de la bibliotheque integree }
  FwdT : Array[1..512] Of PType; { pointeurs vers des types pas encore declares }
  FwdN : LongInt;
  DummyX : TItem;

Function ParseType : PType; Forward;
Procedure Block(Name : LongInt; IsProc : Boolean); Forward;

Function FnName(Name : LongInt) : String;
Begin
  If CurModName > 0 Then FnName := Copy(DispOf(CurModName) + '.' + DispOf(Name), 1, 63)
  Else FnName := Copy(DispOf(Name), 1, 63);
End;

{ alignement et taille }
Function AlignUp4(V, A : LongInt) : LongInt;
Begin
  If A > 4 Then A := 4;
  If A < 1 Then A := 1;
  AlignUp4 := (V + A - 1) Div A * A;
End;

Function MaxObjSize : LongInt;
Begin
  If Opt.Platform = PL_DOS Then MaxObjSize := 65520 Else MaxObjSize := $1000000;
End;

{ ---------------- noms de types ---------------- }

{ identificateur de type (eventuellement qualifie) }
Function TypeIdent : PType;
Var O : PObj; Name, Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  O := QualObj(Name);
  If O = Nil Then Begin TypeIdent := TyNone; Exit; End;
  If O^.Kind <> OB_TYPE Then
  Begin
    ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' n''est pas un type');
    TypeIdent := TyNone;
    Exit;
  End;
  TypeIdent := O^.Typ;
End;

{ ---------------- types ---------------- }

Function NewSubrange(Base : PType; Lo, Hi : Int64; Ln, Cl : LongInt) : PType;
Var T : PType;
Begin
  If Hi < Lo Then ErrorAt(Ln, Cl, 'intervalle vide');
  T := NewType(TF_SUBR, Base^.Size);
  T^.Base := Base;
  T^.Lo := LongInt(Lo); T^.Hi := LongInt(Hi);
  T^.Align := Base^.Align;
  NewSubrange := T;
End;

{ [a .. b] (Base : type de base impose, ou Nil) }
Function SubrangeType(Base : PType) : PType;
Var A, B : TItem; Ln, Cl : LongInt; BT : PType;
Begin
  Ln := CurLn; Cl := CurCl;
  Expect(T_LBRACK);
  ItemInit(A); ConstExpr(A);
  Expect(T_DOTDOT);
  ItemInit(B); ConstExpr(B);
  Expect(T_RBRACK);
  If (A.Mode <> IM_CONST) Or (B.Mode <> IM_CONST) Then Begin SubrangeType := TyNone; Exit; End;
  If IsStrConst(A) Then A.Typ := TyChar;
  If IsStrConst(B) Then B.Typ := TyChar;
  If Not IsOrdinal(A.Typ) Or Not IsOrdinal(B.Typ) Then
  Begin
    ErrorAt(Ln, Cl, 'bornes ordinales attendues');
    SubrangeType := TyNone;
    Exit;
  End;
  If Not ExprCompat(A.Typ, B.Typ) Then ErrorAt(Ln, Cl, 'bornes de types diff' + #130 + 'rents');
  If Base <> Nil Then
  Begin
    BT := Base;
    If Not ExprCompat(BT, A.Typ) Then ErrorAt(Ln, Cl, 'bornes incompatibles avec ' + TypeName(Base));
  End
  Else
  Begin
    BT := BaseOf(A.Typ);
    If BT^.Form In [TF_ZINT, TF_INT, TF_CARD, TF_LINT, TF_LCARD] Then
    Begin
      If (B.IV > $7FFFFFFF) Then BT := TyCard Else BT := TyInt;
    End;
  End;
  BT := BaseOf(BT);
  SubrangeType := NewSubrange(BT, A.IV, B.IV, Ln, Cl);
End;

Function EnumType : PType;
Var T : PType; O, First : PObj; N, Name, Ln, Cl : LongInt;
Begin
  Expect(T_LPAR);
  T := NewType(TF_ENUM, 1);
  N := 0; First := Nil;
  Repeat
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    If Name > 0 Then
    Begin
      O := Declare(OB_CONST, Name, T, Ln, Cl);
      O^.IV := N;
      O^.Exported := InDefMod;
      If First = Nil Then First := O;
      Inc(N);
    End;
  Until Not Accept(T_COMMA);
  Expect(T_RPAR);
  T^.Consts := First;
  T^.Lo := 0; T^.Hi := N - 1;
  If N > 65536 Then Begin T^.Size := 4; T^.Align := 4; End
  Else If N > 256 Then Begin T^.Size := 2; T^.Align := 2; End;
  EnumType := T;
End;

{ type simple (indice d'un tableau, base d'un ensemble) }
Function SimpleType : PType;
Var T : PType;
Begin
  If TK = T_LPAR Then SimpleType := EnumType
  Else If TK = T_LBRACK Then SimpleType := SubrangeType(Nil)
  Else If TK = T_ID Then
  Begin
    T := TypeIdent;
    If TK = T_LBRACK Then T := SubrangeType(T);
    SimpleType := T;
  End
  Else
  Begin
    Err('type attendu au lieu de ' + Found(TK));
    SimpleType := TyNone;
  End;
End;

Function ArrayType : PType;
Var Idx : Array[1..16] Of PType; N, I, Ln, Cl : LongInt; T, E : PType; Cnt : Int64; Lo, Hi : Int64;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { ARRAY }
  N := 0;
  Repeat
    Inc(N);
    If N > 16 Then Begin Err('trop de dimensions'); N := 16; End;
    Idx[N] := SimpleType;
  Until Not Accept(T_COMMA);
  Expect(K_OF);
  E := ParseType;
  For I := N DownTo 1 Do
  Begin
    T := NewType(TF_ARRAY, 4);
    T^.Base := E;
    T^.Index := Idx[I];
    T^.Align := E^.Align;
    If Not IsOrdinal(Idx[I]) Then
    Begin
      If Idx[I] <> TyNone Then ErrorAt(Ln, Cl, 'type d''indice ordinal attendu');
      T^.Lo := 0; T^.Hi := 0;
    End
    Else
    Begin
      OrdBounds(Idx[I], Lo, Hi);
      Cnt := Hi - Lo + 1;
      If (Cnt <= 0) Or (Cnt * E^.Size > MaxObjSize) Then
      Begin
        ErrorAt(Ln, Cl, 'tableau trop grand (' + I64Str(Cnt) + ' ' + #130 + 'l' + #130 + 'ments de ' + IStr(E^.Size) + ' octets)');
        Hi := Lo;
        Cnt := 1;
      End;
      T^.Lo := LongInt(Lo); T^.Hi := LongInt(Hi);
      T^.Size := LongInt(Cnt * E^.Size);
    End;
    E := T;
  End;
  ArrayType := E;
End;

Procedure AddField(RT : PType; Var Tail : PObj; F : PObj);
Begin
  F^.Next := Nil;
  If Tail = Nil Then RT^.Fields := F Else Tail^.Next := F;
  Tail := F;
End;

Procedure FieldListSeq(RT : PType; Var Tail : PObj; Var Ofs : LongInt); Forward;

Procedure FieldList(RT : PType; Var Tail : PObj; Var Ofs : LongInt);
Var Names : Array[1..64] Of LongInt; Lns, Cls : Array[1..64] Of LongInt; N, I, Start, MaxOfs, V : LongInt;
    T, TT : PType; F : PObj; A, B : TItem; TagName : LongInt;
Begin
  If TK = K_CASE Then
  Begin
    NextTok;
    TagName := 0;
    T := TyNone;
    If (TK = T_ID) And (TKAt(1) = T_COLON) Then
    Begin
      Lns[1] := CurLn; Cls[1] := CurCl;
      TagName := ExpectId;
      Expect(T_COLON);
      T := TypeIdent;
    End
    Else If TK = T_COLON Then
    Begin
      NextTok;
      T := TypeIdent;
    End
    Else If TK = T_ID Then T := TypeIdent;
    If Not IsOrdinal(T) And (T <> TyNone) Then Err('type ordinal attendu pour l''' + #130 + 'tiquette de variante');
    If TagName > 0 Then
    Begin
      If FindField(RT, TagName) <> Nil Then ErrorAt(Lns[1], Cls[1], 'champ ''' + DispOf(TagName) + ''' en double');
      Ofs := AlignUp4(Ofs, T^.Align);
      F := NewObj(OB_FIELD, TagName, T);
      F^.Ofs := Ofs;
      F^.Ln := Lns[1]; F^.Cl := Cls[1];
      AddField(RT, Tail, F);
      Ofs := Ofs + T^.Size;
    End;
    Expect(K_OF);
    Start := Ofs;
    MaxOfs := Ofs;
    Repeat
      If TK In [T_BAR, K_ELSE, K_END] Then Continue;
      Repeat
        ItemInit(A); ConstExpr(A);
        If Accept(T_DOTDOT) Then Begin ItemInit(B); ConstExpr(B); End;
      Until Not Accept(T_COMMA);
      Expect(T_COLON);
      V := Start;
      FieldListSeq(RT, Tail, V);
      If V > MaxOfs Then MaxOfs := V;
    Until Not Accept(T_BAR);
    If Accept(K_ELSE) Then
    Begin
      V := Start;
      FieldListSeq(RT, Tail, V);
      If V > MaxOfs Then MaxOfs := V;
    End;
    Expect(K_END);
    Ofs := MaxOfs;
    Exit;
  End;
  If TK <> T_ID Then Exit;   { liste vide }
  N := 0;
  Repeat
    Inc(N);
    If N > 64 Then Begin Err('trop de champs dans une liste'); N := 64; End;
    Lns[N] := CurLn; Cls[N] := CurCl;
    Names[N] := ExpectId;
  Until Not Accept(T_COMMA);
  Expect(T_COLON);
  T := ParseType;
  For I := 1 To N Do
  Begin
    If Names[I] = 0 Then Continue;
    If FindField(RT, Names[I]) <> Nil Then ErrorAt(Lns[I], Cls[I], 'champ ''' + DispOf(Names[I]) + ''' en double');
    Ofs := AlignUp4(Ofs, T^.Align);
    F := NewObj(OB_FIELD, Names[I], T);
    F^.Ofs := Ofs;
    F^.Ln := Lns[I]; F^.Cl := Cls[I];
    AddField(RT, Tail, F);
    Ofs := Ofs + T^.Size;
    If T^.Align > RT^.Align Then RT^.Align := T^.Align;
  End;
End;

Procedure FieldListSeq(RT : PType; Var Tail : PObj; Var Ofs : LongInt);
Begin
  Repeat
    FieldList(RT, Tail, Ofs);
    If TK = T_SEMI Then NextTok
    Else Break;
  Until False;
End;

Function RecordType : PType;
Var RT : PType; Tail : PObj; Ofs, Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { RECORD }
  RT := NewType(TF_RECORD, 0);
  RT^.Align := 1;
  Tail := Nil;
  Ofs := 0;
  FieldListSeq(RT, Tail, Ofs);
  Expect(K_END);
  Ofs := AlignUp4(Ofs, RT^.Align);
  If Ofs > MaxObjSize Then ErrorAt(Ln, Cl, 'article trop grand (' + IStr(Ofs) + ' octets)');
  RT^.Size := Ofs;
  RecordType := RT;
End;

Function SetType : PType;
Var B, T : PType; Lo, Hi : Int64; Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { SET }
  Expect(K_OF);
  B := SimpleType;
  T := NewType(TF_SET, 4);
  T^.Base := B;
  If Not IsOrdinal(B) Then
  Begin
    If B <> TyNone Then ErrorAt(Ln, Cl, 'type ordinal attendu pour un ensemble');
    SetType := T;
    Exit;
  End;
  OrdBounds(B, Lo, Hi);
  If (Lo < 0) Or (Hi > 255) Then
  Begin
    ErrorAt(Ln, Cl, 'ensemble trop grand (' + #130 + 'l' + #130 + 'ments de 0 ' + #133 + ' 255 au plus)');
    Lo := 0; Hi := 31;
  End;
  T^.Lo := LongInt(Lo); T^.Hi := LongInt(Hi);
  If Hi > 31 Then Begin T^.Size := BIG_SET; T^.Align := 4; End;
  SetType := T;
End;

Function PointerType : PType;
Var T : PType; O : PObj; Name : LongInt;
Begin
  NextTok;   { POINTER }
  Expect(K_TO);
  T := NewType(TF_POINTER, 4);
  If (TK = T_ID) And (TKAt(1) <> T_DOT) And (TKAt(1) <> T_LBRACK) Then
  Begin
    Name := TokN^[TP];
    O := FindIn(CurScope, Name);
    If O = Nil Then O := Lookup(Name);
    O := Resolve(O);
    If (O = Nil) Or (O^.Kind <> OB_TYPE) Then
    Begin
      { type declare plus loin : resolu a la fin des declarations }
      T^.FwdName := Name; T^.FwdLn := CurLn; T^.FwdCl := CurCl;
      T^.FwdScope := CurScope;
      T^.Base := TyNone;
      NextTok;
      If FwdN < 512 Then Begin Inc(FwdN); FwdT[FwdN] := T; End
      Else Err('trop de pointeurs vers des types non d' + #130 + 'clar' + #130 + 's');
      PointerType := T;
      Exit;
    End;
  End;
  T^.Base := ParseType;
  PointerType := T;
End;

{ resolution des pointeurs en attente de la portee S }
Procedure ResolveFwd(S : PScope);
Var I, K : LongInt; T : PType; O : PObj; Save : PScope;
Begin
  K := 0;
  For I := 1 To FwdN Do
  Begin
    T := FwdT[I];
    If T^.FwdScope = S Then
    Begin
      Save := CurScope;
      CurScope := S;
      O := Resolve(Lookup(T^.FwdName));
      CurScope := Save;
      If (O = Nil) Or (O^.Kind <> OB_TYPE) Then
        ErrorAt(T^.FwdLn, T^.FwdCl, 'type inconnu : ''' + DispOf(T^.FwdName) + '''')
      Else T^.Base := O^.Typ;
      T^.FwdName := 0;
      T^.FwdScope := Nil;
    End
    Else
    Begin
      Inc(K);
      FwdT[K] := T;
    End;
  End;
  FwdN := K;
End;

{ parametres formels (Named : avec des noms de parametres) }
Function FormalType : PType;
Var T : PType;
Begin
  If TK = K_ARRAY Then
  Begin
    NextTok;
    Expect(K_OF);
    T := NewType(TF_OPEN, 8);
    T^.Base := TypeIdent;
    FormalType := T;
  End
  Else FormalType := TypeIdent;
End;

Procedure AddParam(PT : PType; Var Tail : PObj; Name : LongInt; T : PType; IsVar : Boolean; Ln, Cl : LongInt);
Var F : PObj;
Begin
  F := NewObj(OB_VAR, Name, T);
  F^.VarPar := IsVar;
  F^.IsPar := True;
  F^.Ln := Ln; F^.Cl := Cl;
  F^.Next := Nil;
  If Tail = Nil Then PT^.Fields := F Else Tail^.Next := F;
  Tail := F;
  Inc(PT^.NPar);
End;

Function ProcTypeTail(Named : Boolean) : PType;
Var PT, T : PType; Tail : PObj; IsVar : Boolean; Names : Array[1..64] Of LongInt;
    Lns, Cls : Array[1..64] Of LongInt; N, I : LongInt;
Begin
  PT := NewType(TF_PROC, 4);
  Tail := Nil;
  If Accept(T_LPAR) Then
  Begin
    If TK <> T_RPAR Then
    Repeat
      IsVar := Accept(K_VAR);
      If Named Then
      Begin
        N := 0;
        Repeat
          Inc(N);
          If N > 64 Then Begin Err('trop de param' + #138 + 'tres'); N := 64; End;
          Lns[N] := CurLn; Cls[N] := CurCl;
          Names[N] := ExpectId;
        Until Not Accept(T_COMMA);
        Expect(T_COLON);
        T := FormalType;
        For I := 1 To N Do AddParam(PT, Tail, Names[I], T, IsVar, Lns[I], Cls[I]);
        If TK = T_SEMI Then NextTok Else Break;
      End
      Else
      Begin
        T := FormalType;
        AddParam(PT, Tail, 0, T, IsVar, CurLn, CurCl);
        If TK = T_COMMA Then NextTok Else Break;
      End;
    Until TK = T_RPAR;
    Expect(T_RPAR);
    If Accept(T_COLON) Then
    Begin
      PT^.Ret := TypeIdent;   { type structure permis (ISO) : resultat par adresse cachee }
    End;
  End;
  ProcTypeTail := PT;
End;

Function ParseType : PType;
Var T : PType;
Begin
  Case TK Of
    T_ID :
      Begin
        T := TypeIdent;
        If TK = T_LBRACK Then T := SubrangeType(T);
        ParseType := T;
      End;
    T_LPAR : ParseType := EnumType;
    T_LBRACK : ParseType := SubrangeType(Nil);
    K_ARRAY : ParseType := ArrayType;
    K_RECORD : ParseType := RecordType;
    K_SET : ParseType := SetType;
    K_POINTER : ParseType := PointerType;
    K_PROCEDURE : Begin NextTok; ParseType := ProcTypeTail(False); End;
  Else
    Err('type attendu au lieu de ' + Found(TK));
    ParseType := TyNone;
  End;
End;

{ ---------------- CONST, TYPE, VAR ---------------- }

Procedure ConstDecls;
Var Name, Ln, Cl : LongInt; X : TItem; O : PObj;
Begin
  NextTok;   { CONST }
  While TK = T_ID Do
  Begin
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    Expect(T_EQ);
    ItemInit(X);
    ConstExpr(X);
    O := Declare(OB_CONST, Name, X.Typ, Ln, Cl);
    O^.Exported := InDefMod;
    If X.Mode = IM_CONST Then
    Begin
      O^.IV := X.IV; O^.RV := X.RV; O^.SL := X.SL; O^.Ofs := X.Ofs;
    End
    Else O^.Typ := TyNone;
    Expect(T_SEMI);
  End;
End;

Procedure TypeDecls;
Var Name, Ln, Cl, I : LongInt; T, NT : PType; O, C, A : PObj;
Begin
  NextTok;   { TYPE }
  While TK = T_ID Do
  Begin
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    If (TK = T_SEMI) And InDefMod Then
    Begin
      { type opaque }
      T := NewType(TF_OPAQUE, 4);
      T^.Name := Name;
      T^.ModName := CurModName;
      O := Declare(OB_TYPE, Name, T, Ln, Cl);
      O^.Exported := True;
      NextTok;
      Continue;
    End;
    Expect(T_EQ);
    O := FindIn(CurScope, Name);
    If (O <> Nil) And (O^.Kind = OB_TYPE) And (O^.Typ^.Form = TF_OPAQUE) And Not InDefMod Then
    Begin
      { realisation d'un type opaque de la definition }
      NT := ParseType;
      If (NT^.Form <> TF_POINTER) And Not ((NT^.Size = 4) And Not IsStructT(NT)) Then
        ErrorAt(Ln, Cl, 'un type opaque doit ' + #136 + 'tre un pointeur');
      T := O^.Typ;
      T^ := NT^;
      T^.Name := Name;
      For I := 1 To FwdN Do If FwdT[I] = NT Then FwdT[I] := T;
    End
    Else
    Begin
      T := ParseType;
      O := Declare(OB_TYPE, Name, T, Ln, Cl);
      O^.Exported := InDefMod;
      If (T^.Name = 0) And (T <> TyNone) Then Begin T^.Name := Name; T^.ModName := CurModName; End;
      If InDefMod And (T^.Form = TF_ENUM) And (T^.ModName <> CurModName) Then
      Begin
        { alias d'une enumeration d'un autre module (ISO) : ses constantes
          sont aussi exportees par ce module }
        C := T^.Consts;
        I := T^.Hi + 1;
        While (C <> Nil) And (I > 0) Do
        Begin
          If (C^.Kind = OB_CONST) And (C^.Typ = T) And (FindIn(CurScope, C^.Name) = Nil) Then
          Begin
            A := NewObj(OB_ALIAS, C^.Name, Nil);
            A^.Orig := C;
            A^.Ln := Ln; A^.Cl := Cl;
            A^.Exported := True;
            AddToScope(CurScope, A);
          End;
          C := C^.Next;
          Dec(I);
        End;
      End;
    End;
    Expect(T_SEMI);
  End;
End;

Function VarAlloc(T : PType) : LongInt;
Begin
  If DeclLev = 0 Then VarAlloc := BssAlloc((T^.Size + 3) And Not 3, 4)
  Else VarAlloc := LocalAlloc(T^.Size, T^.Align);
End;

Procedure VarDecls;
Var Names : Array[1..64] Of LongInt; Lns, Cls : Array[1..64] Of LongInt; N, I : LongInt;
    T : PType; O : PObj;
Begin
  NextTok;   { VAR }
  While TK = T_ID Do
  Begin
    N := 0;
    Repeat
      Inc(N);
      If N > 64 Then Begin Err('trop de variables dans une liste'); N := 64; End;
      Lns[N] := CurLn; Cls[N] := CurCl;
      Names[N] := ExpectId;
    Until Not Accept(T_COMMA);
    Expect(T_COLON);
    T := ParseType;
    If (DeclLev > 0) And (T^.Size > MaxObjSize) Then ErrorAt(Lns[1], Cls[1], 'variable locale trop grande');
    For I := 1 To N Do
    Begin
      If Names[I] = 0 Then Continue;
      O := Declare(OB_VAR, Names[I], T, Lns[I], Cls[I]);
      O^.Lev := DeclLev;
      O^.Exported := InDefMod;
      O^.Ofs := VarAlloc(T);
    End;
    Expect(T_SEMI);
  End;
End;

{ ---------------- procedures ---------------- }

{ le corps commence-t-il ici ? (PROCEDURE ... ; puis pas EXTERNAL / FORWARD) }
Function ProcHasBodyAt(P : LongInt) : Boolean;
Var D, K : LongInt; S : String;
Begin
  ProcHasBodyAt := True;
  D := 0;
  Inc(P);
  While P < TokCnt Do
  Begin
    K := TokK^[P];
    If K = T_EOF Then Exit;
    If K = T_LPAR Then Inc(D)
    Else If K = T_RPAR Then Dec(D)
    Else If (K = T_SEMI) And (D <= 0) Then Break;
    Inc(P);
  End;
  Inc(P);
  If (P < TokCnt) And (TokK^[P] = T_ID) Then
  Begin
    S := NameOf(TokN^[P]);
    If (S = 'EXTERNAL') Or (S = 'INTRINSIC') Or (S = 'FORWARD') Then ProcHasBodyAt := False;
  End;
End;

{ saute un corps jusqu'a END Nom (inclus) }
Procedure SkipBody(Name : LongInt);
Var Depth : LongInt;
Begin
  Depth := 1;
  While TK <> T_EOF Do
  Begin
    Case TK Of
      K_RECORD, K_CASE, K_IF, K_WHILE, K_FOR, K_LOOP, K_WITH, K_MODULE : Inc(Depth);
      K_PROCEDURE :
        If (TKAt(-1) = T_SEMI) And ProcHasBodyAt(TP) Then Inc(Depth);
      K_END :
        Begin
          Dec(Depth);
          If Depth = 0 Then
          Begin
            NextTok;
            If TK = T_ID Then
            Begin
              If TokN^[TP] <> Name Then Err('''END ' + DispOf(Name) + ''' attendu au lieu de ''END ' + DispOf(TokN^[TP]) + '''');
              NextTok;
            End
            Else Err('nom de la proc' + #130 + 'dure attendu apr' + #138 + 's END');
            Exit;
          End;
        End;
    End;
    NextTok;
  End;
  Err('fin de fichier dans le corps de ' + DispOf(Name));
End;

Procedure ProcDecl;
Var Name, Ln, Cl, Dll, Fnc, Conv, K : LongInt; PT : PType; O : PObj; S, D : String;
    IsExt, IsIntr, IsFwd, Existing : Boolean;
Begin
  NextTok;   { PROCEDURE }
  Ln := CurLn; Cl := CurCl;
  Name := ExpectId;
  PT := ProcTypeTail(True);
  Expect(T_SEMI);
  IsExt := False; IsIntr := False; IsFwd := False;
  Dll := 0; Fnc := 0; Conv := 0; K := 0;
  If TK = T_ID Then
  Begin
    S := NameOf(TokN^[TP]);
    If S = 'EXTERNAL' Then
    Begin
      NextTok;
      IsExt := True;
      If Opt.Platform = PL_WIN32 Then Conv := 1 Else Conv := 0;
      If TK = T_ID Then
      Begin
        S := NameOf(TokN^[TP]);
        If S = 'STDCALL' Then Begin Conv := 1; NextTok; End
        Else If S = 'CDECL' Then Begin Conv := 0; NextTok; End;
      End;
      If TK = T_STR Then
      Begin
        S := SLitStr(TokN^[TP]);
        NextTok;
        K := Pos('.', S);
        If K = 0 Then Err('''DLL.Fonction'' attendu')
        Else
        Begin
          D := UpStr(Copy(S, 1, K - 1));
          If Pos('.', D) = 0 Then D := D + '.DLL';
          Dll := NameId(D);
          Fnc := NameId(Copy(S, K + 1, 255));
        End;
      End
      Else Err('nom ''DLL.Fonction'' attendu apr' + #138 + 's EXTERNAL');
      Expect(T_SEMI);
    End
    Else If S = 'INTRINSIC' Then
    Begin
      NextTok;
      IsIntr := True;
      If TK = T_STR Then
      Begin
        K := IntrinsicByName(SLitStr(TokN^[TP]));
        If K = 0 Then Err('intrins' + #138 + 'que inconnue : ' + SLitStr(TokN^[TP]));
        NextTok;
      End
      Else Err('nom attendu apr' + #138 + 's INTRINSIC');
      Expect(T_SEMI);
    End
    Else If S = 'FORWARD' Then
    Begin
      NextTok;
      IsFwd := True;
      Expect(T_SEMI);
    End;
  End;
  O := Resolve(FindIn(CurScope, Name));
  Existing := (O <> Nil) And (O^.Kind = OB_PROC) And (O^.InDef Or O^.IsFwd) And Not O^.Defined And Not InDefMod And
    (FindIn(CurScope, Name)^.Kind = OB_PROC);
  If Existing Then
  Begin
    If Not SameProcSig(O^.Typ, PT) Then
      ErrorAt(Ln, Cl, 'l''en-t' + #136 + 'te de ''' + DispOf(Name) + ''' diff' + #138 + 're de sa d' + #130 + 'claration');
    If IsExt Or IsIntr Then ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' : EXTERNAL et INTRINSIC vont dans la d' + #130 + 'finition');
    O^.BodyTyp := PT;
    O^.DeclScope := CurScope;
    If IsFwd Then Begin ErrorAt(Ln, Cl, 'FORWARD en double'); Exit; End;
  End
  Else
  Begin
    O := Declare(OB_PROC, Name, PT, Ln, Cl);
    O^.PLev := DeclLev + 1;
    O^.Exported := InDefMod;
    O^.InDef := InDefMod;
    O^.DeclScope := CurScope;
    O^.BodyTyp := PT;
    If IsExt Then
    Begin
      O^.ExtImp := ImportIndex(Dll, Fnc) + 1;
      O^.ExtConv := Conv;
      O^.Defined := True;
      If O^.PLev > 1 Then ErrorAt(Ln, Cl, 'une proc' + #130 + 'dure externe doit ' + #136 + 'tre d' + #130 + 'clar' + #130 + 'e au niveau du module');
      Exit;
    End;
    If IsIntr Then
    Begin
      O^.Intr := K;
      If K = 0 Then O^.Intr := 1;
      O^.Defined := True;
      Exit;
    End;
    O^.Fn := FuncNew(FK_SUB);
    Fn^[O^.Fn]^.Name := FnName(Name);
    Fn^[O^.Fn]^.Level := O^.PLev;
    If InDefMod Then Exit;
    If IsFwd Then Begin O^.IsFwd := True; Exit; End;
  End;
  { corps : traduit a la fin des declarations du bloc }
  O^.Defined := True;
  O^.BodyTok := TP;
  SkipBody(Name);
  Expect(T_SEMI);
  O^.PendNext := Nil;
  If PendTail = Nil Then PendHead := O Else PendTail^.PendNext := O;
  PendTail := O;
End;

{ ---------------- importations ---------------- }

Procedure AliasIn(S : PScope; Name : LongInt; O : PObj; Ln, Cl : LongInt; Quiet : Boolean);
Var P, A : PObj;
Begin
  P := FindIn(S, Name);
  If P <> Nil Then
  Begin
    If Resolve(P) = Resolve(O) Then Exit;
    If Not Quiet Then ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' dans cette port' + #130 + 'e');
    Exit;
  End;
  A := NewObj(OB_ALIAS, Name, Nil);
  A^.Orig := O;
  A^.Ln := Ln; A^.Cl := Cl;
  AddToScope(S, A);
End;

{ importation d'un objet (et des constantes d'une enumeration) }
Procedure ImportObj(S : PScope; Name : LongInt; O : PObj; Ln, Cl : LongInt);
Var R, C : PObj; N : LongInt;
Begin
  AliasIn(S, Name, O, Ln, Cl, False);
  R := Resolve(O);
  If (R <> Nil) And (R^.Kind = OB_TYPE) And (R^.Typ <> Nil) And (R^.Typ^.Form = TF_ENUM) Then
  Begin
    C := R^.Typ^.Consts;
    N := R^.Typ^.Hi + 1;
    While (C <> Nil) And (N > 0) Do
    Begin
      If (C^.Kind = OB_CONST) And (C^.Typ = R^.Typ) Then AliasIn(S, C^.Name, C, Ln, Cl, True);
      C := C^.Next;
      Dec(N);
    End;
  End;
End;

{ module designe dans un FROM d'un module local : visible dans la portee englobante }
Function ModuleIn(Enc : PScope; Name : LongInt) : PObj;
Var Save : PScope; O : PObj;
Begin
  Save := CurScope;
  CurScope := Enc;
  O := Resolve(Lookup(Name));
  CurScope := Save;
  ModuleIn := O;
End;

{ ---------------- modules locaux ---------------- }

Procedure Declarations; Forward;
Procedure CompilePending; Forward;
Procedure BodyStart(Proc : PObj); Forward;

Procedure LocalModule;
Var Name, Ln, Cl, M, X, I, NE, Save1, F, PLev : LongInt; MO, O, P : PObj; Enc, LS : PScope;
    ExpN, ExpLn, ExpCl : Array[1..128] Of LongInt; Qual : Boolean;
    SPH, SPT : PObj; SInitN : LongInt; SInitFn, SInitLev : Array[1..64] Of LongInt;
    Saved : TGenCtx; SaveScope : PScope;
Begin
  NextTok;   { MODULE }
  Ln := CurLn; Cl := CurCl;
  Name := ExpectId;
  If Accept(T_LBRACK) Then Begin ItemInit(DummyX); ConstExpr(DummyX); Expect(T_RBRACK); End;
  Expect(T_SEMI);
  Enc := CurScope;
  MO := Declare(OB_MODULE, Name, Nil, Ln, Cl);
  LS := NewScope(SK_LOCMOD, DeclLev, Enc);
  LS^.ModObj := MO;
  MO^.Scope := LS;
  MO^.Owner := Nil;
  { importations }
  While (TK = K_IMPORT) Or (TK = K_FROM) Do
  Begin
    If Accept(K_FROM) Then
    Begin
      Ln := CurLn; Cl := CurCl;
      M := ExpectId;
      O := ModuleIn(Enc, M);
      If (O = Nil) Or (O^.Kind <> OB_MODULE) Then
      Begin
        If M > 0 Then ErrorAt(Ln, Cl, 'module inconnu : ''' + DispOf(M) + '''');
        O := Nil;
      End;
      Expect(K_IMPORT);
      Repeat
        Ln := CurLn; Cl := CurCl;
        X := ExpectId;
        If (O <> Nil) And (X > 0) Then
        Begin
          P := FindIn(O^.Scope, X);
          If (P <> Nil) And (O <> SysMod) And Not P^.Exported Then P := Nil;
          If P = Nil Then ErrorAt(Ln, Cl, '''' + DispOf(X) + ''' n''est pas export' + #130 + ' par ' + DispOf(M))
          Else ImportObj(LS, X, P, Ln, Cl);
        End;
      Until Not Accept(T_COMMA);
    End
    Else
    Begin
      NextTok;
      Repeat
        Ln := CurLn; Cl := CurCl;
        X := ExpectId;
        If X > 0 Then
        Begin
          O := ModuleIn(Enc, X);
          If O = Nil Then ErrorAt(Ln, Cl, 'identificateur inconnu : ''' + DispOf(X) + '''')
          Else ImportObj(LS, X, O, Ln, Cl);
        End;
      Until Not Accept(T_COMMA);
    End;
    Expect(T_SEMI);
  End;
  { exportations (traitees a la fin du module) }
  NE := 0; Qual := False;
  If Accept(K_EXPORT) Then
  Begin
    Qual := Accept(K_QUALIFIED);
    Repeat
      If NE < 128 Then Inc(NE);
      ExpLn[NE] := CurLn; ExpCl[NE] := CurCl;
      ExpN[NE] := ExpectId;
    Until Not Accept(T_COMMA);
    Expect(T_SEMI);
  End;
  { declarations du module (variables au niveau englobant) }
  SPH := PendHead; SPT := PendTail; PendHead := Nil; PendTail := Nil;
  SInitN := InitN;
  For I := 1 To InitN Do Begin SInitFn[I] := InitFn[I]; SInitLev[I] := InitLev[I]; End;
  InitN := 0;
  SaveScope := CurScope;
  CurScope := LS;
  Declarations;
  ResolveFwd(LS);
  CompilePending;
  { corps : pseudo-procedure appelee au debut du corps englobant }
  PLev := DeclLev + 1;
  SaveCtx(Saved);
  F := FuncNew(FK_SUB);
  Fn^[F]^.Name := FnName(Name);
  Fn^[F]^.Level := PLev;
  G.Fn_ := F; CurFn := F;
  G.Level := PLev;
  G.Checks := UnitChecks;
  G.RetSlot := LocalAlloc(8, 4);
  G.ReturnLab := NewLabel;
  G.RetTyp := Nil;
  If PLev > 1 Then Fn^[F]^.ArgBytes := 4 Else Fn^[F]^.ArgBytes := 0;
  If Accept(K_BEGIN) Then
  Begin
    BodyStart(Nil);
    StatSeq;
  End
  Else BodyStart(Nil);
  Expect(K_END);
  If TK = T_ID Then
  Begin
    If TokN^[TP] <> Name Then Err('''END ' + DispOf(Name) + ''' attendu');
    NextTok;
  End
  Else Err('nom du module attendu apr' + #138 + 's END');
  EmitLabel(G.ReturnLab);
  Emit(IR_RET, Fn^[F]^.ArgBytes, VK_NONE, G.RetSlot);
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  CurScope := SaveScope;
  PendHead := SPH; PendTail := SPT;
  InitN := SInitN;
  For I := 1 To InitN Do Begin InitFn[I] := SInitFn[I]; InitLev[I] := SInitLev[I]; End;
  If InitN < 64 Then Begin Inc(InitN); InitFn[InitN] := F; InitLev[InitN] := PLev; End
  Else ErrorAt(Ln, Cl, 'trop de modules locaux dans un bloc');
  Expect(T_SEMI);
  { exportations }
  For I := 1 To NE Do
  Begin
    If ExpN[I] = 0 Then Continue;
    P := FindIn(LS, ExpN[I]);
    If P = Nil Then
    Begin
      ErrorAt(ExpLn[I], ExpCl[I], '''' + DispOf(ExpN[I]) + ''' export' + #130 + ' mais non d' + #130 + 'clar' + #130 + ' dans ' + DispOf(Name));
      Continue;
    End;
    P^.Exported := True;
    If (Resolve(P) <> Nil) And (Resolve(P)^.Kind = OB_TYPE) And (Resolve(P)^.Typ^.Form = TF_ENUM) Then
    Begin
      O := Resolve(P)^.Typ^.Consts;
      Save1 := Resolve(P)^.Typ^.Hi + 1;
      While (O <> Nil) And (Save1 > 0) Do Begin O^.Exported := True; O := O^.Next; Dec(Save1); End;
    End;
    If Not Qual Then ImportObj(Enc, ExpN[I], P, ExpLn[I], ExpCl[I]);
  End;
End;

{ ---------------- blocs ---------------- }

Procedure Declarations;
Begin
  Repeat
    Case TK Of
      K_CONST : ConstDecls;
      K_TYPE : TypeDecls;
      K_VAR : VarDecls;
      K_PROCEDURE : ProcDecl;
      K_MODULE :
        If InDefMod Then Begin Err('module local dans une d' + #130 + 'finition'); SkipToSync; NextTok; End
        Else LocalModule;
    Else
      Exit;
    End;
  Until False;
End;

Procedure CompileProcBody(O : PObj); Forward;

Procedure CompilePending;
Var O, N : PObj;
Begin
  O := PendHead;
  PendHead := Nil; PendTail := Nil;
  While O <> Nil Do
  Begin
    N := O^.PendNext;
    If Not O^.Compiled Then
    Begin
      O^.Compiled := True;
      CompileProcBody(O);
    End;
    O := N;
    If ErrLimitHit Then Exit;
  End;
End;

{ a BEGIN : parametres ouverts recopies, corps des modules locaux }
Procedure BodyStart(Proc : PObj);
Var S, F : PObj; NeedProbe : Boolean; SaveTP, SaveFrame, SaveSup, Tmp, TNew, I, L : LongInt;
Begin
  If Proc <> Nil Then
  Begin
    { controle du debordement de la pile (32 bits ; le 8086 le fait dans le
      prologue) : EBP < M2RTS.StackLo -> M2RTS.StackOverflow }
    If G.Checks And (StackLoOfs >= 0) And (Opt.Platform <> PL_DOS) Then
    Begin
      Emit(IR_INTR, INX_GETEBP, 0, 0);
      Emit(IR_LDBSS, StackLoOfs, M_I4, 4);
      Emit(IR_CMP, CC_LT, OK_U4, 0);
      L := NewLabel;
      Emit(IR_JF, L, 0, 0);
      CallRtIR('StackOverflow', VK_NONE);
      EmitLabel(L);
    End;
    { tableaux ouverts passes par valeur : sont-ils modifies ? (passe muette) }
    NeedProbe := False;
    S := CurScope^.First;
    While S <> Nil Do
    Begin
      If (S^.Kind = OB_VAR) And S^.IsPar And Not S^.VarPar And (S^.Typ^.Form = TF_OPEN) And
         (S^.Orig <> Nil) And Not S^.Orig^.NeedCopy Then NeedProbe := True;
      S := S^.Next;
    End;
    If NeedProbe Then
    Begin
      SaveTP := TP;
      SaveFrame := Fn^[G.Fn_]^.Frame;
      SaveSup := SupErrs;
      Inc(NoEmit); Inc(Suppress);
      StatSeq;
      Dec(NoEmit); Dec(Suppress);
      SupErrs := SaveSup;
      Fn^[G.Fn_]^.Frame := SaveFrame;
      TP := SaveTP;
      ErrTok := -1;
      G.LoopN := 0;
    End;
    S := CurScope^.First;
    While S <> Nil Do
    Begin
      If (S^.Kind = OB_VAR) And S^.IsPar And Not S^.VarPar And (S^.Typ^.Form = TF_OPEN) And
         (S^.Orig <> Nil) And S^.Orig^.NeedCopy Then
      Begin
        If G.SSMark = 0 Then
        Begin
          G.SSMark := LocalAlloc(4, 4);
          CallRtIR('SSMark', VK_I4);
          Emit(IR_STLOC, G.SSMark, M_I4, 4);
        End;
        Tmp := LocalAlloc(4, 4);
        TNew := LocalAlloc(4, 4);
        Emit(IR_LDLOC, S^.Ofs2, M_I4, 4);
        Emit(IR_ADDI, 1, 0, 0);
        Emit(IR_PUSHI, S^.Typ^.Base^.Size, 0, 0);
        Emit(IR_BIN, BO_MUL, OK_U4, 0);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        CallRtIR('SSAlloc', VK_I4);
        Emit(IR_STLOC, TNew, M_I4, 4);
        Emit(IR_LDLOC, TNew, M_I4, 4);
        Emit(IR_LDLOC, S^.Ofs, M_I4, 4);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        Emit(IR_INTR, INX_MEMMOVE, 0, 0);
        Emit(IR_LDLOC, TNew, M_I4, 4);
        Emit(IR_STLOC, S^.Ofs, M_I4, 4);
      End;
      S := S^.Next;
    End;
  End;
  { corps des modules locaux du bloc }
  For I := 1 To InitN Do
  Begin
    If InitLev[I] > 1 Then PushFrame(InitLev[I] - 1);
    Emit(IR_CALL, InitFn[I], VK_NONE, 0);
  End;
  InitN := 0;
End;

{ bloc : declarations, corps differes, [BEGIN instructions] END Nom }
Procedure Block(Name : LongInt; IsProc : Boolean);
Var SPH, SPT : PObj; SInitN, I : LongInt; SInitFn, SInitLev : Array[1..64] Of LongInt;
Begin
  SPH := PendHead; SPT := PendTail; PendHead := Nil; PendTail := Nil;
  SInitN := InitN;
  For I := 1 To InitN Do Begin SInitFn[I] := InitFn[I]; SInitLev[I] := InitLev[I]; End;
  InitN := 0;
  Declarations;
  ResolveFwd(CurScope);
  CompilePending;
  If Accept(K_BEGIN) Then
  Begin
    If IsProc Then BodyStart(G.Proc) Else BodyStart(Nil);
    StatSeq;
  End
  Else If IsProc Then BodyStart(G.Proc) Else BodyStart(Nil);
  If TK <> K_END Then
  Begin
    Err('''END'' attendu au lieu de ' + Found(TK));
    While Not (TK In [K_END, T_EOF]) Do NextTok;
  End;
  Expect(K_END);
  If TK = T_ID Then
  Begin
    If TokN^[TP] <> Name Then Err('''END ' + DispOf(Name) + ''' attendu au lieu de ''END ' + DispOf(TokN^[TP]) + '''');
    NextTok;
  End
  Else Err('''' + DispOf(Name) + ''' attendu apr' + #138 + 's END');
  PendHead := SPH; PendTail := SPT;
  InitN := SInitN;
  For I := 1 To InitN Do Begin InitFn[I] := SInitFn[I]; InitLev[I] := SInitLev[I]; End;
End;

{ taille d'un parametre dans le cadre }
Function ParSize(F : PObj) : LongInt;
Begin
  If F^.Typ^.Form = TF_OPEN Then ParSize := 8
  Else If F^.VarPar Then ParSize := 4
  Else If IsRealT(F^.Typ) Then ParSize := 8
  Else ParSize := 4;
End;

Procedure CompileProcBody(O : PObj);
Var Saved : TGenCtx; SaveTP, SaveDeclLev, F, Total, Cur, L, Sz : LongInt; SaveScope : PScope;
    PT : PType; P, V : PObj; SaveWith : LongInt;
Begin
  SaveTP := TP;
  SaveScope := CurScope;
  SaveDeclLev := DeclLev;
  SaveCtx(Saved);
  F := O^.Fn;
  G.Fn_ := F; CurFn := F;
  G.Level := O^.PLev;
  G.Proc := O;
  G.Checks := UnitChecks;
  Fn^[F]^.Kind := FK_SUB;
  Fn^[F]^.Frame := 0;
  Fn^[F]^.Level := O^.PLev;
  PT := O^.BodyTyp;
  If PT = Nil Then PT := O^.Typ;
  CurScope := O^.DeclScope;
  ScopeOpen(SK_PROC, O^.PLev);
  DeclLev := O^.PLev;
  G.RetSlot := LocalAlloc(8, 4);
  G.ReturnLab := NewLabel;
  G.RetTyp := PT^.Ret;
  { parametres }
  Total := 0;
  P := PT^.Fields;
  While P <> Nil Do Begin Total := Total + ParSize(P); P := P^.Next; End;
  Cur := 8;
  If O^.PLev > 1 Then Cur := 12;
  G.RetHid := 0;
  If (PT^.Ret <> Nil) And IsStructT(PT^.Ret) Then
  Begin
    { resultat structure : adresse fournie par l'appelant, poussee apres les
      parametres (juste avant le lien statique) }
    G.RetHid := Cur;
    Cur := Cur + 4;
  End;
  Fn^[F]^.ArgBytes := Total + Cur - 8;
  Cur := Cur + Total;
  P := PT^.Fields;
  While P <> Nil Do
  Begin
    Sz := ParSize(P);
    Cur := Cur - Sz;
    If P^.Name > 0 Then
    Begin
      V := Declare(OB_VAR, P^.Name, P^.Typ, P^.Ln, P^.Cl);
      V^.Lev := O^.PLev;
      V^.IsPar := True;
      V^.VarPar := P^.VarPar;
      V^.Orig := P;
      If O^.Typ <> PT Then
      Begin
        { formel de la definition : drapeau NeedCopy commun }
        V^.Orig := P;
      End;
      If P^.Typ^.Form = TF_OPEN Then
      Begin
        V^.Indir := True;
        V^.Ofs := Cur + 4;
        V^.Ofs2 := Cur;
      End
      Else If P^.VarPar Then
      Begin
        V^.Indir := True;
        V^.Ofs := Cur;
      End
      Else If IsStructT(P^.Typ) Then
      Begin
        L := LocalAlloc(P^.Typ^.Size, P^.Typ^.Align);
        Emit(IR_LDLOCA, L, 0, 0);
        Emit(IR_LDLOC, Cur, M_I4, 4);
        Emit(IR_PUSHI, P^.Typ^.Size, 0, 0);
        Emit(IR_INTR, INX_MEMMOVE, 0, 0);
        V^.Ofs := L;
        V^.CopyPar := True;
      End
      Else If P^.Typ^.Form = TF_REAL Then
      Begin
        L := LocalAlloc(4, 4);
        Emit(IR_LDLOC, Cur, M_R8, 8);
        Emit(IR_STLOC, L, M_R4, 4);
        V^.Ofs := L;
      End
      Else V^.Ofs := Cur;
    End;
    P := P^.Next;
  End;
  SaveWith := WithN;
  WithN := 0;
  TP := O^.BodyTok;
  Block(O^.Name, True);
  WithN := SaveWith;
  If PT^.Ret <> Nil Then CallRtIR('NoReturn', VK_NONE);
  EmitLabel(G.ReturnLab);
  If G.SSMark <> 0 Then
  Begin
    Emit(IR_LDLOC, G.SSMark, M_I4, 4);
    CallRtIR('SSRelease', VK_NONE);
  End;
  If PT^.Ret <> Nil Then Emit(IR_RET, Fn^[F]^.ArgBytes, VKOf(PT^.Ret), G.RetSlot)
  Else Emit(IR_RET, Fn^[F]^.ArgBytes, VK_NONE, G.RetSlot);
  If PT^.Ret <> Nil Then Fn^[F]^.RetVK := VKOf(PT^.Ret) Else Fn^[F]^.RetVK := VK_NONE;
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  CurScope := SaveScope;
  DeclLev := SaveDeclLev;
  TP := SaveTP;
End;
{ ==================================================================== }
{ ==================================================================== }
{ Partie 11 - Bibliotheque d'execution integree (texte Modula-2, emballe }
{ par l'outil de construction) : M2RTS (systeme) et PL1LIB (PL/I)    }
{ ==================================================================== }

Const
  PL1LIB_COUNT = 589;
  PL1LIB_LINES : Array[1..PL1LIB_COUNT] Of String[255] = (
    '%%DEF M2RTS'#10'DEFINITION MODULE M2RTS;'#10#10'(* Support d''execution de MODULA2C : couche du systeme (DOSCALLS sous OS/2,'#10'   KERNEL32 sous Windows, INT 21h sous MS-DOS), sortie tamponnee, entree'#10,
    '   standard, arguments, tas, erreurs d''execution, coroutines. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'CONST'#10'  EOL = 36C;'#10#10'VAR'#10,
    '  CurPos    : CARDINAL;   (* fichier * 65536 + ligne de l''instruction en cours *)'#10'  FileTab   : ADDRESS;    (* noms des fichiers (point d''entree) *)'#10'  FileCnt   : CARDINAL;'#10'  StackSize : CARDINAL;'#10,
    '  StackLo   : CARDINAL;   (* limite basse de la pile (controle de debordement) *)'#10'  OsError   : INTEGER;'#10'  ExitCode  : INTEGER;'#10#10'PROCEDURE Peek(a : ADDRESS) : INTEGER; INTRINSIC ''PEEK'';'#10,
    'PROCEDURE Poke(a : ADDRESS; v : INTEGER); INTRINSIC ''POKE'';'#10'PROCEDURE PeekW(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKW'';'#10'PROCEDURE PokeW(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEW'';'#10,
    'PROCEDURE PeekB(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKB'';'#10'PROCEDURE PokeB(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEB'';'#10'PROCEDURE MemMove(dst, src : ADDRESS; n : CARDINAL); INTRINSIC ''MEMMOVE'';'#10,
    'PROCEDURE MemSet(dst : ADDRESS; v, n : CARDINAL); INTRINSIC ''MEMSET'';'#10'PROCEDURE HeapAlloc(n : CARDINAL) : ADDRESS; INTRINSIC ''ALLOC'';'#10'PROCEDURE FSqrt(x : LONGREAL) : LONGREAL; INTRINSIC ''SQRT'';'#10,
    'PROCEDURE FSin(x : LONGREAL) : LONGREAL; INTRINSIC ''SIN'';'#10'PROCEDURE FCos(x : LONGREAL) : LONGREAL; INTRINSIC ''COS'';'#10'PROCEDURE FTan(x : LONGREAL) : LONGREAL; INTRINSIC ''TAN'';'#10,
    'PROCEDURE FArcTan(x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN'';'#10'PROCEDURE FArcTan2(y, x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN2'';'#10'PROCEDURE FExp(x : LONGREAL) : LONGREAL; INTRINSIC ''EXP'';'#10,
    'PROCEDURE FLn(x : LONGREAL) : LONGREAL; INTRINSIC ''LOG'';'#10'PROCEDURE FFloor(x : LONGREAL) : LONGREAL; INTRINSIC ''FLOOR'';'#10'PROCEDURE FCeiling(x : LONGREAL) : LONGREAL; INTRINSIC ''CEILING'';'#10,
    'PROCEDURE FTrunc(x : LONGREAL) : LONGREAL; INTRINSIC ''TRUNCATE'';'#10'PROCEDURE FAbs(x : LONGREAL) : LONGREAL; INTRINSIC ''FABS'';'#10'PROCEDURE FIsNaN(x : LONGREAL) : BOOLEAN; INTRINSIC ''ISNAN'';'#10#10'(* systeme *)'#10,
    'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10,
    'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'  (* mode 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture ; -1 si erreur *)'#10'PROCEDURE OsClose(fd : INTEGER);'#10,
    'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10,
    'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'PROCEDURE OsExit(code : INTEGER);'#10'PROCEDURE OsSleep(ms : CARDINAL);'#10,
    'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'PROCEDURE OsTicks() : CARDINAL;'#10'PROCEDURE ArgCount() : CARDINAL;'#10,
    'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10#10'(* sortie standard tamponnee, entree standard *)'#10,
    'PROCEDURE OutChar(c : CHAR);'#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'PROCEDURE OutLn;'#10'PROCEDURE OutFlush;'#10'PROCEDURE OutCard(n : CARDINAL);'#10'PROCEDURE OutInt(n : INTEGER);'#10,
    'PROCEDURE SetOutput(fd : INTEGER);'#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'PROCEDURE SetInput(fd : INTEGER);'#10#10'(* fin du programme, erreurs *)'#10'PROCEDURE AtExit(p : PROC);'#10,
    'PROCEDURE Halt(code : INTEGER);'#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10#10'(* tas et coroutines *)'#10,
    'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10,
    'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10#10'END M2RTS.'#10'%%MOD M2RTS'#10'IMPLEMENTATION MODULE M2RTS;'#10#10,
    'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10#10'CONST'#10'  OUTMAX = 512;'#10'  INMAX = 512;'#10'#IF DOS'#10'  SSSIZE = 32768;'#10'#ELSE'#10'  SSSIZE = 65536;'#10'#END'#10#10'VAR'#10,
    '  OutBuf : ARRAY [0..OUTMAX - 1] OF CHAR;'#10'  OutLen : CARDINAL;'#10'  OutFd : INTEGER;'#10'  InBuf : ARRAY [0..INMAX - 1] OF CHAR;'#10'  InPos, InLen : CARDINAL;'#10'  InFd : INTEGER;'#10,
    '  Scr : ARRAY [0..31] OF INTEGER;'#10'  SSPtr, SSEnd : CARDINAL;'#10'  ExitN : CARDINAL;'#10'  ExitProcs : ARRAY [0..15] OF PROC;'#10'  Finishing : BOOLEAN;'#10'  ArgsDone : BOOLEAN;'#10'  NArgs : CARDINAL;'#10,
    '  ArgPos, ArgLen : ARRAY [0..63] OF CARDINAL;'#10'  ArgBuf : ARRAY [0..2047] OF CHAR;'#10'  ArgTop : CARDINAL;'#10'  FreeList : ARRAY [0..64] OF ADDRESS;'#10'  BigFree : ADDRESS;'#10#10'#IF LINUX'#10,
    'PROCEDURE Syscall(a, b, c, d : INTEGER) : INTEGER; INTRINSIC ''SYSCALL'';'#10'#END'#10'PROCEDURE StartupInfo(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPINFO'';'#10,
    'PROCEDURE StartupAddr(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPADDR'';'#10'PROCEDURE SetHeap(p, e : ADDRESS); INTRINSIC ''SETHEAP'';'#10'PROCEDURE CoSwitch(save, target : ADDRESS); INTRINSIC ''COSWITCH'';'#10,
    'PROCEDURE GetEbp() : CARDINAL; INTRINSIC ''GETEBP'';'#10#10'#IF WIN32'#10'VAR HIn, HOut, HErr : INTEGER;'#10'PROCEDURE GetStdHandle(n : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.GetStdHandle'';'#10,
    'PROCEDURE WriteFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pw, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.WriteFile'';'#10,
    'PROCEDURE ReadFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pr, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.ReadFile'';'#10,
    'PROCEDURE CreateFileA(nm : ADDRESS; acc, share : CARDINAL; sec : ADDRESS; disp, flags : CARDINAL; tmpl : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.CreateFileA'';'#10,
    'PROCEDURE CloseHandle(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.CloseHandle'';'#10'PROCEDURE DeleteFileA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.DeleteFileA'';'#10,
    'PROCEDURE MoveFileA(a, b : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.MoveFileA'';'#10'PROCEDURE GetFileAttributesA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetFileAttributesA'';'#10,
    'PROCEDURE SetFilePointer(h, lo : INTEGER; phi : ADDRESS; m : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.SetFilePointer'';'#10'PROCEDURE GetProcessHeap() : INTEGER; EXTERNAL ''KERNEL32.GetProcessHeap'';'#10,
    'PROCEDURE WHeapAlloc(h, f : INTEGER; n : CARDINAL) : ADDRESS; EXTERNAL ''KERNEL32.HeapAlloc'';'#10'PROCEDURE ExitProcess(c : INTEGER); EXTERNAL ''KERNEL32.ExitProcess'';'#10,
    'PROCEDURE GetTickCount() : CARDINAL; EXTERNAL ''KERNEL32.GetTickCount'';'#10'PROCEDURE WSleep(ms : CARDINAL); EXTERNAL ''KERNEL32.Sleep'';'#10,
    'PROCEDURE GetLocalTime(p : ADDRESS); EXTERNAL ''KERNEL32.GetLocalTime'';'#10'PROCEDURE GetCommandLineA() : ADDRESS; EXTERNAL ''KERNEL32.GetCommandLineA'';'#10,
    'PROCEDURE GetEnvironmentVariableA(nm, buf : ADDRESS; n : CARDINAL) : CARDINAL; EXTERNAL ''KERNEL32.GetEnvironmentVariableA'';'#10,
    'PROCEDURE GetConsoleMode(h : INTEGER; pm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetConsoleMode'';'#10'#END'#10'#IF OS2'#10,
    'PROCEDURE DosWrite(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosWrite'';'#10,
    'PROCEDURE DosRead(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosRead'';'#10,
    'PROCEDURE DosOpen(nm, ph, pact : ADDRESS; size, attr, flags, mode : CARDINAL; ea : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosOpen'';'#10,
    'PROCEDURE DosClose(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosClose'';'#10'PROCEDURE DosDelete(nm : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosDelete'';'#10,
    'PROCEDURE DosMove(a, b : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosMove'';'#10'PROCEDURE DosQueryPathInfo(nm : ADDRESS; level : INTEGER; buf : ADDRESS; cb : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryP',
    'athInfo'';'#10'PROCEDURE DosSetFilePtr(h, ofs, m : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosSetFilePtr'';'#10,
    'PROCEDURE DosAllocMem(pp : ADDRESS; cb, flags : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosAllocMem'';'#10'PROCEDURE DosExit(act, code : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosExit'';'#10,
    'PROCEDURE DosSleep(ms : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosSleep'';'#10'PROCEDURE DosGetDateTime(p : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosGetDateTime'';'#10,
    'PROCEDURE DosQuerySysInfo(a, b : CARDINAL; buf : ADDRESS; cb : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosQuerySysInfo'';'#10,
    'PROCEDURE DosScanEnv(nm, pv : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosScanEnv'';'#10'PROCEDURE DosQueryHType(h : INTEGER; pt, pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryHType'';'#10'#END'#10'#IF DOS'#10,
    'PROCEDURE Intr(no : INTEGER; regs : ADDRESS); INTRINSIC ''INTR'';'#10'VAR'#10'  Regs : ARRAY [0..15] OF SHORTCARD;  (* AX BX CX DX SI DI DS ES drapeaux *)'#10'  RDs : CARDINAL;'#10#10,
    'PROCEDURE SetRegs(ax, bx, cx, dx : CARDINAL);'#10'BEGIN'#10'  Regs[0] := ax; Regs[1] := bx; Regs[2] := cx; Regs[3] := dx;'#10'  Regs[4] := 0; Regs[5] := 0; Regs[6] := RDs; Regs[7] := RDs'#10'END SetRegs;'#10#10,
    'PROCEDURE SetPtr(ko, ks : CARDINAL; p : ADDRESS);'#10'BEGIN'#10'  Regs[ko] := CAST(CARDINAL, p) MOD 65536;'#10'  Regs[ks] := CAST(CARDINAL, p) DIV 65536'#10'END SetPtr;'#10#10'PROCEDURE DoInt(no : INTEGER) : BOOLEAN;'#10,
    'BEGIN'#10'  Intr(no, ADR(Regs));'#10'  RETURN NOT ODD(Regs[8])'#10'END DoInt;'#10#10'PROCEDURE Dos(ax, bx, cx : CARDINAL; p : ADDRESS) : BOOLEAN;'#10'VAR ok : BOOLEAN;'#10'BEGIN'#10'  SetRegs(ax, bx, cx, 0);'#10'  SetPtr(3, 6, p);'#10,
    '  ok := DoInt(21H);'#10'  IF ok THEN OsError := 0 ELSE OsError := Regs[0] END;'#10'  RETURN ok'#10'END Dos;'#10'#END'#10#10'PROCEDURE ToZ(s : ARRAY OF CHAR; VAR z : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(s)) AND (i < HIGH(z)) AND (s[i] # 0C) DO z[i] := s[i]; INC(i) END;'#10'  z[i] := 0C'#10'END ToZ;'#10#10'PROCEDURE ZLen(p : ADDRESS) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10,
    '  IF p = NIL THEN RETURN 0 END;'#10'  WHILE PeekB(p + n) # 0 DO INC(n) END;'#10'  RETURN n'#10'END ZLen;'#10#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10,
    '  WHILE (n <= high) AND (PeekB(a + n) # 0) DO INC(n) END;'#10'  RETURN n'#10'END StrLen;'#10#10'(* ---------------- couche du systeme ---------------- *)'#10#10,
    'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(4, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10,
    '  OsError := DosWrite(fd, a, n, ADR(Scr[0]));'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10'  IF WriteFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10,
    '#ELSE'#10'  IF NOT Dos(4000H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsWrite;'#10#10'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(3, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosRead(fd, a, n, ADR(Scr[0]));'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10'  IF ReadFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10,
    '#ELSE'#10'  IF NOT Dos(3F00H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsRead;'#10#10'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(19, fd, ofs, origin)'#10,
    '#ELSIF OS2'#10'  Scr[2] := 0;'#10'  IF DosSetFilePtr(fd, ofs, origin, ADR(Scr[2])) # 0 THEN RETURN -1 END;'#10'  RETURN Scr[2]'#10'#ELSIF WIN32'#10'  RETURN SetFilePointer(fd, ofs, NIL, origin)'#10'#ELSE'#10,
    '  SetRegs(4200H + VAL(CARDINAL, origin), fd, CAST(CARDINAL, ofs) DIV 65536, CAST(CARDINAL, ofs) MOD 65536);'#10'  IF NOT DoInt(21H) THEN RETURN -1 END;'#10,
    '  RETURN VAL(INTEGER, Regs[3]) * 65536 + VAL(INTEGER, Regs[0])'#10'#END'#10'END OsSeek;'#10#10'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10,
    'VAR z : ARRAY [0..259] OF CHAR; h, r : INTEGER; fl, acc : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10,
    '  IF mode = 0 THEN fl := 0 ELSIF mode = 1 THEN fl := 241H ELSIF mode = 2 THEN fl := 441H ELSE fl := 42H END;'#10'  h := Syscall(5, CAST(INTEGER, ADR(z)), fl, 420);'#10,
    '  IF h < 0 THEN OsError := -h; RETURN -1 END;'#10'  RETURN h'#10'#ELSIF OS2'#10'  IF mode = 0 THEN fl := 1; acc := 40H'#10'  ELSIF mode = 1 THEN fl := 12H; acc := 41H'#10'  ELSIF mode = 2 THEN fl := 11H; acc := 41H'#10,
    '  ELSE fl := 11H; acc := 42H'#10'  END;'#10'  Scr[1] := 0;'#10'  OsError := DosOpen(ADR(z), ADR(Scr[1]), ADR(Scr[2]), 0, 0, fl, acc, NIL);'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  h := Scr[1];'#10,
    '  IF mode = 2 THEN r := DosSetFilePtr(h, 0, 2, ADR(Scr[2])) END;'#10'  RETURN h'#10'#ELSIF WIN32'#10'  IF mode = 0 THEN acc := 80000000H; fl := 3'#10'  ELSIF mode = 1 THEN acc := 40000000H; fl := 2'#10,
    '  ELSIF mode = 2 THEN acc := 40000000H; fl := 4'#10'  ELSE acc := 0C0000000H; fl := 4'#10'  END;'#10'  h := CreateFileA(ADR(z), acc, 3, NIL, fl, 80H, NIL);'#10'  IF h = -1 THEN OsError := 2; RETURN -1 END;'#10,
    '  IF mode = 2 THEN r := SetFilePointer(h, 0, NIL, 2) END;'#10'  RETURN h'#10'#ELSE'#10'  IF mode = 0 THEN ok := Dos(3D00H, 0, 0, ADR(z))'#10'  ELSIF mode = 1 THEN ok := Dos(3C00H, 0, 0, ADR(z))'#10'  ELSE'#10,
    '    IF mode = 2 THEN ok := Dos(3D01H, 0, 0, ADR(z)) ELSE ok := Dos(3D02H, 0, 0, ADR(z)) END;'#10'    IF NOT ok THEN ok := Dos(3C00H, 0, 0, ADR(z)) END'#10'  END;'#10'  IF NOT ok THEN RETURN -1 END;'#10,
    '  h := Regs[0];'#10'  IF mode = 2 THEN r := OsSeek(h, 0, 2) END;'#10'  RETURN h'#10'#END'#10'END OsOpen;'#10#10'PROCEDURE OsClose(fd : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(6, fd, 0, 0)'#10,
    '#ELSIF OS2'#10'  r := DosClose(fd)'#10'#ELSIF WIN32'#10'  r := CloseHandle(fd)'#10'#ELSE'#10'  ok := Dos(3E00H, fd, 0, NIL)'#10'#END'#10'END OsClose;'#10#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(10, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosDelete(ADR(z)) = 0'#10'#ELSIF WIN32'#10,
    '  RETURN DeleteFileA(ADR(z)) # 0'#10'#ELSE'#10'  RETURN Dos(4100H, 0, 0, ADR(z))'#10'#END'#10'END OsDelete;'#10#10'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'VAR za, zb : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10,
    '  ToZ(old, za);'#10'  ToZ(new, zb);'#10'#IF LINUX'#10'  RETURN Syscall(38, CAST(INTEGER, ADR(za)), CAST(INTEGER, ADR(zb)), 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosMove(ADR(za), ADR(zb)) = 0'#10'#ELSIF WIN32'#10,
    '  RETURN MoveFileA(ADR(za), ADR(zb)) # 0'#10'#ELSE'#10'  SetRegs(5600H, 0, 0, 0);'#10'  SetPtr(3, 6, ADR(za));'#10'  SetPtr(5, 7, ADR(zb));'#10'  RETURN DoInt(21H)'#10'#END'#10'END OsRename;'#10#10,
    'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(33, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosQueryPathInfo(ADR(z), 1, ADR(Scr[8]), 24) = 0'#10'#ELSIF WIN32'#10'  RETURN GetFileAttributesA(ADR(z)) # -1'#10'#ELSE'#10'  RETURN Dos(4300H, 0, 0, ADR(z))'#10'#END'#10'END OsExists;'#10#10,
    'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p, q : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  p := Syscall(45, 0, 0, 0);'#10'  q := Syscall(45, p + VAL(INTEGER, n), 0, 0);'#10,
    '  IF q < p + VAL(INTEGER, n) THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, p)'#10'#ELSIF OS2'#10'  Scr[3] := 0;'#10'  IF DosAllocMem(ADR(Scr[3]), n, 13H) # 0 THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, Scr[3])'#10,
    '#ELSIF WIN32'#10'  RETURN WHeapAlloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  RETURN NIL'#10'#END'#10'END OsAlloc;'#10#10'PROCEDURE OsExit(code : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10,
    '  r := Syscall(1, code, 0, 0)'#10'#ELSIF OS2'#10'  r := DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10'  SetRegs(4C00H + CAST(CARDINAL, code) MOD 256, 0, 0, 0);'#10'  ok := DoInt(21H)'#10'#END'#10'END OsExit;'#10#10,
    'PROCEDURE OsSleep(ms : CARDINAL);'#10'VAR r : INTEGER; t0 : CARDINAL;'#10'BEGIN'#10'  IF ms = 0 THEN RETURN END;'#10'#IF LINUX'#10'  Scr[4] := ms DIV 1000;'#10'  Scr[5] := (ms MOD 1000) * 1000000;'#10,
    '  r := Syscall(162, CAST(INTEGER, ADR(Scr[4])), 0, 0)'#10'#ELSIF OS2'#10'  r := DosSleep(ms)'#10'#ELSIF WIN32'#10'  WSleep(ms)'#10'#ELSE'#10'  t0 := OsTicks();'#10'  WHILE OsTicks() - t0 < ms DO END'#10'#END'#10'END OsSleep;'#10#10,
    'PROCEDURE OsTicks() : CARDINAL;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  RETURN CAST(CARDINAL, Scr[0]) * 1000 + CAST(CARDINAL, Scr[1]) DIV 1000'#10,
    '#ELSIF OS2'#10'  Scr[9] := 0;'#10'  r := DosQuerySysInfo(14, 14, ADR(Scr[9]), 4);'#10'  RETURN Scr[9]'#10'#ELSIF WIN32'#10'  RETURN GetTickCount()'#10'#ELSE'#10'  RETURN CAST(CARDINAL, Peek(CAST(ADDRESS, 0040006CH))) * 55'#10'#END'#10,
    'END OsTicks;'#10#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'VAR r, z, era, doe, yoe, doy, mp : INTEGER; t : CARDINAL;'#10'BEGIN'#10,
    '  y := 1970; mo := 1; d := 1; h := 0; mi := 0; s := 0; ms := 0;'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  t := Scr[0];'#10'  ms := CAST(CARDINAL, Scr[1]) DIV 1000;'#10,
    '  s := t MOD 60; t := t DIV 60;'#10'  mi := t MOD 60; t := t DIV 60;'#10'  h := t MOD 24; t := t DIV 24;'#10'  z := VAL(INTEGER, t) + 719468;'#10'  era := z DIV 146097;'#10'  doe := z - era * 146097;'#10,
    '  yoe := (doe - doe DIV 1460 + doe DIV 36524 - doe DIV 146096) DIV 365;'#10'  doy := doe - (365 * yoe + yoe DIV 4 - yoe DIV 100);'#10'  mp := (5 * doy + 2) DIV 153;'#10'  d := doy - (153 * mp + 2) DIV 5 + 1;'#10,
    '  IF mp < 10 THEN mo := mp + 3 ELSE mo := mp - 9 END;'#10'  y := yoe + era * 400;'#10'  IF mo <= 2 THEN INC(y) END'#10'#ELSIF OS2'#10'  r := DosGetDateTime(ADR(Scr[6]));'#10,
    '  h := PeekB(ADR(Scr[6])); mi := PeekB(ADR(Scr[6]) + 1);'#10'  s := PeekB(ADR(Scr[6]) + 2); ms := PeekB(ADR(Scr[6]) + 3) * 10;'#10'  d := PeekB(ADR(Scr[6]) + 4); mo := PeekB(ADR(Scr[6]) + 5);'#10,
    '  y := PeekW(ADR(Scr[6]) + 6)'#10'#ELSIF WIN32'#10'  GetLocalTime(ADR(Scr[6]));'#10'  y := PeekW(ADR(Scr[6])); mo := PeekW(ADR(Scr[6]) + 2);'#10'  d := PeekW(ADR(Scr[6]) + 6); h := PeekW(ADR(Scr[6]) + 8);'#10,
    '  mi := PeekW(ADR(Scr[6]) + 10); s := PeekW(ADR(Scr[6]) + 12);'#10'  ms := PeekW(ADR(Scr[6]) + 14)'#10'#ELSE'#10'  SetRegs(2A00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10,
    '    y := Regs[2]; mo := Regs[3] DIV 256; d := Regs[3] MOD 256'#10'  END;'#10'  SetRegs(2C00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    h := Regs[2] DIV 256; mi := Regs[2] MOD 256;'#10,
    '    s := Regs[3] DIV 256; ms := (Regs[3] MOD 256) * 10'#10'  END'#10'#END'#10'END OsDateTime;'#10#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(54, fd, 5401H, CAST(INTEGER, ADR(Scr[16]))) = 0'#10'#ELSIF OS2'#10'  Scr[6] := 0;'#10'  r := DosQueryHType(fd, ADR(Scr[6]), ADR(Scr[7]));'#10'  RETURN Scr[6] MOD 256 = 1'#10'#ELSIF WIN32'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSE r := HErr END;'#10'  RETURN GetConsoleMode(r, ADR(Scr[6])) # 0'#10'#ELSE'#10'  IF NOT Dos(4400H, fd, 0, NIL) THEN RETURN FALSE END;'#10,
    '  RETURN Regs[3] MOD 256 >= 128'#10'#END'#10'END OsIsConsole;'#10#10'(* ---------------- arguments, environnement ---------------- *)'#10#10'PROCEDURE ArgAdd(p : ADDRESS; n : CARDINAL);'#10'VAR i : CARDINAL;'#10'BEGIN'#10,
    '  IF NArgs > 63 THEN RETURN END;'#10'  ArgPos[NArgs] := ArgTop;'#10'  i := 0;'#10'  WHILE (i < n) AND (ArgTop < 2047) DO'#10'    ArgBuf[ArgTop] := CHR(PeekB(p + i)); INC(ArgTop); INC(i)'#10'  END;'#10,
    '  ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'  INC(NArgs)'#10'END ArgAdd;'#10#10'PROCEDURE SplitArgs(p : ADDRESS; n : CARDINAL);'#10'VAR i, c : CARDINAL; quote : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10,
    '    (* blancs et caracteres de controle (CR de la queue de commande DOS) *)'#10'    WHILE (i < n) AND (PeekB(p + i) <= 32) DO INC(i) END;'#10'    IF (i >= n) OR (NArgs > 63) THEN EXIT END;'#10,
    '    ArgPos[NArgs] := ArgTop;'#10'    quote := FALSE;'#10'    LOOP'#10'      IF i >= n THEN EXIT END;'#10'      c := PeekB(p + i);'#10'      IF (c < 32) OR ((c = 32) OR (c = 9)) AND NOT quote THEN EXIT END;'#10,
    '      IF c = 34 THEN quote := NOT quote'#10'      ELSIF ArgTop < 2047 THEN ArgBuf[ArgTop] := CHR(c); INC(ArgTop)'#10'      END;'#10'      INC(i)'#10'    END;'#10'    ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10,
    '    INC(NArgs)'#10'  END'#10'END SplitArgs;'#10#10'PROCEDURE LoadArgs;'#10'VAR p, q : ADDRESS; n, i : CARDINAL;'#10'BEGIN'#10'  IF ArgsDone THEN RETURN END;'#10'  ArgsDone := TRUE;'#10'  NArgs := 0; ArgTop := 0;'#10'#IF LINUX'#10,
    '  p := StartupInfo(0);'#10'  n := Peek(p);'#10'  i := 0;'#10'  WHILE i < n DO'#10'    q := CAST(ADDRESS, Peek(p + 4 + 4 * i));'#10'    ArgAdd(q, ZLen(q));'#10'    INC(i)'#10'  END'#10'#ELSIF OS2'#10'  p := StartupInfo(0);'#10,
    '  IF p # NIL THEN'#10'    n := ZLen(p);'#10'    ArgAdd(p, n);'#10'    q := p + n + 1;'#10'    SplitArgs(q, ZLen(q))'#10'  END'#10'#ELSIF WIN32'#10'  p := GetCommandLineA();'#10'  SplitArgs(p, ZLen(p))'#10'#ELSE'#10,
    '  p := StartupInfo(0);   (* PSP:0000 (pointeur long) *)'#10'  (* nom du programme : apres l''environnement (deux 0, puis un mot) *)'#10'  q := CAST(ADDRESS, PeekW(p + 2CH) * 65536);'#10'  IF q # NIL THEN'#10,
    '    i := 0;'#10'    WHILE (i < 32000) AND NOT ((PeekB(q + i) = 0) AND (PeekB(q + i + 1) = 0)) DO INC(i) END;'#10'    q := q + i + 4;'#10'    ArgAdd(q, ZLen(q))'#10'  ELSE'#10'    ArgAdd(p, 0)'#10'  END;'#10,
    '  n := PeekB(p + 80H);'#10'  SplitArgs(p + 81H, n)'#10'#END'#10'END LoadArgs;'#10#10'PROCEDURE ArgCount() : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF NArgs = 0 THEN RETURN 0 END;'#10'  RETURN NArgs - 1'#10'END ArgCount;'#10#10,
    'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF n >= NArgs THEN s[0] := 0C; RETURN FALSE END;'#10'  i := 0;'#10,
    '  WHILE (i < ArgLen[n]) AND (i <= HIGH(s)) DO s[i] := ArgBuf[ArgPos[n] + i]; INC(i) END;'#10'  IF i <= HIGH(s) THEN s[i] := 0C END;'#10'  RETURN TRUE'#10'END GetArg;'#10#10'PROCEDURE CapC(c : CHAR) : CHAR;'#10'BEGIN'#10,
    '  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END CapC;'#10#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR z : ARRAY [0..259] OF CHAR; p, e : ADDRESS; i, k, n : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'  n := ZLen(ADR(z));'#10'  v[0] := 0C;'#10'  p := NIL;'#10'#IF OS2'#10'  Scr[7] := 0;'#10,
    '  IF DosScanEnv(ADR(z), ADR(Scr[7])) # 0 THEN RETURN FALSE END;'#10'  p := CAST(ADDRESS, Scr[7]);'#10'#ELSIF WIN32'#10'  k := GetEnvironmentVariableA(ADR(z), ADR(v), HIGH(v) + 1);'#10,
    '  RETURN (k > 0) AND (k <= HIGH(v));'#10'#ELSE'#10'#IF LINUX'#10'  e := StartupInfo(0);'#10'  e := e + 8 + 4 * CAST(CARDINAL, Peek(e));'#10'  k := 0;'#10'  WHILE (p = NIL) AND (Peek(e + 4 * k) # 0) DO'#10,
    '    p := CAST(ADDRESS, Peek(e + 4 * k));'#10'#ELSE'#10'  e := CAST(ADDRESS, PeekW(StartupInfo(0) + 2CH) * 65536);'#10'  k := 0;'#10'  WHILE (p = NIL) AND (e # NIL) AND (PeekB(e + k) # 0) DO'#10'    p := e + k;'#10'#END'#10,
    '    ok := TRUE;'#10'    i := 0;'#10'    WHILE ok AND (i < n) DO'#10'      IF CapC(CHR(PeekB(p + i))) # CapC(z[i]) THEN ok := FALSE END;'#10'      INC(i)'#10'    END;'#10'    IF ok AND (PeekB(p + n) = 61) THEN p := p + n + 1'#10,
    '    ELSE'#10'#IF LINUX'#10'      INC(k);'#10'#ELSE'#10'      k := k + ZLen(p) + 1;'#10'#END'#10'      p := NIL'#10'    END'#10'  END;'#10'#END'#10'  IF p = NIL THEN RETURN FALSE END;'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(v)) AND (PeekB(p + i) # 0) DO v[i] := CHR(PeekB(p + i)); INC(i) END;'#10'  IF i <= HIGH(v) THEN v[i] := 0C END;'#10'  RETURN TRUE'#10'END GetEnv;'#10#10,
    '(* ---------------- sortie et entree standard ---------------- *)'#10#10'PROCEDURE OutFlush;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF OutLen > 0 THEN'#10'    r := OsWrite(OutFd, ADR(OutBuf), OutLen);'#10'    OutLen := 0'#10'  END'#10,
    'END OutFlush;'#10#10'PROCEDURE OutChar(c : CHAR);'#10'BEGIN'#10'  IF OutLen >= OUTMAX THEN OutFlush END;'#10'  OutBuf[OutLen] := c;'#10'  INC(OutLen)'#10'END OutChar;'#10#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10,
    'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO OutChar(s[i]); INC(i) END'#10'END OutStr;'#10#10'PROCEDURE OutLn;'#10'BEGIN'#10'#IF NOT LINUX'#10'  OutChar(15C);'#10'#END'#10'  OutChar(12C);'#10,
    '  IF OsIsConsole(OutFd) THEN OutFlush END'#10'END OutLn;'#10#10'PROCEDURE OutCard(n : CARDINAL);'#10'VAR b : ARRAY [0..11] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10'  WHILE i > 0 DO DEC(i); OutChar(b[i]) END'#10'END OutCard;'#10#10'PROCEDURE OutInt(n : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN'#10,
    '    OutChar(''-'');'#10'    OutCard(CAST(CARDINAL, -(n + 1)) + 1)'#10'  ELSE OutCard(n)'#10'  END'#10'END OutInt;'#10#10'PROCEDURE SetOutput(fd : INTEGER);'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := fd'#10'END SetOutput;'#10#10,
    'PROCEDURE SetInput(fd : INTEGER);'#10'BEGIN'#10'  InFd := fd;'#10'  InPos := 0; InLen := 0'#10'END SetInput;'#10#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF InPos >= InLen THEN'#10,
    '    IF InFd = 0 THEN OutFlush END;'#10'    r := OsRead(InFd, ADR(InBuf), INMAX);'#10'    IF r <= 0 THEN InLen := 0; InPos := 0; c := 0C; RETURN FALSE END;'#10'    InLen := r; InPos := 0'#10'  END;'#10,
    '  c := InBuf[InPos];'#10'  INC(InPos);'#10'  RETURN TRUE'#10'END InChar;'#10#10'(* ---------------- fin du programme, erreurs ---------------- *)'#10#10'PROCEDURE AtExit(p : PROC);'#10'BEGIN'#10,
    '  IF ExitN <= 15 THEN ExitProcs[ExitN] := p; INC(ExitN) END'#10'END AtExit;'#10#10'PROCEDURE RunExit;'#10'VAR p : PROC;'#10'BEGIN'#10'  IF Finishing THEN RETURN END;'#10'  Finishing := TRUE;'#10'  WHILE ExitN > 0 DO'#10,
    '    DEC(ExitN);'#10'    p := ExitProcs[ExitN];'#10'    p'#10'  END;'#10'  OutFlush'#10'END RunExit;'#10#10'PROCEDURE Halt(code : INTEGER);'#10'BEGIN'#10'  RunExit;'#10'  OsExit(code)'#10'END Halt;'#10#10'PROCEDURE Finish;'#10'BEGIN'#10'  RunExit;'#10,
    '  OsExit(ExitCode)'#10'END Finish;'#10#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'VAR f, l : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := 2;'#10'  OutLn;'#10'  OutStr("Erreur d''ex'#130'cution : ");'#10'  OutStr(msg);'#10,
    '  f := CurPos DIV 65536;'#10'  l := CurPos MOD 65536;'#10'  IF (l > 0) AND (FileTab # NIL) AND (f < FileCnt) THEN'#10'    OutStr('' ('');'#10'    p := CAST(ADDRESS, Peek(FileTab + 4 * f));'#10,
    '    WHILE PeekB(p) # 0 DO OutChar(CHR(PeekB(p))); p := p + 1 END;'#10'    OutStr('', ligne '');'#10'    OutCard(l);'#10'    OutChar('')'')'#10'  END;'#10'  OutLn;'#10'  OutFlush;'#10'  OutFd := 1;'#10'  RunExit;'#10'  OsExit(1)'#10'END Error;'#10#10,
    'PROCEDURE IndexError;'#10'BEGIN'#10'  Error(''indice hors des bornes du tableau'')'#10'END IndexError;'#10#10'PROCEDURE RangeError;'#10'BEGIN'#10'  Error("valeur hors de l''intervalle")'#10'END RangeError;'#10#10'PROCEDURE CaseError;'#10,
    'BEGIN'#10'  Error(''aucune branche du CASE pour cette valeur'')'#10'END CaseError;'#10#10'PROCEDURE NoReturn;'#10'BEGIN'#10'  Error(''fin de fonction sans RETURN'')'#10'END NoReturn;'#10#10'PROCEDURE AssertFail(msg : ADDRESS);'#10,
    'VAR m : ARRAY [0..199] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  IF msg # NIL THEN'#10'    WHILE (i < 199) AND (PeekB(msg + i) # 0) DO m[i] := CHR(PeekB(msg + i)); INC(i) END'#10'  END;'#10'  m[i] := 0C;'#10,
    '  IF i = 0 THEN Error(''assertion fausse (ASSERT)'') ELSE Error(m) END'#10'END AssertFail;'#10#10'PROCEDURE ThrowOverflow;'#10'BEGIN'#10'  Error(''d'#130'bordement arithm'#130'tique'')'#10'END ThrowOverflow;'#10#10'PROCEDURE ThrowNull;'#10'BEGIN'#10,
    '  Error(''pointeur NIL d'#130'r'#130'f'#130'renc'#130''')'#10'END ThrowNull;'#10#10'PROCEDURE ThrowDivZero;'#10'BEGIN'#10'  Error(''division par z'#130'ro'')'#10'END ThrowDivZero;'#10#10'PROCEDURE ThrowCast;'#10'BEGIN'#10'  Error(''conversion impossible'')'#10,
    'END ThrowCast;'#10#10'PROCEDURE ThrowTooBig;'#10'BEGIN'#10'  Error(''bloc trop grand pour le tas'')'#10'END ThrowTooBig;'#10#10'PROCEDURE StackOverflow;'#10'BEGIN'#10'  StackLo := 0;'#10'  Error(''d'#130'bordement de la pile'')'#10,
    'END StackOverflow;'#10#10'PROCEDURE Unhandled(e : INTEGER);'#10'BEGIN'#10'  Error(''exception'')'#10'END Unhandled;'#10#10'PROCEDURE MoreHeap(size : CARDINAL);'#10'VAR n : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  n := size + 64;'#10,
    '  IF n < 1048576 THEN n := 1048576 END;'#10'  p := OsAlloc(n);'#10'  IF p = NIL THEN Error(''m'#130'moire insuffisante'') END;'#10'  MemSet(p, 0, n);'#10'  SetHeap(p, p + (n - 16))'#10'END MoreHeap;'#10#10,
    'PROCEDURE MulOvf4(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER; neg : BOOLEAN; ua, ub : CARDINAL;'#10'BEGIN'#10'  neg := (a < 0) # (b < 0);'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  IF (ua # 0) AND (ub > 0FFFFFFFFH DIV ua) THEN ThrowOverflow END;'#10'  ua := ua * ub;'#10'  IF neg THEN'#10,
    '    IF ua > 80000000H THEN ThrowOverflow END;'#10'    RETURN -CAST(INTEGER, ua - 1) - 1'#10'  END;'#10'  IF ua > 7FFFFFFFH THEN ThrowOverflow END;'#10'  RETURN ua'#10'END MulOvf4;'#10#10,
    'PROCEDURE MulOvfU4(a, b : CARDINAL) : CARDINAL;'#10'BEGIN'#10'  IF (a # 0) AND (b > 0FFFFFFFFH DIV a) THEN ThrowOverflow END;'#10'  RETURN a * b'#10'END MulOvfU4;'#10#10,
    '(* ---------------- operations du langage ---------------- *)'#10#10'PROCEDURE DivI(a, b : INTEGER) : INTEGER;'#10'(* division entiere arrondie vers moins l''infini (DIV de Modula-2) *)'#10,
    'VAR ua, ub, q : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  q := ua DIV ub;'#10'  IF (a < 0) = (b < 0) THEN RETURN q END;'#10'  IF ua MOD ub # 0 THEN INC(q) END;'#10'  RETURN -CAST(INTEGER, q)'#10,
    'END DivI;'#10#10'PROCEDURE ModI(a, b : INTEGER) : INTEGER;'#10'(* reste du meme signe que le diviseur *)'#10'VAR ua, ub, r : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10,
    '  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  r := ua MOD ub;'#10'  IF r = 0 THEN RETURN 0 END;'#10,
    '  IF (a < 0) = (b < 0) THEN'#10'    IF b < 0 THEN RETURN -CAST(INTEGER, r) END;'#10'    RETURN r'#10'  END;'#10'  IF b < 0 THEN RETURN CAST(INTEGER, r) - CAST(INTEGER, ub) END;'#10'  RETURN CAST(INTEGER, ub - r)'#10,
    'END ModI;'#10#10'PROCEDURE Cap(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  CASE ORD(c) OF'#10'    130 : RETURN 220C'#10'  | 138 : RETURN 324C'#10'  | 133 : RETURN 267C'#10,
    '  | 135 : RETURN 200C'#10'  | 136 : RETURN 322C'#10'  | 129 : RETURN 232C'#10'  ELSE'#10'  END;'#10'  RETURN c'#10'END Cap;'#10#10'PROCEDURE SetRange(lo, hi : INTEGER) : BITSET;'#10'VAR s : BITSET; i : INTEGER;'#10'BEGIN'#10'  s := {};'#10,
    '  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 31 THEN hi := 31 END;'#10'  i := lo;'#10'  WHILE i <= hi DO INCL(s, i); INC(i) END;'#10'  RETURN s'#10'END SetRange;'#10#10'PROCEDURE SmallIn(e : INTEGER; s : BITSET) : BOOLEAN;'#10,
    'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RETURN FALSE END;'#10'  RETURN ODD(SHR(CAST(CARDINAL, s), e))'#10'END SmallIn;'#10#10'PROCEDURE SetIncl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITOR(CAST(CARDINAL, s), SHL(1, e)))'#10'END SetIncl;'#10#10'PROCEDURE SetExcl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITAND(CAST(CARDINAL, s), BITXOR(0FFFFFFFFH, SHL(1, e))))'#10'END SetExcl;'#10#10'PROCEDURE BigIn(e : INTEGER; s : ADDRESS) : BOOLEAN;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 255) THEN RETURN FALSE END;'#10'  RETURN ODD(PeekB(s + CAST(CARDINAL, e) DIV 8) DIV VAL(CARDINAL, SHL(1, e MOD 8)))'#10'END BigIn;'#10#10'PROCEDURE BigInR(s : ADDRESS; e : INTEGER) : BOOLEAN;'#10,
    'BEGIN'#10'  RETURN BigIn(e, s)'#10'END BigInR;'#10#10'PROCEDURE BigIncl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + CAST(CARDINAL, e) DIV 8;'#10,
    '  PokeB(p, BITOR(PeekB(p), SHL(1, e MOD 8)))'#10'END BigIncl;'#10#10'PROCEDURE BigExcl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10,
    '  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITAND(PeekB(p), 255 - SHL(1, e MOD 8)))'#10'END BigExcl;'#10#10'PROCEDURE BigInclRange(s : ADDRESS; lo, hi : INTEGER);'#10'BEGIN'#10'  IF lo < 0 THEN lo := 0 END;'#10,
    '  IF hi > 255 THEN hi := 255 END;'#10'  WHILE lo <= hi DO BigIncl(s, lo); INC(lo) END'#10'END BigInclRange;'#10#10'PROCEDURE BigSetOp(a, b, d : ADDRESS; op : INTEGER);'#10'VAR i : CARDINAL; x, y, r : CARDINAL;'#10'BEGIN'#10,
    '  FOR i := 0 TO 7 DO'#10'    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    CASE op OF'#10'      1 : r := BITOR(x, y)'#10'    | 2 : r := BITAND(x, y)'#10'    | 3 : r := BITAND(x, BITXOR(y, 0FFFFFFFFH))'#10,
    '    ELSE r := BITXOR(x, y)'#10'    END;'#10'    Poke(d + 4 * i, r)'#10'  END'#10'END BigSetOp;'#10#10'PROCEDURE BigSetCmp(a, b : ADDRESS; cc : INTEGER) : BOOLEAN;'#10'VAR i : CARDINAL; x, y : CARDINAL; eq, le, ge : BOOLEAN;'#10,
    'BEGIN'#10'  eq := TRUE; le := TRUE; ge := TRUE;'#10'  FOR i := 0 TO 7 DO'#10'    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    IF x # y THEN eq := FALSE END;'#10,
    '    IF BITAND(x, BITXOR(y, 0FFFFFFFFH)) # 0 THEN le := FALSE END;'#10'    IF BITAND(y, BITXOR(x, 0FFFFFFFFH)) # 0 THEN ge := FALSE END'#10'  END;'#10'  CASE cc OF'#10'    1 : RETURN eq'#10'  | 2 : RETURN NOT eq'#10,
    '  | 4 : RETURN le'#10'  | 6 : RETURN ge'#10'  ELSE RETURN FALSE'#10'  END'#10'END BigSetCmp;'#10#10'PROCEDURE MaxI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxI;'#10,
    'PROCEDURE MinI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinI;'#10'PROCEDURE MaxC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxC;'#10,
    'PROCEDURE MinC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinC;'#10'PROCEDURE MaxR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxR;'#10,
    'PROCEDURE MinR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinR;'#10#10'PROCEDURE RoundR(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10,
    '  RETURN -FFloor(-x + 0.5)'#10'END RoundR;'#10#10'PROCEDURE Shift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n >= 32 THEN RETURN 0 ELSIF n <= -32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SHL(v, n)'#10,
    '  ELSE RETURN SHR(v, -n)'#10'  END'#10'END Shift;'#10#10'PROCEDURE Rotate(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  n := n MOD 32;'#10'  IF n = 0 THEN RETURN v END;'#10'  RETURN BITOR(SHL(v, n), SHR(v, 32 - n))'#10'END Rotate;'#10#10,
    '(* ---------------- pile secondaire ---------------- *)'#10#10'PROCEDURE SSInit;'#10'VAR a : ADDRESS;'#10'BEGIN'#10'  a := HeapAlloc(SSSIZE);'#10'  SSPtr := CAST(CARDINAL, a);'#10'  SSEnd := SSPtr + SSSIZE'#10'END SSInit;'#10#10,
    'PROCEDURE SSMark() : CARDINAL;'#10'BEGIN'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  RETURN SSPtr'#10'END SSMark;'#10#10'PROCEDURE SSAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p : CARDINAL;'#10'BEGIN'#10'  n := (n + 3) DIV 4 * 4;'#10,
    '  IF SSPtr = 0 THEN SSInit END;'#10'  IF (n > SSEnd - SSPtr) THEN'#10'    (* trop petit : un bloc du tas *)'#10'    RETURN HeapAlloc(n)'#10'  END;'#10'  p := SSPtr;'#10'  SSPtr := SSPtr + n;'#10'  RETURN CAST(ADDRESS, p)'#10,
    'END SSAlloc;'#10#10'PROCEDURE SSRelease(m : CARDINAL);'#10'BEGIN'#10'  IF m # 0 THEN SSPtr := m END'#10'END SSRelease;'#10#10'(* ---------------- tas (NEW, DISPOSE, Storage) ---------------- *)'#10#10,
    'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL; q, prev : ADDRESS;'#10'BEGIN'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10,
    '    IF FreeList[k] # NIL THEN'#10'      p := FreeList[k];'#10'      FreeList[k] := CAST(ADDRESS, Peek(p));'#10'      MemSet(p, 0, n);'#10'      RETURN'#10'    END'#10'  ELSE'#10'    q := BigFree; prev := NIL;'#10,
    '    WHILE q # NIL DO'#10'      IF CAST(CARDINAL, Peek(q + 4)) = n THEN'#10'        IF prev = NIL THEN BigFree := CAST(ADDRESS, Peek(q)) ELSE Poke(prev, Peek(q)) END;'#10'        MemSet(q, 0, n);'#10'        p := q;'#10,
    '        RETURN'#10'      END;'#10'      prev := q;'#10'      q := CAST(ADDRESS, Peek(q))'#10'    END'#10'  END;'#10'  p := HeapAlloc(n)'#10'END Allocate;'#10#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL;'#10,
    'BEGIN'#10'  IF p = NIL THEN RETURN END;'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    Poke(p, CAST(INTEGER, FreeList[k]));'#10'    FreeList[k] := p'#10'  ELSE'#10,
    '    Poke(p, CAST(INTEGER, BigFree));'#10'    Poke(p + 4, n);'#10'    BigFree := p'#10'  END;'#10'  p := NIL'#10'END Deallocate;'#10#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'BEGIN'#10'#IF DOS'#10'  RETURN n < 65000'#10'#ELSE'#10,
    '  RETURN n < 40000000H'#10'#END'#10'END HeapAvailable;'#10#10'(* ---------------- coroutines ---------------- *)'#10#10'PROCEDURE CoStart(p : PROC);'#10'BEGIN'#10'  p;'#10'  Halt(0)'#10'END CoStart;'#10#10,
    'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'VAR top : ADDRESS; lin, seg : CARDINAL;'#10'BEGIN'#10'  IF n < 256 THEN Error(''espace de travail trop petit (NEWPROCESS)'') END;'#10,
    '  StackLo := 0;   (* coroutines : plus de controle de la pile *)'#10'#IF DOS'#10'  lin := (CAST(CARDINAL, ws) DIV 65536) * 16 + CAST(CARDINAL, ws) MOD 65536 + n - 32;'#10,
    '  IF lin >= 0FFE0H THEN seg := (lin - 0FFE0H + 15) DIV 16 ELSE seg := 0 END;  (* cadre sous FFFFh *)'#10'  top := CAST(ADDRESS, seg * 65536 + (lin - seg * 16));'#10'#ELSE'#10'  top := ws + ((n - 32) DIV 4 * 4);'#10,
    '#END'#10'  MemSet(top, 0, 32);'#10'  Poke(top + 20, CAST(INTEGER, ADR(CoStart)));'#10'  Poke(top + 24, 0);'#10'  Poke(top + 28, CAST(INTEGER, p));'#10'  prc := top'#10'END NewProcess;'#10#10,
    'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10'VAR t : ADDRESS;'#10'BEGIN'#10'  t := to;'#10'  CoSwitch(ADR(from), t)'#10'END Transfer;'#10#10'BEGIN'#10'  OutLen := 0;'#10'  OutFd := 1;'#10'  InFd := 0;'#10'  StackLo := 0;'#10'#IF NOT DOS'#10,
    '  IF StackSize >= 65536 THEN StackLo := GetEbp() - StackSize + 32768 END;'#10'#END'#10'#IF WIN32'#10'  HIn := GetStdHandle(-10);'#10'  HOut := GetStdHandle(-11);'#10'  HErr := GetStdHandle(-12);'#10'#END'#10'#IF DOS'#10,
    '  RDs := CAST(CARDINAL, StartupAddr(0)) DIV 65536;'#10'#END'#10'END M2RTS.'#10'%%DEF PL1LIB'#10'DEFINITION MODULE PL1LIB;'#10#10'(* Support d''execution des programmes PL/I traduits par PL1C : pile des'#10,
    '   chaines temporaires, chaines de caracteres et de bits, conversions,'#10'   PUT et GET (LIST, EDIT, DATA, STRING), fichiers STREAM et RECORD,'#10,
    '   conditions et ON-units, fonctions mathematiques. Une chaine est'#10'   toujours (adresse, longueur) ; une chaine VARYING est rangee comme un'#10,
    '   article (longueur sur 4 octets, puis les caracteres). Une chaine de'#10'   bits est faite des caracteres ''0'' et ''1''. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'VAR'#10,
    '  PlPend : INTEGER;   (* condition en attente (0 : aucune) *)'#10'  PlHnd  : INTEGER;   (* ON-unit a executer pour cette condition *)'#10#10'PROCEDURE PlStart(pool : INTEGER) : ADDRESS;'#10,
    'PROCEDURE PlPool(a : ADDRESS; s : ARRAY OF CHAR);'#10'PROCEDURE PlPoolC(a : ADDRESS; c : INTEGER);'#10'PROCEDURE PlEnd;'#10'PROCEDURE PlStop;'#10#10'(* pile des chaines temporaires *)'#10'PROCEDURE PlMark() : INTEGER;'#10,
    'PROCEDURE PlRel(m : INTEGER);'#10'PROCEDURE PlVLen(v : ADDRESS) : INTEGER;'#10'PROCEDURE PlBA(b : BOOLEAN) : ADDRESS;'#10#10'(* chaines *)'#10,
    'PROCEDURE PlCat(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlAsgF(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10,
    'PROCEDURE PlAsgB(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10'PROCEDURE PlAsgV(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10,
    'PROCEDURE PlTmpS(n : INTEGER; s : ADDRESS; l : INTEGER; bit : BOOLEAN) : ADDRESS;'#10'PROCEDURE PlTmpV(n : INTEGER; s : ADDRESS; l : INTEGER) : ADDRESS;'#10,
    'PROCEDURE PlCopyS(s : ADDRESS; l : INTEGER; VAR ra : ADDRESS);'#10'PROCEDURE PlCmpS(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlCmpB(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10'PROCEDURE PlTrue(a : ADDRESS; l : INTEGER) : BOOLEAN;'#10,
    'PROCEDURE PlSubstr(a : ADDRESS; l, i, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlSubAsg(d : ADDRESS; dl, i, n : INTEGER; s : ADDRESS; l : INTEGER; bit : BOOLEAN);'#10,
    'PROCEDURE PlIndex(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10'PROCEDURE PlVerify(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlSearch(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10'PROCEDURE PlTally(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlTransl(a : ADDRESS; l : INTEGER; ta : ADDRESS; tl : INTEGER; fa : ADDRESS; fl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlRepeat(a : ADDRESS; l, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlTrim(a : ADDRESS; l, mode : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlTrim3(a : ADDRESS; l : INTEGER; la : ADDRESS; ll : INTEGER; ta : ADDRESS; tl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlCase(a : ADDRESS; l : INTEGER; up : BOOLEAN; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlRev(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlJust(a : ADDRESS; l, n, mode : INTEGER; pa : ADDRESS; pl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlFill(c, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlRank(a : ADDRESS; l : INTEGER) : INTEGER;'#10'PROCEDURE PlBitOp(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, op : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlBitNot(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlBool(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER; ma : ADDRESS; ml : INTEGER; VAR ra : ADDRESS;',
    ' VAR rl : INTEGER);'#10#10'(* conversions *)'#10'PROCEDURE PlCvI(v, p : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlCvD(v : LONGREAL; p, q : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlCvF(v : LONGREAL; p : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlCvP(v : ADDRESS; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlCvBit(v, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlCvCB(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'PROCEDURE PlCvBC(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlS2R(a : ADDRESS; l : INTEGER) : LONGREAL;'#10'PROCEDURE PlS2I(a : ADDRESS; l : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlB2I(a : ADDRESS; l : INTEGER) : INTEGER;'#10'PROCEDURE PlTrunc(x : LONGREAL) : INTEGER;'#10'PROCEDURE PlDec(x : LONGREAL; q : INTEGER) : LONGREAL;'#10,
    'PROCEDURE PlRound(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'PROCEDURE PlDivR(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE PlDivI(a, b : INTEGER) : INTEGER;'#10'PROCEDURE PlModI(a, b : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlRemI(a, b : INTEGER) : INTEGER;'#10'PROCEDURE PlModR(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE PlRemR(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE PlPowI(a, n : INTEGER) : INTEGER;'#10,
    'PROCEDURE PlPowR(x, y : LONGREAL) : LONGREAL;'#10'PROCEDURE PlMath(f : INTEGER; x : LONGREAL) : LONGREAL;'#10'PROCEDURE PlAtan2(y, x : LONGREAL; deg : BOOLEAN) : LONGREAL;'#10,
    'PROCEDURE PlRandom(seed : INTEGER) : LONGREAL;'#10'PROCEDURE PlDate(k : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlSignI(v : INTEGER) : INTEGER;'#10'PROCEDURE PlSignR(v : LONGREAL) : INTEGER;'#10#10,
    '(* sortie : PUT *)'#10'PROCEDURE PlPutF(f : INTEGER);'#10'PROCEDURE PlPutS(d : ADDRESS; n : INTEGER; vary : BOOLEAN);'#10'PROCEDURE PlSkip(n : INTEGER);'#10'PROCEDURE PlPage;'#10'PROCEDURE PlLine(n : INTEGER);'#10,
    'PROCEDURE PlLsS(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlLsB(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlLsI(v, p : INTEGER);'#10'PROCEDURE PlLsD(v : LONGREAL; p, q : INTEGER);'#10,
    'PROCEDURE PlLsF(v : LONGREAL; p : INTEGER);'#10'PROCEDURE PlLsP(v : ADDRESS);'#10'PROCEDURE PlDName(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlFmt(a : ADDRESS; l : INTEGER);'#10,
    'PROCEDURE PlEdS(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlEdB(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlEdI(v, p : INTEGER);'#10'PROCEDURE PlEdD(v : LONGREAL; p, q : INTEGER);'#10,
    'PROCEDURE PlEdF(v : LONGREAL; p : INTEGER);'#10'PROCEDURE PlPutE;'#10#10'(* entree : GET, DISPLAY *)'#10'PROCEDURE PlGetF(f : INTEGER);'#10'PROCEDURE PlGetS(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlGSkip(n : INTEGER);'#10,
    'PROCEDURE PlGtL(VAR ra : ADDRESS; VAR rl : INTEGER) : BOOLEAN;'#10'PROCEDURE PlGtE(VAR ra : ADDRESS; VAR rl : INTEGER) : BOOLEAN;'#10'PROCEDURE PlGtKind() : INTEGER;'#10'PROCEDURE PlGetE;'#10,
    'PROCEDURE PlDisp(a : ADDRESS; l : INTEGER);'#10'PROCEDURE PlReply(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10#10'(* fichiers *)'#10,
    'PROCEDURE PlFile(id : INTEGER; na : ADDRESS; nl, attr : INTEGER);'#10'PROCEDURE PlOpen(id, attr : INTEGER; ta : ADDRESS; tl, ls, ps : INTEGER);'#10'PROCEDURE PlClose(id : INTEGER);'#10,
    'PROCEDURE PlRead(id : INTEGER; a : ADDRESS; n, kind : INTEGER);'#10'PROCEDURE PlWrite(id : INTEGER; a : ADDRESS; n, kind : INTEGER);'#10#10'(* conditions *)'#10'PROCEDURE PlOnMark() : INTEGER;'#10,
    'PROCEDURE PlOnRel(m : INTEGER);'#10'PROCEDURE PlOn(c, q, u, m : INTEGER);'#10'PROCEDURE PlRevert(c, q, m : INTEGER);'#10'PROCEDURE PlSignal(c, q : INTEGER);'#10'PROCEDURE PlDone;'#10'PROCEDURE PlOnCode() : INTEGER;'#10,
    'PROCEDURE PlOnFile(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlCName(q : INTEGER; a : ADDRESS; l : INTEGER);'#10#10'(* tas, divers *)'#10'PROCEDURE PlAlloc(n : INTEGER) : ADDRESS;'#10,
    'PROCEDURE PlFree(p : ADDRESS; n : INTEGER);'#10'PROCEDURE PlParm(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlRetS(a : ADDRESS; l : INTEGER);'#10,
    'PROCEDURE PlRetF(a : ADDRESS; l, n : INTEGER; bit : BOOLEAN);'#10'PROCEDURE PlRetGet(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'PROCEDURE PlPicE(v : LONGREAL; pa : ADDRESS; pl : INTEGER; d : ADDRESS);'#10,
    'PROCEDURE PlPicV(a : ADDRESS; pa : ADDRESS; pl : INTEGER) : LONGREAL;'#10'PROCEDURE PlSubChk(i, lo, hi : INTEGER) : INTEGER;'#10'PROCEDURE PlNoUnit;'#10'PROCEDURE PlTake;'#10'PROCEDURE PlGoOut;'#10,
    'PROCEDURE PlZero(a : ADDRESS; n : INTEGER);'#10'PROCEDURE PlDelay(ms : INTEGER);'#10'PROCEDURE PlNoSel;'#10'PROCEDURE PlNoRet;'#10#10'END PL1LIB.'#10'%%MOD PL1LIB'#10'IMPLEMENTATION MODULE PL1LIB;'#10#10,
    'FROM SYSTEM IMPORT ADDRESS, ADR, CAST;'#10'FROM M2RTS IMPORT PeekB, PokeB, Peek, Poke, MemMove, MemSet, Allocate, Deallocate,'#10,
    '  Error, Halt, OutFlush, AtExit, OsWrite, OsRead, OsOpen, OsClose, OsIsConsole,'#10'  OsDateTime, OsTicks, ArgCount, GetArg, FSqrt, FSin, FCos, FTan, FArcTan, FArcTan2,'#10,
    '  FExp, FLn, FFloor, FCeiling, FTrunc, FAbs, OsSleep;'#10#10'CONST'#10'#IF DOS'#10'  SSZ = 12288;'#10'  RETMAX = 2048;'#10'  PSMAX = 2048;'#10'  FBUF = 256;'#10'  MAXF = 12;'#10'  MAXH = 32;'#10'#ELSE'#10'  SSZ = 1048576;'#10'  RETMAX = 65536;'#10,
    '  PSMAX = 32768;'#10'  FBUF = 4096;'#10'  MAXF = 64;'#10'  MAXH = 128;'#10'#END'#10'  NBMAX = 400;'#10'  MAXFMT = 16;'#10#10'  C_ERROR = 1; C_ENDFILE = 2; C_ZDIV = 3; C_CONV = 4; C_UNDEF = 5;'#10,
    '  C_FOFL = 6; C_OFL = 7; C_UFL = 8; C_SIZE = 9; C_SUBRG = 10; C_STRG = 11;'#10'  C_STRZ = 12; C_ENDPAGE = 13; C_KEY = 14; C_RECORD = 15; C_TRANSMIT = 16;'#10,
    '  C_FINISH = 17; C_COND = 18; C_STORAGE = 19; C_AREA = 20; C_ATTN = 21;'#10'  C_NAME = 22; C_INVOP = 23;'#10#10'VAR'#10'  SS : ARRAY [0..SSZ - 1] OF CHAR;   (* pile des chaines temporaires *)'#10'  STop : INTEGER;'#10,
    '  RetBuf : ARRAY [0..RETMAX - 1] OF CHAR;'#10'  RetL : INTEGER;'#10'  PSBuf : ARRAY [0..PSMAX - 1] OF CHAR;   (* PUT STRING / GET STRING *)'#10'  PSLen, PSPos : INTEGER;'#10,
    '  PSDest : ADDRESS; PSMax : INTEGER; PSVary : BOOLEAN;'#10'  NB : ARRAY [0..NBMAX] OF CHAR;   (* conversions *)'#10'  NL : INTEGER;'#10'  BitC : ARRAY [0..1] OF CHAR;'#10'  Pool : ADDRESS;'#10#10,
    '  (* fichiers : 1 SYSIN, 2 SYSPRINT *)'#10'  FMode, FFd, FAttr, FCol, FLine, FPage, FLs, FPs, FBp, FBn : ARRAY [0..MAXF] OF INTEGER;'#10'  FNa, FTa, FBuf : ARRAY [0..MAXF] OF ADDRESS;'#10,
    '  FNl, FTl : ARRAY [0..MAXF] OF INTEGER;'#10'  FEof, FCon, FPrint, FPend : ARRAY [0..MAXF] OF BOOLEAN;'#10'  NFiles : INTEGER;'#10'  OutF, InF : INTEGER;         (* fichier du PUT / GET en cours ; 0 : chaine *)'#10,
    '  GotEof : BOOLEAN;            (* fin de fichier rencontree pendant ce GET *)'#10'  DataMode : BOOLEAN;          (* PUT DATA *)'#10'  DPfx : ARRAY [0..63] OF CHAR;'#10'  DPl : INTEGER;'#10'  GtK : INTEGER;'#10#10,
    '  (* formats (EDIT) *)'#10'  FmA : ADDRESS; FmL, FmPos, FmDepth : INTEGER;'#10'  FmStart, FmCount : ARRAY [0..MAXFMT] OF INTEGER;'#10'  FmK : CHAR; FmW, FmD, FmS : INTEGER;'#10'  FmPa : ADDRESS; FmPl : INTEGER;'#10,
    '  FmStarted : BOOLEAN;'#10#10'  (* conditions *)'#10'  HC, HQ, HU : ARRAY [0..MAXH] OF INTEGER;'#10'  HN : INTEGER;'#10'  ImplErr : BOOLEAN;'#10'  LastCode, LastFile : INTEGER;'#10'  CNa : ARRAY [0..63] OF ADDRESS;'#10,
    '  CNl : ARRAY [0..63] OF INTEGER;'#10'  Seed : CARDINAL;'#10'  Seeded : BOOLEAN;'#10'  Ending : BOOLEAN;'#10#10'(* ---------------- outils ---------------- *)'#10#10'PROCEDURE Gc(a : ADDRESS) : INTEGER;'#10'BEGIN'#10,
    '  RETURN INTEGER(PeekB(a))'#10'END Gc;'#10#10'PROCEDURE Pc(a : ADDRESS; c : INTEGER);'#10'BEGIN'#10'  PokeB(a, CARDINAL(c))'#10'END Pc;'#10#10'PROCEDURE Alloc(n : INTEGER) : ADDRESS;'#10'VAR a : ADDRESS;'#10'BEGIN'#10,
    '  IF n < 0 THEN n := 0 END;'#10'  IF STop + n + 4 > SSZ THEN Error("pile des cha'#140'nes temporaires pleine (cha'#140'nes trop longues)") END;'#10'  a := ADR(SS[STop]);'#10'  STop := STop + (n + 3) DIV 4 * 4;'#10'  RETURN a'#10,
    'END Alloc;'#10#10'PROCEDURE NbC(c : CHAR);'#10'BEGIN'#10'  IF NL < NBMAX THEN NB[NL] := c; INC(NL) END'#10'END NbC;'#10#10'PROCEDURE NbToTmp(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  ra := Alloc(NL);'#10,
    '  MemMove(ra, ADR(NB), NL);'#10'  rl := NL'#10'END NbToTmp;'#10#10'(* chaine NB cadree a droite sur w positions *)'#10'PROCEDURE NbRight(w : INTEGER);'#10'VAR i, k : INTEGER;'#10'BEGIN'#10'  IF NL >= w THEN RETURN END;'#10,
    '  k := w - NL;'#10'  FOR i := NL - 1 TO 0 BY -1 DO NB[i + k] := NB[i] END;'#10'  FOR i := 0 TO k - 1 DO NB[i] := '' '' END;'#10'  NL := w'#10'END NbRight;'#10#10'PROCEDURE Pow10(e : INTEGER) : LONGREAL;'#10,
    'VAR r, b : LONGREAL; n : INTEGER;'#10'BEGIN'#10'  r := 1.0; b := 10.0; n := ABS(e);'#10'  WHILE n > 0 DO'#10'    IF ODD(n) THEN r := r * b END;'#10'    n := n DIV 2;'#10'    IF n > 0 THEN b := b * b END'#10'  END;'#10,
    '  IF e < 0 THEN RETURN 1.0 / r END;'#10'  RETURN r'#10'END Pow10;'#10#10'PROCEDURE NbInt(v : INTEGER);'#10'VAR t : ARRAY [0..15] OF CHAR; n, i : INTEGER; neg : BOOLEAN; u : CARDINAL;'#10'BEGIN'#10'  neg := v < 0;'#10,
    '  IF neg THEN'#10'    IF v = MIN(INTEGER) THEN u := CARDINAL(MAX(INTEGER)) + 1 ELSE u := CARDINAL(-v) END'#10'  ELSE u := CARDINAL(v) END;'#10'  n := 0;'#10,
    '  REPEAT t[n] := CHR(48 + INTEGER(u MOD 10)); u := u DIV 10; INC(n) UNTIL u = 0;'#10'  IF neg THEN NbC(''-'') END;'#10'  FOR i := n - 1 TO 0 BY -1 DO NbC(t[i]) END'#10'END NbInt;'#10#10,
    '(* chiffres d''un entier positif exact rang dans un LONGREAL *)'#10'PROCEDURE NbDigits(t : LONGREAL; minw : INTEGER);'#10'VAR d : ARRAY [0..31] OF CHAR; n, i : INTEGER; q : LONGREAL;'#10'BEGIN'#10'  n := 0;'#10'  REPEAT'#10,
    '    q := FFloor(t / 10.0 + 1.0E-7);'#10'    IF q * 10.0 > t THEN q := q - 1.0 END;'#10'    d[n] := CHR(48 + TRUNC(t - q * 10.0 + 0.5));'#10'    t := q; INC(n)'#10'  UNTIL (t < 0.5) OR (n >= 31);'#10,
    '  WHILE n < minw DO d[n] := ''0''; INC(n) END;'#10'  FOR i := n - 1 TO 0 BY -1 DO NbC(d[i]) END'#10'END NbDigits;'#10#10'(* nombre en virgule fixe, q decimales (arrondi) *)'#10,
    'PROCEDURE NbFix(x : LONGREAL; q : INTEGER);'#10'VAR t, s : LONGREAL; i, st, k : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  IF q < 0 THEN q := 0 END;'#10'  IF q > 18 THEN q := 18 END;'#10'  neg := x < 0.0;'#10,
    '  t := FAbs(x) * Pow10(q);'#10'  IF t >= 1.0E17 THEN NbE(x, 16); RETURN END;'#10'  t := FFloor(t + 0.5);'#10'  IF t = 0.0 THEN neg := FALSE END;'#10'  IF neg THEN NbC(''-'') END;'#10'  st := NL;'#10'  NbDigits(t, q + 1);'#10,
    '  IF q > 0 THEN'#10'    (* point avant les q derniers chiffres *)'#10'    k := NL;'#10'    NbC('' '');'#10'    FOR i := k - 1 TO k - q BY -1 DO NB[i + 1] := NB[i] END;'#10'    NB[k - q] := ''.'''#10'  END'#10'END NbFix;'#10#10,
    '(* nombre en virgule flottante, s chiffres significatifs *)'#10'PROCEDURE NbE(x : LONGREAL; s : INTEGER);'#10'VAR m, t, lim : LONGREAL; e, i, k : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  IF s < 1 THEN s := 1 END;'#10,
    '  IF s > 17 THEN s := 17 END;'#10'  neg := x < 0.0;'#10'  m := FAbs(x);'#10'  e := 0;'#10'  IF m # 0.0 THEN'#10'    e := TRUNC(FFloor(FLn(m) / FLn(10.0)));'#10'    m := m / Pow10(e);'#10,
    '    WHILE m >= 10.0 DO m := m / 10.0; INC(e) END;'#10'    WHILE m < 1.0 DO m := m * 10.0; DEC(e) END'#10'  END;'#10'  t := FFloor(m * Pow10(s - 1) + 0.5);'#10'  lim := Pow10(s);'#10,
    '  IF t >= lim THEN t := FFloor(t / 10.0 + 0.5); INC(e) END;'#10'  IF neg AND (t # 0.0) THEN NbC(''-'') END;'#10'  k := NL;'#10'  NbDigits(t, s);'#10'  IF s > 1 THEN'#10'    NbC('' '');'#10,
    '    FOR i := NL - 2 TO k + 1 BY -1 DO NB[i + 1] := NB[i] END;'#10'    NB[k + 1] := ''.'''#10'  END;'#10'  NbC(''E'');'#10'  IF e < 0 THEN NbC(''-''); e := -e ELSE NbC(''+'') END;'#10'  IF e < 10 THEN NbC(''0'') END;'#10'  NbInt(e)'#10,
    'END NbE;'#10#10'PROCEDURE DecWidth(p : INTEGER) : INTEGER;'#10'BEGIN'#10'  (* FIXED BIN(p) -> FIXED DEC(1 + CEIL(p / 3.32)) *)'#10'  RETURN 1 + (p * 100 + 331) DIV 332'#10'END DecWidth;'#10#10,
    '(* ---------------- debut et fin ---------------- *)'#10#10'PROCEDURE FlushF(f : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF (FMode[f] = 2) AND (FBp[f] > 0) THEN'#10'    r := OsWrite(FFd[f], FBuf[f], FBp[f]);'#10,
    '    FBp[f] := 0'#10'  END'#10'END FlushF;'#10#10'PROCEDURE FlushAll;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 1 TO NFiles DO FlushF(i) END;'#10'  OutFlush'#10'END FlushAll;'#10#10'PROCEDURE CloseAll;'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  FOR i := 1 TO NFiles DO'#10'    IF (FMode[i] # 0) AND (i > 2) THEN PlClose(i) END'#10'  END;'#10'  IF FCol[2] > 0 THEN RawNL(2) END;'#10'  FlushAll'#10'END CloseAll;'#10#10'PROCEDURE ExitHook;'#10'BEGIN'#10'  FlushAll'#10'END ExitHook;'#10,
    #10'PROCEDURE PlStart(pool : INTEGER) : ADDRESS;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  STop := 0; RetL := 0; PSLen := 0; PSPos := 0; OutF := 2; InF := 1;'#10,
    '  PlPend := 0; PlHnd := 0; HN := 0; ImplErr := FALSE; LastCode := 0; LastFile := 0;'#10'  Seeded := FALSE; Ending := FALSE; DataMode := FALSE; DPl := 0;'#10'  BitC[0] := ''0''; BitC[1] := ''1'';'#10,
    '  FOR i := 0 TO MAXF DO'#10'    FMode[i] := 0; FFd[i] := -1; FAttr[i] := 0; FCol[i] := 0; FLine[i] := 1; FPage[i] := 1;'#10,
    '    FLs[i] := 120; FPs[i] := 60; FBp[i] := 0; FBn[i] := 0; FNa[i] := NIL; FNl[i] := 0;'#10'    FTa[i] := NIL; FTl[i] := 0; FBuf[i] := NIL; FEof[i] := FALSE; FCon[i] := FALSE;'#10,
    '    FPrint[i] := FALSE; FPend[i] := FALSE'#10'  END;'#10'  FOR i := 0 TO 63 DO CNa[i] := NIL; CNl[i] := 0 END;'#10'  NFiles := 2;'#10'  Allocate(FBuf[1], FBUF); FMode[1] := 1; FFd[1] := 0; FCon[1] := OsIsConsole(0);'#10,
    '  Allocate(FBuf[2], FBUF); FMode[2] := 2; FFd[2] := 1; FCon[2] := OsIsConsole(1);'#10'  FPrint[2] := TRUE; FLs[2] := 80; FAttr[2] := 32 + 1 + 8;'#10'  FAttr[1] := 1 + 4;'#10'  AtExit(ExitHook);'#10,
    '  IF pool < 4 THEN pool := 4 END;'#10'  Allocate(Pool, pool);'#10'  RETURN Pool'#10'END PlStart;'#10#10'PROCEDURE PlPool(a : ADDRESS; s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO'#10'    PokeB(a + i, ORD(s[i])); INC(i)'#10'  END'#10'END PlPool;'#10#10'PROCEDURE PlPoolC(a : ADDRESS; c : INTEGER);'#10'BEGIN'#10'  Pc(a, c)'#10'END PlPoolC;'#10#10'PROCEDURE PlEnd;'#10'BEGIN'#10,
    '  IF Ending THEN RETURN END;'#10'  Ending := TRUE;'#10'  CloseAll;'#10'  Halt(0)'#10'END PlEnd;'#10#10'PROCEDURE PlStop;'#10'BEGIN'#10'  Ending := TRUE;'#10'  CloseAll;'#10'  Halt(0)'#10'END PlStop;'#10#10'PROCEDURE Fatal(msg : ARRAY OF CHAR);'#10,
    'BEGIN'#10'  IF FCol[2] > 0 THEN RawNL(2); FCol[2] := 0 END;'#10'  FlushAll;'#10'  Error(msg)'#10'END Fatal;'#10#10'(* ---------------- pile des chaines ---------------- *)'#10#10'PROCEDURE PlMark() : INTEGER;'#10'BEGIN'#10,
    '  RETURN STop'#10'END PlMark;'#10#10'PROCEDURE PlRel(m : INTEGER);'#10'BEGIN'#10'  IF (m >= 0) AND (m < STop) THEN STop := m END'#10'END PlRel;'#10#10'PROCEDURE PlVLen(v : ADDRESS) : INTEGER;'#10'BEGIN'#10'  RETURN Peek(v)'#10'END PlVLen;'#10#10,
    'PROCEDURE PlBA(b : BOOLEAN) : ADDRESS;'#10'BEGIN'#10'  IF b THEN RETURN ADR(BitC[1]) END;'#10'  RETURN ADR(BitC[0])'#10'END PlBA;'#10#10'(* ---------------- chaines ---------------- *)'#10#10,
    'PROCEDURE PlCat(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS;'#10'BEGIN'#10'  IF l1 < 0 THEN l1 := 0 END;'#10'  IF l2 < 0 THEN l2 := 0 END;'#10,
    '  r := Alloc(l1 + l2);'#10'  IF l1 > 0 THEN MemMove(r, a1, l1) END;'#10'  IF l2 > 0 THEN MemMove(r + l1, a2, l2) END;'#10'  ra := r; rl := l1 + l2'#10'END PlCat;'#10#10,
    'PROCEDURE PlAsgF(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF n <= 0 THEN RETURN END;'#10'  IF l < 0 THEN l := 0 END;'#10'  IF l >= n THEN MemMove(d, s, n)'#10'  ELSE'#10,
    '    IF l > 0 THEN MemMove(d, s, l) END;'#10'    MemSet(d + l, 32, n - l)'#10'  END'#10'END PlAsgF;'#10#10'PROCEDURE PlAsgB(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF n <= 0 THEN RETURN END;'#10,
    '  IF l < 0 THEN l := 0 END;'#10'  IF l >= n THEN MemMove(d, s, n)'#10'  ELSE'#10'    IF l > 0 THEN MemMove(d, s, l) END;'#10'    MemSet(d + l, 48, n - l)'#10'  END'#10'END PlAsgB;'#10#10,
    'PROCEDURE PlAsgV(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF l < 0 THEN l := 0 END;'#10'  IF l > n THEN l := n END;'#10'  IF l > 0 THEN MemMove(d + 4, s, l) END;'#10'  Poke(d, l)'#10'END PlAsgV;'#10#10,
    'PROCEDURE PlTmpS(n : INTEGER; s : ADDRESS; l : INTEGER; bit : BOOLEAN) : ADDRESS;'#10'VAR r : ADDRESS;'#10'BEGIN'#10'  r := Alloc(n);'#10'  IF bit THEN PlAsgB(r, n, s, l) ELSE PlAsgF(r, n, s, l) END;'#10'  RETURN r'#10,
    'END PlTmpS;'#10#10'PROCEDURE PlTmpV(n : INTEGER; s : ADDRESS; l : INTEGER) : ADDRESS;'#10'VAR r : ADDRESS;'#10'BEGIN'#10'  r := Alloc(n + 4);'#10'  PlAsgV(r, n, s, l);'#10'  RETURN r'#10'END PlTmpV;'#10#10,
    'PROCEDURE PlCopyS(s : ADDRESS; l : INTEGER; VAR ra : ADDRESS);'#10'BEGIN'#10'  ra := Alloc(l);'#10'  IF l > 0 THEN MemMove(ra, s, l) END'#10'END PlCopyS;'#10#10,
    'PROCEDURE CmpPad(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, pad : INTEGER) : INTEGER;'#10'VAR i, n, c1, c2 : INTEGER;'#10'BEGIN'#10'  n := l1; IF l2 > n THEN n := l2 END;'#10'  FOR i := 0 TO n - 1 DO'#10,
    '    IF i < l1 THEN c1 := Gc(a1 + i) ELSE c1 := pad END;'#10'    IF i < l2 THEN c2 := Gc(a2 + i) ELSE c2 := pad END;'#10'    IF c1 # c2 THEN'#10'      IF c1 < c2 THEN RETURN -1 END;'#10'      RETURN 1'#10'    END'#10'  END;'#10,
    '  RETURN 0'#10'END CmpPad;'#10#10'PROCEDURE PlCmpS(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN CmpPad(a1, l1, a2, l2, 32)'#10'END PlCmpS;'#10#10,
    'PROCEDURE PlCmpB(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN CmpPad(a1, l1, a2, l2, 48)'#10'END PlCmpB;'#10#10'PROCEDURE PlTrue(a : ADDRESS; l : INTEGER) : BOOLEAN;'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO'#10'    IF Gc(a + i) = 49 THEN RETURN TRUE END'#10'  END;'#10'  RETURN FALSE'#10'END PlTrue;'#10#10,
    'PROCEDURE PlSubstr(a : ADDRESS; l, i, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN n := l - i + 1 END;'#10'  IF (i < 1) OR (i > l + 1) OR (n > l - i + 1) THEN'#10,
    '    PlSignal(C_STRG, 0);'#10'    IF i < 1 THEN n := n + i - 1; i := 1 END;'#10'    IF i > l + 1 THEN i := l + 1 END;'#10'    IF n > l - i + 1 THEN n := l - i + 1 END;'#10'    IF n < 0 THEN n := 0 END'#10'  END;'#10,
    '  ra := a + (i - 1);'#10'  rl := n'#10'END PlSubstr;'#10#10'PROCEDURE PlSubAsg(d : ADDRESS; dl, i, n : INTEGER; s : ADDRESS; l : INTEGER; bit : BOOLEAN);'#10'BEGIN'#10'  IF n < 0 THEN n := dl - i + 1 END;'#10,
    '  IF (i < 1) OR (i > dl + 1) OR (n > dl - i + 1) THEN'#10'    PlSignal(C_STRG, 0);'#10'    IF i < 1 THEN n := n + i - 1; i := 1 END;'#10'    IF i > dl + 1 THEN i := dl + 1 END;'#10,
    '    IF n > dl - i + 1 THEN n := dl - i + 1 END'#10'  END;'#10'  IF n <= 0 THEN RETURN END;'#10'  IF bit THEN PlAsgB(d + (i - 1), n, s, l) ELSE PlAsgF(d + (i - 1), n, s, l) END'#10'END PlSubAsg;'#10#10,
    'PROCEDURE PlIndex(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10'VAR i, j : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  IF st < 1 THEN st := 1 END;'#10,
    '  IF (l2 <= 0) OR (l2 > l1) THEN RETURN 0 END;'#10'  FOR i := st - 1 TO l1 - l2 DO'#10'    ok := TRUE; j := 0;'#10'    WHILE ok AND (j < l2) DO'#10'      IF Gc(a1 + i + j) # Gc(a2 + j) THEN ok := FALSE END;'#10,
    '      INC(j)'#10'    END;'#10'    IF ok THEN RETURN i + 1 END'#10'  END;'#10'  RETURN 0'#10'END PlIndex;'#10#10'PROCEDURE InSet(c : INTEGER; a : ADDRESS; l : INTEGER) : BOOLEAN;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO'#10,
    '    IF Gc(a + i) = c THEN RETURN TRUE END'#10'  END;'#10'  RETURN FALSE'#10'END InSet;'#10#10'PROCEDURE PlVerify(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  IF st < 1 THEN st := 1 END;'#10'  FOR i := st - 1 TO l1 - 1 DO'#10'    IF NOT InSet(Gc(a1 + i), a2, l2) THEN RETURN i + 1 END'#10'  END;'#10'  RETURN 0'#10'END PlVerify;'#10#10,
    'PROCEDURE PlSearch(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, st : INTEGER) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF st < 1 THEN st := 1 END;'#10'  FOR i := st - 1 TO l1 - 1 DO'#10,
    '    IF InSet(Gc(a1 + i), a2, l2) THEN RETURN i + 1 END'#10'  END;'#10'  RETURN 0'#10'END PlSearch;'#10#10'PROCEDURE PlTally(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER) : INTEGER;'#10'VAR n, p : INTEGER;'#10'BEGIN'#10,
    '  n := 0; p := 1;'#10'  IF l2 <= 0 THEN RETURN 0 END;'#10'  LOOP'#10'    p := PlIndex(a1, l1, a2, l2, p);'#10'    IF p = 0 THEN EXIT END;'#10'    INC(n); p := p + 1'#10'  END;'#10'  RETURN n'#10'END PlTally;'#10#10,
    'PROCEDURE PlTransl(a : ADDRESS; l : INTEGER; ta : ADDRESS; tl : INTEGER; fa : ADDRESS; fl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, j, c, k : INTEGER;'#10'BEGIN'#10'  r := Alloc(l);'#10,
    '  FOR i := 0 TO l - 1 DO'#10'    c := Gc(a + i);'#10'    k := -1;'#10'    IF fl < 0 THEN k := c'#10'    ELSE'#10'      j := 0;'#10'      WHILE (k < 0) AND (j < fl) DO'#10'        IF Gc(fa + j) = c THEN k := j END;'#10,
    '        INC(j)'#10'      END'#10'    END;'#10'    IF k >= 0 THEN'#10'      IF k < tl THEN c := Gc(ta + k) ELSE c := 32 END'#10'    END;'#10'    Pc(r + i, c)'#10'  END;'#10'  ra := r; rl := l'#10'END PlTransl;'#10#10,
    'PROCEDURE PlRepeat(a : ADDRESS; l, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i : INTEGER;'#10'BEGIN'#10'  IF n < 0 THEN n := 0 END;'#10'  IF l < 0 THEN l := 0 END;'#10'  r := Alloc(l * n);'#10,
    '  FOR i := 0 TO n - 1 DO MemMove(r + i * l, a, l) END;'#10'  ra := r; rl := l * n'#10'END PlRepeat;'#10#10'PROCEDURE PlTrim(a : ADDRESS; l, mode : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR i, j : INTEGER;'#10,
    'BEGIN'#10'  i := 0; j := l;'#10'  IF mode # 2 THEN WHILE (i < j) AND (Gc(a + i) = 32) DO INC(i) END END;'#10'  IF mode # 1 THEN WHILE (j > i) AND (Gc(a + j - 1) = 32) DO DEC(j) END END;'#10,
    '  ra := a + i; rl := j - i'#10'END PlTrim;'#10#10'PROCEDURE PlTrim3(a : ADDRESS; l : INTEGER; la : ADDRESS; ll : INTEGER; ta : ADDRESS; tl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR i, j : INTEGER;'#10,
    'BEGIN'#10'  i := 0; j := l;'#10'  WHILE (i < j) AND InSet(Gc(a + i), la, ll) DO INC(i) END;'#10'  WHILE (j > i) AND InSet(Gc(a + j - 1), ta, tl) DO DEC(j) END;'#10'  ra := a + i; rl := j - i'#10'END PlTrim3;'#10#10,
    'PROCEDURE PlCase(a : ADDRESS; l : INTEGER; up : BOOLEAN; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, c : INTEGER;'#10'BEGIN'#10'  r := Alloc(l);'#10'  FOR i := 0 TO l - 1 DO'#10'    c := Gc(a + i);'#10,
    '    IF up THEN'#10'      IF (c >= 97) AND (c <= 122) THEN c := c - 32 END'#10'    ELSE'#10'      IF (c >= 65) AND (c <= 90) THEN c := c + 32 END'#10'    END;'#10'    Pc(r + i, c)'#10'  END;'#10'  ra := r; rl := l'#10'END PlCase;'#10#10,
    'PROCEDURE PlRev(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i : INTEGER;'#10'BEGIN'#10'  r := Alloc(l);'#10'  FOR i := 0 TO l - 1 DO Pc(r + i, Gc(a + l - 1 - i)) END;'#10,
    '  ra := r; rl := l'#10'END PlRev;'#10#10'PROCEDURE PlJust(a : ADDRESS; l, n, mode : INTEGER; pa : ADDRESS; pl : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, k, pad, src : INTEGER;'#10'BEGIN'#10,
    '  IF n < 0 THEN n := 0 END;'#10'  IF pl > 0 THEN pad := Gc(pa) ELSE pad := 32 END;'#10'  r := Alloc(n);'#10'  MemSet(r, CARDINAL(pad), n);'#10'  IF mode = 0 THEN k := 0'#10'  ELSIF mode = 1 THEN k := n - l'#10,
    '  ELSE k := (n - l) DIV 2'#10'  END;'#10'  FOR i := 0 TO n - 1 DO'#10'    src := i - k;'#10'    IF (src >= 0) AND (src < l) THEN Pc(r + i, Gc(a + src)) END'#10'  END;'#10'  ra := r; rl := n'#10'END PlJust;'#10#10,
    'PROCEDURE PlFill(c, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS;'#10'BEGIN'#10'  IF n < 0 THEN n := 0 END;'#10'  r := Alloc(n);'#10'  MemSet(r, CARDINAL(c), n);'#10'  ra := r; rl := n'#10'END PlFill;'#10#10,
    'PROCEDURE PlRank(a : ADDRESS; l : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF l <= 0 THEN RETURN 0 END;'#10'  RETURN Gc(a)'#10'END PlRank;'#10#10,
    'PROCEDURE PlBitOp(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2, op : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, n, b1, b2, b : INTEGER;'#10'BEGIN'#10,
    '  n := l1; IF l2 > n THEN n := l2 END;'#10'  r := Alloc(n);'#10'  FOR i := 0 TO n - 1 DO'#10'    b1 := 0; b2 := 0;'#10'    IF (i < l1) AND (Gc(a1 + i) = 49) THEN b1 := 1 END;'#10,
    '    IF (i < l2) AND (Gc(a2 + i) = 49) THEN b2 := 1 END;'#10'    IF op = 1 THEN b := b1 * b2'#10'    ELSIF op = 2 THEN b := b1 + b2 - b1 * b2'#10'    ELSE b := (b1 + b2) MOD 2'#10'    END;'#10'    Pc(r + i, 48 + b)'#10,
    '  END;'#10'  ra := r; rl := n'#10'END PlBitOp;'#10#10'PROCEDURE PlBitNot(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i : INTEGER;'#10'BEGIN'#10'  r := Alloc(l);'#10'  FOR i := 0 TO l - 1 DO'#10,
    '    IF Gc(a + i) = 49 THEN Pc(r + i, 48) ELSE Pc(r + i, 49) END'#10'  END;'#10'  ra := r; rl := l'#10'END PlBitNot;'#10#10,
    'PROCEDURE PlBool(a1 : ADDRESS; l1 : INTEGER; a2 : ADDRESS; l2 : INTEGER; ma : ADDRESS; ml : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, n, k : INTEGER;'#10'BEGIN'#10,
    '  n := l1; IF l2 > n THEN n := l2 END;'#10'  r := Alloc(n);'#10'  FOR i := 0 TO n - 1 DO'#10'    k := 0;'#10'    IF (i < l1) AND (Gc(a1 + i) = 49) THEN k := 2 END;'#10,
    '    IF (i < l2) AND (Gc(a2 + i) = 49) THEN k := k + 1 END;'#10'    IF (k < ml) AND (Gc(ma + k) = 49) THEN Pc(r + i, 49) ELSE Pc(r + i, 48) END'#10'  END;'#10'  ra := r; rl := n'#10'END PlBool;'#10#10,
    '(* ---------------- conversions ---------------- *)'#10#10'PROCEDURE PlCvI(v, p : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  NL := 0; NbInt(v); NbRight(DecWidth(p) + 3);'#10'  NbToTmp(ra, rl)'#10,
    'END PlCvI;'#10#10'PROCEDURE PlCvD(v : LONGREAL; p, q : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  NL := 0; NbFix(v, q); NbRight(p + 3);'#10'  NbToTmp(ra, rl)'#10'END PlCvD;'#10#10,
    'PROCEDURE PlCvF(v : LONGREAL; p : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  NL := 0; NbE(v, p); NbRight(p + 6);'#10'  NbToTmp(ra, rl)'#10'END PlCvF;'#10#10'PROCEDURE NbHex(v : CARDINAL);'#10,
    'VAR i, d : INTEGER;'#10'BEGIN'#10'  FOR i := 7 TO 0 BY -1 DO'#10'    d := INTEGER(v DIV (CARDINAL(1) * 16 * 16 * 16 * 16 * 16 * 16 * 16)) MOD 16;'#10'    v := v * 16;'#10,
    '    IF d < 10 THEN NbC(CHR(48 + d)) ELSE NbC(CHR(55 + d)) END'#10'  END'#10'END NbHex;'#10#10'PROCEDURE PlCvP(v : ADDRESS; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  NL := 0; NbHex(CAST(CARDINAL, v));'#10,
    '  NbToTmp(ra, rl)'#10'END PlCvP;'#10#10'PROCEDURE PlCvBit(v, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i : INTEGER; u : CARDINAL;'#10'BEGIN'#10'  IF n < 0 THEN n := 0 END;'#10'  r := Alloc(n);'#10,
    '  IF v < 0 THEN v := -v END;'#10'  u := CARDINAL(v);'#10'  FOR i := n - 1 TO 0 BY -1 DO'#10'    IF ODD(u) THEN Pc(r + i, 49) ELSE Pc(r + i, 48) END;'#10'    u := u DIV 2'#10'  END;'#10'  ra := r; rl := n'#10'END PlCvBit;'#10#10,
    'PROCEDURE PlCvCB(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR r : ADDRESS; i, c : INTEGER;'#10'BEGIN'#10'  r := Alloc(l);'#10'  FOR i := 0 TO l - 1 DO'#10'    c := Gc(a + i);'#10,
    '    IF (c # 48) AND (c # 49) THEN PlSignal(C_CONV, 0); c := 48 END;'#10'    Pc(r + i, c)'#10'  END;'#10'  ra := r; rl := l'#10'END PlCvCB;'#10#10,
    'PROCEDURE PlCvBC(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  PlCopyS(a, l, ra); rl := l'#10'END PlCvBC;'#10#10'PROCEDURE PlS2R(a : ADDRESS; l : INTEGER) : LONGREAL;'#10,
    'VAR i, c, e, es, fd : INTEGER; m : LONGREAL; neg, any, bad : BOOLEAN;'#10'BEGIN'#10'  i := 0; neg := FALSE; any := FALSE; bad := FALSE; m := 0.0; fd := 0; e := 0;'#10,
    '  WHILE (i < l) AND (Gc(a + i) = 32) DO INC(i) END;'#10'  IF i >= l THEN RETURN 0.0 END;'#10'  c := Gc(a + i);'#10'  IF (c = 43) OR (c = 45) THEN neg := c = 45; INC(i) END;'#10,
    '  WHILE (i < l) AND (Gc(a + i) >= 48) AND (Gc(a + i) <= 57) DO'#10'    m := m * 10.0 + LFLOAT(Gc(a + i) - 48); any := TRUE; INC(i)'#10'  END;'#10'  IF (i < l) AND (Gc(a + i) = 46) THEN'#10'    INC(i);'#10,
    '    WHILE (i < l) AND (Gc(a + i) >= 48) AND (Gc(a + i) <= 57) DO'#10'      m := m * 10.0 + LFLOAT(Gc(a + i) - 48); any := TRUE; INC(fd); INC(i)'#10'    END'#10'  END;'#10,
    '  IF any AND (i < l) AND ((Gc(a + i) = 69) OR (Gc(a + i) = 101)) THEN'#10'    INC(i); es := 1;'#10'    IF (i < l) AND ((Gc(a + i) = 43) OR (Gc(a + i) = 45)) THEN'#10'      IF Gc(a + i) = 45 THEN es := -1 END;'#10,
    '      INC(i)'#10'    END;'#10'    IF NOT ((i < l) AND (Gc(a + i) >= 48) AND (Gc(a + i) <= 57)) THEN bad := TRUE END;'#10'    WHILE (i < l) AND (Gc(a + i) >= 48) AND (Gc(a + i) <= 57) DO'#10,
    '      IF e < 1000 THEN e := e * 10 + Gc(a + i) - 48 END; INC(i)'#10'    END;'#10'    e := e * es'#10'  END;'#10'  WHILE (i < l) AND (Gc(a + i) = 32) DO INC(i) END;'#10'  IF (i < l) OR NOT any OR bad THEN'#10,
    '    PlSignal(C_CONV, 0);'#10'    RETURN 0.0'#10'  END;'#10'  e := e - fd;'#10'  IF e > 308 THEN PlSignal(C_OFL, 0); RETURN 0.0 END;'#10'  IF e < -330 THEN RETURN 0.0 END;'#10'  IF e # 0 THEN'#10,
    '    IF e < -300 THEN m := m * Pow10(-300); e := e + 300 END;'#10'    m := m * Pow10(e)'#10'  END;'#10'  IF neg THEN m := -m END;'#10'  RETURN m'#10'END PlS2R;'#10#10'PROCEDURE PlS2I(a : ADDRESS; l : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  RETURN PlTrunc(PlS2R(a, l))'#10'END PlS2I;'#10#10'PROCEDURE PlB2I(a : ADDRESS; l : INTEGER) : INTEGER;'#10'VAR i, v : INTEGER;'#10'BEGIN'#10'  v := 0;'#10'  FOR i := 0 TO l - 1 DO'#10'    v := (v MOD 40000000H) * 2;'#10,
    '    IF Gc(a + i) = 49 THEN v := v + 1 END'#10'  END;'#10'  RETURN v'#10'END PlB2I;'#10#10'PROCEDURE PlTrunc(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF (x >= 2147483648.0) OR (x <= -2147483649.0) THEN'#10'    PlSignal(C_FOFL, 0);'#10,
    '    RETURN 0'#10'  END;'#10'  RETURN TRUNC(x)'#10'END PlTrunc;'#10#10'PROCEDURE PlDec(x : LONGREAL; q : INTEGER) : LONGREAL;'#10'VAR s, t : LONGREAL;'#10'BEGIN'#10'  IF q < 0 THEN q := 0 END;'#10'  IF q > 17 THEN RETURN x END;'#10,
    '  s := Pow10(q);'#10'  t := FAbs(x) * s;'#10'  IF t >= 1.0E16 THEN RETURN x END;'#10'  t := FFloor(t + t * 1.0E-12 + 1.0E-9);'#10'  IF x < 0.0 THEN t := -t END;'#10'  RETURN t / s'#10'END PlDec;'#10#10,
    'PROCEDURE PlRound(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'VAR s, t : LONGREAL;'#10'BEGIN'#10'  IF (n > 17) OR (n < -17) THEN RETURN x END;'#10'  s := Pow10(n);'#10'  t := FAbs(x) * s;'#10,
    '  IF t >= 1.0E16 THEN RETURN x END;'#10'  t := FFloor(t + 0.5 + t * 1.0E-12);'#10'  IF x < 0.0 THEN t := -t END;'#10'  RETURN t / s'#10'END PlRound;'#10#10'PROCEDURE PlDivR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10,
    '  IF b = 0.0 THEN PlSignal(C_ZDIV, 0); RETURN 0.0 END;'#10'  RETURN a / b'#10'END PlDivR;'#10#10'PROCEDURE PlDivI(a, b : INTEGER) : INTEGER;'#10'VAR q : INTEGER;'#10'BEGIN'#10,
    '  IF b = 0 THEN PlSignal(C_ZDIV, 0); RETURN 0 END;'#10'  q := ABS(a) DIV ABS(b);'#10'  IF (a < 0) # (b < 0) THEN q := -q END;'#10'  RETURN q'#10'END PlDivI;'#10#10'PROCEDURE PlRemI(a, b : INTEGER) : INTEGER;'#10,
    'VAR r : INTEGER;'#10'BEGIN'#10'  IF b = 0 THEN PlSignal(C_ZDIV, 0); RETURN 0 END;'#10'  r := ABS(a) MOD ABS(b);'#10'  IF a < 0 THEN r := -r END;'#10'  RETURN r'#10'END PlRemI;'#10#10'PROCEDURE PlModI(a, b : INTEGER) : INTEGER;'#10,
    'VAR r : INTEGER;'#10'BEGIN'#10'  IF b = 0 THEN PlSignal(C_ZDIV, 0); RETURN 0 END;'#10'  r := PlRemI(a, b);'#10'  IF (r # 0) AND ((r < 0) # (b < 0)) THEN r := r + b END;'#10'  RETURN r'#10'END PlModI;'#10#10,
    'PROCEDURE PlModR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF b = 0.0 THEN PlSignal(C_ZDIV, 0); RETURN 0.0 END;'#10'  RETURN a - b * FFloor(a / b)'#10'END PlModR;'#10#10'PROCEDURE PlRemR(a, b : LONGREAL) : LONGREAL;'#10,
    'BEGIN'#10'  IF b = 0.0 THEN PlSignal(C_ZDIV, 0); RETURN 0.0 END;'#10'  RETURN a - b * FTrunc(a / b)'#10'END PlRemR;'#10#10'PROCEDURE PlPowI(a, n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF n < 0 THEN'#10,
    '    IF a = 0 THEN PlSignal(C_ZDIV, 0) END;'#10'    IF ABS(a) = 1 THEN'#10'      IF ODD(n) THEN RETURN a END;'#10'      RETURN 1'#10'    END;'#10'    RETURN 0'#10'  END;'#10'  r := 1;'#10'  WHILE n > 0 DO'#10,
    '    IF ODD(n) THEN r := r * a END;'#10'    n := n DIV 2;'#10'    IF n > 0 THEN a := a * a END'#10'  END;'#10'  RETURN r'#10'END PlPowI;'#10#10'PROCEDURE PlPowR(x, y : LONGREAL) : LONGREAL;'#10,
    'VAR n, i : INTEGER; r : LONGREAL; neg : BOOLEAN;'#10'BEGIN'#10'  IF (FFloor(y) = y) AND (FAbs(y) < 100000.0) THEN'#10'    n := TRUNC(FAbs(y)); r := 1.0; neg := y < 0.0;'#10'    FOR i := 1 TO n DO r := r * x END;'#10,
    '    IF neg THEN'#10'      IF r = 0.0 THEN PlSignal(C_ZDIV, 0); RETURN 0.0 END;'#10'      r := 1.0 / r'#10'    END;'#10'    RETURN r'#10'  END;'#10'  IF x = 0.0 THEN'#10'    IF y > 0.0 THEN RETURN 0.0 END;'#10,
    '    PlSignal(C_ERROR, 0); RETURN 0.0'#10'  END;'#10'  IF x < 0.0 THEN PlSignal(C_ERROR, 0); RETURN 0.0 END;'#10'  RETURN FExp(y * FLn(x))'#10'END PlPowR;'#10#10'PROCEDURE MathErr(msg : ARRAY OF CHAR);'#10'BEGIN'#10,
    '  LastCode := 1500;'#10'  PlSignal(C_ERROR, 0)'#10'END MathErr;'#10#10'PROCEDURE PlMath(f : INTEGER; x : LONGREAL) : LONGREAL;'#10'CONST PI = 3.14159265358979323846;'#10'VAR y : LONGREAL;'#10'BEGIN'#10'  CASE f OF'#10,
    '    1 : IF x < 0.0 THEN MathErr(''SQRT''); RETURN 0.0 END; RETURN FSqrt(x)'#10'  | 2 : IF x > 709.0 THEN PlSignal(C_OFL, 0); RETURN 0.0 END; RETURN FExp(x)'#10,
    '  | 3 : IF x <= 0.0 THEN MathErr(''LOG''); RETURN 0.0 END; RETURN FLn(x)'#10'  | 4 : IF x <= 0.0 THEN MathErr(''LOG10''); RETURN 0.0 END; RETURN FLn(x) / FLn(10.0)'#10,
    '  | 5 : IF x <= 0.0 THEN MathErr(''LOG2''); RETURN 0.0 END; RETURN FLn(x) / FLn(2.0)'#10'  | 6 : RETURN FSin(x)'#10'  | 7 : RETURN FCos(x)'#10'  | 8 : RETURN FTan(x)'#10'  | 9, 10 :'#10,
    '      IF FAbs(x) > 1.0 THEN MathErr(''ASIN''); RETURN 0.0 END;'#10'      IF FAbs(x) = 1.0 THEN y := x * PI / 2.0 ELSE y := FArcTan(x / FSqrt(1.0 - x * x)) END;'#10'      IF f = 10 THEN RETURN PI / 2.0 - y END;'#10,
    '      RETURN y'#10'  | 11 : RETURN FArcTan(x)'#10'  | 12 : IF FAbs(x) > 709.0 THEN PlSignal(C_OFL, 0); RETURN 0.0 END; RETURN (FExp(x) - FExp(-x)) / 2.0'#10,
    '  | 13 : IF FAbs(x) > 709.0 THEN PlSignal(C_OFL, 0); RETURN 0.0 END; RETURN (FExp(x) + FExp(-x)) / 2.0'#10'  | 14 : IF x > 20.0 THEN RETURN 1.0 ELSIF x < -20.0 THEN RETURN -1.0 END;'#10,
    '         y := FExp(2.0 * x); RETURN (y - 1.0) / (y + 1.0)'#10'  | 15 : RETURN FFloor(x)'#10'  | 16 : RETURN FCeiling(x)'#10'  | 17 : RETURN FTrunc(x)'#10'  | 18 : RETURN FAbs(x)'#10'  | 19 : RETURN FSin(x * PI / 180.0)'#10,
    '  | 20 : RETURN FCos(x * PI / 180.0)'#10'  | 21 : RETURN FTan(x * PI / 180.0)'#10'  | 22 : RETURN FArcTan(x) * 180.0 / PI'#10'  | 23 : IF (x <= -1.0) OR (x >= 1.0) THEN MathErr(''ATANH''); RETURN 0.0 END;'#10,
    '         RETURN FLn((1.0 + x) / (1.0 - x)) / 2.0'#10'  ELSE RETURN x'#10'  END'#10'END PlMath;'#10#10'PROCEDURE PlAtan2(y, x : LONGREAL; deg : BOOLEAN) : LONGREAL;'#10'VAR r : LONGREAL;'#10'BEGIN'#10,
    '  IF (x = 0.0) AND (y = 0.0) THEN MathErr(''ATAN''); RETURN 0.0 END;'#10'  r := FArcTan2(y, x);'#10'  IF deg THEN r := r * 180.0 / 3.14159265358979323846 END;'#10'  RETURN r'#10'END PlAtan2;'#10#10,
    'PROCEDURE PlRandom(seed : INTEGER) : LONGREAL;'#10'BEGIN'#10'  IF seed > 0 THEN Seed := CARDINAL(seed); Seeded := TRUE END;'#10'  IF NOT Seeded THEN Seed := OsTicks() + 12345; Seeded := TRUE END;'#10,
    '  Seed := Seed * 1103515245 + 12345;'#10'  RETURN LFLOAT(INTEGER((Seed DIV 65536) MOD 32768)) / 32768.0'#10'END PlRandom;'#10#10'PROCEDURE Dig2(v : CARDINAL; n : INTEGER);'#10,
    'VAR t : ARRAY [0..7] OF CHAR; i : INTEGER;'#10'BEGIN'#10'  FOR i := n - 1 TO 0 BY -1 DO t[i] := CHR(48 + INTEGER(v MOD 10)); v := v DIV 10 END;'#10'  FOR i := 0 TO n - 1 DO NbC(t[i]) END'#10'END Dig2;'#10#10,
    'PROCEDURE PlDate(k : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL;'#10'BEGIN'#10'  OsDateTime(y, mo, d, h, mi, s, ms);'#10'  NL := 0;'#10,
    '  IF k = 1 THEN Dig2(y MOD 100, 2); Dig2(mo, 2); Dig2(d, 2)'#10'  ELSIF k = 2 THEN Dig2(h, 2); Dig2(mi, 2); Dig2(s, 2); Dig2(ms, 3)'#10,
    '  ELSE Dig2(y, 4); Dig2(mo, 2); Dig2(d, 2); Dig2(h, 2); Dig2(mi, 2); Dig2(s, 2); Dig2(ms, 3)'#10'  END;'#10'  NbToTmp(ra, rl)'#10'END PlDate;'#10#10'PROCEDURE PlSignI(v : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF v > 0 THEN RETURN 1 ELSIF v < 0 THEN RETURN -1 END;'#10'  RETURN 0'#10'END PlSignI;'#10#10'PROCEDURE PlSignR(v : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF v > 0.0 THEN RETURN 1 ELSIF v < 0.0 THEN RETURN -1 END;'#10,
    '  RETURN 0'#10'END PlSignR;'#10#10'(* ---------------- fichiers : couche basse ---------------- *)'#10#10'PROCEDURE FileNameZ(f : INTEGER; VAR z : ARRAY OF CHAR);'#10'VAR i, n : INTEGER; a : ADDRESS;'#10'BEGIN'#10,
    '  IF FTl[f] > 0 THEN a := FTa[f]; n := FTl[f] ELSE a := FNa[f]; n := FNl[f] END;'#10'  IF n > INTEGER(HIGH(z)) - 1 THEN n := INTEGER(HIGH(z)) - 1 END;'#10'  i := 0;'#10,
    '  WHILE i < n DO z[i] := CHR(Gc(a + i)); INC(i) END;'#10'  WHILE (i > 0) AND (z[i - 1] = '' '') DO DEC(i) END;'#10'  z[i] := 0C'#10'END FileNameZ;'#10#10'PROCEDURE DoOpen(f, attr : INTEGER) : BOOLEAN;'#10,
    'VAR z : ARRAY [0..259] OF CHAR; m, h : INTEGER;'#10'BEGIN'#10'  IF FMode[f] # 0 THEN RETURN TRUE END;'#10'  FileNameZ(f, z);'#10'  IF BITSET(attr) * BITSET(16) # BITSET{} THEN m := 3'#10,
    '  ELSIF BITSET(attr) * BITSET(8) # BITSET{} THEN m := 1'#10'  ELSE m := 0'#10'  END;'#10'  h := OsOpen(z, m);'#10'  IF h < 0 THEN'#10'    PlSignal(C_UNDEF, f);'#10'    RETURN FALSE'#10'  END;'#10'  FFd[f] := h;'#10,
    '  IF m = 0 THEN FMode[f] := 1 ELSE FMode[f] := 2 END;'#10'  IF FBuf[f] = NIL THEN Allocate(FBuf[f], FBUF) END;'#10'  FBp[f] := 0; FBn[f] := 0; FEof[f] := FALSE; FCol[f] := 0; FLine[f] := 1; FPage[f] := 1;'#10,
    '  FPend[f] := FALSE;'#10'  FPrint[f] := BITSET(attr) * BITSET(32) # BITSET{};'#10'  FCon[f] := FALSE;'#10'  RETURN TRUE'#10'END DoOpen;'#10#10'PROCEDURE OutOpen(f : INTEGER) : BOOLEAN;'#10'VAR a : INTEGER;'#10'BEGIN'#10,
    '  IF FMode[f] = 2 THEN RETURN TRUE END;'#10'  IF FMode[f] = 1 THEN PlSignal(C_UNDEF, f); RETURN FALSE END;'#10'  a := FAttr[f];'#10'  IF BITSET(a) * BITSET(16) = BITSET{} THEN a := a + 8 END;'#10,
    '  RETURN DoOpen(f, a)'#10'END OutOpen;'#10#10'PROCEDURE InOpen(f : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  IF FMode[f] = 1 THEN RETURN TRUE END;'#10'  IF FMode[f] = 2 THEN PlSignal(C_UNDEF, f); RETURN FALSE END;'#10,
    '  RETURN DoOpen(f, FAttr[f])'#10'END InOpen;'#10#10'PROCEDURE RawPut(f, c : INTEGER);'#10'BEGIN'#10'  IF FBp[f] >= FBUF THEN FlushF(f) END;'#10'  Pc(FBuf[f] + FBp[f], c);'#10'  INC(FBp[f])'#10'END RawPut;'#10#10,
    'PROCEDURE RawNL(f : INTEGER);'#10'BEGIN'#10'#IF NOT LINUX'#10'  RawPut(f, 13);'#10'#END'#10'  RawPut(f, 10);'#10'  IF FCon[f] THEN FlushF(f) END'#10'END RawNL;'#10#10'(* lecture d''un caractere (-1 : fin du fichier) *)'#10,
    'PROCEDURE RawGet(f : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF FBp[f] >= FBn[f] THEN'#10'    IF FEof[f] THEN RETURN -1 END;'#10'    IF FCon[f] OR (FFd[f] = 0) THEN FlushAll END;'#10,
    '    r := OsRead(FFd[f], FBuf[f], FBUF);'#10'    IF r <= 0 THEN FEof[f] := TRUE; FBn[f] := 0; FBp[f] := 0; RETURN -1 END;'#10'    FBn[f] := r; FBp[f] := 0'#10'  END;'#10'  r := Gc(FBuf[f] + FBp[f]);'#10'  INC(FBp[f]);'#10,
    '  IF r = 26 THEN FEof[f] := TRUE; FBn[f] := 0; FBp[f] := 0; RETURN -1 END;'#10'  RETURN r'#10'END RawGet;'#10#10'PROCEDURE RawPeek(f : INTEGER) : INTEGER;'#10'VAR c : INTEGER;'#10'BEGIN'#10'  c := RawGet(f);'#10,
    '  IF c >= 0 THEN DEC(FBp[f]) END;'#10'  RETURN c'#10'END RawPeek;'#10#10'(* ---------------- sortie : PUT ---------------- *)'#10#10'PROCEDURE PutC(c : INTEGER);'#10'BEGIN'#10'  IF OutF = 0 THEN'#10,
    '    IF PSLen < PSMAX THEN PSBuf[PSLen] := CHR(c); INC(PSLen) END'#10'  ELSE'#10'    RawPut(OutF, c);'#10'    INC(FCol[OutF])'#10'  END'#10'END PutC;'#10#10'PROCEDURE PutNL;'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN END;'#10'  RawNL(OutF);'#10,
    '  FCol[OutF] := 0;'#10'  INC(FLine[OutF]);'#10'  IF FPrint[OutF] AND (FLine[OutF] > FPs[OutF]) THEN'#10'    FLine[OutF] := 1; INC(FPage[OutF])'#10'  END'#10'END PutNL;'#10#10'PROCEDURE Col() : INTEGER;'#10'BEGIN'#10,
    '  IF OutF = 0 THEN RETURN PSLen END;'#10'  RETURN FCol[OutF]'#10'END Col;'#10#10'PROCEDURE LineSize() : INTEGER;'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN PSMAX END;'#10'  RETURN FLs[OutF]'#10'END LineSize;'#10#10,
    'PROCEDURE PlPutF(f : INTEGER);'#10'BEGIN'#10'  IF (f < 1) OR (f > NFiles) THEN f := 2 END;'#10'  OutF := f;'#10'  DataMode := FALSE; DPl := 0; FmA := NIL; FmL := 0;'#10'  IF NOT OutOpen(f) THEN OutF := 2 END'#10'END PlPutF;'#10,
    #10'PROCEDURE PlPutS(d : ADDRESS; n : INTEGER; vary : BOOLEAN);'#10'BEGIN'#10'  OutF := 0; PSLen := 0; PSDest := d; PSMax := n; PSVary := vary;'#10'  DataMode := FALSE; DPl := 0; FmA := NIL; FmL := 0'#10'END PlPutS;'#10#10,
    'PROCEDURE PlSkip(n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN END;'#10'  IF n <= 0 THEN'#10'#IF NOT LINUX'#10'    RawPut(OutF, 13);'#10'#ELSE'#10'    RawPut(OutF, 10);'#10'#END'#10'    FCol[OutF] := 0;'#10,
    '    RETURN'#10'  END;'#10'  (* rien d''ecrit encore : la premiere ligne est la ligne courante *)'#10'  IF (FLine[OutF] = 1) AND (FCol[OutF] = 0) AND (FPage[OutF] = 1) THEN DEC(n) END;'#10,
    '  FOR i := 1 TO n DO PutNL END'#10'END PlSkip;'#10#10'PROCEDURE PlPage;'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN END;'#10'  IF FCol[OutF] > 0 THEN PutNL END;'#10'  IF NOT FCon[OutF] THEN RawPut(OutF, 12) ELSE PutNL END;'#10,
    '  FLine[OutF] := 1; INC(FPage[OutF])'#10'END PlPage;'#10#10'PROCEDURE PlLine(n : INTEGER);'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN END;'#10'  IF FCol[OutF] > 0 THEN PutNL END;'#10'  WHILE FLine[OutF] < n DO PutNL END'#10,
    'END PlLine;'#10#10'PROCEDURE PutChars(a : ADDRESS; l : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO PutC(Gc(a + i)) END'#10'END PutChars;'#10#10,
    '(* place d''un element de liste : taquets (fichier PRINT) ou un blanc *)'#10'PROCEDURE ListPlace(l : INTEGER);'#10'VAR c, t, ls : INTEGER; prn : BOOLEAN;'#10'BEGIN'#10'  c := Col(); ls := LineSize();'#10,
    '  IF OutF = 0 THEN prn := FALSE ELSE prn := FPrint[OutF] END;'#10'  IF c > 0 THEN'#10'    IF prn THEN'#10'      t := (c DIV 24 + 1) * 24;'#10'      IF (t >= ls) OR (t + l > ls) THEN PutNL'#10,
    '      ELSE WHILE Col() < t DO PutC(32) END'#10'      END'#10'    ELSE'#10'      IF c + 1 + l > ls THEN PutNL ELSE PutC(32) END'#10'    END'#10'  END'#10'END ListPlace;'#10#10'PROCEDURE ListItem(a : ADDRESS; l : INTEGER);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  IF DataMode THEN'#10'    ListPlace(DPl + 1 + l);'#10'    FOR i := 0 TO DPl - 1 DO PutC(ORD(DPfx[i])) END;'#10'    PutC(61);'#10'    DPl := 0'#10'  ELSE'#10'    ListPlace(l)'#10'  END;'#10'  PutChars(a, l)'#10,
    'END ListItem;'#10#10'PROCEDURE PrintStyle() : BOOLEAN;'#10'BEGIN'#10'  IF OutF = 0 THEN RETURN FALSE END;'#10'  RETURN FPrint[OutF]'#10'END PrintStyle;'#10#10'PROCEDURE PlLsS(a : ADDRESS; l : INTEGER);'#10,
    'VAR m, i, n, c : INTEGER; r : ADDRESS;'#10'BEGIN'#10'  IF PrintStyle() AND NOT DataMode THEN ListItem(a, l); RETURN END;'#10'  (* entre apostrophes, apostrophes doublees *)'#10'  m := PlMark();'#10'  n := 2;'#10,
    '  FOR i := 0 TO l - 1 DO IF Gc(a + i) = 39 THEN INC(n) END; INC(n) END;'#10'  r := Alloc(n);'#10'  Pc(r, 39); n := 1;'#10'  FOR i := 0 TO l - 1 DO'#10'    c := Gc(a + i);'#10'    Pc(r + n, c); INC(n);'#10,
    '    IF c = 39 THEN Pc(r + n, 39); INC(n) END'#10'  END;'#10'  Pc(r + n, 39); INC(n);'#10'  ListItem(r, n);'#10'  PlRel(m)'#10'END PlLsS;'#10#10'PROCEDURE PlLsB(a : ADDRESS; l : INTEGER);'#10'VAR m : INTEGER; r : ADDRESS;'#10'BEGIN'#10,
    '  m := PlMark();'#10'  r := Alloc(l + 3);'#10'  Pc(r, 39);'#10'  IF l > 0 THEN MemMove(r + 1, a, l) END;'#10'  Pc(r + l + 1, 39); Pc(r + l + 2, 66);'#10'  ListItem(r, l + 3);'#10'  PlRel(m)'#10'END PlLsB;'#10#10'PROCEDURE NbTrimLead;'#10,
    'VAR i, k : INTEGER;'#10'BEGIN'#10'  k := 0;'#10'  WHILE (k < NL) AND (NB[k] = '' '') DO INC(k) END;'#10'  IF k = 0 THEN RETURN END;'#10'  FOR i := k TO NL - 1 DO NB[i - k] := NB[i] END;'#10'  NL := NL - k'#10'END NbTrimLead;'#10#10,
    'PROCEDURE NbItem;'#10'BEGIN'#10'  IF DataMode THEN NbTrimLead END;'#10'  ListItem(ADR(NB), NL)'#10'END NbItem;'#10#10'PROCEDURE PlLsI(v, p : INTEGER);'#10'BEGIN'#10'  NL := 0; NbInt(v); NbRight(DecWidth(p) + 3); NbItem'#10'END PlLsI;'#10,
    #10'PROCEDURE PlLsD(v : LONGREAL; p, q : INTEGER);'#10'BEGIN'#10'  NL := 0; NbFix(v, q); NbRight(p + 3); NbItem'#10'END PlLsD;'#10#10'PROCEDURE PlLsF(v : LONGREAL; p : INTEGER);'#10'BEGIN'#10,
    '  NL := 0; NbE(v, p); NbRight(p + 6); NbItem'#10'END PlLsF;'#10#10'PROCEDURE PlLsP(v : ADDRESS);'#10'BEGIN'#10'  NL := 0; NbHex(CAST(CARDINAL, v)); NbItem'#10'END PlLsP;'#10#10'PROCEDURE PlDName(a : ADDRESS; l : INTEGER);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  DataMode := TRUE;'#10'  IF l > 63 THEN l := 63 END;'#10'  FOR i := 0 TO l - 1 DO DPfx[i] := CHR(Gc(a + i)) END;'#10'  DPl := l'#10'END PlDName;'#10#10'(* ---- formats ---- *)'#10#10,
    'PROCEDURE FmCh() : INTEGER;'#10'BEGIN'#10'  IF FmPos >= FmL THEN RETURN 0 END;'#10'  RETURN Gc(FmA + FmPos)'#10'END FmCh;'#10#10'PROCEDURE FmNum() : INTEGER;'#10'VAR v : INTEGER;'#10'BEGIN'#10'  v := 0;'#10,
    '  WHILE (FmCh() >= 48) AND (FmCh() <= 57) DO v := v * 10 + FmCh() - 48; INC(FmPos) END;'#10'  RETURN v'#10'END FmNum;'#10#10'PROCEDURE PlFmt(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10,
    '  FmA := a; FmL := l; FmPos := 0; FmDepth := 0; FmStarted := FALSE'#10'END PlFmt;'#10#10'(* element de format suivant : FmK, FmW, FmD, FmS ; '';'' saute *)'#10'PROCEDURE FmNext() : BOOLEAN;'#10'VAR c : INTEGER;'#10'BEGIN'#10,
    '  LOOP'#10'    c := FmCh();'#10'    IF c = 0 THEN'#10'      IF FmDepth > 0 THEN RETURN FALSE END;'#10'      RETURN FALSE'#10'    END;'#10'    INC(FmPos);'#10'    IF c = 59 THEN (* ; *)'#10'    ELSIF c = 82 THEN (* R n ( *)'#10,
    '      IF FmDepth < MAXFMT THEN'#10'        FmCount[FmDepth] := FmNum();'#10'        INC(FmPos);  (* ( *)'#10'        FmStart[FmDepth] := FmPos;'#10'        INC(FmDepth)'#10'      END'#10'    ELSIF c = 41 THEN (* ) *)'#10,
    '      IF FmDepth > 0 THEN'#10'        DEC(FmCount[FmDepth - 1]);'#10'        IF FmCount[FmDepth - 1] > 0 THEN FmPos := FmStart[FmDepth - 1]'#10'        ELSE DEC(FmDepth)'#10'        END'#10'      END'#10'    ELSE'#10,
    '      FmK := CHR(c); FmW := 0; FmD := 0; FmS := -1; FmPl := 0;'#10'      IF c = 81 THEN (* Q n : image *)'#10'        FmPl := FmNum(); INC(FmPos);'#10'        FmPa := FmA + FmPos; FmPos := FmPos + FmPl'#10,
    '      ELSE'#10'        FmW := FmNum();'#10'        IF FmCh() = 44 THEN INC(FmPos); FmD := FmNum();'#10'          IF FmCh() = 44 THEN INC(FmPos); FmS := FmNum() END'#10'        END'#10'      END;'#10'      RETURN TRUE'#10,
    '    END'#10'  END'#10'END FmNext;'#10#10'PROCEDURE IsCtl(k : CHAR) : BOOLEAN;'#10'BEGIN'#10'  RETURN (k = ''X'') OR (k = ''S'') OR (k = ''C'') OR (k = ''L'') OR (k = ''P'')'#10'END IsCtl;'#10#10'PROCEDURE DoCtlOut;'#10'VAR i, c : INTEGER;'#10'BEGIN'#10,
    '  IF FmK = ''X'' THEN FOR i := 1 TO FmW DO PutC(32) END'#10'  ELSIF FmK = ''S'' THEN'#10'    IF FmPos > 0 THEN END;'#10'    PlSkip(FmW)'#10'  ELSIF FmK = ''C'' THEN'#10'    c := FmW - 1; IF c < 0 THEN c := 0 END;'#10,
    '    IF Col() > c THEN PutNL END;'#10'    WHILE Col() < c DO PutC(32) END'#10'  ELSIF FmK = ''L'' THEN PlLine(FmW)'#10'  ELSIF FmK = ''P'' THEN PlPage'#10'  END'#10'END DoCtlOut;'#10#10,
    '(* element de donnees suivant (sortie), en executant les elements de controle *)'#10'PROCEDURE NextDataOut() : BOOLEAN;'#10'VAR n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  LOOP'#10'    IF NOT FmNext() THEN'#10'      INC(n);'#10,
    '      IF (n > 1) OR (FmL = 0) THEN Fatal("liste de formats sans format de donn'#130'es (PUT EDIT)") END;'#10'      FmPos := 0; FmDepth := 0'#10'    ELSIF IsCtl(FmK) THEN DoCtlOut'#10'    ELSE RETURN TRUE'#10'    END'#10,
    '  END'#10'END NextDataOut;'#10#10'PROCEDURE EdPut(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF (OutF # 0) AND (FCol[OutF] > 0) AND (FCol[OutF] + l > FLs[OutF]) THEN PutNL END;'#10'  PutChars(a, l)'#10'END EdPut;'#10#10,
    'PROCEDURE NbStars(w : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  NL := 0;'#10'  FOR i := 1 TO w DO NbC(''*'') END'#10'END NbStars;'#10#10'PROCEDURE EdNum(v : LONGREAL);'#10'VAR w, s : INTEGER;'#10'BEGIN'#10'  w := FmW;'#10,
    '  IF FmK = ''F'' THEN'#10'    NL := 0; NbFix(v, FmD);'#10'    IF (FmD = 0) AND (NL > 0) THEN END;'#10'    IF NL > w THEN NbStars(w) ELSE NbRight(w) END'#10'  ELSIF FmK = ''E'' THEN'#10,
    '    s := FmS; IF s < 0 THEN s := FmD + 1 END;'#10'    NL := 0; NbE(v, s);'#10'    IF NL > w THEN NbStars(w) ELSE NbRight(w) END'#10'  ELSIF FmK = ''Q'' THEN'#10'    NL := FmPl;'#10'    PlPicE(v, FmPa, FmPl, ADR(NB));'#10,
    '    NL := PicLen(FmPa, FmPl)'#10'  ELSE'#10'    NL := 0; NbFix(v, 0)'#10'  END;'#10'  EdPut(ADR(NB), NL)'#10'END EdNum;'#10#10'PROCEDURE EdStr(a : ADDRESS; l : INTEGER; bit : BOOLEAN);'#10'VAR i, w : INTEGER;'#10'BEGIN'#10,
    '  IF (FmK = ''F'') OR (FmK = ''E'') OR (FmK = ''Q'') THEN'#10'    IF bit THEN EdNum(LFLOAT(PlB2I(a, l))) ELSE EdNum(PlS2R(a, l)) END;'#10'    RETURN'#10'  END;'#10'  w := FmW;'#10'  IF w <= 0 THEN EdPut(a, l); RETURN END;'#10,
    '  IF (OutF # 0) AND (FCol[OutF] > 0) AND (FCol[OutF] + w > FLs[OutF]) THEN PutNL END;'#10'  FOR i := 0 TO w - 1 DO'#10'    IF i < l THEN PutC(Gc(a + i)) ELSE PutC(32) END'#10'  END'#10'END EdStr;'#10#10,
    'PROCEDURE PlEdS(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF NextDataOut() THEN EdStr(a, l, FALSE) END'#10'END PlEdS;'#10#10'PROCEDURE PlEdB(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10,
    '  IF NextDataOut() THEN EdStr(a, l, TRUE) END'#10'END PlEdB;'#10#10'PROCEDURE PlEdI(v, p : INTEGER);'#10'VAR m : INTEGER; ra : ADDRESS; rl : INTEGER;'#10'BEGIN'#10'  IF NOT NextDataOut() THEN RETURN END;'#10,
    '  IF FmK = ''A'' THEN'#10'    m := PlMark(); PlCvI(v, p, ra, rl); EdStr(ra, rl, FALSE); PlRel(m)'#10'  ELSIF FmK = ''B'' THEN'#10'    m := PlMark(); PlCvBit(v, p, ra, rl); EdStr(ra, rl, TRUE); PlRel(m)'#10,
    '  ELSE EdNum(LFLOAT(v))'#10'  END'#10'END PlEdI;'#10#10'PROCEDURE PlEdD(v : LONGREAL; p, q : INTEGER);'#10'VAR m : INTEGER; ra : ADDRESS; rl : INTEGER;'#10'BEGIN'#10'  IF NOT NextDataOut() THEN RETURN END;'#10'  IF FmK = ''A'' THEN'#10,
    '    m := PlMark(); PlCvD(v, p, q, ra, rl); EdStr(ra, rl, FALSE); PlRel(m)'#10'  ELSE EdNum(v)'#10'  END'#10'END PlEdD;'#10#10'PROCEDURE PlEdF(v : LONGREAL; p : INTEGER);'#10'VAR m : INTEGER; ra : ADDRESS; rl : INTEGER;'#10,
    'BEGIN'#10'  IF NOT NextDataOut() THEN RETURN END;'#10'  IF FmK = ''A'' THEN'#10'    m := PlMark(); PlCvF(v, p, ra, rl); EdStr(ra, rl, FALSE); PlRel(m)'#10'  ELSE EdNum(v)'#10'  END'#10'END PlEdF;'#10#10'PROCEDURE PlPutE;'#10,
    'VAR save : INTEGER;'#10'BEGIN'#10'  (* elements de controle qui suivent la derniere donnee *)'#10'  IF FmL > 0 THEN'#10'    LOOP'#10'      save := FmPos;'#10'      IF NOT FmNext() THEN EXIT END;'#10,
    '      IF NOT IsCtl(FmK) THEN EXIT END;'#10'      DoCtlOut'#10'    END;'#10'    FmL := 0'#10'  END;'#10'  IF DataMode THEN PutC(59); DataMode := FALSE END;'#10'  IF OutF = 0 THEN'#10,
    '    IF PSVary THEN PlAsgV(PSDest, PSMax, ADR(PSBuf), PSLen)'#10'    ELSE PlAsgF(PSDest, PSMax, ADR(PSBuf), PSLen)'#10'    END'#10'  ELSIF FCon[OutF] THEN FlushF(OutF)'#10'  END;'#10'  OutF := 2'#10'END PlPutE;'#10#10,
    '(* ---------------- entree : GET ---------------- *)'#10#10'PROCEDURE GetCh() : INTEGER;'#10'VAR c : INTEGER;'#10'BEGIN'#10'  IF InF = 0 THEN'#10'    IF PSPos >= PSLen THEN RETURN -1 END;'#10,
    '    c := ORD(PSBuf[PSPos]); INC(PSPos);'#10'    RETURN c'#10'  END;'#10'  c := RawGet(InF);'#10'  IF c = 10 THEN FCol[InF] := 0 ELSIF c >= 0 THEN INC(FCol[InF]) END;'#10'  RETURN c'#10'END GetCh;'#10#10,
    'PROCEDURE PeekCh() : INTEGER;'#10'BEGIN'#10'  IF InF = 0 THEN'#10'    IF PSPos >= PSLen THEN RETURN -1 END;'#10'    RETURN ORD(PSBuf[PSPos])'#10'  END;'#10'  RETURN RawPeek(InF)'#10'END PeekCh;'#10#10'PROCEDURE PlGetF(f : INTEGER);'#10,
    'BEGIN'#10'  IF (f < 1) OR (f > NFiles) THEN f := 1 END;'#10'  InF := f; GotEof := FALSE; FmA := NIL; FmL := 0;'#10'  IF NOT InOpen(f) THEN GotEof := TRUE END'#10'END PlGetF;'#10#10,
    'PROCEDURE PlGetS(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  InF := 0; GotEof := FALSE; FmA := NIL; FmL := 0;'#10'  IF l > PSMAX THEN l := PSMAX END;'#10'  IF l > 0 THEN MemMove(ADR(PSBuf), a, l) END;'#10,
    '  PSLen := l; PSPos := 0'#10'END PlGetS;'#10#10'PROCEDURE SkipLine;'#10'VAR c : INTEGER;'#10'BEGIN'#10'  REPEAT c := GetCh() UNTIL (c = 10) OR (c < 0)'#10'END SkipLine;'#10#10'PROCEDURE PlGSkip(n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  IF InF = 0 THEN RETURN END;'#10'  IF n < 1 THEN n := 1 END;'#10'  FOR i := 1 TO n DO SkipLine END'#10'END PlGSkip;'#10#10'PROCEDURE RaiseEof;'#10'BEGIN'#10'  IF NOT GotEof THEN'#10'    GotEof := TRUE;'#10,
    '    IF InF = 0 THEN PlSignal(C_ERROR, 0) ELSE PlSignal(C_ENDFILE, InF) END'#10'  END'#10'END RaiseEof;'#10#10'(* element suivant d''une liste (GET LIST) *)'#10,
    'PROCEDURE PlGtL(VAR ra : ADDRESS; VAR rl : INTEGER) : BOOLEAN;'#10'VAR c, q : INTEGER; r : ADDRESS;'#10'BEGIN'#10'  ra := NIL; rl := 0; GtK := 0;'#10'  IF GotEof THEN RETURN FALSE END;'#10,
    '  (* blancs et fins de ligne *)'#10'  LOOP'#10'    c := PeekCh();'#10'    IF c < 0 THEN RaiseEof; RETURN FALSE END;'#10'    IF (c = 32) OR (c = 9) OR (c = 10) OR (c = 13) THEN c := GetCh() ELSE EXIT END'#10'  END;'#10,
    '  r := ADR(SS[STop]);'#10'  rl := 0;'#10'  IF c = 44 THEN'#10'    (* virgule : element nul *)'#10'    c := GetCh();'#10'    RETURN FALSE'#10'  END;'#10'  IF (c = 39) OR (c = 34) THEN'#10'    q := GetCh(); GtK := 1;'#10'    LOOP'#10,
    '      c := GetCh();'#10'      IF c < 0 THEN EXIT END;'#10'      IF c = q THEN'#10'        IF PeekCh() = q THEN c := GetCh() ELSE EXIT END'#10'      END;'#10,
    '      IF STop + rl + 8 < SSZ THEN SS[STop + rl] := CHR(c); INC(rl) END'#10'    END;'#10'    IF (PeekCh() = 66) OR (PeekCh() = 98) THEN c := GetCh(); GtK := 2 END'#10'  ELSE'#10'    LOOP'#10'      c := PeekCh();'#10,
    '      IF (c < 0) OR (c = 32) OR (c = 9) OR (c = 10) OR (c = 13) OR (c = 44) THEN EXIT END;'#10'      c := GetCh();'#10'      IF STop + rl + 8 < SSZ THEN SS[STop + rl] := CHR(c); INC(rl) END'#10'    END'#10'  END;'#10,
    '  (* separateur : blancs puis une virgule eventuelle *)'#10'  LOOP'#10'    c := PeekCh();'#10'    IF (c = 32) OR (c = 9) THEN c := GetCh() ELSE EXIT END'#10'  END;'#10'  IF PeekCh() = 44 THEN c := GetCh() END;'#10,
    '  ra := Alloc(rl);'#10'  RETURN TRUE'#10'END PlGtL;'#10#10'PROCEDURE PlGtKind() : INTEGER;'#10'BEGIN'#10'  RETURN GtK'#10'END PlGtKind;'#10#10'PROCEDURE DoCtlIn;'#10'VAR i, c : INTEGER;'#10'BEGIN'#10'  IF FmK = ''X'' THEN'#10,
    '    FOR i := 1 TO FmW DO'#10'      c := PeekCh();'#10'      IF (c >= 0) AND (c # 10) AND (c # 13) THEN c := GetCh() END'#10'    END'#10'  ELSIF FmK = ''S'' THEN PlGSkip(FmW)'#10'  ELSIF FmK = ''C'' THEN'#10'    IF InF # 0 THEN'#10,
    '      IF FCol[InF] > FmW - 1 THEN SkipLine END;'#10'      WHILE FCol[InF] < FmW - 1 DO'#10'        c := PeekCh();'#10'        IF (c < 0) OR (c = 10) OR (c = 13) THEN RETURN END;'#10'        c := GetCh()'#10'      END'#10,
    '    ELSE'#10'      IF FmW - 1 < PSLen THEN PSPos := FmW - 1 END'#10'    END'#10'  END'#10'END DoCtlIn;'#10#10'PROCEDURE NextDataIn() : BOOLEAN;'#10'VAR n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  LOOP'#10'    IF NOT FmNext() THEN'#10,
    '      INC(n);'#10'      IF (n > 1) OR (FmL = 0) THEN Fatal("liste de formats sans format de donn'#130'es (GET EDIT)") END;'#10'      FmPos := 0; FmDepth := 0'#10'    ELSIF IsCtl(FmK) THEN DoCtlIn'#10'    ELSE RETURN TRUE'#10,
    '    END'#10'  END'#10'END NextDataIn;'#10#10'(* champ suivant (GET EDIT) *)'#10'PROCEDURE PlGtE(VAR ra : ADDRESS; VAR rl : INTEGER) : BOOLEAN;'#10'VAR c, i, w, k, pt : INTEGER; r : ADDRESS; any : BOOLEAN;'#10'BEGIN'#10,
    '  ra := NIL; rl := 0; GtK := 0;'#10'  IF GotEof THEN RETURN FALSE END;'#10'  IF NOT NextDataIn() THEN RETURN FALSE END;'#10'  w := FmW;'#10'  IF FmK = ''Q'' THEN w := PicLen(FmPa, FmPl) END;'#10,
    '  IF w <= 0 THEN w := 1 END;'#10'  r := Alloc(w + 2);'#10'  (* fin de ligne avant le champ : ligne suivante *)'#10'  c := PeekCh();'#10'  IF c = 13 THEN c := GetCh(); c := PeekCh() END;'#10,
    '  IF c = 10 THEN c := GetCh(); c := PeekCh() END;'#10'  IF c < 0 THEN RaiseEof; RETURN FALSE END;'#10'  any := FALSE; rl := 0;'#10'  FOR i := 1 TO w DO'#10'    c := PeekCh();'#10,
    '    IF (c < 0) OR (c = 10) OR (c = 13) THEN Pc(r + rl, 32)'#10'    ELSE c := GetCh(); Pc(r + rl, c)'#10'    END;'#10'    INC(rl)'#10'  END;'#10'  ra := r;'#10'  IF (FmK = ''F'') AND (FmD > 0) THEN'#10,
    '    (* decimales implicites si le champ n''a pas de point *)'#10'    pt := -1;'#10'    FOR i := 0 TO rl - 1 DO IF Gc(r + i) = 46 THEN pt := i END END;'#10'    IF pt < 0 THEN'#10'      k := rl;'#10,
    '      WHILE (k > 0) AND (Gc(r + k - 1) = 32) DO DEC(k) END;'#10'      IF k > 0 THEN'#10'        Pc(r + rl, 32); Pc(r + rl + 1, 32);'#10'        FOR i := rl - 1 TO k - FmD BY -1 DO'#10,
    '          IF i >= 0 THEN Pc(r + i + 1, Gc(r + i)) END'#10'        END;'#10'        IF k - FmD >= 0 THEN Pc(r + k - FmD, 46) END;'#10'        INC(rl)'#10'      END'#10'    END'#10'  ELSIF FmK = ''Q'' THEN'#10,
    '    NL := 0; NbFix(PlPicV(r, FmPa, FmPl), 10);'#10'    ra := Alloc(NL); MemMove(ra, ADR(NB), NL); rl := NL'#10'  ELSIF FmK = ''B'' THEN GtK := 2'#10'  END;'#10'  RETURN TRUE'#10'END PlGtE;'#10#10'PROCEDURE PlGetE;'#10'BEGIN'#10,
    '  IF FmL > 0 THEN'#10'    LOOP'#10'      IF NOT FmNext() THEN EXIT END;'#10'      IF NOT IsCtl(FmK) THEN EXIT END;'#10'      DoCtlIn'#10'    END;'#10'    FmL := 0'#10'  END;'#10'  InF := 1'#10'END PlGetE;'#10#10,
    'PROCEDURE PlDisp(a : ADDRESS; l : INTEGER);'#10'VAR save : INTEGER;'#10'BEGIN'#10'  save := OutF;'#10'  OutF := 2;'#10'  IF FCol[2] > 0 THEN PutNL END;'#10'  PutChars(a, l);'#10'  PutNL;'#10'  FlushF(2);'#10'  OutF := save'#10'END PlDisp;'#10#10,
    'PROCEDURE PlReply(a : ADDRESS; l : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'VAR c, save : INTEGER;'#10'BEGIN'#10'  PlDisp(a, l);'#10'  save := InF; InF := 1;'#10'  IF NOT InOpen(1) THEN END;'#10,
    '  IF FCol[1] > 0 THEN'#10'    (* fin de la ligne commencee par GET *)'#10'    REPEAT c := GetCh() UNTIL (c < 0) OR (c = 10)'#10'  END;'#10'  rl := 0;'#10'  LOOP'#10'    c := GetCh();'#10,
    '    IF (c < 0) OR (c = 10) THEN EXIT END;'#10'    IF (c # 13) AND (STop + rl + 8 < SSZ) THEN SS[STop + rl] := CHR(c); INC(rl) END'#10'  END;'#10'  ra := Alloc(rl);'#10'  InF := save'#10'END PlReply;'#10#10,
    '(* ---------------- fichiers ---------------- *)'#10#10'PROCEDURE PlFile(id : INTEGER; na : ADDRESS; nl, attr : INTEGER);'#10'BEGIN'#10'  IF (id < 1) OR (id > MAXF) THEN Fatal("trop de fichiers d'#130'clar'#130's") END;'#10,
    '  IF id > NFiles THEN NFiles := id END;'#10'  FNa[id] := na; FNl[id] := nl;'#10'  IF id > 2 THEN'#10'    FAttr[id] := attr;'#10'    FPrint[id] := BITSET(attr) * BITSET(32) # BITSET{}'#10'  END'#10'END PlFile;'#10#10,
    'PROCEDURE PlOpen(id, attr : INTEGER; ta : ADDRESS; tl, ls, ps : INTEGER);'#10'VAR a : INTEGER;'#10'BEGIN'#10'  IF (id < 1) OR (id > NFiles) THEN RETURN END;'#10'  IF id <= 2 THEN'#10,
    '    IF ls > 0 THEN FLs[id] := ls END;'#10'    IF ps > 0 THEN FPs[id] := ps END;'#10'    RETURN'#10'  END;'#10'  IF FMode[id] # 0 THEN RETURN END;'#10'  a := attr;'#10'  IF BITSET(a) * BITSET(4 + 8 + 16) = BITSET{} THEN'#10,
    '    a := INTEGER(BITSET(a) + BITSET(FAttr[id]) * BITSET(4 + 8 + 16))'#10'  END;'#10'  IF BITSET(a) * BITSET(32) = BITSET{} THEN'#10'    a := INTEGER(BITSET(a) + BITSET(FAttr[id]) * BITSET(32))'#10'  END;'#10,
    '  FAttr[id] := INTEGER(BITSET(FAttr[id]) + BITSET(a));'#10'  IF tl > 0 THEN FTa[id] := ta; FTl[id] := tl END;'#10'  IF ls > 0 THEN FLs[id] := ls END;'#10'  IF ps > 0 THEN FPs[id] := ps END;'#10,
    '  IF DoOpen(id, a) THEN END'#10'END PlOpen;'#10#10'PROCEDURE PlClose(id : INTEGER);'#10'BEGIN'#10'  IF (id < 3) OR (id > NFiles) THEN RETURN END;'#10'  IF FMode[id] = 0 THEN RETURN END;'#10,
    '  IF (FMode[id] = 2) AND (FCol[id] > 0) AND FPrint[id] THEN RawNL(id) END;'#10'  FlushF(id);'#10'  OsClose(FFd[id]);'#10'  FMode[id] := 0; FFd[id] := -1; FTl[id] := 0'#10'END PlClose;'#10#10,
    'PROCEDURE PlRead(id : INTEGER; a : ADDRESS; n, kind : INTEGER);'#10'VAR c, l, i : INTEGER; d : ADDRESS;'#10'BEGIN'#10'  IF (id < 1) OR (id > NFiles) THEN RETURN END;'#10'  IF NOT InOpen(id) THEN RETURN END;'#10,
    '  InF := id; GotEof := FALSE;'#10'  IF RawPeek(id) < 0 THEN RaiseEof; InF := 1; RETURN END;'#10'  IF kind = 0 THEN'#10'    FOR i := 0 TO n - 1 DO'#10'      c := RawGet(id);'#10'      IF c < 0 THEN c := 0 END;'#10,
    '      Pc(a + i, c)'#10'    END'#10'  ELSE'#10'    IF kind = 2 THEN d := a + 4 ELSE d := a END;'#10'    l := 0;'#10'    LOOP'#10'      c := RawGet(id);'#10'      IF (c < 0) OR (c = 10) THEN EXIT END;'#10,
    '      IF (c # 13) AND (l < n) THEN Pc(d + l, c); INC(l) END'#10'    END;'#10'    IF kind = 2 THEN Poke(a, l)'#10'    ELSE WHILE l < n DO Pc(d + l, 32); INC(l) END'#10'    END'#10'  END;'#10'  InF := 1'#10'END PlRead;'#10#10,
    'PROCEDURE PlWrite(id : INTEGER; a : ADDRESS; n, kind : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF (id < 1) OR (id > NFiles) THEN RETURN END;'#10'  IF NOT OutOpen(id) THEN RETURN END;'#10,
    '  FOR i := 0 TO n - 1 DO RawPut(id, Gc(a + i)) END;'#10'  IF kind # 0 THEN RawNL(id) END'#10'END PlWrite;'#10#10'(* ---------------- conditions ---------------- *)'#10#10'PROCEDURE PlOnMark() : INTEGER;'#10'BEGIN'#10,
    '  RETURN HN'#10'END PlOnMark;'#10#10'PROCEDURE PlOnRel(m : INTEGER);'#10'BEGIN'#10'  IF (m >= 0) AND (m < HN) THEN HN := m END'#10'END PlOnRel;'#10#10'PROCEDURE PlOn(c, q, u, m : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  FOR i := HN - 1 TO m BY -1 DO'#10'    IF (HC[i] = c) AND (HQ[i] = q) THEN HU[i] := u; RETURN END'#10'  END;'#10'  IF HN >= MAXH THEN Fatal("trop d''ON-units actives") END;'#10,
    '  HC[HN] := c; HQ[HN] := q; HU[HN] := u; INC(HN)'#10'END PlOn;'#10#10'PROCEDURE PlRevert(c, q, m : INTEGER);'#10'VAR i, j : INTEGER;'#10'BEGIN'#10'  FOR i := HN - 1 TO m BY -1 DO'#10'    IF (HC[i] = c) AND (HQ[i] = q) THEN'#10,
    '      FOR j := i TO HN - 2 DO HC[j] := HC[j + 1]; HQ[j] := HQ[j + 1]; HU[j] := HU[j + 1] END;'#10'      DEC(HN);'#10'      RETURN'#10'    END'#10'  END'#10'END PlRevert;'#10#10'PROCEDURE CondCode(c : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  CASE c OF'#10'    C_ERROR : RETURN 9 | C_ENDFILE : RETURN 70 | C_ZDIV : RETURN 320'#10'  | C_CONV : RETURN 600 | C_UNDEF : RETURN 80 | C_FOFL : RETURN 310'#10,
    '  | C_OFL : RETURN 300 | C_UFL : RETURN 330 | C_SIZE : RETURN 340'#10'  | C_SUBRG : RETURN 520 | C_STRG : RETURN 350 | C_STRZ : RETURN 150'#10,
    '  | C_ENDPAGE : RETURN 90 | C_KEY : RETURN 50 | C_RECORD : RETURN 20'#10'  | C_TRANSMIT : RETURN 40 | C_FINISH : RETURN 4 | C_COND : RETURN 500'#10,
    '  | C_STORAGE : RETURN 450 | C_AREA : RETURN 360 | C_ATTN : RETURN 400'#10'  ELSE RETURN 1'#10'  END'#10'END CondCode;'#10#10'PROCEDURE Cp(VAR d : ARRAY OF CHAR; s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(s)) AND (i < HIGH(d)) AND (s[i] # 0C) DO d[i] := s[i]; INC(i) END;'#10'  d[i] := 0C'#10'END Cp;'#10#10'PROCEDURE MsgName(c : INTEGER; VAR s : ARRAY OF CHAR);'#10'BEGIN'#10'  CASE c OF'#10,
    '    C_ERROR : Cp(s, "ERROR") | C_ENDFILE : Cp(s, "ENDFILE") | C_ZDIV : Cp(s, "ZERODIVIDE")'#10'  | C_CONV : Cp(s, "CONVERSION") | C_UNDEF : Cp(s, "UNDEFINEDFILE") | C_FOFL : Cp(s, "FIXEDOVERFLOW")'#10,
    '  | C_OFL : Cp(s, "OVERFLOW") | C_UFL : Cp(s, "UNDERFLOW") | C_SIZE : Cp(s, "SIZE")'#10'  | C_SUBRG : Cp(s, "SUBSCRIPTRANGE") | C_STRG : Cp(s, "STRINGRANGE") | C_STRZ : Cp(s, "STRINGSIZE")'#10,
    '  | C_ENDPAGE : Cp(s, "ENDPAGE") | C_KEY : Cp(s, "KEY") | C_RECORD : Cp(s, "RECORD")'#10'  | C_TRANSMIT : Cp(s, "TRANSMIT") | C_FINISH : Cp(s, "FINISH") | C_COND : Cp(s, "CONDITION")'#10,
    '  | C_STORAGE : Cp(s, "STORAGE") | C_AREA : Cp(s, "AREA") | C_ATTN : Cp(s, "ATTENTION")'#10'  | C_NAME : Cp(s, "NAME")'#10'  ELSE Cp(s, "INVALIDOP")'#10'  END'#10'END MsgName;'#10#10,
    'PROCEDURE CondMsg(c, q : INTEGER; VAR m : ARRAY OF CHAR);'#10'VAR s : ARRAY [0..31] OF CHAR; i, k, n : INTEGER; a : ADDRESS;'#10#10'  PROCEDURE Add(ch : CHAR);'#10'  BEGIN'#10,
    '    IF k < INTEGER(HIGH(m)) THEN m[k] := ch; INC(k) END'#10'  END Add;'#10#10'  PROCEDURE AddS(t : ARRAY OF CHAR);'#10'  VAR j : CARDINAL;'#10'  BEGIN'#10'    j := 0;'#10,
    '    WHILE (j <= HIGH(t)) AND (t[j] # 0C) DO Add(t[j]); INC(j) END'#10'  END AddS;'#10#10'BEGIN'#10'  k := 0;'#10'  AddS("condition ");'#10'  MsgName(c, s);'#10'  AddS(s);'#10'  a := NIL; n := 0;'#10,
    '  IF (c = C_ENDFILE) OR (c = C_UNDEF) OR (c = C_KEY) OR (c = C_RECORD) OR (c = C_TRANSMIT) OR (c = C_ENDPAGE) THEN'#10'    IF (q >= 1) AND (q <= NFiles) THEN'#10,
    '      IF q = 1 THEN AddS("(SYSIN") ELSIF q = 2 THEN AddS("(SYSPRINT") ELSE Add(''(''); a := FNa[q]; n := FNl[q] END'#10'    END'#10'  ELSIF c = C_COND THEN'#10,
    '    IF (q >= 0) AND (q <= 63) THEN Add(''(''); a := CNa[q]; n := CNl[q] END'#10'  END;'#10'  IF a # NIL THEN'#10'    FOR i := 0 TO n - 1 DO Add(CHR(Gc(a + i))) END'#10'  END;'#10,
    '  IF (a # NIL) OR ((c = C_ENDFILE) AND ((q = 1) OR (q = 2))) OR ((c = C_UNDEF) AND ((q = 1) OR (q = 2))) THEN Add('')'') END;'#10'  AddS(" lev'#130'e");'#10'  m[k] := 0C'#10'END CondMsg;'#10#10,
    'PROCEDURE FindH(c, q : INTEGER) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := HN - 1 TO 0 BY -1 DO'#10'    IF (HC[i] = c) AND (HQ[i] = q) THEN RETURN i END'#10'  END;'#10'  RETURN -1'#10'END FindH;'#10#10,
    'PROCEDURE StdErrLine(m : ARRAY OF CHAR);'#10'VAR k, r : INTEGER; nl : ARRAY [0..1] OF CHAR;'#10'BEGIN'#10'  IF FCol[2] > 0 THEN RawNL(2); FCol[2] := 0 END;'#10'  FlushAll;'#10'  k := 0;'#10,
    '  WHILE (k <= INTEGER(HIGH(m))) AND (m[k] # 0C) DO INC(k) END;'#10'  r := OsWrite(2, ADR(m), k);'#10'#IF LINUX'#10'  nl[0] := 12C; r := OsWrite(2, ADR(nl), 1)'#10'#ELSE'#10,
    '  nl[0] := 15C; nl[1] := 12C; r := OsWrite(2, ADR(nl), 2)'#10'#END'#10'END StdErrLine;'#10#10'PROCEDURE PlSignal(c, q : INTEGER);'#10'VAR h : INTEGER; m : ARRAY [0..127] OF CHAR;'#10'BEGIN'#10'  IF PlPend # 0 THEN RETURN END;'#10,
    '  IF (c # C_ERROR) OR (LastCode # 1500) THEN LastCode := CondCode(c) END;'#10'  LastFile := q;'#10'  h := FindH(c, q);'#10'  IF (h >= 0) AND (HU[h] > 0) THEN'#10'    PlPend := c; PlHnd := HU[h];'#10'    RETURN'#10'  END;'#10,
    '  (* action du systeme *)'#10'  CASE c OF'#10'    C_ENDPAGE :'#10'      IF (q >= 1) AND (q <= NFiles) THEN END'#10'  | C_FINISH, C_ATTN, C_UFL, C_STRG, C_STRZ :'#10'  | C_COND :'#10'      CondMsg(c, q, m); StdErrLine(m)'#10,
    '  ELSE'#10'    CondMsg(c, q, m);'#10'    IF c # C_ERROR THEN'#10'      h := FindH(C_ERROR, 0);'#10'      IF (h >= 0) AND (HU[h] > 0) THEN'#10'        StdErrLine(m);'#10,
    '        PlPend := C_ERROR; PlHnd := HU[h]; ImplErr := TRUE;'#10'        RETURN'#10'      END'#10'    END;'#10'    Fatal(m)'#10'  END'#10'END PlSignal;'#10#10'PROCEDURE PlDone;'#10'BEGIN'#10'  PlPend := 0; PlHnd := 0;'#10'  IF ImplErr THEN'#10,
    '    ImplErr := FALSE;'#10'    Ending := TRUE;'#10'    CloseAll;'#10'    Halt(1)'#10'  END'#10'END PlDone;'#10#10'PROCEDURE PlTake;'#10'BEGIN'#10'  PlPend := 0; PlHnd := 0'#10'END PlTake;'#10#10'PROCEDURE PlGoOut;'#10'BEGIN'#10,
    '  ImplErr := FALSE; PlPend := 0; PlHnd := 0'#10'END PlGoOut;'#10#10'PROCEDURE PlZero(a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF n > 0 THEN MemSet(a, 0, CARDINAL(n)) END'#10'END PlZero;'#10#10'PROCEDURE PlDelay(ms : INTEGER);'#10,
    'BEGIN'#10'  IF ms > 0 THEN FlushAll; OsSleep(CARDINAL(ms)) END'#10'END PlDelay;'#10#10'PROCEDURE PlNoSel;'#10'BEGIN'#10'  LastCode := 3;'#10'  PlSignal(C_ERROR, 0);'#10,
    '  IF PlPend = 0 THEN Fatal("aucune clause WHEN ne convient et SELECT n''a pas d''OTHERWISE") END'#10'END PlNoSel;'#10#10'PROCEDURE PlNoRet;'#10'BEGIN'#10'  Fatal("fin d''une fonction atteinte sans RETURN(valeur)")'#10,
    'END PlNoRet;'#10#10'PROCEDURE PlNoUnit;'#10'BEGIN'#10'  PlDone'#10'END PlNoUnit;'#10#10'PROCEDURE PlOnCode() : INTEGER;'#10'BEGIN'#10'  RETURN LastCode'#10'END PlOnCode;'#10#10'PROCEDURE PlOnFile(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10,
    '  NL := 0;'#10'  IF LastFile = 1 THEN NbC(''S''); NbC(''Y''); NbC(''S''); NbC(''I''); NbC(''N'')'#10'  ELSIF LastFile = 2 THEN NbC(''S''); NbC(''Y''); NbC(''S''); NbC(''P''); NbC(''R''); NbC(''I''); NbC(''N''); NbC(''T'')'#10,
    '  ELSIF (LastFile > 2) AND (LastFile <= NFiles) THEN'#10'    ra := Alloc(FNl[LastFile]); MemMove(ra, FNa[LastFile], FNl[LastFile]); rl := FNl[LastFile];'#10'    RETURN'#10'  END;'#10'  NbToTmp(ra, rl)'#10'END PlOnFile;'#10#10,
    'PROCEDURE PlCName(q : INTEGER; a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF (q >= 0) AND (q <= 63) THEN CNa[q] := a; CNl[q] := l END'#10'END PlCName;'#10#10'(* ---------------- tas, divers ---------------- *)'#10#10,
    'PROCEDURE PlAlloc(n : INTEGER) : ADDRESS;'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF n < 1 THEN n := 1 END;'#10'  Allocate(p, n);'#10'  IF p = NIL THEN PlSignal(C_STORAGE, 0) END;'#10'  RETURN p'#10'END PlAlloc;'#10#10,
    'PROCEDURE PlFree(p : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF p = NIL THEN RETURN END;'#10'  IF n < 1 THEN n := 1 END;'#10'  Deallocate(p, n)'#10'END PlFree;'#10#10'PROCEDURE PlParm(VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'VAR i, n : CARDINAL; s : ARRAY [0..255] OF CHAR; k : CARDINAL;'#10'BEGIN'#10'  NL := 0;'#10'  n := ArgCount();'#10'  FOR i := 1 TO n DO'#10'    IF GetArg(i, s) THEN'#10'      IF i > 1 THEN NbC('' '') END;'#10'      k := 0;'#10,
    '      WHILE (k <= 255) AND (s[k] # 0C) DO NbC(s[k]); INC(k) END'#10'    END'#10'  END;'#10'  NbToTmp(ra, rl)'#10'END PlParm;'#10#10'PROCEDURE PlRetS(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF l > RETMAX THEN l := RETMAX END;'#10,
    '  IF l < 0 THEN l := 0 END;'#10'  IF l > 0 THEN MemMove(ADR(RetBuf), a, l) END;'#10'  RetL := l'#10'END PlRetS;'#10#10'PROCEDURE PlRetF(a : ADDRESS; l, n : INTEGER; bit : BOOLEAN);'#10'BEGIN'#10,
    '  IF n > RETMAX THEN n := RETMAX END;'#10'  IF bit THEN PlAsgB(ADR(RetBuf), n, a, l) ELSE PlAsgF(ADR(RetBuf), n, a, l) END;'#10'  RetL := n'#10'END PlRetF;'#10#10,
    'PROCEDURE PlRetGet(VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  ra := Alloc(RetL);'#10'  IF RetL > 0 THEN MemMove(ra, ADR(RetBuf), RetL) END;'#10'  rl := RetL'#10'END PlRetGet;'#10#10,
    '(* ---------------- images (PICTURE) ---------------- *)'#10#10'PROCEDURE PicLen(pa : ADDRESS; pl : INTEGER) : INTEGER;'#10'VAR i, n, c : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  FOR i := 0 TO pl - 1 DO'#10'    c := Gc(pa + i);'#10,
    '    IF (c # 86) AND (c # 118) THEN INC(n) END'#10'  END;'#10'  RETURN n'#10'END PicLen;'#10#10'PROCEDURE PicHasV(pa : ADDRESS; pl : INTEGER) : BOOLEAN;'#10'VAR i, c : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO pl - 1 DO'#10,
    '    c := Gc(pa + i);'#10'    IF (c = 86) OR (c = 118) THEN RETURN TRUE END'#10'  END;'#10'  RETURN FALSE'#10'END PicHasV;'#10#10'PROCEDURE IsDigPos(c : INTEGER) : BOOLEAN;'#10'BEGIN'#10,
    '  RETURN (c = 57) OR (c = 90) OR (c = 122) OR (c = 42)'#10'END IsDigPos;'#10#10'(* chiffres de l''image : ni entiers, nf decimaux ; drift : caractere flottant *)'#10,
    'PROCEDURE PicCount(pa : ADDRESS; pl : INTEGER; VAR ni, nf : INTEGER; VAR drift, dn : INTEGER);'#10'VAR i, c, k : INTEGER; frac, hasv : BOOLEAN;'#10'BEGIN'#10,
    '  ni := 0; nf := 0; frac := FALSE; drift := 0; dn := 0;'#10'  hasv := PicHasV(pa, pl);'#10'  (* caractere flottant : $ + - S repete au debut *)'#10'  k := 0;'#10,
    '  WHILE (k < pl) AND (Gc(pa + k) = Gc(pa)) DO INC(k) END;'#10'  c := Gc(pa);'#10'  IF (k >= 2) AND ((c = 36) OR (c = 43) OR (c = 45) OR (c = 83)) THEN'#10'    drift := c; dn := k;'#10,
    '    (* le champ flottant peut contenir des insertions : $$$,$$9 *)'#10'    i := k;'#10'    WHILE i < pl DO'#10'      k := Gc(pa + i);'#10'      IF k = drift THEN dn := i + 1; INC(i)'#10,
    '      ELSIF (k = 44) OR (k = 46) OR (k = 47) OR (k = 66) THEN INC(i)'#10'      ELSE i := pl'#10'      END'#10'    END'#10'  END;'#10'  FOR i := 0 TO pl - 1 DO'#10'    c := Gc(pa + i);'#10,
    '    IF (c = 86) OR (c = 118) OR ((c = 46) AND NOT hasv) THEN frac := TRUE'#10'    ELSIF IsDigPos(c) OR ((drift # 0) AND (i > 0) AND (i < dn) AND (c = drift)) THEN'#10,
    '      IF frac THEN INC(nf) ELSE INC(ni) END'#10'    END'#10'  END'#10'END PicCount;'#10#10'PROCEDURE PlPicE(v : LONGREAL; pa : ADDRESS; pl : INTEGER; d : ADDRESS);'#10,
    'VAR ni, nf, drift, dn, i, j, c, o, k, nd, fill : INTEGER;'#10'    digs : ARRAY [0..40] OF CHAR; t : LONGREAL; neg, sig, hasv : BOOLEAN; out : ARRAY [0..80] OF CHAR;'#10'BEGIN'#10,
    '  PicCount(pa, pl, ni, nf, drift, dn);'#10'  hasv := PicHasV(pa, pl);'#10'  nd := ni + nf;'#10'  IF nd > 30 THEN nd := 30 END;'#10'  neg := v < 0.0;'#10'  t := FAbs(v) * Pow10(nf);'#10,
    '  t := FFloor(t + t * 1.0E-12 + 1.0E-9);'#10'  IF t = 0.0 THEN neg := FALSE END;'#10'  IF t >= Pow10(nd) THEN PlSignal(C_SIZE, 0) END;'#10'  FOR i := nd - 1 TO 0 BY -1 DO'#10,
    '    digs[i] := CHR(48 + TRUNC(t - FFloor(t / 10.0) * 10.0 + 0.1));'#10'    t := FFloor(t / 10.0)'#10'  END;'#10'  j := 0; o := 0; sig := FALSE; fill := 32; i := 0;'#10'  WHILE i < pl DO'#10'    c := Gc(pa + i);'#10,
    '    IF o > 78 THEN RETURN END;'#10'    IF (c = 86) OR (c = 118) THEN sig := TRUE'#10'    ELSIF (drift # 0) AND (i = 0) THEN out[o] := '' ''; INC(o)'#10,
    '    ELSIF IsDigPos(c) OR ((drift # 0) AND (i < dn) AND (c = drift)) THEN'#10'      IF c = 42 THEN fill := 42 END;'#10'      IF j >= ni THEN sig := TRUE END;'#10,
    '      IF (j < nd) AND (digs[j] # ''0'') THEN sig := TRUE END;'#10'      IF c = 57 THEN sig := TRUE END;'#10'      IF sig THEN out[o] := digs[j] ELSE out[o] := CHR(fill) END;'#10'      INC(o); INC(j)'#10,
    '    ELSIF (c = 46) OR (c = 44) OR (c = 47) OR (c = 66) OR (c = 98) THEN'#10'      IF (c = 46) AND NOT hasv THEN sig := TRUE END;'#10'      IF sig THEN'#10,
    '        IF (c = 66) OR (c = 98) THEN out[o] := '' '' ELSE out[o] := CHR(c) END'#10'      ELSE out[o] := CHR(fill)'#10'      END;'#10'      INC(o)'#10,
    '    ELSIF c = 83 THEN IF neg THEN out[o] := ''-'' ELSE out[o] := ''+'' END; INC(o)'#10'    ELSIF c = 43 THEN IF neg THEN out[o] := '' '' ELSE out[o] := ''+'' END; INC(o)'#10,
    '    ELSIF c = 45 THEN IF neg THEN out[o] := ''-'' ELSE out[o] := '' '' END; INC(o)'#10'    ELSIF c = 36 THEN out[o] := ''$''; INC(o)'#10'    ELSIF ((c = 67) OR (c = 68)) AND (i + 1 < pl) THEN'#10,
    '      IF neg THEN out[o] := CHR(c); out[o + 1] := CHR(Gc(pa + i + 1)) ELSE out[o] := '' ''; out[o + 1] := '' '' END;'#10'      o := o + 2;'#10'      INC(i)'#10'    ELSE out[o] := CHR(c); INC(o)'#10'    END;'#10'    INC(i)'#10,
    '  END;'#10'  (* caractere flottant juste avant le premier chiffre significatif *)'#10'  IF drift # 0 THEN'#10'    k := 0;'#10'    WHILE (k < dn) AND (k < o) AND (out[k] = '' '') DO INC(k) END;'#10'    IF k > 0 THEN'#10,
    '      IF drift = 36 THEN out[k - 1] := ''$'''#10'      ELSIF drift = 43 THEN IF neg THEN out[k - 1] := '' '' ELSE out[k - 1] := ''+'' END'#10'      ELSIF drift = 45 THEN IF neg THEN out[k - 1] := ''-'' END'#10,
    '      ELSE IF neg THEN out[k - 1] := ''-'' ELSE out[k - 1] := ''+'' END'#10'      END'#10'    END'#10'  END;'#10'  k := PicLen(pa, pl);'#10'  FOR i := 0 TO k - 1 DO'#10,
    '    IF i < o THEN Pc(d + i, ORD(out[i])) ELSE Pc(d + i, 32) END'#10'  END'#10'END PlPicE;'#10#10'PROCEDURE PlPicV(a : ADDRESS; pa : ADDRESS; pl : INTEGER) : LONGREAL;'#10,
    'VAR ni, nf, drift, dn, i, o, c, pc : INTEGER; v : LONGREAL; neg, hasv : BOOLEAN;'#10'BEGIN'#10'  PicCount(pa, pl, ni, nf, drift, dn);'#10'  hasv := PicHasV(pa, pl);'#10'  v := 0.0; neg := FALSE; o := 0;'#10,
    '  FOR i := 0 TO pl - 1 DO'#10'    pc := Gc(pa + i);'#10'    IF (pc # 86) AND (pc # 118) THEN'#10'      c := Gc(a + o);'#10,
    '      IF (c >= 48) AND (c <= 57) AND (IsDigPos(pc) OR ((drift # 0) AND (i < dn) AND (pc = drift))) THEN'#10'        v := v * 10.0 + LFLOAT(c - 48)'#10'      END;'#10,
    '      IF (c = 45) OR (c = 67) OR (c = 68) THEN neg := TRUE END;'#10'      INC(o)'#10'    END'#10'  END;'#10'  v := v / Pow10(nf);'#10'  IF neg THEN v := -v END;'#10'  RETURN v'#10'END PlPicV;'#10#10,
    'PROCEDURE PlSubChk(i, lo, hi : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (i < lo) OR (i > hi) THEN PlSignal(C_SUBRG, 0) END;'#10'  RETURN i'#10'END PlSubChk;'#10#10'BEGIN'#10,
    '  STop := 0; PlPend := 0; PlHnd := 0; HN := 0; NFiles := 0; OutF := 2; InF := 1'#10'END PL1LIB.'#10#10);

{ Partie 8 - Modules : bibliotheque integree, fichiers, unites         }
{ ==================================================================== }
{ Un module importe (IMPORT M ; FROM M IMPORT x) est cherche :         }
{ M.DEF puis M.MOD dans le repertoire du programme et les repertoires  }
{ /I: (avec les variantes 8.3 : 8 premiers caracteres du nom, en      }
{ majuscules ou minuscules), puis dans la bibliotheque integree (texte }
{ Modula-2 en sections %%DEF Nom et %%MOD Nom). Les definitions sont   }
{ lues a la demande ; les implementations sont traduites ensuite,      }
{ jusqu'a ce qu'il n'en reste plus. Ordre d'initialisation : M2RTS,    }
{ puis les modules dans l'ordre des importations (parcours en          }
{ profondeur), le programme en dernier.                                }
{ ==================================================================== }

Const
  MAX_LIBSEC = 128;

Var
  LibB : TBuf;
  LibSecN : LongInt;
  LibSecName, LibSecFrom, LibSecTo, LibSecLine : Array[1..MAX_LIBSEC] Of LongInt;
  LibSecIsDef : Array[1..MAX_LIBSEC] Of Boolean;
  MainDir : String;
  EntryFn : LongInt;
  NoExe : Boolean;          { fichier principal : definition ou implementation }
  CmdFiles : LongInt;       { fichiers donnes sur la ligne de commande }
  CmdTok : Array[1..MAX_FILES] Of LongInt;

{ ---------------- bibliotheque integree ---------------- }

Procedure IndexLibrary;
Var I, L, LineNo, St : LongInt; S : String; C : LongInt;
Begin
  LibSecN := 0;
  I := 0; LineNo := 1;
  While I < LibB.Len Do
  Begin
    St := I;
    { une ligne }
    While (I < LibB.Len) And (LibB.P^[I] <> 10) Do Inc(I);
    L := I - St;
    If (L >= 7) And (LibB.P^[St] = Ord('%')) And (LibB.P^[St + 1] = Ord('%')) Then
    Begin
      If LibSecN > 0 Then LibSecTo[LibSecN] := St;
      If LibSecN < MAX_LIBSEC Then Inc(LibSecN);
      S := '';
      For C := St + 6 To I - 1 Do
        If LibB.P^[C] > 32 Then S := S + Chr(LibB.P^[C]);
      LibSecName[LibSecN] := NameId(S);
      LibSecIsDef[LibSecN] := (LibB.P^[St + 2] = Ord('D'));
      LibSecFrom[LibSecN] := I + 1;
      LibSecLine[LibSecN] := LineNo + 1;
      LibSecTo[LibSecN] := LibB.Len;
    End;
    Inc(I);
    Inc(LineNo);
  End;
  SrcLines[0] := LineNo;
End;

Procedure LoadLibrary;
Var I : LongInt;
Begin
  BufInit(LibB);
  For I := 1 To PL1LIB_COUNT Do BufStr(LibB, PL1LIB_LINES[I]);
  SrcName[0] := 'PL1LIB';
  IndexLibrary;
End;

{ premier jeton d'une section de la bibliotheque (ou -1) }
Function LibSection(Name : LongInt; IsDef : Boolean) : LongInt;
Var I, T0 : LongInt;
Begin
  LibSection := -1;
  For I := 1 To LibSecN Do
    If (LibSecName[I] = Name) And (LibSecIsDef[I] = IsDef) Then
    Begin
      T0 := TokCnt;
      LexText(LibB, LibSecFrom[I], LibSecTo[I], 0, LibSecLine[I]);
      LibSection := T0;
      Exit;
    End;
End;

{ ---------------- fichiers ---------------- }

{ lecture et analyse lexicale d'un fichier : premier jeton (ou -1) }
Function LexFile(Const Path : String; FileNo : LongInt) : LongInt;
Var B : TBuf; T0, I, N : LongInt;
Begin
  LexFile := -1;
  BufInit(B);
  If Not LoadFile(Path, B) Then
  Begin
    ErrorNoPos('impossible de lire le fichier ' + Path);
    Exit;
  End;
  N := 1;
  For I := 0 To B.Len - 1 Do If B.P^[I] = 10 Then Inc(N);
  SrcLines[FileNo] := N;
  PrgFile(FileNo, SrcCnt, N, FileBase(Path));
  PrgSet(1, 10);
  T0 := TokCnt;
  LexText(B, 0, B.Len, FileNo, 1);
  PrgLine(N);
  LexFile := T0;
End;

Function AddSource(Const Path : String) : LongInt;
Begin
  AddSource := -1;
  If SrcCnt >= MAX_FILES Then Begin ErrorNoPos('trop de fichiers sources'); Exit; End;
  Inc(SrcCnt);
  SrcName[SrcCnt] := Path;
  AddSource := LexFile(Path, SrcCnt);
End;

Function TryPath(Const P : String; Var R : String) : Boolean;
Begin
  TryPath := False;
  If FileExists(P) Then Begin R := P; TryPath := True; End;
End;

{ fichier d'un module (Ext = '.DEF' ou '.MOD') ; '' si introuvable }
Function SearchModFile(Name : LongInt; Const Ext : String) : String;
Var D, N, N8, R : String; I, K, J : LongInt; Bases : Array[1..6] Of String[64]; Exts : Array[1..2] Of String[8];
Begin
  SearchModFile := '';
  N := NameOf(Name);
  N8 := Copy(N, 1, 8);
  Bases[1] := N; Bases[2] := N8; Bases[3] := UpStr(N8); Bases[4] := LoStr(N8);
  Bases[5] := UpStr(N); Bases[6] := LoStr(N);
  Exts[1] := UpStr(Ext); Exts[2] := LoStr(Ext);
  For I := 0 To Opt.IncCnt Do
  Begin
    If I = 0 Then D := MainDir
    Else
    Begin
      D := Opt.IncDirs[I];
      If (D <> '') And Not (D[Length(D)] In ['\', '/', ':']) Then
      Begin
        If Pos('/', D) > 0 Then D := D + '/' Else D := D + '\';
      End;
    End;
    For K := 1 To 6 Do
      For J := 1 To 2 Do
        If TryPath(D + Bases[K] + Exts[J], R) Then Begin SearchModFile := R; Exit; End;
  End;
End;

{ en-tete d'un fichier : genre (1 definition, 2 implementation, 3 programme) et nom }
Procedure PeekHeader(T : LongInt; Var Kind, Name : LongInt);
Begin
  Kind := 0; Name := 0;
  If T < 0 Then Exit;
  If (TokK^[T] = K_DEFINITION) And (TokK^[T + 1] = K_MODULE) And (TokK^[T + 2] = T_ID) Then
  Begin Kind := 1; Name := TokN^[T + 2]; End
  Else If (TokK^[T] = K_IMPLEMENTATION) And (TokK^[T + 1] = K_MODULE) And (TokK^[T + 2] = T_ID) Then
  Begin Kind := 2; Name := TokN^[T + 2]; End
  Else If (TokK^[T] = K_MODULE) And (TokK^[T + 1] = T_ID) Then
  Begin Kind := 3; Name := TokN^[T + 1]; End;
End;

{ ---------------- unites ---------------- }

Function UnitOf(Name : LongInt) : LongInt;
Var U : LongInt;
Begin
  U := FindUnit(Name);
  If U = 0 Then U := NewUnit(Name);
  UnitOf := U;
End;

Procedure UnitObj(U : LongInt);
Var O : PObj; S : PScope;
Begin
  If Units[U]^.Obj <> Nil Then Exit;
  O := NewObj(OB_MODULE, Units[U]^.Name, Nil);
  S := NewScope(SK_MODULE, 0, Universe);
  S^.ModObj := O;
  O^.Scope := S;
  O^.Unit_ := U;
  Units[U]^.Obj := O;
End;

Type
  TParseState = Record
    TP, CurUnit, DeclLev, CurModName, InitN, ErrTok : LongInt;
    CurScope : PScope;
    InDefMod, CurIsLib, UnitChecks : Boolean;
    PendHead, PendTail : PObj;
  End;

Procedure SaveParse(Var S : TParseState);
Begin
  S.TP := TP; S.CurUnit := CurUnit; S.DeclLev := DeclLev; S.CurModName := CurModName;
  S.InitN := InitN; S.ErrTok := ErrTok; S.CurScope := CurScope; S.InDefMod := InDefMod;
  S.CurIsLib := CurIsLib; S.UnitChecks := UnitChecks; S.PendHead := PendHead; S.PendTail := PendTail;
  InitN := 0; PendHead := Nil; PendTail := Nil;
End;

Procedure RestoreParse(Var S : TParseState);
Begin
  TP := S.TP; CurUnit := S.CurUnit; DeclLev := S.DeclLev; CurModName := S.CurModName;
  InitN := S.InitN; ErrTok := S.ErrTok; CurScope := S.CurScope; InDefMod := S.InDefMod;
  CurIsLib := S.CurIsLib; UnitChecks := S.UnitChecks; PendHead := S.PendHead; PendTail := S.PendTail;
End;

Procedure ParseDef(U : LongInt; Ln, Cl : LongInt); Forward;

Function IsSystemName(N : LongInt) : Boolean;
Begin
  IsSystemName := NameOf(N) = 'SYSTEM';
End;

{ IMPORT et FROM ... IMPORT d'une unite de compilation }
Procedure UnitImports(U : LongInt);
Var M, X, D, Ln, Cl, MLn, MCl : LongInt; O, P : PObj;
Begin
  While (TK = K_IMPORT) Or (TK = K_FROM) Do
  Begin
    If Accept(K_FROM) Then
    Begin
      MLn := CurLn; MCl := CurCl;
      M := ExpectId;
      O := Nil;
      If M > 0 Then
      Begin
        If IsSystemName(M) Then O := SysMod
        Else
        Begin
          D := UnitOf(M);
          ParseDef(D, MLn, MCl);
          AddDep(U, D);
          O := Units[D]^.Obj;
        End;
      End;
      Expect(K_IMPORT);
      Repeat
        Ln := CurLn; Cl := CurCl;
        X := ExpectId;
        If (O <> Nil) And (X > 0) Then
        Begin
          P := FindIn(O^.Scope, X);
          If (P <> Nil) And (O <> SysMod) And Not P^.Exported Then P := Nil;
          If P = Nil Then ErrorAt(Ln, Cl, '''' + DispOf(X) + ''' n''est pas export' + #130 + ' par ' + DispOf(M))
          Else ImportObj(CurScope, X, P, Ln, Cl);
        End;
      Until Not Accept(T_COMMA);
    End
    Else
    Begin
      NextTok;
      Repeat
        Ln := CurLn; Cl := CurCl;
        X := ExpectId;
        If X > 0 Then
        Begin
          If IsSystemName(X) Then AliasIn(CurScope, X, SysMod, Ln, Cl, False)
          Else
          Begin
            D := UnitOf(X);
            ParseDef(D, Ln, Cl);
            AddDep(U, D);
            If Units[D]^.Obj <> Nil Then AliasIn(CurScope, X, Units[D]^.Obj, Ln, Cl, False);
          End;
        End;
      Until Not Accept(T_COMMA);
    End;
    Expect(T_SEMI);
  End;
End;

Procedure EndModule(Name : LongInt);
Begin
  Expect(K_END);
  If TK = T_ID Then
  Begin
    If TokN^[TP] <> Name Then Err('''END ' + DispOf(Name) + ''' attendu au lieu de ''END ' + DispOf(TokN^[TP]) + '''');
    NextTok;
  End
  Else Err('''' + DispOf(Name) + ''' attendu apr' + #138 + 's END');
  Expect(T_DOT);
End;

{ module de definition }
Procedure ParseDef(U : LongInt; Ln, Cl : LongInt);
Var S : TParseState; Path : String; K, N, X : LongInt; P : PUnit;
Begin
  P := Units[U];
  If P^.State = US_DEF Then
  Begin
    ErrorAt(Ln, Cl, 'importation circulaire de la d' + #130 + 'finition de ' + DispOf(P^.Name));
    Exit;
  End;
  If P^.State <> US_NONE Then Exit;
  UnitObj(U);
  If P^.DefTok < 0 Then
  Begin
    Path := SearchModFile(P^.Name, '.DEF');
    If Path <> '' Then
    Begin
      P^.DefTok := AddSource(Path);
      P^.DefFile := SrcCnt;
    End
    Else
    Begin
      P^.DefTok := LibSection(P^.Name, True);
      P^.DefFile := 0;
      P^.IsLib := P^.DefTok >= 0;
    End;
  End;
  If P^.DefTok < 0 Then
  Begin
    ErrorAt(Ln, Cl, 'module de d' + #130 + 'finition introuvable : ' + DispOf(P^.Name) + ' (' + Copy(DispOf(P^.Name), 1, 8) + '.DEF)');
    P^.State := US_DEFDONE;
    P^.ImpSearched := True;
    Exit;
  End;
  PeekHeader(P^.DefTok, K, N);
  If (K <> 1) Or (N <> P^.Name) Then
  Begin
    ErrTokAt(P^.DefTok, '''DEFINITION MODULE ' + DispOf(P^.Name) + ''' attendu');
    P^.State := US_DEFDONE;
    Exit;
  End;
  P^.State := US_DEF;
  SaveParse(S);
  TP := P^.DefTok + 3;
  CurUnit := U;
  CurScope := P^.Obj^.Scope;
  InDefMod := True;
  DeclLev := 0;
  CurModName := P^.Name;
  CurIsLib := P^.DefFile = 0;
  If Accept(T_LBRACK) Then Begin ItemInit(DummyX); ConstExpr(DummyX); Expect(T_RBRACK); End;
  Expect(T_SEMI);
  UnitImports(U);
  If Accept(K_EXPORT) Then
  Begin
    Accept(K_QUALIFIED);
    Repeat X := ExpectId; Until Not Accept(T_COMMA);
    Expect(T_SEMI);
  End;
  Declarations;
  ResolveFwd(CurScope);
  If TK = K_BEGIN Then Err('pas de BEGIN dans un module de d' + #130 + 'finition');
  EndModule(P^.Name);
  RestoreParse(S);
  P^.State := US_DEFDONE;
End;

{ corps d'un module (implementation ou programme) : fonction d'initialisation }
Procedure ModuleBody(U : LongInt);
Var Saved : TGenCtx; F : LongInt;
Begin
  SaveCtx(Saved);
  F := FuncNew(FK_ELAB);
  Fn^[F]^.Name := Copy(DispOf(Units[U]^.Name) + '.(init)', 1, 63);
  Fn^[F]^.Level := 1;
  G.Fn_ := F; CurFn := F;
  G.Level := 1;
  G.Proc := Nil;
  G.Checks := UnitChecks;
  G.RetSlot := LocalAlloc(8, 4);
  G.ReturnLab := NewLabel;
  G.RetTyp := Nil;
  DeclLev := 0;
  Block(Units[U]^.Name, False);
  EmitLabel(G.ReturnLab);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If (ErrCnt = 0) And Not Opt.SyntaxOnly And Not NoExe Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  Units[U]^.ElabFn := F;
End;

{ procedures de la definition sans corps }
Procedure CheckDefined(U : LongInt);
Var O : PObj;
Begin
  O := Units[U]^.Obj^.Scope^.First;
  While O <> Nil Do
  Begin
    If (O^.Kind = OB_PROC) And Not O^.Defined Then
    Begin
      If O^.InDef Then
      Begin
        If Units[U]^.ImpFile = 0 Then
          ErrorNoPos('biblioth' + #138 + 'que : corps absent pour ' + DispOf(Units[U]^.Name) + '.' + DispOf(O^.Name))
        Else
          ErrorAt(O^.Ln, O^.Cl, 'la proc' + #130 + 'dure ''' + DispOf(O^.Name) + ''' n''a pas de corps dans le module d''impl' + #130 + 'mentation');
      End
      Else If O^.IsFwd Then
        ErrorAt(O^.Ln, O^.Cl, 'corps absent pour ''' + DispOf(O^.Name) + ''' (FORWARD)');
    End;
    O := O^.Next;
  End;
End;

{ le module a-t-il besoin d'une implementation ? }
Function NeedsImpl(U : LongInt) : Boolean;
Var O : PObj;
Begin
  NeedsImpl := False;
  If Units[U]^.Obj = Nil Then Exit;
  O := Units[U]^.Obj^.Scope^.First;
  While O <> Nil Do
  Begin
    If (O^.Kind = OB_PROC) And O^.InDef And Not O^.Defined Then Begin NeedsImpl := True; Exit; End;
    O := O^.Next;
  End;
End;

{ module d'implementation }
Procedure CompileImpl(U : LongInt);
Var S : TParseState; Path : String; K, N : LongInt; P : PUnit;
Begin
  P := Units[U];
  If P^.State <> US_DEFDONE Then Exit;
  If P^.Obj = Nil Then Begin P^.State := US_IMPDONE; Exit; End;
  If P^.ImpTok < 0 Then
  Begin
    If P^.DefFile > 0 Then
    Begin
      Path := SearchModFile(P^.Name, '.MOD');
      If Path <> '' Then
      Begin
        P^.ImpTok := AddSource(Path);
        P^.ImpFile := SrcCnt;
      End;
    End
    Else
    Begin
      P^.ImpTok := LibSection(P^.Name, False);
      P^.ImpFile := 0;
    End;
  End;
  If P^.ImpTok < 0 Then
  Begin
    P^.State := US_IMPDONE;
    If NeedsImpl(U) Then
      ErrorNoPos('module d''impl' + #130 + 'mentation introuvable : ' + DispOf(P^.Name) + ' (' + Copy(DispOf(P^.Name), 1, 8) + '.MOD)');
    Exit;
  End;
  PeekHeader(P^.ImpTok, K, N);
  If (K <> 2) Or (N <> P^.Name) Then
  Begin
    ErrTokAt(P^.ImpTok, '''IMPLEMENTATION MODULE ' + DispOf(P^.Name) + ''' attendu');
    P^.State := US_IMPDONE;
    Exit;
  End;
  P^.State := US_IMP;
  SaveParse(S);
  PrgSet(3, 40);
  TP := P^.ImpTok + 3;
  CurUnit := U;
  CurScope := P^.Obj^.Scope;
  InDefMod := False;
  DeclLev := 0;
  CurModName := P^.Name;
  CurIsLib := P^.ImpFile = 0;
  UnitChecks := Not NoChecks And Not CurIsLib;
  If Accept(T_LBRACK) Then Begin ItemInit(DummyX); ConstExpr(DummyX); Expect(T_RBRACK); End;
  Expect(T_SEMI);
  UnitImports(U);
  ModuleBody(U);
  Expect(T_DOT);
  CheckDefined(U);
  RestoreParse(S);
  P^.State := US_IMPDONE;
End;

{ module programme }
Procedure CompileProgram(T0 : LongInt);
Var S : TParseState; K, N, U : LongInt; P : PUnit;
Begin
  PeekHeader(T0, K, N);
  U := UnitOf(N);
  MainUnit := U;
  P := Units[U];
  P^.IsMain := True;
  P^.State := US_IMP;
  P^.ImpTok := T0;
  P^.ImpFile := 1;
  UnitObj(U);
  SaveParse(S);
  TP := T0 + 2;
  CurUnit := U;
  CurScope := P^.Obj^.Scope;
  InDefMod := False;
  DeclLev := 0;
  CurModName := 0;
  CurIsLib := False;
  UnitChecks := Not NoChecks;
  If Accept(T_LBRACK) Then Begin ItemInit(DummyX); ConstExpr(DummyX); Expect(T_RBRACK); End;
  Expect(T_SEMI);
  UnitImports(U);
  ModuleBody(U);
  Expect(T_DOT);
  CheckDefined(U);
  If TK <> T_EOF Then Err('texte apr' + #138 + 's la fin du module');
  RestoreParse(S);
  P^.State := US_IMPDONE;
End;

{ ---------------- ordre d'initialisation ---------------- }

Procedure ElabVisit(U : LongInt);
Var I : LongInt;
Begin
  If Units[U]^.Visit <> 0 Then Exit;
  Units[U]^.Visit := 1;
  For I := 1 To Units[U]^.NDeps Do ElabVisit(Units[U]^.Deps[I]);
  If (Units[U]^.ElabFn > 0) And Not Units[U]^.IsMain Then
  Begin
    Inc(ElabCnt);
    ElabOrder[ElabCnt] := Units[U]^.ElabFn;
  End;
  Units[U]^.Visit := 2;
End;

Procedure BuildElabOrder;
Var I, R : LongInt;
Begin
  ElabCnt := 0;
  R := FindUnit(NameId('M2RTS'));
  If R > 0 Then ElabVisit(R);
  If MainUnit > 0 Then ElabVisit(MainUnit);
  For I := 1 To UnitCnt Do ElabVisit(I);
  If (MainUnit > 0) And (Units[MainUnit]^.ElabFn > 0) Then
  Begin
    Inc(ElabCnt);
    ElabOrder[ElabCnt] := Units[MainUnit]^.ElabFn;
  End;
End;

{ ---------------- point d'entree ---------------- }

Function RtsVarOfs(Const Nm : String) : LongInt;
Var O : PObj;
Begin
  RtsVarOfs := -1;
  If RtsScope = Nil Then Exit;
  O := FindIn(RtsScope, NameId(Nm));
  If (O <> Nil) And (O^.Kind = OB_VAR) And (O^.Lev = 0) Then RtsVarOfs := O^.Ofs;
End;

Procedure GenEntry;
Var I, Tab, V, K : LongInt; Saved : TGenCtx; Ofs : Array[0..MAX_FILES] Of LongInt; Nm : String;
Begin
  { noms des fichiers (messages d'erreur a l'execution) }
  For I := 0 To SrcCnt Do
  Begin
    If Opt.FullPaths Then Nm := SrcName[I] Else Nm := FileBase(SrcName[I]);
    BufAlign(DataB, 4);
    Ofs[I] := DataB.Len;
    For K := 1 To Length(Nm) Do BufB(DataB, Ord(Nm[K]));
    BufB(DataB, 0);
  End;
  BufAlign(DataB, 4);
  Tab := DataB.Len;
  For I := 0 To SrcCnt Do DataRef(FX_DATA, Ofs[I]);
  SaveCtx(Saved);
  EntryFn := FuncNew(FK_ENTRY);
  Fn^[EntryFn]^.Name := 'entree';
  G.Fn_ := EntryFn; CurFn := EntryFn;
  G.Level := 1;
  G.RetSlot := LocalAlloc(8, 4);
  Emit(IR_ENTRYOS, 0, 0, 0);
  V := RtsVarOfs('FileTab');
  If V >= 0 Then
  Begin
    Emit(IR_PUSHDATA, Tab, 0, 0);
    Emit(IR_STBSS, V, M_I4, 4);
  End;
  V := RtsVarOfs('FileCnt');
  If V >= 0 Then
  Begin
    Emit(IR_PUSHI, SrcCnt + 1, 0, 0);
    Emit(IR_STBSS, V, M_I4, 4);
  End;
  V := RtsVarOfs('StackSize');
  If V >= 0 Then
  Begin
    Emit(IR_PUSHI, Opt.StackSize, 0, 0);
    Emit(IR_STBSS, V, M_I4, 4);
  End;
  For I := 1 To ElabCnt Do Emit(IR_CALL, ElabOrder[I], VK_NONE, 0);
  CallRtIR('Finish', VK_NONE);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If ErrCnt = 0 Then BackendFunc(EntryFn) Else IRCnt := 0;
  RestoreCtx(Saved);
End;
{ ==================================================================== }
{ ==================================================================== }
{ Partie P1 - PL/I : lecture des sources, lexeur, %INCLUDE, %REPLACE   }
{ ==================================================================== }
{ Le source PL/I est en format libre (toute la ligne, ou les colonnes  }
{ de /MARGINS:g,d). Commentaires /* ... */ (sur plusieurs lignes),     }
{ chaines '...' et "..." (apostrophe doublee), suffixes B (chaine de   }
{ bits), X (caracteres en hexadecimal), B4 / BX (bits en hexadecimal), }
{ constantes decimales fixes (12, 3.25), flottantes (1.5E3) et         }
{ binaires (1011B). Les identificateurs sont mis en majuscules ; les   }
{ lettres, chiffres, _ $ # et @ y sont admis. Operateurs : + - * / **  }
{ || (et !!), = < > <= >= <> ^= ~= \= et le signe "non" (caractere     }
{ 170 de la page 850, 172 de Latin-1, U+00AC en UTF-8, ou ^ ~ \), & |  }
{ (et !), -> (qualification par pointeur). Directives du               }
{ preprocesseur traitees ici : %INCLUDE nom ; %INCLUDE 'fichier' ;     }
{ %INCLUDE BIB(nom) ; %REPLACE nom BY valeur ; %PAGE ; %SKIP ; %PRINT  }
{ ; %NOPRINT ; %LIST ; %NOLIST (ignorees).                             }
{ ==================================================================== }

Const
  PK_EOF = 0; PK_ID = 1; PK_NUM = 2; PK_BIN = 3; PK_STR = 4; PK_BITS = 5;
  PK_SEMI = 6; PK_COMMA = 7; PK_LP = 8; PK_RP = 9; PK_COLON = 10; PK_DOT = 11;
  PK_PLUS = 12; PK_MINUS = 13; PK_STAR = 14; PK_SLASH = 15; PK_POW = 16;
  PK_CAT = 17; PK_EQ = 18; PK_NE = 19; PK_LT = 20; PK_GT = 21; PK_LE = 22;
  PK_GE = 23; PK_NLT = 24; PK_NGT = 25; PK_AND = 26; PK_OR = 27; PK_NOT = 28;
  PK_ARROW = 29; PK_PCT = 30;
  PK_PLUSEQ = 31; PK_MINUSEQ = 32; PK_STAREQ = 33; PK_SLASHEQ = 34; PK_CATEQ = 35;

  MAX_REPL = 200;
  MAX_INCDEPTH = 8;

Type
  TPTok = Record
    K : LongInt;
    S : LongInt;      { PK_ID : NameId ; PK_NUM/STR... : chaine dans PStrT }
    Ln, Cl : LongInt; { Cl = fichier * 65536 + colonne }
  End;
  TPTokArr = Array[0..$3FFFFF] Of TPTok;
  PPTokArr = ^TPTokArr;

Var
  PTk : PPTokArr;
  PTkN, PTkCap : LongInt;
  PStrB : TBuf;                       { texte des chaines et nombres }
  PStrOfs, PStrLen : PLongArr;
  PStrN, PStrCap : LongInt;
  ReplName : Array[1..MAX_REPL] Of LongInt;
  ReplTok : Array[1..MAX_REPL] Of TPTok;
  ReplN : LongInt;
  IncDepth : LongInt;
  MargL, MargR : LongInt;             { /MARGINS:g,d (0 : toute la ligne) }
  NotChars : Boolean;

{ ---------------- chaines ---------------- }

Function PStrAddBytes(Var B : TBuf; From, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  If PStrN + 1 >= PStrCap Then
  Begin
    I := PStrCap;
    Grow(Pointer(PStrOfs), I, PStrN + 2, 4);
    Grow(Pointer(PStrLen), PStrCap, PStrN + 2, 4);
  End;
  PStrOfs^[PStrN] := PStrB.Len;
  PStrLen^[PStrN] := N;
  For I := 0 To N - 1 Do BufB(PStrB, B.P^[From + I]);
  PStrAddBytes := PStrN;
  Inc(PStrN);
End;

Function PStrAdd(Const S : String) : LongInt;
Var I : LongInt;
Begin
  If PStrN + 1 >= PStrCap Then
  Begin
    I := PStrCap;
    Grow(Pointer(PStrOfs), I, PStrN + 2, 4);
    Grow(Pointer(PStrLen), PStrCap, PStrN + 2, 4);
  End;
  PStrOfs^[PStrN] := PStrB.Len;
  PStrLen^[PStrN] := Length(S);
  For I := 1 To Length(S) Do BufB(PStrB, Ord(S[I]));
  PStrAdd := PStrN;
  Inc(PStrN);
End;

{ texte d'une chaine (255 premiers caracteres) }
Function PStrT(K : LongInt) : String;
Var R : String; I, N : LongInt;
Begin
  R := '';
  If (K < 0) Or (K >= PStrN) Then Begin PStrT := ''; Exit; End;
  N := PStrLen^[K];
  If N > 255 Then N := 255;
  For I := 0 To N - 1 Do R[I + 1] := Chr(PStrB.P^[PStrOfs^[K] + I]);
  R[0] := Chr(N);
  PStrT := R;
End;

Function PStrL(K : LongInt) : LongInt;
Begin
  If (K < 0) Or (K >= PStrN) Then PStrL := 0 Else PStrL := PStrLen^[K];
End;

Function PStrCh(K, I : LongInt) : LongInt;
Begin
  PStrCh := PStrB.P^[PStrOfs^[K] + I];
End;

{ ---------------- jetons ---------------- }

Procedure PTokAdd(Const T : TPTok);
Var I : LongInt;
Begin
  { %REPLACE : identificateur remplace par sa valeur }
  If T.K = PK_ID Then
    For I := ReplN DownTo 1 Do
      If ReplName[I] = T.S Then
      Begin
        If PTkN + 1 >= PTkCap Then Grow(Pointer(PTk), PTkCap, PTkN + 2, SizeOf(TPTok));
        PTk^[PTkN] := ReplTok[I];
        PTk^[PTkN].Ln := T.Ln; PTk^[PTkN].Cl := T.Cl;
        Inc(PTkN);
        Exit;
      End;
  If PTkN + 1 >= PTkCap Then Grow(Pointer(PTk), PTkCap, PTkN + 2, SizeOf(TPTok));
  PTk^[PTkN] := T;
  Inc(PTkN);
End;

Function PKName(K : LongInt) : String;
Begin
  Case K Of
    PK_EOF : PKName := 'fin du fichier';
    PK_ID : PKName := 'identificateur';
    PK_NUM, PK_BIN : PKName := 'nombre';
    PK_STR, PK_BITS : PKName := 'cha' + #140 + 'ne';
    PK_SEMI : PKName := ';';
    PK_COMMA : PKName := ',';
    PK_LP : PKName := '(';
    PK_RP : PKName := ')';
    PK_COLON : PKName := ':';
    PK_DOT : PKName := '.';
    PK_PLUS : PKName := '+';
    PK_MINUS : PKName := '-';
    PK_STAR : PKName := '*';
    PK_SLASH : PKName := '/';
    PK_POW : PKName := '**';
    PK_CAT : PKName := '||';
    PK_EQ : PKName := '=';
    PK_NE : PKName := #170 + '=';
    PK_LT : PKName := '<';
    PK_GT : PKName := '>';
    PK_LE : PKName := '<=';
    PK_GE : PKName := '>=';
    PK_NLT : PKName := #170 + '<';
    PK_NGT : PKName := #170 + '>';
    PK_AND : PKName := '&';
    PK_OR : PKName := '|';
    PK_NOT : PKName := #170;
    PK_ARROW : PKName := '->';
    PK_PCT : PKName := '%';
  Else
    PKName := '?';
  End;
End;

{ ---------------- analyse d'un fichier ---------------- }

Var
  PlxB : TBuf;
  PlxPos, PlxLine, PlxLineSt, PlxFile : LongInt;
  PlxTmp2 : TBuf;

Function PlxCh(Ofs : LongInt) : LongInt;
Begin
  If PlxPos + Ofs < PlxB.Len Then PlxCh := PlxB.P^[PlxPos + Ofs] Else PlxCh := 0;
End;

Function PlxCol : LongInt;
Begin
  PlxCol := PlxPos - PlxLineSt + 1;
End;

Procedure PlxErr(Col : LongInt; Const Msg : String);
Begin
  ErrorAt(PlxLine, (PlxFile Shl 16) Or Col, Msg);
End;

Function PIsIdStart(C : LongInt) : Boolean;
Begin
  PIsIdStart := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
    (C = 95) Or (C = 36) Or (C = 35) Or (C = 64);
End;

Function PIsIdCh(C : LongInt) : Boolean;
Begin
  PIsIdCh := PIsIdStart(C) Or ((C >= 48) And (C <= 57));
End;

Function PIsDig(C : LongInt) : Boolean;
Begin
  PIsDig := (C >= 48) And (C <= 57);
End;

Function PHexV(C : LongInt) : LongInt;
Begin
  If (C >= 48) And (C <= 57) Then PHexV := C - 48
  Else If (C >= 65) And (C <= 70) Then PHexV := C - 55
  Else If (C >= 97) And (C <= 102) Then PHexV := C - 87
  Else PHexV := -1;
End;

Procedure LexPliFile(Const Path : String; FileNo : LongInt); Forward;
Procedure LexPliText(Once : Boolean); Forward;

{ fichier de %INCLUDE : a cote du source qui l'inclut, puis /I: }
Function FindInclude(Const Nm, FromDir : String) : String;
Var I, J : LongInt; Base, D, C : String;
Const Exts : Array[1..6] Of String[5] = ('', '.PLI', '.PL1', '.INC', '.CPY', '.pli');
Begin
  FindInclude := '';
  For I := 0 To Opt.IncCnt Do
  Begin
    If I = 0 Then D := FromDir Else D := Opt.IncDirs[I];
    If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then
    Begin
      If Pos('/', D) > 0 Then D := D + '/' Else D := D + '\';
    End;
    For J := 1 To 6 Do
    Begin
      Base := Nm + Exts[J];
      C := D + Base;
      If FileExists(C) Then Begin FindInclude := C; Exit; End;
      C := D + UpStr(Base);
      If FileExists(C) Then Begin FindInclude := C; Exit; End;
      C := D + LoStr(Base);
      If FileExists(C) Then Begin FindInclude := C; Exit; End;
    End;
  End;
End;

{ directive du preprocesseur (apres %) ; Col : colonne du % }
Procedure PlxDirective(Col : LongInt);
Var W, Nm, Path, Dir : String; C, Q, K : LongInt; T : TPTok; Save : TBuf;
    SPos, SLine, SLSt, SFile : LongInt;
Begin
  W := '';
  While PIsIdCh(PlxCh(0)) Do Begin W := W + UpCase(Chr(PlxCh(0))); Inc(PlxPos); End;
  If (W = 'INCLUDE') Or (W = 'XINCLUDE') Then
  Begin
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    Nm := '';
    C := PlxCh(0);
    If (C = 39) Or (C = 34) Then
    Begin
      Q := C; Inc(PlxPos);
      While (PlxPos < PlxB.Len) And (PlxCh(0) <> Q) And (PlxCh(0) <> 10) Do Begin Nm := Nm + Chr(PlxCh(0)); Inc(PlxPos); End;
      If PlxCh(0) = Q Then Inc(PlxPos);
    End
    Else
    Begin
      While PIsIdCh(PlxCh(0)) Or (PlxCh(0) = Ord('.')) Do Begin Nm := Nm + Chr(PlxCh(0)); Inc(PlxPos); End;
      { BIB(nom) }
      If PlxCh(0) = Ord('(') Then
      Begin
        Inc(PlxPos); Nm := '';
        While (PlxPos < PlxB.Len) And (PlxCh(0) <> Ord(')')) And (PlxCh(0) <> 10) Do
        Begin
          If (PlxCh(0) <> 39) And (PlxCh(0) <> 34) And (PlxCh(0) <> 32) Then Nm := Nm + Chr(PlxCh(0));
          Inc(PlxPos);
        End;
        If PlxCh(0) = Ord(')') Then Inc(PlxPos);
      End;
    End;
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    If PlxCh(0) = Ord(';') Then Inc(PlxPos);
    If Nm = '' Then Begin PlxErr(Col, 'nom de fichier attendu apr' + #138 + 's %INCLUDE'); Exit; End;
    Dir := FileDir(SrcName[PlxFile]);
    Path := FindInclude(Nm, Dir);
    If Path = '' Then Begin PlxErr(Col, 'fichier inclus introuvable : ' + Nm); Exit; End;
    If IncDepth >= MAX_INCDEPTH Then Begin PlxErr(Col, '%INCLUDE trop imbriqu' + #130 + 's'); Exit; End;
    If SrcCnt >= MAX_FILES Then Begin PlxErr(Col, 'trop de fichiers'); Exit; End;
    Inc(SrcCnt);
    SrcName[SrcCnt] := Path;
    K := SrcCnt;
    { sauvegarde de l'etat du lexeur }
    Save := PlxB; SPos := PlxPos; SLine := PlxLine; SLSt := PlxLineSt; SFile := PlxFile;
    Inc(IncDepth);
    LexPliFile(Path, K);
    Dec(IncDepth);
    PlxB := Save; PlxPos := SPos; PlxLine := SLine; PlxLineSt := SLSt; PlxFile := SFile;
    Exit;
  End;
  If W = 'REPLACE' Then
  Begin
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    Nm := '';
    While PIsIdCh(PlxCh(0)) Do Begin Nm := Nm + UpCase(Chr(PlxCh(0))); Inc(PlxPos); End;
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    W := '';
    While PIsIdCh(PlxCh(0)) Do Begin W := W + UpCase(Chr(PlxCh(0))); Inc(PlxPos); End;
    If (Nm = '') Or (W <> 'BY') Then Begin PlxErr(Col, '%REPLACE nom BY valeur attendu'); Exit; End;
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    { la valeur : un jeton (nombre, chaine, identificateur), signe admis }
    K := PTkN;
    Q := 0;
    If PlxCh(0) = Ord('-') Then Begin Q := 1; Inc(PlxPos); End;
    LexPliText(True);
    If PTkN <= K Then Begin PlxErr(Col, 'valeur attendue apr' + #138 + 's BY'); Exit; End;
    T := PTk^[PTkN - 1];
    PTkN := K;
    If Q = 1 Then
    Begin
      If (T.K = PK_NUM) Then T.S := PStrAdd('-' + PStrT(T.S))
      Else PlxErr(Col, 'valeur n' + #130 + 'gative de %REPLACE : un nombre est attendu');
    End;
    If ReplN < MAX_REPL Then
    Begin
      Inc(ReplN);
      ReplName[ReplN] := NameId(Nm);
      ReplTok[ReplN] := T;
    End;
    While (PlxCh(0) = 32) Or (PlxCh(0) = 9) Do Inc(PlxPos);
    If PlxCh(0) = Ord(';') Then Inc(PlxPos);
    Exit;
  End;
  If (W = 'PAGE') Or (W = 'SKIP') Or (W = 'PRINT') Or (W = 'NOPRINT') Or (W = 'LIST') Or (W = 'NOLIST') Or
     (W = 'PROCESS') Or (W = 'OPTION') Or (W = 'NOTE') Then
  Begin
    While (PlxPos < PlxB.Len) And (PlxCh(0) <> Ord(';')) And (PlxCh(0) <> 10) Do Inc(PlxPos);
    If PlxCh(0) = Ord(';') Then Inc(PlxPos);
    Exit;
  End;
  PlxErr(Col, 'directive du pr' + #130 + 'processeur non prise en charge : %' + W);
  While (PlxPos < PlxB.Len) And (PlxCh(0) <> Ord(';')) Do Inc(PlxPos);
  If PlxCh(0) = Ord(';') Then Inc(PlxPos);
End;

{ un jeton (ou tout le texte si Once = False) }
Procedure LexPliText(Once : Boolean);
Var C, C2, Col, St, Q, N, I, K, H : LongInt; T : TPTok; S : String; AllBin, Dot : Boolean; Tmp : TBuf;
Begin
  While PlxPos < PlxB.Len Do
  Begin
    C := PlxB.P^[PlxPos];
    If C = 10 Then
    Begin
      Inc(PlxPos); Inc(PlxLine); PlxLineSt := PlxPos;
      Continue;
    End;
    { marges : colonnes hors de /MARGINS ignorees }
    If MargL > 0 Then
    Begin
      Col := PlxCol;
      If (Col < MargL) Or ((MargR > 0) And (Col > MargR)) Then Begin Inc(PlxPos); Continue; End;
    End;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 26) Then Begin Inc(PlxPos); Continue; End;
    Col := PlxCol;
    T.Ln := PlxLine; T.Cl := (PlxFile Shl 16) Or Col; T.S := 0;
    { commentaire }
    If (C = Ord('/')) And (PlxCh(1) = Ord('*')) Then
    Begin
      Inc(PlxPos, 2);
      While (PlxPos < PlxB.Len) And Not ((PlxCh(0) = Ord('*')) And (PlxCh(1) = Ord('/'))) Do
      Begin
        If PlxCh(0) = 10 Then Begin Inc(PlxLine); PlxLineSt := PlxPos + 1; End;
        Inc(PlxPos);
      End;
      If PlxPos >= PlxB.Len Then
      Begin
        ErrorAt(T.Ln, T.Cl, 'commentaire non termin' + #130 + ' (*/ manquant)');
        Exit;
      End;
      Inc(PlxPos, 2);
      Continue;
    End;
    { identificateur }
    If PIsIdStart(C) Then
    Begin
      S := '';
      While PIsIdCh(PlxCh(0)) Do
      Begin
        If Length(S) < 100 Then S := S + UpCase(Chr(PlxCh(0)));
        Inc(PlxPos);
      End;
      T.K := PK_ID; T.S := NameId(S);
      PTokAdd(T);
      If Once Then Exit;
      Continue;
    End;
    { nombre }
    If PIsDig(C) Or ((C = Ord('.')) And PIsDig(PlxCh(1))) Then
    Begin
      St := PlxPos; AllBin := True; Dot := False;
      While PIsDig(PlxCh(0)) Do Begin If PlxCh(0) > Ord('1') Then AllBin := False; Inc(PlxPos); End;
      { constante binaire : 1011B }
      If AllBin And ((PlxCh(0) = Ord('B')) Or (PlxCh(0) = Ord('b'))) And Not PIsIdCh(PlxCh(1)) Then
      Begin
        T.K := PK_BIN; T.S := PStrAddBytes(PlxB, St, PlxPos - St);
        Inc(PlxPos);
        PTokAdd(T);
        If Once Then Exit;
        Continue;
      End;
      If PlxCh(0) = Ord('.') Then
      Begin
        Dot := True; Inc(PlxPos);
        While PIsDig(PlxCh(0)) Do Inc(PlxPos);
      End;
      If ((PlxCh(0) = Ord('E')) Or (PlxCh(0) = Ord('e'))) And
         (PIsDig(PlxCh(1)) Or (((PlxCh(1) = Ord('+')) Or (PlxCh(1) = Ord('-'))) And PIsDig(PlxCh(2)))) Then
      Begin
        Inc(PlxPos);
        If (PlxCh(0) = Ord('+')) Or (PlxCh(0) = Ord('-')) Then Inc(PlxPos);
        While PIsDig(PlxCh(0)) Do Inc(PlxPos);
      End;
      T.K := PK_NUM; T.S := PStrAddBytes(PlxB, St, PlxPos - St);
      If (PlxCh(0) = Ord('I')) Or (PlxCh(0) = Ord('i')) Then
        If Not PIsIdCh(PlxCh(1)) Then
        Begin
          PlxErr(PlxCol, 'nombres complexes (constantes imaginaires) non pris en charge');
          Inc(PlxPos);
        End;
      PTokAdd(T);
      If Once Then Exit;
      Continue;
    End;
    { chaine }
    If (C = 39) Or (C = 34) Then
    Begin
      Q := C; Inc(PlxPos);
      BufInit(Tmp);
      Repeat
        If PlxPos >= PlxB.Len Then
        Begin
          ErrorAt(T.Ln, T.Cl, 'cha' + #140 + 'ne non termin' + #130 + 'e');
          Exit;
        End;
        C2 := PlxCh(0);
        If C2 = Q Then
        Begin
          If PlxCh(1) = Q Then Begin BufB(Tmp, Q); Inc(PlxPos, 2); End
          Else Begin Inc(PlxPos); Break; End;
        End
        Else
        Begin
          If C2 = 10 Then Begin Inc(PlxLine); PlxLineSt := PlxPos + 1; End;
          If (C2 <> 10) And (C2 <> 13) Then BufB(Tmp, C2);
          Inc(PlxPos);
        End;
      Until False;
      T.K := PK_STR;
      C2 := PlxCh(0);
      If ((C2 = Ord('B')) Or (C2 = Ord('b'))) And Not PIsIdCh(PlxCh(1)) Then
      Begin
        T.K := PK_BITS; Inc(PlxPos);
        For I := 0 To Tmp.Len - 1 Do
          If (Tmp.P^[I] <> 48) And (Tmp.P^[I] <> 49) Then
          Begin
            ErrorAt(T.Ln, T.Cl, 'cha' + #140 + 'ne de bits : seuls 0 et 1 sont admis');
            Break;
          End;
      End
      Else If ((C2 = Ord('B')) Or (C2 = Ord('b'))) And ((PlxCh(1) = Ord('4')) Or (PlxCh(1) = Ord('X')) Or (PlxCh(1) = Ord('x'))) And Not PIsIdCh(PlxCh(2)) Then
      Begin
        { bits en hexadecimal }
        T.K := PK_BITS; Inc(PlxPos, 2);
        St := Tmp.Len; BufInit(PlxTmp2);
        For I := 0 To St - 1 Do
        Begin
          H := PHexV(Tmp.P^[I]);
          If H < 0 Then Begin ErrorAt(T.Ln, T.Cl, 'chiffre hexad' + #130 + 'cimal attendu'); H := 0; End;
          For K := 3 DownTo 0 Do
            If (H Shr K) And 1 = 1 Then BufB(PlxTmp2, 49) Else BufB(PlxTmp2, 48);
        End;
        Tmp := PlxTmp2;
      End
      Else If ((C2 = Ord('X')) Or (C2 = Ord('x'))) And Not PIsIdCh(PlxCh(1)) Then
      Begin
        Inc(PlxPos);
        If Odd(Tmp.Len) Then ErrorAt(T.Ln, T.Cl, 'constante X : nombre pair de chiffres hexad' + #130 + 'cimaux attendu');
        BufInit(PlxTmp2);
        I := 0;
        While I + 1 < Tmp.Len Do
        Begin
          H := PHexV(Tmp.P^[I]) * 16 + PHexV(Tmp.P^[I + 1]);
          If (PHexV(Tmp.P^[I]) < 0) Or (PHexV(Tmp.P^[I + 1]) < 0) Then
          Begin ErrorAt(T.Ln, T.Cl, 'chiffre hexad' + #130 + 'cimal attendu'); H := 32; End;
          BufB(PlxTmp2, H);
          Inc(I, 2);
        End;
        Tmp := PlxTmp2;
      End;
      If Tmp.Len > 1000 Then
      Begin
        ErrorAt(T.Ln, T.Cl, 'cha' + #140 + 'ne trop longue (1000 caract' + #138 + 'res au plus)');
        Tmp.Len := 1000;
      End;
      T.S := PStrAddBytes(Tmp, 0, Tmp.Len);
      PTokAdd(T);
      If Once Then Exit;
      Continue;
    End;
    { operateurs }
    C2 := PlxCh(1);
    Inc(PlxPos);
    { signe "non" : 170 (page 850), 172 (Latin-1), C2 AC (UTF-8), ^ ~ \ }
    If (C = 194) And (C2 = 172) Then Begin C := 172; Inc(PlxPos); C2 := PlxCh(0); End;
    If (C = 170) Or (C = 172) Or (C = Ord('^')) Or (C = Ord('~')) Or (C = Ord('\')) Then
    Begin
      If C2 = Ord('=') Then Begin T.K := PK_NE; Inc(PlxPos); End
      Else If C2 = Ord('<') Then Begin T.K := PK_NLT; Inc(PlxPos); End
      Else If C2 = Ord('>') Then Begin T.K := PK_NGT; Inc(PlxPos); End
      Else T.K := PK_NOT;
      PTokAdd(T);
      If Once Then Exit;
      Continue;
    End;
    Case Chr(C) Of
      ';' : T.K := PK_SEMI;
      ',' : T.K := PK_COMMA;
      '(' : T.K := PK_LP;
      ')' : T.K := PK_RP;
      ':' : T.K := PK_COLON;
      '.' : T.K := PK_DOT;
      '%' : Begin PlxDirective(Col); If Once Then Exit; Continue; End;
      '+' : If C2 = Ord('=') Then Begin T.K := PK_PLUSEQ; Inc(PlxPos); End Else T.K := PK_PLUS;
      '-' : If C2 = Ord('>') Then Begin T.K := PK_ARROW; Inc(PlxPos); End
            Else If C2 = Ord('=') Then Begin T.K := PK_MINUSEQ; Inc(PlxPos); End
            Else T.K := PK_MINUS;
      '*' : If C2 = Ord('*') Then Begin T.K := PK_POW; Inc(PlxPos); End
            Else If C2 = Ord('=') Then Begin T.K := PK_STAREQ; Inc(PlxPos); End
            Else T.K := PK_STAR;
      '/' : If C2 = Ord('=') Then Begin T.K := PK_SLASHEQ; Inc(PlxPos); End Else T.K := PK_SLASH;
      '=' : T.K := PK_EQ;
      '<' : If C2 = Ord('=') Then Begin T.K := PK_LE; Inc(PlxPos); End
            Else If C2 = Ord('>') Then Begin T.K := PK_NE; Inc(PlxPos); End
            Else T.K := PK_LT;
      '>' : If C2 = Ord('=') Then Begin T.K := PK_GE; Inc(PlxPos); End Else T.K := PK_GT;
      '&' : T.K := PK_AND;
      '|', '!' :
        If (C2 = Ord('|')) Or (C2 = Ord('!')) Then
        Begin
          Inc(PlxPos);
          If PlxCh(0) = Ord('=') Then Begin T.K := PK_CATEQ; Inc(PlxPos); End Else T.K := PK_CAT;
        End
        Else T.K := PK_OR;
    Else
      PlxErr(Col, 'caract' + #138 + 're inattendu : ' + Chr(C) + ' (' + IStr(C) + ')');
      Continue;
    End;
    PTokAdd(T);
    If Once Then Exit;
  End;
End;

Procedure LexPliFile(Const Path : String; FileNo : LongInt);
Var N, I : LongInt;
Begin
  BufInit(PlxB);
  If Not LoadFile(Path, PlxB) Then
  Begin
    ErrorNoPos('impossible de lire le fichier ' + Path);
    Exit;
  End;
  N := 1;
  For I := 0 To PlxB.Len - 1 Do If PlxB.P^[I] = 10 Then Inc(N);
  SrcLines[FileNo] := N;
  PlxPos := 0; PlxLine := 1; PlxLineSt := 0; PlxFile := FileNo;
  LexPliText(False);
  PrgLine(N);
End;

{ ==================================================================== }
{ Partie P2 - PL/I : noeuds, symboles, blocs, analyse syntaxique       }
{ ==================================================================== }
{ L'analyse produit un arbre : chaque procedure ou bloc BEGIN est un   }
{ bloc (TPBlk) qui porte ses declarations (TPSym) et la liste de ses   }
{ instructions (noeuds). Les declarations s'appliquent a tout le bloc  }
{ (PL/I permet DECLARE apres l'usage) : elles sont rangees pendant     }
{ l'analyse, les attributs par defaut et les structures sont completes }
{ a la fin du bloc. Les mots-cles du PL/I ne sont pas reserves : une   }
{ instruction qui commence par une reference suivie de = (ou de ,) est }
{ une affectation.                                                     }
{ ==================================================================== }

Const
  { noeuds : expressions }
  NK_NUM = 1; NK_STR = 2; NK_REF = 3; NK_PART = 4; NK_UN = 5; NK_BIN = 6;
  NK_REPDO = 7; NK_DOSPEC = 8; NK_INIT = 9; NK_FMT = 10; NK_OPT = 11;
  NK_EDIT = 12; NK_OPEN = 13; NK_WHEN = 14; NK_LABEL = 15; NK_ALLOC = 16;
  NK_STAR = 17; NK_COND = 18; NK_BOUND = 19;
  { noeuds : instructions }
  NS_ASSIGN = 40; NS_IF = 41; NS_DO = 42; NS_SELECT = 43; NS_GOTO = 44;
  NS_CALL = 45; NS_RETURN = 46; NS_STOP = 47; NS_LEAVE = 48; NS_ITERATE = 49;
  NS_PUT = 50; NS_GET = 51; NS_DISPLAY = 52; NS_OPEN = 53; NS_CLOSE = 54;
  NS_READ = 55; NS_WRITE = 56; NS_ON = 57; NS_SIGNAL = 58; NS_REVERT = 59;
  NS_ALLOC = 60; NS_FREE = 61; NS_NULL = 62; NS_BEGIN = 63; NS_PROC = 64;
  NS_FORMAT = 65; NS_DELAY = 66;

  { genres de symboles }
  SY_VAR = 1; SY_PROC = 2; SY_LABEL = 3; SY_FILE = 4; SY_BUILTIN = 5;
  SY_COND = 6; SY_ENTRY = 7; SY_FORMAT = 8;

  { types de base }
  TB_NONE = 0; TB_FIXBIN = 1; TB_FIXDEC = 2; TB_FLOAT = 3; TB_CHAR = 4;
  TB_BIT = 5; TB_PTR = 6; TB_STRUCT = 7; TB_PIC = 8; TB_LABEL = 9;
  TB_FILE = 10; TB_ENTRY = 11; TB_AREA = 12;

  { classes de memoire }
  ST_AUTO = 1; ST_STATIC = 2; ST_BASED = 3; ST_PARAM = 4; ST_CTL = 5;
  ST_MEMBER = 6;

  { blocs }
  BK_FILE = 0; BK_PROC = 1; BK_BEGIN = 2;

  { DO }
  DO_SIMPLE = 1; DO_WHILE = 2; DO_ITER = 3; DO_FOREVER = 4;

  { attributs de fichier }
  FA_STREAM = 1; FA_RECORD = 2; FA_INPUT = 4; FA_OUTPUT = 8; FA_UPDATE = 16;
  FA_PRINT = 32; FA_KEYED = 64;

  MAXDIM = 8;
  MAXPARM = 32;

Type
  PPSym = ^TPSym;
  PPBlk = ^TPBlk;

  TPSym = Record
    Name : LongInt;
    Kind : LongInt;
    Blk : PPBlk;
    Next : PPSym;          { suivant dans le bloc }
    HNext : PPSym;         { chaine de hachage des noms }
    Ln, Cl : LongInt;
    Idx : LongInt;         { numero (nom Modula-2 V<idx>) }
    { attributs bruts (declaration) }
    AFixed, AFloat, ABin, ADec, AChar, ABit, AVary, APtr, ALabel, AEntry,
    AFile, ABuiltin, AStatic, AAuto, ABased, ACtl, AExt, AIntl, ACond, AFmt,
    AArea, AParmAttr, AComplex, ANonVary, AValue : Boolean;
    AP, AQ, ALen : LongInt;     { -1 : non donne ; ALen -2 : * }
    APic : LongInt;             { chaine de l'image ou -1 }
    ADimNode : LongInt;         { liste des bornes (noeuds NK_BOUND) }
    ABasedNode : LongInt;       { reference du pointeur de BASED(p) }
    ADefNode, APosNode : LongInt;  { DEFINED ref, POSITION(n) }
    AInitNode : LongInt;        { liste INITIAL }
    ALikeNode : LongInt;        { LIKE ref }
    AFileAttr : LongInt;
    AEntryRet : PPSym;          { RETURNS d'une declaration ENTRY }
    Level : LongInt;
    { attributs complets }
    Base : LongInt;
    P, Q : LongInt;
    SLen : LongInt;             { longueur de chaine (-2 : *) }
    Vary : Boolean;
    NDim : LongInt;
    DLo, DHi : Array[1..MAXDIM] Of LongInt;
    DStar : Boolean;
    Store : LongInt;
    Parent, Child, LastChild, Sib : PPSym;
    Proc : PPBlk;               { SY_PROC : bloc de la procedure }
    ParamNo : LongInt;
    Implicit, Done, Used : Boolean;
    TypeName : LongInt;         { type Modula-2 nomme de l'element (chaine) }
    ArrType : LongInt;          { type Modula-2 du tableau entier }
    PtrType : LongInt;          { type pointeur (BASED) }
    Global : Boolean;           { range au niveau du module }
    FileId, CondId : LongInt;
    PicPool, PicLen, PicP, PicQ : LongInt;
    LblStmt : LongInt;          { SY_LABEL : instruction etiquetee }
    LblList : LongInt;          { liste qui la contient }
    LblCode : LongInt;
    LblSeg : LongInt;
  End;

  TPBlk = Record
    Kind : LongInt;
    Parent : PPBlk;
    Owner : PPBlk;             { procedure qui contient le bloc }
    Depth : LongInt;
    Syms, LastSym : PPSym;
    ProcSym : PPSym;
    ParN : LongInt;
    ParName : Array[1..MAXPARM] Of LongInt;
    ParSym : Array[1..MAXPARM] Of PPSym;
    Ret : PPSym;               { RETURNS (pseudo-symbole) ou Nil }
    Recursive, IsMain, MarkRec : Boolean;
    Body : LongInt;
    Idx : LongInt;
    Ln, Cl : LongInt;
    FirstSub, NextSub : PPBlk; { procedures internes }
    HasOn, UsesStr, HasJump, InCycle : Boolean;
    NodeIdx : LongInt;
  End;

  TPNode = Record
    K, Op : LongInt;
    A, B, C, D, E, F, G : LongInt;
    Nx : LongInt;
    Ln, Cl : LongInt;
    S : LongInt;
    Lb : LongInt;
    Blk : PPBlk;
    Par : Boolean;
  End;
  TPNodeArr = Array[0..$1FFFFF] Of TPNode;
  PPNodeArr = ^TPNodeArr;
  TPSymPtrArr = Array[0..$1FFFFF] Of PPSym;
  PPSymPtrArr = ^TPSymPtrArr;
  TPBlkPtrArr = Array[0..$1FFFFF] Of PPBlk;
  PPBlkPtrArr = ^TPBlkPtrArr;

Const
  PHASH = 1024;

Var
  PN : PPNodeArr;
  PNCnt, PNCap : LongInt;
  { PNTmp : resultat d'une fonction d'analyse range ensuite dans PN^[N].x.
    Ecrire PN^[N].A := ParseExpr directement est faux : OS2PC calcule
    l'adresse de PN^[N] AVANT d'appeler ParseExpr, et ParseExpr peut
    agrandir (deplacer) PN ; on ecrirait alors dans l'ancien bloc libere
    (Free Pascal evalue le membre de droite d'abord, d'ou une difference
    entre les deux compilateurs : corps de DO perdus). }
  PNTmp : LongInt;
  PSyms : PPSymPtrArr;
  PSymCnt, PSymCap : LongInt;
  PBlks : PPBlkPtrArr;
  PBlkCnt, PBlkCap : LongInt;
  PHashTab : Array[0..PHASH - 1] Of PPSym;
  FileBlk : PPBlk;              { pseudo-bloc : procedures externes }
  CurBlk : PPBlk;
  PT : LongInt;                 { jeton courant }
  ProcCnt : LongInt;
  MainBlk : PPBlk;
  StmtCnt : LongInt;

{ ---------------- noeuds ---------------- }

Function StrToReal(Const S : String) : Double;
Var D : Double;
Begin
  If Not StrToDbl(S, D) Then D := 0;
  StrToReal := D;
End;

Function NewNode(K : LongInt) : LongInt;
Begin
  If PNCnt + 1 >= PNCap Then Grow(Pointer(PN), PNCap, PNCnt + 2, SizeOf(TPNode));
  FillChar(PN^[PNCnt], SizeOf(TPNode), 0);
  PN^[PNCnt].K := K;
  If PT < PTkN Then
  Begin
    PN^[PNCnt].Ln := PTk^[PT].Ln; PN^[PNCnt].Cl := PTk^[PT].Cl;
  End
  Else If PTkN > 0 Then
  Begin
    PN^[PNCnt].Ln := PTk^[PTkN - 1].Ln; PN^[PNCnt].Cl := PTk^[PTkN - 1].Cl;
  End;
  PN^[PNCnt].Blk := CurBlk;
  NewNode := PNCnt;
  Inc(PNCnt);
End;

{ ajoute N a la fin de la liste dont la tete est H }
Procedure ListAdd(Var H, T : LongInt; N : LongInt);
Begin
  If N = 0 Then Exit;
  If H = 0 Then H := N Else PN^[T].Nx := N;
  T := N;
  While PN^[T].Nx <> 0 Do T := PN^[T].Nx;
End;

Function ListLen(H : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While H <> 0 Do Begin Inc(N); H := PN^[H].Nx; End;
  ListLen := N;
End;

Procedure NErr(N : LongInt; Const Msg : String);
Begin
  ErrorAt(PN^[N].Ln, PN^[N].Cl, Msg);
End;

Procedure NWarn(N : LongInt; Const Msg : String);
Begin
  WarnAt(PN^[N].Ln, PN^[N].Cl, Msg);
End;

{ ---------------- symboles et blocs ---------------- }

Function NewBlk(Kind : LongInt; Parent : PPBlk) : PPBlk;
Var B : PPBlk;
Begin
  New(B);
  FillChar(B^, SizeOf(TPBlk), 0);
  B^.Kind := Kind;
  B^.Parent := Parent;
  If Parent <> Nil Then B^.Depth := Parent^.Depth + 1;
  If Kind = BK_PROC Then B^.Owner := B
  Else If Parent <> Nil Then B^.Owner := Parent^.Owner;
  If PBlkCnt + 1 >= PBlkCap Then Grow(Pointer(PBlks), PBlkCap, PBlkCnt + 2, SizeOf(Pointer));
  PBlks^[PBlkCnt] := B;
  B^.Idx := PBlkCnt;
  Inc(PBlkCnt);
  NewBlk := B;
End;

Function NewSym(Name : LongInt; Kind : LongInt; B : PPBlk) : PPSym;
Var S : PPSym; H : LongInt;
Begin
  New(S);
  FillChar(S^, SizeOf(TPSym), 0);
  S^.Name := Name; S^.Kind := Kind; S^.Blk := B;
  S^.AP := -1; S^.AQ := -1; S^.ALen := -1; S^.APic := -1;
  S^.TypeName := -1; S^.ArrType := -1; S^.PtrType := -1;
  If PSymCnt + 1 >= PSymCap Then Grow(Pointer(PSyms), PSymCap, PSymCnt + 2, SizeOf(Pointer));
  PSyms^[PSymCnt] := S;
  S^.Idx := PSymCnt + 1;
  Inc(PSymCnt);
  If B <> Nil Then
  Begin
    If B^.Syms = Nil Then B^.Syms := S Else B^.LastSym^.Next := S;
    B^.LastSym := S;
  End;
  H := Name And (PHASH - 1);
  S^.HNext := PHashTab[H];
  PHashTab[H] := S;
  NewSym := S;
End;

Function SymInBlk(B : PPBlk; Name : LongInt) : PPSym;
Var S : PPSym;
Begin
  S := PHashTab[Name And (PHASH - 1)];
  While S <> Nil Do
  Begin
    If (S^.Name = Name) And (S^.Blk = B) And (S^.Parent = Nil) Then Begin SymInBlk := S; Exit; End;
    S := S^.HNext;
  End;
  SymInBlk := Nil;
End;

Function IsAncestor(A, B : PPBlk) : Boolean;   { A contient B (ou A = B) }
Begin
  While (B <> Nil) And (B <> A) Do B := B^.Parent;
  IsAncestor := B = A;
End;

{ ---------------- curseur ---------------- }

Function TKk(I : LongInt) : LongInt;
Begin
  If PT + I < PTkN Then TKk := PTk^[PT + I].K Else TKk := PK_EOF;
End;

Function TKs(I : LongInt) : LongInt;
Begin
  If PT + I < PTkN Then TKs := PTk^[PT + I].S Else TKs := 0;
End;

Function TKc : LongInt;
Begin
  TKc := TKk(0);
End;

Procedure NextT;
Begin
  If PT < PTkN Then Inc(PT);
End;

Procedure PErr(Const Msg : String);
Begin
  If PT < PTkN Then ErrorAt(PTk^[PT].Ln, PTk^[PT].Cl, Msg)
  Else If PTkN > 0 Then ErrorAt(PTk^[PTkN - 1].Ln, PTk^[PTkN - 1].Cl, Msg)
  Else ErrorNoPos(Msg);
End;

Procedure PWarn(Const Msg : String);
Begin
  If PT < PTkN Then WarnAt(PTk^[PT].Ln, PTk^[PT].Cl, Msg);
End;

Function TokDesc : String;
Begin
  If TKc = PK_ID Then TokDesc := '''' + NameOf(TKs(0)) + ''''
  Else If TKc = PK_NUM Then TokDesc := PStrT(TKs(0))
  Else If TKc = PK_STR Then TokDesc := 'une cha' + #140 + 'ne'
  Else TokDesc := '''' + PKName(TKc) + '''';
End;

Function IsW(Const W : String) : Boolean;
Begin
  IsW := (TKc = PK_ID) And (NameOf(TKs(0)) = W);
End;

Function IsWAt(I : LongInt; Const W : String) : Boolean;
Begin
  IsWAt := (TKk(I) = PK_ID) And (NameOf(TKs(I)) = W);
End;

Function AcceptK(K : LongInt) : Boolean;
Begin
  If TKc = K Then Begin NextT; AcceptK := True; End Else AcceptK := False;
End;

Function AcceptW(Const W : String) : Boolean;
Begin
  If IsW(W) Then Begin NextT; AcceptW := True; End Else AcceptW := False;
End;

Procedure ExpectK(K : LongInt);
Begin
  If TKc = K Then NextT
  Else PErr('''' + PKName(K) + ''' attendu au lieu de ' + TokDesc);
End;

Function ExpectIdent : LongInt;
Begin
  If TKc = PK_ID Then Begin ExpectIdent := TKs(0); NextT; End
  Else Begin PErr('identificateur attendu au lieu de ' + TokDesc); ExpectIdent := 0; End;
End;

{ saute jusqu'au ; (inclus) }
Procedure SkipStmt;
Var D : LongInt;
Begin
  D := 0;
  While TKc <> PK_EOF Do
  Begin
    If TKc = PK_LP Then Inc(D)
    Else If TKc = PK_RP Then Dec(D)
    Else If (TKc = PK_SEMI) And (D <= 0) Then Begin NextT; Exit; End;
    NextT;
  End;
End;

Procedure ExpectSemi;
Begin
  If TKc = PK_SEMI Then NextT
  Else
  Begin
    PErr(''';'' attendu au lieu de ' + TokDesc);
    SkipStmt;
  End;
End;

{ saute un groupe entre parentheses (le jeton courant est '(') }
Procedure SkipParens;
Var D : LongInt;
Begin
  D := 0;
  Repeat
    If TKc = PK_LP Then Inc(D) Else If TKc = PK_RP Then Dec(D);
    If TKc = PK_EOF Then Exit;
    NextT;
  Until D <= 0;
End;

{ ---------------- expressions ---------------- }

Function ParseExpr : LongInt; Forward;
Function ParseRef : LongInt; Forward;

Function ParseArgList : LongInt;   { apres '(' : liste jusqu'a ')' }
Var H, T, E : LongInt;
Begin
  H := 0; T := 0;
  If TKc = PK_RP Then Begin NextT; ParseArgList := 0; Exit; End;
  Repeat
    If (TKc = PK_STAR) And ((TKk(1) = PK_COMMA) Or (TKk(1) = PK_RP)) Then
    Begin
      E := NewNode(NK_STAR); NextT;
    End
    Else E := ParseExpr;
    ListAdd(H, T, E);
  Until Not AcceptK(PK_COMMA);
  ExpectK(PK_RP);
  ParseArgList := H;
End;

Function ParseRef : LongInt;
Var R, P, H, T, L : LongInt;
Begin
  R := NewNode(NK_REF);
  H := 0; T := 0;
  Repeat
    P := NewNode(NK_PART);
    PN^[P].S := ExpectIdent;
    PN^[P].A := 0; PN^[P].Op := 0;
    If TKc = PK_LP Then
    Begin
      NextT;
      PN^[P].Op := 1;
      Begin PNTmp := ParseArgList; PN^[P].A := PNTmp; End;
    End;
    ListAdd(H, T, P);
  Until Not ((TKc = PK_DOT) And (TKk(1) = PK_ID) And AcceptK(PK_DOT));
  PN^[R].A := H;
  { qualification par pointeur : P -> X }
  If TKc = PK_ARROW Then
  Begin
    NextT;
    L := ParseRef;
    PN^[L].B := R;      { L est qualifiee par le pointeur R }
    ParseRef := L;
    Exit;
  End;
  ParseRef := R;
End;

Function NumNode : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_NUM);
  PN^[N].S := TKs(0);
  If TKc = PK_BIN Then PN^[N].Op := 3 Else PN^[N].Op := 1;
  NextT;
  NumNode := N;
End;

Function ParsePrimary : LongInt;
Var N, E, R : LongInt;
Begin
  Case TKc Of
    PK_NUM, PK_BIN : ParsePrimary := NumNode;
    PK_STR, PK_BITS :
      Begin
        N := NewNode(NK_STR);
        PN^[N].S := TKs(0);
        If TKc = PK_BITS Then PN^[N].Op := 1;
        NextT;
        ParsePrimary := N;
      End;
    PK_LP :
      Begin
        { (n)'chaine' : facteur de repetition }
        If (TKk(1) = PK_NUM) And (TKk(2) = PK_RP) And ((TKk(3) = PK_STR) Or (TKk(3) = PK_BITS)) Then
        Begin
          R := NewNode(NK_STR);
          NextT;
          PN^[R].D := Trunc(StrToReal(PStrT(TKs(0))));
          NextT; NextT;
          PN^[R].S := TKs(0);
          If TKc = PK_BITS Then PN^[R].Op := 1;
          PN^[R].C := 1;   { repetition }
          NextT;
          ParsePrimary := R;
          Exit;
        End;
        NextT;
        E := ParseExpr;
        ExpectK(PK_RP);
        PN^[E].Par := True;
        ParsePrimary := E;
      End;
    PK_ID : ParsePrimary := ParseRef;
  Else
    PErr('expression attendue au lieu de ' + TokDesc);
    N := NewNode(NK_NUM);
    PN^[N].S := PStrAdd('0'); PN^[N].Op := 1;
    If (TKc <> PK_SEMI) And (TKc <> PK_EOF) And (TKc <> PK_RP) Then NextT;
    ParsePrimary := N;
  End;
End;

Function ParseUnary : LongInt; Forward;

Function ParsePow : LongInt;
Var L, N : LongInt;
Begin
  L := ParsePrimary;
  If TKc = PK_POW Then
  Begin
    N := NewNode(NK_BIN);
    PN^[N].Op := PK_POW;
    NextT;
    PN^[N].A := L;
    Begin PNTmp := ParseUnary; PN^[N].B := PNTmp; End;
    L := N;
  End;
  ParsePow := L;
End;

Function ParseUnary : LongInt;
Var N : LongInt;
Begin
  If (TKc = PK_MINUS) Or (TKc = PK_PLUS) Or (TKc = PK_NOT) Then
  Begin
    N := NewNode(NK_UN);
    PN^[N].Op := TKc;
    NextT;
    Begin PNTmp := ParseUnary; PN^[N].A := PNTmp; End;
    ParseUnary := N;
  End
  Else ParseUnary := ParsePow;
End;

Function MkBin(Op, L, R, At : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_BIN);
  PN^[N].Op := Op; PN^[N].A := L; PN^[N].B := R;
  PN^[N].Ln := PN^[At].Ln; PN^[N].Cl := PN^[At].Cl;
  MkBin := N;
End;

Function ParseMul : LongInt;
Var L, Op : LongInt;
Begin
  L := ParseUnary;
  While (TKc = PK_STAR) Or (TKc = PK_SLASH) Do
  Begin
    Op := TKc; NextT;
    L := MkBin(Op, L, ParseUnary, L);
  End;
  ParseMul := L;
End;

Function ParseAdd : LongInt;
Var L, Op : LongInt;
Begin
  L := ParseMul;
  While (TKc = PK_PLUS) Or (TKc = PK_MINUS) Do
  Begin
    Op := TKc; NextT;
    L := MkBin(Op, L, ParseMul, L);
  End;
  ParseAdd := L;
End;

Function ParseCat : LongInt;
Var L : LongInt;
Begin
  L := ParseAdd;
  While TKc = PK_CAT Do
  Begin
    NextT;
    L := MkBin(PK_CAT, L, ParseAdd, L);
  End;
  ParseCat := L;
End;

Function ParseCmp : LongInt;
Var L, Op : LongInt;
Begin
  L := ParseCat;
  While TKc In [PK_EQ, PK_NE, PK_LT, PK_GT, PK_LE, PK_GE, PK_NLT, PK_NGT] Do
  Begin
    Op := TKc; NextT;
    L := MkBin(Op, L, ParseCat, L);
  End;
  ParseCmp := L;
End;

Function ParseAndE : LongInt;
Var L : LongInt;
Begin
  L := ParseCmp;
  While TKc = PK_AND Do
  Begin
    NextT;
    L := MkBin(PK_AND, L, ParseCmp, L);
  End;
  ParseAndE := L;
End;

Function ParseExpr : LongInt;
Var L : LongInt;
Begin
  L := ParseAndE;
  While TKc = PK_OR Do
  Begin
    NextT;
    L := MkBin(PK_OR, L, ParseAndE, L);
  End;
  ParseExpr := L;
End;

{ ---------------- declarations ---------------- }

Procedure ParseAttrs(S0, S1 : LongInt); Forward;

{ bornes : '(' b [, b] ')' -> liste NK_BOUND (A bas, B haut ; Op 1 : *) }
Function ParseBounds : LongInt;
Var H, T, N : LongInt;
Begin
  H := 0; T := 0;
  ExpectK(PK_LP);
  Repeat
    N := NewNode(NK_BOUND);
    If (TKc = PK_STAR) And ((TKk(1) = PK_COMMA) Or (TKk(1) = PK_RP)) Then
    Begin
      NextT; PN^[N].Op := 1;
    End
    Else
    Begin
      Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
      If AcceptK(PK_COLON) Then
      Begin
        PN^[N].A := PN^[N].B;
        If (TKc = PK_STAR) Then Begin NextT; PN^[N].Op := 1; PN^[N].B := 0; End
        Else Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
      End;
    End;
    ListAdd(H, T, N);
  Until Not AcceptK(PK_COMMA);
  ExpectK(PK_RP);
  ParseBounds := H;
End;

Function SymAt(I : LongInt) : PPSym;
Begin
  SymAt := PSyms^[I];
End;

{ facteur de declaration : [niveau] nom [bornes] | [niveau] ( facteurs ) ;
  rend la plage des symboles crees [S0..S1] (indices dans PSyms) }
Procedure ParseDclFactor(Var S0, S1 : LongInt; Lev : LongInt);
Var S : PPSym; Nm, A0, A1, B0, B1, I, Dims : LongInt;
Begin
  If (TKc = PK_NUM) And (Lev = 0) Then
  Begin
    Lev := Trunc(StrToReal(PStrT(TKs(0))));
    If Lev < 1 Then Lev := 1;
    NextT;
  End;
  S0 := PSymCnt; S1 := PSymCnt - 1;
  If TKc = PK_LP Then
  Begin
    NextT;
    Repeat
      ParseDclFactor(A0, A1, Lev);
      ParseAttrs(A0, A1);
      If A1 >= A0 Then S1 := A1;
    Until Not AcceptK(PK_COMMA);
    ExpectK(PK_RP);
    { bornes apres un facteur : pour tous }
    If TKc = PK_LP Then
    Begin
      Dims := ParseBounds;
      For I := S0 To S1 Do
        If SymAt(I)^.ADimNode = 0 Then SymAt(I)^.ADimNode := Dims;
    End;
    Exit;
  End;
  Nm := ExpectIdent;
  If Nm = 0 Then Exit;
  If (Lev <= 1) And (SymInBlk(CurBlk, Nm) <> Nil) Then
  Begin
    S := SymInBlk(CurBlk, Nm);
    If (S^.Kind = SY_VAR) And (S^.ParamNo > 0) And Not S^.Done Then
    Begin
      { parametre deja annonce par PROCEDURE : on complete }
    End
    Else
      PErr('''' + NameOf(Nm) + ''' est d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' dans ce bloc');
  End;
  S := NewSym(Nm, SY_VAR, CurBlk);
  S^.Ln := PTk^[PT - 1].Ln; S^.Cl := PTk^[PT - 1].Cl;
  S^.Level := Lev;
  If TKc = PK_LP Then S^.ADimNode := ParseBounds;
  S0 := PSymCnt - 1; S1 := PSymCnt - 1;
End;

Procedure SetAll(S0, S1 : LongInt; What : LongInt);
Var I : LongInt; S : PPSym;
Begin
  For I := S0 To S1 Do
  Begin
    S := SymAt(I);
    Case What Of
      1 : S^.AFixed := True;
      2 : S^.AFloat := True;
      3 : S^.ABin := True;
      4 : S^.ADec := True;
      5 : S^.AChar := True;
      6 : S^.ABit := True;
      7 : S^.AVary := True;
      8 : S^.APtr := True;
      9 : S^.ALabel := True;
      10 : S^.AEntry := True;
      11 : S^.AFile := True;
      12 : S^.ABuiltin := True;
      13 : S^.AStatic := True;
      14 : S^.AAuto := True;
      15 : S^.ABased := True;
      16 : S^.ACtl := True;
      17 : S^.AExt := True;
      18 : S^.AIntl := True;
      19 : S^.ACond := True;
      20 : S^.AFmt := True;
      21 : S^.AArea := True;
      22 : S^.AComplex := True;
      23 : S^.ANonVary := True;
    End;
  End;
End;

{ precision : (p [, q]) apres FIXED, FLOAT, BINARY, DECIMAL }
Procedure ParsePrec(S0, S1 : LongInt);
Var P, Q, I : LongInt; E : LongInt;
Begin
  If TKc <> PK_LP Then Exit;
  NextT;
  P := -1; Q := -1;
  If TKc = PK_NUM Then Begin P := Trunc(StrToReal(PStrT(TKs(0)))); NextT; End
  Else Begin E := ParseExpr; P := 15; PErr('pr' + #130 + 'cision constante attendue'); End;
  If AcceptK(PK_COMMA) Then
  Begin
    If AcceptK(PK_MINUS) Then
    Begin
      If TKc = PK_NUM Then Begin Q := -Trunc(StrToReal(PStrT(TKs(0)))); NextT; End;
    End
    Else If AcceptK(PK_PLUS) Then
    Begin
      If TKc = PK_NUM Then Begin Q := Trunc(StrToReal(PStrT(TKs(0)))); NextT; End;
    End
    Else If TKc = PK_NUM Then Begin Q := Trunc(StrToReal(PStrT(TKs(0)))); NextT; End
    Else PErr('facteur d''' + #130 + 'chelle constant attendu');
  End;
  ExpectK(PK_RP);
  For I := S0 To S1 Do
  Begin
    SymAt(I)^.AP := P;
    If Q <> -1 Then SymAt(I)^.AQ := Q;
  End;
End;

Function ParseInitList : LongInt;
Var H, T, N : LongInt;
Begin
  H := 0; T := 0;
  ExpectK(PK_LP);
  If TKc = PK_RP Then Begin NextT; ParseInitList := 0; Exit; End;
  Repeat
    N := NewNode(NK_INIT);
    { facteur d'iteration : (n) ou (*) }
    If (TKc = PK_LP) And (((TKk(1) = PK_STAR) And (TKk(2) = PK_RP)) Or
       ((TKk(1) = PK_NUM) And (TKk(2) = PK_RP))) And (TKk(3) <> PK_SEMI) And (TKk(3) <> PK_COMMA) And (TKk(3) <> PK_RP) Then
    Begin
      NextT;
      If TKc = PK_STAR Then Begin PN^[N].Op := 2; NextT; End
      Else Begin PN^[N].Op := 1; Begin PNTmp := NumNode; PN^[N].A := PNTmp; End; End;
      ExpectK(PK_RP);
      If (TKc = PK_LP) Then
      Begin
        { groupe ou expression parenthesee }
        Begin PNTmp := ParseInitList; PN^[N].C := PNTmp; End;
        PN^[N].D := 1;
      End
      Else If TKc = PK_STAR Then Begin NextT; PN^[N].D := 2; End
      Else Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
    End
    Else If (TKc = PK_STAR) And ((TKk(1) = PK_COMMA) Or (TKk(1) = PK_RP)) Then
    Begin
      NextT; PN^[N].D := 2;    { * : pas de valeur }
    End
    Else Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
    ListAdd(H, T, N);
  Until Not AcceptK(PK_COMMA);
  ExpectK(PK_RP);
  ParseInitList := H;
End;

{ RETURNS(attributs) : pseudo-symbole }
Function ParseReturns : PPSym;
Var S : PPSym; Save : PPBlk; K : LongInt;
Begin
  ExpectK(PK_LP);
  S := NewSym(0, SY_VAR, Nil);
  K := PSymCnt - 1;
  ParseAttrs(K, K);
  ExpectK(PK_RP);
  ParseReturns := S;
End;

Procedure ParseAttrs(S0, S1 : LongInt);
Var W : String; I, N, Lst : LongInt; S : PPSym; R : PPSym;
Begin
  While TKc = PK_ID Do
  Begin
    W := NameOf(TKs(0));
    If (W = 'FIXED') Then Begin NextT; SetAll(S0, S1, 1); ParsePrec(S0, S1); End
    Else If (W = 'FLOAT') Then Begin NextT; SetAll(S0, S1, 2); ParsePrec(S0, S1); End
    Else If (W = 'BINARY') Or (W = 'BIN') Then Begin NextT; SetAll(S0, S1, 3); ParsePrec(S0, S1); End
    Else If (W = 'DECIMAL') Or (W = 'DEC') Then Begin NextT; SetAll(S0, S1, 4); ParsePrec(S0, S1); End
    Else If (W = 'PRECISION') Or (W = 'PREC') Then Begin NextT; ParsePrec(S0, S1); End
    Else If (W = 'REAL') Or (W = 'SIGNED') Or (W = 'UNSIGNED') Or (W = 'ALIGNED') Or (W = 'UNALIGNED') Or
            (W = 'CONNECTED') Or (W = 'CONN') Or (W = 'NONCONNECTED') Or (W = 'BYADDR') Or (W = 'BYVALUE') Or
            (W = 'ASSIGNABLE') Or (W = 'NONASSIGNABLE') Or (W = 'ABNORMAL') Or (W = 'NORMAL') Or
            (W = 'IRREDUCIBLE') Or (W = 'REDUCIBLE') Or (W = 'VARIABLE') Or (W = 'BUFFERED') Or
            (W = 'UNBUFFERED') Or (W = 'SEQUENTIAL') Or (W = 'SEQL') Or (W = 'NONVAR') Or (W = 'LIMITED') Or
            (W = 'OPTIONAL') Or (W = 'INOUT') Or (W = 'OUTONLY') Or (W = 'INONLY') Or (W = 'NATIVE') Then
    Begin
      NextT;
      If (W = 'NONVAR') Then SetAll(S0, S1, 23);
    End
    Else If (W = 'NONVARYING') Then Begin NextT; SetAll(S0, S1, 23); End
    Else If (W = 'COMPLEX') Or (W = 'CPLX') Then Begin NextT; SetAll(S0, S1, 22); End
    Else If (W = 'CHARACTER') Or (W = 'CHAR') Or (W = 'BIT') Or (W = 'GRAPHIC') Or (W = 'WIDECHAR') Or (W = 'WCHAR') Then
    Begin
      NextT;
      If (W = 'BIT') Then SetAll(S0, S1, 6) Else SetAll(S0, S1, 5);
      If (W = 'GRAPHIC') Or (W = 'WIDECHAR') Or (W = 'WCHAR') Then
        PWarn(W + ' trait' + #130 + ' comme CHARACTER');
      If TKc = PK_LP Then
      Begin
        NextT;
        If TKc = PK_STAR Then Begin N := -2; NextT; End
        Else If TKc = PK_NUM Then Begin N := Trunc(StrToReal(PStrT(TKs(0)))); NextT; End
        Else
        Begin
          { longueur donnee par une expression constante (%REPLACE...) }
          Lst := ParseExpr;
          N := 1;
          PErr('longueur constante attendue');
        End;
        ExpectK(PK_RP);
        For I := S0 To S1 Do SymAt(I)^.ALen := N;
      End;
    End
    Else If (W = 'VARYING') Or (W = 'VAR') Or (W = 'VARYINGZ') Or (W = 'VARZ') Then Begin NextT; SetAll(S0, S1, 7); End
    Else If (W = 'PICTURE') Or (W = 'PIC') Then
    Begin
      NextT;
      If TKc = PK_STR Then
      Begin
        For I := S0 To S1 Do SymAt(I)^.APic := TKs(0);
        NextT;
      End
      Else PErr('image (cha' + #140 + 'ne) attendue apr' + #138 + 's PICTURE');
    End
    Else If (W = 'POINTER') Or (W = 'PTR') Or (W = 'HANDLE') Then Begin NextT; SetAll(S0, S1, 8); If TKc = PK_LP Then SkipParens; End
    Else If (W = 'OFFSET') Then Begin NextT; SetAll(S0, S1, 8); If TKc = PK_LP Then SkipParens; PWarn('OFFSET trait' + #130 + ' comme POINTER'); End
    Else If (W = 'AREA') Then Begin NextT; SetAll(S0, S1, 21); If TKc = PK_LP Then SkipParens; End
    Else If (W = 'LABEL') Then Begin NextT; SetAll(S0, S1, 9); If TKc = PK_LP Then SkipParens; End
    Else If (W = 'FORMAT') Then Begin NextT; SetAll(S0, S1, 20); End
    Else If (W = 'ENTRY') Then
    Begin
      NextT; SetAll(S0, S1, 10);
      If TKc = PK_LP Then SkipParens;
    End
    Else If (W = 'RETURNS') Then
    Begin
      NextT;
      R := ParseReturns;
      For I := S0 To S1 Do Begin SymAt(I)^.AEntryRet := R; SymAt(I)^.AEntry := True; End;
    End
    Else If (W = 'OPTIONS') Or (W = 'ENVIRONMENT') Or (W = 'ENV') Or (W = 'GENERIC') Or (W = 'TYPE') Then
    Begin
      NextT;
      If W = 'GENERIC' Then PErr('GENERIC non pris en charge');
      If TKc = PK_LP Then SkipParens;
    End
    Else If (W = 'FILE') Then Begin NextT; SetAll(S0, S1, 11); End
    Else If (W = 'STREAM') Or (W = 'RECORD') Or (W = 'INPUT') Or (W = 'OUTPUT') Or (W = 'UPDATE') Or (W = 'PRINT') Or
            (W = 'KEYED') Or (W = 'DIRECT') Or (W = 'TRANSIENT') Then
    Begin
      NextT;
      If W = 'STREAM' Then N := FA_STREAM
      Else If W = 'RECORD' Then N := FA_RECORD
      Else If W = 'INPUT' Then N := FA_INPUT
      Else If W = 'OUTPUT' Then N := FA_OUTPUT
      Else If W = 'UPDATE' Then N := FA_UPDATE
      Else If W = 'PRINT' Then N := FA_PRINT
      Else N := FA_KEYED;
      For I := S0 To S1 Do
      Begin
        SymAt(I)^.AFileAttr := SymAt(I)^.AFileAttr Or N;
        SymAt(I)^.AFile := True;
      End;
    End
    Else If (W = 'BUILTIN') Then Begin NextT; SetAll(S0, S1, 12); End
    Else If (W = 'EXTERNAL') Or (W = 'EXT') Then Begin NextT; SetAll(S0, S1, 17); If TKc = PK_LP Then SkipParens; End
    Else If (W = 'INTERNAL') Or (W = 'INT') Then Begin NextT; SetAll(S0, S1, 18); End
    Else If (W = 'STATIC') Then Begin NextT; SetAll(S0, S1, 13); End
    Else If (W = 'AUTOMATIC') Or (W = 'AUTO') Then Begin NextT; SetAll(S0, S1, 14); End
    Else If (W = 'CONTROLLED') Or (W = 'CTL') Then Begin NextT; SetAll(S0, S1, 16); End
    Else If (W = 'BASED') Then
    Begin
      NextT; SetAll(S0, S1, 15);
      If TKc = PK_LP Then
      Begin
        NextT;
        N := ParseExpr;
        ExpectK(PK_RP);
        For I := S0 To S1 Do SymAt(I)^.ABasedNode := N;
      End;
    End
    Else If (W = 'DEFINED') Or (W = 'DEF') Then
    Begin
      NextT;
      If TKc = PK_LP Then
      Begin
        NextT; N := ParseRef; ExpectK(PK_RP);
      End
      Else N := ParseRef;
      For I := S0 To S1 Do SymAt(I)^.ADefNode := N;
    End
    Else If (W = 'POSITION') Or (W = 'POS') Then
    Begin
      NextT; ExpectK(PK_LP); N := ParseExpr; ExpectK(PK_RP);
      For I := S0 To S1 Do SymAt(I)^.APosNode := N;
    End
    Else If (W = 'INITIAL') Or (W = 'INIT') Then
    Begin
      NextT;
      If AcceptW('CALL') Then Begin PErr('INITIAL CALL non pris en charge'); N := ParseRef; End
      Else
      Begin
        N := ParseInitList;
        For I := S0 To S1 Do SymAt(I)^.AInitNode := N;
      End;
    End
    Else If (W = 'VALUE') Then
    Begin
      NextT;
      N := NewNode(NK_INIT);
      If TKc = PK_LP Then
      Begin
        NextT; Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End; ExpectK(PK_RP);
      End
      Else Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
      For I := S0 To S1 Do Begin SymAt(I)^.AInitNode := N; SymAt(I)^.AStatic := True; SymAt(I)^.AValue := True; End;
    End
    Else If (W = 'CONDITION') Or (W = 'COND') Then Begin NextT; SetAll(S0, S1, 19); End
    Else If (W = 'LIKE') Then
    Begin
      NextT;
      N := ParseRef;
      For I := S0 To S1 Do SymAt(I)^.ALikeNode := N;
    End
    Else If (W = 'DIMENSION') Or (W = 'DIM') Then
    Begin
      NextT;
      N := ParseBounds;
      For I := S0 To S1 Do SymAt(I)^.ADimNode := N;
    End
    Else
    Begin
      PErr('attribut inconnu : ' + W);
      NextT;
      If TKc = PK_LP Then SkipParens;
    End;
  End;
End;

Procedure LinkStructures(First, Last : LongInt);
Var I, SP : LongInt; S, T : PPSym; Stack : Array[1..64] Of PPSym;
Begin
  SP := 0;
  For I := First To Last Do
  Begin
    S := SymAt(I);
    If S^.Blk <> CurBlk Then Continue;
    If S^.Level = 0 Then Begin SP := 0; Continue; End;
    While (SP > 0) And (Stack[SP]^.Level >= S^.Level) Do Dec(SP);
    If SP > 0 Then
    Begin
      T := Stack[SP];
      S^.Parent := T;
      If T^.Child = Nil Then T^.Child := S Else T^.LastChild^.Sib := S;
      T^.LastChild := S;
    End
    Else If S^.Level > 1 Then
      ErrorAt(S^.Ln, S^.Cl, 'niveau ' + IStr(S^.Level) + ' sans structure englobante');
    If SP < 64 Then Begin Inc(SP); Stack[SP] := S; End;
  End;
End;

Procedure ParseDeclare;
Var S0, S1, First : LongInt;
Begin
  First := PSymCnt;
  Repeat
    ParseDclFactor(S0, S1, 0);
    ParseAttrs(S0, S1);
  Until Not AcceptK(PK_COMMA);
  ExpectSemi;
  LinkStructures(First, PSymCnt - 1);
End;

{ ---------------- instructions ---------------- }

Function ParseStmt : LongInt; Forward;
Function ParseBody(Var EndLbl : LongInt) : LongInt; Forward;

Var
  GroupLbl : Array[1..200] Of LongInt;   { etiquettes des groupes ouverts }
  GroupN : LongInt;

{ la reference courante est-elle suivie de = (affectation) ? }
Function LooksAssign : Boolean;
Var I, D, K : LongInt;
Begin
  LooksAssign := False;
  I := 0;
  If TKk(0) <> PK_ID Then Exit;
  Repeat
    If TKk(I) <> PK_ID Then Exit;
    Inc(I);
    If TKk(I) = PK_LP Then
    Begin
      D := 0;
      Repeat
        K := TKk(I);
        If K = PK_LP Then Inc(D) Else If K = PK_RP Then Dec(D);
        If (K = PK_SEMI) Or (K = PK_EOF) Then Exit;
        Inc(I);
      Until D = 0;
    End;
    If (TKk(I) = PK_DOT) Or (TKk(I) = PK_ARROW) Then Inc(I)
    Else Break;
  Until False;
  K := TKk(I);
  LooksAssign := (K = PK_EQ) Or (K = PK_COMMA) Or (K In [PK_PLUSEQ, PK_MINUSEQ, PK_STAREQ, PK_SLASHEQ, PK_CATEQ]);
End;

{ IF ... THEN : y a-t-il un THEN au niveau 0 avant le ; ? }
Function HasThen : Boolean;
Var I, D : LongInt;
Begin
  HasThen := False;
  I := 1; D := 0;
  While (TKk(I) <> PK_EOF) Do
  Begin
    If TKk(I) = PK_LP Then Inc(D)
    Else If TKk(I) = PK_RP Then Dec(D)
    Else If (TKk(I) = PK_SEMI) And (D <= 0) Then Exit
    Else If (D = 0) And IsWAt(I, 'THEN') Then Begin HasThen := True; Exit; End;
    Inc(I);
  End;
End;

Function ParseAssign : LongInt;
Var N, H, T, R, Op : LongInt;
Begin
  N := NewNode(NS_ASSIGN);
  H := 0; T := 0;
  Repeat
    R := ParseRef;
    ListAdd(H, T, R);
  Until Not AcceptK(PK_COMMA);
  PN^[N].A := H;
  Op := TKc;
  If Op = PK_EQ Then NextT
  Else If Op In [PK_PLUSEQ, PK_MINUSEQ, PK_STAREQ, PK_SLASHEQ, PK_CATEQ] Then
  Begin
    NextT;
    Case Op Of
      PK_PLUSEQ : PN^[N].Op := PK_PLUS;
      PK_MINUSEQ : PN^[N].Op := PK_MINUS;
      PK_STAREQ : PN^[N].Op := PK_STAR;
      PK_SLASHEQ : PN^[N].Op := PK_SLASH;
      PK_CATEQ : PN^[N].Op := PK_CAT;
    End;
  End
  Else PErr('''='' attendu au lieu de ' + TokDesc);
  Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
  If AcceptK(PK_COMMA) Then
  Begin
    If AcceptW('BY') Then
    Begin
      If AcceptW('NAME') Then PN^[N].C := 1 Else PErr('BY NAME attendu');
    End
    Else PErr('BY NAME attendu');
  End;
  ExpectSemi;
  ParseAssign := N;
End;

{ unite d'un IF, d'un WHEN, d'un ON : une instruction (avec etiquettes) }
Function ParseUnit : LongInt;
Begin
  ParseUnit := ParseStmt;
End;

Function ParseCondExpr : LongInt;
Begin
  ParseCondExpr := ParseExpr;
End;

Function ParseIf : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NS_IF);
  NextT;
  Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End;
  If Not AcceptW('THEN') Then PErr('THEN attendu au lieu de ' + TokDesc);
  Begin PNTmp := ParseUnit; PN^[N].B := PNTmp; End;
  If AcceptW('ELSE') Then Begin PNTmp := ParseUnit; PN^[N].C := PNTmp; End;
  ParseIf := N;
End;

{ specification d'un DO iteratif }
Function ParseDoSpec : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_DOSPEC);
  Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End;
  While TKc = PK_ID Do
  Begin
    If AcceptW('TO') Then Begin PNTmp := ParseExpr; PN^[N].B := PNTmp End
    Else If AcceptW('BY') Then Begin PNTmp := ParseExpr; PN^[N].C := PNTmp End
    Else If AcceptW('UPTHRU') Then Begin Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End; PN^[N].Op := 1; End
    Else If AcceptW('DOWNTHRU') Then Begin Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End; PN^[N].Op := 2; End
    Else If AcceptW('REPEAT') Then Begin PNTmp := ParseExpr; PN^[N].F := PNTmp End
    Else If IsW('WHILE') Then
    Begin
      NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].D := PNTmp; End; ExpectK(PK_RP);
    End
    Else If IsW('UNTIL') Then
    Begin
      NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].E := PNTmp; End; ExpectK(PK_RP);
    End
    Else Break;
  End;
  ParseDoSpec := N;
End;

Function ParseDo(Lbl : LongInt) : LongInt;
Var N, H, T, EL : LongInt;
Begin
  N := NewNode(NS_DO);
  NextT;
  PN^[N].S := Lbl;
  If TKc = PK_SEMI Then PN^[N].Op := DO_SIMPLE
  Else If (IsW('WHILE') Or IsW('UNTIL')) And (TKk(1) = PK_LP) Then
  Begin
    PN^[N].Op := DO_WHILE;
    While IsW('WHILE') Or IsW('UNTIL') Do
    Begin
      If AcceptW('WHILE') Then Begin ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].D := PNTmp; End; ExpectK(PK_RP); End
      Else Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].E := PNTmp; End; ExpectK(PK_RP); End;
    End;
  End
  Else If (IsW('LOOP') Or IsW('FOREVER')) And (TKk(1) = PK_SEMI) Then
  Begin
    NextT; PN^[N].Op := DO_FOREVER;
  End
  Else If LooksAssign Then
  Begin
    PN^[N].Op := DO_ITER;
    Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End;
    ExpectK(PK_EQ);
    H := 0; T := 0;
    Repeat
      ListAdd(H, T, ParseDoSpec);
    Until Not AcceptK(PK_COMMA);
    PN^[N].B := H;
  End
  Else
  Begin
    PErr('forme de DO inconnue');
    SkipStmt;
    PN^[N].Op := DO_SIMPLE;
    Dec(PT);
  End;
  ExpectSemi;
  Inc(GroupN); If GroupN <= 200 Then GroupLbl[GroupN] := Lbl;
  Begin PNTmp := ParseBody(EL); PN^[N].C := PNTmp; End;
  Dec(GroupN);
  ParseDo := N;
End;

Function ParseSelect(Lbl : LongInt) : LongInt;
Var N, H, T, W, EH, ET, EL : LongInt;
Begin
  N := NewNode(NS_SELECT);
  NextT;
  If TKc = PK_LP Then
  Begin
    NextT; Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End; ExpectK(PK_RP);
  End;
  ExpectSemi;
  H := 0; T := 0;
  PN^[N].C := -1;
  Inc(GroupN); If GroupN <= 200 Then GroupLbl[GroupN] := Lbl;
  Repeat
    If IsW('WHEN') Then
    Begin
      W := NewNode(NK_WHEN);
      NextT;
      ExpectK(PK_LP);
      EH := 0; ET := 0;
      Repeat ListAdd(EH, ET, ParseExpr); Until Not AcceptK(PK_COMMA);
      ExpectK(PK_RP);
      PN^[W].A := EH;
      Begin PNTmp := ParseUnit; PN^[W].B := PNTmp; End;
      ListAdd(H, T, W);
    End
    Else If IsW('OTHERWISE') Or IsW('OTHER') Then
    Begin
      NextT;
      Begin PNTmp := ParseUnit; PN^[N].C := PNTmp; End;
    End
    Else If IsW('END') Then
    Begin
      NextT;
      If TKc = PK_ID Then NextT;
      ExpectSemi;
      Break;
    End
    Else If TKc = PK_EOF Then
    Begin
      ErrorAt(PN^[N].Ln, PN^[N].Cl, 'END manquant pour SELECT');
      Break;
    End
    Else
    Begin
      PErr('WHEN, OTHERWISE ou END attendu au lieu de ' + TokDesc);
      SkipStmt;
    End;
  Until False;
  Dec(GroupN);
  PN^[N].B := H;
  ParseSelect := N;
End;

{ ---- PUT / GET ---- }

Function ParseDataList : LongInt; Forward;

{ ( ... DO ... ) au niveau 1 ? }
Function ParenHasDo : Boolean;
Var I, D : LongInt;
Begin
  ParenHasDo := False;
  I := 0; D := 0;
  Repeat
    If TKk(I) = PK_LP Then Inc(D)
    Else If TKk(I) = PK_RP Then Begin Dec(D); If D = 0 Then Exit; End
    Else If (TKk(I) = PK_SEMI) Or (TKk(I) = PK_EOF) Then Exit
    Else If (D = 1) And IsWAt(I, 'DO') Then Begin ParenHasDo := True; Exit; End;
    Inc(I);
  Until False;
End;

Function ParseDataItem : LongInt;
Var N, H, T : LongInt;
Begin
  If (TKc = PK_LP) And ParenHasDo Then
  Begin
    N := NewNode(NK_REPDO);
    NextT;
    H := 0; T := 0;
    Repeat
      ListAdd(H, T, ParseDataItem);
    Until Not AcceptK(PK_COMMA);
    PN^[N].A := H;
    If Not AcceptW('DO') Then PErr('DO attendu');
    Begin PNTmp := ParseRef; PN^[N].C := PNTmp; End;
    ExpectK(PK_EQ);
    H := 0; T := 0;
    Repeat ListAdd(H, T, ParseDoSpec); Until Not AcceptK(PK_COMMA);
    PN^[N].B := H;
    ExpectK(PK_RP);
    ParseDataItem := N;
  End
  Else ParseDataItem := ParseExpr;
End;

Function ParseDataList : LongInt;
Var H, T : LongInt;
Begin
  H := 0; T := 0;
  ExpectK(PK_LP);
  If TKc = PK_RP Then Begin NextT; ParseDataList := 0; Exit; End;
  Repeat
    ListAdd(H, T, ParseDataItem);
  Until Not AcceptK(PK_COMMA);
  ExpectK(PK_RP);
  ParseDataList := H;
End;

Function ParseFmtList : LongInt;
Var H, T, N : LongInt; W : String;
Begin
  H := 0; T := 0;
  ExpectK(PK_LP);
  Repeat
    N := NewNode(NK_FMT);
    { facteur de repetition }
    If TKc = PK_NUM Then Begin PNTmp := NumNode; PN^[N].E := PNTmp End
    Else If (TKc = PK_LP) And Not ((TKk(1) = PK_ID) And ((TKk(2) = PK_LP) Or (TKk(2) = PK_COMMA) Or (TKk(2) = PK_RP))) Then
    Begin
      { (expression) facteur, ou groupe de formats }
      If (TKk(1) = PK_NUM) And (TKk(2) = PK_RP) Then
      Begin
        NextT; Begin PNTmp := ParseExpr; PN^[N].E := PNTmp; End; ExpectK(PK_RP);
      End;
    End;
    If TKc = PK_LP Then
    Begin
      PN^[N].Op := Ord('(');
      Begin PNTmp := ParseFmtList; PN^[N].D := PNTmp; End;
    End
    Else If TKc = PK_ID Then
    Begin
      W := NameOf(TKs(0));
      NextT;
      If (W = 'A') Or (W = 'B') Or (W = 'F') Or (W = 'E') Or (W = 'X') Or (W = 'SKIP') Or (W = 'COLUMN') Or
         (W = 'COL') Or (W = 'LINE') Or (W = 'PAGE') Or (W = 'B1') Or (W = 'B2') Or (W = 'B3') Or (W = 'B4') Then
      Begin
        If W = 'SKIP' Then PN^[N].Op := Ord('S')
        Else If (W = 'COLUMN') Or (W = 'COL') Then PN^[N].Op := Ord('C')
        Else If W = 'LINE' Then PN^[N].Op := Ord('L')
        Else If W = 'PAGE' Then PN^[N].Op := Ord('P')
        Else PN^[N].Op := Ord(W[1]);
        If TKc = PK_LP Then
        Begin
          NextT;
          Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End;
          If AcceptK(PK_COMMA) Then
          Begin
            Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End;
            If AcceptK(PK_COMMA) Then Begin PNTmp := ParseExpr; PN^[N].C := PNTmp; End;
          End;
          ExpectK(PK_RP);
        End;
      End
      Else If (W = 'P') And (TKc = PK_STR) Then
      Begin
        PN^[N].Op := Ord('Q'); PN^[N].S := TKs(0); NextT;
      End
      Else If W = 'R' Then
      Begin
        PErr('format R(...) (format distant) non pris en charge');
        If TKc = PK_LP Then SkipParens;
      End
      Else
      Begin
        PErr('format inconnu : ' + W);
        If TKc = PK_LP Then SkipParens;
      End;
    End
    Else PErr('format attendu au lieu de ' + TokDesc);
    ListAdd(H, T, N);
  Until Not AcceptK(PK_COMMA);
  ExpectK(PK_RP);
  ParseFmtList := H;
End;

Function OptNode(Op, E : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_OPT);
  PN^[N].Op := Op; PN^[N].A := E;
  OptNode := N;
End;

{ PUT et GET : A fichier, B STRING, C liste (LIST/DATA) ou paires EDIT,
  Op 0 aucun, 1 LIST, 2 EDIT, 3 DATA ; D options (SKIP, PAGE, LINE) }
Function ParsePutGet(IsPut : Boolean) : LongInt;
Var N, OH, OT, EH, ET, P : LongInt; W : String;
Begin
  If IsPut Then N := NewNode(NS_PUT) Else N := NewNode(NS_GET);
  NextT;
  OH := 0; OT := 0; EH := 0; ET := 0;
  While TKc = PK_ID Do
  Begin
    W := NameOf(TKs(0));
    If W = 'FILE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End; ExpectK(PK_RP); End
    Else If W = 'STRING' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End; ExpectK(PK_RP); End
    Else If W = 'SKIP' Then
    Begin
      NextT;
      If TKc = PK_LP Then Begin NextT; ListAdd(OH, OT, OptNode(1, ParseExpr)); ExpectK(PK_RP); End
      Else ListAdd(OH, OT, OptNode(1, 0));
    End
    Else If (W = 'PAGE') And IsPut Then Begin NextT; ListAdd(OH, OT, OptNode(2, 0)); End
    Else If (W = 'LINE') And IsPut Then Begin NextT; ExpectK(PK_LP); ListAdd(OH, OT, OptNode(3, ParseExpr)); ExpectK(PK_RP); End
    Else If W = 'LIST' Then Begin NextT; PN^[N].Op := 1; Begin PNTmp := ParseDataList; PN^[N].C := PNTmp; End; End
    Else If W = 'DATA' Then
    Begin
      NextT; PN^[N].Op := 3;
      If TKc = PK_LP Then Begin PNTmp := ParseDataList; PN^[N].C := PNTmp End
      Else PErr('PUT DATA sans liste non pris en charge');
      If Not IsPut Then PErr('GET DATA non pris en charge');
    End
    Else If W = 'EDIT' Then
    Begin
      NextT; PN^[N].Op := 2;
      While TKc = PK_LP Do
      Begin
        P := NewNode(NK_EDIT);
        Begin PNTmp := ParseDataList; PN^[P].A := PNTmp; End;
        If TKc = PK_LP Then Begin PNTmp := ParseFmtList; PN^[P].B := PNTmp End
        Else PErr('liste de formats attendue apr' + #138 + 's la liste EDIT');
        ListAdd(EH, ET, P);
      End;
      PN^[N].C := EH;
    End
    Else If (W = 'COPY') Then Begin NextT; If TKc = PK_LP Then SkipParens; PWarn('COPY ignor' + #130); End
    Else
    Begin
      If IsPut Then PErr('option inconnue de PUT : ' + W + ' (point-virgule oubli' + #130 + ' ?)')
      Else PErr('option inconnue de GET : ' + W + ' (point-virgule oubli' + #130 + ' ?)');
      SkipStmt;
      PN^[N].D := OH;
      ParsePutGet := N;
      Exit;
    End;
  End;
  PN^[N].D := OH;
  ExpectSemi;
  ParsePutGet := N;
End;

{ ---- conditions ---- }

Function CondByName(Const W : String) : LongInt;
Begin
  If W = 'ERROR' Then CondByName := 1
  Else If W = 'ENDFILE' Then CondByName := 2
  Else If (W = 'ZERODIVIDE') Or (W = 'ZDIV') Then CondByName := 3
  Else If (W = 'CONVERSION') Or (W = 'CONV') Then CondByName := 4
  Else If (W = 'UNDEFINEDFILE') Or (W = 'UNDF') Then CondByName := 5
  Else If (W = 'FIXEDOVERFLOW') Or (W = 'FOFL') Then CondByName := 6
  Else If (W = 'OVERFLOW') Or (W = 'OFL') Then CondByName := 7
  Else If (W = 'UNDERFLOW') Or (W = 'UFL') Then CondByName := 8
  Else If W = 'SIZE' Then CondByName := 9
  Else If (W = 'SUBSCRIPTRANGE') Or (W = 'SUBRG') Then CondByName := 10
  Else If (W = 'STRINGRANGE') Or (W = 'STRG') Then CondByName := 11
  Else If (W = 'STRINGSIZE') Or (W = 'STRZ') Then CondByName := 12
  Else If W = 'ENDPAGE' Then CondByName := 13
  Else If W = 'KEY' Then CondByName := 14
  Else If W = 'RECORD' Then CondByName := 15
  Else If W = 'TRANSMIT' Then CondByName := 16
  Else If W = 'FINISH' Then CondByName := 17
  Else If (W = 'CONDITION') Or (W = 'COND') Then CondByName := 18
  Else If W = 'STORAGE' Then CondByName := 19
  Else If W = 'AREA' Then CondByName := 20
  Else If (W = 'ATTENTION') Or (W = 'ATTN') Then CondByName := 21
  Else If W = 'NAME' Then CondByName := 22
  Else If (W = 'INVALIDOP') Then CondByName := 23
  Else If (W = 'ANYCONDITION') Or (W = 'ANYCOND') Then CondByName := 1
  Else CondByName := 0;
End;

{ condition : Op numero, A qualificatif (reference) ; liste }
Function ParseCondList : LongInt;
Var H, T, N, C : LongInt; W : String;
Begin
  H := 0; T := 0;
  Repeat
    N := NewNode(NK_COND);
    If TKc <> PK_ID Then Begin PErr('condition attendue au lieu de ' + TokDesc); Break; End;
    W := NameOf(TKs(0));
    C := CondByName(W);
    NextT;
    If C = 0 Then PErr('condition inconnue : ' + W);
    PN^[N].Op := C;
    If TKc = PK_LP Then
    Begin
      NextT;
      Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End;
      ExpectK(PK_RP);
    End
    Else If C In [2, 5, 13, 14, 15, 16, 18, 22] Then
    Begin
      If C = 18 Then PErr('CONDITION(nom) attendu')
      Else If C <> 13 Then PWarn('fichier absent apr' + #138 + 's ' + W + ' : SYSIN suppos' + #130);
    End;
    ListAdd(H, T, N);
  Until Not AcceptK(PK_COMMA);
  ParseCondList := H;
End;

Function ParseOn : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NS_ON);
  NextT;
  Begin PNTmp := ParseCondList; PN^[N].A := PNTmp; End;
  If AcceptW('SNAP') Then;
  If IsW('SYSTEM') And (TKk(1) = PK_SEMI) Then
  Begin
    NextT; NextT;
    PN^[N].C := 1;
  End
  Else Begin PNTmp := ParseUnit; PN^[N].B := PNTmp; End;
  ParseOn := N;
End;

Function ParseFileOpts(Kind : LongInt) : LongInt;
Var H, T, N : LongInt; W : String;
Begin
  H := 0; T := 0;
  NextT;
  Repeat
    N := NewNode(NK_OPEN);
    While TKc = PK_ID Do
    Begin
      W := NameOf(TKs(0));
      If W = 'FILE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End; ExpectK(PK_RP); End
      Else If W = 'TITLE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].B := PNTmp; End; ExpectK(PK_RP); End
      Else If W = 'LINESIZE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].C := PNTmp; End; ExpectK(PK_RP); End
      Else If W = 'PAGESIZE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].D := PNTmp; End; ExpectK(PK_RP); End
      Else If W = 'STREAM' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_STREAM; End
      Else If W = 'RECORD' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_RECORD; End
      Else If W = 'INPUT' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_INPUT; End
      Else If W = 'OUTPUT' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_OUTPUT; End
      Else If W = 'UPDATE' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_UPDATE; End
      Else If W = 'PRINT' Then Begin NextT; PN^[N].Op := PN^[N].Op Or FA_PRINT; End
      Else If (W = 'SEQUENTIAL') Or (W = 'SEQL') Or (W = 'BUFFERED') Or (W = 'UNBUFFERED') Or (W = 'DIRECT') Or
              (W = 'KEYED') Or (W = 'TRANSIENT') Or (W = 'BACKWARDS') Then NextT
      Else If (W = 'ENVIRONMENT') Or (W = 'ENV') Or (W = 'IDENTIFIED') Then Begin NextT; If TKc = PK_LP Then SkipParens; End
      Else
      Begin
        PErr('option inconnue : ' + W);
        NextT;
        If TKc = PK_LP Then SkipParens;
      End;
    End;
    If PN^[N].A = 0 Then PErr('FILE(...) attendu');
    ListAdd(H, T, N);
  Until Not AcceptK(PK_COMMA);
  ExpectSemi;
  ParseFileOpts := H;
End;

Function ParseReadWrite(IsRead : Boolean) : LongInt;
Var N : LongInt; W : String;
Begin
  If IsRead Then N := NewNode(NS_READ) Else N := NewNode(NS_WRITE);
  NextT;
  While TKc = PK_ID Do
  Begin
    W := NameOf(TKs(0));
    If W = 'FILE' Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End; ExpectK(PK_RP); End
    Else If (W = 'INTO') Or (W = 'FROM') Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[N].B := PNTmp; End; ExpectK(PK_RP); End
    Else If (W = 'KEY') Or (W = 'KEYTO') Or (W = 'KEYFROM') Or (W = 'SET') Or (W = 'EVENT') Or (W = 'IGNORE') Then
    Begin
      NextT;
      PErr(W + ' non pris en charge (fichiers s' + #130 + 'quentiels seulement)');
      If TKc = PK_LP Then SkipParens;
    End
    Else Begin PErr('option inconnue : ' + W); NextT; If TKc = PK_LP Then SkipParens; End;
  End;
  If PN^[N].A = 0 Then PErr('FILE(...) attendu');
  If PN^[N].B = 0 Then PErr('INTO(...) ou FROM(...) attendu');
  ExpectSemi;
  ParseReadWrite := N;
End;

Function ParseAllocFree(IsAlloc : Boolean) : LongInt;
Var N, H, T, A : LongInt;
Begin
  If IsAlloc Then N := NewNode(NS_ALLOC) Else N := NewNode(NS_FREE);
  NextT;
  H := 0; T := 0;
  Repeat
    A := NewNode(NK_ALLOC);
    If TKc = PK_NUM Then NextT;   { niveau (ALLOCATE 1 S, ...) }
    Begin PNTmp := ParseRef; PN^[A].A := PNTmp; End;
    While TKc = PK_ID Do
    Begin
      If IsW('SET') Then Begin NextT; ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[A].B := PNTmp; End; ExpectK(PK_RP); End
      Else If IsW('IN') Then Begin NextT; If TKc = PK_LP Then SkipParens; End
      Else Break;
    End;
    ListAdd(H, T, A);
  Until Not AcceptK(PK_COMMA);
  PN^[N].A := H;
  ExpectSemi;
  ParseAllocFree := N;
End;

{ ---- procedures et blocs ---- }

Function ParseProc(Lbl, LblNode : LongInt) : LongInt;
Var N, I, Nm, EL : LongInt; B, Save : PPBlk; S : PPSym; W : String;
Begin
  N := NewNode(NS_PROC);
  NextT;
  B := NewBlk(BK_PROC, CurBlk);
  B^.Ln := PN^[N].Ln; B^.Cl := PN^[N].Cl;
  PN^[N].Blk := B;
  B^.NodeIdx := N;
  If Lbl = 0 Then
  Begin
    PErr('une proc' + #130 + 'dure doit avoir un nom (NOM: PROCEDURE)');
    Lbl := NameId('P$' + IStr(B^.Idx));
  End;
  { nom de la procedure : declare dans le bloc englobant }
  S := SymInBlk(CurBlk, Lbl);
  If (S <> Nil) And (S^.Kind = SY_PROC) Then
    ErrorAt(PN^[N].Ln, PN^[N].Cl, 'proc' + #130 + 'dure ' + NameOf(Lbl) + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'finie')
  Else If S <> Nil Then
  Begin
    { ENTRY ou variable declaree avant : la procedure l'emporte }
    S^.Name := -1;
  End;
  S := NewSym(Lbl, SY_PROC, CurBlk);
  S^.Ln := PN^[N].Ln; S^.Cl := PN^[N].Cl;
  S^.Proc := B;
  B^.ProcSym := S;
  { procedures internes : chainage }
  If CurBlk <> Nil Then
  Begin
    If CurBlk^.Kind = BK_FILE Then
    Begin
      B^.NextSub := FileBlk^.FirstSub;
      FileBlk^.FirstSub := B;
    End
    Else
    Begin
      B^.NextSub := CurBlk^.Owner^.FirstSub;
      CurBlk^.Owner^.FirstSub := B;
    End;
  End;
  Inc(ProcCnt);
  Save := CurBlk;
  CurBlk := B;
  { parametres }
  If TKc = PK_LP Then
  Begin
    NextT;
    If TKc <> PK_RP Then
      Repeat
        Nm := ExpectIdent;
        If B^.ParN < MAXPARM Then
        Begin
          Inc(B^.ParN);
          B^.ParName[B^.ParN] := Nm;
        End
        Else PErr('trop de param' + #138 + 'tres (32 au plus)');
      Until Not AcceptK(PK_COMMA);
    ExpectK(PK_RP);
  End;
  { options }
  While TKc = PK_ID Do
  Begin
    W := NameOf(TKs(0));
    If W = 'OPTIONS' Then
    Begin
      NextT;
      If TKc = PK_LP Then
      Begin
        NextT;
        While (TKc <> PK_RP) And (TKc <> PK_EOF) And (TKc <> PK_SEMI) Do
        Begin
          If IsW('MAIN') Then B^.IsMain := True;
          If TKc = PK_LP Then SkipParens Else NextT;
        End;
        ExpectK(PK_RP);
      End;
    End
    Else If W = 'RETURNS' Then
    Begin
      NextT;
      B^.Ret := ParseReturns;
    End
    Else If W = 'RECURSIVE' Then Begin NextT; B^.Recursive := True; B^.MarkRec := True; End
    Else If (W = 'NONRECURSIVE') Or (W = 'REORDER') Or (W = 'ORDER') Or (W = 'CHARGRAPHIC') Or
            (W = 'NOCHARGRAPHIC') Or (W = 'REDUCIBLE') Or (W = 'IRREDUCIBLE') Or (W = 'EXTERNAL') Or
            (W = 'EXT') Or (W = 'NOEXECOPS') Or (W = 'DATAONLY') Then
    Begin
      NextT;
      If TKc = PK_LP Then SkipParens;
    End
    Else
    Begin
      PErr('option de PROCEDURE inconnue : ' + W);
      NextT;
      If TKc = PK_LP Then SkipParens;
    End;
  End;
  ExpectSemi;
  Inc(GroupN); If GroupN <= 200 Then GroupLbl[GroupN] := Lbl;
  B^.Body := ParseBody(EL);
  Dec(GroupN);
  CurBlk := Save;
  ParseProc := N;
End;

Function ParseBegin(Lbl : LongInt) : LongInt;
Var N, EL : LongInt; B, Save : PPBlk;
Begin
  N := NewNode(NS_BEGIN);
  NextT;
  While TKc = PK_ID Do
  Begin
    If IsW('OPTIONS') Then Begin NextT; If TKc = PK_LP Then SkipParens; End
    Else If IsW('ORDER') Or IsW('REORDER') Then NextT
    Else Break;
  End;
  ExpectSemi;
  B := NewBlk(BK_BEGIN, CurBlk);
  B^.Ln := PN^[N].Ln; B^.Cl := PN^[N].Cl;
  PN^[N].Blk := B;
  B^.NodeIdx := N;
  Save := CurBlk;
  CurBlk := B;
  Inc(GroupN); If GroupN <= 200 Then GroupLbl[GroupN] := Lbl;
  B^.Body := ParseBody(EL);
  Dec(GroupN);
  CurBlk := Save;
  ParseBegin := N;
End;

{ instructions jusqu'a END [etiquette] ; }
Function ParseBody(Var EndLbl : LongInt) : LongInt;
Var H, T, N, I, Lb : LongInt; Outer : Boolean;
Begin
  H := 0; T := 0; EndLbl := 0;
  Repeat
    If TKc = PK_EOF Then
    Begin
      PErr('END manquant (fin du fichier)');
      Break;
    End;
    { END [etiquette] ; (avec d'eventuelles etiquettes devant) }
    If IsW('END') And ((TKk(1) = PK_SEMI) Or ((TKk(1) = PK_ID) And (TKk(2) = PK_SEMI))) Then
    Begin
      If TKk(1) = PK_ID Then
      Begin
        Lb := TKs(1);
        EndLbl := Lb;
        If (GroupN >= 1) And (GroupN <= 200) And (GroupLbl[GroupN] <> Lb) Then
        Begin
          { fermeture multiple : END d'un groupe englobant }
          Outer := False;
          For I := 1 To GroupN - 1 Do If (I <= 200) And (GroupLbl[I] = Lb) Then Outer := True;
          If Outer Then
          Begin
            PWarn('END ' + NameOf(Lb) + ' ferme aussi des groupes int' + #130 + 'rieurs');
            Break;   { le END reste pour le groupe englobant }
          End
          Else PWarn('END ' + NameOf(Lb) + ' : '#130'tiquette diff' + #130 + 'rente de celle du groupe');
        End;
        NextT;
      End;
      NextT; NextT;
      If TKk(-1) <> PK_SEMI Then Dec(PT);
      Break;
    End;
    N := ParseStmt;
    If N <> 0 Then ListAdd(H, T, N);
    If ErrLimitHit Then Break;
  Until False;
  ParseBody := H;
End;

Function LabelNode(Nm : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_LABEL);
  PN^[N].S := Nm;
  LabelNode := N;
End;

Function ParseStmt : LongInt;
Var N, LH, LT, L, Lbl, I, D : LongInt; W : String; S : PPSym; Ok : Boolean;
Begin
  N := 0;
  LH := 0; LT := 0;
  Inc(StmtCnt);
  { prefixe de conditions : (SUBRG, NOFOFL): }
  If TKc = PK_LP Then
  Begin
    I := 1; D := 1; Ok := True;
    While (D > 0) And (TKk(I) <> PK_EOF) And (TKk(I) <> PK_SEMI) Do
    Begin
      If TKk(I) = PK_LP Then Inc(D) Else If TKk(I) = PK_RP Then Dec(D);
      Inc(I);
    End;
    If (D = 0) And (TKk(I) = PK_COLON) Then
    Begin
      While I >= 0 Do Begin NextT; Dec(I); End;
    End;
  End;
  { etiquettes }
  Lbl := 0;
  While (TKc = PK_ID) And (TKk(1) = PK_COLON) Do
  Begin
    L := LabelNode(TKs(0));
    ListAdd(LH, LT, L);
    Lbl := TKs(0);
    NextT; NextT;
  End;
  If TKc = PK_SEMI Then
  Begin
    N := NewNode(NS_NULL);
    NextT;
  End
  Else If TKc <> PK_ID Then
  Begin
    PErr('instruction attendue au lieu de ' + TokDesc);
    SkipStmt;
    N := NewNode(NS_NULL);
  End
  Else
  Begin
    W := NameOf(TKs(0));
    If (W = 'IF') And HasThen Then N := ParseIf
    Else If LooksAssign And Not ((W = 'DO') And IsWAt(1, 'WHILE')) Then N := ParseAssign
    Else If (W = 'PROCEDURE') Or (W = 'PROC') Then
    Begin
      N := ParseProc(Lbl, LH);
      { les etiquettes de la procedure sont son nom : pas d'etiquette d'instruction }
      PN^[N].Lb := 0;
      LH := 0;
    End
    Else If W = 'BEGIN' Then N := ParseBegin(Lbl)
    Else If (W = 'DECLARE') Or (W = 'DCL') Then
    Begin
      NextT;
      ParseDeclare;
      N := 0;
      If LH <> 0 Then Begin N := NewNode(NS_NULL); End;
    End
    Else If (W = 'DEFAULT') Or (W = 'DFT') Then
    Begin
      PWarn('DEFAULT ignor' + #130 + ' (r' + #138 + 'gles par d' + #130 + 'faut de PL/I)');
      SkipStmt;
      N := 0;
    End
    Else If W = 'IF' Then N := ParseIf
    Else If W = 'DO' Then N := ParseDo(Lbl)
    Else If W = 'SELECT' Then N := ParseSelect(Lbl)
    Else If (W = 'GOTO') Or ((W = 'GO') And IsWAt(1, 'TO')) Then
    Begin
      N := NewNode(NS_GOTO);
      NextT;
      If W = 'GO' Then NextT;
      PN^[N].S := ExpectIdent;
      ExpectSemi;
    End
    Else If W = 'CALL' Then
    Begin
      N := NewNode(NS_CALL);
      NextT;
      Begin PNTmp := ParseRef; PN^[N].A := PNTmp; End;
      ExpectSemi;
    End
    Else If W = 'RETURN' Then
    Begin
      N := NewNode(NS_RETURN);
      NextT;
      If TKc = PK_LP Then Begin NextT; Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End; ExpectK(PK_RP); End;
      ExpectSemi;
    End
    Else If (W = 'STOP') Or (W = 'EXIT') Then
    Begin
      N := NewNode(NS_STOP);
      NextT;
      ExpectSemi;
    End
    Else If (W = 'LEAVE') Or (W = 'ITERATE') Then
    Begin
      If W = 'LEAVE' Then N := NewNode(NS_LEAVE) Else N := NewNode(NS_ITERATE);
      NextT;
      If TKc = PK_ID Then Begin PN^[N].S := TKs(0); NextT; End;
      ExpectSemi;
    End
    Else If W = 'PUT' Then N := ParsePutGet(True)
    Else If W = 'GET' Then N := ParsePutGet(False)
    Else If W = 'DISPLAY' Then
    Begin
      N := NewNode(NS_DISPLAY);
      NextT;
      ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End; ExpectK(PK_RP);
      While TKc = PK_ID Do
      Begin
        If AcceptW('REPLY') Then Begin ExpectK(PK_LP); Begin PNTmp := ParseRef; PN^[N].B := PNTmp; End; ExpectK(PK_RP); End
        Else If IsW('EVENT') Or IsW('ROUTCDE') Or IsW('DESC') Then Begin NextT; If TKc = PK_LP Then SkipParens; End
        Else Begin PErr('option inconnue de DISPLAY : ' + NameOf(TKs(0))); NextT; End;
      End;
      ExpectSemi;
    End
    Else If W = 'OPEN' Then Begin N := NewNode(NS_OPEN); Begin PNTmp := ParseFileOpts(1); PN^[N].A := PNTmp; End; End
    Else If W = 'CLOSE' Then Begin N := NewNode(NS_CLOSE); Begin PNTmp := ParseFileOpts(2); PN^[N].A := PNTmp; End; End
    Else If W = 'READ' Then N := ParseReadWrite(True)
    Else If (W = 'WRITE') Or (W = 'REWRITE') Then
    Begin
      If W = 'REWRITE' Then PWarn('REWRITE trait' + #130 + ' comme WRITE');
      N := ParseReadWrite(False);
    End
    Else If (W = 'DELETE') Or (W = 'LOCATE') Or (W = 'UNLOCK') Or (W = 'WAIT') Or (W = 'FETCH') Or
            (W = 'RELEASE') Or (W = 'ATTACH') Or (W = 'DETACH') Then
    Begin
      PErr('instruction ' + W + ' non prise en charge');
      SkipStmt;
      N := NewNode(NS_NULL);
    End
    Else If W = 'DELAY' Then
    Begin
      N := NewNode(NS_DELAY);
      NextT;
      ExpectK(PK_LP); Begin PNTmp := ParseExpr; PN^[N].A := PNTmp; End; ExpectK(PK_RP);
      ExpectSemi;
    End
    Else If W = 'ON' Then N := ParseOn
    Else If (W = 'SIGNAL') Or (W = 'REVERT') Then
    Begin
      If W = 'SIGNAL' Then N := NewNode(NS_SIGNAL) Else N := NewNode(NS_REVERT);
      NextT;
      Begin PNTmp := ParseCondList; PN^[N].A := PNTmp; End;
      ExpectSemi;
    End
    Else If (W = 'ALLOCATE') Or (W = 'ALLOC') Then N := ParseAllocFree(True)
    Else If W = 'FREE' Then N := ParseAllocFree(False)
    Else If W = 'FORMAT' Then
    Begin
      N := NewNode(NS_FORMAT);
      NextT;
      If TKc = PK_LP Then Begin PNTmp := ParseFmtList; PN^[N].A := PNTmp; End;
      ExpectSemi;
    End
    Else If W = 'ENTRY' Then
    Begin
      PErr('points d''entr' + #130 + 'e secondaires (ENTRY) non pris en charge');
      SkipStmt;
      N := NewNode(NS_NULL);
    End
    Else If (W = 'END') Then
    Begin
      PErr('END sans groupe ouvert');
      SkipStmt;
      N := 0;
    End
    Else If (W = 'ELSE') Then
    Begin
      PErr('ELSE sans IF');
      NextT;
      N := ParseStmt;
    End
    Else If (W = 'WHEN') Or (W = 'OTHERWISE') Then
    Begin
      PErr(W + ' hors d''un SELECT');
      SkipStmt;
      N := 0;
    End
    Else If (W = 'DISPLAY') Then
    Begin
      N := 0;
    End
    Else
    Begin
      { appel sans CALL ? }
      PErr('instruction inconnue : ' + W);
      SkipStmt;
      N := NewNode(NS_NULL);
    End;
  End;
  If (N <> 0) And (LH <> 0) Then
  Begin
    If PN^[N].Lb = 0 Then PN^[N].Lb := LH;
    L := LH;
    While L <> 0 Do
    Begin
      S := SymInBlk(CurBlk, PN^[L].S);
      If S <> Nil Then
      Begin
        ErrorAt(PN^[L].Ln, PN^[L].Cl, 'nom ' + NameOf(PN^[L].S) + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'fini dans ce bloc');
        PN^[L].A := 0;
      End
      Else
      Begin
        S := NewSym(PN^[L].S, SY_LABEL, CurBlk);
        S^.Ln := PN^[L].Ln; S^.Cl := PN^[L].Cl;
        S^.LblStmt := N;
        PN^[L].A := S^.Idx;
      End;
      L := PN^[L].Nx;
    End;
  End;
  ParseStmt := N;
End;

{ programme : procedures externes jusqu'a la fin des fichiers }
Procedure ParseProgram;
Var N, L, Lbl, LH, LT : LongInt;
Begin
  PT := 0;
  CurBlk := FileBlk;
  GroupN := 0;
  While TKc <> PK_EOF Do
  Begin
    If ErrLimitHit Then Exit;
    If TKc = PK_SEMI Then Begin NextT; Continue; End;
    Lbl := 0; LH := 0; LT := 0;
    { prefixe de conditions }
    If (TKc = PK_LP) Then
    Begin
      N := ParseStmt;
      Continue;
    End;
    If (TKc = PK_ID) And (TKk(1) = PK_COLON) Then
    Begin
      While (TKc = PK_ID) And (TKk(1) = PK_COLON) Do Begin Lbl := TKs(0); NextT; NextT; End;
    End;
    If IsW('PROCEDURE') Or IsW('PROC') Then
    Begin
      N := ParseProc(Lbl, 0);
      Continue;
    End;
    If IsW('DECLARE') Or IsW('DCL') Then
    Begin
      { declarations externes (hors procedure) }
      NextT;
      ParseDeclare;
      Continue;
    End;
    PErr('PROCEDURE attendue au lieu de ' + TokDesc + ' (les instructions doivent ' + #136 + 'tre dans une proc' + #130 + 'dure)');
    SkipStmt;
  End;
End;

{ ==================================================================== }
{ Partie P3 - PL/I : attributs, types Modula-2, rangement, recherche   }
{ ==================================================================== }
{ Apres l'analyse, chaque declaration recoit ses attributs complets    }
{ (regles par defaut du PL/I : FIXED seul -> FIXED DEC(5,0), FLOAT     }
{ seul -> FLOAT DEC(6), BIN seul -> FIXED BIN(15), DECLARE X; ->       }
{ FIXED BIN(15) ; nom non declare -> regle I a N : FIXED BIN(15),      }
{ sinon FLOAT DEC(6)) et un type Modula-2 :                            }
{   FIXED BIN, FIXED DEC(p,0) (p <= 9)  -> INTEGER                     }
{   FIXED DEC(p,q), FLOAT                -> LONGREAL                   }
{   CHAR(n), BIT(n), PICTURE             -> ARRAY [0..n-1] OF CHAR     }
{   CHAR(n) VARYING                      -> RECORD l, c END            }
{   POINTER                              -> ADDRESS                    }
{   tableaux, structures                 -> types nommes T<n>          }
{ Les types composes sont nommes et partages (meme texte -> meme nom)  }
{ pour que l'affectation et le passage par reference soient admis par  }
{ Modula-2. Les variables des procedures non recursives sont rangees   }
{ au niveau du module (V<n>) ; celles des procedures recursives sont   }
{ des variables locales de la procedure Modula-2.                      }
{ ==================================================================== }

Var
  TypTxt : TBuf;               { textes des types nommes }
  TypOfs, TypLen : PLongArr;
  TypN, TypCap : LongInt;
  NextFileId : LongInt;
  NextCondId : LongInt;
  FileSyms : Array[1..64] Of PPSym;
  CondSyms : Array[1..64] Of PPSym;
  NFileSyms, NCondSyms : LongInt;
  SysinSym, SysprintSym : PPSym;


{ nom d'un type compose (texte dans B) }
Function NamedType(Var B : TBuf) : String;
Var I, J, K : LongInt; Same : Boolean;
Begin
  For I := 0 To TypN - 1 Do
    If TypLen^[I] = B.Len Then
    Begin
      Same := True;
      K := TypOfs^[I];
      For J := 0 To B.Len - 1 Do
        If TypTxt.P^[K + J] <> B.P^[J] Then Begin Same := False; Break; End;
      If Same Then Begin NamedType := 'T' + IStr(I + 1); Exit; End;
    End;
  If TypN + 1 >= TypCap Then
  Begin
    I := TypCap;
    Grow(Pointer(TypOfs), I, TypN + 2, 4);
    Grow(Pointer(TypLen), TypCap, TypN + 2, 4);
  End;
  TypOfs^[TypN] := TypTxt.Len;
  TypLen^[TypN] := B.Len;
  For J := 0 To B.Len - 1 Do BufB(TypTxt, B.P^[J]);
  Inc(TypN);
  NamedType := 'T' + IStr(TypN);
End;

Function NamedTypeS(Const S : String) : String;
Var B : TBuf;
Begin
  BufInit(B);
  BufStr(B, S);
  NamedTypeS := NamedType(B);
End;

{ ---------------- evaluation des constantes ---------------- }

Function ConstVal(N : LongInt; Var V : Double) : Boolean;
Var A, B : Double; P : LongInt;
Begin
  ConstVal := False;
  If N = 0 Then Exit;
  Case PN^[N].K Of
    NK_NUM :
      Begin
        If PN^[N].Op = 3 Then
        Begin
          V := 0;
          For P := 1 To PStrL(PN^[N].S) Do V := V * 2 + (PStrCh(PN^[N].S, P - 1) - 48);
        End
        Else V := StrToReal(PStrT(PN^[N].S));
        ConstVal := True;
      End;
    NK_UN :
      If ConstVal(PN^[N].A, A) Then
      Begin
        If PN^[N].Op = PK_MINUS Then V := -A
        Else If PN^[N].Op = PK_PLUS Then V := A
        Else Exit;
        ConstVal := True;
      End;
    NK_BIN :
      If ConstVal(PN^[N].A, A) And ConstVal(PN^[N].B, B) Then
      Begin
        Case PN^[N].Op Of
          PK_PLUS : V := A + B;
          PK_MINUS : V := A - B;
          PK_STAR : V := A * B;
          PK_SLASH : If B = 0 Then Exit Else V := A / B;
        Else
          Exit;
        End;
        ConstVal := True;
      End;
  End;
End;

Function PConstInt(N : LongInt; Var V : LongInt) : Boolean;
Var D : Double;
Begin
  PConstInt := False;
  If ConstVal(N, D) And (D > -2.0E9) And (D < 2.0E9) Then
  Begin
    V := Trunc(D);
    PConstInt := True;
  End;
End;

{ ---------------- images (PICTURE) ---------------- }

{ developpe les facteurs de repetition : '(5)9V99' -> '99999V99' }
Function PicExpand(K : LongInt) : String;
Var R : String; I, N, J : LongInt; C : Char;
Begin
  R := '';
  I := 0;
  While I < PStrL(K) Do
  Begin
    C := UpCase(Chr(PStrCh(K, I)));
    If C = '(' Then
    Begin
      N := 0; Inc(I);
      While (I < PStrL(K)) And (Chr(PStrCh(K, I)) In ['0'..'9']) Do
      Begin
        N := N * 10 + PStrCh(K, I) - 48; Inc(I);
      End;
      If (I < PStrL(K)) And (Chr(PStrCh(K, I)) = ')') Then Inc(I);
      If I < PStrL(K) Then
      Begin
        C := UpCase(Chr(PStrCh(K, I)));
        For J := 1 To N Do If Length(R) < 250 Then R := R + C;
        Inc(I);
      End;
    End
    Else
    Begin
      If Length(R) < 250 Then R := R + C;
      Inc(I);
    End;
  End;
  PicExpand := R;
End;

Procedure PicInfo(Const P : String; Var IsChar : Boolean; Var Len, Prec, Scale : LongInt);
Var I : LongInt; AfterV, HasV : Boolean; Digits, Frac : LongInt; C : Char; Drift : Char; DriftN : LongInt;
Begin
  IsChar := False; Len := 0; Digits := 0; Frac := 0; AfterV := False; HasV := False;
  For I := 1 To Length(P) Do If P[I] = 'V' Then HasV := True;
  Drift := ' '; DriftN := 0;
  For I := 1 To Length(P) Do
  Begin
    C := P[I];
    If (C = 'X') Or (C = 'A') Then IsChar := True;
    If C <> 'V' Then Inc(Len);
    If (C = 'V') Or ((C = '.') And Not HasV) Then AfterV := True;
    If C In ['9', 'Z', '*', 'Y'] Then
    Begin
      Inc(Digits);
      If AfterV Then Inc(Frac);
    End
    Else If C In ['$', '+', '-', 'S'] Then
    Begin
      { caractere flottant : chaque repetition apres la premiere est une position de chiffre }
      If Drift = C Then
      Begin
        Inc(Digits);
        If AfterV Then Inc(Frac);
      End;
      Drift := C;
    End;
  End;
  Prec := Digits;
  If Prec < 1 Then Prec := 1;
  Scale := Frac;
End;

{ ---------------- attributs complets ---------------- }

Procedure CompleteSym(S : PPSym); Forward;

Function SymDims(S : PPSym) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While S <> Nil Do Begin N := N + S^.NDim; S := S^.Parent; End;
  SymDims := N;
End;

Function TopOf(S : PPSym) : PPSym;
Begin
  While S^.Parent <> Nil Do S := S^.Parent;
  TopOf := S;
End;

Procedure EvalDims(S : PPSym);
Var N, I, Lo, Hi : LongInt;
Begin
  S^.NDim := 0;
  N := S^.ADimNode;
  While N <> 0 Do
  Begin
    If S^.NDim >= MAXDIM Then
    Begin
      ErrorAt(S^.Ln, S^.Cl, 'trop de dimensions (8 au plus)');
      Break;
    End;
    Inc(S^.NDim);
    I := S^.NDim;
    Lo := 1; Hi := 1;
    If PN^[N].Op = 1 Then
    Begin
      S^.DStar := True;
      If PN^[N].A <> 0 Then If Not PConstInt(PN^[N].A, Lo) Then Lo := 1;
      Hi := Lo;
    End
    Else
    Begin
      If PN^[N].A <> 0 Then
        If Not PConstInt(PN^[N].A, Lo) Then
        Begin
          ErrorAt(S^.Ln, S^.Cl, 'borne inf' + #130 + 'rieure non constante (tableaux ajustables non pris en charge) : ' + NameOf(S^.Name));
          Lo := 1;
        End;
      If Not PConstInt(PN^[N].B, Hi) Then
      Begin
        ErrorAt(S^.Ln, S^.Cl, 'borne non constante (tableaux ajustables non pris en charge, utiliser (*) pour un param' + #138 + 'tre) : ' + NameOf(S^.Name));
        Hi := Lo;
      End;
      If Hi < Lo Then
      Begin
        ErrorAt(S^.Ln, S^.Cl, 'borne sup' + #130 + 'rieure plus petite que la borne inf' + #130 + 'rieure : ' + NameOf(S^.Name));
        Hi := Lo;
      End;
    End;
    S^.DLo[I] := Lo; S^.DHi[I] := Hi;
    N := PN^[N].Nx;
  End;
End;

Procedure SetDefaultImplicit(S : PPSym);
Var C : Char;
Begin
  C := ' ';
  If NameOf(S^.Name) <> '' Then C := NameOf(S^.Name)[1];
  If C In ['I'..'N'] Then
  Begin
    S^.Base := TB_FIXBIN; S^.P := 15; S^.Q := 0;
  End
  Else
  Begin
    S^.Base := TB_FLOAT; S^.P := 6; S^.Q := -1;
  End;
End;

Procedure CompleteSym(S : PPSym);
Var Pic : String; IsChar : Boolean; L, P, Q : LongInt; C : PPSym;
Begin
  If S^.Done Then Exit;
  S^.Done := True;
  If S^.Kind <> SY_VAR Then Exit;
  EvalDims(S);
  If S^.AFile Then
  Begin
    S^.Kind := SY_FILE;
    S^.Base := TB_FILE;
    If (NameOf(S^.Name) = 'SYSIN') Then S^.FileId := 1
    Else If (NameOf(S^.Name) = 'SYSPRINT') Then S^.FileId := 2
    Else
    Begin
      S^.FileId := NextFileId;
      Inc(NextFileId);
      If NFileSyms < 64 Then Begin Inc(NFileSyms); FileSyms[NFileSyms] := S; End
      Else ErrorAt(S^.Ln, S^.Cl, 'trop de fichiers (60 au plus)');
    End;
    Exit;
  End;
  If S^.ABuiltin Then Begin S^.Kind := SY_BUILTIN; Exit; End;
  If S^.ACond Then
  Begin
    S^.Kind := SY_COND;
    S^.CondId := NextCondId;
    Inc(NextCondId);
    If NCondSyms < 64 Then Begin Inc(NCondSyms); CondSyms[NCondSyms] := S; End
    Else ErrorAt(S^.Ln, S^.Cl, 'trop de conditions nomm' + #130 + 'es (64 au plus)');
    Exit;
  End;
  If S^.AEntry And (S^.Child = Nil) Then Begin S^.Kind := SY_ENTRY; Exit; End;
  If S^.AFmt Then Begin ErrorAt(S^.Ln, S^.Cl, 'variables FORMAT non prises en charge'); End;
  If S^.AComplex Then ErrorAt(S^.Ln, S^.Cl, 'nombres complexes (COMPLEX) non pris en charge');
  If S^.ACtl Then ErrorAt(S^.Ln, S^.Cl, 'variables CONTROLLED non prises en charge (utiliser BASED et ALLOCATE ... SET)');
  If S^.ADefNode <> 0 Then ErrorAt(S^.Ln, S^.Cl, 'attribut DEFINED non pris en charge (utiliser BASED(ADDR(...)))');
  { classe de memoire }
  If S^.Parent <> Nil Then S^.Store := ST_MEMBER
  Else If S^.ParamNo > 0 Then S^.Store := ST_PARAM
  Else If S^.ABased Then S^.Store := ST_BASED
  Else If S^.AStatic Or S^.AExt Then S^.Store := ST_STATIC
  Else S^.Store := ST_AUTO;
  If (S^.Store = ST_MEMBER) And (S^.AStatic Or S^.ABased Or S^.AAuto) Then
    ErrorAt(S^.Ln, S^.Cl, 'classe de m' + #130 + 'moire interdite pour un membre de structure');
  { structure }
  If S^.Child <> Nil Then
  Begin
    S^.Base := TB_STRUCT;
    C := S^.Child;
    While C <> Nil Do
    Begin
      If C^.ParamNo = 0 Then C^.ParamNo := 0;
      CompleteSym(C);
      C := C^.Sib;
    End;
    Exit;
  End;
  S^.Vary := S^.AVary And Not S^.ANonVary;
  S^.Q := 0;
  If S^.APtr Then S^.Base := TB_PTR
  Else If S^.ALabel Then S^.Base := TB_LABEL
  Else If S^.AArea Then
  Begin
    S^.Base := TB_CHAR; S^.SLen := 1;
    ErrorAt(S^.Ln, S^.Cl, 'AREA non pris en charge');
  End
  Else If S^.AChar Then
  Begin
    S^.Base := TB_CHAR;
    S^.SLen := S^.ALen;
    If S^.SLen = -1 Then S^.SLen := 1;
    If (S^.SLen = -2) And (S^.Store <> ST_PARAM) Then
    Begin
      ErrorAt(S^.Ln, S^.Cl, 'longueur (*) r' + #130 + 'serv' + #130 + 'e aux param' + #138 + 'tres');
      S^.SLen := 1;
    End;
    If S^.SLen > 32767 Then Begin ErrorAt(S^.Ln, S^.Cl, 'cha' + #140 + 'ne trop longue (32767 au plus)'); S^.SLen := 32767; End;
  End
  Else If S^.ABit Then
  Begin
    S^.Base := TB_BIT;
    S^.SLen := S^.ALen;
    If S^.SLen = -1 Then S^.SLen := 1;
    If (S^.SLen = -2) And (S^.Store <> ST_PARAM) Then
    Begin
      ErrorAt(S^.Ln, S^.Cl, 'longueur (*) r' + #130 + 'serv' + #130 + 'e aux param' + #138 + 'tres');
      S^.SLen := 1;
    End;
  End
  Else If S^.APic >= 0 Then
  Begin
    Pic := PicExpand(S^.APic);
    PicInfo(Pic, IsChar, L, P, Q);
    If IsChar Then
    Begin
      S^.Base := TB_CHAR; S^.SLen := L;
    End
    Else
    Begin
      S^.Base := TB_PIC; S^.SLen := L; S^.P := P; S^.Q := Q;
      S^.PicPool := PStrAdd(Pic);
      S^.PicLen := Length(Pic);
    End;
  End
  Else If S^.AFloat Then
  Begin
    S^.Base := TB_FLOAT;
    If S^.ABin Then
    Begin
      If S^.AP < 0 Then S^.P := 7 Else S^.P := (S^.AP * 3 + 9) Div 10;
    End
    Else
    Begin
      If S^.AP < 0 Then S^.P := 6 Else S^.P := S^.AP;
    End;
    If S^.P > 16 Then S^.P := 16;
    If S^.P < 1 Then S^.P := 1;
    S^.Q := -1;
  End
  Else If S^.AFixed Or S^.ABin Or S^.ADec Then
  Begin
    If S^.ABin And Not S^.ADec Then
    Begin
      S^.Base := TB_FIXBIN;
      If S^.AP < 0 Then S^.P := 15 Else S^.P := S^.AP;
      If S^.P > 31 Then S^.P := 31;
      If S^.P < 1 Then S^.P := 1;
      If S^.AQ > 0 Then
      Begin
        { FIXED BIN(p,q) avec partie fractionnaire : decimal equivalent }
        S^.Base := TB_FIXDEC;
        S^.P := (S^.P * 3 + 9) Div 10;
        S^.Q := (S^.AQ * 3 + 9) Div 10;
        If S^.Q > S^.P Then S^.P := S^.Q;
      End;
    End
    Else If S^.ADec And Not S^.AFixed Then
    Begin
      { DECIMAL seul : FLOAT DECIMAL(6) }
      S^.Base := TB_FLOAT;
      If S^.AP < 0 Then S^.P := 6 Else S^.P := S^.AP;
      If S^.P > 16 Then S^.P := 16;
      S^.Q := -1;
    End
    Else
    Begin
      S^.Base := TB_FIXDEC;
      If S^.AP < 0 Then S^.P := 5 Else S^.P := S^.AP;
      If S^.AQ < 0 Then S^.Q := 0 Else S^.Q := S^.AQ;
      If S^.P > 18 Then Begin ErrorAt(S^.Ln, S^.Cl, 'pr' + #130 + 'cision d' + #130 + 'cimale trop grande (18 au plus)'); S^.P := 18; End;
      If S^.P < 1 Then S^.P := 1;
      If S^.Q > S^.P Then S^.Q := S^.P;
    End;
  End
  Else If S^.Implicit Then SetDefaultImplicit(S)
  Else
  Begin
    { DECLARE X; : FIXED BINARY(15) }
    S^.Base := TB_FIXBIN; S^.P := 15;
  End;
End;

{ FIXED DEC(p,0) range dans un INTEGER ? }
Function IsIntSym(S : PPSym) : Boolean;
Begin
  IsIntSym := (S^.Base = TB_FIXBIN) Or ((S^.Base = TB_FIXDEC) And (S^.Q = 0) And (S^.P <= 9));
End;

Function IsStrSym(S : PPSym) : Boolean;
Begin
  IsStrSym := S^.Base In [TB_CHAR, TB_BIT, TB_PIC];
End;

Function ArrTypeOf(S : PPSym; Const Elem : String) : String; Forward;

{ type Modula-2 d'un element (sans les dimensions propres) }
Function ElemType(S : PPSym) : String;
Var B : TBuf; C : PPSym; N : LongInt; T : String;
Begin
  If S^.TypeName >= 0 Then Begin ElemType := PStrT(S^.TypeName); Exit; End;
  Case S^.Base Of
    TB_FIXBIN, TB_LABEL : T := 'INTEGER';
    TB_FIXDEC : If IsIntSym(S) Then T := 'INTEGER' Else T := 'LONGREAL';
    TB_FLOAT : T := 'LONGREAL';
    TB_PTR : T := 'ADDRESS';
    TB_CHAR, TB_BIT, TB_PIC :
      Begin
        N := S^.SLen;
        If N < 1 Then N := 1;
        If S^.Vary Then
          T := NamedTypeS('RECORD l : INTEGER; c : ARRAY [0..' + IStr(N - 1) + '] OF CHAR END')
        Else
          T := NamedTypeS('ARRAY [0..' + IStr(N - 1) + '] OF CHAR');
      End;
    TB_STRUCT :
      Begin
        BufInit(B);
        BufStr(B, 'RECORD ');
        C := S^.Child;
        While C <> Nil Do
        Begin
          BufStr(B, 'F' + IStr(C^.Idx) + ' : ');
          If C^.NDim > 0 Then
          Begin
            If C^.ArrType < 0 Then
            Begin
              T := ElemType(C);
              C^.ArrType := PStrAdd(ArrTypeOf(C, T));
            End;
            BufStr(B, PStrT(C^.ArrType));
          End
          Else BufStr(B, ElemType(C));
          If C^.Sib <> Nil Then BufStr(B, '; ');
          C := C^.Sib;
        End;
        BufStr(B, ' END');
        T := NamedType(B);
      End;
  Else
    T := 'INTEGER';
  End;
  S^.TypeName := PStrAdd(T);
  ElemType := T;
End;

{ type tableau d'un symbole a dimensions propres }
Function ArrTypeOf(S : PPSym; Const Elem : String) : String;
Var T : String; I : LongInt;
Begin
  T := 'ARRAY ';
  For I := 1 To S^.NDim Do
  Begin
    If I > 1 Then T := T + ',';
    T := T + '[' + IStr(S^.DLo[I]) + '..' + IStr(S^.DHi[I]) + ']';
  End;
  T := T + ' OF ' + Elem;
  ArrTypeOf := NamedTypeS(T);
End;

{ type complet (avec les dimensions propres) }
Function FullType(S : PPSym) : String;
Var E : String;
Begin
  E := ElemType(S);
  If S^.NDim = 0 Then Begin FullType := E; Exit; End;
  If S^.ArrType < 0 Then S^.ArrType := PStrAdd(ArrTypeOf(S, E));
  FullType := PStrT(S^.ArrType);
End;

Function PtrTypeOf(S : PPSym) : String;
Begin
  If S^.PtrType < 0 Then S^.PtrType := PStrAdd(NamedTypeS('POINTER TO ' + FullType(S)));
  PtrTypeOf := PStrT(S^.PtrType);
End;

{ ---------------- LIKE ---------------- }

Procedure CopyMembers(Dst, Src : PPSym; B : PPBlk);
Var C, N, SH : PPSym; SIdx : LongInt;
Begin
  C := Src^.Child;
  While C <> Nil Do
  Begin
    N := NewSym(C^.Name, SY_VAR, B);
    SIdx := N^.Idx; SH := N^.HNext;
    N^ := C^;    { attributs bruts }
    N^.Next := Nil; N^.HNext := SH;
    N^.Blk := B;
    N^.Parent := Dst; N^.Child := Nil; N^.LastChild := Nil; N^.Sib := Nil;
    N^.Done := False; N^.TypeName := -1; N^.ArrType := -1; N^.PtrType := -1;
    N^.Idx := SIdx;
    If Dst^.Child = Nil Then Dst^.Child := N Else Dst^.LastChild^.Sib := N;
    Dst^.LastChild := N;
    If C^.Child <> Nil Then CopyMembers(N, C, B);
    C := C^.Sib;
  End;
End;

{ ---------------- recherche des noms ---------------- }

{ les qualificatifs Q[1..NQ-1] apparaissent-ils (dans l'ordre) parmi les ancetres ? }
Function QualOk(S : PPSym; Var Q : Array Of LongInt; NQ : LongInt; Var Exact : Boolean) : Boolean;
Var I : LongInt; P : PPSym;
Begin
  I := NQ - 2;
  P := S^.Parent;
  Exact := True;
  While (I >= 0) And (P <> Nil) Do
  Begin
    If P^.Name = Q[I] Then Dec(I) Else Exact := False;
    P := P^.Parent;
  End;
  If P <> Nil Then Exact := False;
  QualOk := I < 0;
End;

{ nom qualifie Q[0..NQ-1] vu du bloc B : symbole ou Nil ; Amb : ambigu }
Function LookupQ(B : PPBlk; Var Q : Array Of LongInt; NQ : LongInt; Var Amb : Boolean) : PPSym;
Var S, Best, BestX : PPSym; NB, NX : LongInt; Ex : Boolean;
Begin
  Amb := False;
  LookupQ := Nil;
  While B <> Nil Do
  Begin
    Best := Nil; BestX := Nil; NB := 0; NX := 0;
    S := PHashTab[Q[NQ - 1] And (PHASH - 1)];
    While S <> Nil Do
    Begin
      If (S^.Name = Q[NQ - 1]) And (S^.Blk = B) Then
        If QualOk(S, Q, NQ, Ex) Then
        Begin
          If Ex Then Begin BestX := S; Inc(NX); End;
          Best := S; Inc(NB);
        End;
      S := S^.HNext;
    End;
    If NX = 1 Then Begin LookupQ := BestX; Exit; End;
    If NB >= 1 Then
    Begin
      If NB > 1 Then
      Begin
        { preferer un symbole de niveau 1 }
        S := PHashTab[Q[NQ - 1] And (PHASH - 1)];
        While S <> Nil Do
        Begin
          If (S^.Name = Q[NQ - 1]) And (S^.Blk = B) And (S^.Parent = Nil) And (NQ = 1) Then
          Begin LookupQ := S; Exit; End;
          S := S^.HNext;
        End;
        Amb := True;
      End;
      LookupQ := Best;
      Exit;
    End;
    B := B^.Parent;
  End;
End;

Function Lookup1(B : PPBlk; Nm : LongInt) : PPSym;
Var Q : Array[0..0] Of LongInt; Amb : Boolean;
Begin
  Q[0] := Nm;
  Lookup1 := LookupQ(B, Q, 1, Amb);
End;

{ bloc externe (procedure de niveau fichier) qui contient B }
Function OuterBlk(B : PPBlk) : PPBlk;
Begin
  While (B^.Parent <> Nil) And (B^.Parent <> FileBlk) Do B := B^.Parent;
  OuterBlk := B;
End;

{ ---------------- traitement des declarations d'un bloc ---------------- }

Procedure ResolveBlockDecls(B : PPBlk);
Var S, T, L : PPSym; I : LongInt; Amb : Boolean; Q : Array[0..15] Of LongInt; NQ, P : LongInt;
Begin
  { parametres : declares, sinon implicites }
  For I := 1 To B^.ParN Do
  Begin
    S := SymInBlk(B, B^.ParName[I]);
    If (S = Nil) Or (S^.Kind <> SY_VAR) Then
    Begin
      S := NewSym(B^.ParName[I], SY_VAR, B);
      S^.Ln := B^.Ln; S^.Cl := B^.Cl;
      S^.Implicit := True;
      WarnAt(B^.Ln, B^.Cl, 'param' + #138 + 'tre ''' + NameOf(B^.ParName[I]) + ''' non d' + #130 + 'clar' + #130 + ' : attributs implicites');
    End;
    S^.ParamNo := I;
    B^.ParSym[I] := S;
  End;
  { LIKE }
  S := B^.Syms;
  While S <> Nil Do
  Begin
    If (S^.ALikeNode <> 0) And (S^.Kind = SY_VAR) Then
    Begin
      NQ := 0;
      P := PN^[S^.ALikeNode].A;
      While (P <> 0) And (NQ < 16) Do Begin Q[NQ] := PN^[P].S; Inc(NQ); P := PN^[P].Nx; End;
      L := Nil;
      If NQ > 0 Then L := LookupQ(B, Q, NQ, Amb);
      If (L = Nil) Or (L^.Child = Nil) Then
        ErrorAt(S^.Ln, S^.Cl, 'LIKE : structure inconnue')
      Else If S^.Child <> Nil Then
        ErrorAt(S^.Ln, S^.Cl, 'LIKE sur une structure qui a d' + #130 + 'j' + #133 + ' des membres')
      Else
        CopyMembers(S, L, B);
    End;
    S := S^.Next;
  End;
  { attributs complets }
  S := B^.Syms;
  While S <> Nil Do
  Begin
    If S^.Name <> -1 Then
    Begin
      If (S^.Kind = SY_VAR) And (S^.Parent = Nil) Then CompleteSym(S);
    End;
    S := S^.Next;
  End;
  { les parametres ne peuvent etre STATIC, BASED, INITIAL }
  For I := 1 To B^.ParN Do
  Begin
    S := B^.ParSym[I];
    If S^.Kind <> SY_VAR Then
      ErrorAt(S^.Ln, S^.Cl, 'param' + #138 + 'tre ' + NameOf(S^.Name) + ' : fichiers, conditions et points d''entr' + #130 + 'e non admis comme param' + #138 + 'tres')
    Else If S^.AStatic Or S^.ABased Or (S^.AInitNode <> 0) Then
      ErrorAt(S^.Ln, S^.Cl, 'param' + #138 + 'tre ' + NameOf(S^.Name) + ' : STATIC, BASED et INITIAL interdits');
  End;
  { RETURNS }
  If B^.Ret <> Nil Then
  Begin
    B^.Ret^.Blk := B;
    CompleteSym(B^.Ret);
    If B^.Ret^.Base = TB_STRUCT Then ErrorAt(B^.Ln, B^.Cl, 'RETURNS : une structure ne peut ' + #136 + 'tre rendue');
    If B^.Ret^.NDim > 0 Then ErrorAt(B^.Ln, B^.Cl, 'RETURNS : un tableau ne peut ' + #136 + 'tre rendu');
    If B^.Ret^.SLen = -2 Then B^.Ret^.Vary := True;
  End;
End;

{ ---------------- recursion : graphe des appels ---------------- }

Var
  CallFrom, CallTo : PLongArr;
  CallN, CallCap : LongInt;

Procedure AddCall(A, B : LongInt);
Var I : LongInt;
Begin
  For I := 0 To CallN - 1 Do If (CallFrom^[I] = A) And (CallTo^[I] = B) Then Exit;
  If CallN + 1 >= CallCap Then
  Begin
    I := CallCap;
    Grow(Pointer(CallFrom), I, CallN + 2, 4);
    Grow(Pointer(CallTo), CallCap, CallN + 2, 4);
  End;
  CallFrom^[CallN] := A; CallTo^[CallN] := B;
  Inc(CallN);
End;

Procedure ScanCalls;
Var I : LongInt; S : PPSym; From : PPBlk;
Begin
  For I := 1 To PNCnt - 1 Do
    If PN^[I].K = NK_PART Then
    Begin
      If PN^[I].Blk = Nil Then Continue;
      S := Lookup1(PN^[I].Blk, PN^[I].S);
      If (S <> Nil) And (S^.Kind = SY_PROC) And (S^.Proc <> Nil) Then
      Begin
        From := PN^[I].Blk^.Owner;
        If From <> Nil Then AddCall(From^.Idx, S^.Proc^.Idx);
      End;
    End;
End;

Const
  MAXBLKS = 4096;

Var
  Seen : Array[0..MAXBLKS] Of Boolean;

Function Reaches(A, Target : LongInt) : Boolean;
Var I : LongInt;
Begin
  Reaches := False;
  For I := 0 To CallN - 1 Do
    If CallFrom^[I] = A Then
    Begin
      If CallTo^[I] = Target Then Begin Reaches := True; Exit; End;
      If Not Seen[CallTo^[I]] Then
      Begin
        Seen[CallTo^[I]] := True;
        If Reaches(CallTo^[I], Target) Then Begin Reaches := True; Exit; End;
      End;
    End;
End;

Procedure FindRecursion;
Var I, J : LongInt; B : PPBlk;
Begin
  ScanCalls;
  If PBlkCnt >= MAXBLKS Then Begin ErrorNoPos('trop de blocs'); Exit; End;
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    If B^.Kind <> BK_PROC Then Continue;
    For J := 0 To PBlkCnt Do Seen[J] := False;
    If Reaches(B^.Idx, B^.Idx) Then
    Begin
      B^.InCycle := True;
      B^.Recursive := True;
      If Not B^.MarkRec Then
        WarnAt(B^.Ln, B^.Cl, 'la proc' + #130 + 'dure ' + NameOf(B^.ProcSym^.Name) + ' est appel' + #130 + 'e r' + #130 + 'cursivement sans l''option RECURSIVE');
    End;
  End;
End;

{ une variable est-elle rangee au niveau du module ? }
Function SymGlobal(S : PPSym) : Boolean;
Var T : PPSym; B : PPBlk;
Begin
  T := TopOf(S);
  SymGlobal := False;
  If T^.Store In [ST_PARAM, ST_BASED] Then Exit;
  If T^.Store = ST_STATIC Then Begin SymGlobal := True; Exit; End;
  B := T^.Blk;
  If (B = Nil) Or (B = FileBlk) Then Begin SymGlobal := True; Exit; End;
  If B^.Owner = Nil Then Begin SymGlobal := True; Exit; End;
  SymGlobal := Not B^.Owner^.Recursive;
End;

{ ==================================================================== }
{ Partie P4 - PL/I : generation du Modula-2, valeurs et expressions    }
{ ==================================================================== }
{ Chaque expression PL/I devient une valeur TVal : un texte Modula-2   }
{ (entier, reel, booleen, adresse) ou, pour une chaine, un couple      }
{ (adresse, longueur). Les calculs qui ne tiennent pas dans une        }
{ expression Modula-2 (concatenation, SUBSTR, conversions en chaine,   }
{ appels de fonctions qui rendent une chaine...) sont faits par des    }
{ instructions emises juste avant l'instruction courante, dans des     }
{ variables temporaires (ti, tr, tb, ta/tl, tq) de la procedure        }
{ Modula-2. Les chaines temporaires vivent sur la pile de PL1LIB,      }
{ liberee apres chaque instruction (PlRel(mk)).                        }
{ ==================================================================== }

Const
  VK_NIL = 0; VK_I = 1; VK_R = 2; VK_B = 3; VK_S = 4; VK_T = 5; VK_P = 6;
  VK_AGG = 7; VK_FILE = 8;

  FR_DO = 1; FR_BODY = 2; FR_DISP = 3; FR_GROUP = 4; FR_DISPO = 5;

  MAXFR = 64;
  MAXLS = 256;
  MAXCTXU = 128;

Type
  TVal = Record
    K : LongInt;
    T, A, L, D : String;
    P, Q : LongInt;
    Dec, Pic, Vary, Lv, IsC, VParam : Boolean;
    CV : Double;
    SL : LongInt;
    CS : LongInt;
    Sym : PPSym;
  End;

  TFrame = Record
    Kind : LongInt;
    Node : LongInt;
    NeedProp : Boolean;
    LeaveCode, IterCode : LongInt;
  End;

  PCtx = ^TCtx;
  TCtx = Record
    Blk : PPBlk;
    Proc : PPBlk;
    Body, Nest, QDecl : TBuf;
    Ind : LongInt;
    NTi, NTr, NTb, NTa : LongInt;
    NTq : LongInt;
    IsMain, IsFunc, IsUnit : Boolean;
    Ret : PPSym;
    UsesJx, UsesMk, UsesOm : Boolean;
    NFr : LongInt;
    Fr : Array[1..MAXFR] Of TFrame;
    NLs : LongInt;
    Ls : Array[1..MAXLS] Of LongInt;
    NDisp : LongInt;
    Disp : Array[1..MAXLS] Of LongInt;
    NextCode : LongInt;
    InUnit : LongInt;
    NInl : LongInt;
    Inl : Array[1..MAXCTXU] Of LongInt;    { ON-units en ligne (noeuds NS_ON) }
    Parent : PCtx;
    Name : String;
    StrUsed, MayRaise : Boolean;
  End;

Var
  C : PCtx;
  PoolB : TBuf;
  PoolOfs, PoolLen : PLongArr;
  PoolN, PoolCap : LongInt;
  ArrCtxN : LongInt;
  ArrCtx : Array[1..MAXDIM] Of String[15];
  LoopVarN : LongInt;
  LoopVar : Array[1..MAXDIM] Of String[15];
  HasOn : Boolean;
  NUnits : LongInt;
  UnitNode : PLongArr;         { noeud NS_ON de chaque ON-unit }
  UnitKind : PLongArr;         { 1 module, 2 imbriquee, 3 en ligne }
  UnitOwner : PPtrArr;         { procedure proprietaire (PPBlk) }
  UnitCap : LongInt;
  UnitB : TBuf;                { ON-units de niveau module }
  NModUnits : LongInt;
  GenErrs : LongInt;

{ ---------------- emission ---------------- }

Procedure MEmit(Const S : String);
Var I : LongInt;
Begin
  For I := 1 To C^.Ind Do BufStr(C^.Body, '  ');
  BufStr(C^.Body, S);
  BufB(C^.Body, 10);
End;

Procedure EmitMark(N : LongInt);
Begin
  If N = 0 Then Exit;
  If (PN^[N].Ln <= 0) Then Exit;
  BufStr(C^.Body, '@' + IStr(PN^[N].Cl Shr 16) + ' ' + IStr(PN^[N].Ln) + ' ' + IStr(PN^[N].Cl And $FFFF));
  BufB(C^.Body, 10);
End;

Procedure BufAppendB(Var D, S : TBuf);
Var I : LongInt;
Begin
  BufNeed(D, S.Len);
  For I := 0 To S.Len - 1 Do D.P^[D.Len + I] := S.P^[I];
  Inc(D.Len, S.Len);
End;

Procedure BufLn(Var B : TBuf; Const S : String);
Begin
  BufStr(B, S);
  BufB(B, 10);
End;

{ ---------------- temporaires ---------------- }

Function NewTi : String;
Begin
  Inc(C^.NTi);
  NewTi := 'ti' + IStr(C^.NTi);
End;

Function NewTr : String;
Begin
  Inc(C^.NTr);
  NewTr := 'tr' + IStr(C^.NTr);
End;

Function NewTb : String;
Begin
  Inc(C^.NTb);
  NewTb := 'tb' + IStr(C^.NTb);
End;

{ couple adresse/longueur : 'ta<n>' et 'tl<n>' }
Function NewTa : LongInt;
Begin
  Inc(C^.NTa);
  NewTa := C^.NTa;
  C^.StrUsed := True;
End;

Function NewTq(Const Typ : String) : String;
Begin
  Inc(C^.NTq);
  BufLn(C^.QDecl, '  tq' + IStr(C^.NTq) + ' : ' + Typ + ';');
  NewTq := 'tq' + IStr(C^.NTq);
End;

{ ---------------- reserve des constantes ---------------- }

Function PoolAddB(Var B : TBuf; From, N : LongInt) : LongInt;
Var I, J, K : LongInt; Same : Boolean;
Begin
  For I := 0 To PoolN - 1 Do
    If PoolLen^[I] = N Then
    Begin
      Same := True;
      K := PoolOfs^[I];
      For J := 0 To N - 1 Do
        If PoolB.P^[K + J] <> B.P^[From + J] Then Begin Same := False; Break; End;
      If Same Then Begin PoolAddB := K; Exit; End;
    End;
  If PoolN + 1 >= PoolCap Then
  Begin
    I := PoolCap;
    Grow(Pointer(PoolOfs), I, PoolN + 2, 4);
    Grow(Pointer(PoolLen), PoolCap, PoolN + 2, 4);
  End;
  PoolOfs^[PoolN] := PoolB.Len;
  PoolLen^[PoolN] := N;
  Inc(PoolN);
  PoolAddB := PoolB.Len;
  For J := 0 To N - 1 Do BufB(PoolB, B.P^[From + J]);
End;

Function PoolAddS(Const S : String) : LongInt;
Var B : TBuf;
Begin
  BufInit(B);
  BufStr(B, S);
  PoolAddS := PoolAddB(B, 0, B.Len);
End;

Function PoolText(Ofs : LongInt) : String;
Begin
  If Ofs = 0 Then PoolText := 'KP' Else PoolText := 'KP + ' + IStr(Ofs);
End;

{ ---------------- valeurs ---------------- }

Procedure VInit(Var V : TVal);
Begin
  V.K := VK_NIL; V.T := ''; V.A := ''; V.L := ''; V.D := '';
  V.P := 0; V.Q := 0;
  V.Dec := False; V.Pic := False; V.Vary := False; V.Lv := False; V.IsC := False; V.VParam := False;
  V.CV := 0; V.SL := -1; V.CS := -1; V.Sym := Nil;
End;

Procedure VInt(Var V : TVal; Const T : String; P : LongInt);
Begin
  VInit(V);
  V.K := VK_I; V.T := T; V.P := P;
End;

Procedure VReal(Var V : TVal; Const T : String; P, Q : LongInt);
Begin
  VInit(V);
  V.K := VK_R; V.T := T; V.P := P; V.Q := Q;
End;

Procedure VBool(Var V : TVal; Const T : String);
Begin
  VInit(V);
  V.K := VK_B; V.T := T;
End;

Procedure VStr(Var V : TVal; Const A, L : String; SL : LongInt; Bit : Boolean);
Begin
  VInit(V);
  If Bit Then V.K := VK_T Else V.K := VK_S;
  V.A := A; V.L := L; V.SL := SL;
End;

Procedure VTa(Var V : TVal; N : LongInt; Bit : Boolean);
Begin
  VStr(V, 'ta' + IStr(N), 'tl' + IStr(N), -1, Bit);
End;

Function DecWidthOf(P : LongInt) : LongInt;
Begin
  DecWidthOf := (P * 3 + 9) Div 10;
End;

{ texte d'un reel pour Modula-2 }
Function RealLit(D : Double) : String;
Var S : String; I : LongInt;
Begin
  If (D = Int(D)) And (Abs(D) < 1.0E15) Then
  Begin
    Str(D:0:1, S);
  End
  Else
  Begin
    Str(D:0:15, S);
    { supprimer les zeros de fin }
    While (Length(S) > 1) And (S[Length(S)] = '0') And (Pos('.', S) > 0) And (S[Length(S) - 1] <> '.') Do Delete(S, Length(S), 1);
    If (Abs(D) < 1.0E-6) Or (Abs(D) >= 1.0E15) Then
    Begin
      Str(D:24, S);
      While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    End;
  End;
  If (Length(S) > 0) And (S[1] = '-') Then S := '(' + S + ')';
  RealLit := S;
End;

Function BoolTxt(B : Boolean) : String;
Begin
  If B Then BoolTxt := 'TRUE' Else BoolTxt := 'FALSE';
End;

Procedure Hoist(Var V : TVal); Forward;

{ ---------------- conversions de valeurs ---------------- }

Function NeedTemp(Const S : String) : Boolean;
Begin
  NeedTemp := Length(S) > 150;
End;

Procedure ToReal(Var V : TVal);
Begin
  Case V.K Of
    VK_I :
      Begin
        If V.IsC Then V.T := RealLit(V.CV)
        Else V.T := 'LFLOAT(' + V.T + ')';
        V.K := VK_R;
        If V.Dec Then Begin V.Q := 0; End
        Else Begin V.P := DecWidthOf(V.P); V.Q := 0; End;
        V.Dec := False;
      End;
    VK_R : ;
    VK_S :
      Begin
        V.T := 'PlS2R(' + V.A + ', ' + V.L + ')';
        V.K := VK_R; V.P := 15; V.Q := 0;
        C^.MayRaise := True;
      End;
    VK_T :
      Begin
        V.T := 'LFLOAT(PlB2I(' + V.A + ', ' + V.L + '))';
        V.K := VK_R; V.P := 10; V.Q := 0;
      End;
    VK_B :
      Begin
        V.T := 'LFLOAT(PlB2I(PlBA(' + V.T + '), 1))';
        V.K := VK_R; V.P := 1; V.Q := 0;
      End;
  Else
    V.T := '0.0'; V.K := VK_R; V.P := 15; V.Q := 0;
  End;
  V.Lv := False; V.Pic := False;
  If NeedTemp(V.T) Then Hoist(V);
End;

{ en nombre (entier ou reel) }
Procedure ToNum(Var V : TVal);
Begin
  Case V.K Of
    VK_I, VK_R : ;
    VK_T :
      Begin
        V.T := 'PlB2I(' + V.A + ', ' + V.L + ')';
        V.K := VK_I; V.P := 31;
        If V.SL > 0 Then V.P := V.SL;
      End;
    VK_B :
      Begin
        V.T := 'PlB2I(PlBA(' + V.T + '), 1)';
        V.K := VK_I; V.P := 1;
      End;
  Else
    ToReal(V);
  End;
  V.Pic := False;
End;

Procedure ToInt(Var V : TVal);
Begin
  ToNum(V);
  If V.K = VK_R Then
  Begin
    If V.IsC Then
    Begin
      V.T := IStr(Trunc(V.CV));
      If Trunc(V.CV) < 0 Then V.T := '(' + V.T + ')';
    End
    Else V.T := 'PlTrunc(' + V.T + ')';
    V.K := VK_I; V.P := 31;
  End;
  V.Lv := False;
End;

Procedure ToBool(Var V : TVal);
Begin
  Case V.K Of
    VK_B : ;
    VK_T, VK_S :
      Begin
        V.T := 'PlTrue(' + V.A + ', ' + V.L + ')';
      End;
    VK_I : V.T := '(' + V.T + ' # 0)';
    VK_R : V.T := '(' + V.T + ' # 0.0)';
    VK_P : V.T := '(' + V.T + ' # NIL)';
  Else
    V.T := 'FALSE';
  End;
  V.K := VK_B; V.Lv := False;
  If NeedTemp(V.T) Then Hoist(V);
End;

{ en chaine de caracteres }
Procedure ToStr(Var V : TVal);
Var N : LongInt;
Begin
  Case V.K Of
    VK_S : ;
    VK_T : V.K := VK_S;
    VK_I, VK_R :
      Begin
        If V.Pic Then
        Begin
          V.K := VK_S; V.Pic := False;
        End
        Else
        Begin
          N := NewTa;
          If V.K = VK_I Then
          Begin
            If V.Dec Then MEmit('PlCvD(LFLOAT(' + V.T + '), ' + IStr(V.P) + ', 0, ta' + IStr(N) + ', tl' + IStr(N) + ');')
            Else MEmit('PlCvI(' + V.T + ', ' + IStr(V.P) + ', ta' + IStr(N) + ', tl' + IStr(N) + ');');
          End
          Else If V.Q < 0 Then MEmit('PlCvF(' + V.T + ', ' + IStr(V.P) + ', ta' + IStr(N) + ', tl' + IStr(N) + ');')
          Else MEmit('PlCvD(' + V.T + ', ' + IStr(V.P) + ', ' + IStr(V.Q) + ', ta' + IStr(N) + ', tl' + IStr(N) + ');');
          VTa(V, N, False);
        End;
      End;
    VK_B :
      VStr(V, 'PlBA(' + V.T + ')', '1', 1, False);
    VK_P :
      Begin
        N := NewTa;
        MEmit('PlCvP(' + V.T + ', ta' + IStr(N) + ', tl' + IStr(N) + ');');
        VTa(V, N, False);
      End;
  Else
    VStr(V, 'KP', '0', 0, False);
  End;
  V.Lv := False;
End;

{ en chaine de bits }
Procedure ToBits(Var V : TVal);
Var N : LongInt;
Begin
  Case V.K Of
    VK_T : ;
    VK_B : VStr(V, 'PlBA(' + V.T + ')', '1', 1, True);
    VK_S :
      Begin
        N := NewTa;
        MEmit('PlCvCB(' + V.A + ', ' + V.L + ', ta' + IStr(N) + ', tl' + IStr(N) + ');');
        C^.MayRaise := True;
        VTa(V, N, True);
      End;
    VK_I, VK_R :
      Begin
        ToInt(V);
        N := NewTa;
        If V.P > 31 Then V.P := 31;
        MEmit('PlCvBit(' + V.T + ', ' + IStr(V.P) + ', ta' + IStr(N) + ', tl' + IStr(N) + ');');
        VTa(V, N, True);
        V.SL := V.P;
      End;
  Else
    VStr(V, 'KP', '0', 0, True);
  End;
  V.Lv := False;
End;

{ evaluation dans une variable temporaire (texte trop long, ou valeur a garder) }
Procedure Hoist(Var V : TVal);
Var T : String; N : LongInt;
Begin
  Case V.K Of
    VK_I : Begin T := NewTi; MEmit(T + ' := ' + V.T + ';'); V.T := T; End;
    VK_R : Begin T := NewTr; MEmit(T + ' := ' + V.T + ';'); V.T := T; End;
    VK_B : Begin T := NewTb; MEmit(T + ' := ' + V.T + ';'); V.T := T; End;
    VK_P : Begin Inc(C^.NTq); BufLn(C^.QDecl, '  tq' + IStr(C^.NTq) + ' : ADDRESS;'); T := 'tq' + IStr(C^.NTq); MEmit(T + ' := ' + V.T + ';'); V.T := T; End;
    VK_S, VK_T :
      Begin
        N := NewTa;
        MEmit('ta' + IStr(N) + ' := ' + V.A + '; tl' + IStr(N) + ' := ' + V.L + ';');
        V.A := 'ta' + IStr(N); V.L := 'tl' + IStr(N);
      End;
  End;
  V.Lv := False;
End;

{ copie d'une chaine sur la pile (valeur qui doit survivre a une affectation) }
Procedure StrCopy(Var V : TVal);
Var N : LongInt;
Begin
  If Not (V.K In [VK_S, VK_T]) Then Exit;
  N := NewTa;
  MEmit('PlCopyS(' + V.A + ', ' + V.L + ', ta' + IStr(N) + '); tl' + IStr(N) + ' := ' + V.L + ';');
  V.A := 'ta' + IStr(N); V.L := 'tl' + IStr(N);
  V.Lv := False;
End;

{ ---------------- references ---------------- }

Function GenExpr(N : LongInt) : TVal; Forward;
Procedure GenRef(N : LongInt; Var V : TVal; AsTarget : Boolean); Forward;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    VK_I, VK_R : KindName := 'arithm' + #130 + 'tique';
    VK_B, VK_T : KindName := 'bits';
    VK_S : KindName := 'caract' + #138 + 'res';
    VK_P : KindName := 'pointeur';
    VK_AGG : KindName := 'tableau ou structure';
    VK_FILE : KindName := 'fichier';
  Else
    KindName := '?';
  End;
End;

{ valeur d'un element scalaire designe par D }
Procedure ValOfDesig(S : PPSym; Const D : String; ParamStr : Boolean; Var V : TVal);
Var N : LongInt;
Begin
  VInit(V);
  V.D := D; V.Lv := True; V.Sym := S;
  Case S^.Base Of
    TB_FIXBIN, TB_LABEL :
      Begin V.K := VK_I; V.T := D; V.P := S^.P; End;
    TB_FIXDEC :
      If IsIntSym(S) Then Begin V.K := VK_I; V.T := D; V.P := S^.P; V.Dec := True; End
      Else Begin V.K := VK_R; V.T := D; V.P := S^.P; V.Q := S^.Q; End;
    TB_FLOAT : Begin V.K := VK_R; V.T := D; V.P := S^.P; V.Q := -1; End;
    TB_PTR : Begin V.K := VK_P; V.T := D; End;
    TB_CHAR, TB_BIT, TB_PIC :
      Begin
        If S^.Base = TB_BIT Then V.K := VK_T Else V.K := VK_S;
        V.Vary := S^.Vary;
        If ParamStr Then
        Begin
          V.VParam := True;
          If S^.Vary Then
          Begin
            V.A := D + ' + 4'; V.L := 'PlVLen(' + D + ')'; V.SL := -1;
          End
          Else
          Begin
            V.A := D; V.L := 'L' + Copy(D, 2, 10);
            If S^.SLen >= 0 Then V.SL := S^.SLen Else V.SL := -1;
          End;
        End
        Else If S^.Vary Then
        Begin
          V.A := 'ADR(' + D + '.c)'; V.L := D + '.l'; V.SL := -1;
        End
        Else
        Begin
          V.A := 'ADR(' + D + ')'; V.L := IStr(S^.SLen); V.SL := S^.SLen;
        End;
        If S^.Base = TB_PIC Then
        Begin
          V.Pic := True;
          V.K := VK_R; V.P := S^.P; V.Q := S^.Q;
          N := PoolAddS(PStrT(S^.PicPool));
          V.T := 'PlPicV(' + V.A + ', ' + PoolText(N) + ', ' + IStr(S^.PicLen) + ')';
        End;
      End;
    TB_STRUCT : Begin V.K := VK_AGG; V.T := D; End;
  Else
    V.K := VK_I; V.T := D; V.P := 15;
  End;
End;

{ sous-expression d'indice -> texte entier }
Function SubText(N : LongInt) : String;
Var V : TVal;
Begin
  V := GenExpr(N);
  If V.K = VK_AGG Then NErr(N, 'indice : un tableau n''est pas admis ici');
  ToInt(V);
  SubText := V.T;
End;

Procedure ArgErr(N : LongInt; Const Msg : String);
Begin
  NErr(N, Msg);
End;

{ chaine des parties d'une reference -> designateur Modula-2 de la cible.
  Rend la cible ; Subs : nombre d'indices fournis ; Need : nombre requis. }
Function RefDesig(R : LongInt; S : PPSym; Var D : String; Var ParamStr : Boolean; AllowLoops : Boolean; Var Loops : LongInt; Var Stop : PPSym) : Boolean;
Var Chain : Array[1..32] Of PPSym; NC, I, J, K, NS, Need, P, A, Lo, Hi : LongInt;
    Subs : Array[1..64] Of LongInt; T : PPSym; Sub, PtrT, Q : String; V : TVal; StarIdx : Boolean;
    AllStar : Boolean;
Begin
  RefDesig := False;
  ParamStr := False;
  Loops := 0;
  Stop := S;
  { chaine des niveaux : du sommet a la cible }
  NC := 0; T := S;
  While T <> Nil Do Begin If NC < 32 Then Begin Inc(NC); Chain[NC] := T; End; T := T^.Parent; End;
  For I := 1 To NC Div 2 Do Begin T := Chain[I]; Chain[I] := Chain[NC + 1 - I]; Chain[NC + 1 - I] := T; End;
  { indices fournis (toutes les parties) }
  NS := 0;
  P := PN^[R].A;
  While P <> 0 Do
  Begin
    A := PN^[P].A;
    While A <> 0 Do
    Begin
      If NS < 64 Then Begin Inc(NS); Subs[NS] := A; End;
      A := PN^[A].Nx;
    End;
    P := PN^[P].Nx;
  End;
  Need := 0;
  For I := 1 To NC Do Need := Need + Chain[I]^.NDim;
  { base }
  T := Chain[1];
  If T^.Store = ST_BASED Then
  Begin
    { pointeur : P -> X, sinon BASED(P) }
    If PN^[R].B <> 0 Then V := GenExpr(PN^[R].B)
    Else If T^.ABasedNode <> 0 Then
    Begin
      { evalue le pointeur dans le bloc de la declaration }
      V := GenExpr(T^.ABasedNode);
    End
    Else
    Begin
      NErr(R, NameOf(T^.Name) + ' : variable BASED sans pointeur (utiliser P -> ' + NameOf(T^.Name) + ')');
      VInit(V); V.K := VK_P; V.T := 'NIL';
    End;
    If V.K <> VK_P Then NErr(R, 'qualificatif de pointeur attendu');
    PtrT := PtrTypeOf(T);
    Q := NewTq(PtrT);
    MEmit(Q + ' := CAST(' + PtrT + ', ' + V.T + ');');
    D := Q + '^';
  End
  Else If PN^[R].B <> 0 Then
  Begin
    NErr(R, NameOf(T^.Name) + ' n''est pas BASED : qualification par pointeur interdite');
    D := 'V' + IStr(T^.Idx);
  End
  Else
  Begin
    D := 'V' + IStr(T^.Idx);
    If (T^.Store = ST_PARAM) And (T^.Child = Nil) And (T^.NDim = 0) And IsStrSym(T) Then ParamStr := True;
  End;
  If (NS > 0) And (NS <> Need) Then
  Begin
    NErr(R, 'nombre d''indices incorrect pour ' + NameOf(S^.Name) + ' (' + IStr(NS) + ' au lieu de ' + IStr(Need) + ')');
    NS := 0;
  End;
  K := 0;
  For I := 1 To NC Do
  Begin
    T := Chain[I];
    If I > 1 Then D := D + '.F' + IStr(T^.Idx);
    If T^.NDim > 0 Then
    Begin
      Sub := '';
      For J := 1 To T^.NDim Do
      Begin
        If J > 1 Then Sub := Sub + ', ';
        Inc(K);
        If NS > 0 Then
        Begin
          If PN^[Subs[K]].K = NK_STAR Then
          Begin
            NErr(Subs[K], 'indice * (section de tableau) non pris en charge');
            Sub := Sub + IStr(T^.DLo[J]);
          End
          Else
          Begin
            If (T^.Store = ST_PARAM) And T^.DStar Then
              Sub := Sub + SubText(Subs[K]) + ' - LO' + IStr(T^.Idx)
            Else
              Sub := Sub + SubText(Subs[K]);
          End;
        End
        Else If (ArrCtxN > 0) And (K <= ArrCtxN) And (ArrCtxN = Need) Then
        Begin
          If (T^.Store = ST_PARAM) And T^.DStar Then Sub := Sub + ArrCtx[K] + ' - LO' + IStr(T^.Idx)
          Else Sub := Sub + ArrCtx[K];
        End
        Else If AllowLoops Then
        Begin
          Q := NewTi;
          If LoopVarN < MAXDIM Then Begin Inc(LoopVarN); LoopVar[LoopVarN] := Q; End;
          If (T^.Store = ST_PARAM) And T^.DStar Then
          Begin
            MEmit('FOR ' + Q + ' := 0 TO INTEGER(HIGH(' + D + ')) DO');
          End
          Else
            MEmit('FOR ' + Q + ' := ' + IStr(T^.DLo[J]) + ' TO ' + IStr(T^.DHi[J]) + ' DO');
          Inc(C^.Ind);
          Inc(Loops);
          Sub := Sub + Q;
        End
        Else
        Begin
          { reference a tout le tableau }
          RefDesig := True;
          Stop := T;
          Exit;
        End;
      End;
      D := D + '[' + Sub + ']';
    End;
  End;
  If NeedTemp(D) Then
  Begin
    { designateur trop long : pointeur temporaire }
    If S^.Child = Nil Then
    Begin
      If (S^.NDim = 0) Then
      Begin
        PtrT := NamedTypeS('POINTER TO ' + ElemType(S));
        Q := NewTq(PtrT);
        MEmit(Q + ' := ADR(' + D + ');');
        D := Q + '^';
      End;
    End;
  End;
End;

Procedure CloseLoops(N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do
  Begin
    Dec(C^.Ind);
    MEmit('END;');
  End;
End;

{ ---------------- symboles predefinis ---------------- }

Function FileSymFor(Nm : LongInt) : PPSym;
Var S : PPSym;
Begin
  FileSymFor := Nil;
  If NameOf(Nm) = 'SYSIN' Then
  Begin
    If SysinSym = Nil Then
    Begin
      SysinSym := NewSym(Nm, SY_FILE, Nil);
      SysinSym^.FileId := 1; SysinSym^.Done := True; SysinSym^.Base := TB_FILE;
    End;
    FileSymFor := SysinSym;
  End
  Else If NameOf(Nm) = 'SYSPRINT' Then
  Begin
    If SysprintSym = Nil Then
    Begin
      SysprintSym := NewSym(Nm, SY_FILE, Nil);
      SysprintSym^.FileId := 2; SysprintSym^.Done := True; SysprintSym^.Base := TB_FILE;
    End;
    FileSymFor := SysprintSym;
  End;
End;

Function IsBuiltinName(Const W : String) : Boolean; Forward;
Function IsBuiltin0(Const W : String) : Boolean; Forward;

{ cree une variable implicite }
Function ImplicitSym(N : LongInt; Nm : LongInt) : PPSym;
Var B : PPBlk; S : PPSym; T : String;
Begin
  B := OuterBlk(C^.Blk);
  S := NewSym(Nm, SY_VAR, B);
  S^.Ln := PN^[N].Ln; S^.Cl := PN^[N].Cl;
  S^.Implicit := True;
  CompleteSym(S);
  If S^.Base = TB_FIXBIN Then T := 'FIXED BIN(15)' Else T := 'FLOAT DEC(6)';
  NWarn(N, '''' + NameOf(Nm) + ''' non d' + #130 + 'clar' + #130 + ' : ' + T + ' implicite');
  ImplicitSym := S;
End;

{ resolution du nom d'une reference }
Function ResolveRef(R : LongInt; Var Amb : Boolean) : PPSym;
Var Q : Array[0..15] Of LongInt; NQ, P : LongInt; S : PPSym;
Begin
  NQ := 0;
  P := PN^[R].A;
  While (P <> 0) And (NQ < 16) Do Begin Q[NQ] := PN^[P].S; Inc(NQ); P := PN^[P].Nx; End;
  S := LookupQ(C^.Blk, Q, NQ, Amb);
  If (S <> Nil) And (S^.Kind = SY_VAR) And Not S^.Done Then CompleteSym(TopOf(S));
  ResolveRef := S;
End;

{ ---------------- appels de procedures ---------------- }

Function ProcRetKind(B : PPBlk) : LongInt;
Var R : PPSym;
Begin
  R := B^.Ret;
  If R = Nil Then Begin ProcRetKind := VK_NIL; Exit; End;
  Case R^.Base Of
    TB_FIXBIN : ProcRetKind := VK_I;
    TB_FIXDEC : If IsIntSym(R) Then ProcRetKind := VK_I Else ProcRetKind := VK_R;
    TB_FLOAT : ProcRetKind := VK_R;
    TB_PTR : ProcRetKind := VK_P;
    TB_CHAR, TB_PIC : ProcRetKind := VK_S;
    TB_BIT : ProcRetKind := VK_T;
  Else
    ProcRetKind := VK_I;
  End;
End;

Function ProcName(B : PPBlk) : String;
Begin
  ProcName := 'P' + IStr(B^.ProcSym^.Idx);
End;

Procedure AssignTo(Var Tg : TVal; Var V : TVal; At : LongInt); Forward;

{ argument pour le parametre PS }
Function GenArg(PS : PPSym; A : LongInt) : String;
Var V, T : TVal; N : LongInt; S, Tm : String; Ok : Boolean; Loops : LongInt;
Begin
  GenArg := '';
  V := GenExpr(A);
  If (PS^.Child <> Nil) Or (PS^.NDim > 0) Then
  Begin
    { tableau ou structure : par reference, meme type }
    If V.K <> VK_AGG Then
    Begin
      NErr(A, 'argument : un tableau ou une structure est attendu pour ' + NameOf(PS^.Name));
      GenArg := 'V0';
      Exit;
    End;
    If PS^.DStar Then
    Begin
      If PS^.NDim > 1 Then NErr(A, 'param' + #138 + 'tre tableau (*) : une seule dimension prise en charge');
      If (V.Sym = Nil) Or (V.Sym^.NDim <> 1) Then
      Begin
        NErr(A, 'argument : tableau ' + #133 + ' une dimension attendu');
        GenArg := V.T + ', 1';
        Exit;
      End;
      If ElemType(V.Sym) <> ElemType(PS) Then
        NErr(A, 'argument : type des ' + #130 + 'l' + #130 + 'ments diff' + #130 + 'rent de celui du param' + #138 + 'tre ' + NameOf(PS^.Name));
      If (V.Sym^.Store = ST_PARAM) And V.Sym^.DStar Then
        GenArg := V.T + ', LO' + IStr(V.Sym^.Idx)
      Else
        GenArg := V.T + ', ' + IStr(V.Sym^.DLo[1]);
      Exit;
    End;
    If (V.Sym = Nil) Or (FullType(V.Sym) <> FullType(PS)) Then
      NErr(A, 'argument : tableau ou structure de type diff' + #130 + 'rent de celui du param' + #138 + 'tre ' + NameOf(PS^.Name));
    GenArg := V.T;
    Exit;
  End;
  If V.K = VK_AGG Then
  Begin
    NErr(A, 'argument : tableau ou structure inattendu pour ' + NameOf(PS^.Name));
    GenArg := '0';
    Exit;
  End;
  Case PS^.Base Of
    TB_CHAR, TB_BIT, TB_PIC :
      Begin
        If PS^.Vary Then
        Begin
          { adresse de l'article VARYING et longueur maximale }
          If V.Lv And V.Vary And (V.Sym <> Nil) And ((PS^.SLen = -2) Or (PS^.SLen = V.Sym^.SLen)) And ((V.K = VK_T) = (PS^.Base = TB_BIT)) Then
          Begin
            If V.VParam Then GenArg := V.D + ', L' + Copy(V.D, 2, 10)
            Else GenArg := 'ADR(' + V.D + '), ' + IStr(V.Sym^.SLen);
          End
          Else
          Begin
            If PS^.Base = TB_BIT Then ToBits(V) Else ToStr(V);
            N := PS^.SLen;
            If N < 0 Then
            Begin
              Tm := NewTi;
              MEmit(Tm + ' := ' + V.L + ';');
              V.L := Tm;
              S := 'PlTmpV(' + Tm + ', ' + V.A + ', ' + Tm + ')';
              GenArg := S + ', ' + Tm;
            End
            Else GenArg := 'PlTmpV(' + IStr(N) + ', ' + V.A + ', ' + V.L + '), ' + IStr(N);
            C^.StrUsed := True;
          End;
        End
        Else
        Begin
          Ok := V.Lv And Not V.Vary And Not V.Pic And ((V.K = VK_T) = (PS^.Base = TB_BIT)) And (V.K In [VK_S, VK_T]);
          If PS^.Base = TB_PIC Then Ok := V.Lv And V.Pic And (V.Sym <> Nil) And (V.Sym^.PicPool >= 0) And
             (PStrT(V.Sym^.PicPool) = PStrT(PS^.PicPool));
          If Ok And (PS^.SLen >= 0) And (V.SL <> PS^.SLen) Then Ok := False;
          If Ok Then GenArg := V.A + ', ' + V.L
          Else If PS^.Base = TB_PIC Then
          Begin
            ToReal(V);
            N := PoolAddS(PStrT(PS^.PicPool));
            Loops := NewTa;
            Tm := 'ta' + IStr(Loops);
            MEmit(Tm + ' := PlTmpS(' + IStr(PS^.SLen) + ', KP, 0, FALSE);');
            MEmit('PlPicE(' + V.T + ', ' + PoolText(N) + ', ' + IStr(PS^.PicLen) + ', ' + Tm + ');');
            GenArg := Tm + ', ' + IStr(PS^.SLen);
          End
          Else
          Begin
            If PS^.Base = TB_BIT Then ToBits(V) Else ToStr(V);
            If PS^.SLen >= 0 Then
            Begin
              S := 'PlTmpS(' + IStr(PS^.SLen) + ', ' + V.A + ', ' + V.L + ', ' + BoolTxt(PS^.Base = TB_BIT) + ')';
              GenArg := S + ', ' + IStr(PS^.SLen);
            End
            Else
            Begin
              Tm := NewTi;
              MEmit(Tm + ' := ' + V.L + ';');
              GenArg := 'PlTmpS(' + Tm + ', ' + V.A + ', ' + Tm + ', ' + BoolTxt(PS^.Base = TB_BIT) + '), ' + Tm;
            End;
            C^.StrUsed := True;
          End;
        End;
      End;
    TB_PTR :
      Begin
        If (V.K = VK_P) And V.Lv Then GenArg := V.T
        Else
        Begin
          If V.K <> VK_P Then NErr(A, 'argument : pointeur attendu pour ' + NameOf(PS^.Name));
          Hoist(V);
          GenArg := V.T;
        End;
      End;
  Else
    Begin
      { numerique : par reference si meme type Modula-2, sinon copie }
      If IsIntSym(PS) Then
      Begin
        If V.Lv And (V.K = VK_I) And Not V.Pic Then GenArg := V.T
        Else
        Begin
          VInit(T);
          T.K := VK_I; T.T := NewTi; T.P := PS^.P; T.Lv := True;
          T.Dec := PS^.Base = TB_FIXDEC;
          T.Sym := PS;
          AssignTo(T, V, A);
          GenArg := T.T;
        End;
      End
      Else
      Begin
        If V.Lv And (V.K = VK_R) And Not V.Pic Then GenArg := V.T
        Else
        Begin
          VInit(T);
          T.K := VK_R; T.T := NewTr; T.P := PS^.P; T.Q := PS^.Q; T.Lv := True;
          T.Sym := PS;
          AssignTo(T, V, A);
          GenArg := T.T;
        End;
      End;
    End;
  End;
End;

{ appel : texte "Pnn(args)" ; R : noeud de reference (arguments dans la derniere partie) }
Function GenCall(B : PPBlk; R : LongInt) : String;
Var P, A, I, NA : LongInt; S, Arg : String; HasParens : Boolean;
Begin
  P := PN^[R].A;
  While PN^[P].Nx <> 0 Do P := PN^[P].Nx;
  A := PN^[P].A;
  HasParens := PN^[P].Op = 1;
  NA := ListLen(A);
  If NA <> B^.ParN Then
    NErr(R, 'appel de ' + NameOf(B^.ProcSym^.Name) + ' : ' + IStr(NA) + ' argument(s) au lieu de ' + IStr(B^.ParN));
  S := ProcName(B);
  If B^.ParN > 0 Then
  Begin
    S := S + '(';
    I := 0;
    While (A <> 0) And (I < B^.ParN) Do
    Begin
      Inc(I);
      Arg := GenArg(B^.ParSym[I], A);
      If I > 1 Then S := S + ', ';
      S := S + Arg;
      If Length(S) > 200 Then
      Begin
        NErr(R, 'appel trop complexe (arguments trop longs) : utiliser des variables interm' + #130 + 'diaires');
        S := ProcName(B) + '(';
      End;
      A := PN^[A].Nx;
    End;
    S := S + ')';
  End
  Else If HasParens Then S := S + '()'
  Else If ProcRetKind(B) <> VK_NIL Then S := S + '()';
  C^.MayRaise := True;
  GenCall := S;
End;

{ appel de fonction dans une expression }
Procedure GenFuncCall(B : PPBlk; R : LongInt; Var V : TVal);
Var S : String; K, N : LongInt; RS : PPSym;
Begin
  S := GenCall(B, R);
  K := ProcRetKind(B);
  RS := B^.Ret;
  VInit(V);
  Case K Of
    VK_NIL :
      Begin
        NErr(R, NameOf(B^.ProcSym^.Name) + ' n''est pas une fonction (pas de RETURNS) : utiliser CALL');
        VInt(V, '0', 15);
      End;
    VK_I : Begin VInt(V, S, RS^.P); V.Dec := RS^.Base = TB_FIXDEC; End;
    VK_R : VReal(V, S, RS^.P, RS^.Q);
    VK_P : Begin V.K := VK_P; V.T := S; End;
    VK_S, VK_T :
      Begin
        MEmit(S + ';');
        N := NewTa;
        MEmit('PlRetGet(ta' + IStr(N) + ', tl' + IStr(N) + ');');
        VTa(V, N, K = VK_T);
        If (RS^.SLen >= 0) And Not RS^.Vary Then V.SL := RS^.SLen;
      End;
  End;
  If NeedTemp(V.T) Then Hoist(V);
End;


{ ---------------- references (suite) ---------------- }

Procedure GenBuiltin(Const W : String; R : LongInt; Args : LongInt; Var V : TVal); Forward;
Procedure GenExprDone(Var V : TVal); Forward;

Function LastPart(R : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := PN^[R].A;
  While (P <> 0) And (PN^[P].Nx <> 0) Do P := PN^[P].Nx;
  LastPart := P;
End;

{ procedure externe d'un ENTRY }
Function EntryProc(S : PPSym) : PPBlk;
Var T : PPSym;
Begin
  EntryProc := Nil;
  T := PHashTab[S^.Name And (PHASH - 1)];
  While T <> Nil Do
  Begin
    If (T^.Name = S^.Name) And (T^.Kind = SY_PROC) And (T^.Blk = FileBlk) Then
    Begin
      EntryProc := T^.Proc;
      Exit;
    End;
    T := T^.HNext;
  End;
End;

Procedure GenRefEx(N : LongInt; Var V : TVal; AsTarget, AllowLoops : Boolean; Var Loops : LongInt);
Var S, Stop : PPSym; Amb, Whole, PStr0 : Boolean; P, NP : LongInt; W, D : String; B : PPBlk;
Begin
  VInit(V);
  Loops := 0;
  S := ResolveRef(N, Amb);
  P := PN^[N].A;
  NP := ListLen(P);
  W := NameOf(PN^[P].S);
  If Amb Then NErr(N, 'r' + #130 + 'f' + #130 + 'rence ambigu' + #137 + ' : ' + W + ' (qualifier le nom)');
  If S = Nil Then
  Begin
    If NP = 1 Then
    Begin
      If (PN^[P].Op = 0) And (FileSymFor(PN^[P].S) <> Nil) Then
      Begin
        V.K := VK_FILE; V.P := FileSymFor(PN^[P].S)^.FileId;
        Exit;
      End;
      If IsBuiltinName(W) And ((PN^[P].Op = 1) Or IsBuiltin0(W)) Then
      Begin
        If AsTarget Then NErr(N, W + ' : fonction pr' + #130 + 'd' + #130 + 'finie, pas une variable');
        GenBuiltin(W, N, PN^[P].A, V);
        Exit;
      End;
      If PN^[P].Op = 1 Then
      Begin
        NErr(N, 'fonction ou tableau inconnu : ' + W);
        VInt(V, '0', 15);
        Exit;
      End;
      S := ImplicitSym(N, PN^[P].S);
    End
    Else
    Begin
      NErr(N, 'nom inconnu : ' + W + '...');
      VInt(V, '0', 15);
      Exit;
    End;
  End;
  Case S^.Kind Of
    SY_BUILTIN :
      Begin
        GenBuiltin(W, N, PN^[P].A, V);
        Exit;
      End;
    SY_PROC :
      Begin
        If AsTarget Then NErr(N, W + ' est une proc' + #130 + 'dure, pas une variable');
        GenFuncCall(S^.Proc, N, V);
        Exit;
      End;
    SY_ENTRY :
      Begin
        B := EntryProc(S);
        If B = Nil Then
        Begin
          NErr(N, 'proc' + #130 + 'dure externe introuvable : ' + W + ' (la compiler avec le programme)');
          VInt(V, '0', 15);
          Exit;
        End;
        GenFuncCall(B, N, V);
        Exit;
      End;
    SY_FILE :
      Begin
        V.K := VK_FILE; V.P := S^.FileId;
        Exit;
      End;
    SY_LABEL :
      Begin
        NErr(N, W + ' est une ' + #130 + 'tiquette');
        VInt(V, '0', 15);
        Exit;
      End;
    SY_COND :
      Begin
        NErr(N, W + ' est une condition');
        VInt(V, '0', 15);
        Exit;
      End;
  End;
  S^.Used := True;
  Whole := RefDesig(N, S, D, PStr0, AllowLoops, Loops, Stop);
  If Whole Then
  Begin
    V.K := VK_AGG; V.T := D; V.D := D; V.Sym := Stop; V.Lv := True;
    Exit;
  End;
  ValOfDesig(S, D, PStr0, V);
  If (S^.Child <> Nil) Then
  Begin
    V.K := VK_AGG; V.T := D; V.D := D; V.Sym := S; V.Lv := True;
  End;
End;

Procedure GenRef(N : LongInt; Var V : TVal; AsTarget : Boolean);
Var L : LongInt;
Begin
  GenRefEx(N, V, AsTarget, False, L);
End;

{ ---------------- constantes ---------------- }

Procedure GenNum(N : LongInt; Var V : TVal);
Var S, T : String; I, Dg, Fr : LongInt; D : Double; HasDot, HasE, AfterDot : Boolean;
Begin
  VInit(V);
  If PN^[N].Op = 3 Then
  Begin
    D := 0;
    For I := 1 To PStrL(PN^[N].S) Do D := D * 2 + (PStrCh(PN^[N].S, I - 1) - 48);
    If D > 2147483647.0 Then Begin NErr(N, 'constante binaire trop grande'); D := 0; End;
    VInt(V, IStr(Trunc(D)), PStrL(PN^[N].S));
    V.IsC := True; V.CV := D;
    Exit;
  End;
  S := PStrT(PN^[N].S);
  HasDot := Pos('.', S) > 0;
  HasE := (Pos('E', S) > 0) Or (Pos('e', S) > 0);
  D := StrToReal(S);
  Dg := 0; Fr := 0; AfterDot := False;
  For I := 1 To Length(S) Do
  Begin
    If S[I] In ['E', 'e'] Then Break;
    If S[I] = '.' Then AfterDot := True
    Else If S[I] In ['0'..'9'] Then
    Begin
      Inc(Dg);
      If AfterDot Then Inc(Fr);
    End;
  End;
  If Dg < 1 Then Dg := 1;
  If Not HasDot And Not HasE And (D <= 2147483647.0) Then
  Begin
    VInt(V, IStr(Trunc(D)), Dg);
    V.Dec := True;
    If V.P > 9 Then V.P := 9;
    V.IsC := True; V.CV := D;
    Exit;
  End;
  { reel : texte Modula-2 (chiffre avant et apres le point) }
  T := '';
  I := 1;
  If (S[1] = '.') Then T := '0';
  While (I <= Length(S)) And Not (S[I] In ['E', 'e']) Do
  Begin
    T := T + S[I];
    Inc(I);
  End;
  If Pos('.', T) = 0 Then T := T + '.0'
  Else If T[Length(T)] = '.' Then T := T + '0';
  If I <= Length(S) Then
  Begin
    T := T + 'E';
    Inc(I);
    While I <= Length(S) Do Begin T := T + S[I]; Inc(I); End;
  End;
  If HasE Then VReal(V, T, Dg, -1)
  Else VReal(V, T, Dg, Fr);
  If V.P > 16 Then V.P := 16;
  V.IsC := True; V.CV := D;
End;

Procedure GenStrConst(N : LongInt; Var V : TVal);
Var B : TBuf; I, J, K, Ofs : LongInt;
Begin
  BufInit(B);
  K := PN^[N].S;
  If PN^[N].C = 1 Then
  Begin
    For J := 1 To PN^[N].D Do
      For I := 0 To PStrL(K) - 1 Do BufB(B, PStrCh(K, I));
  End
  Else
    For I := 0 To PStrL(K) - 1 Do BufB(B, PStrCh(K, I));
  If B.Len = 0 Then Ofs := 0 Else Ofs := PoolAddB(B, 0, B.Len);
  VStr(V, PoolText(Ofs), IStr(B.Len), B.Len, PN^[N].Op = 1);
  V.CS := K;
End;

{ ---------------- operateurs ---------------- }

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function BinPrecOf(Var V : TVal) : LongInt;
Begin
  If V.Dec Then BinPrecOf := MinL(31, (V.P * 332 + 99) Div 100) Else BinPrecOf := V.P;
End;

Procedure ArithOp(Op : LongInt; Var L, R : TVal; N : LongInt; Var V : TVal);
Var OpS : String; P, Q, P1, Q1, P2, Q2 : LongInt; Cv : Double;
Begin
  If (L.K = VK_AGG) Or (R.K = VK_AGG) Then
  Begin
    NErr(N, 'op' + #130 + 'ration sur un tableau ou une structure entier hors d''une affectation de tableau');
    VInt(V, '0', 15);
    Exit;
  End;
  ToNum(L); ToNum(R);
  Case Op Of
    PK_PLUS : OpS := ' + ';
    PK_MINUS : OpS := ' - ';
  Else
    OpS := ' * ';
  End;
  If (L.K = VK_I) And (R.K = VK_I) Then
  Begin
    If L.Dec And R.Dec Then
    Begin
      If Op = PK_STAR Then P := L.P + R.P + 1 Else P := MaxL(L.P, R.P) + 1;
      If P > 9 Then
      Begin
        { risque de depassement d'un entier 32 bits : calcul en reel }
        ToReal(L); ToReal(R);
        ArithOp(Op, L, R, N, V);
        Exit;
      End;
      VInt(V, '', P); V.Dec := True;
    End
    Else
    Begin
      P1 := BinPrecOf(L); P2 := BinPrecOf(R);
      If Op = PK_STAR Then P := P1 + P2 + 1 Else P := MaxL(P1, P2) + 1;
      If P > 31 Then P := 31;
      VInt(V, '', P);
    End;
    If L.IsC And R.IsC Then
    Begin
      Case Op Of
        PK_PLUS : Cv := L.CV + R.CV;
        PK_MINUS : Cv := L.CV - R.CV;
      Else
        Cv := L.CV * R.CV;
      End;
      If Abs(Cv) < 2.0E9 Then
      Begin
        V.IsC := True; V.CV := Cv;
        V.T := IStr(Trunc(Cv));
        If Cv < 0 Then V.T := '(' + V.T + ')';
        Exit;
      End;
    End;
    V.T := '(' + L.T + OpS + R.T + ')';
  End
  Else
  Begin
    ToReal(L); ToReal(R);
    P1 := L.P; Q1 := L.Q; P2 := R.P; Q2 := R.Q;
    If (Q1 < 0) Or (Q2 < 0) Then
    Begin
      P := MaxL(P1, P2); Q := -1;
    End
    Else If Op = PK_STAR Then
    Begin
      P := MinL(15, P1 + P2 + 1); Q := Q1 + Q2;
      If Q > P Then Q := P;
    End
    Else
    Begin
      Q := MaxL(Q1, Q2);
      P := MinL(15, MaxL(P1 - Q1, P2 - Q2) + Q + 1);
      If Q > P Then Q := P;
    End;
    VReal(V, '(' + L.T + OpS + R.T + ')', P, Q);
    If L.IsC And R.IsC Then
    Begin
      Case Op Of
        PK_PLUS : Cv := L.CV + R.CV;
        PK_MINUS : Cv := L.CV - R.CV;
      Else
        Cv := L.CV * R.CV;
      End;
      V.IsC := True; V.CV := Cv;
      V.T := RealLit(Cv);
    End;
  End;
  If NeedTemp(V.T) Then Hoist(V);
End;

Procedure DivOp(Var L, R : TVal; N : LongInt; Var V : TVal);
Var P1, Q1, Q2, Q : LongInt; Fl : Boolean;
Begin
  If (L.K = VK_AGG) Or (R.K = VK_AGG) Then
  Begin
    NErr(N, 'op' + #130 + 'ration sur un tableau ou une structure entier hors d''une affectation de tableau');
    VInt(V, '0', 15);
    Exit;
  End;
  ToNum(L); ToNum(R);
  Fl := ((L.K = VK_R) And (L.Q < 0)) Or ((R.K = VK_R) And (R.Q < 0));
  If L.K = VK_I Then
  Begin
    If L.Dec Then P1 := L.P Else P1 := DecWidthOf(L.P);
    Q1 := 0;
  End
  Else Begin P1 := L.P; Q1 := L.Q; End;
  If R.K = VK_I Then Q2 := 0 Else Q2 := R.Q;
  ToReal(L); ToReal(R);
  If Fl Then VReal(V, 'PlDivR(' + L.T + ', ' + R.T + ')', MaxL(L.P, R.P), -1)
  Else
  Begin
    Q := 15 - P1 + Q1 - Q2;
    If Q < 0 Then Q := 0;
    If Q > 15 Then Q := 15;
    VReal(V, 'PlDivR(' + L.T + ', ' + R.T + ')', 15, Q);
  End;
  C^.MayRaise := True;
  If NeedTemp(V.T) Then Hoist(V);
End;

Procedure PowOp(Var L, R : TVal; N : LongInt; Var V : TVal);
Begin
  ToNum(L); ToNum(R);
  If (L.K = VK_I) And (R.K = VK_I) And R.IsC And (R.CV >= 0) Then
  Begin
    VInt(V, 'PlPowI(' + L.T + ', ' + R.T + ')', 31);
    If L.Dec Then Begin V.Dec := True; V.P := 9; End;
  End
  Else
  Begin
    ToReal(L); ToReal(R);
    VReal(V, 'PlPowR(' + L.T + ', ' + R.T + ')', MaxL(MaxL(L.P, R.P), 6), -1);
    If (L.Q >= 0) And (R.Q >= 0) And R.IsC And (R.CV = Int(R.CV)) And (R.CV >= 0) And (R.CV < 10) Then
    Begin
      { (fixe) ** n : reste fixe }
      V.Q := L.Q * Trunc(R.CV);
      V.P := MinL(15, (L.P + 1) * Trunc(R.CV) - 1);
      If V.P < 1 Then V.P := 1;
      If V.Q > V.P Then V.Q := V.P;
    End;
  End;
  C^.MayRaise := True;
  If NeedTemp(V.T) Then Hoist(V);
End;

Procedure CatOp(Var L, R : TVal; N : LongInt; Var V : TVal);
Var Bit : Boolean; K : LongInt;
Begin
  If (L.K = VK_AGG) Or (R.K = VK_AGG) Then
  Begin
    NErr(N, 'concat' + #130 + 'nation d''un tableau ou d''une structure');
    VStr(V, 'KP', '0', 0, False);
    Exit;
  End;
  Bit := (L.K In [VK_T, VK_B]) And (R.K In [VK_T, VK_B]);
  If Bit Then Begin ToBits(L); ToBits(R); End
  Else Begin ToStr(L); ToStr(R); End;
  K := NewTa;
  MEmit('PlCat(' + L.A + ', ' + L.L + ', ' + R.A + ', ' + R.L + ', ta' + IStr(K) + ', tl' + IStr(K) + ');');
  VTa(V, K, Bit);
  If (L.SL >= 0) And (R.SL >= 0) Then V.SL := L.SL + R.SL;
End;

Function CmpOpText(Op : LongInt) : String;
Begin
  Case Op Of
    PK_EQ : CmpOpText := ' = ';
    PK_NE : CmpOpText := ' # ';
    PK_LT : CmpOpText := ' < ';
    PK_GT : CmpOpText := ' > ';
    PK_LE, PK_NGT : CmpOpText := ' <= ';
    PK_GE, PK_NLT : CmpOpText := ' >= ';
  Else
    CmpOpText := ' = ';
  End;
End;

Procedure CmpOp(Op : LongInt; Var L, R : TVal; N : LongInt; Var V : TVal);
Var OpS : String; LS, RS : Boolean;
Begin
  OpS := CmpOpText(Op);
  If (L.K = VK_AGG) Or (R.K = VK_AGG) Then
  Begin
    NErr(N, 'comparaison d''un tableau ou d''une structure entier');
    VBool(V, 'FALSE');
    Exit;
  End;
  LS := (L.K In [VK_S, VK_T]) And Not L.Pic;
  RS := (R.K In [VK_S, VK_T]) And Not R.Pic;
  If (L.K = VK_P) Or (R.K = VK_P) Then
  Begin
    If (L.K <> VK_P) Or (R.K <> VK_P) Then NErr(N, 'comparaison d''un pointeur avec une valeur d''un autre type');
    If Not (Op In [PK_EQ, PK_NE]) Then NErr(N, 'les pointeurs ne se comparent que par = et ' + #170 + '=');
    VBool(V, '(' + L.T + OpS + R.T + ')');
  End
  Else If (LS Or (L.K = VK_B)) And (RS Or (R.K = VK_B)) And (LS Or RS) Then
  Begin
    If ((L.K = VK_T) Or (L.K = VK_B)) And ((R.K = VK_T) Or (R.K = VK_B)) Then
    Begin
      ToBits(L); ToBits(R);
      VBool(V, '(PlCmpB(' + L.A + ', ' + L.L + ', ' + R.A + ', ' + R.L + ')' + OpS + '0)');
    End
    Else
    Begin
      ToStr(L); ToStr(R);
      VBool(V, '(PlCmpS(' + L.A + ', ' + L.L + ', ' + R.A + ', ' + R.L + ')' + OpS + '0)');
    End;
  End
  Else If (L.K = VK_B) And (R.K = VK_B) Then
  Begin
    { booleens : FALSE < TRUE }
    If Op In [PK_EQ, PK_NE] Then VBool(V, '(' + L.T + OpS + R.T + ')')
    Else
    Begin
      ToNum(L); ToNum(R);
      VBool(V, '(' + L.T + OpS + R.T + ')');
    End;
  End
  Else
  Begin
    ToNum(L); ToNum(R);
    If (L.K = VK_I) And (R.K = VK_I) Then VBool(V, '(' + L.T + OpS + R.T + ')')
    Else
    Begin
      ToReal(L); ToReal(R);
      VBool(V, '(' + L.T + OpS + R.T + ')');
    End;
  End;
  If NeedTemp(V.T) Then Hoist(V);
End;

Procedure LogOp(Op : LongInt; Var L, R : TVal; N : LongInt; Var V : TVal);
Var K : LongInt;
Begin
  If ((L.K = VK_T) And (L.SL <> 1)) Or ((R.K = VK_T) And (R.SL <> 1)) Then
  Begin
    ToBits(L); ToBits(R);
    K := NewTa;
    If Op = PK_AND Then
      MEmit('PlBitOp(' + L.A + ', ' + L.L + ', ' + R.A + ', ' + R.L + ', 1, ta' + IStr(K) + ', tl' + IStr(K) + ');')
    Else
      MEmit('PlBitOp(' + L.A + ', ' + L.L + ', ' + R.A + ', ' + R.L + ', 2, ta' + IStr(K) + ', tl' + IStr(K) + ');');
    VTa(V, K, True);
    Exit;
  End;
  ToBool(L); ToBool(R);
  If Op = PK_AND Then VBool(V, '(' + L.T + ' AND ' + R.T + ')')
  Else VBool(V, '(' + L.T + ' OR ' + R.T + ')');
  If NeedTemp(V.T) Then Hoist(V);
End;

Function GenExpr(N : LongInt) : TVal;
Var V, L, R : TVal; K : LongInt;
Begin
  VInit(V);
  If N = 0 Then Begin VInt(V, '0', 15); GenExpr := V; Exit; End;
  Case PN^[N].K Of
    NK_NUM : GenNum(N, V);
    NK_STR : GenStrConst(N, V);
    NK_REF : GenRef(N, V, False);
    NK_UN :
      Begin
        V := GenExpr(PN^[N].A);
        Case PN^[N].Op Of
          PK_MINUS :
            Begin
              ToNum(V);
              If V.IsC Then
              Begin
                V.CV := -V.CV;
                If V.K = VK_I Then
                Begin
                  V.T := IStr(Trunc(V.CV));
                  If V.CV < 0 Then V.T := '(' + V.T + ')';
                End
                Else V.T := RealLit(V.CV);
              End
              Else V.T := '(-' + V.T + ')';
              V.Lv := False;
            End;
          PK_PLUS : Begin ToNum(V); V.Lv := False; End;
          PK_NOT :
            If (V.K = VK_T) And (V.SL <> 1) Then
            Begin
              K := NewTa;
              MEmit('PlBitNot(' + V.A + ', ' + V.L + ', ta' + IStr(K) + ', tl' + IStr(K) + ');');
              L := V;
              VTa(V, K, True);
              V.SL := L.SL;
            End
            Else
            Begin
              ToBool(V);
              V.T := '(NOT ' + V.T + ')';
            End;
        End;
      End;
    NK_BIN :
      Begin
        L := GenExpr(PN^[N].A);
        { les chaines calculees a gauche doivent survivre a l'evaluation de droite }
        R := GenExpr(PN^[N].B);
        Case PN^[N].Op Of
          PK_PLUS, PK_MINUS, PK_STAR : ArithOp(PN^[N].Op, L, R, N, V);
          PK_SLASH : DivOp(L, R, N, V);
          PK_POW : PowOp(L, R, N, V);
          PK_CAT : CatOp(L, R, N, V);
          PK_EQ, PK_NE, PK_LT, PK_GT, PK_LE, PK_GE, PK_NLT, PK_NGT : CmpOp(PN^[N].Op, L, R, N, V);
          PK_AND, PK_OR : LogOp(PN^[N].Op, L, R, N, V);
        Else
          NErr(N, 'op' + #130 + 'rateur inconnu');
        End;
      End;
    NK_STAR :
      Begin
        NErr(N, '* inattendu');
        VInt(V, '0', 15);
      End;
  Else
    NErr(N, 'expression attendue');
    VInt(V, '0', 15);
  End;
  GenExpr := V;
End;

{ ---------------- fonctions predefinies ---------------- }

Const
  BI_NAMES1 = ' SUBSTR INDEX LENGTH MAXLENGTH TRIM LTRIM RTRIM VERIFY SEARCH TRANSLATE REPEAT COPY REVERSE UPPERCASE LOWERCASE CHARACTER CHAR BIT CENTER CENTRE LEFT RIGHT HIGH LOW BOOL STRING RANK BYTE TALLY ';
  BI_NAMES2 = ' DATE TIME DATETIME ABS MOD REM MAX MIN SIGN ROUND TRUNC FLOOR CEIL FIXED FLOAT BINARY BIN DECIMAL DEC PRECISION PREC MULTIPLY DIVIDE ADD SUBTRACT SQRT EXP LOG LOG10 LOG2 SIN COS TAN ';
  BI_NAMES3 = ' ASIN ACOS ATAN SINH COSH TANH SIND COSD TAND ATAND ATANH RANDOM HBOUND LBOUND DIM SUM PROD ADDR NULL SYSNULL SIZE STORAGE STG CURRENTSIZE CSTG ONCODE ONFILE ONCHAR ONSOURCE PLIRETV SYSPARM ';
  BI_ZERO = ' DATE TIME DATETIME NULL SYSNULL ONCODE ONFILE ONCHAR ONSOURCE RANDOM PLIRETV SYSPARM ';

Function IsBuiltinName(Const W : String) : Boolean;
Var K : String;
Begin
  K := ' ' + W + ' ';
  IsBuiltinName := (Pos(K, BI_NAMES1) > 0) Or (Pos(K, BI_NAMES2) > 0) Or (Pos(K, BI_NAMES3) > 0);
End;

Function IsBuiltin0(Const W : String) : Boolean;
Begin
  IsBuiltin0 := Pos(' ' + W + ' ', BI_ZERO) > 0;
End;

Function ArgN(Args, I : LongInt) : LongInt;
Begin
  While (Args <> 0) And (I > 1) Do Begin Args := PN^[Args].Nx; Dec(I); End;
  ArgN := Args;
End;

Function StrArg(Args, I : LongInt; KeepBits : Boolean) : TVal;
Var V : TVal;
Begin
  V := GenExpr(ArgN(Args, I));
  If V.K = VK_AGG Then
  Begin
    NErr(ArgN(Args, I), 'argument : un tableau ou une structure n''est pas admis ici');
    VStr(V, 'KP', '0', 0, False);
  End;
  If KeepBits And (V.K In [VK_T, VK_B]) Then ToBits(V) Else ToStr(V);
  StrArg := V;
End;

Function IntArg(Args, I : LongInt) : TVal;
Var V : TVal;
Begin
  V := GenExpr(ArgN(Args, I));
  If V.K = VK_AGG Then
  Begin
    NErr(ArgN(Args, I), 'argument : un tableau ou une structure n''est pas admis ici');
    VInt(V, '0', 15);
  End;
  ToInt(V);
  IntArg := V;
End;

Function NumArg(Args, I : LongInt) : TVal;
Var V : TVal;
Begin
  V := GenExpr(ArgN(Args, I));
  If V.K = VK_AGG Then
  Begin
    NErr(ArgN(Args, I), 'argument : un tableau ou une structure n''est pas admis ici');
    VInt(V, '0', 15);
  End;
  ToNum(V);
  NumArg := V;
End;

Function ConstArg(Args, I : LongInt; Def : LongInt) : LongInt;
Var V : LongInt;
Begin
  If ArgN(Args, I) = 0 Then Begin ConstArg := Def; Exit; End;
  If Not PConstInt(ArgN(Args, I), V) Then
  Begin
    NErr(ArgN(Args, I), 'constante enti' + #138 + 're attendue');
    V := Def;
  End;
  ConstArg := V;
End;

Procedure NeedArgs(R : LongInt; Const W : String; NA, Lo, Hi : LongInt);
Begin
  If (NA < Lo) Or (NA > Hi) Then
  Begin
    If Lo = Hi Then NErr(R, W + ' : ' + IStr(Lo) + ' argument(s) attendu(s)')
    Else NErr(R, W + ' : de ' + IStr(Lo) + ' ' + #133 + ' ' + IStr(Hi) + ' arguments attendus');
  End;
End;

Procedure StrResult(Var V : TVal; K : LongInt; Bit : Boolean);
Begin
  VTa(V, K, Bit);
End;

Function TaArgs(K : LongInt) : String;
Begin
  TaArgs := 'ta' + IStr(K) + ', tl' + IStr(K);
End;

{ bornes d'une dimension (1..) d'un agregat }
Procedure DimBounds(Var A : TVal; Dm : LongInt; R : LongInt; Var Lo, Hi : String);
Var Chain : Array[1..32] Of PPSym; NC, I, J, K : LongInt; T : PPSym;
Begin
  Lo := '1'; Hi := '1';
  If (A.K <> VK_AGG) Or (A.Sym = Nil) Then
  Begin
    NErr(R, 'tableau attendu');
    Exit;
  End;
  NC := 0; T := A.Sym;
  While T <> Nil Do Begin If NC < 32 Then Begin Inc(NC); Chain[NC] := T; End; T := T^.Parent; End;
  K := 0;
  For I := NC DownTo 1 Do
    For J := 1 To Chain[I]^.NDim Do
    Begin
      Inc(K);
      If K = Dm Then
      Begin
        T := Chain[I];
        If (T^.Store = ST_PARAM) And T^.DStar Then
        Begin
          Lo := 'LO' + IStr(T^.Idx);
          Hi := '(LO' + IStr(T^.Idx) + ' + INTEGER(HIGH(' + A.D + ')))';
        End
        Else
        Begin
          Lo := IStr(T^.DLo[J]); Hi := IStr(T^.DHi[J]);
        End;
        Exit;
      End;
    End;
  NErr(R, 'dimension ' + IStr(Dm) + ' inexistante');
End;

Procedure GenMathF(F : LongInt; Args : LongInt; Var V : TVal);
Var A : TVal; P : LongInt;
Begin
  A := NumArg(Args, 1);
  P := A.P;
  If (A.K = VK_I) Then P := DecWidthOf(A.P);
  If A.Dec Then P := A.P;
  If P < 6 Then P := 6;
  ToReal(A);
  VReal(V, 'PlMath(' + IStr(F) + ', ' + A.T + ')', P, -1);
  C^.MayRaise := True;
End;

{ SUM, PROD : boucle sur les elements }
Procedure GenAggFold(R, Args : LongInt; IsSum : Boolean; Var V : TVal);
Var A, E : TVal; Loops : LongInt; T, Op : String; IsInt : Boolean; S : PPSym; Amb : Boolean;
Begin
  If (ArgN(Args, 1) = 0) Or (PN^[ArgN(Args, 1)].K <> NK_REF) Then
  Begin
    NErr(R, 'SUM, PROD : un tableau est attendu');
    VInt(V, '0', 15);
    Exit;
  End;
  S := ResolveRef(ArgN(Args, 1), Amb);
  IsInt := (S <> Nil) And (S^.Kind = SY_VAR) And (S^.Child = Nil) And IsIntSym(S);
  If IsInt Then T := NewTi Else T := NewTr;
  If IsSum Then Op := ' + ' Else Op := ' * ';
  If IsInt Then
  Begin
    If IsSum Then MEmit(T + ' := 0;') Else MEmit(T + ' := 1;');
  End
  Else
  Begin
    If IsSum Then MEmit(T + ' := 0.0;') Else MEmit(T + ' := 1.0;');
  End;
  GenRefEx(ArgN(Args, 1), E, False, True, Loops);
  If E.K = VK_AGG Then NErr(R, 'SUM, PROD : tableau de structures non admis');
  If IsInt Then ToInt(E) Else ToReal(E);
  MEmit(T + ' := ' + T + Op + E.T + ';');
  CloseLoops(Loops);
  If IsInt Then VInt(V, T, 31) Else VReal(V, T, 15, -1);
  If Not IsInt And (S <> Nil) And (S^.Kind = SY_VAR) Then
  Begin
    If S^.Q >= 0 Then Begin V.Q := S^.Q; V.P := 15; End Else V.P := S^.P;
  End;
  If IsInt And (S <> Nil) And (S^.Base = TB_FIXDEC) Then Begin V.Dec := True; V.P := 9; End;
End;

Procedure GenBuiltin(Const W : String; R : LongInt; Args : LongInt; Var V : TVal);
Var NA, K, F, I, P, Q, Ofs : LongInt; A, B, D, E : TVal; S, T, Lo, Hi : String; Bit : Boolean;
    MArgs : Array[1..16] Of TVal;
Begin
  VInit(V);
  NA := ListLen(Args);
  If W = 'SUBSTR' Then
  Begin
    NeedArgs(R, W, NA, 2, 3);
    A := StrArg(Args, 1, True);
    B := IntArg(Args, 2);
    If NA >= 3 Then D := IntArg(Args, 3) Else VInt(D, '(-1)', 15);
    K := NewTa;
    MEmit('PlSubstr(' + A.A + ', ' + A.L + ', ' + B.T + ', ' + D.T + ', ' + TaArgs(K) + ');');
    StrResult(V, K, A.K = VK_T);
    If (NA >= 3) And D.IsC Then V.SL := Trunc(D.CV);
    C^.MayRaise := True;
  End
  Else If (W = 'INDEX') Or (W = 'VERIFY') Or (W = 'SEARCH') Then
  Begin
    NeedArgs(R, W, NA, 2, 3);
    A := StrArg(Args, 1, True);
    B := StrArg(Args, 2, True);
    If NA >= 3 Then D := IntArg(Args, 3) Else VInt(D, '1', 15);
    If W = 'INDEX' Then S := 'PlIndex(' Else If W = 'VERIFY' Then S := 'PlVerify(' Else S := 'PlSearch(';
    VInt(V, S + A.A + ', ' + A.L + ', ' + B.A + ', ' + B.L + ', ' + D.T + ')', 15);
  End
  Else If W = 'TALLY' Then
  Begin
    NeedArgs(R, W, NA, 2, 2);
    A := StrArg(Args, 1, True);
    B := StrArg(Args, 2, True);
    VInt(V, 'PlTally(' + A.A + ', ' + A.L + ', ' + B.A + ', ' + B.L + ')', 15);
  End
  Else If W = 'LENGTH' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := StrArg(Args, 1, True);
    VInt(V, A.L, 15);
    If A.SL >= 0 Then Begin V.IsC := (A.L = IStr(A.SL)); V.CV := A.SL; End;
  End
  Else If W = 'MAXLENGTH' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := GenExpr(ArgN(Args, 1));
    If A.Lv And (A.Sym <> Nil) And IsStrSym(A.Sym) Then
    Begin
      If A.VParam Then VInt(V, 'L' + Copy(A.D, 2, 10), 15)
      Else VInt(V, IStr(A.Sym^.SLen), 15);
    End
    Else
    Begin
      ToStr(A);
      VInt(V, A.L, 15);
    End;
  End
  Else If (W = 'TRIM') Or (W = 'LTRIM') Or (W = 'RTRIM') Then
  Begin
    If W = 'TRIM' Then NeedArgs(R, W, NA, 1, 3) Else NeedArgs(R, W, NA, 1, 1);
    A := StrArg(Args, 1, False);
    K := NewTa;
    If NA >= 2 Then
    Begin
      B := StrArg(Args, 2, False);
      If NA >= 3 Then D := StrArg(Args, 3, False) Else VStr(D, 'KP', '(-1)', 0, False);
      MEmit('PlTrim3(' + A.A + ', ' + A.L + ', ' + B.A + ', ' + B.L + ', ' + D.A + ', ' + D.L + ', ' + TaArgs(K) + ');');
    End
    Else
    Begin
      If W = 'TRIM' Then F := 0 Else If W = 'LTRIM' Then F := 1 Else F := 2;
      MEmit('PlTrim(' + A.A + ', ' + A.L + ', ' + IStr(F) + ', ' + TaArgs(K) + ');');
    End;
    StrResult(V, K, False);
  End
  Else If W = 'TRANSLATE' Then
  Begin
    NeedArgs(R, W, NA, 2, 3);
    A := StrArg(Args, 1, False);
    B := StrArg(Args, 2, False);
    If NA >= 3 Then D := StrArg(Args, 3, False) Else VStr(D, 'KP', '(-1)', 0, False);
    K := NewTa;
    MEmit('PlTransl(' + A.A + ', ' + A.L + ', ' + B.A + ', ' + B.L + ', ' + D.A + ', ' + D.L + ', ' + TaArgs(K) + ');');
    StrResult(V, K, False);
  End
  Else If (W = 'REPEAT') Or (W = 'COPY') Then
  Begin
    NeedArgs(R, W, NA, 2, 2);
    A := StrArg(Args, 1, True);
    B := IntArg(Args, 2);
    K := NewTa;
    If W = 'REPEAT' Then
      MEmit('PlRepeat(' + A.A + ', ' + A.L + ', ' + B.T + ' + 1, ' + TaArgs(K) + ');')
    Else
      MEmit('PlRepeat(' + A.A + ', ' + A.L + ', ' + B.T + ', ' + TaArgs(K) + ');');
    StrResult(V, K, A.K = VK_T);
  End
  Else If W = 'REVERSE' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := StrArg(Args, 1, True);
    K := NewTa;
    MEmit('PlRev(' + A.A + ', ' + A.L + ', ' + TaArgs(K) + ');');
    StrResult(V, K, A.K = VK_T);
  End
  Else If (W = 'UPPERCASE') Or (W = 'LOWERCASE') Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := StrArg(Args, 1, False);
    K := NewTa;
    MEmit('PlCase(' + A.A + ', ' + A.L + ', ' + BoolTxt(W = 'UPPERCASE') + ', ' + TaArgs(K) + ');');
    StrResult(V, K, False);
  End
  Else If (W = 'CHARACTER') Or (W = 'CHAR') Or (W = 'BIT') Then
  Begin
    NeedArgs(R, W, NA, 1, 2);
    Bit := W = 'BIT';
    A := GenExpr(ArgN(Args, 1));
    If Bit Then ToBits(A) Else ToStr(A);
    If NA >= 2 Then
    Begin
      B := IntArg(Args, 2);
      T := NewTi;
      MEmit(T + ' := ' + B.T + ';');
      K := NewTa;
      MEmit('ta' + IStr(K) + ' := PlTmpS(' + T + ', ' + A.A + ', ' + A.L + ', ' + BoolTxt(Bit) + '); tl' + IStr(K) + ' := ' + T + ';');
      StrResult(V, K, Bit);
      If B.IsC Then V.SL := Trunc(B.CV);
    End
    Else V := A;
  End
  Else If (W = 'CENTER') Or (W = 'CENTRE') Or (W = 'LEFT') Or (W = 'RIGHT') Then
  Begin
    NeedArgs(R, W, NA, 2, 3);
    A := StrArg(Args, 1, False);
    B := IntArg(Args, 2);
    If NA >= 3 Then D := StrArg(Args, 3, False)
    Else Begin Ofs := PoolAddS(' '); VStr(D, PoolText(Ofs), '1', 1, False); End;
    If W = 'LEFT' Then F := 0 Else If W = 'RIGHT' Then F := 1 Else F := 2;
    K := NewTa;
    MEmit('PlJust(' + A.A + ', ' + A.L + ', ' + B.T + ', ' + IStr(F) + ', ' + D.A + ', ' + D.L + ', ' + TaArgs(K) + ');');
    StrResult(V, K, False);
    If B.IsC Then V.SL := Trunc(B.CV);
  End
  Else If (W = 'HIGH') Or (W = 'LOW') Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    B := IntArg(Args, 1);
    K := NewTa;
    If W = 'HIGH' Then MEmit('PlFill(255, ' + B.T + ', ' + TaArgs(K) + ');')
    Else MEmit('PlFill(0, ' + B.T + ', ' + TaArgs(K) + ');');
    StrResult(V, K, False);
  End
  Else If W = 'BYTE' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    B := IntArg(Args, 1);
    K := NewTa;
    MEmit('PlFill(' + B.T + ', 1, ' + TaArgs(K) + ');');
    StrResult(V, K, False);
    V.SL := 1;
  End
  Else If W = 'BOOL' Then
  Begin
    NeedArgs(R, W, NA, 3, 3);
    A := StrArg(Args, 1, True); ToBits(A);
    B := StrArg(Args, 2, True); ToBits(B);
    D := StrArg(Args, 3, True); ToBits(D);
    K := NewTa;
    MEmit('PlBool(' + A.A + ', ' + A.L + ', ' + B.A + ', ' + B.L + ', ' + D.A + ', ' + D.L + ', ' + TaArgs(K) + ');');
    StrResult(V, K, True);
  End
  Else If W = 'STRING' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := GenExpr(ArgN(Args, 1));
    If A.K = VK_AGG Then VStr(V, 'ADR(' + A.D + ')', 'INTEGER(SIZE(' + A.D + '))', -1, False)
    Else Begin ToStr(A); V := A; End;
  End
  Else If W = 'RANK' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := StrArg(Args, 1, False);
    VInt(V, 'PlRank(' + A.A + ', ' + A.L + ')', 15);
  End
  Else If (W = 'DATE') Or (W = 'TIME') Or (W = 'DATETIME') Then
  Begin
    If W = 'DATE' Then F := 1 Else If W = 'TIME' Then F := 2 Else F := 3;
    K := NewTa;
    MEmit('PlDate(' + IStr(F) + ', ' + TaArgs(K) + ');');
    StrResult(V, K, False);
    If F = 1 Then V.SL := 6 Else If F = 2 Then V.SL := 9 Else V.SL := 17;
  End
  Else If W = 'SYSPARM' Then
  Begin
    K := NewTa;
    MEmit('PlParm(' + TaArgs(K) + ');');
    StrResult(V, K, False);
  End
  Else If (W = 'ONFILE') Then
  Begin
    K := NewTa;
    MEmit('PlOnFile(' + TaArgs(K) + ');');
    StrResult(V, K, False);
  End
  Else If (W = 'ONCHAR') Or (W = 'ONSOURCE') Then
    VStr(V, 'KP', '0', 0, False)
  Else If W = 'ONCODE' Then VInt(V, 'PlOnCode()', 15)
  Else If W = 'PLIRETV' Then VInt(V, '0', 31)
  Else If W = 'ABS' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := NumArg(Args, 1);
    V := A; V.Lv := False; V.Pic := False;
    If A.K = VK_I Then V.T := 'ABS(' + A.T + ')'
    Else V.T := 'PlMath(18, ' + A.T + ')';
    V.IsC := False;
  End
  Else If (W = 'MOD') Or (W = 'REM') Then
  Begin
    NeedArgs(R, W, NA, 2, 2);
    A := NumArg(Args, 1);
    B := NumArg(Args, 2);
    If (A.K = VK_I) And (B.K = VK_I) Then
    Begin
      If W = 'MOD' Then VInt(V, 'PlModI(' + A.T + ', ' + B.T + ')', MaxL(BinPrecOf(A), BinPrecOf(B)))
      Else VInt(V, 'PlRemI(' + A.T + ', ' + B.T + ')', MaxL(BinPrecOf(A), BinPrecOf(B)));
      If A.Dec And B.Dec Then Begin V.Dec := True; V.P := MaxL(A.P, B.P); End;
    End
    Else
    Begin
      P := MaxL(A.P, B.P); Q := MaxL(A.Q, B.Q);
      If A.K = VK_I Then Q := MaxL(0, B.Q);
      If B.K = VK_I Then Q := MaxL(0, A.Q);
      If ((A.K = VK_R) And (A.Q < 0)) Or ((B.K = VK_R) And (B.Q < 0)) Then Q := -1;
      ToReal(A); ToReal(B);
      If W = 'MOD' Then VReal(V, 'PlModR(' + A.T + ', ' + B.T + ')', P, Q)
      Else VReal(V, 'PlRemR(' + A.T + ', ' + B.T + ')', P, Q);
    End;
    C^.MayRaise := True;
  End
  Else If (W = 'MAX') Or (W = 'MIN') Then
  Begin
    If NA < 2 Then NErr(R, W + ' : au moins 2 arguments attendus');
    If NA > 16 Then Begin NErr(R, W + ' : 16 arguments au plus'); NA := 16; End;
    Bit := True;
    P := 0; Q := 0;
    For I := 1 To NA Do
    Begin
      MArgs[I] := NumArg(Args, I);
      If MArgs[I].K <> VK_I Then Bit := False;
    End;
    If Bit Then T := NewTi Else T := NewTr;
    For I := 1 To NA Do
    Begin
      A := MArgs[I];
      If A.K = VK_I Then P := MaxL(P, BinPrecOf(A)) Else Begin P := MaxL(P, A.P); If A.Q < 0 Then Q := -1 Else If Q >= 0 Then Q := MaxL(Q, A.Q); End;
      If Not Bit Then ToReal(A);
      If I = 1 Then MEmit(T + ' := ' + A.T + ';')
      Else If W = 'MAX' Then MEmit('IF ' + A.T + ' > ' + T + ' THEN ' + T + ' := ' + A.T + ' END;')
      Else MEmit('IF ' + A.T + ' < ' + T + ' THEN ' + T + ' := ' + A.T + ' END;');
    End;
    If Bit Then
    Begin
      VInt(V, T, P);
      V.Dec := True;
      For I := 1 To NA Do If Not MArgs[I].Dec Then V.Dec := False;
      If V.Dec Then Begin V.P := 0; For I := 1 To NA Do V.P := MaxL(V.P, MArgs[I].P); End;
    End
    Else VReal(V, T, MaxL(P, 1), Q);
  End
  Else If W = 'SIGN' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := NumArg(Args, 1);
    If A.K = VK_I Then VInt(V, 'PlSignI(' + A.T + ')', 15) Else VInt(V, 'PlSignR(' + A.T + ')', 15);
  End
  Else If W = 'ROUND' Then
  Begin
    NeedArgs(R, W, NA, 1, 2);
    A := NumArg(Args, 1);
    F := ConstArg(Args, 2, 0);
    If A.K = VK_I Then V := A
    Else
    Begin
      If A.Q >= 0 Then VReal(V, 'PlRound(' + A.T + ', ' + IStr(F) + ')', A.P, MaxL(0, F))
      Else VReal(V, 'PlRound(' + A.T + ', ' + IStr(F) + ')', A.P, -1);
    End;
    V.Lv := False;
  End
  Else If (W = 'TRUNC') Or (W = 'FLOOR') Or (W = 'CEIL') Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := NumArg(Args, 1);
    If W = 'TRUNC' Then F := 17 Else If W = 'FLOOR' Then F := 15 Else F := 16;
    If A.K = VK_I Then V := A
    Else If A.Q >= 0 Then VReal(V, 'PlMath(' + IStr(F) + ', ' + A.T + ')', MaxL(1, A.P - A.Q), 0)
    Else VReal(V, 'PlMath(' + IStr(F) + ', ' + A.T + ')', A.P, -1);
    V.Lv := False;
  End
  Else If (W = 'FIXED') Or (W = 'BINARY') Or (W = 'BIN') Or (W = 'DECIMAL') Or (W = 'DEC') Or (W = 'PRECISION') Or (W = 'PREC') Or (W = 'FLOAT') Then
  Begin
    NeedArgs(R, W, NA, 1, 3);
    A := GenExpr(ArgN(Args, 1));
    If A.K = VK_AGG Then Begin NErr(R, W + ' : tableau non admis'); VInt(A, '0', 15); End;
    If (W = 'FLOAT') Then
    Begin
      ToReal(A);
      V := A; V.Q := -1; V.Lv := False; V.Pic := False;
      P := ConstArg(Args, 2, -1);
      If P > 0 Then V.P := MinL(16, P)
      Else If V.P < 6 Then V.P := 6;
    End
    Else
    Begin
      ToNum(A);
      P := ConstArg(Args, 2, -1);
      Q := ConstArg(Args, 3, 0);
      If (W = 'BINARY') Or (W = 'BIN') Then
      Begin
        If (A.K = VK_R) And (A.Q < 0) And (NA = 1) Then Begin V := A; V.Lv := False; End
        Else
        Begin
          ToInt(A);
          V := A; V.Dec := False; V.Lv := False;
          If P > 0 Then V.P := MinL(31, P) Else V.P := 31;
        End;
      End
      Else If (W = 'DECIMAL') Or (W = 'DEC') Then
      Begin
        If (A.K = VK_R) And (A.Q < 0) And (NA = 1) Then Begin V := A; V.Lv := False; End
        Else If Q > 0 Then
        Begin
          ToReal(A);
          VReal(V, 'PlDec(' + A.T + ', ' + IStr(Q) + ')', MaxL(P, Q), Q);
          If P <= 0 Then V.P := 15;
        End
        Else If A.K = VK_I Then
        Begin
          V := A; V.Lv := False;
          If Not V.Dec Then V.P := DecWidthOf(V.P);
          V.Dec := True;
          If P > 0 Then V.P := MinL(9, P);
        End
        Else
        Begin
          V := A; V.Lv := False;
          If P > 0 Then V.P := P;
          If NA >= 3 Then Begin V.T := 'PlDec(' + A.T + ', ' + IStr(Q) + ')'; V.Q := Q; End;
        End;
      End
      Else
      Begin
        { FIXED(x, p, q), PRECISION(x, p, q) }
        If (W = 'PRECISION') Or (W = 'PREC') Then
        Begin
          If (A.K = VK_R) And (A.Q < 0) Then
          Begin
            V := A; V.Lv := False;
            If P > 0 Then V.P := MinL(16, P);
            GenExprDone(V);
            Exit;
          End;
        End;
        If Q > 0 Then
        Begin
          ToReal(A);
          If P <= 0 Then P := 15;
          VReal(V, 'PlDec(' + A.T + ', ' + IStr(Q) + ')', P, Q);
        End
        Else
        Begin
          If A.K = VK_R Then
          Begin
            If (P > 9) Or ((P <= 0) And (A.P > 9)) Then
            Begin
              VReal(V, 'PlDec(' + A.T + ', 0)', MaxL(P, 1), 0);
              If P <= 0 Then V.P := 15;
            End
            Else
            Begin
              ToInt(A);
              V := A; V.Dec := True;
              If P > 0 Then V.P := P Else V.P := 9;
            End;
          End
          Else
          Begin
            V := A; V.Lv := False;
            If P > 0 Then Begin V.P := MinL(31, P); End;
            If (W = 'FIXED') And (P > 0) And (P <= 9) Then V.Dec := True;
          End;
        End;
      End;
    End;
  End
  Else If (W = 'MULTIPLY') Or (W = 'DIVIDE') Or (W = 'ADD') Or (W = 'SUBTRACT') Then
  Begin
    NeedArgs(R, W, NA, 3, 4);
    A := NumArg(Args, 1); B := NumArg(Args, 2);
    P := ConstArg(Args, 3, 15); Q := ConstArg(Args, 4, 0);
    ToReal(A); ToReal(B);
    If W = 'MULTIPLY' Then S := '(' + A.T + ' * ' + B.T + ')'
    Else If W = 'ADD' Then S := '(' + A.T + ' + ' + B.T + ')'
    Else If W = 'SUBTRACT' Then S := '(' + A.T + ' - ' + B.T + ')'
    Else Begin S := 'PlDivR(' + A.T + ', ' + B.T + ')'; C^.MayRaise := True; End;
    If (Q = 0) And (P <= 9) Then Begin VInt(V, 'PlTrunc(' + S + ')', P); V.Dec := True; End
    Else VReal(V, 'PlDec(' + S + ', ' + IStr(Q) + ')', P, Q);
  End
  Else If (W = 'SQRT') Then GenMathF(1, Args, V)
  Else If (W = 'EXP') Then GenMathF(2, Args, V)
  Else If (W = 'LOG') Then GenMathF(3, Args, V)
  Else If (W = 'LOG10') Then GenMathF(4, Args, V)
  Else If (W = 'LOG2') Then GenMathF(5, Args, V)
  Else If (W = 'SIN') Then GenMathF(6, Args, V)
  Else If (W = 'COS') Then GenMathF(7, Args, V)
  Else If (W = 'TAN') Then GenMathF(8, Args, V)
  Else If (W = 'ASIN') Then GenMathF(9, Args, V)
  Else If (W = 'ACOS') Then GenMathF(10, Args, V)
  Else If (W = 'ATAN') Or (W = 'ATAND') Then
  Begin
    NeedArgs(R, W, NA, 1, 2);
    If NA >= 2 Then
    Begin
      A := NumArg(Args, 1); B := NumArg(Args, 2);
      ToReal(A); ToReal(B);
      VReal(V, 'PlAtan2(' + A.T + ', ' + B.T + ', ' + BoolTxt(W = 'ATAND') + ')', MaxL(6, MaxL(A.P, B.P)), -1);
    End
    Else If W = 'ATAN' Then GenMathF(11, Args, V)
    Else GenMathF(22, Args, V);
  End
  Else If (W = 'SINH') Then GenMathF(12, Args, V)
  Else If (W = 'COSH') Then GenMathF(13, Args, V)
  Else If (W = 'TANH') Then GenMathF(14, Args, V)
  Else If (W = 'SIND') Then GenMathF(19, Args, V)
  Else If (W = 'COSD') Then GenMathF(20, Args, V)
  Else If (W = 'TAND') Then GenMathF(21, Args, V)
  Else If (W = 'ATANH') Then GenMathF(23, Args, V)
  Else If W = 'RANDOM' Then
  Begin
    If NA >= 1 Then Begin A := IntArg(Args, 1); S := A.T; End Else S := '0';
    VReal(V, 'PlRandom(' + S + ')', 15, -1);
  End
  Else If (W = 'HBOUND') Or (W = 'LBOUND') Or (W = 'DIM') Then
  Begin
    NeedArgs(R, W, NA, 1, 2);
    A := GenExpr(ArgN(Args, 1));
    F := ConstArg(Args, 2, 1);
    DimBounds(A, F, R, Lo, Hi);
    If W = 'LBOUND' Then VInt(V, Lo, 31)
    Else If W = 'HBOUND' Then VInt(V, Hi, 31)
    Else VInt(V, '(' + Hi + ' - ' + Lo + ' + 1)', 31);
  End
  Else If (W = 'SUM') Or (W = 'PROD') Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    GenAggFold(R, Args, W = 'SUM', V);
  End
  Else If W = 'ADDR' Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := GenExpr(ArgN(Args, 1));
    VInit(V); V.K := VK_P;
    If Not A.Lv Then
    Begin
      NErr(R, 'ADDR : une variable est attendue');
      V.T := 'NIL';
    End
    Else If A.VParam Then
    Begin
      If A.Vary Then V.T := A.D Else V.T := A.A;
    End
    Else V.T := 'ADR(' + A.D + ')';
  End
  Else If (W = 'NULL') Or (W = 'SYSNULL') Then
  Begin
    VInit(V); V.K := VK_P; V.T := 'NIL';
  End
  Else If (W = 'SIZE') Or (W = 'STORAGE') Or (W = 'STG') Or (W = 'CURRENTSIZE') Or (W = 'CSTG') Then
  Begin
    NeedArgs(R, W, NA, 1, 1);
    A := GenExpr(ArgN(Args, 1));
    If Not A.Lv Then
    Begin
      If A.K In [VK_S, VK_T] Then VInt(V, A.L, 31)
      Else Begin NErr(R, W + ' : une variable est attendue'); VInt(V, '0', 31); End;
    End
    Else If A.VParam Then
    Begin
      If A.Vary Then VInt(V, '(L' + Copy(A.D, 2, 10) + ' + 4)', 31) Else VInt(V, A.L, 31);
    End
    Else VInt(V, 'INTEGER(SIZE(' + A.D + '))', 31);
  End
  Else
  Begin
    NErr(R, 'fonction pr' + #130 + 'd' + #130 + 'finie non prise en charge : ' + W);
    VInt(V, '0', 15);
  End;
  GenExprDone(V);
End;

Procedure GenExprDone(Var V : TVal);
Begin
  If (V.K In [VK_I, VK_R, VK_B, VK_P]) And NeedTemp(V.T) Then Hoist(V);
End;

{ ==================================================================== }
{ Partie P5 - PL/I : affectations, instructions, procedures, module    }
{ ==================================================================== }
{ Les boucles DO deviennent des LOOP Modula-2 ; GOTO, LEAVE et ITERATE }
{ sortent des LOOP par EXIT apres avoir range un code dans jx ; une    }
{ liste d'instructions qui contient une etiquette visee par un GOTO    }
{ devient un "aiguillage" : deux LOOP imbriquees, des segments         }
{ IF st <= k THEN ... END et un IF jx = code THEN st := k ... apres la }
{ LOOP interieure. Les ON-units sont des procedures U<n> (niveau       }
{ module si elles ne touchent qu'aux variables du module, sinon        }
{ imbriquees dans la procedure qui les etablit) ou, quand elles        }
{ contiennent un GOTO, du code recopie en ligne a chaque point de      }
{ controle de la procedure (IF PlPend # 0 THEN ...).                   }
{ ==================================================================== }

Var
  V0Tmp : TVal;

Procedure PliInit;
Begin
  FileBlk := NewBlk(BK_FILE, Nil);
  CurBlk := FileBlk;
  NextFileId := 3;
  NextCondId := 1;
  ProcCnt := 0;
End;

Function PliProcCount : LongInt;
Begin
  PliProcCount := ProcCnt;
End;

Procedure GenList(H : LongInt); Forward;
Procedure GenStmt(N : LongInt); Forward;
Procedure GenUnitProc(K : LongInt); Forward;

{ ---------------- affectation ---------------- }

{ chaine dans une cible de type caracteres ou bits }
Procedure AsgStrTo(Var Tg : TVal; Var V : TVal; Bit : Boolean);
Var F : String;
Begin
  If Bit Then ToBits(V) Else ToStr(V);
  If Tg.Vary Then
  Begin
    If Tg.VParam Then MEmit('PlAsgV(' + Tg.D + ', L' + Copy(Tg.D, 2, 10) + ', ' + V.A + ', ' + V.L + ');')
    Else MEmit('PlAsgV(ADR(' + Tg.D + '), ' + IStr(Tg.Sym^.SLen) + ', ' + V.A + ', ' + V.L + ');');
  End
  Else
  Begin
    If Bit Then F := 'PlAsgB(' Else F := 'PlAsgF(';
    MEmit(F + Tg.A + ', ' + Tg.L + ', ' + V.A + ', ' + V.L + ');');
  End;
End;

Procedure AssignTo(Var Tg : TVal; Var V : TVal; At : LongInt);
Var T : String; N : LongInt; S : PPSym;
Begin
  If V.K = VK_AGG Then
  Begin
    NErr(At, 'affectation d''un tableau ou d''une structure ' + #133 + ' une variable simple');
    Exit;
  End;
  If V.K = VK_FILE Then
  Begin
    NErr(At, 'un fichier ne peut ' + #136 + 'tre affect' + #130);
    Exit;
  End;
  S := Tg.Sym;
  If Tg.Pic Then
  Begin
    ToReal(V);
    N := PoolAddS(PStrT(S^.PicPool));
    MEmit('PlPicE(' + V.T + ', ' + PoolText(N) + ', ' + IStr(S^.PicLen) + ', ' + Tg.A + ');');
    C^.MayRaise := True;
    Exit;
  End;
  Case Tg.K Of
    VK_I :
      Begin
        Case V.K Of
          VK_I : T := V.T;
          VK_R : Begin If V.IsC Then T := IStr(Trunc(V.CV)) Else T := 'PlTrunc(' + V.T + ')'; If V.IsC And (V.CV < 0) Then T := '(' + T + ')'; End;
          VK_S : Begin T := 'PlS2I(' + V.A + ', ' + V.L + ')'; C^.MayRaise := True; End;
          VK_T : T := 'PlB2I(' + V.A + ', ' + V.L + ')';
          VK_B : T := 'PlB2I(PlBA(' + V.T + '), 1)';
        Else
          NErr(At, 'affectation : une valeur ' + KindName(V.K) + ' ne peut aller dans une variable arithm' + #130 + 'tique');
          T := '0';
        End;
        MEmit(Tg.T + ' := ' + T + ';');
      End;
    VK_R :
      Begin
        If V.K = VK_P Then
        Begin
          NErr(At, 'affectation : un pointeur ne peut aller dans une variable arithm' + #130 + 'tique');
          Exit;
        End;
        If (V.K = VK_I) Then
        Begin
          ToReal(V);
          T := V.T;
        End
        Else
        Begin
          ToReal(V);
          T := V.T;
          If (Tg.Q >= 0) And Not ((V.Q >= 0) And (V.Q <= Tg.Q)) Then
          Begin
            If V.IsC Then T := RealLit(Int(V.CV * Exp(Tg.Q * Ln(10))) / Exp(Tg.Q * Ln(10)))
            Else T := 'PlDec(' + V.T + ', ' + IStr(Tg.Q) + ')';
          End;
        End;
        MEmit(Tg.T + ' := ' + T + ';');
      End;
    VK_S : AsgStrTo(Tg, V, False);
    VK_T : AsgStrTo(Tg, V, True);
    VK_P :
      Begin
        If V.K <> VK_P Then
        Begin
          NErr(At, 'affectation : un pointeur est attendu');
          Exit;
        End;
        MEmit(Tg.T + ' := ' + V.T + ';');
      End;
  Else
    NErr(At, 'cible d''affectation invalide');
  End;
End;

{ affectation membre a membre de structures (BY NAME ou meme forme) }
Procedure AsgStruct(SD, SS : PPSym; Const DD, DS : String; ByName : Boolean; At : LongInt);
Var CD, CS : PPSym; TD, TS : TVal; D1, D2 : String;
Begin
  If ByName Then
  Begin
    CD := SD^.Child;
    While CD <> Nil Do
    Begin
      CS := SS^.Child;
      While (CS <> Nil) And (CS^.Name <> CD^.Name) Do CS := CS^.Sib;
      If CS <> Nil Then
      Begin
        D1 := DD + '.F' + IStr(CD^.Idx);
        D2 := DS + '.F' + IStr(CS^.Idx);
        If (CD^.NDim > 0) Or (CS^.NDim > 0) Then
        Begin
          If FullType(CD) = FullType(CS) Then MEmit(D1 + ' := ' + D2 + ';')
          Else NErr(At, 'BY NAME : tableaux ' + NameOf(CD^.Name) + ' de types diff' + #130 + 'rents');
        End
        Else If (CD^.Child <> Nil) And (CS^.Child <> Nil) Then
          AsgStruct(CD, CS, D1, D2, True, At)
        Else If (CD^.Child = Nil) And (CS^.Child = Nil) Then
        Begin
          ValOfDesig(CD, D1, False, TD);
          ValOfDesig(CS, D2, False, TS);
          AssignTo(TD, TS, At);
        End;
      End;
      CD := CD^.Sib;
    End;
    Exit;
  End;
  If FullType(SD) = FullType(SS) Then
  Begin
    MEmit(DD + ' := ' + DS + ';');
    Exit;
  End;
  { meme forme : membre a membre dans l'ordre }
  CD := SD^.Child; CS := SS^.Child;
  While (CD <> Nil) And (CS <> Nil) Do
  Begin
    D1 := DD + '.F' + IStr(CD^.Idx);
    D2 := DS + '.F' + IStr(CS^.Idx);
    If (CD^.NDim > 0) Or (CS^.NDim > 0) Then
    Begin
      If FullType(CD) = FullType(CS) Then MEmit(D1 + ' := ' + D2 + ';')
      Else NErr(At, 'affectation de structures : tableaux de types diff' + #130 + 'rents');
    End
    Else If (CD^.Child <> Nil) And (CS^.Child <> Nil) Then AsgStruct(CD, CS, D1, D2, False, At)
    Else If (CD^.Child = Nil) And (CS^.Child = Nil) Then
    Begin
      ValOfDesig(CD, D1, False, TD);
      ValOfDesig(CS, D2, False, TS);
      AssignTo(TD, TS, At);
    End
    Else NErr(At, 'affectation de structures de formes diff' + #130 + 'rentes');
    CD := CD^.Sib; CS := CS^.Sib;
  End;
  If (CD <> Nil) Or (CS <> Nil) Then NErr(At, 'affectation de structures de formes diff' + #130 + 'rentes');
End;

{ valeur scalaire dans tous les membres (et elements) d'une structure }
Procedure AsgScalarToStruct(S : PPSym; Const D : String; Var V : TVal; At : LongInt);
Var Cc : PPSym; T : TVal; D1, Q, Sub : String; J, NL : LongInt;
Begin
  Cc := S^.Child;
  While Cc <> Nil Do
  Begin
    D1 := D + '.F' + IStr(Cc^.Idx);
    NL := 0;
    If Cc^.NDim > 0 Then
    Begin
      Sub := '';
      For J := 1 To Cc^.NDim Do
      Begin
        Q := NewTi;
        MEmit('FOR ' + Q + ' := ' + IStr(Cc^.DLo[J]) + ' TO ' + IStr(Cc^.DHi[J]) + ' DO');
        Inc(C^.Ind); Inc(NL);
        If J > 1 Then Sub := Sub + ', ';
        Sub := Sub + Q;
      End;
      D1 := D1 + '[' + Sub + ']';
    End;
    If Cc^.Child <> Nil Then AsgScalarToStruct(Cc, D1, V, At)
    Else
    Begin
      ValOfDesig(Cc, D1, False, T);
      AssignTo(T, V, At);
    End;
    CloseLoops(NL);
    Cc := Cc^.Sib;
  End;
End;

{ SUBSTR(...) = valeur }
Procedure GenSubstrAsg(R : LongInt; Var V : TVal; At : LongInt);
Var P, Args : LongInt; Tg, I, N : TVal; Bit : Boolean;
Begin
  P := PN^[R].A;
  Args := PN^[P].A;
  If (ListLen(Args) < 2) Or (ListLen(Args) > 3) Then
  Begin
    NErr(R, 'SUBSTR : 2 ou 3 arguments attendus');
    Exit;
  End;
  If PN^[Args].K <> NK_REF Then
  Begin
    NErr(R, 'pseudo-variable SUBSTR : une variable est attendue');
    Exit;
  End;
  GenRef(Args, Tg, True);
  If Not Tg.Lv Or Not (Tg.K In [VK_S, VK_T]) Or Tg.Pic Then
  Begin
    NErr(R, 'pseudo-variable SUBSTR : variable de type cha' + #140 + 'ne attendue');
    Exit;
  End;
  Bit := Tg.K = VK_T;
  I := IntArg(Args, 2);
  If ListLen(Args) >= 3 Then N := IntArg(Args, 3) Else VInt(N, '(-1)', 15);
  If Bit Then ToBits(V) Else ToStr(V);
  MEmit('PlSubAsg(' + Tg.A + ', ' + Tg.L + ', ' + I.T + ', ' + N.T + ', ' + V.A + ', ' + V.L + ', ' + BoolTxt(Bit) + ');');
  C^.MayRaise := True;
End;

Function IsSubstrPseudo(R : LongInt) : Boolean;
Var P : LongInt; S : PPSym; Amb : Boolean;
Begin
  IsSubstrPseudo := False;
  P := PN^[R].A;
  If (PN^[P].Nx <> 0) Or (PN^[P].Op <> 1) Then Exit;
  If NameOf(PN^[P].S) <> 'SUBSTR' Then Exit;
  S := ResolveRef(R, Amb);
  IsSubstrPseudo := (S = Nil) Or (S^.Kind = SY_BUILTIN);
End;

{ affectation complete a une reference (tableaux compris) }
Procedure AssignRef(R : LongInt; SrcNode : LongInt; Var Src : TVal; HaveSrc : Boolean; Op : LongInt; ByName : Boolean; At : LongInt);
Var Tg, V, Cur : TVal; Loops, I : LongInt; SaveN : LongInt;
Begin
  If IsSubstrPseudo(R) Then
  Begin
    If HaveSrc Then V := Src Else V := GenExpr(SrcNode);
    GenSubstrAsg(R, V, At);
    Exit;
  End;
  LoopVarN := 0;
  GenRefEx(R, Tg, True, True, Loops);
  If Not Tg.Lv Then
  Begin
    If Tg.K <> VK_NIL Then NErr(R, 'la cible d''une affectation doit ' + #136 + 'tre une variable');
    CloseLoops(Loops);
    Exit;
  End;
  { contexte de tableau : les references entieres de la source prennent les indices des boucles }
  SaveN := ArrCtxN;
  If Loops > 0 Then
  Begin
    ArrCtxN := LoopVarN;
    For I := 1 To LoopVarN Do ArrCtx[I] := LoopVar[I];
  End;
  If HaveSrc Then V := Src Else V := GenExpr(SrcNode);
  If Op <> 0 Then
  Begin
    { X += e }
    GenRef(R, Cur, False);
    Case Op Of
      PK_PLUS, PK_MINUS, PK_STAR : ArithOp(Op, Cur, V, At, V);
      PK_SLASH : DivOp(Cur, V, At, V);
      PK_CAT : CatOp(Cur, V, At, V);
    End;
  End;
  ArrCtxN := SaveN;
  If Tg.K = VK_AGG Then
  Begin
    If (Tg.Sym <> Nil) And (Tg.Sym^.Child <> Nil) Then
    Begin
      If V.K = VK_AGG Then
      Begin
        If (V.Sym = Nil) Or (V.Sym^.Child = Nil) Then NErr(At, 'affectation d''un tableau ' + #133 + ' une structure')
        Else AsgStruct(Tg.Sym, V.Sym, Tg.D, V.D, ByName, At);
      End
      Else AsgScalarToStruct(Tg.Sym, Tg.D, V, At);
    End
    Else NErr(At, 'affectation de tableau non prise en charge ici');
  End
  Else AssignTo(Tg, V, At);
  CloseLoops(Loops);
End;

Procedure GenAssign(N : LongInt);
Var R, Cnt : LongInt; V : TVal;
Begin
  R := PN^[N].A;
  Cnt := ListLen(R);
  If Cnt = 1 Then
  Begin
    AssignRef(R, PN^[N].B, V, False, PN^[N].Op, PN^[N].C = 1, N);
    Exit;
  End;
  { A, B = expression : evaluee une fois }
  V := GenExpr(PN^[N].B);
  If V.K = VK_AGG Then
  Begin
    NErr(N, 'affectation multiple d''un tableau ou d''une structure non prise en charge');
    Exit;
  End;
  If V.K In [VK_S, VK_T] Then StrCopy(V) Else If Not V.IsC Then Hoist(V);
  While R <> 0 Do
  Begin
    AssignRef(R, 0, V, True, PN^[N].Op, PN^[N].C = 1, N);
    R := PN^[R].Nx;
  End;
End;

{ ---------------- points de controle des conditions ---------------- }

Function DummyRet : String;
Begin
  DummyRet := '';
  If C^.IsFunc And (C^.Proc <> Nil) Then
    Case ProcRetKind(C^.Proc) Of
      VK_I : DummyRet := ' 0';
      VK_R : DummyRet := ' 0.0';
      VK_P : DummyRet := ' NIL';
    End;
End;

Procedure EmitEpilogue;
Begin
  If C^.UsesOm Or C^.IsMain Then MEmit('PlOnRel(om);');
End;

Function ProcVisibleFrom(U, P : PPBlk) : Boolean;
Begin
  { U est P ou une procedure englobante }
  ProcVisibleFrom := False;
  While P <> Nil Do
  Begin
    If P = U Then Begin ProcVisibleFrom := True; Exit; End;
    P := P^.Parent;
    If P <> Nil Then P := P^.Owner;
  End;
End;

Procedure GenInlineUnit(K : LongInt);
Var N : LongInt;
Begin
  N := UnitNode^[K];
  MEmit('PlTake;');
  Inc(C^.InUnit);
  GenList(PN^[N].B);
  Dec(C^.InUnit);
  MEmit('PlDone');
End;

Procedure EmitCheck;
Var K, NLoc : LongInt; First : Boolean;
Begin
  If Not HasOn Or (C^.InUnit > 0) Or C^.IsUnit Then Exit;
  C^.UsesOm := True;
  MEmit('IF (PlPend # 0) AND NOT PlDsp() THEN');
  Inc(C^.Ind);
  NLoc := 0;
  For K := 1 To NUnits Do
    If ((UnitKind^[K] = 2) And ProcVisibleFrom(PPBlk(UnitOwner^[K]), C^.Proc)) Or
       ((UnitKind^[K] = 3) And (PPBlk(UnitOwner^[K]) = C^.Proc)) Then Inc(NLoc);
  If NLoc > 0 Then
  Begin
    MEmit('CASE PlHnd OF');
    First := True;
    For K := 1 To NUnits Do
      If ((UnitKind^[K] = 2) And ProcVisibleFrom(PPBlk(UnitOwner^[K]), C^.Proc)) Or
         ((UnitKind^[K] = 3) And (PPBlk(UnitOwner^[K]) = C^.Proc)) Then
      Begin
        If First Then MEmit('  ' + IStr(K) + ' :') Else MEmit('| ' + IStr(K) + ' :');
        First := False;
        Inc(C^.Ind, 2);
        If UnitKind^[K] = 2 Then MEmit('PlTake; U' + IStr(K) + '; PlDone')
        Else GenInlineUnit(K);
        Dec(C^.Ind, 2);
      End;
    MEmit('ELSE');
    Inc(C^.Ind);
    If C^.IsMain Then MEmit('PlDone')
    Else
    Begin
      EmitEpilogue;
      MEmit('RETURN' + DummyRet);
    End;
    Dec(C^.Ind);
    MEmit('END');
  End
  Else
  Begin
    If C^.IsMain Then MEmit('PlDone')
    Else
    Begin
      EmitEpilogue;
      MEmit('RETURN' + DummyRet);
    End;
  End;
  Dec(C^.Ind);
  MEmit('END;');
End;

{ ---------------- cadres des boucles ---------------- }

Procedure MPushFrame(Kind, Node : LongInt);
Begin
  If C^.NFr >= MAXFR Then
  Begin
    NErr(Node, 'imbrication trop profonde');
    Exit;
  End;
  Inc(C^.NFr);
  C^.Fr[C^.NFr].Kind := Kind;
  C^.Fr[C^.NFr].Node := Node;
  C^.Fr[C^.NFr].NeedProp := False;
  C^.Fr[C^.NFr].LeaveCode := 0;
  C^.Fr[C^.NFr].IterCode := 0;
End;

Procedure PopFrame(Var F : TFrame);
Begin
  F := C^.Fr[C^.NFr];
  Dec(C^.NFr);
End;

{ saut vers le cadre T : EXIT direct ou code dans jx }
Procedure JumpTo(T : LongInt; Var Code : LongInt; ForceCode : Boolean);
Var I : LongInt;
Begin
  If (T = C^.NFr) And Not ForceCode Then
  Begin
    MEmit('EXIT;');
    Exit;
  End;
  If Code = 0 Then Begin Inc(C^.NextCode); Code := C^.NextCode; End;
  For I := T + 1 To C^.NFr Do C^.Fr[I].NeedProp := True;
  C^.UsesJx := True;
  MEmit('jx := ' + IStr(Code) + '; EXIT;');
End;

Procedure AfterLoop(Var F : TFrame; IsBody : Boolean);
Begin
  If IsBody Then
  Begin
    If F.IterCode <> 0 Then MEmit('IF jx = ' + IStr(F.IterCode) + ' THEN jx := 0 END;');
  End
  Else
  Begin
    If F.LeaveCode <> 0 Then MEmit('IF jx = ' + IStr(F.LeaveCode) + ' THEN jx := 0 END;');
  End;
  If F.NeedProp Then
  Begin
    C^.UsesJx := True;
    MEmit('IF jx # 0 THEN EXIT END;');
  End;
End;

{ ---------------- parcours de l'arbre ---------------- }

Var
  ScanFlag : Boolean;
  ScanMode : LongInt;
  ScanLbl : LongInt;

Procedure ScanList(H : LongInt); Forward;

Procedure ScanRef(N : LongInt);
Var S : PPSym; Q : Array[0..15] Of LongInt; NQ, P : LongInt; Amb : Boolean;
Begin
  If ScanMode <> 2 Then Exit;
  NQ := 0;
  P := PN^[N].A;
  While (P <> 0) And (NQ < 16) Do Begin Q[NQ] := PN^[P].S; Inc(NQ); P := PN^[P].Nx; End;
  If (NQ = 0) Or (PN^[N].Blk = Nil) Then Exit;
  S := LookupQ(PN^[N].Blk, Q, NQ, Amb);
  If (S <> Nil) And (S^.Kind = SY_VAR) Then
    If Not SymGlobal(S) Then ScanFlag := True;
End;

Procedure ScanNode(N : LongInt);
Begin
  If N <= 0 Then Exit;
  Case PN^[N].K Of
    NK_REF : Begin ScanRef(N); ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NK_PART : ScanList(PN^[N].A);
    NK_UN : ScanList(PN^[N].A);
    NK_BIN : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NK_REPDO : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); End;
    NK_DOSPEC : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); ScanList(PN^[N].D); ScanList(PN^[N].E); ScanList(PN^[N].F); End;
    NK_FMT : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); ScanList(PN^[N].D); ScanList(PN^[N].E); End;
    NK_EDIT, NK_WHEN, NK_ALLOC, NK_BOUND : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NK_OPEN : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); ScanList(PN^[N].D); End;
    NK_COND : ScanList(PN^[N].A);
    NS_ASSIGN : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NS_IF : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); End;
    NS_DO : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); ScanList(PN^[N].D); ScanList(PN^[N].E); End;
    NS_SELECT : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); If PN^[N].C > 0 Then ScanList(PN^[N].C); End;
    NS_GOTO :
      Begin
        If ScanMode = 1 Then ScanFlag := True;
      End;
    NS_LEAVE :
      If (ScanMode = 5) And (PN^[N].S = ScanLbl) Then ScanFlag := True;
    NS_ITERATE :
      If ScanMode = 6 Then ScanFlag := True;
    NS_CALL, NS_RETURN, NS_DELAY, NS_FORMAT, NS_SIGNAL, NS_REVERT, NS_ALLOC, NS_FREE, NS_OPEN, NS_CLOSE : ScanList(PN^[N].A);
    NS_PUT, NS_GET : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); ScanList(PN^[N].C); ScanList(PN^[N].D); End;
    NS_DISPLAY, NS_READ, NS_WRITE : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NS_ON : Begin ScanList(PN^[N].A); ScanList(PN^[N].B); End;
    NS_BEGIN : If PN^[N].Blk <> Nil Then ScanList(PN^[N].Blk^.Body);
  End;
End;

Procedure ScanList(H : LongInt);
Begin
  While H > 0 Do
  Begin
    ScanNode(H);
    H := PN^[H].Nx;
  End;
End;

Function TreeHas(H, Mode : LongInt) : Boolean;
Var SF : Boolean; SM : LongInt;
Begin
  SF := ScanFlag; SM := ScanMode;
  ScanFlag := False; ScanMode := Mode;
  ScanList(H);
  TreeHas := ScanFlag;
  ScanFlag := SF; ScanMode := SM;
End;

{ etiquettes : liste qui contient chaque instruction etiquetee }
Procedure RegisterLists(H : LongInt);
Var N, L, W : LongInt;
Begin
  N := H;
  While N > 0 Do
  Begin
    L := PN^[N].Lb;
    While L > 0 Do
    Begin
      If PN^[L].A > 0 Then PSyms^[PN^[L].A - 1]^.LblList := H;
      L := PN^[L].Nx;
    End;
    Case PN^[N].K Of
      NS_IF : Begin RegisterLists(PN^[N].B); If PN^[N].C > 0 Then RegisterLists(PN^[N].C); End;
      NS_DO : RegisterLists(PN^[N].C);
      NS_SELECT :
        Begin
          W := PN^[N].B;
          While W > 0 Do Begin RegisterLists(PN^[W].B); W := PN^[W].Nx; End;
          If PN^[N].C > 0 Then RegisterLists(PN^[N].C);
        End;
      NS_ON : If PN^[N].B > 0 Then RegisterLists(PN^[N].B);
      NS_BEGIN, NS_PROC : If PN^[N].Blk <> Nil Then RegisterLists(PN^[N].Blk^.Body);
    End;
    N := PN^[N].Nx;
  End;
End;

{ GOTO de la procedure : listes a aiguillage et codes des etiquettes }
Procedure ScanGotos(H : LongInt);
Var N, W, I : LongInt; S : PPSym; Found : Boolean;
Begin
  N := H;
  While N > 0 Do
  Begin
    Case PN^[N].K Of
      NS_GOTO :
        Begin
          S := Lookup1(PN^[N].Blk, PN^[N].S);
          If (S <> Nil) And (S^.Kind = SY_LABEL) And (S^.Blk <> Nil) And (S^.Blk^.Owner = C^.Proc) And (S^.LblList > 0) Then
          Begin
            If S^.LblCode = 0 Then
            Begin
              Inc(C^.NextCode);
              S^.LblCode := C^.NextCode;
            End;
            Found := False;
            For I := 1 To C^.NDisp Do If C^.Disp[I] = S^.LblList Then Found := True;
            If Not Found And (C^.NDisp < MAXLS) Then
            Begin
              Inc(C^.NDisp);
              C^.Disp[C^.NDisp] := S^.LblList;
            End;
          End;
        End;
      NS_IF : Begin ScanGotos(PN^[N].B); If PN^[N].C > 0 Then ScanGotos(PN^[N].C); End;
      NS_DO : ScanGotos(PN^[N].C);
      NS_SELECT :
        Begin
          W := PN^[N].B;
          While W > 0 Do Begin ScanGotos(PN^[W].B); W := PN^[W].Nx; End;
          If PN^[N].C > 0 Then ScanGotos(PN^[N].C);
        End;
      NS_ON : If PN^[N].B > 0 Then ScanGotos(PN^[N].B);
      NS_BEGIN : If PN^[N].Blk <> Nil Then ScanGotos(PN^[N].Blk^.Body);
    End;
    N := PN^[N].Nx;
  End;
End;

{ ON-units : numero et genre (1 module, 2 imbriquee, 3 en ligne) }
Procedure AssignUnits(H : LongInt);
Var N, W : LongInt; K : LongInt; Owner : PPBlk;
Begin
  N := H;
  While N > 0 Do
  Begin
    Case PN^[N].K Of
      NS_ON :
        Begin
          HasOn := True;
          If PN^[N].C <> 1 Then
          Begin
            If NUnits + 1 >= UnitCap Then
            Begin
              K := UnitCap;
              Grow(Pointer(UnitNode), K, NUnits + 2, 4);
              K := UnitCap;
              Grow(Pointer(UnitKind), K, NUnits + 2, 4);
              Grow(Pointer(UnitOwner), UnitCap, NUnits + 2, SizeOf(Pointer));
            End;
            Inc(NUnits);
            UnitNode^[NUnits] := N;
            PN^[N].G := NUnits;
            Owner := Nil;
            If PN^[N].Blk <> Nil Then Owner := PN^[N].Blk^.Owner;
            UnitOwner^[NUnits] := Owner;
            If TreeHas(PN^[N].B, 1) Then UnitKind^[NUnits] := 3
            Else If TreeHas(PN^[N].B, 2) Then UnitKind^[NUnits] := 2
            Else UnitKind^[NUnits] := 1;
            AssignUnits(PN^[N].B);
          End;
        End;
      NS_IF : Begin AssignUnits(PN^[N].B); If PN^[N].C > 0 Then AssignUnits(PN^[N].C); End;
      NS_DO : AssignUnits(PN^[N].C);
      NS_SELECT :
        Begin
          W := PN^[N].B;
          While W > 0 Do Begin AssignUnits(PN^[W].B); W := PN^[W].Nx; End;
          If PN^[N].C > 0 Then AssignUnits(PN^[N].C);
        End;
      NS_BEGIN, NS_PROC : If PN^[N].Blk <> Nil Then AssignUnits(PN^[N].Blk^.Body);
    End;
    N := PN^[N].Nx;
  End;
End;

{ ---------------- formats (PUT EDIT, GET EDIT) ---------------- }

Function FmtConst(N : LongInt; Def : LongInt) : String;
Var V : LongInt;
Begin
  If N = 0 Then Begin If Def < 0 Then FmtConst := '' Else FmtConst := IStr(Def); Exit; End;
  If Not PConstInt(N, V) Then
  Begin
    NErr(N, 'largeur ou valeur de format non constante (non prise en charge)');
    V := 1;
  End;
  If V < 0 Then V := 0;
  FmtConst := IStr(V);
End;

Function EncodeFmt(H : LongInt) : String;
Var S, It, Pic : String; N, Rep : LongInt; Op : Char;
Begin
  S := '';
  N := H;
  While N > 0 Do
  Begin
    Rep := 1;
    If PN^[N].E <> 0 Then
      If Not PConstInt(PN^[N].E, Rep) Then
      Begin
        NErr(N, 'facteur de r' + #130 + 'p' + #130 + 'tition de format non constant');
        Rep := 1;
      End;
    Op := Chr(PN^[N].Op);
    If Op = '(' Then It := 'R' + IStr(Rep) + '(' + EncodeFmt(PN^[N].D) + ')'
    Else
    Begin
      Case Op Of
        'A', 'B' :
          Begin
            It := Op + FmtConst(PN^[N].A, -1);
          End;
        'F' :
          Begin
            It := 'F' + FmtConst(PN^[N].A, 0);
            If PN^[N].B <> 0 Then
            Begin
              It := It + ',' + FmtConst(PN^[N].B, 0);
              If PN^[N].C <> 0 Then It := It + ',' + FmtConst(PN^[N].C, 0);
            End;
          End;
        'E' :
          Begin
            It := 'E' + FmtConst(PN^[N].A, 0);
            If PN^[N].B <> 0 Then It := It + ',' + FmtConst(PN^[N].B, 0)
            Else It := It + ',0';
            If PN^[N].C <> 0 Then It := It + ',' + FmtConst(PN^[N].C, 0);
          End;
        'X', 'S' : It := Op + FmtConst(PN^[N].A, 1);
        'C', 'L' : It := Op + FmtConst(PN^[N].A, 1);
        'P' : It := 'P';
        'Q' :
          Begin
            Pic := PicExpand(PN^[N].S);
            It := 'Q' + IStr(Length(Pic)) + ':' + Pic;
          End;
      Else
        It := 'X0';
      End;
      If (Op In ['B']) Then
      Begin
        { B1..B4 : bits en base 2^n non pris en charge : B ordinaire }
      End;
      If Rep <> 1 Then It := 'R' + IStr(Rep) + '(' + It + ')';
    End;
    If Length(S) + Length(It) > 250 Then
    Begin
      NErr(N, 'liste de formats trop longue');
      Break;
    End;
    If S <> '' Then S := S + ';';
    S := S + It;
    N := PN^[N].Nx;
  End;
  EncodeFmt := S;
End;

{ ---------------- PUT, GET ---------------- }

Const
  DM_PUTLIST = 1; DM_PUTEDIT = 2; DM_GETLIST = 3; DM_GETEDIT = 4; DM_PUTDATA = 5;

Procedure DataValue(Mode : LongInt; Var V : TVal; At : LongInt; Const Nm : String);
Var K : LongInt; F : String;
Begin
  Case Mode Of
    DM_PUTLIST, DM_PUTDATA :
      Begin
        If Mode = DM_PUTDATA Then
        Begin
          K := PoolAddS(Nm);
          MEmit('PlDName(' + PoolText(K) + ', ' + IStr(Length(Nm)) + ');');
        End;
        If V.Pic Then V.K := VK_S;
        Case V.K Of
          VK_S : MEmit('PlLsS(' + V.A + ', ' + V.L + ');');
          VK_T : MEmit('PlLsB(' + V.A + ', ' + V.L + ');');
          VK_B : MEmit('PlLsB(PlBA(' + V.T + '), 1);');
          VK_I : If V.Dec Then MEmit('PlLsD(LFLOAT(' + V.T + '), ' + IStr(V.P) + ', 0);')
                 Else MEmit('PlLsI(' + V.T + ', ' + IStr(V.P) + ');');
          VK_R : If V.Q < 0 Then MEmit('PlLsF(' + V.T + ', ' + IStr(V.P) + ');')
                 Else MEmit('PlLsD(' + V.T + ', ' + IStr(V.P) + ', ' + IStr(V.Q) + ');');
          VK_P : MEmit('PlLsP(' + V.T + ');');
        Else
          NErr(At, 'PUT : valeur de type ' + KindName(V.K) + ' non admise');
        End;
      End;
    DM_PUTEDIT :
      Begin
        If V.Pic Then V.K := VK_S;
        Case V.K Of
          VK_S : MEmit('PlEdS(' + V.A + ', ' + V.L + ');');
          VK_T : MEmit('PlEdB(' + V.A + ', ' + V.L + ');');
          VK_B : MEmit('PlEdB(PlBA(' + V.T + '), 1);');
          VK_I : If V.Dec Then MEmit('PlEdD(LFLOAT(' + V.T + '), ' + IStr(V.P) + ', 0);')
                 Else MEmit('PlEdI(' + V.T + ', ' + IStr(V.P) + ');');
          VK_R : If V.Q < 0 Then MEmit('PlEdF(' + V.T + ', ' + IStr(V.P) + ');')
                 Else MEmit('PlEdD(' + V.T + ', ' + IStr(V.P) + ', ' + IStr(V.Q) + ');');
          VK_P : Begin ToStr(V); MEmit('PlEdS(' + V.A + ', ' + V.L + ');'); End;
        Else
          NErr(At, 'PUT EDIT : valeur de type ' + KindName(V.K) + ' non admise');
        End;
      End;
    DM_GETLIST, DM_GETEDIT :
      Begin
        If Not V.Lv Then
        Begin
          NErr(At, 'GET : une variable est attendue');
          Exit;
        End;
        K := NewTa;
        If Mode = DM_GETLIST Then F := 'PlGtL' Else F := 'PlGtE';
        MEmit('IF ' + F + '(ta' + IStr(K) + ', tl' + IStr(K) + ') THEN');
        Inc(C^.Ind);
        VTa(V0Tmp, K, False);
        AssignTo(V, V0Tmp, At);
        Dec(C^.Ind);
        MEmit('END;');
      End;
  End;
End;

{ toutes les feuilles d'une structure (elements compris) }
Procedure DataLeaves(Mode : LongInt; S : PPSym; Const D : String; At : LongInt; Const Nm : String);
Var Cc : PPSym; T : TVal; D1, Q, Sub, Nm1 : String; J, NL : LongInt;
Begin
  Cc := S^.Child;
  While Cc <> Nil Do
  Begin
    D1 := D + '.F' + IStr(Cc^.Idx);
    Nm1 := Nm + '.' + NameOf(Cc^.Name);
    NL := 0;
    If Cc^.NDim > 0 Then
    Begin
      Sub := '';
      For J := 1 To Cc^.NDim Do
      Begin
        Q := NewTi;
        MEmit('FOR ' + Q + ' := ' + IStr(Cc^.DLo[J]) + ' TO ' + IStr(Cc^.DHi[J]) + ' DO');
        Inc(C^.Ind); Inc(NL);
        If J > 1 Then Sub := Sub + ', ';
        Sub := Sub + Q;
      End;
      D1 := D1 + '[' + Sub + ']';
    End;
    If Cc^.Child <> Nil Then DataLeaves(Mode, Cc, D1, At, Nm1)
    Else
    Begin
      ValOfDesig(Cc, D1, False, T);
      DataValue(Mode, T, At, Nm1);
    End;
    CloseLoops(NL);
    Cc := Cc^.Sib;
  End;
End;

Function RefSrcName(R : LongInt) : String;
Var P, A : LongInt; S : String; V : LongInt;
Begin
  S := '';
  P := PN^[R].A;
  While P <> 0 Do
  Begin
    If S <> '' Then S := S + '.';
    S := S + NameOf(PN^[P].S);
    A := PN^[P].A;
    If A <> 0 Then
    Begin
      S := S + '(';
      While A <> 0 Do
      Begin
        If PConstInt(A, V) Then S := S + IStr(V) Else S := S + '*';
        A := PN^[A].Nx;
        If A <> 0 Then S := S + ',';
      End;
      S := S + ')';
    End;
    P := PN^[P].Nx;
  End;
  RefSrcName := S;
End;

Procedure GenIterDo(N : LongInt; Ctrl : LongInt; Spec : LongInt; BodyKind : LongInt; BodyArg, BodyMode : LongInt); Forward;
Function TreeHasLeave(H, Lbl : LongInt) : Boolean; Forward;

Procedure GenDataItems(H : LongInt; Mode : LongInt);
Var N, Loops, Sp : LongInt; V : TVal;
Begin
  N := H;
  While N > 0 Do
  Begin
    If PN^[N].K = NK_REPDO Then
    Begin
      Sp := PN^[N].B;
      While Sp > 0 Do
      Begin
        GenIterDo(N, PN^[N].C, Sp, 1, PN^[N].A, Mode);
        Sp := PN^[Sp].Nx;
      End;
    End
    Else If PN^[N].K = NK_REF Then
    Begin
      LoopVarN := 0;
      GenRefEx(N, V, Mode In [DM_GETLIST, DM_GETEDIT], True, Loops);
      If V.K = VK_AGG Then
      Begin
        If (V.Sym <> Nil) And (V.Sym^.Child <> Nil) Then DataLeaves(Mode, V.Sym, V.D, N, RefSrcName(N))
        Else NErr(N, 'donn' + #130 + 'e : tableau non pris en charge ici');
      End
      Else If V.K = VK_FILE Then NErr(N, 'un fichier n''est pas une donn' + #130 + 'e')
      Else If V.K <> VK_NIL Then DataValue(Mode, V, N, RefSrcName(N));
      CloseLoops(Loops);
    End
    Else
    Begin
      If Mode In [DM_GETLIST, DM_GETEDIT] Then NErr(N, 'GET : une variable est attendue')
      Else
      Begin
        V := GenExpr(N);
        If V.K = VK_AGG Then NErr(N, 'expression de tableau non prise en charge ici')
        Else DataValue(Mode, V, N, '?');
      End;
    End;
    N := PN^[N].Nx;
  End;
End;

Function FileIdOf(R : LongInt; Def : LongInt) : String;
Var V : TVal;
Begin
  If R = 0 Then Begin FileIdOf := IStr(Def); Exit; End;
  GenRef(R, V, False);
  If V.K <> VK_FILE Then
  Begin
    NErr(R, 'fichier attendu (d' + #130 + 'clarer : DCL nom FILE)');
    FileIdOf := IStr(Def);
    Exit;
  End;
  FileIdOf := IStr(V.P);
End;

Procedure GenPutGet(N : LongInt; IsPut : Boolean);
Var O, P, K : LongInt; V, Tg : TVal; Fmt : String;
Begin
  If PN^[N].B <> 0 Then
  Begin
    If IsPut Then
    Begin
      { PUT STRING(cible) }
      If PN^[PN^[N].B].K <> NK_REF Then
      Begin
        NErr(N, 'PUT STRING : une variable cha' + #140 + 'ne est attendue');
        Exit;
      End;
      GenRef(PN^[N].B, Tg, True);
      If Not Tg.Lv Or Not (Tg.K In [VK_S, VK_T]) Then
      Begin
        NErr(N, 'PUT STRING : une variable cha' + #140 + 'ne est attendue');
        Exit;
      End;
      If Tg.Vary Then
      Begin
        If Tg.VParam Then MEmit('PlPutS(' + Tg.D + ', L' + Copy(Tg.D, 2, 10) + ', TRUE);')
        Else MEmit('PlPutS(ADR(' + Tg.D + '), ' + IStr(Tg.Sym^.SLen) + ', TRUE);');
      End
      Else MEmit('PlPutS(' + Tg.A + ', ' + Tg.L + ', FALSE);');
    End
    Else
    Begin
      V := GenExpr(PN^[N].B);
      ToStr(V);
      MEmit('PlGetS(' + V.A + ', ' + V.L + ');');
    End;
  End
  Else If IsPut Then MEmit('PlPutF(' + FileIdOf(PN^[N].A, 2) + ');')
  Else MEmit('PlGetF(' + FileIdOf(PN^[N].A, 1) + ');');
  O := PN^[N].D;
  While O > 0 Do
  Begin
    Case PN^[O].Op Of
      1 :
        Begin
          If PN^[O].A <> 0 Then Begin V := GenExpr(PN^[O].A); ToInt(V); End Else VInt(V, '1', 15);
          If IsPut Then MEmit('PlSkip(' + V.T + ');') Else MEmit('PlGSkip(' + V.T + ');');
        End;
      2 : MEmit('PlPage;');
      3 :
        Begin
          V := GenExpr(PN^[O].A); ToInt(V);
          MEmit('PlLine(' + V.T + ');');
        End;
    End;
    O := PN^[O].Nx;
  End;
  Case PN^[N].Op Of
    1 : If IsPut Then GenDataItems(PN^[N].C, DM_PUTLIST) Else GenDataItems(PN^[N].C, DM_GETLIST);
    2 :
      Begin
        P := PN^[N].C;
        While P > 0 Do
        Begin
          Fmt := EncodeFmt(PN^[P].B);
          K := PoolAddS(Fmt);
          MEmit('PlFmt(' + PoolText(K) + ', ' + IStr(Length(Fmt)) + ');');
          If IsPut Then GenDataItems(PN^[P].A, DM_PUTEDIT) Else GenDataItems(PN^[P].A, DM_GETEDIT);
          P := PN^[P].Nx;
        End;
      End;
    3 : GenDataItems(PN^[N].C, DM_PUTDATA);
  End;
  If IsPut Then MEmit('PlPutE;') Else MEmit('PlGetE;');
  C^.MayRaise := True;
End;

{ ---------------- DO ---------------- }

Procedure GenDoBody(N : LongInt; BodyKind, BodyArg, BodyMode : LongInt);
Var F : TFrame; Wrap : Boolean;
Begin
  If BodyKind = 1 Then
  Begin
    GenDataItems(BodyArg, BodyMode);
    Exit;
  End;
  Wrap := TreeHas(BodyArg, 6);
  If Wrap Then
  Begin
    MPushFrame(FR_BODY, N);
    MEmit('LOOP');
    Inc(C^.Ind);
    GenList(BodyArg);
    MEmit('EXIT');
    Dec(C^.Ind);
    PopFrame(F);
    MEmit('END;');
    AfterLoop(F, True);
  End
  Else GenList(BodyArg);
End;

Procedure EmitCondExit(E : LongInt; Neg : Boolean);
Var V : TVal; Save : Boolean;
Begin
  Save := C^.StrUsed;
  C^.StrUsed := False;
  V := GenExpr(E);
  ToBool(V);
  If Neg Then MEmit('IF NOT ' + V.T + ' THEN EXIT END;')
  Else MEmit('IF ' + V.T + ' THEN EXIT END;');
  If C^.StrUsed Then Begin MEmit('PlRel(mk);'); C^.UsesMk := True; End;
  C^.StrUsed := Save;
End;

{ une specification de DO iteratif ; BodyKind 0 : liste d'instructions, 1 : donnees }
Procedure GenIterDo(N : LongInt; Ctrl : LongInt; Spec : LongInt; BodyKind : LongInt; BodyArg, BodyMode : LongInt);
Var Tg, V, Lim, St, Cur, Sum : TVal; F : TFrame; LimT, StT : String; IntMode : Boolean; Sgn : LongInt;
    Loops : LongInt;
Begin
  LoopVarN := 0;
  GenRefEx(Ctrl, Tg, True, False, Loops);
  If Not Tg.Lv Or (Tg.K In [VK_AGG, VK_FILE]) Then
  Begin
    NErr(Ctrl, 'DO : variable de contr' + #147 + 'le invalide');
    Exit;
  End;
  V := GenExpr(PN^[Spec].A);
  AssignTo(Tg, V, Spec);
  If PN^[Spec].F <> 0 Then
  Begin
    { DO V = depart REPEAT expression }
    MPushFrame(FR_DO, N);
    MEmit('LOOP');
    Inc(C^.Ind);
    If PN^[Spec].D <> 0 Then EmitCondExit(PN^[Spec].D, True);
    GenDoBody(N, BodyKind, BodyArg, BodyMode);
    If PN^[Spec].E <> 0 Then EmitCondExit(PN^[Spec].E, False);
    V := GenExpr(PN^[Spec].F);
    AssignTo(Tg, V, Spec);
    Dec(C^.Ind);
    PopFrame(F);
    MEmit('END;');
    AfterLoop(F, False);
    Exit;
  End;
  If (PN^[Spec].B = 0) And (PN^[Spec].C = 0) Then
  Begin
    { une seule valeur (et WHILE eventuel) }
    MPushFrame(FR_DO, N);
    MEmit('LOOP');
    Inc(C^.Ind);
    If PN^[Spec].D <> 0 Then EmitCondExit(PN^[Spec].D, True);
    GenDoBody(N, BodyKind, BodyArg, BodyMode);
    MEmit('EXIT');
    Dec(C^.Ind);
    PopFrame(F);
    MEmit('END;');
    AfterLoop(F, False);
    Exit;
  End;
  If Not (Tg.K In [VK_I, VK_R]) Then
  Begin
    NErr(Ctrl, 'DO ... TO/BY : variable de contr' + #147 + 'le arithm' + #130 + 'tique attendue');
    Exit;
  End;
  { limite et pas, evalues une fois }
  IntMode := Tg.K = VK_I;
  If PN^[Spec].B <> 0 Then
  Begin
    Lim := GenExpr(PN^[Spec].B);
    ToNum(Lim);
    If Lim.K <> VK_I Then IntMode := False;
  End;
  If PN^[Spec].C <> 0 Then
  Begin
    St := GenExpr(PN^[Spec].C);
    ToNum(St);
    If St.K <> VK_I Then IntMode := False;
  End
  Else
  Begin
    VInt(St, '1', 1);
    St.IsC := True; St.CV := 1; St.Dec := True;
  End;
  If PN^[Spec].B <> 0 Then
  Begin
    If Not IntMode Then ToReal(Lim);
    If Lim.IsC Then LimT := Lim.T
    Else
    Begin
      If IntMode Then LimT := NewTi Else LimT := NewTr;
      MEmit(LimT + ' := ' + Lim.T + ';');
    End;
  End;
  If Not IntMode Then ToReal(St);
  Sgn := 0;
  If St.IsC Then
  Begin
    StT := St.T;
    If St.CV > 0 Then Sgn := 1 Else If St.CV < 0 Then Sgn := -1 Else Sgn := 2;
  End
  Else
  Begin
    If IntMode Then StT := NewTi Else StT := NewTr;
    MEmit(StT + ' := ' + St.T + ';');
  End;
  MPushFrame(FR_DO, N);
  MEmit('LOOP');
  Inc(C^.Ind);
  If PN^[Spec].B <> 0 Then
  Begin
    GenRef(Ctrl, Cur, False);
    If Not IntMode Then ToReal(Cur);
    If PN^[Spec].Op = 1 Then MEmit('IF ' + Cur.T + ' > ' + LimT + ' THEN EXIT END;')
    Else If PN^[Spec].Op = 2 Then MEmit('IF ' + Cur.T + ' < ' + LimT + ' THEN EXIT END;')
    Else If Sgn = 1 Then MEmit('IF ' + Cur.T + ' > ' + LimT + ' THEN EXIT END;')
    Else If Sgn = -1 Then MEmit('IF ' + Cur.T + ' < ' + LimT + ' THEN EXIT END;')
    Else If Sgn = 0 Then
    Begin
      If IntMode Then
        MEmit('IF ((' + StT + ' >= 0) AND (' + Cur.T + ' > ' + LimT + ')) OR ((' + StT + ' < 0) AND (' + Cur.T + ' < ' + LimT + ')) THEN EXIT END;')
      Else
        MEmit('IF ((' + StT + ' >= 0.0) AND (' + Cur.T + ' > ' + LimT + ')) OR ((' + StT + ' < 0.0) AND (' + Cur.T + ' < ' + LimT + ')) THEN EXIT END;');
    End;
  End;
  If PN^[Spec].D <> 0 Then EmitCondExit(PN^[Spec].D, True);
  GenDoBody(N, BodyKind, BodyArg, BodyMode);
  If PN^[Spec].E <> 0 Then EmitCondExit(PN^[Spec].E, False);
  { increment }
  GenRef(Ctrl, Cur, False);
  If IntMode Then VInt(St, StT, 31) Else VReal(St, StT, 15, -1);
  If (Cur.K = VK_I) And Not IntMode Then ToReal(Cur);
  ArithOp(PK_PLUS, Cur, St, Spec, Sum);
  AssignTo(Tg, Sum, Spec);
  Dec(C^.Ind);
  PopFrame(F);
  MEmit('END;');
  AfterLoop(F, False);
End;

Procedure GenDo(N : LongInt);
Var F : TFrame; Sp : LongInt;
Begin
  Case PN^[N].Op Of
    DO_SIMPLE :
      Begin
        If (PN^[N].S <> 0) And TreeHasLeave(PN^[N].C, PN^[N].S) Then
        Begin
          MPushFrame(FR_GROUP, N);
          MEmit('LOOP');
          Inc(C^.Ind);
          GenList(PN^[N].C);
          MEmit('EXIT');
          Dec(C^.Ind);
          PopFrame(F);
          MEmit('END;');
          AfterLoop(F, False);
        End
        Else GenList(PN^[N].C);
      End;
    DO_FOREVER, DO_WHILE :
      Begin
        MPushFrame(FR_DO, N);
        MEmit('LOOP');
        Inc(C^.Ind);
        If PN^[N].D <> 0 Then EmitCondExit(PN^[N].D, True);
        GenDoBody(N, 0, PN^[N].C, 0);
        If PN^[N].E <> 0 Then EmitCondExit(PN^[N].E, False);
        Dec(C^.Ind);
        PopFrame(F);
        MEmit('END;');
        AfterLoop(F, False);
      End;
    DO_ITER :
      Begin
        Sp := PN^[N].B;
        While Sp > 0 Do
        Begin
          GenIterDo(N, PN^[N].A, Sp, 0, PN^[N].C, 0);
          Sp := PN^[Sp].Nx;
        End;
      End;
  End;
End;

Function TreeHasLeave(H, Lbl : LongInt) : Boolean;
Var SL : LongInt;
Begin
  SL := ScanLbl;
  ScanLbl := Lbl;
  TreeHasLeave := TreeHas(H, 5);
  ScanLbl := SL;
End;

Procedure GenLeaveIter(N : LongInt; IsLeave : Boolean);
Var I, T : LongInt;
Begin
  T := 0;
  For I := C^.NFr DownTo 1 Do
  Begin
    If C^.Fr[I].Kind In [FR_DO, FR_GROUP] Then
    Begin
      If (PN^[N].S = 0) And (C^.Fr[I].Kind = FR_DO) Then Begin T := I; Break; End;
      If (PN^[N].S <> 0) And (PN^[C^.Fr[I].Node].S = PN^[N].S) Then Begin T := I; Break; End;
    End;
  End;
  If T = 0 Then
  Begin
    If PN^[N].S <> 0 Then NErr(N, 'aucun groupe DO ' + NameOf(PN^[N].S) + ' englobant')
    Else NErr(N, 'LEAVE ou ITERATE hors d''une boucle DO');
    Exit;
  End;
  If IsLeave Then
    JumpTo(T, C^.Fr[T].LeaveCode, False)
  Else
  Begin
    { le cadre du corps de cette boucle }
    If (T < C^.NFr) And (C^.Fr[T + 1].Kind = FR_BODY) And (C^.Fr[T + 1].Node = C^.Fr[T].Node) Then
      JumpTo(T + 1, C^.Fr[T + 1].IterCode, False)
    Else If C^.Fr[T].Kind = FR_GROUP Then
      NErr(N, 'ITERATE : groupe DO non it' + #130 + 'ratif')
    Else
      NErr(N, 'ITERATE : erreur interne (corps de boucle)');
  End;
End;

Procedure GenGoto(N : LongInt);
Var S : PPSym; I, T : LongInt; OnStack : Boolean;
Begin
  S := Lookup1(PN^[N].Blk, PN^[N].S);
  If (S = Nil) Or (S^.Kind <> SY_LABEL) Then
  Begin
    If (S <> Nil) And (S^.Kind = SY_VAR) And (S^.Base = TB_LABEL) Then
      NErr(N, 'GOTO vers une variable LABEL non pris en charge')
    Else
      NErr(N, #130 + 'tiquette inconnue : ' + NameOf(PN^[N].S));
    Exit;
  End;
  If (S^.Blk = Nil) Or (S^.Blk^.Owner <> C^.Proc) Or C^.IsUnit Then
  Begin
    NErr(N, 'GOTO hors de la proc' + #130 + 'dure (GOTO non local) non pris en charge : ' + NameOf(S^.Name));
    Exit;
  End;
  OnStack := False;
  For I := 1 To C^.NLs Do If C^.Ls[I] = S^.LblList Then OnStack := True;
  If Not OnStack Then
  Begin
    NErr(N, 'GOTO ' + NameOf(S^.Name) + ' : l''' + #130 + 'tiquette est dans un groupe qui n''englobe pas le GOTO (non pris en charge)');
    Exit;
  End;
  T := 0;
  For I := C^.NFr DownTo 1 Do
    If (C^.Fr[I].Kind = FR_DISP) And (C^.Fr[I].Node = S^.LblList) Then Begin T := I; Break; End;
  If T = 0 Then
  Begin
    NErr(N, 'GOTO : erreur interne (aiguillage introuvable)');
    Exit;
  End;
  If C^.InUnit > 0 Then MEmit('PlGoOut;');
  JumpTo(T, S^.LblCode, True);
End;

{ ---------------- autres instructions ---------------- }

Procedure GenIf(N : LongInt);
Var V : TVal;
Begin
  V := GenExpr(PN^[N].A);
  If V.K = VK_AGG Then NErr(N, 'IF : condition de type tableau');
  ToBool(V);
  MEmit('IF ' + V.T + ' THEN');
  Inc(C^.Ind);
  GenList(PN^[N].B);
  Dec(C^.Ind);
  If PN^[N].C > 0 Then
  Begin
    MEmit('ELSE');
    Inc(C^.Ind);
    GenList(PN^[N].C);
    Dec(C^.Ind);
  End;
  MEmit('END;');
End;

Procedure GenSelect(N : LongInt);
Var Subj, E, V, R : TVal; W, X, Depth, I : LongInt; Cond : String; HasSubj : Boolean;
Begin
  HasSubj := PN^[N].A <> 0;
  If HasSubj Then
  Begin
    Subj := GenExpr(PN^[N].A);
    If Subj.K = VK_AGG Then NErr(N, 'SELECT : tableau ou structure');
    If (Subj.K In [VK_I, VK_R, VK_B, VK_P]) And Not Subj.IsC And Not Subj.Lv Then Hoist(Subj);
    If (Subj.K In [VK_S, VK_T]) And Not Subj.Lv And (Subj.CS < 0) Then Hoist(Subj);
  End;
  Depth := 0;
  W := PN^[N].B;
  While W > 0 Do
  Begin
    Cond := '';
    X := PN^[W].A;
    While X > 0 Do
    Begin
      E := GenExpr(X);
      If HasSubj Then
      Begin
        V := Subj;
        CmpOp(PK_EQ, V, E, X, R);
      End
      Else
      Begin
        R := E;
        ToBool(R);
      End;
      If Cond = '' Then Cond := R.T Else Cond := Cond + ' OR ' + R.T;
      If Length(Cond) > 150 Then
      Begin
        Inc(C^.NTb);
        MEmit('tb' + IStr(C^.NTb) + ' := ' + Cond + ';');
        Cond := 'tb' + IStr(C^.NTb);
      End;
      X := PN^[X].Nx;
    End;
    If Cond = '' Then Cond := 'FALSE';
    MEmit('IF ' + Cond + ' THEN');
    Inc(C^.Ind);
    GenList(PN^[W].B);
    Dec(C^.Ind);
    MEmit('ELSE');
    Inc(C^.Ind);
    Inc(Depth);
    W := PN^[W].Nx;
  End;
  If PN^[N].C > 0 Then GenList(PN^[N].C)
  Else
  Begin
    MEmit('PlNoSel;');
    C^.MayRaise := True;
    EmitCheck;
  End;
  For I := 1 To Depth Do
  Begin
    Dec(C^.Ind);
    MEmit('END;');
  End;
End;

Procedure GenCallStmt(N : LongInt);
Var R : LongInt; S : PPSym; Amb : Boolean; B : PPBlk; W : String;
Begin
  R := PN^[N].A;
  S := ResolveRef(R, Amb);
  W := NameOf(PN^[PN^[R].A].S);
  B := Nil;
  If S = Nil Then
  Begin
    If (W = 'PLIRETC') Or (W = 'PLIDUMP') Or (W = 'PLITEST') Or (W = 'PLICKPT') Or (W = 'PLIREST') Then
    Begin
      NWarn(N, 'CALL ' + W + ' ignor' + #130);
      Exit;
    End;
    NErr(N, 'proc' + #130 + 'dure inconnue : ' + W);
    Exit;
  End;
  If S^.Kind = SY_PROC Then B := S^.Proc
  Else If S^.Kind = SY_ENTRY Then
  Begin
    B := EntryProc(S);
    If B = Nil Then
    Begin
      NErr(N, 'proc' + #130 + 'dure externe introuvable : ' + W);
      Exit;
    End;
  End
  Else
  Begin
    NErr(N, W + ' n''est pas une proc' + #130 + 'dure');
    Exit;
  End;
  If ProcRetKind(B) In [VK_I, VK_R, VK_P] Then
  Begin
    NErr(N, 'CALL d''une fonction (RETURNS) : utiliser sa valeur dans une expression');
    Exit;
  End;
  MEmit(GenCall(B, R) + ';');
End;

Procedure GenReturn(N : LongInt);
Var V, Tg : TVal; RS : PPSym; K : LongInt; T : String;
Begin
  If C^.IsUnit Then
  Begin
    If PN^[N].A <> 0 Then NErr(N, 'RETURN(valeur) dans une ON-unit');
    MEmit('RETURN;');
    Exit;
  End;
  If C^.InUnit > 0 Then
  Begin
    NErr(N, 'RETURN dans une ON-unit qui contient un GOTO : non pris en charge');
    Exit;
  End;
  RS := Nil;
  If C^.Proc <> Nil Then RS := C^.Proc^.Ret;
  If PN^[N].A = 0 Then
  Begin
    If RS <> Nil Then NErr(N, 'RETURN sans valeur dans une fonction (RETURNS)');
    EmitEpilogue;
    MEmit('RETURN' + DummyRet + ';');
    Exit;
  End;
  If RS = Nil Then
  Begin
    NErr(N, 'RETURN(valeur) dans une proc' + #130 + 'dure sans RETURNS');
    Exit;
  End;
  V := GenExpr(PN^[N].A);
  K := ProcRetKind(C^.Proc);
  Case K Of
    VK_I, VK_R, VK_P :
      Begin
        VInit(Tg);
        If K = VK_I Then Begin Tg.K := VK_I; Tg.T := NewTi; End
        Else If K = VK_R Then Begin Tg.K := VK_R; Tg.T := NewTr; Tg.Q := RS^.Q; End
        Else Begin Tg.K := VK_P; Inc(C^.NTq); BufLn(C^.QDecl, '  tq' + IStr(C^.NTq) + ' : ADDRESS;'); Tg.T := 'tq' + IStr(C^.NTq); End;
        Tg.P := RS^.P; Tg.Lv := True; Tg.Sym := RS;
        AssignTo(Tg, V, N);
        EmitEpilogue;
        MEmit('RETURN ' + Tg.T + ';');
      End;
    VK_S, VK_T :
      Begin
        If K = VK_T Then ToBits(V) Else ToStr(V);
        If RS^.Vary Or (RS^.SLen < 0) Then MEmit('PlRetS(' + V.A + ', ' + V.L + ');')
        Else MEmit('PlRetF(' + V.A + ', ' + V.L + ', ' + IStr(RS^.SLen) + ', ' + BoolTxt(K = VK_T) + ');');
        EmitEpilogue;
        MEmit('RETURN;');
      End;
  End;
End;

Procedure GenOnStmt(N : LongInt);
Var Cn, K : LongInt; Q : String; V : TVal; S : PPSym; Amb : Boolean;
Begin
  K := PN^[N].G;
  Cn := PN^[N].A;
  C^.UsesOm := True;
  While Cn > 0 Do
  Begin
    Q := '0';
    If PN^[Cn].A <> 0 Then
    Begin
      If PN^[Cn].Op = 18 Then
      Begin
        S := ResolveRef(PN^[Cn].A, Amb);
        If (S = Nil) Or (S^.Kind <> SY_COND) Then NErr(Cn, 'CONDITION : nom non d' + #130 + 'clar' + #130 + ' comme CONDITION')
        Else Q := IStr(S^.CondId);
      End
      Else Q := FileIdOf(PN^[Cn].A, 1);
    End
    Else If PN^[Cn].Op In [2, 5, 14, 15, 16, 22] Then Q := '1';
    If PN^[N].C = 1 Then MEmit('PlOn(' + IStr(PN^[Cn].Op) + ', ' + Q + ', 0, om);')
    Else MEmit('PlOn(' + IStr(PN^[Cn].Op) + ', ' + Q + ', ' + IStr(K) + ', om);');
    Cn := PN^[Cn].Nx;
  End;
  If (K > 0) And (UnitKind^[K] In [1, 2]) Then GenUnitProc(K);
End;

Procedure GenSignalRevert(N : LongInt; IsSignal : Boolean);
Var Cn : LongInt; Q : String; S : PPSym; Amb : Boolean;
Begin
  Cn := PN^[N].A;
  While Cn > 0 Do
  Begin
    Q := '0';
    If PN^[Cn].A <> 0 Then
    Begin
      If PN^[Cn].Op = 18 Then
      Begin
        S := ResolveRef(PN^[Cn].A, Amb);
        If (S = Nil) Or (S^.Kind <> SY_COND) Then NErr(Cn, 'CONDITION : nom non d' + #130 + 'clar' + #130 + ' comme CONDITION')
        Else Q := IStr(S^.CondId);
      End
      Else Q := FileIdOf(PN^[Cn].A, 1);
    End
    Else If PN^[Cn].Op In [2, 5, 14, 15, 16, 22] Then Q := '1';
    If IsSignal Then
    Begin
      MEmit('PlSignal(' + IStr(PN^[Cn].Op) + ', ' + Q + ');');
      C^.MayRaise := True;
    End
    Else
    Begin
      C^.UsesOm := True;
      MEmit('PlRevert(' + IStr(PN^[Cn].Op) + ', ' + Q + ', om);');
    End;
    Cn := PN^[Cn].Nx;
  End;
End;

Procedure GenOpenClose(N : LongInt; IsOpen : Boolean);
Var O : LongInt; Fid : String; V, Ls, Ps : TVal; TA, TL : String;
Begin
  O := PN^[N].A;
  While O > 0 Do
  Begin
    Fid := FileIdOf(PN^[O].A, 0);
    If IsOpen Then
    Begin
      If PN^[O].B <> 0 Then
      Begin
        V := GenExpr(PN^[O].B);
        ToStr(V);
        TA := V.A; TL := V.L;
      End
      Else Begin TA := 'NIL'; TL := '0'; End;
      If PN^[O].C <> 0 Then Begin Ls := GenExpr(PN^[O].C); ToInt(Ls); End Else VInt(Ls, '0', 15);
      If PN^[O].D <> 0 Then Begin Ps := GenExpr(PN^[O].D); ToInt(Ps); End Else VInt(Ps, '0', 15);
      MEmit('PlOpen(' + Fid + ', ' + IStr(PN^[O].Op) + ', ' + TA + ', ' + TL + ', ' + Ls.T + ', ' + Ps.T + ');');
    End
    Else MEmit('PlClose(' + Fid + ');');
    O := PN^[O].Nx;
  End;
  C^.MayRaise := True;
End;

Procedure GenReadWrite(N : LongInt; IsRead : Boolean);
Var Fid, A, L, K : String; V : TVal;
Begin
  Fid := FileIdOf(PN^[N].A, 1);
  If PN^[N].B = 0 Then Exit;
  GenRef(PN^[N].B, V, IsRead);
  If Not V.Lv Then
  Begin
    NErr(N, 'READ INTO, WRITE FROM : une variable est attendue');
    Exit;
  End;
  If (V.K In [VK_S, VK_T]) Or V.Pic Then
  Begin
    If V.Vary Then
    Begin
      If IsRead Then
      Begin
        If V.VParam Then Begin A := V.D; L := 'L' + Copy(V.D, 2, 10); End
        Else Begin A := 'ADR(' + V.D + ')'; L := IStr(V.Sym^.SLen); End;
        K := '2';
      End
      Else Begin A := V.A; L := V.L; K := '1'; End;
    End
    Else Begin A := V.A; L := V.L; K := '1'; End;
  End
  Else
  Begin
    A := 'ADR(' + V.D + ')';
    L := 'INTEGER(SIZE(' + V.D + '))';
    K := '0';
  End;
  If IsRead Then MEmit('PlRead(' + Fid + ', ' + A + ', ' + L + ', ' + K + ');')
  Else MEmit('PlWrite(' + Fid + ', ' + A + ', ' + L + ', ' + K + ');');
  C^.MayRaise := True;
End;

Procedure GenAllocFree(N : LongInt; IsAlloc : Boolean);
Var A : LongInt; S, PS : PPSym; Amb : Boolean; Sz : String; Tg, V : TVal; PR : LongInt;
Begin
  A := PN^[N].A;
  While A > 0 Do
  Begin
    S := ResolveRef(PN^[A].A, Amb);
    If (S = Nil) Or (S^.Kind <> SY_VAR) Or (S^.Parent <> Nil) Or (S^.Store <> ST_BASED) Then
    Begin
      NErr(A, 'ALLOCATE, FREE : variable BASED de niveau 1 attendue');
      A := PN^[A].Nx;
      Continue;
    End;
    Sz := 'INTEGER(SIZE(' + FullType(S) + '))';
    If IsAlloc Then
    Begin
      If PN^[A].B <> 0 Then PR := PN^[A].B Else PR := S^.ABasedNode;
      If (PR = 0) Or (PN^[PR].K <> NK_REF) Then
      Begin
        NErr(A, 'ALLOCATE : SET(pointeur) attendu');
        A := PN^[A].Nx;
        Continue;
      End;
      GenRef(PR, Tg, True);
      If (Tg.K <> VK_P) Or Not Tg.Lv Then NErr(A, 'ALLOCATE : pointeur attendu dans SET')
      Else MEmit(Tg.T + ' := PlAlloc(' + Sz + ');');
    End
    Else
    Begin
      If PN^[PN^[A].A].B <> 0 Then V := GenExpr(PN^[PN^[A].A].B)
      Else If S^.ABasedNode <> 0 Then V := GenExpr(S^.ABasedNode)
      Else VInit(V);
      If V.K <> VK_P Then NErr(A, 'FREE : pointeur attendu')
      Else MEmit('PlFree(' + V.T + ', ' + Sz + ');');
    End;
    A := PN^[A].Nx;
  End;
  C^.MayRaise := True;
End;

Procedure GenDisplay(N : LongInt);
Var V, Tg, R : TVal; K : LongInt;
Begin
  V := GenExpr(PN^[N].A);
  If V.K = VK_AGG Then NErr(N, 'DISPLAY : tableau ou structure');
  ToStr(V);
  If PN^[N].B <> 0 Then
  Begin
    K := NewTa;
    MEmit('PlReply(' + V.A + ', ' + V.L + ', ta' + IStr(K) + ', tl' + IStr(K) + ');');
    VTa(R, K, False);
    AssignRef(PN^[N].B, 0, R, True, 0, False, N);
  End
  Else MEmit('PlDisp(' + V.A + ', ' + V.L + ');');
End;

{ ---------------- initialisation des variables ---------------- }

Procedure InitScalar(S : PPSym; Const D : String; E : LongInt);
Var Tg, V : TVal;
Begin
  ValOfDesig(S, D, False, Tg);
  V := GenExpr(E);
  AssignTo(Tg, V, E);
End;

{ designateur de l'element de rang lineaire Lin (texte) d'un membre ou tableau }
Function LinDesig(S : PPSym; Const Top : String; Const Lin : String; IsConst : Boolean; LinC : LongInt) : String;
Var Chain : Array[1..32] Of PPSym; NC, I, J, Total, Stride, K, N : LongInt; D, Sub : String;
    Lo, Cnt : Array[1..64] Of LongInt; ND : LongInt;
Begin
  NC := 0;
  While S <> Nil Do Begin If NC < 32 Then Begin Inc(NC); Chain[NC] := S; End; S := S^.Parent; End;
  ND := 0;
  For I := NC DownTo 1 Do
    For J := 1 To Chain[I]^.NDim Do
    Begin
      Inc(ND);
      Lo[ND] := Chain[I]^.DLo[J];
      Cnt[ND] := Chain[I]^.DHi[J] - Chain[I]^.DLo[J] + 1;
    End;
  D := Top;
  K := 0;
  For I := NC DownTo 1 Do
  Begin
    If I < NC Then D := D + '.F' + IStr(Chain[I]^.Idx);
    If Chain[I]^.NDim > 0 Then
    Begin
      Sub := '';
      For J := 1 To Chain[I]^.NDim Do
      Begin
        Inc(K);
        Stride := 1;
        For N := K + 1 To ND Do Stride := Stride * Cnt[N];
        If J > 1 Then Sub := Sub + ', ';
        If IsConst Then Sub := Sub + IStr(Lo[K] + (LinC Div Stride) Mod Cnt[K])
        Else Sub := Sub + IStr(Lo[K]) + ' + (' + Lin + ' DIV ' + IStr(Stride) + ') MOD ' + IStr(Cnt[K]);
      End;
      D := D + '[' + Sub + ']';
    End;
  End;
  LinDesig := D;
End;

Function TotalElems(S : PPSym) : LongInt;
Var T, I : LongInt;
Begin
  T := 1;
  While S <> Nil Do
  Begin
    For I := 1 To S^.NDim Do T := T * (S^.DHi[I] - S^.DLo[I] + 1);
    S := S^.Parent;
  End;
  TotalElems := T;
End;

Procedure InitItems(S : PPSym; Const Top : String; H : LongInt; Var Lin : LongInt; Total : LongInt);
Var N, F, I, J : LongInt; Tg, V : TVal; T : String;
Begin
  N := H;
  While (N > 0) And (Lin < Total) Do
  Begin
    F := 1;
    If PN^[N].Op = 1 Then
    Begin
      If Not PConstInt(PN^[N].A, F) Then F := 1;
    End
    Else If PN^[N].Op = 2 Then F := Total - Lin;
    If F > Total - Lin Then F := Total - Lin;
    If PN^[N].D = 1 Then
    Begin
      For I := 1 To F Do InitItems(S, Top, PN^[N].C, Lin, Total);
    End
    Else If PN^[N].D = 2 Then Lin := Lin + F
    Else If (F > 4) And (PN^[N].B <> 0) Then
    Begin
      T := NewTi;
      MEmit('FOR ' + T + ' := ' + IStr(Lin) + ' TO ' + IStr(Lin + F - 1) + ' DO');
      Inc(C^.Ind);
      ValOfDesig(S, LinDesig(S, Top, T, False, 0), False, Tg);
      V := GenExpr(PN^[N].B);
      AssignTo(Tg, V, N);
      Dec(C^.Ind);
      MEmit('END;');
      Lin := Lin + F;
    End
    Else
      For I := 1 To F Do
      Begin
        If PN^[N].B <> 0 Then
        Begin
          ValOfDesig(S, LinDesig(S, Top, '', True, Lin), False, Tg);
          V := GenExpr(PN^[N].B);
          AssignTo(Tg, V, N);
        End;
        Inc(Lin);
      End;
    N := PN^[N].Nx;
  End;
End;

{ INITIAL d'une variable (et de ses membres) }
Procedure GenInitSym(S : PPSym; Const Top : String);
Var Cc : PPSym; Lin, Total : LongInt; D : String;
Begin
  If S^.AInitNode <> 0 Then
  Begin
    If S^.Child <> Nil Then NErr(S^.AInitNode, 'INITIAL sur une structure : le placer sur les membres')
    Else
    Begin
      Total := TotalElems(S);
      If (Total = 1) And (SymDims(S) = 0) Then
      Begin
        If S^.Parent = Nil Then D := Top Else D := LinDesig(S, Top, '', True, 0);
        If PN^[S^.AInitNode].B <> 0 Then InitScalar(S, D, PN^[S^.AInitNode].B)
        Else If PN^[S^.AInitNode].C <> 0 Then
        Begin
          Lin := 0;
          InitItems(S, Top, S^.AInitNode, Lin, 1);
        End;
      End
      Else
      Begin
        Lin := 0;
        InitItems(S, Top, S^.AInitNode, Lin, Total);
      End;
      If C^.StrUsed Then Begin MEmit('PlRel(mk);'); C^.UsesMk := True; C^.StrUsed := False; End;
    End;
  End;
  Cc := S^.Child;
  While Cc <> Nil Do
  Begin
    GenInitSym(Cc, Top);
    Cc := Cc^.Sib;
  End;
End;

Function HasAnyInit(S : PPSym) : Boolean;
Var Cc : PPSym;
Begin
  HasAnyInit := True;
  If S^.AInitNode <> 0 Then Exit;
  Cc := S^.Child;
  While Cc <> Nil Do
  Begin
    If HasAnyInit(Cc) Then Exit;
    Cc := Cc^.Sib;
  End;
  HasAnyInit := False;
End;

{ variables automatiques d'un bloc : INITIAL a l'entree }
Procedure GenBlockInits(B : PPBlk; Statics : Boolean);
Var S : PPSym;
Begin
  S := B^.Syms;
  While S <> Nil Do
  Begin
    If (S^.Kind = SY_VAR) And (S^.Parent = Nil) And (S^.Name <> -1) And (S^.ParamNo = 0) And S^.Done Then
      If ((S^.Store = ST_STATIC) = Statics) And (S^.Store In [ST_AUTO, ST_STATIC]) Then
        If HasAnyInit(S) Then
        Begin
          C^.Blk := B;
          GenInitSym(S, 'V' + IStr(S^.Idx));
        End;
    S := S^.Next;
  End;
End;

{ ---------------- listes et instructions ---------------- }

Function IsDispList(H : LongInt) : Boolean;
Var I : LongInt;
Begin
  IsDispList := False;
  For I := 1 To C^.NDisp Do If C^.Disp[I] = H Then Begin IsDispList := True; Exit; End;
End;

Function StmtTargetSeg(N, H : LongInt; Var Codes : Array Of LongInt; Var NCodes : LongInt; Seg : LongInt) : Boolean;
Var L : LongInt; S : PPSym;
Begin
  StmtTargetSeg := False;
  L := PN^[N].Lb;
  While L > 0 Do
  Begin
    If PN^[L].A > 0 Then
    Begin
      S := PSyms^[PN^[L].A - 1];
      If (S^.LblCode <> 0) And (S^.LblList = H) Then
      Begin
        StmtTargetSeg := True;
        If NCodes <= High(Codes) Div 2 Then
        Begin
          Codes[NCodes * 2] := S^.LblCode;
          Codes[NCodes * 2 + 1] := Seg;
          Inc(NCodes);
        End;
      End;
    End;
    L := PN^[L].Nx;
  End;
End;

Procedure GenList(H : LongInt);
Var N, Seg, NCodes, I : LongInt; St : String; F : TFrame; Codes : Array[0..255] Of LongInt; Opened : Boolean;
Begin
  If C^.NLs >= MAXLS Then
  Begin
    NErr(H, 'imbrication trop profonde');
    Exit;
  End;
  Inc(C^.NLs);
  C^.Ls[C^.NLs] := H;
  If Not IsDispList(H) Then
  Begin
    N := H;
    While N > 0 Do
    Begin
      GenStmt(N);
      N := PN^[N].Nx;
    End;
    Dec(C^.NLs);
    Exit;
  End;
  { aiguillage }
  C^.UsesJx := True;
  St := NewTi;
  MEmit(St + ' := 0;');
  MPushFrame(FR_DISPO, H);
  MEmit('LOOP');
  Inc(C^.Ind);
  MPushFrame(FR_DISP, H);
  MEmit('LOOP');
  Inc(C^.Ind);
  Seg := 0; NCodes := 0;
  MEmit('IF ' + St + ' <= 0 THEN');
  Inc(C^.Ind);
  N := H;
  While N > 0 Do
  Begin
    If PN^[N].Lb > 0 Then
    Begin
      Opened := False;
      I := NCodes;
      If StmtTargetSeg(N, H, Codes, I, Seg + 1) Then
      Begin
        Inc(Seg);
        NCodes := I;
        Dec(C^.Ind);
        MEmit('END;');
        MEmit('IF ' + St + ' <= ' + IStr(Seg) + ' THEN');
        Inc(C^.Ind);
      End;
    End;
    GenStmt(N);
    N := PN^[N].Nx;
  End;
  Dec(C^.Ind);
  MEmit('END;');
  MEmit('jx := -1; EXIT');
  Dec(C^.Ind);
  PopFrame(F);
  MEmit('END;');
  MEmit('IF jx = -1 THEN jx := 0; EXIT');
  For I := 0 To NCodes - 1 Do
    MEmit('ELSIF jx = ' + IStr(Codes[I * 2]) + ' THEN ' + St + ' := ' + IStr(Codes[I * 2 + 1]) + '; jx := 0');
  MEmit('ELSE EXIT');
  MEmit('END');
  Dec(C^.Ind);
  PopFrame(F);
  MEmit('END;');
  If F.NeedProp Then MEmit('IF jx # 0 THEN EXIT END;');
  Dec(C^.NLs);
End;

Procedure GenBeginBlock(N : LongInt);
Var B, SaveB : PPBlk;
Begin
  B := PN^[N].Blk;
  SaveB := C^.Blk;
  GenBlockInits(B, False);
  C^.Blk := B;
  GenList(B^.Body);
  C^.Blk := SaveB;
End;

Procedure GenStmt(N : LongInt);
Var SaveStr, SaveRaise : Boolean; SaveB : PPBlk;
Begin
  If ErrLimitHit Then Exit;
  If PN^[N].K In [NS_PROC, NS_NULL, NS_FORMAT] Then
  Begin
    If PN^[N].K = NS_FORMAT Then NWarn(N, 'instruction FORMAT ignor' + #130 + 'e (formats distants non pris en charge)');
    Exit;
  End;
  SaveB := C^.Blk;
  If PN^[N].Blk <> Nil Then C^.Blk := PN^[N].Blk;
  EmitMark(N);
  PrgLine(PN^[N].Ln);
  SaveStr := C^.StrUsed; SaveRaise := C^.MayRaise;
  C^.StrUsed := False; C^.MayRaise := False;
  Case PN^[N].K Of
    NS_ASSIGN : GenAssign(N);
    NS_IF : GenIf(N);
    NS_DO : GenDo(N);
    NS_SELECT : GenSelect(N);
    NS_GOTO : GenGoto(N);
    NS_CALL : GenCallStmt(N);
    NS_RETURN : GenReturn(N);
    NS_STOP : MEmit('PlStop;');
    NS_LEAVE : GenLeaveIter(N, True);
    NS_ITERATE : GenLeaveIter(N, False);
    NS_PUT : GenPutGet(N, True);
    NS_GET : GenPutGet(N, False);
    NS_DISPLAY : GenDisplay(N);
    NS_OPEN : GenOpenClose(N, True);
    NS_CLOSE : GenOpenClose(N, False);
    NS_READ : GenReadWrite(N, True);
    NS_WRITE : GenReadWrite(N, False);
    NS_ON : GenOnStmt(N);
    NS_SIGNAL : GenSignalRevert(N, True);
    NS_REVERT : GenSignalRevert(N, False);
    NS_ALLOC : GenAllocFree(N, True);
    NS_FREE : GenAllocFree(N, False);
    NS_BEGIN : GenBeginBlock(N);
    NS_DELAY :
      Begin
        V0Tmp := GenExpr(PN^[N].A);
        ToInt(V0Tmp);
        MEmit('PlDelay(' + V0Tmp.T + ');');
      End;
  End;
  If C^.StrUsed Then
  Begin
    MEmit('PlRel(mk);');
    C^.UsesMk := True;
  End;
  If C^.MayRaise And Not (PN^[N].K In [NS_IF, NS_DO, NS_SELECT, NS_BEGIN]) Then EmitCheck;
  C^.StrUsed := SaveStr; C^.MayRaise := SaveRaise;
  C^.Blk := SaveB;
End;

{ ---------------- procedures Modula-2 ---------------- }

Function NewCtx(B : PPBlk; P : PPBlk) : PCtx;
Var X : PCtx;
Begin
  New(X);
  FillChar(X^, SizeOf(TCtx), 0);
  BufInit(X^.Body); BufInit(X^.Nest); BufInit(X^.QDecl);
  X^.Blk := B;
  X^.Proc := P;
  X^.Ind := 1;
  X^.Parent := C;
  NewCtx := X;
End;

{ ti* : la premiere boucle de DeclTemps ecrit en une ou plusieurs lignes }
Procedure DeclTi(Var B : TBuf; N : LongInt);
Var I : LongInt; S : String;
Begin
  S := '  ';
  For I := 1 To N Do
  Begin
    S := S + 'ti' + IStr(I);
    If (Length(S) > 200) Or (I = N) Then Begin BufLn(B, S + ' : INTEGER;'); S := '  '; End
    Else S := S + ', ';
  End;
End;

Procedure DeclTemps(Var B : TBuf; X : PCtx; WithMk : Boolean);
Var I : LongInt; S : String;
Begin
  If X^.NTi > 0 Then DeclTi(B, X^.NTi);
  If X^.NTr > 0 Then
  Begin
    S := '  ';
    For I := 1 To X^.NTr Do
    Begin
      S := S + 'tr' + IStr(I);
      If (Length(S) > 200) Or (I = X^.NTr) Then Begin BufLn(B, S + ' : LONGREAL;'); S := '  '; End
      Else S := S + ', ';
    End;
  End;
  If X^.NTb > 0 Then
  Begin
    S := '  ';
    For I := 1 To X^.NTb Do
    Begin
      S := S + 'tb' + IStr(I);
      If (Length(S) > 200) Or (I = X^.NTb) Then Begin BufLn(B, S + ' : BOOLEAN;'); S := '  '; End
      Else S := S + ', ';
    End;
  End;
  If X^.NTa > 0 Then
  Begin
    S := '  ';
    For I := 1 To X^.NTa Do
    Begin
      S := S + 'ta' + IStr(I);
      If (Length(S) > 200) Or (I = X^.NTa) Then Begin BufLn(B, S + ' : ADDRESS;'); S := '  '; End
      Else S := S + ', ';
    End;
    S := '  ';
    For I := 1 To X^.NTa Do
    Begin
      S := S + 'tl' + IStr(I);
      If (Length(S) > 200) Or (I = X^.NTa) Then Begin BufLn(B, S + ' : INTEGER;'); S := '  '; End
      Else S := S + ', ';
    End;
  End;
  BufAppendB(B, X^.QDecl);
  If WithMk Then
  Begin
    If X^.UsesMk Then BufLn(B, '  mk : INTEGER;');
    If X^.UsesOm Or X^.IsMain Then BufLn(B, '  om : INTEGER;');
    If X^.UsesJx Then BufLn(B, '  jx : INTEGER;');
  End;
End;

Procedure MEntryCode(Var B : TBuf; X : PCtx);
Begin
  If X^.UsesMk Then BufLn(B, '  mk := PlMark();');
  If X^.UsesOm Or X^.IsMain Then BufLn(B, '  om := PlOnMark();');
  If X^.UsesJx Then BufLn(B, '  jx := 0;');
End;

Function FormalOf(S : PPSym) : String;
Var N : String;
Begin
  N := 'V' + IStr(S^.Idx);
  If (S^.Child <> Nil) Or (S^.NDim > 0) Then
  Begin
    If S^.DStar Then FormalOf := 'VAR ' + N + ' : ARRAY OF ' + ElemType(S) + '; LO' + IStr(S^.Idx) + ' : INTEGER'
    Else FormalOf := 'VAR ' + N + ' : ' + FullType(S);
    Exit;
  End;
  Case S^.Base Of
    TB_CHAR, TB_BIT, TB_PIC : FormalOf := N + ' : ADDRESS; L' + IStr(S^.Idx) + ' : INTEGER';
    TB_PTR : FormalOf := 'VAR ' + N + ' : ADDRESS';
  Else
    If IsIntSym(S) Then FormalOf := 'VAR ' + N + ' : INTEGER'
    Else FormalOf := 'VAR ' + N + ' : LONGREAL';
  End;
End;

{ variables locales d'une procedure recursive : blocs dont elle est proprietaire }
Procedure DeclLocals(Var B : TBuf; P : PPBlk; Var Zero : TBuf);
Var I : LongInt; Bk : PPBlk; S : PPSym;
Begin
  If Not P^.Recursive Then Exit;
  For I := 0 To PBlkCnt - 1 Do
  Begin
    Bk := PBlks^[I];
    If Bk^.Owner <> P Then Continue;
    S := Bk^.Syms;
    While S <> Nil Do
    Begin
      If (S^.Kind = SY_VAR) And (S^.Parent = Nil) And (S^.Name <> -1) And S^.Done And (S^.Store = ST_AUTO) Then
      Begin
        BufLn(B, '  V' + IStr(S^.Idx) + ' : ' + FullType(S) + ';');
        BufLn(Zero, '  PlZero(ADR(V' + IStr(S^.Idx) + '), INTEGER(SIZE(V' + IStr(S^.Idx) + ')));');
      End;
      S := S^.Next;
    End;
  End;
End;

Procedure GenProc(B : PPBlk; Var Out : TBuf); Forward;

{ procedures internes de B (y compris celles des blocs BEGIN de B) }
Procedure GenNested(B : PPBlk);
Var I : LongInt; Q : PPBlk;
Begin
  For I := 0 To PBlkCnt - 1 Do
  Begin
    Q := PBlks^[I];
    If (Q^.Kind = BK_PROC) And (Q^.Parent <> Nil) And (Q^.Parent <> FileBlk) And (Q^.Parent^.Owner = B) Then
      GenProc(Q, C^.Nest);
  End;
End;

Procedure GenProc(B : PPBlk; Var Out : TBuf);
Var X : PCtx; Hdr, Zero : TBuf; S : String; I, K : LongInt; RK : LongInt; F : TFrame;
Begin
  X := NewCtx(B, B);
  C := X;
  X^.IsMain := B = MainBlk;
  RK := ProcRetKind(B);
  X^.IsFunc := RK In [VK_I, VK_R, VK_P];
  X^.Name := ProcName(B);
  { etiquettes visees, ON-units en ligne }
  ScanGotos(B^.Body);
  { corps }
  GenBlockInits(B, False);
  C^.Blk := B;
  GenList(B^.Body);
  If X^.UsesOm Or X^.IsMain Then MEmit('PlOnRel(om);');
  If X^.IsFunc Then
  Begin
    Case RK Of
      VK_I : MEmit('PlNoRet; RETURN 0');
      VK_R : MEmit('PlNoRet; RETURN 0.0');
      VK_P : MEmit('PlNoRet; RETURN NIL');
    End;
  End
  Else If RK In [VK_S, VK_T] Then MEmit('PlNoRet');
  { procedures internes }
  GenNested(B);
  { assemblage }
  BufInit(Hdr); BufInit(Zero);
  BufStr(Hdr, 'PROCEDURE ' + X^.Name);
  If B^.ParN > 0 Then
  Begin
    BufStr(Hdr, '(');
    For I := 1 To B^.ParN Do
    Begin
      If I > 1 Then BufStr(Hdr, '; ');
      BufStr(Hdr, FormalOf(B^.ParSym[I]));
    End;
    BufStr(Hdr, ')');
  End
  Else If X^.IsFunc Then BufStr(Hdr, '()');
  Case RK Of
    VK_I : BufStr(Hdr, ' : INTEGER');
    VK_R : BufStr(Hdr, ' : LONGREAL');
    VK_P : BufStr(Hdr, ' : ADDRESS');
  End;
  BufLn(Hdr, ';');
  BufLn(Hdr, '(* ' + NameOf(B^.ProcSym^.Name) + ' *)');
  BufLn(Hdr, 'VAR');
  BufLn(Hdr, '  zz' + IStr(B^.Idx) + ' : INTEGER;');
  DeclLocals(Hdr, B, Zero);
  DeclTemps(Hdr, X, True);
  BufAppendB(Hdr, X^.Nest);
  BufLn(Hdr, 'BEGIN');
  MEntryCode(Hdr, X);
  BufAppendB(Hdr, Zero);
  { INITIAL des variables locales (procedure recursive) : apres la mise a zero }
  BufAppendB(Hdr, X^.Body);
  BufLn(Hdr, 'END ' + X^.Name + ';');
  BufLn(Hdr, '');
  C := X^.Parent;
  BufAppendB(Out, Hdr);
End;

{ ON-unit en procedure (niveau module ou imbriquee) }
Procedure GenUnitProc(K : LongInt);
Var X, Own : PCtx; N : LongInt; Hdr : TBuf; Owner : PPBlk;
Begin
  N := UnitNode^[K];
  If PN^[N].F = 1 Then Exit;   { deja produite }
  PN^[N].F := 1;
  Owner := PPBlk(UnitOwner^[K]);
  { contexte proprietaire (pour une ON-unit imbriquee) }
  Own := C;
  While (Own <> Nil) And (Own^.IsUnit Or (Own^.Proc <> Owner)) Do Own := Own^.Parent;
  X := NewCtx(PN^[N].Blk, Owner);
  X^.IsUnit := True;
  X^.Name := 'U' + IStr(K);
  C := X;
  GenList(PN^[N].B);
  BufInit(Hdr);
  BufLn(Hdr, 'PROCEDURE ' + X^.Name + ';');
  BufLn(Hdr, 'VAR');
  BufLn(Hdr, '  zu' + IStr(K) + ' : INTEGER;');
  DeclTemps(Hdr, X, True);
  BufAppendB(Hdr, X^.Nest);
  BufLn(Hdr, 'BEGIN');
  MEntryCode(Hdr, X);
  BufAppendB(Hdr, X^.Body);
  If X^.UsesOm Then BufLn(Hdr, '  PlOnRel(om);');
  BufLn(Hdr, 'END ' + X^.Name + ';');
  BufLn(Hdr, '');
  C := X^.Parent;
  If (UnitKind^[K] = 2) And (Own <> Nil) Then BufAppendB(Own^.Nest, Hdr)
  Else
  Begin
    If UnitKind^[K] = 2 Then UnitKind^[K] := 1;
    BufAppendB(UnitB, Hdr);
    Inc(NModUnits);
  End;
End;

{ ---------------- module ---------------- }

Const
  PL1LIB_IMPORTS : Array[1..9] Of String[200] = (
    'PlPend, PlHnd, PlStart, PlPool, PlPoolC, PlEnd, PlStop, PlMark, PlRel, PlVLen, PlBA, PlCat, PlAsgF, PlAsgB, PlAsgV, PlTmpS, PlTmpV, PlCopyS,',
    'PlCmpS, PlCmpB, PlTrue, PlSubstr, PlSubAsg, PlIndex, PlVerify, PlSearch, PlTally, PlTransl, PlRepeat, PlTrim, PlTrim3, PlCase, PlRev,',
    'PlJust, PlFill, PlRank, PlBitOp, PlBitNot, PlBool, PlCvI, PlCvD, PlCvF, PlCvP, PlCvBit, PlCvCB, PlCvBC, PlS2R, PlS2I, PlB2I, PlTrunc,',
    'PlDec, PlRound, PlDivR, PlDivI, PlModI, PlRemI, PlModR, PlRemR, PlPowI, PlPowR, PlMath, PlAtan2, PlRandom, PlDate, PlSignI, PlSignR,',
    'PlPutF, PlPutS, PlSkip, PlPage, PlLine, PlLsS, PlLsB, PlLsI, PlLsD, PlLsF, PlLsP, PlDName, PlFmt, PlEdS, PlEdB, PlEdI, PlEdD, PlEdF, PlPutE,',
    'PlGetF, PlGetS, PlGSkip, PlGtL, PlGtE, PlGtKind, PlGetE, PlDisp, PlReply, PlFile, PlOpen, PlClose, PlRead, PlWrite,',
    'PlOnMark, PlOnRel, PlOn, PlRevert, PlSignal, PlDone, PlOnCode, PlOnFile, PlCName, PlAlloc, PlFree, PlParm, PlRetS, PlRetF, PlRetGet,',
    'PlPicE, PlPicV, PlSubChk, PlNoUnit, PlTake, PlGoOut, PlZero, PlDelay, PlNoSel,',
    'PlNoRet;');

Procedure PoolEmit(Var B : TBuf);
Var I, J, Ch : LongInt; S : String; Run : Boolean;
Begin
  I := 0;
  While I < PoolB.Len Do
  Begin
    Ch := PoolB.P^[I];
    If (Ch >= 32) And (Ch <= 126) And (Ch <> 34) Then
    Begin
      J := I; S := '';
      While (J < PoolB.Len) And (J - I < 100) And (PoolB.P^[J] >= 32) And (PoolB.P^[J] <= 126) And (PoolB.P^[J] <> 34) Do
      Begin
        S := S + Chr(PoolB.P^[J]);
        Inc(J);
      End;
      If Length(S) = 1 Then BufLn(B, '  PlPoolC(' + PoolText(I) + ', ' + IStr(Ch) + ');')
      Else BufLn(B, '  PlPool(' + PoolText(I) + ', "' + S + '");');
      I := J;
    End
    Else
    Begin
      BufLn(B, '  PlPoolC(' + PoolText(I) + ', ' + IStr(Ch) + ');');
      Inc(I);
    End;
  End;
End;

Procedure GenModule(Var Out : TBuf);
Var X : PCtx; ProcB, Body, Hdr, VarB : TBuf; I, K : LongInt; B : PPBlk; S : PPSym; Nm : String;
Begin
  BufInit(ProcB); BufInit(Body); BufInit(Hdr); BufInit(UnitB); BufInit(VarB);
  { contexte du corps du module (initialisations) }
  X := NewCtx(FileBlk, Nil);
  X^.IsUnit := True;
  X^.Name := 'module';
  C := X;
  { procedures externes }
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    If (B^.Kind = BK_PROC) And (B^.Parent = FileBlk) Then
    Begin
      C := X;
      GenProc(B, ProcB);
    End;
  End;
  C := X;
  { initialisations : variables STATIC de tous les blocs }
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    GenBlockInits(B, True);
  End;
  GenBlockInits(FileBlk, False);
  { variables globales }
  For I := 0 To PSymCnt - 1 Do
  Begin
    S := PSyms^[I];
    If (S^.Kind = SY_VAR) And (S^.Parent = Nil) And (S^.Name > 0) And S^.Done And (S^.ParamNo = 0) And
       (S^.Store In [ST_AUTO, ST_STATIC]) And (S^.Blk <> Nil) And SymGlobal(S) Then
    Begin
      BufLn(VarB, '  V' + IStr(S^.Idx) + ' : ' + FullType(S) + ';   (* ' + NameOf(S^.Name) + ' *)');
      BufLn(Hdr, '  PlZero(ADR(V' + IStr(S^.Idx) + '), INTEGER(SIZE(V' + IStr(S^.Idx) + ')));');
    End;
  End;
  { en-tete }
  BufLn(Out, 'MODULE PliProg;');
  BufLn(Out, '(* produit par PL1C a partir de ' + SrcName[1] + ' *)');
  BufLn(Out, 'FROM SYSTEM IMPORT ADDRESS, ADR, CAST;');
  BufStr(Out, 'FROM PL1LIB IMPORT');
  For I := 1 To 9 Do BufLn(Out, '  ' + PL1LIB_IMPORTS[I]);
  If TypN > 0 Then
  Begin
    BufLn(Out, 'TYPE');
    For I := 0 To TypN - 1 Do
    Begin
      BufStr(Out, '  T' + IStr(I + 1) + ' = ');
      For K := 0 To TypLen^[I] - 1 Do BufB(Out, TypTxt.P^[TypOfs^[I] + K]);
      BufLn(Out, ';');
    End;
  End;
  BufLn(Out, 'VAR');
  BufLn(Out, '  KP : ADDRESS;');
  BufAppendB(Out, VarB);
  DeclTemps(Out, X, False);
  If X^.UsesMk Then BufLn(Out, '  mk : INTEGER;');
  BufLn(Out, '  om : INTEGER;');
  BufLn(Out, '  ta0 : ADDRESS; tl0 : INTEGER;');
  BufLn(Out, '');
  BufAppendB(Out, ProcB);
  BufAppendB(Out, UnitB);
  { aiguillage des ON-units de niveau module }
  BufLn(Out, 'PROCEDURE PlDsp() : BOOLEAN;');
  BufLn(Out, 'BEGIN');
  K := 0;
  For I := 1 To NUnits Do If (UnitKind^[I] = 1) And (PN^[UnitNode^[I]].F = 1) Then Inc(K);
  If K = 0 Then BufLn(Out, '  RETURN FALSE')
  Else
  Begin
    BufLn(Out, '  CASE PlHnd OF');
    K := 0;
    For I := 1 To NUnits Do
      If (UnitKind^[I] = 1) And (PN^[UnitNode^[I]].F = 1) Then
      Begin
        If K = 0 Then BufLn(Out, '    ' + IStr(I) + ' : PlTake; U' + IStr(I))
        Else BufLn(Out, '  | ' + IStr(I) + ' : PlTake; U' + IStr(I));
        Inc(K);
      End;
    BufLn(Out, '  ELSE RETURN FALSE');
    BufLn(Out, '  END;');
    BufLn(Out, '  PlDone;');
    BufLn(Out, '  RETURN TRUE');
  End;
  BufLn(Out, 'END PlDsp;');
  BufLn(Out, '');
  BufLn(Out, 'BEGIN');
  BufLn(Out, '  KP := PlStart(' + IStr(PoolB.Len + 4) + ');');
  PoolEmit(Out);
  If X^.UsesMk Then BufLn(Out, '  mk := PlMark();');
  BufLn(Out, '  om := PlOnMark();');
  { fichiers et conditions }
  For I := 1 To NFileSyms Do
  Begin
    S := FileSyms[I];
    Nm := NameOf(S^.Name);
    K := PoolAddS(Nm);
    BufLn(Out, '  PlFile(' + IStr(S^.FileId) + ', ' + PoolText(K) + ', ' + IStr(Length(Nm)) + ', ' + IStr(S^.AFileAttr) + ');');
  End;
  For I := 1 To NCondSyms Do
  Begin
    S := CondSyms[I];
    Nm := NameOf(S^.Name);
    K := PoolAddS(Nm);
    BufLn(Out, '  PlCName(' + IStr(S^.CondId) + ', ' + PoolText(K) + ', ' + IStr(Length(Nm)) + ');');
  End;
  BufAppendB(Out, Hdr);
  BufAppendB(Out, X^.Body);
  If MainBlk <> Nil Then
  Begin
    If MainBlk^.ParN = 0 Then BufLn(Out, '  ' + ProcName(MainBlk) + ';')
    Else
    Begin
      S := MainBlk^.ParSym[1];
      If (MainBlk^.ParN = 1) And (S^.Base = TB_CHAR) And (S^.NDim = 0) Then
      Begin
        BufLn(Out, '  PlParm(ta0, tl0);');
        If S^.Vary Then
          BufLn(Out, '  ' + ProcName(MainBlk) + '(PlTmpV(' + IStr(S^.SLen) + ', ta0, tl0), ' + IStr(S^.SLen) + ');')
        Else If S^.SLen >= 0 Then
          BufLn(Out, '  ' + ProcName(MainBlk) + '(PlTmpS(' + IStr(S^.SLen) + ', ta0, tl0, FALSE), ' + IStr(S^.SLen) + ');')
        Else
          BufLn(Out, '  ' + ProcName(MainBlk) + '(ta0, tl0);');
      End
      Else
        ErrorAt(MainBlk^.Ln, MainBlk^.Cl, 'OPTIONS(MAIN) : un seul param' + #138 + 'tre CHARACTER (ligne de commande) est admis');
    End;
  End;
  BufLn(Out, '  PlEnd');
  BufLn(Out, 'END PliProg.');
  C := Nil;
End;

{ ---------------- enchainement ---------------- }

Procedure PliAnalyze;
Var I : LongInt; B : PPBlk; First : PPBlk; N : LongInt;
Begin
  { declarations de tous les blocs (exterieur d'abord) }
  For I := 0 To PBlkCnt - 1 Do
  Begin
    CurBlk := PBlks^[I];
    ResolveBlockDecls(PBlks^[I]);
  End;
  { procedure principale }
  MainBlk := Nil; First := Nil;
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    If (B^.Kind = BK_PROC) And (B^.Parent = FileBlk) Then
    Begin
      If First = Nil Then First := B;
      If B^.IsMain Then
      Begin
        If MainBlk = Nil Then MainBlk := B
        Else ErrorAt(B^.Ln, B^.Cl, 'plusieurs proc' + #130 + 'dures OPTIONS(MAIN)');
      End;
    End
    Else If (B^.Kind = BK_PROC) And B^.IsMain Then
      ErrorAt(B^.Ln, B^.Cl, 'OPTIONS(MAIN) sur une proc' + #130 + 'dure interne');
  End;
  { sans OPTIONS(MAIN), la premiere procedure sert de programme
    principal ; en verification seule (/SYNTAX), un source qui n'a que
    des procedures externes (lie plus tard a un programme) n'a pas de
    programme principal }
  If (MainBlk = Nil) And (First <> Nil) And Not Opt.SyntaxOnly Then
  Begin
    MainBlk := First;
    WarnAt(First^.Ln, First^.Cl, 'aucune proc' + #130 + 'dure OPTIONS(MAIN) : ' + NameOf(First^.ProcSym^.Name) + ' sert de programme principal');
  End;
  If First = Nil Then ErrorNoPos('aucune proc' + #130 + 'dure dans le programme');
  If MainBlk <> Nil Then
    If MainBlk^.Ret <> Nil Then ErrorAt(MainBlk^.Ln, MainBlk^.Cl, 'la proc' + #130 + 'dure principale ne peut avoir RETURNS');
  FindRecursion;
  { etiquettes : listes }
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    If (B^.Kind = BK_PROC) And (B^.Parent = FileBlk) Then RegisterLists(B^.Body);
  End;
  { ON-units }
  For I := 0 To PBlkCnt - 1 Do
  Begin
    B := PBlks^[I];
    If (B^.Kind = BK_PROC) And (B^.Parent = FileBlk) Then AssignUnits(B^.Body);
  End;
End;

{ Partie 12 - Fichier ELF (essais sous Linux), ligne de commande       }
{ ==================================================================== }

Var
  TimeStart, TimeStep : LongInt;
  ExeSize : LongInt;

Function NowCs : LongInt;
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  NowCs := ((LongInt(H) * 60 + M) * 60 + S) * 100 + C;
End;

Function SinceCs(T0 : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := NowCs - T0;
  If D < 0 Then D := D + 8640000;
  SinceCs := D;
End;

Function SecStr(Cs : LongInt) : String;
Var F : String;
Begin
  F := IStr(Cs Mod 100);
  If Length(F) < 2 Then F := '0' + F;
  SecStr := IStr(Cs Div 100) + ',' + F + ' s';
End;

Procedure StepDone(Const Nm : String);
Begin
  If Opt.ShowTime Then OutLine('  ' + Nm + ' : ' + SecStr(SinceCs(TimeStep)));
  TimeStep := NowCs;
End;

Procedure Verbose(Const S : String);
Begin
  If Opt.Verbose And Not Opt.Quiet Then OutLine(S);
End;

{ /MAP : adresses des fonctions (aide a la mise au point) }
Procedure WriteMap;
Var F : Text; I : LongInt; Nm : String;
Begin
  Nm := Opt.OutFile;
  I := Length(Nm);
  While (I > 0) And (Nm[I] <> '.') And (Nm[I] <> '\') And (Nm[I] <> '/') Do Dec(I);
  If (I > 0) And (Nm[I] = '.') Then Nm := Copy(Nm, 1, I - 1);
  Assign(F, Nm + '.MAP');
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  For I := 1 To FnCnt Do
    If Fn^[I] <> Nil Then WriteLn(F, HexStr8(CodeVA + Fn^[I]^.Code), ' ', Fn^[I]^.Name);
  Close(F);
End;

Procedure WriteELF;
Var Base, CodeOfs, DataOfs, FileLen, MemLen, I : LongInt;
Begin
  Base := $08048000;
  CodeOfs := $100;
  DataOfs := AlignUp(CodeOfs + CodeB.Len, 16);
  CodeVA := Base + CodeOfs;
  DataVA := Base + DataOfs;
  BssVA := DataVA + AlignUp(DataB.Len, 16);
  ImpVA := 0;
  ApplyRel;
  For I := 0 To FixCnt - 1 Do
  Begin
    If Fix^[I].Kind = FX_REL32 Then Continue;
    If Fix^[I].InData Then
      BufPutD(DataB, Fix^[I].Ofs, FixTarget(Fix^[I], BufGetD(DataB, Fix^[I].Ofs)))
    Else
      BufPutD(CodeB, Fix^[I].Ofs, FixTarget(Fix^[I], BufGetD(CodeB, Fix^[I].Ofs)));
  End;
  FileLen := DataOfs + DataB.Len;
  MemLen := (BssVA - Base) + BssSize + 16;
  BufInit(OutB);
  OB($7F); OStr('ELF'); OB(1); OB(1); OB(1); OB(0);
  OD(0); OD(0);
  OW(2); OW(3); OD(1);
  OD(CodeVA + EntryCode);
  OD(52); OD(0); OD(0);
  OW(52); OW(32); OW(1); OW(40); OW(0); OW(0);
  OD(1); OD(0); OD(Base); OD(Base); OD(FileLen); OD(MemLen); OD(7); OD($1000);
  OPad(CodeOfs);
  For I := 0 To CodeB.Len - 1 Do OB(CodeB.P^[I]);
  OPad(DataOfs);
  For I := 0 To DataB.Len - 1 Do OB(DataB.P^[I]);
End;

{ ---------------- bilan ---------------- }

Procedure Bilan(Ok : Boolean);
Var S : String;
Begin
  S := IStr(ErrCnt) + ' erreur(s), ' + IStr(WarnCnt) + ' avertissement(s)';
  If Ok Then
  Begin
    If Opt.SyntaxOnly Then S := S + ', analyse seulement'
    Else If Opt.FullPaths Then S := S + ', ' + Opt.OutFile + ' (' + GroupStr(ExeSize) + ' octets)'
    Else S := S + ', ' + FileBase(Opt.OutFile) + ' (' + GroupStr(ExeSize) + ' octets)';
    OutLine('Compilation r' + #130 + 'ussie : ' + S + ', ' + SecStr(SinceCs(TimeStart)));
  End
  Else
    OutLine('Compilation ' + #130 + 'chou' + #130 + 'e : ' + S + ', ' + SecStr(SinceCs(TimeStart)));
End;

Procedure Finish(Ok : Boolean);
Begin
  If Ok Then PrgSet(7, 100) Else PrgSet(8, 100);
  Bilan(Ok);
  If Ok Then Halt(EXIT_OK) Else Halt(EXIT_ERRORS);
End;

{ ---------------- compilation ---------------- }

Procedure CompileRtFuncs;
Var I : LongInt; Changed : Boolean;
Begin
  Repeat
    Changed := False;
    For I := 1 To FnCnt Do
      If (Fn^[I]^.Code < 0) And (Fn^[I]^.Kind In [FK_RT, FK_THUNK]) Then
      Begin
        BackendFunc(I);
        Changed := True;
      End;
  Until Not Changed;
End;

{ fonctions declarees sans code (modules sans implementation) }
Procedure CheckCode;
Var I : LongInt;
Begin
  For I := 1 To FnCnt Do
    If (Fn^[I]^.Code < 0) And (Fn^[I]^.Kind In [FK_SUB, FK_ELAB]) And Not Fn^[I]^.Done Then
    Begin
      { jamais traduite : une procedure de definition sans corps (deja signale) }
      { ou inutilisee ; un corps vide la remplace }
      Fn^[I]^.Frame := 0;
      IRCnt := 0;
      Emit(IR_RET, Fn^[I]^.ArgBytes, VK_NONE, 0);
      BackendFunc(I);
    End;
End;

Procedure FailNow;
Begin
  DelFile(Opt.OutFile);
  Finish(False);
End;

Function Z2(V : Word) : String;
Begin
  If V < 10 Then Z2 := '0' + IStr(V) Else Z2 := IStr(V);
End;

Var
  KeepM2 : Boolean;
  ModB : TBuf;          { module Modula-2 produit }

Procedure Compile;
Var I, K, N, U, R, T0 : LongInt; Changed : Boolean; Nm : String; Y, Mo, D, Dw, H, Mi, Se, Cs : Word;
Begin
  TimeStart := NowCs; TimeStep := TimeStart;
  If Opt.Prg Then
  Begin
    PrgOpen;
    If PrgMem <> Nil Then
    Begin
      FillChar(PrgMem^, 4096, 0);
      PrgMem^[0] := $5053435A;
    End;
    PrgSet(0, 0);
  End;
  PpSyms := ';M2C;PLI;';
  Case Opt.Platform Of
    PL_OS2 : PpSyms := PpSyms + 'OS2;';
    PL_WIN32 : PpSyms := PpSyms + 'WIN32;WINDOWS;';
    PL_DOS : PpSyms := PpSyms + 'DOS;MSDOS;';
    PL_LINUX : PpSyms := PpSyms + 'LINUX;';
  End;
  If Opt.OutFile = '' Then
  Begin
    If Opt.Platform = PL_LINUX Then Opt.OutFile := ChangeExt(SrcName[1], '')
    Else Opt.OutFile := ChangeExt(SrcName[1], '.EXE');
  End;
  MainDir := FileDir(SrcName[1]);
  CurPosOfs := -1;
  StackLoOfs := -1;
  NoChecks := Opt.NoChecks;
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, Se, Cs);
  InitUniverse;
  BackendInit;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  LoadLibrary;
  { lecture des sources PL/I (%INCLUDE compris) }
  PliInit;
  N := SrcCnt;
  For I := 1 To N Do
  Begin
    Nm := SrcName[I];
    If Not FileExists(Nm) Then
    Begin
      ErrorNoPos('fichier source introuvable : ' + Nm);
      Continue;
    End;
    PrgFile(I, N, 0, FileBase(Nm));
    PrgSet(1, 10);
    LexPliFile(Nm, I);
  End;
  StepDone('lecture');
  If ErrCnt > 0 Then FailNow;
  { analyse syntaxique, attributs, puis traduction en Modula-2 }
  PrgSet(2, 20);
  ParseProgram;
  StepDone('syntaxe');
  If ErrCnt > 0 Then FailNow;
  PliAnalyze;
  If ErrCnt > 0 Then FailNow;
  PrgSet(3, 30);
  BufInit(ModB);
  GenModule(ModB);
  StepDone('traduction');
  If KeepM2 Then
    If Not SaveFile(ChangeExt(Opt.OutFile, '.M2'), ModB) Then ErrorNoPos('impossible d''' + #130 + 'crire ' + ChangeExt(Opt.OutFile, '.M2'));
  If ErrCnt > 0 Then FailNow;
  If Opt.SyntaxOnly Then Finish(True);
  PrgSet(4, 40);
  LxGen := True;
  T0 := TokCnt;
  LexText(ModB, 0, ModB.Len, 1, 1);
  LxGen := False;
  If ErrCnt > 0 Then FailNow;
  { support d'execution }
  R := UnitOf(NameId('M2RTS'));
  ParseDef(R, 0, 0);
  If Units[R]^.Obj = Nil Then Fatal('biblioth' + #138 + 'que : M2RTS absent');
  RtsScope := Units[R]^.Obj^.Scope;
  CurPosOfs := RtsVarOfs('CurPos');
  StackLoOfs := RtsVarOfs('StackLo');
  CompileImpl(R);
  If LibErrors > 0 Then FailNow;
  { programme traduit }
  CompileProgram(T0);
  If ErrCnt > 0 Then
  Begin
    OutLine('PL1C: erreur: le code produit pour ce programme a ' + #130 + 't' + #130 + ' refus' + #130 + ' (d' + #130 + 'faut du traducteur)');
    FailNow;
  End;
  { bibliotheque PL1LIB }
  PrgSet(5, 60);
  Repeat
    Changed := False;
    For I := 1 To UnitCnt Do
    Begin
      If ErrLimitHit Then Break;
      If Units[I]^.State = US_DEFDONE Then
      Begin
        CompileImpl(I);
        Changed := True;
      End;
    End;
  Until Not Changed Or ErrLimitHit;
  StepDone('code');
  If ErrCnt > 0 Then FailNow;
  { edition des liens }
  PrgSet(5, 80);
  BuildElabOrder;
  GenEntry;
  CheckCode;
  CompileRtFuncs;
  If ErrCnt > 0 Then FailNow;
  EntryCode := Fn^[EntryFn]^.Code;
  PrgSet(6, 90);
  Nm := UpStr(FileBase(Opt.OutFile));
  I := Pos('.', Nm);
  If I > 0 Then Nm := Copy(Nm, 1, I - 1);
  Case Opt.Platform Of
    PL_WIN32 : WritePE;
    PL_DOS : WriteMZ;
    PL_LINUX : WriteELF;
  Else
    WriteLX(Nm);
  End;
  If ErrCnt > 0 Then FailNow;
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(PliProcCount) + ' proc' + #130 + 'dure(s) PL/I');
  ExeSize := OutB.Len;
  If Opt.MapFile Then WriteMap;
  DelFile(Opt.OutFile);
  If Not SaveFile(Opt.OutFile, OutB) Then
  Begin
    ErrorNoPos('impossible d''' + #130 + 'crire le fichier ' + Opt.OutFile);
    Finish(False);
  End;
  StepDone('fichier');
  Finish(True);
End;

{ ---------------- aide ---------------- }

Procedure HelpLine(Const S : String);
Begin
  OutLine(S);
End;

Procedure ShowHelp;
Begin
  HelpLine('Usage : PL1C [options] programme.pli [autres sources .pli/.pl1]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des %INCLUDE, ou /I:A;B');
  HelpLine(' /MARGINS:g,d   colonnes lues du source (ex. /MARGINS:2,72 ; d' + #130 + 'faut : toute la ligne)');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (indices, pile)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZPL1C.PRG (PL/1 Developer)');
  HelpLine(' /M2            garde aussi le texte interm' + #130 + 'diaire (programme.M2)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('PL/I : PROCEDURE OPTIONS(MAIN), proc' + #130 + 'dures internes et externes, RECURSIVE, RETURNS,');
  HelpLine('FIXED BIN/DEC, FLOAT, CHAR [VARYING], BIT, PICTURE, POINTER, tableaux, structures, LIKE,');
  HelpLine('BASED/ALLOCATE, DO, IF, SELECT, GOTO, LEAVE, PUT/GET LIST/EDIT/DATA, fichiers STREAM et');
  HelpLine('RECORD, ON-units (ENDFILE, ERROR, ZERODIVIDE...), %INCLUDE, %REPLACE, fonctions pr' + #130 + 'd' + #130 + 'finies.');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('PL1C ' + M2C_VERSION + ' - compilateur PL/I pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('PL1C: erreur: ' + S);
  OutLine('PL1C /? pour l''aide');
  Halt(EXIT_CMDLINE);
End;

Function NumOpt(Const S : String; Var V : LongInt) : Boolean;
Var C : Integer; X : LongInt;
Begin
  Val(S, X, C);
  NumOpt := C = 0;
  If C = 0 Then V := X;
End;

Procedure AddIncDirs(S : String);
Var P : LongInt; D : String;
Begin
  While S <> '' Do
  Begin
    P := Pos(';', S);
    If P = 0 Then Begin D := S; S := ''; End
    Else Begin D := Copy(S, 1, P - 1); Delete(S, 1, P); End;
    If D = '' Then Continue;
    If Opt.IncCnt >= MAX_INCDIRS Then UsageError('trop de r' + #130 + 'pertoires /I:');
    Inc(Opt.IncCnt);
    Opt.IncDirs[Opt.IncCnt] := D;
  End;
End;

Procedure ParseArgs;
Var I : LongInt; A, U, V : String; P : LongInt;
Begin
  FillChar(Opt, SizeOf(Opt), 0);
  Opt.Platform := PL_OS2;
  Opt.ErrorLimit := 100;
  Opt.StackSize := 1048576;
  SrcCnt := 0;
  MargL := 0; MargR := 0;
  KeepM2 := False;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    If A = '' Then Continue;
    { un chemin absolu Unix (essais sous Linux) n'est pas une option }
    If ((A[1] = '/') And Not ((Pos('/', Copy(A, 2, 255)) > 0) And FileExists(A))) Or ((A[1] = '-') And (Length(A) > 1)) Then
    Begin
      U := UpStr(Copy(A, 2, 255));
      P := Pos(':', U);
      V := '';
      If P > 0 Then Begin V := Copy(A, P + 2, 255); U := Copy(U, 1, P - 1); End;
      If (U = '?') Or (U = 'H') Or (U = 'HELP') Then Opt.Help := True
      Else If (U = 'T') Or (U = 'TARGET') Or (U = 'PLATFORM') Or (U = 'P') Then
      Begin
        V := UpStr(V);
        If (V = 'OS2') Or (V = 'OS/2') Or (V = 'LX') Then Opt.Platform := PL_OS2
        Else If (V = 'WIN') Or (V = 'WIN32') Or (V = 'WINDOWS') Or (V = 'PE') Then Opt.Platform := PL_WIN32
        Else If (V = 'DOS') Or (V = 'MSDOS') Or (V = 'MZ') Then Opt.Platform := PL_DOS
        Else If (V = 'LINUX') Or (V = 'ELF') Then Opt.Platform := PL_LINUX
        Else UsageError('cible inconnue : ' + V + ' (OS2, WIN ou DOS)');
      End
      Else If (U = 'OS2') Then Opt.Platform := PL_OS2
      Else If (U = 'WIN') Or (U = 'WIN32') Then Opt.Platform := PL_WIN32
      Else If (U = 'DOS') Then Opt.Platform := PL_DOS
      Else If (U = 'O') Or (U = 'OUT') Then
      Begin
        If V = '' Then UsageError('nom de fichier attendu apr' + #138 + 's /O:');
        Opt.OutFile := V;
      End
      Else If (U = 'I') Or (U = 'INCLUDE') Then
      Begin
        If V = '' Then UsageError('r' + #130 + 'pertoire attendu apr' + #138 + 's /I:');
        AddIncDirs(V);
      End
      Else If (U = 'MARGINS') Or (U = 'MAR') Then
      Begin
        P := Pos(',', V);
        If P = 0 Then
        Begin
          If Not NumOpt(V, MargL) Then UsageError('/MARGINS:g,d attendu');
        End
        Else
        Begin
          If Not NumOpt(Copy(V, 1, P - 1), MargL) Then UsageError('/MARGINS:g,d attendu');
          If Not NumOpt(Copy(V, P + 1, 255), MargR) Then UsageError('/MARGINS:g,d attendu');
        End;
        If MargL < 1 Then MargL := 1;
      End
      Else If (U = 'NOLOGO') Then Opt.NoLogo := True
      Else If (U = 'SYNTAX') Or (U = 'SYNTAXONLY') Or (U = 'S') Then Opt.SyntaxOnly := True
      Else If (U = 'ERRLIMIT') Or (U = 'ERRORLIMIT') Then
      Begin
        If Not NumOpt(V, Opt.ErrorLimit) Then UsageError('nombre attendu apr' + #138 + 's /ERRLIMIT:');
      End
      Else If (U = 'FULLPATHS') Then Opt.FullPaths := True
      Else If (U = 'PRG') Then Opt.Prg := True
      Else If (U = 'NOCHECKS') Then Opt.NoChecks := True
      Else If (U = 'NOWARN') Then Opt.NoWarn := True
      Else If (U = 'Q') Or (U = 'QUIET') Then Opt.Quiet := True
      Else If (U = 'V') Or (U = 'VERBOSE') Then Opt.Verbose := True
      Else If (U = 'TIME') Then Opt.ShowTime := True
      Else If (U = 'MAP') Then Opt.MapFile := True
      Else If (U = 'STACK') Then
      Begin
        If Not NumOpt(V, Opt.StackSize) Then UsageError('nombre attendu apr' + #138 + 's /STACK:');
      End
      Else If (U = 'VERSION') Then Opt.Version := True
      Else If (U = 'M2') Then KeepM2 := True
      Else UsageError('option inconnue : ' + A);
    End
    Else
    Begin
      If SrcCnt >= MAX_FILES Then UsageError('trop de fichiers');
      Inc(SrcCnt);
      SrcName[SrcCnt] := A;
    End;
  End;
End;

Begin
  ParseArgs;
  Logo;
  If Opt.Help Then Begin ShowHelp; Halt(EXIT_OK); End;
  If Opt.Version Then Begin OutLine('PL1C ' + M2C_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
