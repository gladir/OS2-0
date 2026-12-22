{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: F77C - compilateur Fortran 77 pour OS/2, Windows et DOS.
}

{
  F77C - compilateur Fortran 77 en un seul fichier pour OS2-Zero
  ==============================================================

  F77C lit des sources Fortran 77 (.F, .FOR, .F77) et ecrit lui-meme un
  executable, sans assembleur ni editeur de liens :

    F77C [options] programme.f [autres sources ...]

    /T:OS2        executable LX 32 bits (OS/2 2.x et suivants, OS2-Zero),
                  n'important que DOSCALLS.DLL (par ordinal) - par defaut
    /T:WIN        executable PE 32 bits console (Windows, OS2-Zero), qui
                  importe KERNEL32.DLL
    /T:DOS        executable MZ 16 bits (8086) pour MS-DOS (et la machine
                  virtuelle DOS d'OS2-Zero)
    /O:fichier    nom de l'executable (defaut : nom du premier source)
    /I:rep        repertoire des INCLUDE et des sous-programmes cherches ;
                  repetable, ou plusieurs repertoires separes par ; (/I:A;B)
    /FIXED        forme fixe (defaut) : C, c ou * en colonne 1 pour un
                  commentaire, etiquette en colonnes 1 a 5, suite en colonne
                  6, instruction en colonnes 7 a 72, blancs non significatifs,
                  ! commentaire de fin de ligne, ; entre deux instructions,
                  D en colonne 1 : ligne de debogage (ignoree)
    /FREE         forme libre (! commentaire, & en fin de ligne : suite)
    /SYNTAX       analyse seulement (syntaxe et semantique), sans executable
    /ERRLIMIT:n   arret apres n erreurs (100 par defaut)
    /FULLPATHS    noms de fichiers tels que donnes (chemins) dans les messages
    /NOLOGO       sans le titre ; /NOWARN sans avertissement ; /NOCHECKS sans
                  controle a l'execution ; /STACK:octets taille de la pile
    /PRG          progression dans \SHAREMEM\ZF77C.PRG (Fortran 77 Developer)
    /V, /TIME     details et duree des etapes ; /?, /H aide

  Messages (meme forme que MODULA2C, ADAC et CSC, lus par l'EDI) :
    fichier.f(ligne,colonne): erreur: message
    fichier.f(ligne,colonne): avertissement: message
    F77C: erreur: message                  (ligne de commande, fichiers)
    F77LIB(ligne,colonne): erreur: ...     (bibliotheque integree)
    Compilation reussie|echouee : n erreur(s), m avertissement(s) ...
  Code de sortie : 0 reussite, 1 erreurs, 2 ligne de commande incorrecte.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZF77C.PRG de 4096
  octets, creee par DosAllocSharedMem ou ouverte par DosGetNamedSharedMem :
    +0 signature 5053435Ah, +4 etape (0 debut, 1 lecture, 2 syntaxe,
    3 semantique, 4 code, 5 bibliotheque, 6 ecriture, 7 reussi, 8 erreurs),
    +8 ligne, +12 lignes au total, +16 pourcentage, +20 erreurs,
    +24 avertissements, +28 numero du fichier, +32 nombre de fichiers,
    +36 compteur (change a chaque mise a jour), +40 nom du fichier (ASCIIZ).

  Fichiers : tous les sources donnes sont compiles et lies ensemble ; un
  seul programme principal (PROGRAM, ou instructions hors de SUBROUTINE,
  FUNCTION et BLOCK DATA). Un sous-programme ou une fonction appele mais
  absent est cherche dans NOM.F (puis .FOR, .F77, en majuscules ou en
  minuscules, avec la variante 8.3 du nom) dans le repertoire du premier
  source puis dans les repertoires /I:. INCLUDE 'fichier' est cherche a
  cote du source puis dans les repertoires /I: (fichiers .INC).

  Langage : Fortran 77 complet (ANSI X3.9-1978) :
  - unites : PROGRAM, SUBROUTINE, FUNCTION (typee ou non), BLOCK DATA,
    ENTRY, fonctions d'instruction ; CALL, RETURN et retours secondaires
    (*etiquette, RETURN n) ; arguments par adresse (une constante ou une
    expression est passee par une copie) ; procedures en argument
    (EXTERNAL, INTRINSIC, y compris les intrinseques specifiques) ;
  - types : INTEGER, REAL, DOUBLE PRECISION, COMPLEX, DOUBLE COMPLEX,
    LOGICAL, CHARACTER*n (sous-chaines, //, *(*) pour les arguments, les
    fonctions et les constantes) ; INTEGER*2/*4, REAL*4/*8, COMPLEX*8/*16,
    LOGICAL*1/*2/*4 ; IMPLICIT, IMPLICIT NONE et la regle I-N ;
  - declarations : PARAMETER, DIMENSION (7 dimensions, bornes inferieures,
    tableaux ajustables et de taille supposee *), COMMON nomme et blanc,
    EQUIVALENCE, DATA (repetitions n*, DO implicites, sous-chaines),
    SAVE, EXTERNAL, INTRINSIC ;
  - instructions : affectation, ASSIGN et GOTO assigne (et FORMAT assigne),
    GOTO calcule, IF arithmetique, IF logique, IF bloc (ELSE IF, ELSE,
    END IF), DO avec etiquette et pas (nombre d'iterations calcule a
    l'entree, compteur entier ou reel), DO ... END DO, DO WHILE, CONTINUE,
    STOP, PAUSE, END ;
  - entrees-sorties : READ, WRITE, PRINT avec * (dirige par liste), une
    etiquette de FORMAT, une chaine ou une variable contenant le format ;
    descripteurs I, F, E, D, G, A, L, O, Z, X, T, TL, TR, /, :, kP, S, SP,
    SS, BN, BZ, H et chaines, repetitions et groupes (avec reprise) ;
    DO implicites dans les listes ; OPEN, CLOSE, INQUIRE, REWIND,
    BACKSPACE, ENDFILE ; fichiers sequentiels formates et non formates,
    acces direct (REC=) ; unites 5 et 6 (et *) : clavier et ecran ; autres
    unites sans OPEN : fichier FORT.n ; fichiers internes (variable ou
    tableau CHARACTER) ; IOSTAT=, ERR=, END=.
  Extensions : noms de 31 caracteres (lettres, chiffres, _ et $), forme
  libre, DO ... END DO et DO WHILE, IMPLICIT NONE, INCLUDE, commentaires !,
  constantes de Hollerith (nH...), descripteurs O et Z, fonctions sur les
  bits (IAND, IOR, IEOR, NOT, ISHFT, ISHFTC, IBITS, IBSET, IBCLR, BTEST,
  LSHIFT, RSHIFT, XOR), formes DOUBLE COMPLEX (DCMPLX, DCONJG, DIMAG,
  CDABS, CDSQRT...) et sous-programmes de la bibliotheque : GETARG,
  IARGC, DATE, TIME, IDATE, ITIME, SECNDS, CPU_TIME, SRAND, RAND, IRAND,
  EXIT, FLUSH, SLEEP, GETENV.

  Controles a l'execution (retires par /NOCHECKS) : indices des tableaux,
  sous-chaines, division entiere par zero, arguments des fonctions
  mathematiques (SQRT, LOG, ASIN...), conversions en entier trop grandes ;
  chaque erreur affiche le fichier et la ligne de l'instruction. Les
  erreurs d'entree-sortie sans IOSTAT=, ERR= ou END= arretent le programme
  avec un message (unite, fichier, cause).

  Bibliotheque integree (ecrite en Modula-2, rangee plus bas dans les
  lignes F77LIB_LINES et compilee avec chaque programme) : M2RTS, la
  couche du systeme de MODULA2C (DOSCALLS pour OS/2, KERNEL32 pour
  Windows, INT 21h pour DOS, int 80h pour les essais sous Linux ; sortie
  tamponnee, tas, erreurs d'execution), et F77RT, le support d'execution
  Fortran : fonctions intrinseques (conversions, arrondis, MOD, SIGN, DIM,
  DPROD, MAX, MIN, LEN, INDEX, AIMAG, CONJG, SQRT, EXP, LOG, LOG10, SIN,
  COS, TAN, ASIN, ACOS, ATAN, ATAN2, SINH, COSH, TANH et leurs formes D
  et C, LGE, LGT, LLE, LLT), arithmetique complexe, puissances, chaines,
  interprete des FORMAT, entrees et sorties dirigees par liste, table des
  unites et fichiers. Les lignes passent par le preprocesseur de MODULA2C
  (#IF OS2 / WIN32 / DOS / LINUX, #ELSIF, #ELSE, #END).

  Organisation : l'arriere est celui de MODULA2C (compilateur Modula-2
  d'OS2-Zero, venu d'ADAC, de CSC, de TPCW32 et d'OS2PC) : parties 1 a 12
  (utilitaires, lexeur et analyse Modula-2 pour la bibliotheque, code
  intermediaire a pile, generateurs 80386 et 8086, ecriture des fichiers
  LX, PE, MZ et ELF, bibliotheque, ligne de commande) ; l'avant Fortran
  occupe les parties 13 a 19 :
    13 lecture des sources (forme fixe ou libre, lignes de suite, INCLUDE,
       condensation des blancs, Hollerith) ;
    14 types, symboles, unites et classement des instructions ;
    15 expressions (arbre, calcul des constantes, intrinseques) ;
    16 premiere passe : declarations, COMMON, EQUIVALENCE, FORMAT ;
    17 memoire statique, DATA, production des expressions ;
    18 appels, instructions et entrees-sorties ;
    19 enveloppes des points d'entree, recherche des sous-programmes,
       compilation.
  Toutes les variables sont statiques (comme le permet Fortran 77) ;
  chaque unite a un corps (aiguillage vers ses ENTRY) et chaque point
  d'entree une enveloppe qui range les adresses et longueurs des
  arguments, calcule les bornes des tableaux ajustables puis appelle le
  corps. Les arguments sont passes comme des paires (adresse, longueur),
  la longueur servant aux arguments CHARACTER*(*).

  Origine : les compilateurs Fortran 77 du depot DEV-COOLS du meme
  auteur, F77C86 (Fortran 77 vers assembleur 8086) et F77CW32 (Fortran 77
  vers 80386 / PE Win32, version 2.0), leur description du langage
  (DOC/FORTRAN77_SPEC_LANG.txt) et leurs exemples SAMPLES/F77 (copies
  dans IMAGE/F77 : HELLO, ARITH, DO_TEST, FIBO, SUB_TEST) ; F77C y ajoute
  la bibliotheque complete, les trois cibles et l'arriere de MODULA2C.

  Compilation : OS2PC -Q F77C.PAS F77C.EXE (cible -COS2 par defaut) ; le
  meme source se compile avec Free Pascal (fpc -Mtp F77C.PAS) pour des
  essais sous Linux, ou F77C accepte en plus la cible cachee /T:LINUX
  (ELF i386, appels systeme int 80h).
}

Program F77C;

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
  F77C_VERSION = '1.0';
  F77C_DATE    = '2026';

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
  PrgMem : PLongArr;         { \SHAREMEM\ZF77C.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZF77C.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'F77C'; Exit; End;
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
    OutLine('F77C: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('F77C: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('F77C: erreur: ' + Msg);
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
  OutLine('F77C: erreur: erreur interne : ' + Msg);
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
      Inc(LxPos); Inc(LxLine); LxLineStart := LxPos;
      AtLineStart := True;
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('F77C: importations absentes d''OS/2 :' + NoLx);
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
{ Partie 11 - Bibliotheque integree (texte source Modula-2 emballe     }
{ par l'outil de construction) : M2RTS (couche du systeme) et F77RT    }
{ (support d'execution Fortran 77 : E/S, formats, fonctions...)        }
{ ==================================================================== }

Const
  F77LIB_COUNT = 523;
  F77LIB_LINES : Array[1..F77LIB_COUNT] Of String[240] = (
    '%%DEF M2RTS'#10'DEFINITION MODULE M2RTS;'#10#10'(* Support d''execution de MODULA2C : couche du systeme (DOSCALLS sous OS/2,'#10'   KERNEL32 sous Windows, INT 21h sous MS-DOS), sortie tamponnee, entree'#10,
    '   standard, arguments, tas, erreurs d''execution, coroutines. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'CONST'#10'  EOL = 36C;'#10#10'VAR'#10'  CurPos    : CARDINAL;   (* fichier * 65536 + ligne de l''instruction en cours *)'#10,
    '  FileTab   : ADDRESS;    (* noms des fichiers (point d''entree) *)'#10'  FileCnt   : CARDINAL;'#10'  StackSize : CARDINAL;'#10'  StackLo   : CARDINAL;   (* limite basse de la pile (controle de debordement) *)'#10'  OsError   : INTEGER;'#10,
    '  ExitCode  : INTEGER;'#10#10'PROCEDURE Peek(a : ADDRESS) : INTEGER; INTRINSIC ''PEEK'';'#10'PROCEDURE Poke(a : ADDRESS; v : INTEGER); INTRINSIC ''POKE'';'#10'PROCEDURE PeekW(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKW'';'#10,
    'PROCEDURE PokeW(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEW'';'#10'PROCEDURE PeekB(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKB'';'#10'PROCEDURE PokeB(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEB'';'#10,
    'PROCEDURE MemMove(dst, src : ADDRESS; n : CARDINAL); INTRINSIC ''MEMMOVE'';'#10'PROCEDURE MemSet(dst : ADDRESS; v, n : CARDINAL); INTRINSIC ''MEMSET'';'#10'PROCEDURE HeapAlloc(n : CARDINAL) : ADDRESS; INTRINSIC ''ALLOC'';'#10,
    'PROCEDURE FSqrt(x : LONGREAL) : LONGREAL; INTRINSIC ''SQRT'';'#10'PROCEDURE FSin(x : LONGREAL) : LONGREAL; INTRINSIC ''SIN'';'#10'PROCEDURE FCos(x : LONGREAL) : LONGREAL; INTRINSIC ''COS'';'#10'PROCEDURE FTan(x : LONGREAL) : LONGREAL; INTRINSIC ''TAN'';'#10,
    'PROCEDURE FArcTan(x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN'';'#10'PROCEDURE FArcTan2(y, x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN2'';'#10'PROCEDURE FExp(x : LONGREAL) : LONGREAL; INTRINSIC ''EXP'';'#10,
    'PROCEDURE FLn(x : LONGREAL) : LONGREAL; INTRINSIC ''LOG'';'#10'PROCEDURE FFloor(x : LONGREAL) : LONGREAL; INTRINSIC ''FLOOR'';'#10'PROCEDURE FCeiling(x : LONGREAL) : LONGREAL; INTRINSIC ''CEILING'';'#10,
    'PROCEDURE FTrunc(x : LONGREAL) : LONGREAL; INTRINSIC ''TRUNCATE'';'#10'PROCEDURE FAbs(x : LONGREAL) : LONGREAL; INTRINSIC ''FABS'';'#10'PROCEDURE FIsNaN(x : LONGREAL) : BOOLEAN; INTRINSIC ''ISNAN'';'#10#10'(* systeme *)'#10,
    'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10,
    '  (* mode 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture ; -1 si erreur *)'#10'PROCEDURE OsClose(fd : INTEGER);'#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10,
    'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'PROCEDURE OsExit(code : INTEGER);'#10'PROCEDURE OsSleep(ms : CARDINAL);'#10,
    'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'PROCEDURE OsTicks() : CARDINAL;'#10'PROCEDURE ArgCount() : CARDINAL;'#10'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10,
    'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10#10'(* sortie standard tamponnee, entree standard *)'#10'PROCEDURE OutChar(c : CHAR);'#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'PROCEDURE OutLn;'#10'PROCEDURE OutFlush;'#10,
    'PROCEDURE OutCard(n : CARDINAL);'#10'PROCEDURE OutInt(n : INTEGER);'#10'PROCEDURE SetOutput(fd : INTEGER);'#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'PROCEDURE SetInput(fd : INTEGER);'#10#10'(* fin du programme, erreurs *)'#10'PROCEDURE AtExit(p : PROC);'#10,
    'PROCEDURE Halt(code : INTEGER);'#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10#10'(* tas et coroutines *)'#10'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10,
    'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10#10'END M2RTS.'#10,
    '%%MOD M2RTS'#10'IMPLEMENTATION MODULE M2RTS;'#10#10'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10#10'CONST'#10'  OUTMAX = 512;'#10'  INMAX = 512;'#10'#IF DOS'#10'  SSSIZE = 32768;'#10'#ELSE'#10'  SSSIZE = 65536;'#10'#END'#10#10'VAR'#10,
    '  OutBuf : ARRAY [0..OUTMAX - 1] OF CHAR;'#10'  OutLen : CARDINAL;'#10'  OutFd : INTEGER;'#10'  InBuf : ARRAY [0..INMAX - 1] OF CHAR;'#10'  InPos, InLen : CARDINAL;'#10'  InFd : INTEGER;'#10'  Scr : ARRAY [0..31] OF INTEGER;'#10'  SSPtr, SSEnd : CARDINAL;'#10,
    '  ExitN : CARDINAL;'#10'  ExitProcs : ARRAY [0..15] OF PROC;'#10'  Finishing : BOOLEAN;'#10'  ArgsDone : BOOLEAN;'#10'  NArgs : CARDINAL;'#10'  ArgPos, ArgLen : ARRAY [0..63] OF CARDINAL;'#10'  ArgBuf : ARRAY [0..2047] OF CHAR;'#10'  ArgTop : CARDINAL;'#10,
    '  FreeList : ARRAY [0..64] OF ADDRESS;'#10'  BigFree : ADDRESS;'#10#10'#IF LINUX'#10'PROCEDURE Syscall(a, b, c, d : INTEGER) : INTEGER; INTRINSIC ''SYSCALL'';'#10'#END'#10'PROCEDURE StartupInfo(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPINFO'';'#10,
    'PROCEDURE StartupAddr(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPADDR'';'#10'PROCEDURE SetHeap(p, e : ADDRESS); INTRINSIC ''SETHEAP'';'#10'PROCEDURE CoSwitch(save, target : ADDRESS); INTRINSIC ''COSWITCH'';'#10,
    'PROCEDURE GetEbp() : CARDINAL; INTRINSIC ''GETEBP'';'#10#10'#IF WIN32'#10'VAR HIn, HOut, HErr : INTEGER;'#10'PROCEDURE GetStdHandle(n : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.GetStdHandle'';'#10,
    'PROCEDURE WriteFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pw, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.WriteFile'';'#10'PROCEDURE ReadFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pr, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.ReadFile'';'#10,
    'PROCEDURE CreateFileA(nm : ADDRESS; acc, share : CARDINAL; sec : ADDRESS; disp, flags : CARDINAL; tmpl : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.CreateFileA'';'#10'PROCEDURE CloseHandle(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.CloseHandle'';'#10,
    'PROCEDURE DeleteFileA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.DeleteFileA'';'#10'PROCEDURE MoveFileA(a, b : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.MoveFileA'';'#10,
    'PROCEDURE GetFileAttributesA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetFileAttributesA'';'#10'PROCEDURE SetFilePointer(h, lo : INTEGER; phi : ADDRESS; m : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.SetFilePointer'';'#10,
    'PROCEDURE GetProcessHeap() : INTEGER; EXTERNAL ''KERNEL32.GetProcessHeap'';'#10'PROCEDURE WHeapAlloc(h, f : INTEGER; n : CARDINAL) : ADDRESS; EXTERNAL ''KERNEL32.HeapAlloc'';'#10'PROCEDURE ExitProcess(c : INTEGER); EXTERNAL ''KERNEL32.ExitProcess'';'#10,
    'PROCEDURE GetTickCount() : CARDINAL; EXTERNAL ''KERNEL32.GetTickCount'';'#10'PROCEDURE WSleep(ms : CARDINAL); EXTERNAL ''KERNEL32.Sleep'';'#10'PROCEDURE GetLocalTime(p : ADDRESS); EXTERNAL ''KERNEL32.GetLocalTime'';'#10,
    'PROCEDURE GetCommandLineA() : ADDRESS; EXTERNAL ''KERNEL32.GetCommandLineA'';'#10'PROCEDURE GetEnvironmentVariableA(nm, buf : ADDRESS; n : CARDINAL) : CARDINAL; EXTERNAL ''KERNEL32.GetEnvironmentVariableA'';'#10,
    'PROCEDURE GetConsoleMode(h : INTEGER; pm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetConsoleMode'';'#10'#END'#10'#IF OS2'#10'PROCEDURE DosWrite(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosWrite'';'#10,
    'PROCEDURE DosRead(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosRead'';'#10,
    'PROCEDURE DosOpen(nm, ph, pact : ADDRESS; size, attr, flags, mode : CARDINAL; ea : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosOpen'';'#10'PROCEDURE DosClose(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosClose'';'#10,
    'PROCEDURE DosDelete(nm : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosDelete'';'#10'PROCEDURE DosMove(a, b : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosMove'';'#10,
    'PROCEDURE DosQueryPathInfo(nm : ADDRESS; level : INTEGER; buf : ADDRESS; cb : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryPathInfo'';'#10,
    'PROCEDURE DosSetFilePtr(h, ofs, m : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosSetFilePtr'';'#10'PROCEDURE DosAllocMem(pp : ADDRESS; cb, flags : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosAllocMem'';'#10,
    'PROCEDURE DosExit(act, code : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosExit'';'#10'PROCEDURE DosSleep(ms : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosSleep'';'#10'PROCEDURE DosGetDateTime(p : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosGetDateTime'';'#10,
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
    '  IF ReadFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10'  IF NOT Dos(3F00H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsRead;'#10#10,
    'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(19, fd, ofs, origin)'#10'#ELSIF OS2'#10'  Scr[2] := 0;'#10'  IF DosSetFilePtr(fd, ofs, origin, ADR(Scr[2])) # 0 THEN RETURN -1 END;'#10'  RETURN Scr[2]'#10'#ELSIF WIN32'#10,
    '  RETURN SetFilePointer(fd, ofs, NIL, origin)'#10'#ELSE'#10'  SetRegs(4200H + VAL(CARDINAL, origin), fd, CAST(CARDINAL, ofs) DIV 65536, CAST(CARDINAL, ofs) MOD 65536);'#10'  IF NOT DoInt(21H) THEN RETURN -1 END;'#10,
    '  RETURN VAL(INTEGER, Regs[3]) * 65536 + VAL(INTEGER, Regs[0])'#10'#END'#10'END OsSeek;'#10#10'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'VAR z : ARRAY [0..259] OF CHAR; h, r : INTEGER; fl, acc : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10,
    '  ToZ(name, z);'#10'#IF LINUX'#10'  IF mode = 0 THEN fl := 0 ELSIF mode = 1 THEN fl := 241H ELSIF mode = 2 THEN fl := 441H ELSE fl := 42H END;'#10'  h := Syscall(5, CAST(INTEGER, ADR(z)), fl, 420);'#10'  IF h < 0 THEN OsError := -h; RETURN -1 END;'#10,
    '  RETURN h'#10'#ELSIF OS2'#10'  IF mode = 0 THEN fl := 1; acc := 40H'#10'  ELSIF mode = 1 THEN fl := 12H; acc := 41H'#10'  ELSIF mode = 2 THEN fl := 11H; acc := 41H'#10'  ELSE fl := 11H; acc := 42H'#10'  END;'#10'  Scr[1] := 0;'#10,
    '  OsError := DosOpen(ADR(z), ADR(Scr[1]), ADR(Scr[2]), 0, 0, fl, acc, NIL);'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  h := Scr[1];'#10'  IF mode = 2 THEN r := DosSetFilePtr(h, 0, 2, ADR(Scr[2])) END;'#10'  RETURN h'#10'#ELSIF WIN32'#10,
    '  IF mode = 0 THEN acc := 80000000H; fl := 3'#10'  ELSIF mode = 1 THEN acc := 40000000H; fl := 2'#10'  ELSIF mode = 2 THEN acc := 40000000H; fl := 4'#10'  ELSE acc := 0C0000000H; fl := 4'#10'  END;'#10'  h := CreateFileA(ADR(z), acc, 3, NIL, fl, 80H, NIL);'#10,
    '  IF h = -1 THEN OsError := 2; RETURN -1 END;'#10'  IF mode = 2 THEN r := SetFilePointer(h, 0, NIL, 2) END;'#10'  RETURN h'#10'#ELSE'#10'  IF mode = 0 THEN ok := Dos(3D00H, 0, 0, ADR(z))'#10'  ELSIF mode = 1 THEN ok := Dos(3C00H, 0, 0, ADR(z))'#10'  ELSE'#10,
    '    IF mode = 2 THEN ok := Dos(3D01H, 0, 0, ADR(z)) ELSE ok := Dos(3D02H, 0, 0, ADR(z)) END;'#10'    IF NOT ok THEN ok := Dos(3C00H, 0, 0, ADR(z)) END'#10'  END;'#10'  IF NOT ok THEN RETURN -1 END;'#10'  h := Regs[0];'#10,
    '  IF mode = 2 THEN r := OsSeek(h, 0, 2) END;'#10'  RETURN h'#10'#END'#10'END OsOpen;'#10#10'PROCEDURE OsClose(fd : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(6, fd, 0, 0)'#10'#ELSIF OS2'#10'  r := DosClose(fd)'#10'#ELSIF WIN32'#10,
    '  r := CloseHandle(fd)'#10'#ELSE'#10'  ok := Dos(3E00H, fd, 0, NIL)'#10'#END'#10'END OsClose;'#10#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10,
    '  RETURN Syscall(10, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosDelete(ADR(z)) = 0'#10'#ELSIF WIN32'#10'  RETURN DeleteFileA(ADR(z)) # 0'#10'#ELSE'#10'  RETURN Dos(4100H, 0, 0, ADR(z))'#10'#END'#10'END OsDelete;'#10#10,
    'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'VAR za, zb : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(old, za);'#10'  ToZ(new, zb);'#10'#IF LINUX'#10'  RETURN Syscall(38, CAST(INTEGER, ADR(za)), CAST(INTEGER, ADR(zb)), 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosMove(ADR(za), ADR(zb)) = 0'#10'#ELSIF WIN32'#10'  RETURN MoveFileA(ADR(za), ADR(zb)) # 0'#10'#ELSE'#10'  SetRegs(5600H, 0, 0, 0);'#10'  SetPtr(3, 6, ADR(za));'#10'  SetPtr(5, 7, ADR(zb));'#10'  RETURN DoInt(21H)'#10'#END'#10'END OsRename;'#10#10,
    'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(33, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosQueryPathInfo(ADR(z), 1, ADR(Scr[8]), 24) = 0'#10,
    '#ELSIF WIN32'#10'  RETURN GetFileAttributesA(ADR(z)) # -1'#10'#ELSE'#10'  RETURN Dos(4300H, 0, 0, ADR(z))'#10'#END'#10'END OsExists;'#10#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p, q : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  p := Syscall(45, 0, 0, 0);'#10,
    '  q := Syscall(45, p + VAL(INTEGER, n), 0, 0);'#10'  IF q < p + VAL(INTEGER, n) THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, p)'#10'#ELSIF OS2'#10'  Scr[3] := 0;'#10'  IF DosAllocMem(ADR(Scr[3]), n, 13H) # 0 THEN RETURN NIL END;'#10,
    '  RETURN CAST(ADDRESS, Scr[3])'#10'#ELSIF WIN32'#10'  RETURN WHeapAlloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  RETURN NIL'#10'#END'#10'END OsAlloc;'#10#10'PROCEDURE OsExit(code : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(1, code, 0, 0)'#10,
    '#ELSIF OS2'#10'  r := DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10'  SetRegs(4C00H + CAST(CARDINAL, code) MOD 256, 0, 0, 0);'#10'  ok := DoInt(21H)'#10'#END'#10'END OsExit;'#10#10'PROCEDURE OsSleep(ms : CARDINAL);'#10'VAR r : INTEGER; t0 : CARDINAL;'#10,
    'BEGIN'#10'  IF ms = 0 THEN RETURN END;'#10'#IF LINUX'#10'  Scr[4] := ms DIV 1000;'#10'  Scr[5] := (ms MOD 1000) * 1000000;'#10'  r := Syscall(162, CAST(INTEGER, ADR(Scr[4])), 0, 0)'#10'#ELSIF OS2'#10'  r := DosSleep(ms)'#10'#ELSIF WIN32'#10'  WSleep(ms)'#10'#ELSE'#10,
    '  t0 := OsTicks();'#10'  WHILE OsTicks() - t0 < ms DO END'#10'#END'#10'END OsSleep;'#10#10'PROCEDURE OsTicks() : CARDINAL;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10,
    '  RETURN CAST(CARDINAL, Scr[0]) * 1000 + CAST(CARDINAL, Scr[1]) DIV 1000'#10'#ELSIF OS2'#10'  Scr[9] := 0;'#10'  r := DosQuerySysInfo(14, 14, ADR(Scr[9]), 4);'#10'  RETURN Scr[9]'#10'#ELSIF WIN32'#10'  RETURN GetTickCount()'#10'#ELSE'#10,
    '  RETURN CAST(CARDINAL, Peek(CAST(ADDRESS, 0040006CH))) * 55'#10'#END'#10'END OsTicks;'#10#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'VAR r, z, era, doe, yoe, doy, mp : INTEGER; t : CARDINAL;'#10'BEGIN'#10,
    '  y := 1970; mo := 1; d := 1; h := 0; mi := 0; s := 0; ms := 0;'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  t := Scr[0];'#10'  ms := CAST(CARDINAL, Scr[1]) DIV 1000;'#10'  s := t MOD 60; t := t DIV 60;'#10,
    '  mi := t MOD 60; t := t DIV 60;'#10'  h := t MOD 24; t := t DIV 24;'#10'  z := VAL(INTEGER, t) + 719468;'#10'  era := z DIV 146097;'#10'  doe := z - era * 146097;'#10'  yoe := (doe - doe DIV 1460 + doe DIV 36524 - doe DIV 146096) DIV 365;'#10,
    '  doy := doe - (365 * yoe + yoe DIV 4 - yoe DIV 100);'#10'  mp := (5 * doy + 2) DIV 153;'#10'  d := doy - (153 * mp + 2) DIV 5 + 1;'#10'  IF mp < 10 THEN mo := mp + 3 ELSE mo := mp - 9 END;'#10'  y := yoe + era * 400;'#10'  IF mo <= 2 THEN INC(y) END'#10,
    '#ELSIF OS2'#10'  r := DosGetDateTime(ADR(Scr[6]));'#10'  h := PeekB(ADR(Scr[6])); mi := PeekB(ADR(Scr[6]) + 1);'#10'  s := PeekB(ADR(Scr[6]) + 2); ms := PeekB(ADR(Scr[6]) + 3) * 10;'#10'  d := PeekB(ADR(Scr[6]) + 4); mo := PeekB(ADR(Scr[6]) + 5);'#10,
    '  y := PeekW(ADR(Scr[6]) + 6)'#10'#ELSIF WIN32'#10'  GetLocalTime(ADR(Scr[6]));'#10'  y := PeekW(ADR(Scr[6])); mo := PeekW(ADR(Scr[6]) + 2);'#10'  d := PeekW(ADR(Scr[6]) + 6); h := PeekW(ADR(Scr[6]) + 8);'#10,
    '  mi := PeekW(ADR(Scr[6]) + 10); s := PeekW(ADR(Scr[6]) + 12);'#10'  ms := PeekW(ADR(Scr[6]) + 14)'#10'#ELSE'#10'  SetRegs(2A00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    y := Regs[2]; mo := Regs[3] DIV 256; d := Regs[3] MOD 256'#10'  END;'#10,
    '  SetRegs(2C00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    h := Regs[2] DIV 256; mi := Regs[2] MOD 256;'#10'    s := Regs[3] DIV 256; ms := (Regs[3] MOD 256) * 10'#10'  END'#10'#END'#10'END OsDateTime;'#10#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10,
    'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(54, fd, 5401H, CAST(INTEGER, ADR(Scr[16]))) = 0'#10'#ELSIF OS2'#10'  Scr[6] := 0;'#10'  r := DosQueryHType(fd, ADR(Scr[6]), ADR(Scr[7]));'#10'  RETURN Scr[6] MOD 256 = 1'#10'#ELSIF WIN32'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSE r := HErr END;'#10'  RETURN GetConsoleMode(r, ADR(Scr[6])) # 0'#10'#ELSE'#10'  IF NOT Dos(4400H, fd, 0, NIL) THEN RETURN FALSE END;'#10'  RETURN Regs[3] MOD 256 >= 128'#10'#END'#10'END OsIsConsole;'#10#10,
    '(* ---------------- arguments, environnement ---------------- *)'#10#10'PROCEDURE ArgAdd(p : ADDRESS; n : CARDINAL);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  IF NArgs > 63 THEN RETURN END;'#10'  ArgPos[NArgs] := ArgTop;'#10'  i := 0;'#10,
    '  WHILE (i < n) AND (ArgTop < 2047) DO'#10'    ArgBuf[ArgTop] := CHR(PeekB(p + i)); INC(ArgTop); INC(i)'#10'  END;'#10'  ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'  INC(NArgs)'#10'END ArgAdd;'#10#10'PROCEDURE SplitArgs(p : ADDRESS; n : CARDINAL);'#10,
    'VAR i, c : CARDINAL; quote : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10'    (* blancs et caracteres de controle (CR de la queue de commande DOS) *)'#10'    WHILE (i < n) AND (PeekB(p + i) <= 32) DO INC(i) END;'#10,
    '    IF (i >= n) OR (NArgs > 63) THEN EXIT END;'#10'    ArgPos[NArgs] := ArgTop;'#10'    quote := FALSE;'#10'    LOOP'#10'      IF i >= n THEN EXIT END;'#10'      c := PeekB(p + i);'#10'      IF (c < 32) OR ((c = 32) OR (c = 9)) AND NOT quote THEN EXIT END;'#10,
    '      IF c = 34 THEN quote := NOT quote'#10'      ELSIF ArgTop < 2047 THEN ArgBuf[ArgTop] := CHR(c); INC(ArgTop)'#10'      END;'#10'      INC(i)'#10'    END;'#10'    ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'    INC(NArgs)'#10'  END'#10'END SplitArgs;'#10#10,
    'PROCEDURE LoadArgs;'#10'VAR p, q : ADDRESS; n, i : CARDINAL;'#10'BEGIN'#10'  IF ArgsDone THEN RETURN END;'#10'  ArgsDone := TRUE;'#10'  NArgs := 0; ArgTop := 0;'#10'#IF LINUX'#10'  p := StartupInfo(0);'#10'  n := Peek(p);'#10'  i := 0;'#10'  WHILE i < n DO'#10,
    '    q := CAST(ADDRESS, Peek(p + 4 + 4 * i));'#10'    ArgAdd(q, ZLen(q));'#10'    INC(i)'#10'  END'#10'#ELSIF OS2'#10'  p := StartupInfo(0);'#10'  IF p # NIL THEN'#10'    n := ZLen(p);'#10'    ArgAdd(p, n);'#10'    q := p + n + 1;'#10'    SplitArgs(q, ZLen(q))'#10'  END'#10'#ELSIF WIN32'#10,
    '  p := GetCommandLineA();'#10'  SplitArgs(p, ZLen(p))'#10'#ELSE'#10'  p := StartupInfo(0);   (* PSP:0000 (pointeur long) *)'#10'  (* nom du programme : apres l''environnement (deux 0, puis un mot) *)'#10'  q := CAST(ADDRESS, PeekW(p + 2CH) * 65536);'#10,
    '  IF q # NIL THEN'#10'    i := 0;'#10'    WHILE (i < 32000) AND NOT ((PeekB(q + i) = 0) AND (PeekB(q + i + 1) = 0)) DO INC(i) END;'#10'    q := q + i + 4;'#10'    ArgAdd(q, ZLen(q))'#10'  ELSE'#10'    ArgAdd(p, 0)'#10'  END;'#10'  n := PeekB(p + 80H);'#10,
    '  SplitArgs(p + 81H, n)'#10'#END'#10'END LoadArgs;'#10#10'PROCEDURE ArgCount() : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF NArgs = 0 THEN RETURN 0 END;'#10'  RETURN NArgs - 1'#10'END ArgCount;'#10#10'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR i : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF n >= NArgs THEN s[0] := 0C; RETURN FALSE END;'#10'  i := 0;'#10'  WHILE (i < ArgLen[n]) AND (i <= HIGH(s)) DO s[i] := ArgBuf[ArgPos[n] + i]; INC(i) END;'#10'  IF i <= HIGH(s) THEN s[i] := 0C END;'#10'  RETURN TRUE'#10,
    'END GetArg;'#10#10'PROCEDURE CapC(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END CapC;'#10#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR z : ARRAY [0..259] OF CHAR; p, e : ADDRESS; i, k, n : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'  n := ZLen(ADR(z));'#10'  v[0] := 0C;'#10'  p := NIL;'#10'#IF OS2'#10'  Scr[7] := 0;'#10'  IF DosScanEnv(ADR(z), ADR(Scr[7])) # 0 THEN RETURN FALSE END;'#10,
    '  p := CAST(ADDRESS, Scr[7]);'#10'#ELSIF WIN32'#10'  k := GetEnvironmentVariableA(ADR(z), ADR(v), HIGH(v) + 1);'#10'  RETURN (k > 0) AND (k <= HIGH(v));'#10'#ELSE'#10'#IF LINUX'#10'  e := StartupInfo(0);'#10'  e := e + 8 + 4 * CAST(CARDINAL, Peek(e));'#10'  k := 0;'#10,
    '  WHILE (p = NIL) AND (Peek(e + 4 * k) # 0) DO'#10'    p := CAST(ADDRESS, Peek(e + 4 * k));'#10'#ELSE'#10'  e := CAST(ADDRESS, PeekW(StartupInfo(0) + 2CH) * 65536);'#10'  k := 0;'#10'  WHILE (p = NIL) AND (e # NIL) AND (PeekB(e + k) # 0) DO'#10'    p := e + k;'#10,
    '#END'#10'    ok := TRUE;'#10'    i := 0;'#10'    WHILE ok AND (i < n) DO'#10'      IF CapC(CHR(PeekB(p + i))) # CapC(z[i]) THEN ok := FALSE END;'#10'      INC(i)'#10'    END;'#10'    IF ok AND (PeekB(p + n) = 61) THEN p := p + n + 1'#10'    ELSE'#10'#IF LINUX'#10'      INC(k);'#10,
    '#ELSE'#10'      k := k + ZLen(p) + 1;'#10'#END'#10'      p := NIL'#10'    END'#10'  END;'#10'#END'#10'  IF p = NIL THEN RETURN FALSE END;'#10'  i := 0;'#10'  WHILE (i <= HIGH(v)) AND (PeekB(p + i) # 0) DO v[i] := CHR(PeekB(p + i)); INC(i) END;'#10,
    '  IF i <= HIGH(v) THEN v[i] := 0C END;'#10'  RETURN TRUE'#10'END GetEnv;'#10#10'(* ---------------- sortie et entree standard ---------------- *)'#10#10'PROCEDURE OutFlush;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF OutLen > 0 THEN'#10,
    '    r := OsWrite(OutFd, ADR(OutBuf), OutLen);'#10'    OutLen := 0'#10'  END'#10'END OutFlush;'#10#10'PROCEDURE OutChar(c : CHAR);'#10'BEGIN'#10'  IF OutLen >= OUTMAX THEN OutFlush END;'#10'  OutBuf[OutLen] := c;'#10'  INC(OutLen)'#10'END OutChar;'#10#10,
    'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO OutChar(s[i]); INC(i) END'#10'END OutStr;'#10#10'PROCEDURE OutLn;'#10'BEGIN'#10'#IF NOT LINUX'#10'  OutChar(15C);'#10'#END'#10'  OutChar(12C);'#10,
    '  IF OsIsConsole(OutFd) THEN OutFlush END'#10'END OutLn;'#10#10'PROCEDURE OutCard(n : CARDINAL);'#10'VAR b : ARRAY [0..11] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10,
    '  WHILE i > 0 DO DEC(i); OutChar(b[i]) END'#10'END OutCard;'#10#10'PROCEDURE OutInt(n : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN'#10'    OutChar(''-'');'#10'    OutCard(CAST(CARDINAL, -(n + 1)) + 1)'#10'  ELSE OutCard(n)'#10'  END'#10'END OutInt;'#10#10,
    'PROCEDURE SetOutput(fd : INTEGER);'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := fd'#10'END SetOutput;'#10#10'PROCEDURE SetInput(fd : INTEGER);'#10'BEGIN'#10'  InFd := fd;'#10'  InPos := 0; InLen := 0'#10'END SetInput;'#10#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'VAR r : INTEGER;'#10,
    'BEGIN'#10'  IF InPos >= InLen THEN'#10'    IF InFd = 0 THEN OutFlush END;'#10'    r := OsRead(InFd, ADR(InBuf), INMAX);'#10'    IF r <= 0 THEN InLen := 0; InPos := 0; c := 0C; RETURN FALSE END;'#10'    InLen := r; InPos := 0'#10'  END;'#10'  c := InBuf[InPos];'#10,
    '  INC(InPos);'#10'  RETURN TRUE'#10'END InChar;'#10#10'(* ---------------- fin du programme, erreurs ---------------- *)'#10#10'PROCEDURE AtExit(p : PROC);'#10'BEGIN'#10'  IF ExitN <= 15 THEN ExitProcs[ExitN] := p; INC(ExitN) END'#10'END AtExit;'#10#10'PROCEDURE RunExit;'#10,
    'VAR p : PROC;'#10'BEGIN'#10'  IF Finishing THEN RETURN END;'#10'  Finishing := TRUE;'#10'  WHILE ExitN > 0 DO'#10'    DEC(ExitN);'#10'    p := ExitProcs[ExitN];'#10'    p'#10'  END;'#10'  OutFlush'#10'END RunExit;'#10#10'PROCEDURE Halt(code : INTEGER);'#10'BEGIN'#10'  RunExit;'#10'  OsExit(code)'#10,
    'END Halt;'#10#10'PROCEDURE Finish;'#10'BEGIN'#10'  RunExit;'#10'  OsExit(ExitCode)'#10'END Finish;'#10#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'VAR f, l : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := 2;'#10'  OutLn;'#10'  OutStr("Erreur d''ex'#130'cution : ");'#10,
    '  OutStr(msg);'#10'  f := CurPos DIV 65536;'#10'  l := CurPos MOD 65536;'#10'  IF (l > 0) AND (FileTab # NIL) AND (f < FileCnt) THEN'#10'    OutStr('' ('');'#10'    p := CAST(ADDRESS, Peek(FileTab + 4 * f));'#10,
    '    WHILE PeekB(p) # 0 DO OutChar(CHR(PeekB(p))); p := p + 1 END;'#10'    OutStr('', ligne '');'#10'    OutCard(l);'#10'    OutChar('')'')'#10'  END;'#10'  OutLn;'#10'  OutFlush;'#10'  OutFd := 1;'#10'  RunExit;'#10'  OsExit(1)'#10'END Error;'#10#10'PROCEDURE IndexError;'#10'BEGIN'#10,
    '  Error(''indice hors des bornes du tableau'')'#10'END IndexError;'#10#10'PROCEDURE RangeError;'#10'BEGIN'#10'  Error("valeur hors de l''intervalle")'#10'END RangeError;'#10#10'PROCEDURE CaseError;'#10'BEGIN'#10'  Error(''aucune branche du CASE pour cette valeur'')'#10'END CaseError;'#10,
    #10'PROCEDURE NoReturn;'#10'BEGIN'#10'  Error(''fin de fonction sans RETURN'')'#10'END NoReturn;'#10#10'PROCEDURE AssertFail(msg : ADDRESS);'#10'VAR m : ARRAY [0..199] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  IF msg # NIL THEN'#10,
    '    WHILE (i < 199) AND (PeekB(msg + i) # 0) DO m[i] := CHR(PeekB(msg + i)); INC(i) END'#10'  END;'#10'  m[i] := 0C;'#10'  IF i = 0 THEN Error(''assertion fausse (ASSERT)'') ELSE Error(m) END'#10'END AssertFail;'#10#10'PROCEDURE ThrowOverflow;'#10'BEGIN'#10,
    '  Error(''d'#130'bordement arithm'#130'tique'')'#10'END ThrowOverflow;'#10#10'PROCEDURE ThrowNull;'#10'BEGIN'#10'  Error(''pointeur NIL d'#130'r'#130'f'#130'renc'#130''')'#10'END ThrowNull;'#10#10'PROCEDURE ThrowDivZero;'#10'BEGIN'#10'  Error(''division par z'#130'ro'')'#10'END ThrowDivZero;'#10#10'PROCEDURE ThrowCast;'#10'BEGIN'#10,
    '  Error(''conversion impossible'')'#10'END ThrowCast;'#10#10'PROCEDURE ThrowTooBig;'#10'BEGIN'#10'  Error(''bloc trop grand pour le tas'')'#10'END ThrowTooBig;'#10#10'PROCEDURE StackOverflow;'#10'BEGIN'#10'  StackLo := 0;'#10'  Error(''d'#130'bordement de la pile'')'#10'END StackOverflow;'#10#10,
    'PROCEDURE Unhandled(e : INTEGER);'#10'BEGIN'#10'  Error(''exception'')'#10'END Unhandled;'#10#10'PROCEDURE MoreHeap(size : CARDINAL);'#10'VAR n : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  n := size + 64;'#10'  IF n < 1048576 THEN n := 1048576 END;'#10'  p := OsAlloc(n);'#10,
    '  IF p = NIL THEN Error(''m'#130'moire insuffisante'') END;'#10'  MemSet(p, 0, n);'#10'  SetHeap(p, p + (n - 16))'#10'END MoreHeap;'#10#10'PROCEDURE MulOvf4(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER; neg : BOOLEAN; ua, ub : CARDINAL;'#10'BEGIN'#10,
    '  neg := (a < 0) # (b < 0);'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  IF (ua # 0) AND (ub > 0FFFFFFFFH DIV ua) THEN ThrowOverflow END;'#10,
    '  ua := ua * ub;'#10'  IF neg THEN'#10'    IF ua > 80000000H THEN ThrowOverflow END;'#10'    RETURN -CAST(INTEGER, ua - 1) - 1'#10'  END;'#10'  IF ua > 7FFFFFFFH THEN ThrowOverflow END;'#10'  RETURN ua'#10'END MulOvf4;'#10#10'PROCEDURE MulOvfU4(a, b : CARDINAL) : CARDINAL;'#10,
    'BEGIN'#10'  IF (a # 0) AND (b > 0FFFFFFFFH DIV a) THEN ThrowOverflow END;'#10'  RETURN a * b'#10'END MulOvfU4;'#10#10'(* ---------------- operations du langage ---------------- *)'#10#10'PROCEDURE DivI(a, b : INTEGER) : INTEGER;'#10,
    '(* division entiere arrondie vers moins l''infini (DIV de Modula-2) *)'#10'VAR ua, ub, q : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  q := ua DIV ub;'#10'  IF (a < 0) = (b < 0) THEN RETURN q END;'#10'  IF ua MOD ub # 0 THEN INC(q) END;'#10'  RETURN -CAST(INTEGER, q)'#10'END DivI;'#10#10,
    'PROCEDURE ModI(a, b : INTEGER) : INTEGER;'#10'(* reste du meme signe que le diviseur *)'#10'VAR ua, ub, r : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  r := ua MOD ub;'#10'  IF r = 0 THEN RETURN 0 END;'#10'  IF (a < 0) = (b < 0) THEN'#10'    IF b < 0 THEN RETURN -CAST(INTEGER, r) END;'#10'    RETURN r'#10'  END;'#10,
    '  IF b < 0 THEN RETURN CAST(INTEGER, r) - CAST(INTEGER, ub) END;'#10'  RETURN CAST(INTEGER, ub - r)'#10'END ModI;'#10#10'PROCEDURE Cap(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  CASE ORD(c) OF'#10,
    '    130 : RETURN 220C'#10'  | 138 : RETURN 324C'#10'  | 133 : RETURN 267C'#10'  | 135 : RETURN 200C'#10'  | 136 : RETURN 322C'#10'  | 129 : RETURN 232C'#10'  ELSE'#10'  END;'#10'  RETURN c'#10'END Cap;'#10#10'PROCEDURE SetRange(lo, hi : INTEGER) : BITSET;'#10,
    'VAR s : BITSET; i : INTEGER;'#10'BEGIN'#10'  s := {};'#10'  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 31 THEN hi := 31 END;'#10'  i := lo;'#10'  WHILE i <= hi DO INCL(s, i); INC(i) END;'#10'  RETURN s'#10'END SetRange;'#10#10,
    'PROCEDURE SmallIn(e : INTEGER; s : BITSET) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RETURN FALSE END;'#10'  RETURN ODD(SHR(CAST(CARDINAL, s), e))'#10'END SmallIn;'#10#10'PROCEDURE SetIncl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITOR(CAST(CARDINAL, s), SHL(1, e)))'#10'END SetIncl;'#10#10'PROCEDURE SetExcl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RangeError END;'#10,
    '  RETURN CAST(BITSET, BITAND(CAST(CARDINAL, s), BITXOR(0FFFFFFFFH, SHL(1, e))))'#10'END SetExcl;'#10#10'PROCEDURE BigIn(e : INTEGER; s : ADDRESS) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RETURN FALSE END;'#10,
    '  RETURN ODD(PeekB(s + CAST(CARDINAL, e) DIV 8) DIV VAL(CARDINAL, SHL(1, e MOD 8)))'#10'END BigIn;'#10#10'PROCEDURE BigInR(s : ADDRESS; e : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN BigIn(e, s)'#10'END BigInR;'#10#10'PROCEDURE BigIncl(s : ADDRESS; e : INTEGER);'#10,
    'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITOR(PeekB(p), SHL(1, e MOD 8)))'#10'END BigIncl;'#10#10'PROCEDURE BigExcl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITAND(PeekB(p), 255 - SHL(1, e MOD 8)))'#10'END BigExcl;'#10#10'PROCEDURE BigInclRange(s : ADDRESS; lo, hi : INTEGER);'#10'BEGIN'#10'  IF lo < 0 THEN lo := 0 END;'#10,
    '  IF hi > 255 THEN hi := 255 END;'#10'  WHILE lo <= hi DO BigIncl(s, lo); INC(lo) END'#10'END BigInclRange;'#10#10'PROCEDURE BigSetOp(a, b, d : ADDRESS; op : INTEGER);'#10'VAR i : CARDINAL; x, y, r : CARDINAL;'#10'BEGIN'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    CASE op OF'#10'      1 : r := BITOR(x, y)'#10'    | 2 : r := BITAND(x, y)'#10'    | 3 : r := BITAND(x, BITXOR(y, 0FFFFFFFFH))'#10'    ELSE r := BITXOR(x, y)'#10'    END;'#10'    Poke(d + 4 * i, r)'#10'  END'#10,
    'END BigSetOp;'#10#10'PROCEDURE BigSetCmp(a, b : ADDRESS; cc : INTEGER) : BOOLEAN;'#10'VAR i : CARDINAL; x, y : CARDINAL; eq, le, ge : BOOLEAN;'#10'BEGIN'#10'  eq := TRUE; le := TRUE; ge := TRUE;'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    IF x # y THEN eq := FALSE END;'#10'    IF BITAND(x, BITXOR(y, 0FFFFFFFFH)) # 0 THEN le := FALSE END;'#10'    IF BITAND(y, BITXOR(x, 0FFFFFFFFH)) # 0 THEN ge := FALSE END'#10'  END;'#10'  CASE cc OF'#10,
    '    1 : RETURN eq'#10'  | 2 : RETURN NOT eq'#10'  | 4 : RETURN le'#10'  | 6 : RETURN ge'#10'  ELSE RETURN FALSE'#10'  END'#10'END BigSetCmp;'#10#10'PROCEDURE MaxI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxI;'#10,
    'PROCEDURE MinI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinI;'#10'PROCEDURE MaxC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxC;'#10'PROCEDURE MinC(a, b : CARDINAL) : CARDINAL;'#10,
    'BEGIN IF a < b THEN RETURN a END; RETURN b END MinC;'#10'PROCEDURE MaxR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxR;'#10'PROCEDURE MinR(a, b : LONGREAL) : LONGREAL;'#10,
    'BEGIN IF a < b THEN RETURN a END; RETURN b END MinR;'#10#10'PROCEDURE RoundR(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10'  RETURN -FFloor(-x + 0.5)'#10'END RoundR;'#10#10'PROCEDURE Shift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF n >= 32 THEN RETURN 0 ELSIF n <= -32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SHL(v, n)'#10'  ELSE RETURN SHR(v, -n)'#10'  END'#10'END Shift;'#10#10'PROCEDURE Rotate(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  n := n MOD 32;'#10'  IF n = 0 THEN RETURN v END;'#10,
    '  RETURN BITOR(SHL(v, n), SHR(v, 32 - n))'#10'END Rotate;'#10#10'(* ---------------- pile secondaire ---------------- *)'#10#10'PROCEDURE SSInit;'#10'VAR a : ADDRESS;'#10'BEGIN'#10'  a := HeapAlloc(SSSIZE);'#10'  SSPtr := CAST(CARDINAL, a);'#10'  SSEnd := SSPtr + SSSIZE'#10,
    'END SSInit;'#10#10'PROCEDURE SSMark() : CARDINAL;'#10'BEGIN'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  RETURN SSPtr'#10'END SSMark;'#10#10'PROCEDURE SSAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p : CARDINAL;'#10'BEGIN'#10'  n := (n + 3) DIV 4 * 4;'#10'  IF SSPtr = 0 THEN SSInit END;'#10,
    '  IF (n > SSEnd - SSPtr) THEN'#10'    (* trop petit : un bloc du tas *)'#10'    RETURN HeapAlloc(n)'#10'  END;'#10'  p := SSPtr;'#10'  SSPtr := SSPtr + n;'#10'  RETURN CAST(ADDRESS, p)'#10'END SSAlloc;'#10#10'PROCEDURE SSRelease(m : CARDINAL);'#10'BEGIN'#10,
    '  IF m # 0 THEN SSPtr := m END'#10'END SSRelease;'#10#10'(* ---------------- tas (NEW, DISPOSE, Storage) ---------------- *)'#10#10'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL; q, prev : ADDRESS;'#10'BEGIN'#10'  IF n = 0 THEN n := 1 END;'#10,
    '  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    IF FreeList[k] # NIL THEN'#10'      p := FreeList[k];'#10'      FreeList[k] := CAST(ADDRESS, Peek(p));'#10'      MemSet(p, 0, n);'#10'      RETURN'#10'    END'#10'  ELSE'#10,
    '    q := BigFree; prev := NIL;'#10'    WHILE q # NIL DO'#10'      IF CAST(CARDINAL, Peek(q + 4)) = n THEN'#10'        IF prev = NIL THEN BigFree := CAST(ADDRESS, Peek(q)) ELSE Poke(prev, Peek(q)) END;'#10'        MemSet(q, 0, n);'#10'        p := q;'#10,
    '        RETURN'#10'      END;'#10'      prev := q;'#10'      q := CAST(ADDRESS, Peek(q))'#10'    END'#10'  END;'#10'  p := HeapAlloc(n)'#10'END Allocate;'#10#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL;'#10'BEGIN'#10'  IF p = NIL THEN RETURN END;'#10,
    '  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    Poke(p, CAST(INTEGER, FreeList[k]));'#10'    FreeList[k] := p'#10'  ELSE'#10'    Poke(p, CAST(INTEGER, BigFree));'#10'    Poke(p + 4, n);'#10'    BigFree := p'#10'  END;'#10,
    '  p := NIL'#10'END Deallocate;'#10#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'BEGIN'#10'#IF DOS'#10'  RETURN n < 65000'#10'#ELSE'#10'  RETURN n < 40000000H'#10'#END'#10'END HeapAvailable;'#10#10'(* ---------------- coroutines ---------------- *)'#10#10,
    'PROCEDURE CoStart(p : PROC);'#10'BEGIN'#10'  p;'#10'  Halt(0)'#10'END CoStart;'#10#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'VAR top : ADDRESS; lin, seg : CARDINAL;'#10'BEGIN'#10,
    '  IF n < 256 THEN Error(''espace de travail trop petit (NEWPROCESS)'') END;'#10'  StackLo := 0;   (* coroutines : plus de controle de la pile *)'#10'#IF DOS'#10'  lin := (CAST(CARDINAL, ws) DIV 65536) * 16 + CAST(CARDINAL, ws) MOD 65536 + n - 32;'#10,
    '  IF lin >= 0FFE0H THEN seg := (lin - 0FFE0H + 15) DIV 16 ELSE seg := 0 END;  (* cadre sous FFFFh *)'#10'  top := CAST(ADDRESS, seg * 65536 + (lin - seg * 16));'#10'#ELSE'#10'  top := ws + ((n - 32) DIV 4 * 4);'#10'#END'#10'  MemSet(top, 0, 32);'#10,
    '  Poke(top + 20, CAST(INTEGER, ADR(CoStart)));'#10'  Poke(top + 24, 0);'#10'  Poke(top + 28, CAST(INTEGER, p));'#10'  prc := top'#10'END NewProcess;'#10#10'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10'VAR t : ADDRESS;'#10'BEGIN'#10'  t := to;'#10'  CoSwitch(ADR(from), t)'#10,
    'END Transfer;'#10#10'BEGIN'#10'  OutLen := 0;'#10'  OutFd := 1;'#10'  InFd := 0;'#10'  StackLo := 0;'#10'#IF NOT DOS'#10'  IF StackSize >= 65536 THEN StackLo := GetEbp() - StackSize + 32768 END;'#10'#END'#10'#IF WIN32'#10'  HIn := GetStdHandle(-10);'#10'  HOut := GetStdHandle(-11);'#10,
    '  HErr := GetStdHandle(-12);'#10'#END'#10'#IF DOS'#10'  RDs := CAST(CARDINAL, StartupAddr(0)) DIV 65536;'#10'#END'#10'END M2RTS.'#10'%%DEF F77RT'#10'DEFINITION MODULE F77RT;'#10#10'(* Support d''execution de F77C (Fortran 77) : arret, erreurs, chaines,'#10,
    '   puissances, nombres complexes, fonctions intrinseques qui ne sont pas'#10'   traduites en ligne, sous-programmes de la bibliotheque (GETARG, DATE,'#10'   RAND...) et toutes les entrees-sorties (unites, fichiers sequentiels et'#10,
    '   a acces direct, formates ou non, fichiers internes, formats, entrees et'#10'   sorties dirigees par liste). Les adresses sont passees comme ADDRESS ;'#10'   un nombre complexe en memoire temporaire occupe deux LONGREAL. *)'#10#10,
    'FROM SYSTEM IMPORT ADDRESS;'#10#10'VAR'#10'  ArgC : INTEGER;'#10#10'(* arret, erreurs *)'#10'PROCEDURE Stop(code : INTEGER; msg : ADDRESS; len : INTEGER);'#10'PROCEDURE Pause(code : INTEGER; msg : ADDRESS; len : INTEGER);'#10,
    'PROCEDURE IdxErr(v, lo, hi, dim : INTEGER; name : ADDRESS);'#10'PROCEDURE SubErr(i, j, len : INTEGER; name : ADDRESS);'#10'PROCEDURE RunErr(msg : ADDRESS);'#10'PROCEDURE GotoErr(v : INTEGER);'#10#10'(* chaines *)'#10,
    'PROCEDURE CAssign(d : ADDRESS; dl : INTEGER; s : ADDRESS; sl : INTEGER);'#10'PROCEDURE CCmp(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : INTEGER;'#10'PROCEDURE CCat(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : ADDRESS;'#10,
    'PROCEDURE TAlloc(n : INTEGER) : ADDRESS;'#10'PROCEDURE TMark() : INTEGER;'#10'PROCEDURE TRelease(m : INTEGER);'#10'PROCEDURE CIndex(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : INTEGER;'#10,
    'PROCEDURE CLenTrim(a : ADDRESS; al : INTEGER) : INTEGER;'#10'PROCEDURE CLge(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER; op : INTEGER) : INTEGER;'#10#10'(* arithmetique *)'#10'PROCEDURE PowII(a, b : INTEGER) : INTEGER;'#10,
    'PROCEDURE PowRI(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'PROCEDURE PowRR(x, y : LONGREAL) : LONGREAL;'#10'PROCEDURE PowCI(z : ADDRESS; n : INTEGER; r : ADDRESS);'#10'PROCEDURE PowCC(z, w, r : ADDRESS);'#10'PROCEDURE CMul(a, b, r : ADDRESS);'#10,
    'PROCEDURE CDiv(a, b, r : ADDRESS);'#10'PROCEDURE CAbs(re, im : LONGREAL) : LONGREAL;'#10'PROCEDURE CFunc(id : INTEGER; z, r : ADDRESS);'#10'PROCEDURE RFunc(id : INTEGER; x : LONGREAL) : LONGREAL;'#10'PROCEDURE RMod(a, b : LONGREAL) : LONGREAL;'#10,
    'PROCEDURE RNint(x : LONGREAL) : LONGREAL;'#10'PROCEDURE INint(x : LONGREAL) : INTEGER;'#10'PROCEDURE RToI(x : LONGREAL) : INTEGER;'#10'PROCEDURE IShft(i, n : INTEGER) : INTEGER;'#10'PROCEDURE IShftC(i, n, sz : INTEGER) : INTEGER;'#10,
    'PROCEDURE IBits(i, pos, len : INTEGER) : INTEGER;'#10'PROCEDURE DivZero;'#10#10'(* sous-programmes et fonctions de la bibliotheque (convention Fortran :'#10'   chaque argument est une adresse suivie d''une longueur) *)'#10,
    'PROCEDURE FGETARG(na : ADDRESS; nl : INTEGER; sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'PROCEDURE FIARGC() : INTEGER;'#10'PROCEDURE FDATE(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'PROCEDURE FTIME(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10,
    'PROCEDURE FIDATE(a : ADDRESS; al : INTEGER) : INTEGER;'#10'PROCEDURE FITIME(a : ADDRESS; al : INTEGER) : INTEGER;'#10'PROCEDURE FSECNDS(xa : ADDRESS; xl : INTEGER) : LONGREAL;'#10'PROCEDURE FCPUTIME(xa : ADDRESS; xl : INTEGER) : INTEGER;'#10,
    'PROCEDURE FSRAND(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'PROCEDURE FRAND(fa : ADDRESS; fl : INTEGER) : LONGREAL;'#10'PROCEDURE FIRAND(fa : ADDRESS; fl : INTEGER) : INTEGER;'#10'PROCEDURE FEXIT(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10,
    'PROCEDURE FFLUSH(ua : ADDRESS; ul : INTEGER) : INTEGER;'#10'PROCEDURE FSLEEP(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'PROCEDURE FGETENV(na : ADDRESS; nl : INTEGER; va : ADDRESS; vl : INTEGER) : INTEGER;'#10#10'(* entrees-sorties *)'#10,
    'PROCEDURE IoBegin(kind, flags, unit : INTEGER);'#10'PROCEDURE IoInternal(a : ADDRESS; len, nrec : INTEGER);'#10'PROCEDURE IoFmt(a : ADDRESS; len : INTEGER);'#10'PROCEDURE IoRec(n : INTEGER);'#10,
    'PROCEDURE IoSpec(code : INTEGER; a : ADDRESS; len : INTEGER);'#10'PROCEDURE IoStart;'#10'PROCEDURE IoItem(a : ADDRESS; typ, size, n : INTEGER);'#10'PROCEDURE IoEnd() : INTEGER;'#10#10'END F77RT.'#10'%%MOD F77RT'#10'IMPLEMENTATION MODULE F77RT;'#10#10,
    'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10'IMPORT M2RTS;'#10'FROM M2RTS IMPORT PeekB, PokeB, Peek, Poke, MemMove, MemSet, FFloor, FAbs,'#10,
    '  FSqrt, FExp, FLn, FSin, FCos, FArcTan2, FIsNaN, OutChar, OutStr, OutLn, OutFlush;'#10#10'CONST'#10'#IF DOS'#10'  RECMAX = 1024;'#10'  MAXOPEN = 12;'#10'  FMAX = 200;'#10'  TMPSIZE = 8192;'#10'  BUFSZ = 512;'#10'#ELSE'#10'  RECMAX = 4096;'#10'  MAXOPEN = 40;'#10'  FMAX = 400;'#10,
    '  TMPSIZE = 32768;'#10'  BUFSZ = 512;'#10'#END'#10'  (* sortes d''instructions *)'#10'  KREAD = 1; KWRITE = 2; KOPEN = 3; KCLOSE = 4; KINQ = 5; KREW = 6;'#10'  KBACK = 7; KENDF = 8;'#10'  (* types des elements *)'#10,
    '  TINT = 1; TREAL = 2; TCPLX = 4; TLOG = 6; TCHAR = 7;'#10'  (* descripteurs de format *)'#10'  FI = 1; FF = 2; FE = 3; FD = 4; FG = 5; FL = 6; FA = 7; FX = 8; FT = 9;'#10'  FTL = 10; FTR = 11; FSLASH = 12; FCOLON = 13; FP = 14; FS = 15; FSP = 16;'#10,
    '  FSS = 17; FBN = 18; FBZ = 19; FLIT = 20; FLP = 21; FRP = 22; FDOLLAR = 23;'#10'  FZ = 24; FO = 25; FB = 26;'#10'  (* erreurs d''E/S *)'#10'  EEOF = -1;'#10'  ENOTFOUND = 10; EEXISTS = 11; EOPEN = 12; EFMT = 20; EDATA = 21;'#10,
    '  EINT = 22; EREAL = 23; ELOGIC = 24; ELISTTYPE = 25; ERECLONG = 30;'#10'  ERECNO = 31; ENOREC = 32; EACCESS = 40; EFORM = 41; EOPER = 42;'#10'  EWRITE = 50; EREAD = 51; EUNIT = 60; ETOOMANY = 61; ERECL = 62; ESPEC = 63;'#10#10'TYPE'#10'  UnitRec = RECORD'#10,
    '    used : BOOLEAN;'#10'    num : INTEGER;'#10'    fd : INTEGER;'#10'    std : INTEGER;           (* 0 fichier, 1 entree, 2 sortie, 3 erreurs *)'#10'    named, direct, unformatted, scratch, blankZero, eofSeen : BOOLEAN;'#10'    recl, nextrec : INTEGER;'#10,
    '    buf : ADDRESS;'#10'    bpos, blen, bfile : INTEGER;   (* tampon : position, longueur, debut dans le fichier *)'#10'    mode : INTEGER;          (* 0 rien, 1 lecture, 2 ecriture *)'#10'    name : ARRAY [0..259] OF CHAR;'#10'  END;'#10'  FmtRec = RECORD'#10,
    '    code, rep, w, d, e, lit : INTEGER;'#10'  END;'#10#10'VAR'#10'  UTab : ARRAY [0..MAXOPEN - 1] OF UnitRec;'#10'  (* instruction en cours *)'#10'  Kind, Flags, UnitNo, Status, RecNo : INTEGER;'#10'  U : INTEGER;                (* indice dans UTab ou -1 *)'#10,
    '  Internal : BOOLEAN;'#10'  IntAdr : ADDRESS;'#10'  IntLen, IntN, IntRec : INTEGER;'#10'  FmtA : ADDRESS;'#10'  FmtLen : INTEGER;'#10'  ListDir, Unformatted : BOOLEAN;'#10'  Rec : ARRAY [0..RECMAX - 1] OF CHAR;'#10'  RecLen, RecPos, RecMax : INTEGER;'#10,
    '  NoAdvance : BOOLEAN;'#10'  (* format analyse *)'#10'  Fm : ARRAY [0..FMAX - 1] OF FmtRec;'#10'  FmN, Pc, RepLeft, Revert, Depth, ItemsDone : INTEGER;'#10'  StkPc, StkCnt : ARRAY [0..15] OF INTEGER;'#10'  Scale : INTEGER;'#10'  SignPlus, BlankZ : BOOLEAN;'#10,
    '  (* liste *)'#10'  LCol : INTEGER;'#10'  LRep, LNull : INTEGER;'#10'  LSlash, LFirst, LComma : BOOLEAN;'#10'  LTok : ARRAY [0..511] OF CHAR;'#10'  LTokLen : INTEGER;'#10'  LTokQuoted : BOOLEAN;'#10,
    '  LCh : INTEGER;              (* caractere d''avance, -2 : aucun, -1 : fin *)'#10'  (* non formate *)'#10'  UfStart, UfLen, UfMax : INTEGER;'#10'  (* specificateurs d''OPEN, CLOSE, INQUIRE *)'#10'  SpA : ARRAY [0..31] OF ADDRESS;'#10,
    '  SpL : ARRAY [0..31] OF INTEGER;'#10'  SpSet : ARRAY [0..31] OF BOOLEAN;'#10'  (* chaines temporaires *)'#10'  TmpBase : ADDRESS;'#10'  TmpTop : INTEGER;'#10'  (* divers *)'#10'  Seed : CARDINAL;'#10'  StartTicks : CARDINAL;'#10'  Msg : ARRAY [0..199] OF CHAR;'#10,
    '  MsgLen : INTEGER;'#10'  Pow : ARRAY [0..22] OF LONGREAL;'#10#10'(* ---------------- messages ---------------- *)'#10#10'PROCEDURE MClear;'#10'BEGIN MsgLen := 0; Msg[0] := 0C END MClear;'#10#10'PROCEDURE MStr(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO'#10'    IF MsgLen < 198 THEN Msg[MsgLen] := s[i]; INC(MsgLen) END;'#10'    INC(i)'#10'  END;'#10'  Msg[MsgLen] := 0C'#10'END MStr;'#10#10'PROCEDURE MMem(a : ADDRESS; n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i < n) AND (MsgLen < 198) DO Msg[MsgLen] := CHR(PeekB(a + i)); INC(MsgLen); INC(i) END;'#10'  Msg[MsgLen] := 0C'#10'END MMem;'#10#10'PROCEDURE MZ(a : ADDRESS);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF a = NIL THEN RETURN END;'#10'  i := 0;'#10,
    '  WHILE (PeekB(a + i) # 0) AND (MsgLen < 198) DO Msg[MsgLen] := CHR(PeekB(a + i)); INC(MsgLen); INC(i) END;'#10'  Msg[MsgLen] := 0C'#10'END MZ;'#10#10'PROCEDURE MInt(n : INTEGER);'#10'VAR b : ARRAY [0..15] OF CHAR; i : INTEGER; u : CARDINAL;'#10'BEGIN'#10,
    '  IF n < 0 THEN MStr(''-''); u := CAST(CARDINAL, -(n + 1)) + 1 ELSE u := n END;'#10'  i := 0;'#10'  REPEAT b[i] := CHR(ORD(''0'') + u MOD 10); u := u DIV 10; INC(i) UNTIL u = 0;'#10,
    '  WHILE i > 0 DO DEC(i); IF MsgLen < 198 THEN Msg[MsgLen] := b[i]; INC(MsgLen) END END;'#10'  Msg[MsgLen] := 0C'#10'END MInt;'#10#10'PROCEDURE Fail;'#10'BEGIN'#10'  M2RTS.Error(Msg)'#10'END Fail;'#10#10'(* ---------------- arret, erreurs ---------------- *)'#10#10,
    'PROCEDURE Stop(code : INTEGER; msg : ADDRESS; len : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF (msg # NIL) AND (len > 0) THEN'#10'    OutStr(''STOP '');'#10'    FOR i := 0 TO len - 1 DO OutChar(CHR(PeekB(msg + i))) END;'#10'    OutLn'#10'  ELSIF code # 0 THEN'#10,
    '    OutStr(''STOP ''); M2RTS.OutInt(code); OutLn'#10'  END;'#10'  M2RTS.Halt(code MOD 256)'#10'END Stop;'#10#10'PROCEDURE Pause(code : INTEGER; msg : ADDRESS; len : INTEGER);'#10'VAR i : INTEGER; c : CHAR;'#10'BEGIN'#10'  OutStr(''PAUSE'');'#10,
    '  IF (msg # NIL) AND (len > 0) THEN'#10'    OutChar('' '');'#10'    FOR i := 0 TO len - 1 DO OutChar(CHR(PeekB(msg + i))) END'#10'  ELSIF code # 0 THEN'#10'    OutChar('' ''); M2RTS.OutInt(code)'#10'  END;'#10'  OutLn;'#10,
    '  OutStr("Appuyez sur Entr'#130'e pour continuer...");'#10'  OutFlush;'#10'  WHILE M2RTS.InChar(c) AND (c # 12C) DO END'#10'END Pause;'#10#10'PROCEDURE IdxErr(v, lo, hi, dim : INTEGER; name : ADDRESS);'#10'BEGIN'#10'  MClear;'#10'  MStr(''indice hors des bornes : '');'#10,
    '  MZ(name);'#10'  MStr('', dimension ''); MInt(dim);'#10'  MStr('', indice ''); MInt(v);'#10'  MStr('' hors de ''); MInt(lo); MStr(''..'');'#10'  IF hi = MAX(INTEGER) THEN MStr(''*'') ELSE MInt(hi) END;'#10'  Fail'#10'END IdxErr;'#10#10,
    'PROCEDURE SubErr(i, j, len : INTEGER; name : ADDRESS);'#10'BEGIN'#10'  MClear;'#10'  MStr(''sous-cha'#140'ne hors des bornes : '');'#10'  MZ(name);'#10'  MStr(''(''); MInt(i); MStr('':''); MInt(j);'#10'  MStr(''), longueur ''); MInt(len);'#10'  Fail'#10'END SubErr;'#10#10,
    'PROCEDURE RunErr(msg : ADDRESS);'#10'BEGIN'#10'  MClear; MZ(msg); Fail'#10'END RunErr;'#10#10'PROCEDURE GotoErr(v : INTEGER);'#10'BEGIN'#10'  MClear;'#10'  MStr(''GO TO assign'#130' : aucune '#130'tiquette ne correspond (valeur '');'#10'  MInt(v); MStr('')'');'#10'  Fail'#10'END GotoErr;'#10#10,
    'PROCEDURE DivZero;'#10'BEGIN'#10'  M2RTS.Error(''division par z'#130'ro'')'#10'END DivZero;'#10#10'(* ---------------- chaines ---------------- *)'#10#10'PROCEDURE CAssign(d : ADDRESS; dl : INTEGER; s : ADDRESS; sl : INTEGER);'#10'BEGIN'#10'  IF dl <= 0 THEN RETURN END;'#10,
    '  IF sl >= dl THEN MemMove(d, s, dl)'#10'  ELSE'#10'    IF sl > 0 THEN MemMove(d, s, sl) END;'#10'    MemSet(d + sl, 32, dl - sl)'#10'  END'#10'END CAssign;'#10#10'PROCEDURE CCmp(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : INTEGER;'#10,
    'VAR i, n, x, y : INTEGER;'#10'BEGIN'#10'  n := al; IF bl > n THEN n := bl END;'#10'  i := 0;'#10'  WHILE i < n DO'#10'    IF i < al THEN x := PeekB(a + i) ELSE x := 32 END;'#10'    IF i < bl THEN y := PeekB(b + i) ELSE y := 32 END;'#10'    IF x # y THEN'#10,
    '      IF x < y THEN RETURN -1 END;'#10'      RETURN 1'#10'    END;'#10'    INC(i)'#10'  END;'#10'  RETURN 0'#10'END CCmp;'#10#10'PROCEDURE TAlloc(n : INTEGER) : ADDRESS;'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF n < 0 THEN n := 0 END;'#10'  n := (n + 3) DIV 4 * 4;'#10,
    '  IF TmpBase = NIL THEN TmpBase := M2RTS.HeapAlloc(TMPSIZE); TmpTop := 0 END;'#10'  IF TmpTop + n > TMPSIZE THEN'#10'    M2RTS.Error(''zone des cha'#140'nes temporaires '#130'puis'#130'e (concat'#130'nation trop longue)'')'#10'  END;'#10'  p := TmpBase + TmpTop;'#10,
    '  TmpTop := TmpTop + n;'#10'  RETURN p'#10'END TAlloc;'#10#10'PROCEDURE TMark() : INTEGER;'#10'BEGIN'#10'  RETURN TmpTop'#10'END TMark;'#10#10'PROCEDURE TRelease(m : INTEGER);'#10'BEGIN'#10'  IF (m >= 0) AND (m <= TmpTop) THEN TmpTop := m END'#10'END TRelease;'#10#10,
    'PROCEDURE CCat(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : ADDRESS;'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF al < 0 THEN al := 0 END;'#10'  IF bl < 0 THEN bl := 0 END;'#10'  p := TAlloc(al + bl);'#10'  IF al > 0 THEN MemMove(p, a, al) END;'#10,
    '  IF bl > 0 THEN MemMove(p + al, b, bl) END;'#10'  RETURN p'#10'END CCat;'#10#10'PROCEDURE CIndex(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER) : INTEGER;'#10'VAR i, k : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  IF bl <= 0 THEN RETURN 1 END;'#10'  i := 0;'#10,
    '  WHILE i + bl <= al DO'#10'    ok := TRUE; k := 0;'#10'    WHILE ok AND (k < bl) DO'#10'      IF PeekB(a + i + k) # PeekB(b + k) THEN ok := FALSE END;'#10'      INC(k)'#10'    END;'#10'    IF ok THEN RETURN i + 1 END;'#10'    INC(i)'#10'  END;'#10'  RETURN 0'#10'END CIndex;'#10#10,
    'PROCEDURE CLenTrim(a : ADDRESS; al : INTEGER) : INTEGER;'#10'BEGIN'#10'  WHILE (al > 0) AND (PeekB(a + al - 1) = 32) DO DEC(al) END;'#10'  RETURN al'#10'END CLenTrim;'#10#10'(* LGE (op 1), LGT (2), LLE (3), LLT (4) : ordre ASCII *)'#10,
    'PROCEDURE CLge(a : ADDRESS; al : INTEGER; b : ADDRESS; bl : INTEGER; op : INTEGER) : INTEGER;'#10'VAR c : INTEGER;'#10'BEGIN'#10'  c := CCmp(a, al, b, bl);'#10'  CASE op OF'#10'    1 : RETURN ORD(c >= 0)'#10'  | 2 : RETURN ORD(c > 0)'#10'  | 3 : RETURN ORD(c <= 0)'#10,
    '  ELSE RETURN ORD(c < 0)'#10'  END'#10'END CLge;'#10#10'(* ---------------- arithmetique ---------------- *)'#10#10'PROCEDURE PowII(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF b < 0 THEN'#10'    IF a = 0 THEN DivZero END;'#10,
    '    IF a = 1 THEN RETURN 1 END;'#10'    IF a = -1 THEN IF ODD(b) THEN RETURN -1 END; RETURN 1 END;'#10'    RETURN 0'#10'  END;'#10'  r := 1;'#10'  WHILE b > 0 DO'#10'    IF ODD(b) THEN r := r * a END;'#10'    b := b DIV 2;'#10'    IF b > 0 THEN a := a * a END'#10'  END;'#10,
    '  RETURN r'#10'END PowII;'#10#10'PROCEDURE PowRI(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'VAR r : LONGREAL; neg : BOOLEAN; m : CARDINAL;'#10'BEGIN'#10'  neg := n < 0;'#10'  IF neg THEN m := CAST(CARDINAL, -(n + 1)) + 1 ELSE m := n END;'#10'  r := 1.0;'#10,
    '  WHILE m > 0 DO'#10'    IF ODD(m) THEN r := r * x END;'#10'    m := m DIV 2;'#10'    IF m > 0 THEN x := x * x END'#10'  END;'#10'  IF neg THEN'#10'    IF r = 0.0 THEN DivZero END;'#10'    r := 1.0 / r'#10'  END;'#10'  RETURN r'#10'END PowRI;'#10#10,
    'PROCEDURE PowRR(x, y : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x = 0.0 THEN'#10'    IF y > 0.0 THEN RETURN 0.0 END;'#10'    M2RTS.Error(''0.0 ** y avec y <= 0'')'#10'  END;'#10,
    '  IF (y = FFloor(y)) AND (y > -1.0E9) AND (y < 1.0E9) THEN RETURN PowRI(x, ENTIER(y)) END;'#10'  IF x < 0.0 THEN M2RTS.Error("puissance r'#130'elle d''un nombre n'#130'gatif") END;'#10'  RETURN FExp(y * FLn(x))'#10'END PowRR;'#10#10,
    'PROCEDURE CRe(a : ADDRESS) : LONGREAL;'#10'VAR x : LONGREAL;'#10'BEGIN'#10'  MemMove(ADR(x), a, 8); RETURN x'#10'END CRe;'#10#10'PROCEDURE CIm(a : ADDRESS) : LONGREAL;'#10'VAR x : LONGREAL;'#10'BEGIN'#10'  MemMove(ADR(x), a + 8, 8); RETURN x'#10'END CIm;'#10#10,
    'PROCEDURE CSet(r : ADDRESS; re, im : LONGREAL);'#10'BEGIN'#10'  MemMove(r, ADR(re), 8); MemMove(r + 8, ADR(im), 8)'#10'END CSet;'#10#10'PROCEDURE CMul(a, b, r : ADDRESS);'#10'VAR ar, ai, br, bi : LONGREAL;'#10'BEGIN'#10,
    '  ar := CRe(a); ai := CIm(a); br := CRe(b); bi := CIm(b);'#10'  CSet(r, ar * br - ai * bi, ar * bi + ai * br)'#10'END CMul;'#10#10'PROCEDURE CDiv(a, b, r : ADDRESS);'#10'VAR ar, ai, br, bi, t, d : LONGREAL;'#10'BEGIN'#10,
    '  ar := CRe(a); ai := CIm(a); br := CRe(b); bi := CIm(b);'#10'  IF (br = 0.0) AND (bi = 0.0) THEN DivZero END;'#10'  IF FAbs(br) >= FAbs(bi) THEN'#10'    t := bi / br; d := br + bi * t;'#10'    CSet(r, (ar + ai * t) / d, (ai - ar * t) / d)'#10'  ELSE'#10,
    '    t := br / bi; d := br * t + bi;'#10'    CSet(r, (ar * t + ai) / d, (ai * t - ar) / d)'#10'  END'#10'END CDiv;'#10#10'PROCEDURE CAbs(re, im : LONGREAL) : LONGREAL;'#10'VAR a, b, t : LONGREAL;'#10'BEGIN'#10'  a := FAbs(re); b := FAbs(im);'#10,
    '  IF a < b THEN t := a; a := b; b := t END;'#10'  IF a = 0.0 THEN RETURN 0.0 END;'#10'  t := b / a;'#10'  RETURN a * FSqrt(1.0 + t * t)'#10'END CAbs;'#10#10'PROCEDURE RSinh(x : LONGREAL) : LONGREAL;'#10'VAR e : LONGREAL;'#10'BEGIN'#10,
    '  IF FAbs(x) < 1.0E-5 THEN RETURN x + x * x * x / 6.0 END;'#10'  IF FAbs(x) > 709.0 THEN M2RTS.Error(''SINH : d'#130'bordement'') END;'#10'  e := FExp(x);'#10'  RETURN (e - 1.0 / e) / 2.0'#10'END RSinh;'#10#10'PROCEDURE RCosh(x : LONGREAL) : LONGREAL;'#10,
    'VAR e : LONGREAL;'#10'BEGIN'#10'  IF FAbs(x) > 709.0 THEN M2RTS.Error(''COSH : d'#130'bordement'') END;'#10'  e := FExp(x);'#10'  RETURN (e + 1.0 / e) / 2.0'#10'END RCosh;'#10#10'(* id : 1 SQRT 2 EXP 3 LOG 4 LOG10 5 SIN 6 COS 7 TAN 8 ASIN 9 ACOS'#10,
    '   10 ATAN 11 SINH 12 COSH 13 TANH *)'#10'PROCEDURE RFunc(id : INTEGER; x : LONGREAL) : LONGREAL;'#10'VAR e : LONGREAL;'#10'BEGIN'#10'  CASE id OF'#10'    1 : IF x < 0.0 THEN M2RTS.Error(''SQRT : argument n'#130'gatif'') END; RETURN FSqrt(x)'#10,
    '  | 2 : IF x > 709.78 THEN M2RTS.Error(''EXP : d'#130'bordement'') END;'#10'        IF x < -745.0 THEN RETURN 0.0 END;'#10'        RETURN FExp(x)'#10'  | 3 : IF x <= 0.0 THEN M2RTS.Error(''LOG : argument n'#130'gatif ou nul'') END; RETURN FLn(x)'#10,
    '  | 4 : IF x <= 0.0 THEN M2RTS.Error(''LOG10 : argument n'#130'gatif ou nul'') END;'#10'        RETURN FLn(x) * 0.43429448190325182765'#10'  | 5 : RETURN FSin(x)'#10'  | 6 : RETURN FCos(x)'#10'  | 7 : RETURN FSin(x) / FCos(x)'#10,
    '  | 8 : IF (x > 1.0) OR (x < -1.0) THEN M2RTS.Error(''ASIN : argument hors de [-1, 1]'') END;'#10'        RETURN FArcTan2(x, FSqrt(1.0 - x * x))'#10'  | 9 : IF (x > 1.0) OR (x < -1.0) THEN M2RTS.Error(''ACOS : argument hors de [-1, 1]'') END;'#10,
    '        RETURN FArcTan2(FSqrt(1.0 - x * x), x)'#10'  | 10 : RETURN FArcTan2(x, 1.0)'#10'  | 11 : RETURN RSinh(x)'#10'  | 12 : RETURN RCosh(x)'#10'  | 13 : IF x > 20.0 THEN RETURN 1.0 ELSIF x < -20.0 THEN RETURN -1.0 END;'#10'         e := FExp(2.0 * x);'#10,
    '         RETURN (e - 1.0) / (e + 1.0)'#10'  ELSE RETURN x'#10'  END'#10'END RFunc;'#10#10'(* id : 1 CSQRT 2 CEXP 3 CLOG 4 CSIN 5 CCOS *)'#10'PROCEDURE CFunc(id : INTEGER; z, r : ADDRESS);'#10'VAR a, b, m, t : LONGREAL;'#10'BEGIN'#10'  a := CRe(z); b := CIm(z);'#10'  CASE id OF'#10,
    '    1 : m := CAbs(a, b);'#10'        IF m = 0.0 THEN CSet(r, 0.0, 0.0); RETURN END;'#10'        IF a >= 0.0 THEN'#10'          t := FSqrt((m + a) / 2.0);'#10'          CSet(r, t, b / (2.0 * t))'#10'        ELSE'#10'          t := FSqrt((m - a) / 2.0);'#10,
    '          IF b < 0.0 THEN t := -t END;'#10'          CSet(r, b / (2.0 * t), t)'#10'        END'#10'  | 2 : t := RFunc(2, a); CSet(r, t * FCos(b), t * FSin(b))'#10'  | 3 : m := CAbs(a, b);'#10'        IF m = 0.0 THEN M2RTS.Error(''CLOG : argument nul'') END;'#10,
    '        CSet(r, FLn(m), FArcTan2(b, a))'#10'  | 4 : CSet(r, FSin(a) * RCosh(b), FCos(a) * RSinh(b))'#10'  | 5 : CSet(r, FCos(a) * RCosh(b), -FSin(a) * RSinh(b))'#10'  ELSE CSet(r, a, b)'#10'  END'#10'END CFunc;'#10#10,
    'PROCEDURE PowCI(z : ADDRESS; n : INTEGER; r : ADDRESS);'#10'VAR xr, xi, rr, ri, t : LONGREAL; neg : BOOLEAN; m : CARDINAL;'#10'    one : ARRAY [0..1] OF LONGREAL; res : ARRAY [0..1] OF LONGREAL;'#10'BEGIN'#10'  xr := CRe(z); xi := CIm(z);'#10'  neg := n < 0;'#10,
    '  IF neg THEN m := CAST(CARDINAL, -(n + 1)) + 1 ELSE m := n END;'#10'  rr := 1.0; ri := 0.0;'#10'  WHILE m > 0 DO'#10'    IF ODD(m) THEN t := rr * xr - ri * xi; ri := rr * xi + ri * xr; rr := t END;'#10'    m := m DIV 2;'#10,
    '    IF m > 0 THEN t := xr * xr - xi * xi; xi := 2.0 * xr * xi; xr := t END'#10'  END;'#10'  IF neg THEN'#10'    one[0] := 1.0; one[1] := 0.0; res[0] := rr; res[1] := ri;'#10'    CDiv(ADR(one), ADR(res), r)'#10'  ELSE CSet(r, rr, ri)'#10'  END'#10'END PowCI;'#10#10,
    'PROCEDURE PowCC(z, w, r : ADDRESS);'#10'VAR l : ARRAY [0..1] OF LONGREAL; p : ARRAY [0..1] OF LONGREAL;'#10'BEGIN'#10'  IF (CRe(z) = 0.0) AND (CIm(z) = 0.0) THEN'#10'    IF (CRe(w) = 0.0) AND (CIm(w) = 0.0) THEN M2RTS.Error(''(0,0) ** (0,0)'') END;'#10,
    '    CSet(r, 0.0, 0.0);'#10'    RETURN'#10'  END;'#10'  CFunc(3, z, ADR(l));'#10'  CMul(w, ADR(l), ADR(p));'#10'  CFunc(2, ADR(p), r)'#10'END PowCC;'#10#10'PROCEDURE RMod(a, b : LONGREAL) : LONGREAL;'#10'VAR q : LONGREAL;'#10'BEGIN'#10'  IF b = 0.0 THEN DivZero END;'#10'  q := a / b;'#10,
    '  IF q >= 0.0 THEN q := FFloor(q) ELSE q := -FFloor(-q) END;'#10'  RETURN a - q * b'#10'END RMod;'#10#10'PROCEDURE RNint(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10'  RETURN -FFloor(-x + 0.5)'#10'END RNint;'#10#10,
    'PROCEDURE RToI(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  IF (x >= 2147483648.0) OR (x <= -2147483649.0) OR FIsNaN(x) THEN'#10'    M2RTS.Error(''conversion en entier : valeur trop grande'')'#10'  END;'#10'  IF x >= 0.0 THEN RETURN ENTIER(FFloor(x)) END;'#10,
    '  RETURN -ENTIER(FFloor(-x))'#10'END RToI;'#10#10'PROCEDURE INint(x : LONGREAL) : INTEGER;'#10'BEGIN'#10'  RETURN RToI(RNint(x))'#10'END INint;'#10#10'PROCEDURE IShft(i, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (n >= 32) OR (n <= -32) THEN RETURN 0'#10,
    '  ELSIF n >= 0 THEN RETURN SHL(i, n)'#10'  ELSE RETURN SHR(CAST(CARDINAL, i), -n)'#10'  END'#10'END IShft;'#10#10'PROCEDURE IShftC(i, n, sz : INTEGER) : INTEGER;'#10'VAR mask, v, r : CARDINAL;'#10'BEGIN'#10'  IF (sz <= 0) OR (sz > 32) THEN sz := 32 END;'#10,
    '  IF sz = 32 THEN mask := 0FFFFFFFFH ELSE mask := SHL(1, sz) - 1 END;'#10'  n := n MOD sz;'#10'  IF n < 0 THEN n := n + sz END;'#10'  v := BITAND(CAST(CARDINAL, i), mask);'#10'  IF n = 0 THEN r := v'#10,
    '  ELSE r := BITAND(BITOR(SHL(v, n), SHR(v, sz - n)), mask)'#10'  END;'#10'  RETURN CAST(INTEGER, BITOR(BITAND(CAST(CARDINAL, i), BITXOR(mask, 0FFFFFFFFH)), r))'#10'END IShftC;'#10#10'PROCEDURE IBits(i, pos, len : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF (len <= 0) OR (pos < 0) OR (pos > 31) THEN RETURN 0 END;'#10'  IF len >= 32 THEN RETURN SHR(CAST(CARDINAL, i), pos) END;'#10'  RETURN BITAND(SHR(CAST(CARDINAL, i), pos), SHL(1, len) - 1)'#10'END IBits;'#10#10,
    '(* ---------------- bibliotheque : arguments, date, hasard ---------------- *)'#10#10'PROCEDURE FIARGC() : INTEGER;'#10'BEGIN'#10'  RETURN M2RTS.ArgCount()'#10'END FIARGC;'#10#10'PROCEDURE FGETARG(na : ADDRESS; nl : INTEGER; sa : ADDRESS; sl : INTEGER) : INTEGER;'#10,
    'VAR b : ARRAY [0..259] OF CHAR; i, n : INTEGER;'#10'BEGIN'#10'  n := Peek(na);'#10'  IF (n < 0) OR NOT M2RTS.GetArg(n, b) THEN b[0] := 0C END;'#10'  i := 0;'#10'  WHILE (i < sl) AND (i < 259) AND (b[i] # 0C) DO PokeB(sa + i, ORD(b[i])); INC(i) END;'#10,
    '  WHILE i < sl DO PokeB(sa + i, 32); INC(i) END;'#10'  RETURN 0'#10'END FGETARG;'#10#10'PROCEDURE FGETENV(na : ADDRESS; nl : INTEGER; va : ADDRESS; vl : INTEGER) : INTEGER;'#10'VAR z, b : ARRAY [0..259] OF CHAR; i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i < nl) AND (i < 259) AND (PeekB(na + i) # 32) DO z[i] := CHR(PeekB(na + i)); INC(i) END;'#10'  z[i] := 0C;'#10'  IF NOT M2RTS.GetEnv(z, b) THEN b[0] := 0C END;'#10'  i := 0;'#10,
    '  WHILE (i < vl) AND (i < 259) AND (b[i] # 0C) DO PokeB(va + i, ORD(b[i])); INC(i) END;'#10'  WHILE i < vl DO PokeB(va + i, 32); INC(i) END;'#10'  RETURN 0'#10'END FGETENV;'#10#10'PROCEDURE Put2(a : ADDRESS; k, l : INTEGER; v : CARDINAL);'#10'BEGIN'#10,
    '  IF k < l THEN PokeB(a + k, ORD(''0'') + (v DIV 10) MOD 10) END;'#10'  IF k + 1 < l THEN PokeB(a + k + 1, ORD(''0'') + v MOD 10) END'#10'END Put2;'#10#10'PROCEDURE PutC(a : ADDRESS; k, l : INTEGER; c : CHAR);'#10'BEGIN'#10'  IF k < l THEN PokeB(a + k, ORD(c)) END'#10,
    'END PutC;'#10#10'(* DATE(c) : ''JJ-MMM-AA'' *)'#10'PROCEDURE FDATE(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'CONST MN = ''JANFEVMARAVRMAIJUNJULAOUSEPOCTNOVDEC'';'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL; i : INTEGER; m : ARRAY [0..36] OF CHAR;'#10'BEGIN'#10,
    '  m := MN;'#10'  M2RTS.OsDateTime(y, mo, d, h, mi, s, ms);'#10'  FOR i := 0 TO sl - 1 DO PokeB(sa + i, 32) END;'#10'  Put2(sa, 0, sl, d); PutC(sa, 2, sl, ''-'');'#10'  IF (mo >= 1) AND (mo <= 12) THEN'#10,
    '    PutC(sa, 3, sl, m[(mo - 1) * 3]); PutC(sa, 4, sl, m[(mo - 1) * 3 + 1]); PutC(sa, 5, sl, m[(mo - 1) * 3 + 2])'#10'  END;'#10'  PutC(sa, 6, sl, ''-''); Put2(sa, 7, sl, y MOD 100);'#10'  RETURN 0'#10'END FDATE;'#10#10'(* TIME(c) : ''HH:MM:SS'' *)'#10,
    'PROCEDURE FTIME(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL; i : INTEGER;'#10'BEGIN'#10'  M2RTS.OsDateTime(y, mo, d, h, mi, s, ms);'#10'  FOR i := 0 TO sl - 1 DO PokeB(sa + i, 32) END;'#10,
    '  Put2(sa, 0, sl, h); PutC(sa, 2, sl, '':'');'#10'  Put2(sa, 3, sl, mi); PutC(sa, 5, sl, '':''); Put2(sa, 6, sl, s);'#10'  RETURN 0'#10'END FTIME;'#10#10'(* IDATE(t) : t(1) jour, t(2) mois, t(3) annee ; ITIME(t) : heure, minute, seconde *)'#10,
    'PROCEDURE FIDATE(a : ADDRESS; al : INTEGER) : INTEGER;'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL;'#10'BEGIN'#10'  M2RTS.OsDateTime(y, mo, d, h, mi, s, ms);'#10'  Poke(a, d); Poke(a + 4, mo); Poke(a + 8, y);'#10'  RETURN 0'#10'END FIDATE;'#10#10,
    'PROCEDURE FITIME(a : ADDRESS; al : INTEGER) : INTEGER;'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL;'#10'BEGIN'#10'  M2RTS.OsDateTime(y, mo, d, h, mi, s, ms);'#10'  Poke(a, h); Poke(a + 4, mi); Poke(a + 8, s);'#10'  RETURN 0'#10'END FITIME;'#10#10,
    '(* SECNDS(x) : secondes depuis minuit moins x *)'#10'PROCEDURE FSECNDS(xa : ADDRESS; xl : INTEGER) : LONGREAL;'#10'VAR y, mo, d, h, mi, s, ms : CARDINAL; x : REAL;'#10'BEGIN'#10'  M2RTS.OsDateTime(y, mo, d, h, mi, s, ms);'#10'  MemMove(ADR(x), xa, 4);'#10,
    '  RETURN FLOAT(h * 3600 + mi * 60 + s) + FLOAT(ms) / 1000.0 - LONG(x)'#10'END FSECNDS;'#10#10'(* CPU_TIME(x) : secondes depuis le debut du programme (REAL ou DOUBLE) *)'#10'PROCEDURE FCPUTIME(xa : ADDRESS; xl : INTEGER) : INTEGER;'#10,
    'VAR t : LONGREAL; r : REAL;'#10'BEGIN'#10'  t := FLOAT(M2RTS.OsTicks() - StartTicks) / 1000.0;'#10'  IF xl = 8 THEN MemMove(xa, ADR(t), 8) ELSE r := SHORT(t); MemMove(xa, ADR(r), 4) END;'#10'  RETURN 0'#10'END FCPUTIME;'#10#10,
    'PROCEDURE FSRAND(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'BEGIN'#10'  Seed := CAST(CARDINAL, Peek(sa));'#10'  RETURN 0'#10'END FSRAND;'#10#10'PROCEDURE Next() : CARDINAL;'#10'BEGIN'#10'  Seed := Seed * 1103515245 + 12345;'#10'  RETURN SHR(Seed, 1)'#10'END Next;'#10#10,
    '(* RAND(flag), IRAND(flag) : flag 1 recommence la suite, autre valeur'#10'   (ou argument absent) : nombre suivant *)'#10'PROCEDURE RandFlag(fa : ADDRESS; fl : INTEGER);'#10'BEGIN'#10'  IF (fa # NIL) AND (LoadInt(fa, fl) = 1) THEN Seed := 1 END'#10,
    'END RandFlag;'#10#10'PROCEDURE FIRAND(fa : ADDRESS; fl : INTEGER) : INTEGER;'#10'BEGIN'#10'  RandFlag(fa, fl);'#10'  RETURN CAST(INTEGER, Next())'#10'END FIRAND;'#10#10'PROCEDURE FRAND(fa : ADDRESS; fl : INTEGER) : LONGREAL;'#10'BEGIN'#10'  RandFlag(fa, fl);'#10,
    '  RETURN FLOAT(SHR(Next(), 7)) / 16777216.0'#10'END FRAND;'#10#10'PROCEDURE FEXIT(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'VAR c : INTEGER;'#10'BEGIN'#10'  IF sa = NIL THEN c := 0 ELSE c := Peek(sa) END;'#10'  M2RTS.Halt(c MOD 256);'#10'  RETURN 0'#10'END FEXIT;'#10#10,
    'PROCEDURE FSLEEP(sa : ADDRESS; sl : INTEGER) : INTEGER;'#10'BEGIN'#10'  OutFlush;'#10'  M2RTS.OsSleep(CAST(CARDINAL, Peek(sa)) * 1000);'#10'  RETURN 0'#10'END FSLEEP;'#10#10'PROCEDURE FFLUSH(ua : ADDRESS; ul : INTEGER) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  OutFlush;'#10,
    '  FOR i := 0 TO MAXOPEN - 1 DO'#10'    IF UTab[i].used AND (UTab[i].mode = 2) THEN FlushU(i) END'#10'  END;'#10'  RETURN 0'#10'END FFLUSH;'#10#10'(* ---------------- tampons des fichiers ---------------- *)'#10#10'PROCEDURE FlushU(k : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  WITH UTab[k] DO'#10'    IF (mode = 2) AND (blen > 0) THEN'#10'      r := M2RTS.OsWrite(fd, buf, blen);'#10'      IF r # blen THEN Status := EWRITE END;'#10'      bfile := bfile + blen'#10'    ELSIF mode = 1 THEN'#10'      bfile := bfile + bpos;'#10,
    '      r := M2RTS.OsSeek(fd, bfile, 0)'#10'    END;'#10'    bpos := 0; blen := 0; mode := 0'#10'  END'#10'END FlushU;'#10#10'PROCEDURE Tell(k : INTEGER) : INTEGER;'#10'BEGIN'#10'  WITH UTab[k] DO'#10'    IF mode = 2 THEN RETURN bfile + blen END;'#10,
    '    IF mode = 1 THEN RETURN bfile + bpos END;'#10'    RETURN bfile'#10'  END'#10'END Tell;'#10#10'PROCEDURE SeekU(k, pos : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10'  FlushU(k);'#10'  WITH UTab[k] DO'#10'    r := M2RTS.OsSeek(fd, pos, 0);'#10'    bfile := pos'#10'  END'#10'END SeekU;'#10#10,
    '(* octet suivant (-1 : fin du fichier) *)'#10'PROCEDURE GetB(k : INTEGER) : INTEGER;'#10'VAR r : INTEGER; c : CHAR;'#10'BEGIN'#10'  WITH UTab[k] DO'#10'    IF std = 1 THEN'#10'      IF M2RTS.InChar(c) THEN RETURN ORD(c) END;'#10'      RETURN -1'#10'    END;'#10,
    '    IF mode = 2 THEN FlushU(k) END;'#10'    IF mode = 0 THEN mode := 1; bpos := 0; blen := 0 END;'#10'    IF bpos >= blen THEN'#10'      bfile := bfile + blen;'#10'      r := M2RTS.OsRead(fd, buf, BUFSZ);'#10'      bpos := 0;'#10,
    '      IF r <= 0 THEN blen := 0; RETURN -1 END;'#10'      blen := r'#10'    END;'#10'    r := PeekB(buf + bpos);'#10'    INC(bpos);'#10'    RETURN r'#10'  END'#10'END GetB;'#10#10'PROCEDURE PutB(k : INTEGER; v : INTEGER);'#10'BEGIN'#10'  WITH UTab[k] DO'#10,
    '    IF std = 2 THEN OutChar(CHR(v)); RETURN END;'#10'    IF std = 3 THEN'#10'      OutFlush; Msg[0] := CHR(v);'#10'      IF M2RTS.OsWrite(2, ADR(Msg), 1) # 1 THEN END;'#10'      RETURN'#10'    END;'#10'    IF mode = 1 THEN FlushU(k) END;'#10,
    '    IF mode = 0 THEN mode := 2; bpos := 0; blen := 0 END;'#10'    IF blen >= BUFSZ THEN FlushU(k); mode := 2 END;'#10'    PokeB(buf + blen, v);'#10'    INC(blen)'#10'  END'#10'END PutB;'#10#10'PROCEDURE PutMem(k : INTEGER; a : ADDRESS; n : INTEGER);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO n - 1 DO PutB(k, PeekB(a + i)) END'#10'END PutMem;'#10#10'(* lit n octets ; rend le nombre lu *)'#10'PROCEDURE GetMem(k : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR i, c : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE i < n DO'#10'    c := GetB(k);'#10'    IF c < 0 THEN RETURN i END;'#10'    PokeB(a + i, c);'#10'    INC(i)'#10'  END;'#10'  RETURN n'#10'END GetMem;'#10#10'PROCEDURE PutInt4(k, v : INTEGER);'#10'BEGIN'#10'  PutB(k, BITAND(v, 255)); PutB(k, BITAND(SHR(v, 8), 255));'#10,
    '  PutB(k, BITAND(SHR(v, 16), 255)); PutB(k, BITAND(SHR(v, 24), 255))'#10'END PutInt4;'#10#10'PROCEDURE GetInt4(k : INTEGER; VAR v : INTEGER) : BOOLEAN;'#10'VAR b : ARRAY [0..3] OF CHAR;'#10'BEGIN'#10'  IF GetMem(k, ADR(b), 4) # 4 THEN RETURN FALSE END;'#10,
    '  v := Peek(ADR(b));'#10'  RETURN TRUE'#10'END GetInt4;'#10#10'(* ---------------- unites ---------------- *)'#10#10'PROCEDURE FindUnit(n : INTEGER) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO MAXOPEN - 1 DO'#10,
    '    IF UTab[i].used AND (UTab[i].num = n) THEN RETURN i END'#10'  END;'#10'  RETURN -1'#10'END FindUnit;'#10#10'PROCEDURE FreeSlot() : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO MAXOPEN - 1 DO'#10'    IF NOT UTab[i].used THEN RETURN i END'#10'  END;'#10,
    '  RETURN -1'#10'END FreeSlot;'#10#10'PROCEDURE InitSlot(k, n : INTEGER);'#10'BEGIN'#10'  WITH UTab[k] DO'#10'    used := TRUE; num := n; fd := -1; std := 0;'#10'    named := FALSE; direct := FALSE; unformatted := FALSE; scratch := FALSE;'#10,
    '    blankZero := FALSE; eofSeen := FALSE;'#10'    recl := 0; nextrec := 1; bpos := 0; blen := 0; bfile := 0; mode := 0;'#10'    name[0] := 0C;'#10'    IF buf = NIL THEN buf := M2RTS.HeapAlloc(BUFSZ) END'#10'  END'#10'END InitSlot;'#10#10,
    'PROCEDURE DefaultName(n : INTEGER; VAR s : ARRAY OF CHAR);'#10'VAR b : ARRAY [0..15] OF CHAR; i, k : INTEGER;'#10'BEGIN'#10'  s[0] := ''F''; s[1] := ''O''; s[2] := ''R''; s[3] := ''T''; s[4] := ''.'';'#10'  i := 0;'#10,
    '  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10'  k := 5;'#10'  WHILE i > 0 DO DEC(i); s[k] := b[i]; INC(k) END;'#10'  s[k] := 0C'#10'END DefaultName;'#10#10,
    '(* ouverture en lecture et ecriture ; create : le fichier est (re)cree vide *)'#10'PROCEDURE OpenRW(VAR nm : ARRAY OF CHAR; create : BOOLEAN) : INTEGER;'#10'VAR h : INTEGER;'#10'BEGIN'#10'  IF create THEN'#10'    h := M2RTS.OsOpen(nm, 1);'#10,
    '    IF h < 0 THEN RETURN -1 END;'#10'    M2RTS.OsClose(h)'#10'  END;'#10'  h := M2RTS.OsOpen(nm, 3);'#10'  IF h < 0 THEN h := M2RTS.OsOpen(nm, 0) END;'#10'  RETURN h'#10'END OpenRW;'#10#10'(* ouverture implicite d''une unite (fichier FORT.n) *)'#10,
    'PROCEDURE AutoOpen(n : INTEGER) : INTEGER;'#10'VAR k, h : INTEGER;'#10'BEGIN'#10'  IF n < 0 THEN Status := EUNIT; RETURN -1 END;'#10'  k := FreeSlot();'#10'  IF k < 0 THEN Status := ETOOMANY; RETURN -1 END;'#10'  InitSlot(k, n);'#10'  DefaultName(n, UTab[k].name);'#10,
    '  h := OpenRW(UTab[k].name, NOT M2RTS.OsExists(UTab[k].name));'#10'  IF h < 0 THEN UTab[k].used := FALSE; Status := EOPEN; RETURN -1 END;'#10'  UTab[k].fd := h;'#10'  UTab[k].named := TRUE;'#10'  RETURN k'#10'END AutoOpen;'#10#10,
    'PROCEDURE CloseSlot(k : INTEGER; delete : BOOLEAN);'#10'BEGIN'#10'  WITH UTab[k] DO'#10'    IF std = 0 THEN'#10'      FlushU(k);'#10'      IF fd >= 0 THEN M2RTS.OsClose(fd) END;'#10'      IF delete OR scratch THEN IF M2RTS.OsDelete(name) THEN END END'#10,
    '    ELSIF std = 2 THEN OutFlush'#10'    END;'#10'    used := FALSE; fd := -1'#10'  END'#10'END CloseSlot;'#10#10'PROCEDURE CloseAll;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO MAXOPEN - 1 DO'#10'    IF UTab[i].used THEN CloseSlot(i, FALSE) END'#10'  END;'#10'  OutFlush'#10,
    'END CloseAll;'#10#10'(* ---------------- erreurs d''E/S ---------------- *)'#10#10'PROCEDURE IoMsg(code : INTEGER);'#10'BEGIN'#10'  CASE code OF'#10'    EEOF : MStr(''fin du fichier'')'#10'  | ENOTFOUND : MStr(''fichier introuvable'')'#10,
    '  | EEXISTS : MStr("le fichier existe d'#130'j'#133' (STATUS=''NEW'')")'#10'  | EOPEN : MStr("impossible d''ouvrir le fichier")'#10'  | EFMT : MStr(''format incorrect'')'#10'  | EDATA : MStr(''donn'#130'e incorrecte pour le descripteur'')'#10'  | EINT : MStr(''entier attendu'')'#10,
    '  | EREAL : MStr(''nombre r'#130'el attendu'')'#10'  | ELOGIC : MStr(''valeur logique attendue'')'#10'  | ELISTTYPE : MStr(''valeur incompatible avec la variable'')'#10'  | ERECLONG : MStr(''enregistrement trop long'')'#10,
    '  | ERECNO : MStr("num'#130'ro d''enregistrement incorrect (REC=)")'#10'  | ENOREC : MStr(''enregistrement inexistant'')'#10'  | EACCESS : MStr("mode d''acc'#138's incompatible (s'#130'quentiel ou direct)")'#10,
    '  | EFORM : MStr(''forme incompatible (format'#130' ou non format'#130')'')'#10'  | EOPER : MStr(''op'#130'ration impossible sur cette unit'#130''')'#10'  | EWRITE : MStr("erreur d'''#130'criture")'#10'  | EREAD : MStr(''erreur de lecture'')'#10,
    '  | EUNIT : MStr("num'#130'ro d''unit'#130' incorrect")'#10'  | ETOOMANY : MStr(''trop de fichiers ouverts'')'#10'  | ERECL : MStr("RECL= obligatoire pour l''acc'#138's direct")'#10'  | ESPEC : MStr(''valeur de sp'#130'cificateur incorrecte'')'#10,
    '  ELSE MStr("erreur d''entr'#130'e-sortie "); MInt(code)'#10'  END'#10'END IoMsg;'#10#10'PROCEDURE IoFail(code : INTEGER);'#10'BEGIN'#10'  IF Status = 0 THEN Status := code END'#10'END IoFail;'#10#10'(* fin d''une instruction en erreur, sans IOSTAT=, ERR= ou END= *)'#10,
    'PROCEDURE IoFatal;'#10'BEGIN'#10'  MClear;'#10'  MStr(''E/S, '');'#10'  IF Internal THEN MStr(''fichier interne'') ELSE MStr(''unit'#130' ''); MInt(UnitNo) END;'#10'  IF (U >= 0) AND (UTab[U].std = 0) AND (UTab[U].name[0] # 0C) THEN'#10,
    '    MStr('' (''); MStr(UTab[U].name); MStr('')'')'#10'  END;'#10'  MStr('' : '');'#10'  IoMsg(Status);'#10'  Fail'#10'END IoFatal;'#10#10'(* ---------------- enregistrements formates ---------------- *)'#10#10'PROCEDURE NewRec;'#10'BEGIN'#10'  RecLen := 0; RecPos := 0'#10'END NewRec;'#10#10,
    '(* lecture d''un enregistrement formate ; FALSE a la fin du fichier *)'#10'PROCEDURE ReadRec() : BOOLEAN;'#10'VAR c, n, r : INTEGER;'#10'BEGIN'#10'  RecLen := 0; RecPos := 0;'#10'  IF Status # 0 THEN RETURN FALSE END;'#10'  IF Internal THEN'#10,
    '    IF IntRec >= IntN THEN IoFail(EEOF); RETURN FALSE END;'#10'    n := IntLen; IF n > RECMAX THEN n := RECMAX END;'#10'    MemMove(ADR(Rec), IntAdr + IntRec * IntLen, n);'#10'    RecLen := n;'#10'    INC(IntRec);'#10'    RETURN TRUE'#10'  END;'#10,
    '  IF UTab[U].direct THEN'#10'    IF RecNo < 1 THEN IoFail(ERECNO); RETURN FALSE END;'#10'    n := UTab[U].recl; IF n > RECMAX THEN n := RECMAX END;'#10'    SeekU(U, (RecNo - 1) * UTab[U].recl);'#10'    r := GetMem(U, ADR(Rec), n);'#10,
    '    IF r <= 0 THEN IoFail(ENOREC); RETURN FALSE END;'#10'    WHILE r < n DO Rec[r] := '' ''; INC(r) END;'#10'    RecLen := n;'#10'    INC(RecNo);'#10'    UTab[U].nextrec := RecNo;'#10'    RETURN TRUE'#10'  END;'#10,
    '  IF UTab[U].eofSeen THEN IoFail(EEOF); RETURN FALSE END;'#10'  c := GetB(U);'#10'  IF c < 0 THEN UTab[U].eofSeen := TRUE; IoFail(EEOF); RETURN FALSE END;'#10'  WHILE (c >= 0) AND (c # 10) DO'#10,
    '    IF RecLen < RECMAX THEN Rec[RecLen] := CHR(c); INC(RecLen) END;'#10'    c := GetB(U)'#10'  END;'#10'  IF (RecLen > 0) AND (Rec[RecLen - 1] = 15C) THEN DEC(RecLen) END;'#10'  RETURN TRUE'#10'END ReadRec;'#10#10'(* ecriture de l''enregistrement courant *)'#10,
    'PROCEDURE WriteRec(last : BOOLEAN);'#10'VAR i, n : INTEGER;'#10'BEGIN'#10'  IF Status # 0 THEN RETURN END;'#10'  IF Internal THEN'#10'    IF IntRec >= IntN THEN IoFail(ERECLONG); RETURN END;'#10'    n := RecLen; IF n > IntLen THEN n := IntLen END;'#10,
    '    IF n > 0 THEN MemMove(IntAdr + IntRec * IntLen, ADR(Rec), n) END;'#10'    IF n < IntLen THEN MemSet(IntAdr + IntRec * IntLen + n, 32, IntLen - n) END;'#10'    INC(IntRec);'#10'    NewRec;'#10'    RETURN'#10'  END;'#10'  IF UTab[U].direct THEN'#10,
    '    IF RecNo < 1 THEN IoFail(ERECNO); RETURN END;'#10'    IF RecLen > UTab[U].recl THEN IoFail(ERECLONG); RETURN END;'#10'    SeekU(U, (RecNo - 1) * UTab[U].recl);'#10'    PutMem(U, ADR(Rec), RecLen);'#10,
    '    FOR i := RecLen TO UTab[U].recl - 1 DO PutB(U, 32) END;'#10'    INC(RecNo);'#10'    UTab[U].nextrec := RecNo;'#10'    NewRec;'#10'    RETURN'#10'  END;'#10'  PutMem(U, ADR(Rec), RecLen);'#10'  IF NOT (last AND NoAdvance) THEN'#10'    IF UTab[U].std = 2 THEN OutLn'#10,
    '    ELSE'#10'#IF NOT LINUX'#10'      PutB(U, 13);'#10'#END'#10'      PutB(U, 10)'#10'    END'#10'  ELSIF UTab[U].std = 2 THEN OutFlush'#10'  END;'#10'  NewRec'#10'END WriteRec;'#10#10'PROCEDURE PutCh(c : CHAR);'#10'BEGIN'#10'  IF RecPos >= RECMAX THEN IoFail(ERECLONG); RETURN END;'#10,
    '  WHILE RecLen < RecPos DO Rec[RecLen] := '' ''; INC(RecLen) END;'#10'  Rec[RecPos] := c;'#10'  INC(RecPos);'#10'  IF RecPos > RecLen THEN RecLen := RecPos END'#10'END PutCh;'#10#10'PROCEDURE PutStr(s : ARRAY OF CHAR; n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  FOR i := 0 TO n - 1 DO PutCh(s[i]) END'#10'END PutStr;'#10#10'PROCEDURE GetCh() : CHAR;'#10'VAR c : CHAR;'#10'BEGIN'#10'  IF RecPos < RecLen THEN c := Rec[RecPos] ELSE c := '' '' END;'#10'  INC(RecPos);'#10'  RETURN c'#10'END GetCh;'#10#10,
    '(* ---------------- conversions des nombres ---------------- *)'#10#10'PROCEDURE P10(n : INTEGER) : LONGREAL;'#10'VAR r : LONGREAL;'#10'BEGIN'#10'  IF n >= 0 THEN'#10'    IF n <= 22 THEN RETURN Pow[n] END;'#10'    r := 1.0;'#10,
    '    WHILE n > 22 DO r := r * Pow[22]; n := n - 22 END;'#10'    RETURN r * Pow[n]'#10'  END;'#10'  n := -n;'#10'  IF n <= 22 THEN RETURN 1.0 / Pow[n] END;'#10'  r := 1.0;'#10'  WHILE n > 22 DO r := r / Pow[22]; n := n - 22 END;'#10'  RETURN r / Pow[n]'#10'END P10;'#10#10,
    '(* x * 10^n sans debordement intermediaire *)'#10'PROCEDURE Scale10(x : LONGREAL; n : INTEGER) : LONGREAL;'#10'BEGIN'#10'  WHILE n > 300 DO x := x * Pow[22]; n := n - 22 END;'#10'  WHILE n < -300 DO x := x / Pow[22]; n := n + 22 END;'#10,
    '  IF n >= 0 THEN RETURN x * P10(n) END;'#10'  RETURN x / P10(-n)'#10'END Scale10;'#10#10'(* chiffres decimaux d''un entier reel r >= 0 (exact en dessous de 2^53) *)'#10'PROCEDURE IntDigits(r : LONGREAL; VAR d : ARRAY OF CHAR; VAR n : INTEGER);'#10,
    'VAR q : LONGREAL; t : ARRAY [0..40] OF CHAR; k, dg : INTEGER;'#10'BEGIN'#10'  k := 0;'#10'  REPEAT'#10'    q := FFloor(r / 10.0);'#10'    dg := ENTIER(r - q * 10.0 + 0.5);'#10'    IF dg > 9 THEN dg := 9 ELSIF dg < 0 THEN dg := 0 END;'#10,
    '    t[k] := CHR(ORD(''0'') + dg); INC(k);'#10'    r := q'#10'  UNTIL (r < 0.5) OR (k > 39);'#10'  n := 0;'#10'  WHILE k > 0 DO DEC(k); d[n] := t[k]; INC(n) END;'#10'  d[n] := 0C'#10'END IntDigits;'#10#10'(* n chiffres significatifs de x > 0 : x = 0.d1d2...dn * 10^e *)'#10,
    'PROCEDURE SigDigits(x : LONGREAL; n : INTEGER; VAR d : ARRAY OF CHAR; VAR e : INTEGER);'#10'VAR y, lo, hi : LONGREAL; k, m : INTEGER;'#10'BEGIN'#10'  IF n < 1 THEN n := 1 END;'#10'  IF n > 17 THEN n := 17 END;'#10,
    '  e := ENTIER(FFloor(FLn(x) * 0.43429448190325182765)) + 1;'#10'  lo := P10(n - 1); hi := P10(n);'#10'  k := 0;'#10'  LOOP'#10'    y := FFloor(Scale10(x, n - e) + 0.5);'#10'    IF (y >= hi) AND (k < 4) THEN INC(e)'#10'    ELSIF (y < lo) AND (k < 4) THEN DEC(e)'#10,
    '    ELSE EXIT'#10'    END;'#10'    INC(k)'#10'  END;'#10'  IF y >= hi THEN y := hi - 1.0 END;'#10'  IntDigits(y, d, m);'#10'  WHILE m < n DO d[m] := ''0''; INC(m) END;'#10'  d[n] := 0C'#10'END SigDigits;'#10#10'(* ---------------- sortie formatee des nombres ---------------- *)'#10#10,
    'PROCEDURE Stars(w : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 1 TO w DO PutCh(''*'') END'#10'END Stars;'#10#10'PROCEDURE OutField(VAR s : ARRAY OF CHAR; n, w : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF n > w THEN Stars(w); RETURN END;'#10,
    '  FOR i := 1 TO w - n DO PutCh('' '') END;'#10'  FOR i := 0 TO n - 1 DO PutCh(s[i]) END'#10'END OutField;'#10#10'PROCEDURE AddC(VAR s : ARRAY OF CHAR; VAR n : INTEGER; c : CHAR);'#10'BEGIN'#10'  IF n <= HIGH(s) THEN s[n] := c END;'#10'  INC(n)'#10'END AddC;'#10#10,
    'PROCEDURE WriteIntW(v, w, m : INTEGER);'#10'VAR s, t : ARRAY [0..47] OF CHAR; n, k, i : INTEGER; u : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  IF v < 0 THEN AddC(s, n, ''-''); u := CAST(CARDINAL, -(v + 1)) + 1'#10'  ELSE'#10'    IF SignPlus THEN AddC(s, n, ''+'') END;'#10,
    '    u := v'#10'  END;'#10'  k := 0;'#10'  WHILE u > 0 DO t[k] := CHR(ORD(''0'') + u MOD 10); u := u DIV 10; INC(k) END;'#10'  WHILE k < m DO t[k] := ''0''; INC(k) END;'#10'  IF (k = 0) AND (m < 0) THEN t[0] := ''0''; k := 1 END;'#10,
    '  FOR i := k - 1 TO 0 BY -1 DO AddC(s, n, t[i]) END;'#10'  IF w <= 0 THEN w := n END;'#10'  OutField(s, n, w)'#10'END WriteIntW;'#10#10'PROCEDURE WriteZOB(v : CARDINAL; base, w, m : INTEGER);'#10'VAR s, t : ARRAY [0..47] OF CHAR; n, k, i, dg : INTEGER;'#10'BEGIN'#10,
    '  n := 0; k := 0;'#10'  WHILE v > 0 DO'#10'    dg := v MOD CAST(CARDINAL, base);'#10'    IF dg < 10 THEN t[k] := CHR(ORD(''0'') + dg) ELSE t[k] := CHR(ORD(''A'') + dg - 10) END;'#10'    v := v DIV CAST(CARDINAL, base); INC(k)'#10'  END;'#10,
    '  WHILE k < m DO t[k] := ''0''; INC(k) END;'#10'  IF (k = 0) AND (m < 0) THEN t[0] := ''0''; k := 1 END;'#10'  FOR i := k - 1 TO 0 BY -1 DO AddC(s, n, t[i]) END;'#10'  IF w <= 0 THEN w := n END;'#10'  OutField(s, n, w)'#10'END WriteZOB;'#10#10,
    'PROCEDURE Special(x : LONGREAL; w : INTEGER) : BOOLEAN;'#10'VAR s : ARRAY [0..15] OF CHAR; n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  IF FIsNaN(x) THEN'#10'    AddC(s, n, ''N''); AddC(s, n, ''a''); AddC(s, n, ''N'')'#10'  ELSIF FAbs(x) > 1.7976931348623157E308 THEN'#10,
    '    IF x < 0.0 THEN AddC(s, n, ''-'') ELSIF SignPlus THEN AddC(s, n, ''+'') END;'#10'    AddC(s, n, ''I''); AddC(s, n, ''n''); AddC(s, n, ''f'')'#10'  ELSE RETURN FALSE'#10'  END;'#10'  IF w <= 0 THEN w := n END;'#10'  OutField(s, n, w);'#10'  RETURN TRUE'#10'END Special;'#10#10,
    '(* Fw.d (avec le facteur d''echelle k) *)'#10'PROCEDURE WriteF(x : LONGREAL; w, d, k : INTEGER);'#10'VAR s : ARRAY [0..359] OF CHAR; dg : ARRAY [0..40] OF CHAR;'#10'    y : LONGREAL; neg, zero : BOOLEAN; n, nd, i, ip, e : INTEGER;'#10'BEGIN'#10,
    '  IF Special(x, w) THEN RETURN END;'#10'  IF d < 0 THEN d := 0 END;'#10'  IF d > 300 THEN d := 300 END;'#10'  neg := x < 0.0;'#10'  IF neg THEN x := -x END;'#10'  IF k # 0 THEN x := Scale10(x, k) END;'#10'  n := 0;'#10'  y := FFloor(Scale10(x, d) + 0.5);'#10,
    '  IF y < 1.0E17 THEN'#10'    IntDigits(y, dg, nd)'#10'  ELSE'#10'    (* trop de chiffres : 17 significatifs puis des zeros *)'#10'    SigDigits(x, 17, dg, e);'#10'    nd := 17;'#10'    WHILE (nd < e + d) AND (nd < 40) DO dg[nd] := ''0''; INC(nd) END'#10'  END;'#10,
    '  zero := TRUE;'#10'  FOR i := 0 TO nd - 1 DO IF dg[i] # ''0'' THEN zero := FALSE END END;'#10'  IF neg AND NOT zero THEN AddC(s, n, ''-'') ELSIF SignPlus THEN AddC(s, n, ''+'') END;'#10'  ip := nd - d;     (* chiffres de la partie entiere *)'#10,
    '  IF ip <= 0 THEN'#10'    AddC(s, n, ''0'');'#10'    AddC(s, n, ''.'');'#10'    FOR i := 1 TO -ip DO AddC(s, n, ''0'') END;'#10'    FOR i := 0 TO nd - 1 DO AddC(s, n, dg[i]) END'#10'  ELSE'#10'    FOR i := 0 TO ip - 1 DO AddC(s, n, dg[i]) END;'#10'    AddC(s, n, ''.'');'#10,
    '    FOR i := ip TO nd - 1 DO AddC(s, n, dg[i]) END'#10'  END;'#10'  IF w <= 0 THEN w := n END;'#10'  IF (n > w) AND (ip <= 0) THEN'#10'    (* sans le zero de tete *)'#10'    i := 0;'#10'    WHILE (i < n) AND (s[i] # ''0'') DO INC(i) END;'#10'    IF i < n THEN'#10,
    '      WHILE i < n - 1 DO s[i] := s[i + 1]; INC(i) END;'#10'      DEC(n)'#10'    END'#10'  END;'#10'  OutField(s, n, w)'#10'END WriteF;'#10#10'(* Ew.dEe / Dw.d (lettre c) avec le facteur d''echelle k *)'#10'PROCEDURE WriteE(x : LONGREAL; w, d, ee, k : INTEGER; c : CHAR);'#10,
    'VAR s : ARRAY [0..359] OF CHAR; dg : ARRAY [0..40] OF CHAR;'#10'    neg : BOOLEAN; n, nd, i, e, ex, ae, ne, lim : INTEGER;'#10'    eb : ARRAY [0..15] OF CHAR;'#10'BEGIN'#10'  IF Special(x, w) THEN RETURN END;'#10'  IF d < 0 THEN d := 0 END;'#10,
    '  IF d > 30 THEN d := 30 END;'#10'  neg := x < 0.0;'#10'  IF neg THEN x := -x END;'#10'  IF k > 0 THEN nd := d + 1 ELSE nd := d + k END;'#10'  IF nd < 1 THEN Stars(w); RETURN END;'#10'  IF nd > 17 THEN nd := 17 END;'#10'  IF x = 0.0 THEN'#10,
    '    FOR i := 0 TO nd - 1 DO dg[i] := ''0'' END;'#10'    e := 0'#10'  ELSE SigDigits(x, nd, dg, e)'#10'  END;'#10'  WHILE nd < d + 1 DO dg[nd] := ''0''; INC(nd) END;'#10'  n := 0;'#10'  IF neg AND (x # 0.0) THEN AddC(s, n, ''-'') ELSIF SignPlus THEN AddC(s, n, ''+'') END;'#10,
    '  IF k <= 0 THEN'#10'    AddC(s, n, ''0'');'#10'    AddC(s, n, ''.'');'#10'    FOR i := 1 TO -k DO AddC(s, n, ''0'') END;'#10'    FOR i := 0 TO d + k - 1 DO AddC(s, n, dg[i]) END'#10'  ELSE'#10'    FOR i := 0 TO k - 1 DO AddC(s, n, dg[i]) END;'#10'    AddC(s, n, ''.'');'#10,
    '    FOR i := k TO d DO AddC(s, n, dg[i]) END'#10'  END;'#10'  IF x = 0.0 THEN ex := 0 ELSE ex := e - k END;'#10'  ae := ABS(ex);'#10'  ne := 0;'#10'  REPEAT eb[ne] := CHR(ORD(''0'') + ae MOD 10); ae := ae DIV 10; INC(ne) UNTIL ae = 0;'#10'  IF ee > 0 THEN'#10,
    '    IF ne > ee THEN Stars(w); RETURN END;'#10'    AddC(s, n, c);'#10'    IF ex < 0 THEN AddC(s, n, ''-'') ELSE AddC(s, n, ''+'') END;'#10'    FOR i := ee - 1 TO 0 BY -1 DO IF i < ne THEN AddC(s, n, eb[i]) ELSE AddC(s, n, ''0'') END END'#10'  ELSIF ne <= 2 THEN'#10,
    '    AddC(s, n, c);'#10'    IF ex < 0 THEN AddC(s, n, ''-'') ELSE AddC(s, n, ''+'') END;'#10'    IF ne < 2 THEN AddC(s, n, ''0'') END;'#10'    FOR i := ne - 1 TO 0 BY -1 DO AddC(s, n, eb[i]) END'#10'  ELSIF ne = 3 THEN'#10,
    '    IF ex < 0 THEN AddC(s, n, ''-'') ELSE AddC(s, n, ''+'') END;'#10'    FOR i := 2 TO 0 BY -1 DO AddC(s, n, eb[i]) END'#10'  ELSE Stars(w); RETURN'#10'  END;'#10'  IF w <= 0 THEN w := n END;'#10'  IF (n > w) AND (k <= 0) AND (s[0] = ''0'') THEN'#10,
    '    FOR i := 0 TO n - 2 DO s[i] := s[i + 1] END;'#10'    DEC(n)'#10'  ELSIF (n > w) AND (k <= 0) AND (n > 1) AND (s[1] = ''0'') THEN'#10'    FOR i := 1 TO n - 2 DO s[i] := s[i + 1] END;'#10'    DEC(n)'#10'  END;'#10'  OutField(s, n, w)'#10'END WriteE;'#10#10'(* Gw.dEe *)'#10,
    'PROCEDURE WriteG(x : LONGREAL; w, d, ee : INTEGER);'#10'VAR a, lo, hi : LONGREAL; i, nb : INTEGER;'#10'BEGIN'#10'  IF Special(x, w) THEN RETURN END;'#10'  a := FAbs(x);'#10'  IF ee > 0 THEN nb := ee + 2 ELSE nb := 4 END;'#10'  IF d <= 0 THEN d := 1 END;'#10,
    '  IF a = 0.0 THEN'#10'    WriteF(x, w - nb, d - 1, 0);'#10'    FOR i := 1 TO nb DO PutCh('' '') END;'#10'    RETURN'#10'  END;'#10'  IF (a >= 0.1 - 0.5 * P10(-d - 1)) AND (a < P10(d) - 0.5) THEN'#10'    i := 0;'#10'    lo := 0.1 - 0.5 * P10(-d - 1);'#10'    LOOP'#10,
    '      INC(i);'#10'      IF i > d THEN EXIT END;'#10'      hi := P10(i) - 0.5 * P10(i - d);'#10'      IF a < hi THEN EXIT END'#10'    END;'#10'    IF i > d THEN i := d END;'#10'    WriteF(x, w - nb, d - i, 0);'#10'    FOR i := 1 TO nb DO PutCh('' '') END'#10'  ELSE'#10,
    '    WriteE(x, w, d, ee, Scale, ''E'')'#10'  END'#10'END WriteG;'#10#10'(* ---------------- lecture formatee des nombres ---------------- *)'#10#10'(* champ de w caracteres -> texte sans blancs (selon BN/BZ) *)'#10,
    'PROCEDURE GetField(w : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER);'#10'VAR i : INTEGER; c : CHAR; started : BOOLEAN; last : INTEGER;'#10'BEGIN'#10'  n := 0; started := FALSE; last := 0;'#10'  FOR i := 1 TO w DO'#10,
    '    IF (RecPos < RecLen) AND (Rec[RecPos] = '','') AND NOT ListDir THEN'#10'      (* virgule : fin du champ (extension courante) *)'#10'      INC(RecPos);'#10'      s[n] := 0C;'#10'      RETURN'#10'    END;'#10'    c := GetCh();'#10'    IF c = 11C THEN c := '' '' END;'#10,
    '    IF c = '' '' THEN'#10'      IF BlankZ AND started THEN AddC(s, n, ''0'') END'#10'    ELSE'#10'      started := TRUE;'#10'      AddC(s, n, c)'#10'    END'#10'  END;'#10'  IF BlankZ AND started THEN'#10'    (* les blancs de fin comptent aussi *)'#10'  END;'#10,
    '  IF n > HIGH(s) THEN n := HIGH(s) END;'#10'  s[n] := 0C'#10'END GetField;'#10#10'PROCEDURE ParseInt(VAR s : ARRAY OF CHAR; n : INTEGER; VAR v : INTEGER) : BOOLEAN;'#10'VAR i : INTEGER; neg : BOOLEAN; u : CARDINAL;'#10'BEGIN'#10'  v := 0; i := 0;'#10,
    '  IF n = 0 THEN RETURN TRUE END;'#10'  neg := FALSE;'#10'  IF (s[0] = ''+'') OR (s[0] = ''-'') THEN neg := s[0] = ''-''; INC(i) END;'#10'  IF i >= n THEN RETURN n = 0 END;'#10'  u := 0;'#10'  WHILE i < n DO'#10'    IF (s[i] < ''0'') OR (s[i] > ''9'') THEN RETURN FALSE END;'#10,
    '    IF u > 214748364 THEN RETURN FALSE END;'#10'    u := u * 10 + CAST(CARDINAL, ORD(s[i]) - ORD(''0''));'#10'    INC(i)'#10'  END;'#10'  IF neg THEN'#10'    IF u > 80000000H THEN RETURN FALSE END;'#10'    v := -CAST(INTEGER, u - 1) - 1'#10'  ELSE'#10,
    '    IF u > 7FFFFFFFH THEN RETURN FALSE END;'#10'    v := u'#10'  END;'#10'  RETURN TRUE'#10'END ParseInt;'#10#10'PROCEDURE ParseBase(VAR s : ARRAY OF CHAR; n, base : INTEGER; VAR v : INTEGER) : BOOLEAN;'#10'VAR i, dg : INTEGER; u : CARDINAL; c : CHAR;'#10'BEGIN'#10,
    '  u := 0;'#10'  FOR i := 0 TO n - 1 DO'#10'    c := s[i];'#10'    IF (c >= ''0'') AND (c <= ''9'') THEN dg := ORD(c) - ORD(''0'')'#10'    ELSIF (c >= ''A'') AND (c <= ''F'') THEN dg := ORD(c) - ORD(''A'') + 10'#10,
    '    ELSIF (c >= ''a'') AND (c <= ''f'') THEN dg := ORD(c) - ORD(''a'') + 10'#10'    ELSE RETURN FALSE'#10'    END;'#10'    IF dg >= base THEN RETURN FALSE END;'#10'    u := u * CAST(CARDINAL, base) + CAST(CARDINAL, dg)'#10'  END;'#10'  v := CAST(INTEGER, u);'#10,
    '  RETURN TRUE'#10'END ParseBase;'#10#10'(* nombre reel ; d : chiffres decimaux implicites (Fw.d sans point) *)'#10'PROCEDURE ParseReal(VAR s : ARRAY OF CHAR; n, d : INTEGER; VAR x : LONGREAL) : BOOLEAN;'#10,
    'VAR i, e, ex, nd : INTEGER; neg, eneg, dot, any, hasExp : BOOLEAN; m : LONGREAL; c : CHAR;'#10'BEGIN'#10'  x := 0.0;'#10'  IF n = 0 THEN RETURN TRUE END;'#10'  i := 0; neg := FALSE;'#10'  IF (s[0] = ''+'') OR (s[0] = ''-'') THEN neg := s[0] = ''-''; INC(i) END;'#10,
    '  m := 0.0; e := 0; nd := 0; dot := FALSE; any := FALSE;'#10'  WHILE i < n DO'#10'    c := s[i];'#10'    IF (c >= ''0'') AND (c <= ''9'') THEN'#10'      any := TRUE;'#10'      IF nd < 18 THEN'#10'        m := m * 10.0 + FLOAT(ORD(c) - ORD(''0''));'#10,
    '        IF m > 0.0 THEN INC(nd) END;'#10'        IF dot THEN DEC(e) END'#10'      ELSIF NOT dot THEN INC(e)'#10'      END'#10'    ELSIF (c = ''.'') AND NOT dot THEN dot := TRUE'#10'    ELSE'#10'      (* exposant : E, D, Q, ou signe directement *)'#10,
    '      IF (c = ''E'') OR (c = ''e'') OR (c = ''D'') OR (c = ''d'') OR (c = ''Q'') OR (c = ''q'') THEN INC(i) END;'#10'      IF NOT any THEN RETURN FALSE END;'#10'      eneg := FALSE;'#10,
    '      IF (i < n) AND ((s[i] = ''+'') OR (s[i] = ''-'')) THEN eneg := s[i] = ''-''; INC(i) END;'#10'      IF i >= n THEN RETURN FALSE END;'#10'      ex := 0;'#10'      WHILE i < n DO'#10'        IF (s[i] < ''0'') OR (s[i] > ''9'') THEN RETURN FALSE END;'#10,
    '        IF ex < 10000 THEN ex := ex * 10 + ORD(s[i]) - ORD(''0'') END;'#10'        INC(i)'#10'      END;'#10'      IF eneg THEN ex := -ex END;'#10'      IF NOT dot THEN e := e - d END;'#10'      e := e + ex;'#10,
    '      IF e < -330 THEN m := 0.0 ELSE m := Scale10(m, e) END;'#10'      IF FAbs(m) > 1.7976931348623157E308 THEN RETURN FALSE END;'#10'      IF neg THEN m := -m END;'#10'      x := m;'#10'      RETURN TRUE'#10'    END;'#10'    INC(i)'#10'  END;'#10,
    '  IF NOT any THEN RETURN NOT dot OR (n > 1) END;'#10'  IF NOT dot THEN e := e - d END;'#10'  IF Scale # 0 THEN e := e - Scale END;'#10'  IF e < -330 THEN m := 0.0 ELSE m := Scale10(m, e) END;'#10'  IF neg THEN m := -m END;'#10'  x := m;'#10'  RETURN TRUE'#10,
    'END ParseReal;'#10#10'(* ---------------- valeurs en memoire ---------------- *)'#10#10'PROCEDURE LoadInt(a : ADDRESS; size : INTEGER) : INTEGER;'#10'VAR v : INTEGER;'#10'BEGIN'#10'  CASE size OF'#10'    1 : v := PeekB(a); IF v > 127 THEN v := v - 256 END'#10,
    '  | 2 : v := M2RTS.PeekW(a); IF v > 32767 THEN v := v - 65536 END'#10'  ELSE v := Peek(a)'#10'  END;'#10'  RETURN v'#10'END LoadInt;'#10#10'PROCEDURE StoreInt(a : ADDRESS; size, v : INTEGER);'#10'BEGIN'#10'  CASE size OF'#10'    1 : PokeB(a, BITAND(v, 255))'#10,
    '  | 2 : M2RTS.PokeW(a, BITAND(v, 65535))'#10'  ELSE Poke(a, v)'#10'  END'#10'END StoreInt;'#10#10'PROCEDURE LoadReal(a : ADDRESS; size : INTEGER) : LONGREAL;'#10'VAR r : REAL; x : LONGREAL;'#10'BEGIN'#10'  IF size = 8 THEN MemMove(ADR(x), a, 8); RETURN x END;'#10,
    '  MemMove(ADR(r), a, 4);'#10'  RETURN LONG(r)'#10'END LoadReal;'#10#10'PROCEDURE StoreReal(a : ADDRESS; size : INTEGER; x : LONGREAL);'#10'VAR r : REAL;'#10'BEGIN'#10'  IF size = 8 THEN MemMove(a, ADR(x), 8); RETURN END;'#10,
    '  IF x > 3.4028234663852886E38 THEN x := 3.4028234663852886E38'#10'  ELSIF x < -3.4028234663852886E38 THEN x := -3.4028234663852886E38'#10'  END;'#10'  r := SHORT(x);'#10'  MemMove(a, ADR(r), 4)'#10'END StoreReal;'#10#10,
    'PROCEDURE LoadLog(a : ADDRESS; size : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN LoadInt(a, size) # 0'#10'END LoadLog;'#10#10'(* ---------------- format : analyse ---------------- *)'#10#10'PROCEDURE FC(i : INTEGER) : CHAR;'#10'VAR c : CHAR;'#10'BEGIN'#10,
    '  IF (FmtLen >= 0) AND (i >= FmtLen) THEN RETURN 0C END;'#10'  c := CHR(PeekB(FmtA + i));'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN c := CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END FC;'#10#10'PROCEDURE SkipBl(VAR i : INTEGER);'#10'BEGIN'#10,
    '  WHILE (FC(i) = '' '') OR (FC(i) = 11C) DO INC(i) END'#10'END SkipBl;'#10#10'PROCEDURE ReadNum(VAR i : INTEGER; VAR v : INTEGER) : BOOLEAN;'#10'VAR any : BOOLEAN;'#10'BEGIN'#10'  SkipBl(i);'#10'  v := 0; any := FALSE;'#10'  WHILE (FC(i) >= ''0'') AND (FC(i) <= ''9'') DO'#10,
    '    any := TRUE;'#10'    IF v < 100000 THEN v := v * 10 + ORD(FC(i)) - ORD(''0'') END;'#10'    INC(i);'#10'    SkipBl(i)'#10'  END;'#10'  RETURN any'#10'END ReadNum;'#10#10'PROCEDURE AddFm(code, rep, w, d, e, lit : INTEGER) : BOOLEAN;'#10'BEGIN'#10,
    '  IF FmN >= FMAX THEN RETURN FALSE END;'#10'  Fm[FmN].code := code; Fm[FmN].rep := rep; Fm[FmN].w := w;'#10'  Fm[FmN].d := d; Fm[FmN].e := e; Fm[FmN].lit := lit;'#10'  INC(FmN);'#10'  RETURN TRUE'#10'END AddFm;'#10#10'(* analyse du format ; FALSE si incorrect *)'#10,
    'PROCEDURE ParseFmt() : BOOLEAN;'#10'VAR i, r, w, d, e, depth, lastTop, q, st : INTEGER; c : CHAR; hasR, neg : BOOLEAN;'#10'BEGIN'#10'  FmN := 0; i := 0; depth := 0; lastTop := -1;'#10'  SkipBl(i);'#10'  IF FC(i) # ''('' THEN RETURN FALSE END;'#10'  LOOP'#10,
    '    SkipBl(i);'#10'    c := FC(i);'#10'    IF c = 0C THEN RETURN FALSE END;'#10'    neg := FALSE;'#10'    IF (c = ''-'') OR (c = ''+'') THEN neg := c = ''-''; INC(i); SkipBl(i); c := FC(i) END;'#10'    hasR := ReadNum(i, r);'#10'    IF NOT hasR THEN r := 1 END;'#10,
    '    IF neg THEN r := -r END;'#10'    c := FC(i);'#10'    IF c = ''('' THEN'#10'      INC(i);'#10'      IF depth = 0 THEN'#10'        IF FmN > 0 THEN lastTop := FmN END'#10'      ELSIF depth = 1 THEN lastTop := FmN'#10'      END;'#10,
    '      IF NOT AddFm(FLP, r, 0, 0, 0, 0) THEN RETURN FALSE END;'#10'      INC(depth)'#10'    ELSIF c = '')'' THEN'#10'      INC(i);'#10'      DEC(depth);'#10'      IF NOT AddFm(FRP, 0, 0, 0, 0, 0) THEN RETURN FALSE END;'#10'      IF depth = 0 THEN EXIT END'#10,
    '    ELSIF c = '','' THEN INC(i)'#10'    ELSIF c = ''/'' THEN INC(i); IF NOT AddFm(FSLASH, r, 0, 0, 0, 0) THEN RETURN FALSE END'#10'    ELSIF c = '':'' THEN INC(i); IF NOT AddFm(FCOLON, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10,
    '    ELSIF (c = ''$'') OR (c = ''\'') THEN INC(i); IF NOT AddFm(FDOLLAR, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10'    ELSIF (c = "''") OR (c = ''"'') THEN'#10'      q := ORD(c);'#10'      INC(i);'#10'      st := i;'#10'      LOOP'#10,
    '        IF (FmtLen >= 0) AND (i >= FmtLen) THEN RETURN FALSE END;'#10'        IF PeekB(FmtA + i) = CAST(CARDINAL, q) THEN'#10'          IF PeekB(FmtA + i + 1) = CAST(CARDINAL, q) THEN INC(i, 2) ELSE EXIT END'#10'        ELSE INC(i)'#10'        END'#10,
    '      END;'#10'      IF NOT AddFm(FLIT, q, i - st, 0, 0, st) THEN RETURN FALSE END;'#10'      INC(i)'#10'    ELSIF c = ''H'' THEN'#10'      IF NOT hasR OR (r <= 0) THEN RETURN FALSE END;'#10'      INC(i);'#10,
    '      IF NOT AddFm(FLIT, 0, r, 0, 0, i) THEN RETURN FALSE END;'#10'      i := i + r'#10'    ELSIF c = ''X'' THEN INC(i); IF NOT AddFm(FX, 1, r, 0, 0, 0) THEN RETURN FALSE END'#10,
    '    ELSIF c = ''P'' THEN INC(i); IF NOT hasR THEN r := 0 END; IF NOT AddFm(FP, 1, r, 0, 0, 0) THEN RETURN FALSE END'#10'    ELSIF c = ''T'' THEN'#10'      INC(i);'#10'      c := FC(i);'#10,
    '      IF c = ''L'' THEN INC(i); IF NOT ReadNum(i, w) THEN RETURN FALSE END; IF NOT AddFm(FTL, 1, w, 0, 0, 0) THEN RETURN FALSE END'#10,
    '      ELSIF c = ''R'' THEN INC(i); IF NOT ReadNum(i, w) THEN RETURN FALSE END; IF NOT AddFm(FTR, 1, w, 0, 0, 0) THEN RETURN FALSE END'#10,
    '      ELSE IF NOT ReadNum(i, w) THEN RETURN FALSE END; IF NOT AddFm(FT, 1, w, 0, 0, 0) THEN RETURN FALSE END'#10'      END'#10'    ELSIF c = ''S'' THEN'#10'      INC(i);'#10'      c := FC(i);'#10,
    '      IF c = ''P'' THEN INC(i); IF NOT AddFm(FSP, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10'      ELSIF c = ''S'' THEN INC(i); IF NOT AddFm(FSS, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10'      ELSE IF NOT AddFm(FS, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10,
    '      END'#10'    ELSIF c = ''B'' THEN'#10'      INC(i);'#10'      c := FC(i);'#10'      IF c = ''N'' THEN INC(i); IF NOT AddFm(FBN, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10'      ELSIF c = ''Z'' THEN INC(i); IF NOT AddFm(FBZ, 1, 0, 0, 0, 0) THEN RETURN FALSE END'#10,
    '      ELSE'#10'        IF NOT ReadNum(i, w) THEN w := 0 END;'#10'        d := -1;'#10'        IF FC(i) = ''.'' THEN INC(i); IF NOT ReadNum(i, d) THEN RETURN FALSE END END;'#10'        IF NOT AddFm(FB, r, w, d, 0, 0) THEN RETURN FALSE END'#10'      END'#10,
    '    ELSIF (c = ''I'') OR (c = ''Z'') OR (c = ''O'') THEN'#10'      INC(i);'#10'      IF NOT ReadNum(i, w) THEN w := 0 END;'#10'      d := -1;'#10'      IF FC(i) = ''.'' THEN INC(i); IF NOT ReadNum(i, d) THEN RETURN FALSE END END;'#10,
    '      IF c = ''I'' THEN e := FI ELSIF c = ''Z'' THEN e := FZ ELSE e := FO END;'#10'      IF NOT AddFm(e, r, w, d, 0, 0) THEN RETURN FALSE END'#10'    ELSIF (c = ''F'') OR (c = ''E'') OR (c = ''D'') OR (c = ''G'') OR (c = ''Q'') THEN'#10'      INC(i);'#10,
    '      IF (c = ''E'') AND ((FC(i) = ''N'') OR (FC(i) = ''S'')) THEN INC(i) END;'#10'      IF NOT ReadNum(i, w) THEN w := 0 END;'#10'      d := -1; e := 0;'#10'      IF FC(i) = ''.'' THEN INC(i); IF NOT ReadNum(i, d) THEN RETURN FALSE END END;'#10,
    '      IF (FC(i) = ''E'') AND (c # ''F'') THEN INC(i); IF NOT ReadNum(i, e) THEN RETURN FALSE END END;'#10'      IF c = ''F'' THEN q := FF ELSIF c = ''E'' THEN q := FE ELSIF c = ''G'' THEN q := FG ELSE q := FD END;'#10,
    '      IF NOT AddFm(q, r, w, d, e, 0) THEN RETURN FALSE END'#10'    ELSIF c = ''L'' THEN'#10'      INC(i);'#10'      IF NOT ReadNum(i, w) THEN w := 0 END;'#10'      IF NOT AddFm(FL, r, w, 0, 0, 0) THEN RETURN FALSE END'#10'    ELSIF c = ''A'' THEN'#10'      INC(i);'#10,
    '      IF NOT ReadNum(i, w) THEN w := 0 END;'#10'      IF NOT AddFm(FA, r, w, 0, 0, 0) THEN RETURN FALSE END'#10'    ELSE RETURN FALSE'#10'    END'#10'  END;'#10'  IF lastTop < 0 THEN Revert := 0 ELSE Revert := lastTop END;'#10'  RETURN TRUE'#10'END ParseFmt;'#10#10,
    '(* ---------------- format : execution ---------------- *)'#10#10'PROCEDURE OutLit(k : INTEGER);'#10'VAR i, n, q : INTEGER; c : CARDINAL;'#10'BEGIN'#10'  n := Fm[k].w; q := Fm[k].rep;'#10'  i := 0;'#10'  WHILE i < n DO'#10'    c := PeekB(FmtA + Fm[k].lit + i);'#10,
    '    PutCh(CHR(c));'#10'    IF (q # 0) AND (c = CAST(CARDINAL, q)) THEN INC(i) END;'#10'    INC(i)'#10'  END'#10'END OutLit;'#10#10'PROCEDURE DoSlash;'#10'BEGIN'#10'  IF Kind = KREAD THEN'#10'    IF NOT ReadRec() THEN END'#10'  ELSE WriteRec(FALSE)'#10'  END'#10'END DoSlash;'#10#10,
    '(* avance jusqu''au prochain descripteur de donnee ; rend son indice ou'#10'   -1 (fin du format, ou '':'' sans element quand final est vrai) *)'#10'PROCEDURE NextDesc(final : BOOLEAN) : INTEGER;'#10'VAR k, guard, j : INTEGER;'#10'BEGIN'#10'  guard := 0;'#10'  LOOP'#10,
    '    IF Status # 0 THEN RETURN -1 END;'#10'    IF RepLeft > 0 THEN RETURN Pc END;'#10'    INC(Pc);'#10'    IF Pc >= FmN THEN RETURN -1 END;'#10'    k := Pc;'#10'    CASE Fm[k].code OF'#10'      FLP :'#10'        IF Depth < 15 THEN'#10,
    '          INC(Depth); StkPc[Depth] := k; StkCnt[Depth] := Fm[k].rep'#10'        END'#10'    | FRP :'#10'        IF Depth > 0 THEN'#10'          DEC(StkCnt[Depth]);'#10'          IF StkCnt[Depth] > 0 THEN Pc := StkPc[Depth]'#10'          ELSE DEC(Depth)'#10,
    '          END'#10'        END;'#10'        IF Depth = 0 THEN'#10'          (* fin du format *)'#10'          IF final THEN RETURN -1 END;'#10'          IF ItemsDone = 0 THEN IoFail(EFMT); RETURN -1 END;'#10'          INC(guard);'#10,
    '          IF guard > 2 THEN IoFail(EFMT); RETURN -1 END;'#10'          DoSlash;'#10'          ItemsDone := 0;'#10'          Pc := 0;'#10'          Depth := 1; StkPc[1] := 0; StkCnt[1] := 1;'#10'          IF Revert > 0 THEN'#10,
    '            (* le groupe de reprise et son facteur de repetition *)'#10'            Pc := Revert;'#10'            INC(Depth); StkPc[Depth] := Revert; StkCnt[Depth] := Fm[Revert].rep'#10'          END'#10'        END'#10,
    '    | FSLASH : FOR j := 1 TO Fm[k].rep DO DoSlash END'#10'    | FCOLON : IF final THEN RETURN -1 END'#10'    | FDOLLAR : NoAdvance := TRUE'#10'    | FX : IF Kind = KREAD THEN RecPos := RecPos + Fm[k].w ELSE RecPos := RecPos + Fm[k].w END'#10,
    '    | FT : RecPos := Fm[k].w - 1; IF RecPos < 0 THEN RecPos := 0 END'#10'    | FTL : RecPos := RecPos - Fm[k].w; IF RecPos < 0 THEN RecPos := 0 END'#10'    | FTR : RecPos := RecPos + Fm[k].w'#10'    | FP : Scale := Fm[k].w'#10,
    '    | FS, FSS : SignPlus := FALSE'#10'    | FSP : SignPlus := TRUE'#10'    | FBN : BlankZ := FALSE'#10'    | FBZ : BlankZ := TRUE'#10'    | FLIT : IF Kind = KREAD THEN RecPos := RecPos + Fm[k].w ELSE OutLit(k) END'#10'    ELSE'#10'      RepLeft := Fm[k].rep;'#10,
    '      IF RepLeft <= 0 THEN RepLeft := 1 END;'#10'      RETURN k'#10'    END'#10'  END'#10'END NextDesc;'#10#10'PROCEDURE DefW(typ, size : INTEGER) : INTEGER;'#10'BEGIN'#10'  CASE typ OF'#10'    TINT : RETURN 12'#10'  | TLOG : RETURN 2'#10'  | TCHAR : RETURN size'#10,
    '  ELSE IF size = 8 THEN RETURN 25 END; RETURN 15'#10'  END'#10'END DefW;'#10#10'(* une valeur (element simple) selon le descripteur k *)'#10'PROCEDURE FmtValue(k : INTEGER; a : ADDRESS; typ, size : INTEGER);'#10,
    'VAR w, d, e, code, v, n, i : INTEGER; x : LONGREAL; s : ARRAY [0..255] OF CHAR; c : CHAR;'#10'BEGIN'#10'  code := Fm[k].code; w := Fm[k].w; d := Fm[k].d; e := Fm[k].e;'#10'  IF (code = FG) AND (typ # TREAL) THEN'#10,
    '    IF typ = TINT THEN code := FI; d := -1'#10'    ELSIF typ = TLOG THEN code := FL'#10'    ELSIF typ = TCHAR THEN code := FA'#10'    END'#10'  END;'#10'  IF w = 0 THEN'#10'    IF code = FA THEN w := 0 ELSE w := DefW(typ, size) END;'#10,
    '    IF (code IN {FF, FE, FD, FG}) AND (d < 0) THEN'#10'      IF size = 8 THEN d := 16 ELSE d := 7 END;'#10'      IF code = FF THEN IF size = 8 THEN d := 10 ELSE d := 4 END END'#10'    END'#10'  END;'#10'  IF d < 0 THEN'#10,
    '    IF code IN {FF, FE, FD, FG} THEN d := 0 END'#10'  END;'#10'  IF Kind = KWRITE THEN'#10'    CASE code OF'#10'      FI :'#10'        IF typ = TINT THEN WriteIntW(LoadInt(a, size), w, d)'#10'        ELSIF typ = TREAL THEN WriteIntW(RToI(LoadReal(a, size)), w, d)'#10,
    '        ELSE IoFail(EDATA)'#10'        END'#10'    | FZ, FO, FB :'#10'        IF typ = TREAL THEN'#10'          IF size = 8 THEN v := Peek(a + 4) ELSE v := Peek(a) END'#10'        ELSIF typ = TCHAR THEN v := PeekB(a)'#10'        ELSE v := LoadInt(a, size)'#10,
    '        END;'#10'        IF code = FZ THEN WriteZOB(v, 16, w, d) ELSIF code = FO THEN WriteZOB(v, 8, w, d) ELSE WriteZOB(v, 2, w, d) END'#10'    | FF, FE, FD, FG :'#10'        IF typ = TREAL THEN x := LoadReal(a, size)'#10,
    '        ELSIF typ = TINT THEN x := FLOAT(LoadInt(a, size))'#10'        ELSE IoFail(EDATA); RETURN'#10'        END;'#10'        IF code = FF THEN WriteF(x, w, d, Scale)'#10'        ELSIF code = FE THEN WriteE(x, w, d, e, Scale, ''E'')'#10,
    '        ELSIF code = FD THEN WriteE(x, w, d, e, Scale, ''D'')'#10'        ELSE WriteG(x, w, d, e)'#10'        END'#10'    | FL :'#10'        IF typ # TLOG THEN IoFail(EDATA); RETURN END;'#10'        FOR i := 2 TO w DO PutCh('' '') END;'#10,
    '        IF LoadLog(a, size) THEN PutCh(''T'') ELSE PutCh(''F'') END'#10'    | FA :'#10'        IF typ = TCHAR THEN n := size ELSE n := size END;'#10'        IF w = 0 THEN w := n END;'#10'        IF w > n THEN FOR i := 1 TO w - n DO PutCh('' '') END END;'#10,
    '        IF n > w THEN n := w END;'#10'        FOR i := 0 TO n - 1 DO PutCh(CHR(PeekB(a + i))) END'#10'    ELSE IoFail(EFMT)'#10'    END'#10'  ELSE'#10'    (* lecture *)'#10'    CASE code OF'#10'      FI, FZ, FO, FB :'#10'        GetField(w, s, n);'#10,
    '        IF code = FI THEN'#10'          IF NOT ParseInt(s, n, v) THEN IoFail(EINT); RETURN END'#10'        ELSIF code = FZ THEN IF NOT ParseBase(s, n, 16, v) THEN IoFail(EINT); RETURN END'#10,
    '        ELSIF code = FO THEN IF NOT ParseBase(s, n, 8, v) THEN IoFail(EINT); RETURN END'#10'        ELSE IF NOT ParseBase(s, n, 2, v) THEN IoFail(EINT); RETURN END'#10'        END;'#10'        IF typ = TINT THEN StoreInt(a, size, v)'#10,
    '        ELSIF typ = TREAL THEN StoreReal(a, size, FLOAT(v))'#10'        ELSE IoFail(EDATA)'#10'        END'#10'    | FF, FE, FD, FG :'#10'        GetField(w, s, n);'#10'        IF NOT ParseReal(s, n, d, x) THEN IoFail(EREAL); RETURN END;'#10,
    '        IF typ = TREAL THEN StoreReal(a, size, x)'#10'        ELSIF typ = TINT THEN StoreInt(a, size, RToI(x))'#10'        ELSE IoFail(EDATA)'#10'        END'#10'    | FL :'#10'        GetField(w, s, n);'#10'        i := 0;'#10,
    '        IF (i < n) AND (s[i] = ''.'') THEN INC(i) END;'#10'        IF i >= n THEN IoFail(ELOGIC); RETURN END;'#10'        c := s[i];'#10'        IF (c = ''T'') OR (c = ''t'') THEN StoreInt(a, size, 1)'#10,
    '        ELSIF (c = ''F'') OR (c = ''f'') THEN StoreInt(a, size, 0)'#10'        ELSE IoFail(ELOGIC)'#10'        END'#10'    | FA :'#10'        n := size;'#10'        IF w = 0 THEN w := n END;'#10'        IF w >= n THEN'#10'          RecPos := RecPos + (w - n);'#10,
    '          FOR i := 0 TO n - 1 DO PokeB(a + i, ORD(GetCh())) END'#10'        ELSE'#10'          FOR i := 0 TO w - 1 DO PokeB(a + i, ORD(GetCh())) END;'#10'          FOR i := w TO n - 1 DO PokeB(a + i, 32) END'#10'        END'#10'    ELSE IoFail(EFMT)'#10'    END'#10,
    '  END'#10'END FmtValue;'#10#10'PROCEDURE FmtItem(a : ADDRESS; typ, size : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  IF typ = TCPLX THEN'#10'    FmtItem(a, TREAL, size DIV 2);'#10'    FmtItem(a + size DIV 2, TREAL, size DIV 2);'#10'    RETURN'#10'  END;'#10,
    '  k := NextDesc(FALSE);'#10'  IF k < 0 THEN IoFail(EFMT); RETURN END;'#10'  FmtValue(k, a, typ, size);'#10'  DEC(RepLeft);'#10'  INC(ItemsDone)'#10'END FmtItem;'#10#10'(* ---------------- sortie dirigee par liste ---------------- *)'#10#10'PROCEDURE LSep(n : INTEGER);'#10,
    'BEGIN'#10'  IF RecPos + n > 79 THEN'#10'    WriteRec(FALSE);'#10'    PutCh('' '')'#10'  END'#10'END LSep;'#10#10'PROCEDURE LTrimOut(VAR s : ARRAY OF CHAR; n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i < n) AND (s[i] = '' '') DO INC(i) END;'#10,
    '  WHILE i < n DO PutCh(s[i]); INC(i) END'#10'END LTrimOut;'#10#10'(* reel en G (sans les blancs de fin) pour les nombres complexes *)'#10'PROCEDURE ListRealTxt(x : LONGREAL; size : INTEGER);'#10'VAR p0, i, n : INTEGER; s : ARRAY [0..63] OF CHAR;'#10'BEGIN'#10,
    '  p0 := RecPos;'#10'  IF size = 8 THEN WriteG(x, 25, 16, 0) ELSE WriteG(x, 15, 7, 0) END;'#10'  n := RecPos - p0;'#10'  FOR i := 0 TO n - 1 DO s[i] := Rec[p0 + i] END;'#10'  RecPos := p0; RecLen := p0;'#10'  WHILE (n > 0) AND (s[n - 1] = '' '') DO DEC(n) END;'#10,
    '  LTrimOut(s, n)'#10'END ListRealTxt;'#10#10'VAR LNum : BOOLEAN;   (* sortie par liste : l''element precedent etait un nombre *)'#10#10'PROCEDURE ListOut(a : ADDRESS; typ, size : INTEGER);'#10'VAR i : INTEGER; x : LONGREAL;'#10'BEGIN'#10,
    '  IF typ # TCHAR THEN LNum := TRUE END;'#10'  CASE typ OF'#10'    TINT : LSep(12); WriteIntW(LoadInt(a, size), 12, -1)'#10'  | TREAL :'#10'      IF size = 8 THEN LSep(25); WriteG(LoadReal(a, 8), 25, 16, 0)'#10,
    '      ELSE LSep(15); WriteG(LoadReal(a, 4), 15, 7, 0)'#10'      END'#10'  | TCPLX :'#10'      IF size = 16 THEN LSep(50) ELSE LSep(30) END;'#10'      PutCh('' '');'#10'      PutCh(''('');'#10'      ListRealTxt(LoadReal(a, size DIV 2), size DIV 2);'#10'      PutCh('','');'#10,
    '      ListRealTxt(LoadReal(a + size DIV 2, size DIV 2), size DIV 2);'#10'      PutCh('')'')'#10'  | TLOG :'#10'      LSep(2);'#10'      PutCh('' '');'#10'      IF LoadLog(a, size) THEN PutCh(''T'') ELSE PutCh(''F'') END'#10'  | TCHAR :'#10,
    '      IF (RecPos + size > 79) AND (RecPos > 1) THEN WriteRec(FALSE); PutCh('' '')'#10'      ELSIF LNum THEN PutCh('' '')'#10'      END;'#10'      LNum := FALSE;'#10'      FOR i := 0 TO size - 1 DO PutCh(CHR(PeekB(a + i))) END'#10'  ELSE'#10'  END'#10'END ListOut;'#10#10,
    '(* ---------------- entree dirigee par liste ---------------- *)'#10#10'(* caractere suivant du flot (fin d''enregistrement : 12C), -1 a la fin *)'#10'PROCEDURE LGet() : INTEGER;'#10'VAR c : INTEGER;'#10'BEGIN'#10,
    '  IF LCh # -2 THEN c := LCh; LCh := -2; RETURN c END;'#10'  IF RecPos < RecLen THEN c := ORD(Rec[RecPos]); INC(RecPos); RETURN c END;'#10'  IF RecPos = RecLen THEN INC(RecPos); RETURN 10 END;'#10'  IF NOT ReadRec() THEN RETURN -1 END;'#10'  RETURN LGet()'#10,
    'END LGet;'#10#10'PROCEDURE LUnget(c : INTEGER);'#10'BEGIN'#10'  LCh := c'#10'END LUnget;'#10#10'PROCEDURE IsSep(c : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN (c = 32) OR (c = 9) OR (c = 10) OR (c = 13) OR (c = 44) OR (c = 47) OR (c = -1)'#10'END IsSep;'#10#10,
    '(* lit la valeur suivante : LTok (texte), LNull (valeur nulle), LSlash ;'#10'   FALSE a la fin du fichier *)'#10'PROCEDURE LNext() : BOOLEAN;'#10'VAR c, q, i, r : INTEGER; comma : BOOLEAN;'#10'BEGIN'#10'  IF LRep > 0 THEN DEC(LRep); RETURN TRUE END;'#10,
    '  LTokLen := 0; LNull := 0; LTokQuoted := FALSE;'#10'  IF LSlash THEN LNull := 1; RETURN TRUE END;'#10'  (* separateurs *)'#10'  comma := LComma OR LFirst;'#10'  LComma := FALSE; LFirst := FALSE;'#10'  LOOP'#10'    c := LGet();'#10,
    '    IF c = -1 THEN RETURN FALSE END;'#10'    IF (c = 32) OR (c = 9) OR (c = 10) OR (c = 13) THEN'#10'    ELSIF c = 44 THEN'#10'      IF comma THEN LNull := 1; LComma := TRUE; RETURN TRUE END;'#10'      comma := TRUE'#10,
    '    ELSIF c = 47 THEN LSlash := TRUE; LNull := 1; RETURN TRUE'#10'    ELSE EXIT'#10'    END'#10'  END;'#10'  IF (c = 39) OR (c = 34) THEN'#10'    q := c;'#10'    LOOP'#10'      c := LGet();'#10'      IF c = -1 THEN EXIT END;'#10'      IF c = 10 THEN'#10'      ELSIF c = q THEN'#10,
    '        c := LGet();'#10'        IF c # q THEN LUnget(c); EXIT END;'#10'        IF LTokLen < 511 THEN LTok[LTokLen] := CHR(q); INC(LTokLen) END'#10'      ELSIF LTokLen < 511 THEN LTok[LTokLen] := CHR(c); INC(LTokLen)'#10'      END'#10'    END;'#10,
    '    LTokQuoted := TRUE;'#10'    LTok[LTokLen] := 0C;'#10'    RETURN TRUE'#10'  END;'#10'  IF c = 40 THEN'#10'    (* nombre complexe : (re, im) *)'#10'    LTok[0] := ''(''; LTokLen := 1;'#10'    LOOP'#10'      c := LGet();'#10'      IF (c = -1) OR (c = 41) THEN EXIT END;'#10,
    '      IF (c # 32) AND (c # 10) AND (c # 9) AND (LTokLen < 511) THEN LTok[LTokLen] := CHR(c); INC(LTokLen) END'#10'    END;'#10'    LTok[LTokLen] := 0C;'#10'    RETURN TRUE'#10'  END;'#10'  WHILE NOT IsSep(c) DO'#10,
    '    IF LTokLen < 511 THEN LTok[LTokLen] := CHR(c); INC(LTokLen) END;'#10'    c := LGet()'#10'  END;'#10'  IF c = 47 THEN LUnget(c) END;'#10'  IF c = 44 THEN LComma := TRUE END;'#10'  LTok[LTokLen] := 0C;'#10'  (* facteur de repetition r*valeur *)'#10'  i := 0;'#10,
    '  WHILE (i < LTokLen) AND (LTok[i] >= ''0'') AND (LTok[i] <= ''9'') DO INC(i) END;'#10'  IF (i > 0) AND (i < LTokLen) AND (LTok[i] = ''*'') THEN'#10'    r := 0;'#10'    FOR q := 0 TO i - 1 DO r := r * 10 + ORD(LTok[q]) - ORD(''0'') END;'#10,
    '    IF i + 1 = LTokLen THEN'#10'      LNull := 1'#10'    ELSE'#10'      FOR q := i + 1 TO LTokLen - 1 DO LTok[q - i - 1] := LTok[q] END;'#10'      LTokLen := LTokLen - i - 1;'#10'      LTok[LTokLen] := 0C;'#10'      IF (LTok[0] = "''") OR (LTok[0] = ''"'') THEN'#10,
    '        (* chaine repetee : sans les guillemets *)'#10'        q := ORD(LTok[0]);'#10'        FOR i := 1 TO LTokLen - 1 DO LTok[i - 1] := LTok[i] END;'#10'        LTokLen := LTokLen - 1;'#10,
    '        IF (LTokLen > 0) AND (ORD(LTok[LTokLen - 1]) = q) THEN DEC(LTokLen) END;'#10'        LTokQuoted := TRUE'#10'      END'#10'    END;'#10'    IF r > 1 THEN LRep := r - 1 END'#10'  END;'#10'  RETURN TRUE'#10'END LNext;'#10#10,
    'PROCEDURE ListIn(a : ADDRESS; typ, size : INTEGER);'#10'VAR v, i, k, n : INTEGER; x, y : LONGREAL; s : ARRAY [0..511] OF CHAR; c : CHAR;'#10'BEGIN'#10'  IF Status # 0 THEN RETURN END;'#10'  IF NOT LNext() THEN IoFail(EEOF); RETURN END;'#10,
    '  IF LNull # 0 THEN RETURN END;'#10'  CASE typ OF'#10'    TINT :'#10'      IF LTokQuoted OR NOT ParseInt(LTok, LTokLen, v) THEN'#10'        IF ParseReal(LTok, LTokLen, 0, x) AND NOT LTokQuoted AND (x = FFloor(x)) AND (FAbs(x) < 2.0E9) THEN v := RToI(x)'#10,
    '        ELSE IoFail(EINT); RETURN'#10'        END'#10'      END;'#10'      StoreInt(a, size, v)'#10'  | TREAL :'#10'      IF LTokQuoted OR NOT ParseReal(LTok, LTokLen, 0, x) THEN IoFail(EREAL); RETURN END;'#10'      StoreReal(a, size, x)'#10'  | TCPLX :'#10,
    '      IF (LTokLen < 2) OR (LTok[0] # ''('') THEN IoFail(EREAL); RETURN END;'#10'      k := 1; n := 0;'#10'      WHILE (k < LTokLen) AND (LTok[k] # '','') DO s[n] := LTok[k]; INC(n); INC(k) END;'#10'      s[n] := 0C;'#10,
    '      IF NOT ParseReal(s, n, 0, x) THEN IoFail(EREAL); RETURN END;'#10'      INC(k); n := 0;'#10'      WHILE k < LTokLen DO s[n] := LTok[k]; INC(n); INC(k) END;'#10'      s[n] := 0C;'#10'      IF NOT ParseReal(s, n, 0, y) THEN IoFail(EREAL); RETURN END;'#10,
    '      StoreReal(a, size DIV 2, x);'#10'      StoreReal(a + size DIV 2, size DIV 2, y)'#10'  | TLOG :'#10'      i := 0;'#10'      IF (i < LTokLen) AND (LTok[i] = ''.'') THEN INC(i) END;'#10'      IF i >= LTokLen THEN IoFail(ELOGIC); RETURN END;'#10,
    '      c := LTok[i];'#10'      IF (c = ''T'') OR (c = ''t'') THEN StoreInt(a, size, 1)'#10'      ELSIF (c = ''F'') OR (c = ''f'') THEN StoreInt(a, size, 0)'#10'      ELSE IoFail(ELOGIC)'#10'      END'#10'  | TCHAR :'#10'      FOR i := 0 TO size - 1 DO'#10,
    '        IF i < LTokLen THEN PokeB(a + i, ORD(LTok[i])) ELSE PokeB(a + i, 32) END'#10'      END'#10'  ELSE'#10'  END'#10'END ListIn;'#10#10'(* ---------------- non formate ---------------- *)'#10#10'PROCEDURE UfItem(a : ADDRESS; size : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  IF Status # 0 THEN RETURN END;'#10'  IF Kind = KWRITE THEN'#10'    IF UTab[U].direct AND (UfLen + size > UTab[U].recl) THEN IoFail(ERECLONG); RETURN END;'#10'    PutMem(U, a, size);'#10'    UfLen := UfLen + size'#10'  ELSE'#10,
    '    IF UfLen + size > UfMax THEN IoFail(ERECLONG); RETURN END;'#10'    r := GetMem(U, a, size);'#10'    IF r # size THEN IoFail(EEOF); RETURN END;'#10'    UfLen := UfLen + size'#10'  END'#10'END UfItem;'#10#10'(* ---------------- instructions ---------------- *)'#10#10,
    'PROCEDURE IoBegin(kind, flags, unit : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  Kind := kind; Flags := flags; UnitNo := unit;'#10'  Status := 0; RecNo := -1; U := -1;'#10'  Internal := FALSE; FmtA := NIL; FmtLen := 0;'#10,
    '  ListDir := FALSE; Unformatted := TRUE; NoAdvance := FALSE;'#10'  FOR i := 0 TO 31 DO SpSet[i] := FALSE END'#10'END IoBegin;'#10#10'PROCEDURE IoInternal(a : ADDRESS; len, nrec : INTEGER);'#10'BEGIN'#10,
    '  Internal := TRUE; IntAdr := a; IntLen := len; IntN := nrec; IntRec := 0'#10'END IoInternal;'#10#10'PROCEDURE IoFmt(a : ADDRESS; len : INTEGER);'#10'BEGIN'#10'  Unformatted := FALSE;'#10'  IF a = NIL THEN ListDir := TRUE'#10'  ELSE FmtA := a; FmtLen := len'#10'  END'#10,
    'END IoFmt;'#10#10'PROCEDURE IoRec(n : INTEGER);'#10'BEGIN'#10'  RecNo := n;'#10'  IF n < 1 THEN IoFail(ERECNO) END'#10'END IoRec;'#10#10'PROCEDURE IoSpec(code : INTEGER; a : ADDRESS; len : INTEGER);'#10'BEGIN'#10'  IF (code >= 0) AND (code <= 31) THEN'#10,
    '    SpA[code] := a; SpL[code] := len; SpSet[code] := TRUE'#10'  END'#10'END IoSpec;'#10#10'(* preparation d''un transfert de donnees *)'#10'PROCEDURE IoStart;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  Scale := 0; SignPlus := FALSE; BlankZ := FALSE;'#10,
    '  Pc := -1; RepLeft := 0; Depth := 0; ItemsDone := 0;'#10'  NewRec;'#10'  LCh := -2; LRep := 0; LSlash := FALSE; LFirst := TRUE; LComma := FALSE; LNum := FALSE;'#10'  IF Status # 0 THEN RETURN END;'#10'  IF NOT Internal THEN'#10'    IF UnitNo = -1 THEN'#10,
    '      IF Kind = KREAD THEN UnitNo := 5 ELSE UnitNo := 6 END'#10'    END;'#10'    U := FindUnit(UnitNo);'#10'    IF U < 0 THEN U := AutoOpen(UnitNo) END;'#10'    IF U < 0 THEN RETURN END;'#10,
    '    IF Unformatted # UTab[U].unformatted THEN IoFail(EFORM); RETURN END;'#10'    IF (RecNo > 0) # UTab[U].direct THEN IoFail(EACCESS); RETURN END;'#10'    BlankZ := UTab[U].blankZero;'#10'    IF Kind = KWRITE THEN UTab[U].eofSeen := FALSE END'#10,
    '  ELSIF Unformatted THEN IoFail(EFORM); RETURN'#10'  END;'#10'  IF NOT ListDir AND NOT Unformatted THEN'#10'    IF NOT ParseFmt() THEN IoFail(EFMT); RETURN END'#10'  END;'#10'  IF Unformatted THEN'#10'    UfLen := 0;'#10'    IF UTab[U].direct THEN'#10,
    '      SeekU(U, (RecNo - 1) * UTab[U].recl);'#10'      UfMax := UTab[U].recl;'#10'      IF Kind = KREAD THEN'#10'        IF M2RTS.OsSeek(UTab[U].fd, 0, 2) < RecNo * UTab[U].recl THEN IoFail(ENOREC) END;'#10'        SeekU(U, (RecNo - 1) * UTab[U].recl)'#10,
    '      END'#10'    ELSIF Kind = KWRITE THEN'#10'      UfStart := Tell(U);'#10'      PutInt4(U, 0)'#10'    ELSE'#10'      IF UTab[U].eofSeen THEN IoFail(EEOF); RETURN END;'#10'      IF NOT GetInt4(U, UfMax) THEN UTab[U].eofSeen := TRUE; IoFail(EEOF); RETURN END'#10,
    '    END;'#10'    RETURN'#10'  END;'#10'  IF Kind = KREAD THEN'#10'    IF NOT ReadRec() THEN RETURN END'#10'  ELSIF ListDir THEN'#10'    PutCh('' '')'#10'  END'#10'END IoStart;'#10#10'PROCEDURE IoItem(a : ADDRESS; typ, size, n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  IF (Status # 0) OR (Kind > KWRITE) THEN RETURN END;'#10'  FOR i := 0 TO n - 1 DO'#10'    IF Status # 0 THEN RETURN END;'#10'    IF Unformatted THEN UfItem(a, size)'#10'    ELSIF ListDir THEN'#10,
    '      IF Kind = KWRITE THEN ListOut(a, typ, size) ELSE ListIn(a, typ, size) END'#10'    ELSE FmtItem(a, typ, size)'#10'    END;'#10'    a := a + size'#10'  END'#10'END IoItem;'#10#10'(* fin d''un transfert *)'#10'PROCEDURE EndTransfer;'#10'VAR e, k, r : INTEGER;'#10'BEGIN'#10,
    '  IF Unformatted THEN'#10'    IF Status # 0 THEN RETURN END;'#10'    IF UTab[U].direct THEN'#10'      IF Kind = KWRITE THEN'#10'        WHILE UfLen < UTab[U].recl DO PutB(U, 0); INC(UfLen) END'#10'      END;'#10'      UTab[U].nextrec := RecNo + 1'#10,
    '    ELSIF Kind = KWRITE THEN'#10'      PutInt4(U, UfLen);'#10'      e := Tell(U);'#10'      SeekU(U, UfStart);'#10'      PutInt4(U, UfLen);'#10'      SeekU(U, e)'#10'    ELSE'#10'      (* reste de l''enregistrement et longueur de fin *)'#10'      WHILE UfLen < UfMax DO'#10,
    '        IF GetB(U) < 0 THEN UfLen := UfMax ELSE INC(UfLen) END'#10'      END;'#10'      IF NOT GetInt4(U, k) THEN END'#10'    END;'#10'    RETURN'#10'  END;'#10'  IF NOT ListDir THEN'#10'    IF Status = 0 THEN k := NextDesc(TRUE) END'#10'  END;'#10'  IF Kind = KWRITE THEN'#10,
    '    IF Status = 0 THEN WriteRec(TRUE) END'#10'  END'#10'END EndTransfer;'#10#10'PROCEDURE SpStr(code : INTEGER; VAR s : ARRAY OF CHAR);'#10'VAR i, n : INTEGER; c : CHAR;'#10'BEGIN'#10'  s[0] := 0C;'#10'  IF NOT SpSet[code] THEN RETURN END;'#10'  n := SpL[code];'#10,
    '  WHILE (n > 0) AND (PeekB(SpA[code] + n - 1) = 32) DO DEC(n) END;'#10'  i := 0;'#10'  WHILE (i < n) AND (i < HIGH(s)) DO'#10'    c := CHR(PeekB(SpA[code] + i));'#10'    s[i] := c;'#10'    INC(i)'#10'  END;'#10'  s[i] := 0C'#10'END SpStr;'#10#10,
    'PROCEDURE UpCase(VAR s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO'#10'    IF (s[i] >= ''a'') AND (s[i] <= ''z'') THEN s[i] := CHR(ORD(s[i]) - 32) END;'#10'    INC(i)'#10'  END'#10'END UpCase;'#10#10,
    'PROCEDURE Same(a, b : ARRAY OF CHAR) : BOOLEAN;'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10'    IF (i > HIGH(a)) OR (a[i] = 0C) THEN RETURN (i > HIGH(b)) OR (b[i] = 0C) END;'#10'    IF (i > HIGH(b)) OR (a[i] # b[i]) THEN RETURN FALSE END;'#10,
    '    INC(i)'#10'  END'#10'END Same;'#10#10'PROCEDURE SetStr(code : INTEGER; s : ARRAY OF CHAR);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF NOT SpSet[code] THEN RETURN END;'#10'  i := 0;'#10,
    '  WHILE (i < SpL[code]) AND (i <= INTEGER(HIGH(s))) AND (s[i] # 0C) DO PokeB(SpA[code] + i, ORD(s[i])); INC(i) END;'#10'  WHILE i < SpL[code] DO PokeB(SpA[code] + i, 32); INC(i) END'#10'END SetStr;'#10#10'PROCEDURE SetInt(code, v : INTEGER);'#10'BEGIN'#10,
    '  IF SpSet[code] THEN StoreInt(SpA[code], SpL[code], v) END'#10'END SetInt;'#10#10'PROCEDURE DoOpen;'#10'VAR k, h, mode : INTEGER; st, acc, frm, bl, nm : ARRAY [0..259] OF CHAR; exists : BOOLEAN;'#10'BEGIN'#10'  IF UnitNo < 0 THEN IoFail(EUNIT); RETURN END;'#10,
    '  SpStr(1, nm); SpStr(2, st); SpStr(3, acc); SpStr(4, frm); SpStr(6, bl);'#10'  UpCase(st); UpCase(acc); UpCase(frm); UpCase(bl);'#10'  k := FindUnit(UnitNo);'#10'  IF k >= 0 THEN'#10,
    '    (* unite deja ouverte : meme fichier -> changement de BLANK seulement *)'#10'    IF (nm[0] = 0C) OR Same(nm, UTab[k].name) THEN'#10'      IF bl[0] # 0C THEN UTab[k].blankZero := Same(bl, ''ZERO'') END;'#10'      RETURN'#10'    END;'#10,
    '    CloseSlot(k, FALSE)'#10'  END;'#10'  k := FreeSlot();'#10'  IF k < 0 THEN IoFail(ETOOMANY); RETURN END;'#10'  InitSlot(k, UnitNo);'#10'  IF Same(acc, ''DIRECT'') THEN UTab[k].direct := TRUE'#10,
    '  ELSIF (acc[0] # 0C) AND NOT Same(acc, ''SEQUENTIAL'') AND NOT Same(acc, ''APPEND'') THEN'#10'    UTab[k].used := FALSE; IoFail(ESPEC); RETURN'#10'  END;'#10'  IF frm[0] # 0C THEN'#10'    IF Same(frm, ''UNFORMATTED'') THEN UTab[k].unformatted := TRUE'#10,
    '    ELSIF NOT Same(frm, ''FORMATTED'') THEN UTab[k].used := FALSE; IoFail(ESPEC); RETURN'#10'    END'#10'  ELSE UTab[k].unformatted := UTab[k].direct'#10'  END;'#10'  IF SpSet[5] THEN UTab[k].recl := SpL[5] END;'#10,
    '  IF UTab[k].direct AND (UTab[k].recl <= 0) THEN UTab[k].used := FALSE; IoFail(ERECL); RETURN END;'#10'  UTab[k].blankZero := Same(bl, ''ZERO'');'#10'  IF Same(st, ''SCRATCH'') THEN'#10'    UTab[k].scratch := TRUE;'#10,
    '    IF nm[0] = 0C THEN DefaultName(UnitNo, nm); nm[4] := ''$'' END'#10'  END;'#10'  IF nm[0] = 0C THEN DefaultName(UnitNo, nm) ELSE UTab[k].named := TRUE END;'#10'  MemMove(ADR(UTab[k].name), ADR(nm), 260);'#10'  exists := M2RTS.OsExists(nm);'#10,
    '  IF Same(st, ''OLD'') AND NOT exists THEN UTab[k].used := FALSE; IoFail(ENOTFOUND); RETURN END;'#10'  IF Same(st, ''NEW'') AND exists THEN UTab[k].used := FALSE; IoFail(EEXISTS); RETURN END;'#10,
    '  IF (st[0] # 0C) AND NOT Same(st, ''OLD'') AND NOT Same(st, ''NEW'') AND NOT Same(st, ''SCRATCH'')'#10'     AND NOT Same(st, ''UNKNOWN'') AND NOT Same(st, ''REPLACE'') THEN'#10'    UTab[k].used := FALSE; IoFail(ESPEC); RETURN'#10'  END;'#10,
    '  h := OpenRW(nm, NOT exists OR Same(st, ''REPLACE'') OR Same(st, ''SCRATCH''));'#10'  IF h < 0 THEN UTab[k].used := FALSE; IoFail(EOPEN); RETURN END;'#10'  UTab[k].fd := h;'#10'  IF Same(acc, ''APPEND'') THEN SeekU(k, M2RTS.OsSeek(h, 0, 2)) END'#10'END DoOpen;'#10,
    #10'PROCEDURE DoClose;'#10'VAR k : INTEGER; st : ARRAY [0..31] OF CHAR;'#10'BEGIN'#10'  k := FindUnit(UnitNo);'#10'  IF k < 0 THEN RETURN END;'#10'  SpStr(2, st); UpCase(st);'#10,
    '  IF (st[0] # 0C) AND NOT Same(st, ''KEEP'') AND NOT Same(st, ''DELETE'') THEN IoFail(ESPEC); RETURN END;'#10'  IF UTab[k].std # 0 THEN'#10'    IF UTab[k].std = 2 THEN OutFlush END;'#10'    RETURN'#10'  END;'#10'  CloseSlot(k, Same(st, ''DELETE''))'#10'END DoClose;'#10#10,
    'PROCEDURE SetLogI(code : INTEGER; v : BOOLEAN);'#10'BEGIN'#10'  IF SpSet[code] THEN StoreInt(SpA[code], SpL[code], ORD(v)) END'#10'END SetLogI;'#10#10'PROCEDURE DoInquire;'#10'VAR k, i : INTEGER; nm : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  k := -1;'#10'  IF SpSet[1] THEN'#10,
    '    SpStr(1, nm);'#10'    FOR i := 0 TO MAXOPEN - 1 DO'#10'      IF UTab[i].used AND Same(UTab[i].name, nm) THEN k := i END'#10'    END;'#10'    SetLogI(10, M2RTS.OsExists(nm) OR (k >= 0))'#10'  ELSE'#10'    k := FindUnit(UnitNo);'#10'    SetLogI(10, UnitNo >= 0)'#10,
    '  END;'#10'  SetLogI(11, k >= 0);'#10'  IF k >= 0 THEN'#10'    SetInt(12, UTab[k].num);'#10'    SetLogI(13, UTab[k].named);'#10'    IF UTab[k].named THEN SetStr(14, UTab[k].name) END;'#10,
    '    IF UTab[k].direct THEN SetStr(15, ''DIRECT'') ELSE SetStr(15, ''SEQUENTIAL'') END;'#10'    IF UTab[k].direct THEN SetStr(16, ''NO''); SetStr(17, ''YES'') ELSE SetStr(16, ''YES''); SetStr(17, ''NO'') END;'#10'    IF UTab[k].unformatted THEN'#10,
    '      SetStr(18, ''UNFORMATTED''); SetStr(19, ''NO''); SetStr(20, ''YES'')'#10'    ELSE'#10'      SetStr(18, ''FORMATTED''); SetStr(19, ''YES''); SetStr(20, ''NO'')'#10'    END;'#10'    SetInt(21, UTab[k].recl);'#10'    SetInt(22, UTab[k].nextrec);'#10,
    '    IF UTab[k].blankZero THEN SetStr(23, ''ZERO'') ELSE SetStr(23, ''NULL'') END'#10'  ELSE'#10'    SetInt(12, -1);'#10'    SetLogI(13, SpSet[1]);'#10'    IF SpSet[1] THEN SetStr(14, nm) END;'#10,
    '    SetStr(15, ''UNDEFINED''); SetStr(16, ''UNKNOWN''); SetStr(17, ''UNKNOWN'');'#10'    SetStr(18, ''UNDEFINED''); SetStr(19, ''UNKNOWN''); SetStr(20, ''UNKNOWN'');'#10'    SetStr(23, ''UNDEFINED'')'#10'  END'#10'END DoInquire;'#10#10,
    '(* recule d''un enregistrement (fichier sequentiel) *)'#10'PROCEDURE DoBackspace;'#10'VAR k, p, len : INTEGER; c : CHAR; b : ARRAY [0..3] OF CHAR;'#10'BEGIN'#10'  k := FindUnit(UnitNo);'#10'  IF (k < 0) OR (UTab[k].std # 0) THEN RETURN END;'#10,
    '  IF UTab[k].direct THEN IoFail(EACCESS); RETURN END;'#10'  p := Tell(k);'#10'  FlushU(k);'#10'  IF UTab[k].eofSeen THEN UTab[k].eofSeen := FALSE; SeekU(k, p); RETURN END;'#10'  IF p <= 0 THEN RETURN END;'#10'  IF UTab[k].unformatted THEN'#10'    SeekU(k, p - 4);'#10,
    '    IF GetInt4(k, len) THEN SeekU(k, p - 8 - len) END;'#10'    RETURN'#10'  END;'#10'  (* formate : avant la fin de ligne precedente, puis jusqu''au debut de la ligne *)'#10'  p := p - 1;'#10'  LOOP'#10'    IF p <= 0 THEN p := 0; EXIT END;'#10'    SeekU(k, p - 1);'#10,
    '    IF GetMem(k, ADR(b), 1) # 1 THEN EXIT END;'#10'    IF b[0] = 12C THEN EXIT END;'#10'    DEC(p)'#10'  END;'#10'  SeekU(k, p)'#10'END DoBackspace;'#10#10'PROCEDURE IoEnd() : INTEGER;'#10'VAR k : INTEGER;'#10'BEGIN'#10'  CASE Kind OF'#10'    KREAD, KWRITE : EndTransfer'#10,
    '  | KOPEN : IF Status = 0 THEN DoOpen END'#10'  | KCLOSE : IF Status = 0 THEN DoClose END'#10'  | KINQ : IF Status = 0 THEN DoInquire END'#10'  | KREW :'#10'      k := FindUnit(UnitNo);'#10,
    '      IF (k >= 0) AND (UTab[k].std = 0) THEN SeekU(k, 0); UTab[k].eofSeen := FALSE END'#10'  | KBACK : DoBackspace'#10'  | KENDF :'#10'      k := FindUnit(UnitNo);'#10'      IF k < 0 THEN k := AutoOpen(UnitNo) END;'#10,
    '      IF (k >= 0) AND (UTab[k].std = 0) THEN FlushU(k); UTab[k].eofSeen := TRUE END'#10'  ELSE'#10'  END;'#10'  IF Status # 0 THEN'#10'    IF Status < 0 THEN'#10'      IF NOT ODD(Flags DIV 2) THEN IoFatal END'#10'    ELSIF NOT ODD(Flags) THEN IoFatal'#10'    END'#10,
    '  END;'#10'  k := Status;'#10'  Status := 0;'#10'  RETURN k'#10'END IoEnd;'#10#10'PROCEDURE InitStd(k, n, s : INTEGER);'#10'BEGIN'#10'  InitSlot(k, n);'#10'  UTab[k].std := s;'#10'  IF s = 1 THEN UTab[k].fd := 0 ELSIF s = 2 THEN UTab[k].fd := 1 ELSE UTab[k].fd := 2 END'#10,
    'END InitStd;'#10#10'VAR i : INTEGER;'#10'BEGIN'#10'  TmpBase := NIL; TmpTop := 0;'#10'  Pow[0] := 1.0;'#10'  FOR i := 1 TO 22 DO Pow[i] := Pow[i - 1] * 10.0 END;'#10'  FOR i := 0 TO MAXOPEN - 1 DO UTab[i].used := FALSE; UTab[i].buf := NIL END;'#10'  InitStd(0, 5, 1);'#10,
    '  InitStd(1, 6, 2);'#10'  InitStd(2, 0, 3);'#10'  Seed := 1;'#10'  StartTicks := M2RTS.OsTicks();'#10'  ArgC := M2RTS.ArgCount();'#10'  M2RTS.AtExit(CloseAll)'#10'END F77RT.'#10);


{ ==================================================================== }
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
  For I := 1 To F77LIB_COUNT Do BufStr(LibB, F77LIB_LINES[I]);
  SrcName[0] := 'F77LIB';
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

Var
  F77MainFn : LongInt;       { enveloppe du programme principal Fortran }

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
  If F77MainFn > 0 Then Emit(IR_CALL, F77MainFn, VK_NONE, 0);
  CallRtIR('Finish', VK_NONE);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If ErrCnt = 0 Then BackendFunc(EntryFn) Else IRCnt := 0;
  RestoreCtx(Saved);
End;
{ ==================================================================== }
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

{ ==================================================================== }
{ Partie 13 - Fortran 77 : lecture des sources                         }
{ ==================================================================== }
{ Un fichier source est decoupe en instructions. Forme fixe : colonne   }
{ 1 C, c, * ou ! (ou D, ligne de mise au point) = commentaire, colonnes }
{ 1 a 5 = etiquette, colonne 6 non blanche et non 0 = suite, colonnes 7 }
{ a 72 = instruction, au-dela ignore ; tabulation dans les colonnes 1   }
{ a 6 (forme DEC) : l'instruction commence apres elle, un chiffre 1 a 9 }
{ juste apres marque une suite. Forme libre (/FREE) : ! commentaire,    }
{ & en fin de ligne = suite, etiquette en tete. Dans les deux formes,   }
{ ; separe deux instructions et ! hors d'une chaine commence un         }
{ commentaire. INCLUDE 'fichier' est traite ligne par ligne.           }
{ Le texte d'une instruction est ensuite condense : majuscules, blancs  }
{ supprimes hors des chaines, constantes de Hollerith (nH...) changees  }
{ en chaines ; chaque caractere garde sa ligne et sa colonne d'origine. }
{ Une instruction FORMAT garde son texte brut (a partir de la premiere  }
{ parenthese), analyse a l'execution par F77RT.                         }
{ ==================================================================== }

Const
  MAXSTMTCH = 16384;        { caracteres d'une instruction (suites comprises) }
  MAXINCDEPTH = 8;

Type
  TStmt = Record
    Ofs, Len : LongInt;      { texte condense dans StTxt }
    RawOfs, RawLen : LongInt; { texte brut (FORMAT) dans StRaw }
    Lab : LongInt;           { etiquette (0 : aucune) }
    Ln, Cl : LongInt;        { position de l'instruction }
    Kind, KwLen : LongInt;   { sorte, longueur du mot clef }
    UnitNo : LongInt;
  End;
  PStmt = ^TStmt;
  TStmtArr = Array[0..$FFFFF] Of TStmt;
  PStmtArr = ^TStmtArr;

Var
  StTxt, StRaw, StrPool : TBuf;
  StPLn, StPCl : PLongArr;
  StPCapL, StPCapC : LongInt;
  Stm : PStmtArr;
  StmCnt, StmCap : LongInt;
  FreeForm : Boolean;
  { instruction en cours d'assemblage }
  SbCh : PByteArr;
  SbLn, SbCl : PLongArr;
  SbLen : LongInt;
  SbLab, SbLn0, SbCl0 : LongInt;
  SbOpen : Boolean;
  SbInStr : LongInt;          { delimiteur de la chaine ouverte (0 : aucune) }
  SbHolN : LongInt;           { caracteres restants d'une constante de Hollerith }
  SbTooLong : Boolean;
  IncDepth : LongInt;
  Col72Warned : Boolean;

Procedure SrcInit;
Begin
  BufInit(StTxt); BufInit(StRaw); BufInit(StrPool);
  BufB(StrPool, 0);
  StPCapL := 0; StPCapC := 0; StPLn := Nil; StPCl := Nil;
  Stm := Nil; StmCnt := 0; StmCap := 0;
  GetMem(SbCh, MAXSTMTCH + 16);
  GetMem(SbLn, (MAXSTMTCH + 16) * 4);
  GetMem(SbCl, (MAXSTMTCH + 16) * 4);
  SbLen := 0; SbOpen := False;
  IncDepth := 0;
End;

Procedure SbAdd(C, Ln, Cl : LongInt);
Begin
  If SbLen >= MAXSTMTCH Then Begin SbTooLong := True; Exit; End;
  SbCh^[SbLen] := C;
  SbLn^[SbLen] := Ln;
  SbCl^[SbLen] := Cl;
  Inc(SbLen);
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Procedure TxtAdd(C, Ln, Cl : LongInt);
Begin
  If StTxt.Len >= StPCapL Then Grow(Pointer(StPLn), StPCapL, StTxt.Len + 1, 4);
  If StTxt.Len >= StPCapC Then Grow(Pointer(StPCl), StPCapC, StTxt.Len + 1, 4);
  StPLn^[StTxt.Len] := Ln;
  StPCl^[StTxt.Len] := Cl;
  BufB(StTxt, C);
End;

Function UpC(C : LongInt) : LongInt;
Begin
  If (C >= Ord('a')) And (C <= Ord('z')) Then UpC := C - 32 Else UpC := C;
End;

Function IsDig(C : LongInt) : Boolean;
Begin
  IsDig := (C >= Ord('0')) And (C <= Ord('9'));
End;

Function IsAlpha(C : LongInt) : Boolean;
Begin
  C := UpC(C);
  IsAlpha := ((C >= Ord('A')) And (C <= Ord('Z'))) Or (C = Ord('_')) Or (C = Ord('$'));
End;

{ le texte condense (depuis Base) commence-t-il par S ? }
Function TxtStarts(Base : LongInt; Const S : String) : Boolean;
Var I : LongInt;
Begin
  TxtStarts := False;
  If StTxt.Len - Base < Length(S) Then Exit;
  For I := 1 To Length(S) Do
    If StTxt.P^[Base + I - 1] <> Ord(S[I]) Then Exit;
  TxtStarts := True;
End;

Function TypeKwAt(Base : LongInt) : Boolean;
Begin
  TypeKwAt := TxtStarts(Base, 'INTEGER') Or TxtStarts(Base, 'REAL') Or TxtStarts(Base, 'DOUBLE') Or
    TxtStarts(Base, 'COMPLEX') Or TxtStarts(Base, 'LOGICAL') Or TxtStarts(Base, 'CHARACTER') Or
    TxtStarts(Base, 'IMPLICIT') Or TxtStarts(Base, 'BYTE');
End;

{ condense l'instruction assemblee dans StTxt et l'enregistre }
Procedure SbFlush;
Var I, J, K, Q, N, Base, PrevC, H, HLn, HCl : LongInt; C : LongInt; IsFmt, Ok : Boolean;
    S : PStmt;
Begin
  If Not SbOpen Then Exit;
  SbOpen := False;
  If SbTooLong Then
  Begin
    ErrorAt(SbLn0, SbCl0, 'instruction trop longue (' + IStr(MAXSTMTCH) + ' caract' + #138 + 'res au plus)');
    SbTooLong := False;
  End;
  { instruction vide : seulement une etiquette }
  N := 0;
  For I := 0 To SbLen - 1 Do If SbCh^[I] > 32 Then Inc(N);
  If N = 0 Then
  Begin
    If SbLab > 0 Then ErrorAt(SbLn0, SbCl0, #130 + 'tiquette ' + IStr(SbLab) + ' sans instruction');
    SbLen := 0;
    Exit;
  End;
  Base := StTxt.Len;
  IsFmt := False;
  I := 0;
  PrevC := 0;
  While I < SbLen Do
  Begin
    C := SbCh^[I];
    If (C = Ord('''')) Or (C = Ord('"')) Then
    Begin
      Q := C;
      TxtAdd(C, SbLn^[I], SbCl^[I]);
      Inc(I);
      While I < SbLen Do
      Begin
        C := SbCh^[I];
        TxtAdd(C, SbLn^[I], SbCl^[I]);
        Inc(I);
        If C = Q Then
        Begin
          If (I < SbLen) And (SbCh^[I] = Q) Then
          Begin
            TxtAdd(Q, SbLn^[I], SbCl^[I]);
            Inc(I);
          End
          Else Break;
        End;
      End;
      PrevC := Q;
      Continue;
    End;
    If C <= 32 Then Begin Inc(I); Continue; End;
    If IsDig(C) And ((PrevC = Ord('(')) Or (PrevC = Ord(',')) Or (PrevC = Ord('/')) Or
       (PrevC = Ord('=')) Or ((PrevC = Ord('*')) And Not TypeKwAt(Base))) Then
    Begin
      { constante de Hollerith ? chiffres puis H }
      J := I; H := 0; Ok := True;
      While (J < SbLen) And (IsDig(SbCh^[J]) Or (SbCh^[J] = 32)) Do
      Begin
        If SbCh^[J] <> 32 Then If H < 100000 Then H := H * 10 + SbCh^[J] - 48;
        Inc(J);
      End;
      If (J < SbLen) And (UpC(SbCh^[J]) = Ord('H')) And (H > 0) Then
      Begin
        HLn := SbLn^[I]; HCl := SbCl^[I];
        TxtAdd(Ord(''''), HLn, HCl);
        Inc(J);
        For K := 1 To H Do
        Begin
          If J < SbLen Then
          Begin
            C := SbCh^[J];
            TxtAdd(C, SbLn^[J], SbCl^[J]);
            If C = Ord('''') Then TxtAdd(C, SbLn^[J], SbCl^[J]);
            Inc(J);
          End
          Else TxtAdd(32, HLn, HCl);
        End;
        TxtAdd(Ord(''''), HLn, HCl);
        I := J;
        PrevC := Ord('''');
        Continue;
      End;
    End;
    C := UpC(C);
    TxtAdd(C, SbLn^[I], SbCl^[I]);
    PrevC := C;
    Inc(I);
    If (StTxt.Len - Base = 7) And (SbLab > 0) And TxtStarts(Base, 'FORMAT(') Then IsFmt := True;
  End;
  If StmCnt >= StmCap Then Grow(Pointer(Stm), StmCap, StmCnt + 1, SizeOf(TStmt));
  S := @Stm^[StmCnt];
  FillChar(S^, SizeOf(TStmt), 0);
  S^.Ofs := Base;
  S^.Len := StTxt.Len - Base;
  S^.Lab := SbLab;
  S^.Ln := SbLn0;
  S^.Cl := SbCl0;
  S^.RawOfs := -1;
  If IsFmt Or ((SbLab = 0) And TxtStarts(Base, 'FORMAT(')) Then
  Begin
    { texte brut depuis la premiere parenthese }
    I := 0;
    While (I < SbLen) And (SbCh^[I] <> Ord('(')) Do Inc(I);
    S^.RawOfs := StRaw.Len;
    J := SbLen;
    While (J > I) And ((SbCh^[J - 1] = 32) Or (SbCh^[J - 1] = 9)) Do Dec(J);
    For K := I To J - 1 Do BufB(StRaw, SbCh^[K]);
    S^.RawLen := J - I;
  End;
  Inc(StmCnt);
  SbLen := 0;
End;

Procedure SbStart(Lab, Ln, Cl : LongInt);
Begin
  SbFlush;
  SbOpen := True;
  SbLen := 0;
  SbLab := Lab;
  SbLn0 := Ln; SbCl0 := Cl;
  SbInStr := 0;
  SbHolN := 0;
  SbTooLong := False;
End;

{ texte d'une ligne (de Col0 a ColEnd, colonnes a partir de 1) ajoute a
  l'instruction en cours ; ; et ! traites hors des chaines }
Function SbHollerith : LongInt;
Var J, N, M, P : LongInt;
Begin
  SbHollerith := 0;
  J := SbLen - 1;
  N := 0; M := 1; P := 0;
  While (J >= 0) And ((SbCh^[J] = 32) Or IsDig(SbCh^[J])) Do
  Begin
    If SbCh^[J] <> 32 Then
    Begin
      If P < 6 Then N := N + (SbCh^[J] - 48) * M;
      M := M * 10; Inc(P);
    End;
    Dec(J);
  End;
  If (P = 0) Or (N = 0) Or (J < 0) Then Exit;
  If (SbCh^[J] = Ord('(')) Or (SbCh^[J] = Ord(',')) Or (SbCh^[J] = Ord('/')) Or
     (SbCh^[J] = Ord('=')) Then SbHollerith := N;
End;

Procedure SbText(Var L : String; Col0, ColEnd, Ln, FileNo : LongInt);
Var I, C, Cl : LongInt;
Begin
  I := Col0;
  While I <= ColEnd Do
  Begin
    If I <= Length(L) Then C := Ord(L[I]) Else C := 32;
    Cl := (FileNo Shl 16) Or I;
    If SbHolN > 0 Then
    Begin
      SbAdd(C, Ln, Cl);
      Dec(SbHolN);
    End
    Else If (SbInStr = 0) And ((C = Ord('H')) Or (C = Ord('h'))) Then
    Begin
      SbHolN := SbHollerith;
      SbAdd(C, Ln, Cl);
    End
    Else If SbInStr <> 0 Then
    Begin
      SbAdd(C, Ln, Cl);
      If C = SbInStr Then SbInStr := 0;
    End
    Else If (C = Ord('''')) Or (C = Ord('"')) Then
    Begin
      SbAdd(C, Ln, Cl);
      SbInStr := C;
    End
    Else If C = Ord('!') Then Exit
    Else If C = Ord(';') Then
    Begin
      SbFlush;
      SbStart(0, Ln, (FileNo Shl 16) Or (I + 1));
    End
    Else
    Begin
      If (I > Length(L)) Then Exit;
      SbAdd(C, Ln, Cl);
    End;
    Inc(I);
  End;
End;

Procedure ReadSourceFile(Const Path : String; FileNo : LongInt); Forward;

{ INCLUDE 'fichier' : fichier cherche a cote du source, puis dans /I: }
Function IncludeLine(Var L : String; Col0, Ln, FileNo : LongInt) : Boolean;
Var S, Nm, P, D : String; I, Q, K : LongInt;
Begin
  IncludeLine := False;
  S := '';
  For I := Col0 To Length(L) Do S := S + L[I];
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  If Length(S) < 9 Then Exit;
  If UpStr(Copy(S, 1, 7)) <> 'INCLUDE' Then Exit;
  Delete(S, 1, 7);
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  If (S = '') Or ((S[1] <> '''') And (S[1] <> '"')) Then Exit;
  Q := Pos(S[1], Copy(S, 2, 255));
  If Q = 0 Then Exit;
  Nm := Copy(S, 2, Q - 1);
  IncludeLine := True;
  SbFlush;
  If IncDepth >= MAXINCDEPTH Then
  Begin
    ErrorAt(Ln, (FileNo Shl 16) Or Col0, 'INCLUDE trop imbriqu' + #130 + 's');
    Exit;
  End;
  P := '';
  D := FileDir(SrcName[FileNo]);
  If FileExists(D + Nm) Then P := D + Nm
  Else If FileExists(Nm) Then P := Nm
  Else
    For K := 1 To Opt.IncCnt Do
    Begin
      D := Opt.IncDirs[K];
      If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then D := D + '\';
      If FileExists(D + Nm) Then Begin P := D + Nm; Break; End;
{$IFNDEF OS2PC}
      D := Opt.IncDirs[K] + '/';
      If FileExists(D + Nm) Then Begin P := D + Nm; Break; End;
{$ENDIF}
    End;
  If P = '' Then
  Begin
    ErrorAt(Ln, (FileNo Shl 16) Or Col0, 'fichier INCLUDE introuvable : ' + Nm);
    Exit;
  End;
  If SrcCnt >= MAX_FILES Then Begin ErrorNoPos('trop de fichiers sources'); Exit; End;
  Inc(SrcCnt);
  SrcName[SrcCnt] := P;
  Inc(IncDepth);
  ReadSourceFile(P, SrcCnt);
  Dec(IncDepth);
End;

Procedure FixedLine(Var L : String; Ln, FileNo : LongInt);
Var I, C, Lab, Col0, ColEnd, LabCl : LongInt; Cont, AnyLab : Boolean; T : Boolean;
Begin
  If L = '' Then Exit;
  C := UpC(Ord(L[1]));
  If (C = Ord('C')) Or (C = Ord('*')) Or (C = Ord('!')) Or (C = Ord('D')) Then Exit;
  { ligne blanche }
  T := True;
  For I := 1 To Length(L) Do If (L[I] <> ' ') And (L[I] <> #9) Then Begin T := False; Break; End;
  If T Then
  Begin
    { une ligne blanche au milieu d'une chaine continuee n'est pas une suite }
    Exit;
  End;
  { etiquette et suite }
  Lab := 0; AnyLab := False; Cont := False; Col0 := 7;
  LabCl := 1;
  I := 1;
  While (I <= 6) And (I <= Length(L)) Do
  Begin
    C := Ord(L[I]);
    If C = 9 Then
    Begin
      { forme DEC : tabulation }
      If (I + 1 <= Length(L)) And (L[I + 1] >= '1') And (L[I + 1] <= '9') Then
      Begin
        Cont := True; Col0 := I + 2;
      End
      Else Col0 := I + 1;
      Break;
    End;
    If I = 6 Then
    Begin
      If (C <> 32) And (C <> Ord('0')) Then Cont := True;
      Break;
    End;
    If IsDig(C) Then
    Begin
      If Not AnyLab Then LabCl := I;
      AnyLab := True;
      Lab := Lab * 10 + C - 48;
    End
    Else If C = Ord('!') Then Exit
    Else If C <> 32 Then
    Begin
      ErrorAt(Ln, (FileNo Shl 16) Or I, 'caract' + #138 + 're inattendu dans le champ d''' + #130 + 'tiquette (colonnes 1 ' + #133 + ' 5)');
      Break;
    End;
    Inc(I);
  End;
  ColEnd := 72;
  If (Col0 <> 7) Then ColEnd := 72 + (Col0 - 7);
  If (Length(L) > ColEnd) And Not Col72Warned Then
  Begin
    For I := ColEnd + 1 To Length(L) Do
      If (L[I] <> ' ') And (L[I] <> #9) Then
      Begin
        If SbInStr = 0 Then
        Begin
          WarnAt(Ln, (FileNo Shl 16) Or I, 'texte apr' + #138 + 's la colonne 72 ignor' + #130 + ' (forme fixe ; /FREE pour la forme libre)');
          Col72Warned := True;
        End;
        Break;
      End;
  End;
  If Cont Then
  Begin
    If Not SbOpen Then
    Begin
      ErrorAt(Ln, (FileNo Shl 16) Or 6, 'ligne de suite sans instruction');
      Exit;
    End;
    If AnyLab Then ErrorAt(Ln, (FileNo Shl 16) Or LabCl, #130 + 'tiquette sur une ligne de suite');
    SbText(L, Col0, ColEnd, Ln, FileNo);
  End
  Else
  Begin
    If (Not AnyLab) And IncludeLine(L, Col0, Ln, FileNo) Then Exit;
    If AnyLab And (Lab = 0) Then ErrorAt(Ln, (FileNo Shl 16) Or LabCl, #130 + 'tiquette nulle');
    SbStart(Lab, Ln, (FileNo Shl 16) Or Col0);
    SbText(L, Col0, ColEnd, Ln, FileNo);
  End;
  { chaine ouverte en fin de ligne : les colonnes jusqu'a 72 en font partie }
End;

Procedure FreeLine(Var L : String; Ln, FileNo : LongInt);
Var I, J, C, Lab, Col0, E, Q : LongInt; More, InS : Boolean;
Begin
  I := 1;
  While (I <= Length(L)) And ((L[I] = ' ') Or (L[I] = #9)) Do Inc(I);
  If I > Length(L) Then Exit;
  If L[I] = '!' Then Exit;
  { fin de la partie utile : ! hors chaine, & final }
  E := Length(L);
  InS := SbInStr <> 0; Q := SbInStr;
  J := I;
  If (L[I] = '&') And SbOpen Then J := I + 1;
  While J <= Length(L) Do
  Begin
    C := Ord(L[J]);
    If InS Then Begin If C = Q Then InS := False; End
    Else If (C = Ord('''')) Or (C = Ord('"')) Then Begin InS := True; Q := C; End
    Else If C = Ord('!') Then Begin E := J - 1; Break; End;
    Inc(J);
  End;
  While (E >= I) And ((L[E] = ' ') Or (L[E] = #9)) Do Dec(E);
  More := False;
  If (E >= I) And (L[E] = '&') Then Begin More := True; Dec(E); End;
  If SbOpen And (SbLen > 0) And (SbCh^[SbLen - 1] = 1) Then
  Begin
    { suite de la ligne precedente }
    Dec(SbLen);
    If L[I] = '&' Then Inc(I);
    SbText(L, I, E, Ln, FileNo);
  End
  Else
  Begin
    Lab := 0; Col0 := I;
    While (I <= E) And IsDig(Ord(L[I])) Do Begin Lab := Lab * 10 + Ord(L[I]) - 48; Inc(I); End;
    If (I > Col0) And (I <= E) And (L[I] <> ' ') And (L[I] <> #9) Then Begin I := Col0; Lab := 0; End;
    If (Lab = 0) And IncludeLine(L, I, Ln, FileNo) Then Exit;
    SbStart(Lab, Ln, (FileNo Shl 16) Or I);
    SbText(L, I, E, Ln, FileNo);
  End;
  If More Then SbAdd(1, Ln, 0);
End;

Procedure ReadSourceFile(Const Path : String; FileNo : LongInt);
Var B : TBuf; I, St, Ln, N : LongInt; L : String; Long : Boolean;
Begin
  BufInit(B);
  If Not LoadFile(Path, B) Then
  Begin
    ErrorNoPos('impossible de lire le fichier ' + Path);
    Exit;
  End;
  N := BufLines(B);
  SrcLines[FileNo] := N;
  PrgFile(FileNo, SrcCnt, N, FileBase(Path));
  Col72Warned := False;
  SbFlush;
  I := 0; Ln := 1;
  While I < B.Len Do
  Begin
    St := I;
    While (I < B.Len) And (B.P^[I] <> 10) Do Inc(I);
    L := ''; Long := False;
    While (St < I) And (B.P^[I - 1] = 13) Do Dec(I);
    If I - St > 255 Then Begin Long := True; END;
    While (St < I) And (Length(L) < 255) Do
    Begin
      L := L + Chr(B.P^[St]);
      Inc(St);
    End;
    If Long Then ErrorAt(Ln, (FileNo Shl 16) Or 1, 'ligne trop longue (255 caract' + #138 + 'res au plus)');
    { avancer jusqu'a la fin de la ligne }
    While (I < B.Len) And (B.P^[I] <> 10) Do Inc(I);
    If FreeForm Then FreeLine(L, Ln, FileNo) Else FixedLine(L, Ln, FileNo);
    Inc(I);
    Inc(Ln);
    If (Ln And 255) = 0 Then PrgLine(Ln);
  End;
  SbFlush;
  If SbOpen Then SbFlush;
  PrgLine(N);
  BufFree(B);
End;
{ ==================================================================== }
{ Partie 14 - Fortran 77 : types, symboles, unites, classement          }
{ ==================================================================== }
{ Types : INTEGER (1, 2 ou 4 octets), REAL (4), DOUBLE PRECISION (8),   }
{ COMPLEX (8), DOUBLE COMPLEX (16), LOGICAL (1, 2 ou 4), CHARACTER*n.  }
{ Toutes les variables sont statiques (zone a zero, ou donnees si DATA }
{ les initialise) ; un argument muet est une case qui recoit l'adresse }
{ de l'argument effectif (et sa longueur pour CHARACTER*(*)).           }
{ ==================================================================== }

Const
  TY_NONE = 0; TY_INT = 1; TY_REAL = 2; TY_DBL = 3; TY_CPLX = 4; TY_DCPLX = 5;
  TY_LOG = 6; TY_CHAR = 7;

  { sortes d'instructions }
  FS_UNKNOWN = 0; FS_ASSIGN = 1; FS_PROGRAM = 2; FS_SUBROUTINE = 3; FS_FUNCTION = 4;
  FS_BLOCKDATA = 5; FS_END = 6; FS_ENTRY = 7; FS_IMPLICIT = 8; FS_PARAMETER = 9;
  FS_DIMENSION = 10; FS_COMMON = 11; FS_EQUIV = 12; FS_EXTERNAL = 13; FS_INTRINSIC = 14;
  FS_SAVE = 15; FS_DATA = 16; FS_TYPE = 17; FS_FORMAT = 18; FS_GOTO = 19; FS_IF = 20;
  FS_ELSEIF = 21; FS_ELSE = 22; FS_ENDIF = 23; FS_DO = 24; FS_DOWHILE = 25; FS_ENDDO = 26;
  FS_CONTINUE = 27; FS_STOP = 28; FS_PAUSE = 29; FS_RETURN = 30; FS_CALL = 31;
  FS_ASSIGNLAB = 32; FS_READ = 33; FS_WRITE = 34; FS_PRINT = 35; FS_OPEN = 36;
  FS_CLOSE = 37; FS_INQUIRE = 38; FS_REWIND = 39; FS_BACKSPACE = 40; FS_ENDFILE = 41;
  FS_EXIT = 42; FS_CYCLE = 43; FS_STFN = 44; FS_INCLUDE = 45; FS_IMPLNONE = 46;

  { sortes de symboles }
  SY_VAR = 1; SY_PARAM = 2; SY_PROC = 3; SY_STFN = 4; SY_INTR = 5;

  { zones }
  AR_NONE = 0; AR_BSS = 1; AR_DATA = 2; AR_DUMMY = 3;

  { unites }
  UK_MAIN = 1; UK_SUB = 2; UK_FUNC = 3; UK_BLOCK = 4;

  { procedures globales }
  PK_SUB = 1; PK_FUNC = 2; PK_MAIN = 3; PK_BLOCK = 4; PK_LIB = 5; PK_UNKNOWN = 6;

  MAXDIM = 7;

Type
  TSym = Record
    Name : String[31];
    UnitNo, HNext : LongInt;
    Kind : LongInt;
    Typ, Size, CLen : LongInt;      { CLen : longueur CHARACTER, -1 = (*) }
    TypeSet : Boolean;
    NDim : LongInt;
    DLo, DHi : Array[1..MAXDIM] Of LongInt;
    DLoX, DHiX : Array[1..MAXDIM] Of LongInt;   { expressions differees (0 : constante) }
    AssumedSz, Adjustable : Boolean;
    DimSlot : LongInt;
    IsDummy, IsExt, IsIntr, IsFRes, InCommon, DataInit, Saved, Used, Declared : Boolean;
    ComBlk, ComOfs : LongInt;
    EqRoot, EqOfs : LongInt;
    Area, AOfs : LongInt;
    AddrSlot, LenSlot : LongInt;
    NameData : LongInt;
    CI : LongInt; CR, CIm : Double; CSOfs, CSLen : LongInt;
    SFStmt, SFFrom, SFTo, SFNArg, SFArg0 : LongInt;
    ProcNo : LongInt;
    CallUse : LongInt;               { procedure muette : 1 CALL, 2 fonction }
    DeclLn, DeclCl : LongInt;
  End;
  PSym = ^TSym;
  TSymArr = Array[0..$FFFFF] Of PSym;
  PSymArr = ^TSymArr;

  TUnitF = Record
    Kind : LongInt;
    Name : String[31];
    FirstSt, LastSt, FirstExec : LongInt;
    FileNo, Ln, Cl : LongInt;
    ImTyp, ImSize, ImCLen : Array[0..25] Of LongInt;
    ImpNone : Boolean;
    FuncTyp, FuncSize, FuncCLen : LongInt;
    FuncTypeSet : Boolean;
    ResSym : LongInt;
    Body : LongInt;
    AltSlot, MarkSlot, ResOfs : LongInt;
    UsesTmp, HasAlt, Hidden : Boolean;
    LabFirst, LabCnt : LongInt;
    ProcFirst : LongInt;
    Done : Boolean;
  End;
  PUnitF = ^TUnitF;
  TUnitFArr = Array[0..$FFFF] Of PUnitF;
  PUnitFArr = ^TUnitFArr;

  TProc = Record
    Name : String[31];
    Kind : LongInt;
    UnitNo, EntryNo : LongInt;
    Typ, Size, CLen : LongInt;
    NArg, NStar, ArgFirst, ArgCnt : LongInt;   { muets : IntL^[ArgFirst..], 0 = * }
    Wrap : LongInt;
    Defined, Referenced, Searched : Boolean;
    RefLn, RefCl, RefArgs : LongInt;
    DefLn, DefCl : LongInt;
    LibName : String[15];
    LibArgs : LongInt;
    Hidden : Boolean;
    StartLab : LongInt;
  End;
  PProc = ^TProc;
  TProcArr = Array[0..$FFFF] Of PProc;
  PProcArr = ^TProcArr;

  TLabelF = Record
    Num, St, IRLab : LongInt;
    IsFmt, Assigned, Used, IsTarget : Boolean;
    FmtOfs, FmtLen : LongInt;
    DoTerm : LongInt;
  End;
  TLabelFArr = Array[0..$FFFFF] Of TLabelF;
  PLabelFArr = ^TLabelFArr;

  TComBlk = Record
    Name : String[31];
    Size : LongInt;
    HasData : Boolean;
    Area, Base : LongInt;
    Ln, Cl : LongInt;
  End;
  PComBlk = ^TComBlk;
  TComArr = Array[0..$FFFF] Of PComBlk;
  PComArr = ^TComArr;

Var
  Sym : PSymArr;
  SymCnt, SymCap : LongInt;
  SymHash : Array[0..4095] Of LongInt;
  UF : PUnitFArr;
  UFCnt, UFCap : LongInt;
  Prc : PProcArr;
  PrcCnt, PrcCap : LongInt;
  LabF : PLabelFArr;
  LabFCnt, LabFCap : LongInt;
  Com : PComArr;
  ComCnt, ComCap : LongInt;
  IntL : PLongArr;
  IntLCnt, IntLCap : LongInt;
  DefSt, DefFrom, DefTo : PLongArr;      { expressions differees }
  DefCnt, DefCap1, DefCap2, DefCap3 : LongInt;
  CU : LongInt;                          { unite en cours }
  F77Scope : PScope;                     { portee du module F77RT }
  MainProc : LongInt;

Procedure IntAdd(V : LongInt);
Begin
  If IntLCnt >= IntLCap Then Grow(Pointer(IntL), IntLCap, IntLCnt + 1, 4);
  IntL^[IntLCnt] := V;
  Inc(IntLCnt);
End;

Function DefAdd(St, Fr, T : LongInt) : LongInt;
Begin
  Inc(DefCnt);
  If DefCnt >= DefCap1 Then Grow(Pointer(DefSt), DefCap1, DefCnt + 1, 4);
  If DefCnt >= DefCap2 Then Grow(Pointer(DefFrom), DefCap2, DefCnt + 1, 4);
  If DefCnt >= DefCap3 Then Grow(Pointer(DefTo), DefCap3, DefCnt + 1, 4);
  DefSt^[DefCnt] := St; DefFrom^[DefCnt] := Fr; DefTo^[DefCnt] := T;
  DefAdd := DefCnt;
End;

Function TyName(T, Sz : LongInt) : String;
Begin
  Case T Of
    TY_INT : If Sz = 4 Then TyName := 'INTEGER' Else TyName := 'INTEGER*' + IStr(Sz);
    TY_REAL : TyName := 'REAL';
    TY_DBL : TyName := 'DOUBLE PRECISION';
    TY_CPLX : TyName := 'COMPLEX';
    TY_DCPLX : TyName := 'DOUBLE COMPLEX';
    TY_LOG : TyName := 'LOGICAL';
    TY_CHAR : TyName := 'CHARACTER';
  Else
    TyName := '(sans type)';
  End;
End;

Function TySize(T : LongInt) : LongInt;
Begin
  Case T Of
    TY_INT, TY_REAL, TY_LOG : TySize := 4;
    TY_DBL, TY_CPLX : TySize := 8;
    TY_DCPLX : TySize := 16;
  Else
    TySize := 1;
  End;
End;

Function IsNumTy(T : LongInt) : Boolean;
Begin
  IsNumTy := (T >= TY_INT) And (T <= TY_DCPLX);
End;

Function IsCplxTy(T : LongInt) : Boolean;
Begin
  IsCplxTy := (T = TY_CPLX) Or (T = TY_DCPLX);
End;

Function IsRealTy(T : LongInt) : Boolean;
Begin
  IsRealTy := (T = TY_REAL) Or (T = TY_DBL);
End;

{ ---------------- unites ---------------- }

Function NewUnitF(Kind : LongInt; Const Nm : String; St : LongInt) : LongInt;
Var U : PUnitF; I : LongInt;
Begin
  If UFCnt >= UFCap Then Grow(Pointer(UF), UFCap, UFCnt + 1, SizeOf(PUnitF));
  New(U);
  FillChar(U^, SizeOf(TUnitF), 0);
  U^.Kind := Kind;
  U^.Name := Nm;
  U^.FirstSt := St;
  U^.LastSt := St;
  U^.FirstExec := -1;
  U^.FileNo := (Stm^[St].Cl Shr 16) And $FF;
  U^.Ln := Stm^[St].Ln; U^.Cl := Stm^[St].Cl;
  For I := 0 To 25 Do
  Begin
    If (I >= 8) And (I <= 13) Then U^.ImTyp[I] := TY_INT Else U^.ImTyp[I] := TY_REAL;
    U^.ImSize[I] := 4;
    U^.ImCLen[I] := 1;
  End;
  U^.LabFirst := LabFCnt;
  U^.ResSym := -1;
  U^.ProcFirst := -1;
  UF^[UFCnt] := U;
  NewUnitF := UFCnt;
  Inc(UFCnt);
End;

{ ---------------- symboles ---------------- }

Function SymHashOf(Const S : String; U : LongInt) : LongInt;
Var H, I : LongInt;
Begin
  H := U * 31;
  For I := 1 To Length(S) Do H := (H * 33 + Ord(S[I])) And $FFFFFF;
  SymHashOf := H And 4095;
End;

Function FindSym(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  K := SymHash[SymHashOf(Nm, CU)];
  While K >= 0 Do
  Begin
    If (Sym^[K]^.UnitNo = CU) And (Sym^[K]^.Name = Nm) Then Begin FindSym := K; Exit; End;
    K := Sym^[K]^.HNext;
  End;
  FindSym := -1;
End;

Procedure ImplicitOf(Const Nm : String; Var T, Sz, CL : LongInt);
Var C : LongInt;
Begin
  C := Ord(Nm[1]) - Ord('A');
  If (C < 0) Or (C > 25) Then C := 0;
  T := UF^[CU]^.ImTyp[C];
  Sz := UF^[CU]^.ImSize[C];
  CL := UF^[CU]^.ImCLen[C];
  If UF^[CU]^.ImpNone Then T := TY_NONE;
End;

Function AddSym(Const Nm : String; Ln, Cl : LongInt) : LongInt;
Var P : PSym; H, I : LongInt;
Begin
  If SymCnt >= SymCap Then Grow(Pointer(Sym), SymCap, SymCnt + 1, SizeOf(PSym));
  New(P);
  FillChar(P^, SizeOf(TSym), 0);
  P^.Name := Nm;
  P^.UnitNo := CU;
  P^.Kind := SY_VAR;
  P^.EqRoot := -1;
  P^.NameData := -1;
  P^.ProcNo := -1;
  P^.DeclLn := Ln; P^.DeclCl := Cl;
  For I := 1 To MAXDIM Do Begin P^.DLo[I] := 1; P^.DHi[I] := 1; End;
  ImplicitOf(Nm, P^.Typ, P^.Size, P^.CLen);
  H := SymHashOf(Nm, CU);
  P^.HNext := SymHash[H];
  SymHash[H] := SymCnt;
  Sym^[SymCnt] := P;
  AddSym := SymCnt;
  Inc(SymCnt);
End;

{ symbole d'un nom (cree s'il n'existe pas) }
Function GetSym(Const Nm : String; Ln, Cl : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := FindSym(Nm);
  If K < 0 Then K := AddSym(Nm, Ln, Cl);
  GetSym := K;
End;

{ type implicite applique tant qu'aucun type n'est declare }
Procedure FixType(K : LongInt);
Var P : PSym;
Begin
  P := Sym^[K];
  If P^.TypeSet Then Exit;
  If P^.Kind = SY_PARAM Then Exit;
  ImplicitOf(P^.Name, P^.Typ, P^.Size, P^.CLen);
  If P^.Typ = TY_CHAR Then P^.Size := P^.CLen;
End;

Function ElemSize(K : LongInt) : LongInt;
Var P : PSym;
Begin
  P := Sym^[K];
  If P^.Typ = TY_CHAR Then
  Begin
    If P^.CLen < 0 Then ElemSize := 0 Else ElemSize := P^.CLen;
  End
  Else ElemSize := P^.Size;
End;

{ nombre d'elements (constantes seulement ; -1 sinon) }
Function ElemCount(K : LongInt) : LongInt;
Var P : PSym; I, N : LongInt;
Begin
  P := Sym^[K];
  N := 1;
  If P^.Adjustable Or P^.AssumedSz Then Begin ElemCount := -1; Exit; End;
  For I := 1 To P^.NDim Do N := N * (P^.DHi[I] - P^.DLo[I] + 1);
  ElemCount := N;
End;

Function SymBytes(K : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := ElemCount(K);
  If N < 0 Then SymBytes := 0 Else SymBytes := N * ElemSize(K);
End;

{ ---------------- procedures globales ---------------- }

Function FindProc(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To PrcCnt - 1 Do
    If Prc^[I]^.Name = Nm Then Begin FindProc := I; Exit; End;
  FindProc := -1;
End;

Function AddProc(Const Nm : String) : LongInt;
Var P : PProc;
Begin
  If PrcCnt >= PrcCap Then Grow(Pointer(Prc), PrcCap, PrcCnt + 1, SizeOf(PProc));
  New(P);
  FillChar(P^, SizeOf(TProc), 0);
  P^.Name := Nm;
  P^.Kind := PK_UNKNOWN;
  P^.UnitNo := -1;
  P^.EntryNo := -1;
  P^.NArg := -1;
  P^.RefArgs := -1;
  Prc^[PrcCnt] := P;
  AddProc := PrcCnt;
  Inc(PrcCnt);
End;

Function GetProc(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  K := FindProc(Nm);
  If K < 0 Then K := AddProc(Nm);
  GetProc := K;
End;

{ ---------------- bibliotheque Fortran (F77RT) ---------------- }

{ sous-programmes et fonctions de la bibliotheque : nom M2, sorte, type,
  nombre d'arguments }
Function LibInfo(Const Nm : String; Var M2 : String; Var Kind, Typ, NA : LongInt) : Boolean;
Begin
  LibInfo := True;
  Kind := PK_SUB; Typ := TY_NONE; NA := 1;
  If Nm = 'GETARG' Then Begin M2 := 'FGETARG'; NA := 2; End
  Else If Nm = 'IARGC' Then Begin M2 := 'FIARGC'; Kind := PK_FUNC; Typ := TY_INT; NA := 0; End
  Else If Nm = 'DATE' Then M2 := 'FDATE'
  Else If Nm = 'TIME' Then M2 := 'FTIME'
  Else If Nm = 'IDATE' Then M2 := 'FIDATE'
  Else If Nm = 'ITIME' Then M2 := 'FITIME'
  Else If Nm = 'SECNDS' Then Begin M2 := 'FSECNDS'; Kind := PK_FUNC; Typ := TY_REAL; End
  Else If Nm = 'CPU_TIME' Then M2 := 'FCPUTIME'
  Else If Nm = 'SRAND' Then M2 := 'FSRAND'
  Else If Nm = 'RAND' Then Begin M2 := 'FRAND'; Kind := PK_FUNC; Typ := TY_REAL; NA := 1; End
  Else If Nm = 'IRAND' Then Begin M2 := 'FIRAND'; Kind := PK_FUNC; Typ := TY_INT; NA := 1; End
  Else If Nm = 'EXIT' Then M2 := 'FEXIT'
  Else If Nm = 'FLUSH' Then M2 := 'FFLUSH'
  Else If Nm = 'SLEEP' Then M2 := 'FSLEEP'
  Else If Nm = 'GETENV' Then Begin M2 := 'FGETENV'; NA := 2; End
  Else LibInfo := False;
End;

{ ---------------- etiquettes ---------------- }

Function FindLab(Num : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := UF^[CU]^.LabFirst To UF^[CU]^.LabFirst + UF^[CU]^.LabCnt - 1 Do
    If LabF^[I].Num = Num Then Begin FindLab := I; Exit; End;
  FindLab := -1;
End;

Function AddLab(Num, St : LongInt) : LongInt;
Begin
  If LabFCnt >= LabFCap Then Grow(Pointer(LabF), LabFCap, LabFCnt + 1, SizeOf(TLabelF));
  FillChar(LabF^[LabFCnt], SizeOf(TLabelF), 0);
  LabF^[LabFCnt].Num := Num;
  LabF^[LabFCnt].St := St;
  LabF^[LabFCnt].FmtOfs := -1;
  AddLab := LabFCnt;
  Inc(LabFCnt);
  Inc(UF^[CU]^.LabCnt);
End;

{ ---------------- blocs COMMON ---------------- }

Function GetCom(Const Nm : String; Ln, Cl : LongInt) : LongInt;
Var I : LongInt; P : PComBlk;
Begin
  For I := 0 To ComCnt - 1 Do
    If Com^[I]^.Name = Nm Then Begin GetCom := I; Exit; End;
  If ComCnt >= ComCap Then Grow(Pointer(Com), ComCap, ComCnt + 1, SizeOf(PComBlk));
  New(P);
  FillChar(P^, SizeOf(TComBlk), 0);
  P^.Name := Nm;
  P^.Ln := Ln; P^.Cl := Cl;
  Com^[ComCnt] := P;
  GetCom := ComCnt;
  Inc(ComCnt);
End;

{ ---------------- texte d'une instruction ---------------- }

Var
  XS, XLim : LongInt;       { debut et fin (absolus) du texte analyse }
  CurSt : LongInt;          { instruction en cours }

Function TC(I : LongInt) : LongInt;
Begin
  If (I < XLim) And (I >= 0) Then TC := StTxt.P^[I] Else TC := 0;
End;

{ position (ligne, colonne) d'un caractere du texte condense }
Procedure TxtPos(I : LongInt; Var Ln, Cl : LongInt);
Begin
  If (I >= StTxt.Len) Then I := StTxt.Len - 1;
  If I < 0 Then Begin Ln := 0; Cl := 0; Exit; End;
  Ln := StPLn^[I];
  Cl := StPCl^[I];
End;

Procedure ErrAtTxt(I : LongInt; Const Msg : String);
Var Ln, Cl : LongInt;
Begin
  If (CurSt >= 0) And ((I < Stm^[CurSt].Ofs) Or (I >= Stm^[CurSt].Ofs + Stm^[CurSt].Len)) Then
    I := Stm^[CurSt].Ofs + Stm^[CurSt].Len - 1;
  TxtPos(I, Ln, Cl);
  ErrorAt(Ln, Cl, Msg);
End;

Procedure WarnAtTxt(I : LongInt; Const Msg : String);
Var Ln, Cl : LongInt;
Begin
  TxtPos(I, Ln, Cl);
  WarnAt(Ln, Cl, Msg);
End;

Procedure ErrSt(Const Msg : String);
Begin
  ErrorAt(Stm^[CurSt].Ln, Stm^[CurSt].Cl, Msg);
End;

{ fin de la parenthese ouverte en I (indice du ')' ou -1) }
Function MatchPar(I, Lim : LongInt) : LongInt;
Var D, C, Q : LongInt;
Begin
  D := 0;
  MatchPar := -1;
  While I < Lim Do
  Begin
    C := StTxt.P^[I];
    If (C = Ord('''')) Or (C = Ord('"')) Then
    Begin
      Q := C;
      Inc(I);
      While (I < Lim) And (StTxt.P^[I] <> Q) Do Inc(I);
    End
    Else If C = Ord('(') Then Inc(D)
    Else If C = Ord(')') Then
    Begin
      Dec(D);
      If D = 0 Then Begin MatchPar := I; Exit; End;
    End;
    Inc(I);
  End;
End;

{ premier caractere Ch au niveau 0 (hors chaines et parentheses) }
Function TopFind(I, Lim, Ch : LongInt) : LongInt;
Var D, C, Q : LongInt;
Begin
  D := 0;
  TopFind := -1;
  While I < Lim Do
  Begin
    C := StTxt.P^[I];
    If (C = Ord('''')) Or (C = Ord('"')) Then
    Begin
      Q := C;
      Inc(I);
      While (I < Lim) And (StTxt.P^[I] <> Q) Do Inc(I);
    End
    Else If C = Ord('(') Then Inc(D)
    Else If C = Ord(')') Then Dec(D)
    Else If (C = Ch) And (D = 0) Then
    Begin
      If (Ch <> Ord('=')) Or Not (
         ((I + 1 < Lim) And (StTxt.P^[I + 1] = Ord('='))) Or
         ((I > 0) And (StTxt.P^[I - 1] In [Ord('='), Ord('<'), Ord('>'), Ord('/')]))) Then
      Begin
        TopFind := I;
        Exit;
      End;
    End;
    Inc(I);
  End;
End;

Function TxtIs(I, Lim : LongInt; Const S : String) : Boolean;
Var K : LongInt;
Begin
  TxtIs := False;
  If Lim - I < Length(S) Then Exit;
  For K := 1 To Length(S) Do
    If StTxt.P^[I + K - 1] <> Ord(S[K]) Then Exit;
  TxtIs := True;
End;

Function TxtEq(I, Lim : LongInt; Const S : String) : Boolean;
Begin
  TxtEq := (Lim - I = Length(S)) And TxtIs(I, Lim, S);
End;

Function TypeKwLen(I, Lim : LongInt) : LongInt;
Begin
  TypeKwLen := 0;
  If TxtIs(I, Lim, 'INTEGER') Then TypeKwLen := 7
  Else If TxtIs(I, Lim, 'REAL') Then TypeKwLen := 4
  Else If TxtIs(I, Lim, 'DOUBLEPRECISION') Then TypeKwLen := 15
  Else If TxtIs(I, Lim, 'DOUBLECOMPLEX') Then TypeKwLen := 13
  Else If TxtIs(I, Lim, 'COMPLEX') Then TypeKwLen := 7
  Else If TxtIs(I, Lim, 'LOGICAL') Then TypeKwLen := 7
  Else If TxtIs(I, Lim, 'CHARACTER') Then TypeKwLen := 9
  Else If TxtIs(I, Lim, 'BYTE') Then TypeKwLen := 4;
End;

{ classement d'une instruction (texte condense I..Lim) }
Procedure Classify(I, Lim : LongInt; Var Kind, KwLen : LongInt);
Var E, P, K : LongInt;
Begin
  Kind := FS_UNKNOWN; KwLen := 0;
  If I >= Lim Then Exit;
  { IF ( ... ) : logique, arithmetique ou bloc }
  If TxtIs(I, Lim, 'IF(') Then
  Begin
    P := MatchPar(I + 2, Lim);
    If (P > 0) And (P + 1 < Lim) And (StTxt.P^[P + 1] = Ord('=')) Then
    Begin
      Kind := FS_ASSIGN; Exit;
    End;
    Kind := FS_IF; KwLen := 2;
    Exit;
  End;
  If TxtIs(I, Lim, 'ELSEIF(') Then
  Begin
    P := MatchPar(I + 6, Lim);
    If Not ((P > 0) And (P + 1 < Lim) And (StTxt.P^[P + 1] = Ord('='))) Then
    Begin
      Kind := FS_ELSEIF; KwLen := 6; Exit;
    End;
  End;
  E := TopFind(I, Lim, Ord('='));
  If E > 0 Then
  Begin
    If TxtIs(I, Lim, 'DO') And (TopFind(E, Lim, Ord(',')) > 0) Then
    Begin
      { DO [etiq [,]] var = e1, e2 [, e3] : un nom apres DO et les chiffres }
      K := I + 2;
      While (K < E) And IsDig(StTxt.P^[K]) Do Inc(K);
      If (K < E) And (StTxt.P^[K] = Ord(',')) Then Inc(K);
      If (K < E) And IsAlpha(StTxt.P^[K]) Then
      Begin
        Kind := FS_DO; KwLen := 2; Exit;
      End;
    End;
    If (TypeKwLen(I, Lim) > 0) And (TopFind(I, E, Ord(':')) > 0) Then
    Begin
      Kind := FS_TYPE; Exit;
    End;
    If TxtIs(I, Lim, 'PARAMETER') And Not TxtIs(I, Lim, 'PARAMETER(') Then
    Begin
      { PARAMETER sans parentheses (forme ancienne) }
      Kind := FS_PARAMETER; KwLen := 9; Exit;
    End;
    Kind := FS_ASSIGN;
    Exit;
  End;
  If TxtEq(I, Lim, 'ENDIF') Then Begin Kind := FS_ENDIF; KwLen := 5; Exit; End;
  If TxtEq(I, Lim, 'ENDDO') Then Begin Kind := FS_ENDDO; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'ENDFILE') Then Begin Kind := FS_ENDFILE; KwLen := 7; Exit; End;
  If TxtEq(I, Lim, 'END') Or TxtIs(I, Lim, 'ENDPROGRAM') Or TxtIs(I, Lim, 'ENDSUBROUTINE') Or
     TxtIs(I, Lim, 'ENDFUNCTION') Or TxtIs(I, Lim, 'ENDBLOCKDATA') Then Begin Kind := FS_END; KwLen := 3; Exit; End;
  If TxtEq(I, Lim, 'ELSE') Then Begin Kind := FS_ELSE; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'ENTRY') Then Begin Kind := FS_ENTRY; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'EQUIVALENCE') Then Begin Kind := FS_EQUIV; KwLen := 11; Exit; End;
  If TxtIs(I, Lim, 'EXTERNAL') Then Begin Kind := FS_EXTERNAL; KwLen := 8; Exit; End;
  If TxtEq(I, Lim, 'EXIT') Then Begin Kind := FS_EXIT; KwLen := 4; Exit; End;
  If TxtEq(I, Lim, 'IMPLICITNONE') Then Begin Kind := FS_IMPLNONE; KwLen := 12; Exit; End;
  If TxtIs(I, Lim, 'IMPLICIT') Then Begin Kind := FS_IMPLICIT; KwLen := 8; Exit; End;
  If TxtIs(I, Lim, 'INTRINSIC') Then Begin Kind := FS_INTRINSIC; KwLen := 9; Exit; End;
  If TxtIs(I, Lim, 'INQUIRE(') Then Begin Kind := FS_INQUIRE; KwLen := 7; Exit; End;
  If TxtIs(I, Lim, 'INCLUDE''') Or TxtIs(I, Lim, 'INCLUDE"') Then Begin Kind := FS_INCLUDE; KwLen := 7; Exit; End;
  If TypeKwLen(I, Lim) > 0 Then Begin Kind := FS_TYPE; Exit; End;
  If TxtIs(I, Lim, 'PARAMETER(') Then Begin Kind := FS_PARAMETER; KwLen := 9; Exit; End;
  If TxtIs(I, Lim, 'PROGRAM') Then Begin Kind := FS_PROGRAM; KwLen := 7; Exit; End;
  If TxtIs(I, Lim, 'PRINT') Then Begin Kind := FS_PRINT; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'PAUSE') Then Begin Kind := FS_PAUSE; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'DIMENSION') Then Begin Kind := FS_DIMENSION; KwLen := 9; Exit; End;
  If TxtIs(I, Lim, 'DATA') Then Begin Kind := FS_DATA; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'DOWHILE(') Then Begin Kind := FS_DOWHILE; KwLen := 7; Exit; End;
  If TxtIs(I, Lim, 'DO') Then
  Begin
    K := I + 2;
    While (K < Lim) And IsDig(StTxt.P^[K]) Do Inc(K);
    If (K < Lim) And (StTxt.P^[K] = Ord(',')) Then Inc(K);
    If K = Lim Then Begin Kind := FS_DO; KwLen := 2; Exit; End;
    If TxtIs(K, Lim, 'WHILE(') Then Begin Kind := FS_DOWHILE; KwLen := 2; Exit; End;
  End;
  If TxtIs(I, Lim, 'COMMON') Then Begin Kind := FS_COMMON; KwLen := 6; Exit; End;
  If TxtEq(I, Lim, 'CONTINUE') Then Begin Kind := FS_CONTINUE; KwLen := 8; Exit; End;
  If TxtIs(I, Lim, 'CALL') Then Begin Kind := FS_CALL; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'CLOSE(') Then Begin Kind := FS_CLOSE; KwLen := 5; Exit; End;
  If TxtEq(I, Lim, 'CYCLE') Then Begin Kind := FS_CYCLE; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'SUBROUTINE') Then Begin Kind := FS_SUBROUTINE; KwLen := 10; Exit; End;
  If TxtIs(I, Lim, 'SAVE') Then Begin Kind := FS_SAVE; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'STOP') Then Begin Kind := FS_STOP; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'GOTO') Then Begin Kind := FS_GOTO; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'FUNCTION') Then Begin Kind := FS_FUNCTION; KwLen := 8; Exit; End;
  If TxtIs(I, Lim, 'FORMAT(') Then Begin Kind := FS_FORMAT; KwLen := 6; Exit; End;
  If TxtIs(I, Lim, 'BLOCKDATA') Then Begin Kind := FS_BLOCKDATA; KwLen := 9; Exit; End;
  If TxtIs(I, Lim, 'BACKSPACE') Then Begin Kind := FS_BACKSPACE; KwLen := 9; Exit; End;
  If TxtIs(I, Lim, 'RETURN') Then Begin Kind := FS_RETURN; KwLen := 6; Exit; End;
  If TxtIs(I, Lim, 'REWIND') Then Begin Kind := FS_REWIND; KwLen := 6; Exit; End;
  If TxtIs(I, Lim, 'READ') Then Begin Kind := FS_READ; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'WRITE(') Then Begin Kind := FS_WRITE; KwLen := 5; Exit; End;
  If TxtIs(I, Lim, 'OPEN(') Then Begin Kind := FS_OPEN; KwLen := 4; Exit; End;
  If TxtIs(I, Lim, 'ASSIGN') Then Begin Kind := FS_ASSIGNLAB; KwLen := 6; Exit; End;
End;

{ ==================================================================== }
{ Analyse lexicale des expressions (texte condense)                    }
{ ==================================================================== }

Const
  XT_EOF = 0; XT_ID = 1; XT_INT = 2; XT_REAL = 3; XT_DBL = 4; XT_STR = 5; XT_LOG = 6;
  XT_PLUS = 7; XT_MINUS = 8; XT_STAR = 9; XT_SLASH = 10; XT_POW = 11; XT_CAT = 12;
  XT_LPAR = 13; XT_RPAR = 14; XT_COMMA = 15; XT_COLON = 16; XT_EQ = 17; XT_REL = 18;
  XT_AND = 19; XT_OR = 20; XT_NOT = 21; XT_EQV = 22; XT_NEQV = 23; XT_BAD = 24;

Var
  XP : LongInt;              { position de lecture (absolue) }
  XTok, XSub : LongInt;
  XName : String;
  XInt : LongInt;
  XReal : Double;
  XSOfs, XSLen : LongInt;
  XTPos : LongInt;           { debut du jeton }
  XErrFlag : Boolean;        { une erreur a deja ete signalee dans l'instruction }

Procedure XErr(Const Msg : String);
Begin
  If XErrFlag Then Exit;
  XErrFlag := True;
  ErrAtTxt(XTPos, Msg);
End;

{ operateur entre points (sans les points) : code ou 0 }
Function DotOp(Const S : String; Var Sub : LongInt) : LongInt;
Begin
  DotOp := 0; Sub := 0;
  If S = 'EQ' Then Begin DotOp := XT_REL; Sub := CC_EQ; End
  Else If S = 'NE' Then Begin DotOp := XT_REL; Sub := CC_NE; End
  Else If S = 'LT' Then Begin DotOp := XT_REL; Sub := CC_LT; End
  Else If S = 'LE' Then Begin DotOp := XT_REL; Sub := CC_LE; End
  Else If S = 'GT' Then Begin DotOp := XT_REL; Sub := CC_GT; End
  Else If S = 'GE' Then Begin DotOp := XT_REL; Sub := CC_GE; End
  Else If S = 'AND' Then DotOp := XT_AND
  Else If S = 'OR' Then DotOp := XT_OR
  Else If S = 'NOT' Then DotOp := XT_NOT
  Else If S = 'EQV' Then DotOp := XT_EQV
  Else If (S = 'NEQV') Or (S = 'XOR') Then DotOp := XT_NEQV
  Else If S = 'TRUE' Then Begin DotOp := XT_LOG; Sub := 1; End
  Else If S = 'FALSE' Then Begin DotOp := XT_LOG; Sub := 0; End;
End;

{ un operateur .XX. commence-t-il en I ? }
Function DotOpAt(I : LongInt) : Boolean;
Var S : String; Sub : LongInt;
Begin
  DotOpAt := False;
  If TC(I) <> Ord('.') Then Exit;
  Inc(I);
  S := '';
  While (TC(I) >= Ord('A')) And (TC(I) <= Ord('Z')) And (Length(S) < 8) Do Begin S := S + Chr(TC(I)); Inc(I); End;
  If TC(I) <> Ord('.') Then Exit;
  DotOpAt := DotOp(S, Sub) <> 0;
End;

{ B'...' O'...' Z'...' : XP sur le guillemet ; faux si ce n'en est pas une }
Function BozConst(Base : LongInt) : Boolean;
Var P, Q, C, D, N : LongInt; V : Int64;
Begin
  BozConst := False;
  P := XP;
  Q := TC(P);
  Inc(P);
  V := 0; N := 0;
  While (P < XLim) And (TC(P) <> Q) Do
  Begin
    C := TC(P);
    If (C >= 97) And (C <= 122) Then C := C - 32;
    If (C >= 48) And (C <= 57) Then D := C - 48
    Else If (C >= 65) And (C <= 70) Then D := C - 55
    Else Exit;
    If D >= Base Then Exit;
    V := V * Base + D;
    If V > 4294967295 Then Exit;
    Inc(N);
    Inc(P);
  End;
  If (P >= XLim) Or (N = 0) Then Exit;
  XP := P + 1;
  If V > 2147483647 Then V := V - 4294967296;
  XInt := LongInt(V);
  XTok := XT_INT;
  BozConst := True;
End;

Procedure NextX;
Var C, Q, I : LongInt; S : String; IsR, IsD, Ovf : Boolean; V : Int64;
Begin
  XTPos := XP;
  XSub := 0;
  If XP >= XLim Then Begin XTok := XT_EOF; Exit; End;
  C := TC(XP);
  If IsAlpha(C) And (C <> Ord('_')) And (C <> Ord('$')) Then
  Begin
    S := '';
    While IsAlpha(TC(XP)) Or IsDig(TC(XP)) Do
    Begin
      If Length(S) < 31 Then S := S + Chr(TC(XP));
      Inc(XP);
    End;
    XName := S;
    XTok := XT_ID;
    { constantes B'...', O'...', Z'...' (et X'...') : extension }
    If (Length(S) = 1) And ((TC(XP) = Ord('''')) Or (TC(XP) = Ord('"'))) And
       ((S = 'B') Or (S = 'O') Or (S = 'Z') Or (S = 'X')) Then
    Begin
      If S = 'B' Then I := 2 Else If S = 'O' Then I := 8 Else I := 16;
      If BozConst(I) Then Exit;
    End;
    Exit;
  End;
  If IsDig(C) Or ((C = Ord('.')) And IsDig(TC(XP + 1))) Then
  Begin
    S := ''; IsR := False; IsD := False;
    While IsDig(TC(XP)) Do Begin If Length(S) < 200 Then S := S + Chr(TC(XP)); Inc(XP); End;
    If (TC(XP) = Ord('.')) And Not DotOpAt(XP) Then
    Begin
      IsR := True;
      S := S + '.';
      Inc(XP);
      While IsDig(TC(XP)) Do Begin If Length(S) < 200 Then S := S + Chr(TC(XP)); Inc(XP); End;
    End;
    C := TC(XP);
    If ((C = Ord('E')) Or (C = Ord('D')) Or (C = Ord('Q'))) And
       (IsDig(TC(XP + 1)) Or (((TC(XP + 1) = Ord('+')) Or (TC(XP + 1) = Ord('-'))) And IsDig(TC(XP + 2)))) Then
    Begin
      IsR := True;
      If C <> Ord('E') Then IsD := True;
      S := S + 'E';
      Inc(XP);
      If (TC(XP) = Ord('+')) Or (TC(XP) = Ord('-')) Then Begin S := S + Chr(TC(XP)); Inc(XP); End;
      While IsDig(TC(XP)) Do Begin If Length(S) < 220 Then S := S + Chr(TC(XP)); Inc(XP); End;
    End;
    If Not IsR Then
    Begin
      V := 0; Ovf := False;
      For I := 1 To Length(S) Do
      Begin
        V := V * 10 + Ord(S[I]) - 48;
        If V > 2147483647 Then Ovf := True;
        If Ovf Then Break;
      End;
      If Ovf Then Begin XErr('constante enti' + #138 + 're trop grande : ' + S); V := 0; End;
      XInt := LongInt(V);
      XTok := XT_INT;
    End
    Else
    Begin
      If (S[1] = '.') Then S := '0' + S;
      If Not StrToDbl(S, XReal) Then
      Begin
        XErr('constante r' + #130 + 'elle trop grande : ' + S);
        XReal := 0.0;
      End;
      If IsD Then XTok := XT_DBL Else XTok := XT_REAL;
      If Not IsD And ((XReal > 3.4028235E38) Or (XReal < -3.4028235E38)) Then
        WarnAtTxt(XTPos, 'constante hors du domaine de REAL (D pour DOUBLE PRECISION) : ' + S);
    End;
    Exit;
  End;
  If (C = Ord('''')) Or (C = Ord('"')) Then
  Begin
    Q := C;
    Inc(XP);
    XSOfs := StrPool.Len;
    While True Do
    Begin
      If XP >= XLim Then Begin XErr('cha' + #140 + 'ne non termin' + #130 + 'e'); Break; End;
      C := TC(XP);
      Inc(XP);
      If C = Q Then
      Begin
        If TC(XP) = Q Then Begin BufB(StrPool, Q); Inc(XP); End
        Else Break;
      End
      Else BufB(StrPool, C);
    End;
    XSLen := StrPool.Len - XSOfs;
    XTok := XT_STR;
    { constante '1A'X (extension) }
    If (TC(XP) = Ord('X')) And Not IsAlpha(TC(XP + 1)) And Not IsDig(TC(XP + 1)) And (XSLen > 0) And (XSLen <= 8) Then
    Begin
      V := 0; Ovf := False;
      For I := 0 To XSLen - 1 Do
      Begin
        C := StrPool.P^[XSOfs + I];
        If (C >= 97) And (C <= 102) Then C := C - 32;
        If (C >= 48) And (C <= 57) Then V := V * 16 + C - 48
        Else If (C >= 65) And (C <= 70) Then V := V * 16 + C - 55
        Else Ovf := True;
      End;
      If Not Ovf Then
      Begin
        Inc(XP);
        If V > 2147483647 Then V := V - 4294967296;
        XInt := LongInt(V);
        XTok := XT_INT;
      End;
    End;
    Exit;
  End;
  Inc(XP);
  Case Chr(C) Of
    '+' : XTok := XT_PLUS;
    '-' : XTok := XT_MINUS;
    '*' : If TC(XP) = Ord('*') Then Begin Inc(XP); XTok := XT_POW; End Else XTok := XT_STAR;
    '/' : If TC(XP) = Ord('/') Then Begin Inc(XP); XTok := XT_CAT; End
          Else If TC(XP) = Ord('=') Then Begin Inc(XP); XTok := XT_REL; XSub := CC_NE; End
          Else XTok := XT_SLASH;
    '(' : XTok := XT_LPAR;
    ')' : XTok := XT_RPAR;
    ',' : XTok := XT_COMMA;
    ':' : XTok := XT_COLON;
    '=' : If TC(XP) = Ord('=') Then Begin Inc(XP); XTok := XT_REL; XSub := CC_EQ; End Else XTok := XT_EQ;
    '<' : If TC(XP) = Ord('=') Then Begin Inc(XP); XTok := XT_REL; XSub := CC_LE; End
          Else Begin XTok := XT_REL; XSub := CC_LT; End;
    '>' : If TC(XP) = Ord('=') Then Begin Inc(XP); XTok := XT_REL; XSub := CC_GE; End
          Else Begin XTok := XT_REL; XSub := CC_GT; End;
    '.' :
      Begin
        S := '';
        While (TC(XP) >= Ord('A')) And (TC(XP) <= Ord('Z')) And (Length(S) < 8) Do Begin S := S + Chr(TC(XP)); Inc(XP); End;
        If TC(XP) = Ord('.') Then Inc(XP);
        XTok := DotOp(S, XSub);
        If XTok = 0 Then
        Begin
          XTok := XT_BAD;
          XErr('op' + #130 + 'rateur inconnu : .' + S + '.');
        End;
      End;
  Else
    XTok := XT_BAD;
    XErr('caract' + #138 + 're inattendu : ' + Chr(C));
  End;
End;

Type
  TXState = Record
    P, Tok, Sub, Int, SOfs, SLen, TPos : LongInt;
    Name : String[31];
    Real : Double;
  End;

Procedure XSave(Var S : TXState);
Begin
  S.P := XP; S.Tok := XTok; S.Sub := XSub; S.Int := XInt; S.SOfs := XSOfs; S.SLen := XSLen;
  S.TPos := XTPos; S.Name := XName; S.Real := XReal;
End;

Procedure XRestore(Var S : TXState);
Begin
  XP := S.P; XTok := S.Tok; XSub := S.Sub; XInt := S.Int; XSOfs := S.SOfs; XSLen := S.SLen;
  XTPos := S.TPos; XName := S.Name; XReal := S.Real;
End;

{ analyse du texte I..Lim de l'instruction en cours }
Procedure XBegin(I, Lim : LongInt);
Begin
  XS := I; XLim := Lim; XP := I;
  NextX;
End;

Function XAccept(T : LongInt) : Boolean;
Begin
  XAccept := False;
  If XTok = T Then Begin NextX; XAccept := True; End;
End;

Function XTokName(T : LongInt) : String;
Begin
  Case T Of
    XT_EOF : XTokName := 'fin de l''instruction';
    XT_ID : XTokName := 'nom';
    XT_INT, XT_REAL, XT_DBL : XTokName := 'nombre';
    XT_STR : XTokName := 'cha' + #140 + 'ne';
    XT_LPAR : XTokName := '(';
    XT_RPAR : XTokName := ')';
    XT_COMMA : XTokName := ',';
    XT_COLON : XTokName := ':';
    XT_EQ : XTokName := '=';
    XT_SLASH : XTokName := '/';
    XT_STAR : XTokName := '*';
  Else
    XTokName := 'op' + #130 + 'rateur';
  End;
End;

Procedure XExpect(T : LongInt);
Begin
  If XTok = T Then NextX
  Else XErr('''' + XTokName(T) + ''' attendu au lieu de ''' + XTokName(XTok) + '''');
End;

Function XExpectId : String;
Begin
  XExpectId := '';
  If XTok = XT_ID Then Begin XExpectId := XName; NextX; End
  Else XErr('nom attendu au lieu de ''' + XTokName(XTok) + '''');
End;

Procedure XExpectEnd;
Begin
  If XTok <> XT_EOF Then XErr('texte inattendu en fin d''instruction : ''' + XTokName(XTok) + '''');
End;

{ ---------------- reels simple precision (sans le coprocesseur) ---------------- }

{ bits IEEE simple precision du double D (arrondi au plus pres, pair) }
Function R4Bits(D : Double) : LongInt;
Var B, Mant, Half, Rem : Int64; Sg, Ex, E, Sh, M : LongInt;
Begin
  Move(D, B, 8);
  Sg := 0;
  If B < 0 Then Sg := LongInt($80000000);
  Ex := LongInt((B Shr 52) And $7FF);
  Mant := B And $FFFFFFFFFFFFF;
  If Ex = $7FF Then
  Begin
    If Mant <> 0 Then R4Bits := Sg Or $7FC00000 Else R4Bits := Sg Or $7F800000;
    Exit;
  End;
  If (Ex = 0) Then Begin R4Bits := Sg; Exit; End;
  Mant := Mant Or (Int64(1) Shl 52);
  E := Ex - 1023 + 127;
  If E >= 255 Then Begin R4Bits := Sg Or $7F800000; Exit; End;
  If E <= 0 Then Sh := 29 + 1 - E Else Sh := 29;
  If Sh > 60 Then Begin R4Bits := Sg; Exit; End;
  Half := Int64(1) Shl (Sh - 1);
  Rem := Mant And ((Int64(1) Shl Sh) - 1);
  M := LongInt(Mant Shr Sh);
  If (Rem > Half) Or ((Rem = Half) And ((M And 1) = 1)) Then Inc(M);
  If E <= 0 Then
  Begin
    R4Bits := Sg Or M;     { denormal (M peut devenir normal) }
    Exit;
  End;
  If M >= $1000000 Then Begin M := M Shr 1; Inc(E); End;
  If E >= 255 Then Begin R4Bits := Sg Or $7F800000; Exit; End;
  R4Bits := Sg Or (E Shl 23) Or (M And $7FFFFF);
End;

Function R4ToDbl(R : LongInt) : Double;
Var B, Mant : Int64; Ex, E : LongInt; D : Double; Neg : Boolean;
Begin
  Neg := R < 0;
  Ex := (R Shr 23) And $FF;
  Mant := R And $7FFFFF;
  If Ex = 255 Then
  Begin
    B := Int64($7FF) Shl 52;
    If Mant <> 0 Then B := B Or (Int64(1) Shl 51);
  End
  Else If Ex = 0 Then
  Begin
    If Mant = 0 Then B := 0
    Else
    Begin
      { denormal : normaliser }
      E := -126;
      While (Mant And $800000) = 0 Do Begin Mant := Mant Shl 1; Dec(E); End;
      Mant := Mant And $7FFFFF;
      B := (Int64(E + 1023) Shl 52) Or (Mant Shl 29);
    End;
  End
  Else B := (Int64(Ex - 127 + 1023) Shl 52) Or (Mant Shl 29);
  If Neg Then B := B Or (Int64(1) Shl 63);
  Move(B, D, 8);
  R4ToDbl := D;
End;

Function RoundR4(D : Double) : Double;
Begin
  RoundR4 := R4ToDbl(R4Bits(D));
End;

Function DAbs(D : Double) : Double;
Begin
  If D < 0 Then DAbs := -D Else DAbs := D;
End;

{ operations sur les doubles sans risque de deroutement (mot de controle
  du coprocesseur d'OS2PC : debordements non masques) }
Function SafeAdd(A, B : Double) : Boolean;
Begin
  SafeAdd := (DAbs(A) < 1.0E307) And (DAbs(B) < 1.0E307);
End;

Function SafeMul(A, B : Double) : Boolean;
Begin
  A := DAbs(A); B := DAbs(B);
  If (A <= 1.0) Or (B <= 1.0) Then SafeMul := (A < 1.0E307) And (B < 1.0E307)
  Else SafeMul := A < 1.0E307 / B;
End;

Function SafeDiv(A, B : Double) : Boolean;
Begin
  A := DAbs(A); B := DAbs(B);
  If B = 0.0 Then SafeDiv := False
  Else If B >= 1.0 Then SafeDiv := A < 1.0E308
  Else SafeDiv := A < 1.0E307 * B;
End;
{ ==================================================================== }
{ Partie 15 - Fortran 77 : expressions (arbre, constantes, analyse)     }
{ ==================================================================== }
{ L'arbre d'une expression est fait de noeuds pris dans une reserve    }
{ videe a chaque instruction. Les constantes sont calculees des        }
{ l'analyse (PARAMETER, bornes, DATA, longueurs, expressions). Les     }
{ calculs reels du compilateur sont gardes (aucun debordement du        }
{ coprocesseur) ; un calcul douteux est laisse au programme.            }
{ ==================================================================== }

Const
  N_CONST = 1; N_VAR = 2; N_ELEM = 3; N_SUBSTR = 4; N_CALL = 5; N_INTR = 6;
  N_STFN = 7; N_BIN = 8; N_NEG = 9; N_NOT = 10; N_REL = 11; N_CONV = 12;
  N_CPLX = 13; N_CAT = 14; N_PAREN = 15; N_STAR = 16; N_PROCNAME = 17;
  N_ARGREF = 18; N_LOGOP = 19;

  BO_POW = 20;
  LO_AND = 1; LO_OR = 2; LO_EQV = 3; LO_NEQV = 4;

  PM_FULL = 0; PM_CONST = 1;

  { familles de fonctions intrinseques }
  F_INT = 1; F_REAL = 2; F_DBLE = 3; F_CMPLX = 4; F_DCMPLX = 5; F_ICHAR = 6; F_CHAR = 7;
  F_AINT = 8; F_ANINT = 9; F_NINT = 10; F_ABS = 11; F_MOD = 12; F_SIGN = 13; F_DIM = 14;
  F_DPROD = 15; F_MAX = 16; F_MIN = 17; F_LEN = 18; F_INDEX = 19; F_AIMAG = 20;
  F_CONJG = 21; F_MATH = 22; F_ATAN2 = 23; F_LEX = 24; F_IAND = 25; F_IOR = 26;
  F_IEOR = 27; F_NOT = 28; F_ISHFT = 29; F_ISHFTC = 30; F_IBSET = 31; F_IBCLR = 32;
  F_BTEST = 33; F_IBITS = 34; F_LENTRIM = 35; F_LSHIFT = 36; F_RSHIFT = 37;

  INTR_N = 112;
  INTR_NAMES : Array[1..INTR_N] Of String[8] = (
    'INT', 'IFIX', 'IDINT', 'REAL', 'FLOAT', 'SNGL', 'DBLE', 'CMPLX', 'DCMPLX', 'ICHAR',
    'CHAR', 'AINT', 'DINT', 'ANINT', 'DNINT', 'NINT', 'IDNINT', 'ABS', 'IABS', 'DABS',
    'CABS', 'MOD', 'AMOD', 'DMOD', 'SIGN', 'ISIGN', 'DSIGN', 'DIM', 'IDIM', 'DDIM',
    'DPROD', 'MAX', 'MAX0', 'AMAX1', 'DMAX1', 'AMAX0', 'MAX1', 'MIN', 'MIN0', 'AMIN1',
    'DMIN1', 'AMIN0', 'MIN1', 'LEN', 'INDEX', 'AIMAG', 'CONJG', 'SQRT', 'DSQRT', 'CSQRT',
    'EXP', 'DEXP', 'CEXP', 'LOG', 'ALOG', 'DLOG', 'CLOG', 'LOG10', 'ALOG10', 'DLOG10',
    'SIN', 'DSIN', 'CSIN', 'COS', 'DCOS', 'CCOS', 'TAN', 'DTAN', 'ASIN', 'DASIN',
    'ACOS', 'DACOS', 'ATAN', 'DATAN', 'ATAN2', 'DATAN2', 'SINH', 'DSINH', 'COSH', 'DCOSH',
    'TANH', 'DTANH', 'LGE', 'LGT', 'LLE', 'LLT', 'IAND', 'IOR', 'IEOR', 'NOT',
    'ISHFT', 'ISHFTC', 'IBSET', 'IBCLR', 'BTEST', 'IBITS', 'LEN_TRIM', 'LSHIFT', 'RSHIFT', 'IACHAR',
    'ACHAR', 'DIMAG', 'DCONJG', 'DREAL', 'XOR', 'CDABS', 'CDSQRT', 'CDEXP', 'CDLOG', 'CDSIN',
    'CDCOS', 'DFLOAT');
  INTR_FAM : Array[1..INTR_N] Of Byte = (
    F_INT, F_INT, F_INT, F_REAL, F_REAL, F_REAL, F_DBLE, F_CMPLX, F_DCMPLX, F_ICHAR,
    F_CHAR, F_AINT, F_AINT, F_ANINT, F_ANINT, F_NINT, F_NINT, F_ABS, F_ABS, F_ABS,
    F_ABS, F_MOD, F_MOD, F_MOD, F_SIGN, F_SIGN, F_SIGN, F_DIM, F_DIM, F_DIM,
    F_DPROD, F_MAX, F_MAX, F_MAX, F_MAX, F_MAX, F_MAX, F_MIN, F_MIN, F_MIN,
    F_MIN, F_MIN, F_MIN, F_LEN, F_INDEX, F_AIMAG, F_CONJG, F_MATH, F_MATH, F_MATH,
    F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH,
    F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH, F_MATH,
    F_MATH, F_MATH, F_MATH, F_MATH, F_ATAN2, F_ATAN2, F_MATH, F_MATH, F_MATH, F_MATH,
    F_MATH, F_MATH, F_LEX, F_LEX, F_LEX, F_LEX, F_IAND, F_IOR, F_IEOR, F_NOT,
    F_ISHFT, F_ISHFTC, F_IBSET, F_IBCLR, F_BTEST, F_IBITS, F_LENTRIM, F_LSHIFT, F_RSHIFT, F_ICHAR,
    F_CHAR, F_AIMAG, F_CONJG, F_DBLE, F_IEOR, F_ABS, F_MATH, F_MATH, F_MATH, F_MATH,
    F_MATH, F_DBLE);
  { type impose des arguments (0 : generique) }
  INTR_ARG : Array[1..INTR_N] Of Byte = (
    0, TY_REAL, TY_DBL, 0, TY_INT, TY_DBL, 0, 0, 0, TY_CHAR,
    TY_INT, TY_REAL, TY_DBL, TY_REAL, TY_DBL, TY_REAL, TY_DBL, 0, TY_INT, TY_DBL,
    TY_CPLX, 0, TY_REAL, TY_DBL, 0, TY_INT, TY_DBL, 0, TY_INT, TY_DBL,
    TY_REAL, 0, TY_INT, TY_REAL, TY_DBL, TY_INT, TY_REAL, 0, TY_INT, TY_REAL,
    TY_DBL, TY_INT, TY_REAL, TY_CHAR, TY_CHAR, TY_CPLX, TY_CPLX, 0, TY_DBL, TY_CPLX,
    0, TY_DBL, TY_CPLX, 0, TY_REAL, TY_DBL, TY_CPLX, 0, TY_REAL, TY_DBL,
    0, TY_DBL, TY_CPLX, 0, TY_DBL, TY_CPLX, 0, TY_DBL, 0, TY_DBL,
    0, TY_DBL, 0, TY_DBL, 0, TY_DBL, 0, TY_DBL, 0, TY_DBL,
    0, TY_DBL, TY_CHAR, TY_CHAR, TY_CHAR, TY_CHAR, TY_INT, TY_INT, TY_INT, TY_INT,
    TY_INT, TY_INT, TY_INT, TY_INT, TY_INT, TY_INT, TY_CHAR, TY_INT, TY_INT, TY_CHAR,
    TY_INT, TY_DCPLX, TY_DCPLX, TY_DCPLX, TY_INT, TY_DCPLX, TY_DCPLX, TY_DCPLX, TY_DCPLX, TY_DCPLX,
    TY_DCPLX, TY_INT);
  { type du resultat (0 : celui de l'argument) }
  INTR_RES : Array[1..INTR_N] Of Byte = (
    TY_INT, TY_INT, TY_INT, TY_REAL, TY_REAL, TY_REAL, TY_DBL, TY_CPLX, TY_DCPLX, TY_INT,
    TY_CHAR, 0, TY_DBL, 0, TY_DBL, TY_INT, TY_INT, 0, TY_INT, TY_DBL,
    TY_REAL, 0, TY_REAL, TY_DBL, 0, TY_INT, TY_DBL, 0, TY_INT, TY_DBL,
    TY_DBL, 0, TY_INT, TY_REAL, TY_DBL, TY_REAL, TY_INT, 0, TY_INT, TY_REAL,
    TY_DBL, TY_REAL, TY_INT, TY_INT, TY_INT, TY_REAL, TY_CPLX, 0, TY_DBL, TY_CPLX,
    0, TY_DBL, TY_CPLX, 0, TY_REAL, TY_DBL, TY_CPLX, 0, TY_REAL, TY_DBL,
    0, TY_DBL, TY_CPLX, 0, TY_DBL, TY_CPLX, 0, TY_DBL, 0, TY_DBL,
    0, TY_DBL, 0, TY_DBL, 0, TY_DBL, 0, TY_DBL, 0, TY_DBL,
    0, TY_DBL, TY_LOG, TY_LOG, TY_LOG, TY_LOG, TY_INT, TY_INT, TY_INT, TY_INT,
    TY_INT, TY_INT, TY_INT, TY_INT, TY_LOG, TY_INT, TY_INT, TY_INT, TY_INT, TY_INT,
    TY_CHAR, TY_DBL, TY_DCPLX, TY_DBL, TY_INT, TY_DBL, TY_DCPLX, TY_DCPLX, TY_DCPLX, TY_DCPLX,
    TY_DCPLX, TY_DBL);
  { numero de la fonction mathematique (F_MATH, F_LEX) }
  INTR_MID : Array[1..INTR_N] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 1, 1, 1,
    2, 2, 2, 3, 3, 3, 3, 4, 4, 4,
    5, 5, 5, 6, 6, 6, 7, 7, 8, 8,
    9, 9, 10, 10, 0, 0, 11, 11, 12, 12,
    13, 13, 1, 2, 3, 4, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 1, 2, 3, 5,
    6, 0);

Type
  TNode = Record
    Op, Typ, Size, Sub : LongInt;
    L, R, X3, Next : LongInt;
    Sym, NArg : LongInt;
    IsC : Boolean;
    CI : LongInt;
    CR, CIm : Double;
    CSOfs, CSLen : LongInt;
    Pos : LongInt;
  End;
  TNodeArr = Array[0..$FFFFF] Of TNode;
  PNodeArr = ^TNodeArr;

Var
  Nd : PNodeArr;
  NdCnt, NdCap : LongInt;
  PMode : LongInt;
  XNotConst : Boolean;
  SFOvN : LongInt;                         { fonction-instruction en expansion }
  SFOvName : Array[1..64] Of String[31];
  SFOvSym : Array[1..64] Of LongInt;
  CurIoList : Boolean;

Function IntrLookup(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  IntrLookup := 0;
  If Length(Nm) > 8 Then Exit;
  For I := 1 To INTR_N Do
    If INTR_NAMES[I] = Nm Then Begin IntrLookup := I; Exit; End;
End;

{ une fonction intrinseque peut-elle etre passee en argument ? }
Function IntrPassable(Id : LongInt) : Boolean;
Begin
  IntrPassable := Not (INTR_FAM[Id] In [F_INT, F_REAL, F_DBLE, F_CMPLX, F_DCMPLX, F_ICHAR, F_CHAR,
    F_MAX, F_MIN, F_LEX, F_IAND, F_IOR, F_IEOR, F_NOT, F_ISHFT, F_ISHFTC, F_IBSET, F_IBCLR,
    F_BTEST, F_IBITS, F_LENTRIM, F_LSHIFT, F_RSHIFT]);
End;

Function NewNode(Op, Typ : LongInt) : LongInt;
Begin
  If NdCnt < 1 Then NdCnt := 1;      { le noeud 0 signifie "aucun" }
  If NdCnt >= NdCap Then Fatal('expression trop complexe (' + IStr(NdCap) + ' noeuds)');
  FillChar(Nd^[NdCnt], SizeOf(TNode), 0);
  Nd^[NdCnt].Op := Op;
  Nd^[NdCnt].Typ := Typ;
  Nd^[NdCnt].Size := TySize(Typ);
  Nd^[NdCnt].Sym := -1;
  Nd^[NdCnt].Pos := XTPos;
  NewNode := NdCnt;
  Inc(NdCnt);
End;

Function MkInt(V : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_CONST, TY_INT);
  Nd^[N].IsC := True; Nd^[N].CI := V;
  MkInt := N;
End;

Function MkLogC(V : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_CONST, TY_LOG);
  Nd^[N].IsC := True; Nd^[N].CI := V;
  MkLogC := N;
End;

Function MkReal(T : LongInt; V : Double) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_CONST, T);
  Nd^[N].IsC := True;
  If T = TY_REAL Then V := RoundR4(V);
  Nd^[N].CR := V;
  MkReal := N;
End;

Function MkCplxC(T : LongInt; Re, Im : Double) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_CONST, T);
  Nd^[N].IsC := True;
  If T = TY_CPLX Then Begin Re := RoundR4(Re); Im := RoundR4(Im); End;
  Nd^[N].CR := Re; Nd^[N].CIm := Im;
  MkCplxC := N;
End;

Function MkStr(Ofs, Len : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_CONST, TY_CHAR);
  Nd^[N].IsC := True; Nd^[N].CSOfs := Ofs; Nd^[N].CSLen := Len;
  Nd^[N].Size := Len;
  MkStr := N;
End;

{ valeur reelle d'une constante numerique }
Function CVal(N : LongInt) : Double;
Begin
  If Nd^[N].Typ = TY_INT Then CVal := Nd^[N].CI Else CVal := Nd^[N].CR;
End;

Function CStr(N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To Nd^[N].CSLen - 1 Do
    If Length(S) < 255 Then S := S + Chr(StrPool.P^[Nd^[N].CSOfs + I]);
  CStr := S;
End;

{ conversion d'une valeur reelle en entier (troncature), gardee }
Function DblToInt(D : Double; Var Ok : Boolean) : LongInt;
Var T : Double;
Begin
  Ok := (D < 2147483648.0) And (D > -2147483649.0);
  If Not Ok Then Begin DblToInt := 0; Exit; End;
  T := D;
  If T >= 0 Then DblToInt := Trunc(T) Else DblToInt := -Trunc(-T);
End;

{ conversion d'un noeud vers le type T }
Function MkConv(N, T : LongInt) : LongInt;
Var M, V : LongInt; Ok : Boolean; Re : Double;
Begin
  If (Nd^[N].Typ = T) Or (T = TY_NONE) Then Begin MkConv := N; Exit; End;
  If (T = TY_CHAR) Or (Nd^[N].Typ = TY_CHAR) Or (T = TY_LOG) Or (Nd^[N].Typ = TY_LOG) Then
  Begin
    MkConv := N;
    Exit;
  End;
  If Nd^[N].IsC Then
  Begin
    If IsCplxTy(Nd^[N].Typ) Then Re := Nd^[N].CR Else Re := CVal(N);
    Case T Of
      TY_INT :
        Begin
          V := DblToInt(Re, Ok);
          If Not Ok Then ErrAtTxt(Nd^[N].Pos, 'conversion en entier : valeur trop grande');
          M := MkInt(V);
        End;
      TY_REAL, TY_DBL : M := MkReal(T, Re);
      TY_CPLX, TY_DCPLX :
        If IsCplxTy(Nd^[N].Typ) Then M := MkCplxC(T, Nd^[N].CR, Nd^[N].CIm)
        Else M := MkCplxC(T, Re, 0.0);
    Else
      M := N;
    End;
    Nd^[M].Pos := Nd^[N].Pos;
    MkConv := M;
    Exit;
  End;
  M := NewNode(N_CONV, T);
  Nd^[M].L := N;
  Nd^[M].Pos := Nd^[N].Pos;
  MkConv := M;
End;

Function TyRank(T : LongInt) : LongInt;
Begin
  TyRank := T;
End;

{ type commun de deux operandes numeriques }
Function MixTy(A, B : LongInt) : LongInt;
Begin
  If (A = TY_DCPLX) Or (B = TY_DCPLX) Then MixTy := TY_DCPLX
  Else If ((A = TY_CPLX) And (B = TY_DBL)) Or ((B = TY_CPLX) And (A = TY_DBL)) Then MixTy := TY_DCPLX
  Else If (A = TY_CPLX) Or (B = TY_CPLX) Then MixTy := TY_CPLX
  Else If (A = TY_DBL) Or (B = TY_DBL) Then MixTy := TY_DBL
  Else If (A = TY_REAL) Or (B = TY_REAL) Then MixTy := TY_REAL
  Else MixTy := TY_INT;
End;

Function IPow(A, B : LongInt; Var Ok : Boolean) : LongInt;
Var R : Int64;
Begin
  Ok := True;
  If B < 0 Then
  Begin
    If A = 1 Then IPow := 1
    Else If A = -1 Then Begin If Odd(B) Then IPow := -1 Else IPow := 1; End
    Else If A = 0 Then Begin Ok := False; IPow := 0; End
    Else IPow := 0;
    Exit;
  End;
  R := 1;
  While B > 0 Do
  Begin
    R := R * A;
    If (R > 2147483647) Or (R < -2147483647 - 1) Then Begin Ok := False; IPow := 0; Exit; End;
    Dec(B);
  End;
  IPow := LongInt(R);
End;

Function MkBin(Op, A, B : LongInt) : LongInt;
Var T, N, Pos : LongInt; X, Y, Z : Int64; Ok : Boolean; RA, RB, RR, IA, IB : Double;
Begin
  Pos := Nd^[A].Pos;
  If Not IsNumTy(Nd^[A].Typ) Or Not IsNumTy(Nd^[B].Typ) Then
  Begin
    If Not XErrFlag Then ErrAtTxt(Pos, 'op' + #130 + 'rande num' + #130 + 'rique attendu (' + TyName(Nd^[A].Typ, 4) + ', ' + TyName(Nd^[B].Typ, 4) + ')');
    XErrFlag := True;
    MkBin := A;
    Exit;
  End;
  T := MixTy(Nd^[A].Typ, Nd^[B].Typ);
  If (Op = BO_POW) And (Nd^[B].Typ = TY_INT) Then
  Begin
    T := Nd^[A].Typ;
    A := MkConv(A, T);
  End
  Else
  Begin
    A := MkConv(A, T);
    B := MkConv(B, T);
  End;
  { constantes }
  If Nd^[A].IsC And Nd^[B].IsC Then
  Begin
    If T = TY_INT Then
    Begin
      X := Nd^[A].CI; Y := Nd^[B].CI; Ok := True; Z := 0;
      Case Op Of
        BO_ADD : Z := X + Y;
        BO_SUB : Z := X - Y;
        BO_MUL : Z := X * Y;
        BO_DIV : If Y = 0 Then Ok := False Else Z := X Div Y;
        BO_POW : Z := IPow(LongInt(X), LongInt(Y), Ok);
      End;
      If Ok And (Z <= 2147483647) And (Z >= -2147483647 - 1) Then
      Begin
        N := MkInt(LongInt(Z)); Nd^[N].Pos := Pos; MkBin := N; Exit;
      End;
      If (Op = BO_DIV) And (Y = 0) Then ErrAtTxt(Pos, 'division par z' + #130 + 'ro')
      Else ErrAtTxt(Pos, 'd' + #130 + 'bordement dans une expression constante');
      XErrFlag := True;
      MkBin := MkInt(0);
      Exit;
    End;
    If IsRealTy(T) Then
    Begin
      RA := Nd^[A].CR; Ok := True; RR := 0;
      If Op = BO_POW Then
      Begin
        If Nd^[B].Typ = TY_INT Then
        Begin
          { petite puissance entiere }
          If (Nd^[B].CI >= 0) And (Nd^[B].CI <= 8) And (DAbs(RA) < 1.0E30) Then
          Begin
            RR := 1.0;
            For N := 1 To Nd^[B].CI Do RR := RR * RA;
          End
          Else Ok := False;
        End
        Else Ok := False;
      End
      Else
      Begin
        RB := Nd^[B].CR;
        Case Op Of
          BO_ADD : If SafeAdd(RA, RB) Then RR := RA + RB Else Ok := False;
          BO_SUB : If SafeAdd(RA, RB) Then RR := RA - RB Else Ok := False;
          BO_MUL : If SafeMul(RA, RB) Then RR := RA * RB Else Ok := False;
          BO_DIV : If SafeDiv(RA, RB) Then RR := RA / RB Else Ok := False;
        End;
      End;
      If Ok Then
      Begin
        N := MkReal(T, RR); Nd^[N].Pos := Pos; MkBin := N; Exit;
      End;
    End
    Else If IsCplxTy(T) And (Op In [BO_ADD, BO_SUB, BO_MUL]) Then
    Begin
      RA := Nd^[A].CR; IA := Nd^[A].CIm; RB := Nd^[B].CR; IB := Nd^[B].CIm;
      If SafeMul(RA, RB) And SafeMul(IA, IB) And SafeMul(RA, IB) And SafeMul(IA, RB) And
         SafeAdd(RA, RB) And SafeAdd(IA, IB) And (DAbs(RA * RB) < 1.0E300) And (DAbs(IA * IB) < 1.0E300) And
         (DAbs(RA * IB) < 1.0E300) And (DAbs(IA * RB) < 1.0E300) Then
      Begin
        Case Op Of
          BO_ADD : N := MkCplxC(T, RA + RB, IA + IB);
          BO_SUB : N := MkCplxC(T, RA - RB, IA - IB);
        Else
          N := MkCplxC(T, RA * RB - IA * IB, RA * IB + IA * RB);
        End;
        Nd^[N].Pos := Pos; MkBin := N; Exit;
      End;
    End;
  End;
  N := NewNode(N_BIN, T);
  Nd^[N].Sub := Op;
  Nd^[N].L := A; Nd^[N].R := B;
  Nd^[N].Pos := Pos;
  MkBin := N;
End;

Function MkNeg(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  If Not IsNumTy(Nd^[A].Typ) Then
  Begin
    If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'op' + #130 + 'rande num' + #130 + 'rique attendu');
    XErrFlag := True;
    MkNeg := A; Exit;
  End;
  If Nd^[A].IsC Then
  Begin
    Case Nd^[A].Typ Of
      TY_INT : If Nd^[A].CI <> -2147483647 - 1 Then N := MkInt(-Nd^[A].CI) Else N := MkInt(Nd^[A].CI);
      TY_REAL, TY_DBL : N := MkReal(Nd^[A].Typ, -Nd^[A].CR);
    Else
      N := MkCplxC(Nd^[A].Typ, -Nd^[A].CR, -Nd^[A].CIm);
    End;
    Nd^[N].Pos := Nd^[A].Pos;
    MkNeg := N;
    Exit;
  End;
  N := NewNode(N_NEG, Nd^[A].Typ);
  Nd^[N].L := A;
  Nd^[N].Pos := Nd^[A].Pos;
  MkNeg := N;
End;

Function NeedLog(A : LongInt) : Boolean;
Begin
  NeedLog := True;
  If Nd^[A].Typ <> TY_LOG Then
  Begin
    If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'op' + #130 + 'rande logique attendu (' + TyName(Nd^[A].Typ, 4) + ')');
    XErrFlag := True;
    NeedLog := False;
  End;
End;

Function MkNot(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  If Not NeedLog(A) Then Begin MkNot := A; Exit; End;
  If Nd^[A].IsC Then Begin MkNot := MkLogC(1 - Nd^[A].CI); Exit; End;
  N := NewNode(N_NOT, TY_LOG);
  Nd^[N].L := A;
  Nd^[N].Pos := Nd^[A].Pos;
  MkNot := N;
End;

Function MkLogOp(Op, A, B : LongInt) : LongInt;
Var N, X, Y, R : LongInt;
Begin
  If Not NeedLog(A) Or Not NeedLog(B) Then Begin MkLogOp := A; Exit; End;
  If Nd^[A].IsC And Nd^[B].IsC Then
  Begin
    X := Nd^[A].CI; Y := Nd^[B].CI;
    Case Op Of
      LO_AND : R := X And Y;
      LO_OR : R := X Or Y;
      LO_EQV : R := Ord(X = Y);
    Else
      R := Ord(X <> Y);
    End;
    MkLogOp := MkLogC(R);
    Exit;
  End;
  N := NewNode(N_LOGOP, TY_LOG);
  Nd^[N].Sub := Op;
  Nd^[N].L := A; Nd^[N].R := B;
  Nd^[N].Pos := Nd^[A].Pos;
  MkLogOp := N;
End;

Function CmpStrC(A, B : LongInt) : LongInt;
Var I, N, X, Y : LongInt;
Begin
  N := Nd^[A].CSLen;
  If Nd^[B].CSLen > N Then N := Nd^[B].CSLen;
  CmpStrC := 0;
  For I := 0 To N - 1 Do
  Begin
    If I < Nd^[A].CSLen Then X := StrPool.P^[Nd^[A].CSOfs + I] Else X := 32;
    If I < Nd^[B].CSLen Then Y := StrPool.P^[Nd^[B].CSOfs + I] Else Y := 32;
    If X <> Y Then Begin If X < Y Then CmpStrC := -1 Else CmpStrC := 1; Exit; End;
  End;
End;

Function CmpRes(C, Cc : LongInt) : LongInt;
Var R : Boolean;
Begin
  Case Cc Of
    CC_EQ : R := C = 0;
    CC_NE : R := C <> 0;
    CC_LT : R := C < 0;
    CC_LE : R := C <= 0;
    CC_GT : R := C > 0;
  Else
    R := C >= 0;
  End;
  CmpRes := Ord(R);
End;

Function MkRel(Cc, A, B : LongInt) : LongInt;
Var N, T, C : LongInt; X, Y : Double;
Begin
  If (Nd^[A].Typ = TY_CHAR) Or (Nd^[B].Typ = TY_CHAR) Then
  Begin
    If (Nd^[A].Typ <> TY_CHAR) Or (Nd^[B].Typ <> TY_CHAR) Then
    Begin
      If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'comparaison d''une cha' + #140 + 'ne et d''un nombre');
      XErrFlag := True;
      MkRel := MkLogC(0); Exit;
    End;
    If Nd^[A].IsC And Nd^[B].IsC Then Begin MkRel := MkLogC(CmpRes(CmpStrC(A, B), Cc)); Exit; End;
    T := TY_CHAR;
  End
  Else If (Nd^[A].Typ = TY_LOG) Or (Nd^[B].Typ = TY_LOG) Then
  Begin
    If (Nd^[A].Typ <> TY_LOG) Or (Nd^[B].Typ <> TY_LOG) Or ((Cc <> CC_EQ) And (Cc <> CC_NE)) Then
    Begin
      If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'comparaison de valeurs logiques : utiliser .EQV. ou .NEQV.');
      XErrFlag := True;
      MkRel := MkLogC(0); Exit;
    End;
    T := TY_LOG;
  End
  Else
  Begin
    T := MixTy(Nd^[A].Typ, Nd^[B].Typ);
    If IsCplxTy(T) And (Cc <> CC_EQ) And (Cc <> CC_NE) Then
    Begin
      If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'nombres complexes : seules les comparaisons .EQ. et .NE. sont permises');
      XErrFlag := True;
    End;
    A := MkConv(A, T);
    B := MkConv(B, T);
    If Nd^[A].IsC And Nd^[B].IsC And Not IsCplxTy(T) Then
    Begin
      If T = TY_INT Then
      Begin
        If Nd^[A].CI < Nd^[B].CI Then C := -1 Else If Nd^[A].CI > Nd^[B].CI Then C := 1 Else C := 0;
      End
      Else
      Begin
        X := Nd^[A].CR; Y := Nd^[B].CR;
        If X < Y Then C := -1 Else If X > Y Then C := 1 Else C := 0;
      End;
      MkRel := MkLogC(CmpRes(C, Cc));
      Exit;
    End;
  End;
  N := NewNode(N_REL, TY_LOG);
  Nd^[N].Sub := Cc;
  Nd^[N].L := A; Nd^[N].R := B;
  Nd^[N].X3 := T;
  Nd^[N].Pos := Nd^[A].Pos;
  MkRel := N;
End;

Function MkCat(A, B : LongInt) : LongInt;
Var N, I : LongInt;
Begin
  If (Nd^[A].Typ <> TY_CHAR) Or (Nd^[B].Typ <> TY_CHAR) Then
  Begin
    If Not XErrFlag Then ErrAtTxt(Nd^[A].Pos, 'concat' + #130 + 'nation (//) de valeurs non CHARACTER');
    XErrFlag := True;
    MkCat := A; Exit;
  End;
  If Nd^[A].IsC And Nd^[B].IsC Then
  Begin
    N := MkStr(StrPool.Len, Nd^[A].CSLen + Nd^[B].CSLen);
    For I := 0 To Nd^[A].CSLen - 1 Do BufB(StrPool, StrPool.P^[Nd^[A].CSOfs + I]);
    For I := 0 To Nd^[B].CSLen - 1 Do BufB(StrPool, StrPool.P^[Nd^[B].CSOfs + I]);
    Nd^[N].Pos := Nd^[A].Pos;
    MkCat := N;
    Exit;
  End;
  N := NewNode(N_CAT, TY_CHAR);
  Nd^[N].L := A; Nd^[N].R := B;
  If (Nd^[A].Size >= 0) And (Nd^[B].Size >= 0) Then Nd^[N].Size := Nd^[A].Size + Nd^[B].Size
  Else Nd^[N].Size := -1;
  Nd^[N].Pos := Nd^[A].Pos;
  MkCat := N;
End;

{ ==================================================================== }
{ Analyse des expressions                                              }
{ ==================================================================== }

Function PExpr : LongInt; Forward;
Function PNameRef(AsArg : Boolean) : LongInt; Forward;

{ symbole d'un nom, compte tenu des fonctions-instruction en expansion }
Function LookName(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  For I := SFOvN DownTo 1 Do
    If SFOvName[I] = Nm Then Begin LookName := SFOvSym[I]; Exit; End;
  LookName := FindSym(Nm);
End;

{ y a-t-il un ':' au niveau 1 de la parenthese ouverte en XTPos ? }
Function ParenHasColon : Boolean;
Var E : LongInt;
Begin
  ParenHasColon := False;
  E := MatchPar(XTPos, XLim);
  If E < 0 Then Exit;
  ParenHasColon := TopFind(XTPos + 1, E, Ord(':')) >= 0;
End;

{ liste d'arguments effectifs : ( [a [, b ...]] ) -> premier noeud }
Function PArgList(Var NArg : LongInt) : LongInt;
Var First, Last, A : LongInt;
Begin
  First := 0; Last := 0; NArg := 0;
  XExpect(XT_LPAR);
  If XTok = XT_RPAR Then Begin NextX; PArgList := 0; Exit; End;
  Repeat
    If ((XTok = XT_STAR) Or ((XTok = XT_BAD) And (TC(XTPos) = Ord('&')))) Then
    Begin
      NextX;
      A := NewNode(N_STAR, TY_NONE);
      If XTok = XT_INT Then Begin Nd^[A].CI := XInt; NextX; End
      Else XErr(#130 + 'tiquette attendue apr' + #138 + 's *');
    End
    Else If (XTok = XT_ID) And ((TC(XP) = Ord(',')) Or (TC(XP) = Ord(')'))) Then
    Begin
      A := PNameRef(True);
    End
    Else A := PExpr;
    If First = 0 Then First := A Else Nd^[Last].Next := A;
    Last := A;
    Inc(NArg);
    If XErrFlag Then Break;
  Until Not XAccept(XT_COMMA);
  XExpect(XT_RPAR);
  PArgList := First;
End;

{ ( [e1] : [e2] ) applique a la chaine N }
Function PSubstr(N : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := NewNode(N_SUBSTR, TY_CHAR);
  Nd^[M].L := N;
  Nd^[M].Size := -1;
  Nd^[M].Pos := Nd^[N].Pos;
  XExpect(XT_LPAR);
  If XTok <> XT_COLON Then Nd^[M].R := MkConv(PExpr, TY_INT);
  XExpect(XT_COLON);
  If XTok <> XT_RPAR Then Nd^[M].X3 := MkConv(PExpr, TY_INT);
  XExpect(XT_RPAR);
  If (Nd^[M].R <> 0) And (Nd^[M].X3 <> 0) And Nd^[Nd^[M].R].IsC And Nd^[Nd^[M].X3].IsC Then
  Begin
    Nd^[M].Size := Nd^[Nd^[M].X3].CI - Nd^[Nd^[M].R].CI + 1;
    If Nd^[M].Size < 0 Then Nd^[M].Size := 0;
  End
  Else If (Nd^[M].R = 0) And (Nd^[M].X3 <> 0) And Nd^[Nd^[M].X3].IsC Then Nd^[M].Size := Nd^[Nd^[M].X3].CI
  Else If (Nd^[M].X3 = 0) And (Nd^[N].Size >= 0) And ((Nd^[M].R = 0) Or Nd^[Nd^[M].R].IsC) Then
  Begin
    If Nd^[M].R = 0 Then Nd^[M].Size := Nd^[N].Size Else Nd^[M].Size := Nd^[N].Size - Nd^[Nd^[M].R].CI + 1;
    If Nd^[M].Size < 0 Then Nd^[M].Size := 0;
  End;
  PSubstr := M;
End;

{ constante (PARAMETER) d'un symbole }
Function SymConst(K : LongInt) : LongInt;
Var N : LongInt; P : PSym;
Begin
  P := Sym^[K];
  Case P^.Typ Of
    TY_INT : N := MkInt(P^.CI);
    TY_LOG : N := MkLogC(P^.CI);
    TY_REAL, TY_DBL : N := MkReal(P^.Typ, P^.CR);
    TY_CPLX, TY_DCPLX : N := MkCplxC(P^.Typ, P^.CR, P^.CIm);
  Else
    N := MkStr(P^.CSOfs, P^.CSLen);
  End;
  SymConst := N;
End;

Function PIntrinsic(Id : LongInt; Const Nm : String) : LongInt; Forward;

Procedure SymUse(K : LongInt);
Begin
  Sym^[K]^.Used := True;
End;

{ reference a un nom (variable, element, sous-chaine, appel) ; AsArg :
  argument effectif (un nom de procedure est alors permis) }
Function PNameRef(AsArg : Boolean) : LongInt;
Var Nm : String; Pos, S, N, M, NA, Id, K, First, Last, A : LongInt; P : PSym; St : TXState;
Begin
  Nm := XName; Pos := XTPos;
  NextX;
  S := LookName(Nm);
  If PMode = PM_CONST Then
  Begin
    If (S >= 0) And (Sym^[S]^.Kind = SY_PARAM) Then
    Begin
      N := SymConst(S);
      Nd^[N].Pos := Pos;
      If XTok = XT_LPAR Then
      Begin
        If Nd^[N].Typ = TY_CHAR Then Begin PNameRef := PSubstr(N); Exit; End;
      End;
      PNameRef := N;
      Exit;
    End;
    If (XTok = XT_LPAR) And ((S < 0) Or Not Sym^[S]^.IsExt) Then
    Begin
      Id := IntrLookup(Nm);
      If Id > 0 Then Begin PNameRef := PIntrinsic(Id, Nm); Exit; End;
    End;
    XNotConst := True;
    If XTok = XT_LPAR Then
    Begin
      K := MatchPar(XTPos, XLim);
      If K > 0 Then Begin XP := K + 1; NextX; End Else NextX;
    End;
    N := MkInt(1);
    Nd^[N].Pos := Pos;
    PNameRef := N;
    Exit;
  End;
  If XTok = XT_LPAR Then
  Begin
    If S >= 0 Then FixType(S);
    If (S >= 0) And (Sym^[S]^.Kind = SY_VAR) And (Sym^[S]^.NDim > 0) Then
    Begin
      { element de tableau }
      P := Sym^[S];
      SymUse(S);
      N := NewNode(N_ELEM, P^.Typ);
      Nd^[N].Sym := S;
      Nd^[N].Pos := Pos;
      If P^.Typ = TY_CHAR Then Nd^[N].Size := P^.CLen Else Nd^[N].Size := P^.Size;
      NextX;
      First := 0; Last := 0; NA := 0;
      Repeat
        A := PExpr;
        If Nd^[A].Typ <> TY_INT Then
        Begin
          If IsRealTy(Nd^[A].Typ) Then
          Begin
            WarnAtTxt(Nd^[A].Pos, 'indice non entier converti en INTEGER');
            A := MkConv(A, TY_INT);
          End
          Else If Not XErrFlag Then Begin ErrAtTxt(Nd^[A].Pos, 'indice entier attendu'); XErrFlag := True; End;
        End;
        If First = 0 Then First := A Else Nd^[Last].Next := A;
        Last := A;
        Inc(NA);
        If XErrFlag Then Break;
      Until Not XAccept(XT_COMMA);
      XExpect(XT_RPAR);
      If (NA <> P^.NDim) And Not XErrFlag Then
      Begin
        ErrAtTxt(Pos, 'nombre d''indices incorrect pour ' + Nm + ' (' + IStr(NA) + ' au lieu de ' + IStr(P^.NDim) + ')');
        XErrFlag := True;
      End;
      Nd^[N].L := First;
      Nd^[N].NArg := NA;
      If (XTok = XT_LPAR) And (P^.Typ = TY_CHAR) Then N := PSubstr(N);
      PNameRef := N;
      Exit;
    End;
    If (S >= 0) And (Sym^[S]^.Kind = SY_STFN) Then
    Begin
      N := NewNode(N_STFN, Sym^[S]^.Typ);
      Nd^[N].Sym := S;
      Nd^[N].Pos := Pos;
      If Sym^[S]^.Typ = TY_CHAR Then Nd^[N].Size := Sym^[S]^.CLen;
      Nd^[N].L := PArgList(NA);
      Nd^[N].NArg := NA;
      PNameRef := N;
      Exit;
    End;
    If ((S < 0) Or ((Sym^[S]^.Kind = SY_VAR) And (Sym^[S]^.NDim = 0))) And ParenHasColon Then
    Begin
      { sous-chaine d'une variable }
      If S < 0 Then S := AddSym(Nm, 0, 0);
      FixType(S);
      SymUse(S);
      N := NewNode(N_VAR, Sym^[S]^.Typ);
      Nd^[N].Sym := S;
      Nd^[N].Pos := Pos;
      Nd^[N].Size := Sym^[S]^.CLen;
      If Sym^[S]^.Typ <> TY_CHAR Then
      Begin
        ErrAtTxt(Pos, Nm + ' n''est pas une cha' + #140 + 'ne (sous-cha' + #140 + 'ne impossible)');
        XErrFlag := True;
      End;
      PNameRef := PSubstr(N);
      Exit;
    End;
    If (S < 0) Or (Not Sym^[S]^.IsExt And Not Sym^[S]^.IsDummy And (Sym^[S]^.Kind In [SY_VAR, SY_INTR]) And
       Not Sym^[S]^.IsFRes And Not Sym^[S]^.InCommon) Then
    Begin
      Id := IntrLookup(Nm);
      If Id > 0 Then Begin PNameRef := PIntrinsic(Id, Nm); Exit; End;
    End;
    { appel de fonction }
    If S < 0 Then
    Begin
      S := AddSym(Nm, 0, 0);
      If Sym^[S]^.Typ = TY_NONE Then
      Begin
        ErrAtTxt(Pos, 'fonction sans type (IMPLICIT NONE) : ' + Nm);
        XErrFlag := True;
      End;
    End;
    P := Sym^[S];
    If P^.Kind = SY_VAR Then
    Begin
      If P^.IsFRes Then
      Begin
        ErrAtTxt(Pos, 'appel r' + #130 + 'cursif de ' + Nm + ' (non permis en Fortran 77)');
        XErrFlag := True;
      End
      Else If (P^.Area <> AR_NONE) And Not P^.IsDummy Or P^.InCommon Or P^.DataInit Then
      Begin
        ErrAtTxt(Pos, Nm + ' est une variable, pas un tableau ni une fonction');
        XErrFlag := True;
      End;
      P^.Kind := SY_PROC;
    End;
    If P^.Kind = SY_INTR Then
    Begin
      Id := IntrLookup(Nm);
      If Id > 0 Then Begin PNameRef := PIntrinsic(Id, Nm); Exit; End;
    End;
    P^.CallUse := 2;
    SymUse(S);
    N := NewNode(N_CALL, P^.Typ);
    Nd^[N].Sym := S;
    Nd^[N].Pos := Pos;
    If P^.Typ = TY_CHAR Then Nd^[N].Size := P^.CLen;
    Nd^[N].L := PArgList(NA);
    Nd^[N].NArg := NA;
    PNameRef := N;
    Exit;
  End;
  { nom seul }
  If S < 0 Then
  Begin
    S := AddSym(Nm, 0, 0);
    TxtPos(Pos, Sym^[S]^.DeclLn, Sym^[S]^.DeclCl);
    If Sym^[S]^.Typ = TY_NONE Then
    Begin
      ErrAtTxt(Pos, 'nom non d' + #130 + 'clar' + #130 + ' (IMPLICIT NONE) : ' + Nm);
      XErrFlag := True;
      Sym^[S]^.Typ := TY_INT; Sym^[S]^.Size := 4; Sym^[S]^.TypeSet := True;
    End;
  End;
  FixType(S);
  P := Sym^[S];
  If P^.Kind = SY_PARAM Then
  Begin
    N := SymConst(S);
    Nd^[N].Pos := Pos;
    PNameRef := N;
    Exit;
  End;
  If (P^.Kind = SY_PROC) Or (P^.Kind = SY_INTR) Or P^.IsExt Then
  Begin
    If Not AsArg Then
    Begin
      ErrAtTxt(Pos, Nm + ' est une proc' + #130 + 'dure, pas une variable');
      XErrFlag := True;
    End;
    If P^.Kind = SY_VAR Then P^.Kind := SY_PROC;
    SymUse(S);
    N := NewNode(N_PROCNAME, P^.Typ);
    Nd^[N].Sym := S;
    Nd^[N].Pos := Pos;
    PNameRef := N;
    Exit;
  End;
  If P^.Kind = SY_STFN Then
  Begin
    ErrAtTxt(Pos, 'fonction-instruction ' + Nm + ' sans arguments');
    XErrFlag := True;
    PNameRef := MkInt(0);
    Exit;
  End;
  SymUse(S);
  N := NewNode(N_VAR, P^.Typ);
  Nd^[N].Sym := S;
  Nd^[N].Pos := Pos;
  If P^.Typ = TY_CHAR Then Nd^[N].Size := P^.CLen Else Nd^[N].Size := P^.Size;
  If P^.Typ = TY_INT Then Nd^[N].Size := P^.Size;
  PNameRef := N;
End;

Function PPrimary : LongInt;
Var N, A, B, T : LongInt; Pos : LongInt;
Begin
  Pos := XTPos;
  Case XTok Of
    XT_INT : Begin N := MkInt(XInt); Nd^[N].Pos := Pos; NextX; End;
    XT_REAL : Begin N := MkReal(TY_REAL, XReal); Nd^[N].Pos := Pos; NextX; End;
    XT_DBL : Begin N := MkReal(TY_DBL, XReal); Nd^[N].Pos := Pos; NextX; End;
    XT_LOG : Begin N := MkLogC(XSub); Nd^[N].Pos := Pos; NextX; End;
    XT_STR :
      Begin
        N := MkStr(XSOfs, XSLen); Nd^[N].Pos := Pos; NextX;
        If (XTok = XT_LPAR) And ParenHasColon Then N := PSubstr(N);
      End;
    XT_ID : N := PNameRef(False);
    XT_LPAR :
      Begin
        NextX;
        A := PExpr;
        If XAccept(XT_COMMA) Then
        Begin
          B := PExpr;
          XExpect(XT_RPAR);
          If Not IsNumTy(Nd^[A].Typ) Or Not IsNumTy(Nd^[B].Typ) Or IsCplxTy(Nd^[A].Typ) Or IsCplxTy(Nd^[B].Typ) Then
          Begin
            If Not XErrFlag Then ErrAtTxt(Pos, 'constante complexe : deux nombres attendus');
            XErrFlag := True;
            N := A;
          End
          Else
          Begin
            If (Nd^[A].Typ = TY_DBL) Or (Nd^[B].Typ = TY_DBL) Then T := TY_DCPLX Else T := TY_CPLX;
            If Nd^[A].IsC And Nd^[B].IsC Then N := MkCplxC(T, CVal(A), CVal(B))
            Else
            Begin
              If T = TY_DCPLX Then Begin A := MkConv(A, TY_DBL); B := MkConv(B, TY_DBL); End
              Else Begin A := MkConv(A, TY_REAL); B := MkConv(B, TY_REAL); End;
              N := NewNode(N_CPLX, T);
              Nd^[N].L := A; Nd^[N].R := B;
            End;
            Nd^[N].Pos := Pos;
          End;
        End
        Else
        Begin
          XExpect(XT_RPAR);
          If Nd^[A].IsC Then N := A
          Else
          Begin
            N := NewNode(N_PAREN, Nd^[A].Typ);
            Nd^[N].L := A;
            Nd^[N].Size := Nd^[A].Size;
            Nd^[N].Pos := Pos;
          End;
        End;
      End;
    XT_MINUS :
      Begin
        NextX;
        N := MkNeg(PPrimary);
      End;
    XT_PLUS :
      Begin
        NextX;
        N := PPrimary;
      End;
  Else
    If Not XErrFlag Then XErr('expression attendue au lieu de ''' + XTokName(XTok) + '''');
    XErrFlag := True;
    N := MkInt(0);
    If XTok <> XT_EOF Then NextX;
  End;
  PPrimary := N;
End;

Function PFactor : LongInt;
Var A, B : LongInt;
Begin
  A := PPrimary;
  If XTok = XT_POW Then
  Begin
    NextX;
    B := PFactor;
    A := MkBin(BO_POW, A, B);
  End;
  PFactor := A;
End;

Function PTerm : LongInt;
Var A, B, Op : LongInt;
Begin
  A := PFactor;
  While (XTok = XT_STAR) Or (XTok = XT_SLASH) Do
  Begin
    If XTok = XT_STAR Then Op := BO_MUL Else Op := BO_DIV;
    NextX;
    B := PFactor;
    A := MkBin(Op, A, B);
  End;
  PTerm := A;
End;

Function PArith : LongInt;
Var A, B, Op : LongInt; Neg : Boolean;
Begin
  Neg := False;
  If XTok = XT_MINUS Then Begin Neg := True; NextX; End
  Else If XTok = XT_PLUS Then NextX;
  A := PTerm;
  If Neg Then A := MkNeg(A);
  While (XTok = XT_PLUS) Or (XTok = XT_MINUS) Do
  Begin
    If XTok = XT_PLUS Then Op := BO_ADD Else Op := BO_SUB;
    NextX;
    B := PTerm;
    A := MkBin(Op, A, B);
  End;
  PArith := A;
End;

Function PCat : LongInt;
Var A, B : LongInt;
Begin
  A := PArith;
  While XTok = XT_CAT Do
  Begin
    NextX;
    B := PArith;
    A := MkCat(A, B);
  End;
  PCat := A;
End;

Function PRel : LongInt;
Var A, B, Cc : LongInt;
Begin
  A := PCat;
  If XTok = XT_REL Then
  Begin
    Cc := XSub;
    NextX;
    B := PCat;
    A := MkRel(Cc, A, B);
  End;
  PRel := A;
End;

Function PNot : LongInt;
Begin
  If XTok = XT_NOT Then
  Begin
    NextX;
    PNot := MkNot(PNot);
  End
  Else PNot := PRel;
End;

Function PAnd : LongInt;
Var A : LongInt;
Begin
  A := PNot;
  While XTok = XT_AND Do Begin NextX; A := MkLogOp(LO_AND, A, PNot); End;
  PAnd := A;
End;

Function POr : LongInt;
Var A : LongInt;
Begin
  A := PAnd;
  While XTok = XT_OR Do Begin NextX; A := MkLogOp(LO_OR, A, PAnd); End;
  POr := A;
End;

Function PExpr : LongInt;
Var A, Op : LongInt;
Begin
  A := POr;
  While (XTok = XT_EQV) Or (XTok = XT_NEQV) Do
  Begin
    If XTok = XT_EQV Then Op := LO_EQV Else Op := LO_NEQV;
    NextX;
    A := MkLogOp(Op, A, POr);
  End;
  PExpr := A;
End;

{ ---------------- fonctions intrinseques : typage et constantes ---------------- }

{ type des arguments d'une fonction generique }
Function IntrArgTy(Id, First : LongInt) : LongInt;
Var A, T : LongInt;
Begin
  T := INTR_ARG[Id];
  If T <> 0 Then Begin IntrArgTy := T; Exit; End;
  T := TY_NONE;
  A := First;
  While A <> 0 Do
  Begin
    If IsNumTy(Nd^[A].Typ) Then
    Begin
      If T = TY_NONE Then T := Nd^[A].Typ Else T := MixTy(T, Nd^[A].Typ);
    End
    Else T := Nd^[A].Typ;
    A := Nd^[A].Next;
  End;
  IntrArgTy := T;
End;

Function PIntrinsic(Id : LongInt; Const Nm : String) : LongInt;
Var N, NA, First, A, AT, RT, Fam, K, Pos, Prev : LongInt; Ok : Boolean; V, W : Double; S : String;
Begin
  Pos := XTPos;
  First := PArgList(NA);
  { forme specifique COMPLEX appliquee a un DOUBLE COMPLEX : variante CD (extension) }
  If (INTR_ARG[Id] = TY_CPLX) And (First <> 0) Then
    If Nd^[First].Typ = TY_DCPLX Then
    Begin
      If Nm = 'CONJG' Then K := IntrLookup('DCONJG')
      Else If Nm = 'AIMAG' Then K := IntrLookup('DIMAG')
      Else If (Length(Nm) > 1) And (Nm[1] = 'C') Then K := IntrLookup('CD' + Copy(Nm, 2, 30))
      Else K := 0;
      If K > 0 Then Id := K;
    End;
  Fam := INTR_FAM[Id];
  { nombre d'arguments }
  Case Fam Of
    F_MOD, F_SIGN, F_DIM, F_DPROD, F_ATAN2, F_INDEX, F_LEX, F_IAND, F_IOR, F_IEOR, F_ISHFT,
    F_IBSET, F_IBCLR, F_BTEST, F_LSHIFT, F_RSHIFT : K := 2;
    F_ISHFTC, F_IBITS : K := 3;
    F_MAX, F_MIN : K := -2;
    F_CMPLX, F_DCMPLX : K := -1;
  Else
    K := 1;
  End;
  If ((K > 0) And (NA <> K)) Or ((K = -2) And (NA < 2)) Or ((K = -1) And ((NA < 1) Or (NA > 2))) Then
  Begin
    If Not XErrFlag Then
      ErrAtTxt(Pos, 'nombre d''arguments incorrect pour ' + Nm);
    XErrFlag := True;
    PIntrinsic := MkInt(0);
    Exit;
  End;
  AT := IntrArgTy(Id, First);
  If (INTR_ARG[Id] = 0) And Not (Fam In [F_INT, F_REAL, F_DBLE, F_CMPLX, F_DCMPLX]) Then
  Begin
    { generique : tous les arguments au type commun }
    A := First; Prev := 0;
    While A <> 0 Do
    Begin
      If IsNumTy(Nd^[A].Typ) And IsNumTy(AT) And (Nd^[A].Typ <> AT) Then
      Begin
        K := MkConv(A, AT);
        Nd^[K].Next := Nd^[A].Next;
        If Prev = 0 Then First := K Else Nd^[Prev].Next := K;
        A := K;
      End;
      Prev := A;
      A := Nd^[A].Next;
    End;
  End;
  { controle du type des arguments }
  A := First;
  While A <> 0 Do
  Begin
    If Fam In [F_INT, F_REAL, F_DBLE, F_CMPLX, F_DCMPLX] Then
      Ok := IsNumTy(Nd^[A].Typ)
    Else If INTR_ARG[Id] <> 0 Then
    Begin
      Ok := (Nd^[A].Typ = INTR_ARG[Id]);
      If Not Ok And IsNumTy(Nd^[A].Typ) And IsNumTy(INTR_ARG[Id]) And Not ((Fam = F_ICHAR) Or (Fam = F_CHAR)) Then
      Begin
        { argument d'un autre type pour une fonction specifique : erreur }
        Ok := False;
      End;
    End
    Else Ok := IsNumTy(Nd^[A].Typ);
    If (Fam In [F_ABS, F_SIGN, F_DIM, F_MOD, F_MAX, F_MIN, F_AINT, F_ANINT, F_NINT]) And IsCplxTy(Nd^[A].Typ) And (Fam <> F_ABS) Then Ok := False;
    If (Fam In [F_ATAN2]) And Not IsRealTy(Nd^[A].Typ) Then Ok := False;
    If (Fam = F_MATH) And (Nd^[A].Typ = TY_INT) Then Ok := False;
    If Not Ok Then
    Begin
      If Not XErrFlag Then
        ErrAtTxt(Nd^[A].Pos, 'argument de type ' + TyName(Nd^[A].Typ, 4) + ' incorrect pour ' + Nm);
      XErrFlag := True;
      PIntrinsic := MkInt(0);
      Exit;
    End;
    A := Nd^[A].Next;
  End;
  RT := INTR_RES[Id];
  If RT = 0 Then
  Begin
    RT := AT;
    If (Fam = F_ABS) And IsCplxTy(AT) Then
    Begin
      If AT = TY_DCPLX Then RT := TY_DBL Else RT := TY_REAL;
    End;
  End;
  If (Fam = F_REAL) And (Id = 4) And (Nd^[First].Typ = TY_DCPLX) Then RT := TY_DBL;
  If (Fam = F_MATH) And IsCplxTy(AT) And (INTR_ARG[Id] = 0) Then RT := AT;
  { constantes }
  If Nd^[First].IsC And ((Nd^[First].Next = 0) Or Nd^[Nd^[First].Next].IsC) And
     ((Nd^[First].Next = 0) Or (Nd^[Nd^[First].Next].Next = 0)) Then
  Begin
    N := -1;
    A := Nd^[First].Next;
    Case Fam Of
      F_INT, F_REAL, F_DBLE :
        If (Fam <> F_INT) Or Not IsCplxTy(Nd^[First].Typ) Then N := MkConv(First, RT);
      F_ICHAR : If Nd^[First].CSLen >= 1 Then N := MkInt(StrPool.P^[Nd^[First].CSOfs]);
      F_CHAR :
        If (Nd^[First].CI >= 0) And (Nd^[First].CI <= 255) Then
        Begin
          N := MkStr(StrPool.Len, 1);
          BufB(StrPool, Nd^[First].CI);
        End;
      F_LEN : N := MkInt(Nd^[First].CSLen);
      F_ABS :
        If AT = TY_INT Then N := MkInt(Abs(Nd^[First].CI))
        Else If IsRealTy(AT) Then N := MkReal(RT, DAbs(Nd^[First].CR));
      F_MOD :
        If (AT = TY_INT) And (A <> 0) And (Nd^[A].CI <> 0) Then N := MkInt(Nd^[First].CI Mod Nd^[A].CI);
      F_MAX, F_MIN :
        If (AT = TY_INT) And (A <> 0) Then
        Begin
          If (Fam = F_MAX) = (Nd^[First].CI >= Nd^[A].CI) Then N := MkConv(First, RT) Else N := MkConv(A, RT);
        End
        Else If IsRealTy(AT) And (A <> 0) Then
        Begin
          If (Fam = F_MAX) = (Nd^[First].CR >= Nd^[A].CR) Then N := MkConv(First, RT) Else N := MkConv(A, RT);
        End;
      F_NINT :
        Begin
          V := Nd^[First].CR;
          If V >= 0 Then V := V + 0.5 Else V := V - 0.5;
          K := DblToInt(V, Ok);
          If Ok Then N := MkInt(K);
        End;
      F_MATH :
        If IsRealTy(AT) Then
        Begin
          V := Nd^[First].CR;
          Case INTR_MID[Id] Of
            1 : If V >= 0 Then N := MkReal(RT, Sqrt(V));
            2 : If (V < 700.0) And (V > -700.0) Then N := MkReal(RT, Exp(V));
            3 : If V > 0 Then N := MkReal(RT, Ln(V));
            4 : If V > 0 Then N := MkReal(RT, Ln(V) / Ln(10.0));
            5 : If DAbs(V) < 1.0E15 Then N := MkReal(RT, Sin(V));
            6 : If DAbs(V) < 1.0E15 Then N := MkReal(RT, Cos(V));
            10 : N := MkReal(RT, ArcTan(V));
          End;
        End;
      F_ATAN2 :
        Begin
          V := Nd^[First].CR; W := Nd^[A].CR;
          If (W > 0) And SafeDiv(V, W) Then N := MkReal(RT, ArcTan(V / W));
        End;
    End;
    If N >= 0 Then
    Begin
      Nd^[N].Pos := Pos;
      PIntrinsic := N;
      Exit;
    End;
  End;
  If PMode = PM_CONST Then XNotConst := True;
  N := NewNode(N_INTR, RT);
  Nd^[N].Sub := Id;
  Nd^[N].L := First;
  Nd^[N].NArg := NA;
  Nd^[N].X3 := AT;
  Nd^[N].Pos := Pos;
  If RT = TY_CHAR Then Nd^[N].Size := 1;
  PIntrinsic := N;
End;

{ expression constante entiere (PARAMETER, bornes, longueurs) }
Function ConstIntExpr(Var V : LongInt) : Boolean;
Var N, SM : LongInt;
Begin
  SM := PMode;
  PMode := PM_CONST;
  XNotConst := False;
  N := PExpr;
  PMode := SM;
  ConstIntExpr := False;
  V := 0;
  If XNotConst Or Not Nd^[N].IsC Then Exit;
  If Nd^[N].Typ <> TY_INT Then Exit;
  V := Nd^[N].CI;
  ConstIntExpr := True;
End;
{ ==================================================================== }
{ Partie 16 - Fortran 77 : premiere passe (declarations)                }
{ ==================================================================== }
{ Chaque unite (PROGRAM, SUBROUTINE, FUNCTION, BLOCK DATA) est lue une  }
{ premiere fois : en-tete, IMPLICIT, types, DIMENSION, COMMON,         }
{ EQUIVALENCE, PARAMETER, EXTERNAL, INTRINSIC, SAVE, ENTRY, FORMAT,     }
{ fonctions-instruction ; les noms cibles des DATA sont marques. Les   }
{ instructions executables sont parcourues pour relever les            }
{ sous-programmes appeles (recherche de NOM.F a cote du source).        }
{ ==================================================================== }

Var
  ComItU, ComItB, ComItS : PLongArr;     { membres des COMMON dans l'ordre }
  ComItCnt, ComItCap1, ComItCap2, ComItCap3 : LongInt;
  EqSt : PLongArr;                        { instructions EQUIVALENCE }
  EqStU : PLongArr;
  EqCnt, EqCap1, EqCap2 : LongInt;
  CurEntry : LongInt;

Procedure ComItAdd(U, B, S : LongInt);
Begin
  If ComItCnt >= ComItCap1 Then Grow(Pointer(ComItU), ComItCap1, ComItCnt + 1, 4);
  If ComItCnt >= ComItCap2 Then Grow(Pointer(ComItB), ComItCap2, ComItCnt + 1, 4);
  If ComItCnt >= ComItCap3 Then Grow(Pointer(ComItS), ComItCap3, ComItCnt + 1, 4);
  ComItU^[ComItCnt] := U; ComItB^[ComItCnt] := B; ComItS^[ComItCnt] := S;
  Inc(ComItCnt);
End;

{ debut et fin du texte d'une instruction apres son mot clef }
Procedure StBegin(St : LongInt);
Begin
  CurSt := St;
  XErrFlag := False;
  NdCnt := 0;
  XBegin(Stm^[St].Ofs + Stm^[St].KwLen, Stm^[St].Ofs + Stm^[St].Len);
End;

{ ---------------- specification de type ---------------- }

{ type au niveau des caracteres (I : debut, rend la position suivante) }
Var TsWarnPos : LongInt;

{ avertissement d'une specification de type (une fois par position) }
Procedure TsWarn(P : LongInt; Const M : String);
Begin
  If P = TsWarnPos Then Exit;
  TsWarnPos := P;
  WarnAtTxt(P, M);
End;

Function TypeSpecAt(I, Lim : LongInt; Var T, Sz, CL : LongInt) : LongInt;
Var K, V, E : LongInt; Ok : Boolean;
Begin
  K := TypeKwLen(I, Lim);
  CL := 1;
  If TxtIs(I, Lim, 'INTEGER') Then Begin T := TY_INT; Sz := 4; End
  Else If TxtIs(I, Lim, 'REAL') Then Begin T := TY_REAL; Sz := 4; End
  Else If TxtIs(I, Lim, 'DOUBLEPRECISION') Then Begin T := TY_DBL; Sz := 8; End
  Else If TxtIs(I, Lim, 'DOUBLECOMPLEX') Then Begin T := TY_DCPLX; Sz := 16; End
  Else If TxtIs(I, Lim, 'COMPLEX') Then Begin T := TY_CPLX; Sz := 8; End
  Else If TxtIs(I, Lim, 'LOGICAL') Then Begin T := TY_LOG; Sz := 4; End
  Else If TxtIs(I, Lim, 'CHARACTER') Then Begin T := TY_CHAR; Sz := 1; End
  Else If TxtIs(I, Lim, 'BYTE') Then Begin T := TY_INT; Sz := 1; End
  Else Begin T := TY_NONE; Sz := 0; TypeSpecAt := I; Exit; End;
  I := I + K;
  If (I < Lim) And (StTxt.P^[I] = Ord('*')) And (T <> TY_DBL) And (T <> TY_DCPLX) Then
  Begin
    Inc(I);
    If (I < Lim) And IsDig(StTxt.P^[I]) Then
    Begin
      V := 0;
      While (I < Lim) And IsDig(StTxt.P^[I]) Do Begin If V < 100000 Then V := V * 10 + StTxt.P^[I] - 48; Inc(I); End;
    End
    Else If (I < Lim) And (StTxt.P^[I] = Ord('(')) Then
    Begin
      E := MatchPar(I, Lim);
      If E < 0 Then Begin ErrAtTxt(I, ''')'' attendu'); TypeSpecAt := Lim; Exit; End;
      If TxtEq(I, E + 1, '(*)') Then V := -1
      Else
      Begin
        XBegin(I + 1, E);
        Ok := ConstIntExpr(V);
        If Not Ok Then Begin ErrAtTxt(I, 'longueur constante attendue'); V := 1; End;
        XLim := Stm^[CurSt].Ofs + Stm^[CurSt].Len;
      End;
      I := E + 1;
    End
    Else
    Begin
      ErrAtTxt(I, 'longueur attendue apr' + #138 + 's *');
      V := Sz;
    End;
    If T = TY_CHAR Then
    Begin
      If V = 0 Then Begin ErrAtTxt(I - 1, 'longueur nulle'); V := 1; End;
      CL := V; Sz := V;
    End
    Else
    Begin
      Case T Of
        TY_INT :
          If V = 8 Then
          Begin
            TsWarn(I - 1, 'INTEGER*8 non pris en charge : INTEGER*4 utilis' + #130);
            V := 4;
          End
          Else If (V <> 1) And (V <> 2) And (V <> 4) Then Begin ErrAtTxt(I - 1, 'INTEGER*' + IStr(V) + ' inconnu'); V := 4; End;
        TY_LOG : If (V <> 1) And (V <> 2) And (V <> 4) Then Begin ErrAtTxt(I - 1, 'LOGICAL*' + IStr(V) + ' inconnu'); V := 4; End;
        TY_REAL :
          Begin
            If V = 8 Then T := TY_DBL
            Else If V = 16 Then Begin TsWarn(I - 1, 'REAL*16 : DOUBLE PRECISION utilis' + #130); T := TY_DBL; V := 8; End
            Else If V <> 4 Then Begin ErrAtTxt(I - 1, 'REAL*' + IStr(V) + ' inconnu'); V := 4; End;
          End;
        TY_CPLX :
          Begin
            If V = 16 Then T := TY_DCPLX
            Else If V = 32 Then Begin TsWarn(I - 1, 'COMPLEX*32 : DOUBLE COMPLEX utilis' + #130); T := TY_DCPLX; V := 16; End
            Else If V <> 8 Then Begin ErrAtTxt(I - 1, 'COMPLEX*' + IStr(V) + ' inconnu'); V := 8; End;
          End;
      End;
      Sz := V;
    End;
  End;
  If T = TY_CHAR Then Sz := CL;
  TypeSpecAt := I;
End;

{ ---------------- dimensions ---------------- }

Function ParseBound(Var V, X : LongInt; Var IsStar : Boolean) : Boolean;
Var P0 : LongInt;
Begin
  IsStar := False;
  X := 0; V := 1;
  ParseBound := True;
  If (XTok = XT_STAR) Then
  Begin
    IsStar := True;
    NextX;
    Exit;
  End;
  P0 := XTPos;
  If Not ConstIntExpr(V) Then
  Begin
    X := DefAdd(CurSt, P0, XTPos);
    V := 1;
  End;
End;

{ (d1, ..., dn) apres le nom du symbole K }
Procedure ParseDims(K : LongInt);
Var P : PSym; N, Lo, Hi, LoX, HiX : LongInt; St1, St2 : Boolean;
Begin
  P := Sym^[K];
  If P^.NDim > 0 Then ErrAtTxt(XTPos, 'dimensions de ' + P^.Name + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + 'es');
  XExpect(XT_LPAR);
  N := 0;
  Repeat
    Inc(N);
    If N > MAXDIM Then Begin XErr('plus de 7 dimensions'); Break; End;
    ParseBound(Hi, HiX, St2);
    Lo := 1; LoX := 0;
    If XAccept(XT_COLON) Then
    Begin
      If St2 Then XErr('borne inf' + #130 + 'rieure * impossible');
      Lo := Hi; LoX := HiX;
      ParseBound(Hi, HiX, St2);
    End;
    P^.DLo[N] := Lo; P^.DLoX[N] := LoX;
    P^.DHi[N] := Hi; P^.DHiX[N] := HiX;
    If (LoX <> 0) Or (HiX <> 0) Then P^.Adjustable := True;
    If St2 Then
    Begin
      P^.AssumedSz := True;
      P^.DHi[N] := Lo;
    End;
    If (LoX = 0) And (HiX = 0) And Not St2 And (Hi < Lo) Then
      XErr('dimension ' + IStr(N) + ' de ' + P^.Name + ' : borne sup' + #130 + 'rieure < borne inf' + #130 + 'rieure');
    If XErrFlag Then Break;
    If XTok = XT_COMMA Then
      If P^.AssumedSz Then XErr('* seulement pour la derni' + #138 + 're dimension');
  Until Not XAccept(XT_COMMA);
  XExpect(XT_RPAR);
  P^.NDim := N;
End;

{ longueur *n d'une entite CHARACTER (apres le nom) }
Function EntityLen(Var CL : LongInt) : Boolean;
Var V : LongInt;
Begin
  EntityLen := False;
  If XTok <> XT_STAR Then Exit;
  NextX;
  EntityLen := True;
  If XTok = XT_INT Then Begin CL := XInt; NextX; End
  Else If XTok = XT_LPAR Then
  Begin
    NextX;
    If XTok = XT_STAR Then Begin NextX; CL := -1; End
    Else
    Begin
      If Not ConstIntExpr(V) Then Begin XErr('longueur constante attendue'); V := 1; End;
      CL := V;
    End;
    XExpect(XT_RPAR);
  End
  Else XErr('longueur attendue apr' + #138 + 's *');
  If CL = 0 Then Begin XErr('longueur nulle'); CL := 1; End;
End;

Procedure SetSymType(K, T, Sz, CL : LongInt);
Var P : PSym;
Begin
  P := Sym^[K];
  If P^.TypeSet Then
  Begin
    ErrAtTxt(XTPos, 'type de ' + P^.Name + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130);
    Exit;
  End;
  If P^.Kind = SY_PARAM Then
  Begin
    ErrAtTxt(XTPos, 'type de ' + P^.Name + ' d' + #130 + 'clar' + #130 + ' apr' + #138 + 's PARAMETER');
    Exit;
  End;
  P^.TypeSet := True;
  P^.Typ := T;
  P^.CLen := CL;
  If T = TY_CHAR Then P^.Size := CL Else P^.Size := Sz;
End;

{ ---------------- en-tetes ---------------- }

{ arguments muets d'un en-tete ou d'un ENTRY : (a, b, *) }
Procedure DummyList(Pr : LongInt);
Var K, N, NS : LongInt; Nm : String;
Begin
  Prc^[Pr]^.ArgFirst := IntLCnt;
  N := 0; NS := 0;
  If XTok = XT_LPAR Then
  Begin
    NextX;
    If XTok <> XT_RPAR Then
      Repeat
        If XTok = XT_STAR Then
        Begin
          NextX;
          IntAdd(-1);
          Inc(NS);
          UF^[CU]^.HasAlt := True;
          If UF^[CU]^.Kind <> UK_SUB Then XErr('retour secondaire (*) seulement dans une SUBROUTINE');
        End
        Else
        Begin
          Nm := XExpectId;
          If Nm = '' Then Break;
          K := GetSym(Nm, 0, 0);
          TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
          If Sym^[K]^.IsFRes Then XErr(Nm + ' : nom de la fonction utilis' + #130 + ' comme argument');
          Sym^[K]^.IsDummy := True;
          IntAdd(K);
          Inc(N);
        End;
      Until Not XAccept(XT_COMMA);
    XExpect(XT_RPAR);
  End;
  Prc^[Pr]^.NArg := N;
  Prc^[Pr]^.NStar := NS;
  Prc^[Pr]^.ArgCnt := N + NS;
End;

Function DefineProc(Const Nm : String; Kind : LongInt) : LongInt;
Var Pr : LongInt; Ln, Cl : LongInt;
Begin
  Pr := GetProc(Nm);
  TxtPos(Stm^[CurSt].Ofs, Ln, Cl);
  If Prc^[Pr]^.Defined Then
  Begin
    ErrorAt(Stm^[CurSt].Ln, Stm^[CurSt].Cl, Nm + ' d' + #130 + 'fini deux fois (premi' + #138 + 're d' + #130 + 'finition : ' + PosText(Prc^[Pr]^.DefLn, Prc^[Pr]^.DefCl) + ')');
  End;
  Prc^[Pr]^.Defined := True;
  Prc^[Pr]^.DefLn := Stm^[CurSt].Ln; Prc^[Pr]^.DefCl := Stm^[CurSt].Cl;
  Prc^[Pr]^.Kind := Kind;
  Prc^[Pr]^.UnitNo := CU;
  If UF^[CU]^.ProcFirst < 0 Then UF^[CU]^.ProcFirst := Pr;
  DefineProc := Pr;
End;

{ fonction : symbole du resultat }
Procedure FuncResult(Pr : LongInt; Const Nm : String; T, Sz, CL : LongInt);
Var K : LongInt;
Begin
  K := GetSym(Nm, Stm^[CurSt].Ln, Stm^[CurSt].Cl);
  Sym^[K]^.IsFRes := True;
  If T <> TY_NONE Then SetSymType(K, T, Sz, CL);
  Sym^[K]^.ProcNo := Pr;
  If UF^[CU]^.ResSym < 0 Then UF^[CU]^.ResSym := K;
End;

{ ---------------- instructions de declaration ---------------- }

Procedure DoImplicit;
Var T, Sz, CL, I, E, A, B, C : LongInt; Ok : Boolean;
Begin
  I := XS;
  While I < XLim Do
  Begin
    I := TypeSpecAt(I, XLim, T, Sz, CL);
    If T = TY_NONE Then Begin ErrAtTxt(I, 'type attendu dans IMPLICIT'); Exit; End;
    If CL < 0 Then Begin ErrAtTxt(I, 'IMPLICIT CHARACTER*(*) impossible'); CL := 1; End;
    If (I >= XLim) Or (StTxt.P^[I] <> Ord('(')) Then Begin ErrAtTxt(I, '''('' attendu'); Exit; End;
    E := MatchPar(I, XLim);
    If E < 0 Then Begin ErrAtTxt(I, ''')'' attendu'); Exit; End;
    Inc(I);
    While I < E Do
    Begin
      A := StTxt.P^[I] - Ord('A');
      If (A < 0) Or (A > 25) Then Begin ErrAtTxt(I, 'lettre attendue'); Exit; End;
      B := A;
      Inc(I);
      If (I < E) And (StTxt.P^[I] = Ord('-')) Then
      Begin
        Inc(I);
        B := StTxt.P^[I] - Ord('A');
        If (B < A) Or (B > 25) Then Begin ErrAtTxt(I, 'intervalle de lettres incorrect'); Exit; End;
        Inc(I);
      End;
      For C := A To B Do
      Begin
        UF^[CU]^.ImTyp[C] := T;
        UF^[CU]^.ImSize[C] := Sz;
        UF^[CU]^.ImCLen[C] := CL;
      End;
      If (I < E) And (StTxt.P^[I] = Ord(',')) Then Inc(I)
      Else If I < E Then Begin ErrAtTxt(I, ''','' attendue'); Exit; End;
    End;
    I := E + 1;
    If (I < XLim) And (StTxt.P^[I] = Ord(',')) Then Inc(I);
  End;
  UF^[CU]^.ImpNone := False;
End;

Procedure DoParameterItem; Forward;

{ declaration de type : type [*n] [,] [::] liste }
Procedure DoTypeDecl;
Var T, Sz, CL, CL2, I, K : LongInt; Nm : String;
Begin
  I := TypeSpecAt(XS, XLim, T, Sz, CL);
  If (I < XLim) And (StTxt.P^[I] = Ord(',')) Then Inc(I);
  If TxtIs(I, XLim, '::') Then I := I + 2;
  XBegin(I, XLim);
  Repeat
    Nm := XExpectId;
    If Nm = '' Then Exit;
    K := GetSym(Nm, 0, 0);
    TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
    CL2 := CL;
    EntityLen(CL2);
    If XTok = XT_LPAR Then ParseDims(K);
    EntityLen(CL2);
    If (CL2 <> CL) And (T <> TY_CHAR) Then
    Begin
      { REAL A*8 : taille propre a l'entite }
      Case T Of
        TY_INT : If (CL2 = 1) Or (CL2 = 2) Or (CL2 = 4) Then Sz := CL2;
        TY_REAL : If CL2 = 8 Then T := TY_DBL;
        TY_CPLX : If CL2 = 16 Then T := TY_DCPLX;
        TY_LOG : If (CL2 = 1) Or (CL2 = 2) Or (CL2 = 4) Then Sz := CL2;
      End;
      SetSymType(K, T, TySize(T), 1);
      If T = TY_INT Then Sym^[K]^.Size := Sz;
      If T = TY_LOG Then Sym^[K]^.Size := Sz;
      TypeSpecAt(XS, XLim, T, Sz, CL);
    End
    Else SetSymType(K, T, Sz, CL2);
    If XTok = XT_EQ Then
    Begin
      { extension : INTEGER :: N = 10 -> constante nommee }
      XP := XTPos;
      XBegin(XTPos, XLim);
      XP := XTPos;
      XErr('initialisation dans une d' + #130 + 'claration : utiliser PARAMETER ou DATA');
      Exit;
    End;
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
  XExpectEnd;
End;

Procedure DoDimension;
Var K : LongInt; Nm : String;
Begin
  Repeat
    Nm := XExpectId;
    If Nm = '' Then Exit;
    K := GetSym(Nm, 0, 0);
    TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
    If XTok <> XT_LPAR Then Begin XErr('''('' attendu apr' + #138 + 's ' + Nm); Exit; End;
    ParseDims(K);
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
  XExpectEnd;
End;

Procedure DoCommon;
Var B, K : LongInt; Nm : String; Ln, Cl : LongInt;
Begin
  B := -1;
  Repeat
    If XTok = XT_CAT Then
    Begin
      NextX;
      B := GetCom('', 0, 0);
    End
    Else If XTok = XT_SLASH Then
    Begin
      NextX;
      If XTok = XT_SLASH Then Begin NextX; B := GetCom('', 0, 0); End
      Else
      Begin
        TxtPos(XTPos, Ln, Cl);
        Nm := XExpectId;
        XExpect(XT_SLASH);
        B := GetCom(Nm, Ln, Cl);
      End;
    End
    Else If B < 0 Then B := GetCom('', 0, 0);
    { liste }
    Repeat
      If XTok <> XT_ID Then Break;
      Nm := XName;
      NextX;
      K := GetSym(Nm, 0, 0);
      TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
      If Sym^[K]^.InCommon Then XErr(Nm + ' est d' + #130 + 'j' + #133 + ' dans un COMMON');
      If Sym^[K]^.IsDummy Then XErr('argument muet ' + Nm + ' dans un COMMON');
      If Sym^[K]^.Kind = SY_PARAM Then XErr('constante ' + Nm + ' dans un COMMON');
      Sym^[K]^.InCommon := True;
      Sym^[K]^.ComBlk := B;
      If XTok = XT_LPAR Then ParseDims(K);
      ComItAdd(CU, B, K);
      If XErrFlag Then Exit;
      If XTok = XT_COMMA Then
      Begin
        NextX;
        If (XTok = XT_SLASH) Or (XTok = XT_CAT) Then Break;
      End
      Else Break;
    Until False;
    If XErrFlag Then Exit;
  Until (XTok <> XT_SLASH) And (XTok <> XT_CAT);
  XExpectEnd;
End;

Procedure DoParameterItem;
Var Nm : String; K, N, SM : LongInt; P : PSym;
Begin
  Nm := XExpectId;
  If Nm = '' Then Exit;
  K := GetSym(Nm, 0, 0);
  TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
  XExpect(XT_EQ);
  SM := PMode;
  PMode := PM_CONST;
  XNotConst := False;
  N := PExpr;
  PMode := SM;
  If XErrFlag Then Exit;
  P := Sym^[K];
  If XNotConst Or Not Nd^[N].IsC Then Begin ErrAtTxt(Nd^[N].Pos, 'expression constante attendue pour ' + Nm); Exit; End;
  If P^.Kind = SY_PARAM Then Begin ErrAtTxt(Nd^[N].Pos, 'constante ' + Nm + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'finie'); Exit; End;
  If P^.Used Or P^.InCommon Or P^.IsDummy Or (P^.NDim > 0) Then Begin ErrAtTxt(Nd^[N].Pos, Nm + ' ne peut pas ' + #136 + 'tre une constante'); Exit; End;
  FixType(K);
  If P^.Typ = TY_NONE Then
  Begin
    { IMPLICIT NONE : type de la valeur }
    P^.Typ := Nd^[N].Typ; P^.Size := TySize(P^.Typ); P^.CLen := Nd^[N].CSLen;
  End;
  If (P^.Typ = TY_CHAR) <> (Nd^[N].Typ = TY_CHAR) Then Begin ErrAtTxt(Nd^[N].Pos, 'type de la valeur incompatible avec ' + Nm); Exit; End;
  If (P^.Typ = TY_LOG) <> (Nd^[N].Typ = TY_LOG) Then Begin ErrAtTxt(Nd^[N].Pos, 'type de la valeur incompatible avec ' + Nm); Exit; End;
  If P^.Typ = TY_CHAR Then
  Begin
    If P^.CLen < 0 Then P^.CLen := Nd^[N].CSLen;
    P^.CSOfs := StrPool.Len;
    P^.CSLen := P^.CLen;
    For SM := 0 To P^.CLen - 1 Do
      If SM < Nd^[N].CSLen Then BufB(StrPool, StrPool.P^[Nd^[N].CSOfs + SM]) Else BufB(StrPool, 32);
    P^.Size := P^.CLen;
  End
  Else If P^.Typ = TY_LOG Then P^.CI := Nd^[N].CI
  Else
  Begin
    N := MkConv(N, P^.Typ);
    P^.CI := Nd^[N].CI; P^.CR := Nd^[N].CR; P^.CIm := Nd^[N].CIm;
  End;
  P^.Kind := SY_PARAM;
  P^.TypeSet := True;
End;

Procedure DoParameter;
Var Paren : Boolean;
Begin
  Paren := XAccept(XT_LPAR);
  Repeat
    DoParameterItem;
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
  If Paren Then XExpect(XT_RPAR);
  XExpectEnd;
End;

Procedure DoExternal(Intr : Boolean);
Var Nm : String; K : LongInt;
Begin
  Repeat
    Nm := XExpectId;
    If Nm = '' Then Exit;
    K := GetSym(Nm, 0, 0);
    TxtPos(XTPos, Sym^[K]^.DeclLn, Sym^[K]^.DeclCl);
    If Intr Then
    Begin
      If IntrLookup(Nm) = 0 Then XErr(Nm + ' n''est pas une fonction intrins' + #138 + 'que')
      Else Sym^[K]^.Kind := SY_INTR;
    End
    Else
    Begin
      If Sym^[K]^.IsExt Then XErr(Nm + ' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' EXTERNAL');
      Sym^[K]^.IsExt := True;
      Sym^[K]^.Kind := SY_PROC;
    End;
  Until Not XAccept(XT_COMMA);
  XExpectEnd;
End;

Procedure DoSave;
Var Nm : String; K : LongInt;
Begin
  If XTok = XT_EOF Then Exit;
  Repeat
    If XTok = XT_SLASH Then
    Begin
      NextX;
      Nm := XExpectId;
      XExpect(XT_SLASH);
    End
    Else
    Begin
      Nm := XExpectId;
      If Nm = '' Then Exit;
      K := GetSym(Nm, 0, 0);
      Sym^[K]^.Saved := True;
      If Sym^[K]^.IsDummy Then XErr('SAVE d''un argument muet : ' + Nm);
    End;
  Until Not XAccept(XT_COMMA);
  XExpectEnd;
End;

{ cibles d'une liste DATA (marquage seulement) }
Procedure DataMarkItem;
Var Nm : String; K, E : LongInt;
Begin
  If XTok = XT_LPAR Then
  Begin
    { boucle implicite : ( liste , i = e1, e2 [, e3] ) }
    E := MatchPar(XTPos, XLim);
    If E < 0 Then Begin XErr(''')'' attendu'); Exit; End;
    NextX;
    Repeat
      If (XTok = XT_ID) And (TC(XP) = Ord('=')) Then Break;
      DataMarkItem;
      If XErrFlag Then Exit;
    Until Not XAccept(XT_COMMA);
    XP := E + 1;
    NextX;
    Exit;
  End;
  Nm := XExpectId;
  If Nm = '' Then Exit;
  K := GetSym(Nm, 0, 0);
  If Sym^[K]^.IsDummy Then XErr('DATA pour l''argument muet ' + Nm);
  If Sym^[K]^.Kind = SY_PARAM Then XErr('DATA pour la constante ' + Nm);
  Sym^[K]^.DataInit := True;
  While XTok = XT_LPAR Do
  Begin
    E := MatchPar(XTPos, XLim);
    If E < 0 Then Begin XErr(''')'' attendu'); Exit; End;
    XP := E + 1;
    NextX;
  End;
End;

Procedure DoDataMark;
Begin
  Repeat
    Repeat
      DataMarkItem;
      If XErrFlag Then Exit;
    Until Not XAccept(XT_COMMA);
    If XTok <> XT_SLASH Then Begin XErr('''/'' attendu dans DATA'); Exit; End;
    { valeurs : jusqu'au / suivant }
    While (XP < XLim) And (TC(XP) <> Ord('/')) Do
    Begin
      If (TC(XP) = Ord('''')) Or (TC(XP) = Ord('"')) Then
      Begin
        NextX;
        Continue;
      End;
      Inc(XP);
    End;
    If XP >= XLim Then Begin XErr('''/'' final attendu dans DATA'); Exit; End;
    Inc(XP);
    NextX;
    XAccept(XT_COMMA);
  Until XTok = XT_EOF;
End;

{ fonction-instruction : nom(a, b) = expression }
Procedure DoStFn(K : LongInt);
Var P : PSym; Nm : String; D, Q, N : LongInt;
Begin
  P := Sym^[K];
  P^.Kind := SY_STFN;
  FixType(K);
  P^.SFStmt := CurSt;
  NextX;
  XExpect(XT_LPAR);
  P^.SFArg0 := IntLCnt;
  N := 0;
  If XTok <> XT_RPAR Then
    Repeat
      Nm := XExpectId;
      If Nm = '' Then Exit;
      { muet : symbole cache (le type est celui du nom dans l'unite) }
      D := AddSym('#' + Nm, 0, 0);
      Q := FindSym(Nm);
      Sym^[D]^.Name := '#' + Nm;
      ImplicitOf(Nm, Sym^[D]^.Typ, Sym^[D]^.Size, Sym^[D]^.CLen);
      If (Q >= 0) And Sym^[Q]^.TypeSet Then
      Begin
        Sym^[D]^.Typ := Sym^[Q]^.Typ; Sym^[D]^.Size := Sym^[Q]^.Size; Sym^[D]^.CLen := Sym^[Q]^.CLen;
      End;
      If Sym^[D]^.Typ = TY_CHAR Then Sym^[D]^.Size := Sym^[D]^.CLen;
      Sym^[D]^.TypeSet := True;
      Sym^[D]^.SFStmt := 1;           { muet de fonction-instruction }
      IntAdd(D);
      IntAdd(0);                      { nom : indice dans StrPool (ci-dessous) }
      IntL^[IntLCnt - 1] := StrPool.Len;
      BufB(StrPool, Length(Nm));
      BufStr(StrPool, Nm);
      Inc(N);
    Until Not XAccept(XT_COMMA);
  XExpect(XT_RPAR);
  P^.SFNArg := N;
  If XTok <> XT_EQ Then Begin XErr('''='' attendu'); Exit; End;
  P^.SFFrom := XP;
  P^.SFTo := XLim;
End;

{ ---------------- releve des references externes ---------------- }

Procedure NoteRef(Const Nm : String; Pos, NArg : LongInt);
Var Pr, Ln, Cl : LongInt;
Begin
  Pr := GetProc(Nm);
  If Not Prc^[Pr]^.Referenced Then
  Begin
    TxtPos(Pos, Ln, Cl);
    Prc^[Pr]^.RefLn := Ln; Prc^[Pr]^.RefCl := Cl;
    Prc^[Pr]^.Referenced := True;
    Prc^[Pr]^.RefArgs := NArg;
  End;
End;

{ noms suivis de ( qui ne sont ni tableaux, ni sous-chaines, ni
  fonctions intrinseques, ni fonctions-instruction : fonctions externes }
Procedure ScanRefs(I, Lim : LongInt);
Var C, St, K, E, Q : LongInt; Nm : String;
Begin
  While I < Lim Do
  Begin
    C := StTxt.P^[I];
    If (C = Ord('''')) Or (C = Ord('"')) Then
    Begin
      Q := C;
      Inc(I);
      While (I < Lim) And (StTxt.P^[I] <> Q) Do Inc(I);
      Inc(I);
      Continue;
    End;
    If C = Ord('.') Then
    Begin
      { operateur .XX. }
      Inc(I);
      While (I < Lim) And IsAlpha(StTxt.P^[I]) Do Inc(I);
      If (I < Lim) And (StTxt.P^[I] = Ord('.')) Then Inc(I);
      Continue;
    End;
    If IsDig(C) Then
    Begin
      While (I < Lim) And (IsDig(StTxt.P^[I]) Or (StTxt.P^[I] = Ord('.'))) Do Inc(I);
      If (I < Lim) And ((StTxt.P^[I] = Ord('E')) Or (StTxt.P^[I] = Ord('D'))) And
         (I + 1 < Lim) And (IsDig(StTxt.P^[I + 1]) Or (StTxt.P^[I + 1] = Ord('+')) Or (StTxt.P^[I + 1] = Ord('-'))) Then
      Begin
        Inc(I, 2);
        While (I < Lim) And IsDig(StTxt.P^[I]) Do Inc(I);
      End;
      Continue;
    End;
    If IsAlpha(C) Then
    Begin
      St := I;
      Nm := '';
      While (I < Lim) And (IsAlpha(StTxt.P^[I]) Or IsDig(StTxt.P^[I])) Do
      Begin
        If Length(Nm) < 31 Then Nm := Nm + Chr(StTxt.P^[I]);
        Inc(I);
      End;
      K := FindSym(Nm);
      If (I < Lim) And (StTxt.P^[I] = Ord('(')) Then
      Begin
        E := MatchPar(I, Lim);
        If (K >= 0) And ((Sym^[K]^.NDim > 0) Or (Sym^[K]^.Kind = SY_STFN) Or Sym^[K]^.IsDummy Or
           Sym^[K]^.IsFRes Or (Sym^[K]^.Kind = SY_INTR)) Then Continue;
        If (E > 0) And (TopFind(I + 1, E, Ord(':')) >= 0) Then Continue;
        If ((K < 0) Or Not Sym^[K]^.IsExt) And (IntrLookup(Nm) > 0) Then Continue;
        NoteRef(Nm, St, -1);
      End
      Else If (K >= 0) And Sym^[K]^.IsExt And Not Sym^[K]^.IsDummy Then NoteRef(Nm, St, -1);
      Continue;
    End;
    Inc(I);
  End;
End;

Procedure ScanStmt(I, Lim : LongInt);
Var Kind, Kw, P, K : LongInt; Nm : String;
Begin
  Classify(I, Lim, Kind, Kw);
  Case Kind Of
    FS_IF :
      Begin
        P := MatchPar(I + 2, Lim);
        If P < 0 Then Exit;
        ScanRefs(I + 3, P);
        If (P + 1 < Lim) And Not IsDig(StTxt.P^[P + 1]) And Not TxtEq(P + 1, Lim, 'THEN') Then
          ScanStmt(P + 1, Lim);
      End;
    FS_ELSEIF : ScanRefs(I + Kw, Lim);
    FS_CALL :
      Begin
        K := I + 4;
        Nm := '';
        While (K < Lim) And (IsAlpha(StTxt.P^[K]) Or IsDig(StTxt.P^[K])) Do
        Begin
          If Length(Nm) < 31 Then Nm := Nm + Chr(StTxt.P^[K]);
          Inc(K);
        End;
        If Nm <> '' Then
        Begin
          P := FindSym(Nm);
          If (P < 0) Or Not Sym^[P]^.IsDummy Then NoteRef(Nm, I + 4, -1);
        End;
        ScanRefs(K, Lim);
      End;
    FS_ASSIGN :
      Begin
        { la cible ne compte pas }
        K := I;
        While (K < Lim) And (IsAlpha(StTxt.P^[K]) Or IsDig(StTxt.P^[K])) Do Inc(K);
        ScanRefs(K, Lim);
      End;
    FS_GOTO, FS_STOP, FS_PAUSE, FS_RETURN, FS_DO, FS_DOWHILE, FS_READ, FS_WRITE, FS_PRINT,
    FS_OPEN, FS_CLOSE, FS_INQUIRE, FS_REWIND, FS_BACKSPACE, FS_ENDFILE :
      ScanRefs(I + Kw, Lim);
  End;
End;

{ ---------------- une unite ---------------- }

Function IsExecKind(K : LongInt) : Boolean;
Begin
  IsExecKind := K In [FS_ASSIGN, FS_GOTO, FS_IF, FS_ELSEIF, FS_ELSE, FS_ENDIF, FS_DO, FS_DOWHILE,
    FS_ENDDO, FS_CONTINUE, FS_STOP, FS_PAUSE, FS_RETURN, FS_CALL, FS_ASSIGNLAB, FS_READ, FS_WRITE,
    FS_PRINT, FS_OPEN, FS_CLOSE, FS_INQUIRE, FS_REWIND, FS_BACKSPACE, FS_ENDFILE, FS_EXIT, FS_CYCLE];
End;

Function IsHeaderSt(St : LongInt) : Boolean;
Var K, T, Sz, CL, I, Lim : LongInt;
Begin
  K := Stm^[St].Kind;
  IsHeaderSt := K In [FS_PROGRAM, FS_SUBROUTINE, FS_FUNCTION, FS_BLOCKDATA];
  If K = FS_TYPE Then
  Begin
    Lim := Stm^[St].Ofs + Stm^[St].Len;
    I := TypeSpecAt(Stm^[St].Ofs, Lim, T, Sz, CL);
    If TxtIs(I, Lim, 'FUNCTION') And (MatchPar(I, Lim) > 0) Then
    Begin
      K := I + 8;
      If (K < Lim) And IsAlpha(StTxt.P^[K]) Then IsHeaderSt := True;
    End;
  End;
End;

{ en-tete d'unite ; rend la sorte d'unite }
Procedure DoHeader(St : LongInt);
Var K, T, Sz, CL, I, Pr : LongInt; Nm : String;
Begin
  StBegin(St);
  K := Stm^[St].Kind;
  Case K Of
    FS_PROGRAM :
      Begin
        Nm := XExpectId;
        UF^[CU]^.Name := Nm;
        Pr := DefineProc(Nm, PK_MAIN);
        Prc^[Pr]^.ArgFirst := IntLCnt;
        If XTok = XT_LPAR Then
        Begin
          { PROGRAM P(INPUT, OUTPUT) : ignore }
          I := MatchPar(XTPos, XLim);
          If I > 0 Then Begin XP := I + 1; NextX; End;
        End;
        XExpectEnd;
        MainProc := Pr;
      End;
    FS_SUBROUTINE :
      Begin
        Nm := XExpectId;
        UF^[CU]^.Name := Nm;
        Pr := DefineProc(Nm, PK_SUB);
        DummyList(Pr);
        XExpectEnd;
      End;
    FS_BLOCKDATA :
      Begin
        If XTok = XT_ID Then Nm := XExpectId Else Nm := '#BLOCKDATA' + IStr(CU);
        UF^[CU]^.Name := Nm;
        Pr := DefineProc(Nm, PK_BLOCK);
        XExpectEnd;
      End;
  Else
    { [type] FUNCTION nom ( muets ) }
    If K = FS_TYPE Then
    Begin
      I := TypeSpecAt(Stm^[St].Ofs, XLim, T, Sz, CL);
      XBegin(I + 8, XLim);
    End
    Else T := TY_NONE;
    Nm := XExpectId;
    UF^[CU]^.Name := Nm;
    Pr := DefineProc(Nm, PK_FUNC);
    FuncResult(Pr, Nm, T, Sz, CL);
    If XTok <> XT_LPAR Then XErr('''('' attendu apr' + #138 + 's le nom de la fonction')
    Else DummyList(Pr);
    XExpectEnd;
  End;
  Prc^[Pr]^.EntryNo := 0;
  CurEntry := 0;
End;

Procedure DoEntry;
Var Nm : String; Pr, U : LongInt;
Begin
  U := UF^[CU]^.Kind;
  If (U <> UK_SUB) And (U <> UK_FUNC) Then Begin XErr('ENTRY seulement dans une SUBROUTINE ou une FUNCTION'); Exit; End;
  Nm := XExpectId;
  If Nm = '' Then Exit;
  If U = UK_SUB Then Pr := DefineProc(Nm, PK_SUB) Else Pr := DefineProc(Nm, PK_FUNC);
  Inc(CurEntry);
  Prc^[Pr]^.EntryNo := CurEntry;
  If U = UK_FUNC Then FuncResult(Pr, Nm, TY_NONE, 0, 0);
  DummyList(Pr);
  XExpectEnd;
End;

Procedure DoFormat(St : LongInt);
Var L, K, I : LongInt;
Begin
  If Stm^[St].Lab = 0 Then Begin ErrSt('FORMAT sans ' + #130 + 'tiquette'); Exit; End;
  L := FindLab(Stm^[St].Lab);
  If L < 0 Then Exit;
  LabF^[L].IsFmt := True;
  BufAlign(DataB, 4);
  LabF^[L].FmtOfs := DataB.Len;
  LabF^[L].FmtLen := Stm^[St].RawLen;
  For I := 0 To Stm^[St].RawLen - 1 Do BufB(DataB, StRaw.P^[Stm^[St].RawOfs + I]);
  BufB(DataB, 0);
  { controle des parentheses }
  K := MatchPar(Stm^[St].Ofs + 6, Stm^[St].Ofs + Stm^[St].Len);
  If K <> Stm^[St].Ofs + Stm^[St].Len - 1 Then ErrSt('FORMAT : parenth' + #138 + 'ses mal appari' + #130 + 'es');
End;

{ ---------------- EQUIVALENCE ---------------- }

{ decalage (octets) d'un element designe par des indices constants }
Function EqItemOfs(K : LongInt; Var Ofs : LongInt) : Boolean;
Var P : PSym; NA, V, Mult, I, Lo, Hi : LongInt; Sub : Array[1..MAXDIM] Of LongInt;
Begin
  EqItemOfs := False;
  P := Sym^[K];
  FixType(K);
  Ofs := 0;
  If XTok = XT_LPAR Then
  Begin
    If (P^.NDim = 0) And (P^.Typ = TY_CHAR) Then
    Begin
      { sous-chaine d'un scalaire }
      NextX;
      V := 1;
      If XTok <> XT_COLON Then If Not ConstIntExpr(V) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_COLON);
      If XTok <> XT_RPAR Then If Not ConstIntExpr(Lo) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_RPAR);
      Ofs := V - 1;
      EqItemOfs := True;
      Exit;
    End;
    NextX;
    NA := 0;
    Repeat
      If Not ConstIntExpr(V) Then Begin XErr('indice constant attendu'); Exit; End;
      Inc(NA);
      If NA <= MAXDIM Then Sub[NA] := V;
    Until Not XAccept(XT_COMMA);
    XExpect(XT_RPAR);
    If P^.NDim = 0 Then Begin XErr(P^.Name + ' n''est pas un tableau'); Exit; End;
    If P^.Adjustable Then Begin XErr('tableau ajustable dans EQUIVALENCE'); Exit; End;
    Mult := ElemSize(K);
    If NA = 1 Then
    Begin
      { un seul indice : rang lineaire (extension courante) }
      Ofs := (Sub[1] - P^.DLo[1]) * Mult;
    End
    Else
    Begin
      If NA <> P^.NDim Then Begin XErr('nombre d''indices incorrect pour ' + P^.Name); Exit; End;
      For I := 1 To NA Do
      Begin
        Lo := P^.DLo[I]; Hi := P^.DHi[I];
        If (Sub[I] < Lo) Or ((Sub[I] > Hi) And Not ((I = NA) And P^.AssumedSz)) Then
        Begin
          XErr('indice hors des bornes dans EQUIVALENCE');
          Exit;
        End;
        Ofs := Ofs + (Sub[I] - Lo) * Mult;
        Mult := Mult * (Hi - Lo + 1);
      End;
    End;
    If (XTok = XT_LPAR) And (P^.Typ = TY_CHAR) Then
    Begin
      NextX;
      V := 1;
      If XTok <> XT_COLON Then If Not ConstIntExpr(V) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_COLON);
      If XTok <> XT_RPAR Then If Not ConstIntExpr(Lo) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_RPAR);
      Ofs := Ofs + V - 1;
    End;
  End;
  EqItemOfs := True;
End;

Function EqRootOf(K : LongInt) : LongInt;
Begin
  While Sym^[K]^.EqRoot >= 0 Do K := Sym^[K]^.EqRoot;
  EqRootOf := K;
End;

{ decalage de K par rapport a sa racine }
Function EqOfsOf(K : LongInt) : LongInt;
Var O : LongInt;
Begin
  O := 0;
  While Sym^[K]^.EqRoot >= 0 Do Begin O := O + Sym^[K]^.EqOfs; K := Sym^[K]^.EqRoot; End;
  EqOfsOf := O;
End;

Procedure DoEquivalence(St : LongInt);
Var Nm : String; K, K0, Ofs, Ofs0, R, R0, D, A, B : LongInt;
Begin
  StBegin(St);
  Repeat
    XExpect(XT_LPAR);
    K0 := -1; Ofs0 := 0;
    Repeat
      Nm := XExpectId;
      If Nm = '' Then Exit;
      K := GetSym(Nm, 0, 0);
      If Sym^[K]^.IsDummy Then Begin XErr('argument muet ' + Nm + ' dans EQUIVALENCE'); Exit; End;
      If Sym^[K]^.Kind <> SY_VAR Then Begin XErr(Nm + ' : variable attendue dans EQUIVALENCE'); Exit; End;
      If Not EqItemOfs(K, Ofs) Then Exit;
      If K0 < 0 Then Begin K0 := K; Ofs0 := Ofs; End
      Else
      Begin
        { debut(K) + Ofs = debut(K0) + Ofs0 }
        R := EqRootOf(K); R0 := EqRootOf(K0);
        A := EqOfsOf(K0) + Ofs0;      { position dans la classe de R0 }
        B := EqOfsOf(K) + Ofs;        { position dans la classe de R }
        If R = R0 Then
        Begin
          If A <> B Then XErr('EQUIVALENCE contradictoire pour ' + Nm);
        End
        Else
        Begin
          { R rattache a R0 : debut(R) = debut(R0) + A - B }
          D := A - B;
          Sym^[R]^.EqRoot := R0;
          Sym^[R]^.EqOfs := D;
        End;
      End;
    Until Not XAccept(XT_COMMA);
    XExpect(XT_RPAR);
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
  XExpectEnd;
End;

{ ---------------- fin d'une unite ---------------- }

Procedure FinishUnit;
Var I, K, Pr, J, B : LongInt; P : PSym;
Begin
  { types implicites, verifications }
  For I := 0 To SymCnt - 1 Do
  Begin
    P := Sym^[I];
    If P^.UnitNo <> CU Then Continue;
    FixType(I);
    If (P^.Typ = TY_CHAR) And (P^.CLen < 0) And Not P^.IsDummy And Not P^.IsFRes And (P^.Kind = SY_VAR) Then
      ErrorAt(P^.DeclLn, P^.DeclCl, 'CHARACTER*(*) seulement pour un argument muet, une constante ou une fonction : ' + P^.Name);
    If (P^.Adjustable Or P^.AssumedSz) And Not P^.IsDummy And (P^.Kind = SY_VAR) Then
      ErrorAt(P^.DeclLn, P^.DeclCl, 'tableau ' + P^.Name + ' de taille variable : seulement un argument muet');
    If (P^.Typ = TY_NONE) And (P^.Kind = SY_VAR) And (P^.SFStmt = 0) Then
      ErrorAt(P^.DeclLn, P^.DeclCl, 'nom sans type (IMPLICIT NONE) : ' + P^.Name);
  End;
  { type des fonctions (et de leurs ENTRY) }
  For Pr := 0 To PrcCnt - 1 Do
    If (Prc^[Pr]^.UnitNo = CU) And (Prc^[Pr]^.Kind = PK_FUNC) Then
    Begin
      K := -1;
      For I := 0 To SymCnt - 1 Do
        If (Sym^[I]^.UnitNo = CU) And Sym^[I]^.IsFRes And (Sym^[I]^.ProcNo = Pr) Then K := I;
      If K >= 0 Then
      Begin
        Prc^[Pr]^.Typ := Sym^[K]^.Typ;
        Prc^[Pr]^.Size := Sym^[K]^.Size;
        Prc^[Pr]^.CLen := Sym^[K]^.CLen;
        If Sym^[K]^.NDim > 0 Then ErrorAt(Sym^[K]^.DeclLn, Sym^[K]^.DeclCl, 'le r' + #130 + 'sultat de la fonction ' + Sym^[K]^.Name + ' ne peut pas ' + #136 + 'tre un tableau');
        Prc^[Pr]^.Hidden := (Sym^[K]^.Typ = TY_CHAR) Or IsCplxTy(Sym^[K]^.Typ);
        If Prc^[Pr]^.Hidden Then UF^[CU]^.Hidden := True;
      End;
    End;
  If UF^[CU]^.Hidden Then
    For Pr := 0 To PrcCnt - 1 Do
      If (Prc^[Pr]^.UnitNo = CU) And (Prc^[Pr]^.Kind = PK_FUNC) And Not Prc^[Pr]^.Hidden Then
        ErrorAt(Prc^[Pr]^.DefLn, Prc^[Pr]^.DefCl, 'ENTRY ' + Prc^[Pr]^.Name + ' : une fonction CHARACTER ou COMPLEX et ses ENTRY doivent avoir le m' + #136 + 'me type');
  { EQUIVALENCE }
  For J := 0 To EqCnt - 1 Do
    If EqStU^[J] = CU Then DoEquivalence(EqSt^[J]);
  { taille des COMMON dans cette unite }
  For B := 0 To ComCnt - 1 Do
  Begin
    K := 0;
    For J := 0 To ComItCnt - 1 Do
      If (ComItU^[J] = CU) And (ComItB^[J] = B) Then
      Begin
        I := ComItS^[J];
        Sym^[I]^.ComOfs := K;
        If Sym^[I]^.DataInit Then Com^[B]^.HasData := True;
        K := K + SymBytes(I);
      End;
    If K > Com^[B]^.Size Then Com^[B]^.Size := K;
  End;
End;

{ ---------------- premiere passe d'une unite ---------------- }

{ St : premiere instruction de l'unite ; rend l'instruction suivant END }
Function Pass1Unit(St, Last : LongInt) : LongInt;
Var K, Kind, L, E, I, S : LongInt; Nm : String; InSpec, Ended : Boolean;
Begin
  If IsHeaderSt(St) Then
  Begin
    Case Stm^[St].Kind Of
      FS_PROGRAM : K := UK_MAIN;
      FS_SUBROUTINE : K := UK_SUB;
      FS_BLOCKDATA : K := UK_BLOCK;
    Else
      K := UK_FUNC;
    End;
    CU := NewUnitF(K, '', St);
    DoHeader(St);
    Stm^[St].UnitNo := CU;
    If Stm^[St].Lab <> 0 Then ErrSt(#130 + 'tiquette sur un en-t' + #136 + 'te');
    Inc(St);
  End
  Else
  Begin
    CU := NewUnitF(UK_MAIN, '', St);
    CurSt := St;
    UF^[CU]^.Name := '';
    K := DefineProc('#MAIN', PK_MAIN);
    Prc^[K]^.ArgFirst := IntLCnt;
    Prc^[K]^.EntryNo := 0;
    MainProc := K;
    CurEntry := 0;
  End;
  InSpec := True;
  Ended := False;
  While St <= Last Do
  Begin
    CurSt := St;
    Stm^[St].UnitNo := CU;
    UF^[CU]^.LastSt := St;
    Kind := Stm^[St].Kind;
    PrgLine(Stm^[St].Ln);
    { etiquette }
    If Stm^[St].Lab <> 0 Then
    Begin
      L := FindLab(Stm^[St].Lab);
      If L >= 0 Then ErrSt(#130 + 'tiquette ' + IStr(Stm^[St].Lab) + ' d' + #130 + 'finie deux fois')
      Else AddLab(Stm^[St].Lab, St);
    End;
    If IsHeaderSt(St) Then
    Begin
      ErrSt('END attendu avant ce nouvel en-t' + #136 + 'te');
      Break;
    End;
    StBegin(St);
    { fonction-instruction ou affectation a un tableau }
    If (Kind = FS_ASSIGN) And InSpec Then
    Begin
      If XTok = XT_ID Then
      Begin
        Nm := XName;
        S := FindSym(Nm);
        If (TC(XP) = Ord('(')) And ((S < 0) Or ((Sym^[S]^.NDim = 0) And (Sym^[S]^.Kind = SY_VAR) And
           Not ((Sym^[S]^.Typ = TY_CHAR) And Sym^[S]^.TypeSet And (TopFind(XP + 1, MatchPar(XP, XLim), Ord(':')) >= 0)))) Then
        Begin
          If S < 0 Then S := AddSym(Nm, 0, 0);
          TxtPos(XTPos, Sym^[S]^.DeclLn, Sym^[S]^.DeclCl);
          If Sym^[S]^.IsDummy Or Sym^[S]^.InCommon Or Sym^[S]^.IsFRes Then
            ErrSt(Nm + ' : fonction-instruction impossible (argument, COMMON ou r' + #130 + 'sultat)')
          Else
          Begin
            Stm^[St].Kind := FS_STFN;
            DoStFn(S);
          End;
          Inc(St);
          Continue;
        End;
      End;
    End;
    If IsExecKind(Kind) And InSpec Then
    Begin
      InSpec := False;
      UF^[CU]^.FirstExec := St;
    End;
    Case Kind Of
      FS_END :
        Begin
          Ended := True;
          Inc(St);
          Break;
        End;
      FS_IMPLICIT : If Not InSpec Then ErrSt('IMPLICIT apr' + #138 + 's les instructions ex' + #130 + 'cutables') Else DoImplicit;
      FS_IMPLNONE : UF^[CU]^.ImpNone := True;
      FS_TYPE : DoTypeDecl;
      FS_DIMENSION : DoDimension;
      FS_COMMON : DoCommon;
      FS_PARAMETER : DoParameter;
      FS_EXTERNAL : DoExternal(False);
      FS_INTRINSIC : DoExternal(True);
      FS_SAVE : DoSave;
      FS_DATA : DoDataMark;
      FS_EQUIV :
        Begin
          If EqCnt >= EqCap1 Then Grow(Pointer(EqSt), EqCap1, EqCnt + 1, 4);
          If EqCnt >= EqCap2 Then Grow(Pointer(EqStU), EqCap2, EqCnt + 1, 4);
          EqSt^[EqCnt] := St; EqStU^[EqCnt] := CU;
          Inc(EqCnt);
        End;
      FS_ENTRY : DoEntry;
      FS_FORMAT : ;
      FS_PROGRAM, FS_SUBROUTINE, FS_FUNCTION, FS_BLOCKDATA : ErrSt('en-t' + #136 + 'te inattendu');
      FS_INCLUDE : ErrSt('INCLUDE doit ' + #136 + 'tre seul sur sa ligne');
      FS_UNKNOWN : ErrSt('instruction non reconnue');
    Else
      If IsExecKind(Kind) Then
      Begin
        If UF^[CU]^.Kind = UK_BLOCK Then ErrSt('instruction ex' + #130 + 'cutable dans BLOCK DATA')
        Else ScanStmt(Stm^[St].Ofs, Stm^[St].Ofs + Stm^[St].Len);
      End;
    End;
    If (Kind In [FS_IMPLICIT, FS_TYPE, FS_DIMENSION, FS_COMMON, FS_PARAMETER, FS_EXTERNAL,
        FS_INTRINSIC, FS_SAVE, FS_EQUIV, FS_IMPLNONE]) And Not InSpec Then
      ErrSt('d' + #130 + 'claration apr' + #138 + 's les instructions ex' + #130 + 'cutables');
    Inc(St);
  End;
  If Not Ended Then
    ErrorAt(Stm^[UF^[CU]^.LastSt].Ln, Stm^[UF^[CU]^.LastSt].Cl, 'END manquant');
  { FORMAT : apres le releve des etiquettes }
  For I := UF^[CU]^.FirstSt To UF^[CU]^.LastSt Do
    If Stm^[I].Kind = FS_FORMAT Then Begin CurSt := I; DoFormat(I); End;
  FinishUnit;
  Pass1Unit := St;
End;

{ classement de toutes les instructions a partir de First }
Procedure ClassifyFrom(First : LongInt);
Var I : LongInt;
Begin
  For I := First To StmCnt - 1 Do
    Classify(Stm^[I].Ofs, Stm^[I].Ofs + Stm^[I].Len, Stm^[I].Kind, Stm^[I].KwLen);
End;

{ premiere passe des instructions First..StmCnt-1 }
Procedure Pass1All(First : LongInt);
Var St : LongInt;
Begin
  ClassifyFrom(First);
  St := First;
  While St < StmCnt Do
  Begin
    If ErrLimitHit Then Exit;
    St := Pass1Unit(St, StmCnt - 1);
  End;
End;
{ ==================================================================== }
{ Partie 17 - Fortran 77 : memoire, DATA, production des expressions    }
{ ==================================================================== }
{ Valeurs sur la pile de l'IR : INTEGER et LOGICAL en I4, REAL et      }
{ DOUBLE PRECISION en R8 (REAL arrondi a la simple precision apres     }
{ chaque operation), COMPLEX en deux R8 (partie reelle puis            }
{ imaginaire), CHARACTER en deux I4 (adresse puis longueur).           }
{ Convention d'appel Fortran : chaque argument effectif est pousse     }
{ sous la forme (adresse, longueur), la longueur valant 0 hors des     }
{ chaines ; une fonction CHARACTER ou COMPLEX recoit d'abord           }
{ l'adresse et la longueur de son resultat. L'appele retire les        }
{ arguments. Une SUBROUTINE rend le numero du retour secondaire.       }
{ ==================================================================== }

Const
  TMPMAX = 512;

Var
  DoChecks : Boolean;
  TmpOfs : Array[0..TMPMAX - 1] Of LongInt;
  TmpN, TmpUsed : LongInt;
  StmtUsesTmp : Boolean;
  ThunkId, ThunkFn : Array[1..INTR_N] Of LongInt;
  ThunkN : LongInt;

{ ---------------- routines de F77RT ---------------- }

Function RtF(Const Nm : String) : LongInt;
Var O : PObj;
Begin
  RtF := 0;
  If F77Scope = Nil Then Fatal('F77RT absent');
  O := FindIn(F77Scope, NameId(Nm));
  If (O = Nil) Or (O^.Fn = 0) Then Fatal('routine F77RT.' + Nm + ' absente de la biblioth' + #138 + 'que');
  RtF := O^.Fn;
End;

Procedure CallF(Const Nm : String; VK : LongInt);
Begin
  Emit(IR_CALL, RtF(Nm), VK, 0);
End;

{ ---------------- cases temporaires (cadre de la fonction) ---------------- }

Procedure TmpReset;
Begin
  TmpUsed := 0;
End;

Procedure TmpNewFunc;
Begin
  TmpN := 0; TmpUsed := 0;
End;

Function TmpAlloc : LongInt;
Begin
  If TmpUsed >= TMPMAX Then Begin TmpAlloc := LocalAlloc(16, 8); Exit; End;
  If TmpUsed >= TmpN Then
  Begin
    TmpOfs[TmpN] := LocalAlloc(16, 8);
    Inc(TmpN);
  End;
  TmpAlloc := TmpOfs[TmpUsed];
  Inc(TmpUsed);
End;

{ ---------------- memoire des symboles ---------------- }

Function MemOf(T, Sz : LongInt) : LongInt;
Begin
  Case T Of
    TY_INT, TY_LOG :
      Case Sz Of
        1 : If T = TY_LOG Then MemOf := M_U1 Else MemOf := M_I1;
        2 : MemOf := M_I2;
      Else
        MemOf := M_I4;
      End;
    TY_REAL, TY_CPLX : MemOf := M_R4;
    TY_DBL, TY_DCPLX : MemOf := M_R8;
  Else
    MemOf := M_I4;
  End;
End;

Function FVKOf(T : LongInt) : LongInt;
Begin
  Case T Of
    TY_INT, TY_LOG : FVKOf := VK_I4;
    TY_REAL, TY_DBL : FVKOf := VK_R8;
  Else
    FVKOf := VK_NONE;
  End;
End;

{ moitie d'un complexe (decalage de la partie imaginaire) }
Function CHalf(T : LongInt) : LongInt;
Begin
  If T = TY_DCPLX Then CHalf := 8 Else CHalf := 4;
End;

Procedure EnsureStorage(K : LongInt);
Var P : PSym; N : LongInt;
Begin
  P := Sym^[K];
  If P^.Area <> AR_NONE Then Exit;
  If P^.Kind <> SY_VAR Then Exit;
  FixType(K);
  If P^.IsDummy Then
  Begin
    P^.Area := AR_DUMMY;
    P^.AddrSlot := BssAlloc(4, 4);
    If P^.Typ = TY_CHAR Then P^.LenSlot := BssAlloc(4, 4);
    Exit;
  End;
  N := SymBytes(K);
  If N <= 0 Then N := 4;
  If P^.DataInit Then
  Begin
    P^.Area := AR_DATA;
    BufAlign(DataB, 8);
    P^.AOfs := DataB.Len;
    BufZero(DataB, N);
  End
  Else
  Begin
    P^.Area := AR_BSS;
    If N >= 8 Then P^.AOfs := BssAlloc(N, 8) Else P^.AOfs := BssAlloc(N, 4);
  End;
End;

{ nom (ASCIIZ) dans les donnees, pour les messages d'execution }
Function NameDataOf(K : LongInt) : LongInt;
Var I : LongInt; S : String;
Begin
  If Sym^[K]^.NameData < 0 Then
  Begin
    S := Sym^[K]^.Name;
    If (S <> '') And (S[1] = '#') Then Delete(S, 1, 1);
    Sym^[K]^.NameData := DataB.Len;
    For I := 1 To Length(S) Do BufB(DataB, Ord(S[I]));
    BufB(DataB, 0);
  End;
  NameDataOf := Sym^[K]^.NameData;
End;

{ chaine constante dans les donnees }
Function StrDataOf(Ofs, Len : LongInt) : LongInt;
Var I : LongInt;
Begin
  StrDataOf := DataB.Len;
  For I := 0 To Len - 1 Do BufB(DataB, StrPool.P^[Ofs + I]);
  BufB(DataB, 0);
End;

{ ---------------- disposition ---------------- }

{ EQUIVALENCE avec un COMMON : la classe entre dans le bloc }
Procedure EquivCommon(U : LongInt);
Var I, J, R, C, Base, Lo, Hi, O, B : LongInt;
Begin
  CU := U;
  For I := 0 To SymCnt - 1 Do
  Begin
    If (Sym^[I]^.UnitNo <> U) Or (Sym^[I]^.EqRoot >= 0) Then Continue;
    { I est une racine : membres ? }
    C := -1; Lo := 0; Hi := 0;
    For J := 0 To SymCnt - 1 Do
      If (Sym^[J]^.UnitNo = U) And (EqRootOf(J) = I) Then
      Begin
        O := EqOfsOf(J);
        If O < Lo Then Lo := O;
        If O + SymBytes(J) > Hi Then Hi := O + SymBytes(J);
        If Sym^[J]^.InCommon Then
        Begin
          If (C >= 0) And (Sym^[C]^.ComBlk <> Sym^[J]^.ComBlk) Then
            ErrorAt(Sym^[J]^.DeclLn, Sym^[J]^.DeclCl, 'EQUIVALENCE entre deux COMMON (' + Sym^[C]^.Name + ', ' + Sym^[J]^.Name + ')')
          Else If (C >= 0) And (Sym^[C]^.ComOfs - EqOfsOf(C) <> Sym^[J]^.ComOfs - EqOfsOf(J)) Then
            ErrorAt(Sym^[J]^.DeclLn, Sym^[J]^.DeclCl, 'EQUIVALENCE contradictoire avec le COMMON pour ' + Sym^[J]^.Name);
          C := J;
        End;
      End;
    If C < 0 Then Continue;
    B := Sym^[C]^.ComBlk;
    Base := Sym^[C]^.ComOfs - EqOfsOf(C);
    If Base + Lo < 0 Then
    Begin
      ErrorAt(Sym^[C]^.DeclLn, Sym^[C]^.DeclCl, 'EQUIVALENCE ' + #130 + 'tend le COMMON avant son d' + #130 + 'but');
      Continue;
    End;
    For J := 0 To SymCnt - 1 Do
      If (Sym^[J]^.UnitNo = U) And (EqRootOf(J) = I) And Not Sym^[J]^.InCommon Then
      Begin
        Sym^[J]^.InCommon := True;
        Sym^[J]^.ComBlk := B;
        Sym^[J]^.ComOfs := Base + EqOfsOf(J);
        If Sym^[J]^.DataInit Then Com^[B]^.HasData := True;
      End;
    If Base + Hi > Com^[B]^.Size Then Com^[B]^.Size := Base + Hi;
  End;
End;

Procedure LayoutCommons;
Var B : LongInt;
Begin
  For B := 0 To ComCnt - 1 Do
  Begin
    If Com^[B]^.Size = 0 Then Com^[B]^.Size := 4;
    If Com^[B]^.HasData Then
    Begin
      Com^[B]^.Area := AR_DATA;
      BufAlign(DataB, 8);
      Com^[B]^.Base := DataB.Len;
      BufZero(DataB, Com^[B]^.Size);
    End
    Else
    Begin
      Com^[B]^.Area := AR_BSS;
      Com^[B]^.Base := BssAlloc(Com^[B]^.Size, 8);
    End;
  End;
End;

Procedure LayoutUnit(U : LongInt);
Var I, J, Lo, Hi, O, Base, Ar : LongInt; P : PSym; HasData, Multi : Boolean;
Begin
  CU := U;
  { COMMON }
  For I := 0 To SymCnt - 1 Do
  Begin
    P := Sym^[I];
    If (P^.UnitNo <> U) Or Not P^.InCommon Then Continue;
    P^.Area := Com^[P^.ComBlk]^.Area;
    P^.AOfs := Com^[P^.ComBlk]^.Base + P^.ComOfs;
  End;
  { classes d'equivalence locales }
  For I := 0 To SymCnt - 1 Do
  Begin
    P := Sym^[I];
    If (P^.UnitNo <> U) Or (P^.EqRoot >= 0) Or P^.InCommon Then Continue;
    Multi := False; HasData := False; Lo := 0; Hi := 0;
    For J := 0 To SymCnt - 1 Do
      If (Sym^[J]^.UnitNo = U) And (EqRootOf(J) = I) Then
      Begin
        If J <> I Then Multi := True;
        O := EqOfsOf(J);
        If O < Lo Then Lo := O;
        If O + SymBytes(J) > Hi Then Hi := O + SymBytes(J);
        If Sym^[J]^.DataInit Then HasData := True;
      End;
    If Not Multi Then Continue;
    If Hi - Lo <= 0 Then Hi := Lo + 4;
    If HasData Then
    Begin
      Ar := AR_DATA;
      BufAlign(DataB, 8);
      Base := DataB.Len;
      BufZero(DataB, Hi - Lo);
    End
    Else
    Begin
      Ar := AR_BSS;
      Base := BssAlloc(Hi - Lo, 8);
    End;
    For J := 0 To SymCnt - 1 Do
      If (Sym^[J]^.UnitNo = U) And (EqRootOf(J) = I) Then
      Begin
        Sym^[J]^.Area := Ar;
        Sym^[J]^.AOfs := Base - Lo + EqOfsOf(J);
        Sym^[J]^.DataInit := HasData Or Sym^[J]^.DataInit;
      End;
  End;
  { resultat des fonctions : une seule case pour la fonction et ses ENTRY }
  If UF^[U]^.Kind = UK_FUNC Then
  Begin
    If UF^[U]^.Hidden Then
    Begin
      O := BssAlloc(4, 4); Base := BssAlloc(4, 4);
      For I := 0 To SymCnt - 1 Do
        If (Sym^[I]^.UnitNo = U) And Sym^[I]^.IsFRes Then
        Begin
          Sym^[I]^.Area := AR_DUMMY;
          Sym^[I]^.AddrSlot := O;
          Sym^[I]^.LenSlot := Base;
        End;
    End
    Else
    Begin
      O := BssAlloc(16, 8);
      UF^[U]^.ResOfs := O;
      For I := 0 To SymCnt - 1 Do
        If (Sym^[I]^.UnitNo = U) And Sym^[I]^.IsFRes Then
        Begin
          Sym^[I]^.Area := AR_BSS;
          Sym^[I]^.AOfs := O;
        End;
    End;
  End;
  { tableaux, DATA, muets ; les scalaires simples a la demande }
  For I := 0 To SymCnt - 1 Do
  Begin
    P := Sym^[I];
    If (P^.UnitNo <> U) Or (P^.Area <> AR_NONE) Or (P^.Kind <> SY_VAR) Then Continue;
    If P^.IsDummy Or (P^.NDim > 0) Or P^.DataInit Then EnsureStorage(I);
    If (P^.SFStmt = 1) And (P^.Typ = TY_CHAR) Then
    Begin
      { muet CHARACTER d'une fonction-instruction : adresse et longueur }
      P^.Area := AR_DUMMY;
      P^.AddrSlot := BssAlloc(4, 4);
      P^.LenSlot := BssAlloc(4, 4);
    End;
  End;
  { tableaux de taille variable : cases des bornes }
  For I := 0 To SymCnt - 1 Do
  Begin
    P := Sym^[I];
    If (P^.UnitNo <> U) Or (P^.Kind <> SY_VAR) Or (P^.NDim = 0) Or Not P^.IsDummy Then Continue;
    If P^.Adjustable Or P^.AssumedSz Or ((P^.Typ = TY_CHAR) And (P^.CLen < 0)) Then
    Begin
      P^.DimSlot := BssAlloc(12 * MAXDIM + 4, 4);
      If P^.DimSlot = 0 Then P^.DimSlot := BssAlloc(12 * MAXDIM + 4, 4);
    End
    Else P^.DimSlot := 0;
  End;
End;

{ ---------------- DATA ---------------- }

Var
  DVRep, DVNode : Array[0..1023] Of LongInt;
  DVCnt, DVIdx, DVLeft : LongInt;
  DtOvN : LongInt;

{ ecrit la constante N (convertie) a l'adresse Ofs des donnees }
Procedure DataPut(Ofs, T, Sz, CL, N : LongInt);
Var I, V, L : LongInt; D : Double; B : Array[0..7] Of Byte;
Begin
  If (Nd^[N].Typ = TY_CHAR) And (T <> TY_CHAR) Then
  Begin
    { Hollerith dans une variable numerique }
    For I := 0 To Sz - 1 Do
      If I < Nd^[N].CSLen Then DataB.P^[Ofs + I] := StrPool.P^[Nd^[N].CSOfs + I]
      Else DataB.P^[Ofs + I] := 32;
    Exit;
  End;
  If T = TY_CHAR Then
  Begin
    If Nd^[N].Typ <> TY_CHAR Then Begin ErrAtTxt(Nd^[N].Pos, 'DATA : cha' + #140 + 'ne attendue'); Exit; End;
    For I := 0 To CL - 1 Do
      If I < Nd^[N].CSLen Then DataB.P^[Ofs + I] := StrPool.P^[Nd^[N].CSOfs + I]
      Else DataB.P^[Ofs + I] := 32;
    Exit;
  End;
  If (T = TY_LOG) <> (Nd^[N].Typ = TY_LOG) Then Begin ErrAtTxt(Nd^[N].Pos, 'DATA : type de la valeur incompatible'); Exit; End;
  If T = TY_LOG Then
  Begin
    V := Nd^[N].CI;
    For I := 0 To Sz - 1 Do Begin DataB.P^[Ofs + I] := V And 255; V := V Shr 8; End;
    Exit;
  End;
  N := MkConv(N, T);
  Case T Of
    TY_INT :
      Begin
        V := Nd^[N].CI;
        For I := 0 To Sz - 1 Do Begin DataB.P^[Ofs + I] := V And 255; V := V Shr 8; End;
      End;
    TY_REAL : BufPutD(DataB, Ofs, R4Bits(Nd^[N].CR));
    TY_DBL : Begin D := Nd^[N].CR; Move(D, B, 8); For I := 0 To 7 Do DataB.P^[Ofs + I] := B[I]; End;
    TY_CPLX :
      Begin
        BufPutD(DataB, Ofs, R4Bits(Nd^[N].CR));
        BufPutD(DataB, Ofs + 4, R4Bits(Nd^[N].CIm));
      End;
    TY_DCPLX :
      Begin
        D := Nd^[N].CR; Move(D, B, 8); For I := 0 To 7 Do DataB.P^[Ofs + I] := B[I];
        D := Nd^[N].CIm; Move(D, B, 8); For I := 0 To 7 Do DataB.P^[Ofs + 8 + I] := B[I];
      End;
  End;
  L := 0;
End;

{ valeur suivante de la liste DATA }
Function DataNext(Pos : LongInt) : LongInt;
Begin
  DataNext := -1;
  While (DVIdx < DVCnt) And (DVLeft <= 0) Do
  Begin
    Inc(DVIdx);
    If DVIdx < DVCnt Then DVLeft := DVRep[DVIdx];
  End;
  If DVIdx >= DVCnt Then
  Begin
    If Not XErrFlag Then ErrAtTxt(Pos, 'DATA : pas assez de valeurs');
    XErrFlag := True;
    Exit;
  End;
  Dec(DVLeft);
  DataNext := DVNode[DVIdx];
End;

{ un element de la liste des noms (boucle implicite comprise) }
Procedure DataItem;
Var Nm, Vn : String; K, Pos, I, N, NA, E, Ofs, Mult, V1, V2, V3, Lo, Hi, Cnt, T, Sz, CL, Tmp, Start, LoopEnd : LongInt;
    P : PSym; Sub : Array[1..MAXDIM] Of LongInt; St : TXState; Ok : Boolean; SvLim : LongInt;
Begin
  If XErrFlag Then Exit;
  If XTok = XT_LPAR Then
  Begin
    { ( liste, v = e1, e2 [, e3] ) }
    E := MatchPar(XTPos, XLim);
    If E < 0 Then Begin XErr(''')'' attendu'); Exit; End;
    { variable de la boucle : dernier nom suivi de = au niveau 1 }
    I := TopFind(XTPos + 1, E, Ord('='));
    If I < 0 Then Begin XErr('boucle implicite attendue'); Exit; End;
    K := I - 1;
    While (K > XTPos) And (IsAlpha(StTxt.P^[K]) Or IsDig(StTxt.P^[K])) Do Dec(K);
    Vn := '';
    For N := K + 1 To I - 1 Do Vn := Vn + Chr(StTxt.P^[N]);
    LoopEnd := K;     { la virgule avant le nom }
    Start := XTPos + 1;
    { bornes }
    XSave(St);
    SvLim := XLim;
    XLim := E;
    XP := I + 1; NextX;
    If Not ConstIntExpr(V1) Then Begin XErr('borne constante attendue'); Exit; End;
    XExpect(XT_COMMA);
    If Not ConstIntExpr(V2) Then Begin XErr('borne constante attendue'); Exit; End;
    V3 := 1;
    If XAccept(XT_COMMA) Then If Not ConstIntExpr(V3) Then Begin XErr('pas constant attendu'); Exit; End;
    If V3 = 0 Then Begin XErr('pas nul'); Exit; End;
    Tmp := AddSym('#' + Vn, 0, 0);
    Sym^[Tmp]^.Kind := SY_PARAM;
    Sym^[Tmp]^.Typ := TY_INT; Sym^[Tmp]^.Size := 4; Sym^[Tmp]^.TypeSet := True;
    Inc(SFOvN);
    SFOvName[SFOvN] := Vn; SFOvSym[SFOvN] := Tmp;
    Cnt := (V2 - V1 + V3) Div V3;
    I := V1;
    While Cnt > 0 Do
    Begin
      Sym^[Tmp]^.CI := I;
      XLim := LoopEnd;
      XP := Start; NextX;
      Repeat
        DataItem;
        If XErrFlag Then Break;
      Until Not XAccept(XT_COMMA);
      If XErrFlag Then Break;
      I := I + V3;
      Dec(Cnt);
    End;
    Dec(SFOvN);
    Sym^[Tmp]^.Name := '';
    XRestore(St);
    XLim := SvLim;
    XP := E + 1;
    NextX;
    Exit;
  End;
  Pos := XTPos;
  Nm := XExpectId;
  If Nm = '' Then Exit;
  K := FindSym(Nm);
  If (K < 0) Or (Sym^[K]^.Kind <> SY_VAR) Then Begin ErrAtTxt(Pos, 'DATA : variable attendue : ' + Nm); XErrFlag := True; Exit; End;
  P := Sym^[K];
  EnsureStorage(K);
  If P^.Area <> AR_DATA Then Begin ErrAtTxt(Pos, 'DATA impossible pour ' + Nm); XErrFlag := True; Exit; End;
  T := P^.Typ; Sz := P^.Size; CL := P^.CLen;
  If T = TY_CHAR Then Sz := CL;
  Ofs := P^.AOfs;
  If XTok = XT_LPAR Then
  Begin
    If P^.NDim > 0 Then
    Begin
      NextX;
      NA := 0;
      Repeat
        If Not ConstIntExpr(V1) Then Begin XErr('indice constant attendu'); Exit; End;
        Inc(NA);
        If NA <= MAXDIM Then Sub[NA] := V1;
      Until Not XAccept(XT_COMMA);
      XExpect(XT_RPAR);
      If NA <> P^.NDim Then Begin XErr('nombre d''indices incorrect pour ' + Nm); Exit; End;
      Mult := ElemSize(K);
      For I := 1 To NA Do
      Begin
        Lo := P^.DLo[I]; Hi := P^.DHi[I];
        If (Sub[I] < Lo) Or (Sub[I] > Hi) Then Begin ErrAtTxt(Pos, 'DATA : indice hors des bornes pour ' + Nm); XErrFlag := True; Exit; End;
        Ofs := Ofs + (Sub[I] - Lo) * Mult;
        Mult := Mult * (Hi - Lo + 1);
      End;
    End;
    If (XTok = XT_LPAR) And (T = TY_CHAR) Then
    Begin
      NextX;
      V1 := 1; V2 := CL;
      If XTok <> XT_COLON Then If Not ConstIntExpr(V1) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_COLON);
      If XTok <> XT_RPAR Then If Not ConstIntExpr(V2) Then Begin XErr('indice constant attendu'); Exit; End;
      XExpect(XT_RPAR);
      If (V1 < 1) Or (V2 > CL) Or (V1 > V2) Then Begin ErrAtTxt(Pos, 'DATA : sous-cha' + #140 + 'ne hors des bornes'); XErrFlag := True; Exit; End;
      Ofs := Ofs + V1 - 1;
      CL := V2 - V1 + 1; Sz := CL;
    End;
    N := DataNext(Pos);
    If N >= 0 Then DataPut(Ofs, T, Sz, CL, N);
    Exit;
  End;
  { variable entiere ou tableau entier }
  Cnt := 1;
  If P^.NDim > 0 Then Cnt := ElemCount(K);
  For I := 0 To Cnt - 1 Do
  Begin
    N := DataNext(Pos);
    If N < 0 Then Exit;
    DataPut(Ofs + I * Sz, T, Sz, CL, N);
  End;
End;

Procedure DoData(St : LongInt);
Var NStart, VStart, VEnd, I, D, C, Q, R, N, K : LongInt; Sv : TXState; Neg : Boolean;
Begin
  StBegin(St);
  While XTok <> XT_EOF Do
  Begin
    NStart := XTPos;
    { fin de la liste des noms : / au niveau 0 }
    I := NStart; D := 0;
    While I < XLim Do
    Begin
      C := StTxt.P^[I];
      If (C = Ord('''')) Or (C = Ord('"')) Then
      Begin
        Q := C; Inc(I);
        While (I < XLim) And (StTxt.P^[I] <> Q) Do Inc(I);
      End
      Else If C = Ord('(') Then Inc(D)
      Else If C = Ord(')') Then Dec(D)
      Else If (C = Ord('/')) And (D = 0) Then Break;
      Inc(I);
    End;
    If I >= XLim Then Begin XErr('''/'' attendu dans DATA'); Exit; End;
    VStart := I + 1;
    I := VStart; D := 0;
    While I < XLim Do
    Begin
      C := StTxt.P^[I];
      If (C = Ord('''')) Or (C = Ord('"')) Then
      Begin
        Q := C; Inc(I);
        While (I < XLim) And Not ((StTxt.P^[I] = Q) And (StTxt.P^[I + 1] <> Q)) Do
        Begin
          If (StTxt.P^[I] = Q) Then Inc(I);
          Inc(I);
        End;
      End
      Else If C = Ord('(') Then Inc(D)
      Else If C = Ord(')') Then Dec(D)
      Else If (C = Ord('/')) And (D = 0) Then Break;
      Inc(I);
    End;
    If I >= XLim Then Begin ErrAtTxt(VStart, '''/'' final attendu dans DATA'); Exit; End;
    VEnd := I;
    { valeurs }
    DVCnt := 0;
    XLim := VEnd;
    XP := VStart; NextX;
    Repeat
      R := 1;
      If ((XTok = XT_INT) Or (XTok = XT_ID)) And (TC(XP) = Ord('*')) Then
      Begin
        If XTok = XT_INT Then R := XInt
        Else
        Begin
          K := FindSym(XName);
          If (K >= 0) And (Sym^[K]^.Kind = SY_PARAM) And (Sym^[K]^.Typ = TY_INT) Then R := Sym^[K]^.CI
          Else XErr('facteur de r' + #130 + 'p' + #130 + 'tition constant attendu');
        End;
        NextX; NextX;
        If R <= 0 Then XErr('facteur de r' + #130 + 'p' + #130 + 'tition incorrect');
      End;
      PMode := PM_CONST;
      XNotConst := False;
      N := PArith;
      PMode := PM_FULL;
      If XNotConst Or Not Nd^[N].IsC Then XErr('constante attendue dans DATA');
      If XErrFlag Then Exit;
      If DVCnt > 1023 Then Begin XErr('trop de valeurs dans un DATA'); Exit; End;
      DVRep[DVCnt] := R; DVNode[DVCnt] := N;
      Inc(DVCnt);
    Until Not XAccept(XT_COMMA);
    If XTok <> XT_EOF Then Begin XErr('valeur DATA attendue'); Exit; End;
    { noms }
    DVIdx := 0;
    If DVCnt > 0 Then DVLeft := DVRep[0] Else DVLeft := 0;
    XLim := VStart - 1;
    XP := NStart; NextX;
    Repeat
      DataItem;
      If XErrFlag Then Exit;
    Until Not XAccept(XT_COMMA);
    If XTok <> XT_EOF Then Begin XErr('nom attendu dans DATA'); Exit; End;
    If (DVLeft > 0) Or (DVIdx < DVCnt - 1) Then
    Begin
      ErrAtTxt(VStart, 'DATA : trop de valeurs');
      Exit;
    End;
    XLim := Stm^[St].Ofs + Stm^[St].Len;
    XP := VEnd + 1; NextX;
    XAccept(XT_COMMA);
  End;
End;

{ ==================================================================== }
{ Production des expressions                                           }
{ ==================================================================== }

Procedure GenValue(N : LongInt); Forward;
Procedure GenChar(N : LongInt); Forward;
Procedure GenAddr(N : LongInt); Forward;
Function ThunkFor(Id : LongInt) : LongInt; Forward;

Procedure PushI(V : LongInt);
Begin
  Emit(IR_PUSHI, V, 0, 0);
End;

Procedure RoundIf(T : LongInt);
Begin
  If (T = TY_REAL) Or (T = TY_CPLX) Then Emit(IR_CONV, C_R8, C_R4, 0);
End;

{ complexe (re, im) de la pile -> case T (re a T, im a T + 8) }
Procedure CplxToTmp(T : LongInt);
Begin
  Emit(IR_STLOC, T + 8, M_R8, 8);
  Emit(IR_STLOC, T, M_R8, 8);
End;

Procedure CplxFromTmp(T, Ty : LongInt);
Begin
  Emit(IR_LDLOC, T, M_R8, 8);
  RoundIf(Ty);
  Emit(IR_LDLOC, T + 8, M_R8, 8);
  RoundIf(Ty);
End;

{ valeur de la memoire dont l'adresse est sur la pile }
Procedure LoadInd(T, Sz : LongInt);
Var Tm : LongInt;
Begin
  If IsCplxTy(T) Then
  Begin
    Tm := TmpAlloc;
    Emit(IR_STLOC, Tm, M_I4, 4);
    Emit(IR_LDLOC, Tm, M_I4, 4);
    Emit(IR_LDIND, 0, MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
    Emit(IR_LDLOC, Tm, M_I4, 4);
    Emit(IR_LDIND, CHalf(T), MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
  End
  Else Emit(IR_LDIND, 0, MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
End;

{ adresse puis valeur sur la pile -> memoire }
Procedure StoreInd(T, Sz : LongInt);
Var Ta, Tv : LongInt;
Begin
  If IsCplxTy(T) Then
  Begin
    Tv := TmpAlloc;
    CplxToTmp(Tv);
    Ta := TmpAlloc;
    Emit(IR_STLOC, Ta, M_I4, 4);
    Emit(IR_LDLOC, Ta, M_I4, 4);
    Emit(IR_LDLOC, Tv, M_R8, 8);
    Emit(IR_STIND, 0, MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
    Emit(IR_LDLOC, Ta, M_I4, 4);
    Emit(IR_LDLOC, Tv + 8, M_R8, 8);
    Emit(IR_STIND, CHalf(T), MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
  End
  Else Emit(IR_STIND, 0, MemOf(T, Sz), MemSize(MemOf(T, Sz), 0));
End;

{ adresse de base d'un symbole }
Procedure SymBase(K : LongInt);
Var P : PSym;
Begin
  EnsureStorage(K);
  P := Sym^[K];
  Case P^.Area Of
    AR_BSS : Emit(IR_PUSHBSS, P^.AOfs, 0, 0);
    AR_DATA : Emit(IR_PUSHDATA, P^.AOfs, 0, 0);
    AR_DUMMY : Emit(IR_LDBSS, P^.AddrSlot, M_I4, 4);
  Else
    Emit(IR_PUSHI, 0, 0, 0);
  End;
End;

{ longueur CHARACTER d'un symbole (constante ou case) }
Procedure SymCLen(K : LongInt);
Begin
  If Sym^[K]^.CLen >= 0 Then PushI(Sym^[K]^.CLen)
  Else
  Begin
    EnsureStorage(K);
    Emit(IR_LDBSS, Sym^[K]^.LenSlot, M_I4, 4);
  End;
End;

{ le tableau a-t-il ses bornes dans des cases ? }
Function DynDims(K : LongInt) : Boolean;
Begin
  DynDims := Sym^[K]^.DimSlot <> 0;
End;

{ controle d'un indice (valeur au sommet, conservee) }
Procedure IdxCheck(K, D : LongInt);
Var P : PSym; Lok : LongInt;
Begin
  P := Sym^[K];
  Lok := NewLabel;
  If DynDims(K) Then
  Begin
    If P^.AssumedSz And (D = P^.NDim) Then
    Begin
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      Emit4(IR_JCMP, Lok, CC_GE, OK_I4, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      PushI(MaxLongInt);
    End
    Else
    Begin
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12 + 4, M_I4, 4);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit4(IR_JCMP, Lok, CC_LE, OK_U4, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12 + 4, M_I4, 4);
    End;
  End
  Else
  Begin
    Emit(IR_DUP, 4, 0, 0);
    Emit(IR_ADDI, -P^.DLo[D], 0, 0);
    PushI(P^.DHi[D] - P^.DLo[D]);
    Emit4(IR_JCMP, Lok, CC_LE, OK_U4, 0);
    PushI(P^.DLo[D]);
    PushI(P^.DHi[D]);
  End;
  PushI(D);
  Emit(IR_PUSHDATA, NameDataOf(K), 0, 0);
  CallF('IdxErr', VK_NONE);
  EmitLabel(Lok);
End;

{ decalage (octets) de l'element : indices de N (N_ELEM) }
Procedure GenElemOfs(N : LongInt);
Var K, A, D, Mult, ConstPart, V : LongInt; P : PSym; AllC : Boolean;
Begin
  K := Nd^[N].Sym;
  P := Sym^[K];
  If DynDims(K) Then
  Begin
    A := Nd^[N].L; D := 0;
    While A <> 0 Do
    Begin
      Inc(D);
      GenValue(A);
      If DoChecks Then IdxCheck(K, D);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12, M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit(IR_LDBSS, P^.DimSlot + (D - 1) * 12 + 8, M_I4, 4);
      Emit(IR_BIN, BO_MUL, OK_I4, 0);
      If D > 1 Then Emit(IR_BIN, BO_ADD, OK_I4, 0);
      A := Nd^[A].Next;
    End;
    Exit;
  End;
  { bornes constantes }
  AllC := True;
  A := Nd^[N].L;
  While A <> 0 Do Begin If Not Nd^[A].IsC Then AllC := False; A := Nd^[A].Next; End;
  Mult := ElemSize(K);
  If AllC Then
  Begin
    V := 0; D := 0;
    A := Nd^[N].L;
    While A <> 0 Do
    Begin
      Inc(D);
      If (Nd^[A].CI < P^.DLo[D]) Or ((Nd^[A].CI > P^.DHi[D]) And Not (P^.AssumedSz And (D = P^.NDim))) Then
        ErrAtTxt(Nd^[A].Pos, 'indice ' + IStr(Nd^[A].CI) + ' hors des bornes de ' + P^.Name + ' (' + IStr(P^.DLo[D]) + ':' + IStr(P^.DHi[D]) + ')');
      V := V + (Nd^[A].CI - P^.DLo[D]) * Mult;
      Mult := Mult * (P^.DHi[D] - P^.DLo[D] + 1);
      A := Nd^[A].Next;
    End;
    PushI(V);
    Exit;
  End;
  ConstPart := 0;
  A := Nd^[N].L; D := 0;
  While A <> 0 Do
  Begin
    Inc(D);
    GenValue(A);
    If DoChecks Then IdxCheck(K, D);
    If Mult <> 1 Then
    Begin
      PushI(Mult);
      Emit(IR_BIN, BO_MUL, OK_I4, 0);
    End;
    If D > 1 Then Emit(IR_BIN, BO_ADD, OK_I4, 0);
    ConstPart := ConstPart + P^.DLo[D] * Mult;
    Mult := Mult * (P^.DHi[D] - P^.DLo[D] + 1);
    A := Nd^[A].Next;
  End;
  If ConstPart <> 0 Then Emit(IR_ADDI, -ConstPart, 0, 0);
End;

Procedure GenAddr(N : LongInt);
Var K : LongInt;
Begin
  Case Nd^[N].Op Of
    N_VAR : SymBase(Nd^[N].Sym);
    N_ELEM :
      Begin
        K := Nd^[N].Sym;
        SymBase(K);
        GenElemOfs(N);
        Emit(IR_BIN, BO_ADD, OK_I4, 0);
      End;
    N_SUBSTR :
      Begin
        GenChar(N);
        Emit(IR_POP, 4, 0, 0);
      End;
    N_PAREN : GenAddr(Nd^[N].L);
  Else
    Fatal('adresse d''une expression');
  End;
End;

{ longueur d'une chaine designee (N_VAR, N_ELEM) }
Procedure GenBaseLen(N : LongInt);
Begin
  If (Nd^[N].Op = N_VAR) Or (Nd^[N].Op = N_ELEM) Then SymCLen(Nd^[N].Sym)
  Else If Nd^[N].Op = N_CONST Then PushI(Nd^[N].CSLen)
  Else PushI(Nd^[N].Size);
End;

Procedure GenCall(N : LongInt; IsSub : Boolean); Forward;
Procedure GenStFn(N : LongInt); Forward;

Procedure GenSubstr(N : LongInt);
Var B, Lo, Hi, Ti, Tj, Lbad, Lok, BL : LongInt;
Begin
  B := Nd^[N].L;
  Lo := Nd^[N].R; Hi := Nd^[N].X3;
  BL := -1;
  If ((Nd^[B].Op = N_VAR) Or (Nd^[B].Op = N_ELEM)) And (Sym^[Nd^[B].Sym]^.CLen >= 0) Then BL := Sym^[Nd^[B].Sym]^.CLen
  Else If Nd^[B].Op = N_CONST Then BL := Nd^[B].CSLen;
  If ((Lo = 0) Or Nd^[Lo].IsC) And ((Hi = 0) Or Nd^[Hi].IsC) And (BL >= 0) Then
  Begin
    If Lo = 0 Then Ti := 1 Else Ti := Nd^[Lo].CI;
    If Hi = 0 Then Tj := BL Else Tj := Nd^[Hi].CI;
    If (Ti < 1) Or (Tj > BL) Or (Ti > Tj + 1) Then
      ErrAtTxt(Nd^[N].Pos, 'sous-cha' + #140 + 'ne (' + IStr(Ti) + ':' + IStr(Tj) + ') hors des bornes (longueur ' + IStr(BL) + ')');
    If Nd^[B].Op = N_CONST Then Emit(IR_PUSHDATA, StrDataOf(Nd^[B].CSOfs, Nd^[B].CSLen), 0, 0)
    Else GenAddr(B);
    If Ti <> 1 Then Emit(IR_ADDI, Ti - 1, 0, 0);
    If Tj - Ti + 1 > 0 Then PushI(Tj - Ti + 1) Else PushI(0);
    Exit;
  End;
  Ti := TmpAlloc; Tj := TmpAlloc;
  If Lo = 0 Then PushI(1) Else GenValue(Lo);
  Emit(IR_STLOC, Ti, M_I4, 4);
  If Hi = 0 Then
  Begin
    If BL >= 0 Then PushI(BL) Else GenBaseLen(B);
  End
  Else GenValue(Hi);
  Emit(IR_STLOC, Tj, M_I4, 4);
  If DoChecks Then
  Begin
    Lbad := NewLabel; Lok := NewLabel;
    Emit(IR_LDLOC, Ti, M_I4, 4); PushI(1);
    Emit4(IR_JCMP, Lbad, CC_LT, OK_I4, 0);
    Emit(IR_LDLOC, Tj, M_I4, 4);
    If BL >= 0 Then PushI(BL) Else GenBaseLen(B);
    Emit4(IR_JCMP, Lbad, CC_GT, OK_I4, 0);
    Emit(IR_LDLOC, Ti, M_I4, 4);
    Emit(IR_LDLOC, Tj, M_I4, 4);
    Emit(IR_ADDI, 1, 0, 0);
    Emit4(IR_JCMP, Lok, CC_LE, OK_I4, 0);
    EmitLabel(Lbad);
    Emit(IR_LDLOC, Ti, M_I4, 4);
    Emit(IR_LDLOC, Tj, M_I4, 4);
    If BL >= 0 Then PushI(BL) Else GenBaseLen(B);
    If (Nd^[B].Op = N_VAR) Or (Nd^[B].Op = N_ELEM) Then Emit(IR_PUSHDATA, NameDataOf(Nd^[B].Sym), 0, 0)
    Else PushI(0);
    CallF('SubErr', VK_NONE);
    EmitLabel(Lok);
  End;
  If Nd^[B].Op = N_CONST Then Emit(IR_PUSHDATA, StrDataOf(Nd^[B].CSOfs, Nd^[B].CSLen), 0, 0)
  Else
  Begin
    GenChar(B);
    Emit(IR_POP, 4, 0, 0);
  End;
  Emit(IR_LDLOC, Ti, M_I4, 4);
  Emit(IR_ADDI, -1, 0, 0);
  Emit(IR_BIN, BO_ADD, OK_I4, 0);
  Emit(IR_LDLOC, Tj, M_I4, 4);
  Emit(IR_LDLOC, Ti, M_I4, 4);
  Emit(IR_BIN, BO_SUB, OK_I4, 0);
  Emit(IR_ADDI, 1, 0, 0);
End;

Procedure FGenIntr(N : LongInt); Forward;

{ chaine : adresse puis longueur }
Procedure GenChar(N : LongInt);
Var T1, T2, K : LongInt;
Begin
  Case Nd^[N].Op Of
    N_CONST :
      Begin
        Emit(IR_PUSHDATA, StrDataOf(Nd^[N].CSOfs, Nd^[N].CSLen), 0, 0);
        PushI(Nd^[N].CSLen);
      End;
    N_VAR, N_ELEM :
      Begin
        GenAddr(N);
        SymCLen(Nd^[N].Sym);
      End;
    N_SUBSTR : GenSubstr(N);
    N_PAREN : GenChar(Nd^[N].L);
    N_CAT :
      Begin
        GenChar(Nd^[N].L);
        GenChar(Nd^[N].R);
        T1 := TmpAlloc;
        Emit(IR_STLOC, T1, M_I4, 4);          { lb }
        Emit(IR_STLOC, T1 + 4, M_I4, 4);      { b }
        T2 := TmpAlloc;
        Emit(IR_STLOC, T2, M_I4, 4);          { la }
        Emit(IR_LDLOC, T2, M_I4, 4);
        Emit(IR_LDLOC, T1 + 4, M_I4, 4);
        Emit(IR_LDLOC, T1, M_I4, 4);
        CallF('CCat', VK_I4);
        Emit(IR_LDLOC, T2, M_I4, 4);
        Emit(IR_LDLOC, T1, M_I4, 4);
        Emit(IR_BIN, BO_ADD, OK_I4, 0);
        StmtUsesTmp := True;
      End;
    N_CALL : GenCall(N, False);
    N_INTR : FGenIntr(N);
    N_STFN : GenStFn(N);
    N_ARGREF :
      Begin
        Emit(IR_LDLOC, Nd^[N].CI, M_I4, 4);
        Emit(IR_LDLOC, Nd^[N].CI - 4, M_I4, 4);
      End;
  Else
    ErrAtTxt(Nd^[N].Pos, 'cha' + #140 + 'ne attendue');
    PushI(0); PushI(0);
  End;
  K := 0;
End;

{ conversion de la valeur au sommet (type Src) vers Dst }
Procedure ConvTop(Src, Dst : LongInt);
Var T : LongInt;
Begin
  If Src = Dst Then Exit;
  If IsCplxTy(Src) Then
  Begin
    If IsCplxTy(Dst) Then
    Begin
      If Dst = TY_CPLX Then
      Begin
        T := TmpAlloc;
        CplxToTmp(T);
        CplxFromTmp(T, TY_CPLX);
      End;
      Exit;
    End;
    Emit(IR_POP, 8, 0, 0);
    Src := TY_DBL;
  End;
  Case Dst Of
    TY_INT :
      If Src <> TY_INT Then Emit(IR_CONV, C_R8, C_I4, Ord(DoChecks));
    TY_REAL :
      If Src = TY_INT Then Begin Emit(IR_CONV, C_I4, C_R8, 0); Emit(IR_CONV, C_R8, C_R4, 0); End
      Else If Src = TY_DBL Then Emit(IR_CONV, C_R8, C_R4, 0);
    TY_DBL :
      If Src = TY_INT Then Emit(IR_CONV, C_I4, C_R8, 0);
    TY_CPLX, TY_DCPLX :
      Begin
        If Src = TY_INT Then Emit(IR_CONV, C_I4, C_R8, 0);
        If (Dst = TY_CPLX) And (Src <> TY_REAL) Then Emit(IR_CONV, C_R8, C_R4, 0);
        PushReal(0.0);
      End;
  End;
End;

Procedure GenConvTo(N, T : LongInt);
Begin
  GenValue(N);
  ConvTop(Nd^[N].Typ, T);
End;

{ division reelle controlee : diviseur au sommet }
Procedure RealDivCheck;
Var Lok : LongInt;
Begin
  If Not DoChecks Then Exit;
  Lok := NewLabel;
  Emit(IR_DUP, 8, 0, 0);
  PushReal(0.0);
  Emit4(IR_JCMP, Lok, CC_NE, OK_R8, Lok);
  CallF('DivZero', VK_NONE);
  EmitLabel(Lok);
End;

Procedure FGenBin(N : LongInt);
Var T, Op, L, R, Ta, Tb, Tr, E, I : LongInt;
Begin
  T := Nd^[N].Typ; Op := Nd^[N].Sub;
  L := Nd^[N].L; R := Nd^[N].R;
  If Op = BO_POW Then
  Begin
    If Nd^[R].Typ = TY_INT Then
    Begin
      If (T = TY_INT) Then
      Begin
        If Nd^[R].IsC And (Nd^[R].CI >= 1) And (Nd^[R].CI <= 3) Then
        Begin
          GenValue(L);
          For I := 2 To Nd^[R].CI Do Emit(IR_DUP, 4, 0, 0);
          For I := 2 To Nd^[R].CI Do Emit(IR_BIN, BO_MUL, OK_I4, 0);
          Exit;
        End;
        GenValue(L); GenValue(R);
        CallF('PowII', VK_I4);
        Exit;
      End;
      If IsRealTy(T) Then
      Begin
        If Nd^[R].IsC And (Nd^[R].CI >= 1) And (Nd^[R].CI <= 3) Then
        Begin
          GenValue(L);
          For I := 2 To Nd^[R].CI Do Emit(IR_DUP, 8, 0, 0);
          For I := 2 To Nd^[R].CI Do Emit(IR_BIN, BO_MUL, OK_R8, 0);
          RoundIf(T);
          Exit;
        End;
        GenValue(L); GenValue(R);
        CallF('PowRI', VK_R8);
        RoundIf(T);
        Exit;
      End;
      { complexe ** entier }
      Ta := TmpAlloc; Tr := TmpAlloc;
      GenValue(L);
      CplxToTmp(Ta);
      Emit(IR_LDLOCA, Ta, 0, 0);
      GenValue(R);
      Emit(IR_LDLOCA, Tr, 0, 0);
      CallF('PowCI', VK_NONE);
      CplxFromTmp(Tr, T);
      Exit;
    End;
    If IsRealTy(T) Then
    Begin
      GenValue(L); GenValue(R);
      CallF('PowRR', VK_R8);
      RoundIf(T);
      Exit;
    End;
    Ta := TmpAlloc; Tb := TmpAlloc; Tr := TmpAlloc;
    GenValue(L); CplxToTmp(Ta);
    GenValue(R); CplxToTmp(Tb);
    Emit(IR_LDLOCA, Ta, 0, 0);
    Emit(IR_LDLOCA, Tb, 0, 0);
    Emit(IR_LDLOCA, Tr, 0, 0);
    CallF('PowCC', VK_NONE);
    CplxFromTmp(Tr, T);
    Exit;
  End;
  If T = TY_INT Then
  Begin
    GenValue(L); GenValue(R);
    Emit(IR_BIN, Op, OK_I4, 0);
    Exit;
  End;
  If IsRealTy(T) Then
  Begin
    GenValue(L); GenValue(R);
    If Op = BO_DIV Then RealDivCheck;
    Emit(IR_BIN, Op, OK_R8, 0);
    RoundIf(T);
    Exit;
  End;
  { complexes }
  If (Op = BO_ADD) Or (Op = BO_SUB) Then
  Begin
    Tb := TmpAlloc; Ta := TmpAlloc;
    GenValue(L); CplxToTmp(Ta);
    GenValue(R); CplxToTmp(Tb);
    Emit(IR_LDLOC, Ta, M_R8, 8);
    Emit(IR_LDLOC, Tb, M_R8, 8);
    Emit(IR_BIN, Op, OK_R8, 0);
    RoundIf(T);
    Emit(IR_LDLOC, Ta + 8, M_R8, 8);
    Emit(IR_LDLOC, Tb + 8, M_R8, 8);
    Emit(IR_BIN, Op, OK_R8, 0);
    RoundIf(T);
    Exit;
  End;
  Ta := TmpAlloc; Tb := TmpAlloc; Tr := TmpAlloc;
  GenValue(L); CplxToTmp(Ta);
  GenValue(R); CplxToTmp(Tb);
  Emit(IR_LDLOCA, Ta, 0, 0);
  Emit(IR_LDLOCA, Tb, 0, 0);
  Emit(IR_LDLOCA, Tr, 0, 0);
  If Op = BO_MUL Then CallF('CMul', VK_NONE) Else CallF('CDiv', VK_NONE);
  CplxFromTmp(Tr, T);
  E := 0;
End;

Procedure GenRel(N : LongInt);
Var T, Cc, Ta, Tb, L1, L2 : LongInt;
Begin
  T := Nd^[N].X3; Cc := Nd^[N].Sub;
  Case T Of
    TY_CHAR :
      Begin
        GenChar(Nd^[N].L);
        GenChar(Nd^[N].R);
        CallF('CCmp', VK_I4);
        PushI(0);
        Emit(IR_CMP, Cc, OK_I4, 0);
      End;
    TY_INT, TY_LOG :
      Begin
        GenValue(Nd^[N].L); GenValue(Nd^[N].R);
        Emit(IR_CMP, Cc, OK_I4, 0);
      End;
    TY_REAL, TY_DBL :
      Begin
        GenValue(Nd^[N].L); GenValue(Nd^[N].R);
        Emit(IR_CMP, Cc, OK_R8, 0);
      End;
  Else
    Ta := TmpAlloc; Tb := TmpAlloc;
    GenValue(Nd^[N].L); CplxToTmp(Ta);
    GenValue(Nd^[N].R); CplxToTmp(Tb);
    Emit(IR_LDLOC, Ta, M_R8, 8); Emit(IR_LDLOC, Tb, M_R8, 8);
    Emit(IR_CMP, CC_EQ, OK_R8, 0);
    Emit(IR_LDLOC, Ta + 8, M_R8, 8); Emit(IR_LDLOC, Tb + 8, M_R8, 8);
    Emit(IR_CMP, CC_EQ, OK_R8, 0);
    Emit(IR_BIN, BO_AND, OK_I4, 0);
    If Cc = CC_NE Then Emit(IR_BOOLNOT, 0, 0, 0);
    L1 := 0; L2 := 0;
  End;
End;

{ valeur d'une variable ou d'un element }
Procedure GenLoad(N : LongInt);
Var K, T, Sz, M : LongInt; P : PSym;
Begin
  K := Nd^[N].Sym;
  P := Sym^[K];
  T := P^.Typ; Sz := P^.Size;
  If (Nd^[N].Op = N_VAR) And (P^.NDim > 0) Then
  Begin
    ErrAtTxt(Nd^[N].Pos, 'tableau ' + P^.Name + ' sans indices dans une expression');
    PushI(0);
    Exit;
  End;
  EnsureStorage(K);
  M := MemOf(T, Sz);
  If (Nd^[N].Op = N_VAR) And (P^.Area = AR_BSS) Then
  Begin
    Emit(IR_LDBSS, P^.AOfs, M, MemSize(M, 0));
    If IsCplxTy(T) Then Emit(IR_LDBSS, P^.AOfs + CHalf(T), M, MemSize(M, 0));
    Exit;
  End;
  GenAddr(N);
  LoadInd(T, Sz);
End;

Procedure GenValue(N : LongInt);
Var T, Ta, L, Lend : LongInt;
Begin
  T := Nd^[N].Typ;
  If T = TY_CHAR Then Begin GenChar(N); Exit; End;
  Case Nd^[N].Op Of
    N_CONST :
      Case T Of
        TY_INT, TY_LOG : PushI(Nd^[N].CI);
        TY_REAL, TY_DBL : PushReal(Nd^[N].CR);
      Else
        PushReal(Nd^[N].CR); PushReal(Nd^[N].CIm);
      End;
    N_VAR, N_ELEM : GenLoad(N);
    N_PAREN : GenValue(Nd^[N].L);
    N_BIN : FGenBin(N);
    N_NEG :
      Begin
        GenValue(Nd^[N].L);
        Case T Of
          TY_INT : Emit(IR_UN, UO_NEG, OK_I4, 0);
          TY_REAL, TY_DBL : Emit(IR_UN, UO_NEG, OK_R8, 0);
        Else
          Ta := TmpAlloc;
          Emit(IR_STLOC, Ta, M_R8, 8);
          Emit(IR_UN, UO_NEG, OK_R8, 0);
          Emit(IR_LDLOC, Ta, M_R8, 8);
          Emit(IR_UN, UO_NEG, OK_R8, 0);
        End;
      End;
    N_NOT :
      Begin
        GenValue(Nd^[N].L);
        Emit(IR_BOOLNOT, 0, 0, 0);
      End;
    N_LOGOP :
      Begin
        GenValue(Nd^[N].L); GenValue(Nd^[N].R);
        Case Nd^[N].Sub Of
          LO_AND : Emit(IR_BIN, BO_AND, OK_I4, 0);
          LO_OR : Emit(IR_BIN, BO_OR, OK_I4, 0);
          LO_EQV : Emit(IR_CMP, CC_EQ, OK_I4, 0);
        Else
          Emit(IR_CMP, CC_NE, OK_I4, 0);
        End;
      End;
    N_REL : GenRel(N);
    N_CONV : GenConvTo(Nd^[N].L, T);
    N_CPLX :
      Begin
        GenValue(Nd^[N].L);
        GenValue(Nd^[N].R);
      End;
    N_CALL : GenCall(N, False);
    N_INTR : FGenIntr(N);
    N_STFN : GenStFn(N);
    N_ARGREF :
      Begin
        Emit(IR_LDLOC, Nd^[N].CI, M_I4, 4);
        LoadInd(T, Nd^[N].Size);
      End;
    N_PROCNAME :
      Begin
        ErrAtTxt(Nd^[N].Pos, 'nom de proc' + #130 + 'dure dans une expression');
        PushI(0);
      End;
  Else
    ErrAtTxt(Nd^[N].Pos, 'expression incorrecte');
    PushI(0);
  End;
  L := 0; Lend := 0;
End;

{ ---------------- fonctions intrinseques ---------------- }

Procedure GenMinMax(N : LongInt; IsMax : Boolean);
Var A, AT, Tm, Tk, Lskip, Ok8 : LongInt;
Begin
  AT := Nd^[N].X3;
  If AT = TY_INT Then Ok8 := OK_I4 Else Ok8 := OK_R8;
  Tm := TmpAlloc; Tk := TmpAlloc;
  A := Nd^[N].L;
  GenConvTo(A, AT);
  If AT = TY_INT Then Emit(IR_STLOC, Tm, M_I4, 4) Else Emit(IR_STLOC, Tm, M_R8, 8);
  A := Nd^[A].Next;
  While A <> 0 Do
  Begin
    GenConvTo(A, AT);
    If AT = TY_INT Then Emit(IR_STLOC, Tk, M_I4, 4) Else Emit(IR_STLOC, Tk, M_R8, 8);
    Lskip := NewLabel;
    If AT = TY_INT Then Begin Emit(IR_LDLOC, Tk, M_I4, 4); Emit(IR_LDLOC, Tm, M_I4, 4); End
    Else Begin Emit(IR_LDLOC, Tk, M_R8, 8); Emit(IR_LDLOC, Tm, M_R8, 8); End;
    If IsMax Then Emit4(IR_JCMP, Lskip, CC_LE, Ok8, 0) Else Emit4(IR_JCMP, Lskip, CC_GE, Ok8, 0);
    If AT = TY_INT Then Begin Emit(IR_LDLOC, Tk, M_I4, 4); Emit(IR_STLOC, Tm, M_I4, 4); End
    Else Begin Emit(IR_LDLOC, Tk, M_R8, 8); Emit(IR_STLOC, Tm, M_R8, 8); End;
    EmitLabel(Lskip);
    A := Nd^[A].Next;
  End;
  If AT = TY_INT Then Emit(IR_LDLOC, Tm, M_I4, 4) Else Emit(IR_LDLOC, Tm, M_R8, 8);
  ConvTop(AT, Nd^[N].Typ);
End;

Procedure FGenIntr(N : LongInt);
Var Id, Fam, AT, RT, A1, A2, A3, T1, T2, Tr, L1, L2, Ok8, Mid, Cid : LongInt;
Begin
  Id := Nd^[N].Sub;
  Fam := INTR_FAM[Id];
  AT := Nd^[N].X3; RT := Nd^[N].Typ;
  A1 := Nd^[N].L;
  A2 := 0; A3 := 0;
  If A1 <> 0 Then A2 := Nd^[A1].Next;
  If A2 <> 0 Then A3 := Nd^[A2].Next;
  If AT = TY_INT Then Ok8 := OK_I4 Else Ok8 := OK_R8;
  Case Fam Of
    F_INT, F_REAL, F_DBLE : GenConvTo(A1, RT);
    F_CMPLX, F_DCMPLX :
      If A2 = 0 Then GenConvTo(A1, RT)
      Else
      Begin
        If RT = TY_DCPLX Then Begin GenConvTo(A1, TY_DBL); GenConvTo(A2, TY_DBL); End
        Else Begin GenConvTo(A1, TY_REAL); GenConvTo(A2, TY_REAL); End;
      End;
    F_ICHAR :
      Begin
        GenChar(A1);
        Emit(IR_POP, 4, 0, 0);
        Emit(IR_LDIND, 0, M_U1, 1);
      End;
    F_CHAR :
      Begin
        T1 := TmpAlloc;
        GenValue(A1);
        Emit(IR_STLOC, T1, M_I4, 4);
        Emit(IR_LDLOCA, T1, 0, 0);
        PushI(1);
      End;
    F_AINT :
      Begin
        GenValue(A1);
        Emit(IR_INTR, 26, 0, 0);
      End;
    F_ANINT :
      Begin
        GenValue(A1);
        CallF('RNint', VK_R8);
        RoundIf(RT);
      End;
    F_NINT :
      Begin
        GenValue(A1);
        CallF('INint', VK_I4);
      End;
    F_ABS :
      If AT = TY_INT Then
      Begin
        GenValue(A1);
        L1 := NewLabel;
        Emit(IR_DUP, 4, 0, 0);
        PushI(0);
        Emit4(IR_JCMP, L1, CC_GE, OK_I4, 0);
        Emit(IR_UN, UO_NEG, OK_I4, 0);
        EmitLabel(L1);
      End
      Else If IsRealTy(AT) Then
      Begin
        GenValue(A1);
        Emit(IR_INTR, INX_FABS, 0, 0);
      End
      Else
      Begin
        GenValue(A1);
        CallF('CAbs', VK_R8);
        RoundIf(RT);
      End;
    F_MOD :
      If AT = TY_INT Then
      Begin
        GenValue(A1); GenValue(A2);
        Emit(IR_BIN, BO_REM, OK_I4, 0);
      End
      Else
      Begin
        GenValue(A1); GenValue(A2);
        CallF('RMod', VK_R8);
        RoundIf(RT);
      End;
    F_SIGN :
      Begin
        T2 := TmpAlloc;
        GenValue(A1);
        If AT = TY_INT Then
        Begin
          L1 := NewLabel;
          Emit(IR_DUP, 4, 0, 0); PushI(0);
          Emit4(IR_JCMP, L1, CC_GE, OK_I4, 0);
          Emit(IR_UN, UO_NEG, OK_I4, 0);
          EmitLabel(L1);
        End
        Else Emit(IR_INTR, INX_FABS, 0, 0);
        GenValue(A2);
        If AT = TY_INT Then Begin Emit(IR_STLOC, T2, M_I4, 4); Emit(IR_LDLOC, T2, M_I4, 4); PushI(0); End
        Else Begin Emit(IR_STLOC, T2, M_R8, 8); Emit(IR_LDLOC, T2, M_R8, 8); PushReal(0.0); End;
        L2 := NewLabel;
        Emit4(IR_JCMP, L2, CC_GE, Ok8, 0);
        Emit(IR_UN, UO_NEG, Ok8, 0);
        EmitLabel(L2);
      End;
    F_DIM :
      Begin
        T1 := TmpAlloc; T2 := TmpAlloc;
        If AT = TY_INT Then
        Begin
          GenValue(A1); Emit(IR_STLOC, T1, M_I4, 4);
          GenValue(A2); Emit(IR_STLOC, T2, M_I4, 4);
          Emit(IR_LDLOC, T1, M_I4, 4); Emit(IR_LDLOC, T2, M_I4, 4);
        End
        Else
        Begin
          GenValue(A1); Emit(IR_STLOC, T1, M_R8, 8);
          GenValue(A2); Emit(IR_STLOC, T2, M_R8, 8);
          Emit(IR_LDLOC, T1, M_R8, 8); Emit(IR_LDLOC, T2, M_R8, 8);
        End;
        L1 := NewLabel; L2 := NewLabel;
        Emit4(IR_JCMP, L1, CC_GT, Ok8, 0);
        If AT = TY_INT Then PushI(0) Else PushReal(0.0);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        If AT = TY_INT Then Begin Emit(IR_LDLOC, T1, M_I4, 4); Emit(IR_LDLOC, T2, M_I4, 4); End
        Else Begin Emit(IR_LDLOC, T1, M_R8, 8); Emit(IR_LDLOC, T2, M_R8, 8); End;
        Emit(IR_BIN, BO_SUB, Ok8, 0);
        RoundIf(RT);
        EmitLabel(L2);
      End;
    F_DPROD :
      Begin
        GenConvTo(A1, TY_DBL); GenConvTo(A2, TY_DBL);
        Emit(IR_BIN, BO_MUL, OK_R8, 0);
      End;
    F_MAX : GenMinMax(N, True);
    F_MIN : GenMinMax(N, False);
    F_LEN :
      If (Nd^[A1].Op In [N_VAR, N_ELEM]) Then SymCLen(Nd^[A1].Sym)
      Else If Nd^[A1].Size >= 0 Then PushI(Nd^[A1].Size)
      Else
      Begin
        GenChar(A1);
        Emit(IR_SWAP, 0, 0, 0);
        Emit(IR_POP, 4, 0, 0);
      End;
    F_INDEX :
      Begin
        GenChar(A1); GenChar(A2);
        CallF('CIndex', VK_I4);
      End;
    F_LENTRIM :
      Begin
        GenChar(A1);
        CallF('CLenTrim', VK_I4);
      End;
    F_AIMAG :
      Begin
        T1 := TmpAlloc;
        GenValue(A1);
        Emit(IR_STLOC, T1, M_R8, 8);
        Emit(IR_POP, 8, 0, 0);
        Emit(IR_LDLOC, T1, M_R8, 8);
      End;
    F_CONJG :
      Begin
        GenValue(A1);
        Emit(IR_UN, UO_NEG, OK_R8, 0);
      End;
    F_MATH :
      Begin
        Mid := INTR_MID[Id];
        If IsCplxTy(AT) Then
        Begin
          Case Mid Of
            1 : Cid := 1;
            2 : Cid := 2;
            3 : Cid := 3;
            5 : Cid := 4;
          Else
            Cid := 5;
          End;
          T1 := TmpAlloc; Tr := TmpAlloc;
          GenValue(A1);
          CplxToTmp(T1);
          PushI(Cid);
          Emit(IR_LDLOCA, T1, 0, 0);
          Emit(IR_LDLOCA, Tr, 0, 0);
          CallF('CFunc', VK_NONE);
          CplxFromTmp(Tr, RT);
        End
        Else If (Mid In [5, 6, 10]) Or (Not DoChecks And (Mid In [1, 2, 3, 7])) Then
        Begin
          GenValue(A1);
          Case Mid Of
            1 : Emit(IR_INTR, 15, 0, 0);
            2 : Emit(IR_INTR, 21, 0, 0);
            3 : Emit(IR_INTR, 22, 0, 0);
            5 : Emit(IR_INTR, 16, 0, 0);
            6 : Emit(IR_INTR, 17, 0, 0);
            7 : Emit(IR_INTR, 18, 0, 0);
          Else
            Emit(IR_INTR, 19, 0, 0);
          End;
          RoundIf(RT);
        End
        Else
        Begin
          PushI(Mid);
          GenValue(A1);
          CallF('RFunc', VK_R8);
          RoundIf(RT);
        End;
      End;
    F_ATAN2 :
      Begin
        GenValue(A1); GenValue(A2);
        Emit(IR_INTR, INX_ATAN2, 0, 0);
        RoundIf(RT);
      End;
    F_LEX :
      Begin
        GenChar(A1); GenChar(A2);
        PushI(INTR_MID[Id]);
        CallF('CLge', VK_I4);
      End;
    F_IAND, F_IOR, F_IEOR :
      Begin
        GenValue(A1); GenValue(A2);
        Case Fam Of
          F_IAND : Emit(IR_BIN, BO_AND, OK_I4, 0);
          F_IOR : Emit(IR_BIN, BO_OR, OK_I4, 0);
        Else
          Emit(IR_BIN, BO_XOR, OK_I4, 0);
        End;
      End;
    F_NOT :
      Begin
        GenValue(A1);
        Emit(IR_UN, UO_NOT, OK_I4, 0);
      End;
    F_ISHFT, F_LSHIFT, F_RSHIFT :
      Begin
        GenValue(A1); GenValue(A2);
        If Fam = F_RSHIFT Then Emit(IR_UN, UO_NEG, OK_I4, 0);
        CallF('IShft', VK_I4);
      End;
    F_ISHFTC :
      Begin
        GenValue(A1); GenValue(A2); GenValue(A3);
        CallF('IShftC', VK_I4);
      End;
    F_IBITS :
      Begin
        GenValue(A1); GenValue(A2); GenValue(A3);
        CallF('IBits', VK_I4);
      End;
    F_IBSET, F_IBCLR :
      Begin
        GenValue(A1);
        PushI(1);
        GenValue(A2);
        Emit(IR_BIN, BO_SHL, OK_I4, 0);
        If Fam = F_IBSET Then Emit(IR_BIN, BO_OR, OK_I4, 0)
        Else
        Begin
          Emit(IR_UN, UO_NOT, OK_I4, 0);
          Emit(IR_BIN, BO_AND, OK_I4, 0);
        End;
      End;
    F_BTEST :
      Begin
        GenValue(A1); GenValue(A2);
        Emit(IR_BIN, BO_SHR, OK_I4, 0);
        PushI(1);
        Emit(IR_BIN, BO_AND, OK_I4, 0);
      End;
  Else
    ErrAtTxt(Nd^[N].Pos, 'fonction intrins' + #138 + 'que non prise en charge');
    PushI(0);
  End;
End;
{ ==================================================================== }
{ Partie 18 - Fortran 77 : appels, instructions, entrees-sorties        }
{ ==================================================================== }

Const
  BK_DO = 1; BK_WHILE = 2; BK_IF = 3;
  MAXBLK = 64;

Type
  TBlk = Record
    Kind, TermLab, Top, Cont, ExitL : LongInt;
    VSym, VTyp, T3, Cnt : LongInt;
    ElseL, EndL : LongInt;
    SawElse : Boolean;
    St : LongInt;
  End;

Var
  Blk : Array[1..MAXBLK] Of TBlk;
  BlkN : LongInt;
  MarkSlot, RetLab, AltSlotB : LongInt;
  SFActive : Array[1..32] Of LongInt;
  SFActN : LongInt;

{ ---------------- utilitaires ---------------- }

Procedure ReleaseTmp;
Begin
  If Not StmtUsesTmp Then Exit;
  Emit(IR_LDLOC, MarkSlot, M_I4, 4);
  CallF('TRelease', VK_NONE);
End;

{ case d'un argument muet procedure }
Procedure DummySlot(K : LongInt);
Begin
  If Sym^[K]^.Area = AR_NONE Then
  Begin
    Sym^[K]^.Area := AR_DUMMY;
    Sym^[K]^.AddrSlot := BssAlloc(4, 4);
    If Sym^[K]^.Typ = TY_CHAR Then Sym^[K]^.LenSlot := BssAlloc(4, 4);
  End;
End;

{ etiquette IR d'une etiquette Fortran (instruction executable) }
Function LabIR(Num, Pos : LongInt) : LongInt;
Var L : LongInt;
Begin
  LabIR := NewLabel;
  L := FindLab(Num);
  If L < 0 Then
  Begin
    ErrAtTxt(Pos, #130 + 'tiquette ' + IStr(Num) + ' inconnue');
    Exit;
  End;
  If LabF^[L].IsFmt Then
  Begin
    ErrAtTxt(Pos, 'l''' + #130 + 'tiquette ' + IStr(Num) + ' est celle d''un FORMAT');
    Exit;
  End;
  LabF^[L].Used := True;
  LabIR := LabF^[L].IRLab;
End;

{ valeur entiere (convertie) d'une expression }
Procedure GenInt(N : LongInt);
Begin
  If Nd^[N].Typ = TY_INT Then GenValue(N)
  Else If IsRealTy(Nd^[N].Typ) Then GenConvTo(N, TY_INT)
  Else
  Begin
    ErrAtTxt(Nd^[N].Pos, 'expression enti' + #138 + 're attendue');
    PushI(0);
  End;
End;

{ valeur sur la pile (type T) -> memoire a l'adresse de la case Ofs (cadre) }
Procedure StoreTmpMem(T, Ofs : LongInt);
Begin
  Case T Of
    TY_INT, TY_LOG : Emit(IR_STLOC, Ofs, M_I4, 4);
    TY_REAL : Emit(IR_STLOC, Ofs, M_R4, 4);
    TY_DBL : Emit(IR_STLOC, Ofs, M_R8, 8);
    TY_CPLX : Begin Emit(IR_STLOC, Ofs + 4, M_R4, 4); Emit(IR_STLOC, Ofs, M_R4, 4); End;
    TY_DCPLX : Begin Emit(IR_STLOC, Ofs + 8, M_R8, 8); Emit(IR_STLOC, Ofs, M_R8, 8); End;
  End;
End;

{ valeur sur la pile (type T, deja converti) -> variable N }
Procedure StoreTo(N, T : LongInt);
Var K, Sz, M, Tv : LongInt; P : PSym;
Begin
  K := Nd^[N].Sym;
  P := Sym^[K];
  Sz := P^.Size;
  M := MemOf(T, Sz);
  EnsureStorage(K);
  If (Nd^[N].Op = N_VAR) And (P^.Area = AR_BSS) Then
  Begin
    If IsCplxTy(T) Then
    Begin
      Emit(IR_STBSS, P^.AOfs + CHalf(T), M, MemSize(M, 0));
      Emit(IR_STBSS, P^.AOfs, M, MemSize(M, 0));
    End
    Else Emit(IR_STBSS, P^.AOfs, M, MemSize(M, 0));
    Exit;
  End;
  Tv := TmpAlloc;
  If IsCplxTy(T) Then CplxToTmp(Tv)
  Else If (T = TY_REAL) Or (T = TY_DBL) Then Emit(IR_STLOC, Tv, M_R8, 8)
  Else Emit(IR_STLOC, Tv, M_I4, 4);
  GenAddr(N);
  If IsCplxTy(T) Then
  Begin
    Emit(IR_LDLOC, Tv, M_R8, 8);
    Emit(IR_LDLOC, Tv + 8, M_R8, 8);
  End
  Else If (T = TY_REAL) Or (T = TY_DBL) Then Emit(IR_LDLOC, Tv, M_R8, 8)
  Else Emit(IR_LDLOC, Tv, M_I4, 4);
  StoreInd(T, Sz);
End;

Function IsLValue(N : LongInt) : Boolean;
Begin
  IsLValue := False;
  Case Nd^[N].Op Of
    N_VAR : IsLValue := (Nd^[N].Sym >= 0) And (Sym^[Nd^[N].Sym]^.NDim = 0) And (Sym^[Nd^[N].Sym]^.Kind = SY_VAR);
    N_ELEM : IsLValue := True;
    N_SUBSTR : IsLValue := (Nd^[Nd^[N].L].Op = N_VAR) Or (Nd^[Nd^[N].L].Op = N_ELEM);
  End;
End;

{ affectation T = V }
Procedure GenAssign(T, V : LongInt);
Var TT : LongInt;
Begin
  If Not IsLValue(T) Then
  Begin
    If Nd^[T].Op = N_VAR Then ErrAtTxt(Nd^[T].Pos, 'affectation d''un tableau entier ou d''un nom qui n''est pas une variable')
    Else ErrAtTxt(Nd^[T].Pos, 'variable attendue ' + #133 + ' gauche de =');
    Exit;
  End;
  TT := Nd^[T].Typ;
  If TT = TY_CHAR Then
  Begin
    If Nd^[V].Typ <> TY_CHAR Then Begin ErrAtTxt(Nd^[V].Pos, 'affectation d''une valeur ' + TyName(Nd^[V].Typ, 4) + ' ' + #133 + ' une variable CHARACTER'); Exit; End;
    GenChar(T);
    GenChar(V);
    CallF('CAssign', VK_NONE);
    Exit;
  End;
  If (TT = TY_LOG) <> (Nd^[V].Typ = TY_LOG) Then
  Begin
    ErrAtTxt(Nd^[V].Pos, 'affectation d''une valeur ' + TyName(Nd^[V].Typ, 4) + ' ' + #133 + ' une variable ' + TyName(TT, 4));
    Exit;
  End;
  If Nd^[V].Typ = TY_CHAR Then
  Begin
    ErrAtTxt(Nd^[V].Pos, 'affectation d''une cha' + #140 + 'ne ' + #133 + ' une variable ' + TyName(TT, 4));
    Exit;
  End;
  If TT = TY_LOG Then GenValue(V) Else GenConvTo(V, TT);
  StoreTo(T, TT);
End;

{ ---------------- appels ---------------- }

{ un argument effectif : adresse puis longueur (taille pour un nombre) }
Procedure PushActual(A : LongInt);
Var S, Id, Pr, T, Tm : LongInt; P : PSym;
Begin
  Case Nd^[A].Op Of
    N_PROCNAME :
      Begin
        S := Nd^[A].Sym;
        P := Sym^[S];
        Pr := FindProc(P^.Name);
        If P^.IsDummy Then
        Begin
          DummySlot(S);
          Emit(IR_LDBSS, P^.AddrSlot, M_I4, 4);
        End
        Else If (Pr >= 0) And Prc^[Pr]^.Defined And (Prc^[Pr]^.Wrap > 0) And (P^.Kind <> SY_INTR) Then
          Emit(IR_PUSHFN, Prc^[Pr]^.Wrap, 0, 0)
        Else
        Begin
          Id := IntrLookup(P^.Name);
          If (Id > 0) And ((P^.Kind = SY_INTR) Or Not P^.IsExt) Then
          Begin
            If Not IntrPassable(Id) Then
            Begin
              ErrAtTxt(Nd^[A].Pos, 'la fonction intrins' + #138 + 'que ' + P^.Name + ' ne peut pas ' + #136 + 'tre pass' + #130 + 'e en argument');
              PushI(0);
            End
            Else Emit(IR_PUSHFN, ThunkFor(Id), 0, 0);
          End
          Else
          Begin
            ErrAtTxt(Nd^[A].Pos, 'proc' + #130 + 'dure ' + P^.Name + ' introuvable (argument)');
            PushI(0);
          End;
        End;
        PushI(0);
      End;
    N_VAR, N_ELEM :
      Begin
        If Nd^[A].Typ = TY_CHAR Then GenChar(A)
        Else
        Begin
          S := Nd^[A].Sym;
          If (Nd^[A].Op = N_VAR) And (Sym^[S]^.Kind <> SY_VAR) Then
          Begin
            ErrAtTxt(Nd^[A].Pos, 'argument incorrect : ' + Sym^[S]^.Name);
            PushI(0); PushI(0);
            Exit;
          End;
          GenAddr(A);
          PushI(Sym^[S]^.Size);
        End;
      End;
    N_SUBSTR : GenChar(A);
    N_STAR : ;
  Else
    T := Nd^[A].Typ;
    If T = TY_CHAR Then GenChar(A)
    Else
    Begin
      Tm := TmpAlloc;
      GenValue(A);
      StoreTmpMem(T, Tm);
      Emit(IR_LDLOCA, Tm, 0, 0);
      PushI(TySize(T));
    End;
  End;
End;

Function VKOfFunc(T : LongInt) : LongInt;
Begin
  Case T Of
    TY_INT, TY_LOG : VKOfFunc := VK_I4;
    TY_REAL, TY_DBL : VKOfFunc := VK_R8;
  Else
    VKOfFunc := VK_NONE;
  End;
End;

{ appel d'une fonction (N_CALL) ou d'un sous-programme (IsSub) ; une
  SUBROUTINE laisse sur la pile le numero du retour secondaire }
Procedure GenCall(N : LongInt; IsSub : Boolean);
Var S, Pr, A, T, K, I, Tr, CL, VK, NA, LNA, LKind, LTyp : LongInt; P : PSym; Hid, Indirect, Lib : Boolean;
    Nm, M2 : String;
Begin
  S := Nd^[N].Sym;
  P := Sym^[S];
  Nm := P^.Name;
  T := Nd^[N].Typ;
  Indirect := P^.IsDummy;
  Lib := False;
  Pr := -1;
  If Not Indirect Then
  Begin
    Pr := FindProc(Nm);
    If (Pr < 0) Or Not Prc^[Pr]^.Defined Then
    Begin
      If LibInfo(Nm, M2, LKind, LTyp, LNA) Then Lib := True
      Else
      Begin
        If (Pr < 0) Or Not Prc^[Pr]^.Searched Then
          ErrAtTxt(Nd^[N].Pos, 'sous-programme ou fonction introuvable : ' + Nm);
        If Not IsSub Then
        Begin
          If T = TY_CHAR Then Begin PushI(0); PushI(0); End
          Else If IsCplxTy(T) Then Begin PushReal(0.0); PushReal(0.0); End
          Else If IsRealTy(T) Then PushReal(0.0) Else PushI(0);
        End
        Else PushI(0);
        Exit;
      End;
    End;
  End;
  If Lib Then
  Begin
    If IsSub <> (LKind = PK_SUB) Then
    Begin
      If IsSub Then ErrAtTxt(Nd^[N].Pos, Nm + ' est une fonction de la biblioth' + #138 + 'que (pas une SUBROUTINE)')
      Else ErrAtTxt(Nd^[N].Pos, Nm + ' est un sous-programme de la biblioth' + #138 + 'que (CALL ' + Nm + ')');
    End;
    If Nd^[N].NArg > LNA Then ErrAtTxt(Nd^[N].Pos, 'trop d''arguments pour ' + Nm + ' (' + IStr(LNA) + ' au plus)');
    If (LKind = PK_FUNC) And (T <> LTyp) Then
      ErrAtTxt(Nd^[N].Pos, 'la fonction ' + Nm + ' est de type ' + TyName(LTyp, 4) + ' (d' + #130 + 'clarer son type)');
    A := Nd^[N].L; NA := 0;
    While A <> 0 Do
    Begin
      If Nd^[A].Op = N_STAR Then ErrAtTxt(Nd^[A].Pos, 'retour secondaire impossible pour ' + Nm);
      If NA < LNA Then PushActual(A);
      Inc(NA);
      A := Nd^[A].Next;
    End;
    While NA < LNA Do Begin PushI(0); PushI(0); Inc(NA); End;
    If LKind = PK_SUB Then CallF(M2, VK_I4)
    Else
    Begin
      CallF(M2, VKOfFunc(LTyp));
      RoundIf(LTyp);
    End;
    Exit;
  End;
  If Not Indirect Then
  Begin
    If IsSub And (Prc^[Pr]^.Kind <> PK_SUB) Then
      ErrAtTxt(Nd^[N].Pos, Nm + ' n''est pas une SUBROUTINE')
    Else If Not IsSub And (Prc^[Pr]^.Kind <> PK_FUNC) Then
      ErrAtTxt(Nd^[N].Pos, Nm + ' n''est pas une FUNCTION')
    Else If Not IsSub And (Prc^[Pr]^.Typ <> T) Then
      ErrAtTxt(Nd^[N].Pos, 'fonction ' + Nm + ' : type ' + TyName(T, 4) + ' ici, ' + TyName(Prc^[Pr]^.Typ, 4) + ' dans sa d' + #130 + 'finition');
    If Nd^[N].NArg <> Prc^[Pr]^.ArgCnt Then
      ErrAtTxt(Nd^[N].Pos, 'nombre d''arguments incorrect pour ' + Nm + ' : ' + IStr(Nd^[N].NArg) + ' au lieu de ' + IStr(Prc^[Pr]^.ArgCnt))
    Else
    Begin
      A := Nd^[N].L; I := 0;
      While A <> 0 Do
      Begin
        K := IntL^[Prc^[Pr]^.ArgFirst + I];
        If (K < 0) <> (Nd^[A].Op = N_STAR) Then
          ErrAtTxt(Nd^[A].Pos, 'argument ' + IStr(I + 1) + ' de ' + Nm + ' : retour secondaire (*' + #130 + 'tiquette) mal plac' + #130)
        Else If (K >= 0) And (Nd^[A].Op <> N_PROCNAME) And (Sym^[K]^.Typ <> Nd^[A].Typ) And
                (Sym^[K]^.Kind = SY_VAR) And (Sym^[K]^.Typ <> TY_NONE) And (Nd^[A].Typ <> TY_NONE) Then
          WarnAtTxt(Nd^[A].Pos, 'argument ' + IStr(I + 1) + ' de ' + Nm + ' : ' + TyName(Nd^[A].Typ, 4) + ' au lieu de ' + TyName(Sym^[K]^.Typ, 4));
        Inc(I);
        A := Nd^[A].Next;
      End;
    End;
    Hid := Prc^[Pr]^.Hidden And Not IsSub;
  End
  Else
  Begin
    DummySlot(S);
    Hid := Not IsSub And ((T = TY_CHAR) Or IsCplxTy(T));
  End;
  Tr := 0; CL := 0;
  If Hid Then
  Begin
    Tr := TmpAlloc;
    If T = TY_CHAR Then
    Begin
      CL := P^.CLen;
      If CL < 0 Then
      Begin
        ErrAtTxt(Nd^[N].Pos, 'fonction CHARACTER*(*) ' + Nm + ' : d' + #130 + 'clarer sa longueur ici');
        CL := 1;
      End;
      K := CL;
      If Not Indirect And (Prc^[Pr]^.CLen > K) Then K := Prc^[Pr]^.CLen;
      PushI(K);
      CallF('TAlloc', VK_I4);
      Emit(IR_STLOC, Tr, M_I4, 4);
      StmtUsesTmp := True;
      Emit(IR_LDLOC, Tr, M_I4, 4);
      PushI(CL);
    End
    Else
    Begin
      Emit(IR_LDLOCA, Tr, 0, 0);
      PushI(0);
    End;
  End;
  A := Nd^[N].L;
  While A <> 0 Do
  Begin
    PushActual(A);
    A := Nd^[A].Next;
  End;
  If IsSub Then VK := VK_I4
  Else If Hid Then VK := VK_NONE
  Else VK := VKOfFunc(T);
  If Indirect Then
  Begin
    Emit(IR_LDBSS, P^.AddrSlot, M_I4, 4);
    Emit(IR_CALLP, VK, 0, 0);
  End
  Else Emit(IR_CALL, Prc^[Pr]^.Wrap, VK, 0);
  If Hid Then
  Begin
    If T = TY_CHAR Then
    Begin
      Emit(IR_LDLOC, Tr, M_I4, 4);
      PushI(CL);
    End
    Else
    Begin
      Emit(IR_LDLOCA, Tr, 0, 0);
      LoadInd(T, TySize(T));
    End;
  End;
End;

{ ---------------- fonctions-instruction ---------------- }

Procedure GenStFn(N : LongInt);
Var S, A, I, D, Ofs, L, E, T, Tr, SvCur : LongInt; P, Q : PSym; Nm : String; SX : TXState;
    SvXS, SvXLim : LongInt; SvErr : Boolean;
Begin
  S := Nd^[N].Sym;
  P := Sym^[S];
  If Nd^[N].NArg <> P^.SFNArg Then
  Begin
    ErrAtTxt(Nd^[N].Pos, 'nombre d''arguments incorrect pour la fonction-instruction ' + P^.Name);
    PushI(0);
    Exit;
  End;
  For I := 1 To SFActN Do
    If SFActive[I] = S Then
    Begin
      ErrAtTxt(Nd^[N].Pos, 'fonction-instruction r' + #130 + 'cursive : ' + P^.Name);
      PushI(0);
      Exit;
    End;
  { arguments sur la pile }
  A := Nd^[N].L; I := 0;
  While A <> 0 Do
  Begin
    D := IntL^[P^.SFArg0 + 2 * I];
    Q := Sym^[D];
    If (Q^.Typ = TY_CHAR) <> (Nd^[A].Typ = TY_CHAR) Or ((Q^.Typ = TY_LOG) <> (Nd^[A].Typ = TY_LOG)) Then
    Begin
      ErrAtTxt(Nd^[A].Pos, 'argument ' + IStr(I + 1) + ' de ' + P^.Name + ' : type incompatible');
      If Q^.Typ = TY_CHAR Then Begin PushI(0); PushI(0); End
      Else If IsCplxTy(Q^.Typ) Then Begin PushReal(0.0); PushReal(0.0); End
      Else If IsRealTy(Q^.Typ) Then PushReal(0.0) Else PushI(0);
    End
    Else If Q^.Typ = TY_CHAR Then GenChar(A)
    Else If Q^.Typ = TY_LOG Then GenValue(A)
    Else GenConvTo(A, Q^.Typ);
    Inc(I);
    A := Nd^[A].Next;
  End;
  { pile -> cases des muets (dernier d'abord) }
  For I := P^.SFNArg - 1 DownTo 0 Do
  Begin
    D := IntL^[P^.SFArg0 + 2 * I];
    Q := Sym^[D];
    If Q^.Typ = TY_CHAR Then
    Begin
      If Q^.Area = AR_NONE Then
      Begin
        Q^.Area := AR_DUMMY; Q^.AddrSlot := BssAlloc(4, 4); Q^.LenSlot := BssAlloc(4, 4);
      End;
      Emit(IR_STBSS, Q^.LenSlot, M_I4, 4);
      Emit(IR_STBSS, Q^.AddrSlot, M_I4, 4);
    End
    Else
    Begin
      EnsureStorage(D);
      If IsCplxTy(Q^.Typ) Then
      Begin
        Emit(IR_STBSS, Q^.AOfs + CHalf(Q^.Typ), MemOf(Q^.Typ, Q^.Size), MemSize(MemOf(Q^.Typ, Q^.Size), 0));
        Emit(IR_STBSS, Q^.AOfs, MemOf(Q^.Typ, Q^.Size), MemSize(MemOf(Q^.Typ, Q^.Size), 0));
      End
      Else Emit(IR_STBSS, Q^.AOfs, MemOf(Q^.Typ, Q^.Size), MemSize(MemOf(Q^.Typ, Q^.Size), 0));
    End;
  End;
  { expression de la fonction }
  XSave(SX);
  SvXS := XS; SvXLim := XLim; SvCur := CurSt; SvErr := XErrFlag;
  For I := 0 To P^.SFNArg - 1 Do
  Begin
    Ofs := IntL^[P^.SFArg0 + 2 * I + 1];
    L := StrPool.P^[Ofs];
    Nm := '';
    For D := 1 To L Do Nm := Nm + Chr(StrPool.P^[Ofs + D]);
    Inc(SFOvN);
    SFOvName[SFOvN] := Nm;
    SFOvSym[SFOvN] := IntL^[P^.SFArg0 + 2 * I];
  End;
  Inc(SFActN);
  SFActive[SFActN] := S;
  CurSt := P^.SFStmt;
  XErrFlag := False;
  XBegin(P^.SFFrom, P^.SFTo);
  E := PExpr;
  XExpectEnd;
  T := P^.Typ;
  If T = TY_CHAR Then
  Begin
    If Nd^[E].Typ <> TY_CHAR Then Begin ErrAtTxt(Nd^[E].Pos, 'fonction-instruction CHARACTER : cha' + #140 + 'ne attendue'); PushI(0); PushI(0); End
    Else If P^.CLen >= 0 Then
    Begin
      Tr := TmpAlloc;
      PushI(P^.CLen);
      CallF('TAlloc', VK_I4);
      Emit(IR_STLOC, Tr, M_I4, 4);
      StmtUsesTmp := True;
      Emit(IR_LDLOC, Tr, M_I4, 4);
      PushI(P^.CLen);
      GenChar(E);
      CallF('CAssign', VK_NONE);
      Emit(IR_LDLOC, Tr, M_I4, 4);
      PushI(P^.CLen);
    End
    Else GenChar(E);
  End
  Else If (T = TY_LOG) <> (Nd^[E].Typ = TY_LOG) Or (Nd^[E].Typ = TY_CHAR) Then
  Begin
    ErrAtTxt(Nd^[E].Pos, 'fonction-instruction ' + P^.Name + ' : type de l''expression incompatible');
    If IsCplxTy(T) Then Begin PushReal(0.0); PushReal(0.0); End
    Else If IsRealTy(T) Then PushReal(0.0) Else PushI(0);
  End
  Else If T = TY_LOG Then GenValue(E)
  Else GenConvTo(E, T);
  Dec(SFActN);
  SFOvN := SFOvN - P^.SFNArg;
  XRestore(SX);
  XS := SvXS; XLim := SvXLim; CurSt := SvCur; XErrFlag := SvErr;
End;

{ ---------------- fonctions intrinseques passees en argument ---------------- }

Function ThunkFor(Id : LongInt) : LongInt;
Var Saved : TGenCtx; F, NA, AT, RT, H, P, I, A, First, Last, N, Ret, Tv, RA, VK : LongInt;
    SvTmpN, SvTmpUsed : LongInt; SvTmp : Array[0..TMPMAX - 1] Of LongInt; SvUse : Boolean;
Begin
  For I := 1 To ThunkN Do
    If ThunkId[I] = Id Then Begin ThunkFor := ThunkFn[I]; Exit; End;
  If INTR_FAM[Id] In [F_MOD, F_SIGN, F_DIM, F_DPROD, F_ATAN2, F_INDEX] Then NA := 2 Else NA := 1;
  AT := INTR_ARG[Id];
  If AT = 0 Then AT := TY_REAL;
  RT := INTR_RES[Id];
  If RT = 0 Then RT := AT;
  If (INTR_FAM[Id] = F_ABS) And IsCplxTy(AT) Then Begin If AT = TY_DCPLX Then RT := TY_DBL Else RT := TY_REAL; End;
  If IsCplxTy(RT) Then H := 1 Else H := 0;
  P := 2 * NA + 2 * H;
  SvTmpN := TmpN; SvTmpUsed := TmpUsed; SvUse := StmtUsesTmp;
  Move(TmpOfs, SvTmp, SizeOf(TmpOfs));
  SaveCtx(Saved);
  F := FuncNew(FK_SUB);
  Fn^[F]^.Name := 'intrinseque ' + INTR_NAMES[Id];
  Fn^[F]^.Level := 1;
  G.Fn_ := F; CurFn := F;
  G.Level := 1;
  G.Checks := DoChecks;
  Fn^[F]^.ArgBytes := 4 * P;
  Ret := LocalAlloc(8, 4);
  TmpNewFunc;
  First := 0; Last := 0;
  For I := 0 To NA - 1 Do
  Begin
    A := NewNode(N_ARGREF, AT);
    Nd^[A].CI := 8 + 4 * (P - 1 - (2 * H + 2 * I));
    If AT = TY_CHAR Then Nd^[A].Size := -1;
    If First = 0 Then First := A Else Nd^[Last].Next := A;
    Last := A;
  End;
  N := NewNode(N_INTR, RT);
  Nd^[N].Sub := Id; Nd^[N].L := First; Nd^[N].NArg := NA; Nd^[N].X3 := AT;
  GenValue(N);
  VK := VKOfFunc(RT);
  If H = 1 Then
  Begin
    Tv := TmpAlloc;
    CplxToTmp(Tv);
    RA := 8 + 4 * (P - 1);
    Emit(IR_LDLOC, RA, M_I4, 4);
    Emit(IR_LDLOC, Tv, M_R8, 8);
    Emit(IR_STIND, 0, MemOf(RT, 0), MemSize(MemOf(RT, 0), 0));
    Emit(IR_LDLOC, RA, M_I4, 4);
    Emit(IR_LDLOC, Tv + 8, M_R8, 8);
    Emit(IR_STIND, CHalf(RT), MemOf(RT, 0), MemSize(MemOf(RT, 0), 0));
    VK := VK_NONE;
  End
  Else If VK = VK_I4 Then Emit(IR_STLOC, Ret, M_I4, 4)
  Else Emit(IR_STLOC, Ret, M_R8, 8);
  Emit(IR_RET, 4 * P, VK, Ret);
  Fn^[F]^.RetVK := VK;
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  TmpN := SvTmpN; TmpUsed := SvTmpUsed; StmtUsesTmp := SvUse;
  Move(SvTmp, TmpOfs, SizeOf(TmpOfs));
  Inc(ThunkN);
  ThunkId[ThunkN] := Id; ThunkFn[ThunkN] := F;
  ThunkFor := F;
End;

{ ---------------- conditions ---------------- }

Procedure GenCondJF(N, L : LongInt);
Begin
  If Nd^[N].Typ <> TY_LOG Then
  Begin
    ErrAtTxt(Nd^[N].Pos, 'condition LOGICAL attendue (' + TyName(Nd^[N].Typ, 4) + ')');
    Exit;
  End;
  If Nd^[N].IsC Then
  Begin
    If Nd^[N].CI = 0 Then Emit(IR_JMP, L, 0, 0);
    Exit;
  End;
  GenValue(N);
  ReleaseTmp;
  Emit(IR_JF, L, 0, 0);
End;

{ ---------------- DO ---------------- }

Function BlkPush(Kind : LongInt) : LongInt;
Begin
  If BlkN >= MAXBLK Then
  Begin
    ErrSt('blocs DO et IF trop imbriqu' + #130 + 's');
    BlkPush := 0;
    Exit;
  End;
  Inc(BlkN);
  FillChar(Blk[BlkN], SizeOf(TBlk), 0);
  Blk[BlkN].Kind := Kind;
  Blk[BlkN].St := CurSt;
  BlkPush := BlkN;
End;

{ debut d'une boucle DO var = e1, e2 [, e3] (texte deja positionne sur var) }
Procedure DoLoopHead(B : LongInt; V : LongInt);
Var T, E1, E2, E3, T1, T2 : LongInt;
Begin
  T := Nd^[V].Typ;
  E1 := PExpr;
  XExpect(XT_COMMA);
  E2 := PExpr;
  If XAccept(XT_COMMA) Then E3 := PExpr Else E3 := MkInt(1);
  If XErrFlag Then Exit;
  If Not IsNumTy(Nd^[E1].Typ) Or Not IsNumTy(Nd^[E2].Typ) Or Not IsNumTy(Nd^[E3].Typ) Or
     IsCplxTy(Nd^[E1].Typ) Or IsCplxTy(Nd^[E2].Typ) Or IsCplxTy(Nd^[E3].Typ) Then
  Begin
    ErrAtTxt(Nd^[E1].Pos, 'bornes num' + #130 + 'riques attendues dans DO');
    Exit;
  End;
  If Nd^[E3].IsC And (CVal(E3) = 0.0) Then ErrAtTxt(Nd^[E3].Pos, 'pas nul dans DO');
  If T = TY_INT Then Blk[B].T3 := LocalAlloc(4, 4) Else Blk[B].T3 := LocalAlloc(8, 8);
  Blk[B].Cnt := LocalAlloc(4, 4);
  Blk[B].VTyp := T;
  T1 := TmpAlloc; T2 := TmpAlloc;
  If T = TY_INT Then
  Begin
    GenConvTo(E1, T); Emit(IR_STLOC, T1, M_I4, 4);
    GenConvTo(E2, T); Emit(IR_STLOC, T2, M_I4, 4);
    GenConvTo(E3, T); Emit(IR_STLOC, Blk[B].T3, M_I4, 4);
    Emit(IR_LDLOC, T1, M_I4, 4);
    StoreTo(V, T);
    Emit(IR_LDLOC, T2, M_I4, 4);
    Emit(IR_LDLOC, T1, M_I4, 4);
    Emit(IR_BIN, BO_SUB, OK_I4, 0);
    Emit(IR_LDLOC, Blk[B].T3, M_I4, 4);
    Emit(IR_BIN, BO_ADD, OK_I4, 0);
    Emit(IR_LDLOC, Blk[B].T3, M_I4, 4);
    Emit(IR_BIN, BO_DIV, OK_I4, 0);
  End
  Else
  Begin
    GenConvTo(E1, T); Emit(IR_STLOC, T1, M_R8, 8);
    GenConvTo(E2, T); Emit(IR_STLOC, T2, M_R8, 8);
    GenConvTo(E3, T); Emit(IR_STLOC, Blk[B].T3, M_R8, 8);
    Emit(IR_LDLOC, T1, M_R8, 8);
    StoreTo(V, T);
    Emit(IR_LDLOC, T2, M_R8, 8);
    Emit(IR_LDLOC, T1, M_R8, 8);
    Emit(IR_BIN, BO_SUB, OK_R8, 0);
    Emit(IR_LDLOC, Blk[B].T3, M_R8, 8);
    Emit(IR_BIN, BO_ADD, OK_R8, 0);
    Emit(IR_LDLOC, Blk[B].T3, M_R8, 8);
    RealDivCheck;
    Emit(IR_BIN, BO_DIV, OK_R8, 0);
    Emit(IR_INTR, 26, 0, 0);
    CallF('RToI', VK_I4);
  End;
  Emit(IR_STLOC, Blk[B].Cnt, M_I4, 4);
  ReleaseTmp;
  Blk[B].Top := NewLabel;
  Blk[B].Cont := NewLabel;
  Blk[B].ExitL := NewLabel;
  EmitLabel(Blk[B].Top);
  Emit(IR_LDLOC, Blk[B].Cnt, M_I4, 4);
  PushI(0);
  Emit4(IR_JCMP, Blk[B].ExitL, CC_LE, OK_I4, 0);
End;

{ fin d'une boucle (increment) }
Procedure DoLoopTail(B, V : LongInt);
Var T : LongInt;
Begin
  EmitLabel(Blk[B].Cont);
  T := Blk[B].VTyp;
  If Blk[B].Kind = BK_DO Then
  Begin
    TmpReset;
    GenValue(V);
    If T = TY_INT Then
    Begin
      Emit(IR_LDLOC, Blk[B].T3, M_I4, 4);
      Emit(IR_BIN, BO_ADD, OK_I4, 0);
    End
    Else
    Begin
      Emit(IR_LDLOC, Blk[B].T3, M_R8, 8);
      Emit(IR_BIN, BO_ADD, OK_R8, 0);
      RoundIf(T);
    End;
    StoreTo(V, T);
    Emit(IR_LDLOC, Blk[B].Cnt, M_I4, 4);
    Emit(IR_ADDI, -1, 0, 0);
    Emit(IR_STLOC, Blk[B].Cnt, M_I4, 4);
  End;
  Emit(IR_JMP, Blk[B].Top, 0, 0);
  EmitLabel(Blk[B].ExitL);
End;

{ noeud de la variable d'une boucle DO }
Function DoVarNode(S : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(N_VAR, Sym^[S]^.Typ);
  Nd^[N].Sym := S;
  Nd^[N].Size := Sym^[S]^.Size;
  DoVarNode := N;
End;

Procedure CloseDo(B : LongInt);
Var V : LongInt;
Begin
  V := 0;
  If Blk[B].Kind = BK_DO Then V := DoVarNode(Blk[B].VSym);
  DoLoopTail(B, V);
End;

{ DO [etiq [,]] var = e1, e2 [, e3]  /  DO [etiq [,]] WHILE (cond) }
Procedure GenDo(I, Lim : LongInt; IsWhile : Boolean);
Var B, Lab, V, C : LongInt;
Begin
  XBegin(I + 2, Lim);
  Lab := 0;
  If XTok = XT_INT Then
  Begin
    Lab := XInt;
    NextX;
    XAccept(XT_COMMA);
    If FindLab(Lab) < 0 Then Begin ErrSt(#130 + 'tiquette ' + IStr(Lab) + ' de fin de boucle inconnue'); End;
  End;
  B := BlkPush(BK_DO);
  If B = 0 Then Exit;
  Blk[B].TermLab := Lab;
  If IsWhile Then
  Begin
    Blk[B].Kind := BK_WHILE;
    If (XTok <> XT_ID) Or (XName <> 'WHILE') Then Begin XErr('WHILE attendu'); Exit; End;
    NextX;
    Blk[B].Top := NewLabel;
    Blk[B].Cont := NewLabel;
    Blk[B].ExitL := NewLabel;
    EmitLabel(Blk[B].Top);
    XExpect(XT_LPAR);
    C := PExpr;
    XExpect(XT_RPAR);
    XExpectEnd;
    If XErrFlag Then Exit;
    GenCondJF(C, Blk[B].ExitL);
    Exit;
  End;
  If XTok <> XT_ID Then Begin XErr('variable de boucle attendue'); Exit; End;
  V := PNameRef(False);
  If (Nd^[V].Op <> N_VAR) Or Not IsLValue(V) Then Begin ErrAtTxt(Nd^[V].Pos, 'variable simple attendue apr' + #138 + 's DO'); XErrFlag := True; Exit; End;
  If (Nd^[V].Typ <> TY_INT) And Not IsRealTy(Nd^[V].Typ) Then
  Begin
    ErrAtTxt(Nd^[V].Pos, 'variable de boucle INTEGER, REAL ou DOUBLE PRECISION attendue');
    XErrFlag := True;
    Exit;
  End;
  Blk[B].VSym := Nd^[V].Sym;
  XExpect(XT_EQ);
  If XErrFlag Then Exit;
  DoLoopHead(B, V);
  XExpectEnd;
End;

{ fermeture des boucles terminees par l'etiquette Lab }
Procedure CloseLabelLoops(Lab : LongInt);
Var I : LongInt; Found : Boolean;
Begin
  Found := False;
  For I := 1 To BlkN Do
    If (Blk[I].Kind <> BK_IF) And (Blk[I].TermLab = Lab) Then Found := True;
  If Not Found Then Exit;
  While (BlkN > 0) And (Blk[BlkN].Kind <> BK_IF) And (Blk[BlkN].TermLab = Lab) Do
  Begin
    CloseDo(BlkN);
    Dec(BlkN);
  End;
  For I := 1 To BlkN Do
    If (Blk[I].Kind <> BK_IF) And (Blk[I].TermLab = Lab) Then
    Begin
      ErrSt('boucle DO ' + IStr(Lab) + ' mal imbriqu' + #130 + 'e (bloc IF ou autre DO non ferm' + #130 + ')');
      Exit;
    End;
End;

Function InnerDo : LongInt;
Var I : LongInt;
Begin
  InnerDo := 0;
  For I := BlkN DownTo 1 Do
    If Blk[I].Kind <> BK_IF Then Begin InnerDo := I; Exit; End;
End;

{ ---------------- GOTO, IF ---------------- }

Procedure GenGoto(I, Lim : LongInt);
Var Labs : Array[1..256] Of LongInt; Pos : Array[1..256] Of LongInt; N, K, E, T, Lend : LongInt; V : LongInt;
Begin
  XBegin(I + 4, Lim);
  If XTok = XT_INT Then
  Begin
    Emit(IR_JMP, LabIR(XInt, XTPos), 0, 0);
    NextX;
    XExpectEnd;
    Exit;
  End;
  If XTok = XT_LPAR Then
  Begin
    { GOTO (l1, l2, ...) [,] i }
    NextX;
    N := 0;
    Repeat
      If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
      If N < 256 Then Begin Inc(N); Labs[N] := XInt; Pos[N] := XTPos; End;
      NextX;
    Until Not XAccept(XT_COMMA);
    XExpect(XT_RPAR);
    XAccept(XT_COMMA);
    E := PExpr;
    XExpectEnd;
    If XErrFlag Then Exit;
    T := TmpAlloc;
    GenInt(E);
    Emit(IR_STLOC, T, M_I4, 4);
    ReleaseTmp;
    For K := 1 To N Do
    Begin
      Emit(IR_LDLOC, T, M_I4, 4);
      PushI(K);
      Emit4(IR_JCMP, LabIR(Labs[K], Pos[K]), CC_EQ, OK_I4, 0);
    End;
    Exit;
  End;
  If XTok = XT_ID Then
  Begin
    { GOTO var [[,] (l1, ...)] }
    V := PNameRef(False);
    N := 0;
    XAccept(XT_COMMA);
    If XAccept(XT_LPAR) Then
    Begin
      Repeat
        If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
        If N < 256 Then Begin Inc(N); Labs[N] := XInt; Pos[N] := XTPos; End;
        NextX;
      Until Not XAccept(XT_COMMA);
      XExpect(XT_RPAR);
    End;
    XExpectEnd;
    If XErrFlag Then Exit;
    If (Nd^[V].Op <> N_VAR) Or (Nd^[V].Typ <> TY_INT) Then Begin ErrAtTxt(Nd^[V].Pos, 'variable INTEGER attendue (GOTO assign' + #130 + ')'); Exit; End;
    If N = 0 Then
      For K := UF^[CU]^.LabFirst To UF^[CU]^.LabFirst + UF^[CU]^.LabCnt - 1 Do
        If LabF^[K].Assigned And Not LabF^[K].IsFmt And (N < 256) Then
        Begin
          Inc(N); Labs[N] := LabF^[K].Num; Pos[N] := XS;
        End;
    T := TmpAlloc;
    GenValue(V);
    Emit(IR_STLOC, T, M_I4, 4);
    For K := 1 To N Do
    Begin
      Emit(IR_LDLOC, T, M_I4, 4);
      PushI(Labs[K]);
      Emit4(IR_JCMP, LabIR(Labs[K], Pos[K]), CC_EQ, OK_I4, 0);
    End;
    Emit(IR_LDLOC, T, M_I4, 4);
    CallF('GotoErr', VK_NONE);
    Exit;
  End;
  XErr(#130 + 'tiquette attendue apr' + #138 + 's GOTO');
End;

{ ASSIGN etiq TO var }
Procedure GenAssignLab(I, Lim : LongInt);
Var K, Num, L, V : LongInt;
Begin
  K := I + 6; Num := 0;
  While (K < Lim) And IsDig(StTxt.P^[K]) Do Begin If Num < 100000 Then Num := Num * 10 + StTxt.P^[K] - 48; Inc(K); End;
  If (K = I + 6) Or Not TxtIs(K, Lim, 'TO') Then Begin ErrAtTxt(K, 'ASSIGN ' + #130 + 'tiquette TO variable attendu'); Exit; End;
  L := FindLab(Num);
  If L < 0 Then Begin ErrAtTxt(I + 6, #130 + 'tiquette ' + IStr(Num) + ' inconnue'); Exit; End;
  LabF^[L].Assigned := True;
  LabF^[L].Used := True;
  XBegin(K + 2, Lim);
  If XTok <> XT_ID Then Begin XErr('variable attendue'); Exit; End;
  V := PNameRef(False);
  XExpectEnd;
  If XErrFlag Then Exit;
  If (Nd^[V].Op <> N_VAR) Or (Nd^[V].Typ <> TY_INT) Or Not IsLValue(V) Then Begin ErrAtTxt(Nd^[V].Pos, 'variable INTEGER attendue'); Exit; End;
  PushI(Num);
  StoreTo(V, TY_INT);
End;

Procedure GenExec(Kind, KwLen, I, Lim : LongInt; InLogIf : Boolean); Forward;

Procedure GenIf(I, Lim : LongInt);
Var P, C, K2, Kw2, L1, L2, L3, T, B, Lskip : LongInt;
Begin
  P := MatchPar(I + 2, Lim);
  If P < 0 Then Begin ErrSt(''')'' attendu'); Exit; End;
  XBegin(I + 3, P);
  C := PExpr;
  XExpectEnd;
  If XErrFlag Then Exit;
  XLim := Lim;
  If TxtEq(P + 1, Lim, 'THEN') Then
  Begin
    B := BlkPush(BK_IF);
    If B = 0 Then Exit;
    Blk[B].ElseL := NewLabel;
    Blk[B].EndL := NewLabel;
    GenCondJF(C, Blk[B].ElseL);
    Exit;
  End;
  If (P + 1 < Lim) And IsDig(StTxt.P^[P + 1]) Then
  Begin
    { IF (e) l1, l2, l3 }
    XBegin(P + 1, Lim);
    If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
    L1 := LabIR(XInt, XTPos); NextX; XExpect(XT_COMMA);
    If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
    L2 := LabIR(XInt, XTPos); NextX; XExpect(XT_COMMA);
    If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
    L3 := LabIR(XInt, XTPos); NextX;
    XExpectEnd;
    If XErrFlag Then Exit;
    T := Nd^[C].Typ;
    If (T <> TY_INT) And Not IsRealTy(T) Then Begin ErrAtTxt(Nd^[C].Pos, 'IF arithm' + #130 + 'tique : expression INTEGER ou REAL attendue'); Exit; End;
    GenValue(C);
    ReleaseTmp;
    If T = TY_INT Then
    Begin
      Emit(IR_DUP, 4, 0, 0); PushI(0);
      Lskip := NewLabel;
      Emit4(IR_JCMP, Lskip, CC_GE, OK_I4, 0);
      Emit(IR_POP, 4, 0, 0);
      Emit(IR_JMP, L1, 0, 0);
      EmitLabel(Lskip);
      PushI(0);
      Emit4(IR_JCMP, L2, CC_EQ, OK_I4, 0);
      Emit(IR_JMP, L3, 0, 0);
    End
    Else
    Begin
      Emit(IR_DUP, 8, 0, 0); PushReal(0.0);
      Lskip := NewLabel;
      Emit4(IR_JCMP, Lskip, CC_GE, OK_R8, 0);
      Emit(IR_POP, 8, 0, 0);
      Emit(IR_JMP, L1, 0, 0);
      EmitLabel(Lskip);
      PushReal(0.0);
      Emit4(IR_JCMP, L2, CC_EQ, OK_R8, 0);
      Emit(IR_JMP, L3, 0, 0);
    End;
    Exit;
  End;
  { IF logique }
  If P + 1 >= Lim Then Begin ErrSt('instruction attendue apr' + #138 + 's IF (...)'); Exit; End;
  Classify(P + 1, Lim, K2, Kw2);
  If K2 In [FS_DO, FS_DOWHILE, FS_ELSEIF, FS_ELSE, FS_ENDIF, FS_ENDDO, FS_END, FS_PROGRAM, FS_SUBROUTINE,
            FS_FUNCTION, FS_BLOCKDATA, FS_ENTRY, FS_FORMAT, FS_DATA, FS_TYPE, FS_DIMENSION, FS_COMMON,
            FS_PARAMETER, FS_IMPLICIT, FS_EQUIV, FS_EXTERNAL, FS_INTRINSIC, FS_SAVE, FS_UNKNOWN] Then
  Begin
    ErrAtTxt(P + 1, 'instruction impossible apr' + #138 + 's un IF logique');
    Exit;
  End;
  If K2 = FS_IF Then
  Begin
    { IF (a) IF (b) ... : seulement IF arithmetique ou logique interne }
    If TxtEq(MatchPar(P + 3, Lim) + 1, Lim, 'THEN') Then Begin ErrAtTxt(P + 1, 'IF bloc apr' + #138 + 's un IF logique'); Exit; End;
  End;
  Lskip := NewLabel;
  GenCondJF(C, Lskip);
  XErrFlag := False;
  GenExec(K2, Kw2, P + 1, Lim, True);
  EmitLabel(Lskip);
End;

Procedure GenElseIf(I, Lim : LongInt);
Var P, C, B : LongInt;
Begin
  B := BlkN;
  If (B = 0) Or (Blk[B].Kind <> BK_IF) Then Begin ErrSt('ELSE IF sans IF ... THEN'); Exit; End;
  If Blk[B].SawElse Then Begin ErrSt('ELSE IF apr' + #138 + 's ELSE'); Exit; End;
  P := MatchPar(I + 6, Lim);
  If (P < 0) Or Not TxtEq(P + 1, Lim, 'THEN') Then Begin ErrSt('ELSE IF (...) THEN attendu'); Exit; End;
  Emit(IR_JMP, Blk[B].EndL, 0, 0);
  EmitLabel(Blk[B].ElseL);
  Blk[B].ElseL := NewLabel;
  XBegin(I + 7, P);
  C := PExpr;
  XExpectEnd;
  If XErrFlag Then Exit;
  GenCondJF(C, Blk[B].ElseL);
End;

{ ---------------- STOP, PAUSE, RETURN, CALL ---------------- }

Procedure GenStopPause(I, Lim, KwLen : LongInt; IsStop : Boolean);
Var N : LongInt;
Begin
  XBegin(I + KwLen, Lim);
  If XTok = XT_EOF Then
  Begin
    PushI(0); PushI(0); PushI(0);
  End
  Else
  Begin
    N := PExpr;
    XExpectEnd;
    If XErrFlag Then Exit;
    If Nd^[N].Typ = TY_CHAR Then Begin PushI(0); GenChar(N); End
    Else If Nd^[N].Typ = TY_INT Then Begin GenValue(N); PushI(0); PushI(0); End
    Else Begin ErrAtTxt(Nd^[N].Pos, 'code entier ou cha' + #140 + 'ne attendu'); Exit; End;
  End;
  If IsStop Then CallF('Stop', VK_NONE) Else CallF('Pause', VK_NONE);
End;

Procedure GenReturn(I, Lim : LongInt);
Var N : LongInt;
Begin
  XBegin(I + 6, Lim);
  If XTok <> XT_EOF Then
  Begin
    N := PExpr;
    XExpectEnd;
    If XErrFlag Then Exit;
    If UF^[CU]^.Kind <> UK_SUB Then Begin ErrAtTxt(Nd^[N].Pos, 'RETURN avec expression seulement dans une SUBROUTINE'); Exit; End;
    If Not UF^[CU]^.HasAlt Then WarnAtTxt(Nd^[N].Pos, 'RETURN n : la SUBROUTINE n''a pas de retour secondaire (*)');
    GenInt(N);
    Emit(IR_STBSS, AltSlotB, M_I4, 4);
  End;
  Emit(IR_JMP, RetLab, 0, 0);
End;

Procedure GenCallStmt(I, Lim : LongInt);
Var Nm : String; S, N, NA, A, K, T, Pos : LongInt; Stars : Boolean;
Begin
  XBegin(I + 4, Lim);
  Pos := XTPos;
  Nm := XExpectId;
  If Nm = '' Then Exit;
  S := FindSym(Nm);
  If S < 0 Then
  Begin
    S := AddSym(Nm, 0, 0);
    Sym^[S]^.Kind := SY_PROC;
  End
  Else If (Sym^[S]^.Kind = SY_VAR) And ((Sym^[S]^.NDim > 0) Or Sym^[S]^.InCommon Or Sym^[S]^.IsFRes Or Sym^[S]^.DataInit) Then
  Begin
    ErrAtTxt(Pos, Nm + ' est une variable, pas un sous-programme');
    Exit;
  End
  Else If (Sym^[S]^.Kind = SY_PARAM) Or (Sym^[S]^.Kind = SY_STFN) Then
  Begin
    ErrAtTxt(Pos, Nm + ' n''est pas un sous-programme');
    Exit;
  End
  Else Sym^[S]^.Kind := SY_PROC;
  Sym^[S]^.Used := True;
  Sym^[S]^.CallUse := 1;
  N := NewNode(N_CALL, TY_NONE);
  Nd^[N].Sym := S;
  Nd^[N].Pos := Pos;
  NA := 0;
  If XTok = XT_LPAR Then Nd^[N].L := PArgList(NA);
  Nd^[N].NArg := NA;
  XExpectEnd;
  If XErrFlag Then Exit;
  GenCall(N, True);
  Stars := False;
  A := Nd^[N].L;
  While A <> 0 Do Begin If Nd^[A].Op = N_STAR Then Stars := True; A := Nd^[A].Next; End;
  If Not Stars Then Begin Emit(IR_POP, 4, 0, 0); Exit; End;
  T := TmpAlloc;
  Emit(IR_STLOC, T, M_I4, 4);
  ReleaseTmp;
  A := Nd^[N].L; K := 0;
  While A <> 0 Do
  Begin
    If Nd^[A].Op = N_STAR Then
    Begin
      Inc(K);
      Emit(IR_LDLOC, T, M_I4, 4);
      PushI(K);
      Emit4(IR_JCMP, LabIR(Nd^[A].CI, Nd^[A].Pos), CC_EQ, OK_I4, 0);
    End;
    A := Nd^[A].Next;
  End;
End;

{ ==================================================================== }
{ Entrees-sorties                                                      }
{ ==================================================================== }

Const
  IOK_READ = 1; IOK_WRITE = 2; IOK_OPEN = 3; IOK_CLOSE = 4; IOK_INQ = 5;
  IOK_REW = 6; IOK_BACK = 7; IOK_ENDF = 8;
  MAXSPEC = 24;

Var
  IoUnitN, IoUnitStar : LongInt;
  IoFmtKind, IoFmtLab, IoFmtN, IoRecN, IoStatN, IoErrLab, IoEndLab : LongInt;
  IoSpecCode, IoSpecN : Array[1..MAXSPEC] Of LongInt;
  IoSpecCnt : LongInt;
  IoFmtPos : LongInt;

Function IoKeyword(Var Nm : String) : Boolean;
Begin
  IoKeyword := False;
  If (XTok = XT_ID) And (TC(XP) = Ord('=')) And (TC(XP + 1) <> Ord('=')) Then
  Begin
    Nm := XName;
    NextX;
    NextX;
    IoKeyword := True;
  End;
End;

{ specification de format : * , etiquette ou expression }
Procedure IoParseFmt;
Begin
  IoFmtPos := XTPos;
  If XTok = XT_STAR Then
  Begin
    NextX;
    IoFmtKind := 1;
    Exit;
  End;
  If (XTok = XT_INT) And ((TC(XP) = Ord(',')) Or (TC(XP) = Ord(')')) Or (XP >= XLim)) Then
  Begin
    IoFmtKind := 2;
    IoFmtLab := XInt;
    NextX;
    Exit;
  End;
  IoFmtN := PExpr;
  If Nd^[IoFmtN].Typ = TY_CHAR Then IoFmtKind := 3
  Else If (Nd^[IoFmtN].Op = N_VAR) And (Nd^[IoFmtN].Typ = TY_INT) Then IoFmtKind := 4
  Else
  Begin
    ErrAtTxt(Nd^[IoFmtN].Pos, 'format attendu (' + #130 + 'tiquette, *, cha' + #140 + 'ne ou variable ASSIGN' + #130 + 'e)');
    XErrFlag := True;
  End;
End;

Function IoLabel(Var L : LongInt) : Boolean;
Begin
  IoLabel := False;
  If XTok <> XT_INT Then Begin XErr(#130 + 'tiquette attendue'); Exit; End;
  L := LabIR(XInt, XTPos);
  NextX;
  IoLabel := True;
End;

Procedure IoAddSpec(Code, N : LongInt);
Begin
  If IoSpecCnt >= MAXSPEC Then Exit;
  Inc(IoSpecCnt);
  IoSpecCode[IoSpecCnt] := Code;
  IoSpecN[IoSpecCnt] := N;
End;

{ liste de controle ( ... ) d'une instruction d'E/S }
Procedure IoCtlList(K : LongInt);
Var Nm : String; Posn, Code : LongInt; IsOut : Boolean;
Begin
  XExpect(XT_LPAR);
  Posn := 0;
  Repeat
    Inc(Posn);
    If IoKeyword(Nm) Then
    Begin
      If Nm = 'UNIT' Then
      Begin
        If XAccept(XT_STAR) Then IoUnitStar := 1 Else IoUnitN := PExpr;
      End
      Else If (Nm = 'FMT') And (K In [IOK_READ, IOK_WRITE]) Then IoParseFmt
      Else If (Nm = 'REC') And (K In [IOK_READ, IOK_WRITE]) Then IoRecN := PExpr
      Else If Nm = 'IOSTAT' Then IoStatN := PExpr
      Else If Nm = 'ERR' Then Begin If Not IoLabel(IoErrLab) Then Exit; End
      Else If (Nm = 'END') And (K = IOK_READ) Then Begin If Not IoLabel(IoEndLab) Then Exit; End
      Else If K In [IOK_OPEN, IOK_CLOSE, IOK_INQ] Then
      Begin
        Code := 0; IsOut := False;
        If (Nm = 'FILE') Or (Nm = 'NAME') And (K = IOK_OPEN) Then Code := 1
        Else If (Nm = 'STATUS') And (K <> IOK_INQ) Then Code := 2
        Else If (Nm = 'DISPOSE') And (K = IOK_CLOSE) Then Code := 2
        Else If K = IOK_OPEN Then
        Begin
          If Nm = 'ACCESS' Then Code := 3
          Else If Nm = 'FORM' Then Code := 4
          Else If Nm = 'RECL' Then Code := 5
          Else If Nm = 'BLANK' Then Code := 6
          Else If Nm = 'POSITION' Then Code := 3;
        End
        Else If K = IOK_INQ Then
        Begin
          IsOut := True;
          If Nm = 'EXIST' Then Code := 10
          Else If Nm = 'OPENED' Then Code := 11
          Else If Nm = 'NUMBER' Then Code := 12
          Else If Nm = 'NAMED' Then Code := 13
          Else If Nm = 'NAME' Then Code := 14
          Else If Nm = 'ACCESS' Then Code := 15
          Else If Nm = 'SEQUENTIAL' Then Code := 16
          Else If Nm = 'DIRECT' Then Code := 17
          Else If Nm = 'FORM' Then Code := 18
          Else If Nm = 'FORMATTED' Then Code := 19
          Else If Nm = 'UNFORMATTED' Then Code := 20
          Else If Nm = 'RECL' Then Code := 21
          Else If Nm = 'NEXTREC' Then Code := 22
          Else If Nm = 'BLANK' Then Code := 23;
          If Nm = 'FILE' Then Code := 1;
        End;
        If Code = 0 Then Begin XErr('sp' + #130 + 'cificateur inconnu ou non pris en charge : ' + Nm); Exit; End;
        IoAddSpec(Code, PExpr);
      End
      Else Begin XErr('sp' + #130 + 'cificateur inconnu ici : ' + Nm); Exit; End;
    End
    Else If Posn = 1 Then
    Begin
      If XAccept(XT_STAR) Then IoUnitStar := 1 Else IoUnitN := PExpr;
    End
    Else If (Posn = 2) And (K In [IOK_READ, IOK_WRITE]) Then IoParseFmt
    Else Begin XErr('sp' + #130 + 'cificateur NOM= attendu'); Exit; End;
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
  XExpect(XT_RPAR);
End;

{ nombre d'elements d'un tableau (sur la pile) }
Procedure GenElemCount(K : LongInt);
Begin
  If DynDims(K) Then Emit(IR_LDBSS, Sym^[K]^.DimSlot + 12 * MAXDIM, M_I4, 4)
  Else PushI(ElemCount(K));
End;

Function IoTypCode(T : LongInt) : LongInt;
Begin
  Case T Of
    TY_INT : IoTypCode := 1;
    TY_REAL, TY_DBL : IoTypCode := 2;
    TY_CPLX, TY_DCPLX : IoTypCode := 4;
    TY_LOG : IoTypCode := 6;
  Else
    IoTypCode := 7;
  End;
End;

{ un element de la liste d'E/S }
Procedure GenIoItem(N : LongInt; IsRead : Boolean);
Var K, T, Tm : LongInt; P : PSym;
Begin
  T := Nd^[N].Typ;
  If (Nd^[N].Op = N_VAR) And (Nd^[N].Sym >= 0) And (Sym^[Nd^[N].Sym]^.NDim > 0) Then
  Begin
    K := Nd^[N].Sym;
    P := Sym^[K];
    If P^.AssumedSz Then Begin ErrAtTxt(Nd^[N].Pos, 'tableau de taille ind' + #130 + 'finie (*) dans une liste d''E/S : ' + P^.Name); Exit; End;
    SymBase(K);
    PushI(IoTypCode(T));
    If T = TY_CHAR Then SymCLen(K) Else PushI(P^.Size);
    GenElemCount(K);
    CallF('IoItem', VK_NONE);
    Exit;
  End;
  If IsRead And Not IsLValue(N) Then
  Begin
    ErrAtTxt(Nd^[N].Pos, 'variable attendue dans la liste d''un READ');
    Exit;
  End;
  If T = TY_CHAR Then
  Begin
    Tm := TmpAlloc;
    GenChar(N);
    Emit(IR_STLOC, Tm, M_I4, 4);
    PushI(7);
    Emit(IR_LDLOC, Tm, M_I4, 4);
    PushI(1);
    CallF('IoItem', VK_NONE);
    Exit;
  End;
  If (T = TY_NONE) Or (Nd^[N].Op = N_PROCNAME) Then
  Begin
    ErrAtTxt(Nd^[N].Pos, 'valeur attendue dans une liste d''E/S');
    Exit;
  End;
  If IsLValue(N) Then
  Begin
    GenAddr(N);
    PushI(IoTypCode(T));
    PushI(Sym^[Nd^[N].Sym]^.Size);
  End
  Else
  Begin
    Tm := TmpAlloc;
    GenValue(N);
    StoreTmpMem(T, Tm);
    Emit(IR_LDLOCA, Tm, 0, 0);
    PushI(IoTypCode(T));
    PushI(TySize(T));
  End;
  PushI(1);
  CallF('IoItem', VK_NONE);
End;

Procedure IoList(IsRead : Boolean); Forward;

Procedure IoListItem(IsRead : Boolean);
Var E, Q, VS, C, B, V, SvLim, Start, N : LongInt;
Begin
  If XTok = XT_LPAR Then
  Begin
    E := MatchPar(XTPos, XLim);
    If E < 0 Then Begin XErr(''')'' attendu'); Exit; End;
    Q := TopFind(XTPos + 1, E, Ord('='));
    If Q >= 0 Then
    Begin
      { boucle implicite ( liste, v = e1, e2 [, e3] ) }
      Start := XTPos + 1;
      VS := Q - 1;
      While (VS > Start) And (IsAlpha(StTxt.P^[VS - 1]) Or IsDig(StTxt.P^[VS - 1])) Do Dec(VS);
      C := VS - 1;
      If (C <= Start) Or (StTxt.P^[C] <> Ord(',')) Then Begin XErr('boucle implicite incorrecte'); Exit; End;
      SvLim := XLim;
      XLim := E;
      XP := VS; NextX;
      V := PNameRef(False);
      If (Nd^[V].Op <> N_VAR) Or Not IsLValue(V) Or ((Nd^[V].Typ <> TY_INT) And Not IsRealTy(Nd^[V].Typ)) Then
      Begin
        ErrAtTxt(Nd^[V].Pos, 'variable de boucle attendue');
        XErrFlag := True; Exit;
      End;
      XExpect(XT_EQ);
      B := BlkPush(BK_DO);
      If B = 0 Then Exit;
      Blk[B].VSym := Nd^[V].Sym;
      DoLoopHead(B, V);
      XExpectEnd;
      If XErrFlag Then Begin Dec(BlkN); Exit; End;
      XLim := C;
      XP := Start; NextX;
      IoList(IsRead);
      XExpectEnd;
      CloseDo(B);
      Dec(BlkN);
      XLim := SvLim;
      XP := E + 1; NextX;
      Exit;
    End;
  End;
  N := PExpr;
  If XErrFlag Then Exit;
  GenIoItem(N, IsRead);
End;

Procedure IoList(IsRead : Boolean);
Begin
  Repeat
    IoListItem(IsRead);
    If XErrFlag Then Exit;
  Until Not XAccept(XT_COMMA);
End;

{ chaine d'un format ASSIGNe : adresse et longueur selon la variable }
Procedure GenAssignedFmt(V : LongInt);
Var K, T, Lend, Lskip : LongInt;
Begin
  T := TmpAlloc;
  GenValue(V);
  Emit(IR_STLOC, T, M_I4, 4);
  Lend := NewLabel;
  For K := UF^[CU]^.LabFirst To UF^[CU]^.LabFirst + UF^[CU]^.LabCnt - 1 Do
    If LabF^[K].IsFmt And LabF^[K].Assigned Then
    Begin
      Emit(IR_LDLOC, T, M_I4, 4);
      PushI(LabF^[K].Num);
      Emit(IR_CMP, CC_EQ, OK_I4, 0);
      Lskip := NewLabel;
      Emit(IR_JF, Lskip, 0, 0);
      Emit(IR_PUSHDATA, LabF^[K].FmtOfs, 0, 0);
      PushI(LabF^[K].FmtLen);
      CallF('IoFmt', VK_NONE);
      Emit(IR_JMP, Lend, 0, 0);
      EmitLabel(Lskip);
    End;
  Emit(IR_LDLOC, T, M_I4, 4);
  CallF('GotoErr', VK_NONE);
  EmitLabel(Lend);
End;

{ apres IoEnd : IOSTAT, ERR=, END= }
Procedure IoFinish;
Var T : LongInt;
Begin
  T := TmpAlloc;
  Emit(IR_STLOC, T, M_I4, 4);
  ReleaseTmp;
  If IoStatN <> 0 Then
  Begin
    If Not IsLValue(IoStatN) Or (Nd^[IoStatN].Typ <> TY_INT) Then
      ErrAtTxt(Nd^[IoStatN].Pos, 'IOSTAT= : variable INTEGER attendue')
    Else
    Begin
      Emit(IR_LDLOC, T, M_I4, 4);
      StoreTo(IoStatN, TY_INT);
    End;
  End;
  If IoErrLab <> 0 Then
  Begin
    Emit(IR_LDLOC, T, M_I4, 4);
    PushI(0);
    Emit4(IR_JCMP, IoErrLab, CC_GT, OK_I4, 0);
  End;
  If IoEndLab <> 0 Then
  Begin
    Emit(IR_LDLOC, T, M_I4, 4);
    PushI(0);
    Emit4(IR_JCMP, IoEndLab, CC_LT, OK_I4, 0);
  End;
End;

Function IoFlags : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If (IoStatN <> 0) Or (IoErrLab <> 0) Then F := F Or 1;
  If (IoStatN <> 0) Or (IoEndLab <> 0) Then F := F Or 2;
  IoFlags := F;
End;

Procedure IoReset;
Begin
  IoUnitN := 0; IoUnitStar := 0; IoFmtKind := 0; IoFmtLab := 0; IoFmtN := 0;
  IoRecN := 0; IoStatN := 0; IoErrLab := 0; IoEndLab := 0; IoSpecCnt := 0;
End;

{ IoBegin(kind, flags, unit) et fichier interne }
Procedure IoGenBegin(K : LongInt);
Var Internal : Boolean; S : LongInt;
Begin
  Internal := (IoUnitN <> 0) And (Nd^[IoUnitN].Typ = TY_CHAR);
  PushI(K);
  PushI(IoFlags);
  If IoUnitStar <> 0 Then PushI(-1)
  Else If Internal Then PushI(0)
  Else If IoUnitN <> 0 Then GenInt(IoUnitN)
  Else If K = IOK_INQ Then PushI(-2)
  Else Begin ErrSt('UNIT= attendu'); PushI(0); End;
  CallF('IoBegin', VK_NONE);
  If Internal Then
  Begin
    If K > IOK_WRITE Then ErrAtTxt(Nd^[IoUnitN].Pos, 'fichier interne seulement pour READ et WRITE');
    If (Nd^[IoUnitN].Op = N_VAR) And (Sym^[Nd^[IoUnitN].Sym]^.NDim > 0) Then
    Begin
      S := Nd^[IoUnitN].Sym;
      SymBase(S);
      SymCLen(S);
      GenElemCount(S);
    End
    Else
    Begin
      GenChar(IoUnitN);
      PushI(1);
    End;
    CallF('IoInternal', VK_NONE);
    If IoRecN <> 0 Then ErrAtTxt(Nd^[IoRecN].Pos, 'REC= impossible pour un fichier interne');
  End;
End;

Procedure IoGenFmt;
Var S : LongInt;
Begin
  Case IoFmtKind Of
    1 : Begin PushI(0); PushI(0); CallF('IoFmt', VK_NONE); End;
    2 :
      Begin
        S := FindLab(IoFmtLab);
        If (S < 0) Or Not LabF^[S].IsFmt Then
        Begin
          ErrAtTxt(IoFmtPos, 'FORMAT ' + IStr(IoFmtLab) + ' introuvable');
          Exit;
        End;
        LabF^[S].Used := True;
        Emit(IR_PUSHDATA, LabF^[S].FmtOfs, 0, 0);
        PushI(LabF^[S].FmtLen);
        CallF('IoFmt', VK_NONE);
      End;
    3 :
      Begin
        If (Nd^[IoFmtN].Op = N_VAR) And (Sym^[Nd^[IoFmtN].Sym]^.NDim > 0) Then
        Begin
          S := Nd^[IoFmtN].Sym;
          SymBase(S);
          SymCLen(S);
          GenElemCount(S);
          Emit(IR_BIN, BO_MUL, OK_I4, 0);
        End
        Else GenChar(IoFmtN);
        CallF('IoFmt', VK_NONE);
      End;
    4 : GenAssignedFmt(IoFmtN);
  End;
End;

{ READ, WRITE, PRINT }
Procedure GenIo(Kind, I, Lim, KwLen : LongInt);
Var K : LongInt; IsRead, HasList : Boolean;
Begin
  IoReset;
  XBegin(I + KwLen, Lim);
  IsRead := Kind = FS_READ;
  If IsRead Then K := IOK_READ Else K := IOK_WRITE;
  HasList := False;
  If (Kind <> FS_PRINT) And (XTok = XT_LPAR) Then
  Begin
    IoCtlList(K);
    If XErrFlag Then Exit;
    XAccept(XT_COMMA);
    HasList := XTok <> XT_EOF;
  End
  Else
  Begin
    If Kind = FS_WRITE Then Begin XErr('''('' attendu apr' + #138 + 's WRITE'); Exit; End;
    IoUnitStar := 1;
    IoParseFmt;
    If XErrFlag Then Exit;
    If XTok = XT_COMMA Then Begin NextX; HasList := True; End
    Else XExpectEnd;
  End;
  If XErrFlag Then Exit;
  If (IoUnitN = 0) And (IoUnitStar = 0) Then Begin ErrSt('unit' + #130 + ' attendue'); Exit; End;
  IoGenBegin(K);
  If IoFmtKind <> 0 Then IoGenFmt;
  If IoRecN <> 0 Then
  Begin
    GenInt(IoRecN);
    CallF('IoRec', VK_NONE);
  End;
  CallF('IoStart', VK_NONE);
  If HasList Then
  Begin
    IoList(IsRead);
    XExpectEnd;
  End;
  CallF('IoEnd', VK_I4);
  IoFinish;
End;

{ OPEN, CLOSE, INQUIRE }
Procedure GenFileStmt(Kind, I, Lim, KwLen : LongInt);
Var K, J, N, C : LongInt;
Begin
  IoReset;
  Case Kind Of
    FS_OPEN : K := IOK_OPEN;
    FS_CLOSE : K := IOK_CLOSE;
  Else
    K := IOK_INQ;
  End;
  XBegin(I + KwLen, Lim);
  IoCtlList(K);
  XExpectEnd;
  If XErrFlag Then Exit;
  If (K <> IOK_INQ) And (IoUnitN = 0) And (IoUnitStar = 0) Then Begin ErrSt('UNIT= attendu'); Exit; End;
  If IoUnitStar <> 0 Then Begin ErrSt('unit' + #130 + ' * impossible ici'); Exit; End;
  IoGenBegin(K);
  For J := 1 To IoSpecCnt Do
  Begin
    C := IoSpecCode[J];
    N := IoSpecN[J];
    PushI(C);
    If C = 5 Then
    Begin
      PushI(0);
      GenInt(N);
    End
    Else If C >= 10 Then
    Begin
      If Not IsLValue(N) Then Begin ErrAtTxt(Nd^[N].Pos, 'variable attendue'); Emit(IR_POP, 4, 0, 0); Continue; End;
      If C In [10, 11, 13] Then
      Begin
        If Nd^[N].Typ <> TY_LOG Then ErrAtTxt(Nd^[N].Pos, 'variable LOGICAL attendue');
      End
      Else If C In [12, 21, 22] Then
      Begin
        If Nd^[N].Typ <> TY_INT Then ErrAtTxt(Nd^[N].Pos, 'variable INTEGER attendue');
      End
      Else If Nd^[N].Typ <> TY_CHAR Then ErrAtTxt(Nd^[N].Pos, 'variable CHARACTER attendue');
      If Nd^[N].Typ = TY_CHAR Then GenChar(N)
      Else
      Begin
        GenAddr(N);
        PushI(Sym^[Nd^[N].Sym]^.Size);
      End;
    End
    Else
    Begin
      If Nd^[N].Typ <> TY_CHAR Then Begin ErrAtTxt(Nd^[N].Pos, 'cha' + #140 + 'ne attendue'); Emit(IR_POP, 4, 0, 0); Continue; End;
      GenChar(N);
    End;
    CallF('IoSpec', VK_NONE);
  End;
  CallF('IoEnd', VK_I4);
  IoFinish;
End;

{ REWIND, BACKSPACE, ENDFILE }
Procedure GenPosStmt(Kind, I, Lim, KwLen : LongInt);
Var K : LongInt;
Begin
  IoReset;
  Case Kind Of
    FS_REWIND : K := IOK_REW;
    FS_BACKSPACE : K := IOK_BACK;
  Else
    K := IOK_ENDF;
  End;
  XBegin(I + KwLen, Lim);
  If XTok = XT_LPAR Then IoCtlList(K)
  Else IoUnitN := PExpr;
  XExpectEnd;
  If XErrFlag Then Exit;
  IoGenBegin(K);
  CallF('IoEnd', VK_I4);
  IoFinish;
End;

{ ==================================================================== }
{ Une instruction executable                                           }
{ ==================================================================== }

Procedure GenExec(Kind, KwLen, I, Lim : LongInt; InLogIf : Boolean);
Var E, T, V, B, S, Pr : LongInt; Nm : String;
Begin
  Case Kind Of
    FS_ASSIGN :
      Begin
        E := TopFind(I, Lim, Ord('='));
        If E < 0 Then Begin ErrAtTxt(I, '''='' attendu'); Exit; End;
        XBegin(I, E);
        If XTok <> XT_ID Then Begin XErr('variable attendue'); Exit; End;
        T := PNameRef(False);
        XExpectEnd;
        If XErrFlag Then Exit;
        XLim := Lim;
        XBegin(E + 1, Lim);
        V := PExpr;
        XExpectEnd;
        If XErrFlag Then Exit;
        If (Nd^[T].Op = N_CALL) Then
        Begin
          ErrAtTxt(Nd^[T].Pos, Sym^[Nd^[T].Sym]^.Name + ' n''est pas un tableau (DIMENSION manquante ?)');
          Exit;
        End;
        GenAssign(T, V);
      End;
    FS_GOTO : GenGoto(I, Lim);
    FS_ASSIGNLAB : GenAssignLab(I, Lim);
    FS_IF : GenIf(I, Lim);
    FS_CONTINUE : ;
    FS_STOP : GenStopPause(I, Lim, KwLen, True);
    FS_PAUSE : GenStopPause(I, Lim, KwLen, False);
    FS_RETURN : GenReturn(I, Lim);
    FS_CALL : GenCallStmt(I, Lim);
    FS_READ, FS_WRITE, FS_PRINT : GenIo(Kind, I, Lim, KwLen);
    FS_OPEN, FS_CLOSE, FS_INQUIRE : GenFileStmt(Kind, I, Lim, KwLen);
    FS_REWIND, FS_BACKSPACE, FS_ENDFILE : GenPosStmt(Kind, I, Lim, KwLen);
    FS_EXIT, FS_CYCLE :
      Begin
        B := InnerDo;
        If B = 0 Then Begin ErrAtTxt(I, 'EXIT ou CYCLE hors d''une boucle DO'); Exit; End;
        If Kind = FS_EXIT Then Emit(IR_JMP, Blk[B].ExitL, 0, 0)
        Else Emit(IR_JMP, Blk[B].Cont, 0, 0);
      End;
    FS_DO, FS_DOWHILE :
      If InLogIf Then ErrAtTxt(I, 'DO apr' + #138 + 's un IF logique')
      Else GenDo(I, Lim, Kind = FS_DOWHILE);
    FS_ELSEIF : GenElseIf(I, Lim);
    FS_ELSE :
      Begin
        B := BlkN;
        If (B = 0) Or (Blk[B].Kind <> BK_IF) Then Begin ErrSt('ELSE sans IF ... THEN'); Exit; End;
        If Blk[B].SawElse Then Begin ErrSt('deux ELSE pour le m' + #136 + 'me IF'); Exit; End;
        Emit(IR_JMP, Blk[B].EndL, 0, 0);
        EmitLabel(Blk[B].ElseL);
        Blk[B].ElseL := 0;
        Blk[B].SawElse := True;
      End;
    FS_ENDIF :
      Begin
        B := BlkN;
        If (B = 0) Or (Blk[B].Kind <> BK_IF) Then Begin ErrSt('END IF sans IF ... THEN'); Exit; End;
        If Blk[B].ElseL <> 0 Then EmitLabel(Blk[B].ElseL);
        EmitLabel(Blk[B].EndL);
        Dec(BlkN);
      End;
    FS_ENDDO :
      Begin
        B := BlkN;
        If (B > 0) And (Blk[B].Kind <> BK_IF) And (Blk[B].TermLab = 0) Then
        Begin
          CloseDo(B);
          Dec(BlkN);
        End
        Else If (B > 0) And (Blk[B].Kind <> BK_IF) And (Stm^[CurSt].Lab <> 0) And (Blk[B].TermLab = Stm^[CurSt].Lab) Then
          { ferme par son etiquette }
        Else ErrSt('END DO sans DO');
      End;
  Else
    ErrAtTxt(I, 'instruction non prise en charge ici');
  End;
End;

{ ==================================================================== }
{ Corps des unites                                                     }
{ ==================================================================== }

Procedure StmtPosF(St : LongInt);
Var F : LongInt;
Begin
  F := (Stm^[St].Cl Shr 16) And $FF;
  Emit(IR_LINE, Stm^[St].Ln, F, 0);
  If DoChecks And (CurPosOfs >= 0) Then
  Begin
    Emit(IR_PUSHI, F * 65536 + (Stm^[St].Ln And $FFFF), 0, 0);
    Emit(IR_STBSS, CurPosOfs, M_I4, 4);
  End;
End;

{ verification d'une fonction-instruction (sans code) }
Procedure CheckStFn(St : LongInt);
Var S, I, D, Ofs, L, E, K : LongInt; P : PSym; Nm : String;
Begin
  XBegin(Stm^[St].Ofs, Stm^[St].Ofs + Stm^[St].Len);
  If XTok <> XT_ID Then Exit;
  S := FindSym(XName);
  If (S < 0) Or (Sym^[S]^.Kind <> SY_STFN) Then Exit;
  P := Sym^[S];
  For I := 0 To P^.SFNArg - 1 Do
  Begin
    Ofs := IntL^[P^.SFArg0 + 2 * I + 1];
    L := StrPool.P^[Ofs];
    Nm := '';
    For K := 1 To L Do Nm := Nm + Chr(StrPool.P^[Ofs + K]);
    Inc(SFOvN);
    SFOvName[SFOvN] := Nm;
    SFOvSym[SFOvN] := IntL^[P^.SFArg0 + 2 * I];
  End;
  XBegin(P^.SFFrom, P^.SFTo);
  E := PExpr;
  XExpectEnd;
  SFOvN := SFOvN - P^.SFNArg;
  If XErrFlag Then Exit;
  D := P^.Typ;
  If (D = TY_CHAR) <> (Nd^[E].Typ = TY_CHAR) Or ((D = TY_LOG) <> (Nd^[E].Typ = TY_LOG)) Then
    ErrAtTxt(Nd^[E].Pos, 'fonction-instruction ' + P^.Name + ' : type de l''expression incompatible');
End;

Procedure GenStmt(St : LongInt);
Var K, Lab, L, Pr : LongInt;
Begin
  CurSt := St;
  K := Stm^[St].Kind;
  Lab := Stm^[St].Lab;
  NdCnt := 0;
  XErrFlag := False;
  TmpReset;
  StmtUsesTmp := False;
  If (Lab <> 0) And (K <> FS_FORMAT) Then
  Begin
    L := FindLab(Lab);
    If L >= 0 Then EmitLabel(LabF^[L].IRLab);
  End;
  Case K Of
    FS_FORMAT, FS_DATA, FS_IMPLICIT, FS_IMPLNONE, FS_TYPE, FS_DIMENSION, FS_COMMON, FS_PARAMETER,
    FS_EXTERNAL, FS_INTRINSIC, FS_SAVE, FS_EQUIV, FS_UNKNOWN, FS_INCLUDE, FS_PROGRAM, FS_SUBROUTINE,
    FS_FUNCTION, FS_BLOCKDATA, FS_END : ;
    FS_STFN :
      Begin
        Inc(NoEmit);
        CheckStFn(St);
        Dec(NoEmit);
      End;
    FS_ENTRY :
      Begin
        XBegin(Stm^[St].Ofs + 5, Stm^[St].Ofs + Stm^[St].Len);
        If XTok = XT_ID Then
        Begin
          Pr := FindProc(XName);
          If (Pr >= 0) And (Prc^[Pr]^.UnitNo = CU) Then EmitLabel(Prc^[Pr]^.StartLab);
        End;
        If BlkN > 0 Then ErrSt('ENTRY dans un bloc DO ou IF');
      End;
  Else
    StmtPosF(St);
    GenExec(K, Stm^[St].KwLen, Stm^[St].Ofs, Stm^[St].Ofs + Stm^[St].Len, False);
    ReleaseTmp;
  End;
  If Lab <> 0 Then CloseLabelLoops(Lab);
End;
{ ==================================================================== }
{ Partie 19 - Fortran 77 : enveloppes, corps, recherche, compilation    }
{ ==================================================================== }
{ Chaque unite a un corps (fonction a un argument : le numero de son    }
{ point d'entree, 0 pour l'en-tete, k pour le k-ieme ENTRY) ; chaque     }
{ point d'entree a une enveloppe qui recoit les arguments, range leurs }
{ adresses dans les cases des arguments muets, calcule les bornes des  }
{ tableaux ajustables puis appelle le corps et rend le resultat.        }
{ ==================================================================== }

{ expression differee (borne de tableau ajustable) : valeur entiere }
Procedure GenDef(X : LongInt);
Var N, SvSt : LongInt;
Begin
  SvSt := CurSt;
  CurSt := DefSt^[X];
  XErrFlag := False;
  XBegin(DefFrom^[X], DefTo^[X]);
  N := PExpr;
  XExpectEnd;
  If XErrFlag Then PushI(1) Else GenInt(N);
  CurSt := SvSt;
End;

Function WrapP(Pr : LongInt) : LongInt;
Var H : LongInt;
Begin
  If Prc^[Pr]^.Kind = PK_MAIN Then Begin WrapP := 0; Exit; End;
  If Prc^[Pr]^.Hidden Then H := 1 Else H := 0;
  WrapP := 2 * Prc^[Pr]^.NArg + 2 * H;
End;

Procedure CreateWrappers;
Var Pr, U : LongInt;
Begin
  For Pr := 0 To PrcCnt - 1 Do
    If Prc^[Pr]^.Defined And (Prc^[Pr]^.Kind In [PK_SUB, PK_FUNC, PK_MAIN]) Then
    Begin
      Prc^[Pr]^.Wrap := FuncNew(FK_SUB);
      If Prc^[Pr]^.Kind = PK_MAIN Then Fn^[Prc^[Pr]^.Wrap]^.Name := 'PROGRAM ' + UF^[Prc^[Pr]^.UnitNo]^.Name
      Else Fn^[Prc^[Pr]^.Wrap]^.Name := Prc^[Pr]^.Name;
      Fn^[Prc^[Pr]^.Wrap]^.Level := 1;
      Fn^[Prc^[Pr]^.Wrap]^.ArgBytes := 4 * WrapP(Pr);
    End;
  For U := 0 To UFCnt - 1 Do
    If UF^[U]^.Kind = UK_SUB Then UF^[U]^.AltSlot := BssAlloc(4, 4);
End;

Procedure GenWrapper(Pr : LongInt);
Var Saved : TGenCtx; F, U, P, H, I, J, K, D, RetS, Tm, Tc, VK, RS, M : LongInt; S : PSym;
Begin
  U := Prc^[Pr]^.UnitNo;
  CU := U;
  SaveCtx(Saved);
  F := Prc^[Pr]^.Wrap;
  G.Fn_ := F; CurFn := F;
  G.Level := 1;
  G.Checks := DoChecks;
  Fn^[F]^.Kind := FK_SUB;
  Fn^[F]^.Frame := 0;
  RetS := LocalAlloc(8, 4);
  TmpNewFunc;
  NdCnt := 0;
  CurSt := UF^[U]^.FirstSt;
  P := WrapP(Pr);
  If Prc^[Pr]^.Hidden Then H := 1 Else H := 0;
  { resultat cache }
  If H = 1 Then
  Begin
    RS := UF^[U]^.ResSym;
    If RS >= 0 Then
    Begin
      Emit(IR_LDLOC, 8 + 4 * (P - 1), M_I4, 4);
      Emit(IR_STBSS, Sym^[RS]^.AddrSlot, M_I4, 4);
      Emit(IR_LDLOC, 8 + 4 * (P - 2), M_I4, 4);
      Emit(IR_STBSS, Sym^[RS]^.LenSlot, M_I4, 4);
    End;
  End;
  { arguments }
  J := 0;
  For I := 0 To Prc^[Pr]^.ArgCnt - 1 Do
  Begin
    K := IntL^[Prc^[Pr]^.ArgFirst + I];
    If K < 0 Then Continue;
    S := Sym^[K];
    If S^.Area = AR_NONE Then DummySlot(K);
    Emit(IR_LDLOC, 8 + 4 * (P - 1 - (2 * H + 2 * J)), M_I4, 4);
    Emit(IR_STBSS, S^.AddrSlot, M_I4, 4);
    If S^.Typ = TY_CHAR Then
    Begin
      Emit(IR_LDLOC, 8 + 4 * (P - 2 - (2 * H + 2 * J)), M_I4, 4);
      Emit(IR_STBSS, S^.LenSlot, M_I4, 4);
    End;
    Inc(J);
  End;
  { bornes des tableaux de taille variable }
  For I := 0 To Prc^[Pr]^.ArgCnt - 1 Do
  Begin
    K := IntL^[Prc^[Pr]^.ArgFirst + I];
    If K < 0 Then Continue;
    S := Sym^[K];
    If (S^.NDim = 0) Or (S^.DimSlot = 0) Or (S^.Kind <> SY_VAR) Then Continue;
    Tm := TmpAlloc; Tc := TmpAlloc;
    If S^.Typ = TY_CHAR Then SymCLen(K) Else PushI(S^.Size);
    Emit(IR_STLOC, Tm, M_I4, 4);
    PushI(1);
    Emit(IR_STLOC, Tc, M_I4, 4);
    For D := 1 To S^.NDim Do
    Begin
      If S^.DLoX[D] = 0 Then PushI(S^.DLo[D]) Else GenDef(S^.DLoX[D]);
      Emit(IR_STBSS, S^.DimSlot + 12 * (D - 1), M_I4, 4);
      If S^.AssumedSz And (D = S^.NDim) Then
        Emit(IR_LDBSS, S^.DimSlot + 12 * (D - 1), M_I4, 4)
      Else If S^.DHiX[D] = 0 Then PushI(S^.DHi[D])
      Else GenDef(S^.DHiX[D]);
      Emit(IR_STBSS, S^.DimSlot + 12 * (D - 1) + 4, M_I4, 4);
      Emit(IR_LDLOC, Tm, M_I4, 4);
      Emit(IR_STBSS, S^.DimSlot + 12 * (D - 1) + 8, M_I4, 4);
      { etendue }
      Emit(IR_LDBSS, S^.DimSlot + 12 * (D - 1) + 4, M_I4, 4);
      Emit(IR_LDBSS, S^.DimSlot + 12 * (D - 1), M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit(IR_ADDI, 1, 0, 0);
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDLOC, Tm, M_I4, 4);
      Emit(IR_BIN, BO_MUL, OK_I4, 0);
      Emit(IR_STLOC, Tm, M_I4, 4);
      Emit(IR_LDLOC, Tc, M_I4, 4);
      Emit(IR_BIN, BO_MUL, OK_I4, 0);
      Emit(IR_STLOC, Tc, M_I4, 4);
    End;
    If S^.AssumedSz Then PushI(-1) Else Emit(IR_LDLOC, Tc, M_I4, 4);
    Emit(IR_STBSS, S^.DimSlot + 12 * MAXDIM, M_I4, 4);
  End;
  If UF^[U]^.Kind = UK_SUB Then
  Begin
    PushI(0);
    Emit(IR_STBSS, UF^[U]^.AltSlot, M_I4, 4);
  End;
  PushI(Prc^[Pr]^.EntryNo);
  Emit(IR_CALL, UF^[U]^.Body, VK_NONE, 0);
  VK := VK_NONE;
  Case Prc^[Pr]^.Kind Of
    PK_SUB :
      Begin
        Emit(IR_LDBSS, UF^[U]^.AltSlot, M_I4, 4);
        Emit(IR_STLOC, RetS, M_I4, 4);
        VK := VK_I4;
      End;
    PK_FUNC :
      If Not Prc^[Pr]^.Hidden Then
      Begin
        M := MemOf(Prc^[Pr]^.Typ, Prc^[Pr]^.Size);
        Emit(IR_LDBSS, UF^[U]^.ResOfs, M, MemSize(M, 0));
        VK := VKOfFunc(Prc^[Pr]^.Typ);
        If VK = VK_I4 Then Emit(IR_STLOC, RetS, M_I4, 4) Else Emit(IR_STLOC, RetS, M_R8, 8);
      End;
  End;
  Emit(IR_RET, 4 * P, VK, RetS);
  Fn^[F]^.RetVK := VK;
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
End;

Procedure GenBody(U : LongInt);
Var Saved : TGenCtx; F, L, Pr, St, B : LongInt;
Begin
  CU := U;
  SaveCtx(Saved);
  F := FuncNew(FK_SUB);
  UF^[U]^.Body := F;
  If UF^[U]^.Name = '' Then Fn^[F]^.Name := 'programme principal' Else Fn^[F]^.Name := UF^[U]^.Name + ' (corps)';
  Fn^[F]^.Level := 1;
  Fn^[F]^.ArgBytes := 4;
  G.Fn_ := F; CurFn := F;
  G.Level := 1;
  G.Checks := DoChecks;
  G.RetSlot := LocalAlloc(8, 4);
  TmpNewFunc;
  MarkSlot := LocalAlloc(4, 4);
  CallF('TMark', VK_I4);
  Emit(IR_STLOC, MarkSlot, M_I4, 4);
  RetLab := NewLabel;
  AltSlotB := UF^[U]^.AltSlot;
  For L := UF^[U]^.LabFirst To UF^[U]^.LabFirst + UF^[U]^.LabCnt - 1 Do LabF^[L].IRLab := NewLabel;
  { aiguillage vers les ENTRY }
  For Pr := 0 To PrcCnt - 1 Do
    If (Prc^[Pr]^.UnitNo = U) And Prc^[Pr]^.Defined And (Prc^[Pr]^.EntryNo > 0) Then
    Begin
      Prc^[Pr]^.StartLab := NewLabel;
      Emit(IR_LDLOC, 8, M_I4, 4);
      PushI(Prc^[Pr]^.EntryNo);
      Emit4(IR_JCMP, Prc^[Pr]^.StartLab, CC_EQ, OK_I4, 0);
    End;
  BlkN := 0;
  SFActN := 0;
  For St := UF^[U]^.FirstSt To UF^[U]^.LastSt Do
  Begin
    If ErrLimitHit Then Break;
    If (St And 63) = 0 Then PrgLine(Stm^[St].Ln);
    GenStmt(St);
  End;
  For B := BlkN DownTo 1 Do
  Begin
    If Blk[B].Kind = BK_IF Then ErrorAt(Stm^[Blk[B].St].Ln, Stm^[Blk[B].St].Cl, 'IF ... THEN sans END IF')
    Else If Blk[B].TermLab <> 0 Then ErrorAt(Stm^[Blk[B].St].Ln, Stm^[Blk[B].St].Cl, 'boucle DO sans son instruction finale ' + IStr(Blk[B].TermLab))
    Else ErrorAt(Stm^[Blk[B].St].Ln, Stm^[Blk[B].St].Cl, 'DO sans END DO');
  End;
  BlkN := 0;
  EmitLabel(RetLab);
  Emit(IR_RET, 4, VK_NONE, G.RetSlot);
  Fn^[F]^.RetVK := VK_NONE;
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
End;

{ ---------------- recherche des sous-programmes externes ---------------- }

Function TryFile(Const D, Nm : String) : String;
Const Exts : Array[1..6] Of String[4] = ('.F', '.FOR', '.F77', '.f', '.for', '.f77');
Var I : LongInt; Lo : String;
Begin
  TryFile := '';
  Lo := Nm;
  For I := 1 To Length(Lo) Do If (Lo[I] >= 'A') And (Lo[I] <= 'Z') Then Lo[I] := Chr(Ord(Lo[I]) + 32);
  For I := 1 To 6 Do
  Begin
    If FileExists(D + Nm + Exts[I]) Then Begin TryFile := D + Nm + Exts[I]; Exit; End;
    If FileExists(D + Lo + Exts[I]) Then Begin TryFile := D + Lo + Exts[I]; Exit; End;
  End;
End;

Function SearchSubFile(Const Nm : String) : String;
Var P, D : String; K : LongInt;
Begin
  SearchSubFile := '';
  If Length(Nm) > 8 Then P := TryFile(FileDir(SrcName[1]), Copy(Nm, 1, 8)) Else P := '';
  If P = '' Then P := TryFile(FileDir(SrcName[1]), Nm);
  If P = '' Then
    For K := 1 To Opt.IncCnt Do
    Begin
      D := Opt.IncDirs[K];
      If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then
      Begin
{$IFDEF OS2PC}
        D := D + '\';
{$ELSE}
        D := D + '/';
{$ENDIF}
      End;
      P := TryFile(D, Nm);
      If P <> '' Then Break;
    End;
  SearchSubFile := P;
End;

Function FileLoaded(Const P : String) : Boolean;
Var I : LongInt;
Begin
  FileLoaded := False;
  For I := 1 To SrcCnt Do
    If UpStr(SrcName[I]) = UpStr(P) Then Begin FileLoaded := True; Exit; End;
End;

Procedure SearchExternals;
Var Pr, First, Kd, Ty, NA : LongInt; Changed : Boolean; P, M2 : String;
Begin
  Repeat
    Changed := False;
    For Pr := 0 To PrcCnt - 1 Do
    Begin
      If ErrLimitHit Then Exit;
      If Not Prc^[Pr]^.Referenced Or Prc^[Pr]^.Defined Or Prc^[Pr]^.Searched Then Continue;
      Prc^[Pr]^.Searched := True;
      P := SearchSubFile(Prc^[Pr]^.Name);
      If (P = '') Or FileLoaded(P) Then Continue;
      If SrcCnt >= MAX_FILES Then Begin ErrorNoPos('trop de fichiers sources'); Exit; End;
      Verbose('Recherche de ' + Prc^[Pr]^.Name + ' : ' + P);
      Inc(SrcCnt);
      SrcName[SrcCnt] := P;
      First := StmCnt;
      ReadSourceFile(P, SrcCnt);
      Pass1All(First);
      Changed := True;
    End;
  Until Not Changed;
  For Pr := 0 To PrcCnt - 1 Do
    If Prc^[Pr]^.Referenced And Not Prc^[Pr]^.Defined And Not LibInfo(Prc^[Pr]^.Name, M2, Kd, Ty, NA) Then
      ErrorAt(Prc^[Pr]^.RefLn, Prc^[Pr]^.RefCl, 'sous-programme ou fonction introuvable : ' + Prc^[Pr]^.Name +
        ' (ni dans les sources, ni dans ' + Prc^[Pr]^.Name + '.F)');
End;

{ ---------------- compilation complete ---------------- }

Procedure F77Init;
Var I : LongInt;
Begin
  SrcInit;
  For I := 0 To 4095 Do SymHash[I] := -1;
  Sym := Nil; SymCnt := 0; SymCap := 0;
  UF := Nil; UFCnt := 0; UFCap := 0;
  Prc := Nil; PrcCnt := 0; PrcCap := 0;
  LabF := Nil; LabFCnt := 0; LabFCap := 0;
  Com := Nil; ComCnt := 0; ComCap := 0;
  IntL := Nil; IntLCnt := 0; IntLCap := 0;
  DefSt := Nil; DefFrom := Nil; DefTo := Nil; DefCnt := 0; DefCap1 := 0; DefCap2 := 0; DefCap3 := 0;
  ComItU := Nil; ComItB := Nil; ComItS := Nil; ComItCnt := 0; ComItCap1 := 0; ComItCap2 := 0; ComItCap3 := 0;
  EqSt := Nil; EqStU := Nil; EqCnt := 0; EqCap1 := 0; EqCap2 := 0;
  NdCap := 32768;
  GetMem(Nd, NdCap * SizeOf(TNode));
  NdCnt := 0;
  PMode := PM_FULL;
  SFOvN := 0; SFActN := 0; ThunkN := 0;
  MainProc := -1;
  CurSt := -1;
  DoChecks := Not Opt.NoChecks;
End;

Procedure F77Program;
Var I, U, NMain, Pr : LongInt;
Begin
  F77Init;
  PrgSet(1, 10);
  For I := 1 To SrcCnt Do
  Begin
    If Not FileExists(SrcName[I]) Then
    Begin
      ErrorNoPos('fichier source introuvable : ' + SrcName[I]);
      Continue;
    End;
  End;
  If ErrCnt > 0 Then Exit;
  I := 1;
  U := SrcCnt;
  While I <= U Do
  Begin
    ReadSourceFile(SrcName[I], I);
    Inc(I);
  End;
  StepDone('lecture');
  If ErrCnt > 0 Then Exit;
  PrgSet(2, 25);
  If StmCnt = 0 Then Begin ErrorNoPos('aucune instruction dans les sources'); Exit; End;
  Pass1All(0);
  SearchExternals;
  If ErrLimitHit Then Exit;
  { programme principal }
  NMain := 0;
  For Pr := 0 To PrcCnt - 1 Do
    If Prc^[Pr]^.Defined And (Prc^[Pr]^.Kind = PK_MAIN) Then
    Begin
      Inc(NMain);
      If NMain > 1 Then ErrorAt(Prc^[Pr]^.DefLn, Prc^[Pr]^.DefCl, 'deuxi' + #138 + 'me programme principal');
      MainProc := Pr;
    End;
  If (NMain = 0) And Not Opt.SyntaxOnly Then
    ErrorNoPos('programme principal absent (PROGRAM, ou instructions hors de SUBROUTINE et FUNCTION)');
  StepDone('analyse');
  If ErrLimitHit Then Exit;
  { memoire }
  PrgSet(3, 40);
  For U := 0 To UFCnt - 1 Do EquivCommon(U);
  LayoutCommons;
  For U := 0 To UFCnt - 1 Do LayoutUnit(U);
  For I := 0 To StmCnt - 1 Do
    If Stm^[I].Kind = FS_DATA Then
    Begin
      CU := Stm^[I].UnitNo;
      CurSt := I;
      DoData(I);
    End;
  If ErrLimitHit Then Exit;
  { code }
  PrgSet(4, 50);
  CreateWrappers;
  For U := 0 To UFCnt - 1 Do
  Begin
    If ErrLimitHit Then Exit;
    If UF^[U]^.Kind = UK_BLOCK Then Continue;
    PrgFile(UF^[U]^.FileNo, SrcCnt, SrcLines[UF^[U]^.FileNo], FileBase(SrcName[UF^[U]^.FileNo]));
    GenBody(U);
    For Pr := 0 To PrcCnt - 1 Do
      If (Prc^[Pr]^.UnitNo = U) And Prc^[Pr]^.Defined And (Prc^[Pr]^.Wrap > 0) Then GenWrapper(Pr);
  End;
  { etiquettes FORMAT inutilisees : rien ; etiquettes jamais atteintes : rien }
  If MainProc >= 0 Then F77MainFn := Prc^[MainProc]^.Wrap;
  StepDone('code');
End;

Procedure Compile;
Var R, U : LongInt; Nm : String; I : LongInt;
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
  PpSyms := ';F77C;';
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
  F77MainFn := 0;
  InitUniverse;
  BackendInit;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  LoadLibrary;
  { support d'execution : M2RTS puis F77RT }
  R := UnitOf(NameId('M2RTS'));
  ParseDef(R, 0, 0);
  If Units[R]^.Obj = Nil Then Fatal('biblioth' + #138 + 'que : M2RTS absent');
  RtsScope := Units[R]^.Obj^.Scope;
  CurPosOfs := RtsVarOfs('CurPos');
  StackLoOfs := RtsVarOfs('StackLo');
  CompileImpl(R);
  U := UnitOf(NameId('F77RT'));
  ParseDef(U, 0, 0);
  If Units[U]^.Obj = Nil Then Fatal('biblioth' + #138 + 'que : F77RT absent');
  F77Scope := Units[U]^.Obj^.Scope;
  CompileImpl(U);
  If LibErrors > 0 Then FailNow;
  StepDone('biblioth' + #138 + 'que');
  { programme Fortran }
  F77Program;
  If ErrCnt > 0 Then FailNow;
  If Opt.SyntaxOnly Then Finish(True);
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions, ' + IStr(UFCnt) + ' unit' + #130 + 's');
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
  HelpLine('Usage : F77C [options] programme.f [autres sources ...]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des INCLUDE et sous-programmes (r' + #130 + 'p' + #130 + 'table, /I:A;B)');
  HelpLine(' /FIXED         forme fixe (colonnes 1-5, 6, 7-72) : d' + #130 + 'faut');
  HelpLine(' /FREE          forme libre (! commentaire, & suite)');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (indices, sous-cha' + #140 + 'nes, division)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZF77C.PRG (Fortran 77 Developer)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Sources : .F, .FOR, .F77 ; INCLUDE ''fichier'' (r' + #130 + 'pertoire du source, puis /I:).');
  HelpLine('Sous-programme absent : cherch' + #130 + ' dans NOM.F (r' + #130 + 'pertoire du source, puis /I:).');
  HelpLine('Biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e : fonctions intrins' + #138 + 'ques de Fortran 77, E/S format' + #130 + 'es,');
  HelpLine('fichiers s' + #130 + 'quentiels et ' + #133 + ' acc' + #138 + 's direct ; extensions : IAND, IOR, IEOR, NOT,');
  HelpLine('ISHFT, BTEST..., GETARG, IARGC, DATE, TIME, RAND, SRAND, EXIT, GETENV.');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('F77C ' + F77C_VERSION + ' - compilateur Fortran 77 pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('F77C: erreur: ' + S);
  OutLine('F77C /? pour l''aide');
  Halt(EXIT_CMDLINE);
End;

Function NumArg(Const S : String; Var V : LongInt) : Boolean;
Var C : Integer; X : LongInt;
Begin
  Val(S, X, C);
  NumArg := C = 0;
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
      Else If (U = 'NOLOGO') Then Opt.NoLogo := True
      Else If (U = 'FREE') Then FreeForm := True
      Else If (U = 'FIXED') Then FreeForm := False
      Else If (U = 'SYNTAX') Or (U = 'SYNTAXONLY') Or (U = 'S') Then Opt.SyntaxOnly := True
      Else If (U = 'ERRLIMIT') Or (U = 'ERRORLIMIT') Then
      Begin
        If Not NumArg(V, Opt.ErrorLimit) Then UsageError('nombre attendu apr' + #138 + 's /ERRLIMIT:');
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
        If Not NumArg(V, Opt.StackSize) Then UsageError('nombre attendu apr' + #138 + 's /STACK:');
      End
      Else If (U = 'VERSION') Then Opt.Version := True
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
  If Opt.Version Then Begin OutLine('F77C ' + F77C_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
