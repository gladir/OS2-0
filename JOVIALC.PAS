{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: JOVIALC - compilateur Jovial 73 (MIL-STD-1589C) pour
  OS/2, Windows et DOS : lit un ou plusieurs sources Jovial (.JOV, .J73,
  .CPL) et ecrit directement un executable LX (OS/2), PE (Windows,
  console) ou MZ (MS-DOS 8086), sans assembleur ni editeur de liens.
}

{ JOVIALC - compilateur Jovial 73 d'OS2-Zero
  ==========================================

  Origine : les compilateurs Jovial 73 du depot DEV-COOLS de l'auteur,
  JOVIAL86.PAS (Jovial 73 vers l'assembleur MASM du 8086, modele SMALL,
  pour MS-DOS) et JOVCW32.PAS (Jovial 73 vers l'assembleur 80386 et un
  executable PE Win32), leur description du langage
  (DOC/JOVIAL_SPEC_LANG.txt) et leurs exemples (SAMPLES/JOVIAL) : leur
  langage (MODULE ... END MODULE, PROCEDURE, ITEM A I 16, STATUS de la
  forme S 8 (A, B), OUTPUT avec les formats $D $F $S $B $$, INPUT) est
  repris tel quel, et les deux cibles qu'ils produisaient (MS-DOS 8086
  et Windows 32 bits) sont conservees ; JOVIALC y ajoute la cible OS/2
  (LX 32 bits, par defaut) et ecrit lui-meme les executables des trois
  cibles (plus d'assembleur MASM ni d'editeur de liens). Le moteur de
  production du code est celui de MODULA2C, de COBOLC et de PL1C
  (OS2-Zero).

  Usage :
    JOVIALC [options] programme.jov [autres sources .jov/.j73/.cpl]
    /T:OS2 (defaut), /T:WIN, /T:DOS    cible
    /O:fichier                         nom de l'executable
    /I:rep                             repertoire des COMPOOL
    /SYNTAX, /ERRLIMIT:n, /FULLPATHS, /NOLOGO, /NOCHECKS, /NOWARN,
    /STACK:octets, /PRG, /M2, /V, /TIME, /MAP, /VERSION, /?
    Options des compilateurs de DEV-COOLS aussi acceptees : -o nom,
    -v, -d, -w, -asm (comme /M2), -nbc (comme /NOCHECKS), -ns.
    Codes de sortie : 0 reussite, 1 erreurs, 2 usage, 3 erreur interne.

  Messages : fichier(ligne,colonne): erreur: texte (ou avertissement),
  comme les autres compilateurs d'OS2-Zero ; une erreur d'execution
  donne aussi le fichier et la ligne Jovial de l'instruction en cours.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZJOVC.PRG de 4096
  octets : +0 signature 5053435Ah, +4 etape (0 debut, 1 lecture,
  2 syntaxe, 3 traduction, 4 code, 5 bibliotheque, 6 fichier,
  7 termine, 8 echec), +8 ligne, +12 lignes du fichier, +16
  pourcentage, +20 erreurs, +24 avertissements, +28 fichier n, +32 sur
  m, +36 compteur, +40 nom du fichier (ASCIIZ).

  Langage accepte : Jovial 73 (MIL-STD-1589C), sous-ensemble realiste :
  - format libre, majuscules et minuscules confondues, commentaires
    " ... " et % ... %, identificateurs avec ' $ _ (ALT'RATE),
    litteraux entiers, reels (1.5, 2.0E-3), chaines '...' (apostrophe
    doublee), bits nB'...' (1B'1010', 3B'777', 4B'FF') ;
  - START [COMPOOL nom ;] ... TERM : programme principal PROGRAM nom ;
    corps, procedures externes (DEF PROC, REF PROC), COMPOOL partages
    (!COMPOOL 'NOM' ; lit NOM.CPL ou NOM.JOV une seule fois, pres du
    programme ou dans /I:) ; plusieurs modules par source et plusieurs
    sources (les REF et les DEF se rejoignent) ;
  - DEFINE nom "texte" ; et DEFINE nom(a, b) "texte" ; (macros) ;
  - ITEM nom type [= valeur] ; types S n, U n, F n, A n,f (approche par
    un flottant), B n, C n, P [type], STATUS (V(A), V(B)...) avec
    valeurs explicites, R (arrondi), STATIC, CONSTANT ITEM ;
  - TABLE nom (dims) [type] ; ou TABLE nom (dims) ; BEGIN ITEM ... END
    (jusqu'a 7 dimensions, bornes lo:hi), preset par repetitions
    n(...) et POS(i): ; TYPE nom ... (types d'items et de tables), X @ P
    (item d'une entree designee par un pointeur), BLOCK ... ;
  - PROC nom (entrees : sorties) [type] ; corps (sous-programmes
    imbriques, fonctions : le resultat s'affecte au nom), appels avec
    les sorties apres ':' (passees par adresse), RETURN, recursion ;
  - instructions : affectation (cibles multiples A, B = 0), IF c ; s
    ELSE s, WHILE c ; s, FOR v : a BY p WHILE c ; s, FOR v : a THEN f
    WHILE c ; s, CASE s ; BEGIN (V(A)) : ... (1:5) : ... (DEFAULT) :
    ... FALLTHRU END, GOTO et etiquettes nom:, EXIT (sortie de boucle),
    STOP [code], ABORT, BEGIN ... END ;
  - formules : + - * / ** MOD, relations = <> < > <= >=, NOT AND OR XOR
    EQV (sur des bits), conversions (* type *)(x), fonctions BIT et BYTE
    (et leurs pseudo-variables), ABS, SGN, SHIFTL, SHIFTR, LOC, NEXT,
    BITSIZE, BYTESIZE, WORDSIZE, LBOUND, UBOUND, NWSDEN, FIRST, LAST,
    MIN, MAX, SQRT, SIN, COS, TAN, ATAN, ASIN, ACOS, EXP, LN, LOG10,
    ATAN2, FLOOR, CEIL, ROUND, TRUNC, FLOAT, RANDOM, CLOCK ;
  - entrees-sorties (extension, comme JOVIAL86 et JOVCW32) : OUTPUT
    (valeurs) et OUTPUT ('format', valeurs) avec $D (entier, $D5 sur 5
    colonnes), $F (flottant, $F2 : 2 decimales), $E, $S (STATUS ou
    chaine), $B et $H (hexadecimal), $O (octal), $C (caractere), $$ ;
    PRINT (sans passage a la ligne) ; INPUT (variables) : entiers,
    flottants, STATUS (par leur nom) et chaines (le reste de la ligne) ;
  - dialecte de DEV-COOLS : MODULE nom ; ... END MODULE [nom] ;
    PROCEDURE et FUNCTION nom(type p, ...) [type] ... END ; ITEM A I 16 ;
    STATUS S 8 (A, B) (constantes NOM_A, NOM_B) ; TABLE T(5) (indices 0
    a 4) ; DEFINE X = valeur ; CALL ; DO ... UNTIL c ; FOR v = a STEP p
    TO limite DO ... END ; GO TO ; relations EQ NQ LS LQ GR GQ ; le
    programme principal est la procedure du nom du module (sinon la
    derniere).
  Non pris en charge : OVERLAY, LIKE, tables PARALLEL (rangees comme les
  autres), INSTANCE, INLINE (ignores), GOTO hors du sous-programme,
  parametres de type etiquette ou procedure, fonctions de type C ou
  table, items A n,f exacts (approches par des flottants).

  Semantique : les items S, U, B et STATUS sont rangees sur 32 bits (un
  item B n est ramene a ses n bits a chaque affectation) ; F et A sur
  64 bits ; C n : n caracteres completes par des blancs ; / entre
  entiers est la division tronquee, MOD le reste du signe du dividende ;
  une relation donne un bit ; les bits de BIT(x, i, n) sont numerotes a
  partir de 0 depuis la gauche ; un indice hors des bornes, une division
  par zero ou un ABORT terminent le programme avec un message (fichier,
  ligne).

  Fonctionnement : JOVIALC est fait de deux etages dans ce seul fichier :
  - parties 1 a 11 et 8 : le moteur de MODULA2C (lexeur Modula-2, types,
    portees, representation intermediaire, generateurs 80386 et 8086,
    ecriture des formats LX, PE, MZ et ELF) et la bibliotheque
    d'execution integree, en texte Modula-2 : M2RTS (couche du systeme :
    DOSCALLS sous OS/2, KERNEL32 sous Windows, INT 21h sous MS-DOS) et
    JOVLIB (Jovial : OUTPUT et INPUT, arithmetique, BIT, BYTE, chaines,
    conversions) ; la partie 6 du moteur recoit l'extension GOTO / LABEL
    (saut a une etiquette de la meme procedure) ;
  - parties J1 a J5 : le compilateur Jovial proprement dit : lexeur,
    DEFINE et !COMPOOL (J1), analyse syntaxique et arbre (J2), types,
    symboles et declarations (J3), formules (J4), instructions,
    procedures et module (J5). Le programme Jovial est traduit en un
    module Modula-2 en memoire (avec des reperes @fichier ligne colonne
    pour les messages), compile ensuite par le moteur avec M2RTS et
    JOVLIB ; /M2 garde ce texte intermediaire (programme.M2).

  Partie 12 : ligne de commande, enchainement, aide.

  Compilation : OS2PC -Q JOVIALC.PAS JOVIALC.EXE (cible -COS2 par
  defaut) ; le meme source se compile avec Free Pascal (fpc -Mtp
  JOVIALC.PAS) pour des essais sous Linux, ou JOVIALC accepte en plus la
  cible cachee /T:LINUX (ELF i386, appels systeme int 80h).
}

Program JOVIALC;

{$IFDEF FPC}
  {$MODE TP}
  {$H-}
{$ENDIF}
{$R-,S-,I-}
{$M 16777216}

Uses Dos;

{ ==================================================================== }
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
  PrgMem : PLongArr;         { \SHAREMEM\ZJOVC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZJOVC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'JOVIALC'; Exit; End;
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
    OutLine('JOVIALC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('JOVIALC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('JOVIALC: erreur: ' + Msg);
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
  OutLine('JOVIALC: erreur: erreur interne : ' + Msg);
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('JOVIALC: importations absentes d''OS/2 :' + NoLx);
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

{ Extension de JOVIALC : GOTO Lk ; et LABEL Lk ; dans le texte produit
  par le traducteur Jovial (saut a une etiquette de la meme procedure ;
  la pile d'evaluation est vide entre deux instructions). Les noms des
  etiquettes (L1, L2...) sont uniques dans tout le programme. }
Const
  JVMAX_GOTO = 8192;

Var
  JvGotoN : LongInt;
  JvGotoNm, JvGotoLb : Array[1..JVMAX_GOTO] Of LongInt;
  JvGotoDef : Array[1..JVMAX_GOTO] Of Boolean;

Function JvGotoLabel(Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To JvGotoN Do
    If JvGotoNm[I] = Name Then Begin JvGotoLabel := I; Exit; End;
  If JvGotoN >= JVMAX_GOTO Then Fatal('trop d''' + #130 + 'tiquettes');
  Inc(JvGotoN);
  JvGotoNm[JvGotoN] := Name;
  JvGotoLb[JvGotoN] := NewLabel;
  JvGotoDef[JvGotoN] := False;
  JvGotoLabel := JvGotoN;
End;

Function JvGotoStmt : Boolean;
Var W : String; K : LongInt;
Begin
  JvGotoStmt := False;
  W := NameOf(TokN^[TP]);
  If (W <> 'GOTO') And (W <> 'LABEL') Then Exit;
  JvGotoStmt := True;
  StmtPos;
  NextTok;
  K := JvGotoLabel(TokN^[TP]);
  NextTok;
  If W = 'GOTO' Then Emit(IR_JMP, JvGotoLb[K], 0, 0)
  Else
  Begin
    If JvGotoDef[K] Then Err('LABEL ' + NameOf(JvGotoNm[K]) + ' : d' + #130 + 'fini deux fois');
    JvGotoDef[K] := True;
    EmitLabel(JvGotoLb[K]);
  End;
End;

Procedure Statement;
Var D : TItem; Start : LongInt;
Begin
  Start := TP;
  If (TK = T_ID) And (TKAt(1) = T_ID) And JvGotoStmt Then Exit;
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
{ par l'outil de construction) : M2RTS (systeme) et JOVLIB (Jovial) }
{ ==================================================================== }

Const
  JOVLIB_COUNT = 254;
  JOVLIB_LINES : Array[1..JOVLIB_COUNT] Of String[255] = (
    '%%DEF M2RTS'#10'DEFINITION MODULE M2RTS;'#10#10'(* Support d''execution de MODULA2C : couche du systeme (DOSCALLS sous OS/2,'#10'   KERNEL32 sous Windows, INT 21h sous MS-DOS), sortie tamponnee, entree'#10,
    '   standard, arguments, tas, erreurs d''execution, coroutines. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'CONST'#10'  EOL = 36C;'#10#10'VAR'#10'  CurPos    : CARDINAL;   (* fichier * 65536 + ligne de l''instruction en cours *)'#10,
    '  FileTab   : ADDRESS;    (* noms des fichiers (point d''entree) *)'#10'  FileCnt   : CARDINAL;'#10'  StackSize : CARDINAL;'#10'  StackLo   : CARDINAL;   (* limite basse de la pile (controle de debordement) *)'#10'  OsError   : INTEGER;'#10'  ExitCode  : INTEGER;'#10#10,
    'PROCEDURE Peek(a : ADDRESS) : INTEGER; INTRINSIC ''PEEK'';'#10'PROCEDURE Poke(a : ADDRESS; v : INTEGER); INTRINSIC ''POKE'';'#10'PROCEDURE PeekW(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKW'';'#10'PROCEDURE PokeW(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEW'';'#10,
    'PROCEDURE PeekB(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKB'';'#10'PROCEDURE PokeB(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEB'';'#10'PROCEDURE MemMove(dst, src : ADDRESS; n : CARDINAL); INTRINSIC ''MEMMOVE'';'#10,
    'PROCEDURE MemSet(dst : ADDRESS; v, n : CARDINAL); INTRINSIC ''MEMSET'';'#10'PROCEDURE HeapAlloc(n : CARDINAL) : ADDRESS; INTRINSIC ''ALLOC'';'#10'PROCEDURE FSqrt(x : LONGREAL) : LONGREAL; INTRINSIC ''SQRT'';'#10,
    'PROCEDURE FSin(x : LONGREAL) : LONGREAL; INTRINSIC ''SIN'';'#10'PROCEDURE FCos(x : LONGREAL) : LONGREAL; INTRINSIC ''COS'';'#10'PROCEDURE FTan(x : LONGREAL) : LONGREAL; INTRINSIC ''TAN'';'#10'PROCEDURE FArcTan(x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN'';'#10,
    'PROCEDURE FArcTan2(y, x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN2'';'#10'PROCEDURE FExp(x : LONGREAL) : LONGREAL; INTRINSIC ''EXP'';'#10'PROCEDURE FLn(x : LONGREAL) : LONGREAL; INTRINSIC ''LOG'';'#10'PROCEDURE FFloor(x : LONGREAL) : LONGREAL; INTRINSIC ''FLOOR'';'#10,
    'PROCEDURE FCeiling(x : LONGREAL) : LONGREAL; INTRINSIC ''CEILING'';'#10'PROCEDURE FTrunc(x : LONGREAL) : LONGREAL; INTRINSIC ''TRUNCATE'';'#10'PROCEDURE FAbs(x : LONGREAL) : LONGREAL; INTRINSIC ''FABS'';'#10,
    'PROCEDURE FIsNaN(x : LONGREAL) : BOOLEAN; INTRINSIC ''ISNAN'';'#10#10'(* systeme *)'#10'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10,
    'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'  (* mode 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture ; -1 si erreur *)'#10'PROCEDURE OsClose(fd : INTEGER);'#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10,
    'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'PROCEDURE OsExit(code : INTEGER);'#10,
    'PROCEDURE OsSleep(ms : CARDINAL);'#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'PROCEDURE OsTicks() : CARDINAL;'#10'PROCEDURE ArgCount() : CARDINAL;'#10,
    'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10#10'(* sortie standard tamponnee, entree standard *)'#10'PROCEDURE OutChar(c : CHAR);'#10,
    'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'PROCEDURE OutLn;'#10'PROCEDURE OutFlush;'#10'PROCEDURE OutCard(n : CARDINAL);'#10'PROCEDURE OutInt(n : INTEGER);'#10'PROCEDURE SetOutput(fd : INTEGER);'#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'PROCEDURE SetInput(fd : INTEGER);'#10#10,
    '(* fin du programme, erreurs *)'#10'PROCEDURE AtExit(p : PROC);'#10'PROCEDURE Halt(code : INTEGER);'#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10#10'(* tas et coroutines *)'#10,
    'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10,
    'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10#10'END M2RTS.'#10'%%MOD M2RTS'#10'IMPLEMENTATION MODULE M2RTS;'#10#10'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10#10'CONST'#10'  OUTMAX = 512;'#10'  INMAX = 512;'#10'#IF DOS'#10'  SSSIZE = 32768;'#10'#ELSE'#10,
    '  SSSIZE = 65536;'#10'#END'#10#10'VAR'#10'  OutBuf : ARRAY [0..OUTMAX - 1] OF CHAR;'#10'  OutLen : CARDINAL;'#10'  OutFd : INTEGER;'#10'  InBuf : ARRAY [0..INMAX - 1] OF CHAR;'#10'  InPos, InLen : CARDINAL;'#10'  InFd : INTEGER;'#10'  Scr : ARRAY [0..31] OF INTEGER;'#10,
    '  SSPtr, SSEnd : CARDINAL;'#10'  ExitN : CARDINAL;'#10'  ExitProcs : ARRAY [0..15] OF PROC;'#10'  Finishing : BOOLEAN;'#10'  ArgsDone : BOOLEAN;'#10'  NArgs : CARDINAL;'#10'  ArgPos, ArgLen : ARRAY [0..63] OF CARDINAL;'#10'  ArgBuf : ARRAY [0..2047] OF CHAR;'#10,
    '  ArgTop : CARDINAL;'#10'  FreeList : ARRAY [0..64] OF ADDRESS;'#10'  BigFree : ADDRESS;'#10#10'#IF LINUX'#10'PROCEDURE Syscall(a, b, c, d : INTEGER) : INTEGER; INTRINSIC ''SYSCALL'';'#10'#END'#10'PROCEDURE StartupInfo(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPINFO'';'#10,
    'PROCEDURE StartupAddr(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPADDR'';'#10'PROCEDURE SetHeap(p, e : ADDRESS); INTRINSIC ''SETHEAP'';'#10'PROCEDURE CoSwitch(save, target : ADDRESS); INTRINSIC ''COSWITCH'';'#10'PROCEDURE GetEbp() : CARDINAL; INTRINSIC ''GETEBP'';'#10#10,
    '#IF WIN32'#10'VAR HIn, HOut, HErr : INTEGER;'#10'PROCEDURE GetStdHandle(n : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.GetStdHandle'';'#10'PROCEDURE WriteFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pw, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.WriteFile'';'#10,
    'PROCEDURE ReadFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pr, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.ReadFile'';'#10,
    'PROCEDURE CreateFileA(nm : ADDRESS; acc, share : CARDINAL; sec : ADDRESS; disp, flags : CARDINAL; tmpl : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.CreateFileA'';'#10'PROCEDURE CloseHandle(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.CloseHandle'';'#10,
    'PROCEDURE DeleteFileA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.DeleteFileA'';'#10'PROCEDURE MoveFileA(a, b : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.MoveFileA'';'#10,
    'PROCEDURE GetFileAttributesA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetFileAttributesA'';'#10'PROCEDURE SetFilePointer(h, lo : INTEGER; phi : ADDRESS; m : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.SetFilePointer'';'#10,
    'PROCEDURE GetProcessHeap() : INTEGER; EXTERNAL ''KERNEL32.GetProcessHeap'';'#10'PROCEDURE WHeapAlloc(h, f : INTEGER; n : CARDINAL) : ADDRESS; EXTERNAL ''KERNEL32.HeapAlloc'';'#10'PROCEDURE ExitProcess(c : INTEGER); EXTERNAL ''KERNEL32.ExitProcess'';'#10,
    'PROCEDURE GetTickCount() : CARDINAL; EXTERNAL ''KERNEL32.GetTickCount'';'#10'PROCEDURE WSleep(ms : CARDINAL); EXTERNAL ''KERNEL32.Sleep'';'#10'PROCEDURE GetLocalTime(p : ADDRESS); EXTERNAL ''KERNEL32.GetLocalTime'';'#10,
    'PROCEDURE GetCommandLineA() : ADDRESS; EXTERNAL ''KERNEL32.GetCommandLineA'';'#10'PROCEDURE GetEnvironmentVariableA(nm, buf : ADDRESS; n : CARDINAL) : CARDINAL; EXTERNAL ''KERNEL32.GetEnvironmentVariableA'';'#10,
    'PROCEDURE GetConsoleMode(h : INTEGER; pm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetConsoleMode'';'#10'#END'#10'#IF OS2'#10'PROCEDURE DosWrite(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosWrite'';'#10,
    'PROCEDURE DosRead(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosRead'';'#10'PROCEDURE DosOpen(nm, ph, pact : ADDRESS; size, attr, flags, mode : CARDINAL; ea : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosOpen'';'#10,
    'PROCEDURE DosClose(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosClose'';'#10'PROCEDURE DosDelete(nm : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosDelete'';'#10'PROCEDURE DosMove(a, b : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosMove'';'#10,
    'PROCEDURE DosQueryPathInfo(nm : ADDRESS; level : INTEGER; buf : ADDRESS; cb : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryPathInfo'';'#10'PROCEDURE DosSetFilePtr(h, ofs, m : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosSetFilePtr'';'#10,
    'PROCEDURE DosAllocMem(pp : ADDRESS; cb, flags : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosAllocMem'';'#10'PROCEDURE DosExit(act, code : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosExit'';'#10,
    'PROCEDURE DosSleep(ms : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosSleep'';'#10'PROCEDURE DosGetDateTime(p : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosGetDateTime'';'#10,
    'PROCEDURE DosQuerySysInfo(a, b : CARDINAL; buf : ADDRESS; cb : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosQuerySysInfo'';'#10'PROCEDURE DosScanEnv(nm, pv : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosScanEnv'';'#10,
    'PROCEDURE DosQueryHType(h : INTEGER; pt, pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryHType'';'#10'#END'#10'#IF DOS'#10'PROCEDURE Intr(no : INTEGER; regs : ADDRESS); INTRINSIC ''INTR'';'#10'VAR'#10,
    '  Regs : ARRAY [0..15] OF SHORTCARD;  (* AX BX CX DX SI DI DS ES drapeaux *)'#10'  RDs : CARDINAL;'#10#10'PROCEDURE SetRegs(ax, bx, cx, dx : CARDINAL);'#10'BEGIN'#10'  Regs[0] := ax; Regs[1] := bx; Regs[2] := cx; Regs[3] := dx;'#10,
    '  Regs[4] := 0; Regs[5] := 0; Regs[6] := RDs; Regs[7] := RDs'#10'END SetRegs;'#10#10'PROCEDURE SetPtr(ko, ks : CARDINAL; p : ADDRESS);'#10'BEGIN'#10'  Regs[ko] := CAST(CARDINAL, p) MOD 65536;'#10'  Regs[ks] := CAST(CARDINAL, p) DIV 65536'#10'END SetPtr;'#10#10,
    'PROCEDURE DoInt(no : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  Intr(no, ADR(Regs));'#10'  RETURN NOT ODD(Regs[8])'#10'END DoInt;'#10#10'PROCEDURE Dos(ax, bx, cx : CARDINAL; p : ADDRESS) : BOOLEAN;'#10'VAR ok : BOOLEAN;'#10'BEGIN'#10'  SetRegs(ax, bx, cx, 0);'#10'  SetPtr(3, 6, p);'#10,
    '  ok := DoInt(21H);'#10'  IF ok THEN OsError := 0 ELSE OsError := Regs[0] END;'#10'  RETURN ok'#10'END Dos;'#10'#END'#10#10'PROCEDURE ToZ(s : ARRAY OF CHAR; VAR z : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(s)) AND (i < HIGH(z)) AND (s[i] # 0C) DO z[i] := s[i]; INC(i) END;'#10'  z[i] := 0C'#10'END ToZ;'#10#10'PROCEDURE ZLen(p : ADDRESS) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  IF p = NIL THEN RETURN 0 END;'#10,
    '  WHILE PeekB(p + n) # 0 DO INC(n) END;'#10'  RETURN n'#10'END ZLen;'#10#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  WHILE (n <= high) AND (PeekB(a + n) # 0) DO INC(n) END;'#10'  RETURN n'#10'END StrLen;'#10#10,
    '(* ---------------- couche du systeme ---------------- *)'#10#10'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(4, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10,
    '  OsError := DosWrite(fd, a, n, ADR(Scr[0]));'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10'  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF WriteFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10'  IF NOT Dos(4000H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsWrite;'#10#10,
    'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(3, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosRead(fd, a, n, ADR(Scr[0]));'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10'  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF ReadFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10'  IF NOT Dos(3F00H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsRead;'#10#10'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '#IF LINUX'#10'  RETURN Syscall(19, fd, ofs, origin)'#10'#ELSIF OS2'#10'  Scr[2] := 0;'#10'  IF DosSetFilePtr(fd, ofs, origin, ADR(Scr[2])) # 0 THEN RETURN -1 END;'#10'  RETURN Scr[2]'#10'#ELSIF WIN32'#10'  RETURN SetFilePointer(fd, ofs, NIL, origin)'#10'#ELSE'#10,
    '  SetRegs(4200H + VAL(CARDINAL, origin), fd, CAST(CARDINAL, ofs) DIV 65536, CAST(CARDINAL, ofs) MOD 65536);'#10'  IF NOT DoInt(21H) THEN RETURN -1 END;'#10'  RETURN VAL(INTEGER, Regs[3]) * 65536 + VAL(INTEGER, Regs[0])'#10'#END'#10'END OsSeek;'#10#10,
    'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'VAR z : ARRAY [0..259] OF CHAR; h, r : INTEGER; fl, acc : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10,
    '  IF mode = 0 THEN fl := 0 ELSIF mode = 1 THEN fl := 241H ELSIF mode = 2 THEN fl := 441H ELSE fl := 42H END;'#10'  h := Syscall(5, CAST(INTEGER, ADR(z)), fl, 420);'#10'  IF h < 0 THEN OsError := -h; RETURN -1 END;'#10'  RETURN h'#10'#ELSIF OS2'#10,
    '  IF mode = 0 THEN fl := 1; acc := 40H'#10'  ELSIF mode = 1 THEN fl := 12H; acc := 41H'#10'  ELSIF mode = 2 THEN fl := 11H; acc := 41H'#10'  ELSE fl := 11H; acc := 42H'#10'  END;'#10'  Scr[1] := 0;'#10,
    '  OsError := DosOpen(ADR(z), ADR(Scr[1]), ADR(Scr[2]), 0, 0, fl, acc, NIL);'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  h := Scr[1];'#10'  IF mode = 2 THEN r := DosSetFilePtr(h, 0, 2, ADR(Scr[2])) END;'#10'  RETURN h'#10'#ELSIF WIN32'#10,
    '  IF mode = 0 THEN acc := 80000000H; fl := 3'#10'  ELSIF mode = 1 THEN acc := 40000000H; fl := 2'#10'  ELSIF mode = 2 THEN acc := 40000000H; fl := 4'#10'  ELSE acc := 0C0000000H; fl := 4'#10'  END;'#10'  h := CreateFileA(ADR(z), acc, 3, NIL, fl, 80H, NIL);'#10,
    '  IF h = -1 THEN OsError := 2; RETURN -1 END;'#10'  IF mode = 2 THEN r := SetFilePointer(h, 0, NIL, 2) END;'#10'  RETURN h'#10'#ELSE'#10'  IF mode = 0 THEN ok := Dos(3D00H, 0, 0, ADR(z))'#10'  ELSIF mode = 1 THEN ok := Dos(3C00H, 0, 0, ADR(z))'#10'  ELSE'#10,
    '    IF mode = 2 THEN ok := Dos(3D01H, 0, 0, ADR(z)) ELSE ok := Dos(3D02H, 0, 0, ADR(z)) END;'#10'    IF NOT ok THEN ok := Dos(3C00H, 0, 0, ADR(z)) END'#10'  END;'#10'  IF NOT ok THEN RETURN -1 END;'#10'  h := Regs[0];'#10'  IF mode = 2 THEN r := OsSeek(h, 0, 2) END;'#10,
    '  RETURN h'#10'#END'#10'END OsOpen;'#10#10'PROCEDURE OsClose(fd : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(6, fd, 0, 0)'#10'#ELSIF OS2'#10'  r := DosClose(fd)'#10'#ELSIF WIN32'#10'  r := CloseHandle(fd)'#10'#ELSE'#10'  ok := Dos(3E00H, fd, 0, NIL)'#10'#END'#10,
    'END OsClose;'#10#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(10, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosDelete(ADR(z)) = 0'#10'#ELSIF WIN32'#10,
    '  RETURN DeleteFileA(ADR(z)) # 0'#10'#ELSE'#10'  RETURN Dos(4100H, 0, 0, ADR(z))'#10'#END'#10'END OsDelete;'#10#10'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'VAR za, zb : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(old, za);'#10'  ToZ(new, zb);'#10'#IF LINUX'#10,
    '  RETURN Syscall(38, CAST(INTEGER, ADR(za)), CAST(INTEGER, ADR(zb)), 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosMove(ADR(za), ADR(zb)) = 0'#10'#ELSIF WIN32'#10'  RETURN MoveFileA(ADR(za), ADR(zb)) # 0'#10'#ELSE'#10'  SetRegs(5600H, 0, 0, 0);'#10'  SetPtr(3, 6, ADR(za));'#10,
    '  SetPtr(5, 7, ADR(zb));'#10'  RETURN DoInt(21H)'#10'#END'#10'END OsRename;'#10#10'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(33, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosQueryPathInfo(ADR(z), 1, ADR(Scr[8]), 24) = 0'#10'#ELSIF WIN32'#10'  RETURN GetFileAttributesA(ADR(z)) # -1'#10'#ELSE'#10'  RETURN Dos(4300H, 0, 0, ADR(z))'#10'#END'#10'END OsExists;'#10#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p, q : INTEGER;'#10'BEGIN'#10,
    '#IF LINUX'#10'  p := Syscall(45, 0, 0, 0);'#10'  q := Syscall(45, p + VAL(INTEGER, n), 0, 0);'#10'  IF q < p + VAL(INTEGER, n) THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, p)'#10'#ELSIF OS2'#10'  Scr[3] := 0;'#10,
    '  IF DosAllocMem(ADR(Scr[3]), n, 13H) # 0 THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, Scr[3])'#10'#ELSIF WIN32'#10'  RETURN WHeapAlloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  RETURN NIL'#10'#END'#10'END OsAlloc;'#10#10'PROCEDURE OsExit(code : INTEGER);'#10,
    'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(1, code, 0, 0)'#10'#ELSIF OS2'#10'  r := DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10'  SetRegs(4C00H + CAST(CARDINAL, code) MOD 256, 0, 0, 0);'#10'  ok := DoInt(21H)'#10'#END'#10'END OsExit;'#10#10,
    'PROCEDURE OsSleep(ms : CARDINAL);'#10'VAR r : INTEGER; t0 : CARDINAL;'#10'BEGIN'#10'  IF ms = 0 THEN RETURN END;'#10'#IF LINUX'#10'  Scr[4] := ms DIV 1000;'#10'  Scr[5] := (ms MOD 1000) * 1000000;'#10'  r := Syscall(162, CAST(INTEGER, ADR(Scr[4])), 0, 0)'#10'#ELSIF OS2'#10,
    '  r := DosSleep(ms)'#10'#ELSIF WIN32'#10'  WSleep(ms)'#10'#ELSE'#10'  t0 := OsTicks();'#10'  WHILE OsTicks() - t0 < ms DO END'#10'#END'#10'END OsSleep;'#10#10'PROCEDURE OsTicks() : CARDINAL;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10,
    '  RETURN CAST(CARDINAL, Scr[0]) * 1000 + CAST(CARDINAL, Scr[1]) DIV 1000'#10'#ELSIF OS2'#10'  Scr[9] := 0;'#10'  r := DosQuerySysInfo(14, 14, ADR(Scr[9]), 4);'#10'  RETURN Scr[9]'#10'#ELSIF WIN32'#10'  RETURN GetTickCount()'#10'#ELSE'#10,
    '  RETURN CAST(CARDINAL, Peek(CAST(ADDRESS, 0040006CH))) * 55'#10'#END'#10'END OsTicks;'#10#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'VAR r, z, era, doe, yoe, doy, mp : INTEGER; t : CARDINAL;'#10'BEGIN'#10,
    '  y := 1970; mo := 1; d := 1; h := 0; mi := 0; s := 0; ms := 0;'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  t := Scr[0];'#10'  ms := CAST(CARDINAL, Scr[1]) DIV 1000;'#10'  s := t MOD 60; t := t DIV 60;'#10'  mi := t MOD 60; t := t DIV 60;'#10,
    '  h := t MOD 24; t := t DIV 24;'#10'  z := VAL(INTEGER, t) + 719468;'#10'  era := z DIV 146097;'#10'  doe := z - era * 146097;'#10'  yoe := (doe - doe DIV 1460 + doe DIV 36524 - doe DIV 146096) DIV 365;'#10'  doy := doe - (365 * yoe + yoe DIV 4 - yoe DIV 100);'#10,
    '  mp := (5 * doy + 2) DIV 153;'#10'  d := doy - (153 * mp + 2) DIV 5 + 1;'#10'  IF mp < 10 THEN mo := mp + 3 ELSE mo := mp - 9 END;'#10'  y := yoe + era * 400;'#10'  IF mo <= 2 THEN INC(y) END'#10'#ELSIF OS2'#10'  r := DosGetDateTime(ADR(Scr[6]));'#10,
    '  h := PeekB(ADR(Scr[6])); mi := PeekB(ADR(Scr[6]) + 1);'#10'  s := PeekB(ADR(Scr[6]) + 2); ms := PeekB(ADR(Scr[6]) + 3) * 10;'#10'  d := PeekB(ADR(Scr[6]) + 4); mo := PeekB(ADR(Scr[6]) + 5);'#10'  y := PeekW(ADR(Scr[6]) + 6)'#10'#ELSIF WIN32'#10,
    '  GetLocalTime(ADR(Scr[6]));'#10'  y := PeekW(ADR(Scr[6])); mo := PeekW(ADR(Scr[6]) + 2);'#10'  d := PeekW(ADR(Scr[6]) + 6); h := PeekW(ADR(Scr[6]) + 8);'#10'  mi := PeekW(ADR(Scr[6]) + 10); s := PeekW(ADR(Scr[6]) + 12);'#10'  ms := PeekW(ADR(Scr[6]) + 14)'#10'#ELSE'#10,
    '  SetRegs(2A00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    y := Regs[2]; mo := Regs[3] DIV 256; d := Regs[3] MOD 256'#10'  END;'#10'  SetRegs(2C00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    h := Regs[2] DIV 256; mi := Regs[2] MOD 256;'#10,
    '    s := Regs[3] DIV 256; ms := (Regs[3] MOD 256) * 10'#10'  END'#10'#END'#10'END OsDateTime;'#10#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(54, fd, 5401H, CAST(INTEGER, ADR(Scr[16]))) = 0'#10'#ELSIF OS2'#10,
    '  Scr[6] := 0;'#10'  r := DosQueryHType(fd, ADR(Scr[6]), ADR(Scr[7]));'#10'  RETURN Scr[6] MOD 256 = 1'#10'#ELSIF WIN32'#10'  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSE r := HErr END;'#10'  RETURN GetConsoleMode(r, ADR(Scr[6])) # 0'#10'#ELSE'#10,
    '  IF NOT Dos(4400H, fd, 0, NIL) THEN RETURN FALSE END;'#10'  RETURN Regs[3] MOD 256 >= 128'#10'#END'#10'END OsIsConsole;'#10#10'(* ---------------- arguments, environnement ---------------- *)'#10#10'PROCEDURE ArgAdd(p : ADDRESS; n : CARDINAL);'#10'VAR i : CARDINAL;'#10'BEGIN'#10,
    '  IF NArgs > 63 THEN RETURN END;'#10'  ArgPos[NArgs] := ArgTop;'#10'  i := 0;'#10'  WHILE (i < n) AND (ArgTop < 2047) DO'#10'    ArgBuf[ArgTop] := CHR(PeekB(p + i)); INC(ArgTop); INC(i)'#10'  END;'#10'  ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'  INC(NArgs)'#10'END ArgAdd;'#10#10,
    'PROCEDURE SplitArgs(p : ADDRESS; n : CARDINAL);'#10'VAR i, c : CARDINAL; quote : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10'    (* blancs et caracteres de controle (CR de la queue de commande DOS) *)'#10'    WHILE (i < n) AND (PeekB(p + i) <= 32) DO INC(i) END;'#10,
    '    IF (i >= n) OR (NArgs > 63) THEN EXIT END;'#10'    ArgPos[NArgs] := ArgTop;'#10'    quote := FALSE;'#10'    LOOP'#10'      IF i >= n THEN EXIT END;'#10'      c := PeekB(p + i);'#10'      IF (c < 32) OR ((c = 32) OR (c = 9)) AND NOT quote THEN EXIT END;'#10,
    '      IF c = 34 THEN quote := NOT quote'#10'      ELSIF ArgTop < 2047 THEN ArgBuf[ArgTop] := CHR(c); INC(ArgTop)'#10'      END;'#10'      INC(i)'#10'    END;'#10'    ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'    INC(NArgs)'#10'  END'#10'END SplitArgs;'#10#10'PROCEDURE LoadArgs;'#10,
    'VAR p, q : ADDRESS; n, i : CARDINAL;'#10'BEGIN'#10'  IF ArgsDone THEN RETURN END;'#10'  ArgsDone := TRUE;'#10'  NArgs := 0; ArgTop := 0;'#10'#IF LINUX'#10'  p := StartupInfo(0);'#10'  n := Peek(p);'#10'  i := 0;'#10'  WHILE i < n DO'#10'    q := CAST(ADDRESS, Peek(p + 4 + 4 * i));'#10,
    '    ArgAdd(q, ZLen(q));'#10'    INC(i)'#10'  END'#10'#ELSIF OS2'#10'  p := StartupInfo(0);'#10'  IF p # NIL THEN'#10'    n := ZLen(p);'#10'    ArgAdd(p, n);'#10'    q := p + n + 1;'#10'    SplitArgs(q, ZLen(q))'#10'  END'#10'#ELSIF WIN32'#10'  p := GetCommandLineA();'#10'  SplitArgs(p, ZLen(p))'#10'#ELSE'#10,
    '  p := StartupInfo(0);   (* PSP:0000 (pointeur long) *)'#10'  (* nom du programme : apres l''environnement (deux 0, puis un mot) *)'#10'  q := CAST(ADDRESS, PeekW(p + 2CH) * 65536);'#10'  IF q # NIL THEN'#10'    i := 0;'#10,
    '    WHILE (i < 32000) AND NOT ((PeekB(q + i) = 0) AND (PeekB(q + i + 1) = 0)) DO INC(i) END;'#10'    q := q + i + 4;'#10'    ArgAdd(q, ZLen(q))'#10'  ELSE'#10'    ArgAdd(p, 0)'#10'  END;'#10'  n := PeekB(p + 80H);'#10'  SplitArgs(p + 81H, n)'#10'#END'#10'END LoadArgs;'#10#10,
    'PROCEDURE ArgCount() : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF NArgs = 0 THEN RETURN 0 END;'#10'  RETURN NArgs - 1'#10'END ArgCount;'#10#10'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10,
    '  IF n >= NArgs THEN s[0] := 0C; RETURN FALSE END;'#10'  i := 0;'#10'  WHILE (i < ArgLen[n]) AND (i <= HIGH(s)) DO s[i] := ArgBuf[ArgPos[n] + i]; INC(i) END;'#10'  IF i <= HIGH(s) THEN s[i] := 0C END;'#10'  RETURN TRUE'#10'END GetArg;'#10#10'PROCEDURE CapC(c : CHAR) : CHAR;'#10,
    'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END CapC;'#10#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR; p, e : ADDRESS; i, k, n : CARDINAL; ok : BOOLEAN;'#10,
    'BEGIN'#10'  ToZ(name, z);'#10'  n := ZLen(ADR(z));'#10'  v[0] := 0C;'#10'  p := NIL;'#10'#IF OS2'#10'  Scr[7] := 0;'#10'  IF DosScanEnv(ADR(z), ADR(Scr[7])) # 0 THEN RETURN FALSE END;'#10'  p := CAST(ADDRESS, Scr[7]);'#10'#ELSIF WIN32'#10,
    '  k := GetEnvironmentVariableA(ADR(z), ADR(v), HIGH(v) + 1);'#10'  RETURN (k > 0) AND (k <= HIGH(v));'#10'#ELSE'#10'#IF LINUX'#10'  e := StartupInfo(0);'#10'  e := e + 8 + 4 * CAST(CARDINAL, Peek(e));'#10'  k := 0;'#10'  WHILE (p = NIL) AND (Peek(e + 4 * k) # 0) DO'#10,
    '    p := CAST(ADDRESS, Peek(e + 4 * k));'#10'#ELSE'#10'  e := CAST(ADDRESS, PeekW(StartupInfo(0) + 2CH) * 65536);'#10'  k := 0;'#10'  WHILE (p = NIL) AND (e # NIL) AND (PeekB(e + k) # 0) DO'#10'    p := e + k;'#10'#END'#10'    ok := TRUE;'#10'    i := 0;'#10,
    '    WHILE ok AND (i < n) DO'#10'      IF CapC(CHR(PeekB(p + i))) # CapC(z[i]) THEN ok := FALSE END;'#10'      INC(i)'#10'    END;'#10'    IF ok AND (PeekB(p + n) = 61) THEN p := p + n + 1'#10'    ELSE'#10'#IF LINUX'#10'      INC(k);'#10'#ELSE'#10'      k := k + ZLen(p) + 1;'#10'#END'#10,
    '      p := NIL'#10'    END'#10'  END;'#10'#END'#10'  IF p = NIL THEN RETURN FALSE END;'#10'  i := 0;'#10'  WHILE (i <= HIGH(v)) AND (PeekB(p + i) # 0) DO v[i] := CHR(PeekB(p + i)); INC(i) END;'#10'  IF i <= HIGH(v) THEN v[i] := 0C END;'#10'  RETURN TRUE'#10'END GetEnv;'#10#10,
    '(* ---------------- sortie et entree standard ---------------- *)'#10#10'PROCEDURE OutFlush;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF OutLen > 0 THEN'#10'    r := OsWrite(OutFd, ADR(OutBuf), OutLen);'#10'    OutLen := 0'#10'  END'#10'END OutFlush;'#10#10'PROCEDURE OutChar(c : CHAR);'#10'BEGIN'#10,
    '  IF OutLen >= OUTMAX THEN OutFlush END;'#10'  OutBuf[OutLen] := c;'#10'  INC(OutLen)'#10'END OutChar;'#10#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO OutChar(s[i]); INC(i) END'#10'END OutStr;'#10#10,
    'PROCEDURE OutLn;'#10'BEGIN'#10'#IF NOT LINUX'#10'  OutChar(15C);'#10'#END'#10'  OutChar(12C);'#10'  IF OsIsConsole(OutFd) THEN OutFlush END'#10'END OutLn;'#10#10'PROCEDURE OutCard(n : CARDINAL);'#10'VAR b : ARRAY [0..11] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10'  WHILE i > 0 DO DEC(i); OutChar(b[i]) END'#10'END OutCard;'#10#10'PROCEDURE OutInt(n : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN'#10'    OutChar(''-'');'#10'    OutCard(CAST(CARDINAL, -(n + 1)) + 1)'#10,
    '  ELSE OutCard(n)'#10'  END'#10'END OutInt;'#10#10'PROCEDURE SetOutput(fd : INTEGER);'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := fd'#10'END SetOutput;'#10#10'PROCEDURE SetInput(fd : INTEGER);'#10'BEGIN'#10'  InFd := fd;'#10'  InPos := 0; InLen := 0'#10'END SetInput;'#10#10,
    'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF InPos >= InLen THEN'#10'    IF InFd = 0 THEN OutFlush END;'#10'    r := OsRead(InFd, ADR(InBuf), INMAX);'#10'    IF r <= 0 THEN InLen := 0; InPos := 0; c := 0C; RETURN FALSE END;'#10,
    '    InLen := r; InPos := 0'#10'  END;'#10'  c := InBuf[InPos];'#10'  INC(InPos);'#10'  RETURN TRUE'#10'END InChar;'#10#10'(* ---------------- fin du programme, erreurs ---------------- *)'#10#10'PROCEDURE AtExit(p : PROC);'#10'BEGIN'#10,
    '  IF ExitN <= 15 THEN ExitProcs[ExitN] := p; INC(ExitN) END'#10'END AtExit;'#10#10'PROCEDURE RunExit;'#10'VAR p : PROC;'#10'BEGIN'#10'  IF Finishing THEN RETURN END;'#10'  Finishing := TRUE;'#10'  WHILE ExitN > 0 DO'#10'    DEC(ExitN);'#10'    p := ExitProcs[ExitN];'#10'    p'#10'  END;'#10,
    '  OutFlush'#10'END RunExit;'#10#10'PROCEDURE Halt(code : INTEGER);'#10'BEGIN'#10'  RunExit;'#10'  OsExit(code)'#10'END Halt;'#10#10'PROCEDURE Finish;'#10'BEGIN'#10'  RunExit;'#10'  OsExit(ExitCode)'#10'END Finish;'#10#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'VAR f, l : CARDINAL; p : ADDRESS;'#10'BEGIN'#10,
    '  OutFlush;'#10'  OutFd := 2;'#10'  OutLn;'#10'  OutStr("Erreur d''ex'#130'cution : ");'#10'  OutStr(msg);'#10'  f := CurPos DIV 65536;'#10'  l := CurPos MOD 65536;'#10'  IF (l > 0) AND (FileTab # NIL) AND (f < FileCnt) THEN'#10'    OutStr('' ('');'#10,
    '    p := CAST(ADDRESS, Peek(FileTab + 4 * f));'#10'    WHILE PeekB(p) # 0 DO OutChar(CHR(PeekB(p))); p := p + 1 END;'#10'    OutStr('', ligne '');'#10'    OutCard(l);'#10'    OutChar('')'')'#10'  END;'#10'  OutLn;'#10'  OutFlush;'#10'  OutFd := 1;'#10'  RunExit;'#10'  OsExit(1)'#10'END Error;'#10#10,
    'PROCEDURE IndexError;'#10'BEGIN'#10'  Error(''indice hors des bornes du tableau'')'#10'END IndexError;'#10#10'PROCEDURE RangeError;'#10'BEGIN'#10'  Error("valeur hors de l''intervalle")'#10'END RangeError;'#10#10'PROCEDURE CaseError;'#10'BEGIN'#10,
    '  Error(''aucune branche du CASE pour cette valeur'')'#10'END CaseError;'#10#10'PROCEDURE NoReturn;'#10'BEGIN'#10'  Error(''fin de fonction sans RETURN'')'#10'END NoReturn;'#10#10'PROCEDURE AssertFail(msg : ADDRESS);'#10'VAR m : ARRAY [0..199] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  IF msg # NIL THEN'#10'    WHILE (i < 199) AND (PeekB(msg + i) # 0) DO m[i] := CHR(PeekB(msg + i)); INC(i) END'#10'  END;'#10'  m[i] := 0C;'#10'  IF i = 0 THEN Error(''assertion fausse (ASSERT)'') ELSE Error(m) END'#10'END AssertFail;'#10#10'PROCEDURE ThrowOverflow;'#10'BEGIN'#10,
    '  Error(''d'#130'bordement arithm'#130'tique'')'#10'END ThrowOverflow;'#10#10'PROCEDURE ThrowNull;'#10'BEGIN'#10'  Error(''pointeur NIL d'#130'r'#130'f'#130'renc'#130''')'#10'END ThrowNull;'#10#10'PROCEDURE ThrowDivZero;'#10'BEGIN'#10'  Error(''division par z'#130'ro'')'#10'END ThrowDivZero;'#10#10'PROCEDURE ThrowCast;'#10'BEGIN'#10,
    '  Error(''conversion impossible'')'#10'END ThrowCast;'#10#10'PROCEDURE ThrowTooBig;'#10'BEGIN'#10'  Error(''bloc trop grand pour le tas'')'#10'END ThrowTooBig;'#10#10'PROCEDURE StackOverflow;'#10'BEGIN'#10'  StackLo := 0;'#10'  Error(''d'#130'bordement de la pile'')'#10'END StackOverflow;'#10#10,
    'PROCEDURE Unhandled(e : INTEGER);'#10'BEGIN'#10'  Error(''exception'')'#10'END Unhandled;'#10#10'PROCEDURE MoreHeap(size : CARDINAL);'#10'VAR n : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  n := size + 64;'#10'  IF n < 1048576 THEN n := 1048576 END;'#10'  p := OsAlloc(n);'#10,
    '  IF p = NIL THEN Error(''m'#130'moire insuffisante'') END;'#10'  MemSet(p, 0, n);'#10'  SetHeap(p, p + (n - 16))'#10'END MoreHeap;'#10#10'PROCEDURE MulOvf4(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER; neg : BOOLEAN; ua, ub : CARDINAL;'#10'BEGIN'#10'  neg := (a < 0) # (b < 0);'#10,
    '  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  IF (ua # 0) AND (ub > 0FFFFFFFFH DIV ua) THEN ThrowOverflow END;'#10'  ua := ua * ub;'#10'  IF neg THEN'#10,
    '    IF ua > 80000000H THEN ThrowOverflow END;'#10'    RETURN -CAST(INTEGER, ua - 1) - 1'#10'  END;'#10'  IF ua > 7FFFFFFFH THEN ThrowOverflow END;'#10'  RETURN ua'#10'END MulOvf4;'#10#10'PROCEDURE MulOvfU4(a, b : CARDINAL) : CARDINAL;'#10'BEGIN'#10,
    '  IF (a # 0) AND (b > 0FFFFFFFFH DIV a) THEN ThrowOverflow END;'#10'  RETURN a * b'#10'END MulOvfU4;'#10#10'(* ---------------- operations du langage ---------------- *)'#10#10'PROCEDURE DivI(a, b : INTEGER) : INTEGER;'#10,
    '(* division entiere arrondie vers moins l''infini (DIV de Modula-2) *)'#10'VAR ua, ub, q : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  q := ua DIV ub;'#10'  IF (a < 0) = (b < 0) THEN RETURN q END;'#10'  IF ua MOD ub # 0 THEN INC(q) END;'#10'  RETURN -CAST(INTEGER, q)'#10'END DivI;'#10#10'PROCEDURE ModI(a, b : INTEGER) : INTEGER;'#10,
    '(* reste du meme signe que le diviseur *)'#10'VAR ua, ub, r : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10,
    '  r := ua MOD ub;'#10'  IF r = 0 THEN RETURN 0 END;'#10'  IF (a < 0) = (b < 0) THEN'#10'    IF b < 0 THEN RETURN -CAST(INTEGER, r) END;'#10'    RETURN r'#10'  END;'#10'  IF b < 0 THEN RETURN CAST(INTEGER, r) - CAST(INTEGER, ub) END;'#10'  RETURN CAST(INTEGER, ub - r)'#10'END ModI;'#10,
    #10'PROCEDURE Cap(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  CASE ORD(c) OF'#10'    130 : RETURN 220C'#10'  | 138 : RETURN 324C'#10'  | 133 : RETURN 267C'#10'  | 135 : RETURN 200C'#10'  | 136 : RETURN 322C'#10,
    '  | 129 : RETURN 232C'#10'  ELSE'#10'  END;'#10'  RETURN c'#10'END Cap;'#10#10'PROCEDURE SetRange(lo, hi : INTEGER) : BITSET;'#10'VAR s : BITSET; i : INTEGER;'#10'BEGIN'#10'  s := {};'#10'  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 31 THEN hi := 31 END;'#10'  i := lo;'#10,
    '  WHILE i <= hi DO INCL(s, i); INC(i) END;'#10'  RETURN s'#10'END SetRange;'#10#10'PROCEDURE SmallIn(e : INTEGER; s : BITSET) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RETURN FALSE END;'#10'  RETURN ODD(SHR(CAST(CARDINAL, s), e))'#10'END SmallIn;'#10#10,
    'PROCEDURE SetIncl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITOR(CAST(CARDINAL, s), SHL(1, e)))'#10'END SetIncl;'#10#10'PROCEDURE SetExcl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITAND(CAST(CARDINAL, s), BITXOR(0FFFFFFFFH, SHL(1, e))))'#10'END SetExcl;'#10#10'PROCEDURE BigIn(e : INTEGER; s : ADDRESS) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RETURN FALSE END;'#10,
    '  RETURN ODD(PeekB(s + CAST(CARDINAL, e) DIV 8) DIV VAL(CARDINAL, SHL(1, e MOD 8)))'#10'END BigIn;'#10#10'PROCEDURE BigInR(s : ADDRESS; e : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN BigIn(e, s)'#10'END BigInR;'#10#10'PROCEDURE BigIncl(s : ADDRESS; e : INTEGER);'#10,
    'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITOR(PeekB(p), SHL(1, e MOD 8)))'#10'END BigIncl;'#10#10'PROCEDURE BigExcl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITAND(PeekB(p), 255 - SHL(1, e MOD 8)))'#10'END BigExcl;'#10#10'PROCEDURE BigInclRange(s : ADDRESS; lo, hi : INTEGER);'#10'BEGIN'#10'  IF lo < 0 THEN lo := 0 END;'#10,
    '  IF hi > 255 THEN hi := 255 END;'#10'  WHILE lo <= hi DO BigIncl(s, lo); INC(lo) END'#10'END BigInclRange;'#10#10'PROCEDURE BigSetOp(a, b, d : ADDRESS; op : INTEGER);'#10'VAR i : CARDINAL; x, y, r : CARDINAL;'#10'BEGIN'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    CASE op OF'#10'      1 : r := BITOR(x, y)'#10'    | 2 : r := BITAND(x, y)'#10'    | 3 : r := BITAND(x, BITXOR(y, 0FFFFFFFFH))'#10'    ELSE r := BITXOR(x, y)'#10'    END;'#10'    Poke(d + 4 * i, r)'#10'  END'#10'END BigSetOp;'#10#10,
    'PROCEDURE BigSetCmp(a, b : ADDRESS; cc : INTEGER) : BOOLEAN;'#10'VAR i : CARDINAL; x, y : CARDINAL; eq, le, ge : BOOLEAN;'#10'BEGIN'#10'  eq := TRUE; le := TRUE; ge := TRUE;'#10'  FOR i := 0 TO 7 DO'#10'    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10,
    '    IF x # y THEN eq := FALSE END;'#10'    IF BITAND(x, BITXOR(y, 0FFFFFFFFH)) # 0 THEN le := FALSE END;'#10'    IF BITAND(y, BITXOR(x, 0FFFFFFFFH)) # 0 THEN ge := FALSE END'#10'  END;'#10'  CASE cc OF'#10'    1 : RETURN eq'#10'  | 2 : RETURN NOT eq'#10'  | 4 : RETURN le'#10,
    '  | 6 : RETURN ge'#10'  ELSE RETURN FALSE'#10'  END'#10'END BigSetCmp;'#10#10'PROCEDURE MaxI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxI;'#10'PROCEDURE MinI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinI;'#10,
    'PROCEDURE MaxC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxC;'#10'PROCEDURE MinC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinC;'#10'PROCEDURE MaxR(a, b : LONGREAL) : LONGREAL;'#10,
    'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxR;'#10'PROCEDURE MinR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinR;'#10#10'PROCEDURE RoundR(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10,
    '  RETURN -FFloor(-x + 0.5)'#10'END RoundR;'#10#10'PROCEDURE Shift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n >= 32 THEN RETURN 0 ELSIF n <= -32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SHL(v, n)'#10'  ELSE RETURN SHR(v, -n)'#10'  END'#10'END Shift;'#10#10,
    'PROCEDURE Rotate(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  n := n MOD 32;'#10'  IF n = 0 THEN RETURN v END;'#10'  RETURN BITOR(SHL(v, n), SHR(v, 32 - n))'#10'END Rotate;'#10#10'(* ---------------- pile secondaire ---------------- *)'#10#10'PROCEDURE SSInit;'#10'VAR a : ADDRESS;'#10'BEGIN'#10,
    '  a := HeapAlloc(SSSIZE);'#10'  SSPtr := CAST(CARDINAL, a);'#10'  SSEnd := SSPtr + SSSIZE'#10'END SSInit;'#10#10'PROCEDURE SSMark() : CARDINAL;'#10'BEGIN'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  RETURN SSPtr'#10'END SSMark;'#10#10'PROCEDURE SSAlloc(n : CARDINAL) : ADDRESS;'#10,
    'VAR p : CARDINAL;'#10'BEGIN'#10'  n := (n + 3) DIV 4 * 4;'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  IF (n > SSEnd - SSPtr) THEN'#10'    (* trop petit : un bloc du tas *)'#10'    RETURN HeapAlloc(n)'#10'  END;'#10'  p := SSPtr;'#10'  SSPtr := SSPtr + n;'#10'  RETURN CAST(ADDRESS, p)'#10,
    'END SSAlloc;'#10#10'PROCEDURE SSRelease(m : CARDINAL);'#10'BEGIN'#10'  IF m # 0 THEN SSPtr := m END'#10'END SSRelease;'#10#10'(* ---------------- tas (NEW, DISPOSE, Storage) ---------------- *)'#10#10'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10,
    'VAR k : CARDINAL; q, prev : ADDRESS;'#10'BEGIN'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    IF FreeList[k] # NIL THEN'#10'      p := FreeList[k];'#10'      FreeList[k] := CAST(ADDRESS, Peek(p));'#10,
    '      MemSet(p, 0, n);'#10'      RETURN'#10'    END'#10'  ELSE'#10'    q := BigFree; prev := NIL;'#10'    WHILE q # NIL DO'#10'      IF CAST(CARDINAL, Peek(q + 4)) = n THEN'#10'        IF prev = NIL THEN BigFree := CAST(ADDRESS, Peek(q)) ELSE Poke(prev, Peek(q)) END;'#10,
    '        MemSet(q, 0, n);'#10'        p := q;'#10'        RETURN'#10'      END;'#10'      prev := q;'#10'      q := CAST(ADDRESS, Peek(q))'#10'    END'#10'  END;'#10'  p := HeapAlloc(n)'#10'END Allocate;'#10#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL;'#10'BEGIN'#10,
    '  IF p = NIL THEN RETURN END;'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    Poke(p, CAST(INTEGER, FreeList[k]));'#10'    FreeList[k] := p'#10'  ELSE'#10'    Poke(p, CAST(INTEGER, BigFree));'#10'    Poke(p + 4, n);'#10,
    '    BigFree := p'#10'  END;'#10'  p := NIL'#10'END Deallocate;'#10#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'BEGIN'#10'#IF DOS'#10'  RETURN n < 65000'#10'#ELSE'#10'  RETURN n < 40000000H'#10'#END'#10'END HeapAvailable;'#10#10'(* ---------------- coroutines ---------------- *)'#10#10,
    'PROCEDURE CoStart(p : PROC);'#10'BEGIN'#10'  p;'#10'  Halt(0)'#10'END CoStart;'#10#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'VAR top : ADDRESS; lin, seg : CARDINAL;'#10'BEGIN'#10,
    '  IF n < 256 THEN Error(''espace de travail trop petit (NEWPROCESS)'') END;'#10'  StackLo := 0;   (* coroutines : plus de controle de la pile *)'#10'#IF DOS'#10'  lin := (CAST(CARDINAL, ws) DIV 65536) * 16 + CAST(CARDINAL, ws) MOD 65536 + n - 32;'#10,
    '  IF lin >= 0FFE0H THEN seg := (lin - 0FFE0H + 15) DIV 16 ELSE seg := 0 END;  (* cadre sous FFFFh *)'#10'  top := CAST(ADDRESS, seg * 65536 + (lin - seg * 16));'#10'#ELSE'#10'  top := ws + ((n - 32) DIV 4 * 4);'#10'#END'#10'  MemSet(top, 0, 32);'#10,
    '  Poke(top + 20, CAST(INTEGER, ADR(CoStart)));'#10'  Poke(top + 24, 0);'#10'  Poke(top + 28, CAST(INTEGER, p));'#10'  prc := top'#10'END NewProcess;'#10#10'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10'VAR t : ADDRESS;'#10'BEGIN'#10'  t := to;'#10'  CoSwitch(ADR(from), t)'#10,
    'END Transfer;'#10#10'BEGIN'#10'  OutLen := 0;'#10'  OutFd := 1;'#10'  InFd := 0;'#10'  StackLo := 0;'#10'#IF NOT DOS'#10'  IF StackSize >= 65536 THEN StackLo := GetEbp() - StackSize + 32768 END;'#10'#END'#10'#IF WIN32'#10'  HIn := GetStdHandle(-10);'#10'  HOut := GetStdHandle(-11);'#10,
    '  HErr := GetStdHandle(-12);'#10'#END'#10'#IF DOS'#10'  RDs := CAST(CARDINAL, StartupAddr(0)) DIV 65536;'#10'#END'#10'END M2RTS.'#10'%%DEF JOVLIB'#10'DEFINITION MODULE JOVLIB;'#10#10'(* Support d''ex'#130'cution des programmes Jovial 73 traduits par JOVIALC :'#10,
    '   r'#130'serve des cha'#140'nes litt'#130'rales, OUTPUT et INPUT (entiers, flottants,'#10'   bits, STATUS, caract'#138'res), arithm'#130'tique de Jovial (division tronqu'#130'e,'#10'   puissances), fonctions BIT et BYTE (bits num'#130'rot'#130's depuis la gauche),'#10,
    '   cha'#140'nes de caract'#138'res compl'#130't'#130'es par des blancs, conversions. Une'#10'   cha'#140'ne est toujours (adresse, longueur). *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'PROCEDURE JvStart(pool : INTEGER) : ADDRESS;'#10'PROCEDURE JvPool(a : ADDRESS; s : ARRAY OF CHAR);'#10,
    'PROCEDURE JvPoolC(a : ADDRESS; c : INTEGER);'#10'PROCEDURE JvEnd;'#10'PROCEDURE JvStop(code : INTEGER);'#10'PROCEDURE JvAbort;'#10#10'(* sortie *)'#10'PROCEDURE JvOutS(a : ADDRESS; l : INTEGER);'#10'PROCEDURE JvOutI(v : INTEGER);'#10'PROCEDURE JvOutIW(v, w : INTEGER);'#10,
    'PROCEDURE JvOutF(x : LONGREAL);'#10'PROCEDURE JvOutFD(x : LONGREAL; w, d : INTEGER);'#10'PROCEDURE JvOutE(x : LONGREAL; s : INTEGER);'#10'PROCEDURE JvOutB(v, n : INTEGER);'#10'PROCEDURE JvOutH(v, w : INTEGER);'#10'PROCEDURE JvOutO(v, w : INTEGER);'#10,
    'PROCEDURE JvOutSt(v : INTEGER; a : ADDRESS; l : INTEGER);'#10'PROCEDURE JvOutP(p : ADDRESS);'#10'PROCEDURE JvOutCh(c : INTEGER);'#10'PROCEDURE JvOutBool(v : INTEGER);'#10'PROCEDURE JvOutLn;'#10#10'(* entree *)'#10'PROCEDURE JvInI(VAR v : INTEGER);'#10,
    'PROCEDURE JvInF(VAR x : LONGREAL);'#10'PROCEDURE JvInC(a : ADDRESS; n : INTEGER);'#10'PROCEDURE JvInSt(VAR v : INTEGER; a : ADDRESS; l : INTEGER);'#10'PROCEDURE JvInEof() : BOOLEAN;'#10#10'(* arithmetique *)'#10'PROCEDURE JvDivI(a, b : INTEGER) : INTEGER;'#10,
    'PROCEDURE JvModI(a, b : INTEGER) : INTEGER;'#10'PROCEDURE JvDivF(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE JvModF(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE JvPowI(a, n : INTEGER) : INTEGER;'#10'PROCEDURE JvPowF(x, y : LONGREAL) : LONGREAL;'#10,
    'PROCEDURE JvPowFI(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'PROCEDURE JvTrunc(x : LONGREAL) : INTEGER;'#10'PROCEDURE JvRound(x : LONGREAL) : INTEGER;'#10'PROCEDURE JvSgnI(v : INTEGER) : INTEGER;'#10'PROCEDURE JvSgnF(x : LONGREAL) : INTEGER;'#10,
    'PROCEDURE JvMinI(a, b : INTEGER) : INTEGER;'#10'PROCEDURE JvMaxI(a, b : INTEGER) : INTEGER;'#10'PROCEDURE JvMinF(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE JvMaxF(a, b : LONGREAL) : LONGREAL;'#10'PROCEDURE JvMath(f : INTEGER; x : LONGREAL) : LONGREAL;'#10,
    'PROCEDURE JvAtan2(y, x : LONGREAL) : LONGREAL;'#10'PROCEDURE JvRand(n : INTEGER) : INTEGER;'#10'PROCEDURE JvClock() : INTEGER;'#10#10'(* bits *)'#10'PROCEDURE JvBit(v, sz, s, n : INTEGER) : INTEGER;'#10'PROCEDURE JvSetBit(v, sz, s, n, x : INTEGER) : INTEGER;'#10,
    'PROCEDURE JvBitR(v, s, n : INTEGER) : INTEGER;'#10'PROCEDURE JvB(b : BOOLEAN) : INTEGER;'#10#10'(* caracteres *)'#10'PROCEDURE JvAsgC(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10,
    'PROCEDURE JvCmpC(a : ADDRESS; l : INTEGER; b : ADDRESS; m : INTEGER) : INTEGER;'#10'PROCEDURE JvBlank(a : ADDRESS; n : INTEGER);'#10'PROCEDURE JvZero(a : ADDRESS; n : INTEGER);'#10'PROCEDURE JvChkByte(s, n, l : INTEGER);'#10,
    'PROCEDURE JvCtoI(a : ADDRESS; l : INTEGER) : INTEGER;'#10'PROCEDURE JvCtoB(a : ADDRESS; l : INTEGER) : INTEGER;'#10'PROCEDURE JvItoC(v : INTEGER; a : ADDRESS; n : INTEGER);'#10'PROCEDURE JvBtoC(v, bits : INTEGER; a : ADDRESS; n : INTEGER);'#10,
    'PROCEDURE JvFtoC(x : LONGREAL; a : ADDRESS; n : INTEGER);'#10#10'END JOVLIB.'#10'%%MOD JOVLIB'#10'IMPLEMENTATION MODULE JOVLIB;'#10#10'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10,
    'FROM M2RTS IMPORT PeekB, PokeB, MemMove, MemSet, Allocate, Error, Halt, OutFlush,'#10'  OutChar, OutLn, InChar, OsTicks, FSqrt, FSin, FCos, FTan, FArcTan, FArcTan2,'#10'  FExp, FLn, FFloor, FCeiling, FTrunc, FAbs, FIsNaN;'#10#10'CONST'#10'  NBMAX = 400;'#10,
    '  LNMAX = 512;'#10#10'VAR'#10'  NB : ARRAY [0..NBMAX] OF CHAR;'#10'  NL : INTEGER;'#10'  Pool : ADDRESS;'#10'  Ln : ARRAY [0..LNMAX] OF CHAR;   (* ligne d''entree en cours *)'#10'  LnLen, LnPos : INTEGER;'#10'  LnEof : BOOLEAN;'#10'  Seed : CARDINAL;'#10'  Seeded : BOOLEAN;'#10,
    '  Ending : BOOLEAN;'#10#10'(* ---------------- outils ---------------- *)'#10#10'PROCEDURE Gc(a : ADDRESS) : INTEGER;'#10'BEGIN'#10'  RETURN INTEGER(PeekB(a))'#10'END Gc;'#10#10'PROCEDURE Pc(a : ADDRESS; c : INTEGER);'#10'BEGIN'#10'  PokeB(a, CARDINAL(c))'#10'END Pc;'#10#10,
    'PROCEDURE NbC(c : CHAR);'#10'BEGIN'#10'  IF NL < NBMAX THEN NB[NL] := c; INC(NL) END'#10'END NbC;'#10#10'PROCEDURE NbOut;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO NL - 1 DO OutChar(NB[i]) END;'#10'  NL := 0'#10'END NbOut;'#10#10'(* NB cadre a droite sur w positions *)'#10,
    'PROCEDURE NbRight(w : INTEGER);'#10'VAR i, k : INTEGER;'#10'BEGIN'#10'  IF w > NBMAX THEN w := NBMAX END;'#10'  IF NL >= w THEN RETURN END;'#10'  k := w - NL;'#10'  FOR i := NL - 1 TO 0 BY -1 DO NB[i + k] := NB[i] END;'#10'  FOR i := 0 TO k - 1 DO NB[i] := '' '' END;'#10'  NL := w'#10,
    'END NbRight;'#10#10'PROCEDURE Mask(n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n >= 32 THEN RETURN -1 END;'#10'  IF n = 31 THEN RETURN 7FFFFFFFH END;'#10'  IF n <= 0 THEN RETURN 0 END;'#10'  RETURN SHL(1, n) - 1'#10'END Mask;'#10#10'PROCEDURE Pow10(e : INTEGER) : LONGREAL;'#10,
    'VAR r, b : LONGREAL; n : INTEGER;'#10'BEGIN'#10'  r := 1.0; b := 10.0; n := ABS(e);'#10'  WHILE n > 0 DO'#10'    IF ODD(n) THEN r := r * b END;'#10'    n := n DIV 2;'#10'    IF n > 0 THEN b := b * b END'#10'  END;'#10'  IF e < 0 THEN RETURN 1.0 / r END;'#10'  RETURN r'#10'END Pow10;'#10#10,
    'PROCEDURE NbInt(v : INTEGER);'#10'VAR t : ARRAY [0..15] OF CHAR; n, i : INTEGER; neg : BOOLEAN; u : CARDINAL;'#10'BEGIN'#10'  neg := v < 0;'#10'  IF neg THEN'#10'    IF v = MIN(INTEGER) THEN u := CARDINAL(MAX(INTEGER)) + 1 ELSE u := CARDINAL(-v) END'#10,
    '  ELSE u := CARDINAL(v) END;'#10'  n := 0;'#10'  REPEAT t[n] := CHR(48 + INTEGER(u MOD 10)); u := u DIV 10; INC(n) UNTIL u = 0;'#10'  IF neg THEN NbC(''-'') END;'#10'  FOR i := n - 1 TO 0 BY -1 DO NbC(t[i]) END'#10'END NbInt;'#10#10,
    '(* chiffres d''un entier positif exact range dans un LONGREAL *)'#10'PROCEDURE NbDigits(t : LONGREAL; minw : INTEGER);'#10'VAR d : ARRAY [0..31] OF CHAR; n, i : INTEGER; q : LONGREAL;'#10'BEGIN'#10'  n := 0;'#10'  REPEAT'#10'    q := FFloor(t / 10.0 + 1.0E-7);'#10,
    '    IF q * 10.0 > t THEN q := q - 1.0 END;'#10'    d[n] := CHR(48 + TRUNC(t - q * 10.0 + 0.5));'#10'    t := q; INC(n)'#10'  UNTIL (t < 0.5) OR (n >= 31);'#10'  WHILE n < minw DO d[n] := ''0''; INC(n) END;'#10'  FOR i := n - 1 TO 0 BY -1 DO NbC(d[i]) END'#10'END NbDigits;'#10#10,
    'PROCEDURE NbE(x : LONGREAL; s : INTEGER);'#10'VAR m, t, lim : LONGREAL; e, i, k : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  IF s < 1 THEN s := 1 END;'#10'  IF s > 17 THEN s := 17 END;'#10'  neg := x < 0.0;'#10'  m := FAbs(x);'#10'  e := 0;'#10'  IF m # 0.0 THEN'#10,
    '    e := TRUNC(FFloor(FLn(m) / FLn(10.0)));'#10'    m := m / Pow10(e);'#10'    WHILE m >= 10.0 DO m := m / 10.0; INC(e) END;'#10'    WHILE m < 1.0 DO m := m * 10.0; DEC(e) END'#10'  END;'#10'  t := FFloor(m * Pow10(s - 1) + 0.5);'#10'  lim := Pow10(s);'#10,
    '  IF t >= lim THEN t := FFloor(t / 10.0 + 0.5); INC(e) END;'#10'  IF neg AND (t # 0.0) THEN NbC(''-'') END;'#10'  k := NL;'#10'  NbDigits(t, s);'#10'  IF s > 1 THEN'#10'    NbC('' '');'#10'    FOR i := NL - 2 TO k + 1 BY -1 DO NB[i + 1] := NB[i] END;'#10'    NB[k + 1] := ''.'''#10,
    '  END;'#10'  NbC(''E'');'#10'  IF e < 0 THEN NbC(''-''); e := -e ELSE NbC(''+'') END;'#10'  IF e < 10 THEN NbC(''0'') END;'#10'  NbInt(e)'#10'END NbE;'#10#10'(* virgule fixe, q decimales (arrondi) *)'#10'PROCEDURE NbFix(x : LONGREAL; q : INTEGER);'#10,
    'VAR t : LONGREAL; i, k : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  IF q < 0 THEN q := 0 END;'#10'  IF q > 15 THEN q := 15 END;'#10'  neg := x < 0.0;'#10'  t := FAbs(x) * Pow10(q);'#10'  IF t >= 1.0E17 THEN NbE(x, 15); RETURN END;'#10'  t := FFloor(t + 0.5);'#10,
    '  IF t = 0.0 THEN neg := FALSE END;'#10'  IF neg THEN NbC(''-'') END;'#10'  NbDigits(t, q + 1);'#10'  IF q > 0 THEN'#10'    k := NL;'#10'    NbC('' '');'#10'    FOR i := k - 1 TO k - q BY -1 DO NB[i + 1] := NB[i] END;'#10'    NB[k - q] := ''.'''#10'  END'#10'END NbFix;'#10#10,
    '(* forme generale : virgule fixe sans zeros inutiles, ou exposant *)'#10'PROCEDURE NbGen(x : LONGREAL);'#10'VAR m : LONGREAL;'#10'BEGIN'#10'  IF FIsNaN(x) THEN NbC(''N''); NbC(''a''); NbC(''N''); RETURN END;'#10'  m := FAbs(x);'#10,
    '  IF (m # 0.0) AND ((m < 1.0E-4) OR (m >= 1.0E15)) THEN NbE(x, 7); RETURN END;'#10'  NbFix(x, 6);'#10'  WHILE (NL > 2) AND (NB[NL - 1] = ''0'') AND (NB[NL - 2] # ''.'') DO DEC(NL) END'#10'END NbGen;'#10#10'(* ---------------- debut et fin ---------------- *)'#10#10,
    'PROCEDURE JvStart(pool : INTEGER) : ADDRESS;'#10'BEGIN'#10'  NL := 0; LnLen := 0; LnPos := 0; LnEof := FALSE; Seeded := FALSE; Ending := FALSE;'#10'  IF pool < 4 THEN pool := 4 END;'#10'  Allocate(Pool, pool);'#10'  RETURN Pool'#10'END JvStart;'#10#10,
    'PROCEDURE JvPool(a : ADDRESS; s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO'#10'    PokeB(a + i, ORD(s[i])); INC(i)'#10'  END'#10'END JvPool;'#10#10'PROCEDURE JvPoolC(a : ADDRESS; c : INTEGER);'#10'BEGIN'#10'  Pc(a, c)'#10,
    'END JvPoolC;'#10#10'PROCEDURE JvEnd;'#10'BEGIN'#10'  IF Ending THEN RETURN END;'#10'  Ending := TRUE;'#10'  OutFlush;'#10'  Halt(0)'#10'END JvEnd;'#10#10'PROCEDURE JvStop(code : INTEGER);'#10'BEGIN'#10'  Ending := TRUE;'#10'  OutFlush;'#10'  Halt(code)'#10'END JvStop;'#10#10'PROCEDURE JvAbort;'#10'BEGIN'#10,
    '  Error("ABORT")'#10'END JvAbort;'#10#10'(* ---------------- sortie ---------------- *)'#10#10'PROCEDURE JvOutS(a : ADDRESS; l : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO OutChar(CHR(Gc(a + CARDINAL(i)))) END'#10'END JvOutS;'#10#10,
    'PROCEDURE JvOutI(v : INTEGER);'#10'BEGIN'#10'  NL := 0; NbInt(v); NbOut'#10'END JvOutI;'#10#10'PROCEDURE JvOutIW(v, w : INTEGER);'#10'BEGIN'#10'  NL := 0; NbInt(v); NbRight(w); NbOut'#10'END JvOutIW;'#10#10'PROCEDURE JvOutF(x : LONGREAL);'#10'BEGIN'#10'  NL := 0; NbGen(x); NbOut'#10'END JvOutF;'#10#10,
    'PROCEDURE JvOutFD(x : LONGREAL; w, d : INTEGER);'#10'BEGIN'#10'  NL := 0;'#10'  IF FIsNaN(x) THEN NbGen(x) ELSE NbFix(x, d) END;'#10'  NbRight(w); NbOut'#10'END JvOutFD;'#10#10'PROCEDURE JvOutE(x : LONGREAL; s : INTEGER);'#10'BEGIN'#10'  NL := 0;'#10,
    '  IF FIsNaN(x) THEN NbGen(x) ELSE NbE(x, s) END;'#10'  NbOut'#10'END JvOutE;'#10#10'(* n chiffres binaires (les n bits de droite) *)'#10'PROCEDURE JvOutB(v, n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF n < 1 THEN n := 1 END;'#10'  IF n > 32 THEN n := 32 END;'#10,
    '  FOR i := n - 1 TO 0 BY -1 DO'#10'    IF BITAND(SHR(v, i), 1) # 0 THEN OutChar(''1'') ELSE OutChar(''0'') END'#10'  END'#10'END JvOutB;'#10#10'PROCEDURE JvOutBase(v, w, sh : INTEGER);'#10'VAR d : ARRAY [0..35] OF CHAR; n, k, m : INTEGER;'#10'BEGIN'#10'  n := 0; m := SHL(1, sh) - 1;'#10,
    '  REPEAT'#10'    k := BITAND(v, m);'#10'    IF k < 10 THEN d[n] := CHR(48 + k) ELSE d[n] := CHR(55 + k) END;'#10'    v := SHR(v, sh); INC(n)'#10'  UNTIL (v = 0) OR (n >= 33);'#10'  WHILE n < w DO d[n] := ''0''; INC(n) END;'#10'  WHILE n > 0 DO DEC(n); OutChar(d[n]) END'#10,
    'END JvOutBase;'#10#10'PROCEDURE JvOutH(v, w : INTEGER);'#10'BEGIN'#10'  JvOutBase(v, w, 4)'#10'END JvOutH;'#10#10'PROCEDURE JvOutO(v, w : INTEGER);'#10'BEGIN'#10'  JvOutBase(v, w, 3)'#10'END JvOutO;'#10#10'(* nom d''une valeur de STATUS : reserve "v:NOM;v:NOM;" *)'#10,
    'PROCEDURE StsName(v : INTEGER; a : ADDRESS; l : INTEGER; VAR p, n : INTEGER) : BOOLEAN;'#10'VAR i, k, x, s : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  WHILE i < l DO'#10'    x := 0; neg := FALSE;'#10'    IF Gc(a + CARDINAL(i)) = 45 THEN neg := TRUE; INC(i) END;'#10,
    '    WHILE (i < l) AND (Gc(a + CARDINAL(i)) # 58) DO x := x * 10 + Gc(a + CARDINAL(i)) - 48; INC(i) END;'#10'    IF neg THEN x := -x END;'#10'    INC(i);'#10'    s := i;'#10'    WHILE (i < l) AND (Gc(a + CARDINAL(i)) # 59) DO INC(i) END;'#10'    k := i - s;'#10'    INC(i);'#10,
    '    IF x = v THEN p := s; n := k; RETURN TRUE END'#10'  END;'#10'  RETURN FALSE'#10'END StsName;'#10#10'PROCEDURE JvOutSt(v : INTEGER; a : ADDRESS; l : INTEGER);'#10'VAR p, n : INTEGER;'#10'BEGIN'#10'  IF StsName(v, a, l, p, n) THEN JvOutS(a + CARDINAL(p), n)'#10,
    '  ELSE OutChar(''V''); OutChar(''(''); JvOutI(v); OutChar('')'') END'#10'END JvOutSt;'#10#10'PROCEDURE JvOutP(p : ADDRESS);'#10'BEGIN'#10'  JvOutBase(CAST(INTEGER, p), 8, 4)'#10'END JvOutP;'#10#10'PROCEDURE JvOutCh(c : INTEGER);'#10'BEGIN'#10'  OutChar(CHR(BITAND(c, 255)))'#10'END JvOutCh;'#10#10,
    'PROCEDURE JvOutBool(v : INTEGER);'#10'BEGIN'#10'  IF v # 0 THEN OutChar(''V''); OutChar(''R''); OutChar(''A''); OutChar(''I'')'#10'  ELSE OutChar(''F''); OutChar(''A''); OutChar(''U''); OutChar(''X'') END'#10'END JvOutBool;'#10#10'PROCEDURE JvOutLn;'#10'BEGIN'#10'  OutLn'#10'END JvOutLn;'#10#10,
    '(* ---------------- entree (ligne par ligne) ---------------- *)'#10#10'PROCEDURE ReadLine() : BOOLEAN;'#10'VAR c : CHAR;'#10'BEGIN'#10'  LnLen := 0; LnPos := 0;'#10'  IF LnEof THEN RETURN FALSE END;'#10'  LOOP'#10'    IF NOT InChar(c) THEN'#10'      LnEof := TRUE;'#10,
    '      RETURN LnLen > 0'#10'    END;'#10'    IF c = 12C THEN EXIT END;'#10'    IF (c # 15C) AND (LnLen < LNMAX) THEN Ln[LnLen] := c; INC(LnLen) END'#10'  END;'#10'  RETURN TRUE'#10'END ReadLine;'#10#10'(* mot suivant de l''entree (separe par des blancs ou des virgules) *)'#10,
    'PROCEDURE NextWord(VAR s, n : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  LOOP'#10'    WHILE (LnPos < LnLen) AND ((Ln[LnPos] = '' '') OR (Ln[LnPos] = 11C) OR (Ln[LnPos] = '','')) DO INC(LnPos) END;'#10'    IF LnPos < LnLen THEN EXIT END;'#10,
    '    IF NOT ReadLine() THEN RETURN FALSE END'#10'  END;'#10'  s := LnPos;'#10'  WHILE (LnPos < LnLen) AND (Ln[LnPos] # '' '') AND (Ln[LnPos] # 11C) AND (Ln[LnPos] # '','') DO INC(LnPos) END;'#10'  n := LnPos - s;'#10'  RETURN TRUE'#10'END NextWord;'#10#10,
    'PROCEDURE S2R(a : ADDRESS; l : INTEGER; VAR ok : BOOLEAN) : LONGREAL;'#10'VAR i, c, e, es, fd : INTEGER; m : LONGREAL; neg, any, bad : BOOLEAN;'#10'BEGIN'#10'  i := 0; neg := FALSE; any := FALSE; bad := FALSE; m := 0.0; fd := 0; e := 0;'#10,
    '  WHILE (i < l) AND (Gc(a + CARDINAL(i)) = 32) DO INC(i) END;'#10'  ok := FALSE;'#10'  IF i >= l THEN RETURN 0.0 END;'#10'  c := Gc(a + CARDINAL(i));'#10'  IF (c = 43) OR (c = 45) THEN neg := c = 45; INC(i) END;'#10,
    '  WHILE (i < l) AND (Gc(a + CARDINAL(i)) >= 48) AND (Gc(a + CARDINAL(i)) <= 57) DO'#10'    m := m * 10.0 + LFLOAT(Gc(a + CARDINAL(i)) - 48); any := TRUE; INC(i)'#10'  END;'#10'  IF (i < l) AND (Gc(a + CARDINAL(i)) = 46) THEN'#10'    INC(i);'#10,
    '    WHILE (i < l) AND (Gc(a + CARDINAL(i)) >= 48) AND (Gc(a + CARDINAL(i)) <= 57) DO'#10'      m := m * 10.0 + LFLOAT(Gc(a + CARDINAL(i)) - 48); any := TRUE; INC(fd); INC(i)'#10'    END'#10'  END;'#10,
    '  IF any AND (i < l) AND ((Gc(a + CARDINAL(i)) = 69) OR (Gc(a + CARDINAL(i)) = 101)) THEN'#10'    INC(i); es := 1;'#10'    IF (i < l) AND ((Gc(a + CARDINAL(i)) = 43) OR (Gc(a + CARDINAL(i)) = 45)) THEN'#10'      IF Gc(a + CARDINAL(i)) = 45 THEN es := -1 END;'#10,
    '      INC(i)'#10'    END;'#10'    IF NOT ((i < l) AND (Gc(a + CARDINAL(i)) >= 48) AND (Gc(a + CARDINAL(i)) <= 57)) THEN bad := TRUE END;'#10'    WHILE (i < l) AND (Gc(a + CARDINAL(i)) >= 48) AND (Gc(a + CARDINAL(i)) <= 57) DO'#10,
    '      IF e < 1000 THEN e := e * 10 + Gc(a + CARDINAL(i)) - 48 END; INC(i)'#10'    END;'#10'    e := e * es'#10'  END;'#10'  WHILE (i < l) AND (Gc(a + CARDINAL(i)) = 32) DO INC(i) END;'#10'  IF (i < l) OR NOT any OR bad THEN RETURN 0.0 END;'#10'  e := e - fd;'#10,
    '  IF e > 308 THEN RETURN 0.0 END;'#10'  ok := TRUE;'#10'  IF e < -330 THEN RETURN 0.0 END;'#10'  IF e # 0 THEN'#10'    IF e < -300 THEN m := m * Pow10(-300); e := e + 300 END;'#10'    m := m * Pow10(e)'#10'  END;'#10'  IF neg THEN m := -m END;'#10'  RETURN m'#10'END S2R;'#10#10,
    'PROCEDURE JvInF(VAR x : LONGREAL);'#10'VAR s, n : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  IF NOT NextWord(s, n) THEN x := 0.0; RETURN END;'#10'  x := S2R(ADR(Ln[s]), n, ok);'#10'  IF NOT ok THEN Error("INPUT : nombre attendu") END'#10'END JvInF;'#10#10,
    'PROCEDURE JvInI(VAR v : INTEGER);'#10'VAR x : LONGREAL;'#10'BEGIN'#10'  JvInF(x);'#10'  IF (x >= 2147483648.0) OR (x <= -2147483649.0) THEN Error("INPUT : entier trop grand") END;'#10'  v := TRUNC(x)'#10'END JvInI;'#10#10'(* reste de la ligne en cours (ou ligne suivante) *)'#10,
    'PROCEDURE JvInC(a : ADDRESS; n : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  IF LnPos >= LnLen THEN'#10'    IF NOT ReadLine() THEN JvBlank(a, n); RETURN END'#10'  END;'#10'  k := LnLen - LnPos;'#10'  JvAsgC(a, n, ADR(Ln[LnPos]), k);'#10'  LnPos := LnLen'#10'END JvInC;'#10#10,
    'PROCEDURE JvInSt(VAR v : INTEGER; a : ADDRESS; l : INTEGER);'#10'VAR s, n, i, k, x, p : INTEGER; neg, same : BOOLEAN;'#10'BEGIN'#10'  IF NOT NextWord(s, n) THEN RETURN END;'#10'  i := 0;'#10'  WHILE i < l DO'#10'    x := 0; neg := FALSE;'#10,
    '    IF Gc(a + CARDINAL(i)) = 45 THEN neg := TRUE; INC(i) END;'#10'    WHILE (i < l) AND (Gc(a + CARDINAL(i)) # 58) DO x := x * 10 + Gc(a + CARDINAL(i)) - 48; INC(i) END;'#10'    IF neg THEN x := -x END;'#10'    INC(i);'#10'    p := i;'#10,
    '    WHILE (i < l) AND (Gc(a + CARDINAL(i)) # 59) DO INC(i) END;'#10'    IF i - p = n THEN'#10'      same := TRUE;'#10'      FOR k := 0 TO n - 1 DO'#10'        IF CAP(Ln[s + k]) # CHR(Gc(a + CARDINAL(p + k))) THEN same := FALSE END'#10'      END;'#10,
    '      IF same THEN v := x; RETURN END'#10'    END;'#10'    INC(i)'#10'  END;'#10'  Error("INPUT : valeur de STATUS inconnue")'#10'END JvInSt;'#10#10'PROCEDURE JvInEof() : BOOLEAN;'#10'BEGIN'#10'  IF LnPos < LnLen THEN RETURN FALSE END;'#10'  IF LnEof THEN RETURN TRUE END;'#10,
    '  IF NOT ReadLine() THEN RETURN TRUE END;'#10'  RETURN FALSE'#10'END JvInEof;'#10#10'(* ---------------- arithmetique ---------------- *)'#10#10'PROCEDURE JvDivI(a, b : INTEGER) : INTEGER;'#10'VAR q : INTEGER;'#10'BEGIN'#10'  IF b = 0 THEN Error("division par z'#130'ro") END;'#10,
    '  q := ABS(a) DIV ABS(b);'#10'  IF (a < 0) # (b < 0) THEN q := -q END;'#10'  RETURN q'#10'END JvDivI;'#10#10'PROCEDURE JvModI(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF b = 0 THEN Error("MOD : division par z'#130'ro") END;'#10'  r := ABS(a) MOD ABS(b);'#10,
    '  IF a < 0 THEN r := -r END;'#10'  RETURN r'#10'END JvModI;'#10#10'PROCEDURE JvDivF(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF b = 0.0 THEN Error("division par z'#130'ro") END;'#10'  RETURN a / b'#10'END JvDivF;'#10#10'PROCEDURE JvModF(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10,
    '  IF b = 0.0 THEN Error("MOD : division par z'#130'ro") END;'#10'  RETURN a - b * FTrunc(a / b)'#10'END JvModF;'#10#10'PROCEDURE JvPowI(a, n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF n < 0 THEN'#10'    IF a = 0 THEN Error("puissance n'#130'gative de z'#130'ro") END;'#10,
    '    IF ABS(a) = 1 THEN'#10'      IF ODD(n) THEN RETURN a END;'#10'      RETURN 1'#10'    END;'#10'    RETURN 0'#10'  END;'#10'  r := 1;'#10'  WHILE n > 0 DO'#10'    IF ODD(n) THEN r := r * a END;'#10'    n := n DIV 2;'#10'    IF n > 0 THEN a := a * a END'#10'  END;'#10'  RETURN r'#10'END JvPowI;'#10#10,
    'PROCEDURE JvPowFI(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'VAR r : LONGREAL; k : INTEGER;'#10'BEGIN'#10'  r := 1.0; k := ABS(n);'#10'  WHILE k > 0 DO'#10'    IF ODD(k) THEN r := r * x END;'#10'    k := k DIV 2;'#10'    IF k > 0 THEN x := x * x END'#10'  END;'#10'  IF n < 0 THEN'#10,
    '    IF r = 0.0 THEN Error("puissance n'#130'gative de z'#130'ro") END;'#10'    r := 1.0 / r'#10'  END;'#10'  RETURN r'#10'END JvPowFI;'#10#10'PROCEDURE JvPowF(x, y : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF (FFloor(y) = y) AND (FAbs(y) < 100000.0) THEN RETURN JvPowFI(x, TRUNC(y)) END;'#10,
    '  IF x = 0.0 THEN'#10'    IF y > 0.0 THEN RETURN 0.0 END;'#10'    Error("puissance n'#130'gative de z'#130'ro")'#10'  END;'#10'  IF x < 0.0 THEN Error("puissance non enti'#138're d''un nombre n'#130'gatif") END;'#10'  RETURN FExp(y * FLn(x))'#10'END JvPowF;'#10#10,
    'PROCEDURE JvTrunc(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF FIsNaN(x) OR (x >= 2147483648.0) OR (x <= -2147483649.0) THEN'#10'    Error("conversion d''un flottant trop grand en entier")'#10'  END;'#10'  RETURN TRUNC(x)'#10'END JvTrunc;'#10#10,
    'PROCEDURE JvRound(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF x < 0.0 THEN RETURN -JvTrunc(FFloor(-x + 0.5)) END;'#10'  RETURN JvTrunc(FFloor(x + 0.5))'#10'END JvRound;'#10#10'PROCEDURE JvSgnI(v : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF v > 0 THEN RETURN 1 ELSIF v < 0 THEN RETURN -1 END;'#10'  RETURN 0'#10'END JvSgnI;'#10#10'PROCEDURE JvSgnF(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF x > 0.0 THEN RETURN 1 ELSIF x < 0.0 THEN RETURN -1 END;'#10'  RETURN 0'#10'END JvSgnF;'#10#10,
    'PROCEDURE JvMinI(a, b : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF a < b THEN RETURN a END;'#10'  RETURN b'#10'END JvMinI;'#10#10'PROCEDURE JvMaxI(a, b : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF a > b THEN RETURN a END;'#10'  RETURN b'#10'END JvMaxI;'#10#10,
    'PROCEDURE JvMinF(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF a < b THEN RETURN a END;'#10'  RETURN b'#10'END JvMinF;'#10#10'PROCEDURE JvMaxF(a, b : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF a > b THEN RETURN a END;'#10'  RETURN b'#10'END JvMaxF;'#10#10,
    'PROCEDURE JvMath(f : INTEGER; x : LONGREAL) : LONGREAL;'#10'CONST PI = 3.14159265358979323846;'#10'VAR y : LONGREAL;'#10'BEGIN'#10'  CASE f OF'#10'    1 : IF x < 0.0 THEN Error("SQRT d''un nombre n'#130'gatif") END; RETURN FSqrt(x)'#10'  | 2 : RETURN FSin(x)'#10,
    '  | 3 : RETURN FCos(x)'#10'  | 4 : RETURN FTan(x)'#10'  | 5 : RETURN FArcTan(x)'#10'  | 6 : IF x > 709.0 THEN Error("EXP : d'#130'passement") END; RETURN FExp(x)'#10'  | 7 : IF x <= 0.0 THEN Error("LN d''un nombre n'#130'gatif ou nul") END; RETURN FLn(x)'#10,
    '  | 8 : IF x <= 0.0 THEN Error("LOG10 d''un nombre n'#130'gatif ou nul") END; RETURN FLn(x) / FLn(10.0)'#10'  | 9, 10 :'#10'      IF FAbs(x) > 1.0 THEN Error("ASIN ou ACOS hors de -1..1") END;'#10,
    '      IF FAbs(x) = 1.0 THEN y := x * PI / 2.0 ELSE y := FArcTan(x / FSqrt(1.0 - x * x)) END;'#10'      IF f = 10 THEN RETURN PI / 2.0 - y END;'#10'      RETURN y'#10'  | 11 : RETURN FFloor(x)'#10'  | 12 : RETURN FCeiling(x)'#10'  ELSE RETURN x'#10'  END'#10'END JvMath;'#10#10,
    'PROCEDURE JvAtan2(y, x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF (x = 0.0) AND (y = 0.0) THEN RETURN 0.0 END;'#10'  RETURN FArcTan2(y, x)'#10'END JvAtan2;'#10#10'PROCEDURE JvRand(n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  IF NOT Seeded THEN Seed := OsTicks() + 12345; Seeded := TRUE END;'#10'  Seed := Seed * 1103515245 + 12345;'#10'  r := INTEGER((Seed DIV 65536) MOD 32768);'#10'  IF n <= 0 THEN RETURN r END;'#10'  RETURN r MOD n'#10'END JvRand;'#10#10'PROCEDURE JvClock() : INTEGER;'#10'BEGIN'#10,
    '  RETURN INTEGER(OsTicks())'#10'END JvClock;'#10#10'(* ---------------- bits (numerotes depuis la gauche) ---------------- *)'#10#10'PROCEDURE JvBit(v, sz, s, n : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF (s < 0) OR (n < 1) OR (s + n > sz) THEN Error("BIT : hors des bits de l''item") END;'#10'  RETURN BITAND(SHR(v, sz - s - n), Mask(n))'#10'END JvBit;'#10#10'PROCEDURE JvSetBit(v, sz, s, n, x : INTEGER) : INTEGER;'#10'VAR m, sh : INTEGER;'#10'BEGIN'#10,
    '  IF (s < 0) OR (n < 1) OR (s + n > sz) THEN Error("BIT : hors des bits de l''item") END;'#10'  sh := sz - s - n;'#10'  m := SHL(Mask(n), sh);'#10'  RETURN BITOR(BITAND(v, BITXOR(m, -1)), BITAND(SHL(x, sh), m))'#10'END JvSetBit;'#10#10,
    '(* BIT(valeur, position, longueur) de JOVIAL86 et JOVCW32 : depuis la droite *)'#10'PROCEDURE JvBitR(v, s, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (s < 0) OR (s > 31) OR (n < 1) THEN Error("BIT : position ou longueur incorrecte") END;'#10,
    '  RETURN BITAND(SHR(v, s), Mask(n))'#10'END JvBitR;'#10#10'PROCEDURE JvB(b : BOOLEAN) : INTEGER;'#10'BEGIN'#10'  IF b THEN RETURN 1 END;'#10'  RETURN 0'#10'END JvB;'#10#10'(* ---------------- caracteres ---------------- *)'#10#10,
    'PROCEDURE JvAsgC(d : ADDRESS; n : INTEGER; s : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF n <= 0 THEN RETURN END;'#10'  IF l > n THEN l := n END;'#10'  IF l > 0 THEN MemMove(d, s, CARDINAL(l)) END;'#10'  IF n > l THEN MemSet(d + CARDINAL(l), 32, CARDINAL(n - l)) END'#10,
    'END JvAsgC;'#10#10'PROCEDURE JvCmpC(a : ADDRESS; l : INTEGER; b : ADDRESS; m : INTEGER) : INTEGER;'#10'VAR i, n, x, y : INTEGER;'#10'BEGIN'#10'  n := l;'#10'  IF m > n THEN n := m END;'#10'  FOR i := 0 TO n - 1 DO'#10'    IF i < l THEN x := Gc(a + CARDINAL(i)) ELSE x := 32 END;'#10,
    '    IF i < m THEN y := Gc(b + CARDINAL(i)) ELSE y := 32 END;'#10'    IF x < y THEN RETURN -1 END;'#10'    IF x > y THEN RETURN 1 END'#10'  END;'#10'  RETURN 0'#10'END JvCmpC;'#10#10'PROCEDURE JvBlank(a : ADDRESS; n : INTEGER);'#10'BEGIN'#10,
    '  IF n > 0 THEN MemSet(a, 32, CARDINAL(n)) END'#10'END JvBlank;'#10#10'PROCEDURE JvZero(a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF n > 0 THEN MemSet(a, 0, CARDINAL(n)) END'#10'END JvZero;'#10#10'PROCEDURE JvChkByte(s, n, l : INTEGER);'#10'BEGIN'#10,
    '  IF (s < 0) OR (n < 0) OR (s + n > l) THEN Error("BYTE : hors de la cha'#140'ne") END'#10'END JvChkByte;'#10#10'PROCEDURE JvCtoI(a : ADDRESS; l : INTEGER) : INTEGER;'#10'VAR x : LONGREAL; ok : BOOLEAN;'#10'BEGIN'#10'  x := S2R(a, l, ok);'#10,
    '  IF NOT ok THEN Error("conversion : nombre attendu dans la cha'#140'ne") END;'#10'  RETURN JvTrunc(x)'#10'END JvCtoI;'#10#10'PROCEDURE JvCtoB(a : ADDRESS; l : INTEGER) : INTEGER;'#10'VAR i, v : INTEGER;'#10'BEGIN'#10'  v := 0;'#10,
    '  FOR i := 0 TO l - 1 DO v := BITOR(SHL(v, 8), Gc(a + CARDINAL(i))) END;'#10'  RETURN v'#10'END JvCtoB;'#10#10'PROCEDURE NbToC(a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF NL > n THEN'#10'    JvAsgC(a, n, ADR(NB), n);'#10'    IF n > 0 THEN MemSet(a, 42, CARDINAL(n)) END'#10,
    '  ELSE JvAsgC(a, n, ADR(NB), NL) END;'#10'  NL := 0'#10'END NbToC;'#10#10'PROCEDURE JvItoC(v : INTEGER; a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  NL := 0; NbInt(v); NbToC(a, n)'#10'END JvItoC;'#10#10'PROCEDURE JvBtoC(v, bits : INTEGER; a : ADDRESS; n : INTEGER);'#10,
    'VAR k, i : INTEGER;'#10'BEGIN'#10'  k := (bits + 7) DIV 8;'#10'  IF k > 4 THEN k := 4 END;'#10'  NL := 0;'#10'  FOR i := k - 1 TO 0 BY -1 DO NbC(CHR(BITAND(SHR(v, i * 8), 255))) END;'#10'  JvAsgC(a, n, ADR(NB), NL);'#10'  NL := 0'#10'END JvBtoC;'#10#10,
    'PROCEDURE JvFtoC(x : LONGREAL; a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  NL := 0; NbGen(x); NbToC(a, n)'#10'END JvFtoC;'#10#10'END JOVLIB.'#10#10);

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
  For I := 1 To JOVLIB_COUNT Do BufStr(LibB, JOVLIB_LINES[I]);
  SrcName[0] := 'JOVLIB';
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
{ ==================================================================== }
{ Partie J1 - Jovial : lecture des sources, lexeur, DEFINE, !COMPOOL   }
{ ==================================================================== }
{ Le source est lu en entier puis decoupe en jetons (format libre,     }
{ majuscules et minuscules confondues). Commentaires : " ... " (sur    }
{ plusieurs lignes) et % ... % (fermes par % ou par la fin de la       }
{ ligne). Les identificateurs peuvent contenir l'apostrophe (ALT'RATE),}
{ $ et _. Litteraux : entiers, reels (1.5, 2.0E-3), chaines '...'      }
{ (apostrophe doublee), litteraux de bits nB'...' (n = 1 a 5 bits par  }
{ chiffre : 1B'1010', 3B'777', 4B'FF'). (* et *) entourent un type de  }
{ conversion. Les macros DEFINE nom "texte" ; (et DEFINE nom(a, b)     }
{ "texte" ; ou DEFINE nom = jetons ; des sources de DEV-COOLS) et les  }
{ directives !COMPOOL sont traitees sur la suite des jetons, avant     }
{ l'analyse : le texte d'un DEFINE est decoupe a son tour, ses         }
{ parametres remplaces ; un COMPOOL est lu une fois et ses             }
{ declarations inserees a la place de la directive.                    }
{ ==================================================================== }

Const
  JT_EOF = 0; JT_ID = 1; JT_INT = 2; JT_REAL = 3; JT_STR = 4; JT_BITS = 5; JT_DEFSTR = 6;
  JT_PLUS = 10; JT_MINUS = 11; JT_STAR = 12; JT_SLASH = 13; JT_POW = 14;
  JT_EQ = 15; JT_NE = 16; JT_LT = 17; JT_GT = 18; JT_LE = 19; JT_GE = 20;
  JT_LP = 21; JT_RP = 22; JT_COMMA = 23; JT_SEMI = 24; JT_COLON = 25; JT_DOT = 26;
  JT_AT = 27; JT_CONVL = 28; JT_CONVR = 29; JT_BANG = 30;
  { mots reserves }
  JK_FIRST = 40;
  JK_ABORT = 40; JK_AND = 41; JK_BEGIN = 42; JK_BLOCK = 43; JK_BY = 44; JK_CASE = 45;
  JK_COMPOOL = 46; JK_CONSTANT = 47; JK_DEF = 48; JK_DEFAULT = 49; JK_DEFINE = 50;
  JK_ELSE = 51; JK_END = 52; JK_EQV = 53; JK_EXIT = 54; JK_FALLTHRU = 55; JK_FALSE = 56;
  JK_FOR = 57; JK_GOTO = 58; JK_IF = 59; JK_ITEM = 60; JK_LABEL = 61; JK_LIKE = 62;
  JK_MOD = 63; JK_NOT = 64; JK_NULL = 65; JK_OR = 66; JK_OVERLAY = 67; JK_PARALLEL = 68;
  JK_PROC = 69; JK_PROGRAM = 70; JK_REC = 71; JK_REF = 72; JK_RENT = 73; JK_RETURN = 74;
  JK_START = 75; JK_STATIC = 76; JK_STATUS = 77; JK_STOP = 78; JK_TABLE = 79; JK_TERM = 80;
  JK_THEN = 81; JK_TRUE = 82; JK_TYPE = 83; JK_WHILE = 84; JK_XOR = 85;
  { formes du dialecte de DEV-COOLS (JOVIAL86, JOVCW32) et entrees-sorties }
  JK_MODULE = 86; JK_PROCEDURE = 87; JK_CALL = 88; JK_DO = 89; JK_TO = 90; JK_UNTIL = 91;
  JK_OUTPUT = 92; JK_INPUT = 93; JK_PRINT = 94; JK_STEP = 95; JK_INLINE = 96; JK_INSTANCE = 97;
  JK_FUNCTION = 98;
  JK_LAST = 98;

  JKW_NAMES : Array[JK_FIRST..JK_LAST] Of String[9] = (
    'ABORT', 'AND', 'BEGIN', 'BLOCK', 'BY', 'CASE', 'COMPOOL', 'CONSTANT', 'DEF',
    'DEFAULT', 'DEFINE', 'ELSE', 'END', 'EQV', 'EXIT', 'FALLTHRU', 'FALSE', 'FOR',
    'GOTO', 'IF', 'ITEM', 'LABEL', 'LIKE', 'MOD', 'NOT', 'NULL', 'OR', 'OVERLAY',
    'PARALLEL', 'PROC', 'PROGRAM', 'REC', 'REF', 'RENT', 'RETURN', 'START', 'STATIC',
    'STATUS', 'STOP', 'TABLE', 'TERM', 'THEN', 'TRUE', 'TYPE', 'WHILE', 'XOR',
    'MODULE', 'PROCEDURE', 'CALL', 'DO', 'TO', 'UNTIL', 'OUTPUT', 'INPUT', 'PRINT',
    'STEP', 'INLINE', 'INSTANCE', 'FUNCTION');

  JMAX_MACRO = 1024;
  JMAX_MPAR = 16;
  JMAX_CPL = 64;

Var
  { jetons bruts des fichiers }
  JTK, JTV, JTX, JTLn, JTCl : PLongArr;
  JTR : ^TDblArr;
  JTCnt, JTCap1, JTCap2, JTCap3, JTCap4, JTCap5, JTCap6 : LongInt;
  JLexB : TBuf;
  JLxPos, JLxLine, JLxLineSt, JLxFile : LongInt;
  JTP : LongInt;                     { jeton courant de l'analyseur }
  { macros }
  JMacName, JMacFrom, JMacTo, JMacNPar : Array[1..JMAX_MACRO] Of LongInt;
  JMacPar : Array[1..JMAX_MACRO, 1..JMAX_MPAR] Of LongInt;
  JMacCnt : LongInt;
  JMacK, JMacV, JMacX, JMacLn, JMacCl : PLongArr;   { jetons des corps des macros }
  JMacR : ^TDblArr;
  JMacTCnt, JMacCap1, JMacCap2, JMacCap3, JMacCap4, JMacCap5, JMacCap6 : LongInt;
  { COMPOOL deja lus }
  JCplName : Array[1..JMAX_CPL] Of LongInt;
  JCplCnt : LongInt;

Procedure JTokNeed(N : LongInt);
Begin
  If N >= JTCap1 Then Grow(Pointer(JTK), JTCap1, N + 1, 4);
  If N >= JTCap2 Then Grow(Pointer(JTV), JTCap2, N + 1, 4);
  If N >= JTCap3 Then Grow(Pointer(JTX), JTCap3, N + 1, 4);
  If N >= JTCap4 Then Grow(Pointer(JTLn), JTCap4, N + 1, 4);
  If N >= JTCap5 Then Grow(Pointer(JTCl), JTCap5, N + 1, 4);
  If N >= JTCap6 Then Grow(Pointer(JTR), JTCap6, N + 1, 8);
End;

Procedure JTokAdd(K, V, X : LongInt; R : Double; Ln, Cl : LongInt);
Begin
  JTokNeed(JTCnt + 1);
  JTK^[JTCnt] := K; JTV^[JTCnt] := V; JTX^[JTCnt] := X;
  JTR^[JTCnt] := R; JTLn^[JTCnt] := Ln; JTCl^[JTCnt] := Cl;
  Inc(JTCnt);
End;

Function JKwOf(Const S : String) : LongInt;
Var I : LongInt;
Begin
  JKwOf := 0;
  If (Length(S) < 2) Or (Length(S) > 9) Then Exit;
  For I := JK_FIRST To JK_LAST Do
    If JKW_NAMES[I] = S Then Begin JKwOf := I; Exit; End;
End;

Function JCh(D : LongInt) : LongInt;
Begin
  If JLxPos + D < JLexB.Len Then JCh := JLexB.P^[JLxPos + D] Else JCh := 0;
End;

Function JIsLetter(C : LongInt) : Boolean;
Begin
  JIsLetter := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122));
End;

Function JIsDigit(C : LongInt) : Boolean;
Begin
  JIsDigit := (C >= 48) And (C <= 57);
End;

Function JIsIdCh(C : LongInt) : Boolean;
Begin
  JIsIdCh := JIsLetter(C) Or JIsDigit(C) Or (C = 36) Or (C = 95);
End;

Function JCol : LongInt;
Begin
  JCol := JLxFile * 65536 + (JLxPos - JLxLineSt + 1);
End;

Procedure JLexErr(Const Msg : String);
Begin
  ErrorAt(JLxLine, JCol, Msg);
End;

{ dernier jeton DEFINE nom ou DEFINE nom(...) : un " ouvre le texte }
Function JAfterDefine : Boolean;
Var I : LongInt;
Begin
  JAfterDefine := False;
  If JTCnt < 2 Then Exit;
  If (JTK^[JTCnt - 1] = JT_ID) And (JTK^[JTCnt - 2] = JK_DEFINE) Then Begin JAfterDefine := True; Exit; End;
  If JTK^[JTCnt - 1] <> JT_RP Then Exit;
  I := JTCnt - 2;
  While (I >= 0) And ((JTK^[I] = JT_ID) Or (JTK^[I] = JT_COMMA)) Do Dec(I);
  If (I >= 2) And (JTK^[I] = JT_LP) And (JTK^[I - 1] = JT_ID) And (JTK^[I - 2] = JK_DEFINE) Then JAfterDefine := True;
End;

{ valeur d'un chiffre (base 2 a 32) }
Function JDigVal(C : LongInt) : LongInt;
Begin
  If JIsDigit(C) Then JDigVal := C - 48
  Else If (C >= 65) And (C <= 90) Then JDigVal := C - 55
  Else If (C >= 97) And (C <= 122) Then JDigVal := C - 87
  Else JDigVal := 99;
End;

Procedure JLexNumber;
Var Ln, Cl, St, K, NB, V, D, Cnt : LongInt; S : String; IsReal, Big : Boolean; R : Double; Code : Integer;
Begin
  Ln := JLxLine; Cl := JCol; St := JLxPos;
  { litteral de bits : chiffre B ' ... ' }
  If JIsDigit(JCh(0)) And ((JCh(1) = Ord('B')) Or (JCh(1) = Ord('b'))) And (JCh(2) = 39) Then
  Begin
    NB := JCh(0) - 48;
    JLxPos := JLxPos + 3;
    If (NB < 1) Or (NB > 5) Then JLexErr('litt' + #130 + 'ral de bits : 1 ' + #133 + ' 5 bits par chiffre (1B, 2B, 3B, 4B, 5B)');
    V := 0; Cnt := 0;
    While (JLxPos < JLexB.Len) And (JCh(0) <> 39) And (JCh(0) <> 10) Do
    Begin
      If JCh(0) <> 32 Then
      Begin
        D := JDigVal(JCh(0));
        If (NB >= 1) And (NB <= 5) Then
        Begin
          If D >= (1 Shl NB) Then JLexErr('chiffre incorrect dans un litt' + #130 + 'ral de bits : ' + Chr(JCh(0)));
          V := (V Shl NB) Or (D And ((1 Shl NB) - 1));
        End;
        Inc(Cnt);
      End;
      Inc(JLxPos);
    End;
    If JCh(0) = 39 Then Inc(JLxPos) Else JLexErr('litt' + #130 + 'ral de bits non termin' + #130);
    If Cnt * NB > 32 Then JLexErr('litt' + #130 + 'ral de bits de plus de 32 bits');
    If Cnt = 0 Then Cnt := 1;
    If (NB < 1) Or (NB > 5) Then NB := 1;
    JTokAdd(JT_BITS, V, Cnt * NB, 0.0, Ln, Cl);
    Exit;
  End;
  IsReal := False;
  S := '';
  While JIsDigit(JCh(0)) Do Begin If Length(S) < 200 Then S := S + Chr(JCh(0)); Inc(JLxPos); End;
  If (JCh(0) = Ord('.')) And JIsDigit(JCh(1)) Then
  Begin
    IsReal := True;
    If S = '' Then S := '0';
    S := S + '.';
    Inc(JLxPos);
    While JIsDigit(JCh(0)) Do Begin If Length(S) < 200 Then S := S + Chr(JCh(0)); Inc(JLxPos); End;
  End;
  If ((JCh(0) = Ord('E')) Or (JCh(0) = Ord('e'))) And (JIsDigit(JCh(1)) Or (((JCh(1) = Ord('+')) Or (JCh(1) = Ord('-'))) And JIsDigit(JCh(2)))) Then
  Begin
    If Not IsReal Then S := S + '.0';
    IsReal := True;
    S := S + 'E';
    Inc(JLxPos);
    If (JCh(0) = Ord('+')) Or (JCh(0) = Ord('-')) Then Begin S := S + Chr(JCh(0)); Inc(JLxPos); End;
    While JIsDigit(JCh(0)) Do Begin S := S + Chr(JCh(0)); Inc(JLxPos); End;
  End;
  If JIsLetter(JCh(0)) Then JLexErr('nombre suivi d''une lettre');
  If IsReal Then
  Begin
    Val(S, R, Code);
    If Code <> 0 Then R := 0.0;
    JTokAdd(JT_REAL, SLitOf(S), 0, R, Ln, Cl);
  End
  Else
  Begin
    V := 0; Big := False;
    For K := 1 To Length(S) Do
    Begin
      If V > 214748364 Then Big := True
      Else If (V = 214748364) And (Ord(S[K]) - 48 > 7) Then Big := True;
      If Not Big Then V := V * 10 + Ord(S[K]) - 48;
    End;
    If Big Then ErrorAt(Ln, Cl, 'entier trop grand (plus de 2147483647)');
    JTokAdd(JT_INT, V, 0, 0.0, Ln, Cl);
  End;
  If St = JLxPos Then Inc(JLxPos);
End;

Procedure JLexText;
Var C, Ln, Cl, K, Q : LongInt; S : String; Done : Boolean;
Begin
  While JLxPos < JLexB.Len Do
  Begin
    C := JLexB.P^[JLxPos];
    If C = 10 Then
    Begin
      Inc(JLxPos); Inc(JLxLine); JLxLineSt := JLxPos;
      Continue;
    End;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 26) Then Begin Inc(JLxPos); Continue; End;
    Ln := JLxLine; Cl := JCol;
    { " commentaire " ou texte d'un DEFINE }
    If C = 34 Then
    Begin
      If JAfterDefine Then
      Begin
        Inc(JLxPos);
        SCurLen := 0;
        While (JLxPos < JLexB.Len) And Not ((JCh(0) = 34) And (JCh(1) <> 34)) Do
        Begin
          If (JCh(0) = 34) And (JCh(1) = 34) Then Inc(JLxPos);
          If JCh(0) = 10 Then Begin Inc(JLxLine); JLxLineSt := JLxPos + 1; End;
          If SCurLen < 8000 Then Begin SCur[SCurLen] := JCh(0); Inc(SCurLen); End;
          Inc(JLxPos);
        End;
        If JLxPos >= JLexB.Len Then ErrorAt(Ln, Cl, 'texte de DEFINE non termin' + #130 + ' (" manquant)')
        Else Inc(JLxPos);
        JTokAdd(JT_DEFSTR, SLitAdd, 0, 0.0, Ln, Cl);
        Continue;
      End;
      Inc(JLxPos);
      While (JLxPos < JLexB.Len) And (JCh(0) <> 34) Do
      Begin
        If JCh(0) = 10 Then Begin Inc(JLxLine); JLxLineSt := JLxPos + 1; End;
        Inc(JLxPos);
      End;
      If JLxPos >= JLexB.Len Then ErrorAt(Ln, Cl, 'commentaire non termin' + #130 + ' (" manquant)')
      Else Inc(JLxPos);
      Continue;
    End;
    { % commentaire % (ou jusqu'a la fin de la ligne) }
    If C = 37 Then
    Begin
      Inc(JLxPos);
      While (JLxPos < JLexB.Len) And (JCh(0) <> 37) And (JCh(0) <> 10) Do Inc(JLxPos);
      If JCh(0) = 37 Then Inc(JLxPos);
      Continue;
    End;
    If JIsLetter(C) Then
    Begin
      S := '';
      Repeat
        If Length(S) < 250 Then S := S + UpCase(Chr(JCh(0)));
        Inc(JLxPos);
        { apostrophe dans un nom (ALT'RATE) }
        If (JCh(0) = 39) And JIsLetter(JCh(1)) And JIsIdCh(JCh(2)) Then
        Begin
          S := S + '''';
          Inc(JLxPos);
        End;
      Until Not JIsIdCh(JCh(0));
      K := JKwOf(S);
      If K > 0 Then JTokAdd(K, NameId(S), 0, 0.0, Ln, Cl)
      Else JTokAdd(JT_ID, NameId(S), 0, 0.0, Ln, Cl);
      Continue;
    End;
    If JIsDigit(C) Or ((C = Ord('.')) And JIsDigit(JCh(1))) Then
    Begin
      JLexNumber;
      Continue;
    End;
    If C = 39 Then
    Begin
      Inc(JLxPos);
      SCurLen := 0;
      Done := False;
      While Not Done Do
      Begin
        If JLxPos >= JLexB.Len Then Begin ErrorAt(Ln, Cl, 'cha' + #140 + 'ne non termin' + #130 + 'e'); Done := True; End
        Else If JCh(0) = 10 Then Begin ErrorAt(Ln, Cl, 'cha' + #140 + 'ne non termin' + #130 + 'e (fin de ligne)'); Done := True; End
        Else If JCh(0) = 39 Then
        Begin
          If JCh(1) = 39 Then
          Begin
            If SCurLen < 8000 Then Begin SCur[SCurLen] := 39; Inc(SCurLen); End;
            JLxPos := JLxPos + 2;
          End
          Else Begin Inc(JLxPos); Done := True; End;
        End
        Else
        Begin
          If (JCh(0) <> 13) And (SCurLen < 8000) Then Begin SCur[SCurLen] := JCh(0); Inc(SCurLen); End;
          Inc(JLxPos);
        End;
      End;
      If SCurLen > 255 Then ErrorAt(Ln, Cl, 'cha' + #140 + 'ne de plus de 255 caract' + #138 + 'res');
      JTokAdd(JT_STR, SLitAdd, 0, 0.0, Ln, Cl);
      Continue;
    End;
    Inc(JLxPos);
    K := -1;
    Case C Of
      43 : K := JT_PLUS;
      45 : K := JT_MINUS;
      42 :
        If JCh(0) = Ord('*') Then Begin K := JT_POW; Inc(JLxPos); End
        Else If JCh(0) = Ord(')') Then Begin K := JT_CONVR; Inc(JLxPos); End
        Else K := JT_STAR;
      47 :
        If JCh(0) = Ord('=') Then Begin K := JT_NE; Inc(JLxPos); End
        Else K := JT_SLASH;
      61 :
        If JCh(0) = Ord('=') Then Begin K := JT_EQ; Inc(JLxPos); End
        Else K := JT_EQ;
      60 :
        If JCh(0) = Ord('>') Then Begin K := JT_NE; Inc(JLxPos); End
        Else If JCh(0) = Ord('=') Then Begin K := JT_LE; Inc(JLxPos); End
        Else K := JT_LT;
      62 :
        If JCh(0) = Ord('=') Then Begin K := JT_GE; Inc(JLxPos); End
        Else K := JT_GT;
      40 :
        If (JCh(0) = Ord('*')) And (JCh(1) <> Ord(')')) Then Begin K := JT_CONVL; Inc(JLxPos); End
        Else K := JT_LP;
      41 : K := JT_RP;
      44 : K := JT_COMMA;
      59 : K := JT_SEMI;
      58 : K := JT_COLON;
      46 : K := JT_DOT;
      64 : K := JT_AT;
      33 : K := JT_BANG;
      35 : K := JT_NE;
    End;
    If K < 0 Then
    Begin
      Q := C;
      If (Q >= 32) And (Q < 127) Then ErrorAt(Ln, Cl, 'caract' + #138 + 're inattendu : ' + Chr(Q))
      Else ErrorAt(Ln, Cl, 'caract' + #138 + 're inattendu (code ' + IStr(Q) + ')');
    End
    Else JTokAdd(K, 0, 0, 0.0, Ln, Cl);
  End;
End;

{ decoupe un fichier ; ses jetons sont ajoutes a la suite brute }
Function JLexFile(Const Path : String; FileNo : LongInt) : Boolean;
Var N, I : LongInt;
Begin
  JLexFile := False;
  BufInit(JLexB);
  If Not LoadFile(Path, JLexB) Then
  Begin
    ErrorNoPos('impossible de lire le fichier ' + Path);
    Exit;
  End;
  N := 1;
  For I := 0 To JLexB.Len - 1 Do If JLexB.P^[I] = 10 Then Inc(N);
  SrcLines[FileNo] := N;
  JLxPos := 0; JLxLine := 1; JLxLineSt := 0; JLxFile := FileNo;
  JLexText;
  PrgLine(N);
  JLexFile := True;
End;

{ ---------------- macros et COMPOOL : suite finale des jetons ---------------- }

Var
  JFK, JFV, JFX, JFLn, JFCl : PLongArr;
  JFR : ^TDblArr;
  JFCnt, JFCap1, JFCap2, JFCap3, JFCap4, JFCap5, JFCap6 : LongInt;
  JExpDepth : LongInt;

Procedure JFAdd(K, V, X : LongInt; R : Double; Ln, Cl : LongInt);
Begin
  If JFCnt + 1 >= JFCap1 Then Grow(Pointer(JFK), JFCap1, JFCnt + 2, 4);
  If JFCnt + 1 >= JFCap2 Then Grow(Pointer(JFV), JFCap2, JFCnt + 2, 4);
  If JFCnt + 1 >= JFCap3 Then Grow(Pointer(JFX), JFCap3, JFCnt + 2, 4);
  If JFCnt + 1 >= JFCap4 Then Grow(Pointer(JFLn), JFCap4, JFCnt + 2, 4);
  If JFCnt + 1 >= JFCap5 Then Grow(Pointer(JFCl), JFCap5, JFCnt + 2, 4);
  If JFCnt + 1 >= JFCap6 Then Grow(Pointer(JFR), JFCap6, JFCnt + 2, 8);
  JFK^[JFCnt] := K; JFV^[JFCnt] := V; JFX^[JFCnt] := X; JFR^[JFCnt] := R;
  JFLn^[JFCnt] := Ln; JFCl^[JFCnt] := Cl;
  Inc(JFCnt);
End;

Procedure JMacAdd(K, V, X : LongInt; R : Double; Ln, Cl : LongInt);
Begin
  If JMacTCnt + 1 >= JMacCap1 Then Grow(Pointer(JMacK), JMacCap1, JMacTCnt + 2, 4);
  If JMacTCnt + 1 >= JMacCap2 Then Grow(Pointer(JMacV), JMacCap2, JMacTCnt + 2, 4);
  If JMacTCnt + 1 >= JMacCap3 Then Grow(Pointer(JMacX), JMacCap3, JMacTCnt + 2, 4);
  If JMacTCnt + 1 >= JMacCap4 Then Grow(Pointer(JMacLn), JMacCap4, JMacTCnt + 2, 4);
  If JMacTCnt + 1 >= JMacCap5 Then Grow(Pointer(JMacCl), JMacCap5, JMacTCnt + 2, 4);
  If JMacTCnt + 1 >= JMacCap6 Then Grow(Pointer(JMacR), JMacCap6, JMacTCnt + 2, 8);
  JMacK^[JMacTCnt] := K; JMacV^[JMacTCnt] := V; JMacX^[JMacTCnt] := X; JMacR^[JMacTCnt] := R;
  JMacLn^[JMacTCnt] := Ln; JMacCl^[JMacTCnt] := Cl;
  Inc(JMacTCnt);
End;

Function JMacFind(Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  JMacFind := 0;
  For I := JMacCnt DownTo 1 Do
    If JMacName[I] = Name Then Begin JMacFind := I; Exit; End;
End;

{ le texte d'un DEFINE (litteral) devient des jetons de macro }
Procedure JMacFromText(Lit, Ln, Cl : LongInt);
Var SaveB : TBuf; SPos, SLine, SLSt, SFile, SCnt, I : LongInt;
Begin
  SaveB := JLexB; SPos := JLxPos; SLine := JLxLine; SLSt := JLxLineSt; SFile := JLxFile;
  BufInit(JLexB);
  BufNeed(JLexB, SLitLen^[Lit] + 2);
  For I := 0 To SLitLen^[Lit] - 1 Do JLexB.P^[I] := SPool^[SLitStart^[Lit] + I];
  JLexB.Len := SLitLen^[Lit];
  JLxPos := 0; JLxLine := Ln; JLxLineSt := 0; JLxFile := (Cl Shr 16) And $FF;
  SCnt := JTCnt;
  JLexText;
  For I := SCnt To JTCnt - 1 Do
    JMacAdd(JTK^[I], JTV^[I], JTX^[I], JTR^[I], Ln, Cl);
  JTCnt := SCnt;
  JLexB := SaveB; JLxPos := SPos; JLxLine := SLine; JLxLineSt := SLSt; JLxFile := SFile;
End;

Function JRawK(I : LongInt; IsMac : Boolean) : LongInt;
Begin
  If IsMac Then JRawK := JMacK^[I] Else JRawK := JTK^[I];
End;

Function JRawV(I : LongInt; IsMac : Boolean) : LongInt;
Begin
  If IsMac Then JRawV := JMacV^[I] Else JRawV := JTV^[I];
End;

Procedure JRawCopy(I : LongInt; IsMac : Boolean; Ln, Cl : LongInt);
Begin
  If IsMac Then JFAdd(JMacK^[I], JMacV^[I], JMacX^[I], JMacR^[I], Ln, Cl)
  Else JFAdd(JTK^[I], JTV^[I], JTX^[I], JTR^[I], JTLn^[I], JTCl^[I]);
End;

Procedure JCompoolDirective(Var I : LongInt; To_ : LongInt; IsMac : Boolean); Forward;

Procedure JExpand(From, To_ : LongInt; IsMac : Boolean);
Var I, K, M, J, P, Depth, NA, Ln, Cl, St : LongInt;
    ArgFrom, ArgTo : Array[1..JMAX_MPAR] Of LongInt;
    Found : Boolean;
Begin
  I := From;
  While I < To_ Do
  Begin
    K := JRawK(I, IsMac);
    If IsMac Then Begin Ln := JMacLn^[I]; Cl := JMacCl^[I]; End
    Else Begin Ln := JTLn^[I]; Cl := JTCl^[I]; End;
    { DEFINE nom [(p, ...)] "texte" ;  ou  DEFINE nom = jetons ; }
    If (K = JK_DEFINE) And (I + 1 < To_) And (JRawK(I + 1, IsMac) = JT_ID) Then
    Begin
      If JMacCnt >= JMAX_MACRO Then Begin ErrorAt(Ln, Cl, 'trop de DEFINE'); Exit; End;
      Inc(JMacCnt);
      M := JMacCnt;
      JMacName[M] := JRawV(I + 1, IsMac);
      JMacNPar[M] := 0;
      I := I + 2;
      If (I < To_) And (JRawK(I, IsMac) = JT_LP) Then
      Begin
        Inc(I);
        While (I < To_) And (JRawK(I, IsMac) = JT_ID) Do
        Begin
          If JMacNPar[M] < JMAX_MPAR Then
          Begin
            Inc(JMacNPar[M]);
            JMacPar[M, JMacNPar[M]] := JRawV(I, IsMac);
          End;
          Inc(I);
          If (I < To_) And (JRawK(I, IsMac) = JT_COMMA) Then Inc(I);
        End;
        If (I < To_) And (JRawK(I, IsMac) = JT_RP) Then Inc(I)
        Else ErrorAt(Ln, Cl, 'DEFINE : liste des param' + #138 + 'tres incorrecte');
      End;
      JMacFrom[M] := JMacTCnt;
      If (I < To_) And (JRawK(I, IsMac) = JT_DEFSTR) Then
      Begin
        JMacFromText(JRawV(I, IsMac), Ln, Cl);
        Inc(I);
      End
      Else
      Begin
        { forme de DEV-COOLS : DEFINE NOM = valeur ; }
        If (I < To_) And (JRawK(I, IsMac) = JT_EQ) Then Inc(I)
        Else ErrorAt(Ln, Cl, 'DEFINE : texte "..." attendu');
        While (I < To_) And (JRawK(I, IsMac) <> JT_SEMI) Do
        Begin
          If IsMac Then JMacAdd(JMacK^[I], JMacV^[I], JMacX^[I], JMacR^[I], Ln, Cl)
          Else JMacAdd(JTK^[I], JTV^[I], JTX^[I], JTR^[I], Ln, Cl);
          Inc(I);
        End;
      End;
      JMacTo[M] := JMacTCnt;
      If (I < To_) And (JRawK(I, IsMac) = JT_SEMI) Then Inc(I)
      Else ErrorAt(Ln, Cl, 'DEFINE : '';'' attendu');
      Continue;
    End;
    { directive !COMPOOL }
    If (K = JT_BANG) And (I + 1 < To_) And (JRawK(I + 1, IsMac) = JK_COMPOOL) Then
    Begin
      JCompoolDirective(I, To_, IsMac);
      Continue;
    End;
    If K = JT_BANG Then
    Begin
      { autres directives (!LIST, !NOLIST, !TRACE...) : ignorees }
      While (I < To_) And (JRawK(I, IsMac) <> JT_SEMI) Do Inc(I);
      If I < To_ Then Inc(I);
      Continue;
    End;
    If K = JT_ID Then
    Begin
      M := JMacFind(JRawV(I, IsMac));
      If M > 0 Then
      Begin
        If JExpDepth > 32 Then
        Begin
          ErrorAt(Ln, Cl, 'DEFINE ' + NameOf(JRawV(I, IsMac)) + ' : expansion r' + #130 + 'cursive');
          Inc(I);
          Continue;
        End;
        Inc(I);
        NA := 0;
        If (JMacNPar[M] > 0) And (I < To_) And (JRawK(I, IsMac) = JT_LP) Then
        Begin
          Inc(I);
          Depth := 0;
          St := I;
          While I < To_ Do
          Begin
            P := JRawK(I, IsMac);
            If (P = JT_LP) Or (P = JT_CONVL) Then Inc(Depth)
            Else If (P = JT_RP) Or (P = JT_CONVR) Then
            Begin
              If Depth = 0 Then Break;
              Dec(Depth);
            End
            Else If (P = JT_COMMA) And (Depth = 0) Then
            Begin
              If NA < JMAX_MPAR Then Begin Inc(NA); ArgFrom[NA] := St; ArgTo[NA] := I; End;
              St := I + 1;
            End;
            Inc(I);
          End;
          If NA < JMAX_MPAR Then Begin Inc(NA); ArgFrom[NA] := St; ArgTo[NA] := I; End;
          If I < To_ Then Inc(I);
          If NA <> JMacNPar[M] Then ErrorAt(Ln, Cl, 'DEFINE ' + NameOf(JMacName[M]) + ' : ' + IStr(JMacNPar[M]) + ' argument(s) attendu(s)');
        End
        Else If JMacNPar[M] > 0 Then
          ErrorAt(Ln, Cl, 'DEFINE ' + NameOf(JMacName[M]) + ' : arguments attendus');
        Inc(JExpDepth);
        J := JMacFrom[M];
        While J < JMacTo[M] Do
        Begin
          Found := False;
          If JMacK^[J] = JT_ID Then
            For P := 1 To JMacNPar[M] Do
              If (JMacPar[M, P] = JMacV^[J]) And (P <= NA) Then
              Begin
                JExpand(ArgFrom[P], ArgTo[P], IsMac);
                Found := True;
                Break;
              End;
          If Not Found Then
          Begin
            If (JMacK^[J] = JT_ID) And (JMacFind(JMacV^[J]) > 0) Then
              JExpand(J, J + 1, True)
            Else
              JFAdd(JMacK^[J], JMacV^[J], JMacX^[J], JMacR^[J], Ln, Cl);
          End;
          Inc(J);
        End;
        Dec(JExpDepth);
        Continue;
      End;
    End;
    JRawCopy(I, IsMac, Ln, Cl);
    Inc(I);
  End;
End;

{ fichier d'un COMPOOL : NOM.CPL, NOM.JOV, NOM.CMP (8.3) pres du programme, puis /I: }
Function JFindCompool(Const Nm, FromDir : String) : String;
Var I, J : LongInt; Base, D, C, N8 : String;
Const Exts : Array[1..5] Of String[5] = ('', '.CPL', '.JOV', '.CMP', '.J73');
Begin
  JFindCompool := '';
  N8 := Nm;
  If (Pos('.', N8) = 0) And (Length(N8) > 8) Then N8 := Copy(N8, 1, 8);
  For I := 0 To Opt.IncCnt Do
  Begin
    If I = 0 Then D := FromDir Else D := Opt.IncDirs[I];
    If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then
    Begin
      If Pos('/', D) > 0 Then D := D + '/' Else D := D + '\';
    End;
    For J := 1 To 5 Do
    Begin
      If (J = 1) And (Pos('.', Nm) = 0) Then Continue;
      If J = 1 Then Base := Nm Else Base := N8 + Exts[J];
      C := D + Base;
      If FileExists(C) Then Begin JFindCompool := C; Exit; End;
      C := D + UpStr(Base);
      If FileExists(C) Then Begin JFindCompool := C; Exit; End;
      C := D + LoStr(Base);
      If FileExists(C) Then Begin JFindCompool := C; Exit; End;
    End;
  End;
End;

{ !COMPOOL 'NOM' ; !COMPOOL ('NOM') x, y ; !COMPOOL NOM ; }
Procedure JCompoolDirective(Var I : LongInt; To_ : LongInt; IsMac : Boolean);
Var Ln, Cl, K, Name, SCnt, J, T0, T1, FNo : LongInt; Nm, Path : String;
Begin
  If IsMac Then Begin Ln := JMacLn^[I]; Cl := JMacCl^[I]; End
  Else Begin Ln := JTLn^[I]; Cl := JTCl^[I]; End;
  I := I + 2;
  Nm := '';
  If (I < To_) And (JRawK(I, IsMac) = JT_LP) Then Inc(I);
  If I < To_ Then
  Begin
    K := JRawK(I, IsMac);
    If K = JT_STR Then Nm := UpStr(SLitStr(JRawV(I, IsMac)))
    Else If K = JT_ID Then Nm := NameOf(JRawV(I, IsMac));
  End;
  While (I < To_) And (JRawK(I, IsMac) <> JT_SEMI) Do Inc(I);
  If I < To_ Then Inc(I);
  If Nm = '' Then Begin ErrorAt(Ln, Cl, '!COMPOOL : nom du COMPOOL attendu'); Exit; End;
  Name := NameId(Nm);
  For J := 1 To JCplCnt Do If JCplName[J] = Name Then Exit;   { deja lu }
  If JCplCnt >= JMAX_CPL Then Begin ErrorAt(Ln, Cl, 'trop de COMPOOL'); Exit; End;
  Inc(JCplCnt);
  JCplName[JCplCnt] := Name;
  Path := JFindCompool(Nm, MainDir);
  If Path = '' Then
  Begin
    ErrorAt(Ln, Cl, 'COMPOOL introuvable : ' + Nm + ' (' + Nm + '.CPL ou ' + Nm + '.JOV)');
    Exit;
  End;
  If SrcCnt >= MAX_FILES Then Begin ErrorAt(Ln, Cl, 'trop de fichiers'); Exit; End;
  Inc(SrcCnt);
  FNo := SrcCnt;
  SrcName[FNo] := Path;
  { jetons du COMPOOL, ajoutes a la fin de la suite brute puis developpes }
  SCnt := JTCnt;
  If Not JLexFile(Path, FNo) Then Exit;
  T0 := SCnt; T1 := JTCnt;
  { START COMPOOL nom ; ... TERM }
  If (T0 < T1) And (JTK^[T0] = JK_START) Then Inc(T0);
  If (T0 < T1) And (JTK^[T0] = JK_COMPOOL) Then
  Begin
    Inc(T0);
    If (T0 < T1) And (JTK^[T0] = JT_ID) Then Inc(T0);
    If (T0 < T1) And (JTK^[T0] = JT_SEMI) Then Inc(T0);
  End
  Else If T0 < T1 Then ErrorAt(JTLn^[SCnt], JTCl^[SCnt], 'START COMPOOL nom ; attendu au d' + #130 + 'but du COMPOOL');
  If (T1 > T0) And (JTK^[T1 - 1] = JK_TERM) Then Dec(T1)
  Else ErrorAt(Ln, Cl, 'COMPOOL ' + Nm + ' : TERM attendu ' + #133 + ' la fin');
  JExpand(T0, T1, False);
  JTCnt := SCnt;
End;

{ ---------------- acces aux jetons pour l'analyseur ---------------- }

Function JK0 : LongInt;
Begin
  If JTP < JFCnt Then JK0 := JFK^[JTP] Else JK0 := JT_EOF;
End;

Function JKAt(D : LongInt) : LongInt;
Begin
  If JTP + D < JFCnt Then JKAt := JFK^[JTP + D] Else JKAt := JT_EOF;
End;

Function JV0 : LongInt;
Begin
  If JTP < JFCnt Then JV0 := JFV^[JTP] Else JV0 := 0;
End;

Function JVAt(D : LongInt) : LongInt;
Begin
  If JTP + D < JFCnt Then JVAt := JFV^[JTP + D] Else JVAt := 0;
End;

Function JLn0 : LongInt;
Begin
  If JTP < JFCnt Then JLn0 := JFLn^[JTP]
  Else If JFCnt > 0 Then JLn0 := JFLn^[JFCnt - 1]
  Else JLn0 := 0;
End;

Function JCl0 : LongInt;
Begin
  If JTP < JFCnt Then JCl0 := JFCl^[JTP]
  Else If JFCnt > 0 Then JCl0 := JFCl^[JFCnt - 1]
  Else JCl0 := 0;
End;

Procedure JNext;
Begin
  If JTP < JFCnt Then Inc(JTP);
End;

Function JTokText(K, V : LongInt) : String;
Begin
  Case K Of
    JT_EOF : JTokText := 'la fin du fichier';
    JT_ID : JTokText := '''' + NameOf(V) + '''';
    JT_INT : JTokText := 'le nombre ' + IStr(V);
    JT_REAL : JTokText := 'le nombre ' + SLitStr(V);
    JT_STR : JTokText := 'une cha' + #140 + 'ne';
    JT_BITS : JTokText := 'un litt' + #130 + 'ral de bits';
    JT_DEFSTR : JTokText := 'un texte de DEFINE';
    JT_PLUS : JTokText := '''+''';
    JT_MINUS : JTokText := '''-''';
    JT_STAR : JTokText := '''*''';
    JT_SLASH : JTokText := '''/''';
    JT_POW : JTokText := '''**''';
    JT_EQ : JTokText := '''=''';
    JT_NE : JTokText := '''<>''';
    JT_LT : JTokText := '''<''';
    JT_GT : JTokText := '''>''';
    JT_LE : JTokText := '''<=''';
    JT_GE : JTokText := '''>=''';
    JT_LP : JTokText := '''(''';
    JT_RP : JTokText := ''')''';
    JT_COMMA : JTokText := ''',''';
    JT_SEMI : JTokText := ''';''';
    JT_COLON : JTokText := ''':''';
    JT_DOT : JTokText := '''.''';
    JT_AT : JTokText := '''@''';
    JT_CONVL : JTokText := '''(*''';
    JT_CONVR : JTokText := '''*)''';
    JT_BANG : JTokText := '''!''';
  Else
    If (K >= JK_FIRST) And (K <= JK_LAST) Then JTokText := JKW_NAMES[K]
    Else JTokText := '?';
  End;
End;

Function JFound : String;
Begin
  JFound := JTokText(JK0, JV0);
End;

Procedure JErr(Const Msg : String);
Begin
  ErrorAt(JLn0, JCl0, Msg);
End;

Procedure JExpect(K : LongInt);
Begin
  If JK0 = K Then JNext
  Else JErr(JTokText(K, 0) + ' attendu au lieu de ' + JFound);
End;

Function JAccept(K : LongInt) : Boolean;
Begin
  If JK0 = K Then Begin JNext; JAccept := True; End Else JAccept := False;
End;

{ identificateur dont le nom est S (mot de contexte : ST, GO, EQ...) }
Function JIsWord(Const S : String) : Boolean;
Begin
  JIsWord := (JK0 = JT_ID) And (NameOf(JV0) = S);
End;

Function JIsWordAt(D : LongInt; Const S : String) : Boolean;
Begin
  JIsWordAt := (JKAt(D) = JT_ID) And (NameOf(JVAt(D)) = S);
End;
{ ==================================================================== }
{ Partie J2 - Jovial : arbre syntaxique et analyse (descente recursive)}
{ ==================================================================== }
{ L'analyse produit un arbre (noeuds dans un tableau, listes chainees  }
{ par Nx) : declarations, sous-programmes, instructions et formules.   }
{ Un module est START ... TERM (MIL-STD-1589C : COMPOOL, programme     }
{ principal PROGRAM nom ; ou module de procedures) ; la forme MODULE   }
{ nom ; ... END MODULE des compilateurs JOVIAL86 et JOVCW32 de         }
{ DEV-COOLS est aussi acceptee (corps des IF, WHILE, FOR et procedures }
{ en listes d'instructions fermees par END). Les noms ne sont resolus  }
{ qu'apres l'analyse (partie J3) : une procedure peut etre appelee     }
{ avant sa definition, un GOTO viser une etiquette plus loin.          }
{ ==================================================================== }

Const
  { classes de types (descriptions d'items) }
  JC_NONE = 0; JC_S = 1; JC_U = 2; JC_F = 3; JC_A = 4; JC_B = 5; JC_C = 6;
  JC_STS = 7; JC_P = 8; JC_NAME = 9; JC_TAB = 10;

  { noeuds }
  NK_TYPE = 1;        { V classe, A taille, B fraction, X arrondi, S nom de type, D liste STATUS }
  NK_STSV = 2;        { valeur de STATUS : S nom, V valeur explicite (ou -1) }
  NK_DIM = 3;         { A borne basse (0 : absente), B borne haute }
  NK_PVAL = 4;        { valeur de preset : A formule (0 : omise) }
  NK_PREP = 5;        { repetition : V nombre, A liste }
  NK_PPOS = 6;        { POS(indices) : A liste }
  ND_ITEM = 10;       { S nom, A type, B preset, V attributs }
  ND_TABLE = 11;      { S nom, A dims, B type de l'entree simple, C items, D preset, V attributs }
  ND_TYPE = 12;       { S nom, A type ou ND_TABLE ou ND_BLOCK }
  ND_BLOCK = 13;      { S nom, A declarations, V attributs }
  ND_PROC = 14;       { S nom, A params entree, B params sortie, C type du resultat, D corps, V attributs }
  ND_PROGRAM = 15;    { S nom, D corps }
  ND_LABELS = 16;
  ND_NULL = 17;
  NB_BODY = 20;       { A declarations, B instructions, C sous-programmes }
  NP_PARAM = 21;      { S nom (parametre formel) ; A type (forme DEV-COOLS) }
  NS_ASSIGN = 30;     { A cibles, B formule }
  NS_IF = 31;         { A condition, B alors, C sinon }
  NS_WHILE = 32;      { A condition, B corps }
  NS_FOR = 33;        { A variable, B depart, C pas (BY/STEP), D condition WHILE, E corps, X THEN, V limite TO }
  NS_CASE = 34;       { A selecteur, B branches }
  NS_BRANCH = 35;     { A etiquettes (0 : DEFAULT), B instructions, V FALLTHRU, X DEFAULT }
  NS_GOTO = 36;       { S etiquette }
  NS_LABEL = 37;      { S etiquette }
  NS_EXIT = 38;
  NS_RETURN = 39;     { A formule (extension) }
  NS_STOP = 40;       { A code }
  NS_ABORT = 41;
  NS_CALL = 42;       { A reference (NX_NAME) }
  NS_BLOCK = 43;      { A instructions }
  NS_OUTPUT = 44;     { A formules, V 1 : passe a la ligne }
  NS_INPUT = 45;      { A cibles }
  NS_REPEAT = 46;     { A corps, B condition (DO ... UNTIL) }
  NS_NULL = 47;
  NX_INT = 60;        { V valeur }
  NX_REAL = 61;       { V litteral (texte), R valeur }
  NX_STR = 62;        { V litteral }
  NX_BITS = 63;       { V valeur, A nombre de bits }
  NX_NULL = 64;
  NX_NAME = 65;       { S nom, A arguments, B arguments de sortie, V 1 : parentheses, C pointeur (@) }
  NX_BIN = 66;        { V operateur, A, B }
  NX_UN = 67;         { V operateur, A }
  NX_CONV = 68;       { A type, B formule }
  NX_DOT = 69;        { S table, A NX_NAME (T.X(i), DEV-COOLS) }
  NX_RANGE = 70;      { A, B (etiquettes de CASE lo:hi) }
  NX_STSV = 71;       { S nom : V(nom) }

  { operateurs }
  OP_ADD = 1; OP_SUB = 2; OP_MUL = 3; OP_DIV = 4; OP_MOD = 5; OP_POW = 6;
  OP_EQ = 7; OP_NE = 8; OP_LT = 9; OP_GT = 10; OP_LE = 11; OP_GE = 12;
  OP_AND = 13; OP_OR = 14; OP_XOR = 15; OP_EQV = 16; OP_NOT = 17; OP_NEG = 18; OP_POS = 19;

  { attributs des declarations }
  AT_STATIC = 1; AT_CONST = 2; AT_DEF = 4; AT_REF = 8; AT_REC = 16; AT_PARALLEL = 32;
  AT_DEVFUNC = 64; AT_DEV = 128;

Type
  TJNode = Record
    K, A, B, C, D, E, S, V, X, Nx, Ln, Cl : LongInt;
    R : Double;
  End;
  TJNodeArr = Array[0..$3FFFFF] Of TJNode;
  PJNodeArr = ^TJNodeArr;

Var
  JN : PJNodeArr;
  JNCnt, JNCap : LongInt;
  JGlobDecls, JGlobDeclsT : LongInt;   { declarations de niveau module (tous les modules) }
  JGlobProcs, JGlobProcsT : LongInt;   { sous-programmes de niveau module }
  JMainNode : LongInt;                 { ND_PROGRAM }
  JDev : Boolean;                      { module en cours : dialecte DEV-COOLS }
  JDevMain : LongInt;                  { DEV-COOLS : nom du module (programme principal) }
  JDevLastProc : LongInt;
  JDevSeen : Boolean;                  { au moins un module DEV-COOLS }

Function JNew(K : LongInt) : LongInt;
Begin
  If JNCnt + 1 >= JNCap Then Grow(Pointer(JN), JNCap, JNCnt + 2, SizeOf(TJNode));
  Inc(JNCnt);
  FillChar(JN^[JNCnt], SizeOf(TJNode), 0);
  JN^[JNCnt].K := K;
  JN^[JNCnt].Ln := JLn0;
  JN^[JNCnt].Cl := JCl0;
  JNew := JNCnt;
End;

{ ajoute N a la liste (Head, Tail) }
Procedure JAppend(Var Head, Tail : LongInt; N : LongInt);
Var L : LongInt;
Begin
  If N = 0 Then Exit;
  If Head = 0 Then Head := N Else JN^[Tail].Nx := N;
  L := N;
  While JN^[L].Nx <> 0 Do L := JN^[L].Nx;
  Tail := L;
End;

Function JListLen(H : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While H <> 0 Do Begin Inc(N); H := JN^[H].Nx; End;
  JListLen := N;
End;

Procedure JNErr(N : LongInt; Const Msg : String);
Begin
  If N > 0 Then ErrorAt(JN^[N].Ln, JN^[N].Cl, Msg) Else ErrorNoPos(Msg);
End;

Procedure JNWarn(N : LongInt; Const Msg : String);
Begin
  If N > 0 Then WarnAt(JN^[N].Ln, JN^[N].Cl, Msg);
End;

Procedure JSkipTo(K : LongInt);
Begin
  While Not (JK0 In [K, JT_EOF, JK_TERM]) Do JNext;
  If JK0 = K Then JNext;
End;

{ ---------------- formules ---------------- }

Function JExpr : LongInt; Forward;
Function JTypeDesc(Var Ok : Boolean) : LongInt; Forward;

Function JBin(Op, A, B, Ln, Cl : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := JNew(NX_BIN);
  JN^[N].V := Op; JN^[N].A := A; JN^[N].B := B;
  JN^[N].Ln := Ln; JN^[N].Cl := Cl;
  JBin := N;
End;

{ arguments ( f, f : s, s ) ; Outs : arguments de sortie }
Procedure JArgs(Var Ins, Outs : LongInt);
Var T1, T2, E : LongInt;
Begin
  Ins := 0; Outs := 0; T1 := 0; T2 := 0;
  JExpect(JT_LP);
  If JK0 <> JT_RP Then
  Begin
    If JK0 <> JT_COLON Then
      Repeat
        E := JExpr;
        JAppend(Ins, T1, E);
      Until Not JAccept(JT_COMMA);
    If JAccept(JT_COLON) Then
      Repeat
        E := JExpr;
        JAppend(Outs, T2, E);
      Until Not JAccept(JT_COMMA);
  End;
  JExpect(JT_RP);
End;

Function JPrimary : LongInt;
Var N, Ln, Cl, T, Ins, Outs : LongInt; Ok : Boolean;
Begin
  Ln := JLn0; Cl := JCl0;
  N := 0;
  Case JK0 Of
    JT_INT : Begin N := JNew(NX_INT); JN^[N].V := JV0; JNext; End;
    JT_REAL : Begin N := JNew(NX_REAL); JN^[N].V := JV0; JN^[N].R := JFR^[JTP]; JNext; End;
    JT_STR : Begin N := JNew(NX_STR); JN^[N].V := JV0; JNext; End;
    JT_BITS : Begin N := JNew(NX_BITS); JN^[N].V := JV0; JN^[N].A := JFX^[JTP]; JNext; End;
    JK_TRUE : Begin N := JNew(NX_BITS); JN^[N].V := 1; JN^[N].A := 1; JNext; End;
    JK_FALSE : Begin N := JNew(NX_BITS); JN^[N].V := 0; JN^[N].A := 1; JNext; End;
    JK_NULL : Begin N := JNew(NX_NULL); JNext; End;
    JT_LP :
      Begin
        JNext;
        N := JExpr;
        JExpect(JT_RP);
      End;
    JT_CONVL :
      Begin
        JNext;
        N := JNew(NX_CONV);
        JN^[N].A := JTypeDesc(Ok);
        If Not Ok Then JErr('type attendu dans (* ... *)');
        JExpect(JT_CONVR);
        JExpect(JT_LP);
        JN^[N].B := JExpr;
        JExpect(JT_RP);
      End;
    JT_ID :
      Begin
        T := JV0;
        JNext;
        If (JK0 = JT_DOT) And (JKAt(1) = JT_ID) Then
        Begin
          { T.X(i) : item X de la table T (DEV-COOLS) }
          JNext;
          N := JNew(NX_DOT);
          JN^[N].S := T;
          JN^[N].Ln := Ln; JN^[N].Cl := Cl;
          JN^[N].A := JPrimary;
          JPrimary := N;
          Exit;
        End;
        N := JNew(NX_NAME);
        JN^[N].S := T;
        JN^[N].Ln := Ln; JN^[N].Cl := Cl;
        If JK0 = JT_LP Then
        Begin
          JArgs(Ins, Outs);
          JN^[N].A := Ins; JN^[N].B := Outs; JN^[N].V := 1;
        End;
        If JAccept(JT_AT) Then JN^[N].C := JPrimary;
      End;
  Else
    JErr('formule attendue au lieu de ' + JFound);
    If Not (JK0 In [JT_SEMI, JT_RP, JT_EOF, JK_END, JK_TERM]) Then JNext;
    N := JNew(NX_INT);
  End;
  JN^[N].Ln := Ln; JN^[N].Cl := Cl;
  JPrimary := N;
End;

Function JPowExpr : LongInt;
Var A, Ln, Cl : LongInt;
Begin
  A := JPrimary;
  While JK0 = JT_POW Do
  Begin
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(OP_POW, A, JPrimary, Ln, Cl);
  End;
  JPowExpr := A;
End;

Function JUnary : LongInt;
Var N, Ln, Cl : LongInt;
Begin
  Ln := JLn0; Cl := JCl0;
  If (JK0 = JT_MINUS) Or (JK0 = JT_PLUS) Then
  Begin
    N := JNew(NX_UN);
    If JK0 = JT_MINUS Then JN^[N].V := OP_NEG Else JN^[N].V := OP_POS;
    JNext;
    JN^[N].A := JUnary;
    JUnary := N;
  End
  Else JUnary := JPowExpr;
End;

Function JMulExpr : LongInt;
Var A, Op, Ln, Cl : LongInt;
Begin
  A := JUnary;
  Repeat
    Op := 0;
    If JK0 = JT_STAR Then Op := OP_MUL
    Else If JK0 = JT_SLASH Then Op := OP_DIV
    Else If JK0 = JK_MOD Then Op := OP_MOD;
    If Op = 0 Then Break;
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(Op, A, JUnary, Ln, Cl);
  Until False;
  JMulExpr := A;
End;

Function JAddExpr : LongInt;
Var A, Op, Ln, Cl : LongInt;
Begin
  A := JMulExpr;
  Repeat
    Op := 0;
    If JK0 = JT_PLUS Then Op := OP_ADD
    Else If JK0 = JT_MINUS Then Op := OP_SUB;
    If Op = 0 Then Break;
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(Op, A, JMulExpr, Ln, Cl);
  Until False;
  JAddExpr := A;
End;

{ operateur de relation (aussi EQ NQ LS LQ GR GQ et NEQ LSS LEQ GTR GEQ) }
Function JRelOp : LongInt;
Var S : String;
Begin
  JRelOp := 0;
  Case JK0 Of
    JT_EQ : JRelOp := OP_EQ;
    JT_NE : JRelOp := OP_NE;
    JT_LT : JRelOp := OP_LT;
    JT_GT : JRelOp := OP_GT;
    JT_LE : JRelOp := OP_LE;
    JT_GE : JRelOp := OP_GE;
    JT_ID :
      Begin
        S := NameOf(JV0);
        If S = 'EQ' Then JRelOp := OP_EQ
        Else If (S = 'NQ') Or (S = 'NEQ') Or (S = 'NE') Then JRelOp := OP_NE
        Else If (S = 'LS') Or (S = 'LSS') Or (S = 'LT') Then JRelOp := OP_LT
        Else If (S = 'LQ') Or (S = 'LEQ') Or (S = 'LE') Then JRelOp := OP_LE
        Else If (S = 'GR') Or (S = 'GTR') Or (S = 'GT') Then JRelOp := OP_GT
        Else If (S = 'GQ') Or (S = 'GEQ') Or (S = 'GE') Then JRelOp := OP_GE;
      End;
  End;
End;

Function JRelExpr : LongInt;
Var A, Op, Ln, Cl : LongInt;
Begin
  A := JAddExpr;
  Repeat
    Op := JRelOp;
    If Op = 0 Then Break;
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(Op, A, JAddExpr, Ln, Cl);
  Until False;
  JRelExpr := A;
End;

Function JNotExpr : LongInt;
Var N : LongInt;
Begin
  If JK0 = JK_NOT Then
  Begin
    N := JNew(NX_UN);
    JN^[N].V := OP_NOT;
    JNext;
    JN^[N].A := JNotExpr;
    JNotExpr := N;
  End
  Else JNotExpr := JRelExpr;
End;

Function JAndExpr : LongInt;
Var A, Ln, Cl : LongInt;
Begin
  A := JNotExpr;
  While JK0 = JK_AND Do
  Begin
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(OP_AND, A, JNotExpr, Ln, Cl);
  End;
  JAndExpr := A;
End;

Function JOrExpr : LongInt;
Var A, Op, Ln, Cl : LongInt;
Begin
  A := JAndExpr;
  Repeat
    Op := 0;
    If JK0 = JK_OR Then Op := OP_OR
    Else If JK0 = JK_XOR Then Op := OP_XOR;
    If Op = 0 Then Break;
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(Op, A, JAndExpr, Ln, Cl);
  Until False;
  JOrExpr := A;
End;

Function JExpr : LongInt;
Var A, Ln, Cl : LongInt;
Begin
  A := JOrExpr;
  While JK0 = JK_EQV Do
  Begin
    Ln := JLn0; Cl := JCl0;
    JNext;
    A := JBin(OP_EQV, A, JOrExpr, Ln, Cl);
  End;
  JExpr := A;
End;

{ ---------------- descriptions de types ---------------- }

{ entier facultatif (taille) ; -1 si absent }
Function JOptInt : LongInt;
Begin
  If JK0 = JT_INT Then Begin JOptInt := JV0; JNext; End
  Else JOptInt := -1;
End;

{ ,R ,T ,Z (arrondi ou troncature) apres la lettre du type }
Function JRoundSpec : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If (JK0 = JT_COMMA) And (JKAt(1) = JT_ID) And ((NameOf(JVAt(1)) = 'R') Or (NameOf(JVAt(1)) = 'T') Or (NameOf(JVAt(1)) = 'Z')) Then
  Begin
    If NameOf(JVAt(1)) = 'R' Then R := 1;
    JNext; JNext;
  End;
  JRoundSpec := R;
End;

{ liste STATUS : ( [n] V(nom), ... ) }
Function JStatusList(DevStyle : Boolean) : LongInt;
Var H, T, N, V : LongInt;
Begin
  H := 0; T := 0;
  JExpect(JT_LP);
  Repeat
    V := -1;
    If JK0 = JT_INT Then Begin V := JV0; JNext; End;
    N := JNew(NK_STSV);
    JN^[N].V := V;
    If (JK0 = JT_ID) And (NameOf(JV0) = 'V') And (JKAt(1) = JT_LP) Then
    Begin
      JNext; JNext;
      If (JK0 = JT_ID) Or ((JK0 >= JK_FIRST) And (JK0 <= JK_LAST)) Then Begin JN^[N].S := JV0; JNext; End
      Else JErr('nom attendu dans V(...)');
      JExpect(JT_RP);
    End
    Else If JK0 = JT_ID Then
    Begin
      { forme sans V( ) (DEV-COOLS : S 8 (ROUGE, VERT, BLEU)) }
      JN^[N].S := JV0;
      JNext;
    End
    Else
    Begin
      JErr('valeur de STATUS V(nom) attendue au lieu de ' + JFound);
      JNext;
    End;
    JAppend(H, T, N);
  Until Not JAccept(JT_COMMA);
  JExpect(JT_RP);
  JStatusList := H;
End;

{ description de type d'item ; Ok faux si le jeton courant n'en commence pas une }
Function JTypeDesc(Var Ok : Boolean) : LongInt;
Var N : LongInt; S : String;
Begin
  Ok := True;
  N := JNew(NK_TYPE);
  JN^[N].A := -1;
  JTypeDesc := N;
  If JK0 = JK_STATUS Then
  Begin
    JNext;
    JN^[N].V := JC_STS;
    JN^[N].A := JOptInt;
    JN^[N].D := JStatusList(False);
    Exit;
  End;
  If JK0 <> JT_ID Then Begin Ok := False; Exit; End;
  S := NameOf(JV0);
  If (S = 'S') Or (S = 'U') Or (S = 'I') Then
  Begin
    JNext;
    If S = 'U' Then JN^[N].V := JC_U Else JN^[N].V := JC_S;
    JN^[N].X := JRoundSpec;
    JN^[N].A := JOptInt;
    { DEV-COOLS : I 16 = entier de 16 bits, signe compris (S 15) }
    If (S = 'I') And (JN^[N].A > 1) Then JN^[N].A := JN^[N].A - 1;
    { DEV-COOLS : S n (A, B, C) = STATUS }
    If (S = 'S') And (JK0 = JT_LP) Then
    Begin
      JN^[N].V := JC_STS;
      JN^[N].X := 1;   { noms prefixes par celui de l'item }
      JN^[N].D := JStatusList(True);
    End;
  End
  Else If S = 'F' Then
  Begin
    JNext;
    JN^[N].V := JC_F;
    JN^[N].X := JRoundSpec;
    JN^[N].A := JOptInt;
  End
  Else If S = 'A' Then
  Begin
    JNext;
    JN^[N].V := JC_A;
    JN^[N].X := JRoundSpec;
    JN^[N].A := JOptInt;
    If (JK0 = JT_COMMA) And ((JKAt(1) = JT_INT) Or ((JKAt(1) = JT_MINUS) And (JKAt(2) = JT_INT))) Then
    Begin
      JNext;
      If JAccept(JT_MINUS) Then Begin JN^[N].B := -JV0; JNext; End
      Else JN^[N].B := JOptInt;
    End;
  End
  Else If S = 'B' Then
  Begin
    JNext;
    JN^[N].V := JC_B;
    JN^[N].A := JOptInt;
  End
  Else If S = 'C' Then
  Begin
    JNext;
    JN^[N].V := JC_C;
    JN^[N].A := JOptInt;
  End
  Else If S = 'P' Then
  Begin
    JNext;
    JN^[N].V := JC_P;
    If (JK0 = JT_ID) Then Begin JN^[N].S := JV0; JNext; End;
  End
  Else
  Begin
    { nom de type (TYPE nom ...) }
    JN^[N].V := JC_NAME;
    JN^[N].S := JV0;
    JNext;
  End;
End;

{ valeurs initiales : = v, n(v, v), POS(i): v, , }
Function JPresetList : LongInt;
Var H, T, N, Ins, Outs : LongInt;
Begin
  H := 0; T := 0;
  Repeat
    If (JK0 = JT_INT) And (JKAt(1) = JT_LP) Then
    Begin
      N := JNew(NK_PREP);
      JN^[N].V := JV0;
      JNext; JNext;
      JN^[N].A := JPresetList;
      JExpect(JT_RP);
    End
    Else If (JK0 = JT_ID) And (NameOf(JV0) = 'POS') And (JKAt(1) = JT_LP) Then
    Begin
      N := JNew(NK_PPOS);
      JNext;
      JArgs(Ins, Outs);
      JN^[N].A := Ins;
      JExpect(JT_COLON);
      JAppend(H, T, N);
      N := JNew(NK_PVAL);
      JN^[N].A := JExpr;
    End
    Else If (JK0 = JT_COMMA) Or (JK0 = JT_SEMI) Or (JK0 = JT_RP) Then
    Begin
      N := JNew(NK_PVAL);
      JN^[N].A := 0;
    End
    Else
    Begin
      N := JNew(NK_PVAL);
      JN^[N].A := JExpr;
    End;
    JAppend(H, T, N);
  Until Not JAccept(JT_COMMA);
  JPresetList := H;
End;

{ dimensions ( [lo :] hi , ... ) }
Function JDims : LongInt;
Var H, T, N, E : LongInt;
Begin
  H := 0; T := 0;
  JExpect(JT_LP);
  Repeat
    N := JNew(NK_DIM);
    If JK0 = JT_STAR Then
    Begin
      JErr('dimension * (table de taille non fix' + #130 + 'e) non prise en charge');
      JNext;
    End
    Else
    Begin
      E := JExpr;
      If JAccept(JT_COLON) Then Begin JN^[N].A := E; JN^[N].B := JExpr; End
      Else JN^[N].B := E;
    End;
    JAppend(H, T, N);
  Until Not JAccept(JT_COMMA);
  JExpect(JT_RP);
  JDims := H;
End;

Function JDecl : LongInt; Forward;
Function JProcDef(Attr : LongInt) : LongInt; Forward;

{ lettres de structure et d'empaquetage ignorees : PARALLEL, T n, W n, N, M, D }
Procedure JSkipPacking;
Var S : String;
Begin
  Repeat
    If JK0 = JK_PARALLEL Then Begin JNext; Continue; End;
    If JK0 = JT_ID Then
    Begin
      S := NameOf(JV0);
      If ((S = 'T') Or (S = 'W')) And (JKAt(1) = JT_INT) Then Begin JNext; JNext; Continue; End;
      If ((S = 'N') Or (S = 'M') Or (S = 'D')) And (JKAt(1) = JT_ID) Then Begin JNext; Continue; End;
    End;
    Break;
  Until False;
End;

{ POS(octet, bit) d'un item de table : ignore }
Procedure JSkipPos;
Var Ins, Outs : LongInt;
Begin
  If (JK0 = JT_ID) And (NameOf(JV0) = 'POS') And (JKAt(1) = JT_LP) Then
  Begin
    JNext;
    JArgs(Ins, Outs);
  End;
End;

{ ITEM nom [STATIC] type [= preset] ; }
Function JItemDecl(Attr : LongInt) : LongInt;
Var N : LongInt; Ok : Boolean;
Begin
  N := JNew(ND_ITEM);
  JN^[N].V := Attr;
  JNext;   { ITEM }
  If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End
  Else JErr('nom de l''item attendu au lieu de ' + JFound);
  If JAccept(JK_STATIC) Then JN^[N].V := JN^[N].V Or AT_STATIC;
  JSkipPacking;
  JN^[N].A := JTypeDesc(Ok);
  If Not Ok Then JErr('type de l''item attendu (S, U, F, A, B, C, P, STATUS ou nom de type) au lieu de ' + JFound);
  JSkipPos;
  If JAccept(JT_EQ) Then JN^[N].B := JPresetList;
  JSkipPos;
  JExpect(JT_SEMI);
  JItemDecl := N;
End;

{ TABLE nom [STATIC] [(dims)] [type | nom de type] [= preset] ; [entree] }
Function JTableDecl(Attr : LongInt) : LongInt;
Var N, H, T, D, Ty : LongInt; Ok, HasType : Boolean;
Begin
  N := JNew(ND_TABLE);
  JN^[N].V := Attr;
  If JDev Then JN^[N].V := JN^[N].V Or AT_DEV;
  JNext;   { TABLE }
  If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End
  Else If (Attr And AT_DEVFUNC) = 0 Then JErr('nom de la table attendu au lieu de ' + JFound);
  If JAccept(JK_STATIC) Then JN^[N].V := JN^[N].V Or AT_STATIC;
  If JK0 = JT_LP Then JN^[N].A := JDims;
  JSkipPacking;
  HasType := False;
  If JK0 = JK_LIKE Then
  Begin
    JNext;
    Ty := JNew(NK_TYPE);
    JN^[Ty].V := JC_NAME;
    If JK0 = JT_ID Then Begin JN^[Ty].S := JV0; JNext; End;
    JN^[N].B := Ty;
    JN^[N].X := 1;
    HasType := True;
  End
  Else If (JK0 = JT_ID) Or (JK0 = JK_STATUS) Then
  Begin
    JN^[N].B := JTypeDesc(Ok);
    HasType := True;
  End;
  JSkipPos;
  If JAccept(JT_EQ) Then JN^[N].D := JPresetList;
  JExpect(JT_SEMI);
  If Not HasType Or (JN^[N].X = 1) Then
  Begin
    { entree : BEGIN items END ou un seul ITEM }
    If (Not HasType) Then
    Begin
      H := 0; T := 0;
      If JAccept(JK_BEGIN) Then
      Begin
        While Not (JK0 In [JK_END, JT_EOF, JK_TERM]) Do
        Begin
          If JK0 = JK_ITEM Then JAppend(H, T, JItemDecl(0))
          Else If JK0 = JT_SEMI Then JNext
          Else
          Begin
            JErr('ITEM attendu dans l''entr' + #130 + 'e de la table au lieu de ' + JFound);
            JSkipTo(JT_SEMI);
          End;
        End;
        JExpect(JK_END);
        JAccept(JT_SEMI);
      End
      Else If JK0 = JK_ITEM Then JAppend(H, T, JItemDecl(0))
      Else JErr('entr' + #130 + 'e de la table attendue (BEGIN ITEM ... END ou ITEM)');
      JN^[N].C := H;
    End;
  End;
  JTableDecl := N;
End;

{ BLOCK nom [STATIC] ; BEGIN declarations END }
Function JBlockDecl(Attr : LongInt) : LongInt;
Var N, H, T : LongInt;
Begin
  N := JNew(ND_BLOCK);
  JN^[N].V := Attr;
  JNext;
  If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End;
  JAccept(JK_STATIC);
  JAccept(JT_SEMI);
  H := 0; T := 0;
  If JAccept(JK_BEGIN) Then
  Begin
    While Not (JK0 In [JK_END, JT_EOF, JK_TERM]) Do
      JAppend(H, T, JDecl);
    JExpect(JK_END);
    JAccept(JT_SEMI);
  End
  Else JAppend(H, T, JDecl);
  JN^[N].A := H;
  JBlockDecl := N;
End;

{ TYPE nom description ; }
Function JTypeDecl : LongInt;
Var N, Name : LongInt; Ok : Boolean;
Begin
  N := JNew(ND_TYPE);
  JNext;
  Name := 0;
  If JK0 = JT_ID Then Begin Name := JV0; JNext; End
  Else JErr('nom du type attendu');
  JN^[N].S := Name;
  If JK0 = JK_TABLE Then
  Begin
    { TYPE nom TABLE [(dims)] ... : la table n'a pas de nom propre }
    JN^[N].A := JTableDecl(AT_DEVFUNC);
    JN^[JN^[N].A].S := Name;
  End
  Else If JK0 = JK_BLOCK Then
  Begin
    JN^[N].A := JBlockDecl(0);
  End
  Else
  Begin
    JN^[N].A := JTypeDesc(Ok);
    If Not Ok Then JErr('description de type attendue');
    JExpect(JT_SEMI);
  End;
  JTypeDecl := N;
End;

{ une declaration (ou 0 si le jeton n'en commence pas une) }
Function JDecl : LongInt;
Var Attr, N : LongInt;
Begin
  JDecl := 0;
  Attr := 0;
  If JK0 = JK_DEF Then Begin Attr := AT_DEF; JNext; End
  Else If JK0 = JK_REF Then Begin Attr := AT_REF; JNext; End;
  If JK0 = JK_CONSTANT Then
  Begin
    Attr := Attr Or AT_CONST;
    JNext;
    If JK0 <> JK_ITEM Then JErr('CONSTANT ITEM attendu');
  End;
  Case JK0 Of
    JK_ITEM : JDecl := JItemDecl(Attr);
    JK_TABLE : JDecl := JTableDecl(Attr);
    JK_BLOCK : JDecl := JBlockDecl(Attr);
    JK_TYPE : JDecl := JTypeDecl;
    JK_PROC, JK_PROCEDURE, JK_FUNCTION : JDecl := JProcDef(Attr);
    JK_LABEL :
      Begin
        JSkipTo(JT_SEMI);
        JDecl := JNew(ND_NULL);
      End;
    JK_OVERLAY :
      Begin
        JErr('OVERLAY non pris en charge');
        JSkipTo(JT_SEMI);
        JDecl := JNew(ND_NULL);
      End;
    JT_SEMI :
      Begin
        JNext;
        JDecl := JNew(ND_NULL);
      End;
  Else
    If Attr <> 0 Then
    Begin
      JErr('d' + #130 + 'claration attendue apr' + #138 + 's DEF ou REF au lieu de ' + JFound);
      JSkipTo(JT_SEMI);
      JDecl := JNew(ND_NULL);
    End;
  End;
End;

Function JIsDeclStart : Boolean;
Begin
  JIsDeclStart := JK0 In [JK_ITEM, JK_TABLE, JK_BLOCK, JK_TYPE, JK_CONSTANT, JK_LABEL, JK_OVERLAY, JK_DEF, JK_REF];
End;

{ ---------------- instructions ---------------- }

Function JStmt : LongInt; Forward;

{ liste d'instructions jusqu'a END, ELSE ou UNTIL (DEV-COOLS) }
Function JStmtList : LongInt;
Var H, T, Last : LongInt;
Begin
  H := 0; T := 0;
  While Not (JK0 In [JK_END, JK_ELSE, JK_UNTIL, JT_EOF, JK_TERM]) Do
  Begin
    Last := JTP;
    JAppend(H, T, JStmt);
    If JTP = Last Then JNext;
  End;
  JStmtList := H;
End;

Function JBlockOf(L : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := JNew(NS_BLOCK);
  JN^[N].A := L;
  JBlockOf := N;
End;

{ IF c ; s [ELSE s]   (ou IF c THEN ...) }
Function JIfStmt : LongInt;
Var N : LongInt;
Begin
  N := JNew(NS_IF);
  JNext;
  JN^[N].A := JExpr;
  If JDev Then
  Begin
    If Not JAccept(JK_THEN) Then JExpect(JT_SEMI);
    JN^[N].B := JBlockOf(JStmtList);
    If JAccept(JK_ELSE) Then
    Begin
      If JK0 = JK_IF Then JN^[N].C := JIfStmt
      Else
      Begin
        JN^[N].C := JBlockOf(JStmtList);
        JExpect(JK_END);
        JAccept(JT_SEMI);
      End;
    End
    Else
    Begin
      JExpect(JK_END);
      JAccept(JT_SEMI);
    End;
  End
  Else
  Begin
    If Not JAccept(JT_SEMI) Then
      If Not JAccept(JK_THEN) Then JErr(''';'' attendu apr' + #138 + 's la condition du IF au lieu de ' + JFound);
    JN^[N].B := JStmt;
    If JAccept(JK_ELSE) Then JN^[N].C := JStmt;
  End;
  JIfStmt := N;
End;

Function JWhileStmt : LongInt;
Var N : LongInt;
Begin
  N := JNew(NS_WHILE);
  JNext;
  JN^[N].A := JExpr;
  If JAccept(JK_DO) And JDev Then
  Begin
    JN^[N].B := JBlockOf(JStmtList);
    JExpect(JK_END);
    JAccept(JT_SEMI);
  End
  Else
  Begin
    If JK0 = JT_SEMI Then JNext;
    JN^[N].B := JStmt;
  End;
  JWhileStmt := N;
End;

{ FOR v : a [BY b | THEN e] [WHILE c] ; s   et formes J3/DEV-COOLS :
  FOR v = a [STEP b] (TO lim | UNTIL lim | ST c) DO s }
Function JForStmt : LongInt;
Var N, V : LongInt; Done : Boolean;
Begin
  N := JNew(NS_FOR);
  JNext;
  V := JNew(NX_NAME);
  If JK0 = JT_ID Then Begin JN^[V].S := JV0; JNext; End
  Else JErr('variable de contr' + #147 + 'le attendue au lieu de ' + JFound);
  JN^[N].A := V;
  If Not JAccept(JT_COLON) Then JExpect(JT_EQ);
  JN^[N].B := JExpr;
  Done := False;
  Repeat
    If (JK0 = JK_BY) Or (JK0 = JK_STEP) Then Begin JNext; JN^[N].C := JExpr; End
    Else If JK0 = JK_THEN Then Begin JNext; JN^[N].X := JExpr; End
    Else If JK0 = JK_WHILE Then Begin JNext; JN^[N].D := JExpr; End
    Else If JIsWord('ST') Then Begin JNext; JN^[N].D := JExpr; End
    Else If (JK0 = JK_TO) Or (JK0 = JK_UNTIL) Then Begin JNext; JN^[N].V := JExpr; End
    Else Done := True;
  Until Done;
  If JAccept(JK_DO) Then
  Begin
    If JDev Then
    Begin
      JN^[N].E := JBlockOf(JStmtList);
      JExpect(JK_END);
      JAccept(JT_SEMI);
    End
    Else JN^[N].E := JStmt;
  End
  Else
  Begin
    JExpect(JT_SEMI);
    JN^[N].E := JStmt;
  End;
  JForStmt := N;
End;

{ CASE sel ; BEGIN (a, b:c): s [FALLTHRU] ... (DEFAULT): s END }
Function JCaseStmt : LongInt;
Var N, Br, H, T, LH, LT, E, R, SH, ST : LongInt;
Begin
  N := JNew(NS_CASE);
  JNext;
  JN^[N].A := JExpr;
  If Not JAccept(JT_SEMI) Then
    If JIsWord('OF') Then JNext;
  JExpect(JK_BEGIN);
  H := 0; T := 0;
  While Not (JK0 In [JK_END, JT_EOF, JK_TERM]) Do
  Begin
    Br := JNew(NS_BRANCH);
    LH := 0; LT := 0;
    If JK0 = JK_DEFAULT Then
    Begin
      { DEFAULT: (forme sans parentheses) }
      JNext;
      JN^[Br].X := 1;
      JExpect(JT_COLON);
    End
    Else
    Begin
      JExpect(JT_LP);
      Repeat
        If JK0 = JK_DEFAULT Then Begin JNext; JN^[Br].X := 1; End
        Else
        Begin
          E := JExpr;
          If JAccept(JT_COLON) Then
          Begin
            R := JNew(NX_RANGE);
            JN^[R].A := E;
            JN^[R].B := JExpr;
            E := R;
          End;
          JAppend(LH, LT, E);
        End;
      Until Not JAccept(JT_COMMA);
      JExpect(JT_RP);
      JExpect(JT_COLON);
    End;
    JN^[Br].A := LH;
    { instruction(s) de la branche }
    SH := 0; ST := 0;
    JAppend(SH, ST, JStmt);
    While JDev And Not (JK0 In [JK_END, JT_LP, JK_DEFAULT, JK_FALLTHRU, JT_EOF, JK_TERM]) Do
      JAppend(SH, ST, JStmt);
    If JAccept(JK_FALLTHRU) Then
    Begin
      JN^[Br].V := 1;
      JAccept(JT_SEMI);
    End;
    JN^[Br].B := JBlockOf(SH);
    JAppend(H, T, Br);
  End;
  JExpect(JK_END);
  If JDev Then JAccept(JT_SEMI);
  JN^[N].B := H;
  JCaseStmt := N;
End;

{ OUTPUT f, f ; OUTPUT (f, f) ; INPUT v, v ; }
Function JIoStmt(K : LongInt) : LongInt;
Var N, H, T, E : LongInt; Paren : Boolean;
Begin
  N := JNew(K);
  If JK0 = JK_OUTPUT Then JN^[N].V := 1;
  JNext;
  H := 0; T := 0;
  Paren := False;
  If JK0 = JT_LP Then
  Begin
    { (liste) : seulement si la parenthese entoure toute la liste }
    Paren := True;
    JNext;
  End;
  If Not (JK0 In [JT_SEMI, JT_RP]) Then
    Repeat
      E := JExpr;
      JAppend(H, T, E);
    Until Not JAccept(JT_COMMA);
  If Paren Then
  Begin
    JExpect(JT_RP);
    { OUTPUT (A) + B ; : la parenthese faisait partie de la formule }
    If Not (JK0 In [JT_SEMI, JK_END, JK_ELSE]) Then
    Begin
      JErr('OUTPUT : '';'' attendu au lieu de ' + JFound);
      JSkipTo(JT_SEMI);
      JN^[N].A := H;
      JIoStmt := N;
      Exit;
    End;
  End;
  JExpect(JT_SEMI);
  JN^[N].A := H;
  JIoStmt := N;
End;

Function JStmt : LongInt;
Var N, H, T, E, Targ, TT, L : LongInt;
Begin
  H := 0; T := 0;
  { etiquettes nom : }
  While (JK0 = JT_ID) And (JKAt(1) = JT_COLON) Do
  Begin
    N := JNew(NS_LABEL);
    JN^[N].S := JV0;
    JNext; JNext;
    JAppend(H, T, N);
  End;
  N := 0;
  Case JK0 Of
    JK_BEGIN :
      Begin
        N := JNew(NS_BLOCK);
        JNext;
        L := 0; TT := 0;
        While Not (JK0 In [JK_END, JT_EOF, JK_TERM]) Do
        Begin
          E := JTP;
          JAppend(L, TT, JStmt);
          If E = JTP Then JNext;
        End;
        JN^[N].A := L;
        JExpect(JK_END);
        If JDev Then JAccept(JT_SEMI);
      End;
    JK_IF : N := JIfStmt;
    JK_WHILE : N := JWhileStmt;
    JK_FOR : N := JForStmt;
    JK_CASE : N := JCaseStmt;
    JK_DO :
      Begin
        { DO instructions UNTIL c ; (DEV-COOLS) }
        N := JNew(NS_REPEAT);
        JNext;
        JN^[N].A := JBlockOf(JStmtList);
        JExpect(JK_UNTIL);
        JN^[N].B := JExpr;
        JExpect(JT_SEMI);
      End;
    JK_GOTO :
      Begin
        N := JNew(NS_GOTO);
        JNext;
        If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End
        Else JErr('nom d''' + #130 + 'tiquette attendu');
        JExpect(JT_SEMI);
      End;
    JK_EXIT : Begin N := JNew(NS_EXIT); JNext; JExpect(JT_SEMI); End;
    JK_ABORT : Begin N := JNew(NS_ABORT); JNext; JExpect(JT_SEMI); End;
    JK_RETURN :
      Begin
        N := JNew(NS_RETURN);
        JNext;
        If JK0 <> JT_SEMI Then JN^[N].A := JExpr;
        JExpect(JT_SEMI);
      End;
    JK_STOP :
      Begin
        N := JNew(NS_STOP);
        JNext;
        If JK0 <> JT_SEMI Then JN^[N].A := JExpr;
        JExpect(JT_SEMI);
      End;
    JK_CALL :
      Begin
        N := JNew(NS_CALL);
        JNext;
        If JK0 = JT_ID Then JN^[N].A := JPrimary
        Else JErr('nom de proc' + #130 + 'dure attendu apr' + #138 + 's CALL');
        JExpect(JT_SEMI);
      End;
    JK_OUTPUT, JK_PRINT : N := JIoStmt(NS_OUTPUT);
    JK_INPUT : N := JIoStmt(NS_INPUT);
    JT_SEMI : Begin N := JNew(NS_NULL); JNext; End;
    JT_ID :
      Begin
        If JIsWord('GO') And (JKAt(1) = JK_TO) Then
        Begin
          N := JNew(NS_GOTO);
          JNext; JNext;
          If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End;
          JExpect(JT_SEMI);
        End
        Else
        Begin
          E := JPrimary;
          If (JK0 = JT_EQ) Or (JK0 = JT_COMMA) Then
          Begin
            N := JNew(NS_ASSIGN);
            JN^[N].Ln := JN^[E].Ln; JN^[N].Cl := JN^[E].Cl;
            Targ := E; TT := E;
            While JAccept(JT_COMMA) Do JAppend(Targ, TT, JPrimary);
            JExpect(JT_EQ);
            JN^[N].A := Targ;
            JN^[N].B := JExpr;
            JExpect(JT_SEMI);
          End
          Else
          Begin
            N := JNew(NS_CALL);
            JN^[N].Ln := JN^[E].Ln; JN^[N].Cl := JN^[E].Cl;
            JN^[N].A := E;
            JExpect(JT_SEMI);
          End;
        End;
      End;
  Else
    If H = 0 Then
    Begin
      JErr('instruction attendue au lieu de ' + JFound);
      JSkipTo(JT_SEMI);
    End;
  End;
  If N <> 0 Then JAppend(H, T, N)
  Else If H <> 0 Then JAppend(H, T, JNew(NS_NULL));
  JStmt := H;
End;

{ ---------------- sous-programmes ---------------- }

{ corps : instruction, ou BEGIN declarations instructions sous-programmes
  etiquettes END ; des declarations peuvent preceder BEGIN }
Function JBody : LongInt;
Var B, DH, DT, SH, ST, PH, PT, D, E : LongInt;
Begin
  B := JNew(NB_BODY);
  DH := 0; DT := 0; SH := 0; ST := 0; PH := 0; PT := 0;
  While JIsDeclStart Do JAppend(DH, DT, JDecl);
  If JDev Then
  Begin
    { PROCEDURE nom ; [BEGIN] instructions END ; }
    If JK0 = JK_BEGIN Then
    Begin
      JNext;
      While JIsDeclStart Do JAppend(DH, DT, JDecl);
      SH := JStmtList;
      JExpect(JK_END);
      JAccept(JT_SEMI);
      { END ; final de la procedure (facultatif apres BEGIN ... END) }
      If (JK0 = JK_END) And (JKAt(1) = JT_SEMI) Then Begin JNext; JNext; End;
    End
    Else
    Begin
      While JIsDeclStart Do JAppend(DH, DT, JDecl);
      SH := JStmtList;
      JExpect(JK_END);
      JAccept(JT_SEMI);
    End;
  End
  Else If JAccept(JK_BEGIN) Then
  Begin
    While Not (JK0 In [JK_END, JT_EOF, JK_TERM]) Do
    Begin
      E := JTP;
      If JIsDeclStart And Not (JK0 = JK_DEF) Then JAppend(DH, DT, JDecl)
      Else If (JK0 = JK_PROC) Or ((JK0 In [JK_DEF, JK_REF]) And (JKAt(1) = JK_PROC)) Then
      Begin
        D := JDecl;
        JAppend(PH, PT, D);
      End
      Else If JK0 = JK_DEF Then JAppend(DH, DT, JDecl)
      Else JAppend(SH, ST, JStmt);
      If E = JTP Then JNext;
    End;
    JExpect(JK_END);
  End
  Else
    SH := JStmt;
  JN^[B].A := DH; JN^[B].B := SH; JN^[B].C := PH;
  JBody := B;
End;

{ [DEF|REF] PROC nom [REC|RENT] [(entrees : sorties)] [type] ; corps
  PROCEDURE nom [(type nom, ...)] ; ... END ; (DEV-COOLS)
  FUNCTION nom [(type nom, ...)] type ; ... END ; (DEV-COOLS) }
Function JProcDef(Attr : LongInt) : LongInt;
Var N, H, T, P, Ty : LongInt; Ok, IsFunc, Dev, SaveDev : Boolean;
Begin
  N := JNew(ND_PROC);
  IsFunc := JK0 = JK_FUNCTION;
  Dev := JDev Or (JK0 = JK_PROCEDURE) Or IsFunc;
  JNext;
  If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End
  Else JErr('nom de la proc' + #130 + 'dure attendu au lieu de ' + JFound);
  If (JK0 = JK_REC) Or (JK0 = JK_RENT) Then Begin Attr := Attr Or AT_REC; JNext; End;
  JN^[N].V := Attr;
  If Dev Then JN^[N].V := JN^[N].V Or AT_DEV;
  If JK0 = JT_LP Then
  Begin
    JNext;
    H := 0; T := 0;
    If Dev And (JK0 = JT_ID) And (JKAt(1) In [JT_ID, JT_INT]) Then
    Begin
      { (type nom, type nom) }
      Repeat
        Ty := JTypeDesc(Ok);
        P := JNew(NP_PARAM);
        JN^[P].A := Ty;
        If JK0 = JT_ID Then Begin JN^[P].S := JV0; JNext; End
        Else JErr('nom du param' + #138 + 'tre attendu');
        JAppend(H, T, P);
      Until Not JAccept(JT_COMMA);
      JN^[N].A := H;
    End
    Else
    Begin
      If JK0 <> JT_COLON Then
        Repeat
          P := JNew(NP_PARAM);
          If JK0 = JT_ID Then Begin JN^[P].S := JV0; JNext; End
          Else JErr('nom du param' + #138 + 'tre attendu au lieu de ' + JFound);
          JAppend(H, T, P);
        Until Not JAccept(JT_COMMA);
      JN^[N].A := H;
      If JAccept(JT_COLON) Then
      Begin
        H := 0; T := 0;
        Repeat
          P := JNew(NP_PARAM);
          If JK0 = JT_ID Then Begin JN^[P].S := JV0; JNext; End
          Else JErr('nom du param' + #138 + 'tre de sortie attendu');
          JAppend(H, T, P);
        Until Not JAccept(JT_COMMA);
        JN^[N].B := H;
      End;
    End;
    JExpect(JT_RP);
  End;
  If JK0 <> JT_SEMI Then
  Begin
    JN^[N].C := JTypeDesc(Ok);
    If Not Ok Then JErr('type du r' + #130 + 'sultat ou '';'' attendu au lieu de ' + JFound);
  End;
  JExpect(JT_SEMI);
  If (Attr And AT_REF) <> 0 Then
  Begin
    { REF PROC : declaration seule ; les types des parametres suivent
      eventuellement dans BEGIN ... END }
    If JK0 = JK_BEGIN Then JN^[N].D := JBody;
  End
  Else
  Begin
    SaveDev := JDev;
    JDev := Dev;
    JN^[N].D := JBody;
    JDev := SaveDev;
  End;
  JProcDef := N;
End;

{ ---------------- modules ---------------- }

Procedure JAddGlob(N : LongInt);
Begin
  If N = 0 Then Exit;
  If JN^[N].K = ND_PROC Then JAppend(JGlobProcs, JGlobProcsT, N)
  Else JAppend(JGlobDecls, JGlobDeclsT, N);
End;

{ START ... TERM (programme, procedures ou COMPOOL) }
Procedure JStartModule;
Var N, E : LongInt;
Begin
  JDev := False;
  JNext;   { START }
  If JK0 = JK_COMPOOL Then
  Begin
    JNext;
    If JK0 = JT_ID Then JNext;
    JExpect(JT_SEMI);
  End;
  While Not (JK0 In [JK_TERM, JT_EOF]) Do
  Begin
    E := JTP;
    If JK0 = JK_PROGRAM Then
    Begin
      N := JNew(ND_PROGRAM);
      JNext;
      If JK0 = JT_ID Then Begin JN^[N].S := JV0; JNext; End
      Else JErr('nom du programme attendu');
      JExpect(JT_SEMI);
      JN^[N].D := JBody;
      If JMainNode <> 0 Then JNErr(N, 'plusieurs programmes principaux (PROGRAM)')
      Else JMainNode := N;
    End
    Else If JIsDeclStart Or (JK0 In [JK_PROC, JK_PROCEDURE, JK_FUNCTION, JT_SEMI]) Then
      JAddGlob(JDecl)
    Else
    Begin
      JErr('d' + #130 + 'claration, PROC ou PROGRAM attendu au lieu de ' + JFound);
      JSkipTo(JT_SEMI);
    End;
    If E = JTP Then JNext;
  End;
  JExpect(JK_TERM);
End;

{ MODULE nom ; ... END MODULE [nom] ; (JOVIAL86 et JOVCW32 de DEV-COOLS) }
Procedure JDevModule;
Var E, N, Name : LongInt;
Begin
  JDev := True;
  JNext;
  Name := 0;
  If JK0 = JT_ID Then Begin Name := JV0; JNext; End;
  JExpect(JT_SEMI);
  JDevLastProc := 0;
  While Not (JK0 In [JT_EOF]) Do
  Begin
    E := JTP;
    If (JK0 = JK_END) And (JKAt(1) = JK_MODULE) Then
    Begin
      JNext; JNext;
      If JK0 = JT_ID Then JNext;
      JAccept(JT_SEMI);
      Break;
    End;
    If JK0 = JK_COMPOOL Then
    Begin
      { COMPOOL nom ; : declarations partagees (deja globales) }
      JNext;
      If JK0 = JT_ID Then JNext;
      JAccept(JT_SEMI);
      Continue;
    End;
    If JIsDeclStart Or (JK0 In [JK_PROC, JK_PROCEDURE, JK_FUNCTION, JT_SEMI]) Then
    Begin
      N := JDecl;
      If (N <> 0) And (JN^[N].K = ND_PROC) Then
      Begin
        JDevLastProc := N;
        If (Name <> 0) And (JN^[N].S = Name) And (JDevMain = 0) Then JDevMain := N;
      End;
      JAddGlob(N);
    End
    Else
    Begin
      JErr('d' + #130 + 'claration ou PROCEDURE attendue au lieu de ' + JFound);
      JSkipTo(JT_SEMI);
    End;
    If E = JTP Then JNext;
  End;
  If (JDevMain = 0) And (JDevLastProc <> 0) And (JMainNode = 0) Then JDevMain := JDevLastProc;
  JDevSeen := True;
  JDev := False;
End;

Procedure JParseAll;
Var E : LongInt;
Begin
  JTP := 0;
  While JK0 <> JT_EOF Do
  Begin
    E := JTP;
    If JK0 = JK_START Then JStartModule
    Else If JK0 = JK_MODULE Then JDevModule
    Else If JIsDeclStart Then JAddGlob(JDecl)
    Else
    Begin
      JErr('START ou MODULE attendu au lieu de ' + JFound);
      While Not (JK0 In [JK_START, JK_MODULE, JT_EOF]) Do JNext;
    End;
    If E = JTP Then JNext;
    If ErrLimitHit Then Exit;
  End;
End;
{ ==================================================================== }
{ Partie J3 - Jovial : types, symboles, portees, declarations          }
{ ==================================================================== }
{ Chaque item devient une variable Modula-2 : S, U, B et STATUS des    }
{ INTEGER (32 bits ; un item B n est ramene a n bits a chaque          }
{ affectation), F et A des LONGREAL, P des ADDRESS, C n un tableau de  }
{ n caracteres (type Cn) complete par des blancs. Une table est un     }
{ ARRAY [lo..hi], ... dont l'entree est l'item (table simple) ou un    }
{ RECORD (champs F1, F2... : un par ITEM de l'entree) ; deux tables de }
{ meme forme ont le meme type Modula-2 (passage en parametre). Les     }
{ noms Modula-2 sont numerotes (V12, P3, T4) : aucun conflit avec les  }
{ mots reserves de Modula-2 ni avec la bibliotheque.                   }
{ ==================================================================== }

Const
  SY_ITEM = 1; SY_TABLE = 2; SY_TITEM = 3; SY_PROC = 4; SY_TYPE = 5; SY_CONST = 6;
  SY_STSC = 7; SY_AMBIG = 8;
  JMAX_FLD = 128;
  JMAX_PAR = 32;

Type
  PJType = ^TJType;
  PJTab = ^TJTab;
  PJSym = ^TJSym;
  PJSts = ^TJSts;
  PJProc = ^TJProc;
  PJScope = ^TJScope;

  TJSts = Record
    N : LongInt;
    Names, Vals : PLongArr;
    PoolOfs, PoolLen : LongInt;       { noms "v:NOM;" dans la reserve (-1 : pas encore) }
    Next : PJSts;
  End;

  TJType = Record
    Cls : LongInt;
    Size : LongInt;                   { bits (S, U, B, F, A, STATUS) ou caracteres (C) }
    Frac : LongInt;
    Rnd : Boolean;
    Sts : PJSts;
    Tab : PJTab;                      { table (JC_TAB) ou cible d'un pointeur (JC_P) }
    M2 : String[31];
  End;

  TJFldArr = Array[1..JMAX_FLD] Of PJType;
  TJFldNames = Array[1..JMAX_FLD] Of LongInt;

  TJTab = Record
    NDim : LongInt;
    Lo, Hi : Array[1..7] Of LongInt;
    Elem : PJType;                    { table simple (sans champs) }
    NFld : LongInt;
    FldT : ^TJFldArr;
    FldN : ^TJFldNames;
    EntM2 : String[31];               { type de l'entree }
    M2 : String[31];                  { type de la table }
    PtrM2 : String[31];               { POINTER TO entree ('' : pas encore) }
    EntBytes : LongInt;
    Dev : Boolean;                    { table d'un module DEV-COOLS (LBOUND(T, 1)) }
    Next : PJTab;
  End;

  TJSym = Record
    Name, Kind : LongInt;
    T : PJType;
    Tab : PJTab;
    TabSym : PJSym;                   { SY_TITEM : table (Nil : item d'un TYPE) }
    Fld : LongInt;                    { SY_TITEM : champ (0 : table simple) }
    M2 : String[23];
    Lev : LongInt;
    Proc : PJProc;
    Node : LongInt;
    IsParam, IsOut, IsConst, CIsInt, Static, Preset : Boolean;
    CInt : LongInt;
    Next : PJSym;
  End;

  TJScope = Record
    Syms : PJSym;
    Parent : PJScope;
    Proc : PJProc;
  End;

  TJProc = Record
    Sym : PJSym;
    Node : LongInt;
    Parent : PJProc;
    Lev : LongInt;
    Scope : PJScope;
    NPar : LongInt;
    Par : Array[1..JMAX_PAR] Of PJSym;
    ParOut : Array[1..JMAX_PAR] Of Boolean;
    RetT : PJType;
    M2 : String[23];
    IsMain, IsRef, Done, Resolved, IsDev : Boolean;
    { production }
    Vars : TBuf;                      { variables implicites et temporaires }
    NTmp : LongInt;
    Labels : PJSym;                   { etiquettes (Kind SY_ITEM inutilise : Name, M2) }
    Next : PJProc;
  End;

Var
  JGlobScope : PJScope;
  JCurScope : PJScope;
  JCur : PJProc;                      { sous-programme en cours (Nil : module) }
  JModProc : PJProc;                  { pseudo-procedure du corps du module }
  JProcs : PJProc;
  JStsList : PJSts;
  JTabList : PJTab;
  JTypB : TBuf;                       { section TYPE du module Modula-2 }
  JVarN, JProcN, JTypN, JLblN : LongInt;
  JTyInt, JTyFlt, JTyBit1, JTyPtr, JTyU : PJType;
  JCTypes : Array[1..4096] Of Boolean;   { types Cn deja declares }
  JDevNow : Boolean;                  { declaration en cours venue d'un module DEV-COOLS }

Procedure JTypLn(Const S : String);
Begin
  BufStr(JTypB, S);
  BufB(JTypB, 10);
End;

Function JNewType(Cls, Size : LongInt) : PJType;
Var T : PJType;
Begin
  New(T);
  FillChar(T^, SizeOf(TJType), 0);
  T^.Cls := Cls;
  T^.Size := Size;
  Case Cls Of
    JC_F, JC_A : T^.M2 := 'LONGREAL';
    JC_P : T^.M2 := 'ADDRESS';
  Else
    T^.M2 := 'INTEGER';
  End;
  JNewType := T;
End;

Function JCharType(N : LongInt) : PJType;
Var T : PJType;
Begin
  If N < 1 Then N := 1;
  If N > 4096 Then N := 4096;
  T := JNewType(JC_C, N);
  T^.M2 := 'C' + IStr(N);
  If Not JCTypes[N] Then
  Begin
    JCTypes[N] := True;
    JTypLn('  C' + IStr(N) + ' = ARRAY [0..' + IStr(N - 1) + '] OF CHAR;');
  End;
  JCharType := T;
End;

Function JTypeBytes(T : PJType) : LongInt;
Begin
  If T = Nil Then Begin JTypeBytes := 4; Exit; End;
  Case T^.Cls Of
    JC_F, JC_A : JTypeBytes := 8;
    JC_C : JTypeBytes := T^.Size;
    JC_TAB : If T^.Tab <> Nil Then JTypeBytes := T^.Tab^.EntBytes Else JTypeBytes := 4;
  Else
    JTypeBytes := 4;
  End;
End;

{ taille Jovial (BITSIZE) }
Function JBitSize(T : PJType) : LongInt;
Begin
  If T = Nil Then Begin JBitSize := 32; Exit; End;
  Case T^.Cls Of
    JC_S : JBitSize := T^.Size + 1;
    JC_C : JBitSize := T^.Size * 8;
    JC_F, JC_A : JBitSize := 64;
    JC_P : JBitSize := 32;
  Else
    JBitSize := T^.Size;
  End;
End;

{ ---------------- portees ---------------- }

Function JNewScope(Parent : PJScope; P : PJProc) : PJScope;
Var S : PJScope;
Begin
  New(S);
  S^.Syms := Nil;
  S^.Parent := Parent;
  S^.Proc := P;
  JNewScope := S;
End;

Function JFindIn(S : PJScope; Name : LongInt) : PJSym;
Var Y : PJSym;
Begin
  Y := S^.Syms;
  While Y <> Nil Do
  Begin
    If Y^.Name = Name Then Begin JFindIn := Y; Exit; End;
    Y := Y^.Next;
  End;
  JFindIn := Nil;
End;

Function JLookup(Name : LongInt) : PJSym;
Var S : PJScope; Y : PJSym;
Begin
  S := JCurScope;
  While S <> Nil Do
  Begin
    Y := JFindIn(S, Name);
    If Y <> Nil Then Begin JLookup := Y; Exit; End;
    S := S^.Parent;
  End;
  JLookup := Nil;
End;

Function JLevel : LongInt;
Begin
  If (JCur = Nil) Or (JCur = JModProc) Then JLevel := 0 Else JLevel := JCur^.Lev;
End;

Function JDeclare(Name, Kind, N : LongInt) : PJSym;
Var Y, Old : PJSym;
Begin
  Old := JFindIn(JCurScope, Name);
  If (Old <> Nil) And (Name <> 0) Then
  Begin
    If (Old^.Kind = SY_TITEM) And (Kind = SY_TITEM) And (Old^.TabSym = Nil) Then
      { item d'un TYPE de table : la table declaree le remplace }
    Else
      JNErr(N, NameOf(Name) + ' est d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' dans cette port' + #130 + 'e');
  End;
  New(Y);
  FillChar(Y^, SizeOf(TJSym), 0);
  Y^.Name := Name;
  Y^.Kind := Kind;
  Y^.Node := N;
  Y^.Lev := JLevel;
  Y^.Next := JCurScope^.Syms;
  JCurScope^.Syms := Y;
  JDeclare := Y;
End;

Function JNewVarName : String;
Begin
  Inc(JVarN);
  JNewVarName := 'V' + IStr(JVarN);
End;

{ ---------------- STATUS ---------------- }

Function JNewSts(L : LongInt) : PJSts;
Var S : PJSts; N, I, V, Cnt : LongInt;
Begin
  New(S);
  FillChar(S^, SizeOf(TJSts), 0);
  Cnt := JListLen(L);
  GetMem(S^.Names, (Cnt + 1) * 4);
  GetMem(S^.Vals, (Cnt + 1) * 4);
  N := L; I := 0; V := 0;
  While N <> 0 Do
  Begin
    If JN^[N].V >= 0 Then V := JN^[N].V;
    S^.Names^[I] := JN^[N].S;
    S^.Vals^[I] := V;
    Inc(V);
    Inc(I);
    N := JN^[N].Nx;
  End;
  S^.N := I;
  S^.PoolOfs := -1;
  S^.Next := JStsList;
  JStsList := S;
  JNewSts := S;
End;

Function JStsFind(S : PJSts; Name : LongInt; Var V : LongInt) : Boolean;
Var I : LongInt;
Begin
  JStsFind := False;
  If S = Nil Then Exit;
  For I := 0 To S^.N - 1 Do
    If S^.Names^[I] = Name Then Begin V := S^.Vals^[I]; JStsFind := True; Exit; End;
End;

Function JStsMin(S : PJSts) : LongInt;
Var I, M : LongInt;
Begin
  M := 0;
  If (S <> Nil) And (S^.N > 0) Then
  Begin
    M := S^.Vals^[0];
    For I := 1 To S^.N - 1 Do If S^.Vals^[I] < M Then M := S^.Vals^[I];
  End;
  JStsMin := M;
End;

Function JStsMax(S : PJSts) : LongInt;
Var I, M : LongInt;
Begin
  M := 0;
  If (S <> Nil) And (S^.N > 0) Then
  Begin
    M := S^.Vals^[0];
    For I := 1 To S^.N - 1 Do If S^.Vals^[I] > M Then M := S^.Vals^[I];
  End;
  JStsMax := M;
End;

{ ---------------- types ---------------- }

Function JConstInt(N : LongInt; Var V : LongInt) : Boolean; Forward;

Function JResolveType(N : LongInt; ItemName : LongInt) : PJType;
Var T, B : PJType; C, Sz, I : LongInt; Y : PJSym; S : PJSts;
Begin
  JResolveType := JTyInt;
  If N = 0 Then Exit;
  C := JN^[N].V;
  Sz := JN^[N].A;
  Case C Of
    JC_S :
      Begin
        If Sz < 0 Then Sz := 31;
        If Sz = 0 Then Sz := 1;
        If Sz > 31 Then Begin JNErr(N, 'S ' + IStr(Sz) + ' : 31 bits au plus (plus le signe)'); Sz := 31; End;
        T := JNewType(JC_S, Sz);
        T^.Rnd := JN^[N].X = 1;
      End;
    JC_U :
      Begin
        If Sz < 0 Then Sz := 31;
        If Sz = 0 Then Sz := 1;
        If Sz > 32 Then Begin JNErr(N, 'U ' + IStr(Sz) + ' : 32 bits au plus'); Sz := 32; End;
        T := JNewType(JC_U, Sz);
        T^.Rnd := JN^[N].X = 1;
      End;
    JC_F :
      Begin
        If Sz < 0 Then Sz := 53;
        T := JNewType(JC_F, Sz);
        T^.Rnd := JN^[N].X = 1;
      End;
    JC_A :
      Begin
        If Sz < 0 Then Sz := 31;
        T := JNewType(JC_A, Sz);
        T^.Frac := JN^[N].B;
        T^.Rnd := JN^[N].X = 1;
      End;
    JC_B :
      Begin
        If Sz < 0 Then Sz := 1;
        If Sz = 0 Then Sz := 1;
        If Sz > 32 Then Begin JNErr(N, 'B ' + IStr(Sz) + ' : 32 bits au plus'); Sz := 32; End;
        T := JNewType(JC_B, Sz);
      End;
    JC_C :
      Begin
        If Sz < 0 Then Sz := 1;
        If Sz = 0 Then Sz := 1;
        If Sz > 4096 Then Begin JNErr(N, 'C ' + IStr(Sz) + ' : 4096 caract' + #138 + 'res au plus'); Sz := 4096; End;
        T := JCharType(Sz);
      End;
    JC_STS :
      Begin
        S := JNewSts(JN^[N].D);
        I := 1;
        While (I < 31) And ((1 Shl I) <= JStsMax(S)) Do Inc(I);
        If Sz < 0 Then Sz := I;
        T := JNewType(JC_STS, Sz);
        T^.Sts := S;
        { DEV-COOLS : S 8 (ROUGE, VERT) declare aussi COLOR_ROUGE, COLOR_VERT }
        If (JN^[N].X = 1) And (ItemName <> 0) Then
          For I := 0 To S^.N - 1 Do
          Begin
            Y := JDeclare(NameId(NameOf(ItemName) + '_' + NameOf(S^.Names^[I])), SY_STSC, N);
            Y^.T := T;
            Y^.CInt := S^.Vals^[I];
            Y^.CIsInt := True;
          End;
      End;
    JC_P :
      Begin
        T := JNewType(JC_P, 32);
        If JN^[N].S <> 0 Then
        Begin
          Y := JLookup(JN^[N].S);
          If (Y = Nil) Or (Y^.Kind <> SY_TYPE) Or (Y^.T = Nil) Or (Y^.T^.Cls <> JC_TAB) Then
            JNErr(N, 'P ' + NameOf(JN^[N].S) + ' : nom d''un TYPE de table attendu')
          Else T^.Tab := Y^.T^.Tab;
        End;
      End;
    JC_NAME :
      Begin
        Y := JLookup(JN^[N].S);
        If (Y = Nil) Or (Y^.Kind <> SY_TYPE) Then
        Begin
          JNErr(N, 'type inconnu : ' + NameOf(JN^[N].S));
          T := JTyInt;
        End
        Else
        Begin
          B := Y^.T;
          T := B;
          If (B^.Cls = JC_STS) And (ItemName <> 0) And (JN^[N].X = 1) Then ;
        End;
      End;
  Else
    T := JTyInt;
  End;
  JResolveType := T;
End;

{ ---------------- tables ---------------- }

Function JSameFields(A : PJTab; NF : LongInt; Var FT : TJFldArr; Elem : PJType) : Boolean;
Var I : LongInt;
Begin
  JSameFields := False;
  If A^.NFld <> NF Then Exit;
  If NF = 0 Then
  Begin
    If (A^.Elem = Nil) Or (Elem = Nil) Then Exit;
    If A^.Elem^.M2 <> Elem^.M2 Then Exit;
  End;
  For I := 1 To NF Do
    If A^.FldT^[I]^.M2 <> FT[I]^.M2 Then Exit;
  JSameFields := True;
End;

{ type Modula-2 d'une table : entree (RECORD) puis tableau, partages }
Procedure JTabTypes(T : PJTab);
Var P : PJTab; I : LongInt; S : String; Found : Boolean;
Begin
  { entree }
  Found := False;
  P := JTabList;
  While P <> Nil Do
  Begin
    If (P <> T) And (P^.EntM2 <> '') And JSameFields(P, T^.NFld, T^.FldT^, T^.Elem) Then
    Begin
      T^.EntM2 := P^.EntM2;
      T^.PtrM2 := P^.PtrM2;
      Found := True;
      Break;
    End;
    P := P^.Next;
  End;
  T^.EntBytes := 0;
  If T^.NFld = 0 Then
  Begin
    If Not Found Then T^.EntM2 := T^.Elem^.M2;
    T^.EntBytes := JTypeBytes(T^.Elem);
  End
  Else
  Begin
    For I := 1 To T^.NFld Do T^.EntBytes := T^.EntBytes + JTypeBytes(T^.FldT^[I]);
    If Not Found Then
    Begin
      Inc(JTypN);
      T^.EntM2 := 'R' + IStr(JTypN);
      JTypLn('  ' + T^.EntM2 + ' = RECORD');
      For I := 1 To T^.NFld Do
      Begin
        If I < T^.NFld Then S := ';' Else S := '';
        JTypLn('    F' + IStr(I) + ' : ' + T^.FldT^[I]^.M2 + S + '   (* ' + NameOf(T^.FldN^[I]) + ' *)');
      End;
      JTypLn('  END;');
    End;
  End;
  { tableau }
  If T^.NDim = 0 Then Begin T^.M2 := T^.EntM2; Exit; End;
  P := JTabList;
  While P <> Nil Do
  Begin
    If (P <> T) And (P^.M2 <> '') And (P^.EntM2 = T^.EntM2) And (P^.NDim = T^.NDim) Then
    Begin
      Found := True;
      For I := 1 To T^.NDim Do
        If (P^.Lo[I] <> T^.Lo[I]) Or (P^.Hi[I] <> T^.Hi[I]) Then Found := False;
      If Found Then Begin T^.M2 := P^.M2; Exit; End;
    End;
    P := P^.Next;
  End;
  Inc(JTypN);
  T^.M2 := 'T' + IStr(JTypN);
  S := '  ' + T^.M2 + ' = ARRAY ';
  For I := 1 To T^.NDim Do
  Begin
    If I > 1 Then S := S + ', ';
    S := S + '[' + IStr(T^.Lo[I]) + '..' + IStr(T^.Hi[I]) + ']';
  End;
  JTypLn(S + ' OF ' + T^.EntM2 + ';');
End;

Function JNewTab : PJTab;
Var T : PJTab;
Begin
  New(T);
  FillChar(T^, SizeOf(TJTab), 0);
  New(T^.FldT);
  New(T^.FldN);
  JNewTab := T;
End;

Procedure JTabLink(T : PJTab);
Begin
  T^.Next := JTabList;
  JTabList := T;
End;

Function JPtrType(T : PJTab) : String;
Var P : PJTab;
Begin
  If T^.PtrM2 = '' Then
  Begin
    Inc(JTypN);
    T^.PtrM2 := 'Q' + IStr(JTypN);
    JTypLn('  ' + T^.PtrM2 + ' = POINTER TO ' + T^.EntM2 + ';');
    { les tables de meme entree partagent le type pointeur }
    P := JTabList;
    While P <> Nil Do
    Begin
      If (P^.EntM2 = T^.EntM2) And (P^.PtrM2 = '') Then P^.PtrM2 := T^.PtrM2;
      P := P^.Next;
    End;
  End;
  JPtrType := T^.PtrM2;
End;

{ declare les items de l'entree d'une table (TabSym Nil : TYPE) }
Procedure JDeclTabItems(T : PJTab; TabSym : PJSym; N : LongInt);
Var I : LongInt; Y : PJSym;
Begin
  For I := 1 To T^.NFld Do
  Begin
    Y := JDeclare(T^.FldN^[I], SY_TITEM, N);
    Y^.T := T^.FldT^[I];
    Y^.Tab := T;
    Y^.TabSym := TabSym;
    Y^.Fld := I;
  End;
End;

Var
  JPreTab : PJTab;     { table d'un TYPE en cours (P nom du type dans ses items) }

Function JResolveTable(N : LongInt) : PJTab;
Var T, Src : PJTab; D, I, Lo, Hi, It : LongInt; Y : PJSym; Ty : PJType; Dev : Boolean;
Begin
  If JPreTab <> Nil Then Begin T := JPreTab; JPreTab := Nil; End
  Else T := JNewTab;
  Dev := (JN^[N].V And AT_DEV) <> 0;
  T^.Dev := Dev;
  { dimensions }
  D := JN^[N].A;
  While D <> 0 Do
  Begin
    If T^.NDim >= 7 Then Begin JNErr(D, '7 dimensions au plus'); Break; End;
    Inc(T^.NDim);
    Lo := 0; Hi := 0;
    If JN^[D].A <> 0 Then
    Begin
      If Not JConstInt(JN^[D].A, Lo) Then JNErr(JN^[D].A, 'borne constante enti' + #138 + 're attendue');
    End;
    If Not JConstInt(JN^[D].B, Hi) Then JNErr(JN^[D].B, 'borne constante enti' + #138 + 're attendue');
    { DEV-COOLS : TABLE T(5) = 5 entrees, indices 0 a 4 }
    If Dev And (JN^[D].A = 0) Then Hi := Hi - 1;
    If Hi < Lo Then Begin JNErr(D, 'dimension vide (borne haute < borne basse)'); Hi := Lo; End;
    T^.Lo[T^.NDim] := Lo; T^.Hi[T^.NDim] := Hi;
    D := JN^[D].Nx;
  End;
  { entree }
  Src := Nil;
  If JN^[N].B <> 0 Then
  Begin
    If JN^[JN^[N].B].V = JC_NAME Then
    Begin
      Y := JLookup(JN^[JN^[N].B].S);
      If (Y <> Nil) And (Y^.Kind = SY_TYPE) And (Y^.T^.Cls = JC_TAB) Then Src := Y^.T^.Tab;
    End;
    If Src <> Nil Then
    Begin
      T^.NFld := Src^.NFld;
      For I := 1 To Src^.NFld Do Begin T^.FldT^[I] := Src^.FldT^[I]; T^.FldN^[I] := Src^.FldN^[I]; End;
      T^.Elem := Src^.Elem;
      If (T^.NDim = 0) And (JN^[N].A = 0) Then
      Begin
        T^.NDim := Src^.NDim;
        For I := 1 To Src^.NDim Do Begin T^.Lo[I] := Src^.Lo[I]; T^.Hi[I] := Src^.Hi[I]; End;
      End;
    End
    Else
      T^.Elem := JResolveType(JN^[N].B, 0);
  End
  Else
  Begin
    It := JN^[N].C;
    While It <> 0 Do
    Begin
      If T^.NFld >= JMAX_FLD Then Begin JNErr(It, 'trop d''items dans l''entr' + #130 + 'e'); Break; End;
      Inc(T^.NFld);
      Ty := JResolveType(JN^[It].A, JN^[It].S);
      If Ty^.Cls = JC_TAB Then Begin JNErr(It, 'une table ne peut contenir une table'); Ty := JTyInt; End;
      T^.FldT^[T^.NFld] := Ty;
      T^.FldN^[T^.NFld] := JN^[It].S;
      It := JN^[It].Nx;
    End;
    If T^.NFld = 0 Then T^.Elem := JTyInt;
  End;
  If (T^.NFld = 0) And (T^.Elem <> Nil) And (T^.Elem^.Cls = JC_TAB) Then
  Begin
    JNErr(N, 'une table ne peut contenir une table');
    T^.Elem := JTyInt;
  End;
  JTabTypes(T);
  JTabLink(T);
  JResolveTable := T;
End;

{ ---------------- declarations ---------------- }

Var
  JInitB : TBuf;           { valeurs initiales des variables du module }

Procedure JDeclList(L : LongInt); Forward;
Procedure JDeclareProc(N : LongInt); Forward;

{ variable : globale (niveau 0 ou STATIC) ou locale au sous-programme ;
  les lignes VAR sont ecrites a la production (les parametres, connus
  apres les declarations du corps, n'y figurent pas) }
Const
  JMAX_STATIC = 4096;
Var
  JStatics : Array[1..JMAX_STATIC] Of PJSym;
  JStaticN : LongInt;

Procedure JAddVar(Y : PJSym; Const M2Type, Comment : String);
Begin
  Y^.M2 := JNewVarName;
  If Y^.Static And (Y^.Lev > 0) Then
  Begin
    Y^.Lev := 0;
    If JStaticN < JMAX_STATIC Then
    Begin
      Inc(JStaticN);
      JStatics[JStaticN] := Y;
    End;
  End;
End;

Function JSymM2Type(Y : PJSym) : String;
Begin
  If (Y^.Kind = SY_TABLE) And (Y^.Tab <> Nil) Then JSymM2Type := Y^.Tab^.M2
  Else If Y^.T <> Nil Then JSymM2Type := Y^.T^.M2
  Else JSymM2Type := 'INTEGER';
End;

{ la variable occupe-t-elle une ligne VAR ? }
Function JSymIsVar(Y : PJSym) : Boolean;
Begin
  JSymIsVar := (Y^.M2 <> '') And Not Y^.IsParam And
    ((Y^.Kind = SY_ITEM) Or (Y^.Kind = SY_TABLE) Or ((Y^.Kind = SY_CONST) And Not Y^.CIsInt));
End;

Procedure JDeclItem(N : LongInt);
Var Y : PJSym; T : PJType; V : LongInt;
Begin
  If (JN^[N].V And AT_REF) <> 0 Then
  Begin
    { REF : defini dans un autre module (deja vu ou plus loin) }
    If JLookup(JN^[N].S) <> Nil Then Exit;
  End;
  T := JResolveType(JN^[N].A, JN^[N].S);
  If T^.Cls = JC_TAB Then
  Begin
    JNErr(N, NameOf(JN^[N].S) + ' : un TYPE de table s''emploie avec TABLE');
    T := JTyInt;
  End;
  If (JN^[N].V And AT_CONST) <> 0 Then
  Begin
    Y := JDeclare(JN^[N].S, SY_CONST, N);
    Y^.T := T;
    Y^.IsConst := True;
    If JN^[N].B = 0 Then JNErr(N, 'CONSTANT ITEM sans valeur')
    Else If (T^.Cls In [JC_S, JC_U, JC_B, JC_STS]) And (JN^[JN^[N].B].K = NK_PVAL) And (JN^[JN^[N].B].A <> 0) Then
    Begin
      If JConstInt(JN^[JN^[N].B].A, V) Then
      Begin
        Y^.CIsInt := True;
        Y^.CInt := V;
        Exit;
      End;
    End;
    { constante non entiere : variable du module initialisee au debut }
    Y^.Static := True;
    Y^.Preset := True;
    JAddVar(Y, T^.M2, NameOf(JN^[N].S));
    Exit;
  End;
  Y := JDeclare(JN^[N].S, SY_ITEM, N);
  Y^.T := T;
  Y^.Static := (JN^[N].V And AT_STATIC) <> 0;
  Y^.Preset := JN^[N].B <> 0;
  JAddVar(Y, T^.M2, NameOf(JN^[N].S));
End;

Procedure JDeclTable(N : LongInt);
Var Y : PJSym; T : PJTab;
Begin
  If (JN^[N].V And AT_REF) <> 0 Then
    If JLookup(JN^[N].S) <> Nil Then Exit;
  T := JResolveTable(N);
  Y := JDeclare(JN^[N].S, SY_TABLE, N);
  Y^.Tab := T;
  Y^.T := JNewType(JC_TAB, 0);
  Y^.T^.Tab := T;
  Y^.T^.M2 := T^.M2;
  Y^.Static := (JN^[N].V And AT_STATIC) <> 0;
  Y^.Preset := (JN^[N].D <> 0);
  If T^.NFld > 0 Then
  Begin
    JDeclTabItems(T, Y, N);
    { valeurs initiales des items de l'entree }
  End;
  JAddVar(Y, T^.M2, 'TABLE ' + NameOf(JN^[N].S));
End;

Procedure JDeclType(N : LongInt);
Var Y : PJSym; D : LongInt; T : PJTab;
Begin
  D := JN^[N].A;
  Y := JDeclare(JN^[N].S, SY_TYPE, N);
  If (D <> 0) And (JN^[D].K = ND_TABLE) Then
  Begin
    { le type est connu avant ses items : ITEM SUIVANT P NOEUD ; }
    Y^.T := JNewType(JC_TAB, 0);
    JPreTab := JNewTab;
    Y^.T^.Tab := JPreTab;
    T := JResolveTable(D);
    Y^.T^.Tab := T;
    Y^.T^.M2 := T^.M2;
    Y^.Tab := T;
    { items du TYPE : accessibles par pointeur (X @ P) }
    JDeclTabItems(T, Nil, N);
  End
  Else If (D <> 0) And (JN^[D].K = ND_BLOCK) Then
  Begin
    JNErr(N, 'TYPE ... BLOCK non pris en charge');
    Y^.T := JTyInt;
  End
  Else
    Y^.T := JResolveType(D, 0);
End;

Procedure JDecl1(N : LongInt);
Begin
  If N = 0 Then Exit;
  Case JN^[N].K Of
    ND_ITEM : JDeclItem(N);
    ND_TABLE : JDeclTable(N);
    ND_TYPE : JDeclType(N);
    ND_BLOCK : JDeclList(JN^[N].A);   { les membres d'un BLOCK sont visibles directement }
    ND_PROC : JDeclareProc(N);
    ND_NULL : ;
  Else
    JNErr(N, 'd' + #130 + 'claration inattendue');
  End;
End;

Procedure JDeclList(L : LongInt);
Begin
  While L <> 0 Do
  Begin
    JDecl1(L);
    L := JN^[L].Nx;
  End;
End;

{ ---------------- sous-programmes : en-tetes et parametres ---------------- }

Function JNewProc(N : LongInt; Parent : PJProc) : PJProc;
Var P : PJProc;
Begin
  New(P);
  FillChar(P^, SizeOf(TJProc), 0);
  P^.Node := N;
  P^.Parent := Parent;
  P^.IsDev := (JN^[N].K = ND_PROC) And ((JN^[N].V And AT_DEV) <> 0);
  If (Parent <> Nil) And Parent^.IsDev Then P^.IsDev := True;
  If Parent = Nil Then P^.Lev := 1 Else P^.Lev := Parent^.Lev + 1;
  BufInit(P^.Vars);
  Inc(JProcN);
  P^.M2 := 'P' + IStr(JProcN);
  P^.Next := JProcs;
  JProcs := P;
  JNewProc := P;
End;

Procedure JDeclareProc(N : LongInt);
Var Y : PJSym; P, Par : PJProc; IsRef : Boolean;
Begin
  IsRef := (JN^[N].V And AT_REF) <> 0;
  Y := JFindIn(JCurScope, JN^[N].S);
  If (Y <> Nil) And (Y^.Kind = SY_PROC) Then
  Begin
    { REF PROC et DEF PROC du meme nom (modules compiles ensemble) }
    If IsRef Then Exit;
    If Y^.Proc^.IsRef Then
    Begin
      Y^.Proc^.Node := N;
      Y^.Proc^.IsRef := False;
      Exit;
    End;
  End;
  If (JCur = Nil) Or (JCur = JModProc) Then Par := Nil Else Par := JCur;
  Y := JDeclare(JN^[N].S, SY_PROC, N);
  P := JNewProc(N, Par);
  P^.Sym := Y;
  P^.IsRef := IsRef;
  Y^.Proc := P;
End;

{ portee, parametres, declarations du corps et sous-programmes imbriques }
Procedure JResolveProc(P : PJProc);
Var N, B, L, K : LongInt; Y : PJSym; SaveScope : PJScope; SaveCur : PJProc; Out : Boolean;
    Ty : PJType;
Begin
  If P^.Resolved Then Exit;
  P^.Resolved := True;
  N := P^.Node;
  SaveScope := JCurScope; SaveCur := JCur;
  P^.Scope := JNewScope(JCurScope, P);
  JCurScope := P^.Scope;
  JCur := P;
  If JN^[N].K = ND_PROC Then
  Begin
    B := JN^[N].D;
    { parametres de la forme DEV-COOLS : (type nom, ...) }
    L := JN^[N].A;
    While L <> 0 Do
    Begin
      If JN^[L].A <> 0 Then
      Begin
        Ty := JResolveType(JN^[L].A, 0);
        Y := JDeclare(JN^[L].S, SY_ITEM, L);
        Y^.T := Ty;
        Y^.M2 := JNewVarName;
        P^.IsDev := True;
      End;
      L := JN^[L].Nx;
    End;
    { declarations du corps (types des parametres compris) }
    If B <> 0 Then JDeclList(JN^[B].A);
    { parametres }
    For K := 0 To 1 Do
    Begin
      If K = 0 Then L := JN^[N].A Else L := JN^[N].B;
      Out := K = 1;
      While L <> 0 Do
      Begin
        Y := JFindIn(P^.Scope, JN^[L].S);
        If (Y = Nil) Or Not (Y^.Kind In [SY_ITEM, SY_TABLE]) Then
        Begin
          If Not P^.IsRef Then
            JNErr(L, 'param' + #138 + 'tre ' + NameOf(JN^[L].S) + ' : type non d' + #130 + 'clar' + #130 + ' (ITEM ' + NameOf(JN^[L].S) + ' ... ; dans le corps)');
          Y := JDeclare(JN^[L].S, SY_ITEM, L);
          Y^.T := JTyInt;
          Y^.M2 := JNewVarName;
        End;
        Y^.IsParam := True;
        Y^.IsOut := Out;
        If P^.NPar >= JMAX_PAR Then JNErr(L, 'trop de param' + #138 + 'tres')
        Else
        Begin
          Inc(P^.NPar);
          P^.Par[P^.NPar] := Y;
          P^.ParOut[P^.NPar] := Out;
        End;
        L := JN^[L].Nx;
      End;
    End;
    If JN^[N].C <> 0 Then
    Begin
      P^.RetT := JResolveType(JN^[N].C, 0);
      If P^.RetT^.Cls In [JC_C, JC_TAB] Then
      Begin
        JNErr(JN^[N].C, 'fonction de type C ou table non prise en charge');
        P^.RetT := JTyInt;
      End;
    End;
    { sous-programmes imbriques : en-tetes puis portees }
    If B <> 0 Then
    Begin
      L := JN^[B].C;
      While L <> 0 Do Begin JDeclareProc(L); L := JN^[L].Nx; End;
    End;
  End
  Else
  Begin
    { programme principal }
    B := JN^[N].D;
    If B <> 0 Then
    Begin
      JDeclList(JN^[B].A);
      L := JN^[B].C;
      While L <> 0 Do Begin JDeclareProc(L); L := JN^[L].Nx; End;
    End;
  End;
  { portees des sous-programmes imbriques }
  If B <> 0 Then
  Begin
    L := JN^[B].C;
    While L <> 0 Do
    Begin
      Y := JFindIn(P^.Scope, JN^[L].S);
      If (Y <> Nil) And (Y^.Kind = SY_PROC) Then JResolveProc(Y^.Proc);
      L := JN^[L].Nx;
    End;
  End;
  JCurScope := SaveScope; JCur := SaveCur;
End;
{ ==================================================================== }
{ Partie J4 - Jovial : formules -> expressions Modula-2                }
{ ==================================================================== }
{ Une formule devient un texte Modula-2 (TJExp) : entier (INTEGER),    }
{ flottant (LONGREAL), booleen (BOOLEAN, resultat d'une relation),     }
{ chaine (adresse et longueur), pointeur (ADDRESS) ou agregat (table,  }
{ entree). Les entiers constants sont calcules a la compilation. Une   }
{ expression trop longue pour une chaine (255) est rangee dans un      }
{ temporaire (zN := ... ;) ecrit juste avant l'instruction. Regles des }
{ types (MIL-STD-1589C, assouplies) : S, U, B et STATUS sont des       }
{ entiers ; une formule qui melange entiers et flottants est flottante ;}
{ une relation donne un B 1 ; AND, OR, XOR, EQV et NOT portent sur des }
{ bits (ou des booleens) ; / entre entiers est la division entiere     }
{ (tronquee), MOD le reste (signe du dividende).                       }
{ ==================================================================== }

Const
  EK_NONE = 0; EK_INT = 1; EK_FLT = 2; EK_BOOL = 3; EK_CHR = 4; EK_PTR = 5; EK_ENT = 6;
  JSPILLMAX = 200;

Type
  TJExp = Record
    K, Cls, Bits : LongInt;
    T : String;
    L : String[80];
    M2T : String[31];
    Sts : PJSts;
    Ptr : PJTab;
    IsC, IsVar : Boolean;
    IV : LongInt;
    Sym : PJSym;
  End;

Var
  JOut : ^TBuf;
  JInd : LongInt;
  JTmpN : LongInt;
  JScratch : TBuf;
  JNoEmit : LongInt;
  JPoolB : TBuf;                       { reserve des chaines litterales }
  JPoolInit : TBuf;                    { JvPool(...) de la reserve }

Procedure JEmit(Const S : String);
Var I : LongInt;
Begin
  If JNoEmit > 0 Then Exit;
  For I := 1 To JInd Do BufStr(JOut^, '  ');
  BufStr(JOut^, S);
  BufB(JOut^, 10);
End;

{ repere de position @fichier ligne colonne (messages et erreurs d'execution) }
Procedure JMark(N : LongInt);
Begin
  If (N <= 0) Or (JNoEmit > 0) Then Exit;
  BufStr(JOut^, '@' + IStr((JN^[N].Cl Shr 16) And $FF) + ' ' + IStr(JN^[N].Ln) + ' ' + IStr(JN^[N].Cl And $FFFF));
  BufB(JOut^, 10);
End;

Function JNewTmp(Const M2Type : String) : String;
Var P : PJProc; Nm : String;
Begin
  Inc(JTmpN);
  Nm := 'z' + IStr(JTmpN);
  P := JCur;
  If P = Nil Then P := JModProc;
  BufStr(P^.Vars, '  ' + Nm + ' : ' + M2Type + ';');
  BufB(P^.Vars, 10);
  JNewTmp := Nm;
End;

Procedure JExpInit(Var E : TJExp);
Begin
  E.K := EK_NONE; E.Cls := JC_NONE; E.Bits := 32;
  E.T := '0'; E.L := '0'; E.M2T := ''; E.Sts := Nil; E.Ptr := Nil;
  E.IsC := False; E.IsVar := False; E.IV := 0; E.Sym := Nil;
End;

Function JIntText(V : LongInt) : String;
Begin
  If V < 0 Then
  Begin
    If V = -2147483647 - 1 Then JIntText := '(-2147483647 - 1)'
    Else JIntText := '(' + IStr(V) + ')';
  End
  Else JIntText := IStr(V);
End;

Procedure JSetInt(Var E : TJExp; V : LongInt);
Begin
  JExpInit(E);
  E.K := EK_INT; E.Cls := JC_S; E.IsC := True; E.IV := V;
  E.T := JIntText(V);
  E.M2T := 'INTEGER';
End;

Function JMaskOf(N : LongInt) : LongInt;
Begin
  If N >= 32 Then JMaskOf := -1
  Else If N = 31 Then JMaskOf := $7FFFFFFF
  Else JMaskOf := (LongInt(1) Shl N) - 1;
End;

{ range E dans un temporaire }
Procedure JSpill(Var E : TJExp);
Var Nm : String;
Begin
  If E.IsC Then Exit;
  Case E.K Of
    EK_INT : Nm := JNewTmp('INTEGER');
    EK_FLT : Nm := JNewTmp('LONGREAL');
    EK_BOOL : Nm := JNewTmp('BOOLEAN');
    EK_PTR, EK_CHR : Nm := JNewTmp('ADDRESS');
  Else
    Exit;
  End;
  JEmit(Nm + ' := ' + E.T + ';');
  E.T := Nm;
  E.IsVar := False;
  If (E.K = EK_CHR) And (Length(E.L) > 12) Then
  Begin
    Nm := JNewTmp('INTEGER');
    JEmit(Nm + ' := ' + E.L + ';');
    E.L := Nm;
  End;
End;

{ deux operandes : garde la longueur du texte sous 255 }
Procedure JFit2(Var A, B : TJExp);
Begin
  If Length(A.T) + Length(B.T) + Length(A.L) + Length(B.L) > JSPILLMAX Then
  Begin
    If Length(A.T) >= Length(B.T) Then JSpill(A) Else JSpill(B);
    If Length(A.T) + Length(B.T) + Length(A.L) + Length(B.L) > JSPILLMAX Then
    Begin
      JSpill(A); JSpill(B);
    End;
  End;
End;

Procedure JFit1(Var A : TJExp; Extra : LongInt);
Begin
  If Length(A.T) + Length(A.L) + Extra > JSPILLMAX + 20 Then JSpill(A);
End;

Procedure JToInt(Var E : TJExp; N : LongInt);
Begin
  Case E.K Of
    EK_INT : ;
    EK_BOOL :
      Begin
        If E.IsC Then JSetInt(E, E.IV)
        Else
        Begin
          JFit1(E, 6);
          E.T := 'JvB(' + E.T + ')';
          E.K := EK_INT; E.Cls := JC_B; E.Bits := 1;
        End;
      End;
    EK_FLT :
      Begin
        JFit1(E, 10);
        E.T := 'JvTrunc(' + E.T + ')';
        E.K := EK_INT; E.Cls := JC_S; E.Bits := 32;
      End;
    EK_NONE : ;
  Else
    JNErr(N, 'formule num' + #130 + 'rique attendue');
    JSetInt(E, 0);
  End;
  E.IsVar := False;
  E.M2T := 'INTEGER';
End;

Procedure JToFlt(Var E : TJExp; N : LongInt);
Begin
  If E.K = EK_FLT Then Exit;
  If E.K = EK_NONE Then Begin E.K := EK_FLT; E.T := '0.0'; Exit; End;
  JToInt(E, N);
  If E.IsC Then E.T := '(' + IStr(E.IV) + '.0)'
  Else
  Begin
    JFit1(E, 8);
    E.T := 'LFLOAT(' + E.T + ')';
  End;
  E.K := EK_FLT; E.Cls := JC_F; E.IsC := False; E.IsVar := False;
  E.M2T := 'LONGREAL';
End;

Procedure JToBool(Var E : TJExp; N : LongInt);
Begin
  If E.K = EK_BOOL Then Exit;
  If (E.K = EK_INT) And E.IsC Then
  Begin
    If E.IV <> 0 Then E.T := 'TRUE' Else E.T := 'FALSE';
    E.K := EK_BOOL; E.Bits := 1;
    Exit;
  End;
  If E.K = EK_FLT Then JNErr(N, 'condition : formule de bits attendue (flottant trouv' + #130 + ')');
  If E.K = EK_PTR Then
  Begin
    E.T := '(' + E.T + ' # NIL)';
    E.K := EK_BOOL;
    Exit;
  End;
  JToInt(E, N);
  JFit1(E, 6);
  E.T := '(' + E.T + ' # 0)';
  E.K := EK_BOOL; E.Bits := 1; E.IsVar := False;
End;

Function JIsStsLit(N : LongInt) : Boolean; Forward;
Procedure JGenExpr(N : LongInt; Want : PJType; Var E : TJExp); Forward;
Function JCallText(Y : PJSym; N : LongInt; IsFunc : Boolean) : String; Forward;

Function JConstInt(N : LongInt; Var V : LongInt) : Boolean;
Var E : TJExp; SaveOut : Pointer;
Begin
  SaveOut := JOut;
  BufInit(JScratch);
  JOut := @JScratch;
  Inc(JNoEmit);
  JGenExpr(N, Nil, E);
  Dec(JNoEmit);
  JOut := SaveOut;
  If (E.K In [EK_INT, EK_BOOL]) And E.IsC Then Begin V := E.IV; JConstInt := True; End
  Else Begin V := 0; JConstInt := False; End;
End;

{ ---------------- reserve des chaines ---------------- }

Function JPoolAdd(Lit : LongInt) : LongInt;
Var I, K, N, St, Ofs : LongInt; S : String; Plain : Boolean;
Begin
  N := SLitLen^[Lit];
  St := SLitStart^[Lit];
  { deja dans la reserve ? }
  If N > 0 Then
    For Ofs := 0 To JPoolB.Len - N Do
    Begin
      K := 0;
      While (K < N) And (JPoolB.P^[Ofs + K] = SPool^[St + K]) Do Inc(K);
      If K = N Then Begin JPoolAdd := Ofs; Exit; End;
    End;
  Ofs := JPoolB.Len;
  For I := 0 To N - 1 Do BufB(JPoolB, SPool^[St + I]);
  { JvPool(KP + ofs, "...") par morceaux ; " et caracteres de controle a part }
  I := 0;
  While I < N Do
  Begin
    S := '';
    K := I;
    While (I < N) And (Length(S) < 60) Do
    Begin
      Plain := (SPool^[St + I] >= 32) And (SPool^[St + I] <> 34) And (SPool^[St + I] <> 127);
      If Not Plain Then Break;
      S := S + Chr(SPool^[St + I]);
      Inc(I);
    End;
    If S <> '' Then
    Begin
      BufStr(JPoolInit, '  JvPool(KP + ' + IStr(Ofs + K) + ', "' + S + '");');
      BufB(JPoolInit, 10);
    End;
    If (I < N) And Not ((SPool^[St + I] >= 32) And (SPool^[St + I] <> 34) And (SPool^[St + I] <> 127)) Then
    Begin
      BufStr(JPoolInit, '  JvPoolC(KP + ' + IStr(Ofs + I) + ', ' + IStr(SPool^[St + I]) + ');');
      BufB(JPoolInit, 10);
      Inc(I);
    End;
  End;
  JPoolAdd := Ofs;
End;

Function JPoolText(Const S : String) : LongInt;
Begin
  JPoolText := JPoolAdd(SLitOf(S));
End;

Function JPoolAddr(Ofs : LongInt) : String;
Begin
  If Ofs = 0 Then JPoolAddr := 'KP' Else JPoolAddr := 'ADDADR(KP, ' + IStr(Ofs) + ')';
End;

{ noms d'une liste STATUS dans la reserve : "v:NOM;v:NOM;" }
Procedure JStsPool(S : PJSts);
Var I : LongInt; T : String;
Begin
  If S^.PoolOfs >= 0 Then Exit;
  SCurLen := 0;
  For I := 0 To S^.N - 1 Do
  Begin
    T := IStr(S^.Vals^[I]) + ':' + NameOf(S^.Names^[I]) + ';';
    Move(T[1], SCur[SCurLen], Length(T));
    SCurLen := SCurLen + Length(T);
    If SCurLen > 7900 Then Break;
  End;
  S^.PoolLen := SCurLen;
  S^.PoolOfs := JPoolAdd(SLitAdd);
End;

{ ---------------- designateurs ---------------- }

Procedure JExpFromType(Var E : TJExp; T : PJType);
Begin
  If T = Nil Then Begin E.K := EK_INT; E.Cls := JC_S; Exit; End;
  E.Cls := T^.Cls;
  E.M2T := T^.M2;
  Case T^.Cls Of
    JC_S, JC_U : Begin E.K := EK_INT; E.Bits := 32; End;
    JC_B : Begin E.K := EK_INT; E.Bits := T^.Size; End;
    JC_STS : Begin E.K := EK_INT; E.Sts := T^.Sts; E.Bits := T^.Size; End;
    JC_F, JC_A : E.K := EK_FLT;
    JC_P : Begin E.K := EK_PTR; E.Ptr := T^.Tab; End;
    JC_C : E.K := EK_CHR;
    JC_TAB : E.K := EK_ENT;
  Else
    E.K := EK_INT;
  End;
End;

{ un designateur de chaine : adresse et longueur }
Procedure JMakeChr(Var E : TJExp; T : PJType);
Begin
  E.K := EK_CHR;
  E.L := IStr(T^.Size);
  E.Bits := T^.Size;
  E.T := 'ADR(' + E.T + ')';
End;

{ indices d'une table : [i, j] ; Want : les bornes pour le controle }
Function JSubscripts(Tab : PJTab; L, N : LongInt) : String;
Var S : String; I : LongInt; E : TJExp;
Begin
  S := '';
  I := 0;
  While L <> 0 Do
  Begin
    Inc(I);
    JGenExpr(L, Nil, E);
    JToInt(E, L);
    If E.IsC And (I <= Tab^.NDim) Then
      If (E.IV < Tab^.Lo[I]) Or (E.IV > Tab^.Hi[I]) Then
        JNErr(L, 'indice ' + IStr(E.IV) + ' hors des bornes (' + IStr(Tab^.Lo[I]) + ':' + IStr(Tab^.Hi[I]) + ')');
    If Length(E.T) > 60 Then JSpill(E);
    If S <> '' Then S := S + ', ';
    S := S + E.T;
    L := JN^[L].Nx;
  End;
  If I <> Tab^.NDim Then
  Begin
    If Tab^.NDim = 0 Then JNErr(N, 'cette table n''a pas de dimension : pas d''indice')
    Else JNErr(N, IStr(Tab^.NDim) + ' indice(s) attendu(s), ' + IStr(I) + ' donn' + #130 + '(s)');
    JSubscripts := '';
    Exit;
  End;
  If S = '' Then JSubscripts := '' Else JSubscripts := '[' + S + ']';
End;

{ item de table : Tab, champ Fld ; base : designateur de la table ou du pointeur }
Procedure JTabItem(Var E : TJExp; Y : PJSym; Tab : PJTab; Fld : LongInt; Const Base : String);
Var T : PJType;
Begin
  If Fld = 0 Then T := Tab^.Elem Else T := Tab^.FldT^[Fld];
  JExpFromType(E, T);
  If Fld = 0 Then E.T := Base Else E.T := Base + '.F' + IStr(Fld);
  E.IsVar := True;
  E.Sym := Y;
  If T^.Cls = JC_C Then JMakeChr(E, T);
End;

{ X @ P : item X de l'entree pointee par P }
Procedure JDeref(Var E : TJExp; Y : PJSym; N : LongInt);
Var P : TJExp; Q, Nm : String;
Begin
  JGenExpr(JN^[N].C, Nil, P);
  If P.K <> EK_PTR Then
  Begin
    JNErr(JN^[N].C, 'pointeur attendu apr' + #138 + 's @');
    JExpInit(E); E.K := EK_INT;
    Exit;
  End;
  If (P.Ptr <> Nil) And (P.Ptr^.EntM2 <> Y^.Tab^.EntM2) Then
    JNErr(N, NameOf(Y^.Name) + ' @ : le pointeur d' + #130 + 'signe une autre sorte d''entr' + #130 + 'e');
  Q := JPtrType(Y^.Tab);
  If JNoEmit > 0 Then Nm := 'zq' Else Nm := JNewTmp(Q);
  JEmit(Nm + ' := CAST(' + Q + ', ' + P.T + ');');
  JTabItem(E, Y, Y^.Tab, Y^.Fld, Nm + '^');
End;

Procedure JDesig(N : LongInt; Y : PJSym; Var E : TJExp);
Var Sub : String; TS : PJSym;
Begin
  JExpInit(E);
  E.Sym := Y;
  Case Y^.Kind Of
    SY_ITEM, SY_CONST :
      Begin
        If JN^[N].A <> 0 Then JNErr(N, NameOf(Y^.Name) + ' n''est pas une table : pas d''indice');
        If JN^[N].C <> 0 Then JNErr(N, NameOf(Y^.Name) + ' n''est pas un item de table : pas de @');
        If Y^.CIsInt Then
        Begin
          JSetInt(E, Y^.CInt);
          JExpFromType(E, Y^.T);
          E.IsC := True;
          E.T := JIntText(Y^.CInt);
          E.Sym := Y;
          Exit;
        End;
        JExpFromType(E, Y^.T);
        E.T := Y^.M2;
        E.IsVar := Y^.Kind = SY_ITEM;
        If Y^.T^.Cls = JC_C Then JMakeChr(E, Y^.T);
      End;
    SY_STSC :
      Begin
        JSetInt(E, Y^.CInt);
        E.Cls := JC_STS; E.Sts := Y^.T^.Sts;
      End;
    SY_TABLE :
      Begin
        If JN^[N].C <> 0 Then JNErr(N, 'table ' + NameOf(Y^.Name) + ' : @ non pris en charge');
        If JN^[N].V <> 0 Then
        Begin
          { entree T(i) }
          Sub := JSubscripts(Y^.Tab, JN^[N].A, N);
          If Y^.Tab^.NFld = 0 Then
          Begin
            JTabItem(E, Y, Y^.Tab, 0, Y^.M2 + Sub);
          End
          Else
          Begin
            E.K := EK_ENT; E.Cls := JC_TAB;
            E.T := Y^.M2 + Sub;
            E.M2T := Y^.Tab^.EntM2;
            E.Ptr := Y^.Tab;
            E.IsVar := True;
          End;
        End
        Else
        Begin
          E.K := EK_ENT; E.Cls := JC_TAB;
          E.T := Y^.M2;
          E.M2T := Y^.Tab^.M2;
          E.Ptr := Y^.Tab;
          E.IsVar := True;
          If Y^.Tab^.NDim = 0 Then E.M2T := Y^.Tab^.EntM2;
        End;
      End;
    SY_TITEM :
      Begin
        If JN^[N].C <> 0 Then
        Begin
          If JN^[N].A <> 0 Then JNErr(N, NameOf(Y^.Name) + ' @ : pas d''indice avec un pointeur');
          JDeref(E, Y, N);
          Exit;
        End;
        TS := Y^.TabSym;
        If TS = Nil Then
        Begin
          JNErr(N, NameOf(Y^.Name) + ' est un item d''un TYPE de table : ' + NameOf(Y^.Name) + ' @ pointeur attendu');
          JExpInit(E); E.K := EK_INT;
          Exit;
        End;
        Sub := JSubscripts(Y^.Tab, JN^[N].A, N);
        JTabItem(E, Y, Y^.Tab, Y^.Fld, TS^.M2 + Sub);
      End;
  Else
    JNErr(N, NameOf(Y^.Name) + ' : donn' + #130 + 'e attendue');
    E.K := EK_INT;
  End;
End;

{ ---------------- fonctions predefinies ---------------- }

Function JArgN(N : LongInt) : LongInt;
Begin
  JArgN := JListLen(JN^[N].A);
End;

Function JArg(N, I : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := JN^[N].A;
  While (L <> 0) And (I > 1) Do Begin L := JN^[L].Nx; Dec(I); End;
  JArg := L;
End;

{ symbole designe par un argument (BITSIZE(X), LBOUND(T, 0)...) }
Function JArgSym(A : LongInt) : PJSym;
Begin
  JArgSym := Nil;
  If A = 0 Then Exit;
  If JN^[A].K = NX_NAME Then JArgSym := JLookup(JN^[A].S)
  Else If JN^[A].K = NX_DOT Then JArgSym := JLookup(JN^[A].S);
End;

Function JNeedArgs(N, K : LongInt; Const Nm : String) : Boolean;
Begin
  JNeedArgs := True;
  If JArgN(N) <> K Then
  Begin
    JNErr(N, Nm + ' : ' + IStr(K) + ' argument(s) attendu(s)');
    JNeedArgs := False;
  End;
End;

Function JMathCode(Const S : String) : LongInt;
Begin
  JMathCode := 0;
  If S = 'SQRT' Then JMathCode := 1
  Else If S = 'SIN' Then JMathCode := 2
  Else If S = 'COS' Then JMathCode := 3
  Else If S = 'TAN' Then JMathCode := 4
  Else If (S = 'ATAN') Or (S = 'ARCTAN') Then JMathCode := 5
  Else If S = 'EXP' Then JMathCode := 6
  Else If (S = 'LN') Or (S = 'LOG') Then JMathCode := 7
  Else If S = 'LOG10' Then JMathCode := 8
  Else If (S = 'ASIN') Or (S = 'ARCSIN') Then JMathCode := 9
  Else If (S = 'ACOS') Or (S = 'ARCCOS') Then JMathCode := 10
  Else If S = 'FLOOR' Then JMathCode := 11
  Else If (S = 'CEIL') Or (S = 'CEILING') Then JMathCode := 12;
End;

{ taille d'un symbole ou d'une formule pour BITSIZE }
Function JSizeBits(A : LongInt) : LongInt;
Var Y : PJSym; E : TJExp;
Begin
  Y := JArgSym(A);
  If (Y <> Nil) And (JN^[A].K = NX_NAME) And (JN^[A].V = 0) Then
  Begin
    Case Y^.Kind Of
      SY_ITEM, SY_CONST, SY_TITEM, SY_TYPE :
        If (Y^.T <> Nil) And (Y^.T^.Cls = JC_TAB) Then
          JSizeBits := Y^.T^.Tab^.EntBytes * 8
        Else JSizeBits := JBitSize(Y^.T);
      SY_TABLE :
        Begin
          If Y^.Tab^.NDim = 0 Then JSizeBits := Y^.Tab^.EntBytes * 8
          Else JSizeBits := -1;
        End;
    Else
      JSizeBits := 32;
    End;
    Exit;
  End;
  Inc(JNoEmit);
  JGenExpr(A, Nil, E);
  Dec(JNoEmit);
  Case E.K Of
    EK_FLT : JSizeBits := 64;
    EK_BOOL : JSizeBits := 1;
    EK_CHR : If E.IsC Then JSizeBits := E.Bits * 8 Else JSizeBits := E.Bits * 8;
  Else
    JSizeBits := E.Bits;
  End;
End;

Function JTabEntries(T : PJTab) : LongInt;
Var I, N : LongInt;
Begin
  N := 1;
  For I := 1 To T^.NDim Do N := N * (T^.Hi[I] - T^.Lo[I] + 1);
  JTabEntries := N;
End;

Function JBuiltin(N : LongInt; Want : PJType; Var E : TJExp) : Boolean;
Var S : String; A, B, C : TJExp; Y : PJSym; K, D, Sz : LongInt; T : PJTab;
Begin
  JBuiltin := True;
  S := NameOf(JN^[N].S);
  JExpInit(E);
  E.K := EK_INT; E.Cls := JC_S;
  If (S = 'ABS') And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    If A.K = EK_FLT Then Begin JFit1(A, 6); E := A; E.T := 'ABS(' + A.T + ')'; E.IsVar := False; End
    Else
    Begin
      JToInt(A, N);
      If A.IsC Then JSetInt(E, Abs(A.IV)) Else Begin JFit1(A, 6); E.T := 'ABS(' + A.T + ')'; End;
    End;
  End
  Else If (S = 'SGN') And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JFit1(A, 8);
    If A.K = EK_FLT Then E.T := 'JvSgnF(' + A.T + ')'
    Else
    Begin
      JToInt(A, N);
      If A.IsC Then
      Begin
        If A.IV > 0 Then JSetInt(E, 1) Else If A.IV < 0 Then JSetInt(E, -1) Else JSetInt(E, 0);
      End
      Else E.T := 'JvSgnI(' + A.T + ')';
    End;
  End
  Else If (S = 'MIN') Or (S = 'MAX') Then
  Begin
    If JNeedArgs(N, 2, S) Then
    Begin
      JGenExpr(JArg(N, 1), Nil, A);
      JGenExpr(JArg(N, 2), Nil, B);
      If (A.K = EK_FLT) Or (B.K = EK_FLT) Then
      Begin
        JToFlt(A, N); JToFlt(B, N); JFit2(A, B);
        E.K := EK_FLT; E.Cls := JC_F;
        If S = 'MIN' Then E.T := 'JvMinF(' + A.T + ', ' + B.T + ')' Else E.T := 'JvMaxF(' + A.T + ', ' + B.T + ')';
      End
      Else
      Begin
        JToInt(A, N); JToInt(B, N); JFit2(A, B);
        If A.IsC And B.IsC Then
        Begin
          If (S = 'MIN') = (A.IV < B.IV) Then JSetInt(E, A.IV) Else JSetInt(E, B.IV);
        End
        Else If S = 'MIN' Then E.T := 'JvMinI(' + A.T + ', ' + B.T + ')' Else E.T := 'JvMaxI(' + A.T + ', ' + B.T + ')';
      End;
    End;
  End
  Else If JMathCode(S) > 0 Then
  Begin
    If JNeedArgs(N, 1, S) Then
    Begin
      JGenExpr(JArg(N, 1), Nil, A);
      JToFlt(A, N);
      JFit1(A, 14);
      E.K := EK_FLT; E.Cls := JC_F;
      E.T := 'JvMath(' + IStr(JMathCode(S)) + ', ' + A.T + ')';
    End;
  End
  Else If (S = 'ATAN2') And JNeedArgs(N, 2, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JGenExpr(JArg(N, 2), Nil, B);
    JToFlt(A, N); JToFlt(B, N); JFit2(A, B);
    E.K := EK_FLT; E.Cls := JC_F;
    E.T := 'JvAtan2(' + A.T + ', ' + B.T + ')';
  End
  Else If ((S = 'ROUND') Or (S = 'TRUNC')) And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    If A.K = EK_FLT Then
    Begin
      JFit1(A, 10);
      If S = 'ROUND' Then E.T := 'JvRound(' + A.T + ')' Else E.T := 'JvTrunc(' + A.T + ')';
    End
    Else Begin JToInt(A, N); E := A; End;
  End
  Else If (S = 'FLOAT') And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JToFlt(A, N);
    E := A;
  End
  Else If (S = 'RANDOM') And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JToInt(A, N); JFit1(A, 8);
    E.T := 'JvRand(' + A.T + ')';
  End
  Else If S = 'CLOCK' Then
  Begin
    E.T := 'JvClock()';
  End
  Else If S = 'INEOF' Then
  Begin
    E.K := EK_BOOL; E.Bits := 1; E.Cls := JC_B;
    E.T := 'JvInEof()';
  End
  Else If (S = 'BIT') And JNeedArgs(N, 3, S) And (JCur <> Nil) And JCur^.IsDev Then
  Begin
    { JOVIAL86 et JOVCW32 : BIT(valeur, position, longueur), position depuis la droite }
    JGenExpr(JArg(N, 1), Nil, A); JToInt(A, N);
    JGenExpr(JArg(N, 2), Nil, B); JToInt(B, N);
    JGenExpr(JArg(N, 3), Nil, C); JToInt(C, N);
    JFit2(A, B); JFit2(A, C);
    E.Cls := JC_B;
    If C.IsC Then E.Bits := C.IV Else E.Bits := 32;
    If A.IsC And B.IsC And C.IsC And (B.IV >= 0) And (B.IV < 32) And (C.IV >= 1) And (C.IV <= 32) Then
    Begin
      JSetInt(E, (A.IV Shr B.IV) And JMaskOf(C.IV));
      E.Cls := JC_B; E.Bits := C.IV;
    End
    Else If C.IsC Then E.T := 'BITAND(SHR(' + A.T + ', ' + B.T + '), ' + IStr(JMaskOf(C.IV)) + ')'
    Else E.T := 'JvBitR(' + A.T + ', ' + B.T + ', ' + C.T + ')';
  End
  Else If (S = 'BIT') And JNeedArgs(N, 3, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JToInt(A, N);
    Sz := A.Bits;
    If (A.Cls <> JC_B) Then Sz := 32;
    JGenExpr(JArg(N, 2), Nil, B); JToInt(B, N);
    JGenExpr(JArg(N, 3), Nil, C); JToInt(C, N);
    If C.IsC And ((C.IV < 1) Or (C.IV > 32)) Then JNErr(N, 'BIT : longueur de 1 ' + #133 + ' 32 bits');
    If B.IsC And C.IsC And (B.IV + C.IV > Sz) Then JNErr(N, 'BIT : hors des ' + IStr(Sz) + ' bits de la formule');
    JFit2(A, B);
    JFit2(A, C);
    E.Cls := JC_B;
    If C.IsC Then E.Bits := C.IV Else E.Bits := 32;
    If A.IsC And B.IsC And C.IsC And (C.IV >= 1) And (C.IV <= 31) And (B.IV >= 0) And (B.IV + C.IV <= Sz) Then
    Begin
      If Sz - B.IV - C.IV >= 32 Then K := 0 Else K := (A.IV Shr (Sz - B.IV - C.IV)) And JMaskOf(C.IV);
      JSetInt(E, K); E.Cls := JC_B; E.Bits := C.IV;
    End
    Else
      E.T := 'JvBit(' + A.T + ', ' + IStr(Sz) + ', ' + B.T + ', ' + C.T + ')';
  End
  Else If (S = 'BYTE') And JNeedArgs(N, 3, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    If A.K <> EK_CHR Then Begin JNErr(N, 'BYTE : formule de caract' + #138 + 'res attendue'); Exit; End;
    JGenExpr(JArg(N, 2), Nil, B); JToInt(B, N);
    JGenExpr(JArg(N, 3), Nil, C); JToInt(C, N);
    If A.IsC Then ;
    JFit2(A, B); JFit2(A, C);
    If Not NoChecks And Not (B.IsC And C.IsC) Then
      JEmit('JvChkByte(' + B.T + ', ' + C.T + ', ' + A.L + ');')
    Else If B.IsC And C.IsC Then
    Begin
      D := 0;
      If (A.L <> '') And (A.L[1] In ['0'..'9']) Then Val(A.L, D, K) Else D := 99999;
      If (B.IV < 0) Or (C.IV < 0) Or (B.IV + C.IV > D) Then
        JNErr(N, 'BYTE : hors de la cha' + #140 + 'ne (' + IStr(D) + ' caract' + #138 + 'res)');
    End;
    E := A;
    E.IsC := False;
    If B.IsC And (B.IV = 0) Then E.T := A.T Else E.T := 'ADDADR(' + A.T + ', ' + B.T + ')';
    E.L := C.T;
    If C.IsC Then E.Bits := C.IV Else E.Bits := 1;
    E.IsVar := A.IsVar;
  End
  Else If ((S = 'SHIFTL') Or (S = 'SHIFTR')) And JNeedArgs(N, 2, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JToInt(A, N);
    JGenExpr(JArg(N, 2), Nil, B);
    JToInt(B, N);
    JFit2(A, B);
    E.Cls := A.Cls; E.Bits := A.Bits;
    If A.Cls <> JC_B Then E.Bits := 32;
    If S = 'SHIFTL' Then
    Begin
      If E.Bits < 32 Then E.T := 'BITAND(SHL(' + A.T + ', ' + B.T + '), ' + IStr(JMaskOf(E.Bits)) + ')'
      Else E.T := 'SHL(' + A.T + ', ' + B.T + ')';
    End
    Else E.T := 'SHR(' + A.T + ', ' + B.T + ')';
  End
  Else If (S = 'LOC') And JNeedArgs(N, 1, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    E.K := EK_PTR; E.Cls := JC_P; E.M2T := 'ADDRESS';
    If A.K = EK_CHR Then E.T := A.T
    Else If A.IsVar Then
    Begin
      JFit1(A, 6);
      E.T := 'ADR(' + A.T + ')';
      If A.K = EK_ENT Then
      Begin
        E.Ptr := A.Ptr;
        Y := JArgSym(JArg(N, 1));
      End;
    End
    Else JNErr(N, 'LOC : donn' + #130 + 'e attendue');
  End
  Else If (S = 'NEXT') And JNeedArgs(N, 2, S) Then
  Begin
    JGenExpr(JArg(N, 1), Nil, A);
    JGenExpr(JArg(N, 2), Nil, B);
    JToInt(B, N);
    JFit2(A, B);
    If A.K = EK_PTR Then
    Begin
      E := A; E.IsVar := False;
      If A.Ptr <> Nil Then K := A.Ptr^.EntBytes Else K := 1;
      E.T := 'ADDADR(' + A.T + ', (' + B.T + ') * ' + IStr(K) + ')';
    End
    Else
    Begin
      JToInt(A, N);
      E := A; E.IsVar := False;
      If A.IsC And B.IsC Then
      Begin
        JSetInt(E, A.IV + B.IV);
        E.Cls := A.Cls; E.Sts := A.Sts;
      End
      Else E.T := '(' + A.T + ' + ' + B.T + ')';
    End;
  End
  Else If ((S = 'FIRST') Or (S = 'LAST')) And JNeedArgs(N, 1, S) Then
  Begin
    Y := JArgSym(JArg(N, 1));
    If (Y <> Nil) And (Y^.T <> Nil) And (Y^.T^.Cls = JC_STS) Then
    Begin
      If S = 'FIRST' Then JSetInt(E, JStsMin(Y^.T^.Sts)) Else JSetInt(E, JStsMax(Y^.T^.Sts));
      E.Cls := JC_STS; E.Sts := Y^.T^.Sts;
    End
    Else JNErr(N, S + ' : item ou type STATUS attendu');
  End
  Else If ((S = 'BITSIZE') Or (S = 'BYTESIZE') Or (S = 'WORDSIZE')) And JNeedArgs(N, 1, S) Then
  Begin
    Y := JArgSym(JArg(N, 1));
    If (Y <> Nil) And (Y^.Kind = SY_TABLE) And (JN^[JArg(N, 1)].V = 0) Then K := JTabEntries(Y^.Tab) * Y^.Tab^.EntBytes * 8
    Else K := JSizeBits(JArg(N, 1));
    If S = 'BYTESIZE' Then K := (K + 7) Div 8
    Else If S = 'WORDSIZE' Then K := (K + 31) Div 32;
    JSetInt(E, K);
  End
  Else If ((S = 'LBOUND') Or (S = 'UBOUND')) And (JArgN(N) >= 1) And (JArgN(N) <= 2) Then
  Begin
    Y := JArgSym(JArg(N, 1));
    If (Y = Nil) Or Not ((Y^.Kind = SY_TABLE) Or ((Y^.Kind = SY_TYPE) And (Y^.Tab <> Nil))) Then
      JNErr(N, S + ' : nom de table attendu')
    Else
    Begin
      T := Y^.Tab;
      D := 0;
      If JArgN(N) = 2 Then
        If Not JConstInt(JArg(N, 2), D) Then JNErr(N, S + ' : num' + #130 + 'ro de dimension constant attendu');
      If T^.Dev Then Dec(D);
      If (D < 0) Or (D >= T^.NDim) Then
        JNErr(N, S + ' : la table a ' + IStr(T^.NDim) + ' dimension(s) (num' + #130 + 'rot' + #130 + 'es ' + #133 + ' partir de 0)')
      Else If S = 'LBOUND' Then JSetInt(E, T^.Lo[D + 1]) Else JSetInt(E, T^.Hi[D + 1]);
    End;
  End
  Else If ((S = 'NWSDEN') Or (S = 'NENT')) And JNeedArgs(N, 1, S) Then
  Begin
    Y := JArgSym(JArg(N, 1));
    If (Y = Nil) Or (Y^.Tab = Nil) Then JNErr(N, S + ' : nom de table attendu')
    Else If (S = 'NENT') Or Y^.Tab^.Dev Then JSetInt(E, JTabEntries(Y^.Tab))
    Else JSetInt(E, (Y^.Tab^.EntBytes + 3) Div 4);
  End
  Else
    JBuiltin := False;
End;

Function JIsBuiltinName(Const S : String) : Boolean;
Begin
  JIsBuiltinName := (S = 'ABS') Or (S = 'SGN') Or (S = 'MIN') Or (S = 'MAX') Or (JMathCode(S) > 0) Or
    (S = 'ATAN2') Or (S = 'ROUND') Or (S = 'TRUNC') Or (S = 'FLOAT') Or (S = 'RANDOM') Or (S = 'CLOCK') Or
    (S = 'INEOF') Or (S = 'BIT') Or (S = 'BYTE') Or (S = 'SHIFTL') Or (S = 'SHIFTR') Or (S = 'LOC') Or
    (S = 'NEXT') Or (S = 'FIRST') Or (S = 'LAST') Or (S = 'BITSIZE') Or (S = 'BYTESIZE') Or
    (S = 'WORDSIZE') Or (S = 'LBOUND') Or (S = 'UBOUND') Or (S = 'NWSDEN') Or (S = 'NENT');
End;

{ V(nom) : NX_NAME 'V' a un argument nom, sans symbole V }
Function JIsStsLit(N : LongInt) : Boolean;
Var A : LongInt;
Begin
  JIsStsLit := False;
  If (N = 0) Or (JN^[N].K <> NX_NAME) Or (NameOf(JN^[N].S) <> 'V') Then Exit;
  If JLookup(JN^[N].S) <> Nil Then Exit;
  A := JN^[N].A;
  If (A = 0) Or (JN^[A].Nx <> 0) Or (JN^[A].K <> NX_NAME) Or (JN^[A].A <> 0) Then Exit;
  JIsStsLit := True;
End;

Procedure JStsLit(N : LongInt; Want : PJType; Var E : TJExp);
Var Name, V, Cnt, V0 : LongInt; S, Found : PJSts;
Begin
  Name := JN^[JN^[N].A].S;
  JSetInt(E, 0);
  E.Cls := JC_STS;
  If (Want <> Nil) And (Want^.Cls = JC_STS) Then
  Begin
    If JStsFind(Want^.Sts, Name, V) Then
    Begin
      JSetInt(E, V); E.Cls := JC_STS; E.Sts := Want^.Sts;
      Exit;
    End;
    JNErr(N, 'V(' + NameOf(Name) + ') n''est pas une valeur de ce STATUS');
    Exit;
  End;
  Cnt := 0; Found := Nil; V0 := 0;
  S := JStsList;
  While S <> Nil Do
  Begin
    If JStsFind(S, Name, V) Then
    Begin
      If (Cnt = 0) Or (V <> V0) Then Inc(Cnt);
      If Found = Nil Then Begin Found := S; V0 := V; End;
    End;
    S := S^.Next;
  End;
  If Found = Nil Then JNErr(N, 'valeur de STATUS inconnue : V(' + NameOf(Name) + ')')
  Else
  Begin
    If Cnt > 1 Then JNErr(N, 'V(' + NameOf(Name) + ') : valeur de plusieurs STATUS, pr' + #130 + 'ciser par le contexte');
    JSetInt(E, V0); E.Cls := JC_STS; E.Sts := Found;
  End;
End;

{ ---------------- conversions (* type *)(x) ---------------- }

Procedure JConvert(N : LongInt; Var E : TJExp);
Var T : PJType; A : TJExp; Nm : String;
Begin
  T := JResolveType(JN^[N].A, 0);
  JGenExpr(JN^[N].B, T, A);
  JExpInit(E);
  Case T^.Cls Of
    JC_S, JC_U, JC_STS :
      Begin
        If (A.K = EK_FLT) And T^.Rnd Then
        Begin
          JFit1(A, 10);
          A.T := 'JvRound(' + A.T + ')'; A.K := EK_INT;
        End
        Else If A.K = EK_CHR Then
        Begin
          JFit1(A, 20);
          A.T := 'JvCtoI(' + A.T + ', ' + A.L + ')'; A.K := EK_INT; A.IsC := False;
        End
        Else JToInt(A, N);
        E := A;
        E.Cls := T^.Cls; E.Bits := 32; E.Sts := T^.Sts; E.IsVar := False;
      End;
    JC_B :
      Begin
        If A.K = EK_CHR Then
        Begin
          JFit1(A, 20);
          A.T := 'JvCtoB(' + A.T + ', ' + A.L + ')'; A.K := EK_INT; A.IsC := False;
        End;
        JToInt(A, N);
        E := A; E.IsVar := False;
        E.Cls := JC_B; E.Bits := T^.Size;
        If T^.Size < 32 Then
        Begin
          If A.IsC Then JSetInt(E, A.IV And JMaskOf(T^.Size))
          Else Begin JFit1(A, 20); E.T := 'BITAND(' + A.T + ', ' + IStr(JMaskOf(T^.Size)) + ')'; End;
          E.Cls := JC_B; E.Bits := T^.Size;
        End;
      End;
    JC_F, JC_A :
      Begin
        JToFlt(A, N);
        E := A; E.Cls := T^.Cls;
      End;
    JC_C :
      Begin
        If JNoEmit > 0 Then Nm := 'zc' Else Nm := JNewTmp(T^.M2);
        If A.K = EK_CHR Then
          JEmit('JvAsgC(ADR(' + Nm + '), ' + IStr(T^.Size) + ', ' + A.T + ', ' + A.L + ');')
        Else If A.K = EK_FLT Then
          JEmit('JvFtoC(' + A.T + ', ADR(' + Nm + '), ' + IStr(T^.Size) + ');')
        Else
        Begin
          JToInt(A, N);
          If A.Cls = JC_B Then
            JEmit('JvBtoC(' + A.T + ', ' + IStr(A.Bits) + ', ADR(' + Nm + '), ' + IStr(T^.Size) + ');')
          Else
            JEmit('JvItoC(' + A.T + ', ADR(' + Nm + '), ' + IStr(T^.Size) + ');');
        End;
        E.K := EK_CHR; E.Cls := JC_C;
        E.T := 'ADR(' + Nm + ')'; E.L := IStr(T^.Size); E.Bits := T^.Size;
      End;
    JC_P :
      Begin
        If A.K = EK_PTR Then E := A
        Else
        Begin
          JToInt(A, N);
          E.T := 'CAST(ADDRESS, ' + A.T + ')';
        End;
        E.K := EK_PTR; E.Cls := JC_P; E.Ptr := T^.Tab; E.IsVar := False; E.M2T := 'ADDRESS';
      End;
  Else
    JNErr(N, 'conversion non prise en charge');
    E := A;
  End;
End;

{ ---------------- operateurs ---------------- }

Function JRelText(Op : LongInt) : String;
Begin
  Case Op Of
    OP_EQ : JRelText := ' = ';
    OP_NE : JRelText := ' # ';
    OP_LT : JRelText := ' < ';
    OP_GT : JRelText := ' > ';
    OP_LE : JRelText := ' <= ';
  Else
    JRelText := ' >= ';
  End;
End;

Function JRelFold(Op, A, B : LongInt) : Boolean;
Begin
  Case Op Of
    OP_EQ : JRelFold := A = B;
    OP_NE : JRelFold := A <> B;
    OP_LT : JRelFold := A < B;
    OP_GT : JRelFold := A > B;
    OP_LE : JRelFold := A <= B;
  Else
    JRelFold := A >= B;
  End;
End;

Function JIPow(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 1;
  While B > 0 Do Begin R := R * A; Dec(B); End;
  JIPow := R;
End;

Procedure JBinary(N : LongInt; Var E : TJExp);
Var Op : LongInt; A, B : TJExp; V : LongInt; WantT : PJType; Tmp : TJType;
Begin
  Op := JN^[N].V;
  JExpInit(E);
  { V(x) d'un cote : le type de STATUS vient de l'autre }
  If (Op In [OP_EQ..OP_GE]) And JIsStsLit(JN^[N].A) And Not JIsStsLit(JN^[N].B) Then
  Begin
    JGenExpr(JN^[N].B, Nil, B);
    WantT := Nil;
    If (B.Cls = JC_STS) And (B.Sts <> Nil) Then
    Begin
      FillChar(Tmp, SizeOf(Tmp), 0);
      Tmp.Cls := JC_STS; Tmp.Sts := B.Sts;
      WantT := @Tmp;
    End;
    JGenExpr(JN^[N].A, WantT, A);
  End
  Else
  Begin
    JGenExpr(JN^[N].A, Nil, A);
    WantT := Nil;
    If (A.Cls = JC_STS) And (A.Sts <> Nil) Then
    Begin
      FillChar(Tmp, SizeOf(Tmp), 0);
      Tmp.Cls := JC_STS; Tmp.Sts := A.Sts;
      WantT := @Tmp;
    End;
    JGenExpr(JN^[N].B, WantT, B);
  End;
  Case Op Of
    OP_ADD, OP_SUB, OP_MUL, OP_DIV, OP_MOD, OP_POW :
      Begin
        If (A.K = EK_CHR) Or (B.K = EK_CHR) Or (A.K = EK_ENT) Or (B.K = EK_ENT) Then
        Begin
          JNErr(N, 'op' + #130 + 'ration arithm' + #130 + 'tique sur des caract' + #138 + 'res ou une table');
          JSetInt(E, 0);
          Exit;
        End;
        If (A.K = EK_PTR) And (Op In [OP_ADD, OP_SUB]) Then
        Begin
          JToInt(B, N); JFit2(A, B);
          E := A; E.IsVar := False;
          If Op = OP_ADD Then E.T := 'ADDADR(' + A.T + ', ' + B.T + ')' Else E.T := 'SUBADR(' + A.T + ', ' + B.T + ')';
          Exit;
        End;
        If (A.K = EK_FLT) Or (B.K = EK_FLT) Then
        Begin
          JToFlt(A, N);
          If (Op = OP_POW) And (B.K <> EK_FLT) Then JToInt(B, N) Else JToFlt(B, N);
          JFit2(A, B);
          E.K := EK_FLT; E.Cls := JC_F; E.M2T := 'LONGREAL';
          Case Op Of
            OP_ADD : E.T := '(' + A.T + ' + ' + B.T + ')';
            OP_SUB : E.T := '(' + A.T + ' - ' + B.T + ')';
            OP_MUL : E.T := '(' + A.T + ' * ' + B.T + ')';
            OP_DIV : E.T := 'JvDivF(' + A.T + ', ' + B.T + ')';
            OP_MOD : E.T := 'JvModF(' + A.T + ', ' + B.T + ')';
          Else
            If B.K = EK_INT Then E.T := 'JvPowFI(' + A.T + ', ' + B.T + ')'
            Else E.T := 'JvPowF(' + A.T + ', ' + B.T + ')';
          End;
          Exit;
        End;
        JToInt(A, N); JToInt(B, N);
        E.K := EK_INT; E.Cls := JC_S; E.M2T := 'INTEGER';
        If (A.Cls = JC_U) And (B.Cls = JC_U) Then E.Cls := JC_U;
        If A.IsC And B.IsC Then
        Begin
          Case Op Of
            OP_ADD : Begin JSetInt(E, A.IV + B.IV); Exit; End;
            OP_SUB : Begin JSetInt(E, A.IV - B.IV); Exit; End;
            OP_MUL : Begin JSetInt(E, A.IV * B.IV); Exit; End;
            OP_DIV, OP_MOD :
              If B.IV <> 0 Then
              Begin
                If Op = OP_DIV Then V := A.IV Div B.IV Else V := A.IV Mod B.IV;
                JSetInt(E, V);
                Exit;
              End
              Else JNErr(N, 'division par z' + #130 + 'ro');
            OP_POW :
              If (B.IV >= 0) And (B.IV <= 31) Then Begin JSetInt(E, JIPow(A.IV, B.IV)); Exit; End;
          End;
        End;
        JFit2(A, B);
        Case Op Of
          OP_ADD : E.T := '(' + A.T + ' + ' + B.T + ')';
          OP_SUB : E.T := '(' + A.T + ' - ' + B.T + ')';
          OP_MUL : E.T := '(' + A.T + ' * ' + B.T + ')';
          OP_DIV : E.T := 'JvDivI(' + A.T + ', ' + B.T + ')';
          OP_MOD : E.T := 'JvModI(' + A.T + ', ' + B.T + ')';
        Else
          E.T := 'JvPowI(' + A.T + ', ' + B.T + ')';
        End;
      End;
    OP_EQ, OP_NE, OP_LT, OP_GT, OP_LE, OP_GE :
      Begin
        E.K := EK_BOOL; E.Cls := JC_B; E.Bits := 1; E.M2T := 'BOOLEAN';
        If (A.K = EK_CHR) Or (B.K = EK_CHR) Then
        Begin
          If (A.K <> EK_CHR) Or (B.K <> EK_CHR) Then
          Begin
            JNErr(N, 'comparaison d''une cha' + #140 + 'ne avec une autre sorte de valeur');
            E.T := 'FALSE';
            Exit;
          End;
          JFit2(A, B);
          E.T := '(JvCmpC(' + A.T + ', ' + A.L + ', ' + B.T + ', ' + B.L + ')' + JRelText(Op) + '0)';
          Exit;
        End;
        If (A.K = EK_PTR) Or (B.K = EK_PTR) Then
        Begin
          If Not (Op In [OP_EQ, OP_NE]) Then JNErr(N, 'seuls = et <> comparent des pointeurs');
          JFit2(A, B);
          E.T := '(' + A.T + JRelText(Op) + B.T + ')';
          Exit;
        End;
        If (A.K = EK_ENT) Or (B.K = EK_ENT) Then
        Begin
          JNErr(N, 'comparaison de tables ou d''entr' + #130 + 'es non prise en charge');
          E.T := 'FALSE';
          Exit;
        End;
        If (A.K = EK_FLT) Or (B.K = EK_FLT) Then
        Begin
          JToFlt(A, N); JToFlt(B, N);
        End
        Else If (A.K = EK_BOOL) And (B.K = EK_BOOL) And (Op In [OP_EQ, OP_NE]) Then
        Begin
          { comparaison de deux booleens }
        End
        Else
        Begin
          JToInt(A, N); JToInt(B, N);
          If A.IsC And B.IsC Then
          Begin
            If JRelFold(Op, A.IV, B.IV) Then E.T := 'TRUE' Else E.T := 'FALSE';
            E.IsC := True;
            If JRelFold(Op, A.IV, B.IV) Then E.IV := 1 Else E.IV := 0;
            Exit;
          End;
        End;
        JFit2(A, B);
        E.T := '(' + A.T + JRelText(Op) + B.T + ')';
      End;
    OP_AND, OP_OR, OP_XOR, OP_EQV :
      Begin
        If (A.K = EK_BOOL) And (B.K = EK_BOOL) And Not (A.IsC And B.IsC) Then
        Begin
          JFit2(A, B);
          E.K := EK_BOOL; E.Cls := JC_B; E.Bits := 1; E.M2T := 'BOOLEAN';
          Case Op Of
            OP_AND : E.T := '(' + A.T + ' AND ' + B.T + ')';
            OP_OR : E.T := '(' + A.T + ' OR ' + B.T + ')';
            OP_XOR : E.T := '(' + A.T + ' # ' + B.T + ')';
          Else
            E.T := '(' + A.T + ' = ' + B.T + ')';
          End;
          Exit;
        End;
        If (A.K = EK_BOOL) And Not A.IsC And (B.K = EK_INT) And B.IsC And (B.Bits = 1) Then JToBool(B, N);
        JToInt(A, N); JToInt(B, N);
        E.K := EK_INT; E.Cls := JC_B; E.M2T := 'INTEGER';
        If A.Bits > B.Bits Then E.Bits := A.Bits Else E.Bits := B.Bits;
        If (A.Cls <> JC_B) Or (B.Cls <> JC_B) Then
        Begin
          If (A.Cls <> JC_B) And (B.Cls = JC_B) Then E.Bits := B.Bits
          Else If (B.Cls <> JC_B) And (A.Cls = JC_B) Then E.Bits := A.Bits
          Else E.Bits := 32;
        End;
        If A.IsC And B.IsC Then
        Begin
          Case Op Of
            OP_AND : V := A.IV And B.IV;
            OP_OR : V := A.IV Or B.IV;
            OP_XOR : V := A.IV Xor B.IV;
          Else
            V := (Not (A.IV Xor B.IV)) And JMaskOf(E.Bits);
          End;
          JSetInt(E, V); E.Cls := JC_B;
          If A.Bits > B.Bits Then E.Bits := A.Bits Else E.Bits := B.Bits;
          Exit;
        End;
        JFit2(A, B);
        Case Op Of
          OP_AND : E.T := 'BITAND(' + A.T + ', ' + B.T + ')';
          OP_OR : E.T := 'BITOR(' + A.T + ', ' + B.T + ')';
          OP_XOR : E.T := 'BITXOR(' + A.T + ', ' + B.T + ')';
        Else
          E.T := 'BITXOR(BITXOR(' + A.T + ', ' + B.T + '), ' + IStr(JMaskOf(E.Bits)) + ')';
        End;
      End;
  End;
End;

Procedure JUnaryOp(N : LongInt; Want : PJType; Var E : TJExp);
Var A : TJExp;
Begin
  JGenExpr(JN^[N].A, Want, A);
  Case JN^[N].V Of
    OP_NEG, OP_POS :
      Begin
        If A.K = EK_FLT Then
        Begin
          E := A; E.IsVar := False;
          If JN^[N].V = OP_NEG Then Begin JFit1(A, 4); E.T := '(-' + A.T + ')'; End;
        End
        Else
        Begin
          JToInt(A, N);
          E := A; E.IsVar := False;
          If JN^[N].V = OP_NEG Then
          Begin
            If A.IsC Then JSetInt(E, -A.IV)
            Else Begin JFit1(A, 4); E.T := '(-' + A.T + ')'; E.Cls := JC_S; End;
          End;
        End;
      End;
    OP_NOT :
      Begin
        If A.K = EK_BOOL Then
        Begin
          E := A;
          If A.IsC Then
          Begin
            E.IV := 1 - A.IV;
            If E.IV <> 0 Then E.T := 'TRUE' Else E.T := 'FALSE';
          End
          Else Begin JFit1(A, 8); E.T := '(NOT ' + A.T + ')'; End;
          Exit;
        End;
        JToInt(A, N);
        E := A; E.IsVar := False;
        If A.Cls <> JC_B Then E.Bits := 32;
        E.Cls := JC_B;
        If A.IsC Then
        Begin
          JSetInt(E, (Not A.IV) And JMaskOf(E.Bits));
          E.Cls := JC_B;
          If A.Cls = JC_B Then E.Bits := A.Bits Else E.Bits := 32;
        End
        Else Begin JFit1(A, 24); E.T := 'BITXOR(' + A.T + ', ' + IStr(JMaskOf(E.Bits)) + ')'; End;
      End;
  End;
End;

{ ---------------- formule ---------------- }

Procedure JGenExpr(N : LongInt; Want : PJType; Var E : TJExp);
Var Y : PJSym; Ofs : LongInt; S : String; F : LongInt; T : PJSym;
Begin
  JExpInit(E);
  If N = 0 Then Begin E.K := EK_NONE; Exit; End;
  Case JN^[N].K Of
    NX_INT : JSetInt(E, JN^[N].V);
    NX_REAL :
      Begin
        E.K := EK_FLT; E.Cls := JC_F; E.M2T := 'LONGREAL';
        E.T := SLitStr(JN^[N].V);
      End;
    NX_STR :
      Begin
        E.K := EK_CHR; E.Cls := JC_C;
        Ofs := JPoolAdd(JN^[N].V);
        E.T := JPoolAddr(Ofs);
        E.L := IStr(SLitLen^[JN^[N].V]);
        E.Bits := SLitLen^[JN^[N].V];
        E.IsC := True;
        { un seul caractere utilise comme entier : son code }
      End;
    NX_BITS :
      Begin
        JSetInt(E, JN^[N].V);
        E.Cls := JC_B; E.Bits := JN^[N].A;
      End;
    NX_NULL :
      Begin
        E.K := EK_PTR; E.Cls := JC_P; E.T := 'NIL'; E.M2T := 'ADDRESS';
      End;
    NX_BIN : JBinary(N, E);
    NX_UN : JUnaryOp(N, Want, E);
    NX_CONV : JConvert(N, E);
    NX_DOT :
      Begin
        T := JLookup(JN^[N].S);
        F := JN^[N].A;
        If (T = Nil) Or (T^.Kind <> SY_TABLE) Then
        Begin
          JNErr(N, NameOf(JN^[N].S) + ' : table attendue avant le point');
          JSetInt(E, 0);
          Exit;
        End;
        Y := Nil;
        For Ofs := 1 To T^.Tab^.NFld Do
          If T^.Tab^.FldN^[Ofs] = JN^[F].S Then
          Begin
            S := JSubscripts(T^.Tab, JN^[F].A, F);
            JTabItem(E, T, T^.Tab, Ofs, T^.M2 + S);
            Exit;
          End;
        JNErr(N, NameOf(JN^[F].S) + ' n''est pas un item de la table ' + NameOf(JN^[N].S));
        JSetInt(E, 0);
      End;
    NX_NAME :
      Begin
        Y := JLookup(JN^[N].S);
        If Y = Nil Then
        Begin
          If JIsStsLit(N) Then Begin JStsLit(N, Want, E); Exit; End;
          If JBuiltin(N, Want, E) Then Exit;
          JNErr(N, 'nom inconnu : ' + NameOf(JN^[N].S));
          JSetInt(E, 0);
          E.IsC := False;
          Exit;
        End;
        If Y^.Kind = SY_PROC Then
        Begin
          { dans sa propre fonction, le nom seul designe le resultat }
          If (JN^[N].V = 0) And (Y^.Proc = JCur) And (JCur^.RetT <> Nil) Then
          Begin
            JExpFromType(E, JCur^.RetT);
            E.T := 'res';
            E.IsVar := True;
            Exit;
          End;
          If Y^.Proc^.RetT = Nil Then
          Begin
            JNErr(N, NameOf(Y^.Name) + ' est une proc' + #130 + 'dure, pas une fonction');
            JSetInt(E, 0);
            Exit;
          End;
          JExpFromType(E, Y^.Proc^.RetT);
          E.T := JCallText(Y, N, True);
          Exit;
        End;
        If Y^.Kind = SY_TYPE Then
        Begin
          JNErr(N, NameOf(Y^.Name) + ' est un type');
          JSetInt(E, 0);
          Exit;
        End;
        JDesig(N, Y, E);
      End;
  Else
    JNErr(N, 'formule attendue');
    JSetInt(E, 0);
  End;
End;

{ ---------------- appels ---------------- }

Function JCallText(Y : PJSym; N : LongInt; IsFunc : Boolean) : String;
Var P : PJProc; I, NIn, NOut, L, K, Pass : LongInt; Args : Array[1..JMAX_PAR] Of String[255];
    ArgT : Array[1..JMAX_PAR] Of String[31];
    E : TJExp; F : PJSym; S, Nm : String; Total : LongInt; Outs : Boolean;
Begin
  P := Y^.Proc;
  JCallText := P^.M2;
  If Not P^.Resolved Then JResolveProc(P);
  If P^.IsRef Then JNErr(N, 'REF PROC ' + NameOf(Y^.Name) + ' : aucune d' + #130 + 'finition (DEF PROC ou PROC) dans les modules compil' + #130 + 's');
  NIn := 0; NOut := 0;
  For I := 1 To P^.NPar Do If P^.ParOut[I] Then Inc(NOut) Else Inc(NIn);
  If (JListLen(JN^[N].A) <> NIn) Or (JListLen(JN^[N].B) <> NOut) Then
  Begin
    If NOut > 0 Then
      JNErr(N, NameOf(Y^.Name) + ' : ' + IStr(NIn) + ' argument(s) d''entr' + #130 + 'e et ' + IStr(NOut) + ' de sortie attendus')
    Else
      JNErr(N, NameOf(Y^.Name) + ' : ' + IStr(NIn) + ' argument(s) attendu(s)');
    Exit;
  End;
  K := 0;
  For Pass := 0 To 1 Do
  Begin
    Outs := Pass = 1;
    If Outs Then L := JN^[N].B Else L := JN^[N].A;
    For I := 1 To P^.NPar Do
    Begin
      If P^.ParOut[I] <> Outs Then Continue;
      F := P^.Par[I];
      JGenExpr(L, F^.T, E);
      If F^.Kind = SY_TABLE Then
      Begin
        If (E.K <> EK_ENT) Or (E.M2T <> F^.Tab^.M2) Then
          JNErr(L, 'argument ' + IStr(I) + ' : table de m' + #138 + 'me forme que ' + NameOf(F^.Name) + ' attendue')
        Else If Not E.IsVar Then JNErr(L, 'argument ' + IStr(I) + ' : table attendue');
      End
      Else If Outs Then
      Begin
        If Not E.IsVar Or (E.K = EK_CHR) And (E.T = '') Then
          JNErr(L, 'argument de sortie ' + NameOf(F^.Name) + ' : variable attendue')
        Else If E.K = EK_CHR Then
        Begin
          { ADR(x) -> x }
          If (Copy(E.T, 1, 4) = 'ADR(') And (E.L = IStr(F^.T^.Size)) Then E.T := Copy(E.T, 5, Length(E.T) - 5)
          Else JNErr(L, 'argument de sortie ' + NameOf(F^.Name) + ' : item C ' + IStr(F^.T^.Size) + ' attendu');
        End
        Else If E.M2T <> F^.T^.M2 Then
          JNErr(L, 'argument de sortie ' + NameOf(F^.Name) + ' : type diff' + #130 + 'rent (' + F^.T^.M2 + ' attendu)');
      End
      Else
      Begin
        Case F^.T^.Cls Of
          JC_F, JC_A : JToFlt(E, L);
          JC_C :
            Begin
              If E.K <> EK_CHR Then JNErr(L, 'argument ' + NameOf(F^.Name) + ' : cha' + #140 + 'ne attendue')
              Else
              Begin
                If JNoEmit > 0 Then Nm := 'zc' Else Nm := JNewTmp(F^.T^.M2);
                JEmit('JvAsgC(ADR(' + Nm + '), ' + IStr(F^.T^.Size) + ', ' + E.T + ', ' + E.L + ');');
                E.T := Nm;
              End;
            End;
          JC_P :
            If E.K <> EK_PTR Then JNErr(L, 'argument ' + NameOf(F^.Name) + ' : pointeur attendu');
        Else
          JToInt(E, L);
          If (F^.T^.Cls = JC_B) And (F^.T^.Size < 32) And Not E.IsC Then
          Begin
            JFit1(E, 20);
            E.T := 'BITAND(' + E.T + ', ' + IStr(JMaskOf(F^.T^.Size)) + ')';
          End
          Else If (F^.T^.Cls = JC_B) And E.IsC Then E.T := JIntText(E.IV And JMaskOf(F^.T^.Size));
        End;
      End;
      Inc(K);
      Args[K] := E.T;
      ArgT[K] := '';
      If Not Outs And (F^.Kind <> SY_TABLE) Then
        Case E.K Of
          EK_INT : ArgT[K] := 'INTEGER';
          EK_FLT : ArgT[K] := 'LONGREAL';
          EK_PTR : ArgT[K] := 'ADDRESS';
        End;
      L := JN^[L].Nx;
    End;
  End;
  { longueur : les arguments longs passent par des temporaires }
  Total := Length(P^.M2) + 2;
  For I := 1 To K Do Total := Total + Length(Args[I]) + 2;
  If Total > JSPILLMAX Then
    For I := 1 To K Do
      If (Length(Args[I]) > 12) And (Total > JSPILLMAX) And (ArgT[I] <> '') Then
      Begin
        Total := Total - Length(Args[I]);
        Nm := JNewTmp(ArgT[I]);
        Total := Total + Length(Nm);
        JEmit(Nm + ' := ' + Args[I] + ';');
        Args[I] := Nm;
      End;
  If Total > 250 Then JNErr(N, 'appel trop long (arguments) : simplifier les formules');
  S := P^.M2;
  If (K > 0) Or IsFunc Then
  Begin
    S := S + '(';
    For I := 1 To K Do
    Begin
      If I > 1 Then S := S + ', ';
      If Length(S) + Length(Args[I]) < 250 Then S := S + Args[I];
    End;
    S := S + ')';
  End;
  JCallText := S;
End;
{ ==================================================================== }
{ Partie J5 - Jovial : instructions, sous-programmes, module Modula-2  }
{ ==================================================================== }
{ Les boucles (WHILE, FOR, DO ... UNTIL) deviennent des LOOP Modula-2  }
{ dont la condition est evaluee en tete (EXIT de Jovial = EXIT de      }
{ Modula-2) ; CASE devient une suite de IF (FALLTHRU : drapeau) ;      }
{ GOTO et les etiquettes passent par l'extension GOTO / LABEL du       }
{ moteur (saut dans la procedure, partie 6). Une PROC est une          }
{ PROCEDURE Modula-2 : parametres d'entree par valeur (les tables par  }
{ adresse), parametres de sortie (apres :) par adresse (VAR) ; une     }
{ fonction (type apres les parametres) range son resultat dans res     }
{ (affectation au nom de la fonction). Le programme principal est la   }
{ procedure appelee par le corps du module, apres la reserve des       }
{ chaines et les valeurs initiales des variables du module.            }
{ ==================================================================== }

Var
  JLoopDepth : LongInt;
  JProcCount : LongInt;
  Exp_Dummy : TJExp;

Procedure BufAppendJ(Var D, S : TBuf);
Begin
  If S.Len <= 0 Then Exit;
  BufNeed(D, S.Len);
  Move(S.P^[0], D.P^[D.Len], S.Len);
  D.Len := D.Len + S.Len;
End;

Procedure JGenStmts(L : LongInt); Forward;

{ ---------------- affectation ---------------- }

{ range E dans le designateur D }
Procedure JStore(Var D : TJExp; Var E : TJExp; T : PJType; N : LongInt);
Var Cls : LongInt;
Begin
  If E.K = EK_NONE Then Exit;
  Cls := JC_S;
  If T <> Nil Then Cls := T^.Cls;
  Case D.K Of
    EK_CHR :
      Begin
        If E.K <> EK_CHR Then
        Begin
          JNErr(N, 'affectation d''une formule non caract' + #138 + 're ' + #133 + ' un item C (conversion (* C n *) attendue)');
          Exit;
        End;
        JFit2(D, E);
        JEmit('JvAsgC(' + D.T + ', ' + D.L + ', ' + E.T + ', ' + E.L + ');');
      End;
    EK_INT :
      Begin
        If E.K = EK_CHR Then
        Begin
          JNErr(N, 'affectation d''une cha' + #140 + 'ne ' + #133 + ' un item num' + #130 + 'rique');
          Exit;
        End;
        If E.K = EK_PTR Then Begin JNErr(N, 'affectation d''un pointeur ' + #133 + ' un item non P'); Exit; End;
        If E.K = EK_ENT Then Begin JNErr(N, 'affectation d''une table ' + #133 + ' un item'); Exit; End;
        If (E.K = EK_FLT) And (T <> Nil) And T^.Rnd Then
        Begin
          JFit1(E, 10);
          E.T := 'JvRound(' + E.T + ')'; E.K := EK_INT;
        End;
        JToInt(E, N);
        If (Cls = JC_B) And (T^.Size < 32) Then
        Begin
          If E.IsC Then E.T := JIntText(E.IV And JMaskOf(T^.Size))
          Else If (E.Cls <> JC_B) Or (E.Bits > T^.Size) Then
          Begin
            JFit1(E, 24);
            E.T := 'BITAND(' + E.T + ', ' + IStr(JMaskOf(T^.Size)) + ')';
          End;
        End;
        If (Cls = JC_STS) And (E.Cls = JC_STS) And (E.Sts <> Nil) And (T^.Sts <> Nil) And (E.Sts <> T^.Sts) Then
          JNWarn(N, 'valeur d''un autre STATUS');
        JFit2(D, E);
        JEmit(D.T + ' := ' + E.T + ';');
      End;
    EK_FLT :
      Begin
        If Not (E.K In [EK_INT, EK_FLT, EK_BOOL]) Then
        Begin
          JNErr(N, 'formule num' + #130 + 'rique attendue');
          Exit;
        End;
        JToFlt(E, N);
        JFit2(D, E);
        JEmit(D.T + ' := ' + E.T + ';');
      End;
    EK_PTR :
      Begin
        If E.K <> EK_PTR Then Begin JNErr(N, 'pointeur attendu (LOC(x) ou NULL)'); Exit; End;
        JFit2(D, E);
        JEmit(D.T + ' := ' + E.T + ';');
      End;
    EK_ENT :
      Begin
        If (E.K <> EK_ENT) Or (E.M2T <> D.M2T) Then
        Begin
          JNErr(N, 'affectation de tables ou d''entr' + #130 + 'es de formes diff' + #130 + 'rentes');
          Exit;
        End;
        JFit2(D, E);
        JEmit(D.T + ' := ' + E.T + ';');
      End;
  End;
End;

Function JTargetType(Var D : TJExp) : PJType;
Begin
  JTargetType := Nil;
  If D.Sym = Nil Then Exit;
  Case D.Sym^.Kind Of
    SY_ITEM, SY_CONST : JTargetType := D.Sym^.T;
    SY_TITEM : JTargetType := D.Sym^.T;
    SY_TABLE : If D.Sym^.Tab^.NFld = 0 Then JTargetType := D.Sym^.Tab^.Elem;
  End;
End;

{ cible d'une affectation : designateur, resultat, BIT(...) ou BYTE(...) }
Procedure JAssignTo(T : LongInt; Var E : TJExp; RhsN : LongInt);
Var D, A, B, C, V : TJExp; Y : PJSym; S : String; Ty : PJType; Sz : LongInt;
Begin
  If JN^[T].K = NX_NAME Then
  Begin
    Y := JLookup(JN^[T].S);
    S := NameOf(JN^[T].S);
    If (Y <> Nil) And (Y^.Kind = SY_PROC) And (Y^.Proc = JCur) And (JCur^.RetT <> Nil) And (JN^[T].V = 0) Then
    Begin
      JExpInit(D);
      JExpFromType(D, JCur^.RetT);
      D.T := 'res';
      D.IsVar := True;
      JStore(D, E, JCur^.RetT, T);
      Exit;
    End;
    If (Y = Nil) And (S = 'BIT') And (JArgN(T) = 3) Then
    Begin
      JGenExpr(JArg(T, 1), Nil, A);
      If (A.K <> EK_INT) Or Not A.IsVar Then Begin JNErr(T, 'BIT(...) = : item de bits attendu'); Exit; End;
      Sz := A.Bits;
      If A.Cls <> JC_B Then Sz := 32;
      JGenExpr(JArg(T, 2), Nil, B); JToInt(B, T);
      JGenExpr(JArg(T, 3), Nil, C); JToInt(C, T);
      V := E;
      JToInt(V, T);
      JSpill(V);
      JFit2(B, C);
      If Length(A.T) * 2 + Length(B.T) + Length(C.T) > 200 Then JNErr(T, 'BIT(...) = : formules trop longues');
      JEmit(A.T + ' := JvSetBit(' + A.T + ', ' + IStr(Sz) + ', ' + B.T + ', ' + C.T + ', ' + V.T + ');');
      Exit;
    End;
    If (Y = Nil) And (S = 'BYTE') And (JArgN(T) = 3) Then
    Begin
      JGenExpr(T, Nil, D);
      If (D.K <> EK_CHR) Or Not D.IsVar Then Begin JNErr(T, 'BYTE(...) = : item C attendu'); Exit; End;
      JStore(D, E, Nil, T);
      Exit;
    End;
  End;
  JGenExpr(T, Nil, D);
  If Not D.IsVar Then
  Begin
    If (D.Sym <> Nil) And (D.Sym^.Kind = SY_CONST) Then JNErr(T, 'affectation ' + #133 + ' une constante')
    Else JNErr(T, 'cible d''affectation attendue (item, table, BIT ou BYTE)');
    Exit;
  End;
  Ty := JTargetType(D);
  JStore(D, E, Ty, T);
End;

Procedure JAssignStmt(N : LongInt);
Var E, D : TJExp; T, Cnt : LongInt; Want : PJType; Y : PJSym;
Begin
  T := JN^[N].A;
  Cnt := JListLen(T);
  { type de la premiere cible : contexte des V(...) }
  Want := Nil;
  If JN^[T].K = NX_NAME Then
  Begin
    Y := JLookup(JN^[T].S);
    If Y <> Nil Then
    Begin
      If Y^.Kind In [SY_ITEM, SY_TITEM, SY_CONST] Then Want := Y^.T
      Else If (Y^.Kind = SY_PROC) And (Y^.Proc <> Nil) Then Want := Y^.Proc^.RetT
      Else If (Y^.Kind = SY_TABLE) And (Y^.Tab^.NFld = 0) Then Want := Y^.Tab^.Elem;
    End;
  End;
  JGenExpr(JN^[N].B, Want, E);
  If (Cnt > 1) And Not E.IsC Then JSpill(E);
  While T <> 0 Do
  Begin
    D := E;
    JAssignTo(T, D, JN^[N].B);
    T := JN^[T].Nx;
  End;
End;

{ ---------------- conditions ---------------- }

Function JCond(N : LongInt) : String;
Var E : TJExp;
Begin
  JGenExpr(N, Nil, E);
  JToBool(E, N);
  JFit1(E, 30);
  JCond := E.T;
End;

{ ---------------- boucles ---------------- }

Procedure JGWhile(N : LongInt);
Var C : String;
Begin
  JEmit('LOOP');
  Inc(JInd);
  C := JCond(JN^[N].A);
  If C <> 'TRUE' Then JEmit('IF NOT ' + C + ' THEN EXIT END;');
  Inc(JLoopDepth);
  JGenStmts(JN^[N].B);
  Dec(JLoopDepth);
  Dec(JInd);
  JEmit('END;');
End;

Procedure JRepeatStmt(N : LongInt);
Var C : String;
Begin
  JEmit('LOOP');
  Inc(JInd);
  Inc(JLoopDepth);
  JGenStmts(JN^[N].A);
  Dec(JLoopDepth);
  C := JCond(JN^[N].B);
  JEmit('IF ' + C + ' THEN EXIT END;');
  Dec(JInd);
  JEmit('END;');
End;

Procedure JGFor(N : LongInt);
Var V, I, St, Lim, Nx : TJExp; Y : PJSym; Nm, StepT, LimT, C, ByStr : String; S : String;
    VN, Kind : LongInt; T : PJType; StepC : Boolean; StepV : LongInt;
Begin
  VN := JN^[N].A;
  Y := JLookup(JN^[VN].S);
  If Y = Nil Then
  Begin
    { variable de controle d'une lettre : declaree implicitement (MIL-STD-1589C) }
    JGenExpr(JN^[N].B, Nil, I);
    If I.K = EK_FLT Then T := JTyFlt Else T := JTyInt;
    Y := JDeclare(JN^[VN].S, SY_ITEM, VN);
    Y^.T := T;
    Y^.M2 := JNewVarName;
    BufStr(JCur^.Vars, '  ' + Y^.M2 + ' : ' + T^.M2 + ';   (* ' + NameOf(JN^[VN].S) + ' (FOR) *)');
    BufB(JCur^.Vars, 10);
    If Length(NameOf(JN^[VN].S)) > 1 Then
      JNWarn(VN, 'variable de contr' + #147 + 'le ' + NameOf(JN^[VN].S) + ' non d' + #130 + 'clar' + #130 + 'e (d' + #130 + 'clar' + #130 + 'e implicitement)');
  End;
  JGenExpr(VN, Nil, V);
  If Not V.IsVar Or Not (V.K In [EK_INT, EK_FLT]) Then
  Begin
    JNErr(VN, 'variable de contr' + #147 + 'le : item num' + #130 + 'rique attendu');
    Exit;
  End;
  T := JTargetType(V);
  { depart }
  JGenExpr(JN^[N].B, T, I);
  JStore(V, I, T, N);
  { pas }
  StepT := ''; StepC := True; StepV := 1;
  If JN^[N].C <> 0 Then
  Begin
    JGenExpr(JN^[N].C, Nil, St);
    If V.K = EK_FLT Then JToFlt(St, N) Else JToInt(St, N);
    If St.IsC Then Begin StepV := St.IV; StepT := St.T; End
    Else
    Begin
      StepC := False;
      If V.K = EK_FLT Then Nm := JNewTmp('LONGREAL') Else Nm := JNewTmp('INTEGER');
      JEmit(Nm + ' := ' + St.T + ';');
      StepT := Nm;
    End;
  End;
  { limite TO / UNTIL (forme J3 et DEV-COOLS) }
  LimT := '';
  If JN^[N].V <> 0 Then
  Begin
    JGenExpr(JN^[N].V, T, Lim);
    If V.K = EK_FLT Then JToFlt(Lim, N) Else JToInt(Lim, N);
    If Lim.IsC Then LimT := Lim.T
    Else
    Begin
      If V.K = EK_FLT Then Nm := JNewTmp('LONGREAL') Else Nm := JNewTmp('INTEGER');
      JEmit(Nm + ' := ' + Lim.T + ';');
      LimT := Nm;
    End;
    If StepT = '' Then StepT := '1';
  End;
  JEmit('LOOP');
  Inc(JInd);
  If LimT <> '' Then
  Begin
    If StepC Then
    Begin
      If StepV >= 0 Then C := '(' + V.T + ' <= ' + LimT + ')' Else C := '(' + V.T + ' >= ' + LimT + ')';
    End
    Else
    Begin
      If V.K = EK_FLT Then S := '0.0' Else S := '0';
      C := '(((' + StepT + ' >= ' + S + ') AND (' + V.T + ' <= ' + LimT + ')) OR ((' + StepT + ' < ' + S + ') AND (' + V.T + ' >= ' + LimT + ')))';
    End;
    JEmit('IF NOT ' + C + ' THEN EXIT END;');
  End;
  If JN^[N].D <> 0 Then
  Begin
    C := JCond(JN^[N].D);
    JEmit('IF NOT ' + C + ' THEN EXIT END;');
  End;
  Inc(JLoopDepth);
  JGenStmts(JN^[N].E);
  Dec(JLoopDepth);
  { suivant : THEN formule ou BY pas }
  If JN^[N].X <> 0 Then
  Begin
    JGenExpr(JN^[N].X, T, Nx);
    JStore(V, Nx, T, N);
  End
  Else If StepT <> '' Then
  Begin
    If V.K = EK_FLT Then
    Begin
      If StepC And (Pos('.', StepT) = 0) Then StepT := StepT + '.0';
      JEmit(V.T + ' := ' + V.T + ' + ' + StepT + ';');
    End
    Else JEmit(V.T + ' := ' + V.T + ' + ' + StepT + ';');
  End;
  Dec(JInd);
  JEmit('END;');
  Kind := 0;
  If Kind = 0 Then ;
  ByStr := '';
  If ByStr = '' Then ;
End;

{ ---------------- CASE ---------------- }

Procedure JGCase(N : LongInt);
Var Sel, E, A, B : TJExp; Br, L, Depth, NBr : LongInt; Sv, C, Part, Fall, Done, Match, Any : String;
    SelT : PJType; Tmp : TJType; HasFall : Boolean; DefBr : LongInt;

  Function LabelCond(Br : LongInt) : String;
  Var L : LongInt; C : String;
  Begin
    C := '';
    L := JN^[Br].A;
    While L <> 0 Do
    Begin
      If JN^[L].K = NX_RANGE Then
      Begin
        JGenExpr(JN^[L].A, SelT, A); JToInt(A, L);
        JGenExpr(JN^[L].B, SelT, B); JToInt(B, L);
        If Not (A.IsC And B.IsC) Then JNErr(L, 'CASE : bornes constantes attendues');
        Part := '((' + Sv + ' >= ' + A.T + ') AND (' + Sv + ' <= ' + B.T + '))';
      End
      Else
      Begin
        JGenExpr(L, SelT, A);
        JToInt(A, L);
        If Not A.IsC Then JNErr(L, 'CASE : valeur constante attendue');
        Part := '(' + Sv + ' = ' + A.T + ')';
      End;
      If C = '' Then C := Part
      Else
      Begin
        If Length(C) + Length(Part) > 180 Then
        Begin
          Any := JNewTmp('BOOLEAN');
          JEmit(Any + ' := ' + C + ';');
          C := Any;
        End;
        C := '(' + C + ' OR ' + Part + ')';
      End;
      L := JN^[L].Nx;
    End;
    If C = '' Then C := 'FALSE';
    LabelCond := C;
  End;

Begin
  JGenExpr(JN^[N].A, Nil, Sel);
  If Sel.K = EK_CHR Then
  Begin
    JNErr(N, 'CASE sur une cha' + #140 + 'ne non pris en charge');
    Exit;
  End;
  JToInt(Sel, N);
  SelT := Nil;
  If (Sel.Cls = JC_STS) And (Sel.Sts <> Nil) Then
  Begin
    FillChar(Tmp, SizeOf(Tmp), 0);
    Tmp.Cls := JC_STS; Tmp.Sts := Sel.Sts;
    SelT := @Tmp;
  End;
  If Sel.IsC Or (Length(Sel.T) > 12) Or Not Sel.IsVar Then
  Begin
    Sv := JNewTmp('INTEGER');
    JEmit(Sv + ' := ' + Sel.T + ';');
  End
  Else Sv := Sel.T;
  HasFall := False; DefBr := 0; NBr := 0;
  Br := JN^[N].B;
  While Br <> 0 Do
  Begin
    If JN^[Br].V = 1 Then HasFall := True;
    If JN^[Br].X = 1 Then
    Begin
      If DefBr <> 0 Then JNErr(Br, 'CASE : plusieurs DEFAULT');
      DefBr := Br;
    End;
    Inc(NBr);
    Br := JN^[Br].Nx;
  End;
  If Not HasFall Then
  Begin
    { IF c1 THEN ... ELSE IF c2 THEN ... ELSE (DEFAULT) END END }
    Depth := 0;
    Br := JN^[N].B;
    While Br <> 0 Do
    Begin
      If (JN^[Br].X = 1) And (JN^[Br].A = 0) Then Begin Br := JN^[Br].Nx; Continue; End;
      C := LabelCond(Br);
      JEmit('IF ' + C + ' THEN');
      Inc(JInd);
      JGenStmts(JN^[Br].B);
      Dec(JInd);
      JEmit('ELSE');
      Inc(JInd);
      Inc(Depth);
      Br := JN^[Br].Nx;
    End;
    If DefBr <> 0 Then JGenStmts(JN^[DefBr].B);
    While Depth > 0 Do
    Begin
      Dec(JInd);
      JEmit('END;');
      Dec(Depth);
    End;
    Exit;
  End;
  { avec FALLTHRU : drapeaux }
  Fall := JNewTmp('BOOLEAN');
  Done := JNewTmp('BOOLEAN');
  Match := JNewTmp('BOOLEAN');
  JEmit(Fall + ' := FALSE; ' + Done + ' := FALSE; ' + Match + ' := FALSE;');
  Br := JN^[N].B;
  While Br <> 0 Do
  Begin
    If JN^[Br].A <> 0 Then
    Begin
      C := LabelCond(Br);
      JEmit('IF ' + C + ' THEN ' + Match + ' := TRUE END;');
    End;
    Br := JN^[Br].Nx;
  End;
  Br := JN^[N].B;
  While Br <> 0 Do
  Begin
    If JN^[Br].A <> 0 Then C := LabelCond(Br) Else C := 'FALSE';
    If JN^[Br].X = 1 Then C := '(' + C + ' OR NOT ' + Match + ')';
    JEmit('IF NOT ' + Done + ' AND (' + Fall + ' OR ' + C + ') THEN');
    Inc(JInd);
    JGenStmts(JN^[Br].B);
    If JN^[Br].V = 1 Then JEmit(Fall + ' := TRUE;')
    Else JEmit(Done + ' := TRUE; ' + Fall + ' := FALSE;');
    Dec(JInd);
    JEmit('END;');
    Br := JN^[Br].Nx;
  End;
End;

{ ---------------- etiquettes ---------------- }

Procedure JCollectLabels(L : LongInt);
Var Y : PJSym; Br : LongInt;
Begin
  While L <> 0 Do
  Begin
    Case JN^[L].K Of
      NS_LABEL :
        Begin
          Y := JCur^.Labels;
          While (Y <> Nil) And (Y^.Name <> JN^[L].S) Do Y := Y^.Next;
          If Y <> Nil Then JNErr(L, #130 + 'tiquette ' + NameOf(JN^[L].S) + ' d' + #130 + 'finie deux fois')
          Else
          Begin
            New(Y);
            FillChar(Y^, SizeOf(TJSym), 0);
            Y^.Name := JN^[L].S;
            Inc(JLblN);
            Y^.M2 := 'L' + IStr(JLblN);
            Y^.Next := JCur^.Labels;
            JCur^.Labels := Y;
          End;
        End;
      NS_IF : Begin JCollectLabels(JN^[L].B); JCollectLabels(JN^[L].C); End;
      NS_WHILE : JCollectLabels(JN^[L].B);
      NS_FOR : JCollectLabels(JN^[L].E);
      NS_REPEAT : JCollectLabels(JN^[L].A);
      NS_BLOCK : JCollectLabels(JN^[L].A);
      NS_CASE :
        Begin
          Br := JN^[L].B;
          While Br <> 0 Do Begin JCollectLabels(JN^[Br].B); Br := JN^[Br].Nx; End;
        End;
    End;
    L := JN^[L].Nx;
  End;
End;

Function JFindLabel(P : PJProc; Name : LongInt) : PJSym;
Var Y : PJSym;
Begin
  JFindLabel := Nil;
  If P = Nil Then Exit;
  Y := P^.Labels;
  While Y <> Nil Do
  Begin
    If Y^.Name = Name Then Begin JFindLabel := Y; Exit; End;
    Y := Y^.Next;
  End;
End;

{ ---------------- entrees-sorties ---------------- }

{ une valeur de OUTPUT (sans format) }
Procedure JOutValue(Var E : TJExp; N : LongInt);
Begin
  Case E.K Of
    EK_INT :
      Begin
        JFit1(E, 30);
        If (E.Cls = JC_B) Then JEmit('JvOutB(' + E.T + ', ' + IStr(E.Bits) + ');')
        Else If (E.Cls = JC_STS) And (E.Sts <> Nil) Then
        Begin
          JStsPool(E.Sts);
          JEmit('JvOutSt(' + E.T + ', ' + JPoolAddr(E.Sts^.PoolOfs) + ', ' + IStr(E.Sts^.PoolLen) + ');');
        End
        Else JEmit('JvOutI(' + E.T + ');');
      End;
    EK_BOOL :
      Begin
        JFit1(E, 16);
        JEmit('JvOutB(JvB(' + E.T + '), 1);');
      End;
    EK_FLT :
      Begin
        JFit1(E, 10);
        JEmit('JvOutF(' + E.T + ');');
      End;
    EK_CHR :
      Begin
        JFit1(E, 14);
        JEmit('JvOutS(' + E.T + ', ' + E.L + ');');
      End;
    EK_PTR :
      Begin
        JFit1(E, 10);
        JEmit('JvOutP(' + E.T + ');');
      End;
    EK_NONE : ;
  Else
    JNErr(N, 'OUTPUT : une table ou une entr' + #130 + 'e ne s''affiche pas');
  End;
End;

{ OUTPUT ('texte $D texte $F', a, b) : format de JOVIAL86 et JOVCW32 }
{ renvoie la premiere valeur non consommee par les $ du format }
Function JOutFormat(F, L : LongInt) : LongInt;
Var Lit, I, N, W : LongInt; Seg : String; C, D : Char; E : TJExp;

  Procedure FlushSeg;
  Var K : LongInt;
  Begin
    If Seg = '' Then Exit;
    K := JPoolText(Seg);
    JEmit('JvOutS(' + JPoolAddr(K) + ', ' + IStr(Length(Seg)) + ');');
    Seg := '';
  End;

  Function NextArg(Var E : TJExp) : Boolean;
  Begin
    NextArg := False;
    If L = 0 Then
    Begin
      JNErr(F, 'OUTPUT : plus de $ que de valeurs');
      Exit;
    End;
    JGenExpr(L, Nil, E);
    L := JN^[L].Nx;
    NextArg := True;
  End;

Begin
  Lit := JN^[F].V;
  N := SLitLen^[Lit];
  Seg := '';
  I := 0;
  While I < N Do
  Begin
    C := Chr(SPool^[SLitStart^[Lit] + I]);
    Inc(I);
    If (C = '$') And (I < N) Then
    Begin
      D := UpCase(Chr(SPool^[SLitStart^[Lit] + I]));
      If D = '$' Then Begin Inc(I); Seg := Seg + '$'; Continue; End;
      If Not (D In ['D', 'I', 'F', 'E', 'S', 'B', 'H', 'X', 'O', 'C', 'V']) Then Begin Seg := Seg + C; Continue; End;
      Inc(I);
      { largeur ou decimales : $D5, $F2 }
      W := -1;
      While (I < N) And (Chr(SPool^[SLitStart^[Lit] + I]) In ['0'..'9']) Do
      Begin
        If W < 0 Then W := 0;
        W := W * 10 + SPool^[SLitStart^[Lit] + I] - 48;
        Inc(I);
      End;
      FlushSeg;
      If Not NextArg(E) Then Continue;
      Case D Of
        'D', 'I' :
          Begin
            If E.K = EK_FLT Then JToInt(E, F);
            If E.K = EK_BOOL Then JToInt(E, F);
            If E.K <> EK_INT Then Begin JOutValue(E, F); Continue; End;
            JFit1(E, 20);
            If W >= 0 Then JEmit('JvOutIW(' + E.T + ', ' + IStr(W) + ');') Else JEmit('JvOutI(' + E.T + ');');
          End;
        'F' :
          Begin
            JToFlt(E, F);
            JFit1(E, 20);
            If W >= 0 Then JEmit('JvOutFD(' + E.T + ', 0, ' + IStr(W) + ');') Else JEmit('JvOutF(' + E.T + ');');
          End;
        'E' :
          Begin
            JToFlt(E, F);
            JFit1(E, 20);
            If W < 0 Then W := 6;
            JEmit('JvOutE(' + E.T + ', ' + IStr(W) + ');');
          End;
        'S', 'V' :
          Begin
            If (E.K = EK_INT) And (E.Cls = JC_STS) And (E.Sts <> Nil) Then
            Begin
              JStsPool(E.Sts);
              JFit1(E, 30);
              JEmit('JvOutSt(' + E.T + ', ' + JPoolAddr(E.Sts^.PoolOfs) + ', ' + IStr(E.Sts^.PoolLen) + ');');
            End
            Else If (E.K = EK_INT) And (E.Bits = 1) Then
            Begin
              JFit1(E, 30);
              JEmit('JvOutBool(' + E.T + ');');
            End
            Else If E.K = EK_BOOL Then
            Begin
              JFit1(E, 30);
              JEmit('JvOutBool(JvB(' + E.T + '));');
            End
            Else JOutValue(E, F);
          End;
        'B', 'H', 'X' :
          Begin
            JToInt(E, F);
            JFit1(E, 20);
            If W < 0 Then
            Begin
              If E.Cls = JC_B Then W := (E.Bits + 3) Div 4 Else W := 0;
            End;
            JEmit('JvOutH(' + E.T + ', ' + IStr(W) + ');');
          End;
        'O' :
          Begin
            JToInt(E, F);
            JFit1(E, 20);
            If W < 0 Then W := 0;
            JEmit('JvOutO(' + E.T + ', ' + IStr(W) + ');');
          End;
        'C' :
          Begin
            If E.K = EK_CHR Then JOutValue(E, F)
            Else
            Begin
              JToInt(E, F);
              JFit1(E, 20);
              JEmit('JvOutCh(' + E.T + ');');
            End;
          End;
      End;
      Continue;
    End;
    Seg := Seg + C;
    If Length(Seg) >= 60 Then FlushSeg;
  End;
  FlushSeg;
  JOutFormat := L;
End;

Function JHasDollar(N : LongInt) : Boolean;
Var I, Lit : LongInt;
Begin
  JHasDollar := False;
  If (N = 0) Or (JN^[N].K <> NX_STR) Then Exit;
  Lit := JN^[N].V;
  For I := 0 To SLitLen^[Lit] - 2 Do
    If SPool^[SLitStart^[Lit] + I] = 36 Then Begin JHasDollar := True; Exit; End;
End;

{ OUTPUT : une chaine litterale qui contient des $ est un format pour
  les valeurs qui la suivent ; les autres valeurs s'ecrivent telles
  quelles, a la suite }
Procedure JOutputStmt(N : LongInt);
Var L : LongInt; E : TJExp;
Begin
  L := JN^[N].A;
  While L <> 0 Do
  Begin
    If JHasDollar(L) Then L := JOutFormat(L, JN^[L].Nx)
    Else
    Begin
      JGenExpr(L, Nil, E);
      JOutValue(E, L);
      L := JN^[L].Nx;
    End;
  End;
  If JN^[N].V = 1 Then JEmit('JvOutLn;');
End;

Procedure JInputStmt(N : LongInt);
Var L : LongInt; E : TJExp; T : PJType; Nm : String;
Begin
  L := JN^[N].A;
  While L <> 0 Do
  Begin
    JGenExpr(L, Nil, E);
    If Not E.IsVar Then JNErr(L, 'INPUT : item attendu')
    Else
    Begin
      T := JTargetType(E);
      Case E.K Of
        EK_INT :
          If (E.Cls = JC_STS) And (E.Sts <> Nil) Then
          Begin
            JStsPool(E.Sts);
            JEmit('JvInSt(' + E.T + ', ' + JPoolAddr(E.Sts^.PoolOfs) + ', ' + IStr(E.Sts^.PoolLen) + ');');
          End
          Else
          Begin
            JEmit('JvInI(' + E.T + ');');
            If (T <> Nil) And (T^.Cls = JC_B) And (T^.Size < 32) Then
              JEmit(E.T + ' := BITAND(' + E.T + ', ' + IStr(JMaskOf(T^.Size)) + ');');
          End;
        EK_FLT : JEmit('JvInF(' + E.T + ');');
        EK_CHR : JEmit('JvInC(' + E.T + ', ' + E.L + ');');
      Else
        JNErr(L, 'INPUT : item S, U, B, F, C ou STATUS attendu');
      End;
    End;
    L := JN^[L].Nx;
  End;
  Nm := '';
End;

{ ---------------- instructions ---------------- }

Procedure JCallStmt(N : LongInt);
Var R, Y : PJSym; A : LongInt; S, Nm : String; E : TJExp;
Begin
  A := JN^[N].A;
  If (A = 0) Or (JN^[A].K <> NX_NAME) Then
  Begin
    JNErr(N, 'instruction attendue (affectation ou appel)');
    Exit;
  End;
  Y := JLookup(JN^[A].S);
  If Y = Nil Then
  Begin
    JNErr(A, 'proc' + #130 + 'dure inconnue : ' + NameOf(JN^[A].S));
    Exit;
  End;
  If Y^.Kind <> SY_PROC Then
  Begin
    JNErr(A, NameOf(JN^[A].S) + ' n''est pas une proc' + #130 + 'dure (affectation ''='' attendue ?)');
    Exit;
  End;
  S := JCallText(Y, A, Y^.Proc^.RetT <> Nil);
  If Y^.Proc^.RetT <> Nil Then
  Begin
    { fonction appelee comme une procedure : resultat ignore }
    JExpInit(E);
    JExpFromType(E, Y^.Proc^.RetT);
    Nm := JNewTmp(Y^.Proc^.RetT^.M2);
    JEmit(Nm + ' := ' + S + ';');
  End
  Else JEmit(S + ';');
  R := Nil;
  If R = Nil Then ;
End;

Procedure JGenStmt(N : LongInt);
Var C : String; Y : PJSym; E : TJExp;
Begin
  If ErrLimitHit Then Exit;
  Case JN^[N].K Of
    NS_NULL : ;
    NS_LABEL :
      Begin
        Y := JFindLabel(JCur, JN^[N].S);
        If Y <> Nil Then JEmit('LABEL ' + Y^.M2 + ';');
      End;
    NS_BLOCK : JGenStmts(JN^[N].A);
    NS_ASSIGN : Begin JMark(N); JAssignStmt(N); End;
    NS_IF :
      Begin
        JMark(N);
        C := JCond(JN^[N].A);
        JEmit('IF ' + C + ' THEN');
        Inc(JInd);
        JGenStmts(JN^[N].B);
        Dec(JInd);
        If JN^[N].C <> 0 Then
        Begin
          JEmit('ELSE');
          Inc(JInd);
          JGenStmts(JN^[N].C);
          Dec(JInd);
        End;
        JEmit('END;');
      End;
    NS_WHILE : Begin JMark(N); JGWhile(N); End;
    NS_REPEAT : Begin JMark(N); JRepeatStmt(N); End;
    NS_FOR : Begin JMark(N); JGFor(N); End;
    NS_CASE : Begin JMark(N); JGCase(N); End;
    NS_GOTO :
      Begin
        JMark(N);
        Y := JFindLabel(JCur, JN^[N].S);
        If Y = Nil Then
        Begin
          If (JCur <> Nil) And (JFindLabel(JCur^.Parent, JN^[N].S) <> Nil) Then
            JNErr(N, 'GOTO ' + NameOf(JN^[N].S) + ' : l''' + #130 + 'tiquette est hors du sous-programme (GOTO non local non pris en charge)')
          Else
            JNErr(N, #130 + 'tiquette inconnue : ' + NameOf(JN^[N].S));
        End
        Else JEmit('GOTO ' + Y^.M2 + ';');
      End;
    NS_EXIT :
      Begin
        JMark(N);
        If JLoopDepth = 0 Then JNErr(N, 'EXIT hors d''une boucle (FOR, WHILE)')
        Else JEmit('EXIT;');
      End;
    NS_RETURN :
      Begin
        JMark(N);
        If (JCur <> Nil) And (JCur^.RetT <> Nil) Then
        Begin
          If JN^[N].A <> 0 Then
          Begin
            JGenExpr(JN^[N].A, JCur^.RetT, E);
            C := 'res';
            JExpInit(Exp_Dummy);
            JExpFromType(Exp_Dummy, JCur^.RetT);
            Exp_Dummy.T := 'res'; Exp_Dummy.IsVar := True;
            JStore(Exp_Dummy, E, JCur^.RetT, N);
          End;
          JEmit('RETURN res;');
        End
        Else
        Begin
          If JN^[N].A <> 0 Then JNErr(N, 'RETURN avec une valeur hors d''une fonction');
          JEmit('RETURN;');
        End;
      End;
    NS_STOP :
      Begin
        JMark(N);
        If JN^[N].A <> 0 Then
        Begin
          JGenExpr(JN^[N].A, Nil, E);
          JToInt(E, N);
          JFit1(E, 10);
          JEmit('JvStop(' + E.T + ');');
        End
        Else JEmit('JvStop(0);');
      End;
    NS_ABORT : Begin JMark(N); JEmit('JvAbort;'); End;
    NS_CALL : Begin JMark(N); JCallStmt(N); End;
    NS_OUTPUT : Begin JMark(N); JOutputStmt(N); End;
    NS_INPUT : Begin JMark(N); JInputStmt(N); End;
  Else
    JNErr(N, 'instruction non prise en charge');
  End;
End;

Procedure JGenStmts(L : LongInt);
Begin
  While L <> 0 Do
  Begin
    JGenStmt(L);
    L := JN^[L].Nx;
  End;
End;

{ ---------------- valeurs initiales (presets) ---------------- }

{ valeurs d'une liste de preset dans un tableau d'elements (indices
  lineaires 0..Max-1) : chaque valeur est rangee par Put }
Var
  JPrIdx, JPrMax, JPrCnt : LongInt;

Procedure JPresetPut(Y : PJSym; Fld, Lin : LongInt; ValN : LongInt);
Var Sub, S : String; I, K, R : LongInt; D, E : TJExp; T : PJType; Tab : PJTab;
Begin
  Tab := Y^.Tab;
  { indice lineaire -> indices (le dernier varie le plus vite) }
  Sub := '';
  If (Tab <> Nil) And (Tab^.NDim > 0) Then
  Begin
    R := Lin;
    For I := Tab^.NDim DownTo 1 Do
    Begin
      K := Tab^.Hi[I] - Tab^.Lo[I] + 1;
      S := IStr(Tab^.Lo[I] + R Mod K);
      R := R Div K;
      If Sub = '' Then Sub := S Else Sub := S + ', ' + Sub;
    End;
    Sub := '[' + Sub + ']';
  End;
  JExpInit(D);
  If Y^.Kind = SY_TABLE Then
  Begin
    If Fld = 0 Then T := Tab^.Elem Else T := Tab^.FldT^[Fld];
    JExpFromType(D, T);
    If Fld = 0 Then D.T := Y^.M2 + Sub Else D.T := Y^.M2 + Sub + '.F' + IStr(Fld);
    If T^.Cls = JC_C Then JMakeChr(D, T);
  End
  Else
  Begin
    T := Y^.T;
    JExpFromType(D, T);
    D.T := Y^.M2;
    If T^.Cls = JC_C Then JMakeChr(D, T);
  End;
  D.IsVar := True;
  JGenExpr(ValN, T, E);
  JStore(D, E, T, ValN);
End;

Procedure JPresetWalk(Y : PJSym; Fld : LongInt; L : LongInt; Stride, Base : LongInt);
Var I : LongInt; V : LongInt;
Begin
  While L <> 0 Do
  Begin
    Case JN^[L].K Of
      NK_PVAL :
        Begin
          If JPrIdx >= JPrMax Then
          Begin
            JNErr(L, 'trop de valeurs initiales');
            Exit;
          End;
          If JN^[L].A <> 0 Then JPresetPut(Y, Fld, Base + JPrIdx * Stride, JN^[L].A);
          Inc(JPrIdx);
        End;
      NK_PREP :
        For I := 1 To JN^[L].V Do
        Begin
          JPresetWalk(Y, Fld, JN^[L].A, Stride, Base);
          If JPrIdx >= JPrMax Then Break;
        End;
      NK_PPOS :
        Begin
          If JConstInt(JN^[L].A, V) And (Y^.Tab <> Nil) And (Y^.Tab^.NDim >= 1) Then
            JPrIdx := V - Y^.Tab^.Lo[1]
          Else JNErr(L, 'POS : indice constant attendu');
        End;
    End;
    L := JN^[L].Nx;
  End;
End;

Procedure JGenPreset(Y : PJSym);
Var N, It, F : LongInt; Tab : PJTab;
Begin
  N := Y^.Node;
  If (N = 0) Then Exit;
  JMark(N);
  If Y^.Kind = SY_TABLE Then
  Begin
    Tab := Y^.Tab;
    JPrIdx := 0;
    JPrMax := JTabEntries(Tab);
    { preset de la table : entree par entree }
    If JN^[N].D <> 0 Then
    Begin
      If Tab^.NFld = 0 Then JPresetWalk(Y, 0, JN^[N].D, 1, 0)
      Else
      Begin
        { valeurs des items, entree apres entree }
        JPrMax := JPrMax * Tab^.NFld;
        JPrCnt := 0;
        It := JN^[N].D;
        JPrIdx := 0;
        While It <> 0 Do
        Begin
          If JN^[It].K = NK_PVAL Then
          Begin
            If JPrIdx >= JPrMax Then Begin JNErr(It, 'trop de valeurs initiales'); Break; End;
            If JN^[It].A <> 0 Then JPresetPut(Y, JPrIdx Mod Tab^.NFld + 1, JPrIdx Div Tab^.NFld, JN^[It].A);
            Inc(JPrIdx);
          End
          Else JNErr(It, 'r' + #130 + 'p' + #130 + 'tition ou POS : seulement pour une table simple');
          It := JN^[It].Nx;
        End;
      End;
    End;
    { presets des items de l'entree }
    It := JN^[N].C;
    F := 0;
    While It <> 0 Do
    Begin
      Inc(F);
      If JN^[It].B <> 0 Then
      Begin
        JPrIdx := 0;
        JPrMax := JTabEntries(Tab);
        JPresetWalk(Y, F, JN^[It].B, 1, 0);
      End;
      It := JN^[It].Nx;
    End;
    Exit;
  End;
  If JN^[N].B <> 0 Then
  Begin
    JPrIdx := 0; JPrMax := 1;
    JPresetWalk(Y, 0, JN^[N].B, 1, 0);
  End;
End;

Function JTabHasPreset(Y : PJSym) : Boolean;
Var It : LongInt;
Begin
  JTabHasPreset := False;
  If (Y^.Kind <> SY_TABLE) Or (Y^.Node = 0) Then Exit;
  If JN^[Y^.Node].D <> 0 Then Begin JTabHasPreset := True; Exit; End;
  It := JN^[Y^.Node].C;
  While It <> 0 Do
  Begin
    If JN^[It].B <> 0 Then Begin JTabHasPreset := True; Exit; End;
    It := JN^[It].Nx;
  End;
End;

{ mise a zero (ou a blanc) puis valeurs initiales des variables d'une portee }
Procedure JInitVars(S : PJScope; Statics : Boolean);
Var Y : PJSym; I : LongInt; L : Array[1..2048] Of PJSym; N : LongInt;
Begin
  N := 0;
  Y := S^.Syms;
  While Y <> Nil Do
  Begin
    If JSymIsVar(Y) And ((Y^.Lev = 0) = Statics) Then
      If N < 2048 Then Begin Inc(N); L[N] := Y; End;
    Y := Y^.Next;
  End;
  { ordre de declaration }
  For I := N DownTo 1 Do
  Begin
    Y := L[I];
    If (Y^.Kind = SY_ITEM) And (Y^.T^.Cls = JC_C) Then
      JEmit('JvBlank(ADR(' + Y^.M2 + '), ' + IStr(Y^.T^.Size) + ');')
    Else
      JEmit('JvZero(ADR(' + Y^.M2 + '), INTEGER(SIZE(' + Y^.M2 + ')));');
  End;
  For I := N DownTo 1 Do
  Begin
    Y := L[I];
    If Y^.Preset Or JTabHasPreset(Y) Then JGenPreset(Y);
  End;
End;

{ ---------------- sous-programmes ---------------- }

Procedure JVarLines(Var B : TBuf; S : PJScope; Statics : Boolean);
Var Y : PJSym; L : Array[1..2048] Of PJSym; N, I : LongInt;
Begin
  N := 0;
  Y := S^.Syms;
  While Y <> Nil Do
  Begin
    If JSymIsVar(Y) And ((Y^.Lev = 0) = Statics) Then
      If N < 2048 Then Begin Inc(N); L[N] := Y; End;
    Y := Y^.Next;
  End;
  For I := N DownTo 1 Do
  Begin
    Y := L[I];
    BufStr(B, '  ' + Y^.M2 + ' : ' + JSymM2Type(Y) + ';   (* ' + NameOf(Y^.Name) + ' *)');
    BufB(B, 10);
  End;
End;

Procedure JGenProc(P : PJProc; Var Out : TBuf);
Var Body, Nested : TBuf; SaveOut : Pointer; SaveInd, SaveLoop, I, N, B, L : LongInt;
    SaveScope : PJScope; SaveCur : PJProc; S : String; Y : PJSym; Q : PJProc;
Begin
  If P^.Done Or P^.IsRef Then Exit;
  P^.Done := True;
  Inc(JProcCount);
  N := P^.Node;
  If JN^[N].K = ND_PROC Then B := JN^[N].D Else B := JN^[N].D;
  SaveOut := JOut; SaveInd := JInd; SaveLoop := JLoopDepth;
  SaveScope := JCurScope; SaveCur := JCur;
  JCur := P;
  JCurScope := P^.Scope;
  JLoopDepth := 0;
  { sous-programmes imbriques }
  BufInit(Nested);
  If B <> 0 Then
  Begin
    L := JN^[B].C;
    While L <> 0 Do
    Begin
      Y := JFindIn(P^.Scope, JN^[L].S);
      If (Y <> Nil) And (Y^.Kind = SY_PROC) Then JGenProc(Y^.Proc, Nested);
      JCur := P;
      JCurScope := P^.Scope;
      L := JN^[L].Nx;
    End;
  End;
  { corps }
  BufInit(Body);
  JOut := @Body;
  JInd := 1;
  If B <> 0 Then JCollectLabels(JN^[B].B);
  JInitVars(P^.Scope, False);
  If B <> 0 Then JGenStmts(JN^[B].B);
  If P^.RetT <> Nil Then JEmit('RETURN res');
  JOut := SaveOut;
  { en-tete }
  S := 'PROCEDURE ' + P^.M2;
  If (P^.NPar > 0) Or (P^.RetT <> Nil) Then
  Begin
    S := S + '(';
    BufStr(Out, S);
    S := '';
    For I := 1 To P^.NPar Do
    Begin
      Y := P^.Par[I];
      If I > 1 Then S := S + '; ';
      If P^.ParOut[I] Or (Y^.Kind = SY_TABLE) Then S := S + 'VAR ';
      S := S + Y^.M2 + ' : ' + JSymM2Type(Y);
      If Length(S) > 150 Then Begin BufStr(Out, S); S := ''; End;
    End;
    S := S + ')';
    If P^.RetT <> Nil Then S := S + ' : ' + P^.RetT^.M2;
  End;
  BufStr(Out, S + ';');
  BufB(Out, 10);
  If P^.Sym <> Nil Then BufStr(Out, '(* ' + NameOf(P^.Sym^.Name) + ' *)')
  Else BufStr(Out, '(* PROGRAM *)');
  BufB(Out, 10);
  BufStr(Out, 'VAR'); BufB(Out, 10);
  BufStr(Out, '  zdummy : INTEGER;'); BufB(Out, 10);
  If P^.RetT <> Nil Then Begin BufStr(Out, '  res : ' + P^.RetT^.M2 + ';'); BufB(Out, 10); End;
  JVarLines(Out, P^.Scope, False);
  BufAppendJ(Out, P^.Vars);
  BufAppendJ(Out, Nested);
  BufStr(Out, 'BEGIN'); BufB(Out, 10);
  BufAppendJ(Out, Body);
  BufStr(Out, 'END ' + P^.M2 + ';'); BufB(Out, 10);
  BufB(Out, 10);
  JOut := SaveOut; JInd := SaveInd; JLoopDepth := SaveLoop;
  JCurScope := SaveScope; JCur := SaveCur;
  Q := Nil;
  If Q = Nil Then ;
End;

{ ---------------- module ---------------- }

Const
  JVLIB_IMPORTS : Array[1..4] Of String[250] = (
    '  JvStart, JvPool, JvPoolC, JvEnd, JvStop, JvAbort, JvOutS, JvOutI, JvOutIW, JvOutF, JvOutFD, JvOutE, JvOutB, JvOutH, JvOutO, JvOutSt,',
    '  JvOutP, JvOutCh, JvOutBool, JvOutLn, JvInI, JvInF, JvInC, JvInSt, JvInEof, JvDivI, JvModI, JvDivF, JvModF, JvPowI, JvPowF, JvPowFI,',
    '  JvTrunc, JvRound, JvSgnI, JvSgnF, JvMinI, JvMaxI, JvMinF, JvMaxF, JvMath, JvAtan2, JvRand, JvClock, JvBit, JvSetBit, JvB, JvAsgC,',
    '  JvCmpC, JvBlank, JvZero, JvChkByte, JvCtoI, JvCtoB, JvItoC, JvBtoC, JvFtoC, JvBitR;');

Var
  JMainProc : PJProc;

{ declarations du module, portees des sous-programmes }
Procedure JovAnalyze;
Var L : LongInt; Y : PJSym; P : PJProc;
Begin
  JTyInt := JNewType(JC_S, 31);
  JTyFlt := JNewType(JC_F, 53);
  JTyBit1 := JNewType(JC_B, 1);
  JTyPtr := JNewType(JC_P, 32);
  JTyU := JNewType(JC_U, 32);
  JGlobScope := JNewScope(Nil, Nil);
  JCurScope := JGlobScope;
  New(JModProc);
  FillChar(JModProc^, SizeOf(TJProc), 0);
  BufInit(JModProc^.Vars);
  JModProc^.Scope := JGlobScope;
  JCur := JModProc;
  BufInit(JTypB);
  BufInit(JPoolB);
  BufInit(JPoolInit);
  { declarations sans REF, puis REF des noms encore inconnus }
  L := JGlobDecls;
  While L <> 0 Do
  Begin
    If (JN^[L].V And AT_REF) = 0 Then JDecl1(L);
    L := JN^[L].Nx;
  End;
  L := JGlobDecls;
  While L <> 0 Do
  Begin
    If (JN^[L].V And AT_REF) <> 0 Then JDecl1(L);
    L := JN^[L].Nx;
  End;
  { en-tetes des sous-programmes du module, puis le programme principal }
  L := JGlobProcs;
  While L <> 0 Do Begin JDeclareProc(L); L := JN^[L].Nx; End;
  JMainProc := Nil;
  If JMainNode <> 0 Then
  Begin
    JMainProc := JNewProc(JMainNode, Nil);
    JMainProc^.IsMain := True;
  End;
  { portees (parametres et declarations des corps) }
  P := JProcs;
  L := JGlobProcs;
  While L <> 0 Do
  Begin
    Y := JFindIn(JGlobScope, JN^[L].S);
    If (Y <> Nil) And (Y^.Kind = SY_PROC) Then JResolveProc(Y^.Proc);
    L := JN^[L].Nx;
  End;
  If JMainProc <> Nil Then JResolveProc(JMainProc);
  { DEV-COOLS : la procedure du nom du module est le programme principal }
  If (JMainProc = Nil) And (JDevMain <> 0) Then
  Begin
    Y := JFindIn(JGlobScope, JN^[JDevMain].S);
    If (Y <> Nil) And (Y^.Kind = SY_PROC) Then JMainProc := Y^.Proc;
  End;
  If (JMainProc = Nil) And JDevSeen And (JMainNode = 0) Then
    WarnAt(1, 65537, 'aucune proc' + #130 + 'dure dans le module : le programme ne fait rien')
  Else If (JMainProc = Nil) And Not Opt.SyntaxOnly Then
    ErrorNoPos('aucun programme principal (START ... PROGRAM nom ; ... TERM)');
  P := Nil;
  If P = Nil Then ;
End;

Procedure JovGenerate(Var Out : TBuf);
Var Procs, Init, Glob : TBuf; L, I : LongInt; Y : PJSym; SaveOut : Pointer;
Begin
  BufInit(Procs); BufInit(Init); BufInit(Glob);
  { sous-programmes du module, puis le programme principal }
  L := JGlobProcs;
  While L <> 0 Do
  Begin
    Y := JFindIn(JGlobScope, JN^[L].S);
    If (Y <> Nil) And (Y^.Kind = SY_PROC) And (Y^.Proc^.Node = L) Then JGenProc(Y^.Proc, Procs);
    L := JN^[L].Nx;
  End;
  If (JMainProc <> Nil) And Not JMainProc^.Done Then JGenProc(JMainProc, Procs);
  { initialisation des variables du module }
  SaveOut := JOut;
  JOut := @Init;
  JInd := 1;
  JCur := JModProc;
  JCurScope := JGlobScope;
  JInitVars(JGlobScope, True);
  For I := 1 To JStaticN Do
  Begin
    Y := JStatics[I];
    If (Y^.Kind = SY_ITEM) And (Y^.T^.Cls = JC_C) Then JEmit('JvBlank(ADR(' + Y^.M2 + '), ' + IStr(Y^.T^.Size) + ');')
    Else JEmit('JvZero(ADR(' + Y^.M2 + '), INTEGER(SIZE(' + Y^.M2 + ')));');
  End;
  For I := 1 To JStaticN Do
  Begin
    Y := JStatics[I];
    If Y^.Preset Or JTabHasPreset(Y) Then JGenPreset(Y);
  End;
  JOut := SaveOut;
  { variables du module }
  JVarLines(Glob, JGlobScope, True);
  For I := 1 To JStaticN Do
  Begin
    Y := JStatics[I];
    BufStr(Glob, '  ' + Y^.M2 + ' : ' + JSymM2Type(Y) + ';   (* ' + NameOf(Y^.Name) + ' STATIC *)');
    BufB(Glob, 10);
  End;
  { module }
  BufStr(Out, 'MODULE JovProg;'); BufB(Out, 10);
  BufStr(Out, '(* produit par JOVIALC a partir de ' + FileBase(SrcName[1]) + ' *)'); BufB(Out, 10);
  BufStr(Out, 'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, ADDADR, SUBADR, BITAND, BITOR, BITXOR, SHL, SHR;'); BufB(Out, 10);
  BufStr(Out, 'FROM JOVLIB IMPORT'); BufB(Out, 10);
  For I := 1 To 4 Do Begin BufStr(Out, JVLIB_IMPORTS[I]); BufB(Out, 10); End;
  If JTypB.Len > 0 Then
  Begin
    BufStr(Out, 'TYPE'); BufB(Out, 10);
    BufAppendJ(Out, JTypB);
  End;
  BufStr(Out, 'VAR'); BufB(Out, 10);
  BufStr(Out, '  KP : ADDRESS;'); BufB(Out, 10);
  BufAppendJ(Out, Glob);
  BufAppendJ(Out, JModProc^.Vars);
  BufB(Out, 10);
  BufAppendJ(Out, Procs);
  BufStr(Out, 'BEGIN'); BufB(Out, 10);
  BufStr(Out, '  KP := JvStart(' + IStr(JPoolB.Len + 4) + ');'); BufB(Out, 10);
  BufAppendJ(Out, JPoolInit);
  BufAppendJ(Out, Init);
  If JMainProc <> Nil Then Begin BufStr(Out, '  ' + JMainProc^.M2 + ';'); BufB(Out, 10); End;
  BufStr(Out, '  JvEnd'); BufB(Out, 10);
  BufStr(Out, 'END JovProg.'); BufB(Out, 10);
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
  PpSyms := ';M2C;JOVIAL;';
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
  { lecture des sources Jovial (COMPOOL et DEFINE compris) }
  JTCnt := 0; JFCnt := 0; JNCnt := 0;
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
    If JLexFile(Nm, I) Then ;
  End;
  K := JTCnt;
  JExpand(0, K, False);
  StepDone('lecture');
  If ErrCnt > 0 Then FailNow;
  { analyse syntaxique, declarations, puis traduction en Modula-2 }
  PrgSet(2, 20);
  JParseAll;
  StepDone('syntaxe');
  If ErrCnt > 0 Then FailNow;
  JovAnalyze;
  If ErrCnt > 0 Then FailNow;
  PrgSet(3, 30);
  BufInit(ModB);
  JovGenerate(ModB);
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
    OutLine('JOVIALC: erreur: le code produit pour ce programme a ' + #130 + 't' + #130 + ' refus' + #130 + ' (d' + #130 + 'faut du traducteur)');
    FailNow;
  End;
  { bibliotheque JOVLIB }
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(JProcCount) + ' proc' + #130 + 'dure(s) Jovial');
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
  HelpLine('Usage : JOVIALC [options] programme.jov [autres sources .jov/.j73/.cpl]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source), ou -o fichier');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des COMPOOL (!COMPOOL), ou /I:A;B');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (indices, pile), ou -nbc');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZJOVC.PRG');
  HelpLine(' /M2            garde aussi le texte interm' + #130 + 'diaire (programme.M2), ou -asm');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape (ou -v)');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Jovial 73 (MIL-STD-1589C) : START ... PROGRAM nom ; ... TERM, COMPOOL, DEFINE, ITEM S/U/F/A/B/C/P,');
  HelpLine('STATUS, TABLE (7 dimensions, items, presets), TYPE, BLOCK, PROC (entr' + #130 + 'es : sorties), fonctions,');
  HelpLine('IF, WHILE, FOR (BY, THEN, WHILE), CASE (FALLTHRU), GOTO, EXIT, STOP, ABORT, BIT, BYTE, LOC, @,');
  HelpLine('OUTPUT et INPUT ($D $F $E $S $B $H $O $C) ; dialecte MODULE ... END MODULE de JOVIAL86 et JOVCW32.');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('JOVIALC ' + M2C_VERSION + ' - compilateur Jovial 73 pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('JOVIALC: erreur: ' + S);
  OutLine('JOVIALC /? pour l''aide');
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
  KeepM2 := False;
  I := 0;
  While I < ParamCount Do
  Begin
    Inc(I);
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
        If (V = '') And (A[1] = '-') And (I < ParamCount) Then Begin Inc(I); V := ParamStr(I); End;
        If V = '' Then UsageError('nom de fichier attendu apr' + #138 + 's /O:');
        Opt.OutFile := V;
      End
      Else If (U = 'I') Or (U = 'INCLUDE') Then
      Begin
        If V = '' Then UsageError('r' + #130 + 'pertoire attendu apr' + #138 + 's /I:');
        AddIncDirs(V);
      End
      Else If (U = 'ASM') Then KeepM2 := True
      Else If (U = 'NBC') Then Opt.NoChecks := True
      Else If (U = 'D') Or (U = 'W') Or (U = 'NS') Then
        { -d, -w, -ns de JOVIAL86 et JOVCW32 : sans objet (pas d'assembleur) }
      Else If (U = 'OBJ') Then
        UsageError('-obj : JOVIALC ' + #130 + 'crit directement l''ex' + #130 + 'cutable (pas de fichier objet)')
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
  If Opt.Version Then Begin OutLine('JOVIALC ' + M2C_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
