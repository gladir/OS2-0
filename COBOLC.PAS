{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: COBOLC - compilateur COBOL pour OS/2, Windows et DOS.
}

{
  COBOLC - compilateur COBOL en un seul fichier pour OS2-Zero
  ============================================================

  COBOLC lit des programmes COBOL (COBOL-85 et une bonne partie de
  COBOL 2002) et ecrit lui-meme un executable, sans assembleur, sans
  editeur de liens et sans bibliotheque externe :

    COBOLC [options] programme.cbl [autres sources ...]

    /T:OS2        executable LX 32 bits (OS/2 2.x et suivants, OS2-Zero),
                  n'important que DOSCALLS.DLL (par ordinal) - par defaut
    /T:WIN        executable PE 32 bits console (Windows, OS2-Zero), qui
                  importe KERNEL32.DLL
    /T:DOS        executable MZ 16 bits (8086) pour MS-DOS (et la machine
                  virtuelle DOS d'OS2-Zero)
    /O:fichier    nom de l'executable (defaut : nom du premier source)
    /I:rep        repertoires des livres de copie (.CPY) et des
                  sous-programmes ; repetable, ou plusieurs repertoires
                  separes par ; (/I:A;B)
    /FREE, /FIXED format du source (defaut : detection automatique ; la
                  directive >>SOURCE FREE ou >>SOURCE FIXED l'impose aussi)
    /SYNTAX       analyse seulement (syntaxe et semantique), sans executable
    /ERRLIMIT:n   arret apres n erreurs (100 par defaut)
    /FULLPATHS    noms de fichiers tels que donnes (chemins) dans les messages
    /NOLOGO       sans le titre ; /NOWARN sans avertissement ; /NOCHECKS sans
                  controle a l'execution (indices, references partielles) ;
                  /STACK:octets taille de la pile
    /PRG          progression dans \SHAREMEM\ZCOBC.PRG (pour Cobol Developer)
    /M2           garde aussi le texte intermediaire (programme.M2)
    /V, /TIME     details et duree des etapes ; /?, /H aide

  Extensions : .CBL (programme), .COB (programme ou sous-programme), .CPY
  (livre de copie). Les sources donnes apres le premier sont des
  sous-programmes ; un CALL "NOM" litteral vers un programme absent des
  sources donnes fait chercher NOM.CBL puis NOM.COB dans le repertoire du
  programme et dans les repertoires /I:.

  Messages (lus par l'EDI Cobol Developer) :
    fichier.cbl(ligne,colonne): erreur: message
    fichier.cbl(ligne,colonne): avertissement: message
    COBOLC: erreur: message                (ligne de commande, fichiers)
    COBLIB(ligne,colonne): erreur: ...     (bibliotheque integree)
    Compilation reussie|echouee : n erreur(s), m avertissement(s) ...
  Code de sortie : 0 reussite, 1 erreurs, 2 ligne de commande incorrecte.
  Une erreur a l'execution d'un programme produit (indice hors limites,
  fichier introuvable sans FILE STATUS, programme appele absent...) affiche
  "Erreur d'execution : message (fichier.cbl, ligne n)" et rend le code 1.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZCOBC.PRG de 4096 octets,
  creee par DosAllocSharedMem ou ouverte par DosGetNamedSharedMem (meme
  disposition que \SHAREMEM\ZM2C.PRG de MODULA2C) :
    +0 signature 5053435Ah, +4 etape (0 debut, 1 lecture, 2 syntaxe,
    3 semantique, 4 code, 5 bibliotheque, 6 ecriture, 7 reussi, 8 erreurs),
    +8 ligne, +12 lignes au total, +16 pourcentage, +20 erreurs,
    +24 avertissements, +28 numero du fichier, +32 nombre de fichiers,
    +36 compteur (change a chaque mise a jour), +40 nom du fichier (ASCIIZ).

  Langage. Format fixe (colonnes 1-6 numeros, 7 indicateur * / - D,
  zone A 8-11, zone B 12-72) et format libre (*> commentaire). Les quatre
  divisions ; IDENTIFICATION (PROGRAM-ID ... IS INITIAL / RECURSIVE /
  COMMON, paragraphes de commentaire AUTHOR, DATE-WRITTEN...) ;
  ENVIRONMENT : SPECIAL-NAMES (DECIMAL-POINT IS COMMA, CURRENCY SIGN,
  classes), FILE-CONTROL (SELECT [OPTIONAL], ASSIGN, ORGANIZATION LINE
  SEQUENTIAL, SEQUENTIAL, RELATIVE, INDEXED, ACCESS SEQUENTIAL / RANDOM /
  DYNAMIC, RECORD KEY, ALTERNATE RECORD KEY [WITH DUPLICATES], RELATIVE
  KEY, FILE STATUS) ; DATA : FILE (FD, SD, RECORD VARYING DEPENDING ON),
  WORKING-STORAGE, LOCAL-STORAGE, LINKAGE, niveaux 01-49, 66 RENAMES, 77,
  78 (constantes), 88 (VALUE, THRU, WHEN SET TO FALSE) ; PICTURE 9 X A S
  V P Z * B 0 / , . + - CR DB $ (et le symbole de CURRENCY SIGN), avec
  insertion flottante et suppression des zeros ; USAGE DISPLAY, BINARY /
  COMP / COMP-4, PACKED-DECIMAL / COMP-3, COMP-5, COMP-1, COMP-2, INDEX,
  POINTER ; VALUE, OCCURS (DEPENDING ON, INDEXED BY, ASCENDING /
  DESCENDING KEY), REDEFINES, JUSTIFIED, SIGN LEADING / TRAILING
  [SEPARATE], BLANK WHEN ZERO, FILLER, EXTERNAL, GLOBAL.
  PROCEDURE DIVISION [USING ... RETURNING], sections, paragraphes,
  DECLARATIVES (USE AFTER ERROR), et les instructions ACCEPT (FROM DATE
  [YYYYMMDD], DAY, DAY-OF-WEEK, TIME, COMMAND-LINE, ARGUMENT-NUMBER,
  ARGUMENT-VALUE, ENVIRONMENT), ADD, CALL (BY REFERENCE, BY CONTENT,
  BY VALUE, RETURNING, ON EXCEPTION ; programmes du meme fichier,
  programmes imbriques et d'autres sources ; nom dans une donnee), CANCEL,
  CLOSE, COMPUTE (** compris), CONTINUE, DELETE, DISPLAY (UPON, WITH NO
  ADVANCING), DIVIDE (INTO, BY, GIVING, REMAINDER), EVALUATE (ALSO, ANY,
  THRU, TRUE, FALSE, OTHER), EXIT (PARAGRAPH, SECTION, PERFORM [CYCLE],
  PROGRAM), GO TO [DEPENDING ON], GOBACK, IF, INITIALIZE (REPLACING,
  DEFAULT), INSPECT (TALLYING, REPLACING, CONVERTING, BEFORE / AFTER),
  MERGE, MOVE [CORRESPONDING], MULTIPLY, NEXT SENTENCE, OPEN (INPUT,
  OUTPUT, I-O, EXTEND), PERFORM (paragraphe, THRU, TIMES, UNTIL, VARYING
  ... AFTER, WITH TEST BEFORE / AFTER, en ligne ... END-PERFORM), READ
  (NEXT, PREVIOUS, KEY, INTO, AT END, INVALID KEY), RELEASE, RETURN,
  REWRITE, SEARCH [ALL], SET (indices, UP / DOWN BY, niveau 88 TO TRUE /
  FALSE, ADDRESS OF, pointeurs), SORT (fichier : USING / GIVING, INPUT /
  OUTPUT PROCEDURE ; table en memoire), START, STOP RUN, STRING,
  SUBTRACT, UNSTRING, WRITE (ADVANCING, FROM), avec ROUNDED (et ses modes
  de COBOL 2002), ON SIZE ERROR, les terminaisons END-xxx ; conditions de
  relation, de classe (NUMERIC, ALPHABETIC, ALPHABETIC-LOWER / -UPPER,
  classes de SPECIAL-NAMES), de signe, noms-conditions, conditions
  composees et abregees (A > 1 AND < 10) ; indices, references partielles
  (debut:longueur), qualification (OF / IN) ; COPY ... REPLACING (==a==
  BY ==b==, LEADING / TRAILING, etiquettes :XXX:) et REPLACE.
  Fonctions intrinseques (92) : ABS, ACOS, ANNUITY, ASIN, ATAN, CHAR,
  CONCATENATE, COS, CURRENT-DATE, DATE-OF-INTEGER, DATE-TO-YYYYMMDD,
  DAY-OF-INTEGER, DAY-TO-YYYYDDD, E, EXP, EXP10, FACTORIAL,
  FRACTION-PART, INTEGER, INTEGER-OF-DATE, INTEGER-OF-DAY, INTEGER-PART,
  LENGTH, LOG, LOG10, LOWER-CASE, MAX, MEAN, MEDIAN, MIDRANGE, MIN, MOD,
  NUMVAL, NUMVAL-C, NUMVAL-F, ORD, ORD-MAX, ORD-MIN, PI, PRESENT-VALUE,
  RANDOM, RANGE, REM, REVERSE, SIGN, SIN, SQRT, STANDARD-DEVIATION,
  SUBSTITUTE, SUM, TAN, TRIM (LEADING / TRAILING), UPPER-CASE, VARIANCE,
  WHEN-COMPILED, YEAR-TO-YYYY, TEST-NUMVAL, TEST-DATE-YYYYMMDD,
  SECONDS-PAST-MIDNIGHT, HEX-OF, FORMATTED-CURRENT-DATE... (liste dans
  FnNames, partie C3).
  Non pris en charge : SCREEN SECTION et ACCEPT / DISPLAY plein ecran,
  REPORT WRITER, COMMUNICATION, objets (CLASS-ID, INVOKE), ALTER,
  EXEC SQL / CICS, USAGE NATIONAL (traite comme DISPLAY) ; SEARCH ALL
  parcourt la table du debut (meme resultat que la recherche dichotomique
  sur une table triee) ; les fichiers sont exclusifs (pas de LOCK).

  Execution. Arithmetique decimale exacte (64 chiffres, 32 decimales ;
  40 et 24 sous MS-DOS) pour ADD, SUBTRACT, MULTIPLY, DIVIDE et COMPUTE ;
  les fonctions trigonometriques et logarithmiques passent par le
  coprocesseur (LONGREAL). Fichiers LINE SEQUENTIAL : texte (CR LF),
  espaces finals retires a l'ecriture ; SEQUENTIAL : articles de longueur
  fixe ; RELATIVE et INDEXED : emplacements de longueur fixe (un octet
  d'etat puis l'article) ; l'index d'un fichier INDEXED (cle principale et
  cles secondaires) est reconstruit en memoire a l'ouverture et tenu trie
  (recherche dichotomique), ce qui fonctionne de la meme facon sous OS/2,
  Windows et MS-DOS. Le nom externe d'un fichier peut etre remplace par la
  variable d'environnement DD_nom. SORT et MERGE trient en memoire (tri
  par fusion stable). Codes FILE STATUS 00, 02, 04, 05, 10, 21, 22, 23,
  24, 30, 35, 37, 41 a 49.

  Fonctionnement : COBOLC traduit le COBOL (parties C1 a C5) en un module
  Modula-2 (texte en memoire, marque de lignes "@f l c" qui ramenent les
  messages et les erreurs d'execution aux lignes du source COBOL), puis le
  compile avec le compilateur Modula-2 de MODULA2C (parties 1 a 10) et la
  bibliotheque d'execution integree COBLIB (ecrite en Modula-2, partie 11,
  lignes COBLIB_LINES) avec M2RTS (couche du systeme : DOSCALLS pour
  OS/2, KERNEL32 pour Windows, INT 21h pour DOS). Chaque programme COBOL
  devient des procedures : une par paragraphe (P<k>_<n>), un repartiteur
  (R<k>) pour PERFORM et GO TO, l'initialisation des donnees (I<k>) et le
  point d'entree (G<k>) ; les donnees sont des zones d'octets alloues
  (A<k>_<n>), decrites a chaque operation par (adresse, longueur,
  descripteur : categorie, chiffres, echelle, signe).

  Organisation du programme (parties) : 1 utilitaires, tampons, options
  et messages ; 2 lexeur Modula-2 ; 3 types, objets et portees ; 4
  production du code ; 5 expressions ; 6 appels et instructions ; 7
  declarations ; 9 representation intermediaire ; 10 generateurs de code
  80386 (LX, PE) et 8086 (MZ), ecriture des executables ; 11 bibliotheque
  integree (M2RTS, COBLIB) ; 8 modules et fichiers ; C1 lecteur COBOL
  (formats, COPY, REPLACE) ; C2 divisions IDENTIFICATION, ENVIRONMENT et
  DATA ; C3 operandes, expressions, conditions et fonctions ; C4
  instructions ; C5 programmes, disposition des donnees et production du
  module ; 12 fichier ELF et programme principal.

  Origine : les compilateurs COBOL du depot DEV-COOLS du meme auteur,
  COBOLW32.PAS (COBOL vers 80386 / PE Win32) et COBOL86.PAS (COBOL vers
  8086), la description du langage DOC/COBOL_SPEC_LANG.txt et les
  exemples SAMPLES/COBOL (HELLO, DATA_TEST, ENV_TEST, IDENT_TEST, repris
  dans C:\COBOL) ; COBOLC y ajoute les trois cibles, les fichiers
  RELATIVE et INDEXED, le tri, les sous-programmes et les fonctions
  intrinseques. Le compilateur Modula-2 et les generateurs de code sont
  ceux de MODULA2C (OS2-Zero).

  Compilation : OS2PC -Q COBOLC.PAS COBOLC.EXE (cible -COS2 par defaut) ;
  le meme source se compile avec Free Pascal (fpc -Mtp COBOLC.PAS) pour
  des essais sous Linux, ou COBOLC accepte en plus la cible cachee
  /T:LINUX (ELF i386, appels systeme int 80h).

  Optimisations d'OS2PC (demande 353) : directive OPTIMIZATION
  REGVAR,PEEPHOLE (sous IFDEF OS2PC) et 62 routines courtes marquees
  Register (parametres dans EAX, EDX et ECX) : lexeur (LxCh, IsIdCh,
  IsLetter, AddTok...), tampons (BufB, BufW, BufD...), table des objets
  (FindIn, ObjHashOf), sortes de types (BaseOf, IsInt, IsOrdinal,
  IsStructT, MemOfT, SameType...) et emission du code 80386 et 8086 (CB,
  CW, CD, ModRM, LabRef, CallFn...). Ce qui empechait l'optimiseur a ete
  retire : appartenance a un ensemble constant dans les sortes de types
  (comparaisons), identificateurs du lexeur formes sur place, NameHashOf
  et NameIdV qui lisent le nom par adresse, BufStr d'un seul Move ; Grow
  ne remet a zero que la partie nouvelle ; FindIn lit un index de
  hachage (portee, nom) au lieu de parcourir la liste de la portee. Les
  executables produits sont identiques octet pour octet (WIKI, page
  Programmes Developer Kit).
}

Program COBOLC;

{$IFDEF FPC}
  {$MODE TP}
  {$H-}
{$ENDIF}
{$R-,S-,I-}
{$M 16777216}

Uses Dos;

{$IFDEF OS2PC}
{ demande 353 : variables locales en registres (ESI, EDI, EBX) et
  optimisations a lucarne d'OS2PC ; parametres des routines Register
  dans EAX, EDX et ECX }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}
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
  If (P <> Nil) And (Cap > 0) Then
  Begin
    { demande 353 : l'ancien contenu est recopie, seule la suite est mise a zero }
    Move(P^, Q^, Cap * Sz);
    FillChar(PByteArr(Q)^[Cap * Sz], (NC - Cap) * Sz, 0);
    FreeMem(P, Cap * Sz);
  End
  Else FillChar(Q^, NC * Sz, 0);
  P := Q;
  Cap := NC;
End;

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Procedure BufNeed(Var B : TBuf; N : LongInt); Register;
Begin
  If B.Len + N > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + N, 1);
End;

Procedure BufB(Var B : TBuf; V : LongInt); Register;
Begin
  If B.Len + 1 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 1, 1);
  B.P^[B.Len] := Byte(V);
  Inc(B.Len);
End;

Procedure BufW(Var B : TBuf; V : LongInt); Register;
Begin
  If B.Len + 2 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 2, 1);
  B.P^[B.Len] := Byte(V); B.P^[B.Len + 1] := Byte(V Shr 8);
  Inc(B.Len, 2);
End;

Procedure BufD(Var B : TBuf; V : LongInt); Register;
Begin
  If B.Len + 4 > B.Cap Then Grow(Pointer(B.P), B.Cap, B.Len + 4, 1);
  B.P^[B.Len] := Byte(V); B.P^[B.Len + 1] := Byte(V Shr 8);
  B.P^[B.Len + 2] := Byte(V Shr 16); B.P^[B.Len + 3] := Byte(V Shr 24);
  Inc(B.Len, 4);
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Begin
  { demande 353 : une reservation et une copie (meme contenu, meme
    capacite finale que BufB octet par octet) }
  If Length(S) = 0 Then Exit;
  BufNeed(B, Length(S));
  Move(S[1], B.P^[B.Len], Length(S));
  Inc(B.Len, Length(S));
End;

Procedure BufZero(Var B : TBuf; N : LongInt); Register;
Var I : LongInt;
Begin
  BufNeed(B, N);
  For I := 0 To N - 1 Do B.P^[B.Len + I] := 0;
  Inc(B.Len, N);
End;

Procedure BufAlign(Var B : TBuf; A : LongInt); Register;
Begin
  While (B.Len Mod A) <> 0 Do BufB(B, 0);
End;

Procedure BufPutD(Var B : TBuf; Ofs, V : LongInt); Register;
Begin
  B.P^[Ofs] := Byte(V); B.P^[Ofs + 1] := Byte(V Shr 8);
  B.P^[Ofs + 2] := Byte(V Shr 16); B.P^[Ofs + 3] := Byte(V Shr 24);
End;

Function BufGetD(Var B : TBuf; Ofs : LongInt) : LongInt; Register;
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

Function NameHashOf(Var S : String) : LongInt;
Var H, I : LongInt;
Begin
  H := 5381;
  For I := 1 To Length(S) Do H := ((H Shl 5) + H + Ord(S[I])) And $FFFFFF;
  NameHashOf := H And (NAME_HASH - 1);
End;

{ demande 353 : NameIdV recoit le nom par adresse (le lexeur lui passe sa
  variable sans copie) ; NameId garde son entete pour les autres appels }
Function NameIdV(Var S : String) : LongInt;
Var H, K : LongInt; P : PStr; B : PByteArr;
Begin
  H := NameHashOf(S);
  K := NameHead[H];
  While K > 0 Do
  Begin
    If NameStr^[K]^ = S Then Begin NameIdV := K; Exit; End;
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
  NameIdV := NameCnt;
End;

Function NameId(Const S : String) : LongInt;
Var T : String;
Begin
  T := S;
  NameId := NameIdV(T);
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
  PrgMem : PLongArr;         { \SHAREMEM\ZCOBC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZCOBC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'COBOLC'; Exit; End;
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
    OutLine('COBOLC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('COBOLC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('COBOLC: erreur: ' + Msg);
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
  OutLine('COBOLC: erreur: erreur interne : ' + Msg);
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
Procedure BigShl(Var D, S : TBig; Bits : LongInt); Register;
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

Function BigCmp(Var A, B : TBig) : LongInt; Register;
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

Function LxCh(Ofs : LongInt) : LongInt; Register;
Begin
  If LxPos + Ofs < LxEnd Then LxCh := LxBuf.P^[LxPos + Ofs] Else LxCh := 0;
End;

Procedure LxErr(Const Msg : String);
Begin
  ErrorAt(LxLine, (LxFile Shl 16) Or (LxPos - LxLineStart + 1), Msg);
End;

Function IsIdCh(C : LongInt) : Boolean; Register;
Begin
  IsIdCh := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
    ((C >= 48) And (C <= 57)) Or (C = 95);
End;

Function IsLetter(C : LongInt) : Boolean; Register;
Begin
  IsLetter := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C = 95);
End;

Function DigVal(C : LongInt) : LongInt; Register;
Begin
  If (C >= 48) And (C <= 57) Then DigVal := C - 48
  Else If (C >= 65) And (C <= 70) Then DigVal := C - 55
  Else DigVal := 99;
End;

Procedure AddTok(K, Col : LongInt); Register;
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
      { demande 353 : identificateur forme sur place (avant : une
        concatenation par caractere), meme limite de 250 caracteres }
      N := 0;
      While (LxPos < LxEnd) And IsIdCh(LxBuf.P^[LxPos]) Do
      Begin
        If N < 250 Then
        Begin
          Inc(N);
          S[N] := Chr(LxBuf.P^[LxPos]);
        End;
        Inc(LxPos);
      End;
      S[0] := Chr(N);
      K := NameIdV(S);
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

Procedure EmitLabel(L : LongInt); Register;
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
    HNext : PObj;          { demande 353 : chaine de l'index ObjHash }
    HScope : PScope;       { portee ou l'objet a ete range (index) }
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
    Id : LongInt;          { demande 353 : numero de la portee (index) }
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

{ demande 353 : index de hachage (portee, nom) des objets. FindIn
  parcourait toute la liste de la portee (en moyenne 80 objets par appel,
  1,8 million par compilation, surtout dans la portee de COBLIB) ; il lit
  maintenant une chaine courte de l'index. Seul le premier objet range
  d'un meme nom dans une portee y figure : c'est celui que la recherche
  dans la liste trouvait (les objets ne sont jamais retires ni renommes,
  et AddToScope est le seul endroit qui remplit les listes). }
Const
  OBJ_HASH = 16384;

Var
  ObjHash : Array[0..OBJ_HASH - 1] Of PObj;
  ScopeIdCnt : LongInt;

Function NewScope(Kind, Lev : LongInt; Parent : PScope) : PScope;
Var S : PScope;
Begin
  New(S);
  FillChar(S^, SizeOf(TScope), 0);
  S^.Kind := Kind;
  S^.Lev := Lev;
  S^.Parent := Parent;
  Inc(ScopeIdCnt);
  S^.Id := ScopeIdCnt;
  NewScope := S;
End;

Function ObjHashOf(S : PScope; Name : LongInt) : LongInt; Register;
Begin
  ObjHashOf := ((S^.Id * 4099) + Name) And (OBJ_HASH - 1);
End;

Function FindIn(S : PScope; Name : LongInt) : PObj; Register;
Var O : PObj;
Begin
  FindIn := Nil;
  If S = Nil Then Exit;
  O := ObjHash[ObjHashOf(S, Name)];
  While O <> Nil Do
  Begin
    If (O^.Name = Name) And (O^.HScope = S) Then Begin FindIn := O; Exit; End;
    O := O^.HNext;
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
Var H : LongInt;
Begin
  O^.Next := Nil;
  If S^.Last = Nil Then S^.First := O Else S^.Last^.Next := O;
  S^.Last := O;
  { index : seulement le premier objet de ce nom dans cette portee }
  If FindIn(S, O^.Name) = Nil Then
  Begin
    H := ObjHashOf(S, O^.Name);
    O^.HScope := S;
    O^.HNext := ObjHash[H];
    ObjHash[H] := O;
  End;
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
Function BaseOf(T : PType) : PType; Register;
Begin
  While (T <> Nil) And (T^.Form = TF_SUBR) Do T := T^.Base;
  BaseOf := T;
End;

{ demande 353 : les petits tests de sorte de type comparent la forme au
  lieu de construire un ensemble (In [...] appelle _TPRT_SETINCL pour
  chaque element et prend EDI) ; meme resultat }
Function IsIntF(F : LongInt) : Boolean; Register;
Begin
  IsIntF := (F = TF_INT) Or (F = TF_CARD) Or (F = TF_ZINT) Or (F = TF_LINT) Or (F = TF_LCARD);
End;

Function IsInt(T : PType) : Boolean; Register;
Begin
  T := BaseOf(T);
  IsInt := (T <> Nil) And IsIntF(T^.Form);
End;

Function IsSignedT(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  T := BaseOf(T);
  If T = Nil Then Begin IsSignedT := False; Exit; End;
  F := T^.Form;
  IsSignedT := (F = TF_INT) Or (F = TF_ZINT) Or (F = TF_LINT);
End;

Function IsRealT(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  If T = Nil Then Begin IsRealT := False; Exit; End;
  F := T^.Form;
  IsRealT := (F = TF_REAL) Or (F = TF_LREAL) Or (F = TF_ZREAL);
End;

{ type ordinal (enumere, entier, caractere, booleen, intervalle) }
Function IsOrdinal(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  T := BaseOf(T);
  If T = Nil Then Begin IsOrdinal := False; Exit; End;
  F := T^.Form;
  IsOrdinal := (F = TF_INT) Or (F = TF_CARD) Or (F = TF_BOOL) Or (F = TF_CHAR) Or
    (F = TF_ENUM) Or (F = TF_ZINT) Or (F = TF_LINT) Or (F = TF_LCARD);
End;

Function IsStructT(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  If T = Nil Then Begin IsStructT := False; Exit; End;
  F := T^.Form;
  IsStructT := (F = TF_ARRAY) Or (F = TF_RECORD) Or (F = TF_OPEN) Or (F = TF_STR) Or
    ((F = TF_SET) And (T^.Size > 4));
End;

Function IsPtrLike(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  If T = Nil Then Begin IsPtrLike := False; Exit; End;
  F := T^.Form;
  IsPtrLike := (F = TF_POINTER) Or (F = TF_ADDR) Or (F = TF_NIL) Or (F = TF_OPAQUE);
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

Function MemOfT(T : PType) : LongInt; Register;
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
  { demande 353 : comparaisons au lieu d'un ensemble (meme resultat) }
  If ((T^.Form = TF_INT) Or (T^.Form = TF_CARD)) And (T^.Size = 2) Then
  Begin
    If T^.Form = TF_INT Then MemOfT := M_I2 Else MemOfT := M_U2;
  End
  Else If ((T^.Form = TF_INT) Or (T^.Form = TF_CARD)) And (T^.Size = 1) Then
  Begin
    If T^.Form = TF_INT Then MemOfT := M_I1 Else MemOfT := M_U1;
  End;
End;

{ sorte de valeur de l'IR (I4, R8 ; structures : adresse) }
Function VKOf(T : PType) : LongInt; Register;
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
Function LocalAlloc(Size, Align : LongInt) : LongInt; Register;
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

Function MemSize(Mem, Size : LongInt) : LongInt; Register;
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

Function TKAt(I : LongInt) : LongInt; Register;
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

Function Accept(K : LongInt) : Boolean; Register;
Begin
  If TK = K Then Begin NextTok; Accept := True; End Else Accept := False;
End;

Function Found(K : LongInt) : String;
Begin
  If TK = T_ID Then Found := '''' + DispOf(TokN^[TP]) + ''''
  Else If TK = T_EOF Then Found := 'la fin du fichier'
  Else Found := '''' + TokName(TK) + '''';
End;

Procedure Expect(K : LongInt); Register;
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

Procedure CB(V : LongInt); Register;
Begin
  BufB(CodeB, V);
End;

Procedure CD(V : LongInt); Register;
Begin
  BufD(CodeB, V);
End;

Procedure CW(V : LongInt); Register;
Begin
  BufW(CodeB, V);
End;

{ octet ModRM (+SIB, +deplacement) pour [Base + Disp] }
Procedure ModRM(Reg, Base, Disp : LongInt); Register;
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

Procedure OpRR(Opc, Dst, Src : LongInt); Register;
Begin
  CB(Opc);
  CB($C0 Or (Src Shl 3) Or Dst);
End;

Procedure PushR(R : LongInt); Begin CB($50 + R); End;
Procedure PopR(R : LongInt); Begin CB($58 + R); End;

Procedure PushImm(V : LongInt); Register;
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

Procedure LabNeed(L : LongInt); Register;
Var I : LongInt;
Begin
  If L >= LabCap Then
  Begin
    I := LabCap;
    Grow(Pointer(LabPos), LabCap, L + 256, 4);
    While I < LabCap Do Begin LabPos^[I] := -1; Inc(I); End;
  End;
End;

Procedure LabDef(L : LongInt); Register;
Begin
  LabNeed(L);
  LabPos^[L] := CodeB.Len;
End;

{ deplacement de 32 bits vers une etiquette (resolu en fin de fonction) }
Procedure LabRef(L : LongInt); Register;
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

Procedure CallFn(F : LongInt); Register;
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
Procedure PushResult(VK : LongInt); Register;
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

Function XccOf(CC : LongInt; Signed : Boolean) : LongInt; Register;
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
Function CIsSigned(C : LongInt) : Boolean; Register; Begin CIsSigned := (C = C_I1) Or (C = C_I2) Or (C = C_I4) Or (C = C_I8); End;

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

Procedure LineAdd(Ln, FileNo : LongInt); Register;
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

Procedure BufPutW(Var B : TBuf; Ofs, V : LongInt); Register;
Begin
  B.P^[Ofs] := V And $FF;
  B.P^[Ofs + 1] := (V Shr 8) And $FF;
End;

Function BufGetW(Var B : TBuf; Ofs : LongInt) : LongInt;
Begin
  BufGetW := B.P^[Ofs] Or (B.P^[Ofs + 1] Shl 8);
End;

{ ---------------- adressage 16 bits ---------------- }

Procedure SegPfx(Sg, Ba : LongInt); Register;
Var Df : LongInt;
Begin
  If Ba = BA_BP Then Df := SG_SS Else Df := SG_DS;
  If Sg <> Df Then CB($26 + 8 * Sg);
End;

Procedure MRM(Reg, Ba, D : LongInt); Register;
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

Procedure RR(Opc, Dst, Src : LongInt); Register;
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

Procedure PushI32(V : LongInt); Register;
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
Procedure CallFar(F : LongInt); Register;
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

Procedure JPatAdd(P, L : LongInt); Register;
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

Function LxRecLen(Var F : TLxFix) : LongInt; Register;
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('COBOLC: importations absentes d''OS/2 :' + NoLx);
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

Procedure MzRelAdd(P : LongInt); Register;
Begin
  If MzRelCnt >= MzRelCap Then Grow(Pointer(MzRel), MzRelCap, MzRelCnt + 1, 4);
  MzRel^[MzRelCnt] := P;
  Inc(MzRelCnt);
End;

{ pointeur long (segment:deplacement, segment relatif a l'image) }
Function FarTarget(Kind, T, Stored : LongInt) : LongInt; Register;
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

Procedure ItemInit(Var X : TItem); Register;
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

Function IsCharArray(T : PType) : Boolean; Register;
Var B : PType;
Begin
  IsCharArray := False;
  If T = Nil Then Exit;
  If (T^.Form <> TF_ARRAY) And (T^.Form <> TF_OPEN) Then Exit;
  B := BaseOf(T^.Base);
  IsCharArray := (B <> Nil) And (B^.Form = TF_CHAR);
End;

{ ---------------- compatibilite des types ---------------- }

Function SameProcSig(A, B : PType) : Boolean; Forward;

{ memes types (au sens de l'identite, ou equivalents) }
Function SameType(A, B : PType) : Boolean; Register;
Var F : LongInt;
Begin
  SameType := False;
  If (A = Nil) Or (B = Nil) Then Begin SameType := True; Exit; End;
  If A = B Then Begin SameType := True; Exit; End;
  If (A^.Form = TF_OPEN) And (B^.Form = TF_OPEN) Then Begin SameType := SameType(A^.Base, B^.Base); Exit; End;
  If (A^.Form = TF_PROC) And (B^.Form = TF_PROC) Then Begin SameType := SameProcSig(A, B); Exit; End;
  F := A^.Form;
  If ((F = TF_INT) Or (F = TF_CARD) Or (F = TF_BOOL) Or (F = TF_CHAR) Or (F = TF_REAL) Or
      (F = TF_LREAL) Or (F = TF_ADDR) Or (F = TF_WORD) Or (F = TF_BYTE)) And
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

Function OpKindOf(T : PType) : LongInt; Register;
Begin
  T := BaseOf(T);
  If IsRealT(T) Then OpKindOf := OK_R8
  Else If (T^.Form = TF_INT) Or (T^.Form = TF_ZINT) Then OpKindOf := OK_I4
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
Procedure SkipBody(Name : LongInt); Register;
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
{ Partie 11 - Bibliotheque d'execution integree (texte Modula-2, emballe }
{ par l'outil de construction) : M2RTS (systeme) et COBLIB (COBOL)   }
{ ==================================================================== }

Const
  COBLIB_COUNT = 778;
  COBLIB_LINES : Array[1..COBLIB_COUNT] Of String[255] = (
    '%%DEF M2RTS'#10'DEFINITION MODULE M2RTS;'#10#10'(* Support d''execution de MODULA2C : couche du systeme (DOSCALLS sous OS/2,'#10'   KERNEL32 sous Windows, INT 21h sous MS-DOS), sortie tamponnee, entree'#10,
    '   standard, arguments, tas, erreurs d''execution, coroutines. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'CONST'#10'  EOL = 36C;'#10#10'VAR'#10'  CurPos    : CARDINAL;   (* fichier * 65536 + ligne de l''instruction en cours *)'#10,
    '  FileTab   : ADDRESS;    (* noms des fichiers (point d''entree) *)'#10'  FileCnt   : CARDINAL;'#10'  StackSize : CARDINAL;'#10'  StackLo   : CARDINAL;   (* limite basse de la pile (controle de debordement) *)'#10'  OsError   : INTEGER;'#10,
    '  ExitCode  : INTEGER;'#10#10'PROCEDURE Peek(a : ADDRESS) : INTEGER; INTRINSIC ''PEEK'';'#10'PROCEDURE Poke(a : ADDRESS; v : INTEGER); INTRINSIC ''POKE'';'#10'PROCEDURE PeekW(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKW'';'#10,
    'PROCEDURE PokeW(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEW'';'#10'PROCEDURE PeekB(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKB'';'#10'PROCEDURE PokeB(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEB'';'#10,
    'PROCEDURE MemMove(dst, src : ADDRESS; n : CARDINAL); INTRINSIC ''MEMMOVE'';'#10'PROCEDURE MemSet(dst : ADDRESS; v, n : CARDINAL); INTRINSIC ''MEMSET'';'#10'PROCEDURE HeapAlloc(n : CARDINAL) : ADDRESS; INTRINSIC ''ALLOC'';'#10,
    'PROCEDURE FSqrt(x : LONGREAL) : LONGREAL; INTRINSIC ''SQRT'';'#10'PROCEDURE FSin(x : LONGREAL) : LONGREAL; INTRINSIC ''SIN'';'#10'PROCEDURE FCos(x : LONGREAL) : LONGREAL; INTRINSIC ''COS'';'#10,
    'PROCEDURE FTan(x : LONGREAL) : LONGREAL; INTRINSIC ''TAN'';'#10'PROCEDURE FArcTan(x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN'';'#10'PROCEDURE FArcTan2(y, x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN2'';'#10,
    'PROCEDURE FExp(x : LONGREAL) : LONGREAL; INTRINSIC ''EXP'';'#10'PROCEDURE FLn(x : LONGREAL) : LONGREAL; INTRINSIC ''LOG'';'#10'PROCEDURE FFloor(x : LONGREAL) : LONGREAL; INTRINSIC ''FLOOR'';'#10,
    'PROCEDURE FCeiling(x : LONGREAL) : LONGREAL; INTRINSIC ''CEILING'';'#10'PROCEDURE FTrunc(x : LONGREAL) : LONGREAL; INTRINSIC ''TRUNCATE'';'#10'PROCEDURE FAbs(x : LONGREAL) : LONGREAL; INTRINSIC ''FABS'';'#10,
    'PROCEDURE FIsNaN(x : LONGREAL) : BOOLEAN; INTRINSIC ''ISNAN'';'#10#10'(* systeme *)'#10'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10,
    'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'  (* mode 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture ; -1 si erreur *)'#10'PROCEDURE OsClose(fd : INTEGER);'#10,
    'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10,
    'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10'PROCEDURE OsExit(code : INTEGER);'#10'PROCEDURE OsSleep(ms : CARDINAL);'#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10,
    'PROCEDURE OsTicks() : CARDINAL;'#10'PROCEDURE ArgCount() : CARDINAL;'#10'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10#10,
    '(* sortie standard tamponnee, entree standard *)'#10'PROCEDURE OutChar(c : CHAR);'#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'PROCEDURE OutLn;'#10'PROCEDURE OutFlush;'#10'PROCEDURE OutCard(n : CARDINAL);'#10'PROCEDURE OutInt(n : INTEGER);'#10,
    'PROCEDURE SetOutput(fd : INTEGER);'#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'PROCEDURE SetInput(fd : INTEGER);'#10#10'(* fin du programme, erreurs *)'#10'PROCEDURE AtExit(p : PROC);'#10'PROCEDURE Halt(code : INTEGER);'#10,
    'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10#10'(* tas et coroutines *)'#10'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10,
    'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10#10'END M2RTS.'#10'%%MOD M2RTS'#10'IMPLEMENTATION MODULE M2RTS;'#10#10,
    'FROM SYSTEM IMPORT ADDRESS, ADR, CAST, SHL, SHR, BITAND, BITOR, BITXOR;'#10#10'CONST'#10'  OUTMAX = 512;'#10'  INMAX = 512;'#10'#IF DOS'#10'  SSSIZE = 32768;'#10'#ELSE'#10'  SSSIZE = 65536;'#10'#END'#10#10'VAR'#10'  OutBuf : ARRAY [0..OUTMAX - 1] OF CHAR;'#10,
    '  OutLen : CARDINAL;'#10'  OutFd : INTEGER;'#10'  InBuf : ARRAY [0..INMAX - 1] OF CHAR;'#10'  InPos, InLen : CARDINAL;'#10'  InFd : INTEGER;'#10'  Scr : ARRAY [0..31] OF INTEGER;'#10'  SSPtr, SSEnd : CARDINAL;'#10'  ExitN : CARDINAL;'#10,
    '  ExitProcs : ARRAY [0..15] OF PROC;'#10'  Finishing : BOOLEAN;'#10'  ArgsDone : BOOLEAN;'#10'  NArgs : CARDINAL;'#10'  ArgPos, ArgLen : ARRAY [0..63] OF CARDINAL;'#10'  ArgBuf : ARRAY [0..2047] OF CHAR;'#10'  ArgTop : CARDINAL;'#10,
    '  FreeList : ARRAY [0..64] OF ADDRESS;'#10'  BigFree : ADDRESS;'#10#10'#IF LINUX'#10'PROCEDURE Syscall(a, b, c, d : INTEGER) : INTEGER; INTRINSIC ''SYSCALL'';'#10'#END'#10'PROCEDURE StartupInfo(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPINFO'';'#10,
    'PROCEDURE StartupAddr(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPADDR'';'#10'PROCEDURE SetHeap(p, e : ADDRESS); INTRINSIC ''SETHEAP'';'#10'PROCEDURE CoSwitch(save, target : ADDRESS); INTRINSIC ''COSWITCH'';'#10,
    'PROCEDURE GetEbp() : CARDINAL; INTRINSIC ''GETEBP'';'#10#10'#IF WIN32'#10'VAR HIn, HOut, HErr : INTEGER;'#10'PROCEDURE GetStdHandle(n : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.GetStdHandle'';'#10,
    'PROCEDURE WriteFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pw, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.WriteFile'';'#10,
    'PROCEDURE ReadFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pr, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.ReadFile'';'#10,
    'PROCEDURE CreateFileA(nm : ADDRESS; acc, share : CARDINAL; sec : ADDRESS; disp, flags : CARDINAL; tmpl : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.CreateFileA'';'#10,
    'PROCEDURE CloseHandle(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.CloseHandle'';'#10'PROCEDURE DeleteFileA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.DeleteFileA'';'#10,
    'PROCEDURE MoveFileA(a, b : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.MoveFileA'';'#10'PROCEDURE GetFileAttributesA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetFileAttributesA'';'#10,
    'PROCEDURE SetFilePointer(h, lo : INTEGER; phi : ADDRESS; m : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.SetFilePointer'';'#10'PROCEDURE GetProcessHeap() : INTEGER; EXTERNAL ''KERNEL32.GetProcessHeap'';'#10,
    'PROCEDURE WHeapAlloc(h, f : INTEGER; n : CARDINAL) : ADDRESS; EXTERNAL ''KERNEL32.HeapAlloc'';'#10'PROCEDURE ExitProcess(c : INTEGER); EXTERNAL ''KERNEL32.ExitProcess'';'#10,
    'PROCEDURE GetTickCount() : CARDINAL; EXTERNAL ''KERNEL32.GetTickCount'';'#10'PROCEDURE WSleep(ms : CARDINAL); EXTERNAL ''KERNEL32.Sleep'';'#10'PROCEDURE GetLocalTime(p : ADDRESS); EXTERNAL ''KERNEL32.GetLocalTime'';'#10,
    'PROCEDURE GetCommandLineA() : ADDRESS; EXTERNAL ''KERNEL32.GetCommandLineA'';'#10'PROCEDURE GetEnvironmentVariableA(nm, buf : ADDRESS; n : CARDINAL) : CARDINAL; EXTERNAL ''KERNEL32.GetEnvironmentVariableA'';'#10,
    'PROCEDURE GetConsoleMode(h : INTEGER; pm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetConsoleMode'';'#10'#END'#10'#IF OS2'#10'PROCEDURE DosWrite(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosWrite'';'#10,
    'PROCEDURE DosRead(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosRead'';'#10,
    'PROCEDURE DosOpen(nm, ph, pact : ADDRESS; size, attr, flags, mode : CARDINAL; ea : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosOpen'';'#10'PROCEDURE DosClose(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosClose'';'#10,
    'PROCEDURE DosDelete(nm : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosDelete'';'#10'PROCEDURE DosMove(a, b : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosMove'';'#10,
    'PROCEDURE DosQueryPathInfo(nm : ADDRESS; level : INTEGER; buf : ADDRESS; cb : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryPathInfo'';'#10,
    'PROCEDURE DosSetFilePtr(h, ofs, m : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosSetFilePtr'';'#10'PROCEDURE DosAllocMem(pp : ADDRESS; cb, flags : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosAllocMem'';'#10,
    'PROCEDURE DosExit(act, code : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosExit'';'#10'PROCEDURE DosSleep(ms : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosSleep'';'#10,
    'PROCEDURE DosGetDateTime(p : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosGetDateTime'';'#10'PROCEDURE DosQuerySysInfo(a, b : CARDINAL; buf : ADDRESS; cb : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosQuerySysInfo'';'#10,
    'PROCEDURE DosScanEnv(nm, pv : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosScanEnv'';'#10'PROCEDURE DosQueryHType(h : INTEGER; pt, pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryHType'';'#10'#END'#10'#IF DOS'#10,
    'PROCEDURE Intr(no : INTEGER; regs : ADDRESS); INTRINSIC ''INTR'';'#10'VAR'#10'  Regs : ARRAY [0..15] OF SHORTCARD;  (* AX BX CX DX SI DI DS ES drapeaux *)'#10'  RDs : CARDINAL;'#10#10'PROCEDURE SetRegs(ax, bx, cx, dx : CARDINAL);'#10'BEGIN'#10,
    '  Regs[0] := ax; Regs[1] := bx; Regs[2] := cx; Regs[3] := dx;'#10'  Regs[4] := 0; Regs[5] := 0; Regs[6] := RDs; Regs[7] := RDs'#10'END SetRegs;'#10#10'PROCEDURE SetPtr(ko, ks : CARDINAL; p : ADDRESS);'#10'BEGIN'#10,
    '  Regs[ko] := CAST(CARDINAL, p) MOD 65536;'#10'  Regs[ks] := CAST(CARDINAL, p) DIV 65536'#10'END SetPtr;'#10#10'PROCEDURE DoInt(no : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  Intr(no, ADR(Regs));'#10'  RETURN NOT ODD(Regs[8])'#10'END DoInt;'#10#10,
    'PROCEDURE Dos(ax, bx, cx : CARDINAL; p : ADDRESS) : BOOLEAN;'#10'VAR ok : BOOLEAN;'#10'BEGIN'#10'  SetRegs(ax, bx, cx, 0);'#10'  SetPtr(3, 6, p);'#10'  ok := DoInt(21H);'#10'  IF ok THEN OsError := 0 ELSE OsError := Regs[0] END;'#10'  RETURN ok'#10'END Dos;'#10,
    '#END'#10#10'PROCEDURE ToZ(s : ARRAY OF CHAR; VAR z : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (i < HIGH(z)) AND (s[i] # 0C) DO z[i] := s[i]; INC(i) END;'#10'  z[i] := 0C'#10'END ToZ;'#10#10,
    'PROCEDURE ZLen(p : ADDRESS) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  IF p = NIL THEN RETURN 0 END;'#10'  WHILE PeekB(p + n) # 0 DO INC(n) END;'#10'  RETURN n'#10'END ZLen;'#10#10'PROCEDURE StrLen(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10,
    'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  WHILE (n <= high) AND (PeekB(a + n) # 0) DO INC(n) END;'#10'  RETURN n'#10'END StrLen;'#10#10'(* ---------------- couche du systeme ---------------- *)'#10#10,
    'PROCEDURE OsWrite(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(4, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosWrite(fd, a, n, ADR(Scr[0]));'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10'  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF WriteFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10'  IF NOT Dos(4000H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsWrite;'#10#10,
    'PROCEDURE OsRead(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(3, fd, CAST(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosRead(fd, a, n, ADR(Scr[0]));'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10'  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF ReadFile(r, a, n, ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10'  IF NOT Dos(3F00H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsRead;'#10#10,
    'PROCEDURE OsSeek(fd, ofs, origin : INTEGER) : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  RETURN Syscall(19, fd, ofs, origin)'#10'#ELSIF OS2'#10'  Scr[2] := 0;'#10'  IF DosSetFilePtr(fd, ofs, origin, ADR(Scr[2])) # 0 THEN RETURN -1 END;'#10'  RETURN Scr[2]'#10,
    '#ELSIF WIN32'#10'  RETURN SetFilePointer(fd, ofs, NIL, origin)'#10'#ELSE'#10'  SetRegs(4200H + VAL(CARDINAL, origin), fd, CAST(CARDINAL, ofs) DIV 65536, CAST(CARDINAL, ofs) MOD 65536);'#10'  IF NOT DoInt(21H) THEN RETURN -1 END;'#10,
    '  RETURN VAL(INTEGER, Regs[3]) * 65536 + VAL(INTEGER, Regs[0])'#10'#END'#10'END OsSeek;'#10#10'PROCEDURE OsOpen(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'VAR z : ARRAY [0..259] OF CHAR; h, r : INTEGER; fl, acc : CARDINAL; ok : BOOLEAN;'#10,
    'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  IF mode = 0 THEN fl := 0 ELSIF mode = 1 THEN fl := 241H ELSIF mode = 2 THEN fl := 441H ELSE fl := 42H END;'#10'  h := Syscall(5, CAST(INTEGER, ADR(z)), fl, 420);'#10,
    '  IF h < 0 THEN OsError := -h; RETURN -1 END;'#10'  RETURN h'#10'#ELSIF OS2'#10'  IF mode = 0 THEN fl := 1; acc := 40H'#10'  ELSIF mode = 1 THEN fl := 12H; acc := 41H'#10'  ELSIF mode = 2 THEN fl := 11H; acc := 41H'#10'  ELSE fl := 11H; acc := 42H'#10,
    '  END;'#10'  Scr[1] := 0;'#10'  OsError := DosOpen(ADR(z), ADR(Scr[1]), ADR(Scr[2]), 0, 0, fl, acc, NIL);'#10'  IF OsError # 0 THEN RETURN -1 END;'#10'  h := Scr[1];'#10'  IF mode = 2 THEN r := DosSetFilePtr(h, 0, 2, ADR(Scr[2])) END;'#10'  RETURN h'#10,
    '#ELSIF WIN32'#10'  IF mode = 0 THEN acc := 80000000H; fl := 3'#10'  ELSIF mode = 1 THEN acc := 40000000H; fl := 2'#10'  ELSIF mode = 2 THEN acc := 40000000H; fl := 4'#10'  ELSE acc := 0C0000000H; fl := 4'#10'  END;'#10,
    '  h := CreateFileA(ADR(z), acc, 3, NIL, fl, 80H, NIL);'#10'  IF h = -1 THEN OsError := 2; RETURN -1 END;'#10'  IF mode = 2 THEN r := SetFilePointer(h, 0, NIL, 2) END;'#10'  RETURN h'#10'#ELSE'#10'  IF mode = 0 THEN ok := Dos(3D00H, 0, 0, ADR(z))'#10,
    '  ELSIF mode = 1 THEN ok := Dos(3C00H, 0, 0, ADR(z))'#10'  ELSE'#10'    IF mode = 2 THEN ok := Dos(3D01H, 0, 0, ADR(z)) ELSE ok := Dos(3D02H, 0, 0, ADR(z)) END;'#10'    IF NOT ok THEN ok := Dos(3C00H, 0, 0, ADR(z)) END'#10'  END;'#10,
    '  IF NOT ok THEN RETURN -1 END;'#10'  h := Regs[0];'#10'  IF mode = 2 THEN r := OsSeek(h, 0, 2) END;'#10'  RETURN h'#10'#END'#10'END OsOpen;'#10#10'PROCEDURE OsClose(fd : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(6, fd, 0, 0)'#10,
    '#ELSIF OS2'#10'  r := DosClose(fd)'#10'#ELSIF WIN32'#10'  r := CloseHandle(fd)'#10'#ELSE'#10'  ok := Dos(3E00H, fd, 0, NIL)'#10'#END'#10'END OsClose;'#10#10'PROCEDURE OsDelete(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10,
    '#IF LINUX'#10'  RETURN Syscall(10, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosDelete(ADR(z)) = 0'#10'#ELSIF WIN32'#10'  RETURN DeleteFileA(ADR(z)) # 0'#10'#ELSE'#10'  RETURN Dos(4100H, 0, 0, ADR(z))'#10'#END'#10'END OsDelete;'#10#10,
    'PROCEDURE OsRename(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'VAR za, zb : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(old, za);'#10'  ToZ(new, zb);'#10'#IF LINUX'#10'  RETURN Syscall(38, CAST(INTEGER, ADR(za)), CAST(INTEGER, ADR(zb)), 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosMove(ADR(za), ADR(zb)) = 0'#10'#ELSIF WIN32'#10'  RETURN MoveFileA(ADR(za), ADR(zb)) # 0'#10'#ELSE'#10'  SetRegs(5600H, 0, 0, 0);'#10'  SetPtr(3, 6, ADR(za));'#10'  SetPtr(5, 7, ADR(zb));'#10'  RETURN DoInt(21H)'#10'#END'#10'END OsRename;'#10#10,
    'PROCEDURE OsExists(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY [0..259] OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10'  RETURN Syscall(33, CAST(INTEGER, ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosQueryPathInfo(ADR(z), 1, ADR(Scr[8]), 24) = 0'#10'#ELSIF WIN32'#10'  RETURN GetFileAttributesA(ADR(z)) # -1'#10'#ELSE'#10'  RETURN Dos(4300H, 0, 0, ADR(z))'#10'#END'#10'END OsExists;'#10#10'PROCEDURE OsAlloc(n : CARDINAL) : ADDRESS;'#10,
    'VAR p, q : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  p := Syscall(45, 0, 0, 0);'#10'  q := Syscall(45, p + VAL(INTEGER, n), 0, 0);'#10'  IF q < p + VAL(INTEGER, n) THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, p)'#10'#ELSIF OS2'#10'  Scr[3] := 0;'#10,
    '  IF DosAllocMem(ADR(Scr[3]), n, 13H) # 0 THEN RETURN NIL END;'#10'  RETURN CAST(ADDRESS, Scr[3])'#10'#ELSIF WIN32'#10'  RETURN WHeapAlloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  RETURN NIL'#10'#END'#10'END OsAlloc;'#10#10'PROCEDURE OsExit(code : INTEGER);'#10,
    'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(1, code, 0, 0)'#10'#ELSIF OS2'#10'  r := DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10'  SetRegs(4C00H + CAST(CARDINAL, code) MOD 256, 0, 0, 0);'#10'  ok := DoInt(21H)'#10,
    '#END'#10'END OsExit;'#10#10'PROCEDURE OsSleep(ms : CARDINAL);'#10'VAR r : INTEGER; t0 : CARDINAL;'#10'BEGIN'#10'  IF ms = 0 THEN RETURN END;'#10'#IF LINUX'#10'  Scr[4] := ms DIV 1000;'#10'  Scr[5] := (ms MOD 1000) * 1000000;'#10,
    '  r := Syscall(162, CAST(INTEGER, ADR(Scr[4])), 0, 0)'#10'#ELSIF OS2'#10'  r := DosSleep(ms)'#10'#ELSIF WIN32'#10'  WSleep(ms)'#10'#ELSE'#10'  t0 := OsTicks();'#10'  WHILE OsTicks() - t0 < ms DO END'#10'#END'#10'END OsSleep;'#10#10'PROCEDURE OsTicks() : CARDINAL;'#10,
    'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  RETURN CAST(CARDINAL, Scr[0]) * 1000 + CAST(CARDINAL, Scr[1]) DIV 1000'#10'#ELSIF OS2'#10'  Scr[9] := 0;'#10,
    '  r := DosQuerySysInfo(14, 14, ADR(Scr[9]), 4);'#10'  RETURN Scr[9]'#10'#ELSIF WIN32'#10'  RETURN GetTickCount()'#10'#ELSE'#10'  RETURN CAST(CARDINAL, Peek(CAST(ADDRESS, 0040006CH))) * 55'#10'#END'#10'END OsTicks;'#10#10,
    'PROCEDURE OsDateTime(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'VAR r, z, era, doe, yoe, doy, mp : INTEGER; t : CARDINAL;'#10'BEGIN'#10'  y := 1970; mo := 1; d := 1; h := 0; mi := 0; s := 0; ms := 0;'#10'#IF LINUX'#10,
    '  r := Syscall(78, CAST(INTEGER, ADR(Scr[0])), 0, 0);'#10'  t := Scr[0];'#10'  ms := CAST(CARDINAL, Scr[1]) DIV 1000;'#10'  s := t MOD 60; t := t DIV 60;'#10'  mi := t MOD 60; t := t DIV 60;'#10'  h := t MOD 24; t := t DIV 24;'#10,
    '  z := VAL(INTEGER, t) + 719468;'#10'  era := z DIV 146097;'#10'  doe := z - era * 146097;'#10'  yoe := (doe - doe DIV 1460 + doe DIV 36524 - doe DIV 146096) DIV 365;'#10'  doy := doe - (365 * yoe + yoe DIV 4 - yoe DIV 100);'#10,
    '  mp := (5 * doy + 2) DIV 153;'#10'  d := doy - (153 * mp + 2) DIV 5 + 1;'#10'  IF mp < 10 THEN mo := mp + 3 ELSE mo := mp - 9 END;'#10'  y := yoe + era * 400;'#10'  IF mo <= 2 THEN INC(y) END'#10'#ELSIF OS2'#10'  r := DosGetDateTime(ADR(Scr[6]));'#10,
    '  h := PeekB(ADR(Scr[6])); mi := PeekB(ADR(Scr[6]) + 1);'#10'  s := PeekB(ADR(Scr[6]) + 2); ms := PeekB(ADR(Scr[6]) + 3) * 10;'#10'  d := PeekB(ADR(Scr[6]) + 4); mo := PeekB(ADR(Scr[6]) + 5);'#10'  y := PeekW(ADR(Scr[6]) + 6)'#10'#ELSIF WIN32'#10,
    '  GetLocalTime(ADR(Scr[6]));'#10'  y := PeekW(ADR(Scr[6])); mo := PeekW(ADR(Scr[6]) + 2);'#10'  d := PeekW(ADR(Scr[6]) + 6); h := PeekW(ADR(Scr[6]) + 8);'#10'  mi := PeekW(ADR(Scr[6]) + 10); s := PeekW(ADR(Scr[6]) + 12);'#10,
    '  ms := PeekW(ADR(Scr[6]) + 14)'#10'#ELSE'#10'  SetRegs(2A00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10'    y := Regs[2]; mo := Regs[3] DIV 256; d := Regs[3] MOD 256'#10'  END;'#10'  SetRegs(2C00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10,
    '    h := Regs[2] DIV 256; mi := Regs[2] MOD 256;'#10'    s := Regs[3] DIV 256; ms := (Regs[3] MOD 256) * 10'#10'  END'#10'#END'#10'END OsDateTime;'#10#10'PROCEDURE OsIsConsole(fd : INTEGER) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(54, fd, 5401H, CAST(INTEGER, ADR(Scr[16]))) = 0'#10'#ELSIF OS2'#10'  Scr[6] := 0;'#10'  r := DosQueryHType(fd, ADR(Scr[6]), ADR(Scr[7]));'#10'  RETURN Scr[6] MOD 256 = 1'#10'#ELSIF WIN32'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSE r := HErr END;'#10'  RETURN GetConsoleMode(r, ADR(Scr[6])) # 0'#10'#ELSE'#10'  IF NOT Dos(4400H, fd, 0, NIL) THEN RETURN FALSE END;'#10'  RETURN Regs[3] MOD 256 >= 128'#10'#END'#10,
    'END OsIsConsole;'#10#10'(* ---------------- arguments, environnement ---------------- *)'#10#10'PROCEDURE ArgAdd(p : ADDRESS; n : CARDINAL);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  IF NArgs > 63 THEN RETURN END;'#10'  ArgPos[NArgs] := ArgTop;'#10'  i := 0;'#10,
    '  WHILE (i < n) AND (ArgTop < 2047) DO'#10'    ArgBuf[ArgTop] := CHR(PeekB(p + i)); INC(ArgTop); INC(i)'#10'  END;'#10'  ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'  INC(NArgs)'#10'END ArgAdd;'#10#10'PROCEDURE SplitArgs(p : ADDRESS; n : CARDINAL);'#10,
    'VAR i, c : CARDINAL; quote : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10'    (* blancs et caracteres de controle (CR de la queue de commande DOS) *)'#10'    WHILE (i < n) AND (PeekB(p + i) <= 32) DO INC(i) END;'#10,
    '    IF (i >= n) OR (NArgs > 63) THEN EXIT END;'#10'    ArgPos[NArgs] := ArgTop;'#10'    quote := FALSE;'#10'    LOOP'#10'      IF i >= n THEN EXIT END;'#10'      c := PeekB(p + i);'#10,
    '      IF (c < 32) OR ((c = 32) OR (c = 9)) AND NOT quote THEN EXIT END;'#10'      IF c = 34 THEN quote := NOT quote'#10'      ELSIF ArgTop < 2047 THEN ArgBuf[ArgTop] := CHR(c); INC(ArgTop)'#10'      END;'#10'      INC(i)'#10'    END;'#10,
    '    ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'    INC(NArgs)'#10'  END'#10'END SplitArgs;'#10#10'PROCEDURE LoadArgs;'#10'VAR p, q : ADDRESS; n, i : CARDINAL;'#10'BEGIN'#10'  IF ArgsDone THEN RETURN END;'#10'  ArgsDone := TRUE;'#10'  NArgs := 0; ArgTop := 0;'#10,
    '#IF LINUX'#10'  p := StartupInfo(0);'#10'  n := Peek(p);'#10'  i := 0;'#10'  WHILE i < n DO'#10'    q := CAST(ADDRESS, Peek(p + 4 + 4 * i));'#10'    ArgAdd(q, ZLen(q));'#10'    INC(i)'#10'  END'#10'#ELSIF OS2'#10'  p := StartupInfo(0);'#10'  IF p # NIL THEN'#10,
    '    n := ZLen(p);'#10'    ArgAdd(p, n);'#10'    q := p + n + 1;'#10'    SplitArgs(q, ZLen(q))'#10'  END'#10'#ELSIF WIN32'#10'  p := GetCommandLineA();'#10'  SplitArgs(p, ZLen(p))'#10'#ELSE'#10'  p := StartupInfo(0);   (* PSP:0000 (pointeur long) *)'#10,
    '  (* nom du programme : apres l''environnement (deux 0, puis un mot) *)'#10'  q := CAST(ADDRESS, PeekW(p + 2CH) * 65536);'#10'  IF q # NIL THEN'#10'    i := 0;'#10,
    '    WHILE (i < 32000) AND NOT ((PeekB(q + i) = 0) AND (PeekB(q + i + 1) = 0)) DO INC(i) END;'#10'    q := q + i + 4;'#10'    ArgAdd(q, ZLen(q))'#10'  ELSE'#10'    ArgAdd(p, 0)'#10'  END;'#10'  n := PeekB(p + 80H);'#10'  SplitArgs(p + 81H, n)'#10'#END'#10,
    'END LoadArgs;'#10#10'PROCEDURE ArgCount() : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF NArgs = 0 THEN RETURN 0 END;'#10'  RETURN NArgs - 1'#10'END ArgCount;'#10#10'PROCEDURE GetArg(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'VAR i : CARDINAL;'#10'BEGIN'#10,
    '  LoadArgs;'#10'  IF n >= NArgs THEN s[0] := 0C; RETURN FALSE END;'#10'  i := 0;'#10'  WHILE (i < ArgLen[n]) AND (i <= HIGH(s)) DO s[i] := ArgBuf[ArgPos[n] + i]; INC(i) END;'#10'  IF i <= HIGH(s) THEN s[i] := 0C END;'#10'  RETURN TRUE'#10'END GetArg;'#10#10,
    'PROCEDURE CapC(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END CapC;'#10#10'PROCEDURE GetEnv(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR z : ARRAY [0..259] OF CHAR; p, e : ADDRESS; i, k, n : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'  n := ZLen(ADR(z));'#10'  v[0] := 0C;'#10'  p := NIL;'#10'#IF OS2'#10'  Scr[7] := 0;'#10,
    '  IF DosScanEnv(ADR(z), ADR(Scr[7])) # 0 THEN RETURN FALSE END;'#10'  p := CAST(ADDRESS, Scr[7]);'#10'#ELSIF WIN32'#10'  k := GetEnvironmentVariableA(ADR(z), ADR(v), HIGH(v) + 1);'#10'  RETURN (k > 0) AND (k <= HIGH(v));'#10'#ELSE'#10'#IF LINUX'#10,
    '  e := StartupInfo(0);'#10'  e := e + 8 + 4 * CAST(CARDINAL, Peek(e));'#10'  k := 0;'#10'  WHILE (p = NIL) AND (Peek(e + 4 * k) # 0) DO'#10'    p := CAST(ADDRESS, Peek(e + 4 * k));'#10'#ELSE'#10'  e := CAST(ADDRESS, PeekW(StartupInfo(0) + 2CH) * 65536);'#10,
    '  k := 0;'#10'  WHILE (p = NIL) AND (e # NIL) AND (PeekB(e + k) # 0) DO'#10'    p := e + k;'#10'#END'#10'    ok := TRUE;'#10'    i := 0;'#10'    WHILE ok AND (i < n) DO'#10'      IF CapC(CHR(PeekB(p + i))) # CapC(z[i]) THEN ok := FALSE END;'#10'      INC(i)'#10,
    '    END;'#10'    IF ok AND (PeekB(p + n) = 61) THEN p := p + n + 1'#10'    ELSE'#10'#IF LINUX'#10'      INC(k);'#10'#ELSE'#10'      k := k + ZLen(p) + 1;'#10'#END'#10'      p := NIL'#10'    END'#10'  END;'#10'#END'#10'  IF p = NIL THEN RETURN FALSE END;'#10'  i := 0;'#10,
    '  WHILE (i <= HIGH(v)) AND (PeekB(p + i) # 0) DO v[i] := CHR(PeekB(p + i)); INC(i) END;'#10'  IF i <= HIGH(v) THEN v[i] := 0C END;'#10'  RETURN TRUE'#10'END GetEnv;'#10#10'(* ---------------- sortie et entree standard ---------------- *)'#10#10,
    'PROCEDURE OutFlush;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF OutLen > 0 THEN'#10'    r := OsWrite(OutFd, ADR(OutBuf), OutLen);'#10'    OutLen := 0'#10'  END'#10'END OutFlush;'#10#10'PROCEDURE OutChar(c : CHAR);'#10'BEGIN'#10'  IF OutLen >= OUTMAX THEN OutFlush END;'#10,
    '  OutBuf[OutLen] := c;'#10'  INC(OutLen)'#10'END OutChar;'#10#10'PROCEDURE OutStr(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= HIGH(s)) AND (s[i] # 0C) DO OutChar(s[i]); INC(i) END'#10'END OutStr;'#10#10'PROCEDURE OutLn;'#10'BEGIN'#10,
    '#IF NOT LINUX'#10'  OutChar(15C);'#10'#END'#10'  OutChar(12C);'#10'  IF OsIsConsole(OutFd) THEN OutFlush END'#10'END OutLn;'#10#10'PROCEDURE OutCard(n : CARDINAL);'#10'VAR b : ARRAY [0..11] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10,
    '  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10'  WHILE i > 0 DO DEC(i); OutChar(b[i]) END'#10'END OutCard;'#10#10'PROCEDURE OutInt(n : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN'#10'    OutChar(''-'');'#10,
    '    OutCard(CAST(CARDINAL, -(n + 1)) + 1)'#10'  ELSE OutCard(n)'#10'  END'#10'END OutInt;'#10#10'PROCEDURE SetOutput(fd : INTEGER);'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := fd'#10'END SetOutput;'#10#10'PROCEDURE SetInput(fd : INTEGER);'#10'BEGIN'#10'  InFd := fd;'#10,
    '  InPos := 0; InLen := 0'#10'END SetInput;'#10#10'PROCEDURE InChar(VAR c : CHAR) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF InPos >= InLen THEN'#10'    IF InFd = 0 THEN OutFlush END;'#10'    r := OsRead(InFd, ADR(InBuf), INMAX);'#10,
    '    IF r <= 0 THEN InLen := 0; InPos := 0; c := 0C; RETURN FALSE END;'#10'    InLen := r; InPos := 0'#10'  END;'#10'  c := InBuf[InPos];'#10'  INC(InPos);'#10'  RETURN TRUE'#10'END InChar;'#10#10,
    '(* ---------------- fin du programme, erreurs ---------------- *)'#10#10'PROCEDURE AtExit(p : PROC);'#10'BEGIN'#10'  IF ExitN <= 15 THEN ExitProcs[ExitN] := p; INC(ExitN) END'#10'END AtExit;'#10#10'PROCEDURE RunExit;'#10'VAR p : PROC;'#10'BEGIN'#10,
    '  IF Finishing THEN RETURN END;'#10'  Finishing := TRUE;'#10'  WHILE ExitN > 0 DO'#10'    DEC(ExitN);'#10'    p := ExitProcs[ExitN];'#10'    p'#10'  END;'#10'  OutFlush'#10'END RunExit;'#10#10'PROCEDURE Halt(code : INTEGER);'#10'BEGIN'#10'  RunExit;'#10'  OsExit(code)'#10'END Halt;'#10#10,
    'PROCEDURE Finish;'#10'BEGIN'#10'  RunExit;'#10'  OsExit(ExitCode)'#10'END Finish;'#10#10'PROCEDURE Error(msg : ARRAY OF CHAR);'#10'VAR f, l : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := 2;'#10'  OutLn;'#10'  OutStr("Erreur d''ex'#130'cution : ");'#10'  OutStr(msg);'#10,
    '  f := CurPos DIV 65536;'#10'  l := CurPos MOD 65536;'#10'  IF (l > 0) AND (FileTab # NIL) AND (f < FileCnt) THEN'#10'    OutStr('' ('');'#10'    p := CAST(ADDRESS, Peek(FileTab + 4 * f));'#10,
    '    WHILE PeekB(p) # 0 DO OutChar(CHR(PeekB(p))); p := p + 1 END;'#10'    OutStr('', ligne '');'#10'    OutCard(l);'#10'    OutChar('')'')'#10'  END;'#10'  OutLn;'#10'  OutFlush;'#10'  OutFd := 1;'#10'  RunExit;'#10'  OsExit(1)'#10'END Error;'#10#10'PROCEDURE IndexError;'#10'BEGIN'#10,
    '  Error(''indice hors des bornes du tableau'')'#10'END IndexError;'#10#10'PROCEDURE RangeError;'#10'BEGIN'#10'  Error("valeur hors de l''intervalle")'#10'END RangeError;'#10#10'PROCEDURE CaseError;'#10'BEGIN'#10'  Error(''aucune branche du CASE pour cette valeur'')'#10,
    'END CaseError;'#10#10'PROCEDURE NoReturn;'#10'BEGIN'#10'  Error(''fin de fonction sans RETURN'')'#10'END NoReturn;'#10#10'PROCEDURE AssertFail(msg : ADDRESS);'#10'VAR m : ARRAY [0..199] OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  IF msg # NIL THEN'#10,
    '    WHILE (i < 199) AND (PeekB(msg + i) # 0) DO m[i] := CHR(PeekB(msg + i)); INC(i) END'#10'  END;'#10'  m[i] := 0C;'#10'  IF i = 0 THEN Error(''assertion fausse (ASSERT)'') ELSE Error(m) END'#10'END AssertFail;'#10#10'PROCEDURE ThrowOverflow;'#10'BEGIN'#10,
    '  Error(''d'#130'bordement arithm'#130'tique'')'#10'END ThrowOverflow;'#10#10'PROCEDURE ThrowNull;'#10'BEGIN'#10'  Error(''pointeur NIL d'#130'r'#130'f'#130'renc'#130''')'#10'END ThrowNull;'#10#10'PROCEDURE ThrowDivZero;'#10'BEGIN'#10'  Error(''division par z'#130'ro'')'#10'END ThrowDivZero;'#10#10,
    'PROCEDURE ThrowCast;'#10'BEGIN'#10'  Error(''conversion impossible'')'#10'END ThrowCast;'#10#10'PROCEDURE ThrowTooBig;'#10'BEGIN'#10'  Error(''bloc trop grand pour le tas'')'#10'END ThrowTooBig;'#10#10'PROCEDURE StackOverflow;'#10'BEGIN'#10'  StackLo := 0;'#10,
    '  Error(''d'#130'bordement de la pile'')'#10'END StackOverflow;'#10#10'PROCEDURE Unhandled(e : INTEGER);'#10'BEGIN'#10'  Error(''exception'')'#10'END Unhandled;'#10#10'PROCEDURE MoreHeap(size : CARDINAL);'#10'VAR n : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  n := size + 64;'#10,
    '  IF n < 1048576 THEN n := 1048576 END;'#10'  p := OsAlloc(n);'#10'  IF p = NIL THEN Error(''m'#130'moire insuffisante'') END;'#10'  MemSet(p, 0, n);'#10'  SetHeap(p, p + (n - 16))'#10'END MoreHeap;'#10#10'PROCEDURE MulOvf4(a, b : INTEGER) : INTEGER;'#10,
    'VAR r : INTEGER; neg : BOOLEAN; ua, ub : CARDINAL;'#10'BEGIN'#10'  neg := (a < 0) # (b < 0);'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10,
    '  IF (ua # 0) AND (ub > 0FFFFFFFFH DIV ua) THEN ThrowOverflow END;'#10'  ua := ua * ub;'#10'  IF neg THEN'#10'    IF ua > 80000000H THEN ThrowOverflow END;'#10'    RETURN -CAST(INTEGER, ua - 1) - 1'#10'  END;'#10,
    '  IF ua > 7FFFFFFFH THEN ThrowOverflow END;'#10'  RETURN ua'#10'END MulOvf4;'#10#10'PROCEDURE MulOvfU4(a, b : CARDINAL) : CARDINAL;'#10'BEGIN'#10'  IF (a # 0) AND (b > 0FFFFFFFFH DIV a) THEN ThrowOverflow END;'#10'  RETURN a * b'#10'END MulOvfU4;'#10#10,
    '(* ---------------- operations du langage ---------------- *)'#10#10'PROCEDURE DivI(a, b : INTEGER) : INTEGER;'#10'(* division entiere arrondie vers moins l''infini (DIV de Modula-2) *)'#10'VAR ua, ub, q : CARDINAL;'#10'BEGIN'#10,
    '  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  q := ua DIV ub;'#10,
    '  IF (a < 0) = (b < 0) THEN RETURN q END;'#10'  IF ua MOD ub # 0 THEN INC(q) END;'#10'  RETURN -CAST(INTEGER, q)'#10'END DivI;'#10#10'PROCEDURE ModI(a, b : INTEGER) : INTEGER;'#10'(* reste du meme signe que le diviseur *)'#10'VAR ua, ub, r : CARDINAL;'#10,
    'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10'  IF a < 0 THEN ua := CAST(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := CAST(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  r := ua MOD ub;'#10'  IF r = 0 THEN RETURN 0 END;'#10,
    '  IF (a < 0) = (b < 0) THEN'#10'    IF b < 0 THEN RETURN -CAST(INTEGER, r) END;'#10'    RETURN r'#10'  END;'#10'  IF b < 0 THEN RETURN CAST(INTEGER, r) - CAST(INTEGER, ub) END;'#10'  RETURN CAST(INTEGER, ub - r)'#10'END ModI;'#10#10,
    'PROCEDURE Cap(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') AND (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  CASE ORD(c) OF'#10'    130 : RETURN 220C'#10'  | 138 : RETURN 324C'#10'  | 133 : RETURN 267C'#10'  | 135 : RETURN 200C'#10'  | 136 : RETURN 322C'#10,
    '  | 129 : RETURN 232C'#10'  ELSE'#10'  END;'#10'  RETURN c'#10'END Cap;'#10#10'PROCEDURE SetRange(lo, hi : INTEGER) : BITSET;'#10'VAR s : BITSET; i : INTEGER;'#10'BEGIN'#10'  s := {};'#10'  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 31 THEN hi := 31 END;'#10'  i := lo;'#10,
    '  WHILE i <= hi DO INCL(s, i); INC(i) END;'#10'  RETURN s'#10'END SetRange;'#10#10'PROCEDURE SmallIn(e : INTEGER; s : BITSET) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RETURN FALSE END;'#10'  RETURN ODD(SHR(CAST(CARDINAL, s), e))'#10'END SmallIn;'#10,
    #10'PROCEDURE SetIncl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITOR(CAST(CARDINAL, s), SHL(1, e)))'#10'END SetIncl;'#10#10,
    'PROCEDURE SetExcl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN CAST(BITSET, BITAND(CAST(CARDINAL, s), BITXOR(0FFFFFFFFH, SHL(1, e))))'#10'END SetExcl;'#10#10,
    'PROCEDURE BigIn(e : INTEGER; s : ADDRESS) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RETURN FALSE END;'#10'  RETURN ODD(PeekB(s + CAST(CARDINAL, e) DIV 8) DIV VAL(CARDINAL, SHL(1, e MOD 8)))'#10'END BigIn;'#10#10,
    'PROCEDURE BigInR(s : ADDRESS; e : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN BigIn(e, s)'#10'END BigInR;'#10#10'PROCEDURE BigIncl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10,
    '  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITOR(PeekB(p), SHL(1, e MOD 8)))'#10'END BigIncl;'#10#10'PROCEDURE BigExcl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10,
    '  p := s + CAST(CARDINAL, e) DIV 8;'#10'  PokeB(p, BITAND(PeekB(p), 255 - SHL(1, e MOD 8)))'#10'END BigExcl;'#10#10'PROCEDURE BigInclRange(s : ADDRESS; lo, hi : INTEGER);'#10'BEGIN'#10'  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 255 THEN hi := 255 END;'#10,
    '  WHILE lo <= hi DO BigIncl(s, lo); INC(lo) END'#10'END BigInclRange;'#10#10'PROCEDURE BigSetOp(a, b, d : ADDRESS; op : INTEGER);'#10'VAR i : CARDINAL; x, y, r : CARDINAL;'#10'BEGIN'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    CASE op OF'#10'      1 : r := BITOR(x, y)'#10'    | 2 : r := BITAND(x, y)'#10'    | 3 : r := BITAND(x, BITXOR(y, 0FFFFFFFFH))'#10'    ELSE r := BITXOR(x, y)'#10'    END;'#10'    Poke(d + 4 * i, r)'#10,
    '  END'#10'END BigSetOp;'#10#10'PROCEDURE BigSetCmp(a, b : ADDRESS; cc : INTEGER) : BOOLEAN;'#10'VAR i : CARDINAL; x, y : CARDINAL; eq, le, ge : BOOLEAN;'#10'BEGIN'#10'  eq := TRUE; le := TRUE; ge := TRUE;'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    IF x # y THEN eq := FALSE END;'#10'    IF BITAND(x, BITXOR(y, 0FFFFFFFFH)) # 0 THEN le := FALSE END;'#10'    IF BITAND(y, BITXOR(x, 0FFFFFFFFH)) # 0 THEN ge := FALSE END'#10'  END;'#10,
    '  CASE cc OF'#10'    1 : RETURN eq'#10'  | 2 : RETURN NOT eq'#10'  | 4 : RETURN le'#10'  | 6 : RETURN ge'#10'  ELSE RETURN FALSE'#10'  END'#10'END BigSetCmp;'#10#10'PROCEDURE MaxI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxI;'#10,
    'PROCEDURE MinI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinI;'#10'PROCEDURE MaxC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxC;'#10,
    'PROCEDURE MinC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinC;'#10'PROCEDURE MaxR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxR;'#10,
    'PROCEDURE MinR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinR;'#10#10'PROCEDURE RoundR(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10'  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10'  RETURN -FFloor(-x + 0.5)'#10,
    'END RoundR;'#10#10'PROCEDURE Shift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n >= 32 THEN RETURN 0 ELSIF n <= -32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SHL(v, n)'#10'  ELSE RETURN SHR(v, -n)'#10'  END'#10'END Shift;'#10#10,
    'PROCEDURE Rotate(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  n := n MOD 32;'#10'  IF n = 0 THEN RETURN v END;'#10'  RETURN BITOR(SHL(v, n), SHR(v, 32 - n))'#10'END Rotate;'#10#10'(* ---------------- pile secondaire ---------------- *)'#10#10'PROCEDURE SSInit;'#10,
    'VAR a : ADDRESS;'#10'BEGIN'#10'  a := HeapAlloc(SSSIZE);'#10'  SSPtr := CAST(CARDINAL, a);'#10'  SSEnd := SSPtr + SSSIZE'#10'END SSInit;'#10#10'PROCEDURE SSMark() : CARDINAL;'#10'BEGIN'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  RETURN SSPtr'#10'END SSMark;'#10#10,
    'PROCEDURE SSAlloc(n : CARDINAL) : ADDRESS;'#10'VAR p : CARDINAL;'#10'BEGIN'#10'  n := (n + 3) DIV 4 * 4;'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  IF (n > SSEnd - SSPtr) THEN'#10'    (* trop petit : un bloc du tas *)'#10'    RETURN HeapAlloc(n)'#10'  END;'#10,
    '  p := SSPtr;'#10'  SSPtr := SSPtr + n;'#10'  RETURN CAST(ADDRESS, p)'#10'END SSAlloc;'#10#10'PROCEDURE SSRelease(m : CARDINAL);'#10'BEGIN'#10'  IF m # 0 THEN SSPtr := m END'#10'END SSRelease;'#10#10,
    '(* ---------------- tas (NEW, DISPOSE, Storage) ---------------- *)'#10#10'PROCEDURE Allocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL; q, prev : ADDRESS;'#10'BEGIN'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10,
    '  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    IF FreeList[k] # NIL THEN'#10'      p := FreeList[k];'#10'      FreeList[k] := CAST(ADDRESS, Peek(p));'#10'      MemSet(p, 0, n);'#10'      RETURN'#10'    END'#10'  ELSE'#10'    q := BigFree; prev := NIL;'#10,
    '    WHILE q # NIL DO'#10'      IF CAST(CARDINAL, Peek(q + 4)) = n THEN'#10'        IF prev = NIL THEN BigFree := CAST(ADDRESS, Peek(q)) ELSE Poke(prev, Peek(q)) END;'#10'        MemSet(q, 0, n);'#10'        p := q;'#10'        RETURN'#10'      END;'#10,
    '      prev := q;'#10'      q := CAST(ADDRESS, Peek(q))'#10'    END'#10'  END;'#10'  p := HeapAlloc(n)'#10'END Allocate;'#10#10'PROCEDURE Deallocate(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL;'#10'BEGIN'#10'  IF p = NIL THEN RETURN END;'#10,
    '  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    Poke(p, CAST(INTEGER, FreeList[k]));'#10'    FreeList[k] := p'#10'  ELSE'#10'    Poke(p, CAST(INTEGER, BigFree));'#10'    Poke(p + 4, n);'#10,
    '    BigFree := p'#10'  END;'#10'  p := NIL'#10'END Deallocate;'#10#10'PROCEDURE HeapAvailable(n : CARDINAL) : BOOLEAN;'#10'BEGIN'#10'#IF DOS'#10'  RETURN n < 65000'#10'#ELSE'#10'  RETURN n < 40000000H'#10'#END'#10'END HeapAvailable;'#10#10,
    '(* ---------------- coroutines ---------------- *)'#10#10'PROCEDURE CoStart(p : PROC);'#10'BEGIN'#10'  p;'#10'  Halt(0)'#10'END CoStart;'#10#10'PROCEDURE NewProcess(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10,
    'VAR top : ADDRESS; lin, seg : CARDINAL;'#10'BEGIN'#10'  IF n < 256 THEN Error(''espace de travail trop petit (NEWPROCESS)'') END;'#10'  StackLo := 0;   (* coroutines : plus de controle de la pile *)'#10'#IF DOS'#10,
    '  lin := (CAST(CARDINAL, ws) DIV 65536) * 16 + CAST(CARDINAL, ws) MOD 65536 + n - 32;'#10'  IF lin >= 0FFE0H THEN seg := (lin - 0FFE0H + 15) DIV 16 ELSE seg := 0 END;  (* cadre sous FFFFh *)'#10'  top := CAST(ADDRESS, seg * 65536 + (lin - seg * 16));'#10'#ELSE'#10,
    '  top := ws + ((n - 32) DIV 4 * 4);'#10'#END'#10'  MemSet(top, 0, 32);'#10'  Poke(top + 20, CAST(INTEGER, ADR(CoStart)));'#10'  Poke(top + 24, 0);'#10'  Poke(top + 28, CAST(INTEGER, p));'#10'  prc := top'#10'END NewProcess;'#10#10,
    'PROCEDURE Transfer(VAR from, to : ADDRESS);'#10'VAR t : ADDRESS;'#10'BEGIN'#10'  t := to;'#10'  CoSwitch(ADR(from), t)'#10'END Transfer;'#10#10'BEGIN'#10'  OutLen := 0;'#10'  OutFd := 1;'#10'  InFd := 0;'#10'  StackLo := 0;'#10'#IF NOT DOS'#10,
    '  IF StackSize >= 65536 THEN StackLo := GetEbp() - StackSize + 32768 END;'#10'#END'#10'#IF WIN32'#10'  HIn := GetStdHandle(-10);'#10'  HOut := GetStdHandle(-11);'#10'  HErr := GetStdHandle(-12);'#10'#END'#10'#IF DOS'#10,
    '  RDs := CAST(CARDINAL, StartupAddr(0)) DIV 65536;'#10'#END'#10'END M2RTS.'#10'%%DEF COBLIB'#10'DEFINITION MODULE COBLIB;'#10#10'(* Support d''execution des programmes COBOL traduits par COBOLC : nombres'#10,
    '   decimaux exacts (pile decimale), conversions et edition des PICTURE,'#10'   MOVE, comparaisons, DISPLAY/ACCEPT, STRING, UNSTRING, INSPECT, fichiers'#10'   (LINE SEQUENTIAL, SEQUENTIAL, RELATIVE, INDEXED), SORT/MERGE, fonctions'#10,
    '   intrinseques, CALL. Un operande est toujours (adresse, longueur,'#10'   descripteur) ; voir CAT_* dans COBOLC.PAS. *)'#10#10'FROM SYSTEM IMPORT ADDRESS;'#10#10'TYPE'#10'  DynProc = PROCEDURE(INTEGER, INTEGER, BOOLEAN);'#10#10'VAR'#10,
    '  CbSp : ADDRESS;   (* registres speciaux : RETURN-CODE +0, TALLY +4, SORT-RETURN +8, NUMBER-OF-CALL-PARAMETERS +12 *)'#10#10'PROCEDURE CbStart;'#10'PROCEDURE CbStop;'#10'PROCEDURE CbStopRun;'#10'PROCEDURE CbPause;'#10,
    'PROCEDURE CbAlloc(n : INTEGER) : ADDRESS;'#10'PROCEDURE CbFree(a : ADDRESS; n : INTEGER);'#10'PROCEDURE CbPoolX(a : ADDRESS; s : ARRAY OF CHAR);'#10'PROCEDURE CbPic(n : INTEGER; a : ADDRESS; l, intd, fracd, flags : INTEGER);'#10,
    'PROCEDURE CbProg(k : INTEGER; a : ADDRESS; l : INTEGER);'#10#10'(* pile decimale *)'#10'PROCEDURE CbPush(a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbPushI(v : INTEGER);'#10'PROCEDURE CbPushA(a : ADDRESS);'#10'PROCEDURE CbAdd;'#10'PROCEDURE CbSub;'#10,
    'PROCEDURE CbSubR;'#10'PROCEDURE CbMul;'#10'PROCEDURE CbDiv;'#10'PROCEDURE CbDivR;'#10'PROCEDURE CbPow;'#10'PROCEDURE CbNeg;'#10'PROCEDURE CbDup;'#10'PROCEDURE CbPop(a : ADDRESS; l, d, mode : INTEGER);'#10'PROCEDURE CbPopInt() : INTEGER;'#10,
    'PROCEDURE CbDivRem(qa : ADDRESS; ql, qd, mode : INTEGER; ra : ADDRESS; rl, rd : INTEGER);'#10'PROCEDURE CbSzClr;'#10'PROCEDURE CbSzErr() : BOOLEAN;'#10'PROCEDURE CbCmpTop() : INTEGER;'#10'PROCEDURE CbSgn() : INTEGER;'#10,
    'PROCEDURE CbSave(n : INTEGER);'#10'PROCEDURE CbLoad(n : INTEGER);'#10#10'(* donnees *)'#10'PROCEDURE CbMove(sa : ADDRESS; sl, sd : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10'PROCEDURE CbInitItem(a : ADDRESS; l, d : INTEGER);'#10,
    'PROCEDURE CbCmp(a1 : ADDRESS; l1, d1 : INTEGER; a2 : ADDRESS; l2, d2 : INTEGER) : INTEGER;'#10'PROCEDURE CbInt(a : ADDRESS; l, d : INTEGER) : INTEGER;'#10'PROCEDURE CbSubs(v, occ, size : INTEGER; na : ADDRESS; nl : INTEGER) : INTEGER;'#10,
    'PROCEDURE CbSubN(v, size : INTEGER) : INTEGER;'#10'PROCEDURE CbRMo(st, tot : INTEGER) : INTEGER;'#10'PROCEDURE CbRMl(st, ln, tot : INTEGER) : INTEGER;'#10'PROCEDURE CbIsNum(a : ADDRESS; l, d : INTEGER) : BOOLEAN;'#10,
    'PROCEDURE CbIsAlpha(a : ADDRESS; l, d, k : INTEGER) : BOOLEAN;'#10'PROCEDURE CbIsClass(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; n : INTEGER) : BOOLEAN;'#10'PROCEDURE CbSign(a : ADDRESS; l, d : INTEGER) : INTEGER;'#10,
    'PROCEDURE CbGetPtr(a : ADDRESS) : ADDRESS;'#10'PROCEDURE CbPutPtr(a : ADDRESS; p : ADDRESS);'#10#10'(* DISPLAY, ACCEPT *)'#10'PROCEDURE CbDisp(a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbDispN;'#10'PROCEDURE CbDispEnd(dev, noadv : INTEGER);'#10,
    'PROCEDURE CbAcc(a : ADDRESS; l, d, what : INTEGER; na : ADDRESS; nl, nd : INTEGER);'#10'PROCEDURE CbAccept(a : ADDRESS; l, d, what : INTEGER; na : ADDRESS; nl, nd : INTEGER) : INTEGER;'#10#10'(* STRING, UNSTRING, INSPECT *)'#10,
    'PROCEDURE CbStrInit(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; pl, pd : INTEGER);'#10'PROCEDURE CbStrAdd(a : ADDRESS; l, d : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10'PROCEDURE CbStrEnd() : INTEGER;'#10,
    'PROCEDURE CbUnsInit(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; pl, pd : INTEGER);'#10'PROCEDURE CbUnsDelim(all : INTEGER; a : ADDRESS; l, d : INTEGER);'#10,
    'PROCEDURE CbUnsInto(a : ADDRESS; l, d : INTEGER; da : ADDRESS; dl, dd : INTEGER; ca : ADDRESS; cl, cd : INTEGER);'#10'PROCEDURE CbUnsEnd(ta : ADDRESS; tl, td : INTEGER) : INTEGER;'#10'PROCEDURE CbInsInit(a : ADDRESS; l, d : INTEGER);'#10,
    'PROCEDURE CbInsTal(ca : ADDRESS; cl, cd, mode : INTEGER; la : ADDRESS; ll, ld : INTEGER);'#10'PROCEDURE CbInsRep(mode : INTEGER; la : ADDRESS; ll, ld : INTEGER; ba : ADDRESS; bl, bd : INTEGER);'#10,
    'PROCEDURE CbInsBA(after : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbInsConv(fa : ADDRESS; fl, fd : INTEGER; ta : ADDRESS; tl, td : INTEGER);'#10'PROCEDURE CbInsRun;'#10#10'(* fichiers *)'#10,
    'PROCEDURE CbFDef(f, org, acc : INTEGER; ra : ADDRESS; maxl, minl, flags : INTEGER; na : ADDRESS; nl : INTEGER; sa : ADDRESS; sl : INTEGER);'#10'PROCEDURE CbFKey(f, k, ofs, len, dup : INTEGER);'#10,
    'PROCEDURE CbFStat(f : INTEGER; a : ADDRESS);'#10'PROCEDURE CbFRelKey(f : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbFVar(f : INTEGER; a : ADDRESS; l, d : INTEGER);'#10,
    'PROCEDURE CbOpen(f, mode : INTEGER; na : ADDRESS; nl, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbClose(f, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbRead(f, how, kn, flags : INTEGER) : INTEGER;'#10,
    'PROCEDURE CbWrite(f, len, adv, n, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbRewrite(f, len, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbDelete(f, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbStartF(f, kn, rel, flags : INTEGER) : INTEGER;'#10,
    'PROCEDURE CbIoOk(f : INTEGER) : BOOLEAN;'#10'PROCEDURE CbRecLen(f : INTEGER) : INTEGER;'#10#10'(* SORT, MERGE *)'#10'PROCEDURE CbSrtNew(f : INTEGER);'#10'PROCEDURE CbSrtKey(ofs, len, d, asc : INTEGER);'#10'PROCEDURE CbSrtUsing(g : INTEGER);'#10,
    'PROCEDURE CbSrtRun;'#10'PROCEDURE CbSrtGiving(g : INTEGER);'#10'PROCEDURE CbSrtEnd;'#10'PROCEDURE CbRelease(f, len : INTEGER);'#10'PROCEDURE CbReturn(f, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbSrtTbl(a : ADDRESS; n, size : INTEGER);'#10,
    'PROCEDURE CbSrtTblRun;'#10#10'(* fonctions intrinseques *)'#10'PROCEDURE CbArgN;'#10'PROCEDURE CbArgX(a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbFN(id, n : INTEGER);'#10'PROCEDURE CbFX(id, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10#10,
    '(* CALL *)'#10'PROCEDURE CbArgBegin;'#10'PROCEDURE CbArgSet(a : ADDRESS; l : INTEGER);'#10'PROCEDURE CbArgCopy(a : ADDRESS; l : INTEGER);'#10'PROCEDURE CbArgPtr(a : ADDRESS);'#10'PROCEDURE CbArgNum;'#10'PROCEDURE CbArgEnd;'#10,
    'PROCEDURE CbArgAddr(i : INTEGER) : ADDRESS;'#10'PROCEDURE CbSetArgc(n : INTEGER);'#10'PROCEDURE CbSetRet(a : ADDRESS; l, d : INTEGER);'#10'PROCEDURE CbGetRet(a : ADDRESS; l, d : INTEGER);'#10,
    'PROCEDURE CbDynCall(a : ADDRESS; l, argc, flags : INTEGER) : INTEGER;'#10'PROCEDURE CbDynCancel(a : ADDRESS; l : INTEGER);'#10'PROCEDURE CbSetDyn(p : DynProc);'#10#10'END COBLIB.'#10'%%MOD COBLIB'#10'IMPLEMENTATION MODULE COBLIB;'#10#10,
    'FROM SYSTEM IMPORT ADDRESS, ADR, CAST;'#10'FROM M2RTS IMPORT Peek, Poke, PeekB, PokeB, PeekW, PokeW, MemMove, MemSet, Allocate, Deallocate,'#10,
    '  OutChar, OutStr, OutLn, OutFlush, SetOutput, InChar, Error, Halt, OsOpen, OsClose, OsRead, OsWrite,'#10'  OsSeek, OsDelete, OsExists, OsDateTime, OsTicks, ArgCount, GetArg, GetEnv, ExitCode,'#10,
    '  FSqrt, FSin, FCos, FTan, FArcTan, FArcTan2, FExp, FLn, FFloor, FAbs;'#10#10'CONST'#10'#IF DOS'#10'  ND = 40;          (* chiffres d''un nombre decimal (MS-DOS : 64 Ko de donnees statiques) *)'#10'  MAXSC = 24;       (* decimales au plus *)'#10,
    '  STK = 16;'#10'  SLOTS = 24;'#10'#ELSE'#10'  ND = 64;          (* chiffres d''un nombre decimal *)'#10'  MAXSC = 32;       (* decimales au plus *)'#10'  STK = 24;'#10'  SLOTS = 40;'#10'#END'#10,
    '  CAT_X = 0; CAT_A = 1; CAT_9 = 2; CAT_P = 3; CAT_B = 4; CAT_N = 5; CAT_F1 = 6; CAT_F2 = 7;'#10'  CAT_NE = 8; CAT_XE = 9; CAT_IDX = 10; CAT_PTR = 11; CAT_FIG = 12; CAT_FIGZ = 13; CAT_ALL = 14;'#10,
    '  DF_SIGNED = 80000H; DF_SEP = 100000H; DF_LEAD = 200000H; DF_JUST = 400000H; DF_BWZ = 800000H; DF_NOTRUNC = 1000000H;'#10'#IF DOS'#10'  MAXPIC = 600;'#10'  MAXPRG = 64; MAXCA = 128; MAXFR = 32;'#10'#ELSE'#10'  MAXPIC = 2000;'#10,
    '  MAXPRG = 256; MAXCA = 512; MAXFR = 64;'#10'#END'#10#10'TYPE'#10'  Dec = RECORD'#10'    neg : BOOLEAN;'#10'    sc, n : INTEGER;'#10'    d : ARRAY [0..ND - 1] OF INTEGER;   (* d[0] : chiffre de poids faible *)'#10'  END;'#10'  Str = ARRAY [0..259] OF CHAR;'#10#10'VAR'#10,
    '  Stk : ARRAY [0..STK - 1] OF Dec;'#10'  Sp : INTEGER;'#10'  Slot : ARRAY [0..SLOTS - 1] OF Dec;'#10'  SzFlag : BOOLEAN;'#10'  PicA : ARRAY [0..MAXPIC] OF ADDRESS;'#10'  PicL, PicI, PicF, PicFl : ARRAY [0..MAXPIC] OF INTEGER;'#10'  DecComma : BOOLEAN;'#10,
    '  CurChar : CHAR;'#10'  Spec : ARRAY [0..15] OF INTEGER;'#10'  T1, T2, T3 : Dec;'#10'VAR'#10'  ProgA : ARRAY [0..MAXPRG] OF ADDRESS;'#10'  ProgL : ARRAY [0..MAXPRG] OF INTEGER;'#10'  ProgN : INTEGER;'#10'  DynP : DynProc;'#10'  DynSet : BOOLEAN;'#10,
    '  CA : ARRAY [0..MAXCA - 1] OF ADDRESS;    (* adresses des arguments *)'#10'  CFree : ARRAY [0..MAXCA - 1] OF INTEGER; (* longueur a liberer (copie) ou 0 *)'#10'  CTop : INTEGER;'#10'  FrB : ARRAY [0..MAXFR - 1] OF INTEGER;'#10'  FrN : INTEGER;'#10,
    '  RetA : ADDRESS; RetL, RetD, RetCap : INTEGER; RetSet : BOOLEAN;'#10#10#10'(* ---------------- utilitaires ---------------- *)'#10#10'PROCEDURE GB(a : ADDRESS) : INTEGER;'#10'BEGIN'#10'  RETURN INTEGER(PeekB(a))'#10'END GB;'#10#10,
    'PROCEDURE PB(a : ADDRESS; v : INTEGER);'#10'BEGIN'#10'  PokeB(a, CARDINAL(v))'#10'END PB;'#10#10'PROCEDURE Fill(a : ADDRESS; c, n : INTEGER);'#10'BEGIN'#10'  IF n > 0 THEN MemSet(a, CARDINAL(c), CARDINAL(n)) END'#10'END Fill;'#10#10,
    'PROCEDURE Copy(dst, src : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF n > 0 THEN MemMove(dst, src, CARDINAL(n)) END'#10'END Copy;'#10#10'PROCEDURE Cat(d : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN d MOD 32'#10'END Cat;'#10#10'PROCEDURE Digits(d : INTEGER) : INTEGER;'#10,
    'BEGIN'#10'  RETURN (d DIV 32) MOD 64'#10'END Digits;'#10#10'PROCEDURE Scale(d : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN (d DIV 2048) MOD 256 - 128'#10'END Scale;'#10#10'PROCEDURE PicNo(d : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN (d DIV 32) MOD 16384'#10'END PicNo;'#10#10,
    'PROCEDURE Has(d, f : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN (d DIV f) MOD 2 = 1'#10'END Has;'#10#10'PROCEDURE IsNumCat(c : INTEGER) : BOOLEAN;'#10'BEGIN'#10,
    '  RETURN (c = CAT_9) OR (c = CAT_P) OR (c = CAT_B) OR (c = CAT_N) OR (c = CAT_F1) OR (c = CAT_F2) OR (c = CAT_IDX) OR (c = CAT_PTR)'#10'END IsNumCat;'#10#10'PROCEDURE SAppend(VAR s : ARRAY OF CHAR; VAR n : INTEGER; t : ARRAY OF CHAR);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= INTEGER(HIGH(t))) AND (t[i] # 0C) DO'#10'    IF n < INTEGER(HIGH(s)) THEN s[n] := t[i]; INC(n) END;'#10'    INC(i)'#10'  END;'#10'  s[n] := 0C'#10'END SAppend;'#10#10,
    'PROCEDURE SAppendMem(VAR s : ARRAY OF CHAR; VAR n : INTEGER; a : ADDRESS; l : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO'#10'    IF n < INTEGER(HIGH(s)) THEN s[n] := CHR(GB(a + i)); INC(n) END'#10'  END;'#10'  s[n] := 0C'#10,
    'END SAppendMem;'#10#10'PROCEDURE SAppendInt(VAR s : ARRAY OF CHAR; VAR n : INTEGER; v : INTEGER);'#10'VAR t : ARRAY [0..15] OF CHAR; k : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  neg := v < 0;'#10'  IF neg THEN v := -v END;'#10'  k := 0;'#10,
    '  REPEAT t[k] := CHR(48 + v MOD 10); v := v DIV 10; INC(k) UNTIL v = 0;'#10'  IF neg THEN t[k] := ''-''; INC(k) END;'#10'  WHILE k > 0 DO DEC(k); IF n < INTEGER(HIGH(s)) THEN s[n] := t[k]; INC(n) END END;'#10'  s[n] := 0C'#10'END SAppendInt;'#10#10,
    'PROCEDURE Fail(VAR s : ARRAY OF CHAR);'#10'BEGIN'#10'  Error(s)'#10'END Fail;'#10#10'PROCEDURE Fail1(m : ARRAY OF CHAR; a : ADDRESS; l : INTEGER);'#10'VAR s : Str; n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  SAppend(s, n, m);'#10'  SAppendMem(s, n, a, l);'#10'  Error(s)'#10,
    'END Fail1;'#10#10'PROCEDURE CbAlloc(n : INTEGER) : ADDRESS;'#10'VAR a : ADDRESS;'#10'BEGIN'#10'  IF n < 1 THEN n := 1 END;'#10'  Allocate(a, CARDINAL(n));'#10'  IF a = NIL THEN Error("m'#130'moire insuffisante") END;'#10'  Fill(a, 0, n);'#10'  RETURN a'#10'END CbAlloc;'#10#10,
    'PROCEDURE CbFree(a : ADDRESS; n : INTEGER);'#10'BEGIN'#10'  IF n < 1 THEN n := 1 END;'#10'  IF a # NIL THEN Deallocate(a, CARDINAL(n)) END'#10'END CbFree;'#10#10'PROCEDURE HexV(c : CHAR) : INTEGER;'#10'BEGIN'#10,
    '  IF (c >= ''0'') AND (c <= ''9'') THEN RETURN ORD(c) - 48 END;'#10'  IF (c >= ''A'') AND (c <= ''F'') THEN RETURN ORD(c) - 55 END;'#10'  RETURN 0'#10'END HexV;'#10#10'PROCEDURE CbPoolX(a : ADDRESS; s : ARRAY OF CHAR);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i + 1 <= INTEGER(HIGH(s))) AND (s[i] # 0C) DO'#10'    PB(a, HexV(s[i]) * 16 + HexV(s[i + 1]));'#10'    a := a + 1;'#10'    INC(i, 2)'#10'  END'#10'END CbPoolX;'#10#10'PROCEDURE CbPic(n : INTEGER; a : ADDRESS; l, intd, fracd, flags : INTEGER);'#10,
    'BEGIN'#10'  IF (n > 0) AND (n <= MAXPIC) THEN'#10'    PicA[n] := a; PicL[n] := l; PicI[n] := intd; PicF[n] := fracd; PicFl[n] := flags;'#10'    IF flags MOD 2 = 1 THEN DecComma := TRUE END;'#10'    CurChar := CHR((flags DIV 256) MOD 256)'#10'  END'#10,
    'END CbPic;'#10#10'(* ---------------- nombres decimaux ---------------- *)'#10#10'PROCEDURE DZero(VAR x : Dec);'#10'BEGIN'#10'  x.neg := FALSE; x.sc := 0; x.n := 0'#10'END DZero;'#10#10'PROCEDURE DNorm(VAR x : Dec);'#10'BEGIN'#10,
    '  WHILE (x.n > 0) AND (x.d[x.n - 1] = 0) DO DEC(x.n) END;'#10'  IF x.n = 0 THEN x.neg := FALSE END'#10'END DNorm;'#10#10'PROCEDURE DDig(VAR x : Dec; i : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (i < 0) OR (i >= x.n) THEN RETURN 0 END;'#10'  RETURN x.d[i]'#10,
    'END DDig;'#10#10'PROCEDURE DIsZero(VAR x : Dec) : BOOLEAN;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO x.n - 1 DO IF x.d[i] # 0 THEN RETURN FALSE END END;'#10'  RETURN TRUE'#10'END DIsZero;'#10#10'PROCEDURE DFromInt(VAR x : Dec; v : INTEGER);'#10,
    'VAR c : CARDINAL;'#10'BEGIN'#10'  DZero(x);'#10'  IF v < 0 THEN x.neg := TRUE; c := CARDINAL(-(v + 1)) + 1 ELSE c := CARDINAL(v) END;'#10'  WHILE c > 0 DO x.d[x.n] := INTEGER(c MOD 10); c := c DIV 10; INC(x.n) END'#10'END DFromInt;'#10#10,
    '(* decalage : multiplie par 10^k (k > 0) en gardant la valeur (augmente l''echelle) *)'#10'PROCEDURE DUpScale(VAR x : Dec; k : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF k <= 0 THEN RETURN END;'#10'  IF x.n + k > ND THEN k := ND - x.n END;'#10,
    '  IF k <= 0 THEN RETURN END;'#10'  FOR i := x.n - 1 TO 0 BY -1 DO x.d[i + k] := x.d[i] END;'#10'  FOR i := 0 TO k - 1 DO x.d[i] := 0 END;'#10'  IF x.n > 0 THEN INC(x.n, k) END;'#10'  INC(x.sc, k)'#10'END DUpScale;'#10#10,
    '(* supprime k chiffres de poids faible (troncature) *)'#10'PROCEDURE DDrop(VAR x : Dec; k : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF k <= 0 THEN RETURN END;'#10'  IF k >= x.n THEN x.n := 0'#10'  ELSE'#10,
    '    FOR i := 0 TO x.n - k - 1 DO x.d[i] := x.d[i + k] END;'#10'    DEC(x.n, k)'#10'  END;'#10'  DEC(x.sc, k);'#10'  DNorm(x)'#10'END DDrop;'#10#10'(* limite la taille : decimales en trop, puis chiffres de tete *)'#10'PROCEDURE DFit(VAR x : Dec);'#10'BEGIN'#10,
    '  DNorm(x);'#10'  IF x.sc > MAXSC THEN DDrop(x, x.sc - MAXSC) END;'#10'  WHILE (x.n > ND) AND (x.sc > 0) DO DDrop(x, 1) END;'#10'  IF x.n > ND THEN x.n := ND; SzFlag := TRUE END;'#10'  (* echelle negative : ramenee a 0 *)'#10'  IF x.sc < 0 THEN'#10,
    '    IF x.n > 0 THEN DUpScale(x, -x.sc) END;'#10'    x.sc := 0'#10'  END'#10'END DFit;'#10#10'PROCEDURE DCmpAbs(VAR a, b : Dec) : INTEGER;'#10'VAR s, i, da, db, ia, ib, hi : INTEGER;'#10'BEGIN'#10'  IF a.sc > b.sc THEN s := a.sc ELSE s := b.sc END;'#10,
    '  ia := a.n + (s - a.sc); ib := b.n + (s - b.sc);'#10'  IF ia > ib THEN hi := ia ELSE hi := ib END;'#10'  FOR i := hi - 1 TO 0 BY -1 DO'#10'    da := DDig(a, i - (s - a.sc)); db := DDig(b, i - (s - b.sc));'#10,
    '    IF da # db THEN IF da > db THEN RETURN 1 ELSE RETURN -1 END END'#10'  END;'#10'  RETURN 0'#10'END DCmpAbs;'#10#10'PROCEDURE DCmp(VAR a, b : Dec) : INTEGER;'#10'VAR za, zb : BOOLEAN; c : INTEGER;'#10'BEGIN'#10'  za := DIsZero(a); zb := DIsZero(b);'#10,
    '  IF za AND zb THEN RETURN 0 END;'#10'  IF (a.neg AND NOT za) AND NOT (b.neg AND NOT zb) THEN RETURN -1 END;'#10'  IF NOT (a.neg AND NOT za) AND (b.neg AND NOT zb) THEN RETURN 1 END;'#10'  c := DCmpAbs(a, b);'#10,
    '  IF a.neg AND NOT za THEN RETURN -c END;'#10'  RETURN c'#10'END DCmp;'#10#10'(* r := |a| + |b| ou |a| - |b| (|a| >= |b|) a la meme echelle *)'#10'PROCEDURE DAddAbs(VAR a, b, r : Dec; sub : BOOLEAN);'#10,
    'VAR s, i, n, v, c, oa, ob : INTEGER; t : ARRAY [0..ND + ND] OF INTEGER;'#10'BEGIN'#10'  IF a.sc > b.sc THEN s := a.sc ELSE s := b.sc END;'#10'  oa := s - a.sc; ob := s - b.sc;'#10'  n := a.n + oa;'#10'  IF b.n + ob > n THEN n := b.n + ob END;'#10,
    '  c := 0;'#10'  FOR i := 0 TO n - 1 DO'#10'    IF sub THEN'#10'      v := DDig(a, i - oa) - DDig(b, i - ob) - c;'#10'      IF v < 0 THEN v := v + 10; c := 1 ELSE c := 0 END'#10'    ELSE'#10'      v := DDig(a, i - oa) + DDig(b, i - ob) + c;'#10,
    '      IF v >= 10 THEN v := v - 10; c := 1 ELSE c := 0 END'#10'    END;'#10'    t[i] := v'#10'  END;'#10'  IF (c > 0) AND NOT sub THEN t[n] := c; INC(n) END;'#10'  (* trop de chiffres : on retire des decimales *)'#10'  i := 0;'#10,
    '  WHILE (n - i > ND) AND (s > 0) DO INC(i); DEC(s) END;'#10'  r.sc := s; r.n := 0;'#10'  WHILE (i < n) AND (r.n < ND) DO r.d[r.n] := t[i]; INC(r.n); INC(i) END;'#10'  IF i < n THEN SzFlag := TRUE END;'#10'  DNorm(r)'#10'END DAddAbs;'#10#10,
    'PROCEDURE DAdd(VAR a, b, r : Dec; negb : BOOLEAN);'#10'VAR bn : BOOLEAN; t : Dec;'#10'BEGIN'#10'  bn := b.neg # negb;'#10'  IF a.neg = bn THEN'#10'    DAddAbs(a, b, t, FALSE); t.neg := a.neg'#10'  ELSIF DCmpAbs(a, b) >= 0 THEN'#10,
    '    DAddAbs(a, b, t, TRUE); t.neg := a.neg'#10'  ELSE'#10'    DAddAbs(b, a, t, TRUE); t.neg := bn'#10'  END;'#10'  DNorm(t);'#10'  r := t'#10'END DAdd;'#10#10'PROCEDURE DMul(VAR a, b, r : Dec);'#10,
    'VAR t : ARRAY [0..ND + ND + 1] OF INTEGER; i, j, n, c, v, s : INTEGER; x : Dec;'#10'BEGIN'#10'  n := a.n + b.n;'#10'  FOR i := 0 TO n DO t[i] := 0 END;'#10'  FOR i := 0 TO a.n - 1 DO'#10'    IF a.d[i] # 0 THEN'#10,
    '      FOR j := 0 TO b.n - 1 DO t[i + j] := t[i + j] + a.d[i] * b.d[j] END'#10'    END'#10'  END;'#10'  c := 0;'#10'  FOR i := 0 TO n DO v := t[i] + c; t[i] := v MOD 10; c := v DIV 10 END;'#10'  s := a.sc + b.sc;'#10'  i := 0;'#10,
    '  WHILE (n - i > ND) AND (s > 0) DO INC(i); DEC(s) END;'#10'  WHILE (s > MAXSC) AND (i < n) DO INC(i); DEC(s) END;'#10'  x.sc := s; x.n := 0; x.neg := a.neg # b.neg;'#10,
    '  WHILE (i < n) AND (x.n < ND) DO x.d[x.n] := t[i]; INC(x.n); INC(i) END;'#10'  IF i < n THEN'#10'    WHILE (i < n) AND (t[i] = 0) DO INC(i) END;'#10'    IF i < n THEN SzFlag := TRUE END'#10'  END;'#10'  DNorm(x);'#10'  r := x'#10'END DMul;'#10#10,
    '(* division : quotient avec qs decimales (tronque) *)'#10'PROCEDURE DDivQ(VAR a, b, r : Dec; qs : INTEGER);'#10'VAR'#10'  num : ARRAY [0..ND + ND + MAXSC] OF INTEGER;'#10'  rem : ARRAY [0..ND + 1] OF INTEGER;'#10,
    '  q : ARRAY [0..ND + ND + MAXSC] OF INTEGER;'#10'  nn, sh, i, j, k, rn, bn, c, v : INTEGER; ge : BOOLEAN; x : Dec;'#10'BEGIN'#10'  IF DIsZero(b) THEN SzFlag := TRUE; DZero(r); RETURN END;'#10,
    '  (* quotient entier de a * 10^sh par b, avec sh = qs + b.sc - a.sc *)'#10'  sh := qs + b.sc - a.sc;'#10'  WHILE sh < 0 DO INC(qs); INC(sh) END;'#10,
    '  IF a.n + sh > ND + ND + MAXSC THEN sh := ND + ND + MAXSC - a.n; qs := sh - b.sc + a.sc END;'#10'  nn := a.n + sh;'#10'  FOR i := 0 TO nn - 1 DO'#10'    IF i < sh THEN num[i] := 0 ELSE num[i] := a.d[i - sh] END'#10'  END;'#10'  bn := b.n;'#10,
    '  rn := 0;'#10'  FOR i := 0 TO bn DO rem[i] := 0 END;'#10'  FOR i := nn - 1 TO 0 BY -1 DO'#10'    (* rem := rem * 10 + num[i] *)'#10'    FOR j := rn TO 1 BY -1 DO rem[j] := rem[j - 1] END;'#10'    rem[0] := num[i];'#10,
    '    IF (rn > 0) OR (num[i] # 0) THEN INC(rn) END;'#10'    WHILE (rn > 0) AND (rem[rn - 1] = 0) DO DEC(rn) END;'#10'    k := 0;'#10'    LOOP'#10'      (* rem >= b ? *)'#10'      IF rn > bn THEN ge := TRUE'#10'      ELSIF rn < bn THEN ge := FALSE'#10,
    '      ELSE'#10'        ge := TRUE;'#10'        FOR j := rn - 1 TO 0 BY -1 DO'#10'          IF rem[j] # b.d[j] THEN ge := rem[j] > b.d[j]; j := 0 END'#10'        END'#10'      END;'#10'      IF NOT ge THEN EXIT END;'#10'      c := 0;'#10,
    '      FOR j := 0 TO rn - 1 DO'#10'        v := rem[j] - DDig(b, j) - c;'#10'        IF v < 0 THEN v := v + 10; c := 1 ELSE c := 0 END;'#10'        rem[j] := v'#10'      END;'#10'      WHILE (rn > 0) AND (rem[rn - 1] = 0) DO DEC(rn) END;'#10'      INC(k)'#10,
    '    END;'#10'    q[i] := k'#10'  END;'#10'  (* le quotient a nn chiffres, echelle qs *)'#10'  i := 0;'#10'  WHILE (nn - i > ND) AND (qs > 0) DO INC(i); DEC(qs) END;'#10'  x.sc := qs; x.n := 0; x.neg := a.neg # b.neg;'#10,
    '  WHILE (i < nn) AND (x.n < ND) DO x.d[x.n] := q[i]; INC(x.n); INC(i) END;'#10'  DNorm(x);'#10'  r := x'#10'END DDivQ;'#10#10'PROCEDURE DDiv(VAR a, b, r : Dec);'#10'BEGIN'#10'  DDivQ(a, b, r, 24)'#10'END DDiv;'#10#10'(* arrondi ou troncature a sc decimales *)'#10,
    'PROCEDURE DRound(VAR x : Dec; sc, mode : INTEGER);'#10'VAR k, i, first : INTEGER; rest, half, up : BOOLEAN; one : Dec;'#10'BEGIN'#10'  IF sc >= x.sc THEN DUpScale(x, sc - x.sc); RETURN END;'#10'  k := x.sc - sc;'#10'  first := DDig(x, k - 1);'#10,
    '  rest := FALSE;'#10'  FOR i := 0 TO k - 2 DO IF DDig(x, i) # 0 THEN rest := TRUE END END;'#10'  up := FALSE;'#10'  CASE mode OF'#10'    1 : up := first >= 5'#10'  | 2 : IF first > 5 THEN up := TRUE ELSIF first = 5 THEN'#10,
    '          IF rest THEN up := TRUE ELSE up := ODD(DDig(x, k)) END'#10'        END'#10'  | 3 : up := (first > 5) OR ((first = 5) AND rest)'#10'  | 4 : up := (first > 0) OR rest'#10'  | 5 : up := ((first > 0) OR rest) AND NOT x.neg'#10,
    '  | 6 : up := ((first > 0) OR rest) AND x.neg'#10'  ELSE'#10'    up := FALSE'#10'  END;'#10'  DDrop(x, k);'#10'  x.sc := sc;'#10'  IF up THEN'#10'    DFromInt(one, 1); one.sc := sc;'#10'    DUpScale(one, 0);'#10'    one.neg := x.neg;'#10'    DAdd(x, one, x, FALSE)'#10,
    '  END'#10'END DRound;'#10#10'PROCEDURE DTrunc(VAR x : Dec);'#10'BEGIN'#10'  IF x.sc > 0 THEN DDrop(x, x.sc) END;'#10'  x.sc := 0;'#10'  DFit(x)'#10'END DTrunc;'#10#10'(* plus grand entier <= x *)'#10'PROCEDURE DFloor(VAR x : Dec);'#10'VAR frac : BOOLEAN;'#10'BEGIN'#10,
    '  IF x.sc > 0 THEN'#10'    frac := DIsZero(x) = FALSE;'#10'    DRound(x, 0, 6)'#10'  END;'#10'  x.sc := 0'#10'END DFloor;'#10#10'PROCEDURE DToInt(VAR x : Dec) : INTEGER;'#10'VAR i, v : INTEGER;'#10'BEGIN'#10'  v := 0;'#10'  FOR i := x.n - 1 TO x.sc BY -1 DO'#10,
    '    IF v < 200000000 THEN v := v * 10 + DDig(x, i) END'#10'  END;'#10'  IF x.neg THEN v := -v END;'#10'  RETURN v'#10'END DToInt;'#10#10'(* texte decimal "-123.45" (sans zeros inutiles) *)'#10,
    'PROCEDURE DFromText(VAR x : Dec; a : ADDRESS; l : INTEGER; dc : BOOLEAN);'#10'VAR i, c, e : INTEGER; point, eneg, inexp : BOOLEAN;'#10'BEGIN'#10'  DZero(x);'#10'  point := FALSE; e := 0; eneg := FALSE; inexp := FALSE;'#10'  FOR i := 0 TO l - 1 DO'#10,
    '    c := GB(a + i);'#10'    IF inexp THEN'#10'      IF (c >= 48) AND (c <= 57) THEN e := e * 10 + c - 48 ELSIF c = 45 THEN eneg := TRUE END'#10'    ELSIF (c >= 48) AND (c <= 57) THEN'#10'      IF x.n < ND THEN'#10'        DUpScale(x, 0);'#10,
    '        (* insertion en poids faible *)'#10'        IF (x.n = 0) AND (c = 48) AND NOT point THEN'#10'        ELSE'#10'          FOR c := x.n TO 1 BY -1 DO x.d[c] := x.d[c - 1] END;'#10'          x.d[0] := GB(a + i) - 48;'#10'          INC(x.n)'#10,
    '        END;'#10'        IF point THEN INC(x.sc) END'#10'      END'#10'    ELSIF ((c = 46) AND NOT dc) OR ((c = 44) AND dc) THEN point := TRUE'#10'    ELSIF c = 45 THEN x.neg := TRUE'#10'    ELSIF (c = 69) OR (c = 101) THEN inexp := TRUE'#10'    END'#10,
    '  END;'#10'  IF eneg THEN e := -e END;'#10'  IF e > 0 THEN'#10'    IF e >= x.sc THEN DUpScale(x, 0); x.sc := x.sc - e'#10'    ELSE x.sc := x.sc - e END'#10'  ELSIF e < 0 THEN x.sc := x.sc - e'#10'  END;'#10'  DFit(x)'#10'END DFromText;'#10#10,
    'PROCEDURE DFromStr(VAR x : Dec; s : ARRAY OF CHAR);'#10'VAR n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  WHILE (n <= INTEGER(HIGH(s))) AND (s[n] # 0C) DO INC(n) END;'#10'  DFromText(x, ADR(s), n, FALSE)'#10'END DFromStr;'#10#10,
    'PROCEDURE DToReal(VAR x : Dec) : LONGREAL;'#10'VAR r, p : LONGREAL; i : INTEGER;'#10'BEGIN'#10'  r := 0.0;'#10'  FOR i := x.n - 1 TO 0 BY -1 DO r := r * 10.0 + LFLOAT(x.d[i]) END;'#10'  p := 1.0;'#10'  FOR i := 1 TO x.sc DO p := p * 10.0 END;'#10,
    '  r := r / p;'#10'  IF x.neg THEN r := -r END;'#10'  RETURN r'#10'END DToReal;'#10#10'PROCEDURE DFromReal(VAR x : Dec; r : LONGREAL);'#10'VAR neg : BOOLEAN; e, i, dg : INTEGER; t : Dec;'#10'BEGIN'#10'  DZero(x);'#10'  IF r # r THEN RETURN END;'#10'  neg := r < 0.0;'#10,
    '  IF neg THEN r := -r END;'#10'  IF r < 1.0E-30 THEN RETURN END;'#10'  IF r > 1.0E36 THEN SzFlag := TRUE; RETURN END;'#10'  (* normalise dans [1E16, 1E17) *)'#10'  e := 0;'#10'  WHILE r >= 1.0E17 DO r := r / 10.0; INC(e) END;'#10,
    '  WHILE r < 1.0E16 DO r := r * 10.0; DEC(e) END;'#10'  r := FFloor(r + 0.5);'#10'  (* 17 chiffres significatifs *)'#10'  x.n := 0;'#10'  FOR i := 1 TO 17 DO'#10'    dg := TRUNC(r - FFloor(r / 10.0) * 10.0 + 0.5) MOD 10;'#10'    x.d[x.n] := dg; INC(x.n);'#10,
    '    r := FFloor(r / 10.0)'#10'  END;'#10'  x.sc := -e;'#10'  x.neg := neg;'#10'  DNorm(x);'#10'  DFit(x);'#10'  (* supprime le bruit au-dela de 15 chiffres significatifs : arrondi *)'#10'  IF (x.n > 15) AND (x.sc > 0) THEN'#10'    i := x.n - 15;'#10,
    '    IF i > x.sc THEN i := x.sc END;'#10'    DRound(x, x.sc - i, 1)'#10'  END;'#10'  WHILE (x.sc > 0) AND (x.n > 0) AND (x.d[0] = 0) DO DDrop(x, 1) END'#10'END DFromReal;'#10#10#10'(* ---------------- pile ---------------- *)'#10#10,
    'PROCEDURE Push(VAR x : Dec);'#10'BEGIN'#10'  IF Sp >= STK THEN Error("pile de calcul pleine (expression trop complexe)") END;'#10'  Stk[Sp] := x;'#10'  INC(Sp)'#10'END Push;'#10#10'PROCEDURE Pop(VAR x : Dec);'#10'BEGIN'#10'  IF Sp <= 0 THEN DZero(x); RETURN END;'#10,
    '  DEC(Sp);'#10'  x := Stk[Sp]'#10'END Pop;'#10#10'PROCEDURE CbPushI(v : INTEGER);'#10'VAR x : Dec;'#10'BEGIN'#10'  DFromInt(x, v);'#10'  Push(x)'#10'END CbPushI;'#10#10'PROCEDURE CbPushA(a : ADDRESS);'#10'BEGIN'#10'  CbPushI(CAST(INTEGER, a))'#10'END CbPushA;'#10#10'PROCEDURE CbAdd;'#10,
    'VAR a, b : Dec;'#10'BEGIN'#10'  Pop(b); Pop(a); DAdd(a, b, a, FALSE); Push(a)'#10'END CbAdd;'#10#10'PROCEDURE CbSub;'#10'VAR a, b : Dec;'#10'BEGIN'#10'  Pop(b); Pop(a); DAdd(a, b, a, TRUE); Push(a)'#10'END CbSub;'#10#10'PROCEDURE CbSubR;'#10'VAR a, b : Dec;'#10'BEGIN'#10,
    '  Pop(b); Pop(a); DAdd(b, a, a, TRUE); Push(a)'#10'END CbSubR;'#10#10'PROCEDURE CbMul;'#10'VAR a, b : Dec;'#10'BEGIN'#10'  Pop(b); Pop(a); DMul(a, b, a); Push(a)'#10'END CbMul;'#10#10'PROCEDURE CbDiv;'#10'VAR a, b : Dec;'#10'BEGIN'#10,
    '  Pop(b); Pop(a); DDiv(a, b, a); Push(a)'#10'END CbDiv;'#10#10'PROCEDURE CbDivR;'#10'VAR a, b : Dec;'#10'BEGIN'#10'  Pop(b); Pop(a); DDiv(b, a, a); Push(a)'#10'END CbDivR;'#10#10'PROCEDURE DPowInt(VAR a : Dec; e : INTEGER; VAR r : Dec);'#10,
    'VAR x, p : Dec; neg : BOOLEAN; one : Dec;'#10'BEGIN'#10'  neg := e < 0;'#10'  IF neg THEN e := -e END;'#10'  DFromInt(p, 1);'#10'  x := a;'#10'  WHILE e > 0 DO'#10'    IF ODD(e) THEN DMul(p, x, p) END;'#10'    e := e DIV 2;'#10'    IF e > 0 THEN DMul(x, x, x) END'#10,
    '  END;'#10'  IF neg THEN DFromInt(one, 1); DDiv(one, p, p) END;'#10'  r := p'#10'END DPowInt;'#10#10'PROCEDURE CbPow;'#10'VAR a, b, r : Dec; e : INTEGER; f : LONGREAL;'#10'BEGIN'#10'  Pop(b); Pop(a);'#10,
    '  IF (b.sc = 0) OR (DCmpAbs(b, b) = 0) AND (b.n <= b.sc) THEN END;'#10'  r := b; DTrunc(r);'#10'  IF (DCmp(r, b) = 0) AND (b.n - b.sc <= 6) THEN'#10'    e := DToInt(b);'#10'    IF DIsZero(a) AND (e < 0) THEN SzFlag := TRUE; DZero(r)'#10,
    '    ELSE DPowInt(a, e, r) END'#10'  ELSE'#10'    IF a.neg THEN SzFlag := TRUE; DZero(r)'#10'    ELSIF DIsZero(a) THEN DZero(r)'#10'    ELSE'#10'      f := FExp(DToReal(b) * FLn(DToReal(a)));'#10'      DFromReal(r, f)'#10'    END'#10'  END;'#10'  Push(r)'#10'END CbPow;'#10#10,
    'PROCEDURE CbNeg;'#10'VAR a : Dec;'#10'BEGIN'#10'  Pop(a); IF NOT DIsZero(a) THEN a.neg := NOT a.neg END; Push(a)'#10'END CbNeg;'#10#10'PROCEDURE CbDup;'#10'VAR a : Dec;'#10'BEGIN'#10'  Pop(a); Push(a); Push(a)'#10'END CbDup;'#10#10'PROCEDURE CbPopInt() : INTEGER;'#10,
    'VAR a : Dec;'#10'BEGIN'#10'  Pop(a); RETURN DToInt(a)'#10'END CbPopInt;'#10#10'PROCEDURE CbSzClr;'#10'BEGIN'#10'  SzFlag := FALSE'#10'END CbSzClr;'#10#10'PROCEDURE CbSzErr() : BOOLEAN;'#10'BEGIN'#10'  RETURN SzFlag'#10'END CbSzErr;'#10#10'PROCEDURE CbCmpTop() : INTEGER;'#10,
    'VAR a, b : Dec;'#10'BEGIN'#10'  Pop(b); Pop(a); RETURN DCmp(a, b)'#10'END CbCmpTop;'#10#10'PROCEDURE CbSgn() : INTEGER;'#10'VAR a, z : Dec;'#10'BEGIN'#10'  Pop(a); DZero(z); RETURN DCmp(a, z)'#10'END CbSgn;'#10#10'PROCEDURE CbSave(n : INTEGER);'#10'BEGIN'#10,
    '  IF (n >= 0) AND (n < SLOTS) THEN Pop(Slot[n]) END'#10'END CbSave;'#10#10'PROCEDURE CbLoad(n : INTEGER);'#10'BEGIN'#10'  IF (n >= 0) AND (n < SLOTS) THEN Push(Slot[n]) END'#10'END CbLoad;'#10#10,
    '(* ---------------- lecture et ecriture des articles numeriques ---------------- *)'#10#10'PROCEDURE DigOf(b : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (b >= 48) AND (b <= 57) THEN RETURN b - 48 END;'#10,
    '  IF (b >= 112) AND (b <= 121) THEN RETURN b - 112 END;   (* p..y : negatif *)'#10'  IF (b >= 65) AND (b <= 73) THEN RETURN b - 64 END;      (* A..I : positif *)'#10,
    '  IF (b >= 74) AND (b <= 82) THEN RETURN b - 73 END;      (* J..R : negatif *)'#10'  IF (b = 123) OR (b = 125) THEN RETURN 0 END;'#10'  RETURN (b MOD 16) MOD 10'#10'END DigOf;'#10#10'PROCEDURE IsNegPunch(b : INTEGER) : BOOLEAN;'#10'BEGIN'#10,
    '  RETURN ((b >= 112) AND (b <= 121)) OR ((b >= 74) AND (b <= 82)) OR (b = 125)'#10'END IsNegPunch;'#10#10'(* x := entier binaire (octets lus par rd), echelle sc *)'#10,
    'PROCEDURE BinGet(a : ADDRESS; l : INTEGER; big, signed : BOOLEAN; VAR x : Dec);'#10'VAR b : ARRAY [0..7] OF INTEGER; i, c, limb : INTEGER; neg : BOOLEAN; t, m : Dec;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO'#10,
    '    IF big THEN b[l - 1 - i] := GB(a + i) ELSE b[i] := GB(a + i) END'#10'  END;'#10'  (* b[0] : octet de poids faible *)'#10'  neg := signed AND (b[l - 1] >= 128);'#10'  IF neg THEN'#10'    c := 1;'#10'    FOR i := 0 TO l - 1 DO'#10,
    '      b[i] := (255 - b[i]) + c;'#10'      IF b[i] > 255 THEN b[i] := b[i] - 256; c := 1 ELSE c := 0 END'#10'    END'#10'  END;'#10'  DZero(x);'#10'  DFromInt(m, 65536);'#10'  i := l - 1;'#10'  WHILE i >= 0 DO'#10,
    '    IF i >= 1 THEN limb := b[i] * 256 + b[i - 1]; DEC(i, 2)'#10'    ELSE limb := b[i]; DEC(i) END;'#10'    IF (i = l - 3) AND ODD(l) THEN END;'#10'    DMul(x, m, x);'#10'    IF (i + 1 = -1) THEN END;'#10'    DFromInt(t, limb);'#10,
    '    DAdd(x, t, x, FALSE)'#10'  END;'#10'  x.neg := neg AND NOT DIsZero(x)'#10'END BinGet;'#10#10'(* correction : un nombre impair d''octets (1) est lu en une seule fois *)'#10,
    'PROCEDURE BinGetX(a : ADDRESS; l : INTEGER; big, signed : BOOLEAN; VAR x : Dec);'#10'VAR v : INTEGER; c : CARDINAL;'#10'BEGIN'#10'  IF l = 1 THEN'#10'    v := GB(a);'#10'    IF signed AND (v >= 128) THEN v := v - 256 END;'#10'    DFromInt(x, v)'#10,
    '  ELSIF l = 2 THEN'#10'    IF big THEN v := GB(a) * 256 + GB(a + 1) ELSE v := GB(a + 1) * 256 + GB(a) END;'#10'    IF signed AND (v >= 32768) THEN v := v - 65536 END;'#10'    DFromInt(x, v)'#10'  ELSIF (l = 4) AND signed THEN'#10,
    '    IF big THEN v := ((GB(a) * 256 + GB(a + 1)) * 256 + GB(a + 2)) * 256 + GB(a + 3)'#10'    ELSE v := Peek(a) END;'#10'    DFromInt(x, v)'#10'  ELSE'#10'    BinGet(a, l, big, signed, x)'#10'  END'#10'END BinGetX;'#10#10,
    'PROCEDURE GetItem(a : ADDRESS; l, d : INTEGER; VAR x : Dec);'#10'VAR c, i, s, e, b, p : INTEGER; neg : BOOLEAN; rr : REAL; lr : LONGREAL;'#10'BEGIN'#10'  c := Cat(d);'#10'  DZero(x);'#10'  CASE c OF'#10'    CAT_9 :'#10,
    '      s := 0; e := l - 1; neg := FALSE;'#10'      IF Has(d, DF_SEP) THEN'#10'        IF Has(d, DF_LEAD) THEN neg := GB(a) = 45; s := 1 ELSE neg := GB(a + l - 1) = 45; e := l - 2 END'#10'      ELSIF Has(d, DF_SIGNED) THEN'#10,
    '        IF Has(d, DF_LEAD) THEN neg := IsNegPunch(GB(a)) ELSE neg := IsNegPunch(GB(a + l - 1)) END'#10'      END;'#10'      FOR i := s TO e DO'#10'        b := DigOf(GB(a + i));'#10'        IF (x.n > 0) OR (b # 0) THEN'#10'          IF x.n < ND THEN'#10,
    '            FOR p := x.n TO 1 BY -1 DO x.d[p] := x.d[p - 1] END;'#10'            x.d[0] := b; INC(x.n)'#10'          END'#10'        ELSIF FALSE THEN'#10'        END;'#10'        IF (x.n = 0) AND (b = 0) THEN END'#10'      END;'#10,
    '      (* les zeros de tete ne comptent pas ; reconstitue l''echelle *)'#10'      x.sc := Scale(d);'#10'      x.neg := neg'#10'  | CAT_P :'#10'      FOR i := 0 TO 2 * l - 2 DO'#10,
    '        IF ODD(i) THEN b := GB(a + i DIV 2) MOD 16 ELSE b := GB(a + i DIV 2) DIV 16 END;'#10'        IF b > 9 THEN b := 0 END;'#10'        IF (x.n > 0) OR (b # 0) THEN'#10'          FOR p := x.n TO 1 BY -1 DO x.d[p] := x.d[p - 1] END;'#10,
    '          x.d[0] := b; INC(x.n)'#10'        END'#10'      END;'#10'      b := GB(a + l - 1) MOD 16;'#10'      x.neg := (b = 13) OR (b = 11);'#10'      x.sc := Scale(d)'#10'  | CAT_B, CAT_N :'#10'      BinGetX(a, l, c = CAT_B, Has(d, DF_SIGNED), x);'#10,
    '      x.sc := Scale(d)'#10'  | CAT_IDX : DFromInt(x, Peek(a))'#10'  | CAT_PTR : DFromInt(x, Peek(a))'#10'  | CAT_F1 : Copy(ADR(rr), a, 4); DFromReal(x, LONG(rr))'#10'  | CAT_F2 : Copy(ADR(lr), a, 8); DFromReal(x, lr)'#10'  | CAT_NE :'#10,
    '      neg := FALSE;'#10'      FOR i := 0 TO l - 1 DO'#10'        b := GB(a + i);'#10'        IF (b >= 48) AND (b <= 57) THEN'#10'          IF (x.n > 0) OR (b # 48) THEN'#10'            FOR p := x.n TO 1 BY -1 DO x.d[p] := x.d[p - 1] END;'#10,
    '            x.d[0] := b - 48; INC(x.n)'#10'          END'#10'        ELSIF (b = 45) OR (b = 67) OR (b = 68) THEN neg := TRUE'#10'        END'#10'      END;'#10'      p := PicNo(d);'#10'      IF (p > 0) AND (p <= MAXPIC) THEN x.sc := PicF[p] END;'#10,
    '      x.neg := neg'#10'  | CAT_FIG, CAT_FIGZ, CAT_ALL :'#10'  ELSE'#10'    FOR i := 0 TO l - 1 DO'#10'      b := GB(a + i);'#10'      IF (b >= 48) AND (b <= 57) THEN'#10'        IF (x.n > 0) OR (b # 48) THEN'#10'          IF x.n < ND THEN'#10,
    '            FOR p := x.n TO 1 BY -1 DO x.d[p] := x.d[p - 1] END;'#10'            x.d[0] := b - 48; INC(x.n)'#10'          END'#10'        END'#10'      END'#10'    END'#10'  END;'#10'  DNorm(x);'#10'  IF x.sc < 0 THEN DUpScale(x, 0); DFit(x) END'#10'END GetItem;'#10#10,
    '(* chiffres de l''entier |x| * 10^sc (sc : echelle voulue), poids faible d''abord *)'#10'PROCEDURE IntDigits(VAR x : Dec; sc : INTEGER; VAR dg : ARRAY OF INTEGER; VAR n : INTEGER);'#10'VAR i, k : INTEGER;'#10'BEGIN'#10,
    '  (* x est deja a l''echelle sc (ou plus petite) *)'#10'  k := sc - x.sc;'#10'  n := 0;'#10'  FOR i := 0 TO k - 1 DO IF n <= INTEGER(HIGH(dg)) THEN dg[n] := 0; INC(n) END END;'#10,
    '  FOR i := 0 TO x.n - 1 DO IF n <= INTEGER(HIGH(dg)) THEN dg[n] := x.d[i]; INC(n) END END;'#10'  WHILE (n > 0) AND (dg[n - 1] = 0) DO DEC(n) END'#10'END IntDigits;'#10#10,
    'PROCEDURE BinPut(a : ADDRESS; l : INTEGER; big : BOOLEAN; VAR dg : ARRAY OF INTEGER; n : INTEGER; neg : BOOLEAN);'#10'VAR b : ARRAY [0..15] OF INTEGER; i, j, c, v : INTEGER; w : ARRAY [0..ND] OF INTEGER; wn : INTEGER;'#10'BEGIN'#10,
    '  (* conversion decimal -> base 256 par divisions successives *)'#10'  FOR i := 0 TO n - 1 DO w[i] := dg[i] END;'#10'  wn := n;'#10'  FOR j := 0 TO l - 1 DO'#10'    c := 0;'#10'    FOR i := wn - 1 TO 0 BY -1 DO'#10'      v := c * 10 + w[i];'#10,
    '      w[i] := v DIV 256;'#10'      c := v MOD 256'#10'    END;'#10'    WHILE (wn > 0) AND (w[wn - 1] = 0) DO DEC(wn) END;'#10'    b[j] := c'#10'  END;'#10'  IF neg THEN'#10'    c := 1;'#10'    FOR j := 0 TO l - 1 DO'#10'      b[j] := (255 - b[j]) + c;'#10,
    '      IF b[j] > 255 THEN b[j] := b[j] - 256; c := 1 ELSE c := 0 END'#10'    END'#10'  END;'#10'  FOR j := 0 TO l - 1 DO'#10'    IF big THEN PB(a + (l - 1 - j), b[j]) ELSE PB(a + j, b[j]) END'#10'  END'#10'END BinPut;'#10#10,
    'PROCEDURE EditNum(VAR x : Dec; a : ADDRESS; l, d : INTEGER); FORWARD;'#10'PROCEDURE NumToText(VAR x : Dec; dgt, sc : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER); FORWARD;'#10,
    'PROCEDURE MoveText(sa : ADDRESS; sl : INTEGER; da : ADDRESS; dl, dd : INTEGER); FORWARD;'#10#10'(* range x dans l''article ; mode : arrondi (0-7) + 16 controle de taille. FALSE si depassement. *)'#10,
    'PROCEDURE PutItem(VAR x0 : Dec; a : ADDRESS; l, d, mode : INTEGER) : BOOLEAN;'#10'VAR'#10'  x : Dec; c, sc, dgt, i, n, p, k : INTEGER; dg : ARRAY [0..ND + MAXSC] OF INTEGER; neg, signed : BOOLEAN;'#10,
    '  rr : REAL; lr : LONGREAL; s : Str; v : INTEGER;'#10'BEGIN'#10'  x := x0;'#10'  c := Cat(d);'#10'  IF (c = CAT_F1) OR (c = CAT_F2) THEN'#10'    lr := DToReal(x);'#10,
    '    IF c = CAT_F1 THEN rr := SHORT(lr); Copy(a, ADR(rr), 4) ELSE Copy(a, ADR(lr), 8) END;'#10'    RETURN TRUE'#10'  END;'#10'  IF c = CAT_NE THEN'#10'    p := PicNo(d);'#10'    sc := 0; dgt := 18;'#10,
    '    IF (p > 0) AND (p <= MAXPIC) THEN sc := PicF[p]; dgt := PicI[p] + PicF[p] END;'#10'    DRound(x, sc, mode MOD 16);'#10'    IntDigits(x, sc, dg, n);'#10'    IF n > dgt THEN'#10'      IF mode >= 16 THEN SzFlag := TRUE; RETURN FALSE END'#10,
    '    END;'#10'    EditNum(x, a, l, d);'#10'    RETURN TRUE'#10'  END;'#10'  IF (c = CAT_X) OR (c = CAT_A) OR (c = CAT_XE) OR (c >= CAT_FIG) THEN'#10'    (* numerique vers alphanumerique : chiffres sans signe *)'#10,
    '    sc := x.sc; IF sc < 0 THEN sc := 0 END;'#10'    n := 0;'#10'    NumToText(x, 0, sc, s, n);'#10'    MoveText(ADR(s), n, a, l, d);'#10'    RETURN TRUE'#10'  END;'#10'  IF (c = CAT_IDX) OR (c = CAT_PTR) THEN sc := 0; dgt := 10'#10,
    '  ELSE sc := Scale(d); dgt := Digits(d) END;'#10'  IF dgt = 0 THEN dgt := 18 END;'#10'  DRound(x, sc, mode MOD 16);'#10'  IF sc < 0 THEN'#10'    (* P a droite : on stocke x / 10^-sc *)'#10'    DDrop(x, 0)'#10'  END;'#10'  IntDigits(x, sc, dg, n);'#10,
    '  neg := x.neg AND (n > 0);'#10'  signed := Has(d, DF_SIGNED) OR (c = CAT_IDX);'#10'  IF n > dgt THEN'#10'    IF mode >= 16 THEN SzFlag := TRUE; RETURN FALSE END;'#10'    n := dgt'#10'  END;'#10'  IF NOT signed THEN neg := FALSE END;'#10'  CASE c OF'#10,
    '    CAT_9 :'#10'      k := l; p := 0;'#10'      IF Has(d, DF_SEP) THEN'#10'        DEC(k);'#10'        IF Has(d, DF_LEAD) THEN'#10'          p := 1;'#10'          IF neg THEN PB(a, 45) ELSE PB(a, 43) END'#10'        ELSE'#10,
    '          IF neg THEN PB(a + l - 1, 45) ELSE PB(a + l - 1, 43) END'#10'        END'#10'      END;'#10'      FOR i := 0 TO k - 1 DO'#10'        IF i < n THEN v := dg[i] ELSE v := 0 END;'#10'        PB(a + p + k - 1 - i, 48 + v)'#10'      END;'#10,
    '      IF neg AND NOT Has(d, DF_SEP) THEN'#10'        IF Has(d, DF_LEAD) THEN PB(a, GB(a) - 48 + 112) ELSE PB(a + l - 1, GB(a + l - 1) - 48 + 112) END'#10'      END'#10'  | CAT_P :'#10'      FOR i := 0 TO l - 1 DO PB(a + i, 0) END;'#10,
    '      (* quartets : le dernier est le signe *)'#10'      FOR i := 0 TO 2 * l - 2 DO'#10'        IF i < n THEN v := dg[i] ELSE v := 0 END;'#10'        k := 2 * l - 2 - i;   (* position du quartet depuis le debut *)'#10,
    '        IF ODD(k) THEN PB(a + k DIV 2, GB(a + k DIV 2) + v) ELSE PB(a + k DIV 2, GB(a + k DIV 2) + v * 16) END'#10'      END;'#10'      IF NOT Has(d, DF_SIGNED) THEN v := 15 ELSIF neg THEN v := 13 ELSE v := 12 END;'#10,
    '      PB(a + l - 1, GB(a + l - 1) + v)'#10'  | CAT_B, CAT_N, CAT_IDX, CAT_PTR :'#10'      IF (c = CAT_IDX) OR (c = CAT_PTR) THEN l := 4 END;'#10'      BinPut(a, l, c = CAT_B, dg, n, neg)'#10'  ELSE'#10'  END;'#10'  RETURN TRUE'#10'END PutItem;'#10#10,
    'PROCEDURE CbPush(a : ADDRESS; l, d : INTEGER);'#10'VAR x : Dec;'#10'BEGIN'#10'  GetItem(a, l, d, x);'#10'  Push(x)'#10'END CbPush;'#10#10'PROCEDURE CbPop(a : ADDRESS; l, d, mode : INTEGER);'#10'VAR x : Dec;'#10'BEGIN'#10'  Pop(x);'#10,
    '  IF (mode >= 16) AND SzFlag THEN RETURN END;'#10'  IF PutItem(x, a, l, d, mode) THEN END'#10'END CbPop;'#10#10'PROCEDURE CbDivRem(qa : ADDRESS; ql, qd, mode : INTEGER; ra : ADDRESS; rl, rd : INTEGER);'#10'VAR a, b, q, t : Dec; sc : INTEGER;'#10'BEGIN'#10,
    '  Pop(b); Pop(a);'#10'  IF DIsZero(b) THEN SzFlag := TRUE; IF mode >= 16 THEN RETURN END END;'#10'  DDiv(a, b, q);'#10'  IF Cat(qd) = CAT_NE THEN sc := PicF[PicNo(qd)] ELSE sc := Scale(qd) END;'#10'  t := q;'#10'  DRound(t, sc, 0);'#10,
    '  (* reste = dividende - quotient (tronque) * diviseur *)'#10'  IF PutItem(q, qa, ql, qd, mode) THEN'#10'    DMul(t, b, t);'#10'    DAdd(a, t, t, TRUE);'#10'    IF PutItem(t, ra, rl, rd, mode DIV 16 * 16) THEN END'#10'  END'#10'END CbDivRem;'#10#10,
    '(* ---------------- texte et edition ---------------- *)'#10#10'(* chiffres de x : dgt chiffres entiers (0 : autant que necessaire) et sc decimales, sans signe ni point *)'#10,
    'PROCEDURE NumToText(VAR x : Dec; dgt, sc : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER);'#10'VAR i, hi : INTEGER;'#10'BEGIN'#10'  hi := x.n - x.sc;'#10'  IF dgt > 0 THEN hi := dgt END;'#10'  IF hi < 0 THEN hi := 0 END;'#10,
    '  FOR i := hi - 1 TO -sc BY -1 DO'#10'    IF n < INTEGER(HIGH(s)) THEN s[n] := CHR(48 + DDig(x, i + x.sc)); INC(n) END'#10'  END;'#10'  s[n] := 0C'#10'END NumToText;'#10#10'(* texte d''affichage d''un nombre : [-]entier[.decimales] *)'#10,
    'PROCEDURE DecText(VAR x0 : Dec; VAR s : ARRAY OF CHAR; VAR n : INTEGER);'#10'VAR x : Dec; i, hi : INTEGER;'#10'BEGIN'#10'  x := x0;'#10'  WHILE (x.sc > 0) AND (DDig(x, 0) = 0) AND (x.n > 0) DO DDrop(x, 1) END;'#10'  IF x.n = 0 THEN x.sc := 0 END;'#10,
    '  IF x.neg AND NOT DIsZero(x) THEN s[n] := ''-''; INC(n) END;'#10'  hi := x.n - x.sc;'#10'  IF hi < 1 THEN hi := 1 END;'#10'  FOR i := hi - 1 TO 0 BY -1 DO s[n] := CHR(48 + DDig(x, i + x.sc)); INC(n) END;'#10'  IF x.sc > 0 THEN'#10,
    '    IF DecComma THEN s[n] := '','' ELSE s[n] := ''.'' END;'#10'    INC(n);'#10'    FOR i := x.sc - 1 TO 0 BY -1 DO s[n] := CHR(48 + DDig(x, i)); INC(n) END'#10'  END;'#10'  s[n] := 0C'#10'END DecText;'#10#10'(* edition d''un nombre selon l''image n *)'#10,
    'PROCEDURE EditNum(VAR x : Dec; a : ADDRESS; l, d : INTEGER);'#10'VAR'#10'  pa : ADDRESS; pn, pl, i, k, nd, di, sc, lastBlank, nplus, nminus, ncur, fcount, j : INTEGER;'#10,
    '  dg : ARRAY [0..ND + MAXSC] OF INTEGER; seq : ARRAY [0..127] OF INTEGER;'#10'  pc, fl, ch, sig : CHAR; supp, neg, zero, star, any9, bwz : BOOLEAN; out : ARRAY [0..127] OF CHAR;'#10'  restNonZero : BOOLEAN; o : INTEGER;'#10'BEGIN'#10,
    '  pn := PicNo(d);'#10'  IF (pn <= 0) OR (pn > MAXPIC) THEN Fill(a, 32, l); RETURN END;'#10'  pa := PicA[pn]; pl := PicL[pn];'#10'  sc := PicF[pn]; nd := PicI[pn] + PicF[pn];'#10'  bwz := Has(d, DF_BWZ) OR ((PicFl[pn] DIV 2) MOD 2 = 1);'#10,
    '  (* chiffres, du plus fort au plus faible *)'#10'  FOR i := 0 TO nd - 1 DO seq[i] := DDig(x, (nd - 1 - i) - sc + x.sc) END;'#10'  neg := x.neg AND NOT DIsZero(x);'#10'  zero := TRUE;'#10,
    '  FOR i := 0 TO nd - 1 DO IF seq[i] # 0 THEN zero := FALSE END END;'#10'  IF zero THEN neg := FALSE END;'#10'  (* symbole flottant *)'#10'  nplus := 0; nminus := 0; ncur := 0; any9 := FALSE; star := FALSE;'#10'  FOR i := 0 TO pl - 1 DO'#10,
    '    pc := CHR(GB(pa + i));'#10'    IF pc = ''+'' THEN INC(nplus) ELSIF pc = ''-'' THEN INC(nminus) ELSIF pc = ''$'' THEN INC(ncur)'#10'    ELSIF pc = ''9'' THEN any9 := TRUE ELSIF pc = ''*'' THEN star := TRUE END'#10'  END;'#10'  fl := '' '';'#10,
    '  IF nplus > 1 THEN fl := ''+'' ELSIF nminus > 1 THEN fl := ''-'' ELSIF ncur > 1 THEN fl := ''$'' END;'#10'  IF fl = ''+'' THEN IF neg THEN sig := ''-'' ELSE sig := ''+'' END'#10'  ELSIF fl = ''-'' THEN IF neg THEN sig := ''-'' ELSE sig := '' '' END'#10,
    '  ELSE sig := CurChar END;'#10'  IF zero AND bwz THEN Fill(a, 32, l); RETURN END;'#10'  supp := TRUE; di := 0; lastBlank := -1; fcount := 0; o := 0;'#10'  i := 0;'#10'  WHILE i < pl DO'#10'    pc := CHR(GB(pa + i));'#10'    ch := '' '';'#10,
    '    IF (pc = ''9'') OR (pc = ''Z'') OR (pc = ''*'') OR ((pc = fl) AND (fcount >= 1)) THEN'#10'      IF pc = fl THEN INC(fcount) END;'#10'      IF di < nd THEN k := seq[di] ELSE k := 0 END;'#10'      INC(di);'#10,
    '      IF supp AND (k = 0) AND (pc # ''9'') THEN'#10'        IF pc = ''*'' THEN ch := ''*'' ELSE ch := '' '' END;'#10'        IF pc = fl THEN lastBlank := o END'#10'      ELSE'#10,
    '        IF supp AND (fl # '' '') AND (lastBlank >= 0) THEN out[lastBlank] := sig END;'#10'        supp := FALSE;'#10'        ch := CHR(48 + k)'#10'      END'#10'    ELSIF pc = fl THEN'#10'      (* premiere position flottante *)'#10'      INC(fcount);'#10,
    '      ch := '' '';'#10'      lastBlank := o'#10'    ELSIF (pc = ''.'') OR (pc = ''V'') THEN'#10'      (* la suppression continue si plus aucun chiffre non nul ne suit et pas de 9 apres *)'#10'      restNonZero := FALSE;'#10,
    '      FOR j := di TO nd - 1 DO IF seq[j] # 0 THEN restNonZero := TRUE END END;'#10'      FOR j := i + 1 TO pl - 1 DO IF CHR(GB(pa + j)) = ''9'' THEN restNonZero := TRUE END END;'#10'      IF supp AND NOT restNonZero THEN'#10,
    '        IF star AND (pc = ''.'') THEN IF DecComma THEN ch := '','' ELSE ch := ''.'' END ELSE ch := '' '' END'#10'      ELSE'#10'        IF supp AND (fl # '' '') AND (lastBlank >= 0) THEN out[lastBlank] := sig END;'#10'        supp := FALSE;'#10,
    '        IF DecComma THEN ch := '','' ELSE ch := ''.'' END'#10'      END;'#10'      IF pc = ''V'' THEN ch := 0C END'#10'    ELSIF (pc = '','') OR (pc = ''B'') OR (pc = ''0'') OR (pc = ''/'') THEN'#10'      IF supp THEN'#10,
    '        IF star THEN ch := ''*'' ELSE ch := '' '' END;'#10'        IF fl # '' '' THEN lastBlank := o END'#10'      ELSIF pc = '','' THEN IF DecComma THEN ch := ''.'' ELSE ch := '','' END'#10'      ELSIF pc = ''B'' THEN ch := '' '''#10'      ELSE ch := pc END'#10,
    '    ELSIF pc = ''+'' THEN IF neg THEN ch := ''-'' ELSE ch := ''+'' END'#10'    ELSIF pc = ''-'' THEN IF neg THEN ch := ''-'' ELSE ch := '' '' END'#10'    ELSIF pc = ''$'' THEN ch := CurChar'#10,
    '    ELSIF pc = ''c'' THEN IF neg THEN ch := ''C'' ELSE ch := '' '' END'#10'    ELSIF pc = ''r'' THEN IF neg THEN ch := ''R'' ELSE ch := '' '' END'#10'    ELSIF pc = ''d'' THEN IF neg THEN ch := ''D'' ELSE ch := '' '' END'#10,
    '    ELSIF pc = ''b'' THEN IF neg THEN ch := ''B'' ELSE ch := '' '' END'#10'    ELSE ch := 0C   (* S, P, E *)'#10'    END;'#10'    IF ch # 0C THEN IF o < 128 THEN out[o] := ch; INC(o) END END;'#10'    INC(i)'#10'  END;'#10,
    '  (* tout supprime : le signe flottant n''apparait pas (sauf valeur non nulle) *)'#10'  FOR i := 0 TO l - 1 DO'#10'    IF i < o THEN PB(a + i, ORD(out[i])) ELSE PB(a + i, 32) END'#10'  END'#10'END EditNum;'#10#10,
    '(* image d''edition alphanumerique (X, A, 9, B, 0, /) *)'#10'PROCEDURE EditAlnum(sa : ADDRESS; sl : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10'VAR pn, pa, pl, i, k, o : INTEGER; pc : CHAR;'#10'BEGIN'#10'  pn := PicNo(dd);'#10,
    '  IF (pn <= 0) OR (pn > MAXPIC) THEN Fill(da, 32, dl); RETURN END;'#10'  pa := 0; pl := PicL[pn];'#10'  k := 0; o := 0;'#10'  FOR i := 0 TO pl - 1 DO'#10'    pc := CHR(GB(PicA[pn] + i));'#10'    IF o < dl THEN'#10,
    '      IF (pc = ''X'') OR (pc = ''A'') OR (pc = ''9'') THEN'#10'        IF k < sl THEN PB(da + o, GB(sa + k)) ELSE PB(da + o, 32) END;'#10'        INC(k); INC(o)'#10'      ELSIF pc = ''B'' THEN PB(da + o, 32); INC(o)'#10,
    '      ELSIF (pc = ''0'') OR (pc = ''/'') OR (pc = '','') OR (pc = ''.'') THEN PB(da + o, ORD(pc)); INC(o)'#10'      END'#10'    END'#10'  END;'#10'  WHILE o < dl DO PB(da + o, 32); INC(o) END'#10'END EditAlnum;'#10#10,
    '(* texte vers article alphanumerique (cadrage, JUSTIFIED, edition) *)'#10'PROCEDURE MoveText(sa : ADDRESS; sl : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10'VAR c : INTEGER; x : Dec;'#10'BEGIN'#10'  c := Cat(dd);'#10,
    '  IF c = CAT_XE THEN EditAlnum(sa, sl, da, dl, dd); RETURN END;'#10'  IF IsNumCat(c) OR (c = CAT_NE) THEN'#10'    (* alphanumerique vers numerique : entier non signe *)'#10'    GetItem(sa, sl, CAT_X, x);'#10,
    '    IF PutItem(x, da, dl, dd, 0) THEN END;'#10'    RETURN'#10'  END;'#10'  IF Has(dd, DF_JUST) THEN'#10'    IF sl >= dl THEN Copy(da, sa + (sl - dl), dl)'#10'    ELSE Fill(da, 32, dl - sl); Copy(da + (dl - sl), sa, sl) END'#10'  ELSE'#10,
    '    IF sl >= dl THEN Copy(da, sa, dl)'#10'    ELSE Copy(da, sa, sl); Fill(da + sl, 32, dl - sl) END'#10'  END'#10'END MoveText;'#10#10'(* texte d''un operande pour un usage alphanumerique *)'#10,
    'PROCEDURE OpText(a : ADDRESS; l, d : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER);'#10'VAR c, sc, dgt : INTEGER; x : Dec;'#10'BEGIN'#10'  n := 0;'#10'  c := Cat(d);'#10,
    '  IF (c = CAT_9) AND NOT Has(d, DF_SEP) AND NOT Has(d, DF_SIGNED) OR NOT IsNumCat(c) THEN'#10'    IF l > INTEGER(HIGH(s)) THEN l := INTEGER(HIGH(s)) END;'#10'    Copy(ADR(s), a, l); n := l; s[n] := 0C;'#10'    RETURN'#10'  END;'#10,
    '  GetItem(a, l, d, x);'#10'  sc := Scale(d); IF sc < 0 THEN sc := 0 END;'#10'  dgt := Digits(d) - sc;'#10'  IF dgt < 0 THEN dgt := 0 END;'#10'  IF (c = CAT_IDX) OR (c = CAT_PTR) OR (c = CAT_F1) OR (c = CAT_F2) THEN dgt := 0; sc := 0 END;'#10,
    '  NumToText(x, dgt, sc, s, n)'#10'END OpText;'#10#10'(* ---------------- MOVE, INITIALIZE, comparaisons ---------------- *)'#10#10'PROCEDURE FillPattern(pa : ADDRESS; pl : INTEGER; da : ADDRESS; dl : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  IF pl <= 0 THEN Fill(da, 32, dl); RETURN END;'#10'  FOR i := 0 TO dl - 1 DO PB(da + i, GB(pa + i MOD pl)) END'#10'END FillPattern;'#10#10'PROCEDURE CbMove(sa : ADDRESS; sl, sd : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10,
    'VAR sc, dc, n : INTEGER; x : Dec; s : Str; tmp : ARRAY [0..2047] OF CHAR;'#10'BEGIN'#10'  sc := Cat(sd); dc := Cat(dd);'#10'  IF dl <= 0 THEN RETURN END;'#10'  (* constantes figuratives *)'#10,
    '  IF (sc = CAT_FIG) OR (sc = CAT_FIGZ) OR (sc = CAT_ALL) THEN'#10'    IF (sc = CAT_FIGZ) AND (IsNumCat(dc) OR (dc = CAT_NE)) THEN'#10'      DZero(x); IF PutItem(x, da, dl, dd, 0) THEN END'#10,
    '    ELSIF (sc = CAT_ALL) AND (IsNumCat(dc) OR (dc = CAT_NE)) THEN'#10'      FillPattern(sa, sl, ADR(tmp), 36);'#10'      GetItem(ADR(tmp), Digits(dd), CAT_X, x);'#10'      IF PutItem(x, da, dl, dd, 0) THEN END'#10'    ELSE'#10,
    '      FillPattern(sa, sl, da, dl)'#10'    END;'#10'    RETURN'#10'  END;'#10'  IF IsNumCat(dc) OR (dc = CAT_NE) THEN'#10'    IF IsNumCat(sc) OR (sc = CAT_NE) THEN'#10'      GetItem(sa, sl, sd, x);'#10'      IF PutItem(x, da, dl, dd, 0) THEN END'#10'    ELSE'#10,
    '      (* alphanumerique vers numerique *)'#10'      GetItem(sa, sl, CAT_X, x);'#10'      IF PutItem(x, da, dl, dd, 0) THEN END'#10'    END;'#10'    RETURN'#10'  END;'#10'  (* destination alphanumerique *)'#10'  IF IsNumCat(sc) THEN'#10'    n := 0;'#10,
    '    OpText(sa, sl, sd, s, n);'#10'    MoveText(ADR(s), n, da, dl, dd)'#10'  ELSIF (sa + sl > da) AND (da + dl > sa) AND (sl <= 2048) THEN'#10'    (* recouvrement *)'#10'    Copy(ADR(tmp), sa, sl);'#10'    MoveText(ADR(tmp), sl, da, dl, dd)'#10'  ELSE'#10,
    '    MoveText(sa, sl, da, dl, dd)'#10'  END'#10'END CbMove;'#10#10'PROCEDURE CbInitItem(a : ADDRESS; l, d : INTEGER);'#10'VAR c : INTEGER; x : Dec;'#10'BEGIN'#10'  c := Cat(d);'#10'  IF (c = CAT_PTR) THEN Poke(a, 0)'#10'  ELSIF IsNumCat(c) OR (c = CAT_NE) THEN'#10,
    '    DZero(x);'#10'    IF c = CAT_NE THEN EditNum(x, a, l, d)'#10'    ELSIF PutItem(x, a, l, d, 0) THEN END'#10'  ELSE Fill(a, 32, l) END'#10'END CbInitItem;'#10#10,
    'PROCEDURE CmpBytes(a1 : ADDRESS; l1 : INTEGER; f1 : BOOLEAN; a2 : ADDRESS; l2 : INTEGER; f2 : BOOLEAN) : INTEGER;'#10'VAR i, n, b1, b2 : INTEGER;'#10'BEGIN'#10'  n := l1; IF l2 > n THEN n := l2 END;'#10'  IF f1 AND f2 THEN n := 1 END;'#10,
    '  FOR i := 0 TO n - 1 DO'#10'    IF f1 THEN b1 := GB(a1 + i MOD l1) ELSIF i < l1 THEN b1 := GB(a1 + i) ELSE b1 := 32 END;'#10'    IF f2 THEN b2 := GB(a2 + i MOD l2) ELSIF i < l2 THEN b2 := GB(a2 + i) ELSE b2 := 32 END;'#10,
    '    IF b1 # b2 THEN IF b1 < b2 THEN RETURN -1 ELSE RETURN 1 END END'#10'  END;'#10'  RETURN 0'#10'END CmpBytes;'#10#10'PROCEDURE CbCmp(a1 : ADDRESS; l1, d1 : INTEGER; a2 : ADDRESS; l2, d2 : INTEGER) : INTEGER;'#10,
    'VAR c1, c2, n1, n2 : INTEGER; x, y : Dec; s1, s2 : Str; f1, f2 : BOOLEAN;'#10'BEGIN'#10'  c1 := Cat(d1); c2 := Cat(d2);'#10'  IF (IsNumCat(c1) OR (c1 = CAT_FIGZ)) AND (IsNumCat(c2) OR (c2 = CAT_FIGZ)) THEN'#10,
    '    IF c1 = CAT_FIGZ THEN DZero(x) ELSE GetItem(a1, l1, d1, x) END;'#10'    IF c2 = CAT_FIGZ THEN DZero(y) ELSE GetItem(a2, l2, d2, y) END;'#10'    RETURN DCmp(x, y)'#10'  END;'#10'  f1 := (c1 = CAT_FIG) OR (c1 = CAT_FIGZ) OR (c1 = CAT_ALL);'#10,
    '  f2 := (c2 = CAT_FIG) OR (c2 = CAT_FIGZ) OR (c2 = CAT_ALL);'#10'  IF IsNumCat(c1) AND NOT ((c1 = CAT_9) AND NOT Has(d1, DF_SEP)) THEN OpText(a1, l1, d1, s1, n1); a1 := ADR(s1); l1 := n1 END;'#10,
    '  IF IsNumCat(c2) AND NOT ((c2 = CAT_9) AND NOT Has(d2, DF_SEP)) THEN OpText(a2, l2, d2, s2, n2); a2 := ADR(s2); l2 := n2 END;'#10'  IF (c1 = CAT_9) AND Has(d1, DF_SEP) AND Has(d1, DF_LEAD) AND f2 THEN END;'#10,
    '  RETURN CmpBytes(a1, l1, f1, a2, l2, f2)'#10'END CbCmp;'#10#10'PROCEDURE CbInt(a : ADDRESS; l, d : INTEGER) : INTEGER;'#10'VAR x : Dec; c, v, i, b : INTEGER;'#10'BEGIN'#10'  c := Cat(d);'#10,
    '  IF (c = CAT_IDX) OR ((c = CAT_N) AND (l = 4) AND Has(d, DF_SIGNED) AND (Scale(d) = 0)) THEN RETURN Peek(a) END;'#10'  IF (c = CAT_9) AND (d DIV DF_SIGNED MOD 64 = 0) AND (Scale(d) = 0) AND (l <= 9) THEN'#10'    v := 0;'#10,
    '    FOR i := 0 TO l - 1 DO'#10'      b := GB(a + i);'#10'      IF (b < 48) OR (b > 57) THEN v := -1; i := l ELSE v := v * 10 + b - 48 END'#10'    END;'#10'    IF v >= 0 THEN RETURN v END'#10'  END;'#10'  GetItem(a, l, d, x);'#10'  DTrunc(x);'#10,
    '  RETURN DToInt(x)'#10'END CbInt;'#10#10'PROCEDURE CbSubs(v, occ, size : INTEGER; na : ADDRESS; nl : INTEGER) : INTEGER;'#10'VAR s : Str; n : INTEGER;'#10'BEGIN'#10'  IF (v < 1) OR (v > occ) THEN'#10'    n := 0;'#10,
    '    SAppend(s, n, "indice hors limites pour ");'#10'    SAppendMem(s, n, na, nl);'#10'    SAppend(s, n, " : ");'#10'    SAppendInt(s, n, v);'#10'    SAppend(s, n, " (1 '#133' ");'#10'    SAppendInt(s, n, occ);'#10'    SAppend(s, n, ")");'#10'    Fail(s)'#10'  END;'#10,
    '  RETURN (v - 1) * size'#10'END CbSubs;'#10#10'PROCEDURE CbSubN(v, size : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN (v - 1) * size'#10'END CbSubN;'#10#10'PROCEDURE CbRMo(st, tot : INTEGER) : INTEGER;'#10'VAR s : Str; n : INTEGER;'#10'BEGIN'#10,
    '  IF (st < 1) OR (st > tot) THEN'#10'    n := 0;'#10'    SAppend(s, n, "position de r'#130'f'#130'rence partielle incorrecte : ");'#10'    SAppendInt(s, n, st);'#10'    Fail(s)'#10'  END;'#10'  RETURN st - 1'#10'END CbRMo;'#10#10,
    'PROCEDURE CbRMl(st, ln, tot : INTEGER) : INTEGER;'#10'VAR s : Str; n : INTEGER;'#10'BEGIN'#10'  IF ln = -1 THEN ln := tot - st + 1 END;'#10'  IF (ln < 1) OR (st + ln - 1 > tot) THEN'#10'    n := 0;'#10,
    '    SAppend(s, n, "longueur de r'#130'f'#130'rence partielle incorrecte : ");'#10'    SAppendInt(s, n, ln);'#10'    Fail(s)'#10'  END;'#10'  RETURN ln'#10'END CbRMl;'#10#10'PROCEDURE CbIsNum(a : ADDRESS; l, d : INTEGER) : BOOLEAN;'#10'VAR c, i, b, s, e : INTEGER;'#10'BEGIN'#10,
    '  c := Cat(d);'#10'  CASE c OF'#10'    CAT_B, CAT_N, CAT_IDX, CAT_F1, CAT_F2 : RETURN TRUE'#10'  | CAT_P :'#10'      FOR i := 0 TO 2 * l - 2 DO'#10'        IF ODD(i) THEN b := GB(a + i DIV 2) MOD 16 ELSE b := GB(a + i DIV 2) DIV 16 END;'#10,
    '        IF b > 9 THEN RETURN FALSE END'#10'      END;'#10'      b := GB(a + l - 1) MOD 16;'#10'      RETURN b >= 10'#10'  | CAT_9 :'#10'      s := 0; e := l - 1;'#10'      IF Has(d, DF_SEP) THEN'#10,
    '        IF Has(d, DF_LEAD) THEN b := GB(a); s := 1 ELSE b := GB(a + l - 1); e := l - 2 END;'#10'        IF (b # 43) AND (b # 45) THEN RETURN FALSE END'#10'      ELSIF Has(d, DF_SIGNED) THEN'#10,
    '        IF Has(d, DF_LEAD) THEN b := GB(a); s := 1 ELSE b := GB(a + l - 1); e := l - 2 END;'#10,
    '        IF NOT (((b >= 48) AND (b <= 57)) OR ((b >= 112) AND (b <= 121)) OR ((b >= 65) AND (b <= 82)) OR (b = 123) OR (b = 125)) THEN RETURN FALSE END'#10'      END;'#10,
    '      FOR i := s TO e DO b := GB(a + i); IF (b < 48) OR (b > 57) THEN RETURN FALSE END END;'#10'      RETURN TRUE'#10'  ELSE'#10'    IF l <= 0 THEN RETURN FALSE END;'#10,
    '    FOR i := 0 TO l - 1 DO b := GB(a + i); IF (b < 48) OR (b > 57) THEN RETURN FALSE END END;'#10'    RETURN TRUE'#10'  END'#10'END CbIsNum;'#10#10'PROCEDURE CbIsAlpha(a : ADDRESS; l, d, k : INTEGER) : BOOLEAN;'#10'VAR i, b : INTEGER; ok : BOOLEAN;'#10,
    'BEGIN'#10'  IF IsNumCat(Cat(d)) THEN RETURN FALSE END;'#10'  FOR i := 0 TO l - 1 DO'#10'    b := GB(a + i);'#10'    CASE k OF'#10'      1 : ok := (b = 32) OR ((b >= 97) AND (b <= 122))'#10'    | 2 : ok := (b = 32) OR ((b >= 65) AND (b <= 90))'#10,
    '    ELSE ok := (b = 32) OR ((b >= 97) AND (b <= 122)) OR ((b >= 65) AND (b <= 90))'#10'    END;'#10'    IF NOT ok THEN RETURN FALSE END'#10'  END;'#10'  RETURN TRUE'#10'END CbIsAlpha;'#10#10,
    'PROCEDURE CbIsClass(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; n : INTEGER) : BOOLEAN;'#10'VAR i, j, b : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  FOR i := 0 TO l - 1 DO'#10'    b := GB(a + i);'#10'    ok := FALSE;'#10'    FOR j := 0 TO n - 1 DO'#10,
    '      IF (b >= GB(pa + 2 * j)) AND (b <= GB(pa + 2 * j + 1)) THEN ok := TRUE END'#10'    END;'#10'    IF NOT ok THEN RETURN FALSE END'#10'  END;'#10'  RETURN TRUE'#10'END CbIsClass;'#10#10'PROCEDURE CbSign(a : ADDRESS; l, d : INTEGER) : INTEGER;'#10,
    'VAR x, z : Dec;'#10'BEGIN'#10'  GetItem(a, l, d, x); DZero(z);'#10'  RETURN DCmp(x, z)'#10'END CbSign;'#10#10'PROCEDURE CbGetPtr(a : ADDRESS) : ADDRESS;'#10'BEGIN'#10'  RETURN CAST(ADDRESS, Peek(a))'#10'END CbGetPtr;'#10#10'PROCEDURE CbPutPtr(a : ADDRESS; p : ADDRESS);'#10,
    'BEGIN'#10'  Poke(a, CAST(INTEGER, p))'#10'END CbPutPtr;'#10#10'(* ---------------- DISPLAY, ACCEPT ---------------- *)'#10#10'CONST DMAX = 2047;'#10'VAR'#10'  DBuf : ARRAY [0..DMAX] OF CHAR;'#10'  DLen : INTEGER;'#10'  EnvName : ARRAY [0..127] OF CHAR;'#10,
    '  ArgIdx : INTEGER;'#10#10'PROCEDURE DPut(c : CHAR);'#10'BEGIN'#10'  IF DLen < DMAX THEN DBuf[DLen] := c; INC(DLen) END'#10'END DPut;'#10#10'PROCEDURE DPutText(VAR s : ARRAY OF CHAR; n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  FOR i := 0 TO n - 1 DO DPut(s[i]) END'#10'END DPutText;'#10#10'PROCEDURE CbDisp(a : ADDRESS; l, d : INTEGER);'#10'VAR c, i, sc, dg, n : INTEGER; x : Dec; s : Str;'#10'BEGIN'#10'  c := Cat(d);'#10,
    '  IF (c = CAT_FIG) OR (c = CAT_FIGZ) OR (c = CAT_ALL) THEN'#10'    FOR i := 0 TO l - 1 DO DPut(CHR(GB(a + i))) END;'#10'    RETURN'#10'  END;'#10'  IF NOT IsNumCat(c) THEN'#10'    FOR i := 0 TO l - 1 DO DPut(CHR(GB(a + i))) END;'#10'    RETURN'#10'  END;'#10,
    '  GetItem(a, l, d, x);'#10'  n := 0;'#10'  IF (c = CAT_IDX) OR (c = CAT_PTR) OR (c = CAT_F1) OR (c = CAT_F2) THEN'#10'    DecText(x, s, n);'#10'    DPutText(s, n);'#10'    RETURN'#10'  END;'#10'  sc := Scale(d);'#10'  dg := Digits(d);'#10,
    '  IF Has(d, DF_SIGNED) THEN'#10'    IF x.neg AND NOT DIsZero(x) THEN DPut(''-'') ELSE DPut(''+'') END'#10'  END;'#10'  IF sc <= 0 THEN'#10'    NumToText(x, dg - sc, 0, s, n);'#10'    DPutText(s, n)'#10'  ELSE'#10,
    '    IF dg - sc > 0 THEN NumToText(x, dg - sc, 0, s, n); DPutText(s, n) END;'#10'    IF DecComma THEN DPut('','') ELSE DPut(''.'') END;'#10'    n := 0;'#10'    FOR i := sc - 1 TO 0 BY -1 DO s[n] := CHR(48 + DDig(x, i - sc + x.sc)); INC(n) END;'#10,
    '    DPutText(s, n)'#10'  END'#10'END CbDisp;'#10#10'PROCEDURE CbDispN;'#10'VAR x : Dec; s : Str; n : INTEGER;'#10'BEGIN'#10'  Pop(x);'#10'  n := 0;'#10'  DecText(x, s, n);'#10'  DPutText(s, n)'#10'END CbDispN;'#10#10'PROCEDURE CbDispEnd(dev, noadv : INTEGER);'#10'VAR i : INTEGER;'#10,
    'BEGIN'#10'  IF dev = 3 THEN'#10'    FOR i := 0 TO DLen - 1 DO IF i < 127 THEN EnvName[i] := DBuf[i] END END;'#10'    IF DLen < 127 THEN EnvName[DLen] := 0C ELSE EnvName[127] := 0C END;'#10'    i := DLen - 1;'#10,
    '    WHILE (i >= 0) AND (EnvName[i] = '' '') DO EnvName[i] := 0C; DEC(i) END;'#10'    DLen := 0;'#10'    RETURN'#10'  END;'#10'  IF dev = 5 THEN'#10'    DBuf[DLen] := 0C;'#10'    ArgIdx := 0;'#10,
    '    FOR i := 0 TO DLen - 1 DO IF (DBuf[i] >= ''0'') AND (DBuf[i] <= ''9'') THEN ArgIdx := ArgIdx * 10 + ORD(DBuf[i]) - 48 END END;'#10'    DEC(ArgIdx);'#10'    DLen := 0;'#10'    RETURN'#10'  END;'#10,
    '  IF (dev = 4) OR (dev = 6) THEN DLen := 0; RETURN END;'#10'  IF dev = 2 THEN OutFlush; SetOutput(2) END;'#10'  FOR i := 0 TO DLen - 1 DO OutChar(DBuf[i]) END;'#10'  IF noadv = 0 THEN OutLn END;'#10'  IF dev = 2 THEN OutFlush; SetOutput(1) END;'#10,
    '  IF noadv # 0 THEN OutFlush END;'#10'  DLen := 0'#10'END CbDispEnd;'#10#10'PROCEDURE ReadLine(VAR s : ARRAY OF CHAR; VAR n : INTEGER) : BOOLEAN;'#10'VAR c : CHAR; got : BOOLEAN;'#10'BEGIN'#10'  OutFlush;'#10'  n := 0; got := FALSE;'#10'  LOOP'#10,
    '    IF NOT InChar(c) THEN EXIT END;'#10'    got := TRUE;'#10'    IF c = CHR(10) THEN EXIT END;'#10'    IF (c # CHR(13)) AND (n < INTEGER(HIGH(s))) THEN s[n] := c; INC(n) END'#10'  END;'#10'  s[n] := 0C;'#10'  RETURN got'#10'END ReadLine;'#10#10,
    'PROCEDURE Pad(VAR s : ARRAY OF CHAR; VAR n : INTEGER; v, w : INTEGER);'#10'VAR i : INTEGER; t : ARRAY [0..15] OF CHAR;'#10'BEGIN'#10'  FOR i := w - 1 TO 0 BY -1 DO t[i] := CHR(48 + v MOD 10); v := v DIV 10 END;'#10,
    '  FOR i := 0 TO w - 1 DO s[n] := t[i]; INC(n) END;'#10'  s[n] := 0C'#10'END Pad;'#10#10'PROCEDURE DaysBefore(y, m : INTEGER) : INTEGER;'#10'VAR k : INTEGER;'#10'BEGIN'#10'  CASE m OF'#10,
    '    1 : k := 0 | 2 : k := 31 | 3 : k := 59 | 4 : k := 90 | 5 : k := 120 | 6 : k := 151'#10'  | 7 : k := 181 | 8 : k := 212 | 9 : k := 243 | 10 : k := 273 | 11 : k := 304'#10'  ELSE k := 334 END;'#10,
    '  IF (m > 2) AND ((y MOD 4 = 0) AND (y MOD 100 # 0) OR (y MOD 400 = 0)) THEN INC(k) END;'#10'  RETURN k'#10'END DaysBefore;'#10#10'PROCEDURE IsLeap(y : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN (y MOD 4 = 0) AND (y MOD 100 # 0) OR (y MOD 400 = 0)'#10,
    'END IsLeap;'#10#10'(* jours depuis le 31 decembre 1600 *)'#10'PROCEDURE IntOfDate(y, m, d : INTEGER) : INTEGER;'#10'VAR yy : INTEGER;'#10'BEGIN'#10'  yy := y - 1601;'#10'  RETURN yy * 365 + yy DIV 4 - yy DIV 100 + yy DIV 400 + DaysBefore(y, m) + d'#10,
    'END IntOfDate;'#10#10'PROCEDURE DateOfInt(n : INTEGER; VAR y, m, d : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  y := 1601 + (n - 1) DIV 366;'#10'  WHILE IntOfDate(y + 1, 1, 1) <= n DO INC(y) END;'#10'  k := n - IntOfDate(y, 1, 1) + 1;'#10'  m := 1;'#10,
    '  WHILE (m < 12) AND (DaysBefore(y, m + 1) < k) DO INC(m) END;'#10'  d := k - DaysBefore(y, m)'#10'END DateOfInt;'#10#10'PROCEDURE Now(VAR y, mo, d, h, mi, s, cs : INTEGER);'#10'VAR a, b, c, e, f, g, ms : CARDINAL;'#10'BEGIN'#10,
    '  OsDateTime(a, b, c, e, f, g, ms);'#10'  y := INTEGER(a); mo := INTEGER(b); d := INTEGER(c); h := INTEGER(e); mi := INTEGER(f); s := INTEGER(g);'#10'  cs := INTEGER(ms) DIV 10'#10'END Now;'#10#10,
    'PROCEDURE AcceptText(what : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER; na : ADDRESS; nl : INTEGER) : BOOLEAN;'#10'VAR y, mo, d, h, mi, se, cs, i, k : INTEGER; nm : ARRAY [0..127] OF CHAR; ok : BOOLEAN; t : Str;'#10'BEGIN'#10,
    '  n := 0; s[0] := 0C;'#10'  Now(y, mo, d, h, mi, se, cs);'#10'  CASE what OF'#10'    0 : RETURN ReadLine(s, n)'#10'  | 1 : Pad(s, n, y MOD 100, 2); Pad(s, n, mo, 2); Pad(s, n, d, 2)'#10'  | 11 : Pad(s, n, y, 4); Pad(s, n, mo, 2); Pad(s, n, d, 2)'#10,
    '  | 2 : Pad(s, n, y MOD 100, 2); Pad(s, n, DaysBefore(y, mo) + d, 3)'#10'  | 12 : Pad(s, n, y, 4); Pad(s, n, DaysBefore(y, mo) + d, 3)'#10'  | 3 : Pad(s, n, (IntOfDate(y, mo, d) - 1) MOD 7 + 1, 1)'#10,
    '  | 4 : Pad(s, n, h, 2); Pad(s, n, mi, 2); Pad(s, n, se, 2); Pad(s, n, cs, 2)'#10'  | 5 :'#10'      FOR i := 1 TO INTEGER(ArgCount()) DO'#10'        IF GetArg(CARDINAL(i), t) THEN'#10'          IF i > 1 THEN SAppend(s, n, " ") END;'#10,
    '          SAppend(s, n, t)'#10'        END'#10'      END'#10'  | 6 : SAppendInt(s, n, INTEGER(ArgCount()))'#10'  | 7 :'#10'      INC(ArgIdx);'#10,
    '      IF (ArgIdx >= 1) AND (ArgIdx <= INTEGER(ArgCount())) AND GetArg(CARDINAL(ArgIdx), t) THEN SAppend(s, n, t)'#10'      ELSE RETURN FALSE END'#10'  | 8 : IF NOT GetEnv(EnvName, s) THEN s[0] := 0C; RETURN FALSE END;'#10,
    '        WHILE (n <= INTEGER(HIGH(s))) AND (s[n] # 0C) DO INC(n) END'#10'  | 9 :'#10'      k := 0;'#10'      FOR i := 0 TO nl - 1 DO IF (k < 127) AND (GB(na + i) # 32) THEN nm[k] := CHR(GB(na + i)); INC(k) END END;'#10'      nm[k] := 0C;'#10,
    '      IF NOT GetEnv(nm, s) THEN s[0] := 0C; RETURN FALSE END;'#10'      WHILE (n <= INTEGER(HIGH(s))) AND (s[n] # 0C) DO INC(n) END'#10'  | 10 : SAppend(s, n, "0000")'#10'  ELSE'#10'  END;'#10'  RETURN TRUE'#10'END AcceptText;'#10#10,
    'PROCEDURE CbAccept(a : ADDRESS; l, d, what : INTEGER; na : ADDRESS; nl, nd : INTEGER) : INTEGER;'#10'VAR s : ARRAY [0..1023] OF CHAR; n, c : INTEGER; ok : BOOLEAN; x : Dec;'#10'BEGIN'#10'  ok := AcceptText(what, s, n, na, nl);'#10'  c := Cat(d);'#10,
    '  IF IsNumCat(c) OR (c = CAT_NE) THEN'#10'    IF what = 0 THEN DFromText(x, ADR(s), n, DecComma) ELSE GetItem(ADR(s), n, CAT_X, x) END;'#10'    IF PutItem(x, a, l, d, 0) THEN END'#10'  ELSIF ok OR (what = 0) THEN'#10,
    '    MoveText(ADR(s), n, a, l, d)'#10'  END;'#10'  IF ok THEN RETURN 0 END;'#10'  RETURN 1'#10'END CbAccept;'#10#10'PROCEDURE CbAcc(a : ADDRESS; l, d, what : INTEGER; na : ADDRESS; nl, nd : INTEGER);'#10'BEGIN'#10,
    '  IF CbAccept(a, l, d, what, na, nl, nd) = 0 THEN END'#10'END CbAcc;'#10#10'(* ---------------- STRING, UNSTRING ---------------- *)'#10#10'VAR'#10'  StrA : ADDRESS; StrL, StrD, StrPtr : INTEGER; StrOvf : BOOLEAN;'#10,
    '  StrPA : ADDRESS; StrPL, StrPD : INTEGER;'#10'  UnsA : ADDRESS; UnsL, UnsPos, UnsFields : INTEGER; UnsOvf : BOOLEAN;'#10'  UnsPA : ADDRESS; UnsPL, UnsPD : INTEGER;'#10,
    '  UnsDA : ARRAY [0..15] OF ADDRESS; UnsDL : ARRAY [0..15] OF INTEGER; UnsAll : ARRAY [0..15] OF BOOLEAN;'#10'  UnsDN : INTEGER;'#10'  UnsTxt : ARRAY [0..1023] OF CHAR;'#10#10'(* texte d''un operande (figuratives : un exemplaire) *)'#10,
    'PROCEDURE SrcText(a : ADDRESS; l, d : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER; VAR ra : ADDRESS);'#10'BEGIN'#10'  IF IsNumCat(Cat(d)) THEN OpText(a, l, d, s, n); ra := ADR(s)'#10'  ELSE n := l; ra := a END'#10'END SrcText;'#10#10,
    'PROCEDURE CbStrInit(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; pl, pd : INTEGER);'#10'BEGIN'#10'  StrA := a; StrL := l; StrD := d; StrPA := pa; StrPL := pl; StrPD := pd;'#10'  StrOvf := FALSE;'#10,
    '  IF pa # NIL THEN StrPtr := CbInt(pa, pl, pd) ELSE StrPtr := 1 END;'#10'  IF (StrPtr < 1) OR (StrPtr > StrL) THEN StrOvf := TRUE END'#10'END CbStrInit;'#10#10,
    'PROCEDURE Find(a : ADDRESS; l : INTEGER; pa : ADDRESS; pl, from : INTEGER) : INTEGER;'#10'VAR i, j : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  IF pl <= 0 THEN RETURN -1 END;'#10'  FOR i := from TO l - pl DO'#10'    ok := TRUE; j := 0;'#10,
    '    WHILE ok AND (j < pl) DO'#10'      IF GB(a + i + j) # GB(pa + j) THEN ok := FALSE END;'#10'      INC(j)'#10'    END;'#10'    IF ok THEN RETURN i END'#10'  END;'#10'  RETURN -1'#10'END Find;'#10#10,
    'PROCEDURE CbStrAdd(a : ADDRESS; l, d : INTEGER; da : ADDRESS; dl, dd : INTEGER);'#10'VAR s, t : Str; n, m, k, i : INTEGER; ra, rd : ADDRESS;'#10'BEGIN'#10'  IF StrOvf THEN RETURN END;'#10'  SrcText(a, l, d, s, n, ra);'#10'  IF da # NIL THEN'#10,
    '    SrcText(da, dl, dd, t, m, rd);'#10'    k := Find(ra, n, rd, m, 0);'#10'    IF k >= 0 THEN n := k END'#10'  END;'#10'  FOR i := 0 TO n - 1 DO'#10'    IF StrPtr > StrL THEN StrOvf := TRUE; RETURN END;'#10'    PB(StrA + StrPtr - 1, GB(ra + i));'#10,
    '    INC(StrPtr)'#10'  END'#10'END CbStrAdd;'#10#10'PROCEDURE CbStrEnd() : INTEGER;'#10'BEGIN'#10'  IF StrPA # NIL THEN CbPushI(StrPtr); CbPop(StrPA, StrPL, StrPD, 0) END;'#10'  IF StrOvf THEN RETURN 1 END;'#10'  RETURN 0'#10'END CbStrEnd;'#10#10,
    'PROCEDURE CbUnsInit(a : ADDRESS; l, d : INTEGER; pa : ADDRESS; pl, pd : INTEGER);'#10'VAR n : INTEGER; ra : ADDRESS;'#10'BEGIN'#10'  UnsA := a; UnsL := l;'#10'  IF IsNumCat(Cat(d)) THEN'#10,
    '    SrcText(a, l, d, UnsTxt, n, ra); UnsA := ADR(UnsTxt); UnsL := n'#10'  END;'#10'  UnsPA := pa; UnsPL := pl; UnsPD := pd;'#10'  IF pa # NIL THEN UnsPos := CbInt(pa, pl, pd) - 1 ELSE UnsPos := 0 END;'#10,
    '  UnsOvf := (UnsPos < 0) OR (UnsPos >= UnsL);'#10'  UnsFields := 0'#10'END CbUnsInit;'#10#10'PROCEDURE CbUnsDelim(all : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  IF UnsDN = 0 THEN END;'#10'  IF UnsDN < 16 THEN'#10,
    '    UnsDA[UnsDN] := a; UnsDL[UnsDN] := l; UnsAll[UnsDN] := all # 0;'#10'    IF (Cat(d) = CAT_FIG) OR (Cat(d) = CAT_FIGZ) THEN UnsDL[UnsDN] := 1 END;'#10'    INC(UnsDN)'#10'  END'#10'END CbUnsDelim;'#10#10,
    'PROCEDURE CbUnsInto(a : ADDRESS; l, d : INTEGER; da : ADDRESS; dl, dd : INTEGER; ca : ADDRESS; cl, cd : INTEGER);'#10'VAR best, bk, k, p, flen, dlen : INTEGER;'#10'BEGIN'#10'  IF UnsOvf OR (UnsPos >= UnsL) THEN RETURN END;'#10,
    '  best := -1; bk := -1;'#10'  FOR k := 0 TO UnsDN - 1 DO'#10'    p := Find(UnsA, UnsL, UnsDA[k], UnsDL[k], UnsPos);'#10'    IF (p >= 0) AND ((best < 0) OR (p < best)) THEN best := p; bk := k END'#10'  END;'#10'  IF UnsDN = 0 THEN'#10'    flen := l;'#10,
    '    IF IsNumCat(Cat(d)) THEN flen := Digits(d) END;'#10'    IF UnsPos + flen > UnsL THEN flen := UnsL - UnsPos END;'#10'    dlen := 0'#10'  ELSIF best < 0 THEN'#10'    flen := UnsL - UnsPos; dlen := 0'#10'  ELSE'#10,
    '    flen := best - UnsPos; dlen := UnsDL[bk]'#10'  END;'#10'  CbMove(UnsA + UnsPos, flen, CAT_X, a, l, d);'#10'  IF da # NIL THEN'#10,
    '    IF dlen > 0 THEN CbMove(UnsDA[bk], dlen, CAT_X, da, dl, dd) ELSE CbMove(UnsA, 0, CAT_X, da, dl, dd); Fill(da, 32, dl) END'#10'  END;'#10'  IF ca # NIL THEN CbPushI(flen); CbPop(ca, cl, cd, 0) END;'#10'  UnsPos := UnsPos + flen + dlen;'#10,
    '  IF (bk >= 0) AND UnsAll[bk] THEN'#10'    WHILE (dlen > 0) AND (Find(UnsA, UnsL, UnsDA[bk], dlen, UnsPos) = UnsPos) DO UnsPos := UnsPos + dlen END'#10'  END;'#10'  INC(UnsFields)'#10'END CbUnsInto;'#10#10,
    'PROCEDURE CbUnsEnd(ta : ADDRESS; tl, td : INTEGER) : INTEGER;'#10'BEGIN'#10'  UnsDN := 0;'#10'  IF ta # NIL THEN CbPush(ta, tl, td); CbPushI(UnsFields); CbAdd; CbPop(ta, tl, td, 0) END;'#10,
    '  IF UnsPA # NIL THEN CbPushI(UnsPos + 1); CbPop(UnsPA, UnsPL, UnsPD, 0) END;'#10'  IF UnsOvf OR (UnsPos < UnsL) THEN RETURN 1 END;'#10'  RETURN 0'#10'END CbUnsEnd;'#10#10'(* ---------------- INSPECT ---------------- *)'#10#10'CONST MAXINS = 32;'#10'VAR'#10,
    '  InsA : ADDRESS; InsL : INTEGER;'#10'  InsN : INTEGER;'#10'  InsKind, InsMode : ARRAY [0..MAXINS - 1] OF INTEGER;    (* kind 0 compte, 1 remplacement *)'#10'  InsPA, InsBA, InsCA : ARRAY [0..MAXINS - 1] OF ADDRESS;'#10,
    '  InsPL, InsBL, InsCL, InsCD, InsCnt, InsLo, InsHi : ARRAY [0..MAXINS - 1] OF INTEGER;'#10'  InsPF, InsBF, InsDone, InsLead : ARRAY [0..MAXINS - 1] OF BOOLEAN;'#10,
    '  InsConvF, InsConvT : ADDRESS; InsConvL, InsConvTL : INTEGER; InsConv : BOOLEAN;'#10'  InsTxt : ARRAY [0..1023] OF CHAR;'#10'  InsNum : BOOLEAN; InsOA : ADDRESS; InsOL, InsOD : INTEGER;'#10#10'PROCEDURE CbInsInit(a : ADDRESS; l, d : INTEGER);'#10,
    'VAR n : INTEGER; ra : ADDRESS;'#10'BEGIN'#10'  InsN := 0; InsConv := FALSE;'#10'  InsA := a; InsL := l;'#10'  InsNum := FALSE;'#10'  IF IsNumCat(Cat(d)) AND (Cat(d) # CAT_9) THEN'#10'    SrcText(a, l, d, InsTxt, n, ra); InsA := ADR(InsTxt); InsL := n;'#10,
    '    InsNum := TRUE; InsOA := a; InsOL := l; InsOD := d'#10'  END'#10'END CbInsInit;'#10#10'PROCEDURE InsAdd(kind, mode : INTEGER; la : ADDRESS; ll, ld : INTEGER);'#10'BEGIN'#10'  IF InsN >= MAXINS THEN RETURN END;'#10,
    '  InsKind[InsN] := kind; InsMode[InsN] := mode;'#10'  InsPA[InsN] := la; InsPL[InsN] := ll;'#10'  InsPF[InsN] := (Cat(ld) = CAT_FIG) OR (Cat(ld) = CAT_FIGZ);'#10'  IF InsPF[InsN] OR (mode = 0) THEN InsPL[InsN] := 1 END;'#10,
    '  InsCnt[InsN] := 0; InsLo[InsN] := 0; InsHi[InsN] := InsL;'#10'  InsDone[InsN] := FALSE; InsLead[InsN] := TRUE;'#10'  INC(InsN)'#10'END InsAdd;'#10#10'PROCEDURE CbInsTal(ca : ADDRESS; cl, cd, mode : INTEGER; la : ADDRESS; ll, ld : INTEGER);'#10'BEGIN'#10,
    '  InsAdd(0, mode, la, ll, ld);'#10'  InsCA[InsN - 1] := ca; InsCL[InsN - 1] := cl; InsCD[InsN - 1] := cd'#10'END CbInsTal;'#10#10'PROCEDURE CbInsRep(mode : INTEGER; la : ADDRESS; ll, ld : INTEGER; ba : ADDRESS; bl, bd : INTEGER);'#10'BEGIN'#10,
    '  InsAdd(1, mode, la, ll, ld);'#10'  InsBA[InsN - 1] := ba; InsBL[InsN - 1] := bl;'#10'  InsBF[InsN - 1] := (Cat(bd) = CAT_FIG) OR (Cat(bd) = CAT_FIGZ) OR (Cat(bd) = CAT_ALL)'#10'END CbInsRep;'#10#10,
    'PROCEDURE CbInsBA(after : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'VAR p, k : INTEGER;'#10'BEGIN'#10'  IF (Cat(d) = CAT_FIG) OR (Cat(d) = CAT_FIGZ) THEN l := 1 END;'#10'  p := Find(InsA, InsL, a, l, 0);'#10'  IF InsConv THEN'#10,
    '    IF after # 0 THEN IF p < 0 THEN InsLo[MAXINS - 1] := InsL ELSE InsLo[MAXINS - 1] := p + l END'#10'    ELSIF p >= 0 THEN InsHi[MAXINS - 1] := p END;'#10'    RETURN'#10'  END;'#10'  k := InsN - 1;'#10'  IF k < 0 THEN RETURN END;'#10,
    '  IF after # 0 THEN'#10'    IF p < 0 THEN InsLo[k] := InsL ELSE InsLo[k] := p + l END'#10'  ELSIF p >= 0 THEN InsHi[k] := p END'#10'END CbInsBA;'#10#10'PROCEDURE CbInsConv(fa : ADDRESS; fl, fd : INTEGER; ta : ADDRESS; tl, td : INTEGER);'#10'BEGIN'#10,
    '  InsConv := TRUE;'#10'  InsConvF := fa; InsConvL := fl; InsConvT := ta; InsConvTL := tl;'#10'  IF (Cat(td) = CAT_FIG) OR (Cat(td) = CAT_FIGZ) OR (Cat(td) = CAT_ALL) THEN InsConvTL := -tl END;'#10,
    '  InsLo[MAXINS - 1] := 0; InsHi[MAXINS - 1] := InsL'#10'END CbInsConv;'#10#10'PROCEDURE InsMatch(k, pos : INTEGER) : BOOLEAN;'#10'VAR j : INTEGER;'#10'BEGIN'#10'  IF (pos < InsLo[k]) OR (pos + InsPL[k] > InsHi[k]) THEN RETURN FALSE END;'#10,
    '  IF InsMode[k] = 0 THEN RETURN TRUE END;'#10'  FOR j := 0 TO InsPL[k] - 1 DO'#10'    IF GB(InsA + pos + j) # GB(InsPA[k] + j) THEN RETURN FALSE END'#10'  END;'#10'  RETURN TRUE'#10'END InsMatch;'#10#10'PROCEDURE CbInsRun;'#10,
    'VAR pos, k, j, c, m : INTEGER; hit : BOOLEAN;'#10'BEGIN'#10'  IF InsConv THEN'#10'    FOR pos := InsLo[MAXINS - 1] TO InsHi[MAXINS - 1] - 1 DO'#10'      c := GB(InsA + pos);'#10'      FOR j := InsConvL - 1 TO 0 BY -1 DO'#10,
    '        IF GB(InsConvF + j) = c THEN'#10'          IF InsConvTL < 0 THEN m := GB(InsConvT) ELSIF j < InsConvTL THEN m := GB(InsConvT + j) ELSE m := 32 END;'#10'          PB(InsA + pos, m)'#10'        END'#10'      END'#10'    END'#10'  ELSE'#10,
    '    (* TRAILING : traite comme LEADING sur le texte retourne n''est pas pris en charge ; compte de droite a gauche *)'#10'    pos := 0;'#10'    WHILE pos < InsL DO'#10'      hit := FALSE; m := -1;'#10'      k := 0;'#10,
    '      WHILE (k < InsN) AND NOT hit DO'#10'        IF (InsMode[k] = 2) AND NOT InsLead[k] THEN'#10'        ELSIF (InsMode[k] = 3) AND InsDone[k] THEN'#10'        ELSIF InsMode[k] = 4 THEN'#10'        ELSIF InsMatch(k, pos) THEN'#10,
    '          hit := TRUE; m := k;'#10'          IF InsKind[k] = 0 THEN INC(InsCnt[k])'#10'          ELSE'#10'            FOR j := 0 TO InsPL[k] - 1 DO'#10'              IF InsBF[k] THEN PB(InsA + pos + j, GB(InsBA[k] + j MOD InsBL[k]))'#10,
    '              ELSIF j < InsBL[k] THEN PB(InsA + pos + j, GB(InsBA[k] + j)) END'#10'            END'#10'          END;'#10'          IF InsMode[k] = 3 THEN InsDone[k] := TRUE END'#10'        END;'#10'        INC(k)'#10'      END;'#10,
    '      (* LEADING : la suite est rompue des qu''une position de la zone n''est pas prise par la clause *)'#10'      FOR k := 0 TO InsN - 1 DO'#10,
    '        IF (InsMode[k] = 2) AND (k # m) AND (pos >= InsLo[k]) AND (pos < InsHi[k]) THEN InsLead[k] := FALSE END'#10'      END;'#10'      IF hit THEN pos := pos + InsPL[m] ELSE INC(pos) END'#10'    END;'#10'    (* TRAILING : de droite a gauche *)'#10,
    '    FOR k := 0 TO InsN - 1 DO'#10'      IF InsMode[k] = 4 THEN'#10'        pos := InsHi[k] - InsPL[k];'#10'        WHILE (pos >= InsLo[k]) AND InsMatch(k, pos) DO'#10'          IF InsKind[k] = 0 THEN INC(InsCnt[k])'#10'          ELSE'#10,
    '            FOR j := 0 TO InsPL[k] - 1 DO'#10'              IF InsBF[k] THEN PB(InsA + pos + j, GB(InsBA[k] + j MOD InsBL[k]))'#10'              ELSIF j < InsBL[k] THEN PB(InsA + pos + j, GB(InsBA[k] + j)) END'#10'            END'#10,
    '          END;'#10'          pos := pos - InsPL[k]'#10'        END'#10'      END'#10'    END;'#10'    FOR k := 0 TO InsN - 1 DO'#10'      IF InsKind[k] = 0 THEN'#10,
    '        CbPush(InsCA[k], InsCL[k], InsCD[k]); CbPushI(InsCnt[k]); CbAdd; CbPop(InsCA[k], InsCL[k], InsCD[k], 0)'#10'      END'#10'    END'#10'  END;'#10'  IF InsNum THEN CbMove(InsA, InsL, CAT_X, InsOA, InsOL, InsOD) END'#10'END CbInsRun;'#10#10,
    '(* ---------------- fichiers ---------------- *)'#10#10'CONST'#10'#IF DOS'#10'  MAXF = 24; MAXK = 4;'#10'#ELSE'#10'  MAXF = 64; MAXK = 8;'#10'#END'#10'  ORG_LINE = 0; ORG_SEQ = 1; ORG_REL = 2; ORG_IDX = 3;'#10'  ACC_SEQ = 0; ACC_RANDOM = 1; ACC_DYN = 2;'#10,
    '  BUFSZ = 1024;'#10#10'VAR'#10'  FOrg, FAcc, FMax, FMin, FFlags, FNameL, FSelL, FMode, FHandle : ARRAY [0..MAXF] OF INTEGER;'#10'  FRec, FNameA, FSelA, FStatA, FRelA, FVarA, FBuf : ARRAY [0..MAXF] OF ADDRESS;'#10,
    '  FRelL, FRelD, FVarL, FVarD, FBPos, FBLen, FRecLen, FCode : ARRAY [0..MAXF] OF INTEGER;'#10'  FEof, FMissing, FLineOpen, FHasCur, FPending, FWriting : ARRAY [0..MAXF] OF BOOLEAN;'#10,
    '  FLastPos, FCurSlot, FNSlots, FCurK, FCurI, FKeyN : ARRAY [0..MAXF] OF INTEGER;'#10'  FKOfs, FKLen, FKDup, FIdxN, FIdxCap : ARRAY [0..MAXF] OF ARRAY [0..MAXK] OF INTEGER;'#10'  FIdx : ARRAY [0..MAXF] OF ARRAY [0..MAXK] OF ADDRESS;'#10,
    '  FTmp : ADDRESS; FTmpL : INTEGER;'#10#10'PROCEDURE ChkF(f : INTEGER);'#10'BEGIN'#10'  IF (f < 1) OR (f > MAXF) THEN Error("trop de fichiers ouverts ou d'#130'clar'#130's") END'#10'END ChkF;'#10#10,
    'PROCEDURE CbFDef(f, org, acc : INTEGER; ra : ADDRESS; maxl, minl, flags : INTEGER; na : ADDRESS; nl : INTEGER; sa : ADDRESS; sl : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  ChkF(f);'#10,
    '  FOrg[f] := org; FAcc[f] := acc; FRec[f] := ra; FMax[f] := maxl; FMin[f] := minl; FFlags[f] := flags;'#10'  FNameA[f] := na; FNameL[f] := nl; FSelA[f] := sa; FSelL[f] := sl;'#10,
    '  FMode[f] := 0; FHandle[f] := -1; FStatA[f] := NIL; FRelA[f] := NIL; FVarA[f] := NIL;'#10'  FKeyN[f] := 0; FCode[f] := 0;'#10'  FOR k := 0 TO MAXK DO FIdx[f][k] := NIL; FIdxN[f][k] := 0; FIdxCap[f][k] := 0; FKLen[f][k] := 0 END;'#10,
    '  IF maxl + 1 > FTmpL THEN'#10'    IF FTmp # NIL THEN CbFree(FTmp, FTmpL) END;'#10'    FTmpL := maxl + 1;'#10'    FTmp := CbAlloc(FTmpL)'#10'  END'#10'END CbFDef;'#10#10'PROCEDURE CbFKey(f, k, ofs, len, dup : INTEGER);'#10'BEGIN'#10'  ChkF(f);'#10,
    '  IF (k < 0) OR (k > MAXK) THEN RETURN END;'#10'  FKOfs[f][k] := ofs; FKLen[f][k] := len; FKDup[f][k] := dup;'#10'  IF k + 1 > FKeyN[f] THEN FKeyN[f] := k + 1 END'#10'END CbFKey;'#10#10'PROCEDURE CbFStat(f : INTEGER; a : ADDRESS);'#10'BEGIN'#10,
    '  ChkF(f); FStatA[f] := a'#10'END CbFStat;'#10#10'PROCEDURE CbFRelKey(f : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  ChkF(f); FRelA[f] := a; FRelL[f] := l; FRelD[f] := d'#10'END CbFRelKey;'#10#10,
    'PROCEDURE CbFVar(f : INTEGER; a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  ChkF(f); FVarA[f] := a; FVarL[f] := l; FVarD[f] := d'#10'END CbFVar;'#10#10'PROCEDURE CodeText(c : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER);'#10'BEGIN'#10'  CASE c OF'#10,
    '    10 : SAppend(s, n, "fin du fichier")'#10'  | 21 : SAppend(s, n, "erreur de s'#130'quence des cl'#130's")'#10'  | 22 : SAppend(s, n, "cl'#130' en double")'#10'  | 23 : SAppend(s, n, "enregistrement introuvable")'#10,
    '  | 24 : SAppend(s, n, "hors des limites du fichier")'#10'  | 30 : SAppend(s, n, "erreur permanente")'#10'  | 35 : SAppend(s, n, "fichier introuvable")'#10'  | 37 : SAppend(s, n, "ouverture impossible dans ce mode")'#10,
    '  | 41 : SAppend(s, n, "fichier d'#130'j'#133' ouvert")'#10'  | 42 : SAppend(s, n, "fichier non ouvert")'#10'  | 43 : SAppend(s, n, "pas d''enregistrement courant")'#10'  | 44 : SAppend(s, n, "longueur d''enregistrement incorrecte")'#10,
    '  | 46 : SAppend(s, n, "lecture apr'#138's la fin du fichier")'#10'  | 47 : SAppend(s, n, "fichier non ouvert en lecture")'#10'  | 48 : SAppend(s, n, "fichier non ouvert en '#130'criture")'#10,
    '  | 49 : SAppend(s, n, "fichier non ouvert en mise '#133' jour")'#10'  ELSE SAppend(s, n, "erreur d''entr'#130'e-sortie")'#10'  END'#10'END CodeText;'#10#10'(* fin d''une operation : code d''etat, resultat 0 bien, 1 fin, 2 cle, 3 erreur *)'#10,
    'PROCEDURE Done(f, code, flags : INTEGER) : INTEGER;'#10'VAR r, n : INTEGER; s : Str; ok : BOOLEAN;'#10'BEGIN'#10'  FCode[f] := code;'#10'  IF FStatA[f] # NIL THEN PB(FStatA[f], 48 + code DIV 10); PB(FStatA[f] + 1, 48 + code MOD 10) END;'#10,
    '  IF code < 10 THEN RETURN 0'#10'  ELSIF code < 20 THEN r := 1'#10'  ELSIF code < 30 THEN r := 2'#10'  ELSE r := 3 END;'#10,
    '  ok := (FStatA[f] # NIL) OR (flags DIV 4 MOD 2 = 1) OR ((r = 1) AND ODD(flags)) OR ((r = 2) AND (flags DIV 2 MOD 2 = 1));'#10'  IF NOT ok THEN'#10'    n := 0;'#10'    SAppend(s, n, "fichier ");'#10'    SAppendMem(s, n, FSelA[f], FSelL[f]);'#10,
    '    SAppend(s, n, " : code d'''#130'tat ");'#10'    SAppendInt(s, n, code DIV 10); SAppendInt(s, n, code MOD 10);'#10'    SAppend(s, n, " (");'#10'    CodeText(code, s, n);'#10'    SAppend(s, n, ")");'#10'    Fail(s)'#10'  END;'#10'  RETURN r'#10'END Done;'#10#10,
    'PROCEDURE FileName(f : INTEGER; na : ADDRESS; nl : INTEGER; VAR nm : ARRAY OF CHAR);'#10'VAR i, k : INTEGER; dd : ARRAY [0..127] OF CHAR; v : ARRAY [0..255] OF CHAR;'#10'BEGIN'#10'  IF na = NIL THEN na := FNameA[f]; nl := FNameL[f] END;'#10,
    '  k := 0;'#10'  FOR i := 0 TO nl - 1 DO'#10'    IF (k < INTEGER(HIGH(nm))) THEN nm[k] := CHR(GB(na + i)); INC(k) END'#10'  END;'#10'  WHILE (k > 0) AND (nm[k - 1] = '' '') DO DEC(k) END;'#10'  i := 0;'#10'  WHILE (i < k) AND (nm[i] = '' '') DO INC(i) END;'#10,
    '  IF i > 0 THEN'#10'    FOR nl := i TO k - 1 DO nm[nl - i] := nm[nl] END;'#10'    k := k - i'#10'  END;'#10'  nm[k] := 0C;'#10'  (* variable d''environnement DD_nom ou dd_nom *)'#10'  k := 0; SAppend(dd, k, "DD_"); SAppend(dd, k, nm);'#10,
    '  IF GetEnv(dd, v) AND (v[0] # 0C) THEN k := 0; SAppend(nm, k, v) END'#10'END FileName;'#10#10'PROCEDURE RawRead(f : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR got, k : INTEGER;'#10'BEGIN'#10'  got := 0;'#10'  WHILE got < n DO'#10,
    '    IF FBPos[f] >= FBLen[f] THEN'#10'      IF FBuf[f] = NIL THEN'#10'        k := OsRead(FHandle[f], a + got, n - got);'#10'        IF k <= 0 THEN RETURN got END;'#10'        got := got + k'#10'      ELSE'#10,
    '        FBLen[f] := OsRead(FHandle[f], FBuf[f], BUFSZ);'#10'        FBPos[f] := 0;'#10'        IF FBLen[f] <= 0 THEN FBLen[f] := 0; RETURN got END'#10'      END'#10'    ELSE'#10'      PB(a + got, GB(FBuf[f] + FBPos[f]));'#10,
    '      INC(FBPos[f]); INC(got)'#10'    END'#10'  END;'#10'  RETURN got'#10'END RawRead;'#10#10'PROCEDURE Flush(f : INTEGER);'#10'BEGIN'#10'  IF FWriting[f] AND (FBuf[f] # NIL) AND (FBLen[f] > 0) THEN'#10,
    '    IF OsWrite(FHandle[f], FBuf[f], FBLen[f]) # FBLen[f] THEN END;'#10'    FBLen[f] := 0'#10'  END'#10'END Flush;'#10#10'PROCEDURE RawWrite(f : INTEGER; a : ADDRESS; n : INTEGER) : BOOLEAN;'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  IF (FBuf[f] = NIL) OR NOT FWriting[f] THEN RETURN OsWrite(FHandle[f], a, n) = n END;'#10'  FOR i := 0 TO n - 1 DO'#10'    IF FBLen[f] >= BUFSZ THEN Flush(f) END;'#10'    PB(FBuf[f] + FBLen[f], GB(a + i));'#10'    INC(FBLen[f])'#10'  END;'#10,
    '  RETURN TRUE'#10'END RawWrite;'#10#10'PROCEDURE WriteEol(f : INTEGER);'#10'VAR e : ARRAY [0..1] OF CHAR;'#10'BEGIN'#10'#IF LINUX'#10'  e[0] := CHR(10);'#10'  IF RawWrite(f, ADR(e), 1) THEN END'#10'#ELSE'#10'  e[0] := CHR(13); e[1] := CHR(10);'#10,
    '  IF RawWrite(f, ADR(e), 2) THEN END'#10'#END'#10'END WriteEol;'#10#10'(* ---- index en memoire (fichiers INDEXED) : entrees [cle][emplacement] triees ---- *)'#10#10'PROCEDURE ESize(f, k : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN FKLen[f][k] + 4'#10,
    'END ESize;'#10#10'PROCEDURE EAddr(f, k, i : INTEGER) : ADDRESS;'#10'BEGIN'#10'  RETURN FIdx[f][k] + i * ESize(f, k)'#10'END EAddr;'#10#10'PROCEDURE ESlot(f, k, i : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN Peek(EAddr(f, k, i) + FKLen[f][k])'#10'END ESlot;'#10#10,
    'PROCEDURE KCmp(a, b : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR i, x, y : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO n - 1 DO'#10'    x := GB(a + i); y := GB(b + i);'#10'    IF x # y THEN IF x < y THEN RETURN -1 ELSE RETURN 1 END END'#10'  END;'#10'  RETURN 0'#10,
    'END KCmp;'#10#10'(* premiere position dont la cle est >= key (slot : departage les doublons, -1 : premier) *)'#10'PROCEDURE ELower(f, k : INTEGER; key : ADDRESS; slot : INTEGER) : INTEGER;'#10'VAR lo, hi, mid, c : INTEGER;'#10'BEGIN'#10,
    '  lo := 0; hi := FIdxN[f][k];'#10'  WHILE lo < hi DO'#10'    mid := (lo + hi) DIV 2;'#10'    c := KCmp(EAddr(f, k, mid), key, FKLen[f][k]);'#10'    IF (c = 0) AND (slot >= 0) THEN'#10,
    '      IF ESlot(f, k, mid) < slot THEN c := -1 ELSIF ESlot(f, k, mid) > slot THEN c := 1 END'#10'    END;'#10'    IF c < 0 THEN lo := mid + 1 ELSE hi := mid END'#10'  END;'#10'  RETURN lo'#10'END ELower;'#10#10,
    'PROCEDURE EUpper(f, k : INTEGER; key : ADDRESS) : INTEGER;'#10'VAR lo, hi, mid : INTEGER;'#10'BEGIN'#10'  lo := 0; hi := FIdxN[f][k];'#10'  WHILE lo < hi DO'#10'    mid := (lo + hi) DIV 2;'#10,
    '    IF KCmp(EAddr(f, k, mid), key, FKLen[f][k]) <= 0 THEN lo := mid + 1 ELSE hi := mid END'#10'  END;'#10'  RETURN lo'#10'END EUpper;'#10#10'PROCEDURE EInsert(f, k : INTEGER; key : ADDRESS; slot : INTEGER);'#10'VAR p, es, nc : INTEGER; na : ADDRESS;'#10,
    'BEGIN'#10'  es := ESize(f, k);'#10'  IF FIdxN[f][k] >= FIdxCap[f][k] THEN'#10'    nc := FIdxCap[f][k] * 2;'#10'    IF nc < 64 THEN nc := 64 END;'#10'#IF DOS'#10'    IF nc * es > 65000 THEN nc := 65000 DIV es END;'#10,
    '    IF nc <= FIdxN[f][k] THEN Error("index trop grand pour MS-DOS (fichier INDEXED)") END;'#10'#END'#10'    na := CbAlloc(nc * es);'#10'    IF FIdx[f][k] # NIL THEN'#10'      Copy(na, FIdx[f][k], FIdxN[f][k] * es);'#10,
    '      CbFree(FIdx[f][k], FIdxCap[f][k] * es)'#10'    END;'#10'    FIdx[f][k] := na; FIdxCap[f][k] := nc'#10'  END;'#10'  p := ELower(f, k, key, slot);'#10,
    '  IF p < FIdxN[f][k] THEN MemMove(EAddr(f, k, p + 1), EAddr(f, k, p), CARDINAL((FIdxN[f][k] - p) * es)) END;'#10'  Copy(EAddr(f, k, p), key, FKLen[f][k]);'#10'  Poke(EAddr(f, k, p) + FKLen[f][k], slot);'#10'  INC(FIdxN[f][k]);'#10,
    '  IF (FCurK[f] = k) AND (p <= FCurI[f]) AND FHasCur[f] THEN INC(FCurI[f]) END'#10'END EInsert;'#10#10'PROCEDURE ERemove(f, k : INTEGER; key : ADDRESS; slot : INTEGER);'#10'VAR p, es : INTEGER;'#10'BEGIN'#10'  es := ESize(f, k);'#10,
    '  p := ELower(f, k, key, slot);'#10'  IF (p < FIdxN[f][k]) AND (ESlot(f, k, p) = slot) THEN'#10'    IF p < FIdxN[f][k] - 1 THEN MemMove(EAddr(f, k, p), EAddr(f, k, p + 1), CARDINAL((FIdxN[f][k] - p - 1) * es)) END;'#10'    DEC(FIdxN[f][k]);'#10,
    '    IF (FCurK[f] = k) AND (p < FCurI[f]) THEN DEC(FCurI[f]) END'#10'  END'#10'END ERemove;'#10#10'PROCEDURE SlotSize(f : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN FMax[f] + 1'#10'END SlotSize;'#10#10,
    'PROCEDURE ReadSlot(f, slot : INTEGER; dst : ADDRESS) : BOOLEAN;'#10'VAR fl : ARRAY [0..3] OF CHAR;'#10'BEGIN'#10'  IF (slot < 0) OR (slot >= FNSlots[f]) THEN RETURN FALSE END;'#10,
    '  IF OsSeek(FHandle[f], slot * SlotSize(f), 0) < 0 THEN RETURN FALSE END;'#10'  IF OsRead(FHandle[f], ADR(fl), 1) # 1 THEN RETURN FALSE END;'#10'  IF fl[0] # ''A'' THEN RETURN FALSE END;'#10'  RETURN OsRead(FHandle[f], dst, FMax[f]) = FMax[f]'#10,
    'END ReadSlot;'#10#10'PROCEDURE WriteSlot(f, slot : INTEGER; src : ADDRESS; active : BOOLEAN) : BOOLEAN;'#10'VAR fl : ARRAY [0..3] OF CHAR; i : INTEGER;'#10'BEGIN'#10'  IF slot > FNSlots[f] THEN'#10'    (* emplacements vides intermediaires *)'#10,
    '    FOR i := FNSlots[f] TO slot - 1 DO'#10'      IF NOT WriteSlot(f, i, FTmp, FALSE) THEN RETURN FALSE END'#10'    END'#10'  END;'#10'  IF OsSeek(FHandle[f], slot * SlotSize(f), 0) < 0 THEN RETURN FALSE END;'#10,
    '  IF active THEN fl[0] := ''A'' ELSE fl[0] := ''D'' END;'#10'  IF OsWrite(FHandle[f], ADR(fl), 1) # 1 THEN RETURN FALSE END;'#10'  IF OsWrite(FHandle[f], src, FMax[f]) # FMax[f] THEN RETURN FALSE END;'#10,
    '  IF slot >= FNSlots[f] THEN FNSlots[f] := slot + 1 END;'#10'  RETURN TRUE'#10'END WriteSlot;'#10#10'PROCEDURE SlotActive(f, slot : INTEGER) : BOOLEAN;'#10'VAR fl : ARRAY [0..3] OF CHAR;'#10'BEGIN'#10,
    '  IF (slot < 0) OR (slot >= FNSlots[f]) THEN RETURN FALSE END;'#10'  IF OsSeek(FHandle[f], slot * SlotSize(f), 0) < 0 THEN RETURN FALSE END;'#10'  IF OsRead(FHandle[f], ADR(fl), 1) # 1 THEN RETURN FALSE END;'#10'  RETURN fl[0] = ''A'''#10,
    'END SlotActive;'#10#10'PROCEDURE IdxAddAll(f, slot : INTEGER; rec : ADDRESS);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  FOR k := 0 TO FKeyN[f] - 1 DO'#10'    IF FKLen[f][k] > 0 THEN EInsert(f, k, rec + FKOfs[f][k], slot) END'#10'  END'#10'END IdxAddAll;'#10#10,
    'PROCEDURE IdxRemoveAll(f, slot : INTEGER; rec : ADDRESS);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  FOR k := 0 TO FKeyN[f] - 1 DO'#10'    IF FKLen[f][k] > 0 THEN ERemove(f, k, rec + FKOfs[f][k], slot) END'#10'  END'#10'END IdxRemoveAll;'#10#10,
    'PROCEDURE FreeIdx(f : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  FOR k := 0 TO MAXK DO'#10'    IF FIdx[f][k] # NIL THEN CbFree(FIdx[f][k], FIdxCap[f][k] * ESize(f, k)) END;'#10'    FIdx[f][k] := NIL; FIdxN[f][k] := 0; FIdxCap[f][k] := 0'#10'  END'#10,
    'END FreeIdx;'#10#10'PROCEDURE CountSlots(f : INTEGER);'#10'VAR e, s : INTEGER;'#10'BEGIN'#10'  e := OsSeek(FHandle[f], 0, 2);'#10'  IF e < 0 THEN e := 0 END;'#10'  FNSlots[f] := e DIV SlotSize(f);'#10'  s := 0;'#10'  IF FOrg[f] = ORG_IDX THEN'#10,
    '    WHILE s < FNSlots[f] DO'#10'      IF ReadSlot(f, s, FTmp) THEN IdxAddAll(f, s, FTmp) END;'#10'      INC(s)'#10'    END'#10'  END'#10'END CountSlots;'#10#10'PROCEDURE CbOpen(f, mode : INTEGER; na : ADDRESS; nl, flags : INTEGER) : INTEGER;'#10,
    'VAR nm : ARRAY [0..255] OF CHAR; h, om : INTEGER;'#10'BEGIN'#10'  ChkF(f);'#10'  IF FMode[f] # 0 THEN RETURN Done(f, 41, flags) END;'#10'  FileName(f, na, nl, nm);'#10,
    '  FMissing[f] := FALSE; FEof[f] := FALSE; FLineOpen[f] := FALSE; FHasCur[f] := FALSE; FPending[f] := FALSE;'#10'  FBPos[f] := 0; FBLen[f] := 0; FBuf[f] := NIL; FWriting[f] := FALSE;'#10,
    '  FCurSlot[f] := -1; FNSlots[f] := 0; FCurK[f] := 0; FCurI[f] := -1; FLastPos[f] := -1; FRecLen[f] := FMax[f];'#10'  IF (nm[0] = '':'') THEN'#10'    IF (nm[1] = ''K'') THEN FHandle[f] := 0 ELSE FHandle[f] := 1 END;'#10'    FMode[f] := mode;'#10,
    '    RETURN Done(f, 0, flags)'#10'  END;'#10'  CASE mode OF'#10'    1 : om := 0'#10'  | 2 : om := 1'#10'  | 3 : om := 3'#10'  ELSE'#10'    IF (FOrg[f] = ORG_LINE) OR (FOrg[f] = ORG_SEQ) THEN om := 2 ELSE om := 3 END'#10'  END;'#10'  h := OsOpen(nm, om);'#10,
    '  IF (h < 0) AND (mode # 2) THEN'#10'    IF ODD(FFlags[f]) OR (mode = 4) AND ODD(FFlags[f]) THEN'#10'      IF mode = 1 THEN'#10'        FMissing[f] := TRUE; FMode[f] := mode; FHandle[f] := -1;'#10'        RETURN Done(f, 5, flags)'#10'      END;'#10,
    '      h := OsOpen(nm, 1);'#10'      IF h >= 0 THEN OsClose(h); h := OsOpen(nm, om) END;'#10'      IF h < 0 THEN RETURN Done(f, 35, flags) END;'#10'      FHandle[f] := h; FMode[f] := mode;'#10,
    '      IF (FOrg[f] = ORG_REL) OR (FOrg[f] = ORG_IDX) THEN CountSlots(f) END;'#10'      RETURN Done(f, 5, flags)'#10'    END;'#10'    RETURN Done(f, 35, flags)'#10'  END;'#10'  IF h < 0 THEN RETURN Done(f, 37, flags) END;'#10'  FHandle[f] := h;'#10,
    '  FMode[f] := mode;'#10'  IF (FOrg[f] = ORG_REL) OR (FOrg[f] = ORG_IDX) THEN'#10'    IF mode # 2 THEN CountSlots(f) END'#10'  ELSIF mode # 3 THEN'#10'    FBuf[f] := CbAlloc(BUFSZ);'#10'    FWriting[f] := (mode = 2) OR (mode = 4)'#10'  END;'#10,
    '  RETURN Done(f, 0, flags)'#10'END CbOpen;'#10#10'PROCEDURE CbClose(f, flags : INTEGER) : INTEGER;'#10'BEGIN'#10'  ChkF(f);'#10'  IF FMode[f] = 0 THEN RETURN Done(f, 42, flags) END;'#10'  IF FHandle[f] > 1 THEN'#10'    IF FLineOpen[f] THEN WriteEol(f) END;'#10,
    '    Flush(f);'#10'    OsClose(FHandle[f])'#10'  END;'#10'  IF FBuf[f] # NIL THEN CbFree(FBuf[f], BUFSZ); FBuf[f] := NIL END;'#10'  FreeIdx(f);'#10'  FMode[f] := 0; FHandle[f] := -1;'#10'  RETURN Done(f, 0, flags)'#10'END CbClose;'#10#10,
    'PROCEDURE SetRecLen(f, n : INTEGER);'#10'BEGIN'#10'  FRecLen[f] := n;'#10'  IF FVarA[f] # NIL THEN CbPushI(n); CbPop(FVarA[f], FVarL[f], FVarD[f], 0) END'#10'END SetRecLen;'#10#10'PROCEDURE RelKeyOf(f : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF FRelA[f] = NIL THEN RETURN FCurSlot[f] + 2 END;'#10'  RETURN CbInt(FRelA[f], FRelL[f], FRelD[f])'#10'END RelKeyOf;'#10#10'PROCEDURE SetRelKey(f, v : INTEGER);'#10'BEGIN'#10,
    '  IF FRelA[f] # NIL THEN CbPushI(v); CbPop(FRelA[f], FRelL[f], FRelD[f], 0) END'#10'END SetRelKey;'#10#10'PROCEDURE CbRead(f, how, kn, flags : INTEGER) : INTEGER;'#10'VAR n, c, s, p : INTEGER; b : ARRAY [0..3] OF CHAR; got : BOOLEAN;'#10'BEGIN'#10,
    '  ChkF(f);'#10'  IF FMode[f] = 0 THEN RETURN Done(f, 47, flags) END;'#10'  IF (FMode[f] # 1) AND (FMode[f] # 3) THEN RETURN Done(f, 47, flags) END;'#10,
    '  IF FMissing[f] THEN IF how = 2 THEN RETURN Done(f, 23, flags) END; RETURN Done(f, 10, flags) END;'#10'  CASE FOrg[f] OF'#10'    ORG_LINE :'#10'      IF FEof[f] THEN RETURN Done(f, 46, flags) END;'#10'      n := 0; got := FALSE;'#10'      LOOP'#10,
    '        IF RawRead(f, ADR(b), 1) # 1 THEN EXIT END;'#10'        IF b[0] = CHR(26) THEN EXIT END;'#10'        got := TRUE;'#10'        IF b[0] = CHR(10) THEN EXIT END;'#10'        IF b[0] # CHR(13) THEN'#10,
    '          IF n < FMax[f] THEN PB(FRec[f] + n, ORD(b[0])) END;'#10'          INC(n)'#10'        END'#10'      END;'#10'      IF NOT got THEN FEof[f] := TRUE; RETURN Done(f, 10, flags) END;'#10'      IF n > FMax[f] THEN n := FMax[f] END;'#10,
    '      Fill(FRec[f] + n, 32, FMax[f] - n);'#10'      SetRecLen(f, n);'#10'      FHasCur[f] := TRUE;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_SEQ :'#10'      IF FEof[f] THEN RETURN Done(f, 46, flags) END;'#10,
    '      IF FBuf[f] = NIL THEN FLastPos[f] := OsSeek(FHandle[f], 0, 1) END;'#10'      n := RawRead(f, FRec[f], FMax[f]);'#10'      IF n <= 0 THEN FEof[f] := TRUE; RETURN Done(f, 10, flags) END;'#10,
    '      IF n < FMax[f] THEN Fill(FRec[f] + n, 32, FMax[f] - n) END;'#10'      SetRecLen(f, FMax[f]);'#10'      FHasCur[f] := TRUE;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_REL :'#10'      IF (how = 2) OR (FAcc[f] = ACC_RANDOM) THEN'#10,
    '        s := RelKeyOf(f) - 1;'#10'        IF NOT ReadSlot(f, s, FRec[f]) THEN FHasCur[f] := FALSE; RETURN Done(f, 23, flags) END;'#10'        FCurSlot[f] := s'#10'      ELSE'#10'        IF FEof[f] THEN RETURN Done(f, 46, flags) END;'#10,
    '        s := FCurSlot[f] + 1;'#10'        IF FPending[f] THEN s := FCurSlot[f]; FPending[f] := FALSE END;'#10'        WHILE (s < FNSlots[f]) AND NOT SlotActive(f, s) DO INC(s) END;'#10,
    '        IF s >= FNSlots[f] THEN FEof[f] := TRUE; RETURN Done(f, 10, flags) END;'#10'        IF NOT ReadSlot(f, s, FRec[f]) THEN RETURN Done(f, 30, flags) END;'#10'        FCurSlot[f] := s;'#10'        SetRelKey(f, s + 1)'#10'      END;'#10,
    '      FHasCur[f] := TRUE;'#10'      SetRecLen(f, FMax[f]);'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_IDX :'#10'      IF (how = 2) OR (FAcc[f] = ACC_RANDOM) THEN'#10'        IF (kn < 0) OR (kn >= FKeyN[f]) THEN kn := 0 END;'#10,
    '        p := ELower(f, kn, FRec[f] + FKOfs[f][kn], -1);'#10'        IF (p >= FIdxN[f][kn]) OR (KCmp(EAddr(f, kn, p), FRec[f] + FKOfs[f][kn], FKLen[f][kn]) # 0) THEN'#10'          FHasCur[f] := FALSE; RETURN Done(f, 23, flags)'#10,
    '        END;'#10'        s := ESlot(f, kn, p);'#10'        FCurK[f] := kn; FCurI[f] := p'#10'      ELSE'#10'        IF FEof[f] THEN RETURN Done(f, 46, flags) END;'#10'        kn := FCurK[f];'#10,
    '        IF FPending[f] THEN p := FCurI[f]; FPending[f] := FALSE'#10'        ELSIF how = 1 THEN p := FCurI[f] - 1'#10'        ELSE p := FCurI[f] + 1 END;'#10,
    '        IF (p < 0) OR (p >= FIdxN[f][kn]) THEN FEof[f] := TRUE; RETURN Done(f, 10, flags) END;'#10'        s := ESlot(f, kn, p);'#10'        FCurI[f] := p'#10'      END;'#10,
    '      IF NOT ReadSlot(f, s, FRec[f]) THEN RETURN Done(f, 30, flags) END;'#10'      FCurSlot[f] := s;'#10'      FHasCur[f] := TRUE;'#10'      SetRecLen(f, FMax[f]);'#10'      RETURN Done(f, 0, flags)'#10'  ELSE'#10'    RETURN Done(f, 30, flags)'#10'  END'#10,
    'END CbRead;'#10#10'PROCEDURE CbWrite(f, len, adv, n, flags : INTEGER) : INTEGER;'#10'VAR i, s, k, p : INTEGER; ff : ARRAY [0..1] OF CHAR;'#10'BEGIN'#10'  ChkF(f);'#10'  IF FMode[f] = 0 THEN RETURN Done(f, 48, flags) END;'#10,
    '  IF FMode[f] = 1 THEN RETURN Done(f, 48, flags) END;'#10'  IF len > FMax[f] THEN len := FMax[f] END;'#10'  CASE FOrg[f] OF'#10'    ORG_LINE :'#10'      IF FMode[f] = 3 THEN RETURN Done(f, 48, flags) END;'#10,
    '      WHILE (len > 0) AND (GB(FRec[f] + len - 1) = 32) DO DEC(len) END;'#10'      ff[0] := CHR(12);'#10'      IF (adv = 2) OR (adv = 4) THEN'#10'        IF FLineOpen[f] THEN WriteEol(f) END;'#10,
    '        IF adv = 4 THEN IF RawWrite(f, ADR(ff), 1) THEN END'#10'        ELSE FOR i := 2 TO n DO WriteEol(f) END END;'#10'        IF RawWrite(f, FRec[f], len) THEN END;'#10'        FLineOpen[f] := TRUE'#10'      ELSE'#10,
    '        IF FLineOpen[f] THEN WriteEol(f) END;'#10'        IF RawWrite(f, FRec[f], len) THEN END;'#10'        FLineOpen[f] := FALSE;'#10'        IF adv = 1 THEN'#10,
    '          IF n <= 0 THEN FLineOpen[f] := TRUE ELSE FOR i := 1 TO n DO WriteEol(f) END END'#10'        ELSIF adv = 3 THEN WriteEol(f); IF RawWrite(f, ADR(ff), 1) THEN END'#10'        ELSE WriteEol(f) END'#10'      END;'#10,
    '      RETURN Done(f, 0, flags)'#10'  | ORG_SEQ :'#10'      IF FMode[f] = 3 THEN RETURN Done(f, 48, flags) END;'#10'      IF NOT RawWrite(f, FRec[f], FMax[f]) THEN RETURN Done(f, 30, flags) END;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_REL :'#10,
    '      IF (FAcc[f] = ACC_SEQ) AND (FMode[f] # 3) THEN'#10'        s := FNSlots[f];'#10'        SetRelKey(f, s + 1)'#10'      ELSE'#10'        s := RelKeyOf(f) - 1;'#10'        IF s < 0 THEN RETURN Done(f, 24, flags) END;'#10,
    '        IF SlotActive(f, s) THEN RETURN Done(f, 22, flags) END'#10'      END;'#10'      IF NOT WriteSlot(f, s, FRec[f], TRUE) THEN RETURN Done(f, 30, flags) END;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_IDX :'#10,
    '      p := ELower(f, 0, FRec[f] + FKOfs[f][0], -1);'#10'      IF (p < FIdxN[f][0]) AND (KCmp(EAddr(f, 0, p), FRec[f] + FKOfs[f][0], FKLen[f][0]) = 0) THEN RETURN Done(f, 22, flags) END;'#10,
    '      IF (FAcc[f] = ACC_SEQ) AND (FMode[f] = 2) AND (p < FIdxN[f][0]) THEN RETURN Done(f, 21, flags) END;'#10'      FOR k := 1 TO FKeyN[f] - 1 DO'#10'        IF (FKLen[f][k] > 0) AND (FKDup[f][k] = 0) THEN'#10,
    '          p := ELower(f, k, FRec[f] + FKOfs[f][k], -1);'#10'          IF (p < FIdxN[f][k]) AND (KCmp(EAddr(f, k, p), FRec[f] + FKOfs[f][k], FKLen[f][k]) = 0) THEN RETURN Done(f, 22, flags) END'#10'        END'#10'      END;'#10,
    '      s := FNSlots[f];'#10'      IF NOT WriteSlot(f, s, FRec[f], TRUE) THEN RETURN Done(f, 30, flags) END;'#10'      IdxAddAll(f, s, FRec[f]);'#10'      RETURN Done(f, 0, flags)'#10'  ELSE'#10'    RETURN Done(f, 30, flags)'#10'  END'#10'END CbWrite;'#10#10,
    'PROCEDURE CbRewrite(f, len, flags : INTEGER) : INTEGER;'#10'VAR s, p, k : INTEGER;'#10'BEGIN'#10'  ChkF(f);'#10'  IF FMode[f] # 3 THEN RETURN Done(f, 49, flags) END;'#10'  CASE FOrg[f] OF'#10'    ORG_SEQ, ORG_LINE :'#10,
    '      IF NOT FHasCur[f] OR (FLastPos[f] < 0) THEN RETURN Done(f, 43, flags) END;'#10'      IF FOrg[f] = ORG_LINE THEN RETURN Done(f, 30, flags) END;'#10'      IF OsSeek(FHandle[f], FLastPos[f], 0) < 0 THEN RETURN Done(f, 30, flags) END;'#10,
    '      IF OsWrite(FHandle[f], FRec[f], FMax[f]) # FMax[f] THEN RETURN Done(f, 30, flags) END;'#10'      FHasCur[f] := FALSE;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_REL :'#10'      IF FAcc[f] = ACC_SEQ THEN'#10,
    '        IF NOT FHasCur[f] THEN RETURN Done(f, 43, flags) END;'#10'        s := FCurSlot[f]'#10'      ELSE s := RelKeyOf(f) - 1 END;'#10'      IF NOT SlotActive(f, s) THEN RETURN Done(f, 23, flags) END;'#10,
    '      IF NOT WriteSlot(f, s, FRec[f], TRUE) THEN RETURN Done(f, 30, flags) END;'#10'      RETURN Done(f, 0, flags)'#10'  | ORG_IDX :'#10'      p := ELower(f, 0, FRec[f] + FKOfs[f][0], -1);'#10,
    '      IF (p >= FIdxN[f][0]) OR (KCmp(EAddr(f, 0, p), FRec[f] + FKOfs[f][0], FKLen[f][0]) # 0) THEN RETURN Done(f, 23, flags) END;'#10'      s := ESlot(f, 0, p);'#10'      IF NOT ReadSlot(f, s, FTmp) THEN RETURN Done(f, 30, flags) END;'#10,
    '      FOR k := 1 TO FKeyN[f] - 1 DO'#10'        IF (FKLen[f][k] > 0) AND (FKDup[f][k] = 0) THEN'#10'          p := ELower(f, k, FRec[f] + FKOfs[f][k], -1);'#10,
    '          IF (p < FIdxN[f][k]) AND (KCmp(EAddr(f, k, p), FRec[f] + FKOfs[f][k], FKLen[f][k]) = 0) AND (ESlot(f, k, p) # s) THEN RETURN Done(f, 22, flags) END'#10'        END'#10'      END;'#10'      FOR k := 1 TO FKeyN[f] - 1 DO'#10,
    '        IF FKLen[f][k] > 0 THEN ERemove(f, k, FTmp + FKOfs[f][k], s); EInsert(f, k, FRec[f] + FKOfs[f][k], s) END'#10'      END;'#10'      IF NOT WriteSlot(f, s, FRec[f], TRUE) THEN RETURN Done(f, 30, flags) END;'#10,
    '      RETURN Done(f, 0, flags)'#10'  ELSE'#10'    RETURN Done(f, 30, flags)'#10'  END'#10'END CbRewrite;'#10#10'PROCEDURE CbDelete(f, flags : INTEGER) : INTEGER;'#10'VAR s, p : INTEGER;'#10'BEGIN'#10'  ChkF(f);'#10,
    '  IF FMode[f] # 3 THEN RETURN Done(f, 49, flags) END;'#10'  IF FOrg[f] = ORG_REL THEN'#10'    IF FAcc[f] = ACC_SEQ THEN'#10'      IF NOT FHasCur[f] THEN RETURN Done(f, 43, flags) END;'#10'      s := FCurSlot[f]'#10'    ELSE s := RelKeyOf(f) - 1 END;'#10,
    '    IF NOT SlotActive(f, s) THEN RETURN Done(f, 23, flags) END;'#10'    IF NOT WriteSlot(f, s, FTmp, FALSE) THEN RETURN Done(f, 30, flags) END;'#10'    FHasCur[f] := FALSE;'#10'    RETURN Done(f, 0, flags)'#10'  ELSIF FOrg[f] = ORG_IDX THEN'#10,
    '    p := ELower(f, 0, FRec[f] + FKOfs[f][0], -1);'#10'    IF (p >= FIdxN[f][0]) OR (KCmp(EAddr(f, 0, p), FRec[f] + FKOfs[f][0], FKLen[f][0]) # 0) THEN RETURN Done(f, 23, flags) END;'#10'    s := ESlot(f, 0, p);'#10,
    '    IF NOT ReadSlot(f, s, FTmp) THEN RETURN Done(f, 30, flags) END;'#10'    IdxRemoveAll(f, s, FTmp);'#10'    IF NOT WriteSlot(f, s, FTmp, FALSE) THEN RETURN Done(f, 30, flags) END;'#10'    FHasCur[f] := FALSE;'#10'    RETURN Done(f, 0, flags)'#10,
    '  END;'#10'  RETURN Done(f, 30, flags)'#10'END CbDelete;'#10#10'PROCEDURE CbStartF(f, kn, rel, flags : INTEGER) : INTEGER;'#10'VAR p, s, n : INTEGER; key : ADDRESS;'#10'BEGIN'#10'  ChkF(f);'#10,
    '  IF (FMode[f] # 1) AND (FMode[f] # 3) THEN RETURN Done(f, 47, flags) END;'#10'  FEof[f] := FALSE;'#10'  IF FOrg[f] = ORG_REL THEN'#10'    s := RelKeyOf(f) - 1;'#10'    CASE rel OF'#10,
    '      0 : IF NOT SlotActive(f, s) THEN RETURN Done(f, 23, flags) END'#10'    | 1, 2 :'#10'        IF rel = 1 THEN INC(s) END;'#10'        IF s < 0 THEN s := 0 END;'#10'        WHILE (s < FNSlots[f]) AND NOT SlotActive(f, s) DO INC(s) END;'#10,
    '        IF s >= FNSlots[f] THEN RETURN Done(f, 23, flags) END'#10'    | 5 : s := 0'#10'    ELSE'#10'      IF rel = 3 THEN DEC(s) END;'#10'      WHILE (s >= 0) AND NOT SlotActive(f, s) DO DEC(s) END;'#10,
    '      IF s < 0 THEN RETURN Done(f, 23, flags) END'#10'    END;'#10'    FCurSlot[f] := s; FPending[f] := TRUE;'#10'    RETURN Done(f, 0, flags)'#10'  END;'#10'  IF FOrg[f] # ORG_IDX THEN RETURN Done(f, 30, flags) END;'#10,
    '  IF (kn < 0) OR (kn >= FKeyN[f]) THEN kn := 0 END;'#10'  key := FRec[f] + FKOfs[f][kn];'#10'  n := FIdxN[f][kn];'#10'  CASE rel OF'#10'    0 : p := ELower(f, kn, key, -1);'#10,
    '        IF (p >= n) OR (KCmp(EAddr(f, kn, p), key, FKLen[f][kn]) # 0) THEN RETURN Done(f, 23, flags) END'#10'  | 1 : p := EUpper(f, kn, key)'#10'  | 2 : p := ELower(f, kn, key, -1)'#10'  | 3 : p := ELower(f, kn, key, -1) - 1'#10,
    '  | 4 : p := EUpper(f, kn, key) - 1'#10'  | 5 : p := 0'#10'  ELSE p := n - 1'#10'  END;'#10'  IF (p < 0) OR (p >= n) THEN RETURN Done(f, 23, flags) END;'#10'  FCurK[f] := kn; FCurI[f] := p; FPending[f] := TRUE; FHasCur[f] := TRUE;'#10,
    '  RETURN Done(f, 0, flags)'#10'END CbStartF;'#10#10'PROCEDURE CbIoOk(f : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN FCode[f] < 10'#10'END CbIoOk;'#10#10'PROCEDURE CbRecLen(f : INTEGER) : INTEGER;'#10'BEGIN'#10'  RETURN FRecLen[f]'#10'END CbRecLen;'#10#10,
    '(* ---------------- SORT, MERGE ---------------- *)'#10#10'VAR'#10'  SrtF, SrtLen, SrtN, SrtCap, SrtPos, SrtKN : INTEGER;'#10'  SrtTab : ADDRESS;'#10'  SKOfs, SKLen, SKD, SKAsc : ARRAY [0..15] OF INTEGER;'#10,
    '  TblA : ADDRESS; TblN, TblSize : INTEGER; TblMode : BOOLEAN;'#10#10'PROCEDURE SPtr(i : INTEGER) : ADDRESS;'#10'BEGIN'#10'  RETURN CAST(ADDRESS, Peek(SrtTab + i * 4))'#10'END SPtr;'#10#10'PROCEDURE SAdd(src : ADDRESS; len : INTEGER);'#10,
    'VAR p, nt : ADDRESS; nc : INTEGER;'#10'BEGIN'#10'  IF SrtN >= SrtCap THEN'#10'    nc := SrtCap * 2; IF nc < 256 THEN nc := 256 END;'#10'#IF DOS'#10'    IF nc > 16000 THEN nc := 16000 END;'#10,
    '    IF nc <= SrtN THEN Error("trop d''enregistrements '#133' trier pour MS-DOS (16000 au plus)") END;'#10'#END'#10'    nt := CbAlloc(nc * 4);'#10'    IF SrtTab # NIL THEN Copy(nt, SrtTab, SrtN * 4); CbFree(SrtTab, SrtCap * 4) END;'#10,
    '    SrtTab := nt; SrtCap := nc'#10'  END;'#10'  p := CbAlloc(SrtLen);'#10'  IF len > SrtLen THEN len := SrtLen END;'#10'  Copy(p, src, len);'#10'  IF len < SrtLen THEN Fill(p + len, 32, SrtLen - len) END;'#10'  Poke(SrtTab + SrtN * 4, CAST(INTEGER, p));'#10,
    '  INC(SrtN)'#10'END SAdd;'#10#10'PROCEDURE CbSrtNew(f : INTEGER);'#10'BEGIN'#10'  ChkF(f);'#10'  SrtF := f; SrtLen := FMax[f]; SrtN := 0; SrtPos := 0; SrtKN := 0; TblMode := FALSE;'#10'  IF SrtTab # NIL THEN CbFree(SrtTab, SrtCap * 4) END;'#10,
    '  SrtTab := NIL; SrtCap := 0;'#10'  Poke(CbSp + 8, 0)'#10'END CbSrtNew;'#10#10'PROCEDURE CbSrtKey(ofs, len, d, asc : INTEGER);'#10'BEGIN'#10,
    '  IF SrtKN < 16 THEN SKOfs[SrtKN] := ofs; SKLen[SrtKN] := len; SKD[SrtKN] := d; SKAsc[SrtKN] := asc; INC(SrtKN) END'#10'END CbSrtKey;'#10#10'PROCEDURE CbSrtUsing(g : INTEGER);'#10'BEGIN'#10'  IF CbOpen(g, 1, NIL, 0, 0) # 0 THEN RETURN END;'#10,
    '  WHILE CbRead(g, 0, 0, 1) = 0 DO SAdd(FRec[g], FRecLen[g]) END;'#10'  IF CbClose(g, 0) # 0 THEN END'#10'END CbSrtUsing;'#10#10'PROCEDURE CbRelease(f, len : INTEGER);'#10'BEGIN'#10'  SAdd(FRec[f], len)'#10'END CbRelease;'#10#10,
    'PROCEDURE RecCmp(a, b : ADDRESS) : INTEGER;'#10'VAR k, c : INTEGER;'#10'BEGIN'#10'  IF SrtKN = 0 THEN RETURN KCmp(a, b, SrtLen) END;'#10'  FOR k := 0 TO SrtKN - 1 DO'#10'    c := CbCmp(a + SKOfs[k], SKLen[k], SKD[k], b + SKOfs[k], SKLen[k], SKD[k]);'#10,
    '    IF c # 0 THEN IF SKAsc[k] = 0 THEN RETURN -c END; RETURN c END'#10'  END;'#10'  RETURN 0'#10'END RecCmp;'#10#10'(* tri par fusion (stable) de la table des pointeurs *)'#10'PROCEDURE SortTab;'#10,
    'VAR tmp : ADDRESS; w, lo, mid, hi, i, j, k : INTEGER; pa, pb : ADDRESS;'#10'BEGIN'#10'  IF SrtN < 2 THEN RETURN END;'#10'  tmp := CbAlloc(SrtN * 4);'#10'  w := 1;'#10'  WHILE w < SrtN DO'#10'    lo := 0;'#10'    WHILE lo < SrtN DO'#10,
    '      mid := lo + w; IF mid > SrtN THEN mid := SrtN END;'#10'      hi := lo + 2 * w; IF hi > SrtN THEN hi := SrtN END;'#10'      i := lo; j := mid; k := lo;'#10'      WHILE (i < mid) OR (j < hi) DO'#10,
    '        IF (i < mid) AND ((j >= hi) OR (RecCmp(SPtr(i), SPtr(j)) <= 0)) THEN'#10'          Poke(tmp + k * 4, Peek(SrtTab + i * 4)); INC(i)'#10'        ELSE'#10'          Poke(tmp + k * 4, Peek(SrtTab + j * 4)); INC(j)'#10'        END;'#10,
    '        INC(k)'#10'      END;'#10'      lo := hi'#10'    END;'#10'    Copy(SrtTab, tmp, SrtN * 4);'#10'    w := w * 2'#10'  END;'#10'  CbFree(tmp, SrtN * 4)'#10'END SortTab;'#10#10'PROCEDURE CbSrtRun;'#10'BEGIN'#10'  SortTab;'#10'  SrtPos := 0'#10'END CbSrtRun;'#10#10,
    'PROCEDURE CbSrtGiving(g : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  IF CbOpen(g, 2, NIL, 0, 0) # 0 THEN RETURN END;'#10'  FOR i := 0 TO SrtN - 1 DO'#10'    Fill(FRec[g], 32, FMax[g]);'#10,
    '    IF SrtLen < FMax[g] THEN Copy(FRec[g], SPtr(i), SrtLen) ELSE Copy(FRec[g], SPtr(i), FMax[g]) END;'#10'    IF CbWrite(g, FMax[g], 0, 0, 0) # 0 THEN END'#10'  END;'#10'  IF CbClose(g, 0) # 0 THEN END'#10'END CbSrtGiving;'#10#10,
    'PROCEDURE CbReturn(f, flags : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF SrtPos >= SrtN THEN'#10'    FCode[f] := 10;'#10'    IF NOT ODD(flags) THEN Error("RETURN : fin des enregistrements tri'#130's sans AT END") END;'#10'    RETURN 1'#10'  END;'#10,
    '  Copy(FRec[f], SPtr(SrtPos), SrtLen);'#10'  INC(SrtPos);'#10'  FCode[f] := 0;'#10'  RETURN 0'#10'END CbReturn;'#10#10'PROCEDURE CbSrtEnd;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  FOR i := 0 TO SrtN - 1 DO CbFree(SPtr(i), SrtLen) END;'#10,
    '  IF SrtTab # NIL THEN CbFree(SrtTab, SrtCap * 4) END;'#10'  SrtTab := NIL; SrtN := 0; SrtCap := 0'#10'END CbSrtEnd;'#10#10'PROCEDURE CbSrtTbl(a : ADDRESS; n, size : INTEGER);'#10'BEGIN'#10'  IF SrtTab # NIL THEN CbFree(SrtTab, SrtCap * 4) END;'#10,
    '  SrtTab := NIL; SrtCap := 0; SrtN := 0; SrtKN := 0;'#10'  TblA := a; TblN := n; TblSize := size; SrtLen := size; TblMode := TRUE'#10'END CbSrtTbl;'#10#10'PROCEDURE CbSrtTblRun;'#10'VAR i : INTEGER;'#10'BEGIN'#10,
    '  FOR i := 0 TO TblN - 1 DO SAdd(TblA + i * TblSize, TblSize) END;'#10'  SortTab;'#10'  FOR i := 0 TO TblN - 1 DO Copy(TblA + i * TblSize, SPtr(i), TblSize) END;'#10'  CbSrtEnd;'#10'  TblMode := FALSE'#10'END CbSrtTblRun;'#10#10,
    '(* ---------------- fonctions intrinseques ---------------- *)'#10#10'CONST'#10'#IF DOS'#10'  MAXARG = 40; NRING = 8;'#10'#ELSE'#10'  MAXARG = 128; NRING = 16;'#10'#END'#10'VAR'#10,
    '  ArgK : ARRAY [0..MAXARG - 1] OF INTEGER;      (* 0 numerique, 1 alphanumerique *)'#10'  ArgV : ARRAY [0..MAXARG - 1] OF Dec;'#10'  ArgA : ARRAY [0..MAXARG - 1] OF ADDRESS;'#10'  ArgL, ArgDs : ARRAY [0..MAXARG - 1] OF INTEGER;'#10,
    '  ArgTop : INTEGER;'#10'  RingA : ARRAY [0..NRING - 1] OF ADDRESS;'#10'  RingL : ARRAY [0..NRING - 1] OF INTEGER;'#10'  RingI : INTEGER;'#10'  Seed : CARDINAL;'#10'  Seeded : BOOLEAN;'#10#10'PROCEDURE CbArgN;'#10'BEGIN'#10,
    '  IF ArgTop >= MAXARG THEN Error("trop d''arguments de fonction") END;'#10'  Pop(ArgV[ArgTop]); ArgK[ArgTop] := 0; ArgA[ArgTop] := NIL; ArgL[ArgTop] := 0; ArgDs[ArgTop] := CAT_9;'#10'  INC(ArgTop)'#10'END CbArgN;'#10#10,
    'PROCEDURE CbArgX(a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  IF ArgTop >= MAXARG THEN Error("trop d''arguments de fonction") END;'#10'  ArgK[ArgTop] := 1; ArgA[ArgTop] := a; ArgL[ArgTop] := l; ArgDs[ArgTop] := d;'#10,
    '  IF IsNumCat(Cat(d)) THEN GetItem(a, l, d, ArgV[ArgTop]) ELSE DFromText(ArgV[ArgTop], a, l, DecComma) END;'#10'  INC(ArgTop)'#10'END CbArgX;'#10#10'(* resultat alphanumerique : tampon tournant *)'#10'PROCEDURE RBuf(n : INTEGER) : ADDRESS;'#10'BEGIN'#10,
    '  RingI := (RingI + 1) MOD NRING;'#10'  IF n < 1 THEN n := 1 END;'#10'  IF RingL[RingI] < n THEN'#10'    IF RingA[RingI] # NIL THEN CbFree(RingA[RingI], RingL[RingI]) END;'#10'    IF n < 64 THEN n := 64 END;'#10,
    '    RingA[RingI] := CbAlloc(n); RingL[RingI] := n'#10'  END;'#10'  RETURN RingA[RingI]'#10'END RBuf;'#10#10'PROCEDURE ArgText(i : INTEGER; VAR s : ARRAY OF CHAR; VAR n : INTEGER) : ADDRESS;'#10'VAR ra : ADDRESS;'#10'BEGIN'#10,
    '  IF ArgK[i] = 1 THEN SrcText(ArgA[i], ArgL[i], ArgDs[i], s, n, ra); RETURN ra END;'#10'  n := 0; DecText(ArgV[i], s, n);'#10'  RETURN ADR(s)'#10'END ArgText;'#10#10'PROCEDURE PushReal(r : LONGREAL);'#10'VAR x : Dec;'#10'BEGIN'#10'  DFromReal(x, r); Push(x)'#10,
    'END PushReal;'#10#10'PROCEDURE RealArg(b, i : INTEGER) : LONGREAL;'#10'BEGIN'#10'  RETURN DToReal(ArgV[b + i])'#10'END RealArg;'#10#10'PROCEDURE Upper(c : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (c >= 97) AND (c <= 122) THEN RETURN c - 32 END;'#10,
    '  IF c = 130 THEN RETURN 144 END;'#10'  IF c = 135 THEN RETURN 128 END;'#10'  RETURN c'#10'END Upper;'#10#10'PROCEDURE Lower(c : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF (c >= 65) AND (c <= 90) THEN RETURN c + 32 END;'#10'  IF c = 144 THEN RETURN 130 END;'#10,
    '  IF c = 128 THEN RETURN 135 END;'#10'  RETURN c'#10'END Lower;'#10#10'(* NUMVAL / NUMVAL-C : texte avec espaces, signe +/- ou CR/DB, symbole monetaire ; FALSE si invalide *)'#10,
    'PROCEDURE NumVal(a : ADDRESS; l : INTEGER; cur : BOOLEAN; VAR x : Dec; VAR errpos : INTEGER) : BOOLEAN;'#10'VAR i, c, st, nd : INTEGER; neg, point, dig, sign, after : BOOLEAN; t : ARRAY [0..127] OF CHAR; ok : BOOLEAN;'#10'BEGIN'#10,
    '  DZero(x); errpos := 0;'#10'  neg := FALSE; point := FALSE; dig := FALSE; sign := FALSE; after := FALSE;'#10'  nd := 0;'#10'  i := 0;'#10'  WHILE i < l DO'#10'    c := GB(a + i);'#10'    IF c = 32 THEN'#10'      IF dig OR point THEN after := TRUE END'#10,
    '    ELSIF (c >= 48) AND (c <= 57) THEN'#10'      IF after THEN errpos := i + 1; RETURN FALSE END;'#10'      dig := TRUE;'#10'      IF nd < 120 THEN t[nd] := CHR(c); INC(nd) END'#10,
    '    ELSIF ((c = 46) AND NOT DecComma) OR ((c = 44) AND DecComma) THEN'#10'      IF point OR after THEN errpos := i + 1; RETURN FALSE END;'#10'      point := TRUE; t[nd] := ''.''; INC(nd)'#10,
    '    ELSIF ((c = 44) AND NOT DecComma) OR ((c = 46) AND DecComma) THEN'#10'      IF NOT cur THEN errpos := i + 1; RETURN FALSE END'#10'    ELSIF (c = 43) OR (c = 45) THEN'#10'      IF sign THEN errpos := i + 1; RETURN FALSE END;'#10,
    '      sign := TRUE; neg := c = 45;'#10'      IF dig THEN after := TRUE END'#10'    ELSIF ((c = 67) OR (c = 99)) AND (i + 1 < l) AND (Upper(GB(a + i + 1)) = 82) THEN'#10'      IF sign OR NOT dig THEN errpos := i + 1; RETURN FALSE END;'#10,
    '      sign := TRUE; neg := TRUE; after := TRUE; INC(i)'#10'    ELSIF ((c = 68) OR (c = 100)) AND (i + 1 < l) AND (Upper(GB(a + i + 1)) = 66) THEN'#10'      IF sign OR NOT dig THEN errpos := i + 1; RETURN FALSE END;'#10,
    '      sign := TRUE; neg := TRUE; after := TRUE; INC(i)'#10'    ELSIF cur AND ((c = 36) OR (c = ORD(CurChar))) AND NOT dig THEN'#10'    ELSIF c = 0 THEN'#10'    ELSE'#10'      errpos := i + 1; RETURN FALSE'#10'    END;'#10'    INC(i)'#10'  END;'#10,
    '  IF NOT dig THEN errpos := l + 1; RETURN FALSE END;'#10'  t[nd] := 0C;'#10'  DFromText(x, ADR(t), nd, FALSE);'#10'  x.neg := neg AND NOT DIsZero(x);'#10'  RETURN TRUE'#10'END NumVal;'#10#10,
    'PROCEDURE NumValF(a : ADDRESS; l : INTEGER; VAR x : Dec) : BOOLEAN;'#10'VAR t : ARRAY [0..127] OF CHAR; i, n, c : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  FOR i := 0 TO l - 1 DO'#10'    c := GB(a + i);'#10'    IF (c # 32) AND (n < 120) THEN'#10,
    '      IF (c = 44) AND DecComma THEN c := 46 END;'#10'      t[n] := CHR(c); INC(n)'#10'    END'#10'  END;'#10'  t[n] := 0C;'#10'  DFromText(x, ADR(t), n, FALSE);'#10'  RETURN n > 0'#10'END NumValF;'#10#10'PROCEDURE DigitsVal(a : ADDRESS; p, n : INTEGER) : INTEGER;'#10,
    'VAR v, i, c : INTEGER;'#10'BEGIN'#10'  v := 0;'#10'  FOR i := p TO p + n - 1 DO'#10'    c := GB(a + i);'#10'    IF (c < 48) OR (c > 57) THEN RETURN -1 END;'#10'    v := v * 10 + c - 48'#10'  END;'#10'  RETURN v'#10'END DigitsVal;'#10#10,
    'PROCEDURE TestDate(v : INTEGER) : INTEGER;'#10'VAR y, m, d, md : INTEGER;'#10'BEGIN'#10'  y := v DIV 10000; m := v DIV 100 MOD 100; d := v MOD 100;'#10'  IF (y < 1601) OR (y > 9999) THEN RETURN 1 END;'#10'  IF (m < 1) OR (m > 12) THEN RETURN 2 END;'#10,
    '  md := DaysBefore(y, m + 1) - DaysBefore(y, m);'#10'  IF m = 12 THEN md := 31 END;'#10'  IF (d < 1) OR (d > md) THEN RETURN 3 END;'#10'  RETURN 0'#10'END TestDate;'#10#10'PROCEDURE TestDay(v : INTEGER) : INTEGER;'#10'VAR y, d, nd : INTEGER;'#10'BEGIN'#10,
    '  y := v DIV 1000; d := v MOD 1000;'#10'  IF (y < 1601) OR (y > 9999) THEN RETURN 1 END;'#10'  IF IsLeap(y) THEN nd := 366 ELSE nd := 365 END;'#10'  IF (d < 1) OR (d > nd) THEN RETURN 2 END;'#10'  RETURN 0'#10'END TestDay;'#10#10,
    'PROCEDURE BadArg(id : INTEGER);'#10'VAR s : Str; n : INTEGER;'#10'BEGIN'#10'  n := 0;'#10'  SAppend(s, n, "argument incorrect pour une fonction intrins'#138'que (n'#248' ");'#10'  SAppendInt(s, n, id);'#10'  SAppend(s, n, ")");'#10'  Fail(s)'#10'END BadArg;'#10#10,
    'PROCEDURE Window(yy, w, cur : INTEGER) : INTEGER;'#10'VAR maxy, y : INTEGER;'#10'BEGIN'#10'  maxy := cur + w;'#10'  y := (maxy DIV 100) * 100 + yy;'#10'  IF y > maxy THEN y := y - 100 END;'#10'  RETURN y'#10'END Window;'#10#10'PROCEDURE CurYear() : INTEGER;'#10,
    'VAR y, mo, d, h, mi, s, cs : INTEGER;'#10'BEGIN'#10'  Now(y, mo, d, h, mi, s, cs);'#10'  RETURN y'#10'END CurYear;'#10#10'(* tri des arguments numeriques b .. b+n-1 (insertion) *)'#10'PROCEDURE SortArgs(b, n : INTEGER);'#10'VAR i, j : INTEGER; t : Dec;'#10'BEGIN'#10,
    '  FOR i := b + 1 TO b + n - 1 DO'#10'    t := ArgV[i]; j := i - 1;'#10'    WHILE (j >= b) AND (DCmp(ArgV[j], t) > 0) DO ArgV[j + 1] := ArgV[j]; DEC(j) END;'#10'    ArgV[j + 1] := t'#10'  END'#10'END SortArgs;'#10#10,
    'PROCEDURE Mean(b, n : INTEGER; VAR m : Dec);'#10'VAR i : INTEGER; c : Dec;'#10'BEGIN'#10'  DZero(m);'#10'  FOR i := b TO b + n - 1 DO DAdd(m, ArgV[i], m, FALSE) END;'#10'  IF n > 0 THEN DFromInt(c, n); DDiv(m, c, m) END'#10'END Mean;'#10#10,
    'PROCEDURE Variance(b, n : INTEGER; VAR v : Dec);'#10'VAR i : INTEGER; m, t, c : Dec;'#10'BEGIN'#10'  Mean(b, n, m);'#10'  DZero(v);'#10'  FOR i := b TO b + n - 1 DO DAdd(ArgV[i], m, t, TRUE); DMul(t, t, t); DAdd(v, t, v, FALSE) END;'#10,
    '  IF n > 0 THEN DFromInt(c, n); DDiv(v, c, v) END'#10'END Variance;'#10#10'PROCEDURE DSqrt(VAR x : Dec; VAR r : Dec);'#10'VAR g, t, two : Dec; i : INTEGER; f : LONGREAL;'#10'BEGIN'#10,
    '  IF x.neg AND NOT DIsZero(x) THEN SzFlag := TRUE; DZero(r); RETURN END;'#10'  IF DIsZero(x) THEN DZero(r); RETURN END;'#10'  f := DToReal(x);'#10'  DFromReal(g, FSqrt(f));'#10'  IF DIsZero(g) THEN DFromInt(g, 1) END;'#10'  DFromInt(two, 2);'#10,
    '  (* deux pas de Newton en decimal pour la precision *)'#10'  FOR i := 1 TO 3 DO'#10'    DDivQ(x, g, t, MAXSC - 2);'#10'    DAdd(g, t, t, FALSE);'#10'    DDivQ(t, two, g, MAXSC - 2)'#10'  END;'#10'  DRound(g, MAXSC - 8, 1);'#10,
    '  WHILE (g.sc > 0) AND (g.n > 0) AND (g.d[0] = 0) DO DDrop(g, 1) END;'#10'  r := g'#10'END DSqrt;'#10#10'PROCEDURE CbFN(id, n : INTEGER);'#10'VAR'#10,
    '  b, i, k, v, y, m, d, e : INTEGER; x, t, u : Dec; r, r2 : LONGREAL; s : ARRAY [0..255] OF CHAR; sa : ADDRESS;'#10'  ok : BOOLEAN;'#10'BEGIN'#10'  b := ArgTop - n;'#10'  IF b < 0 THEN b := 0 END;'#10'  IF n > 0 THEN x := ArgV[b] ELSE DZero(x) END;'#10,
    '  CASE id OF'#10'    1, 82 : x.neg := FALSE; Push(x)'#10'  | 2 : r := DToReal(x); IF (r < -1.0) OR (r > 1.0) THEN BadArg(id) END; PushReal(FArcTan2(FSqrt(1.0 - r * r), r))'#10'  | 3 :'#10'      r := DToReal(x); r2 := DToReal(ArgV[b + 1]);'#10,
    '      IF r2 <= 0.0 THEN BadArg(id) END;'#10'      IF r = 0.0 THEN PushReal(1.0 / r2) ELSE PushReal(r / (1.0 - FExp(-r2 * FLn(1.0 + r)))) END'#10,
    '  | 4 : r := DToReal(x); IF (r < -1.0) OR (r > 1.0) THEN BadArg(id) END; PushReal(FArcTan2(r, FSqrt(1.0 - r * r)))'#10'  | 5 : PushReal(FArcTan(DToReal(x)))'#10'  | 7 : PushReal(FCos(DToReal(x)))'#10'  | 9 :'#10'      v := DToInt(x);'#10,
    '      IF v < 1 THEN BadArg(id) END;'#10'      DateOfInt(v, y, m, d);'#10'      CbPushI(y * 10000 + m * 100 + d)'#10'  | 10 :'#10'      v := DToInt(x);'#10'      IF n > 1 THEN k := DToInt(ArgV[b + 1]) ELSE k := 50 END;'#10,
    '      IF n > 2 THEN e := DToInt(ArgV[b + 2]) ELSE e := CurYear() END;'#10'      CbPushI(Window(v DIV 10000, k, e) * 10000 + v MOD 10000)'#10'  | 11 :'#10'      v := DToInt(x);'#10'      IF v < 1 THEN BadArg(id) END;'#10'      DateOfInt(v, y, m, d);'#10,
    '      CbPushI(y * 1000 + DaysBefore(y, m) + d)'#10'  | 12 :'#10'      v := DToInt(x);'#10'      IF n > 1 THEN k := DToInt(ArgV[b + 1]) ELSE k := 50 END;'#10'      IF n > 2 THEN e := DToInt(ArgV[b + 2]) ELSE e := CurYear() END;'#10,
    '      CbPushI(Window(v DIV 1000, k, e) * 1000 + v MOD 1000)'#10'  | 13 : DFromStr(x, "2.71828182845904523536028747135266249"); Push(x)'#10'  | 14 : r := DToReal(x); IF r > 700.0 THEN BadArg(id) END; PushReal(FExp(r))'#10'  | 15 :'#10,
    '      t := x; DTrunc(t);'#10'      IF (DCmp(t, x) = 0) AND (DToInt(t) <= 40) AND (DToInt(t) >= -30) THEN'#10'        DFromInt(u, 10); DPowInt(u, DToInt(t), u); Push(u)'#10'      ELSE'#10,
    '        r := DToReal(x); IF r > 300.0 THEN BadArg(id) END; PushReal(FExp(r * FLn(10.0)))'#10'      END'#10'  | 16 :'#10'      v := DToInt(x);'#10'      IF (v < 0) OR (v > 50) THEN BadArg(id) END;'#10'      DFromInt(t, 1);'#10,
    '      FOR i := 2 TO v DO DFromInt(u, i); DMul(t, u, t) END;'#10'      Push(t)'#10'  | 17 : t := x; DTrunc(t); t.neg := x.neg; DAdd(x, t, x, TRUE); Push(x)'#10'  | 18, 87 : DFloor(x); Push(x)'#10'  | 19 :'#10'      v := DToInt(x);'#10,
    '      IF TestDate(v) # 0 THEN BadArg(id) END;'#10'      CbPushI(IntOfDate(v DIV 10000, v DIV 100 MOD 100, v MOD 100))'#10'  | 20 :'#10'      v := DToInt(x);'#10'      IF TestDay(v) # 0 THEN BadArg(id) END;'#10,
    '      CbPushI(IntOfDate(v DIV 1000, 1, 1) + v MOD 1000 - 1)'#10'  | 21 : DTrunc(x); Push(x)'#10'  | 22, 62 :'#10'      IF (n > 0) AND (ArgK[b] = 1) THEN'#10'        IF Cat(ArgDs[b]) = CAT_FIG THEN CbPushI(1) ELSE CbPushI(ArgL[b]) END'#10'      ELSE'#10,
    '        k := 0; DecText(x, s, k); CbPushI(k)'#10'      END'#10'  | 23 :'#10'      r := DToReal(x); IF r <= 0.0 THEN BadArg(id) END; PushReal(FLn(r))'#10'  | 24 :'#10'      r := DToReal(x); IF r <= 0.0 THEN BadArg(id) END;'#10'      t := x; DTrunc(t);'#10,
    '      PushReal(FLn(r) / FLn(10.0))'#10'  | 26, 30 :'#10'      k := b;'#10'      FOR i := b + 1 TO b + n - 1 DO'#10'        IF (id = 26) AND (DCmp(ArgV[i], ArgV[k]) > 0) OR (id = 30) AND (DCmp(ArgV[i], ArgV[k]) < 0) THEN k := i END'#10'      END;'#10,
    '      Push(ArgV[k])'#10'  | 27 : Mean(b, n, t); Push(t)'#10'  | 28 :'#10'      SortArgs(b, n);'#10'      IF ODD(n) THEN Push(ArgV[b + n DIV 2])'#10,
    '      ELSE DAdd(ArgV[b + n DIV 2 - 1], ArgV[b + n DIV 2], t, FALSE); DFromInt(u, 2); DDiv(t, u, t); Push(t) END'#10'  | 29 :'#10'      SortArgs(b, n);'#10'      DAdd(ArgV[b], ArgV[b + n - 1], t, FALSE); DFromInt(u, 2); DDiv(t, u, t); Push(t)'#10,
    '  | 31 :'#10'      IF DIsZero(ArgV[b + 1]) THEN BadArg(id) END;'#10'      DDiv(x, ArgV[b + 1], t); DFloor(t); DMul(t, ArgV[b + 1], t); DAdd(x, t, t, TRUE); Push(t)'#10'  | 32, 33 :'#10'      IF ArgK[b] = 1 THEN'#10'        sa := ArgText(b, s, k);'#10,
    '        IF NOT NumVal(sa, k, id = 33, t, e) THEN DZero(t) END;'#10'        Push(t)'#10'      ELSE Push(x) END'#10'  | 34 :'#10'      IF (n > 0) AND (ArgK[b] = 1) AND (ArgL[b] > 0) THEN CbPushI(GB(ArgA[b]) + 1) ELSE CbPushI(1) END'#10'  | 35, 36 :'#10,
    '      k := b;'#10'      FOR i := b + 1 TO b + n - 1 DO'#10'        IF ArgK[b] = 1 THEN'#10'          v := CbCmp(ArgA[i], ArgL[i], ArgDs[i], ArgA[k], ArgL[k], ArgDs[k])'#10'        ELSE v := DCmp(ArgV[i], ArgV[k]) END;'#10,
    '        IF (id = 35) AND (v > 0) OR (id = 36) AND (v < 0) THEN k := i END'#10'      END;'#10'      CbPushI(k - b + 1)'#10'  | 37 : DFromStr(x, "3.14159265358979323846264338327950288"); Push(x)'#10'  | 38 :'#10'      DZero(t);'#10,
    '      DFromInt(u, 1); DAdd(u, x, u, FALSE);   (* 1 + taux *)'#10'      FOR i := 1 TO n - 1 DO'#10'        DPowInt(u, i, x);'#10'        DDiv(ArgV[b + i], x, x);'#10'        DAdd(t, x, t, FALSE)'#10'      END;'#10'      DRound(t, 18, 1);'#10'      Push(t)'#10,
    '  | 39 :'#10'      IF n > 0 THEN Seed := CARDINAL(DToInt(x)) * 69069 + 12345; Seeded := TRUE END;'#10'      IF NOT Seeded THEN Seed := OsTicks() * 69069 + 1; Seeded := TRUE END;'#10'      Seed := Seed * 1103515245 + 12345;'#10,
    '      v := INTEGER((Seed DIV 2) MOD 1000000000);'#10'      DFromInt(t, v); t.sc := 9; DNorm(t);'#10'      Push(t)'#10'  | 40 : SortArgs(b, n); DAdd(ArgV[b + n - 1], ArgV[b], t, TRUE); Push(t)'#10'  | 41 :'#10,
    '      IF DIsZero(ArgV[b + 1]) THEN BadArg(id) END;'#10'      DDiv(x, ArgV[b + 1], t); DTrunc(t); DMul(t, ArgV[b + 1], t); DAdd(x, t, t, TRUE); Push(t)'#10'  | 43 : DZero(t); CbPushI(DCmp(x, t))'#10'  | 44 : PushReal(FSin(DToReal(x)))'#10,
    '  | 45 : DSqrt(x, t); Push(t)'#10'  | 46 : Variance(b, n, t); DSqrt(t, t); Push(t)'#10'  | 47 :'#10'      DZero(t);'#10'      FOR i := b TO b + n - 1 DO DAdd(t, ArgV[i], t, FALSE) END;'#10'      Push(t)'#10'  | 48 : PushReal(FTan(DToReal(x)))'#10,
    '  | 51 : Variance(b, n, t); Push(t)'#10'  | 53 :'#10'      v := DToInt(x);'#10'      IF n > 1 THEN k := DToInt(ArgV[b + 1]) ELSE k := 50 END;'#10'      IF n > 2 THEN e := DToInt(ArgV[b + 2]) ELSE e := CurYear() END;'#10,
    '      CbPushI(Window(v, k, e))'#10'  | 57 :'#10'      IF ArgK[b] = 1 THEN sa := ArgText(b, s, k); IF NOT NumValF(sa, k, t) THEN DZero(t) END; Push(t)'#10'      ELSE Push(x) END'#10'  | 58 :'#10'      IF ArgK[b] = 1 THEN'#10,
    '        sa := ArgText(b, s, k);'#10'        IF NumVal(sa, k, FALSE, t, e) THEN CbPushI(0) ELSE CbPushI(e) END'#10'      ELSE CbPushI(0) END'#10'  | 59 : CbPushI(TestDate(DToInt(x)))'#10'  | 60 : CbPushI(TestDay(DToInt(x)))'#10'  | 61 :'#10,
    '      Now(y, m, d, i, k, e, v);'#10'      DFromInt(t, ((i * 60 + k) * 60 + e) * 100 + v); t.sc := 2; DNorm(t);'#10'      Push(t)'#10'  | 64 :'#10'      IF ArgK[b] = 1 THEN'#10'        k := ArgL[b];'#10,
    '        WHILE (k > 0) AND (GB(ArgA[b] + k - 1) = 32) DO DEC(k) END;'#10'        CbPushI(k)'#10'      ELSE k := 0; DecText(x, s, k); CbPushI(k) END'#10'  | 67 :'#10'      (* format, valeur *)'#10'      sa := ArgText(b + 1, s, k);'#10,
    '      IF (ArgL[b] >= 10) AND (GB(ArgA[b] + 4) = 45) AND (GB(ArgA[b] + 7) = 45) THEN'#10'        y := DigitsVal(sa, 0, 4); m := DigitsVal(sa, 5, 2); d := DigitsVal(sa, 8, 2)'#10'      ELSIF (ArgL[b] >= 8) AND (GB(ArgA[b] + 4) = 45) THEN'#10,
    '        y := DigitsVal(sa, 0, 4); v := DigitsVal(sa, 5, 3);'#10'        IF (y < 0) OR (v < 0) OR (TestDay(y * 1000 + v) # 0) THEN BadArg(id) END;'#10'        y := -y'#10'      ELSIF (ArgL[b] >= 8) AND (Upper(GB(ArgA[b] + 6)) = 68) THEN'#10,
    '        y := DigitsVal(sa, 0, 4); m := DigitsVal(sa, 4, 2); d := DigitsVal(sa, 6, 2)'#10'      ELSE'#10'        y := DigitsVal(sa, 0, 4); v := DigitsVal(sa, 4, 3);'#10,
    '        IF (y < 0) OR (v < 0) OR (TestDay(y * 1000 + v) # 0) THEN BadArg(id) END;'#10'        y := -y'#10'      END;'#10'      IF y < 0 THEN CbPushI(IntOfDate(-y, 1, 1) + v - 1)'#10'      ELSE'#10,
    '        IF (y < 0) OR (m < 0) OR (d < 0) OR (TestDate(y * 10000 + m * 100 + d) # 0) THEN BadArg(id) END;'#10'        CbPushI(IntOfDate(y, m, d))'#10'      END'#10'  | 69 :'#10'      sa := ArgText(b + 1, s, k);'#10'      i := 0; v := 0; e := 0;'#10,
    '      FOR k := 0 TO ArgL[b] - 1 DO'#10'        IF (k + 1 < ArgL[b]) AND (Lower(GB(ArgA[b] + k)) = 104) AND (Lower(GB(ArgA[b] + k + 1)) = 104) THEN v := v + DigitsVal(sa, k, 2) * 3600 END;'#10,
    '        IF (k + 1 < ArgL[b]) AND (Lower(GB(ArgA[b] + k)) = 109) AND (Lower(GB(ArgA[b] + k + 1)) = 109) THEN v := v + DigitsVal(sa, k, 2) * 60 END;'#10,
    '        IF (k + 1 < ArgL[b]) AND (Lower(GB(ArgA[b] + k)) = 115) AND (Lower(GB(ArgA[b] + k + 1)) = 115) THEN v := v + DigitsVal(sa, k, 2) END'#10'      END;'#10'      CbPushI(v DIV 2)'#10'  | 70, 71 :'#10'      d := ArgDs[b];'#10,
    '      k := Digits(d); e := Scale(d);'#10'      IF (Cat(d) = CAT_NE) AND (PicNo(d) > 0) THEN k := PicI[PicNo(d)] + PicF[PicNo(d)]; e := PicF[PicNo(d)] END;'#10'      IF (Cat(d) = CAT_N) AND Has(d, DF_NOTRUNC) THEN k := 9; e := 0 END;'#10,
    '      DZero(t);'#10'      FOR i := 0 TO k - 1 DO t.d[i] := 9 END;'#10'      t.n := k; t.sc := e;'#10'      IF e < 0 THEN t.sc := 0 END;'#10'      IF id = 71 THEN'#10'        IF Has(d, DF_SIGNED) THEN t.neg := TRUE ELSE DZero(t) END'#10'      END;'#10,
    '      DNorm(t);'#10'      Push(t)'#10'  | 83 :'#10'      r := DToReal(x);'#10'      IF r < 0.0 THEN PushReal(-FExp(FLn(-r) / 3.0)) ELSIF r = 0.0 THEN CbPushI(0) ELSE PushReal(FExp(FLn(r) / 3.0)) END'#10'  | 84, 85 :'#10,
    '      IF n > 1 THEN k := DToInt(ArgV[b + 1]) ELSE k := 0 END;'#10'      IF k < 0 THEN k := 0 END;'#10'      IF k > MAXSC THEN k := MAXSC END;'#10'      IF id = 84 THEN DRound(x, k, 1) ELSE DRound(x, k, 0) END;'#10'      Push(x)'#10'  | 86 :'#10,
    '      t := x; DFloor(t);'#10'      IF DCmp(t, x) # 0 THEN DFromInt(u, 1); DAdd(t, u, t, FALSE) END;'#10'      Push(t)'#10'  | 88 : PushReal(FArcTan2(DToReal(x), DToReal(ArgV[b + 1])))'#10'  | 89 :'#10'      Push(x); Push(ArgV[b + 1]); CbPow'#10,
    '  | 90 : DMul(x, x, t); DMul(ArgV[b + 1], ArgV[b + 1], u); DAdd(t, u, t, FALSE); DSqrt(t, t); Push(t)'#10'  | 91 : PushReal(DToReal(x) * 180.0 / 3.14159265358979323846)'#10'  | 92 : PushReal(DToReal(x) * 3.14159265358979323846 / 180.0)'#10,
    '  ELSE'#10'    CbPushI(0)'#10'  END;'#10'  ArgTop := b'#10'END CbFN;'#10#10'PROCEDURE HexD(v : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF v < 10 THEN RETURN 48 + v END;'#10'  RETURN 55 + v'#10'END HexD;'#10#10,
    'PROCEDURE PutRes(VAR s : ARRAY OF CHAR; n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10'BEGIN'#10'  ra := RBuf(n);'#10'  Copy(ra, ADR(s), n);'#10'  rl := n'#10'END PutRes;'#10#10'PROCEDURE CbFX(id, n : INTEGER; VAR ra : ADDRESS; VAR rl : INTEGER);'#10,
    'VAR'#10'  b, i, j, k, l, m, st, en, mode, y, mo, d, h, mi, se, cs, v, p : INTEGER; s, t : ARRAY [0..255] OF CHAR;'#10'  sa, ta, da : ADDRESS; x : Dec; match : BOOLEAN; c : INTEGER;'#10'BEGIN'#10'  b := ArgTop - n;'#10'  IF b < 0 THEN b := 0 END;'#10,
    '  ra := NIL; rl := 0;'#10'  CASE id OF'#10'    6 :'#10'      v := DToInt(ArgV[b]);'#10'      IF (v < 1) OR (v > 256) THEN BadArg(id) END;'#10'      s[0] := CHR(v - 1); PutRes(s, 1, ra, rl)'#10'  | 8 :'#10'      Now(y, mo, d, h, mi, se, cs);'#10'      k := 0;'#10,
    '      Pad(s, k, y, 4); Pad(s, k, mo, 2); Pad(s, k, d, 2); Pad(s, k, h, 2); Pad(s, k, mi, 2); Pad(s, k, se, 2); Pad(s, k, cs, 2);'#10'      SAppend(s, k, "+0000");'#10'      PutRes(s, k, ra, rl)'#10'  | 25, 50, 42, 80, 81 :'#10,
    '      IF ArgK[b] = 1 THEN sa := ArgText(b, s, l) ELSE l := 0; DecText(ArgV[b], s, l); sa := ADR(s) END;'#10'      da := RBuf(l);'#10'      FOR i := 0 TO l - 1 DO'#10'        c := GB(sa + i);'#10,
    '        IF id = 25 THEN c := Lower(c) ELSIF id = 50 THEN c := Upper(c) END;'#10'        IF id = 42 THEN PB(da + l - 1 - i, c) ELSE PB(da + i, c) END'#10'      END;'#10'      ra := da; rl := l'#10'  | 26, 30 :'#10'      k := b;'#10,
    '      FOR i := b + 1 TO b + n - 1 DO'#10'        v := CbCmp(ArgA[i], ArgL[i], ArgDs[i], ArgA[k], ArgL[k], ArgDs[k]);'#10'        IF (id = 26) AND (v > 0) OR (id = 30) AND (v < 0) THEN k := i END'#10'      END;'#10'      sa := ArgText(k, s, l);'#10,
    '      da := RBuf(l); Copy(da, sa, l); ra := da; rl := l'#10'  | 49, 65, 66 :'#10'      sa := ArgText(b, s, l);'#10'      mode := 0;'#10'      IF id = 65 THEN mode := 1 ELSIF id = 66 THEN mode := 2 END;'#10,
    '      IF (n > 1) AND (ArgK[b + 1] = 0) THEN mode := DToInt(ArgV[b + 1]) END;'#10'      st := 0; en := l;'#10'      IF mode # 2 THEN WHILE (st < en) AND (GB(sa + st) = 32) DO INC(st) END END;'#10,
    '      IF mode # 1 THEN WHILE (en > st) AND (GB(sa + en - 1) = 32) DO DEC(en) END END;'#10'      IF en <= st THEN s[0] := '' ''; PutRes(s, 1, ra, rl)'#10,
    '      ELSE da := RBuf(en - st); Copy(da, sa + st, en - st); ra := da; rl := en - st END'#10'  | 54 :'#10'      l := 0;'#10'      FOR i := b TO b + n - 1 DO'#10,
    '        IF ArgK[i] = 1 THEN l := l + ArgL[i] ELSE k := 0; DecText(ArgV[i], s, k); l := l + k END'#10'      END;'#10'      da := RBuf(l); k := 0;'#10'      FOR i := b TO b + n - 1 DO'#10'        sa := ArgText(i, s, m);'#10,
    '        Copy(da + k, sa, m); k := k + m'#10'      END;'#10'      ra := da; rl := k'#10'  | 55, 56 :'#10'      (* SUBSTITUTE(texte, de1, vers1, ...) *)'#10'      sa := ArgText(b, t, l);'#10'      da := RBuf(l * 4 + 256);'#10'      k := 0; i := 0;'#10,
    '      WHILE i < l DO'#10'        match := FALSE;'#10'        j := b + 1;'#10'        WHILE (j + 1 < b + n) AND NOT match DO'#10'          m := ArgL[j];'#10'          IF (m > 0) AND (i + m <= l) THEN'#10'            match := TRUE;'#10,
    '            FOR p := 0 TO m - 1 DO'#10'              IF id = 56 THEN'#10'                IF Upper(GB(sa + i + p)) # Upper(GB(ArgA[j] + p)) THEN match := FALSE END'#10,
    '              ELSIF GB(sa + i + p) # GB(ArgA[j] + p) THEN match := FALSE END'#10'            END;'#10'            IF match THEN'#10,
    '              IF k + ArgL[j + 1] <= l * 4 + 256 THEN Copy(da + k, ArgA[j + 1], ArgL[j + 1]); k := k + ArgL[j + 1] END;'#10'              i := i + m'#10'            END'#10'          END;'#10'          j := j + 2'#10'        END;'#10,
    '        IF NOT match THEN'#10'          IF k < l * 4 + 256 THEN PB(da + k, GB(sa + i)); INC(k) END;'#10'          INC(i)'#10'        END'#10'      END;'#10'      ra := da; rl := k'#10'  | 63 :'#10'      sa := ArgText(b, s, l);'#10'      da := RBuf(l * 2);'#10,
    '      FOR i := 0 TO l - 1 DO'#10'        c := GB(sa + i);'#10'        PB(da + 2 * i, HexD(c DIV 16));'#10'        PB(da + 2 * i + 1, HexD(c MOD 16))'#10'      END;'#10'      ra := da; rl := 2 * l'#10'  | 68 :'#10,
    '      (* FORMATTED-CURRENT-DATE(format) : YYYY MM DD DDD hh mm ss *)'#10'      Now(y, mo, d, h, mi, se, cs);'#10'      sa := ArgText(b, t, l);'#10'      k := 0; i := 0;'#10'      WHILE i < l DO'#10'        c := GB(sa + i);'#10,
    '        IF (c = 89) AND (i + 3 < l) AND (GB(sa + i + 3) = 89) THEN Pad(s, k, y, 4); i := i + 4'#10,
    '        ELSIF (c = 68) AND (i + 2 < l) AND (GB(sa + i + 1) = 68) AND (GB(sa + i + 2) = 68) THEN Pad(s, k, DaysBefore(y, mo) + d, 3); i := i + 3'#10,
    '        ELSIF (c = 77) AND (i + 1 < l) AND (GB(sa + i + 1) = 77) THEN Pad(s, k, mo, 2); i := i + 2'#10'        ELSIF (c = 68) AND (i + 1 < l) AND (GB(sa + i + 1) = 68) THEN Pad(s, k, d, 2); i := i + 2'#10,
    '        ELSIF (c = 104) AND (i + 1 < l) AND (GB(sa + i + 1) = 104) THEN Pad(s, k, h, 2); i := i + 2'#10'        ELSIF (c = 109) AND (i + 1 < l) AND (GB(sa + i + 1) = 109) THEN Pad(s, k, mi, 2); i := i + 2'#10,
    '        ELSIF (c = 115) AND (i + 1 < l) AND (GB(sa + i + 1) = 115) THEN Pad(s, k, se, 2); i := i + 2'#10'        ELSE s[k] := CHR(c); INC(k); INC(i) END'#10'      END;'#10'      PutRes(s, k, ra, rl)'#10'  | 72 :'#10,
    '      k := 0; SAppendMem(s, k, ProgA[1], ProgL[1]); PutRes(s, k, ra, rl)'#10'  | 73 : s[0] := CurChar; PutRes(s, 1, ra, rl)'#10'  | 74, 76, 77 : k := 0; SAppend(s, k, "                               "); PutRes(s, k, ra, rl)'#10,
    '  | 75 : k := 0; SAppend(s, k, "00                               "); PutRes(s, k, ra, rl)'#10'  | 78 :'#10'      sa := ArgText(b, t, l);'#10'      k := 0;'#10'      IF l >= 8 THEN'#10,
    '        SAppendMem(s, k, sa + 6, 2); SAppend(s, k, "/"); SAppendMem(s, k, sa + 4, 2); SAppend(s, k, "/"); SAppendMem(s, k, sa, 4)'#10'      ELSE SAppendMem(s, k, sa, l) END;'#10'      PutRes(s, k, ra, rl)'#10'  | 79 :'#10,
    '      sa := ArgText(b, t, l);'#10'      k := 0;'#10'      IF l >= 6 THEN'#10'        SAppendMem(s, k, sa, 2); SAppend(s, k, ":"); SAppendMem(s, k, sa + 2, 2); SAppend(s, k, ":"); SAppendMem(s, k, sa + 4, 2)'#10,
    '      ELSE SAppendMem(s, k, sa, l) END;'#10'      PutRes(s, k, ra, rl)'#10'  ELSE'#10'    s[0] := '' ''; PutRes(s, 1, ra, rl)'#10'  END;'#10'  ArgTop := b'#10'END CbFX;'#10#10'(* ---------------- programmes, CALL ---------------- *)'#10#10,
    'PROCEDURE CbProg(k : INTEGER; a : ADDRESS; l : INTEGER);'#10'BEGIN'#10'  IF (k >= 1) AND (k <= MAXPRG) THEN'#10'    ProgA[k] := a; ProgL[k] := l;'#10'    IF k > ProgN THEN ProgN := k END'#10'  END'#10'END CbProg;'#10#10'PROCEDURE CbSetDyn(p : DynProc);'#10'BEGIN'#10,
    '  DynP := p; DynSet := TRUE'#10'END CbSetDyn;'#10#10'PROCEDURE CbArgBegin;'#10'BEGIN'#10'  IF FrN >= MAXFR THEN Error("appels (CALL) imbriqu'#130's trop profond'#130'ment") END;'#10'  FrB[FrN] := CTop; INC(FrN);'#10'  RetSet := FALSE'#10'END CbArgBegin;'#10#10,
    'PROCEDURE ArgPush(a : ADDRESS; fl : INTEGER);'#10'BEGIN'#10'  IF CTop >= MAXCA THEN Error("trop d''arguments (CALL)") END;'#10'  CA[CTop] := a; CFree[CTop] := fl; INC(CTop)'#10'END ArgPush;'#10#10'PROCEDURE CbArgSet(a : ADDRESS; l : INTEGER);'#10'BEGIN'#10,
    '  ArgPush(a, 0)'#10'END CbArgSet;'#10#10'PROCEDURE CbArgCopy(a : ADDRESS; l : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  p := CbAlloc(l + 1);'#10'  Copy(p, a, l);'#10'  ArgPush(p, l + 1)'#10'END CbArgCopy;'#10#10'PROCEDURE CbArgPtr(a : ADDRESS);'#10'VAR p : ADDRESS;'#10,
    'BEGIN'#10'  p := CbAlloc(4);'#10'  Poke(p, CAST(INTEGER, a));'#10'  ArgPush(p, 4)'#10'END CbArgPtr;'#10#10'PROCEDURE CbArgNum;'#10'VAR p : ADDRESS; x : Dec;'#10'BEGIN'#10'  Pop(x);'#10'  p := CbAlloc(8);'#10'  DTrunc(x);'#10'  Poke(p, DToInt(x));'#10'  ArgPush(p, 8)'#10,
    'END CbArgNum;'#10#10'PROCEDURE CbArgEnd;'#10'BEGIN'#10'  IF FrN <= 0 THEN RETURN END;'#10'  DEC(FrN);'#10'  WHILE CTop > FrB[FrN] DO'#10'    DEC(CTop);'#10'    IF CFree[CTop] > 0 THEN CbFree(CA[CTop], CFree[CTop]) END'#10'  END'#10'END CbArgEnd;'#10#10,
    'PROCEDURE CbArgAddr(i : INTEGER) : ADDRESS;'#10'VAR b, e : INTEGER;'#10'BEGIN'#10'  IF FrN <= 0 THEN RETURN NIL END;'#10'  b := FrB[FrN - 1];'#10'  e := CTop;'#10'  IF (i < 1) OR (b + i - 1 >= e) THEN RETURN NIL END;'#10'  RETURN CA[b + i - 1]'#10,
    'END CbArgAddr;'#10#10'PROCEDURE CbSetArgc(n : INTEGER);'#10'BEGIN'#10'  Spec[3] := n'#10'END CbSetArgc;'#10#10'PROCEDURE CbSetRet(a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  IF l + 1 > RetCap THEN'#10'    IF RetA # NIL THEN CbFree(RetA, RetCap) END;'#10,
    '    RetCap := l + 1; RetA := CbAlloc(RetCap)'#10'  END;'#10'  Copy(RetA, a, l); RetL := l; RetD := d; RetSet := TRUE'#10'END CbSetRet;'#10#10'PROCEDURE CbGetRet(a : ADDRESS; l, d : INTEGER);'#10'BEGIN'#10'  IF RetSet THEN CbMove(RetA, RetL, RetD, a, l, d)'#10,
    '  ELSE CbMove(ADR(Spec[0]), 4, CAT_N + 9 * 32 + 128 * 2048 + DF_SIGNED + DF_NOTRUNC, a, l, d) END;'#10'  RetSet := FALSE'#10'END CbGetRet;'#10#10'PROCEDURE FindProg(a : ADDRESS; l : INTEGER) : INTEGER;'#10,
    'VAR k, i, n, c1, c2, st : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10'  st := 0;'#10'  WHILE (st < l) AND (GB(a + st) = 32) DO INC(st) END;'#10'  n := l;'#10'  WHILE (n > st) AND ((GB(a + n - 1) = 32) OR (GB(a + n - 1) = 0)) DO DEC(n) END;'#10'  n := n - st;'#10,
    '  FOR k := 1 TO ProgN DO'#10'    IF ProgL[k] = n THEN'#10'      ok := TRUE;'#10'      FOR i := 0 TO n - 1 DO'#10'        c1 := Upper(GB(a + st + i)); c2 := Upper(GB(ProgA[k] + i));'#10'        IF c1 = 95 THEN c1 := 45 END;'#10,
    '        IF c2 = 95 THEN c2 := 45 END;'#10'        IF c1 # c2 THEN ok := FALSE END'#10'      END;'#10'      IF ok THEN RETURN k END'#10'    END'#10'  END;'#10'  RETURN 0'#10'END FindProg;'#10#10'PROCEDURE CbDynCall(a : ADDRESS; l, argc, flags : INTEGER) : INTEGER;'#10,
    'VAR k : INTEGER;'#10'BEGIN'#10'  k := FindProg(a, l);'#10'  IF (k = 0) OR NOT DynSet THEN'#10'    IF flags # 0 THEN RETURN 1 END;'#10'    Fail1("programme appel'#130' introuvable : ", a, l)'#10'  END;'#10'  DynP(k, argc, FALSE);'#10'  RETURN 0'#10'END CbDynCall;'#10#10,
    'PROCEDURE CbDynCancel(a : ADDRESS; l : INTEGER);'#10'VAR k : INTEGER;'#10'BEGIN'#10'  k := FindProg(a, l);'#10'  IF (k > 0) AND DynSet THEN DynP(k, 0, TRUE) END'#10'END CbDynCancel;'#10#10'(* ---------------- debut et fin ---------------- *)'#10#10,
    'PROCEDURE CloseAll;'#10'VAR f : INTEGER;'#10'BEGIN'#10'  FOR f := 1 TO MAXF DO'#10'    IF FMode[f] # 0 THEN IF CbClose(f, 4) # 0 THEN END END'#10'  END'#10'END CloseAll;'#10#10'PROCEDURE CbStart;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  CbSp := ADR(Spec);'#10,
    '  FOR i := 0 TO 15 DO Spec[i] := 0 END;'#10'  Sp := 0; SzFlag := FALSE; DecComma := FALSE; CurChar := ''$'';'#10'  DLen := 0; ArgTop := 0; CTop := 0; FrN := 0; ProgN := 0; DynSet := FALSE;'#10,
    '  FTmp := NIL; FTmpL := 0; RetA := NIL; RetCap := 0; RetSet := FALSE;'#10'  FOR i := 0 TO MAXF DO FMode[i] := 0 END;'#10'  FOR i := 0 TO NRING - 1 DO RingA[i] := NIL; RingL[i] := 0 END;'#10,
    '  RingI := 0; Seeded := FALSE; ArgIdx := 0; UnsDN := 0; EnvName[0] := 0C;'#10'  SrtTab := NIL; SrtCap := 0; SrtN := 0'#10'END CbStart;'#10#10'PROCEDURE Finish;'#10'BEGIN'#10'  IF DLen > 0 THEN CbDispEnd(1, 1) END;'#10'  CloseAll;'#10'  OutFlush;'#10,
    '  Halt(Spec[0])'#10'END Finish;'#10#10'PROCEDURE CbStop;'#10'BEGIN'#10'  Finish'#10'END CbStop;'#10#10'PROCEDURE CbStopRun;'#10'BEGIN'#10'  Finish'#10'END CbStopRun;'#10#10'PROCEDURE CbPause;'#10'VAR s : ARRAY [0..255] OF CHAR; n : INTEGER;'#10'BEGIN'#10'  CbDispEnd(1, 0);'#10,
    '  IF ReadLine(s, n) THEN END'#10'END CbPause;'#10#10'END COBLIB.'#10#10);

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
  For I := 1 To COBLIB_COUNT Do BufStr(LibB, COBLIB_LINES[I]);
  SrcName[0] := 'COBLIB';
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
{ Partie C1 - Lecture des sources COBOL, lexeur, COPY et REPLACE       }
{ ==================================================================== }
{ Un source COBOL est lu ligne par ligne. Format fixe : colonnes 1-6   }
{ (numero de sequence) ignorees, colonne 7 indicateur (* et / :        }
{ commentaire, D : ligne de mise au point (ignoree), - : suite), zone  }
{ A et B des colonnes 8 a 72, au-dela ignore. Format libre : toute la  }
{ ligne. Dans les deux, *> commence un commentaire. Le format est      }
{ choisi par /FREE ou /FIXED, par >>SOURCE FORMAT [IS] FREE|FIXED, ou  }
{ devine : une ligne qui a autre chose que des chiffres ou des blancs  }
{ dans les colonnes 1-6, ou un caractere inconnu en colonne 7, donne   }
{ le format libre. Les paragraphes AUTHOR, INSTALLATION, DATE-WRITTEN, }
{ DATE-COMPILED, SECURITY et REMARKS de l'IDENTIFICATION DIVISION sont }
{ des commentaires (jusqu'a la ligne suivante qui a quelque chose en   }
{ zone A, ou qui commence par un mot de division ou de paragraphe).    }
{ Les jetons bruts de chaque fichier passent ensuite par COPY (livres  }
{ de copie, REPLACING) puis par REPLACE ; l'analyseur lit la liste     }
{ finale (CTok).                                                       }
{ ==================================================================== }

Const
  CK_EOF = 0; CK_WORD = 1; CK_NUM = 2; CK_STR = 3; CK_PIC = 4; CK_DOT = 5;
  CK_LPAR = 6; CK_RPAR = 7; CK_COLON = 8; CK_PLUS = 9; CK_MINUS = 10;
  CK_STAR = 11; CK_SLASH = 12; CK_POW = 13; CK_EQ = 14; CK_LT = 15;
  CK_GT = 16; CK_LE = 17; CK_GE = 18; CK_NE = 19; CK_PSEQ = 20; CK_AMP = 21;

Type
  TCTok = Record
    K, O, L, Ln, Cl : LongInt;
  End;
  TCTokArr = Array[0..$3FFFFF] Of TCTok;
  PCTokArr = ^TCTokArr;

Var
  CTxt : TBuf;                      { texte des jetons }
  RTok : PCTokArr; RCnt, RCap : LongInt;   { jetons bruts }
  CTok : PCTokArr; CCnt, CCap : LongInt;   { jetons apres COPY }
  FTok : PCTokArr; FCnt, FCap : LongInt;   { jetons apres REPLACE (lus par l'analyseur) }
  CobFree, CobFixed : Boolean;      { options /FREE et /FIXED }
  LexDecComma : Boolean;            { DECIMAL-POINT IS COMMA dans le fichier }
  CopyDepth : LongInt;

Procedure TokAddTo(Var A : PCTokArr; Var N, Cap : LongInt; Const T : TCTok);
Begin
  If N + 1 >= Cap Then Grow(Pointer(A), Cap, N + 2, SizeOf(TCTok));
  A^[N] := T;
  Inc(N);
End;

Function TokText(Const T : TCTok) : String;
Var R : String; I, N : LongInt;
Begin
  R := '';
  N := T.L;
  If N > 255 Then N := 255;
  For I := 0 To N - 1 Do R[I + 1] := Chr(CTxt.P^[T.O + I]);
  R[0] := Chr(N);
  TokText := R;
End;

{ ---------------- lecture des lignes ---------------- }

Var
  LxSrc : TBuf;          { fichier en cours }
  LxFileNo : LongInt;
  LxFree : Boolean;
  LnText : Array[0..1023] Of Byte;   { texte utile de la ligne courante }
  LnCol : Array[0..1023] Of LongInt; { colonne d'origine de chaque caractere }
  LnLen, LnNo, LnInd : LongInt;      { LnInd : indicateur (format fixe) }
  LnAreaA : Boolean;                 { quelque chose en zone A }
  LxOfs : LongInt;                   { position dans LxSrc }
  InIdent, SkipEntry : Boolean;
  PicNext : LongInt;                 { 1 : le prochain jeton est une chaine PICTURE }
  LastTokK : LongInt;
  CurTok : TCTok;

Function UpC(C : LongInt) : LongInt;
Begin
  If (C >= 97) And (C <= 122) Then UpC := C - 32 Else UpC := C;
End;

{ format devine d'apres les premieres lignes }
Function GuessFree(Var B : TBuf) : Boolean;
Var I, St, L, C, K : LongInt; Lines : LongInt;
Begin
  GuessFree := False;
  I := 0; Lines := 0;
  While (I < B.Len) And (Lines < 400) Do
  Begin
    St := I;
    While (I < B.Len) And (B.P^[I] <> 10) Do Inc(I);
    L := I - St;
    If (L > 0) And (B.P^[St + L - 1] = 13) Then Dec(L);
    Inc(I); Inc(Lines);
    { ligne vide }
    K := 0;
    While (K < L) And (B.P^[St + K] = 32) Do Inc(K);
    If K >= L Then Continue;
    { directive >>SOURCE }
    If (L - K > 2) And (B.P^[St + K] = Ord('>')) And (B.P^[St + K + 1] = Ord('>')) Then Continue;
    { commentaire *> en debut de ligne : format libre probable }
    If (K < 6) And (B.P^[St + K] = Ord('*')) And (K + 1 < L) And (B.P^[St + K + 1] = Ord('>')) Then
    Begin GuessFree := True; Exit; End;
    For K := 0 To 5 Do
      If K < L Then
      Begin
        C := B.P^[St + K];
        If Not ((C = 32) Or (C = 9) Or ((C >= 48) And (C <= 57))) Then Begin GuessFree := True; Exit; End;
      End;
    If L > 6 Then
    Begin
      C := B.P^[St + 6];
      If Not ((C = 32) Or (C = Ord('*')) Or (C = Ord('/')) Or (C = Ord('-')) Or (C = Ord('D')) Or (C = Ord('d')) Or (C = Ord('$')) Or (C = Ord('>'))) Then
      Begin GuessFree := True; Exit; End;
    End;
  End;
End;

{ ligne suivante dans LnText ; False a la fin du fichier }
Function NextLine : Boolean;
Var St, L, I, K, C, Lim : LongInt; S : String;
Begin
  NextLine := False;
  If LxOfs >= LxSrc.Len Then Exit;
  St := LxOfs;
  While (LxOfs < LxSrc.Len) And (LxSrc.P^[LxOfs] <> 10) Do Inc(LxOfs);
  L := LxOfs - St;
  If LxOfs < LxSrc.Len Then Inc(LxOfs);
  If (L > 0) And (LxSrc.P^[St + L - 1] = 13) Then Dec(L);
  Inc(LnNo);
  NextLine := True;
  LnLen := 0; LnInd := 32; LnAreaA := False;
  { directive >>SOURCE FORMAT (n'importe ou) }
  K := 0;
  While (K < L) And ((LxSrc.P^[St + K] = 32) Or (LxSrc.P^[St + K] = 9)) Do Inc(K);
  If (Not LxFree) And (K = 6) And (L > 7) And (LxSrc.P^[St + 6] <> 32) Then K := 7;
  If (K + 1 < L) And (LxSrc.P^[St + K] = Ord('>')) And (LxSrc.P^[St + K + 1] = Ord('>')) Then
  Begin
    S := '';
    For I := K To L - 1 Do If Length(S) < 200 Then S := S + Chr(UpC(LxSrc.P^[St + I]));
    If Pos('SOURCE', S) > 0 Then
    Begin
      If Pos('FREE', S) > 0 Then LxFree := True
      Else If Pos('FIXED', S) > 0 Then LxFree := False;
    End;
    { >>D (mise au point) et autres directives : ignorees }
    Exit;
  End;
  If (K < L) And (LxSrc.P^[St + K] = Ord('$')) And (K < 7) Then Exit;   { $SET ... }
  If LxFree Then
  Begin
    Lim := L;
    If Lim > 1000 Then Lim := 1000;
    For I := 0 To Lim - 1 Do
    Begin
      C := LxSrc.P^[St + I];
      If C = 9 Then C := 32;
      LnText[LnLen] := C; LnCol[LnLen] := I + 1; Inc(LnLen);
    End;
    LnAreaA := (LnLen > 0) And (LnText[0] <> 32);
  End
  Else
  Begin
    If L < 7 Then Exit;
    LnInd := LxSrc.P^[St + 6];
    If (LnInd = Ord('*')) Or (LnInd = Ord('/')) Or (LnInd = Ord('D')) Or (LnInd = Ord('d')) Or (LnInd = Ord('$')) Then
    Begin
      LnLen := 0;
      Exit;
    End;
    Lim := L;
    If Lim > 72 Then Lim := 72;
    For I := 7 To Lim - 1 Do
    Begin
      C := LxSrc.P^[St + I];
      If C = 9 Then C := 32;
      LnText[LnLen] := C; LnCol[LnLen] := I + 1; Inc(LnLen);
    End;
    For I := 0 To 3 Do If (I < LnLen) And (LnText[I] <> 32) Then LnAreaA := True;
  End;
End;

Procedure LexErrAt(Col : LongInt; Const Msg : String);
Begin
  ErrorAt(LnNo, (LxFileNo Shl 16) Or Col, Msg);
End;

Procedure LexWarnAt(Col : LongInt; Const Msg : String);
Begin
  WarnAt(LnNo, (LxFileNo Shl 16) Or Col, Msg);
End;

Procedure PutTok(K, Col : LongInt; St, Len : LongInt);
Var W : String; I : LongInt;
Begin
  CurTok.K := K;
  CurTok.O := St; CurTok.L := Len;
  CurTok.Ln := LnNo;
  CurTok.Cl := (LxFileNo Shl 16) Or Col;
  TokAddTo(RTok, RCnt, RCap, CurTok);
  LastTokK := K;
  { mot-cle qui peut preceder un litteral signe (VALUE -1, MOVE -5 TO ...) : traite comme un separateur }
  If K = CK_WORD Then
  Begin
    W := '';
    If Len <= 12 Then For I := 0 To Len - 1 Do W := W + Chr(CTxt.P^[St + I]);
    If (W = 'VALUE') Or (W = 'VALUES') Or (W = 'IS') Or (W = 'ARE') Or (W = 'THRU') Or (W = 'THROUGH') Or (W = 'TO') Or
      (W = 'BY') Or (W = 'FROM') Or (W = 'INTO') Or (W = 'GIVING') Or (W = 'WHEN') Or (W = 'ALSO') Or (W = 'DISPLAY') Or
      (W = 'MOVE') Or (W = 'ADD') Or (W = 'SUBTRACT') Or (W = 'MULTIPLY') Or (W = 'DIVIDE') Or (W = 'USING') Or
      (W = 'CONTENT') Or (W = 'REFERENCE') Or (W = 'THAN') Or (W = 'EQUAL') Or (W = 'AND') Or (W = 'OR') Or
      (W = 'NOT') Or (W = 'RETURNING') Or (W = 'VARYING') Or (W = 'UNTIL') Or (W = 'COMPUTE') Or (W = 'IF') Then
      LastTokK := CK_EOF;
  End;
End;

Function IsWordCh(C : LongInt) : Boolean;
Begin
  IsWordCh := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
    ((C >= 48) And (C <= 57)) Or (C = 45) Or (C = 95);
End;

Function IsDigitC(C : LongInt) : Boolean;
Begin
  IsDigitC := (C >= 48) And (C <= 57);
End;

Function HexV(C : LongInt) : LongInt;
Begin
  C := UpC(C);
  If (C >= 48) And (C <= 57) Then HexV := C - 48
  Else If (C >= 65) And (C <= 70) Then HexV := C - 55
  Else HexV := -1;
End;

Function WordIs(St, Len : LongInt; Const W : String) : Boolean;
Var I : LongInt;
Begin
  WordIs := False;
  If Len <> Length(W) Then Exit;
  For I := 1 To Len Do If CTxt.P^[St + I - 1] <> Ord(W[I]) Then Exit;
  WordIs := True;
End;

Function IsEntryPara(St, Len : LongInt) : Boolean;
Begin
  IsEntryPara := WordIs(St, Len, 'AUTHOR') Or WordIs(St, Len, 'INSTALLATION') Or
    WordIs(St, Len, 'DATE-WRITTEN') Or WordIs(St, Len, 'DATE-COMPILED') Or
    WordIs(St, Len, 'SECURITY') Or WordIs(St, Len, 'REMARKS');
End;

{ premier mot de la ligne courante (majuscules) }
Function FirstWordOfLine : String;
Var I : LongInt; S : String;
Begin
  I := 0; S := '';
  While (I < LnLen) And (LnText[I] = 32) Do Inc(I);
  While (I < LnLen) And IsWordCh(LnText[I]) And (Length(S) < 40) Do Begin S := S + Chr(UpC(LnText[I])); Inc(I); End;
  FirstWordOfLine := S;
End;

Function EndsEntry(Const W : String) : Boolean;
Begin
  EndsEntry := (W = 'AUTHOR') Or (W = 'INSTALLATION') Or (W = 'DATE-WRITTEN') Or
    (W = 'DATE-COMPILED') Or (W = 'SECURITY') Or (W = 'REMARKS') Or
    (W = 'ENVIRONMENT') Or (W = 'DATA') Or (W = 'PROCEDURE') Or (W = 'IDENTIFICATION') Or
    (W = 'ID') Or (W = 'PROGRAM-ID') Or (W = 'END');
End;

{ analyse lexicale d'un fichier entier (jetons bruts ajoutes a RTok) }
Procedure LexCobol(Var B : TBuf; FileNo : LongInt);
Var
  P, C, Col, St, Q, D, Nd, K, Dp : LongInt;
  InLit, Cont : Boolean;
  LitQ, LitKind, LitSt, LitCol, LitLn : LongInt;
  W : String;
  Done : Boolean;

  Procedure FinishLit;
  Begin
    { hexadecimal : decodage }
    If LitKind = 1 Then
    Begin
      K := LitSt; D := LitSt;
      While K + 1 < CTxt.Len Do
      Begin
        If (HexV(CTxt.P^[K]) < 0) Or (HexV(CTxt.P^[K + 1]) < 0) Then
        Begin ErrorAt(LitLn, (LxFileNo Shl 16) Or LitCol, 'litt' + #130 + 'ral hexad' + #130 + 'cimal incorrect'); Break; End;
        CTxt.P^[D] := HexV(CTxt.P^[K]) * 16 + HexV(CTxt.P^[K + 1]);
        Inc(D); Inc(K, 2);
      End;
      If (CTxt.Len - LitSt) Mod 2 <> 0 Then ErrorAt(LitLn, (LxFileNo Shl 16) Or LitCol, 'litt' + #130 + 'ral hexad' + #130 + 'cimal de longueur impaire');
      CTxt.Len := D;
    End
    Else If LitKind = 2 Then BufB(CTxt, 0);
    CurTok.K := CK_STR; CurTok.O := LitSt; CurTok.L := CTxt.Len - LitSt;
    CurTok.Ln := LitLn; CurTok.Cl := (LxFileNo Shl 16) Or LitCol;
    TokAddTo(RTok, RCnt, RCap, CurTok);
    LastTokK := CK_STR;
    If (CurTok.L = 0) And (LitKind <> 2) Then
    Begin
      { litteral vide : accepte (COBOL 2002), un blanc }
      BufB(CTxt, 32);
      RTok^[RCnt - 1].L := 1;
    End;
    InLit := False;
  End;

Begin
  LxSrc := B;
  LxFileNo := FileNo;
  LxOfs := 0; LnNo := 0;
  If CobFree Then LxFree := True
  Else If CobFixed Then LxFree := False
  Else LxFree := GuessFree(B);
  InLit := False; InIdent := False; SkipEntry := False;
  PicNext := 0; LastTokK := CK_EOF;
  LitQ := 0; LitKind := 0; LitSt := 0; LitCol := 0; LitLn := 0;
  While NextLine Do
  Begin
    If LnLen = 0 Then Continue;
    Cont := (Not LxFree) And (LnInd = Ord('-'));
    P := 0;
    If SkipEntry Then
    Begin
      If LxFree Then
      Begin
        If EndsEntry(FirstWordOfLine) Then SkipEntry := False Else Continue;
      End
      Else
      Begin
        If LnAreaA Or EndsEntry(FirstWordOfLine) Then SkipEntry := False Else Continue;
      End;
    End;
    If InLit Then
    Begin
      If Not Cont Then
      Begin
        ErrorAt(LitLn, (LxFileNo Shl 16) Or LitCol, 'litt' + #130 + 'ral non termin' + #130);
        FinishLit;
      End
      Else
      Begin
        { suite : apres le premier guillemet }
        While (P < LnLen) And (LnText[P] = 32) Do Inc(P);
        If (P < LnLen) And ((LnText[P] = 39) Or (LnText[P] = 34)) Then Inc(P)
        Else LexErrAt(LnCol[P], 'guillemet attendu au d' + #130 + 'but de la ligne de suite');
      End;
    End
    Else If Cont Then
    Begin
      { suite d'un mot coupe : rattache au jeton precedent s'il est colle }
    End;
    While P < LnLen Do
    Begin
      If InLit Then
      Begin
        C := LnText[P];
        If C = LitQ Then
        Begin
          If (P + 1 < LnLen) And (LnText[P + 1] = LitQ) Then
          Begin BufB(CTxt, C); Inc(P, 2); Continue; End;
          Inc(P);
          FinishLit;
          Continue;
        End;
        BufB(CTxt, C);
        Inc(P);
        If (P >= LnLen) And Not LxFree Then
        Begin
          { litteral qui continue : blancs jusqu'a la colonne 72 }
          K := LnCol[LnLen - 1] + 1;
          While K <= 72 Do Begin BufB(CTxt, 32); Inc(K); End;
        End;
        Continue;
      End;
      C := LnText[P];
      Col := LnCol[P];
      If (C = 32) Or (C = 9) Then Begin Inc(P); Continue; End;
      { commentaire en fin de ligne }
      If (C = Ord('*')) And (P + 1 < LnLen) And (LnText[P + 1] = Ord('>')) Then Break;
      { chaine PICTURE }
      If (PicNext = 1) And (C <> 32) Then
      Begin
        W := '';
        St := CTxt.Len;
        If (UpC(C) = Ord('I')) And (P + 2 < LnLen) And (UpC(LnText[P + 1]) = Ord('S')) And (LnText[P + 2] = 32) Then
        Begin
          { PIC IS ... }
          BufB(CTxt, Ord('I')); BufB(CTxt, Ord('S'));
          PutTok(CK_WORD, Col, St, 2);
          Inc(P, 2);
          Continue;
        End;
        While (P < LnLen) And (LnText[P] <> 32) Do
        Begin
          C := LnText[P];
          If ((C = Ord('.')) Or (C = Ord(',')) Or (C = Ord(';'))) And ((P + 1 >= LnLen) Or (LnText[P + 1] = 32)) Then Break;
          BufB(CTxt, UpC(C));
          Inc(P);
        End;
        PutTok(CK_PIC, Col, St, CTxt.Len - St);
        PicNext := 0;
        Continue;
      End;
      { litteraux alphanumeriques }
      If (C = 39) Or (C = 34) Or
        (((UpC(C) = Ord('X')) Or (UpC(C) = Ord('Z')) Or (UpC(C) = Ord('N')) Or (UpC(C) = Ord('H'))) And
         (P + 1 < LnLen) And ((LnText[P + 1] = 39) Or (LnText[P + 1] = 34))) Then
      Begin
        LitKind := 0;
        If UpC(C) = Ord('X') Then LitKind := 1
        Else If UpC(C) = Ord('H') Then LitKind := 1
        Else If UpC(C) = Ord('Z') Then LitKind := 2
        Else If UpC(C) = Ord('N') Then LitKind := 3;
        If (C <> 39) And (C <> 34) Then Inc(P);
        LitQ := LnText[P];
        Inc(P);
        InLit := True;
        LitSt := CTxt.Len;
        LitCol := Col; LitLn := LnNo;
        If (P >= LnLen) And Not LxFree Then
        Begin
          K := LnCol[LnLen - 1] + 1;
          While K <= 72 Do Begin BufB(CTxt, 32); Inc(K); End;
        End;
        Continue;
      End;
      { nombres (signe colle au chiffre si le jeton precedent n'est pas un operande) }
      If IsDigitC(C) Or
        (((C = Ord('.')) Or (LexDecComma And (C = Ord(',')))) And (P + 1 < LnLen) And IsDigitC(LnText[P + 1]) And
         ((P = 0) Or (LnText[P - 1] = 32) Or (LnText[P - 1] = Ord('(')) Or (LnText[P - 1] = 9))) Or
        (((C = Ord('+')) Or (C = Ord('-'))) And (P + 1 < LnLen) And
         (IsDigitC(LnText[P + 1]) Or (((LnText[P + 1] = Ord('.')) Or (LexDecComma And (LnText[P + 1] = Ord(',')))) And (P + 2 < LnLen) And IsDigitC(LnText[P + 2]))) And
         Not (LastTokK In [CK_WORD, CK_NUM, CK_STR, CK_RPAR])) Then
      Begin
        { un mot qui commence par des chiffres (1ST-PART) ? }
        If IsDigitC(C) Then
        Begin
          K := P;
          While (K < LnLen) And IsWordCh(LnText[K]) Do Inc(K);
          { tirets finaux : separes }
          While (K > P + 1) And (LnText[K - 1] = 45) Do Dec(K);
          Nd := 0;
          For Q := P To K - 1 Do If Not IsDigitC(LnText[Q]) Then Inc(Nd);
          If Nd > 0 Then
          Begin
            { contient des lettres ou des tirets : c'est un mot (1ST-PART) }
            St := CTxt.Len;
            While P < K Do Begin BufB(CTxt, UpC(LnText[P])); Inc(P); End;
            PutTok(CK_WORD, Col, St, CTxt.Len - St);
            Continue;
          End;
        End;
        St := CTxt.Len;
        If (C = Ord('+')) Or (C = Ord('-')) Then Begin BufB(CTxt, C); Inc(P); End;
        Dp := 0;
        While P < LnLen Do
        Begin
          C := LnText[P];
          If IsDigitC(C) Then Begin BufB(CTxt, C); Inc(P); End
          Else If (Dp = 0) And (((C = Ord('.')) And Not LexDecComma) Or ((C = Ord(',')) And LexDecComma)) And
            (P + 1 < LnLen) And IsDigitC(LnText[P + 1]) Then
          Begin BufB(CTxt, Ord('.')); Dp := 1; Inc(P); End
          Else Break;
        End;
        { exposant (litteral flottant de COBOL 2002) }
        If (P + 1 < LnLen) And (UpC(LnText[P]) = Ord('E')) And
          (IsDigitC(LnText[P + 1]) Or (((LnText[P + 1] = Ord('+')) Or (LnText[P + 1] = Ord('-'))) And (P + 2 < LnLen) And IsDigitC(LnText[P + 2]))) Then
        Begin
          BufB(CTxt, Ord('E')); Inc(P);
          If (LnText[P] = Ord('+')) Or (LnText[P] = Ord('-')) Then Begin BufB(CTxt, LnText[P]); Inc(P); End;
          While (P < LnLen) And IsDigitC(LnText[P]) Do Begin BufB(CTxt, LnText[P]); Inc(P); End;
        End;
        PutTok(CK_NUM, Col, St, CTxt.Len - St);
        Continue;
      End;
      { etiquette :XXX: (remplacement partiel a la IBM) : mot qui contient les deux-points }
      If (C = 58) And (P + 2 < LnLen) And IsWordCh(LnText[P + 1]) And (LnText[P + 1] <> 45) Then
      Begin
        K := P + 1;
        While (K < LnLen) And IsWordCh(LnText[K]) Do Inc(K);
        If (K < LnLen) And (LnText[K] = 58) Then
        Begin
          St := CTxt.Len;
          Inc(K);
          While (K < LnLen) And (IsWordCh(LnText[K]) Or (LnText[K] = 58)) Do Inc(K);
          While P < K Do Begin BufB(CTxt, UpC(LnText[P])); Inc(P); End;
          PutTok(CK_WORD, Col, St, CTxt.Len - St);
          Continue;
        End;
      End;
      { mots }
      If IsWordCh(C) And (C <> 45) Then
      Begin
        St := CTxt.Len;
        { suite d'un mot coupe en fin de ligne (format fixe) }
        While (P < LnLen) And IsWordCh(LnText[P]) Do Begin BufB(CTxt, UpC(LnText[P])); Inc(P); End;
        If Cont And (RCnt > 0) And (RTok^[RCnt - 1].K = CK_WORD) And (RTok^[RCnt - 1].Ln = LnNo - 1) And (Col <= 12) Then
        Begin
          { rattache : recopie le debut }
          W := TokText(RTok^[RCnt - 1]);
          K := CTxt.Len - St;
          BufNeed(CTxt, Length(W));
          Move(CTxt.P^[St], CTxt.P^[St + Length(W)], K);
          For D := 1 To Length(W) Do CTxt.P^[St + D - 1] := Ord(W[D]);
          Inc(CTxt.Len, Length(W));
          Dec(RCnt);
          Col := RTok^[RCnt].Cl And $FFFF;
        End;
        { tiret final : separe }
        While (CTxt.Len - St > 1) And (CTxt.P^[CTxt.Len - 1] = 45) Do Begin Dec(CTxt.Len); Dec(P); End;
        PutTok(CK_WORD, Col, St, CTxt.Len - St);
        If WordIs(St, CTxt.Len - St, 'PIC') Or WordIs(St, CTxt.Len - St, 'PICTURE') Then PicNext := 1;
        If WordIs(St, CTxt.Len - St, 'IDENTIFICATION') Or WordIs(St, CTxt.Len - St, 'ID') Then InIdent := True
        Else If WordIs(St, CTxt.Len - St, 'ENVIRONMENT') Or WordIs(St, CTxt.Len - St, 'DATA') Or WordIs(St, CTxt.Len - St, 'PROCEDURE') Then InIdent := False;
        If InIdent And IsEntryPara(St, CTxt.Len - St) Then
        Begin
          { paragraphe commentaire : le point, puis le reste est ignore }
          While (P < LnLen) And (LnText[P] = 32) Do Inc(P);
          If (P < LnLen) And (LnText[P] = Ord('.')) Then
          Begin
            BufB(CTxt, Ord('.'));
            PutTok(CK_DOT, LnCol[P], CTxt.Len - 1, 1);
          End;
          SkipEntry := True;
          Break;
        End;
        Continue;
      End;
      Inc(P);
      St := CTxt.Len;
      Case Chr(C) Of
        '.' : Begin BufB(CTxt, C); PutTok(CK_DOT, Col, St, 1); End;
        ',', ';' : ;
        '(' : Begin BufB(CTxt, C); PutTok(CK_LPAR, Col, St, 1); End;
        ')' : Begin BufB(CTxt, C); PutTok(CK_RPAR, Col, St, 1); End;
        ':' : Begin BufB(CTxt, C); PutTok(CK_COLON, Col, St, 1); End;
        '+' : Begin BufB(CTxt, C); PutTok(CK_PLUS, Col, St, 1); End;
        '-' : Begin BufB(CTxt, C); PutTok(CK_MINUS, Col, St, 1); End;
        '&' : Begin BufB(CTxt, C); PutTok(CK_AMP, Col, St, 1); End;
        '/' : Begin BufB(CTxt, C); PutTok(CK_SLASH, Col, St, 1); End;
        '*' : If (P < LnLen) And (LnText[P] = Ord('*')) Then
              Begin Inc(P); BufStr(CTxt, '**'); PutTok(CK_POW, Col, St, 2); End
              Else Begin BufB(CTxt, C); PutTok(CK_STAR, Col, St, 1); End;
        '=' : If (P < LnLen) And (LnText[P] = Ord('=')) Then
              Begin Inc(P); BufStr(CTxt, '=='); PutTok(CK_PSEQ, Col, St, 2); End
              Else Begin BufB(CTxt, C); PutTok(CK_EQ, Col, St, 1); End;
        '<' : If (P < LnLen) And (LnText[P] = Ord('=')) Then
              Begin Inc(P); BufStr(CTxt, '<='); PutTok(CK_LE, Col, St, 2); End
              Else If (P < LnLen) And (LnText[P] = Ord('>')) Then
              Begin Inc(P); BufStr(CTxt, '<>'); PutTok(CK_NE, Col, St, 2); End
              Else Begin BufB(CTxt, C); PutTok(CK_LT, Col, St, 1); End;
        '>' : If (P < LnLen) And (LnText[P] = Ord('=')) Then
              Begin Inc(P); BufStr(CTxt, '>='); PutTok(CK_GE, Col, St, 2); End
              Else Begin BufB(CTxt, C); PutTok(CK_GT, Col, St, 1); End;
      Else
        LexErrAt(Col, 'caract' + #138 + 're inattendu (code ' + IStr(C) + ')');
      End;
    End;
    { PICTURE coupe apres IS }
    If (PicNext = 1) And (LastTokK <> CK_WORD) Then PicNext := 0;
  End;
  If InLit Then
  Begin
    ErrorAt(LitLn, (LxFileNo Shl 16) Or LitCol, 'litt' + #130 + 'ral non termin' + #130);
    FinishLit;
  End;
  Done := True;
  CurTok.K := CK_EOF; CurTok.O := 0; CurTok.L := 0; CurTok.Ln := LnNo + 1; CurTok.Cl := (LxFileNo Shl 16) Or 1;
  TokAddTo(RTok, RCnt, RCap, CurTok);
End;

{ DECIMAL-POINT IS COMMA present dans le texte ? }
Function HasDecComma(Var B : TBuf) : Boolean;
Var I, K, St : LongInt; S : String; C : LongInt;
Begin
  HasDecComma := False;
  S := '';
  For I := 0 To B.Len - 1 Do
  Begin
    C := UpC(B.P^[I]);
    If (C = 32) Or (C = 9) Or (C = 10) Or (C = 13) Then
    Begin
      If (S <> '') And (S[Length(S)] <> ' ') Then S := S + ' ';
    End
    Else S := S + Chr(C);
    If Length(S) > 60 Then Delete(S, 1, Length(S) - 40);
    If Pos('DECIMAL-POINT IS COMMA', S) > 0 Then Begin HasDecComma := True; Exit; End;
    If Pos('DECIMAL-POINT COMMA', S) > 0 Then Begin HasDecComma := True; Exit; End;
  End;
End;

{ ---------------- COPY et REPLACE ---------------- }

Const
  MAX_REPL = 64;

Type
  TRepl = Record
    FromO, FromN, ToO, ToN : LongInt;    { suites de jetons (dans PTok) }
    Mode : LongInt;                       { 0 texte, 1 LEADING, 2 TRAILING }
  End;
  TReplList = Array[0..MAX_REPL - 1] Of TRepl;

Var
  PTok : PCTokArr; PCnt, PCap : LongInt;  { textes de remplacement }
  CopyDirs : Array[1..8] Of String[127];
  CopyDirN : LongInt;
  ReplOn : Boolean;
  ReplN : LongInt;
  Repl : TReplList;

Function SameTok(Const A, B : TCTok) : Boolean;
Var I : LongInt;
Begin
  SameTok := False;
  If (A.K <> B.K) Or (A.L <> B.L) Then Exit;
  For I := 0 To A.L - 1 Do If CTxt.P^[A.O + I] <> CTxt.P^[B.O + I] Then Exit;
  SameTok := True;
End;

Function RTokIs(I : LongInt; Const W : String) : Boolean;
Begin
  RTokIs := (RTok^[I].K = CK_WORD) And WordIs(RTok^[I].O, RTok^[I].L, W);
End;

{ lit un operande de REPLACING : ==texte==, mot, litteral ; rend la suite dans PTok }
Function ReplOperand(Var I : LongInt; Var O, N : LongInt) : Boolean;
Var T : TCTok;
Begin
  ReplOperand := True;
  O := PCnt; N := 0;
  If RTok^[I].K = CK_PSEQ Then
  Begin
    Inc(I);
    While (RTok^[I].K <> CK_PSEQ) And (RTok^[I].K <> CK_EOF) Do
    Begin
      T := RTok^[I];
      TokAddTo(PTok, PCnt, PCap, T);
      Inc(N); Inc(I);
    End;
    If RTok^[I].K = CK_PSEQ Then Inc(I)
    Else Begin ErrorAt(RTok^[I].Ln, RTok^[I].Cl, '== attendu'); ReplOperand := False; End;
    Exit;
  End;
  If RTok^[I].K In [CK_WORD, CK_NUM, CK_STR] Then
  Begin
    T := RTok^[I];
    TokAddTo(PTok, PCnt, PCap, T);
    Inc(N); Inc(I);
    { identificateur qualifie ou indice : OF/IN x, (...) }
    While (RTok^[I].K = CK_WORD) And (RTokIs(I, 'OF') Or RTokIs(I, 'IN')) And (RTok^[I + 1].K = CK_WORD) Do
    Begin
      T := RTok^[I]; TokAddTo(PTok, PCnt, PCap, T); Inc(I);
      T := RTok^[I]; TokAddTo(PTok, PCnt, PCap, T); Inc(I);
      Inc(N, 2);
    End;
    Exit;
  End;
  ErrorAt(RTok^[I].Ln, RTok^[I].Cl, 'op' + #130 + 'rande de REPLACING attendu');
  ReplOperand := False;
End;

{ lecture des REPLACING (de COPY ou de REPLACE) jusqu'au point }
Procedure ParseReplacing(Var I : LongInt; Var List : TReplList; Var Cnt : LongInt);
Var Md, FO, FN, TO_, TN : LongInt;
Begin
  Cnt := 0;
  While (RTok^[I].K <> CK_DOT) And (RTok^[I].K <> CK_EOF) Do
  Begin
    Md := 0;
    If RTokIs(I, 'LEADING') Then Begin Md := 1; Inc(I); End
    Else If RTokIs(I, 'TRAILING') Then Begin Md := 2; Inc(I); End;
    If Not ReplOperand(I, FO, FN) Then Exit;
    If Not RTokIs(I, 'BY') Then Begin ErrorAt(RTok^[I].Ln, RTok^[I].Cl, 'BY attendu'); Exit; End;
    Inc(I);
    If Not ReplOperand(I, TO_, TN) Then Exit;
    If Cnt < MAX_REPL Then
    Begin
      List[Cnt].FromO := FO; List[Cnt].FromN := FN;
      List[Cnt].ToO := TO_; List[Cnt].ToN := TN;
      List[Cnt].Mode := Md;
      Inc(Cnt);
    End;
    If (FN = 0) Then ErrorAt(RTok^[I].Ln, RTok^[I].Cl, 'texte vide a remplacer');
  End;
End;

Function SearchCopy(Const Nm, Lib, FromDir : String) : String;
Var Bases : Array[1..6] Of String[64]; Exts : Array[1..8] Of String[8]; Dirs : Array[0..40] Of String[127];
  ND, I, J, K : LongInt; D, N8 : String;
Begin
  SearchCopy := '';
  N8 := Copy(Nm, 1, 8);
  Bases[1] := Nm; Bases[2] := UpStr(Nm); Bases[3] := LoStr(Nm);
  Bases[4] := N8; Bases[5] := UpStr(N8); Bases[6] := LoStr(N8);
  Exts[1] := ''; Exts[2] := '.CPY'; Exts[3] := '.cpy'; Exts[4] := '.CBL'; Exts[5] := '.cbl';
  Exts[6] := '.COB'; Exts[7] := '.cob'; Exts[8] := '.CPB';
  ND := 0;
  Dirs[0] := FromDir;
  If MainDir <> FromDir Then Begin Inc(ND); Dirs[ND] := MainDir; End;
  For I := 1 To Opt.IncCnt Do
  Begin
    D := Opt.IncDirs[I];
    If (D <> '') And Not (D[Length(D)] In ['\', '/', ':']) Then
    Begin
      If Pos('/', D) > 0 Then D := D + '/' Else D := D + '\';
    End;
    If ND < 39 Then Begin Inc(ND); Dirs[ND] := D; End;
  End;
  If Lib <> '' Then
    For I := 0 To ND Do
      If ND < 40 Then
      Begin
        If Pos('/', Dirs[I]) > 0 Then D := Dirs[I] + Lib + '/' Else D := Dirs[I] + Lib + '\';
        Inc(ND); Dirs[ND] := D;
      End;
  { nom avec chemin ou extension : tel quel d'abord }
  If FileExists(Nm) And ((Pos('/', Nm) > 0) Or (Pos('\', Nm) > 0)) Then Begin SearchCopy := Nm; Exit; End;
  For I := 0 To ND Do
    For J := 1 To 6 Do
      For K := 1 To 8 Do
        If FileExists(Dirs[I] + Bases[J] + Exts[K]) Then
        Begin
          SearchCopy := Dirs[I] + Bases[J] + Exts[K];
          Exit;
        End;
End;

Procedure ExpandTokens(From, To_ : LongInt; Var RL : TReplList; RN : LongInt; Const Dir : String); Forward;

{ recopie les jetons From..To_-1 de RTok dans CTok, en traitant COPY }
Procedure LexCopyFile(Const Path : String; Var RL : TReplList; RN : LongInt; Ln, Cl : LongInt);
Var B : TBuf; T0, T1, F : LongInt; SaveDC : Boolean;
Begin
  If SrcCnt >= MAX_FILES Then Begin ErrorAt(Ln, Cl, 'trop de fichiers sources'); Exit; End;
  If Not LoadFile(Path, B) Then Begin ErrorAt(Ln, Cl, 'impossible de lire le livre de copie ' + Path); Exit; End;
  Inc(SrcCnt);
  SrcName[SrcCnt] := Path;
  SrcLines[SrcCnt] := BufLines(B);
  F := SrcCnt;
  SaveDC := LexDecComma;
  If HasDecComma(B) Then LexDecComma := True;
  T0 := RCnt;
  LexCobol(B, F);
  T1 := RCnt - 1;   { sans le jeton de fin }
  LexDecComma := SaveDC;
  Inc(CopyDepth);
  If CopyDepth > 16 Then ErrorAt(Ln, Cl, 'COPY imbriqu' + #130 + 's trop profond' + #130 + 'ment (boucle ?)')
  Else ExpandTokens(T0, T1, RL, RN, FileDir(Path));
  Dec(CopyDepth);
End;

{ un remplacement s'applique-t-il en I ? (rend le nombre de jetons couverts) }
Function MatchRepl(I, Lim : LongInt; Const R : TRepl) : LongInt;
Var K : LongInt;
Begin
  MatchRepl := 0;
  If R.Mode <> 0 Then Exit;
  If I + R.FromN > Lim Then Exit;
  For K := 0 To R.FromN - 1 Do
    If Not SameTok(RTok^[I + K], PTok^[R.FromO + K]) Then Exit;
  MatchRepl := R.FromN;
End;

Procedure EmitRepl(Const Src : TCTok; Const R : TRepl);
Var K : LongInt; T : TCTok;
Begin
  For K := 0 To R.ToN - 1 Do
  Begin
    T := PTok^[R.ToO + K];
    T.Ln := Src.Ln; T.Cl := Src.Cl;
    TokAddTo(CTok, CCnt, CCap, T);
  End;
End;

{ LEADING / TRAILING : remplacement partiel d'un mot }
Function WordIs2(A, B, L : LongInt) : Boolean;
Var I : LongInt;
Begin
  WordIs2 := False;
  For I := 0 To L - 1 Do If CTxt.P^[A + I] <> CTxt.P^[B + I] Then Exit;
  WordIs2 := True;
End;

Function PartialRepl(Const Src : TCTok; Const R : TRepl; Var T : TCTok) : Boolean;
Var F, B : TCTok; I, St, LnB : LongInt; Ok : Boolean;
Begin
  PartialRepl := False;
  If (R.FromN <> 1) Or (Src.K <> CK_WORD) Then Exit;
  F := PTok^[R.FromO];
  { ==:TAG:== : remplace l'etiquette partout dans le mot }
  If (R.Mode = 0) And (F.K = CK_WORD) And (F.L >= 3) And (CTxt.P^[F.O] = 58) And (CTxt.P^[F.O + F.L - 1] = 58) Then
  Begin
    If R.ToN > 0 Then B := PTok^[R.ToO] Else Begin B.L := 0; B.O := 0; End;
    St := CTxt.Len;
    I := 0; Ok := False;
    While I < Src.L Do
    Begin
      If (I + F.L <= Src.L) And WordIs2(Src.O + I, F.O, F.L) Then
      Begin
        For LnB := 0 To B.L - 1 Do BufB(CTxt, CTxt.P^[B.O + LnB]);
        Inc(I, F.L);
        Ok := True;
      End
      Else
      Begin
        BufB(CTxt, CTxt.P^[Src.O + I]);
        Inc(I);
      End;
    End;
    If Not Ok Then Begin CTxt.Len := St; Exit; End;
    T := Src;
    T.O := St; T.L := CTxt.Len - St;
    PartialRepl := True;
    Exit;
  End;
  If R.Mode = 0 Then Exit;
  If F.L > Src.L Then Exit;
  Ok := True;
  For I := 0 To F.L - 1 Do
    If R.Mode = 1 Then
    Begin
      If CTxt.P^[Src.O + I] <> CTxt.P^[F.O + I] Then Ok := False;
    End
    Else
    Begin
      If CTxt.P^[Src.O + Src.L - F.L + I] <> CTxt.P^[F.O + I] Then Ok := False;
    End;
  If Not Ok Then Exit;
  St := CTxt.Len;
  If R.ToN > 0 Then B := PTok^[R.ToO] Else Begin B.L := 0; B.O := 0; End;
  If R.Mode = 1 Then
  Begin
    For I := 0 To B.L - 1 Do BufB(CTxt, CTxt.P^[B.O + I]);
    For I := F.L To Src.L - 1 Do BufB(CTxt, CTxt.P^[Src.O + I]);
  End
  Else
  Begin
    For I := 0 To Src.L - F.L - 1 Do BufB(CTxt, CTxt.P^[Src.O + I]);
    For I := 0 To B.L - 1 Do BufB(CTxt, CTxt.P^[B.O + I]);
  End;
  T := Src;
  T.O := St; T.L := CTxt.Len - St;
  PartialRepl := True;
End;

Procedure ExpandTokens(From, To_ : LongInt; Var RL : TReplList; RN : LongInt; Const Dir : String);
Var I, K, M, LN, LC, NR : LongInt; Nm, Lib, Path : String; T : TCTok; Done : Boolean;
  Sub : TReplList;
Begin
  I := From;
  While I < To_ Do
  Begin
    If RTokIs(I, 'COPY') And ((I = From) Or (RTok^[I - 1].K <> CK_PSEQ)) Then
    Begin
      LN := RTok^[I].Ln; LC := RTok^[I].Cl;
      Inc(I);
      Nm := ''; Lib := '';
      If RTok^[I].K In [CK_WORD, CK_STR] Then Begin Nm := TokText(RTok^[I]); Inc(I); End
      Else ErrorAt(RTok^[I].Ln, RTok^[I].Cl, 'nom du livre de copie attendu apr' + #138 + 's COPY');
      If (RTokIs(I, 'OF') Or RTokIs(I, 'IN')) And (RTok^[I + 1].K In [CK_WORD, CK_STR]) Then
      Begin
        Lib := TokText(RTok^[I + 1]);
        Inc(I, 2);
      End;
      If RTokIs(I, 'SUPPRESS') Then Begin Inc(I); If RTokIs(I, 'PRINTING') Then Inc(I); End;
      NR := 0;
      If RTokIs(I, 'REPLACING') Then
      Begin
        Inc(I);
        ParseReplacing(I, Sub, NR);
      End;
      If RTok^[I].K = CK_DOT Then Inc(I)
      Else ErrorAt(RTok^[I].Ln, RTok^[I].Cl, 'point attendu apr' + #138 + 's COPY');
      If Nm <> '' Then
      Begin
        Path := SearchCopy(Nm, Lib, Dir);
        If Path = '' Then ErrorAt(LN, LC, 'livre de copie introuvable : ' + Nm)
        Else If NR > 0 Then LexCopyFile(Path, Sub, NR, LN, LC)
        Else LexCopyFile(Path, RL, RN, LN, LC);
      End;
      Continue;
    End;
    { remplacements de COPY ... REPLACING }
    Done := False;
    If RN > 0 Then
      For K := 0 To RN - 1 Do
      Begin
        M := MatchRepl(I, To_, RL[K]);
        If M > 0 Then
        Begin
          EmitRepl(RTok^[I], RL[K]);
          Inc(I, M);
          Done := True;
          Break;
        End;
        If PartialRepl(RTok^[I], RL[K], T) Then
        Begin
          TokAddTo(CTok, CCnt, CCap, T);
          Inc(I);
          Done := True;
          Break;
        End;
      End;
    If Done Then Continue;
    T := RTok^[I];
    TokAddTo(CTok, CCnt, CCap, T);
    Inc(I);
  End;
End;

{ REPLACE : sur la liste CTok, resultat dans FTok }
Procedure ApplyReplace;
Var I, K, M, J, N : LongInt; Done : Boolean; T : TCTok; Save : PCTokArr; SaveN, SaveCap : LongInt;
  Function CIs(X : LongInt; Const W : String) : Boolean;
  Begin
    CIs := (CTok^[X].K = CK_WORD) And WordIs(CTok^[X].O, CTok^[X].L, W);
  End;
Begin
  FCnt := 0;
  ReplN := 0;
  I := 0;
  While I < CCnt Do
  Begin
    If CTok^[I].K = CK_EOF Then ReplN := 0;
    If CIs(I, 'REPLACE') Then
    Begin
      If CIs(I + 1, 'OFF') Then
      Begin
        ReplN := 0;
        Inc(I, 2);
        If CTok^[I].K = CK_DOT Then Inc(I);
        Continue;
      End;
      { REPLACE [ALSO] ==a== BY ==b== ... . : relu depuis RTok par une copie temporaire }
      Save := RTok; SaveN := RCnt; SaveCap := RCap;
      RTok := Nil; RCnt := 0; RCap := 0;
      J := I + 1;
      If CIs(J, 'ALSO') Then Inc(J) Else ReplN := 0;
      While (J < CCnt) And (CTok^[J].K <> CK_DOT) And (CTok^[J].K <> CK_EOF) Do
      Begin
        T := CTok^[J]; TokAddTo(RTok, RCnt, RCap, T); Inc(J);
      End;
      T := CTok^[J]; TokAddTo(RTok, RCnt, RCap, T);
      T.K := CK_EOF; TokAddTo(RTok, RCnt, RCap, T);
      K := 0;
      ParseReplacing(K, Repl, N);
      ReplN := N;
      If RTok <> Nil Then FreeMem(RTok, RCap * SizeOf(TCTok));
      RTok := Save; RCnt := SaveN; RCap := SaveCap;
      I := J;
      If (I < CCnt) And (CTok^[I].K = CK_DOT) Then Inc(I);
      Continue;
    End;
    Done := False;
    For K := 0 To ReplN - 1 Do
    Begin
      If Repl[K].Mode <> 0 Then Continue;
      M := Repl[K].FromN;
      If (M = 0) Or (I + M > CCnt) Then Continue;
      Done := True;
      For J := 0 To M - 1 Do
        If Not SameTok(CTok^[I + J], PTok^[Repl[K].FromO + J]) Then Begin Done := False; Break; End;
      If Done Then
      Begin
        For J := 0 To Repl[K].ToN - 1 Do
        Begin
          T := PTok^[Repl[K].ToO + J];
          T.Ln := CTok^[I].Ln; T.Cl := CTok^[I].Cl;
          TokAddTo(FTok, FCnt, FCap, T);
        End;
        Inc(I, M);
        Break;
      End;
    End;
    If Done Then Continue;
    T := CTok^[I];
    TokAddTo(FTok, FCnt, FCap, T);
    Inc(I);
  End;
End;

{ lecture d'un source principal : jetons ajoutes a CTok (avant REPLACE) }
Function LexMainFile(Const Path : String; FileNo : LongInt) : Boolean;
Var B : TBuf; T0, T1 : LongInt; Dummy : TReplList;
Begin
  LexMainFile := False;
  If Not LoadFile(Path, B) Then
  Begin
    ErrorNoPos('impossible de lire le fichier ' + Path);
    Exit;
  End;
  SrcLines[FileNo] := BufLines(B);
  PrgFile(FileNo, SrcCnt, SrcLines[FileNo], FileBase(Path));
  PrgSet(1, 5);
  LexDecComma := HasDecComma(B);
  T0 := RCnt;
  LexCobol(B, FileNo);
  T1 := RCnt - 1;
  CopyDepth := 0;
  ExpandTokens(T0, T1, Dummy, 0, FileDir(Path));
  { fin du fichier : un jeton de separation }
  CurTok := RTok^[T1];
  CurTok.K := CK_EOF;
  TokAddTo(CTok, CCnt, CCap, CurTok);
  PrgLine(SrcLines[FileNo]);
  LexMainFile := True;
End;
{ ==================================================================== }
{ Partie C2 - Programmes, donnees, fichiers : IDENTIFICATION,          }
{ ENVIRONMENT et DATA DIVISION                                         }
{ ==================================================================== }
{ Chaque article (niveau 01 a 49, 66, 77, 78, 88, nom d'index) est un  }
{ TCItem ; la hierarchie (Parent, FirstChild, NextSib) vient des        }
{ numeros de niveau. Disposition en memoire : chaque article de niveau }
{ 01 ou 77 (et la zone d'enregistrement d'un FD) est range dans une    }
{ zone du programme (WORKING-STORAGE : zones statiques A<k>_<n>, de    }
{ 60000 octets au plus pour la cible DOS ; LOCAL-STORAGE : une zone    }
{ par appel ; LINKAGE : un pointeur par article 01). A l'execution un  }
{ article est designe par trois valeurs : adresse, longueur et          }
{ descripteur (categorie, chiffres, decimales, signe, voir CAT_*).     }
{ ==================================================================== }

Const
  { categories (descripteur, bits 0-4) }
  CAT_X = 0; CAT_A = 1; CAT_9 = 2; CAT_P = 3; CAT_B = 4; CAT_N = 5;
  CAT_F1 = 6; CAT_F2 = 7; CAT_NE = 8; CAT_XE = 9; CAT_IDX = 10;
  CAT_PTR = 11; CAT_FIG = 12; CAT_FIGZ = 13; CAT_ALL = 14; CAT_GRP = 15;
  { drapeaux du descripteur }
  DF_SIGNED = $80000; DF_SEP = $100000; DF_LEAD = $200000; DF_JUST = $400000;
  DF_BWZ = $800000; DF_NOTRUNC = $1000000;

  SEC_WS = 1; SEC_LOCAL = 2; SEC_LINK = 3; SEC_FILE = 4; SEC_HIDDEN = 5;

  ORG_LINE = 0; ORG_SEQ = 1; ORG_REL = 2; ORG_IDX = 3;
  ACC_SEQ = 0; ACC_RANDOM = 1; ACC_DYN = 2;

  MAX_PROGS = 200;
  MAX_AREA_DOS = 60000;

Type
  PCItem = ^TCItem;
  TCItem = Record
    Name : String[40];
    Level, Prog, Parent, FirstChild, LastChild, NextSib : LongInt;
    Sect, FileNo, Root : LongInt;
    Ofs, Size : LongInt;           { Size : un element (sans OCCURS) }
    Occ, OccMin, OccDep, OccDepTok : LongInt;
    KeyTok : Array[1..4] Of LongInt;
    KeyAsc : Array[1..4] Of Boolean;
    KeyN : LongInt;
    IdxFirst, IdxN : LongInt;      { noms d'index (articles) }
    IdxOf : LongInt;               { pour un nom d'index : le tableau }
    Cat, Digits, Scale, Usage : LongInt;
    Signed, SepSign, LeadSign, Just, BWZ, NoTrunc : Boolean;
    PicNo : LongInt;               { image d'edition (CbPic) }
    PicTxt : String[100];
    IntDig, FracDig : LongInt;
    ValTok : LongInt;              { VALUE : premier jeton (-1 sinon) }
    ValAll : Boolean;
    V88First, V88Cnt, V88False : LongInt;
    Redef, RedefTok : LongInt;
    Ren1Tok, Ren2Tok : LongInt;    { 66 RENAMES }
    IsGlobal, IsExternal, IsFiller, IsGroup, IsIndex, Based : Boolean;
    IsConst : Boolean;             { 78 / CONSTANT : ValTok }
    Area : LongInt;                { zone (articles racines) }
    AreaOfs : LongInt;
    LinkNo : LongInt;              { LINKAGE : numero du pointeur }
    Ln, Cl : LongInt;
    Desc : LongInt;
    UsedRef : Boolean;
    HNext : LongInt;
  End;
  TCItemArr = Array[1..$3FFFFF] Of PCItem;
  PCItemArr = ^TCItemArr;

  PCobFile = ^TCobFile;
  TCobFile = Record
    Name : String[40];
    Prog, RtNo : LongInt;
    AssignKind : LongInt;          { 0 litteral, 1 donnee, 2 nom, 3 clavier, 4 ecran, 5 imprimante }
    AssignTok : LongInt;
    AssignName : String[80];
    AssignItem : LongInt;
    Org, Access : LongInt;
    Optional, IsSort, HasFD, IsGlobal : Boolean;
    RecKeyTok, RelKeyTok, StatusTok, VaryTok : LongInt;
    AltTok : Array[1..8] Of LongInt;
    AltDup : Array[1..8] Of Boolean;
    AltN : LongInt;
    RecKey, RelKey, Status, Vary : LongInt;  { articles }
    AltKey : Array[1..8] Of LongInt;
    FirstRec : LongInt;
    MinRec, MaxRec : LongInt;
    RecArea, RecOfs : LongInt;
    Linage : Boolean;
    UsePara : LongInt;             { declarative (USE AFTER ERROR) }
    Ln, Cl : LongInt;
  End;

  PPara = ^TPara;
  TPara = Record
    Name : String[40];
    Prog, Num, Sect, Tok, Last : LongInt;  { Last : derniere paragraphe d'une section }
    IsSect, Decl, Used : Boolean;
    Ln, Cl : LongInt;
  End;

  PProg = ^TProg;
  TProg = Record
    Name : String[63];
    Parent, Depth : LongInt;
    IsInitial, IsCommon, IsRecursive : Boolean;
    DecComma : Boolean;
    CurSign : LongInt;
    ItemFirst, ItemLast : LongInt;
    HiddenRoot : LongInt;
    AreaN : LongInt;
    AreaSize : Array[0..15] Of LongInt;
    LocalSize, LinkN : LongInt;
    UsingN : LongInt;
    UsingItem : Array[1..32] Of LongInt;
    UsingVal : Array[1..32] Of Boolean;
    Returning, ReturningTok : LongInt;
    ParaFirst, ParaLast : LongInt;
    ProcTok, ProcEnd : LongInt;    { jetons de la PROCEDURE DIVISION }
    HasProc : Boolean;
    DeclFirst, DeclLast : LongInt; { paragraphes des DECLARATIVES }
    Ln, Cl : LongInt;
    FileNo : LongInt;              { fichier source }
    ClassN : LongInt;
    ClassName : Array[1..8] Of String[40];
    ClassTok : Array[1..8] Of LongInt;
    SwName : Array[1..8] Of String[40];
    SwN : LongInt;
  End;

Var
  Items : PCItemArr; ItemCnt, ItemCap : LongInt;
  Files : Array[1..256] Of PCobFile; FileCnt : LongInt;
  Paras : Array[1..8000] Of PPara; ParaCnt : LongInt;
  Progs : Array[1..MAX_PROGS] Of PProg; ProgCnt : LongInt;
  V88Lo, V88Hi : PLongArr; V88Cnt, V88Cap1, V88Cap2 : LongInt;
  CurProg : LongInt;
  QP : LongInt;                      { jeton courant de l'analyseur COBOL }
  PicCnt : LongInt;
  PicDefs : TBuf;                    { CbPic(...) ; }

{ ---------------- curseur ---------------- }

Function QK : LongInt;
Begin
  QK := FTok^[QP].K;
End;

Function QKAt(I : LongInt) : LongInt;
Begin
  If I >= FCnt Then QKAt := CK_EOF Else QKAt := FTok^[I].K;
End;

Function QIsAt(I : LongInt; Const W : String) : Boolean;
Begin
  If I >= FCnt Then QIsAt := False
  Else QIsAt := (FTok^[I].K = CK_WORD) And WordIs(FTok^[I].O, FTok^[I].L, W);
End;

Function QIs(Const W : String) : Boolean;
Begin
  QIs := (FTok^[QP].K = CK_WORD) And WordIs(FTok^[QP].O, FTok^[QP].L, W);
End;

Procedure QNext;
Begin
  If (QP < FCnt - 1) And (FTok^[QP].K <> CK_EOF) Then Inc(QP);
End;

Function QAcc(Const W : String) : Boolean;
Begin
  If QIs(W) Then Begin QNext; QAcc := True; End Else QAcc := False;
End;

Function QTextAt(I : LongInt) : String;
Begin
  QTextAt := TokText(FTok^[I]);
End;

Function QText : String;
Begin
  QText := TokText(FTok^[QP]);
End;

Procedure QErrAt(I : LongInt; Const Msg : String);
Begin
  ErrorAt(FTok^[I].Ln, FTok^[I].Cl, Msg);
End;

Procedure QErr(Const Msg : String);
Begin
  QErrAt(QP, Msg);
End;

Procedure QWarnAt(I : LongInt; Const Msg : String);
Begin
  WarnAt(FTok^[I].Ln, FTok^[I].Cl, Msg);
End;

Function QTokDesc(I : LongInt) : String;
Begin
  Case FTok^[I].K Of
    CK_EOF : QTokDesc := 'fin du fichier';
    CK_STR : QTokDesc := 'litt' + #130 + 'ral';
    CK_DOT : QTokDesc := 'point';
  Else
    QTokDesc := '''' + Copy(QTextAt(I), 1, 40) + '''';
  End;
End;

Procedure QExp(Const W : String);
Begin
  If Not QAcc(W) Then QErr(W + ' attendu au lieu de ' + QTokDesc(QP));
End;

Procedure QExpK(K : LongInt; Const What : String);
Begin
  If QK = K Then QNext
  Else QErr(What + ' attendu au lieu de ' + QTokDesc(QP));
End;

Procedure QOpt(Const W : String);
Begin
  If QIs(W) Then QNext;
End;

{ fin de l'entree : jusqu'au point (compris) }
Procedure QSkipDot;
Begin
  While (QK <> CK_DOT) And (QK <> CK_EOF) Do QNext;
  If QK = CK_DOT Then QNext;
End;

Procedure QDot;
Begin
  If QK = CK_DOT Then QNext
  Else
  Begin
    QErr('point attendu au lieu de ' + QTokDesc(QP));
    QSkipDot;
  End;
End;

Function QIsNum : Boolean;
Begin
  QIsNum := QK = CK_NUM;
End;

{ valeur entiere d'un litteral numerique }
Function QIntAt(I : LongInt) : LongInt;
Var S : String; V, K : LongInt;
Begin
  S := QTextAt(I);
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '.' Then Break;
    If (S[K] >= '0') And (S[K] <= '9') Then
      If V < 100000000 Then V := V * 10 + Ord(S[K]) - 48;
  End;
  If (Length(S) > 0) And (S[1] = '-') Then V := -V;
  QIntAt := V;
End;

Function QInt : LongInt;
Begin
  If QK <> CK_NUM Then Begin QErr('nombre entier attendu au lieu de ' + QTokDesc(QP)); QInt := 0; Exit; End;
  QInt := QIntAt(QP);
  If Pos('.', QText) > 0 Then QErr('nombre entier attendu');
  QNext;
End;

{ mot reserve qui commence une instruction (pour separer paragraphes et phrases) }
Function IsVerb(Const W : String) : Boolean;
Begin
  IsVerb := False;
  If W = '' Then Exit;
  If Copy(W, 1, 4) = 'END-' Then Begin IsVerb := True; Exit; End;
  Case W[1] Of
    'A' : IsVerb := (W = 'ACCEPT') Or (W = 'ADD') Or (W = 'ALTER') Or (W = 'ALLOCATE');
    'C' : IsVerb := (W = 'CALL') Or (W = 'CANCEL') Or (W = 'CLOSE') Or (W = 'COMPUTE') Or (W = 'CONTINUE') Or (W = 'COMMIT');
    'D' : IsVerb := (W = 'DELETE') Or (W = 'DISPLAY') Or (W = 'DIVIDE');
    'E' : IsVerb := (W = 'EVALUATE') Or (W = 'EXIT') Or (W = 'ELSE') Or (W = 'END-IF') Or (W = 'ENTRY') Or (W = 'EXEC');
    'F' : IsVerb := (W = 'FREE');
    'G' : IsVerb := (W = 'GO') Or (W = 'GOBACK') Or (W = 'GENERATE');
    'I' : IsVerb := (W = 'IF') Or (W = 'INITIALIZE') Or (W = 'INSPECT') Or (W = 'INITIATE');
    'M' : IsVerb := (W = 'MOVE') Or (W = 'MULTIPLY') Or (W = 'MERGE');
    'N' : IsVerb := (W = 'NEXT');
    'O' : IsVerb := (W = 'OPEN');
    'P' : IsVerb := (W = 'PERFORM');
    'R' : IsVerb := (W = 'READ') Or (W = 'RELEASE') Or (W = 'RETURN') Or (W = 'REWRITE') Or (W = 'RAISE') Or (W = 'RESUME') Or (W = 'ROLLBACK');
    'S' : IsVerb := (W = 'SEARCH') Or (W = 'SET') Or (W = 'SORT') Or (W = 'START') Or (W = 'STOP') Or (W = 'STRING') Or (W = 'SUBTRACT') Or (W = 'SUPPRESS');
    'T' : IsVerb := (W = 'TERMINATE') Or (W = 'TRANSFORM');
    'U' : IsVerb := (W = 'UNSTRING') Or (W = 'UNLOCK') Or (W = 'USE');
    'W' : IsVerb := (W = 'WRITE') Or (W = 'WHEN');
  End;
End;

{ ---------------- tables ---------------- }

Function NewItem : LongInt;
Var P : PCItem;
Begin
  If ItemCnt + 1 >= ItemCap Then Grow(Pointer(Items), ItemCap, ItemCnt + 2, SizeOf(PCItem));
  Inc(ItemCnt);
  New(P);
  FillChar(P^, SizeOf(TCItem), 0);
  P^.ValTok := -1; P^.OccDepTok := -1; P^.RedefTok := -1;
  P^.Ren1Tok := -1; P^.Ren2Tok := -1;
  P^.Prog := CurProg;
  P^.V88False := -1;
  Items^[ItemCnt] := P;
  NewItem := ItemCnt;
End;

Procedure AddV88(Lo, Hi : LongInt);
Begin
  If V88Cnt + 1 >= V88Cap1 Then Grow(Pointer(V88Lo), V88Cap1, V88Cnt + 2, 4);
  If V88Cnt + 1 >= V88Cap2 Then Grow(Pointer(V88Hi), V88Cap2, V88Cnt + 2, 4);
  V88Lo^[V88Cnt] := Lo; V88Hi^[V88Cnt] := Hi;
  Inc(V88Cnt);
End;

Function ItemName(I : LongInt) : String;
Begin
  If Items^[I]^.Name = '' Then ItemName := 'FILLER' Else ItemName := Items^[I]^.Name;
End;

Function IsNumCat(C : LongInt) : Boolean;
Begin
  IsNumCat := C In [CAT_9, CAT_P, CAT_B, CAT_N, CAT_F1, CAT_F2, CAT_IDX];
End;

Function ItemIsNum(I : LongInt) : Boolean;
Begin
  ItemIsNum := (Not Items^[I]^.IsGroup) And IsNumCat(Items^[I]^.Cat);
End;

{ taille totale (avec OCCURS) }
Function ItemTotal(I : LongInt) : LongInt;
Begin
  If Items^[I]^.Occ > 0 Then ItemTotal := Items^[I]^.Size * Items^[I]^.Occ
  Else ItemTotal := Items^[I]^.Size;
End;

{ ---------------- PICTURE ---------------- }

{ analyse d'une chaine PICTURE ; It recoit categorie, chiffres, decimales, taille }
Procedure AnalyzePic(It : LongInt; Const Pic0 : String; TokI : LongInt);
Var
  Pic, Ex : String;
  I, N, K, C : LongInt;
  Sym : Char;
  N9, NX, NA, NS, NV, NP, NEdit, NIns, NTot, After, PBefore, PAfter : LongInt;
  Floating : Char;
  NPlus, NMinus, NCur, DigitPos, Seen9 : LongInt;
  DecSeen, TooLong, DC : Boolean;
  P : PCItem;
  CurC : Char;
Begin
  P := Items^[It];
  Pic := UpStr(Pic0);
  DC := Progs[CurProg]^.DecComma;
  CurC := Chr(Progs[CurProg]^.CurSign);
  Ex := ''; TooLong := False;
  N9 := 0; NX := 0; NA := 0; NS := 0; NV := 0; NP := 0; NEdit := 0; NIns := 0; NTot := 0;
  After := 0; PBefore := 0; PAfter := 0; Seen9 := 0;
  NPlus := 0; NMinus := 0; NCur := 0;
  I := 1;
  While I <= Length(Pic) Do
  Begin
    Sym := Pic[I];
    Inc(I);
    { CR et DB }
    If ((Sym = 'C') And (I <= Length(Pic)) And (Pic[I] = 'R')) Or ((Sym = 'D') And (I <= Length(Pic)) And (Pic[I] = 'B')) Then
    Begin
      If Sym = 'C' Then Ex := Ex + 'cr' Else Ex := Ex + 'db';
      Inc(I);
      Inc(NEdit); Inc(NTot, 2);
      Continue;
    End;
    N := 1;
    If (I <= Length(Pic)) And (Pic[I] = '(') Then
    Begin
      Inc(I); N := 0;
      While (I <= Length(Pic)) And (Pic[I] >= '0') And (Pic[I] <= '9') Do
      Begin
        If N < 1000000 Then N := N * 10 + Ord(Pic[I]) - 48;
        Inc(I);
      End;
      If (I <= Length(Pic)) And (Pic[I] = ')') Then Inc(I)
      Else QErrAt(TokI, 'PICTURE incorrecte : '')'' attendu');
      If N <= 0 Then Begin QErrAt(TokI, 'PICTURE incorrecte : r' + #130 + 'p' + #130 + 'tition nulle'); N := 1; End;
    End;
    { signe monetaire personnalise }
    If (Sym = CurC) And (CurC <> '$') Then Sym := '$';
    { virgule decimale : on garde '.' pour le point decimal et ',' pour l'insertion }
    If DC Then
    Begin
      If Sym = '.' Then Sym := ','
      Else If Sym = ',' Then Sym := '.';
    End;
    Case Sym Of
      '9' : Begin Inc(N9, N); If NV > 0 Then Inc(After, N); Seen9 := 1; End;
      'X' : Inc(NX, N);
      'A' : Inc(NA, N);
      'S' : Inc(NS, N);
      'V' : Inc(NV, N);
      'P' : Begin Inc(NP, N); If Seen9 = 0 Then Inc(PBefore, N) Else Inc(PAfter, N); End;
      'Z', '*' : Begin Inc(NEdit, N); End;
      '+' : Begin Inc(NPlus, N); Inc(NEdit, N); End;
      '-' : Begin Inc(NMinus, N); Inc(NEdit, N); End;
      '$' : Begin Inc(NCur, N); Inc(NEdit, N); End;
      '.' : Inc(NEdit, N);
      ',', 'B', '0', '/' : Inc(NIns, N);
      'E' : Inc(NEdit, N);
    Else
      QErrAt(TokI, 'symbole inconnu dans PICTURE : ' + Sym);
    End;
    If Sym In ['9', 'X', 'A', 'Z', '*', '+', '-', '$', '.', ',', 'B', '0', '/'] Then Inc(NTot, N);
    If Sym In ['S', 'V', 'P'] Then
    Begin
      If Length(Ex) + N <= 100 Then For K := 1 To N Do Ex := Ex + Sym;
    End
    Else If Length(Ex) + N <= 100 Then
      For K := 1 To N Do Ex := Ex + Sym
    Else TooLong := True;
  End;
  P^.Digits := 0; P^.Scale := 0; P^.Signed := NS > 0;
  { categorie }
  If (NEdit = 0) And (NIns = 0) And (NX = 0) And (NA = 0) Then
  Begin
    P^.Cat := CAT_9;
    P^.Digits := N9;
    P^.Scale := After;
    If PBefore > 0 Then P^.Scale := N9 + PBefore    { PPP999 : 0.000999 }
    Else If PAfter > 0 Then P^.Scale := -PAfter;     { 999PP : 99900 }
    If N9 = 0 Then QErrAt(TokI, 'PICTURE num' + #130 + 'rique sans chiffre');
    If N9 > 36 Then QErrAt(TokI, 'trop de chiffres (36 au plus)');
    P^.Size := N9;
  End
  Else If (NEdit = 0) And (NS = 0) And (NV = 0) And (NP = 0) And ((NX > 0) Or (NA > 0)) Then
  Begin
    If NIns > 0 Then
    Begin
      P^.Cat := CAT_XE;
      P^.Size := NTot;
      If TooLong Then QErrAt(TokI, 'PICTURE d''' + #130 + 'dition trop longue (100 au plus)');
      P^.PicTxt := Ex;
    End
    Else
    Begin
      If (NX = 0) And (N9 = 0) Then P^.Cat := CAT_A Else P^.Cat := CAT_X;
      P^.Size := NX + NA + N9;
    End;
  End
  Else
  Begin
    { numerique edite }
    If (NX > 0) Or (NA > 0) Then QErrAt(TokI, 'PICTURE incorrecte : X ou A dans une image num' + #130 + 'rique');
    P^.Cat := CAT_NE;
    P^.Size := NTot;
    If TooLong Then QErrAt(TokI, 'PICTURE d''' + #130 + 'dition trop longue (100 au plus)');
    { positions de chiffres }
    Floating := ' ';
    If NPlus > 1 Then Floating := '+' Else If NMinus > 1 Then Floating := '-' Else If NCur > 1 Then Floating := '$';
    DecSeen := False; P^.IntDig := 0; P^.FracDig := 0;
    K := 0;
    For I := 1 To Length(Ex) Do
    Begin
      C := Ord(Ex[I]);
      If (Ex[I] = '.') Or (Ex[I] = 'V') Then DecSeen := True;
      DigitPos := 0;
      If Ex[I] In ['9', 'Z', '*'] Then DigitPos := 1
      Else If (Ex[I] = Floating) Then
      Begin
        Inc(K);
        If K > 1 Then DigitPos := 1;
      End;
      If DigitPos = 1 Then
      Begin
        If DecSeen Then Inc(P^.FracDig) Else Inc(P^.IntDig);
      End;
    End;
    { P apres les chiffres }
    P^.Digits := P^.IntDig + P^.FracDig;
    P^.Scale := P^.FracDig;
    P^.PicTxt := Ex;
    If P^.Digits > 36 Then QErrAt(TokI, 'trop de chiffres (36 au plus)');
  End;
End;

{ ---------------- noms ---------------- }

Function NameOK(Const W : String) : Boolean;
Begin
  NameOK := (W <> '') And Not IsVerb(W) And (W <> 'FILLER');
End;

{ ---------------- portee ---------------- }

{ l'article I est-il visible depuis le programme Pg ? }
Function ItemVisible(I, Pg : LongInt) : Boolean;
Var R : LongInt;
Begin
  ItemVisible := True;
  If Items^[I]^.Prog = Pg Then Exit;
  R := I;
  While Items^[R]^.Parent <> 0 Do R := Items^[R]^.Parent;
  If Items^[R]^.IsGlobal Then
  Begin
    { programme contenant ? }
    R := Progs[Pg]^.Parent;
    While R <> 0 Do
    Begin
      If R = Items^[I]^.Prog Then Exit;
      R := Progs[R]^.Parent;
    End;
  End;
  ItemVisible := False;
End;

Function FileVisible(F, Pg : LongInt) : Boolean;
Var R : LongInt;
Begin
  FileVisible := True;
  If Files[F]^.Prog = Pg Then Exit;
  If Files[F]^.IsGlobal Then
  Begin
    R := Progs[Pg]^.Parent;
    While R <> 0 Do
    Begin
      If R = Files[F]^.Prog Then Exit;
      R := Progs[R]^.Parent;
    End;
  End;
  FileVisible := False;
End;

Function FindFile(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  FindFile := 0;
  For I := FileCnt DownTo 1 Do
    If (Files[I]^.Name = Nm) And FileVisible(I, CurProg) Then Begin FindFile := I; Exit; End;
End;

{ ---------------- IDENTIFICATION DIVISION ---------------- }

Function NewProg(Parent : LongInt) : LongInt;
Var P : PProg;
Begin
  If ProgCnt >= MAX_PROGS Then Fatal('trop de programmes');
  Inc(ProgCnt);
  New(P);
  FillChar(P^, SizeOf(TProg), 0);
  P^.Parent := Parent;
  If Parent > 0 Then
  Begin
    P^.Depth := Progs[Parent]^.Depth + 1;
    P^.DecComma := Progs[Parent]^.DecComma;
    P^.CurSign := Progs[Parent]^.CurSign;
  End
  Else P^.CurSign := Ord('$');
  P^.Returning := 0; P^.ReturningTok := -1;
  P^.Ln := FTok^[QP].Ln; P^.Cl := FTok^[QP].Cl;
  P^.FileNo := (FTok^[QP].Cl Shr 16) And $FF;
  Progs[ProgCnt] := P;
  NewProg := ProgCnt;
End;

Function IsProgStart(I : LongInt) : Boolean;
Begin
  IsProgStart := ((QIsAt(I, 'IDENTIFICATION') Or QIsAt(I, 'ID')) And QIsAt(I + 1, 'DIVISION')) Or
    (QIsAt(I, 'PROGRAM-ID') And (QKAt(I + 1) = CK_DOT));
End;

Procedure ParseIdent(Pg : LongInt);
Var P : PProg;
Begin
  P := Progs[Pg];
  If QIs('IDENTIFICATION') Or QIs('ID') Then
  Begin
    QNext;
    QExp('DIVISION');
    QDot;
  End;
  If QIs('FUNCTION-ID') Or QIs('CLASS-ID') Or QIs('METHOD-ID') Then
  Begin
    QErr(QText + ' n''est pas pris en charge (seulement PROGRAM-ID)');
    QNext;
  End
  Else QExp('PROGRAM-ID');
  If QK = CK_DOT Then QNext;
  If QK In [CK_WORD, CK_STR] Then
  Begin
    P^.Name := Copy(UpStr(QText), 1, 63);
    QNext;
  End
  Else QErr('nom du programme attendu');
  QOpt('AS');
  If QK = CK_STR Then QNext;
  QOpt('IS');
  While QK = CK_WORD Do
  Begin
    If QAcc('INITIAL') Then P^.IsInitial := True
    Else If QAcc('COMMON') Then P^.IsCommon := True
    Else If QAcc('RECURSIVE') Then P^.IsRecursive := True
    Else If QAcc('PROGRAM') Then
    Else Break;
  End;
  QDot;
  { paragraphes commentaires : deja retires par le lexeur, sauf s'ils sont sur une ligne }
  While QIs('AUTHOR') Or QIs('INSTALLATION') Or QIs('DATE-WRITTEN') Or QIs('DATE-COMPILED') Or QIs('SECURITY') Or QIs('REMARKS') Do
  Begin
    QNext;
    If QK = CK_DOT Then QNext;
  End;
End;

{ ---------------- ENVIRONMENT DIVISION ---------------- }

Function IsEnvStop : Boolean;
Begin
  IsEnvStop := (QK = CK_EOF) Or
    ((QK = CK_WORD) And (QIsAt(QP + 1, 'SECTION') Or QIsAt(QP + 1, 'DIVISION'))) Or
    QIs('SELECT') Or IsProgStart(QP) Or (QIs('END') And QIsAt(QP + 1, 'PROGRAM')) Or
    QIs('SOURCE-COMPUTER') Or QIs('OBJECT-COMPUTER') Or QIs('SPECIAL-NAMES') Or
    QIs('FILE-CONTROL') Or QIs('I-O-CONTROL') Or QIs('REPOSITORY');
End;

Procedure ParseSpecialNames(Pg : LongInt);
Var P : PProg; S : String; Nm : String;
Begin
  P := Progs[Pg];
  QExp('SPECIAL-NAMES');
  If QK = CK_DOT Then QNext;
  While Not IsEnvStop Do
  Begin
    If QIs('DECIMAL-POINT') Then
    Begin
      QNext; QOpt('IS');
      QExp('COMMA');
      P^.DecComma := True;
    End
    Else If QIs('CURRENCY') Then
    Begin
      QNext; QOpt('SIGN'); QOpt('IS');
      If QK = CK_STR Then
      Begin
        S := QText;
        If Length(S) = 1 Then P^.CurSign := Ord(S[1])
        Else QWarnAt(QP, 'seul un signe mon' + #130 + 'taire d''un caract' + #138 + 're est pris en charge');
        QNext;
      End
      Else QErr('litt' + #130 + 'ral attendu apr' + #138 + 's CURRENCY SIGN');
      If QAcc('WITH') Or QIs('PICTURE') Then
      Begin
        QOpt('PICTURE'); QOpt('SYMBOL');
        If QK = CK_STR Then QNext;
      End;
    End
    Else If QIs('CLASS') Then
    Begin
      QNext;
      If QK = CK_WORD Then
      Begin
        Nm := QText; QNext;
        If P^.ClassN < 8 Then
        Begin
          Inc(P^.ClassN);
          P^.ClassName[P^.ClassN] := Nm;
          QOpt('IS');
          P^.ClassTok[P^.ClassN] := QP;
        End;
        { valeurs : litteraux [THRU litteral] }
        While (QK = CK_STR) Or (QK = CK_NUM) Or QIs('THRU') Or QIs('THROUGH') Or QIs('ALSO') Do QNext;
      End;
    End
    Else If QIs('SYMBOLIC') Or QIs('ALPHABET') Then
    Begin
      QWarnAt(QP, QText + ' ignor' + #130);
      QNext;
      While Not IsEnvStop And (QK <> CK_DOT) And Not (QIs('DECIMAL-POINT') Or QIs('CURRENCY') Or QIs('CLASS') Or QIs('CONSOLE') Or QIs('CRT')) Do QNext;
    End
    Else If QK = CK_DOT Then QNext
    Else
    Begin
      { nom-de-fonction IS mnemonique ; SWITCH ... ON STATUS IS ... }
      QNext;
      While Not IsEnvStop And (QK <> CK_DOT) And Not (QIs('DECIMAL-POINT') Or QIs('CURRENCY') Or QIs('CLASS') Or QIs('SYMBOLIC') Or QIs('ALPHABET')) Do
      Begin
        If QIs('IS') And (QKAt(QP + 1) = CK_WORD) Then
        Begin
          QNext;
          If P^.SwN < 8 Then Begin Inc(P^.SwN); P^.SwName[P^.SwN] := QText; End;
        End;
        QNext;
        If (QK = CK_WORD) And (QIsAt(QP + 1, 'IS') And Not QIs('ON') And Not QIs('OFF')) Then Break;
      End;
    End;
  End;
End;

Procedure ParseSelect(Pg : LongInt);
Var F : PCobFile; I, N : LongInt; Nm : String;
Begin
  QExp('SELECT');
  New(F);
  FillChar(F^, SizeOf(TCobFile), 0);
  F^.Prog := Pg;
  F^.RecKeyTok := -1; F^.RelKeyTok := -1; F^.StatusTok := -1; F^.VaryTok := -1; F^.AssignTok := -1;
  F^.Org := ORG_SEQ; F^.Access := ACC_SEQ;
  F^.Ln := FTok^[QP].Ln; F^.Cl := FTok^[QP].Cl;
  If QAcc('OPTIONAL') Then F^.Optional := True;
  If QK = CK_WORD Then
  Begin
    F^.Name := QText;
    QNext;
  End
  Else QErr('nom de fichier attendu apr' + #138 + 's SELECT');
  For I := 1 To FileCnt Do
    If (Files[I]^.Prog = Pg) And (Files[I]^.Name = F^.Name) Then QErrAt(QP - 1, 'fichier d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' : ' + F^.Name);
  If FileCnt >= 256 Then Fatal('trop de fichiers');
  Inc(FileCnt);
  Files[FileCnt] := F;
  F^.RtNo := FileCnt;
  While (QK <> CK_DOT) And (QK <> CK_EOF) Do
  Begin
    If QAcc('ASSIGN') Then
    Begin
      QOpt('TO'); QOpt('USING');
      F^.AssignKind := 2;
      F^.AssignName := F^.Name;
      While QIs('EXTERNAL') Or QIs('DYNAMIC') Or QIs('DISK') Or QIs('DISC') Or QIs('PRINTER') Or QIs('KEYBOARD') Or QIs('DISPLAY') Or QIs('RANDOM') Do
      Begin
        If QIs('PRINTER') Then Begin F^.AssignKind := 5; F^.AssignName := 'PRN'; End
        Else If QIs('KEYBOARD') Then F^.AssignKind := 3
        Else If QIs('DISPLAY') Then F^.AssignKind := 4;
        QNext;
      End;
      If QK = CK_STR Then
      Begin
        F^.AssignKind := 0; F^.AssignTok := QP; F^.AssignName := QText; QNext;
      End
      Else If (QK = CK_WORD) And Not (QIs('ORGANIZATION') Or QIs('ACCESS') Or QIs('RECORD') Or QIs('FILE') Or QIs('STATUS') Or QIs('LINE') Or QIs('RELATIVE') Or QIs('INDEXED') Or QIs('SEQUENTIAL') Or QIs('ALTERNATE') Or QIs('LOCK') Or QIs('RESERVE') Or QIs('SHARING') Or QIs('PADDING') Or QIs('ORGANISATION')) Then
      Begin
        If F^.AssignKind In [3, 4, 5] Then
        Else
        Begin
          F^.AssignKind := 1; F^.AssignTok := QP; F^.AssignName := QText;
        End;
        QNext;
      End;
    End
    Else If QIs('ORGANIZATION') Or QIs('ORGANISATION') Or QIs('LINE') Or QIs('RECORD') And (QIsAt(QP + 1, 'SEQUENTIAL')) Or QIs('SEQUENTIAL') Or QIs('RELATIVE') And Not QIsAt(QP + 1, 'KEY') Or QIs('INDEXED') Then
    Begin
      QAcc('ORGANIZATION'); QAcc('ORGANISATION'); QOpt('IS');
      If QAcc('LINE') Then Begin QExp('SEQUENTIAL'); F^.Org := ORG_LINE; End
      Else If QAcc('RECORD') Then Begin QExp('SEQUENTIAL'); F^.Org := ORG_SEQ; End
      Else If QAcc('SEQUENTIAL') Then F^.Org := ORG_SEQ
      Else If QAcc('RELATIVE') Then F^.Org := ORG_REL
      Else If QAcc('INDEXED') Then F^.Org := ORG_IDX
      Else QErr('organisation attendue (LINE SEQUENTIAL, SEQUENTIAL, RELATIVE, INDEXED)');
    End
    Else If QAcc('ACCESS') Then
    Begin
      QOpt('MODE'); QOpt('IS');
      If QAcc('SEQUENTIAL') Then F^.Access := ACC_SEQ
      Else If QAcc('RANDOM') Then F^.Access := ACC_RANDOM
      Else If QAcc('DYNAMIC') Then F^.Access := ACC_DYN
      Else QErr('SEQUENTIAL, RANDOM ou DYNAMIC attendu');
    End
    Else If QIs('RECORD') Or QIs('ALTERNATE') Then
    Begin
      If QAcc('ALTERNATE') Then
      Begin
        QOpt('RECORD'); QOpt('KEY'); QOpt('IS');
        If F^.AltN < 8 Then
        Begin
          Inc(F^.AltN);
          F^.AltTok[F^.AltN] := QP;
        End
        Else QErr('trop de cl' + #130 + 's secondaires (8 au plus)');
        QNext;
        While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
        If QAcc('WITH') Or QIs('DUPLICATES') Then
        Begin
          QExp('DUPLICATES');
          F^.AltDup[F^.AltN] := True;
        End;
      End
      Else
      Begin
        QNext; QOpt('KEY'); QOpt('IS');
        F^.RecKeyTok := QP;
        QNext;
        While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
        If QIs('WITH') Or QIs('DUPLICATES') Then
        Begin
          QOpt('WITH'); QExp('DUPLICATES');
          QErrAt(QP - 1, 'cl' + #130 + ' principale avec doublons non permise');
        End;
      End;
    End
    Else If QIs('RELATIVE') Then
    Begin
      QNext; QOpt('KEY'); QOpt('IS');
      F^.RelKeyTok := QP;
      QNext;
    End
    Else If QIs('FILE') Or QIs('STATUS') Then
    Begin
      QOpt('FILE'); QExp('STATUS'); QOpt('IS');
      F^.StatusTok := QP;
      QNext;
      While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
      If QK = CK_WORD Then
        If Not (QIs('ORGANIZATION') Or QIs('ACCESS') Or QIs('RECORD') Or QIs('LOCK') Or QIs('RESERVE') Or QIs('ALTERNATE') Or QIs('RELATIVE') Or QIs('ASSIGN')) Then QNext;
    End
    Else If QAcc('RESERVE') Then
    Begin
      If QK = CK_NUM Then QNext;
      QOpt('AREA'); QOpt('AREAS');
    End
    Else If QIs('LOCK') Or QIs('SHARING') Or QIs('PADDING') Or QIs('COLLATING') Or QIs('WITH') Or QIs('RECORDING') Then
    Begin
      QNext;
      While (QK <> CK_DOT) And Not (QIs('ORGANIZATION') Or QIs('ACCESS') Or QIs('RECORD') Or QIs('FILE') Or QIs('STATUS') Or QIs('ALTERNATE') Or QIs('RELATIVE') Or QIs('ASSIGN')) Do QNext;
    End
    Else
    Begin
      QErr('clause inattendue dans SELECT : ' + QTokDesc(QP));
      QNext;
    End;
  End;
  QDot;
  If (F^.Org = ORG_IDX) And (F^.RecKeyTok < 0) Then
    ErrorAt(F^.Ln, F^.Cl, 'fichier INDEXED sans RECORD KEY : ' + F^.Name);
End;

Procedure ParseEnvironment(Pg : LongInt);
Begin
  If QIs('ENVIRONMENT') Then
  Begin
    QNext; QExp('DIVISION'); QDot;
  End;
  While Not ((QK = CK_EOF) Or ((QIs('DATA') Or QIs('PROCEDURE')) And QIsAt(QP + 1, 'DIVISION')) Or IsProgStart(QP) Or (QIs('END') And QIsAt(QP + 1, 'PROGRAM')) Or
    QIs('WORKING-STORAGE') Or QIs('FILE') And QIsAt(QP + 1, 'SECTION') Or QIs('LINKAGE') Or QIs('LOCAL-STORAGE')) Do
  Begin
    If QIs('CONFIGURATION') Or QIs('INPUT-OUTPUT') Then
    Begin
      QNext; QExp('SECTION'); QDot;
    End
    Else If QIs('SOURCE-COMPUTER') Or QIs('OBJECT-COMPUTER') Or QIs('REPOSITORY') Then
    Begin
      QNext;
      If QK = CK_DOT Then QNext;
      While Not IsEnvStop Do QNext;
    End
    Else If QIs('SPECIAL-NAMES') Then ParseSpecialNames(Pg)
    Else If QIs('FILE-CONTROL') Then
    Begin
      QNext;
      If QK = CK_DOT Then QNext;
      While QIs('SELECT') Do ParseSelect(Pg);
    End
    Else If QIs('I-O-CONTROL') Then
    Begin
      QNext;
      If QK = CK_DOT Then QNext;
      While Not IsEnvStop Do QNext;
    End
    Else If QIs('SELECT') Then ParseSelect(Pg)
    Else
    Begin
      QErr('paragraphe inattendu dans l''ENVIRONMENT DIVISION : ' + QTokDesc(QP));
      QNext;
      While Not IsEnvStop Do QNext;
    End;
  End;
End;

{ ---------------- DATA DIVISION ---------------- }

Const
  US_DISPLAY = 0; US_COMP = 1; US_COMP3 = 2; US_COMP5 = 3; US_COMP1 = 4; US_COMP2 = 5;
  US_INDEX = 6; US_POINTER = 7; US_BCHAR = 8; US_BSHORT = 9; US_BLONG = 10; US_BDOUBLE = 11;
  US_NATIONAL = 12; US_PROCPTR = 13;

Var
  LvStack : Array[0..60] Of LongInt;
  LvTop : LongInt;
  LastData : LongInt;   { dernier article (pour les 88) }
  LastRoot : LongInt;
  CurSect : LongInt;
  CurFD : LongInt;

Function DataStop : Boolean;
Begin
  DataStop := (QK = CK_EOF) Or
    ((QK = CK_WORD) And (QIsAt(QP + 1, 'SECTION') Or QIsAt(QP + 1, 'DIVISION'))) Or
    QIs('FD') Or QIs('SD') Or QIs('RD') Or IsProgStart(QP) Or (QIs('END') And QIsAt(QP + 1, 'PROGRAM'));
End;

Function ParseUsage(Var Us : LongInt) : Boolean;
Begin
  ParseUsage := True;
  If QAcc('DISPLAY') Then Us := US_DISPLAY
  Else If QIs('COMP') Or QIs('COMPUTATIONAL') Or QIs('BINARY') Or QIs('COMP-4') Or QIs('COMPUTATIONAL-4') Then Begin QNext; Us := US_COMP; End
  Else If QIs('COMP-3') Or QIs('COMPUTATIONAL-3') Or QIs('PACKED-DECIMAL') Then Begin QNext; Us := US_COMP3; End
  Else If QIs('COMP-5') Or QIs('COMPUTATIONAL-5') Or QIs('COMP-X') Or QIs('COMPUTATIONAL-X') Then Begin QNext; Us := US_COMP5; End
  Else If QIs('COMP-1') Or QIs('COMPUTATIONAL-1') Or QIs('FLOAT-SHORT') Then Begin QNext; Us := US_COMP1; End
  Else If QIs('COMP-2') Or QIs('COMPUTATIONAL-2') Or QIs('FLOAT-LONG') Then Begin QNext; Us := US_COMP2; End
  Else If QAcc('INDEX') Then Us := US_INDEX
  Else If QAcc('POINTER') Then Us := US_POINTER
  Else If QAcc('PROCEDURE-POINTER') Or QAcc('PROGRAM-POINTER') Then Us := US_POINTER
  Else If QAcc('BINARY-CHAR') Then Us := US_BCHAR
  Else If QAcc('BINARY-SHORT') Then Us := US_BSHORT
  Else If QAcc('BINARY-LONG') Then Us := US_BLONG
  Else If QAcc('BINARY-DOUBLE') Then Us := US_BDOUBLE
  Else If QAcc('NATIONAL') Then Us := US_NATIONAL
  Else ParseUsage := False;
  If Us In [US_BCHAR, US_BSHORT, US_BLONG, US_BDOUBLE] Then
  Begin
    If QAcc('UNSIGNED') Then Us := Us + 100
    Else QOpt('SIGNED');
  End;
End;

{ termine un article elementaire : taille et descripteur selon USAGE }
Procedure FinishElem(It : LongInt; HasPic : Boolean; Us : LongInt);
Var P : PCItem; D : LongInt; Uns : Boolean;
Begin
  P := Items^[It];
  Uns := Us >= 100;
  If Uns Then Us := Us - 100;
  P^.Usage := Us;
  Case Us Of
    US_INDEX :
      Begin
        P^.Cat := CAT_IDX; P^.Size := 4; P^.Digits := 9; P^.Signed := True; P^.Scale := 0;
      End;
    US_POINTER :
      Begin
        P^.Cat := CAT_PTR; P^.Size := 4; P^.Digits := 10;
      End;
    US_COMP1 : Begin P^.Cat := CAT_F1; P^.Size := 4; P^.Signed := True; If Not HasPic Then P^.Digits := 9; End;
    US_COMP2 : Begin P^.Cat := CAT_F2; P^.Size := 8; P^.Signed := True; If Not HasPic Then P^.Digits := 17; End;
    US_BCHAR, US_BSHORT, US_BLONG, US_BDOUBLE :
      Begin
        P^.Cat := CAT_N; P^.Scale := 0; P^.Signed := Not Uns; P^.NoTrunc := True;
        Case Us Of
          US_BCHAR : Begin P^.Size := 1; P^.Digits := 3; End;
          US_BSHORT : Begin P^.Size := 2; P^.Digits := 5; End;
          US_BLONG : Begin P^.Size := 4; P^.Digits := 10; End;
        Else
          Begin P^.Size := 8; P^.Digits := 19; End;
        End;
      End;
  Else
    If Not HasPic Then
    Begin
      ErrorAt(P^.Ln, P^.Cl, 'article ' + #130 + 'l' + #130 + 'mentaire sans PICTURE : ' + ItemName(It));
      P^.Cat := CAT_X; P^.Size := 1;
    End
    Else If (Us In [US_COMP, US_COMP3, US_COMP5]) Then
    Begin
      If P^.Cat <> CAT_9 Then ErrorAt(P^.Ln, P^.Cl, 'USAGE num' + #130 + 'rique pour une PICTURE non num' + #130 + 'rique : ' + ItemName(It))
      Else If Us = US_COMP3 Then
      Begin
        P^.Cat := CAT_P;
        P^.Size := P^.Digits Div 2 + 1;
      End
      Else
      Begin
        If Us = US_COMP5 Then Begin P^.Cat := CAT_N; P^.NoTrunc := True; End Else P^.Cat := CAT_B;
        If P^.Digits > 18 Then ErrorAt(P^.Ln, P^.Cl, 'binaire de plus de 18 chiffres : ' + ItemName(It));
        If P^.Digits <= 4 Then P^.Size := 2
        Else If P^.Digits <= 9 Then P^.Size := 4
        Else P^.Size := 8;
      End;
    End
    Else If (P^.Cat = CAT_9) And P^.SepSign Then P^.Size := P^.Digits + 1
    Else If P^.Cat = CAT_9 Then P^.Size := P^.Digits;
  End;
  If P^.SepSign And (P^.Cat <> CAT_9) Then P^.SepSign := False;
  If P^.SepSign And Not P^.Signed Then P^.SepSign := False;
  If (P^.Cat = CAT_9) And P^.SepSign Then P^.Size := P^.Digits + 1;
End;

Function MakeDesc(It : LongInt) : LongInt;
Var P : PCItem; D : LongInt;
Begin
  P := Items^[It];
  If P^.IsGroup Then Begin MakeDesc := CAT_X; Exit; End;
  D := P^.Cat;
  If P^.Cat In [CAT_NE, CAT_XE] Then D := D Or (P^.PicNo Shl 5)
  Else D := D Or ((P^.Digits And 63) Shl 5) Or (((P^.Scale + 128) And 255) Shl 11);
  If P^.Signed Then D := D Or DF_SIGNED;
  If P^.SepSign Then D := D Or DF_SEP;
  If P^.LeadSign Then D := D Or DF_LEAD;
  If P^.Just Then D := D Or DF_JUST;
  If P^.BWZ Then D := D Or DF_BWZ;
  If P^.NoTrunc Then D := D Or DF_NOTRUNC;
  MakeDesc := D;
End;

{ une entree de description de donnee }
Type TGrpUs = Array[0..60] Of LongInt;

Procedure DataEntry(Sect : LongInt; Var GrpUsage : TGrpUs);
Var
  Lv, It, I, Us, PicTok, Par, K : LongInt;
  P : PCItem;
  HasPic, HasUs : Boolean;
  Nm, PicS : String;
  InhSign, InhSep, InhLead : Boolean;
Begin
  Lv := QIntAt(QP);
  If (QK <> CK_NUM) Or (Lv < 1) Or ((Lv > 49) And (Lv <> 66) And (Lv <> 77) And (Lv <> 78) And (Lv <> 88)) Then
  Begin
    QErr('num' + #130 + 'ro de niveau attendu au lieu de ' + QTokDesc(QP));
    QSkipDot;
    Exit;
  End;
  QNext;
  It := NewItem;
  P := Items^[It];
  P^.Level := Lv;
  P^.Sect := Sect;
  P^.Ln := FTok^[QP - 1].Ln; P^.Cl := FTok^[QP - 1].Cl;
  P^.FileNo := CurFD;
  { nom }
  If QAcc('FILLER') Then P^.IsFiller := True
  Else If (QK = CK_WORD) And Not (QIs('PIC') Or QIs('PICTURE') Or QIs('USAGE') Or QIs('VALUE') Or QIs('VALUES') Or QIs('OCCURS') Or QIs('REDEFINES') Or QIs('COMP') Or QIs('COMP-3') Or QIs('BINARY') Or QIs('DISPLAY') Or QIs('INDEX') Or QIs('POINTER')) Then
  Begin
    P^.Name := Copy(QText, 1, 40);
    QNext;
  End
  Else P^.IsFiller := True;
  { niveau 88 }
  If Lv = 88 Then
  Begin
    If LastData = 0 Then QErrAt(QP - 1, 'niveau 88 sans article');
    P^.Parent := LastData;
    P^.Root := 0;
    If Not (QIs('VALUE') Or QIs('VALUES')) Then QErr('VALUE attendu pour un niveau 88');
    QNext; QOpt('IS'); QOpt('ARE');
    P^.V88First := V88Cnt;
    While (QK In [CK_STR, CK_NUM]) Or QIs('ZERO') Or QIs('ZEROS') Or QIs('ZEROES') Or QIs('SPACE') Or QIs('SPACES') Or
      QIs('HIGH-VALUE') Or QIs('HIGH-VALUES') Or QIs('LOW-VALUE') Or QIs('LOW-VALUES') Or QIs('QUOTE') Or QIs('QUOTES') Or QIs('ALL') Or QIs('NULL') Or QIs('NULLS') Do
    Begin
      If QIs('ALL') Then QNext;
      K := QP; QNext;
      If QIs('THRU') Or QIs('THROUGH') Then
      Begin
        QNext;
        AddV88(K, QP);
        QNext;
      End
      Else AddV88(K, -1);
    End;
    P^.V88Cnt := V88Cnt - P^.V88First;
    If P^.V88Cnt = 0 Then QErr('valeur attendue pour le niveau 88');
    If QIs('WHEN') Then
    Begin
      QNext; QOpt('SET'); QOpt('TO'); QExp('FALSE'); QOpt('IS');
      P^.V88False := QP; QNext;
    End;
    QDot;
    Exit;
  End;
  { niveau 66 }
  If Lv = 66 Then
  Begin
    QExp('RENAMES');
    P^.Ren1Tok := QP; QNext;
    While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
    If QAcc('THRU') Or QAcc('THROUGH') Then
    Begin
      P^.Ren2Tok := QP; QNext;
      While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
    End;
    P^.Root := LastRoot;
    P^.Parent := 0;
    QDot;
    Exit;
  End;
  { hierarchie }
  If (Lv = 1) Or (Lv = 77) Or (Lv = 78) Then
  Begin
    LvTop := 0;
    LvStack[0] := It;
    P^.Root := It;
    P^.Parent := 0;
    LastRoot := It;
    GrpUsage[0] := -1;
  End
  Else
  Begin
    If LastRoot = 0 Then QErrAt(QP - 1, 'niveau ' + IStr(Lv) + ' sans article de niveau 01');
    While (LvTop >= 0) And (Items^[LvStack[LvTop]]^.Level >= Lv) Do Dec(LvTop);
    If LvTop < 0 Then
    Begin
      QErrAt(QP - 1, 'num' + #130 + 'ro de niveau incoh' + #130 + 'rent');
      LvTop := 0;
    End;
    Par := LvStack[LvTop];
    If (Items^[Par]^.Level = 77) Or (Items^[Par]^.Level = 78) Then QErrAt(QP - 1, 'un niveau 77 n''a pas de subordonn' + #130 + 's');
    P^.Parent := Par;
    P^.Root := Items^[Par]^.Root;
    If Items^[Par]^.FirstChild = 0 Then Items^[Par]^.FirstChild := It
    Else Items^[Items^[Par]^.LastChild]^.NextSib := It;
    Items^[Par]^.LastChild := It;
    If LvTop < 59 Then Inc(LvTop);
    LvStack[LvTop] := It;
    GrpUsage[LvTop] := GrpUsage[LvTop - 1];
  End;
  If (Lv = 1) Or (Lv = 77) Or (Lv = 78) Then GrpUsage[0] := -1;
  LastData := It;
  { clauses }
  HasPic := False; HasUs := False; Us := US_DISPLAY;
  If (LvTop > 0) And (GrpUsage[LvTop - 1] >= 0) Then Us := GrpUsage[LvTop - 1];
  { signe herite du groupe }
  If P^.Parent <> 0 Then
  Begin
    P^.SepSign := Items^[P^.Parent]^.SepSign;
    P^.LeadSign := Items^[P^.Parent]^.LeadSign;
  End;
  PicTok := -1;
  While (QK <> CK_DOT) And (QK <> CK_EOF) Do
  Begin
    If QIs('PIC') Or QIs('PICTURE') Then
    Begin
      QNext; QOpt('IS');
      If QK <> CK_PIC Then QErr('cha' + #140 + 'ne PICTURE attendue')
      Else
      Begin
        PicTok := QP;
        HasPic := True;
        AnalyzePic(It, QText, QP);
        QNext;
      End;
    End
    Else If QIs('USAGE') Then
    Begin
      QNext; QOpt('IS');
      If Not ParseUsage(Us) Then QErr('USAGE inconnu : ' + QTokDesc(QP));
      HasUs := True;
    End
    Else If ParseUsage(Us) Then HasUs := True
    Else If QAcc('REDEFINES') Then
    Begin
      P^.RedefTok := QP;
      QNext;
    End
    Else If QIs('VALUE') Or QIs('VALUES') Then
    Begin
      QNext; QOpt('IS'); QOpt('ARE');
      If QAcc('ALL') Then P^.ValAll := True;
      P^.ValTok := QP;
      QNext;
      { VALUE ... THRU ... ou liste : seulement pour 88 }
    End
    Else If QAcc('OCCURS') Then
    Begin
      If QK = CK_NUM Then
      Begin
        P^.Occ := QInt;
        P^.OccMin := P^.Occ;
        If QAcc('TO') Then Begin P^.OccMin := P^.Occ; P^.Occ := QInt; End;
      End
      Else If QAcc('UNBOUNDED') Then QErrAt(QP - 1, 'OCCURS UNBOUNDED n''est pas pris en charge')
      Else QErr('nombre attendu apr' + #138 + 's OCCURS');
      QOpt('TIMES');
      If QAcc('DEPENDING') Then
      Begin
        QOpt('ON');
        P^.OccDepTok := QP;
        QNext;
        While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
      End;
      While QIs('ASCENDING') Or QIs('DESCENDING') Do
      Begin
        I := Ord(QIs('ASCENDING'));
        QNext; QOpt('KEY'); QOpt('IS');
        While (QK = CK_WORD) And Not (QIs('INDEXED') Or QIs('ASCENDING') Or QIs('DESCENDING') Or QIs('PIC') Or QIs('PICTURE') Or QIs('VALUE') Or QIs('USAGE') Or QIs('COMP') Or QIs('COMP-3')) Do
        Begin
          If P^.KeyN < 4 Then
          Begin
            Inc(P^.KeyN);
            P^.KeyTok[P^.KeyN] := QP;
            P^.KeyAsc[P^.KeyN] := I = 1;
          End;
          QNext;
          While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
        End;
      End;
      If QAcc('INDEXED') Then
      Begin
        QOpt('BY');
        While (QK = CK_WORD) And Not (QIs('PIC') Or QIs('PICTURE') Or QIs('VALUE') Or QIs('USAGE') Or QIs('ASCENDING') Or QIs('DESCENDING') Or QIs('COMP') Or QIs('COMP-3') Or QIs('BINARY')) Do
        Begin
          K := NewItem;
          Items^[K]^.Name := QText;
          Items^[K]^.IsIndex := True;
          Items^[K]^.IdxOf := It;
          Items^[K]^.Sect := SEC_HIDDEN;
          Items^[K]^.Ln := FTok^[QP].Ln; Items^[K]^.Cl := FTok^[QP].Cl;
          Items^[K]^.Level := 1;
          Items^[K]^.Cat := CAT_IDX; Items^[K]^.Size := 4; Items^[K]^.Digits := 9; Items^[K]^.Signed := True;
          Items^[K]^.Usage := US_INDEX;
          Items^[K]^.Root := K;
          If P^.IdxN = 0 Then P^.IdxFirst := K;
          Inc(P^.IdxN);
          QNext;
        End;
      End;
      If P^.Occ <= 0 Then P^.Occ := 1;
    End
    Else If QIs('SIGN') Or QIs('LEADING') Or QIs('TRAILING') Then
    Begin
      QAcc('SIGN'); QOpt('IS');
      If QAcc('LEADING') Then P^.LeadSign := True
      Else If QAcc('TRAILING') Then P^.LeadSign := False
      Else QErr('LEADING ou TRAILING attendu');
      If QAcc('SEPARATE') Then Begin QOpt('CHARACTER'); P^.SepSign := True; End;
    End
    Else If QIs('JUSTIFIED') Or QIs('JUST') Then
    Begin
      QNext; QOpt('RIGHT');
      P^.Just := True;
    End
    Else If QIs('BLANK') Then
    Begin
      QNext; QOpt('WHEN'); QExp('ZERO');
      P^.BWZ := True;
    End
    Else If QIs('SYNCHRONIZED') Or QIs('SYNC') Then
    Begin
      QNext;
      If QIs('LEFT') Or QIs('RIGHT') Then QNext;
    End
    Else If QAcc('GLOBAL') Then P^.IsGlobal := True
    Else If QAcc('EXTERNAL') Then P^.IsExternal := True
    Else If QAcc('IS') Then
    Else If QAcc('BASED') Then P^.Based := True
    Else If QAcc('CONSTANT') Then
    Begin
      QOpt('AS');
      P^.IsConst := True;
      P^.ValTok := QP;
      QNext;
    End
    Else
    Begin
      QErr('clause inattendue : ' + QTokDesc(QP));
      QNext;
    End;
  End;
  QDot;
  If Lv = 78 Then
  Begin
    P^.IsConst := True;
    If P^.ValTok < 0 Then ErrorAt(P^.Ln, P^.Cl, 'VALUE attendu pour un niveau 78');
    Exit;
  End;
  If P^.IsConst Then Exit;
  If Not HasPic And Not (HasUs And (Us In [US_INDEX, US_POINTER, US_COMP1, US_COMP2, US_BCHAR, US_BSHORT, US_BLONG, US_BDOUBLE, US_BCHAR + 100, US_BSHORT + 100, US_BLONG + 100, US_BDOUBLE + 100])) Then
  Begin
    { groupe (ou erreur si rien ne suit) }
    P^.IsGroup := True;
    P^.Cat := CAT_X;
    If HasUs And (LvTop >= 0) Then GrpUsage[LvTop] := Us;
  End
  Else FinishElem(It, HasPic, Us);
End;

{ fin d'un enregistrement : un groupe sans subordonne est une erreur }
Procedure CheckGroups(First, Last : LongInt);
Var I : LongInt;
Begin
  For I := First To Last Do
    If Items^[I]^.IsGroup And (Items^[I]^.FirstChild = 0) And (Items^[I]^.Level <> 88) And (Items^[I]^.Level <> 66) Then
    Begin
      ErrorAt(Items^[I]^.Ln, Items^[I]^.Cl, 'article sans PICTURE ni subordonn' + #130 + ' : ' + ItemName(I));
      Items^[I]^.IsGroup := False;
      Items^[I]^.Cat := CAT_X;
      Items^[I]^.Size := 1;
    End;
End;

Procedure ParseFD(Pg : LongInt; IsSD : Boolean);
Var F, Mn, Mx : LongInt;
Begin
  QNext;
  F := 0;
  If QK = CK_WORD Then
  Begin
    F := FindFile(QText);
    If (F = 0) Or (Files[F]^.Prog <> Pg) Then
    Begin
      If IsSD Then
      Begin
        { SD sans SELECT : accepte }
        New(Files[FileCnt + 1]);
        Inc(FileCnt);
        F := FileCnt;
        FillChar(Files[F]^, SizeOf(TCobFile), 0);
        Files[F]^.Name := QText; Files[F]^.Prog := Pg; Files[F]^.RtNo := F;
        Files[F]^.RecKeyTok := -1; Files[F]^.RelKeyTok := -1; Files[F]^.StatusTok := -1; Files[F]^.VaryTok := -1;
        Files[F]^.Ln := FTok^[QP].Ln; Files[F]^.Cl := FTok^[QP].Cl;
      End
      Else
      Begin
        QErr('fichier sans SELECT : ' + QText);
        F := 0;
      End;
    End;
    QNext;
  End
  Else QErr('nom de fichier attendu');
  If F > 0 Then
  Begin
    If Files[F]^.HasFD Then QErrAt(QP - 1, 'description de fichier en double : ' + Files[F]^.Name);
    Files[F]^.HasFD := True;
    Files[F]^.IsSort := IsSD;
  End;
  CurFD := F;
  While (QK <> CK_DOT) And (QK <> CK_EOF) Do
  Begin
    If QAcc('IS') Then
    Else If QAcc('GLOBAL') Then Begin If F > 0 Then Files[F]^.IsGlobal := True; End
    Else If QAcc('EXTERNAL') Then
    Else If QAcc('BLOCK') Then
    Begin
      QOpt('CONTAINS');
      If QK = CK_NUM Then QNext;
      If QAcc('TO') Then If QK = CK_NUM Then QNext;
      QOpt('RECORDS'); QOpt('CHARACTERS');
    End
    Else If QAcc('RECORD') Then
    Begin
      If QAcc('IS') Or QIs('VARYING') Then
      Begin
        QExp('VARYING'); QOpt('IN'); QOpt('SIZE');
        Mn := 0; Mx := 0;
        If QAcc('FROM') Then Mn := QInt;
        If QAcc('TO') Then Mx := QInt;
        QOpt('CHARACTERS');
        If QAcc('DEPENDING') Then
        Begin
          QOpt('ON');
          If F > 0 Then Files[F]^.VaryTok := QP;
          QNext;
        End;
        If F > 0 Then Begin Files[F]^.MinRec := Mn; If Mx > 0 Then Files[F]^.MaxRec := Mx; End;
      End
      Else
      Begin
        QOpt('CONTAINS');
        Mn := QInt;
        Mx := Mn;
        If QAcc('TO') Then Mx := QInt;
        QOpt('CHARACTERS');
        If F > 0 Then Begin Files[F]^.MinRec := Mn; Files[F]^.MaxRec := Mx; End;
      End;
    End
    Else If QAcc('LABEL') Then
    Begin
      QOpt('RECORD'); QOpt('RECORDS'); QOpt('IS'); QOpt('ARE');
      If Not (QAcc('STANDARD') Or QAcc('OMITTED')) Then QNext;
    End
    Else If QAcc('VALUE') Then
    Begin
      QOpt('OF');
      While (QK = CK_WORD) And Not (QIs('IS') Or QIs('DATA') Or QIs('LABEL') Or QIs('RECORD') Or QIs('BLOCK')) Do
      Begin
        QNext;
        QOpt('IS');
        If (QK = CK_STR) And (F > 0) Then
        Begin
          Files[F]^.AssignKind := 0; Files[F]^.AssignTok := QP; Files[F]^.AssignName := QText;
        End;
        QNext;
      End;
    End
    Else If QAcc('DATA') Then
    Begin
      QOpt('RECORD'); QOpt('RECORDS'); QOpt('IS'); QOpt('ARE');
      While (QK = CK_WORD) And Not (QIs('LABEL') Or QIs('RECORD') Or QIs('BLOCK') Or QIs('VALUE') Or QIs('LINAGE') Or QIs('CODE-SET') Or QIs('RECORDING')) Do QNext;
    End
    Else If QAcc('LINAGE') Then
    Begin
      If F > 0 Then Files[F]^.Linage := True;
      While (QK <> CK_DOT) And Not (QIs('LABEL') Or QIs('RECORD') Or QIs('BLOCK') Or QIs('VALUE') Or QIs('DATA') Or QIs('CODE-SET') Or QIs('RECORDING')) Do QNext;
    End
    Else If QAcc('RECORDING') Or QAcc('CODE-SET') Then
    Begin
      QOpt('MODE'); QOpt('IS');
      QNext;
    End
    Else
    Begin
      QErr('clause inattendue dans FD : ' + QTokDesc(QP));
      QNext;
    End;
  End;
  QDot;
End;

Procedure ParseDataDivision(Pg : LongInt);
Var Sect, First, I : LongInt; GU : TGrpUs;
Begin
  If QIs('DATA') And QIsAt(QP + 1, 'DIVISION') Then
  Begin
    QNext; QNext; QDot;
  End;
  CurFD := 0; LastData := 0; LastRoot := 0; LvTop := -1;
  Sect := 0;
  First := ItemCnt + 1;
  While Not ((QK = CK_EOF) Or (QIs('PROCEDURE') And QIsAt(QP + 1, 'DIVISION')) Or IsProgStart(QP) Or (QIs('END') And QIsAt(QP + 1, 'PROGRAM'))) Do
  Begin
    If QIs('FILE') And QIsAt(QP + 1, 'SECTION') Then
    Begin Sect := SEC_FILE; QNext; QNext; QDot; End
    Else If QIs('WORKING-STORAGE') Then
    Begin Sect := SEC_WS; CurFD := 0; QNext; QExp('SECTION'); QDot; End
    Else If QIs('LOCAL-STORAGE') Then
    Begin Sect := SEC_LOCAL; CurFD := 0; QNext; QExp('SECTION'); QDot; End
    Else If QIs('LINKAGE') Then
    Begin Sect := SEC_LINK; CurFD := 0; QNext; QExp('SECTION'); QDot; End
    Else If (QIs('REPORT') Or QIs('SCREEN') Or QIs('COMMUNICATION')) And QIsAt(QP + 1, 'SECTION') Then
    Begin
      QErr(QText + ' SECTION n''est pas prise en charge');
      QNext; QNext;
      While Not DataStop Do QNext;
      Sect := 0;
    End
    Else If QIs('FD') Or QIs('SD') Then
    Begin
      If Sect <> SEC_FILE Then QErr(QText + ' hors de la FILE SECTION');
      ParseFD(Pg, QIs('SD'));
      LastRoot := 0; LvTop := -1;
    End
    Else If QIs('RD') Then
    Begin
      QErr('RD (REPORT) n''est pas pris en charge');
      QNext;
      While Not DataStop Do QNext;
    End
    Else If QK = CK_NUM Then
    Begin
      If Sect = 0 Then
      Begin
        QErr('description de donn' + #130 + 'es hors d''une section');
        Sect := SEC_WS;
      End;
      If (Sect = SEC_FILE) And (CurFD = 0) Then
      Begin
        QErr('enregistrement sans FD');
        QSkipDot;
      End
      Else DataEntry(Sect, GU);
    End
    Else
    Begin
      QErr('description de donn' + #130 + 'es attendue au lieu de ' + QTokDesc(QP));
      QNext;
      While Not (DataStop Or (QK = CK_NUM)) Do QNext;
    End;
  End;
  CheckGroups(First, ItemCnt);
End;
{ ==================================================================== }
{ Partie C3 - References, litteraux, expressions et conditions         }
{ ==================================================================== }
{ Le code produit est du Modula-2 (texte), compile ensuite par         }
{ l'arriere de MODULA2C avec la bibliotheque COBLIB. Un operande est   }
{ ecrit "adresse,longueur,descripteur" (trois arguments d'une routine  }
{ de COBLIB). Les litteraux sont ranges dans une reserve (KP + n) :    }
{ un litteral numerique y devient un nombre DISPLAY a signe separe en  }
{ tete. Les expressions arithmetiques passent par la pile decimale de  }
{ COBLIB (CbPush, CbAdd... CbPop) ; une condition est une expression   }
{ booleenne de Modula-2 (texte dans CondB), precedee si besoin         }
{ d'instructions (calculs) ecrites dans GB.                          }
{ ==================================================================== }

Const
  RK_NONE = 0; RK_ITEM = 1; RK_LIT = 2; RK_FIG = 3; RK_TMP = 4; RK_NUMX = 5;

Type
  TRef = Record
    Kind : LongInt;
    Item : LongInt;          { article (RK_ITEM) }
    Addr : String;           { expression Modula-2 : adresse }
    Len : String[120];       { expression Modula-2 : longueur }
    Desc : LongInt;
    Tok : LongInt;
    IsNum, IsLitNum, AllFig : Boolean;
    LitInt : LongInt;        { litteral numerique entier : valeur }
    LitIsInt : Boolean;
    RefMod, Subsc : Boolean;
    Cond : LongInt;          { nom de condition (88) }
    CondAddr : String;
    ConstLen : LongInt;      { longueur constante (-1 sinon) }
  End;

Var
  PoolB : TBuf;
  PoolHash : Array[0..4095] Of LongInt;
  PoolNext, PoolOfs, PoolLen : PLongArr;
  PoolN, PoolCap1, PoolCap2, PoolCap3 : LongInt;
  NameHash : Array[0..4095] Of LongInt;
  GB, CondB : TBuf;
  CondStk : Array[0..15] Of TBuf;
  CondTop : LongInt;
  TmpI, TmpA, TmpL, SlotTop : LongInt;  { temporaires de la procedure en cours }
  MarkFile, MarkLine : LongInt;
  NoChk : Boolean;
  CompDate : String[30];
  UsedNames : String;      { routines de COBLIB employees }
  AllowNoSub : Boolean;    { tableau sans indice permis (SEARCH, SORT...) }
  InCondExpr : Boolean;

{ ---------------- sortie ---------------- }

Procedure E(Const S : String);
Begin
  BufStr(GB, S);
End;

Procedure EL(Const S : String);
Begin
  BufStr(GB, S);
  BufB(GB, 10);
End;

Procedure EC(Const S : String);
Begin
  BufStr(CondB, S);
End;

Procedure BufAppend(Var D, S : TBuf);
Var I : LongInt;
Begin
  BufNeed(D, S.Len);
  For I := 0 To S.Len - 1 Do D.P^[D.Len + I] := S.P^[I];
  Inc(D.Len, S.Len);
End;

{ position du source pour les messages (compilation et execution) }
Procedure EPos(T : LongInt);
Var F, L : LongInt;
Begin
  F := (FTok^[T].Cl Shr 16) And $FF;
  L := FTok^[T].Ln;
  If (F = MarkFile) And (L = MarkLine) Then Exit;
  MarkFile := F; MarkLine := L;
  E(#10'@' + IStr(F) + ' ' + IStr(L) + ' ' + IStr(FTok^[T].Cl And $FFFF) + #10);
End;

Function NewTmpI : String;
Begin
  Inc(TmpI);
  NewTmpI := 'ti' + IStr(TmpI);
End;

Function NewTmpA : String;
Begin
  Inc(TmpA);
  NewTmpA := 'ta' + IStr(TmpA);
End;

Function NewTmpL : String;
Begin
  Inc(TmpL);
  NewTmpL := 'tl' + IStr(TmpL);
End;

Procedure CondPush;
Begin
  If CondTop >= 15 Then Fatal('conditions trop imbriqu' + #130 + 'es');
  CondStk[CondTop] := CondB;
  Inc(CondTop);
  BufInit(CondB);
End;

{ rend le texte de la condition dans S (tampon) et reprend la precedente }
Procedure CondPop(Var S : TBuf);
Begin
  S := CondB;
  Dec(CondTop);
  CondB := CondStk[CondTop];
End;

Procedure EBuf(Var S : TBuf);
Begin
  BufAppend(GB, S);
  If S.P <> Nil Then FreeMem(S.P, S.Cap);
  BufInit(S);
End;

{ ---------------- reserve de litteraux ---------------- }

Function PoolAdd(Const S : String) : LongInt;
Var H, I, K : LongInt;
Begin
  H := Length(S);
  For I := 1 To Length(S) Do H := (H * 31 + Ord(S[I])) And $FFF;
  K := PoolHash[H];
  While K > 0 Do
  Begin
    If PoolLen^[K] = Length(S) Then
    Begin
      I := 1;
      While (I <= Length(S)) And (PoolB.P^[PoolOfs^[K] + I - 1] = Ord(S[I])) Do Inc(I);
      If I > Length(S) Then Begin PoolAdd := PoolOfs^[K]; Exit; End;
    End;
    K := PoolNext^[K];
  End;
  Inc(PoolN);
  If PoolN + 1 >= PoolCap1 Then Grow(Pointer(PoolNext), PoolCap1, PoolN + 2, 4);
  If PoolN + 1 >= PoolCap2 Then Grow(Pointer(PoolOfs), PoolCap2, PoolN + 2, 4);
  If PoolN + 1 >= PoolCap3 Then Grow(Pointer(PoolLen), PoolCap3, PoolN + 2, 4);
  PoolOfs^[PoolN] := PoolB.Len;
  PoolLen^[PoolN] := Length(S);
  PoolNext^[PoolN] := PoolHash[H];
  PoolHash[H] := PoolN;
  PoolAdd := PoolB.Len;
  BufStr(PoolB, S);
End;

{ litteral long (> 255) : directement, sans partage }
Function PoolAddTok(T : LongInt) : LongInt;
Var I : LongInt;
Begin
  If FTok^[T].L <= 255 Then Begin PoolAddTok := PoolAdd(TokText(FTok^[T])); Exit; End;
  PoolAddTok := PoolB.Len;
  For I := 0 To FTok^[T].L - 1 Do BufB(PoolB, CTxt.P^[FTok^[T].O + I]);
End;

Function KP(Ofs : LongInt) : String;
Begin
  KP := 'KP+' + IStr(Ofs);
End;

{ nom d'article (messages d'execution) }
Function NameLit(Const S : String) : String;
Begin
  NameLit := KP(PoolAdd(S)) + ',' + IStr(Length(S));
End;

{ ---------------- noms ---------------- }

Function NHash(Const S : String) : LongInt;
Var H, I : LongInt;
Begin
  H := 0;
  For I := 1 To Length(S) Do H := (H * 31 + Ord(S[I])) And $FFF;
  NHash := H;
End;

Procedure IndexItems(First, Last : LongInt);
Var I, H : LongInt;
Begin
  For I := First To Last Do
    If Items^[I]^.Name <> '' Then
    Begin
      H := NHash(Items^[I]^.Name);
      Items^[I]^.HNext := NameHash[H];
      NameHash[H] := I;
    End;
End;

{ l'article I a-t-il les qualificatifs Q[1..QN] (du plus proche au plus eloigne) ? }
Type
  TQuals = Array[0..15] Of String[40];

Function HasQuals(I : LongInt; Var Q : TQuals; QN : LongInt) : Boolean;
Var K, P, F : LongInt;
Begin
  HasQuals := True;
  If QN = 0 Then Exit;
  P := Items^[I]^.Parent;
  If Items^[I]^.Level = 88 Then
  Begin
    { le parent du 88 peut etre le premier qualificatif }
  End;
  K := 0;
  While (K < QN) And (P <> 0) Do
  Begin
    If Items^[P]^.Name = Q[K] Then Inc(K);
    P := Items^[P]^.Parent;
  End;
  { un enregistrement de fichier se qualifie aussi par le nom du fichier }
  If K < QN Then
  Begin
    F := Items^[Items^[I]^.Root]^.FileNo;
    If (Items^[I]^.Root = 0) Then F := 0;
    If (F > 0) And (K = QN - 1) And (Files[F]^.Name = Q[K]) Then Inc(K);
  End;
  HasQuals := K = QN;
End;

{ recherche d'une donnee ; Amb : plusieurs candidats }
Function FindData(Const Nm : String; Var Q : TQuals; QN : LongInt; Var Amb : Boolean) : LongInt;
Var I, Best, BestD, D, Pg : LongInt;
Begin
  FindData := 0;
  Amb := False;
  Best := 0; BestD := 9999;
  I := NameHash[NHash(Nm)];
  While I > 0 Do
  Begin
    If (Items^[I]^.Name = Nm) And ItemVisible(I, CurProg) And HasQuals(I, Q, QN) Then
    Begin
      { distance : programme courant d'abord }
      D := 0; Pg := CurProg;
      While (Pg <> 0) And (Pg <> Items^[I]^.Prog) Do Begin Inc(D); Pg := Progs[Pg]^.Parent; End;
      If D < BestD Then Begin Best := I; BestD := D; Amb := False; End
      Else If D = BestD Then Amb := True;
    End;
    I := Items^[I]^.HNext;
  End;
  FindData := Best;
End;

{ ---------------- adresse d'un article ---------------- }

Function AreaVar(Pg, A : LongInt) : String;
Begin
  AreaVar := 'A' + IStr(Pg) + '_' + IStr(A);
End;

{ base Modula-2 de la racine R ; Ofs : deplacement de la racine }
Function RootBase(R : LongInt; Var Ofs : LongInt) : String;
Var P : PCItem;
Begin
  P := Items^[R];
  Ofs := 0;
  Case P^.Sect Of
    SEC_LOCAL : Begin RootBase := 'S' + IStr(P^.Prog); Ofs := P^.AreaOfs; End;
    SEC_LINK : RootBase := 'L' + IStr(P^.Prog) + '_' + IStr(P^.LinkNo);
  Else
    If P^.IsExternal Then RootBase := 'E' + IStr(P^.Area)
    Else
    Begin
      RootBase := AreaVar(P^.Prog, P^.Area);
      Ofs := P^.AreaOfs;
    End;
  End;
End;

{ niveaux OCCURS de l'article et de ses parents (du plus externe au plus interne) }
Function OccChain(It : LongInt; Var Ch : Array Of LongInt) : LongInt;
Var N, I, K, T : LongInt; Tmp : Array[0..15] Of LongInt;
Begin
  N := 0;
  I := It;
  If Items^[I]^.Level = 88 Then I := Items^[I]^.Parent;
  While I <> 0 Do
  Begin
    If (Items^[I]^.Occ > 0) And (N < 16) Then Begin Tmp[N] := I; Inc(N); End;
    I := Items^[I]^.Parent;
  End;
  For K := 0 To N - 1 Do Ch[K] := Tmp[N - 1 - K];
  OccChain := N;
End;


{ ---------------- litteraux ---------------- }

{ litteral numerique (texte) -> chiffres, decimales, signe }
Procedure NumLitParts(Const S0 : String; Var Dg : String; Var Sc : LongInt; Var Neg : Boolean);
Var S : String; I, E10, P : LongInt; ENeg : Boolean;
Begin
  S := S0;
  Neg := False;
  If (S <> '') And ((S[1] = '+') Or (S[1] = '-')) Then Begin Neg := S[1] = '-'; Delete(S, 1, 1); End;
  E10 := 0;
  P := Pos('E', S);
  If P > 0 Then
  Begin
    I := P + 1; ENeg := False;
    If (I <= Length(S)) And ((S[I] = '+') Or (S[I] = '-')) Then Begin ENeg := S[I] = '-'; Inc(I); End;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
    Begin
      If E10 < 1000 Then E10 := E10 * 10 + Ord(S[I]) - 48;
      Inc(I);
    End;
    If ENeg Then E10 := -E10;
    S := Copy(S, 1, P - 1);
  End;
  Dg := ''; Sc := 0;
  P := Pos('.', S);
  If P > 0 Then
  Begin
    Dg := Copy(S, 1, P - 1) + Copy(S, P + 1, 255);
    Sc := Length(S) - P;
  End
  Else Dg := S;
  Sc := Sc - E10;
  { zeros de tete }
  While (Length(Dg) > 1) And (Dg[1] = '0') Do Delete(Dg, 1, 1);
  If Sc < 0 Then
  Begin
    While Sc < 0 Do Begin Dg := Dg + '0'; Inc(Sc); End;
  End;
  { zeros de queue apres la virgule (garde au moins un chiffre) }
  While (Sc > 0) And (Length(Dg) > 1) And (Dg[Length(Dg)] = '0') Do Begin Delete(Dg, Length(Dg), 1); Dec(Sc); End;
  If Dg = '' Then Dg := '0';
  While Length(Dg) < Sc + 0 Do Dg := '0' + Dg;
End;

Procedure NumLitRef(Var R : TRef; Const S : String);
Var Dg : String; Sc, D, I : LongInt; Neg : Boolean; Txt : String;
Begin
  NumLitParts(S, Dg, Sc, Neg);
  If Length(Dg) > 36 Then
  Begin
    QErrAt(R.Tok, 'litt' + #130 + 'ral num' + #130 + 'rique trop long (36 chiffres au plus)');
    Dg := Copy(Dg, 1, 36);
  End;
  If Neg Then Txt := '-' + Dg Else Txt := '+' + Dg;
  R.Kind := RK_LIT;
  R.Addr := KP(PoolAdd(Txt));
  R.Len := IStr(Length(Txt));
  R.ConstLen := Length(Txt);
  D := CAT_9 Or ((Length(Dg) And 63) Shl 5) Or (((Sc + 128) And 255) Shl 11) Or DF_SIGNED Or DF_SEP Or DF_LEAD;
  R.Desc := D;
  R.IsNum := True;
  R.IsLitNum := True;
  R.LitIsInt := (Sc = 0) And (Length(Dg) <= 9);
  R.LitInt := 0;
  If R.LitIsInt Then
  Begin
    For I := 1 To Length(Dg) Do R.LitInt := R.LitInt * 10 + Ord(Dg[I]) - 48;
    If Neg Then R.LitInt := -R.LitInt;
  End;
End;

Procedure StrLitRef(Var R : TRef; T : LongInt);
Begin
  R.Kind := RK_LIT;
  R.Addr := KP(PoolAddTok(T));
  R.Len := IStr(FTok^[T].L);
  R.ConstLen := FTok^[T].L;
  R.Desc := CAT_X;
End;

Procedure FigRef(Var R : TRef; Const C : String; Cat : LongInt);
Begin
  R.Kind := RK_FIG;
  R.Addr := KP(PoolAdd(C));
  R.Len := IStr(Length(C));
  R.ConstLen := Length(C);
  R.Desc := Cat;
  R.AllFig := True;
End;

Function IsFigWord : Boolean;
Begin
  IsFigWord := QIs('SPACE') Or QIs('SPACES') Or QIs('ZERO') Or QIs('ZEROS') Or QIs('ZEROES') Or
    QIs('HIGH-VALUE') Or QIs('HIGH-VALUES') Or QIs('LOW-VALUE') Or QIs('LOW-VALUES') Or
    QIs('QUOTE') Or QIs('QUOTES') Or QIs('NULL') Or QIs('NULLS') Or QIs('ALL');
End;

{ litteral ou constante figurative (sans ALL) au jeton courant }
Function ParseFig(Var R : TRef) : Boolean;
Var T : LongInt; S : String; Res : Boolean;
Begin
  Res := True;
  R.Tok := QP;
  If QIs('SPACE') Or QIs('SPACES') Then FigRef(R, ' ', CAT_FIG)
  Else If QIs('ZERO') Or QIs('ZEROS') Or QIs('ZEROES') Then FigRef(R, '0', CAT_FIGZ)
  Else If QIs('HIGH-VALUE') Or QIs('HIGH-VALUES') Then FigRef(R, #255, CAT_FIG)
  Else If QIs('LOW-VALUE') Or QIs('LOW-VALUES') Or QIs('NULL') Or QIs('NULLS') Then FigRef(R, #0, CAT_FIG)
  Else If QIs('QUOTE') Or QIs('QUOTES') Then FigRef(R, '"', CAT_FIG)
  Else If QIs('ALL') Then
  Begin
    QNext;
    If QK = CK_STR Then
    Begin
      StrLitRef(R, QP);
      R.Kind := RK_FIG; R.Desc := CAT_ALL; R.AllFig := True;
    End
    Else If IsFigWord And Not QIs('ALL') Then
    Begin
      Res := ParseFig(R);
      ParseFig := Res;
      Exit;
    End
    Else If QK = CK_NUM Then
    Begin
      S := QText;
      R.Kind := RK_FIG; R.Addr := KP(PoolAdd(S)); R.Len := IStr(Length(S)); R.ConstLen := Length(S);
      R.Desc := CAT_ALL; R.AllFig := True;
    End
    Else QErr('litt' + #130 + 'ral attendu apr' + #138 + 's ALL');
  End
  Else Res := False;
  ParseFig := Res;
  If Res Then QNext;
End;

{ ---------------- references de donnees ---------------- }

Procedure RefInit(Var R : TRef);
Begin
  R.Kind := RK_NONE; R.Item := 0; R.Addr := ''; R.Len := '0'; R.Desc := 0; R.Tok := QP;
  R.IsNum := False; R.IsLitNum := False; R.AllFig := False; R.LitInt := 0; R.LitIsInt := False;
  R.RefMod := False; R.Subsc := False; R.Cond := 0; R.CondAddr := ''; R.ConstLen := -1;
End;

Function OpText(Var R : TRef) : String;
Begin
  OpText := R.Addr + ',' + R.Len + ',' + IStr(R.Desc);
End;

Procedure ArithExpr; Forward;
Function IntExpr : String; Forward;
Function ParseFunction(Var R : TRef) : Boolean; Forward;

{ adresse Modula-2 d'un article dependant (pour CbInt) : sans indice }
Function SimpleAddr(It : LongInt) : String;
Var R, Ofs : LongInt; B : String;
Begin
  R := Items^[It]^.Root;
  B := RootBase(R, Ofs);
  Ofs := Ofs + Items^[It]^.Ofs;
  If Ofs <> 0 Then SimpleAddr := B + '+' + IStr(Ofs) Else SimpleAddr := B;
End;

Function SimpleOp(It : LongInt) : String;
Begin
  SimpleOp := SimpleAddr(It) + ',' + IStr(Items^[It]^.Size) + ',' + IStr(Items^[It]^.Desc);
End;

{ taille d'un groupe qui contient un tableau OCCURS DEPENDING ON (dernier) }
Function DynSize(It : LongInt) : String;
Var P : PCItem; C, Lst : LongInt; S : String;
Begin
  P := Items^[It];
  DynSize := '';
  If P^.OccDep > 0 Then
  Begin
    DynSize := '(' + IStr(P^.Size) + '*CbInt(' + SimpleOp(P^.OccDep) + '))';
    Exit;
  End;
  If Not P^.IsGroup Then Exit;
  Lst := 0; C := P^.FirstChild;
  While C <> 0 Do Begin If Items^[C]^.RedefTok < 0 Then Lst := C; C := Items^[C]^.NextSib; End;
  If Lst = 0 Then Exit;
  S := DynSize(Lst);
  If S = '' Then Exit;
  { taille fixe avant le dernier + partie variable }
  DynSize := '(' + IStr(Items^[Lst]^.Ofs - P^.Ofs) + '+' + S + ')';
End;

{ lit un identificateur : nom [OF|IN nom]... [(indices)] [(debut:longueur)] }
Function ParseRef(Var R : TRef; Need : Boolean) : Boolean;
Var
  Nm : String; Q : TQuals; QN, It, I, N, Ofs, NSub, K : LongInt;
  Amb : Boolean; Ch : Array[0..15] Of LongInt;
  Subs : Array[0..15] Of String;
  A, S, St, Ln, Tot : String;
  T0 : LongInt;
  P : PCItem;
Begin
  ParseRef := False;
  RefInit(R);
  T0 := QP;
  If QK <> CK_WORD Then
  Begin
    If Need Then QErr('identificateur attendu au lieu de ' + QTokDesc(QP));
    Exit;
  End;
  Nm := QText;
  { registres speciaux }
  If (Nm = 'RETURN-CODE') Or (Nm = 'TALLY') Or (Nm = 'SORT-RETURN') Or (Nm = 'NUMBER-OF-CALL-PARAMETERS') Then
  Begin
    QNext;
    R.Kind := RK_ITEM;
    If Nm = 'RETURN-CODE' Then R.Addr := 'CbSp'
    Else If Nm = 'TALLY' Then R.Addr := 'CbSp+4'
    Else If Nm = 'SORT-RETURN' Then R.Addr := 'CbSp+8'
    Else R.Addr := 'CbSp+12';
    R.Len := '4'; R.ConstLen := 4;
    R.Desc := CAT_N Or (9 Shl 5) Or (128 Shl 11) Or DF_SIGNED Or DF_NOTRUNC;
    R.IsNum := True;
    ParseRef := True;
    Exit;
  End;
  If (Nm = 'WHEN-COMPILED') Then
  Begin
    QNext;
    R.Kind := RK_LIT; R.Addr := KP(PoolAdd(CompDate)); R.Len := IStr(Length(CompDate)); R.Desc := CAT_X;
    R.ConstLen := Length(CompDate);
    ParseRef := True;
    Exit;
  End;
  QNext;
  QN := 0;
  While (QIs('OF') Or QIs('IN')) And (QKAt(QP + 1) = CK_WORD) Do
  Begin
    QNext;
    If QN < 16 Then Begin Q[QN] := QText; Inc(QN); End;
    QNext;
  End;
  It := FindData(Nm, Q, QN, Amb);
  If It = 0 Then
  Begin
    { constante de niveau 78 ? }
    QErrAt(T0, 'donn' + #130 + 'e inconnue : ' + Nm);
    R.Kind := RK_ITEM; R.Addr := 'CbSp'; R.Len := '1'; R.Desc := CAT_X;
    { indices eventuels : sautes }
    If QK = CK_LPAR Then
    Begin
      N := 1; QNext;
      While (N > 0) And (QK <> CK_EOF) And (QK <> CK_DOT) Do
      Begin
        If QK = CK_LPAR Then Inc(N) Else If QK = CK_RPAR Then Dec(N);
        QNext;
      End;
    End;
    ParseRef := True;
    Exit;
  End;
  If Amb Then QErrAt(T0, 'nom ambigu, qualifier avec OF : ' + Nm);
  P := Items^[It];
  P^.UsedRef := True;
  R.Item := It;
  R.Kind := RK_ITEM;
  { constante (78, CONSTANT) }
  If P^.IsConst Then
  Begin
    K := QP;
    QP := P^.ValTok;
    If QK = CK_NUM Then NumLitRef(R, QText)
    Else If QK = CK_STR Then StrLitRef(R, QP)
    Else If Not ParseFig(R) Then QErrAt(T0, 'constante incorrecte');
    QP := K;
    ParseRef := True;
    Exit;
  End;
  If P^.Level = 88 Then
  Begin
    R.Cond := It;
    It := P^.Parent;
    P := Items^[It];
    R.Item := It;
  End;
  { indices }
  N := OccChain(It, Ch);
  NSub := 0;
  If (QK = CK_LPAR) And Not ((QKAt(QP + 2) = CK_COLON) Or ((QKAt(QP + 1) = CK_MINUS) And False)) And (N > 0) Then
  Begin
    { (i j k) ; les deux-points distinguent une reference partielle }
    K := QP + 1; I := 1;
    While (I > 0) And (QKAt(K) <> CK_EOF) Do
    Begin
      If QKAt(K) = CK_LPAR Then Inc(I) Else If QKAt(K) = CK_RPAR Then Dec(I)
      Else If (QKAt(K) = CK_COLON) And (I = 1) Then Break;
      Inc(K);
    End;
    If Not ((QKAt(K) = CK_COLON) And (I = 1)) Then
    Begin
      QNext;
      While (QK <> CK_RPAR) And (QK <> CK_EOF) And (QK <> CK_DOT) Do
      Begin
        If NSub < 16 Then Subs[NSub] := IntExpr;
        Inc(NSub);
        If QIs('ALL') Then Begin QErr('ALL en indice non pris en charge'); QNext; End;
      End;
      QExpK(CK_RPAR, ')');
    End;
  End;
  { adresse }
  A := RootBase(P^.Root, Ofs);
  Ofs := Ofs + P^.Ofs;
  S := A;
  If Ofs <> 0 Then S := S + '+' + IStr(Ofs);
  R.Subsc := NSub > 0;
  If NSub > 0 Then
  Begin
    If NSub <> N Then
    Begin
      If NSub > N Then QErrAt(T0, 'trop d''indices pour ' + Nm + ' (' + IStr(N) + ' attendu(s))')
      Else QErrAt(T0, 'indices manquants pour ' + Nm + ' (' + IStr(N) + ' attendu(s))');
    End;
    For K := 0 To NSub - 1 Do
      If K < N Then
      Begin
        If NoChk Then
          S := S + '+CbSubN(' + Subs[K] + ',' + IStr(Items^[Ch[K]]^.Size) + ')'
        Else
          S := S + '+CbSubs(' + Subs[K] + ',' + IStr(Items^[Ch[K]]^.Occ) + ',' + IStr(Items^[Ch[K]]^.Size) + ',' + NameLit(ItemName(Ch[K])) + ')';
        If Length(S) > 230 Then QErrAt(T0, 'expression d''indice trop longue');
      End;
  End
  Else If (N > 0) And Not AllowNoSub And Not ((N = 1) And (Ch[0] = It) And (P^.Level <> 88) And (R.Cond = 0) And False) Then
  Begin
    { un tableau sans indice : permis seulement pour le tableau entier dans quelques instructions }
    If Not ((N = 1) And (Ch[0] = It)) Then QErrAt(T0, 'indice manquant pour ' + Nm)
    Else If Not AllowNoSub Then QErrAt(T0, 'indice manquant pour ' + Nm);
  End;
  R.Addr := S;
  If (P^.Occ > 0) And (NSub < N) And (Ch[N - 1] = It) Then
  Begin
    { tableau entier }
    If P^.OccDep > 0 Then R.Len := '(' + IStr(P^.Size) + '*CbInt(' + SimpleOp(P^.OccDep) + '))'
    Else Begin R.Len := IStr(P^.Size * P^.Occ); R.ConstLen := P^.Size * P^.Occ; End;
  End
  Else
  Begin
    Ln := DynSize(It);
    If (Ln <> '') And (P^.OccDep = 0) Then R.Len := Ln
    Else Begin R.Len := IStr(P^.Size); R.ConstLen := P^.Size; End;
  End;
  R.Desc := P^.Desc;
  R.IsNum := ItemIsNum(It);
  { reference partielle (debut:longueur) }
  If QK = CK_LPAR Then
  Begin
    K := QP + 1; I := 1;
    While (I > 0) And (QKAt(K) <> CK_EOF) Do
    Begin
      If QKAt(K) = CK_LPAR Then Inc(I) Else If QKAt(K) = CK_RPAR Then Dec(I)
      Else If (QKAt(K) = CK_COLON) And (I = 1) Then Break;
      Inc(K);
    End;
    If (QKAt(K) = CK_COLON) And (I = 1) Then
    Begin
      QNext;
      St := IntExpr;
      QExpK(CK_COLON, ':');
      If QK = CK_RPAR Then Ln := '-1' Else Ln := IntExpr;
      QExpK(CK_RPAR, ')');
      Tot := R.Len;
      If NoChk Then
      Begin
        R.Addr := R.Addr + '+CbRMo(' + St + ',' + Tot + ')';
        R.Len := 'CbRMl(' + St + ',' + Ln + ',' + Tot + ')';
      End
      Else
      Begin
        R.Addr := R.Addr + '+CbRMo(' + St + ',' + Tot + ')';
        R.Len := 'CbRMl(' + St + ',' + Ln + ',' + Tot + ')';
      End;
      R.ConstLen := -1;
      R.Desc := CAT_X;
      R.IsNum := False;
      R.RefMod := True;
    End;
  End;
  If Length(R.Addr) > 240 Then QErrAt(T0, 'r' + #130 + 'f' + #130 + 'rence trop complexe');
  ParseRef := True;
End;

{ operande : identificateur, litteral, constante figurative, fonction }
Function ParseOperand(Var R : TRef; Need : Boolean) : Boolean;
Begin
  ParseOperand := True;
  RefInit(R);
  R.Tok := QP;
  If QK = CK_NUM Then
  Begin
    NumLitRef(R, QText);
    QNext;
    Exit;
  End;
  If (QK = CK_STR) Then
  Begin
    StrLitRef(R, QP);
    QNext;
    { concatenation de litteraux : 'a' & 'b' }
    While (QK = CK_AMP) And (QKAt(QP + 1) = CK_STR) Do
    Begin
      QNext;
      R.Addr := KP(PoolAdd(Copy(TokText(FTok^[R.Tok]), 1, 127) + Copy(QText, 1, 127)));
      R.ConstLen := FTok^[R.Tok].L + FTok^[QP].L;
      If R.ConstLen > 254 Then R.ConstLen := 254;
      R.Len := IStr(R.ConstLen);
      QNext;
    End;
    Exit;
  End;
  If (QK = CK_WORD) And IsFigWord Then
  Begin
    ParseFig(R);
    Exit;
  End;
  If QIs('FUNCTION') Then
  Begin
    ParseOperand := ParseFunction(R);
    Exit;
  End;
  If QIs('LENGTH') And QIsAt(QP + 1, 'OF') Then
  Begin
    QNext; QNext;
    AllowNoSub := True;
    ParseRef(R, True);
    AllowNoSub := False;
    If R.ConstLen >= 0 Then NumLitRef(R, IStr(R.ConstLen))
    Else
    Begin
      { longueur variable : dans un temporaire numerique }
      E('CbPushI(' + R.Len + ');');
      R.Kind := RK_NUMX; R.IsNum := True;
    End;
    Exit;
  End;
  If QIs('ADDRESS') And QIsAt(QP + 1, 'OF') Then
  Begin
    QNext; QNext;
    ParseRef(R, True);
    E('CbPushA(' + R.Addr + ');');
    R.Kind := RK_NUMX; R.IsNum := True;
    Exit;
  End;
  If QK = CK_WORD Then
  Begin
    ParseOperand := ParseRef(R, Need);
    Exit;
  End;
  ParseOperand := False;
  If Need Then QErr('op' + #130 + 'rande attendu au lieu de ' + QTokDesc(QP));
End;

{ operande qui doit etre une donnee (destination) }
Function ParseTarget(Var R : TRef) : Boolean;
Begin
  ParseTarget := ParseRef(R, True);
  If (R.Kind <> RK_ITEM) Then QErrAt(R.Tok, 'donn' + #130 + 'e attendue (destination)');
  If R.Cond <> 0 Then QErrAt(R.Tok, 'nom de condition non permis ici');
End;

{ pousse un operande sur la pile decimale }
Procedure PushRef(Var R : TRef);
Begin
  If R.Kind = RK_NUMX Then Exit;
  If R.LitIsInt And (R.LitInt > -1000000) And (R.LitInt < 1000000) Then E('CbPushI(' + IStr(R.LitInt) + ');')
  Else E('CbPush(' + OpText(R) + ');');
End;

{ ---------------- expressions arithmetiques ---------------- }

Function IsArithOpK(K : LongInt) : Boolean;
Begin
  IsArithOpK := K In [CK_PLUS, CK_MINUS, CK_STAR, CK_SLASH, CK_POW];
End;

Procedure ArithPrimary;
Var R : TRef;
Begin
  If QK = CK_LPAR Then
  Begin
    QNext;
    ArithExpr;
    QExpK(CK_RPAR, ')');
    Exit;
  End;
  If QK = CK_PLUS Then Begin QNext; ArithPrimary; Exit; End;
  If QK = CK_MINUS Then Begin QNext; ArithPrimary; E('CbNeg;'); Exit; End;
  If ParseOperand(R, True) Then
  Begin
    If (R.Kind = RK_FIG) And (R.Desc <> CAT_FIGZ) Then QErrAt(R.Tok, 'constante figurative non num' + #130 + 'rique dans une expression');
    If (R.Kind = RK_FIG) Then Begin E('CbPushI(0);'); Exit; End;
    If (R.Kind In [RK_ITEM, RK_LIT, RK_TMP]) And Not R.IsNum And (R.Cond = 0) Then
    Begin
      If R.RefMod Or (R.Kind <> RK_ITEM) Or Not (Items^[R.Item]^.Cat In [CAT_NE]) Then
        QErrAt(R.Tok, 'op' + #130 + 'rande non num' + #130 + 'rique dans une expression');
    End;
    If R.Cond <> 0 Then QErrAt(R.Tok, 'nom de condition dans une expression');
    PushRef(R);
  End;
End;

Procedure ArithPow;
Begin
  ArithPrimary;
  While QK = CK_POW Do
  Begin
    QNext;
    ArithPrimary;
    E('CbPow;');
  End;
End;

Procedure ArithTerm;
Var Op : LongInt;
Begin
  ArithPow;
  While (QK = CK_STAR) Or (QK = CK_SLASH) Do
  Begin
    Op := QK;
    QNext;
    ArithPow;
    If Op = CK_STAR Then E('CbMul;') Else E('CbDiv;');
  End;
End;

Procedure ArithExpr;
Var Op : LongInt;
Begin
  ArithTerm;
  While (QK = CK_PLUS) Or (QK = CK_MINUS) Do
  Begin
    Op := QK;
    QNext;
    ArithTerm;
    If Op = CK_PLUS Then E('CbAdd;') Else E('CbSub;');
  End;
End;

{ expression entiere (indices, references partielles) : texte Modula-2 }
Function IntPrimary : String;
Var R : TRef; S : String;
Begin
  IntPrimary := '0';
  If QK = CK_LPAR Then
  Begin
    QNext;
    S := IntExpr;
    QExpK(CK_RPAR, ')');
    IntPrimary := '(' + S + ')';
    Exit;
  End;
  If QK = CK_MINUS Then Begin QNext; IntPrimary := '(-' + IntPrimary + ')'; Exit; End;
  If QK = CK_PLUS Then Begin QNext; IntPrimary := IntPrimary; Exit; End;
  If QK = CK_NUM Then
  Begin
    S := QText;
    If Pos('.', S) > 0 Then QErr('nombre entier attendu');
    IntPrimary := IStr(QIntAt(QP));
    QNext;
    Exit;
  End;
  If QIs('FUNCTION') Or (QK = CK_WORD) Then
  Begin
    If ParseOperand(R, True) Then
    Begin
      If R.Kind = RK_NUMX Then
      Begin
        S := NewTmpI;
        E(S + ':=CbPopInt();');
        IntPrimary := S;
      End
      Else If R.LitIsInt Then IntPrimary := IStr(R.LitInt)
      Else
      Begin
        If Not R.IsNum Then QErrAt(R.Tok, 'valeur num' + #130 + 'rique attendue (indice)');
        IntPrimary := 'CbInt(' + OpText(R) + ')';
      End;
    End;
    Exit;
  End;
  QErr('indice attendu au lieu de ' + QTokDesc(QP));
  QNext;
End;

Function IntTerm : String;
Var S : String; Op : LongInt;
Begin
  S := IntPrimary;
  While (QK = CK_STAR) Or ((QK = CK_SLASH) And True) Do
  Begin
    Op := QK; QNext;
    If Op = CK_STAR Then S := S + '*' + IntPrimary Else S := S + ' DIV ' + IntPrimary;
  End;
  IntTerm := S;
End;

Function IntExpr : String;
Var S : String; Op : LongInt;
Begin
  S := IntTerm;
  While (QK = CK_PLUS) Or (QK = CK_MINUS) Do
  Begin
    Op := QK; QNext;
    If Op = CK_PLUS Then S := S + '+' + IntTerm Else S := S + '-' + IntTerm;
  End;
  IntExpr := S;
End;

{ ---------------- fonctions intrinseques ---------------- }

Const
  FN_COUNT = 92;
  { nom, genre du resultat (N numerique, X alphanumerique), arguments : n numerique, x alphanumerique, a quelconque,
    * repetable, ? facultatif }
  FnNames : Array[1..FN_COUNT] Of String[30] = (
    'ABS', 'ACOS', 'ANNUITY', 'ASIN', 'ATAN', 'CHAR', 'COS', 'CURRENT-DATE',
    'DATE-OF-INTEGER', 'DATE-TO-YYYYMMDD', 'DAY-OF-INTEGER', 'DAY-TO-YYYYDDD', 'E', 'EXP', 'EXP10', 'FACTORIAL',
    'FRACTION-PART', 'INTEGER', 'INTEGER-OF-DATE', 'INTEGER-OF-DAY', 'INTEGER-PART', 'LENGTH', 'LOG', 'LOG10',
    'LOWER-CASE', 'MAX', 'MEAN', 'MEDIAN', 'MIDRANGE', 'MIN', 'MOD', 'NUMVAL',
    'NUMVAL-C', 'ORD', 'ORD-MAX', 'ORD-MIN', 'PI', 'PRESENT-VALUE', 'RANDOM', 'RANGE',
    'REM', 'REVERSE', 'SIGN', 'SIN', 'SQRT', 'STANDARD-DEVIATION', 'SUM', 'TAN',
    'TRIM', 'UPPER-CASE', 'VARIANCE', 'WHEN-COMPILED', 'YEAR-TO-YYYY', 'CONCATENATE', 'SUBSTITUTE', 'SUBSTITUTE-CASE',
    'NUMVAL-F', 'TEST-NUMVAL', 'TEST-DATE-YYYYMMDD', 'TEST-DAY-YYYYDDD', 'SECONDS-PAST-MIDNIGHT', 'BYTE-LENGTH', 'HEX-OF', 'STORED-CHAR-LENGTH',
    'TRIML', 'TRIMR', 'INTEGER-OF-FORMATTED-DATE', 'FORMATTED-CURRENT-DATE', 'SECONDS-FROM-FORMATTED-TIME', 'HIGHEST-ALGEBRAIC', 'LOWEST-ALGEBRAIC', 'MODULE-ID',
    'CURRENCY-SYMBOL', 'EXCEPTION-STATUS', 'EXCEPTION-FILE', 'EXCEPTION-LOCATION', 'EXCEPTION-STATEMENT', 'LOCALE-DATE', 'LOCALE-TIME', 'NATIONAL-OF',
    'DISPLAY-OF', 'ABS-VALUE', 'CBRT', 'ROUND', 'TRUNC', 'CEILING', 'FLOOR', 'ATAN2',
    'POW', 'HYPOT', 'DEG', 'RAD');
  FnKinds : Array[1..FN_COUNT] Of String[8] = (
    'Nn', 'Nn', 'Nnn', 'Nn', 'Nn', 'Xn', 'Nn', 'X',
    'Nn', 'Nnn?n?', 'Nn', 'Nnn?n?', 'N', 'Nn', 'Nn', 'Nn',
    'Nn', 'Nn', 'Nn', 'Nn', 'Nn', 'Na', 'Nn', 'Nn',
    'Xx', 'Ma*', 'Nn*', 'Nn*', 'Nn*', 'Ma*', 'Nnn', 'Nx',
    'Nxx?', 'Nx', 'Na*', 'Na*', 'N', 'Nnn*', 'Nn?', 'Nn*',
    'Nnn', 'Xx', 'Nn', 'Nn', 'Nn', 'Nn*', 'Nn*', 'Nn',
    'Xx', 'Xx', 'Nn*', 'X', 'Nnn?n?', 'Xx*', 'Xxx*', 'Xxx*',
    'Nx', 'Nx', 'Nn', 'Nn', 'N', 'Na', 'Xx', 'Na',
    'Xx', 'Xx', 'Nxx', 'Xx', 'Nxx', 'Na', 'Na', 'X',
    'X', 'X', 'X', 'X', 'X', 'Xx', 'Xx', 'Xx',
    'Xx', 'Nn', 'Nn', 'Nnn?', 'Nnn?', 'Nn', 'Nn', 'Nnn',
    'Nnn', 'Nnn', 'Nn', 'Nn');

Function FnIndex(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  FnIndex := 0;
  For I := 1 To FN_COUNT Do If FnNames[I] = Nm Then Begin FnIndex := I; Exit; End;
End;

{ un argument quelconque : alphanumerique si c'est une donnee non numerique }
Function ArgIsAlnum : Boolean;
Var K, T : LongInt; R : TRef; SaveP : LongInt; SaveLen : LongInt; Q : TQuals; Amb : Boolean; It : LongInt;
Begin
  ArgIsAlnum := False;
  If QK = CK_STR Then Begin ArgIsAlnum := Not IsArithOpK(QKAt(QP + 1)); Exit; End;
  If QIs('FUNCTION') Then
  Begin
    K := FnIndex(QTextAt(QP + 1));
    ArgIsAlnum := (K > 0) And (FnKinds[K][1] = 'X');
    Exit;
  End;
  If (QK = CK_WORD) And Not IsFigWord Then
  Begin
    It := FindData(QText, Q, 0, Amb);
    If (It > 0) And Not ItemIsNum(It) And Not Items^[It]^.IsConst Then ArgIsAlnum := True;
    If (It > 0) And Items^[It]^.IsConst And (QKAt(Items^[It]^.ValTok) = CK_STR) Then ArgIsAlnum := True;
  End;
End;

{ FUNCTION nom [(arguments)] ; resultat numerique : sur la pile (RK_NUMX) ; alphanumerique : temporaire }
Function ParseFunction(Var R : TRef) : Boolean;
Var Fi, NA, K, Mn, I : LongInt; Nm, Kd, TA, TL : String; A : TRef; Alnum, Rep : Boolean; ArgK : Char;
  St, Ln, Tot : String;
Begin
  ParseFunction := True;
  RefInit(R);
  R.Tok := QP;
  QNext;
  Nm := QText;
  Fi := FnIndex(Nm);
  If Fi = 0 Then
  Begin
    QErr('fonction intrins' + #138 + 'que inconnue : ' + Nm);
    QNext;
    If QK = CK_LPAR Then
    Begin
      K := 1; QNext;
      While (K > 0) And (QK <> CK_EOF) And (QK <> CK_DOT) Do Begin If QK = CK_LPAR Then Inc(K) Else If QK = CK_RPAR Then Dec(K); QNext; End;
    End;
    E('CbPushI(0);');
    R.Kind := RK_NUMX; R.IsNum := True;
    Exit;
  End;
  QNext;
  Kd := FnKinds[Fi];
  NA := 0;
  Alnum := Kd[1] = 'X';
  { MAX / MIN : alphanumerique si le premier argument l'est }
  If Kd[1] = 'M' Then
  Begin
    Alnum := (QK = CK_LPAR) And False;
    If QK = CK_LPAR Then
    Begin
      QNext;
      Alnum := ArgIsAlnum;
      Dec(QP);
    End;
  End;
  If QK = CK_LPAR Then
  Begin
    QNext;
    K := 2;
    While (QK <> CK_RPAR) And (QK <> CK_EOF) And (QK <> CK_DOT) Do
    Begin
      If K <= Length(Kd) Then ArgK := Kd[K] Else ArgK := ' ';
      If (ArgK = '*') Or (ArgK = '?') Then Begin ArgK := Kd[K - 1]; End
      Else If (K <= Length(Kd)) Then Inc(K);
      While (K <= Length(Kd)) And ((Kd[K] = '?')) Do Inc(K);
      If ArgK = ' ' Then
      Begin
        If (K <= Length(Kd) + 1) And (Length(Kd) >= 2) And (Kd[Length(Kd)] = '*') Then ArgK := Kd[Length(Kd) - 1]
        Else Begin QErr('trop d''arguments pour FUNCTION ' + Nm); ArgK := 'a'; End;
      End;
      { TRIM(x LEADING|TRAILING) }
      If ((Fi = FnIndex('TRIM'))) And (QIs('LEADING') Or QIs('TRAILING')) Then
      Begin
        If QIs('LEADING') Then E('CbPushI(1);CbArgN;') Else E('CbPushI(2);CbArgN;');
        Inc(NA);
        QNext;
        Continue;
      End;
      If (ArgK = 'a') Then
      Begin
        If ArgIsAlnum Then ArgK := 'x' Else ArgK := 'n';
        If Kd[1] = 'M' Then If Alnum Then ArgK := 'x' Else ArgK := 'n';
      End;
      If ArgK = 'x' Then
      Begin
        If ParseOperand(A, True) Then
        Begin
          If A.Kind = RK_NUMX Then E('CbArgN;')
          Else E('CbArgX(' + OpText(A) + ');');
        End;
      End
      Else
      Begin
        { argument numerique : expression }
        If (Nm = 'LENGTH') Or (Nm = 'BYTE-LENGTH') Or (Nm = 'HIGHEST-ALGEBRAIC') Or (Nm = 'LOWEST-ALGEBRAIC') Then
        Begin
          If ParseOperand(A, True) Then
          Begin
            If A.Kind = RK_NUMX Then E('CbArgN;') Else E('CbArgX(' + OpText(A) + ');');
          End;
        End
        Else
        Begin
          ArithExpr;
          E('CbArgN;');
        End;
      End;
      Inc(NA);
    End;
    QExpK(CK_RPAR, ')');
  End;
  { nombre d'arguments minimal }
  Mn := 0;
  For I := 2 To Length(Kd) Do
    If (Kd[I] In ['n', 'x', 'a']) And Not ((I < Length(Kd)) And (Kd[I + 1] = '?')) Then Inc(Mn);
  If NA < Mn Then QErrAt(R.Tok, 'arguments manquants pour FUNCTION ' + Nm + ' (' + IStr(Mn) + ' attendu(s))');
  If (Pos('*', Kd) = 0) And (NA > Length(Kd) - 1) Then QErrAt(R.Tok, 'trop d''arguments pour FUNCTION ' + Nm);
  If (Nm = 'WHEN-COMPILED') Then
  Begin
    R.Kind := RK_LIT; R.Addr := KP(PoolAdd(CompDate)); R.Len := IStr(Length(CompDate)); R.Desc := CAT_X;
    R.ConstLen := Length(CompDate);
  End
  Else If Alnum Then
  Begin
    TA := NewTmpA; TL := NewTmpL;
    E('CbFX(' + IStr(Fi) + ',' + IStr(NA) + ',' + TA + ',' + TL + ');');
    R.Kind := RK_TMP; R.Addr := TA; R.Len := TL; R.Desc := CAT_X;
  End
  Else
  Begin
    E('CbFN(' + IStr(Fi) + ',' + IStr(NA) + ');');
    R.Kind := RK_NUMX; R.IsNum := True;
  End;
  { reference partielle sur le resultat }
  If (QK = CK_LPAR) And (R.Kind = RK_TMP) Then
  Begin
    QNext;
    St := IntExpr;
    QExpK(CK_COLON, ':');
    If QK = CK_RPAR Then Ln := '-1' Else Ln := IntExpr;
    QExpK(CK_RPAR, ')');
    Tot := R.Len;
    R.Addr := R.Addr + '+CbRMo(' + St + ',' + Tot + ')';
    R.Len := 'CbRMl(' + St + ',' + Ln + ',' + Tot + ')';
  End;
End;

{ operande ou expression : R.Kind = RK_NUMX si la valeur est sur la pile }
Procedure OperandOrExpr(Var R : TRef);
Var T0, L0 : LongInt;
Begin
  T0 := QP; L0 := GB.Len;
  If (QK = CK_LPAR) Or (QK = CK_PLUS) Or (QK = CK_MINUS) Then
  Begin
    RefInit(R);
    R.Tok := T0;
    ArithExpr;
    R.Kind := RK_NUMX; R.IsNum := True;
    Exit;
  End;
  If ParseOperand(R, True) Then
  Begin
    If IsArithOpK(QK) Then
    Begin
      { expression : relue depuis le debut (le code deja produit est retire) }
      QP := T0;
      GB.Len := L0;
      RefInit(R);
      R.Tok := T0;
      ArithExpr;
      R.Kind := RK_NUMX; R.IsNum := True;
    End;
  End;
End;

{ ---------------- conditions ---------------- }

Type
  TSubj = Record
    IsArith : Boolean;
    Slot : LongInt;
    Ref : TRef;
  End;

Var
  AbValid : Boolean;
  AbSubj : TSubj;
  AbOp : String[4];

Function NegOp(Const Op : String) : String;
Begin
  If Op = '=' Then NegOp := '#'
  Else If Op = '#' Then NegOp := '='
  Else If Op = '<' Then NegOp := '>='
  Else If Op = '>' Then NegOp := '<='
  Else If Op = '<=' Then NegOp := '>'
  Else NegOp := '<';
End;

Function FlipOp(Const Op : String) : String;
Begin
  If Op = '<' Then FlipOp := '>'
  Else If Op = '>' Then FlipOp := '<'
  Else If Op = '<=' Then FlipOp := '>='
  Else If Op = '>=' Then FlipOp := '<='
  Else FlipOp := Op;
End;

{ operateur de relation ; ne consomme rien s'il n'y en a pas }
Function ParseRelOp(Var Op : String) : Boolean;
Var I, K : LongInt; Neg : Boolean;
Begin
  ParseRelOp := False;
  I := QP; Neg := False;
  If QIsAt(I, 'IS') Then Inc(I);
  If QIsAt(I, 'NOT') Then Begin Neg := True; Inc(I); End;
  K := QKAt(I);
  Op := '';
  Case K Of
    CK_EQ : Begin Op := '='; Inc(I); End;
    CK_LT : Begin Op := '<'; Inc(I); End;
    CK_GT : Begin Op := '>'; Inc(I); End;
    CK_LE : Begin Op := '<='; Inc(I); End;
    CK_GE : Begin Op := '>='; Inc(I); End;
    CK_NE : Begin Op := '#'; Inc(I); End;
    CK_WORD :
      Begin
        If QIsAt(I, 'EQUAL') Or QIsAt(I, 'EQUALS') Or QIsAt(I, 'EQ') Then
        Begin
          Op := '='; Inc(I);
          If QIsAt(I, 'TO') Then Inc(I);
        End
        Else If QIsAt(I, 'GREATER') Or QIsAt(I, 'LESS') Or QIsAt(I, 'GT') Or QIsAt(I, 'LT') Then
        Begin
          If QIsAt(I, 'GREATER') Or QIsAt(I, 'GT') Then Op := '>' Else Op := '<';
          Inc(I);
          If QIsAt(I, 'THAN') Then Inc(I);
          If QIsAt(I, 'OR') And QIsAt(I + 1, 'EQUAL') Then
          Begin
            Op := Op + '=';
            Inc(I, 2);
            If QIsAt(I, 'TO') Then Inc(I);
          End;
        End
        Else If QIsAt(I, 'GE') Then Begin Op := '>='; Inc(I); End
        Else If QIsAt(I, 'LE') Then Begin Op := '<='; Inc(I); End
        Else If QIsAt(I, 'NE') Then Begin Op := '#'; Inc(I); End;
      End;
  End;
  If Op = '' Then Exit;
  If Neg Then Op := NegOp(Op);
  QP := I;
  ParseRelOp := True;
End;

Function RelOpAhead : Boolean;
Var S : String; P : LongInt; R : Boolean;
Begin
  P := QP;
  R := ParseRelOp(S);
  QP := P;
  RelOpAhead := R;
End;

{ un TRef pour le litteral du jeton T (valeurs des 88) }
Procedure LitRefAt(T : LongInt; Var R : TRef);
Var Sv : LongInt;
Begin
  Sv := QP;
  QP := T;
  RefInit(R);
  R.Tok := T;
  If QK = CK_NUM Then NumLitRef(R, QText)
  Else If QK = CK_STR Then StrLitRef(R, T)
  Else If QIs('ALL') Then ParseFig(R)
  Else If Not ParseFig(R) Then QErrAt(T, 'litt' + #130 + 'ral attendu');
  QP := Sv;
End;

{ test d'un nom de condition (88) : R designe l'article parent }
Procedure EmitCond88(Var R : TRef);
Var P : PCItem; K : LongInt; V1, V2 : TRef; Op : String;
Begin
  P := Items^[R.Cond];
  Op := OpText(R);
  If P^.V88Cnt > 1 Then EC('(');
  For K := 0 To P^.V88Cnt - 1 Do
  Begin
    If K > 0 Then EC(' OR ');
    LitRefAt(V88Lo^[P^.V88First + K], V1);
    If V88Hi^[P^.V88First + K] >= 0 Then
    Begin
      LitRefAt(V88Hi^[P^.V88First + K], V2);
      EC('((CbCmp(' + Op + ',' + OpText(V1) + ')>=0) AND (CbCmp(' + Op + ',' + OpText(V2) + ')<=0))');
    End
    Else EC('(CbCmp(' + Op + ',' + OpText(V1) + ')=0)');
  End;
  If P^.V88Cnt > 1 Then EC(')');
End;

Procedure PushSubj(Var S : TSubj);
Begin
  If S.IsArith Then E('CbLoad(' + IStr(S.Slot) + ');')
  Else
  Begin
    If Not S.Ref.IsNum And Not (S.Ref.Desc = CAT_FIGZ) Then QErrAt(S.Ref.Tok, 'comparaison d''une donn' + #130 + 'e non num' + #130 + 'rique avec une expression');
    PushRef(S.Ref);
  End;
End;

Procedure EmitRel(Var S : TSubj; Const Op : String; Var O : TRef);
Var T : String;
Begin
  If (Not S.IsArith) And (O.Kind <> RK_NUMX) Then
  Begin
    EC('(CbCmp(' + OpText(S.Ref) + ',' + OpText(O) + ')' + Op + '0)');
    Exit;
  End;
  T := NewTmpI;
  If O.Kind = RK_NUMX Then
  Begin
    PushSubj(S);
    E(T + ':=CbCmpTop();');
    EC('(' + T + FlipOp(Op) + '0)');
  End
  Else
  Begin
    PushSubj(S);
    If Not O.IsNum And (O.Desc <> CAT_FIGZ) Then QErrAt(O.Tok, 'comparaison d''une expression avec une donn' + #130 + 'e non num' + #130 + 'rique');
    If O.Desc = CAT_FIGZ Then E('CbPushI(0);') Else PushRef(O);
    E(T + ':=CbCmpTop();');
    EC('(' + T + Op + '0)');
  End;
End;

Function ClassWordAhead : Boolean;
Var I : LongInt; K : LongInt; W : String;
Begin
  I := QP;
  If QIsAt(I, 'IS') Then Inc(I);
  If QIsAt(I, 'NOT') Then Inc(I);
  ClassWordAhead := False;
  If QKAt(I) <> CK_WORD Then Exit;
  W := QTextAt(I);
  If (W = 'NUMERIC') Or (W = 'ALPHABETIC') Or (W = 'ALPHABETIC-LOWER') Or (W = 'ALPHABETIC-UPPER') Or
    (W = 'POSITIVE') Or (W = 'NEGATIVE') Or (W = 'ZERO') Or (W = 'OMITTED') Then ClassWordAhead := True
  Else
    For K := 1 To Progs[CurProg]^.ClassN Do
      If Progs[CurProg]^.ClassName[K] = W Then ClassWordAhead := True;
End;

{ condition de classe ou de signe sur le sujet S }
Procedure ClassCond(Var S : TSubj);
Var Neg : Boolean; W, T, Lits : String; K, C, J : LongInt; R : TRef;
Begin
  QOpt('IS');
  Neg := QAcc('NOT');
  W := QText;
  QNext;
  If Neg Then EC('NOT ');
  If (W = 'POSITIVE') Or (W = 'NEGATIVE') Or (W = 'ZERO') Then
  Begin
    If S.IsArith Or (S.Ref.Kind = RK_NUMX) Then
    Begin
      T := NewTmpI;
      If S.IsArith Then E('CbLoad(' + IStr(S.Slot) + ');');
      E(T + ':=CbSgn();');
    End
    Else
    Begin
      If Not S.Ref.IsNum Then QErrAt(S.Ref.Tok, 'condition de signe sur une donn' + #130 + 'e non num' + #130 + 'rique');
      T := 'CbSign(' + OpText(S.Ref) + ')';
    End;
    If W = 'POSITIVE' Then EC('(' + T + '>0)')
    Else If W = 'NEGATIVE' Then EC('(' + T + '<0)')
    Else EC('(' + T + '=0)');
    Exit;
  End;
  If S.IsArith Or (S.Ref.Kind = RK_NUMX) Then
  Begin
    QErrAt(S.Ref.Tok, 'condition de classe sur une expression');
    EC('FALSE');
    Exit;
  End;
  If W = 'NUMERIC' Then EC('CbIsNum(' + OpText(S.Ref) + ')')
  Else If W = 'ALPHABETIC' Then EC('CbIsAlpha(' + OpText(S.Ref) + ',0)')
  Else If W = 'ALPHABETIC-LOWER' Then EC('CbIsAlpha(' + OpText(S.Ref) + ',1)')
  Else If W = 'ALPHABETIC-UPPER' Then EC('CbIsAlpha(' + OpText(S.Ref) + ',2)')
  Else If W = 'OMITTED' Then EC('(' + S.Ref.Addr + '=NIL)')
  Else
  Begin
    { classe definie par SPECIAL-NAMES : paires (debut, fin) dans la reserve }
    Lits := '';
    For K := 1 To Progs[CurProg]^.ClassN Do
      If Progs[CurProg]^.ClassName[K] = W Then
      Begin
        J := Progs[CurProg]^.ClassTok[K];
        While (QKAt(J) In [CK_STR, CK_NUM]) Or QIsAt(J, 'THRU') Or QIsAt(J, 'THROUGH') Or QIsAt(J, 'ALSO') Do
        Begin
          If QKAt(J) In [CK_STR, CK_NUM] Then
          Begin
            If QKAt(J) = CK_NUM Then
            Begin
              C := QIntAt(J) - 1;
              If C < 0 Then C := 0;
              W := Chr(C);
            End
            Else W := QTextAt(J);
            If QIsAt(J + 1, 'THRU') Or QIsAt(J + 1, 'THROUGH') Then
            Begin
              If QKAt(J + 2) = CK_NUM Then Begin C := QIntAt(J + 2) - 1; If C < 0 Then C := 0; Lits := Lits + W[1] + Chr(C); End
              Else Lits := Lits + W[1] + Copy(QTextAt(J + 2), 1, 1);
              Inc(J, 3);
            End
            Else
            Begin
              For C := 1 To Length(W) Do Lits := Lits + W[C] + W[C];
              Inc(J);
            End;
          End
          Else Inc(J);
        End;
      End;
    If Lits = '' Then Lits := ' ' + ' ';
    EC('CbIsClass(' + OpText(S.Ref) + ',' + KP(PoolAdd(Lits)) + ',' + IStr(Length(Lits) Div 2) + ')');
  End;
End;

Procedure CondOr; Forward;

{ '(' commence-t-il une condition (et non une expression arithmetique) ? }
Function ParenIsCond : Boolean;
Var I, D, K : LongInt;
Begin
  ParenIsCond := True;
  I := QP + 1; D := 1;
  While (D > 0) And (QKAt(I) <> CK_EOF) And (QKAt(I) <> CK_DOT) Do
  Begin
    K := QKAt(I);
    If K = CK_LPAR Then Inc(D) Else If K = CK_RPAR Then Dec(D);
    Inc(I);
  End;
  { apres la parenthese : operateur arithmetique ou de relation -> expression }
  K := QKAt(I);
  If IsArithOpK(K) Or (K In [CK_EQ, CK_LT, CK_GT, CK_LE, CK_GE, CK_NE]) Then ParenIsCond := False
  Else If QIsAt(I, 'IS') Or QIsAt(I, 'EQUAL') Or QIsAt(I, 'GREATER') Or QIsAt(I, 'LESS') Or QIsAt(I, 'POSITIVE') Or QIsAt(I, 'NEGATIVE') Then ParenIsCond := False
  Else If QIsAt(I, 'NOT') And Not (QIsAt(I + 1, 'AND') Or QIsAt(I + 1, 'OR')) Then ParenIsCond := False;
End;

Procedure CondPrimary;
Var S : TSubj; O : TRef; Op : String;
Begin
  If QIs('NOT') And Not (AbValid And RelOpAhead) Then
  Begin
    QNext;
    EC('NOT ');
    CondPrimary;
    Exit;
  End;
  If (QK = CK_LPAR) And ParenIsCond Then
  Begin
    QNext;
    EC('(');
    CondOr;
    EC(')');
    QExpK(CK_RPAR, ')');
    Exit;
  End;
  { forme abregee : operateur puis objet }
  If AbValid And RelOpAhead Then
  Begin
    ParseRelOp(Op);
    AbOp := Op;
    OperandOrExpr(O);
    EmitRel(AbSubj, Op, O);
    Exit;
  End;
  If QIs('TRUE') Then Begin QNext; EC('TRUE'); Exit; End;
  If QIs('FALSE') Then Begin QNext; EC('FALSE'); Exit; End;
  S.IsArith := False; S.Slot := 0;
  OperandOrExpr(S.Ref);
  If S.Ref.Kind = RK_NUMX Then
  Begin
    S.IsArith := True;
    S.Slot := SlotTop;
    Inc(SlotTop);
    If SlotTop > 60 Then QErrAt(S.Ref.Tok, 'condition trop complexe');
    E('CbSave(' + IStr(S.Slot) + ');');
  End;
  If (S.Ref.Cond <> 0) And Not RelOpAhead And Not ClassWordAhead Then
  Begin
    EmitCond88(S.Ref);
    Exit;
  End;
  If ClassWordAhead And Not RelOpAhead Then
  Begin
    ClassCond(S);
    Exit;
  End;
  If RelOpAhead Then
  Begin
    ParseRelOp(Op);
    OperandOrExpr(O);
    EmitRel(S, Op, O);
    AbValid := True;
    AbSubj := S;
    AbOp := Op;
    Exit;
  End;
  If AbValid Then
  Begin
    { objet d'une relation abregee : A = 1 OR 2 }
    If S.IsArith Then
    Begin
      { l'objet est dans un emplacement : le recharger }
      E('CbLoad(' + IStr(S.Slot) + ');');
      S.Ref.Kind := RK_NUMX;
    End;
    EmitRel(AbSubj, AbOp, S.Ref);
    Exit;
  End;
  QErrAt(S.Ref.Tok, 'condition attendue');
  EC('FALSE');
End;

Procedure CondAnd;
Begin
  CondPrimary;
  While QIs('AND') Do
  Begin
    QNext;
    EC(' AND ');
    CondPrimary;
  End;
End;

Procedure CondOr;
Begin
  CondAnd;
  While QIs('OR') Do
  Begin
    QNext;
    EC(' OR ');
    CondAnd;
  End;
End;

{ condition complete : le texte est rendu dans T (tampon) }
Procedure GenCond(Var T : TBuf);
Begin
  CondPush;
  AbValid := False;
  CondOr;
  AbValid := False;
  CondPop(T);
End;
{ ==================================================================== }
{ Partie C4 - Instructions de la PROCEDURE DIVISION                    }
{ ==================================================================== }
{ Chaque paragraphe devient une procedure Modula-2 P<k>_<j> ; un       }
{ PERFORM appelle R<k>(debut, fin) qui execute les paragraphes de la   }
{ plage (avec les GO TO : Gt := numero ; RETURN). Les PERFORM en ligne }
{ sont des LOOP (EXIT PERFORM : drapeau puis EXIT), les conditions des }
{ IF, les EVALUATE des IF emboites. EXIT PROGRAM et GOBACK levent le   }
{ drapeau X<k> que chaque appel de R<k> verifie.                       }
{ ==================================================================== }

Var
  InlineDepth : LongInt;
  XpVar : Array[0..63] Of String[8];   { drapeau EXIT PERFORM de chaque PERFORM en ligne }
  SentWrap : Boolean;
  SentInline : LongInt;
  CurPara : LongInt;

Procedure StmtList; Forward;

{ copie d'un tampon dans GB (le tampon reste) }
Procedure EBufCopy(Var S : TBuf);
Var I : LongInt;
Begin
  BufNeed(GB, S.Len);
  For I := 0 To S.Len - 1 Do GB.P^[GB.Len + I] := S.P^[I];
  Inc(GB.Len, S.Len);
End;

{ tampon "instructions #1 condition" : instructions puis IF cond THEN EXIT END }
Procedure EmitPreCond(Var S : TBuf; ExitIfTrue : Boolean);
Var I, K : LongInt;
Begin
  K := -1;
  For I := 0 To S.Len - 1 Do If S.P^[I] = 1 Then Begin K := I; Break; End;
  For I := 0 To K - 1 Do BufB(GB, S.P^[I]);
  E('IF ');
  For I := K + 1 To S.Len - 1 Do BufB(GB, S.P^[I]);
  EL(' THEN EXIT END;');
End;

Function IsStmtVerb : Boolean;
Var W : String;
Begin
  IsStmtVerb := False;
  If QK <> CK_WORD Then Exit;
  W := QText;
  IsStmtVerb := IsVerb(W) Or (W = 'NOT') Or (W = 'AT') Or (W = 'INVALID') Or (W = 'EOP') Or (W = 'END-OF-PAGE');
End;

{ debut d'instruction (verbe qui n'est pas un END-xxx) }
Function IsStmtStart : Boolean;
Begin
  IsStmtStart := IsVerb(QText) And (Copy(QText, 1, 4) <> 'END-') And Not QIs('ELSE') And Not QIs('WHEN');
End;

Function PgS : String;
Begin
  PgS := IStr(CurProg);
End;

{ ---------------- noms de paragraphes ---------------- }

Function FindPara(Const Nm, Sec : String) : LongInt;
Var I, R, Cnt : LongInt;
Begin
  FindPara := 0;
  R := 0; Cnt := 0;
  For I := Progs[CurProg]^.ParaFirst To Progs[CurProg]^.ParaLast Do
    If Paras[I]^.Name = Nm Then
    Begin
      If Sec <> '' Then
      Begin
        If (Paras[I]^.Sect > 0) And (Paras[Paras[I]^.Sect]^.Name = Sec) Then Begin FindPara := I; Exit; End;
      End
      Else
      Begin
        { sans qualification : la section en cours d'abord }
        If (CurPara > 0) And (Paras[I]^.Sect = Paras[CurPara]^.Sect) And Not Paras[I]^.IsSect Then Begin FindPara := I; Exit; End;
        If R = 0 Then R := I;
        Inc(Cnt);
      End;
    End;
  FindPara := R;
End;

{ nom de procedure (paragraphe ou section) ; rend l'indice dans Paras }
Function ParseProcName : LongInt;
Var Nm, Sc : String; P : LongInt;
Begin
  ParseProcName := 0;
  If (QK <> CK_WORD) And (QK <> CK_NUM) Then
  Begin
    QErr('nom de paragraphe attendu au lieu de ' + QTokDesc(QP));
    Exit;
  End;
  Nm := QText;
  QNext;
  Sc := '';
  If (QIs('OF') Or QIs('IN')) And (QKAt(QP + 1) = CK_WORD) Then
  Begin
    QNext; Sc := QText; QNext;
  End;
  P := FindPara(Nm, Sc);
  If P = 0 Then QErrAt(QP - 1, 'paragraphe ou section inconnu : ' + Nm)
  Else Paras[P]^.Used := True;
  ParseProcName := P;
End;

Function IsProcNameAhead : Boolean;
Begin
  IsProcNameAhead := False;
  If Not (QK In [CK_WORD, CK_NUM]) Then Exit;
  If QK = CK_NUM Then
  Begin
    IsProcNameAhead := (FindPara(QText, '') > 0) And Not QIsAt(QP + 1, 'TIMES');
    Exit;
  End;
  IsProcNameAhead := FindPara(QText, '') > 0;
End;

Function ParaNum(P : LongInt) : LongInt;
Begin
  ParaNum := Paras[P]^.Num;
End;

{ plage d'un PERFORM : premier et dernier numeros }
Procedure PerformRange(P1, P2 : LongInt; Var A, B : LongInt);
Begin
  A := 0; B := 0;
  If P1 = 0 Then Exit;
  A := ParaNum(P1);
  If P2 = 0 Then P2 := P1;
  If Paras[P2]^.IsSect Then B := ParaNum(Paras[P2]^.Last) Else B := ParaNum(P2);
  If B < A Then QErr('plage de PERFORM incorrecte (THRU avant le d' + #130 + 'but)');
End;

Procedure CallRange(A, B : LongInt);
Begin
  EL('R' + PgS + '(' + IStr(A) + ',' + IStr(B) + ');IF X' + PgS + ' THEN RETURN END;');
End;

{ ---------------- phrases conditionnelles ---------------- }

{ [NOT] ON SIZE ERROR, [NOT] AT END... : rend True si la phrase est presente }
Function PhraseIs(Const W1, W2 : String) : Boolean;
Var I : LongInt;
Begin
  I := QP;
  If QIsAt(I, 'ON') Or QIsAt(I, 'AT') Then Inc(I);
  If W2 = '' Then PhraseIs := QIsAt(I, W1)
  Else PhraseIs := QIsAt(I, W1) And QIsAt(I + 1, W2);
End;

Procedure SkipPhrase(N : LongInt);
Begin
  If QIs('ON') Or QIs('AT') Then QNext;
  While N > 0 Do Begin QNext; Dec(N); End;
End;

Function NotPhraseIs(Const W1, W2 : String) : Boolean;
Var I : LongInt;
Begin
  NotPhraseIs := False;
  If Not QIs('NOT') Then Exit;
  I := QP + 1;
  If QIsAt(I, 'ON') Or QIsAt(I, 'AT') Then Inc(I);
  If W2 = '' Then NotPhraseIs := QIsAt(I, W1)
  Else NotPhraseIs := QIsAt(I, W1) And QIsAt(I + 1, W2);
End;

{ code d'une liste d'instructions dans un tampon separe }
Procedure SubList(Var T : TBuf);
Var Save : TBuf;
Begin
  Save := GB;
  BufInit(GB);
  StmtList;
  T := GB;
  GB := Save;
End;

Procedure EndVerb(Const W : String);
Begin
  If QIs(W) Then QNext;
End;

{ phrases [NOT] <W1 W2> : genere IF Cnd THEN ... ELSE ... END }
Procedure GenPhrases(Const W1, W2 : String; Const CondYes, CondNo : String; Nw : LongInt);
Var Y, N : TBuf; HasY, HasN : Boolean;
Begin
  BufInit(Y); BufInit(N);
  HasY := False; HasN := False;
  If PhraseIs(W1, W2) Then
  Begin
    SkipPhrase(Nw);
    SubList(Y);
    HasY := True;
  End;
  If NotPhraseIs(W1, W2) Then
  Begin
    QNext;
    SkipPhrase(Nw);
    SubList(N);
    HasN := True;
  End;
  If HasY Then
  Begin
    EL('IF ' + CondYes + ' THEN');
    EBuf(Y);
    If HasN Then Begin EL('ELSIF ' + CondNo + ' THEN'); EBuf(N); End;
    EL('END;');
  End
  Else If HasN Then
  Begin
    EL('IF ' + CondNo + ' THEN');
    EBuf(N);
    EL('END;');
  End;
End;

{ ---------------- arrondi ---------------- }

Function ParseRounded : LongInt;
Begin
  ParseRounded := 0;
  If QAcc('ROUNDED') Then
  Begin
    ParseRounded := 1;
    If QAcc('MODE') Then
    Begin
      QOpt('IS');
      If QAcc('AWAY-FROM-ZERO') Then ParseRounded := 4
      Else If QAcc('NEAREST-AWAY-FROM-ZERO') Then ParseRounded := 1
      Else If QAcc('NEAREST-EVEN') Then ParseRounded := 2
      Else If QAcc('NEAREST-TOWARD-ZERO') Then ParseRounded := 3
      Else If QAcc('TOWARD-GREATER') Then ParseRounded := 5
      Else If QAcc('TOWARD-LESSER') Then ParseRounded := 6
      Else If QAcc('TRUNCATION') Then ParseRounded := 7
      Else If QAcc('PROHIBITED') Then ParseRounded := 0
      Else QErr('mode d''arrondi inconnu');
    End;
  End;
End;

{ ---------------- MOVE ---------------- }

Procedure GenMoveCorr(S, D : TRef; Var Cnt : LongInt; IsAdd, IsSub : Boolean; Md : LongInt);
Var C1, C2 : LongInt; S2, D2 : TRef; Dlt : LongInt;
Begin
  C1 := Items^[S.Item]^.FirstChild;
  While C1 <> 0 Do
  Begin
    If (Items^[C1]^.Name <> '') And (Items^[C1]^.RedefTok < 0) And (Items^[C1]^.Occ = 0) And (Items^[C1]^.Level <> 88) And (Items^[C1]^.Level <> 66) Then
    Begin
      C2 := Items^[D.Item]^.FirstChild;
      While C2 <> 0 Do
      Begin
        If (Items^[C2]^.Name = Items^[C1]^.Name) And (Items^[C2]^.RedefTok < 0) And (Items^[C2]^.Occ = 0) And (Items^[C2]^.Level <> 88) Then
        Begin
          S2 := S; D2 := D;
          S2.Item := C1; D2.Item := C2;
          S2.Addr := S.Addr + '+' + IStr(Items^[C1]^.Ofs - Items^[S.Item]^.Ofs);
          D2.Addr := D.Addr + '+' + IStr(Items^[C2]^.Ofs - Items^[D.Item]^.Ofs);
          S2.Len := IStr(Items^[C1]^.Size); D2.Len := IStr(Items^[C2]^.Size);
          S2.Desc := Items^[C1]^.Desc; D2.Desc := Items^[C2]^.Desc;
          If Items^[C1]^.IsGroup And Items^[C2]^.IsGroup Then GenMoveCorr(S2, D2, Cnt, IsAdd, IsSub, Md)
          Else If Not Items^[C1]^.IsGroup Or Not Items^[C2]^.IsGroup Then
          Begin
            If IsAdd Or IsSub Then
            Begin
              If ItemIsNum(C1) And ItemIsNum(C2) Then
              Begin
                E('CbPush(' + OpText(D2) + ');CbPush(' + OpText(S2) + ');');
                If IsAdd Then E('CbAdd;') Else E('CbSub;');
                EL('CbPop(' + OpText(D2) + ',' + IStr(Md) + ');');
                Inc(Cnt);
              End;
            End
            Else
            Begin
              EL('CbMove(' + OpText(S2) + ',' + OpText(D2) + ');');
              Inc(Cnt);
            End;
          End;
          Break;
        End;
        C2 := Items^[C2]^.NextSib;
      End;
    End;
    C1 := Items^[C1]^.NextSib;
  End;
End;

Procedure StMove;
Var S, D : TRef; Corr : Boolean; N, Cnt : LongInt; Num : Boolean;
Begin
  QNext;
  Corr := QAcc('CORRESPONDING') Or QAcc('CORR');
  If Not ParseOperand(S, True) Then Exit;
  QExp('TO');
  Num := S.Kind = RK_NUMX;
  N := 0;
  While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('END-MOVE') Do
  Begin
    If N > 0 Then If Num Then E('');
    If Not ParseTarget(D) Then Break;
    Inc(N);
    If Corr Then
    Begin
      If (S.Kind <> RK_ITEM) Or Not Items^[S.Item]^.IsGroup Or Not Items^[D.Item]^.IsGroup Then
        QErrAt(D.Tok, 'MOVE CORRESPONDING demande deux groupes')
      Else
      Begin
        Cnt := 0;
        GenMoveCorr(S, D, Cnt, False, False, 0);
        If Cnt = 0 Then QWarnAt(D.Tok, 'MOVE CORRESPONDING : aucun article correspondant');
      End;
    End
    Else If Num Then
    Begin
      If Not ((QK = CK_WORD) And Not IsStmtVerb And Not QIs('END-MOVE')) Then EL('CbPop(' + OpText(D) + ',0);')
      Else EL('CbDup;CbPop(' + OpText(D) + ',0);');
    End
    Else EL('CbMove(' + OpText(S) + ',' + OpText(D) + ');');
  End;
  If N = 0 Then QErr('destination attendue apr' + #138 + 's TO');
End;

{ ---------------- DISPLAY / ACCEPT ---------------- }

Procedure StDisplay;
Var R : TRef; Dev, NoAdv : LongInt; Any : Boolean;
Begin
  QNext;
  Dev := 1; NoAdv := 0; Any := False;
  While Not (IsStmtVerb Or (QK = CK_DOT) Or (QK = CK_EOF) Or QIs('UPON') Or QIs('WITH') Or QIs('NO') Or QIs('END-DISPLAY') Or
    QIs('ELSE') Or QIs('WHEN') Or QIs('END-IF') Or QIs('AT') Or QIs('LINE') Or QIs('COLUMN') Or QIs('COL') Or QIs('NOT') Or QIs('ON') Or QIs('END-PERFORM') Or QIs('END-EVALUATE')) Do
  Begin
    If Not ParseOperand(R, True) Then Begin QNext; Continue; End;
    Any := True;
    If R.IsLitNum Then EL('CbDisp(' + KP(PoolAdd(QTextAt(R.Tok))) + ',' + IStr(Length(QTextAt(R.Tok))) + ',0);')
    Else If R.Kind = RK_NUMX Then EL('CbDispN;')
    Else If R.Cond <> 0 Then QErrAt(R.Tok, 'nom de condition dans DISPLAY')
    Else EL('CbDisp(' + OpText(R) + ');');
  End;
  If Not Any Then QErr('DISPLAY sans op' + #130 + 'rande');
  While True Do
  Begin
    If QAcc('UPON') Then
    Begin
      If QIs('SYSERR') Or QIs('STDERR') Then Dev := 2
      Else If QIs('ENVIRONMENT-NAME') Then Dev := 3
      Else If QIs('ENVIRONMENT-VALUE') Then Dev := 4
      Else If QIs('ARGUMENT-NUMBER') Then Dev := 5
      Else If QIs('COMMAND-LINE') Then Dev := 6
      Else Dev := 1;
      QNext;
    End
    Else If QIs('WITH') Or QIs('NO') Then
    Begin
      QOpt('WITH');
      QExp('NO');
      QExp('ADVANCING');
      NoAdv := 1;
    End
    Else If QIs('AT') Or QIs('LINE') Or QIs('COLUMN') Or QIs('COL') Then
    Begin
      { position a l'ecran : ignoree }
      QWarnAt(QP, 'position d''affichage ignor' + #130 + 'e');
      QAcc('AT');
      While QIs('LINE') Or QIs('COLUMN') Or QIs('COL') Or QIs('NUMBER') Or (QK = CK_NUM) Or ((QK = CK_WORD) And Not IsStmtVerb And Not QIs('UPON') And Not QIs('WITH') And Not QIs('END-DISPLAY')) Do QNext;
    End
    Else Break;
  End;
  EL('CbDispEnd(' + IStr(Dev) + ',' + IStr(NoAdv) + ');');
  If PhraseIs('EXCEPTION', '') Or NotPhraseIs('EXCEPTION', '') Then GenPhrases('EXCEPTION', '', 'FALSE', 'TRUE', 1);
  EndVerb('END-DISPLAY');
End;

Procedure StAccept;
Var R, Nm : TRef; What : LongInt; Tv : String; Ex : Boolean;
Begin
  QNext;
  If Not ParseTarget(R) Then Exit;
  What := 0;
  Nm.Addr := 'NIL'; Nm.Len := '0'; Nm.Desc := 0;
  If QAcc('FROM') Then
  Begin
    If QIs('DATE') Then Begin QNext; What := 1; If QAcc('YYYYMMDD') Then What := 11; End
    Else If QIs('DAY') Then Begin QNext; What := 2; If QAcc('YYYYDDD') Then What := 12; End
    Else If QAcc('DAY-OF-WEEK') Then What := 3
    Else If QAcc('TIME') Then What := 4
    Else If QAcc('COMMAND-LINE') Then What := 5
    Else If QAcc('ARGUMENT-NUMBER') Then What := 6
    Else If QAcc('ARGUMENT-VALUE') Then What := 7
    Else If QAcc('ENVIRONMENT-VALUE') Then What := 8
    Else If QAcc('ENVIRONMENT') Then
    Begin
      What := 9;
      ParseOperand(Nm, True);
    End
    Else If QIs('CONSOLE') Or QIs('SYSIN') Or QIs('STDIN') Or QIs('KEYBOARD') Then Begin QNext; What := 0; End
    Else If QAcc('EXCEPTION') Then Begin QOpt('STATUS'); What := 10; End
    Else If QAcc('ESCAPE') Then Begin QOpt('KEY'); What := 13; End
    Else If QK = CK_WORD Then Begin QNext; What := 0; End;
  End;
  If QIs('AT') Or QIs('LINE') Or QIs('COLUMN') Then
  Begin
    QWarnAt(QP, 'position de saisie ignor' + #130 + 'e');
    While QIs('AT') Or QIs('LINE') Or QIs('COLUMN') Or QIs('COL') Or QIs('NUMBER') Or (QK = CK_NUM) Do QNext;
  End;
  Ex := PhraseIs('EXCEPTION', '') Or NotPhraseIs('EXCEPTION', '');
  If Ex Then
  Begin
    Tv := NewTmpI;
    EL(Tv + ':=CbAccept(' + OpText(R) + ',' + IStr(What) + ',' + OpText(Nm) + ');');
    GenPhrases('EXCEPTION', '', '(' + Tv + '#0)', '(' + Tv + '=0)', 1);
  End
  Else EL('CbAcc(' + OpText(R) + ',' + IStr(What) + ',' + OpText(Nm) + ');');
  EndVerb('END-ACCEPT');
End;

{ ---------------- arithmetique ---------------- }

Type
  TTarget = Record
    R : TRef;
    Md : LongInt;
  End;

Var
  Tg : Array[1..64] Of TTarget;
  TgN : LongInt;

Procedure ParseTargets(Rounding : Boolean);
Begin
  TgN := 0;
  While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('GIVING') And Not QIs('ON') And Not QIs('NOT') And Not QIs('SIZE') And
    Not QIs('REMAINDER') And Not QIs('END-ADD') And Not QIs('END-SUBTRACT') And Not QIs('END-MULTIPLY') And Not QIs('END-DIVIDE') And Not QIs('END-COMPUTE') Do
  Begin
    If TgN >= 64 Then Begin QErr('trop de destinations'); Exit; End;
    Inc(TgN);
    If Not ParseTarget(Tg[TgN].R) Then Exit;
    If (Tg[TgN].R.Item > 0) And Not Tg[TgN].R.IsNum And Not (Items^[Tg[TgN].R.Item]^.Cat = CAT_NE) Then
      QErrAt(Tg[TgN].R.Tok, 'destination non num' + #130 + 'rique : ' + ItemName(Tg[TgN].R.Item));
    Tg[TgN].Md := 0;
    If Rounding Then Tg[TgN].Md := ParseRounded;
  End;
End;

Function SizePhrase : Boolean;
Begin
  SizePhrase := PhraseIs('SIZE', 'ERROR') Or NotPhraseIs('SIZE', 'ERROR');
End;

{ fin d'une instruction arithmetique : ON SIZE ERROR }
Procedure ArithEnd(HasSz : Boolean; Const EndW : String);
Begin
  If HasSz Then GenPhrases('SIZE', 'ERROR', 'CbSzErr()', 'NOT CbSzErr()', 2);
  EndVerb(EndW);
End;

Function SzFlag(HasSz : Boolean) : LongInt;
Begin
  If HasSz Then SzFlag := 16 Else SzFlag := 0;
End;

{ resultat (sur la pile) range dans toutes les destinations Tg }
Procedure StoreTargets(Op : LongInt; Sz : LongInt);
Var I : LongInt;
Begin
  { Op : 0 range ; 1 ajoute (dest + v) ; 2 retranche (dest - v) ; 3 multiplie ; 4 divise (dest / v) }
  For I := 1 To TgN Do
  Begin
    If I < TgN Then E('CbDup;');
    Case Op Of
      1 : E('CbPush(' + OpText(Tg[I].R) + ');CbAdd;');
      2 : E('CbPush(' + OpText(Tg[I].R) + ');CbSubR;');
      3 : E('CbPush(' + OpText(Tg[I].R) + ');CbMul;');
      4 : E('CbPush(' + OpText(Tg[I].R) + ');CbDivR;');
    End;
    EL('CbPop(' + OpText(Tg[I].R) + ',' + IStr(Tg[I].Md + Sz) + ');');
  End;
End;

{ suite d'operandes additionnes (ADD a b c, SUBTRACT a b) }
Function SumOperands : LongInt;
Var R : TRef; N : LongInt;
Begin
  N := 0;
  While Not (QIs('TO') Or QIs('FROM') Or QIs('GIVING') Or (QK = CK_DOT) Or (QK = CK_EOF) Or IsStmtVerb) Do
  Begin
    If Not ParseOperand(R, True) Then Begin QNext; Continue; End;
    If Not R.IsNum And Not (R.Desc = CAT_FIGZ) Then QErrAt(R.Tok, 'op' + #130 + 'rande non num' + #130 + 'rique');
    If R.Desc = CAT_FIGZ Then E('CbPushI(0);') Else PushRef(R);
    If N > 0 Then E('CbAdd;');
    Inc(N);
  End;
  If N = 0 Then QErr('op' + #130 + 'rande attendu');
  SumOperands := N;
End;

Procedure StAddSub(IsAdd : Boolean);
Var Corr, HasSz : Boolean; S, D : TRef; N, Cnt, Md, P0 : LongInt; EndW : String; Gv : Boolean;
Begin
  QNext;
  If IsAdd Then EndW := 'END-ADD' Else EndW := 'END-SUBTRACT';
  Corr := QAcc('CORRESPONDING') Or QAcc('CORR');
  If Corr Then
  Begin
    ParseRef(S, True);
    If IsAdd Then QExp('TO') Else QExp('FROM');
    ParseTarget(D);
    Md := ParseRounded;
    HasSz := SizePhrase;
    If HasSz Then EL('CbSzClr;');
    Cnt := 0;
    If (S.Item > 0) And (D.Item > 0) Then GenMoveCorr(S, D, Cnt, IsAdd, Not IsAdd, Md + SzFlag(HasSz));
    ArithEnd(HasSz, EndW);
    Exit;
  End;
  P0 := GB.Len;
  { le code de la somme est produit apres CbSzClr : on garde sa place }
  E('');
  N := SumOperands;
  Gv := False;
  If IsAdd Then
  Begin
    If QAcc('TO') Then
    Begin
      Begin
        { ADD a TO b GIVING c : b fait partie de la somme }
        ParseTargets(True);
        If QAcc('GIVING') Then
        Begin
          { les "destinations" lues sont des operandes }
          For Cnt := 1 To TgN Do E('CbPush(' + OpText(Tg[Cnt].R) + ');CbAdd;');
          ParseTargets(True);
          Gv := True;
        End
        Else
        Begin
          { relire avec ROUNDED }
          Cnt := TgN;
        End;
      End;
    End
    Else If QAcc('GIVING') Then
    Begin
      ParseTargets(True);
      Gv := True;
    End
    Else QErr('TO ou GIVING attendu');
  End
  Else
  Begin
    QExp('FROM');
    If QIsAt(QP + 1, 'GIVING') Or (Pos('GIVING', '') > 0) Then;
    ParseTargets(True);
    If QAcc('GIVING') Then
    Begin
      If TgN <> 1 Then QErr('un seul op' + #130 + 'rande avant GIVING');
      { minuende : Tg[1] - somme }
      E('CbPush(' + OpText(Tg[1].R) + ');CbSubR;');
      ParseTargets(True);
      Gv := True;
    End;
  End;
  HasSz := SizePhrase;
  If HasSz Then
  Begin
    { CbSzClr avant le calcul }
    GB.Len := GB.Len;
    E('');
  End;
  If Not Gv And IsAdd Then
  Begin
    { ADD a TO b c : ROUNDED lu par ParseTargets(False) ? on relit les arrondis }
  End;
  If HasSz Then EL('CbSzClr;');
  If Gv Then StoreTargets(0, SzFlag(HasSz))
  Else If IsAdd Then StoreTargets(1, SzFlag(HasSz))
  Else StoreTargets(2, SzFlag(HasSz));
  ArithEnd(HasSz, EndW);
End;

Procedure StMultiply;
Var A : TRef; HasSz, Gv : Boolean; I : LongInt;
Begin
  QNext;
  If Not ParseOperand(A, True) Then Exit;
  PushRef(A);
  QExp('BY');
  ParseTargets(True);
  Gv := False;
  If QAcc('GIVING') Then
  Begin
    If TgN <> 1 Then QErr('un seul op' + #130 + 'rande avant GIVING');
    E('CbPush(' + OpText(Tg[1].R) + ');CbMul;');
    ParseTargets(True);
    Gv := True;
  End;
  HasSz := SizePhrase;
  If HasSz Then EL('CbSzClr;');
  If Gv Then StoreTargets(0, SzFlag(HasSz)) Else StoreTargets(3, SzFlag(HasSz));
  ArithEnd(HasSz, 'END-MULTIPLY');
End;

Function GivingAhead : Boolean;
Var I : LongInt;
Begin
  GivingAhead := False;
  I := QP;
  While Not (QKAt(I) In [CK_DOT, CK_EOF]) Do
  Begin
    If QIsAt(I, 'GIVING') Then Begin GivingAhead := True; Exit; End;
    If (QKAt(I) = CK_WORD) And IsVerb(QTextAt(I)) Then Exit;
    Inc(I);
  End;
End;

Procedure StDivide;
Var A, B, Rm : TRef; HasSz, Into, HasRem : Boolean; I : LongInt; Op1 : TTarget;
Begin
  QNext;
  If Not ParseOperand(A, True) Then Exit;
  Into := QIs('INTO');
  If Not (QAcc('INTO') Or QAcc('BY')) Then QErr('INTO ou BY attendu');
  HasRem := False;
  If Into And Not GivingAhead Then
  Begin
    { DIVIDE a INTO b c ... (sans GIVING) }
    ParseTargets(True);
    If QIs('GIVING') Then QErr('GIVING inattendu');
    HasSz := SizePhrase;
    If HasSz Then EL('CbSzClr;');
    For I := 1 To TgN Do
    Begin
      E('CbPush(' + OpText(Tg[I].R) + ');');
      PushRef(A);
      EL('CbDiv;CbPop(' + OpText(Tg[I].R) + ',' + IStr(Tg[I].Md + SzFlag(HasSz)) + ');');
    End;
    ArithEnd(HasSz, 'END-DIVIDE');
    Exit;
  End;
  If Not ParseOperand(B, True) Then Exit;
  QExp('GIVING');
  ParseTargets(True);
  HasRem := QAcc('REMAINDER');
  If HasRem Then
  Begin
    ParseTarget(Rm);
    If TgN <> 1 Then QErr('REMAINDER demande une seule destination');
  End;
  HasSz := SizePhrase;
  If HasSz Then EL('CbSzClr;');
  If Into Then Begin PushRef(B); PushRef(A); End Else Begin PushRef(A); PushRef(B); End;
  If HasRem Then
    EL('CbDivRem(' + OpText(Tg[1].R) + ',' + IStr(Tg[1].Md + SzFlag(HasSz)) + ',' + OpText(Rm) + ');')
  Else
  Begin
    EL('CbDiv;');
    StoreTargets(0, SzFlag(HasSz));
  End;
  ArithEnd(HasSz, 'END-DIVIDE');
End;

Procedure StCompute;
Var HasSz : Boolean; P0 : LongInt; Expr : TBuf; I : LongInt;
Begin
  QNext;
  ParseTargets(True);
  If TgN = 0 Then QErr('destination attendue apr' + #138 + 's COMPUTE');
  If Not (QK = CK_EQ) And Not QIs('EQUAL') Then QErr('= attendu');
  QNext;
  { le calcul est produit dans un tampon : CbSzClr doit le preceder }
  P0 := GB.Len;
  ArithExpr;
  HasSz := SizePhrase;
  If HasSz Then
  Begin
    BufInit(Expr);
    For I := P0 To GB.Len - 1 Do BufB(Expr, GB.P^[I]);
    GB.Len := P0;
    EL('CbSzClr;');
    EBuf(Expr);
  End;
  StoreTargets(0, SzFlag(HasSz));
  ArithEnd(HasSz, 'END-COMPUTE');
End;

{ ---------------- IF / EVALUATE ---------------- }

Procedure StIf;
Var T : TBuf; S0 : LongInt;
Begin
  QNext;
  S0 := SlotTop;
  GenCond(T);
  SlotTop := S0;
  QOpt('THEN');
  E('IF '); EBuf(T); EL(' THEN');
  If QIs('NEXT') And QIsAt(QP + 1, 'SENTENCE') Then
  Begin
    QNext; QNext;
    If SentWrap Then EL('EXIT;') Else QErrAt(QP - 1, 'NEXT SENTENCE non permis ici');
  End
  Else StmtList;
  If QAcc('ELSE') Then
  Begin
    EL('ELSE');
    If QIs('NEXT') And QIsAt(QP + 1, 'SENTENCE') Then
    Begin
      QNext; QNext;
      If SentWrap Then EL('EXIT;') Else QErrAt(QP - 1, 'NEXT SENTENCE non permis ici');
    End
    Else StmtList;
  End;
  EL('END;');
  EndVerb('END-IF');
End;

Const
  ES_VALUE = 0; ES_TRUE = 1; ES_FALSE = 2; ES_BOOL = 3;

Type
  TEvSubj = Record
    Kind : LongInt;
    S : TSubj;
    BVar : String[8];
  End;

{ une condition commence-t-elle ici (sujet d'EVALUATE) ? }
Function SubjIsCond : Boolean;
Var Sv, L0, T0 : LongInt; R : TRef; Res : Boolean; Ti, Ta, Tl : LongInt;
Begin
  Sv := QP; L0 := GB.Len; Ti := TmpI; Ta := TmpA; Tl := TmpL;
  Inc(Suppress);
  Res := False;
  If QIs('NOT') Then Res := True
  Else
  Begin
    OperandOrExpr(R);
    If RelOpAhead Or ClassWordAhead Then Res := True
    Else If (R.Cond <> 0) Then Res := True;
  End;
  Dec(Suppress);
  QP := Sv; GB.Len := L0; TmpI := Ti; TmpA := Ta; TmpL := Tl;
  SubjIsCond := Res;
End;

Procedure StEvaluate;
Var
  Subj : Array[1..16] Of TEvSubj;
  NS, I, Opened, S0, K : LongInt;
  T : TBuf;
  O, O2 : TRef;
  Neg, First, AnyW : Boolean;
  Op : String;
Begin
  QNext;
  S0 := SlotTop;
  NS := 0;
  Repeat
    If NS >= 16 Then Begin QErr('trop de sujets dans EVALUATE'); Break; End;
    Inc(NS);
    Subj[NS].Kind := ES_VALUE;
    Subj[NS].S.IsArith := False;
    If QIs('TRUE') Then Begin Subj[NS].Kind := ES_TRUE; QNext; End
    Else If QIs('FALSE') Then Begin Subj[NS].Kind := ES_FALSE; QNext; End
    Else If SubjIsCond Then
    Begin
      Subj[NS].Kind := ES_BOOL;
      Subj[NS].BVar := NewTmpI;
      GenCond(T);
      E('IF '); EBuf(T); EL(' THEN ' + Subj[NS].BVar + ':=1 ELSE ' + Subj[NS].BVar + ':=0 END;');
    End
    Else
    Begin
      OperandOrExpr(Subj[NS].S.Ref);
      If Subj[NS].S.Ref.Kind = RK_NUMX Then
      Begin
        Subj[NS].S.IsArith := True;
        Subj[NS].S.Slot := SlotTop;
        Inc(SlotTop);
        EL('CbSave(' + IStr(Subj[NS].S.Slot) + ');');
      End;
    End;
  Until Not QAcc('ALSO');
  Opened := 0;
  AnyW := False;
  While QIs('WHEN') Do
  Begin
    AnyW := True;
    If QIsAt(QP + 1, 'OTHER') Then
    Begin
      QNext; QNext;
      If Opened > 0 Then EL('ELSE') Else EL('IF TRUE THEN');
      If Opened = 0 Then Inc(Opened);
      StmtList;
      Break;
    End;
    { une ou plusieurs lignes WHEN (OU) }
    CondPush;
    First := True;
    While QIs('WHEN') And Not QIsAt(QP + 1, 'OTHER') Do
    Begin
      QNext;
      If Not First Then EC(' OR ');
      First := False;
      EC('(');
      For I := 1 To NS Do
      Begin
        If I > 1 Then Begin QExp('ALSO'); EC(' AND '); End;
        If QAcc('ANY') Then Begin EC('TRUE'); Continue; End;
        Case Subj[I].Kind Of
          ES_TRUE, ES_FALSE, ES_BOOL :
            Begin
              If QIs('TRUE') Then
              Begin
                QNext;
                If Subj[I].Kind = ES_TRUE Then EC('TRUE') Else If Subj[I].Kind = ES_FALSE Then EC('FALSE')
                Else EC('(' + Subj[I].BVar + '=1)');
              End
              Else If QIs('FALSE') Then
              Begin
                QNext;
                If Subj[I].Kind = ES_TRUE Then EC('FALSE') Else If Subj[I].Kind = ES_FALSE Then EC('TRUE')
                Else EC('(' + Subj[I].BVar + '=0)');
              End
              Else
              Begin
                If Subj[I].Kind = ES_FALSE Then EC('NOT ')
                Else If Subj[I].Kind = ES_BOOL Then EC('(' + Subj[I].BVar + '=1)=');
                EC('(');
                AbValid := False;
                CondOr;
                AbValid := False;
                EC(')');
              End;
            End;
        Else
          Begin
            Neg := QAcc('NOT');
            If Neg Then EC('NOT ');
            If ParseRelOp(Op) Then
            Begin
              { extension : WHEN > 5 }
              OperandOrExpr(O);
              EmitRel(Subj[I].S, Op, O);
            End
            Else
            Begin
              OperandOrExpr(O);
              If QIs('THRU') Or QIs('THROUGH') Then
              Begin
                QNext;
                EC('(');
                EmitRel(Subj[I].S, '>=', O);
                EC(' AND ');
                OperandOrExpr(O2);
                EmitRel(Subj[I].S, '<=', O2);
                EC(')');
              End
              Else
              Begin
                If O.Cond <> 0 Then QErrAt(O.Tok, 'nom de condition comme objet d''une valeur');
                EmitRel(Subj[I].S, '=', O);
              End;
            End;
          End;
        End;
      End;
      EC(')');
    End;
    CondPop(T);
    If Opened > 0 Then EL('ELSE');
    E('IF '); EBuf(T); EL(' THEN');
    Inc(Opened);
    StmtList;
  End;
  If Not AnyW Then QErr('WHEN attendu');
  For I := 1 To Opened Do EL('END;');
  SlotTop := S0;
  EndVerb('END-EVALUATE');
End;

{ ---------------- PERFORM ---------------- }

Procedure SetFrom(Var Id, Fr : TRef);
Begin
  If Fr.Kind = RK_NUMX Then EL('CbPop(' + OpText(Id) + ',0);')
  Else If Fr.LitIsInt Then EL('CbPushI(' + IStr(Fr.LitInt) + ');CbPop(' + OpText(Id) + ',0);')
  Else EL('CbPush(' + OpText(Fr) + ');CbPop(' + OpText(Id) + ',0);');
End;

Procedure IncBy(Var Id, By : TRef; Const BySlot : String);
Begin
  If By.LitIsInt Then EL('CbPush(' + OpText(Id) + ');CbPushI(' + IStr(By.LitInt) + ');CbAdd;CbPop(' + OpText(Id) + ',0);')
  Else If BySlot <> '' Then EL('CbPush(' + OpText(Id) + ');CbLoad(' + BySlot + ');CbAdd;CbPop(' + OpText(Id) + ',0);')
  Else EL('CbPush(' + OpText(Id) + ');CbPush(' + OpText(By) + ');CbAdd;CbPop(' + OpText(Id) + ',0);');
End;

Procedure StPerform;
Var
  P1, P2, A, B, I, NV, S0 : LongInt;
  InLn, TestAfter : Boolean;
  Body, CondT : TBuf;
  Cnt : TRef;
  Tv, Xp : String;
  VId, VFrom, VBy : Array[1..8] Of TRef;
  VCond : Array[1..8] Of TBuf;
  VPre : Array[1..8] Of TBuf;
  Save : TBuf;
  Mode : LongInt;   { 0 une fois, 1 TIMES, 2 UNTIL, 3 VARYING }
Begin
  QNext;
  P1 := 0; P2 := 0; InLn := True;
  If IsProcNameAhead And Not (QIsAt(QP + 1, 'TIMES')) Then
  Begin
    InLn := False;
    P1 := ParseProcName;
    If QAcc('THRU') Or QAcc('THROUGH') Then P2 := ParseProcName;
    PerformRange(P1, P2, A, B);
  End;
  { corps : appel de la plage ou instructions en ligne }
  BufInit(Body);
  Mode := 0;
  TestAfter := False;
  NV := 0;
  S0 := SlotTop;
  Inc(InlineDepth);
  Xp := NewTmpI;
  XpVar[InlineDepth And 63] := Xp;
  { phrase de repetition }
  If QIs('WITH') Or QIs('TEST') Then
  Begin
    QOpt('WITH'); QExp('TEST');
    If QAcc('AFTER') Then TestAfter := True Else QExp('BEFORE');
  End;
  If QIs('UNTIL') Then
  Begin
    QNext;
    Mode := 2;
    Save := GB; BufInit(GB);
    If QAcc('EXIT') Then
    Begin
      CondPush; EC('FALSE'); CondPop(VCond[1]);
    End
    Else GenCond(VCond[1]);
    VPre[1] := GB; GB := Save;
  End
  Else If QIs('VARYING') Then
  Begin
    Mode := 3;
    QNext;
    Repeat
      If NV >= 8 Then Begin QErr('trop de phrases AFTER'); Break; End;
      Inc(NV);
      ParseTarget(VId[NV]);
      QExp('FROM');
      Save := GB; BufInit(GB);
      OperandOrExpr(VFrom[NV]);
      VPre[NV] := GB; GB := Save;
      { la valeur de depart est calculee a chaque reprise : son code est garde }
      If VFrom[NV].Kind = RK_NUMX Then
      Begin
        { garde le code de calcul pour la reinitialisation }
      End;
      If QAcc('BY') Then
      Begin
        Save := GB; BufInit(GB);
        OperandOrExpr(VBy[NV]);
        If VBy[NV].Kind = RK_NUMX Then
        Begin
          VBy[NV].Tok := SlotTop;
          EL('CbSave(' + IStr(SlotTop) + ');');
          Inc(SlotTop);
        End;
        BufAppend(Save, GB);
        GB := Save;
      End
      Else
      Begin
        RefInit(VBy[NV]);
        NumLitRef(VBy[NV], '1');
      End;
      QExp('UNTIL');
      Save := GB; BufInit(GB);
      GenCond(VCond[NV]);
      { les instructions de la condition sont gardees avec la condition }
      CondPush;
      BufAppend(CondB, GB);
      CondPop(Body);
      GB := Save;
      { Body sert ici de tampon : instructions de la condition NV }
      VFrom[NV].CondAddr := '';
      { on range les instructions de la condition dans VCond : texte "pre|cond" }
      CondPush;
      BufAppend(CondB, Body);
      BufB(CondB, 1);
      BufAppend(CondB, VCond[NV]);
      CondPop(VCond[NV]);
      BufInit(Body);
    Until Not QAcc('AFTER');
  End
  Else If Not InLn Or (QK <> CK_WORD) Or Not IsStmtVerb Then
  Begin
    { n TIMES }
    If (QK = CK_NUM) Or ((QK = CK_WORD) And QIsAt(QP + 1, 'TIMES')) Or ((QK = CK_WORD) And Not IsStmtVerb And Not QIs('END-PERFORM')) Then
    Begin
      If ParseOperand(Cnt, True) Then
      Begin
        QExp('TIMES');
        Mode := 1;
      End;
    End;
  End;
  { corps }
  If InLn Then
  Begin
    Save := GB; BufInit(GB);
    StmtList;
    Body := GB; GB := Save;
    QExp('END-PERFORM');
  End
  Else
  Begin
    Save := GB; BufInit(GB);
    CallRange(A, B);
    Body := GB; GB := Save;
  End;
  EL(Xp + ':=0;');
  Case Mode Of
    0 :
      Begin
        If InLn Then
        Begin
          EL('LOOP');
          EBuf(Body);
          EL('EXIT END;');
        End
        Else EBuf(Body);
      End;
    1 :
      Begin
        Tv := NewTmpI;
        If Cnt.Kind = RK_NUMX Then EL(Tv + ':=CbPopInt();')
        Else If Cnt.LitIsInt Then EL(Tv + ':=' + IStr(Cnt.LitInt) + ';')
        Else EL(Tv + ':=CbInt(' + OpText(Cnt) + ');');
        EL('LOOP IF ' + Tv + '<=0 THEN EXIT END; DEC(' + Tv + ');');
        EL('LOOP');
        EBuf(Body);
        EL('EXIT END; IF ' + Xp + '#0 THEN EXIT END;');
        EL('END;');
      End;
    2 :
      Begin
        EL('LOOP');
        If Not TestAfter Then
        Begin
          EBuf(VPre[1]);
          E('IF '); EBuf(VCond[1]); EL(' THEN EXIT END;');
          EL('LOOP');
          EBuf(Body);
          EL('EXIT END; IF ' + Xp + '#0 THEN EXIT END;');
        End
        Else
        Begin
          EL('LOOP');
          EBuf(Body);
          EL('EXIT END; IF ' + Xp + '#0 THEN EXIT END;');
          EBuf(VPre[1]);
          E('IF '); EBuf(VCond[1]); EL(' THEN EXIT END;');
        End;
        EL('END;');
      End;
    3 :
      Begin
        { valeurs de depart }
        For I := 1 To NV Do
        Begin
          EBufCopy(VPre[I]);
          SetFrom(VId[I], VFrom[I]);
        End;
        For I := 1 To NV Do
        Begin
          EL('LOOP');
          If Not TestAfter Then EmitPreCond(VCond[I], True);
        End;
        EL('LOOP');
        EBuf(Body);
        EL('EXIT END; IF ' + Xp + '#0 THEN EXIT END;');
        For I := NV DownTo 1 Do
        Begin
          If TestAfter Then EmitPreCond(VCond[I], True);
          If VBy[I].Kind = RK_NUMX Then IncBy(VId[I], VBy[I], IStr(VBy[I].Tok)) Else IncBy(VId[I], VBy[I], '');
          EL('END;');
          EL('IF ' + Xp + '#0 THEN EXIT END;');
          If I > 1 Then
          Begin
            { reinitialisation de la variable interne avant d'augmenter l'externe }
            EBufCopy(VPre[I]);
            SetFrom(VId[I], VFrom[I]);
          End;
        End;
        { la derniere ligne "IF xp THEN EXIT" est hors de toute boucle : retiree }
        GB.Len := GB.Len - Length('IF ' + Xp + '#0 THEN EXIT END;') - 1;
      End;
  End;
  Dec(InlineDepth);
  SlotTop := S0;
End;

{ ---------------- GO TO, EXIT, STOP, GOBACK ---------------- }

Procedure StGo;
Var P, N, I : LongInt; T : Array[1..64] Of LongInt; R : TRef; Tv : String;
Begin
  QNext;
  QOpt('TO');
  N := 0;
  While IsProcNameAhead And (N < 64) Do
  Begin
    Inc(N);
    T[N] := ParseProcName;
  End;
  If N = 0 Then Begin QErr('nom de paragraphe attendu apr' + #138 + 's GO TO'); Exit; End;
  If QAcc('DEPENDING') Then
  Begin
    QOpt('ON');
    If ParseOperand(R, True) Then
    Begin
      Tv := NewTmpI;
      If R.Kind = RK_NUMX Then EL(Tv + ':=CbPopInt();') Else EL(Tv + ':=CbInt(' + OpText(R) + ');');
      For I := 1 To N Do
      Begin
        If I = 1 Then E('IF ') Else E('ELSIF ');
        If T[I] > 0 Then EL(Tv + '=' + IStr(I) + ' THEN Gt:=' + IStr(ParaNum(T[I])) + ';RETURN')
        Else EL(Tv + '=' + IStr(I) + ' THEN');
      End;
      EL('END;');
    End;
  End
  Else
  Begin
    If N > 1 Then QErr('plusieurs paragraphes sans DEPENDING ON');
    If T[1] > 0 Then EL('Gt:=' + IStr(ParaNum(T[1])) + ';RETURN;');
  End;
End;

Procedure StExit;
Var Ls : LongInt;
Begin
  QNext;
  If QAcc('PROGRAM') Or QAcc('FUNCTION') Then
  Begin
    If QAcc('RETURNING') Then Begin QWarnAt(QP, 'EXIT PROGRAM RETURNING ignor' + #130); QNext; End;
    EL('X' + PgS + ':=TRUE;RETURN;');
  End
  Else If QAcc('PARAGRAPH') Then EL('RETURN;')
  Else If QAcc('SECTION') Then
  Begin
    If (CurPara > 0) And (Paras[CurPara]^.Sect > 0) Then
    Begin
      Ls := Paras[Paras[CurPara]^.Sect]^.Last;
      If Ls = 0 Then Ls := Paras[CurPara]^.Sect;
      EL('Gt:=-' + IStr(ParaNum(Ls)) + ';RETURN;');
    End
    Else EL('RETURN;');
  End
  Else If QAcc('PERFORM') Then
  Begin
    If InlineDepth <= 0 Then QErrAt(QP - 1, 'EXIT PERFORM hors d''un PERFORM en ligne')
    Else If QAcc('CYCLE') Then EL('EXIT;')
    Else EL(XpVar[InlineDepth And 63] + ':=1;EXIT;');
  End;
  { EXIT seul : sans effet }
End;

Procedure StStop;
Var R : TRef;
Begin
  QNext;
  If QAcc('RUN') Then
  Begin
    If QAcc('RETURNING') Or QAcc('GIVING') Then
    Begin
      OperandOrExpr(R);
      If R.Kind <> RK_NUMX Then PushRef(R);
      EL('CbPop(CbSp,4,' + IStr(CAT_N Or (9 Shl 5) Or (128 Shl 11) Or DF_SIGNED Or DF_NOTRUNC) + ',0);');
    End
    Else If QAcc('WITH') Then
    Begin
      If QAcc('ERROR') Then EL('CbPushI(1);CbPop(CbSp,4,' + IStr(CAT_N Or (9 Shl 5) Or (128 Shl 11) Or DF_SIGNED Or DF_NOTRUNC) + ',0);')
      Else QExp('NORMAL');
      QOpt('STATUS');
      If (QK = CK_NUM) Or ((QK = CK_WORD) And Not IsStmtVerb) Then ParseOperand(R, True);
    End;
    EL('CbStopRun;');
  End
  Else If (QK = CK_STR) Or (QK = CK_NUM) Or IsFigWord Then
  Begin
    { STOP litteral : affiche et attend une ligne }
    ParseOperand(R, True);
    EL('CbDisp(' + OpText(R) + ');CbDispEnd(1,0);CbPause;');
  End
  Else QErr('RUN attendu apr' + #138 + 's STOP');
End;

Procedure StGoback;
Var R : TRef;
Begin
  QNext;
  If QAcc('RETURNING') Or QAcc('GIVING') Then
  Begin
    OperandOrExpr(R);
    If R.Kind <> RK_NUMX Then PushRef(R);
    EL('CbPop(CbSp,4,' + IStr(CAT_N Or (9 Shl 5) Or (128 Shl 11) Or DF_SIGNED Or DF_NOTRUNC) + ',0);');
  End;
  EL('X' + PgS + ':=TRUE;RETURN;');
End;

{ ---------------- INITIALIZE (et valeurs initiales) ---------------- }

Type
  TInitRepl = Record
    N : LongInt;
    Cat : Array[1..8] Of LongInt;    { 1 alphabetique, 2 alphanumerique, 3 numerique, 4 alnum edite, 5 num edite }
    Val : Array[1..8] Of TRef;
  End;

Const
  IM_VALUE = 1; IM_DEFAULT = 2; IM_FILLER = 4; IM_TOP = 8;

Function InitCatOf(It : LongInt) : LongInt;
Begin
  Case Items^[It]^.Cat Of
    CAT_A : InitCatOf := 1;
    CAT_X : InitCatOf := 2;
    CAT_XE : InitCatOf := 4;
    CAT_NE : InitCatOf := 5;
    CAT_IDX, CAT_PTR : InitCatOf := 0;
  Else
    InitCatOf := 3;
  End;
End;

Procedure GenInit(It : LongInt; Const Base : String; Mode : LongInt; Var RP : TInitRepl);
Var P : PCItem; C, K : LongInt; V : TRef; Ti, Ta, Op : String; Done : Boolean;
Begin
  P := Items^[It];
  If (P^.Level = 88) Or (P^.Level = 66) Or P^.IsConst Then Exit;
  If (Mode And IM_TOP = 0) And (P^.RedefTok >= 0) Then Exit;
  If (Mode And IM_TOP = 0) And P^.IsFiller And (Mode And IM_FILLER = 0) Then Exit;
  If (P^.Occ > 0) And (Mode And IM_TOP = 0) Then
  Begin
    Ti := NewTmpI; Ta := NewTmpA;
    EL('FOR ' + Ti + ':=0 TO ' + IStr(P^.Occ - 1) + ' DO ' + Ta + ':=' + Base + '+' + Ti + '*' + IStr(P^.Size) + ';');
    GenInit(It, Ta, (Mode Or IM_TOP) Or 16, RP);
    EL('END;');
    Exit;
  End;
  Mode := Mode And Not (IM_TOP Or 16);
  Op := Base + ',' + IStr(P^.Size) + ',' + IStr(P^.Desc);
  { VALUE }
  If (Mode And IM_VALUE <> 0) And (P^.ValTok >= 0) Then
  Begin
    LitRefAt(P^.ValTok, V);
    If P^.IsGroup Then Op := Base + ',' + IStr(P^.Size) + ',' + IStr(CAT_X);
    EL('CbMove(' + OpText(V) + ',' + Op + ');');
    Exit;
  End;
  If P^.IsGroup Then
  Begin
    C := P^.FirstChild;
    While C <> 0 Do
    Begin
      If Items^[C]^.Level <> 88 Then
      Begin
        If Items^[C]^.Ofs = P^.Ofs Then GenInit(C, Base, Mode, RP)
        Else GenInit(C, Base + '+' + IStr(Items^[C]^.Ofs - P^.Ofs), Mode, RP);
      End;
      C := Items^[C]^.NextSib;
    End;
    Exit;
  End;
  Done := False;
  For K := 1 To RP.N Do
    If (Not Done) And (RP.Cat[K] = InitCatOf(It)) Then
    Begin
      EL('CbMove(' + OpText(RP.Val[K]) + ',' + Op + ');');
      Done := True;
    End;
  If Not Done And (Mode And IM_DEFAULT <> 0) Then
    If (RP.N = 0) Or (Mode And 32 <> 0) Then EL('CbInitItem(' + Op + ');');
End;

Procedure StInitialize;
Var R : TRef; RP : TInitRepl; Mode, K, Cat, N, I : LongInt; Lst : Array[1..32] Of TRef; Cnt : LongInt;
Begin
  QNext;
  Cnt := 0;
  AllowNoSub := True;
  While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('REPLACING') And Not QIs('WITH') And Not QIs('ALL') And Not QIs('THEN') And Not QIs('TO') And Not QIs('DEFAULT') And Not QIs('FILLER') And Not QIs('END-INITIALIZE') Do
  Begin
    If Cnt >= 32 Then Break;
    Inc(Cnt);
    ParseTarget(Lst[Cnt]);
  End;
  AllowNoSub := False;
  Mode := IM_DEFAULT;
  RP.N := 0;
  If QAcc('WITH') Then Begin QExp('FILLER'); Mode := Mode Or IM_FILLER; End
  Else If QAcc('FILLER') Then Mode := Mode Or IM_FILLER;
  If QIs('ALL') Or (QIs('ALPHABETIC') Or QIs('ALPHANUMERIC') Or QIs('NUMERIC') Or QIs('ALPHANUMERIC-EDITED') Or QIs('NUMERIC-EDITED') Or QIs('NATIONAL')) And QIsAt(QP + 1, 'TO') Then
  Begin
    QNext; QExp('TO'); QExp('VALUE');
    Mode := IM_VALUE;
    If QAcc('THEN') Then Begin QOpt('TO'); QExp('DEFAULT'); Mode := Mode Or IM_DEFAULT; End;
  End;
  If QAcc('THEN') Or QIs('REPLACING') Then
  Begin
    QExp('REPLACING');
    While QIs('ALPHABETIC') Or QIs('ALPHANUMERIC') Or QIs('NUMERIC') Or QIs('ALPHANUMERIC-EDITED') Or QIs('NUMERIC-EDITED') Or QIs('NATIONAL') Or QIs('NATIONAL-EDITED') Do
    Begin
      If QIs('ALPHABETIC') Then Cat := 1 Else If QIs('ALPHANUMERIC') Then Cat := 2 Else If QIs('NUMERIC') Then Cat := 3
      Else If QIs('ALPHANUMERIC-EDITED') Then Cat := 4 Else If QIs('NUMERIC-EDITED') Then Cat := 5 Else Cat := 2;
      QNext;
      QOpt('DATA');
      QExp('BY');
      If RP.N < 8 Then
      Begin
        Inc(RP.N);
        RP.Cat[RP.N] := Cat;
        ParseOperand(RP.Val[RP.N], True);
      End;
    End;
    If QAcc('THEN') Then Begin QOpt('TO'); QExp('DEFAULT'); Mode := Mode Or 32; End;
  End;
  For I := 1 To Cnt Do
    If Lst[I].Item > 0 Then
    Begin
      If Lst[I].Subsc Or (Items^[Lst[I].Item]^.Occ = 0) Then GenInit(Lst[I].Item, Lst[I].Addr, Mode Or IM_TOP, RP)
      Else GenInit(Lst[I].Item, Lst[I].Addr, Mode, RP);
    End;
  EndVerb('END-INITIALIZE');
End;

{ ---------------- INSPECT ---------------- }

Procedure InsBeforeAfter;
Var R : TRef;
Begin
  While QIs('BEFORE') Or QIs('AFTER') Do
  Begin
    If QAcc('BEFORE') Then
    Begin
      QOpt('INITIAL');
      ParseOperand(R, True);
      EL('CbInsBA(0,' + OpText(R) + ');');
    End
    Else
    Begin
      QNext;
      QOpt('INITIAL');
      ParseOperand(R, True);
      EL('CbInsBA(1,' + OpText(R) + ');');
    End;
  End;
End;

Procedure StInspect;
Var S, C, L, B : TRef; Md : LongInt;
Begin
  QNext;
  If Not ParseRef(S, True) Then Exit;
  EL('CbInsInit(' + OpText(S) + ');');
  If QAcc('TALLYING') Then
  Begin
    While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('REPLACING') And Not QIs('END-INSPECT') Do
    Begin
      ParseTarget(C);
      QExp('FOR');
      While QIs('CHARACTERS') Or QIs('ALL') Or QIs('LEADING') Or QIs('TRAILING') Do
      Begin
        If QAcc('CHARACTERS') Then
        Begin
          EL('CbInsTal(' + OpText(C) + ',0,NIL,0,0);');
          InsBeforeAfter;
        End
        Else
        Begin
          If QIs('ALL') Then Md := 1 Else If QIs('LEADING') Then Md := 2 Else Md := 4;
          QNext;
          While (QK = CK_STR) Or ((QK = CK_WORD) And Not IsStmtVerb And Not QIs('CHARACTERS') And Not QIs('ALL') And Not QIs('LEADING') And Not QIs('TRAILING') And Not QIs('BEFORE') And Not QIs('AFTER') And Not QIs('REPLACING') And Not QIs('END-INSPECT') And Not QIsAt(QP + 1, 'FOR')) Or (QK = CK_NUM) Do
          Begin
            ParseOperand(L, True);
            EL('CbInsTal(' + OpText(C) + ',' + IStr(Md) + ',' + OpText(L) + ');');
            InsBeforeAfter;
          End;
        End;
      End;
    End;
  End;
  If QAcc('REPLACING') Then
  Begin
    While QIs('CHARACTERS') Or QIs('ALL') Or QIs('LEADING') Or QIs('FIRST') Or QIs('TRAILING') Do
    Begin
      If QAcc('CHARACTERS') Then
      Begin
        QExp('BY');
        ParseOperand(B, True);
        EL('CbInsRep(0,NIL,0,0,' + OpText(B) + ');');
        InsBeforeAfter;
      End
      Else
      Begin
        If QIs('ALL') Then Md := 1 Else If QIs('LEADING') Then Md := 2 Else If QIs('FIRST') Then Md := 3 Else Md := 4;
        QNext;
        While (QK = CK_STR) Or (QK = CK_NUM) Or ((QK = CK_WORD) And Not IsStmtVerb And Not QIs('CHARACTERS') And Not QIs('ALL') And Not QIs('LEADING') And Not QIs('FIRST') And Not QIs('TRAILING') And Not QIs('BEFORE') And Not QIs('AFTER') And Not QIs('END-INSPECT') And Not QIs('BY')) Do
        Begin
          ParseOperand(L, True);
          QExp('BY');
          ParseOperand(B, True);
          EL('CbInsRep(' + IStr(Md) + ',' + OpText(L) + ',' + OpText(B) + ');');
          InsBeforeAfter;
        End;
      End;
    End;
  End;
  If QAcc('CONVERTING') Then
  Begin
    ParseOperand(L, True);
    QExp('TO');
    ParseOperand(B, True);
    EL('CbInsConv(' + OpText(L) + ',' + OpText(B) + ');');
    InsBeforeAfter;
  End;
  EL('CbInsRun;');
  EndVerb('END-INSPECT');
End;

{ ---------------- STRING / UNSTRING ---------------- }

Procedure StString;
Var Src : Array[1..64] Of TRef; N, I, First : LongInt; D, Dst, Ptr : TRef; Y, No : TBuf; HasO : Boolean; Tv : String;
Begin
  QNext;
  N := 0; First := 1;
  BufInit(Y);
  { les sources sont produites apres STRING ... INTO : on les garde dans Y }
  While (QK <> CK_EOF) And (QK <> CK_DOT) And Not QIs('INTO') Do
  Begin
    If QAcc('DELIMITED') Then
    Begin
      QOpt('BY');
      If QAcc('SIZE') Then D.Addr := ''
      Else ParseOperand(D, True);
      For I := First To N Do
        If D.Addr = '' Then BufStr(Y, 'CbStrAdd(' + OpText(Src[I]) + ',NIL,0,0);'#10)
        Else BufStr(Y, 'CbStrAdd(' + OpText(Src[I]) + ',' + OpText(D) + ');'#10);
      First := N + 1;
      Continue;
    End;
    If N >= 64 Then Begin QErr('trop de sources dans STRING'); Break; End;
    Inc(N);
    If Not ParseOperand(Src[N], True) Then Begin QNext; Dec(N); End;
  End;
  For I := First To N Do BufStr(Y, 'CbStrAdd(' + OpText(Src[I]) + ',NIL,0,0);'#10);
  QExp('INTO');
  ParseTarget(Dst);
  Ptr.Addr := '';
  If QIs('WITH') Or QIs('POINTER') Then
  Begin
    QOpt('WITH'); QExp('POINTER');
    ParseTarget(Ptr);
  End;
  If Ptr.Addr = '' Then EL('CbStrInit(' + OpText(Dst) + ',NIL,0,0);')
  Else EL('CbStrInit(' + OpText(Dst) + ',' + OpText(Ptr) + ');');
  EBuf(Y);
  Tv := NewTmpI;
  EL(Tv + ':=CbStrEnd();');
  GenPhrases('OVERFLOW', '', '(' + Tv + '#0)', '(' + Tv + '=0)', 1);
  EndVerb('END-STRING');
End;

Procedure StUnstring;
Var S, D, T, Dl, Ct, Ptr, Tl : TRef; Tv : String; All : Boolean; Ib : TBuf;
Begin
  QNext;
  If Not ParseRef(S, True) Then Exit;
  BufInit(Ib);
  If QAcc('DELIMITED') Then
  Begin
    QOpt('BY');
    Repeat
      All := QAcc('ALL');
      ParseOperand(D, True);
      If All Then BufStr(Ib, 'CbUnsDelim(1,' + OpText(D) + ');'#10) Else BufStr(Ib, 'CbUnsDelim(0,' + OpText(D) + ');'#10);
    Until Not QAcc('OR');
  End;
  QExp('INTO');
  While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('WITH') And Not QIs('POINTER') And Not QIs('TALLYING') And Not QIs('ON') And Not QIs('OVERFLOW') And Not QIs('NOT') And Not QIs('END-UNSTRING') Do
  Begin
    ParseTarget(T);
    Dl.Addr := 'NIL'; Dl.Len := '0'; Dl.Desc := 0;
    Ct.Addr := 'NIL'; Ct.Len := '0'; Ct.Desc := 0;
    If QAcc('DELIMITER') Then Begin QOpt('IN'); ParseTarget(Dl); End;
    If QAcc('COUNT') Then Begin QOpt('IN'); ParseTarget(Ct); End;
    BufStr(Ib, 'CbUnsInto(' + OpText(T) + ',' + OpText(Dl) + ',' + OpText(Ct) + ');'#10);
  End;
  Ptr.Addr := 'NIL'; Ptr.Len := '0'; Ptr.Desc := 0;
  Tl.Addr := 'NIL'; Tl.Len := '0'; Tl.Desc := 0;
  If QIs('WITH') Or QIs('POINTER') Then Begin QOpt('WITH'); QExp('POINTER'); ParseTarget(Ptr); End;
  If QAcc('TALLYING') Then Begin QOpt('IN'); ParseTarget(Tl); End;
  EL('CbUnsInit(' + OpText(S) + ',' + OpText(Ptr) + ');');
  EBuf(Ib);
  Tv := NewTmpI;
  EL(Tv + ':=CbUnsEnd(' + OpText(Tl) + ');');
  GenPhrases('OVERFLOW', '', '(' + Tv + '#0)', '(' + Tv + '=0)', 1);
  EndVerb('END-UNSTRING');
End;

{ ---------------- SET ---------------- }

Const
  DESC_INT = CAT_N Or (9 Shl 5) Or (128 Shl 11) Or DF_SIGNED Or DF_NOTRUNC;

Procedure StSet;
Var L : Array[1..32] Of TRef; N, I, Mode : LongInt; V : TRef; P : PCItem; Lk : Boolean;
Begin
  QNext;
  N := 0;
  { SET ADDRESS OF x TO p }
  If QIs('ADDRESS') And QIsAt(QP + 1, 'OF') Then
  Begin
    QNext; QNext;
    ParseRef(L[1], True);
    QExp('TO');
    If L[1].Item = 0 Then Exit;
    P := Items^[Items^[L[1].Item]^.Root];
    Lk := (P^.Sect = SEC_LINK) Or P^.Based;
    If Not Lk Then QErrAt(L[1].Tok, 'SET ADDRESS OF demande un article de la LINKAGE SECTION ou BASED');
    If QAcc('NULL') Or QAcc('NULLS') Then
      EL('L' + IStr(P^.Prog) + '_' + IStr(P^.LinkNo) + ':=NIL;')
    Else If QIs('ADDRESS') And QIsAt(QP + 1, 'OF') Then
    Begin
      QNext; QNext;
      ParseRef(V, True);
      EL('L' + IStr(P^.Prog) + '_' + IStr(P^.LinkNo) + ':=' + V.Addr + ';');
    End
    Else
    Begin
      ParseRef(V, True);
      EL('L' + IStr(P^.Prog) + '_' + IStr(P^.LinkNo) + ':=CbGetPtr(' + V.Addr + ');');
    End;
    Exit;
  End;
  While (QK = CK_WORD) And Not QIs('TO') And Not QIs('UP') And Not QIs('DOWN') And Not IsStmtVerb Do
  Begin
    If N >= 32 Then Break;
    Inc(N);
    ParseRef(L[N], True);
  End;
  If N = 0 Then Begin QErr('donn' + #130 + 'e attendue apr' + #138 + 's SET'); Exit; End;
  If QAcc('TO') Then
  Begin
    If QIs('TRUE') Or QIs('FALSE') Then
    Begin
      For I := 1 To N Do
      Begin
        If L[I].Cond = 0 Then Begin QErrAt(L[I].Tok, 'SET ... TO TRUE demande un nom de condition'); Continue; End;
        P := Items^[L[I].Cond];
        If QIs('TRUE') Then LitRefAt(V88Lo^[P^.V88First], V)
        Else
        Begin
          If P^.V88False < 0 Then Begin QErrAt(L[I].Tok, 'pas de clause WHEN SET TO FALSE pour ' + P^.Name); Continue; End;
          LitRefAt(P^.V88False, V);
        End;
        EL('CbMove(' + OpText(V) + ',' + OpText(L[I]) + ');');
      End;
      QNext;
      Exit;
    End;
    If QIs('ON') Or QIs('OFF') Then
    Begin
      QWarnAt(QP, 'SET ... TO ON/OFF (interrupteur) sans effet');
      QNext;
      Exit;
    End;
    If QIs('NULL') Or QIs('NULLS') Then
    Begin
      QNext;
      For I := 1 To N Do EL('CbPutPtr(' + L[I].Addr + ',NIL);');
      Exit;
    End;
    If QIs('ADDRESS') And QIsAt(QP + 1, 'OF') Then
    Begin
      QNext; QNext;
      ParseRef(V, True);
      For I := 1 To N Do EL('CbPutPtr(' + L[I].Addr + ',' + V.Addr + ');');
      Exit;
    End;
    OperandOrExpr(V);
    If V.Kind <> RK_NUMX Then PushRef(V);
    For I := 1 To N Do
    Begin
      If I < N Then E('CbDup;');
      If (L[I].Item > 0) And (Items^[L[I].Item]^.Cat = CAT_PTR) Then EL('CbPop(' + L[I].Addr + ',4,' + IStr(DESC_INT) + ',0);')
      Else EL('CbPop(' + OpText(L[I]) + ',0);');
    End;
    Exit;
  End;
  If QIs('UP') Or QIs('DOWN') Then
  Begin
    Mode := 0;
    If QIs('DOWN') Then Mode := 1;
    QNext;
    QExp('BY');
    OperandOrExpr(V);
    If V.Kind <> RK_NUMX Then PushRef(V);
    For I := 1 To N Do
    Begin
      If I < N Then E('CbDup;');
      E('CbPush(' + OpText(L[I]) + ');');
      If Mode = 0 Then E('CbAdd;') Else E('CbSubR;');
      EL('CbPop(' + OpText(L[I]) + ',0);');
    End;
    Exit;
  End;
  QErr('TO, UP BY ou DOWN BY attendu');
End;

{ ---------------- SEARCH ---------------- }

Procedure StSearch;
Var
  T, V, Ix : TRef; IsAll : Boolean; It, IxIt, N, I : LongInt;
  Conds, Bodies : Array[1..32] Of TBuf; AtEnd : TBuf; HasEnd : Boolean;
  Max, IxOp, VOp : String;
Begin
  QNext;
  IsAll := QAcc('ALL');
  AllowNoSub := True;
  ParseRef(T, True);
  AllowNoSub := False;
  It := T.Item;
  If (It = 0) Or (Items^[It]^.Occ = 0) Then Begin QErrAt(T.Tok, 'SEARCH demande un tableau (OCCURS)'); Exit; End;
  IxIt := Items^[It]^.IdxFirst;
  VOp := '';
  If QAcc('VARYING') Then
  Begin
    ParseTarget(V);
    If (V.Item > 0) And Items^[V.Item]^.IsIndex And (Items^[V.Item]^.IdxOf = It) Then IxIt := V.Item
    Else VOp := OpText(V);
  End;
  If IxIt = 0 Then Begin QErrAt(T.Tok, 'tableau sans INDEXED BY : ' + Items^[It]^.Name); Exit; End;
  IxOp := SimpleOp(IxIt);
  If Items^[It]^.OccDep > 0 Then Max := 'CbInt(' + SimpleOp(Items^[It]^.OccDep) + ')'
  Else Max := IStr(Items^[It]^.Occ);
  HasEnd := False;
  BufInit(AtEnd);
  If PhraseIs('END', '') Then
  Begin
    SkipPhrase(1);
    SubList(AtEnd);
    HasEnd := True;
  End;
  N := 0;
  If IsAll Then EL('CbPushI(1);CbPop(' + IxOp + ',0);');
  EL('LOOP');
  EL('IF (CbInt(' + IxOp + ')<1) OR (CbInt(' + IxOp + ')>' + Max + ') THEN');
  If HasEnd Then EBuf(AtEnd);
  EL('EXIT END;');
  While QIs('WHEN') Do
  Begin
    QNext;
    If N >= 32 Then Begin QErr('trop de WHEN'); Break; End;
    Inc(N);
    GenCond(Conds[N]);
    If QIs('NEXT') And QIsAt(QP + 1, 'SENTENCE') Then
    Begin
      QNext; QNext;
      BufInit(Bodies[N]);
      If SentWrap Then QErrAt(QP - 1, 'NEXT SENTENCE dans SEARCH non pris en charge (utiliser CONTINUE)');
    End
    Else SubList(Bodies[N]);
  End;
  If N = 0 Then QErr('WHEN attendu dans SEARCH');
  For I := 1 To N Do
  Begin
    If I = 1 Then E('IF ') Else E('ELSIF ');
    EBuf(Conds[I]);
    EL(' THEN');
    EBuf(Bodies[I]);
    EL('EXIT');
  End;
  If N > 0 Then EL('END;');
  E('CbPush(' + IxOp + ');CbPushI(1);CbAdd;CbPop(' + IxOp + ',0);');
  If VOp <> '' Then E('CbPush(' + VOp + ');CbPushI(1);CbAdd;CbPop(' + VOp + ',0);');
  EL('END;');
  EndVerb('END-SEARCH');
End;

{ ---------------- fichiers ---------------- }

Function ParseFileName : LongInt;
Var F : LongInt;
Begin
  ParseFileName := 0;
  If QK <> CK_WORD Then Begin QErr('nom de fichier attendu'); Exit; End;
  F := FindFile(QText);
  If (F = 0) Or Not FileVisible(F, CurProg) Then
  Begin
    QErr('fichier inconnu : ' + QText);
    QNext;
    Exit;
  End;
  If Files[F]^.FirstRec = 0 Then QErr('fichier sans FD ni enregistrement : ' + QText);
  QNext;
  ParseFileName := F;
End;

{ fichier d'un enregistrement }
Function RecFile(Var R : TRef) : LongInt;
Var F : LongInt;
Begin
  RecFile := 0;
  If R.Item = 0 Then Exit;
  F := Items^[Items^[R.Item]^.Root]^.FileNo;
  RecFile := F;
  If F = 0 Then QErrAt(R.Tok, 'enregistrement de fichier attendu : ' + Items^[R.Item]^.Name);
End;

Function FileRecOp(F : LongInt) : String;
Begin
  If Files[F]^.FirstRec = 0 Then FileRecOp := 'NIL,0,0'
  Else FileRecOp := SimpleAddr(Files[F]^.FirstRec) + ',' + IStr(Files[F]^.MaxRec) + ',0';
End;

{ appel d'E/S puis phrases AT END / INVALID KEY / declaratives ; '@' : drapeaux }
Procedure IoCall(Const Call : String; F : LongInt);
Var
  EndB, NEndB, InvB, NInvB : TBuf; HE, HNE, HI, HNI : Boolean; Fl, P : LongInt; Tv, C : String;
  Dp : LongInt;
Begin
  BufInit(EndB); BufInit(NEndB); BufInit(InvB); BufInit(NInvB);
  HE := False; HNE := False; HI := False; HNI := False;
  While True Do
  Begin
    If PhraseIs('END', '') And Not QIsAt(QP + 1, 'PROGRAM') Then
    Begin
      SkipPhrase(1); SubList(EndB); HE := True;
    End
    Else If NotPhraseIs('END', '') Then
    Begin
      QNext; SkipPhrase(1); SubList(NEndB); HNE := True;
    End
    Else If PhraseIs('INVALID', '') Then
    Begin
      SkipPhrase(1); QOpt('KEY'); SubList(InvB); HI := True;
    End
    Else If NotPhraseIs('INVALID', '') Then
    Begin
      QNext; SkipPhrase(1); QOpt('KEY'); SubList(NInvB); HNI := True;
    End
    Else If PhraseIs('END-OF-PAGE', '') Or PhraseIs('EOP', '') Or NotPhraseIs('END-OF-PAGE', '') Or NotPhraseIs('EOP', '') Then
    Begin
      If QIs('NOT') Then QNext;
      SkipPhrase(1);
      SubList(EndB);
      BufInit(EndB);
    End
    Else Break;
  End;
  Dp := 0;
  If F > 0 Then Dp := Files[F]^.UsePara;
  Fl := 0;
  If HE Then Fl := Fl Or 1;
  If HI Then Fl := Fl Or 2;
  If Dp > 0 Then Fl := Fl Or 4;
  P := Pos('@', Call);
  C := Copy(Call, 1, P - 1) + IStr(Fl) + Copy(Call, P + 1, 255);
  Tv := NewTmpI;
  EL(Tv + ':=' + C + ';');
  If HE Or HNE Then
  Begin
    If HE Then Begin EL('IF ' + Tv + '=1 THEN'); EBuf(EndB); End;
    If HNE Then
    Begin
      If HE Then EL('ELSIF ' + Tv + '=0 THEN') Else EL('IF ' + Tv + '=0 THEN');
      EBuf(NEndB);
    End;
    EL('END;');
  End;
  If HI Or HNI Then
  Begin
    If HI Then Begin EL('IF ' + Tv + '=2 THEN'); EBuf(InvB); End;
    If HNI Then
    Begin
      If HI Then EL('ELSIF ' + Tv + '=0 THEN') Else EL('IF ' + Tv + '=0 THEN');
      EBuf(NInvB);
    End;
    EL('END;');
  End;
  If Dp > 0 Then
  Begin
    E('IF (' + Tv + '=3)');
    If Not HE Then E(' OR (' + Tv + '=1)');
    If Not HI Then E(' OR (' + Tv + '=2)');
    EL(' THEN');
    CallRange(ParaNum(Dp), ParaNum(Paras[Dp]^.Last));
    EL('END;');
  End;
End;

Procedure StOpen;
Var Mode, F : LongInt; Nm : String; R : TRef;
Begin
  QNext;
  Mode := 0;
  While Not ((QK = CK_DOT) Or (QK = CK_EOF) Or IsStmtVerb Or QIs('END-OPEN')) Do
  Begin
    If QAcc('INPUT') Then Mode := 1
    Else If QAcc('OUTPUT') Then Mode := 2
    Else If QAcc('I-O') Then Mode := 3
    Else If QAcc('EXTEND') Then Mode := 4
    Else If QIs('SHARING') Or QIs('WITH') Or QIs('LOCK') Or QIs('NO') Or QIs('REWIND') Or QIs('REVERSED') Or QIs('ALL') Or QIs('OTHER') Or QIs('READ') Or QIs('ONLY') Then QNext
    Else
    Begin
      If Mode = 0 Then QErr('INPUT, OUTPUT, I-O ou EXTEND attendu');
      F := ParseFileName;
      If F = 0 Then Continue;
      If Files[F]^.IsSort Then QErrAt(QP - 1, 'OPEN d''un fichier de tri');
      If (Files[F]^.AssignKind = 1) And (Files[F]^.AssignItem > 0) Then Nm := SimpleAddr(Files[F]^.AssignItem) + ',' + IStr(Items^[Files[F]^.AssignItem]^.Size)
      Else Nm := 'NIL,0';
      IoCall('CbOpen(' + IStr(Files[F]^.RtNo) + ',' + IStr(Mode) + ',' + Nm + ',@)', F);
    End;
  End;
  EndVerb('END-OPEN');
End;

Procedure StClose;
Var F : LongInt;
Begin
  QNext;
  While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('END-CLOSE') Do
  Begin
    F := ParseFileName;
    If F = 0 Then Continue;
    While QIs('WITH') Or QIs('LOCK') Or QIs('NO') Or QIs('REWIND') Or QIs('REEL') Or QIs('UNIT') Or QIs('FOR') Or QIs('REMOVAL') Do QNext;
    IoCall('CbClose(' + IStr(Files[F]^.RtNo) + ',@)', F);
  End;
  EndVerb('END-CLOSE');
End;

{ numero de cle (0 : RECORD KEY, n : ALTERNATE) d'une donnee }
Function KeyNoOf(F, It : LongInt) : LongInt;
Var I : LongInt;
Begin
  KeyNoOf := 0;
  If It = 0 Then Exit;
  If Files[F]^.RecKey = It Then Exit;
  For I := 1 To Files[F]^.AltN Do
    If Files[F]^.AltKey[I] = It Then Begin KeyNoOf := I; Exit; End;
  { cle donnee par un article qui commence au meme endroit }
  For I := 1 To Files[F]^.AltN Do
    If (Files[F]^.AltKey[I] > 0) And (Items^[Files[F]^.AltKey[I]]^.Ofs = Items^[It]^.Ofs) And (Items^[Files[F]^.AltKey[I]]^.Root = Items^[It]^.Root) Then
    Begin KeyNoOf := I; Exit; End;
  If (Files[F]^.RecKey > 0) And (Items^[Files[F]^.RecKey]^.Ofs = Items^[It]^.Ofs) Then Exit;
  QErr('cette donn' + #130 + 'e n''est pas une cl' + #130 + ' du fichier ' + Files[F]^.Name);
End;

Procedure StRead;
Var F, How, Kn : LongInt; Into, K : TRef; HasInto : Boolean;
Begin
  QNext;
  F := ParseFileName;
  If F = 0 Then Exit;
  How := 0;
  If (Files[F]^.Access = ACC_RANDOM) Or ((Files[F]^.Access = ACC_DYN) And (Files[F]^.Org <> ORG_SEQ) And (Files[F]^.Org <> ORG_LINE)) Then How := 2;
  If QAcc('NEXT') Then How := 0
  Else If QAcc('PREVIOUS') Or QAcc('PRIOR') Then How := 1;
  QOpt('RECORD');
  HasInto := False;
  If QAcc('INTO') Then Begin ParseTarget(Into); HasInto := True; End;
  While QIs('WITH') Or QIs('NO') Or QIs('LOCK') Or QIs('IGNORING') Or QIs('KEPT') Or QIs('WAIT') Do QNext;
  Kn := 0;
  If QAcc('KEY') Then
  Begin
    QOpt('IS');
    ParseRef(K, True);
    Kn := KeyNoOf(F, K.Item);
    How := 2;
  End;
  IoCall('CbRead(' + IStr(Files[F]^.RtNo) + ',' + IStr(How) + ',' + IStr(Kn) + ',@)', F);
  If HasInto Then
    EL('IF CbIoOk(' + IStr(Files[F]^.RtNo) + ') THEN CbMove(' + SimpleAddr(Files[F]^.FirstRec) + ',CbRecLen(' + IStr(Files[F]^.RtNo) + '),0,' + OpText(Into) + ') END;');
  EndVerb('END-READ');
End;

Procedure StWrite(IsRewrite : Boolean);
Var R, Fr, Ad : TRef; F, Am, Lines : LongInt; NTxt : String;
Begin
  QNext;
  If Not ParseRef(R, True) Then Exit;
  F := RecFile(R);
  If F = 0 Then Exit;
  If QAcc('FROM') Then
  Begin
    ParseOperand(Fr, True);
    EL('CbMove(' + OpText(Fr) + ',' + OpText(R) + ');');
  End;
  Am := 0; NTxt := '0';
  If QIs('BEFORE') Or QIs('AFTER') Then
  Begin
    If QAcc('BEFORE') Then Am := 1 Else Begin QNext; Am := 2; End;
    QOpt('ADVANCING');
    If QAcc('PAGE') Then Am := Am + 2
    Else
    Begin
      ParseOperand(Ad, True);
      If Ad.Kind = RK_NUMX Then NTxt := 'CbPopInt()'
      Else If Ad.LitIsInt Then NTxt := IStr(Ad.LitInt)
      Else NTxt := 'CbInt(' + OpText(Ad) + ')';
      If Not (QAcc('LINES') Or QAcc('LINE')) Then ;
    End;
  End;
  If IsRewrite Then IoCall('CbRewrite(' + IStr(Files[F]^.RtNo) + ',' + R.Len + ',@)', F)
  Else IoCall('CbWrite(' + IStr(Files[F]^.RtNo) + ',' + R.Len + ',' + IStr(Am) + ',' + NTxt + ',@)', F);
  If IsRewrite Then EndVerb('END-REWRITE') Else EndVerb('END-WRITE');
End;

Procedure StDelete;
Var F : LongInt;
Begin
  QNext;
  F := ParseFileName;
  If F = 0 Then Exit;
  QOpt('RECORD');
  IoCall('CbDelete(' + IStr(Files[F]^.RtNo) + ',@)', F);
  EndVerb('END-DELETE');
End;

Procedure StStart;
Var F, Rel, Kn : LongInt; K : TRef; Op : String; Neg : Boolean;
Begin
  QNext;
  F := ParseFileName;
  If F = 0 Then Exit;
  Rel := 0; Kn := 0;
  If QAcc('FIRST') Then Rel := 5
  Else If QAcc('LAST') Then Rel := 6
  Else If QAcc('KEY') Then
  Begin
    If ParseRelOp(Op) Then
    Begin
      If Op = '=' Then Rel := 0 Else If Op = '>' Then Rel := 1 Else If Op = '>=' Then Rel := 2
      Else If Op = '<' Then Rel := 3 Else If Op = '<=' Then Rel := 4
      Else QErr('relation non permise dans START');
    End
    Else QErr('relation attendue apr' + #138 + 's KEY');
    ParseRef(K, True);
    If Files[F]^.Org = ORG_IDX Then Kn := KeyNoOf(F, K.Item);
  End;
  IoCall('CbStartF(' + IStr(Files[F]^.RtNo) + ',' + IStr(Kn) + ',' + IStr(Rel) + ',@)', F);
  EndVerb('END-START');
End;

{ ---------------- SORT / MERGE / RELEASE / RETURN ---------------- }

Procedure SortKeys(F, Tbl : LongInt);
Var Asc : Boolean; K : TRef; Base, N : LongInt;
Begin
  N := 0;
  While QIs('ON') Or QIs('ASCENDING') Or QIs('DESCENDING') Do
  Begin
    QOpt('ON');
    Asc := QIs('ASCENDING');
    QNext;
    QOpt('KEY'); QOpt('IS');
    While (QK = CK_WORD) And Not (QIs('ON') Or QIs('ASCENDING') Or QIs('DESCENDING') Or QIs('WITH') Or QIs('DUPLICATES') Or QIs('COLLATING') Or QIs('USING') Or QIs('INPUT') Or QIs('OUTPUT') Or QIs('GIVING') Or IsStmtVerb) Do
    Begin
      AllowNoSub := True;
      ParseRef(K, True);
      AllowNoSub := False;
      If K.Item = 0 Then Continue;
      If Tbl > 0 Then Base := Items^[Tbl]^.Ofs Else Base := Items^[Items^[K.Item]^.Root]^.Ofs;
      If Asc Then EL('CbSrtKey(' + IStr(Items^[K.Item]^.Ofs - Base) + ',' + IStr(Items^[K.Item]^.Size) + ',' + IStr(Items^[K.Item]^.Desc) + ',1);')
      Else EL('CbSrtKey(' + IStr(Items^[K.Item]^.Ofs - Base) + ',' + IStr(Items^[K.Item]^.Size) + ',' + IStr(Items^[K.Item]^.Desc) + ',0);');
      Inc(N);
    End;
  End;
  If (N = 0) And (Tbl = 0) Then QErr('cl' + #130 + ' de tri attendue');
End;

Procedure StSort(IsMerge : Boolean);
Var F, G, P1, P2, A, B, Tbl, I : LongInt; T : TRef;
Begin
  QNext;
  F := 0; Tbl := 0;
  If QK = CK_WORD Then F := FindFile(QText);
  If (F > 0) And Files[F]^.IsSort Then QNext
  Else
  Begin
    { tri d'un tableau }
    F := 0;
    AllowNoSub := True;
    ParseRef(T, True);
    AllowNoSub := False;
    Tbl := T.Item;
    If (Tbl = 0) Or (Items^[Tbl]^.Occ = 0) Then Begin QErr('fichier de tri (SD) ou tableau attendu'); Exit; End;
    If Items^[Tbl]^.OccDep > 0 Then
      EL('CbSrtTbl(' + T.Addr + ',CbInt(' + SimpleOp(Items^[Tbl]^.OccDep) + '),' + IStr(Items^[Tbl]^.Size) + ');')
    Else EL('CbSrtTbl(' + T.Addr + ',' + IStr(Items^[Tbl]^.Occ) + ',' + IStr(Items^[Tbl]^.Size) + ');');
    SortKeys(0, Tbl);
    If (Items^[Tbl]^.KeyN > 0) And Not QIs('ON') Then ;
    While QIs('WITH') Or QIs('DUPLICATES') Or QIs('IN') Or QIs('ORDER') Do QNext;
    EL('CbSrtTblRun;');
    Exit;
  End;
  EL('CbSrtNew(' + IStr(Files[F]^.RtNo) + ');');
  SortKeys(F, 0);
  While QIs('WITH') Or QIs('DUPLICATES') Or QIs('IN') Or QIs('ORDER') Do QNext;
  If QAcc('COLLATING') Then Begin QOpt('SEQUENCE'); QOpt('IS'); QNext; QWarnAt(QP - 1, 'COLLATING SEQUENCE ignor' + #130 + 'e'); End;
  If QAcc('USING') Then
  Begin
    While (QK = CK_WORD) And Not QIs('GIVING') And Not QIs('OUTPUT') And Not IsStmtVerb Do
    Begin
      G := ParseFileName;
      If G > 0 Then EL('CbSrtUsing(' + IStr(Files[G]^.RtNo) + ');');
    End;
  End
  Else If QAcc('INPUT') Then
  Begin
    QExp('PROCEDURE'); QOpt('IS');
    P1 := ParseProcName; P2 := 0;
    If QAcc('THRU') Or QAcc('THROUGH') Then P2 := ParseProcName;
    PerformRange(P1, P2, A, B);
    If P1 > 0 Then CallRange(A, B);
  End
  Else QErr('USING ou INPUT PROCEDURE attendu');
  EL('CbSrtRun;');
  If QAcc('GIVING') Then
  Begin
    While (QK = CK_WORD) And Not IsStmtVerb And Not QIs('END-SORT') And Not QIs('END-MERGE') Do
    Begin
      G := ParseFileName;
      If G > 0 Then EL('CbSrtGiving(' + IStr(Files[G]^.RtNo) + ');');
    End;
  End
  Else If QAcc('OUTPUT') Then
  Begin
    QExp('PROCEDURE'); QOpt('IS');
    P1 := ParseProcName; P2 := 0;
    If QAcc('THRU') Or QAcc('THROUGH') Then P2 := ParseProcName;
    PerformRange(P1, P2, A, B);
    If P1 > 0 Then CallRange(A, B);
  End
  Else QErr('GIVING ou OUTPUT PROCEDURE attendu');
  EL('CbSrtEnd;');
End;

Procedure StRelease;
Var R, Fr : TRef; F : LongInt;
Begin
  QNext;
  If Not ParseRef(R, True) Then Exit;
  F := RecFile(R);
  If QAcc('FROM') Then
  Begin
    ParseOperand(Fr, True);
    EL('CbMove(' + OpText(Fr) + ',' + OpText(R) + ');');
  End;
  If F > 0 Then EL('CbRelease(' + IStr(Files[F]^.RtNo) + ',' + R.Len + ');');
End;

Procedure StReturn;
Var F : LongInt; Into : TRef; HasInto : Boolean;
Begin
  QNext;
  F := ParseFileName;
  If F = 0 Then Exit;
  QOpt('RECORD');
  HasInto := False;
  If QAcc('INTO') Then Begin ParseTarget(Into); HasInto := True; End;
  IoCall('CbReturn(' + IStr(Files[F]^.RtNo) + ',@)', 0);
  If HasInto Then
    EL('IF CbIoOk(' + IStr(Files[F]^.RtNo) + ') THEN CbMove(' + FileRecOp(F) + ',' + OpText(Into) + ') END;');
  EndVerb('END-RETURN');
End;

{ ---------------- CALL / CANCEL ---------------- }

Function FindProgByName(Const Nm : String) : LongInt;
Var I : LongInt; U : String;
Begin
  FindProgByName := 0;
  U := Nm;
  For I := 1 To Length(U) Do U[I] := UpCase(U[I]);
  For I := 1 To ProgCnt Do
    If Progs[I]^.Name = U Then Begin FindProgByName := I; Exit; End;
End;

Procedure StCall;
Var
  Nm, Ar, Rt : TRef; Pg, N, Mode : LongInt; Tv : String; Ex, NEx : TBuf; HE, HN : Boolean; IsLit : Boolean;
  NmS : String;
Begin
  QNext;
  RefInit(Nm);
  IsLit := QK = CK_STR;
  If IsLit Then NmS := QText Else NmS := '';
  If Not ParseOperand(Nm, True) Then Exit;
  Pg := 0;
  If IsLit Then
  Begin
    Pg := FindProgByName(NmS);
    If Pg = 0 Then QWarnAt(Nm.Tok, 'programme ' + NmS + ' introuvable : appel dynamique');
  End;
  N := 0;
  Mode := 0;
  EL('CbArgBegin;');
  If QAcc('USING') Then
  Begin
    While Not ((QK = CK_DOT) Or (QK = CK_EOF) Or IsStmtVerb Or QIs('RETURNING') Or QIs('GIVING') Or QIs('ON') Or QIs('EXCEPTION') Or QIs('OVERFLOW') Or QIs('NOT') Or QIs('END-CALL')) Do
    Begin
      If QIs('BY') Then
      Begin
        QNext;
        If QAcc('REFERENCE') Then Mode := 0
        Else If QAcc('CONTENT') Then Mode := 1
        Else If QAcc('VALUE') Then Mode := 2
        Else QErr('REFERENCE, CONTENT ou VALUE attendu');
        Continue;
      End;
      If QAcc('REFERENCE') Then Begin Mode := 0; Continue; End;
      If QAcc('CONTENT') Then Begin Mode := 1; Continue; End;
      If QAcc('VALUE') Then Begin Mode := 2; Continue; End;
      Inc(N);
      If QAcc('OMITTED') Then Begin EL('CbArgSet(NIL,0);'); Continue; End;
      If QIs('ADDRESS') And QIsAt(QP + 1, 'OF') Then
      Begin
        QNext; QNext;
        ParseRef(Ar, True);
        EL('CbArgPtr(' + Ar.Addr + ');');
        Continue;
      End;
      If QIs('LENGTH') And QIsAt(QP + 1, 'OF') Then
      Begin
        ParseOperand(Ar, True);
        If Ar.Kind <> RK_NUMX Then PushRef(Ar);
        EL('CbArgNum;');
        Continue;
      End;
      OperandOrExpr(Ar);
      If Ar.IsLitNum And (Ar.Kind = RK_LIT) And (Pos('.', QTextAt(Ar.Tok)) = 0) And (Pos('-', QTextAt(Ar.Tok)) = 0) Then EL('CbArgCopy(' + Ar.Addr + '+1,' + IStr(Ar.ConstLen - 1) + ');')
      Else If Ar.Kind = RK_NUMX Then EL('CbArgNum;')
      Else If (Mode = 0) And (Ar.Kind = RK_ITEM) Then EL('CbArgSet(' + Ar.Addr + ',' + Ar.Len + ');')
      Else If (Mode = 2) And Ar.IsNum Then Begin PushRef(Ar); EL('CbArgNum;'); End
      Else EL('CbArgCopy(' + Ar.Addr + ',' + Ar.Len + ');');
    End;
  End;
  Rt.Addr := '';
  If QAcc('RETURNING') Or QAcc('GIVING') Then Begin QOpt('INTO'); ParseTarget(Rt); End;
  BufInit(Ex); BufInit(NEx); HE := False; HN := False;
  While True Do
  Begin
    If PhraseIs('EXCEPTION', '') Or PhraseIs('OVERFLOW', '') Then Begin SkipPhrase(1); SubList(Ex); HE := True; End
    Else If NotPhraseIs('EXCEPTION', '') Or NotPhraseIs('OVERFLOW', '') Then Begin QNext; SkipPhrase(1); SubList(NEx); HN := True; End
    Else Break;
  End;
  If Pg > 0 Then
  Begin
    EL('G' + IStr(Pg) + '(' + IStr(N) + ');');
    If HN Then EBuf(NEx);
  End
  Else
  Begin
    Tv := NewTmpI;
    If HE Then EL(Tv + ':=CbDynCall(' + Nm.Addr + ',' + Nm.Len + ',' + IStr(N) + ',1);')
    Else EL(Tv + ':=CbDynCall(' + Nm.Addr + ',' + Nm.Len + ',' + IStr(N) + ',0);');
    If HE Then Begin EL('IF ' + Tv + '#0 THEN'); EBuf(Ex); If HN Then Begin EL('ELSE'); EBuf(NEx); End; EL('END;'); End
    Else If HN Then Begin EL('IF ' + Tv + '=0 THEN'); EBuf(NEx); EL('END;'); End;
  End;
  If Rt.Addr <> '' Then EL('CbGetRet(' + OpText(Rt) + ');');
  EL('CbArgEnd;');
  EndVerb('END-CALL');
End;

Procedure StCancel;
Var Nm : TRef; Pg : LongInt; IsLit : Boolean; S : String;
Begin
  QNext;
  While (QK = CK_STR) Or ((QK = CK_WORD) And Not IsStmtVerb) Do
  Begin
    IsLit := QK = CK_STR;
    S := QText;
    ParseOperand(Nm, True);
    Pg := 0;
    If IsLit Then Pg := FindProgByName(S);
    If Pg > 0 Then EL('C' + IStr(Pg) + ':=TRUE;')
    Else EL('CbDynCancel(' + Nm.Addr + ',' + Nm.Len + ');');
  End;
End;

{ ---------------- liste d'instructions ---------------- }

Procedure CobStatement;
Var W : String; T0 : LongInt;
Begin
  T0 := QP;
  EPos(QP);
  W := QText;
  If W = 'MOVE' Then StMove
  Else If W = 'DISPLAY' Then StDisplay
  Else If W = 'ACCEPT' Then StAccept
  Else If W = 'ADD' Then StAddSub(True)
  Else If W = 'SUBTRACT' Then StAddSub(False)
  Else If W = 'MULTIPLY' Then StMultiply
  Else If W = 'DIVIDE' Then StDivide
  Else If W = 'COMPUTE' Then StCompute
  Else If W = 'IF' Then StIf
  Else If W = 'EVALUATE' Then StEvaluate
  Else If W = 'PERFORM' Then StPerform
  Else If W = 'GO' Then StGo
  Else If W = 'CONTINUE' Then QNext
  Else If W = 'EXIT' Then StExit
  Else If W = 'STOP' Then StStop
  Else If W = 'GOBACK' Then StGoback
  Else If W = 'INITIALIZE' Then StInitialize
  Else If W = 'INSPECT' Then StInspect
  Else If W = 'STRING' Then StString
  Else If W = 'UNSTRING' Then StUnstring
  Else If W = 'SET' Then StSet
  Else If W = 'SEARCH' Then StSearch
  Else If W = 'OPEN' Then StOpen
  Else If W = 'CLOSE' Then StClose
  Else If W = 'READ' Then StRead
  Else If W = 'WRITE' Then StWrite(False)
  Else If W = 'REWRITE' Then StWrite(True)
  Else If W = 'DELETE' Then StDelete
  Else If W = 'START' Then StStart
  Else If W = 'SORT' Then StSort(False)
  Else If W = 'MERGE' Then StSort(True)
  Else If W = 'RELEASE' Then StRelease
  Else If W = 'RETURN' Then StReturn
  Else If W = 'CALL' Then StCall
  Else If W = 'CANCEL' Then StCancel
  Else If (W = 'UNLOCK') Or (W = 'COMMIT') Or (W = 'ROLLBACK') Then
  Begin
    QNext;
    If (QK = CK_WORD) And (FindFile(QText) > 0) Then QNext;
    QOpt('RECORD'); QOpt('RECORDS');
  End
  Else If W = 'NEXT' Then
  Begin
    QNext;
    QExp('SENTENCE');
    If SentWrap And (InlineDepth = SentInline) Then EL('EXIT;')
    Else QErrAt(T0, 'NEXT SENTENCE non permis ici');
  End
  Else
  Begin
    QErr('instruction ' + W + ' non prise en charge');
    QNext;
    While Not ((QK = CK_DOT) Or (QK = CK_EOF) Or IsStmtVerb) Do QNext;
  End;
  If QP = T0 Then QNext;
End;

Procedure StmtList;
Begin
  While (QK = CK_WORD) And IsStmtStart Do CobStatement;
  { mot inattendu au milieu d'une phrase }
  While (QK <> CK_DOT) And (QK <> CK_EOF) And Not ((QK = CK_WORD) And (QIs('ELSE') Or QIs('WHEN') Or QIs('END-IF') Or QIs('END-PERFORM') Or QIs('END-EVALUATE') Or QIs('END-SEARCH') Or
    QIs('NOT') Or QIs('AT') Or QIs('ON') Or QIs('INVALID') Or QIs('END') Or QIs('EXCEPTION') Or QIs('OVERFLOW') Or QIs('SIZE') Or QIs('END-READ') Or QIs('END-WRITE') Or QIs('END-RETURN') Or
    QIs('END-CALL') Or QIs('END-START') Or QIs('END-DELETE') Or QIs('END-REWRITE') Or QIs('END-STRING') Or QIs('END-UNSTRING') Or QIs('END-ADD') Or QIs('END-SUBTRACT') Or QIs('END-MULTIPLY') Or
    QIs('END-DIVIDE') Or QIs('END-COMPUTE') Or QIs('END-ACCEPT') Or QIs('END-DISPLAY') Or QIs('EOP') Or QIs('END-OF-PAGE') Or (Copy(QText, 1, 4) = 'END-'))) Do
  Begin
    QErr('instruction attendue au lieu de ' + QTokDesc(QP));
    QNext;
    While (QK <> CK_DOT) And (QK <> CK_EOF) And Not ((QK = CK_WORD) And IsStmtStart) Do QNext;
    While (QK = CK_WORD) And IsStmtStart Do CobStatement;
  End;
End;
{ ==================================================================== }
{ Partie C5 - Programmes : structure, disposition des donnees et       }
{ production du module Modula-2                                        }
{ ==================================================================== }
{ Passe 1 : chaque programme (IDENTIFICATION, ENVIRONMENT, DATA) est   }
{ analyse ; la PROCEDURE DIVISION n'est que parcourue pour y relever   }
{ les sections et les paragraphes. Les programmes contenus (nested)    }
{ suivent la PROCEDURE DIVISION de leur parent, avant END PROGRAM.     }
{ Un CALL 'NOM' qui ne trouve aucun programme fait chercher NOM.CBL    }
{ (ou .COB) dans le repertoire du source et ceux de /I:.               }
{ Disposition : chaque article recoit son deplacement dans sa racine,  }
{ chaque racine une zone ; puis la passe 2 produit le module :         }
{   MODULE CobProg ; variables des zones, procedures P<k>_<j> (une     }
{   par paragraphe), R<k> (execution d'une plage de paragraphes),      }
{   I<k> (valeurs initiales), G<k> (point d'entree du programme k),    }
{   Dyn (appel dynamique par nom) ; corps : reserve de litteraux,      }
{   images d'edition, zones, fichiers, puis appel du programme 1.      }
{ ==================================================================== }

Var
  ModB : TBuf;          { module produit }
  DeclB : TBuf;         { declarations globales }
  InitB : TBuf;         { corps du module : initialisations }
  ExtN : LongInt;
  ExtName : Array[1..64] Of String[40];
  ExtSize : Array[1..64] Of LongInt;
  MainProg : LongInt;
  KeepM2 : Boolean;     { option /M2 : garde le module produit }

Function LowStr(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := S;
  For I := 1 To Length(R) Do If (R[I] >= 'A') And (R[I] <= 'Z') Then R[I] := Chr(Ord(R[I]) + 32);
  LowStr := R;
End;

{ ---------------- passe 1 : structure ---------------- }

Function EndProgramLater(Const Nm : String) : Boolean;
Var I : LongInt;
Begin
  EndProgramLater := False;
  I := QP;
  While QKAt(I) <> CK_EOF Do
  Begin
    If QIsAt(I, 'END') And QIsAt(I + 1, 'PROGRAM') And (UpStr(QTextAt(I + 2)) = Nm) Then
    Begin
      EndProgramLater := True;
      Exit;
    End;
    Inc(I);
  End;
End;

Function ProcStop(I : LongInt) : Boolean;
Begin
  ProcStop := (QKAt(I) = CK_EOF) Or (QIsAt(I, 'END') And QIsAt(I + 1, 'PROGRAM')) Or IsProgStart(I);
End;

Function NewPara(Const Nm : String; Tok : LongInt; IsSect : Boolean) : LongInt;
Var P : PPara;
Begin
  If ParaCnt >= 8000 Then Fatal('trop de paragraphes');
  Inc(ParaCnt);
  New(P);
  FillChar(P^, SizeOf(TPara), 0);
  P^.Name := Nm;
  P^.Prog := CurProg;
  P^.Tok := Tok;
  P^.IsSect := IsSect;
  P^.Ln := FTok^[Tok].Ln; P^.Cl := FTok^[Tok].Cl;
  Paras[ParaCnt] := P;
  NewPara := ParaCnt;
End;

{ releve des paragraphes de la PROCEDURE DIVISION du programme courant }
Procedure ScanProcedure;
Var
  Pg : PProg; SentStart, InDecl : Boolean; Sec, J, K, F, I : LongInt; Nm : String;
Begin
  Pg := Progs[CurProg];
  Pg^.ParaFirst := ParaCnt + 1;
  SentStart := True;
  InDecl := False;
  Sec := 0;
  { instructions avant le premier paragraphe }
  If Not ProcStop(QP) And Not ((QKAt(QP) In [CK_WORD, CK_NUM]) And ((QKAt(QP + 1) = CK_DOT) Or QIsAt(QP + 1, 'SECTION'))) And Not QIs('DECLARATIVES') Then
    NewPara('', QP, False);
  While Not ProcStop(QP) Do
  Begin
    If SentStart And QIs('DECLARATIVES') And (QKAt(QP + 1) = CK_DOT) Then
    Begin
      InDecl := True;
      QNext; QNext;
      Continue;
    End;
    If SentStart And QIs('END') And QIsAt(QP + 1, 'DECLARATIVES') Then
    Begin
      InDecl := False;
      Sec := 0;
      QNext; QNext;
      If QK = CK_DOT Then QNext;
      Pg^.DeclLast := ParaCnt;
      Continue;
    End;
    If SentStart And (QK In [CK_WORD, CK_NUM]) And (QIsAt(QP + 1, 'SECTION') And ((QKAt(QP + 2) = CK_DOT) Or ((QKAt(QP + 2) = CK_NUM) And (QKAt(QP + 3) = CK_DOT)))) Then
    Begin
      Nm := QText;
      J := NewPara(Nm, QP, True);
      Paras[J]^.Decl := InDecl;
      If InDecl And (Pg^.DeclFirst = 0) Then Pg^.DeclFirst := J;
      Sec := J;
      Paras[J]^.Sect := J;
      Paras[J]^.Last := J;
      QNext; QNext;
      If QK = CK_NUM Then QNext;
      QNext;
      { USE ... dans une section declarative }
      If InDecl And QIs('USE') Then
      Begin
        K := QP;
        While Not (QKAt(K) In [CK_DOT, CK_EOF]) Do
        Begin
          If (QKAt(K) = CK_WORD) Then
          Begin
            F := FindFile(QTextAt(K));
            If (F > 0) And (Files[F]^.Prog = CurProg) Then Files[F]^.UsePara := J
            Else If QIsAt(K, 'INPUT') Or QIsAt(K, 'OUTPUT') Or QIsAt(K, 'I-O') Or QIsAt(K, 'EXTEND') Then
              For I := 1 To FileCnt Do
                If (Files[I]^.Prog = CurProg) And (Files[I]^.UsePara = 0) Then Files[I]^.UsePara := J;
          End;
          Inc(K);
        End;
      End;
      SentStart := True;
      Continue;
    End;
    If SentStart And (QK In [CK_WORD, CK_NUM]) And (QKAt(QP + 1) = CK_DOT) And Not ((QK = CK_WORD) And IsVerb(QText)) Then
    Begin
      J := NewPara(QText, QP, False);
      Paras[J]^.Decl := InDecl;
      Paras[J]^.Sect := Sec;
      If Sec > 0 Then Paras[Sec]^.Last := J;
      QNext; QNext;
      SentStart := True;
      Continue;
    End;
    SentStart := QK = CK_DOT;
    QNext;
  End;
  Pg^.ProcEnd := QP;
  Pg^.ParaLast := ParaCnt;
  { numeros des paragraphes ; doublons }
  K := 0;
  For J := Pg^.ParaFirst To Pg^.ParaLast Do
  Begin
    Inc(K);
    Paras[J]^.Num := K;
    If Not Paras[J]^.IsSect And (Paras[J]^.Last = 0) Then Paras[J]^.Last := J;
    If Paras[J]^.Name <> '' Then
      For I := Pg^.ParaFirst To J - 1 Do
        If (Paras[I]^.Name = Paras[J]^.Name) And (Paras[I]^.Sect = Paras[J]^.Sect) And (Paras[I]^.IsSect = Paras[J]^.IsSect) Then
          ErrorAt(Paras[J]^.Ln, Paras[J]^.Cl, 'paragraphe en double : ' + Paras[J]^.Name);
  End;
End;

Procedure ParseProgramUnit(Parent : LongInt);
Var Pg, SaveProg, I : LongInt; P : PProg; Nm : String; R : TRef; Q : TQuals; Amb : Boolean; It : LongInt;
Begin
  SaveProg := CurProg;
  Pg := NewProg(Parent);
  CurProg := Pg;
  P := Progs[Pg];
  ParseIdent(Pg);
  ParseEnvironment(Pg);
  P^.ItemFirst := ItemCnt + 1;
  P^.ParaFirst := ParaCnt + 1;
  P^.ParaLast := ParaCnt;
  ParseDataDivision(Pg);
  P^.ItemLast := ItemCnt;
  IndexItems(P^.ItemFirst, P^.ItemLast);
  If QIs('PROCEDURE') And QIsAt(QP + 1, 'DIVISION') Then
  Begin
    QNext; QNext;
    P^.HasProc := True;
    If QAcc('USING') Then
    Begin
      While (QK = CK_WORD) And Not QIs('RETURNING') Do
      Begin
        If QIs('BY') Then Begin QNext; QNext; Continue; End;
        If QAcc('REFERENCE') Or QAcc('VALUE') Or QAcc('CONTENT') Then Continue;
        It := FindData(QText, Q, 0, Amb);
        If (It = 0) Or (Items^[It]^.Sect <> SEC_LINK) Or (Items^[It]^.Parent <> 0) Then
          QErr('USING : article de niveau 01 ou 77 de la LINKAGE SECTION attendu : ' + QText)
        Else If P^.UsingN < 32 Then
        Begin
          Inc(P^.UsingN);
          P^.UsingItem[P^.UsingN] := It;
        End;
        QNext;
        While QIs('OF') Or QIs('IN') Do Begin QNext; QNext; End;
      End;
    End;
    If QAcc('RETURNING') Or QAcc('GIVING') Then
    Begin
      P^.ReturningTok := QP;
      QNext;
    End;
    QDot;
    P^.ProcTok := QP;
    ScanProcedure;
  End
  Else P^.ProcEnd := QP;
  { programmes contenus }
  Nm := P^.Name;
  While IsProgStart(QP) And EndProgramLater(Nm) Do ParseProgramUnit(Pg);
  If QIs('END') And QIsAt(QP + 1, 'PROGRAM') Then
  Begin
    QNext; QNext;
    If UpStr(QText) <> Nm Then QWarnAt(QP, 'END PROGRAM ' + QText + ' : le programme s''appelle ' + Nm);
    If QK In [CK_WORD, CK_STR] Then QNext;
    QDot;
  End;
  CurProg := SaveProg;
End;

{ recherche des sources des programmes appeles (CALL 'NOM') }
Function DiscoverCalls : Boolean;
Var I, N, K : LongInt; Nm, Path, Dir : String; Found : Boolean;
  Exts : Array[1..4] Of String[4];
Begin
  DiscoverCalls := False;
  Exts[1] := '.CBL'; Exts[2] := '.COB'; Exts[3] := '.cbl'; Exts[4] := '.cob';
  For I := 0 To FCnt - 2 Do
    If (FTok^[I].K = CK_WORD) And (TokText(FTok^[I]) = 'CALL') And (FTok^[I + 1].K = CK_STR) Then
    Begin
      Nm := TokText(FTok^[I + 1]);
      If (Nm = '') Or (FindProgByName(Nm) > 0) Then Continue;
      Found := False;
      For N := 0 To Opt.IncCnt Do
      Begin
        If N = 0 Then Dir := MainDir Else Dir := Opt.IncDirs[N];
        If (Dir <> '') And Not (Dir[Length(Dir)] In ['\', '/']) Then Dir := Dir + '/';
        For K := 1 To 4 Do
        Begin
          If Found Then Break;
          Path := Dir + Nm + Exts[K];
          If Not FileExists(Path) Then Path := Dir + UpStr(Nm) + Exts[K];
          If Not FileExists(Path) Then Path := Dir + LowStr(Nm) + Exts[K];
          If FileExists(Path) Then
          Begin
            Found := True;
            If SrcCnt >= MAX_FILES Then Exit;
            { deja lu ? }
            For N := 1 To SrcCnt Do If SrcName[N] = Path Then Found := False;
            If Not Found Then Begin Found := True; Break; End;
            Inc(SrcCnt);
            SrcName[SrcCnt] := Path;
            If Opt.Verbose Then OutLine('Appel de ' + Nm + ' : ' + Path);
            LexMainFile(Path, SrcCnt);
            ApplyReplace;
            DiscoverCalls := True;
            Exit;
          End;
        End;
        If Found Then Break;
      End;
    End;
End;

{ toutes les unites de compilation (QP au debut des jetons) }
Procedure ParseAll;
Begin
  ApplyReplace;
  QP := 0;
  Repeat
    While QKAt(QP) <> CK_EOF Do
    Begin
      If Not IsProgStart(QP) Then
      Begin
        QErr('IDENTIFICATION DIVISION ou PROGRAM-ID attendu au lieu de ' + QTokDesc(QP));
        While (QKAt(QP) <> CK_EOF) And Not IsProgStart(QP) Do QNext;
        Continue;
      End;
      ParseProgramUnit(0);
      If ErrLimitHit Then Exit;
    End;
    { fichier suivant }
    While (QP < FCnt) And (QKAt(QP) = CK_EOF) Do Inc(QP);
    If (QP >= FCnt) And (ErrCnt = 0) Then
      If DiscoverCalls Then Continue;
  Until QP >= FCnt;
End;

{ ---------------- disposition des donnees ---------------- }

Function FindSibling(It : LongInt; Const Nm : String) : LongInt;
Var C, Par : LongInt;
Begin
  FindSibling := 0;
  Par := Items^[It]^.Parent;
  If Par = 0 Then
  Begin
    { racine : racine precedente du meme programme et de la meme section }
    C := It - 1;
    While C >= Progs[Items^[It]^.Prog]^.ItemFirst Do
    Begin
      If (Items^[C]^.Parent = 0) And (Items^[C]^.Name = Nm) And (Items^[C]^.Level In [1, 77]) And (Items^[C]^.Sect = Items^[It]^.Sect) Then
      Begin FindSibling := C; Exit; End;
      Dec(C);
    End;
    Exit;
  End;
  C := Items^[Par]^.FirstChild;
  While (C <> 0) And (C <> It) Do
  Begin
    If Items^[C]^.Name = Nm Then FindSibling := C;
    C := Items^[C]^.NextSib;
  End;
End;

Procedure Lay(It, Ofs : LongInt);
Var P : PCItem; C, R, Cur, Mx, E : LongInt;
Begin
  P := Items^[It];
  P^.Ofs := Ofs;
  If Not P^.IsGroup Then Exit;
  Cur := Ofs; Mx := Ofs;
  C := P^.FirstChild;
  While C <> 0 Do
  Begin
    If Not (Items^[C]^.Level In [66, 88]) Then
    Begin
      If Items^[C]^.RedefTok >= 0 Then
      Begin
        R := FindSibling(C, QTextAt(Items^[C]^.RedefTok));
        If R = 0 Then
        Begin
          ErrorAt(Items^[C]^.Ln, Items^[C]^.Cl, 'REDEFINES : article inconnu ' + QTextAt(Items^[C]^.RedefTok));
          Lay(C, Cur);
          Cur := Cur + ItemTotal(C);
        End
        Else
        Begin
          Items^[C]^.Redef := R;
          Lay(C, Items^[R]^.Ofs);
          E := Items^[R]^.Ofs + ItemTotal(C);
          If E > Cur Then Cur := E;
        End;
      End
      Else
      Begin
        Lay(C, Cur);
        Cur := Cur + ItemTotal(C);
      End;
      If Cur > Mx Then Mx := Cur;
    End;
    C := Items^[C]^.NextSib;
  End;
  P^.Size := Mx - Ofs;
  If P^.Size = 0 Then P^.Size := 1;
End;

Var ResolveRoot : String;

Function ResolveName(Tok : LongInt; Pg : LongInt) : LongInt;
Var Q : TQuals; QN, Sv, SvP, It : LongInt; Amb : Boolean;
Begin
  ResolveName := 0;
  If Tok < 0 Then Exit;
  SvP := CurProg; CurProg := Pg;
  Sv := QP; QP := Tok;
  QN := 0;
  QNext;
  While (QIs('OF') Or QIs('IN')) And (QKAt(QP + 1) = CK_WORD) Do
  Begin
    QNext;
    If QN < 16 Then Begin Q[QN] := QText; Inc(QN); End;
    QNext;
  End;
  If (QN = 0) And (ResolveRoot <> '') Then Begin Q[0] := ResolveRoot; QN := 1; End;
  It := FindData(QTextAt(Tok), Q, QN, Amb);
  If It = 0 Then QErrAt(Tok, 'donn' + #130 + 'e inconnue : ' + QTextAt(Tok));
  QP := Sv; CurProg := SvP;
  ResolveName := It;
End;

Procedure NewArea(Pg : LongInt; Var A, Used : LongInt);
Begin
  If Progs[Pg]^.AreaN >= 16 Then Begin ErrorNoPos('trop de donn' + #130 + 'es dans ' + Progs[Pg]^.Name); Exit; End;
  A := Progs[Pg]^.AreaN;
  Inc(Progs[Pg]^.AreaN);
  Used := 0;
End;

Procedure LayoutProgram(Pg : LongInt);
Var
  P : PProg; I, F, R, Sz, A, Used, Lim, K, R1, R2, E : LongInt; It : PCItem; Pc : String; Fl : LongInt;
Begin
  P := Progs[Pg];
  CurProg := Pg;
  If Opt.Platform = PL_DOS Then Lim := MAX_AREA_DOS Else Lim := $7FFFFFF;
  { tailles et deplacements }
  For I := P^.ItemFirst To P^.ItemLast Do
  Begin
    It := Items^[I];
    If (It^.Parent = 0) And Not (It^.Level In [66, 78, 88]) And Not It^.IsConst Then Lay(I, 0);
    If It^.OccDepTok >= 0 Then It^.OccDep := ResolveName(It^.OccDepTok, Pg);
  End;
  { 66 RENAMES }
  For I := P^.ItemFirst To P^.ItemLast Do
  Begin
    It := Items^[I];
    If It^.Level <> 66 Then Continue;
    ResolveRoot := '';
    If (It^.Root > 0) And (It^.Root <> I) Then ResolveRoot := Items^[It^.Root]^.Name;
    R1 := ResolveName(It^.Ren1Tok, Pg);
    R2 := R1;
    If (R1 <> 0) And (It^.Ren2Tok >= 0) Then R2 := ResolveName(It^.Ren2Tok, Pg);
    ResolveRoot := '';
    If R1 = 0 Then Begin It^.Level := 88; It^.V88Cnt := 0; Continue; End;
    If R2 = 0 Then R2 := R1;
    It^.Root := Items^[R1]^.Root;
    It^.Ofs := Items^[R1]^.Ofs;
    E := Items^[R2]^.Ofs + ItemTotal(R2);
    It^.Size := E - It^.Ofs;
    If It^.Size <= 0 Then
    Begin
      ErrorAt(It^.Ln, It^.Cl, 'RENAMES : plage incorrecte');
      It^.Size := 1;
    End;
    If (R1 = R2) And Not Items^[R1]^.IsGroup Then
    Begin
      It^.Cat := Items^[R1]^.Cat; It^.Digits := Items^[R1]^.Digits; It^.Scale := Items^[R1]^.Scale;
      It^.Signed := Items^[R1]^.Signed; It^.SepSign := Items^[R1]^.SepSign; It^.LeadSign := Items^[R1]^.LeadSign;
      It^.PicTxt := Items^[R1]^.PicTxt; It^.IntDig := Items^[R1]^.IntDig; It^.FracDig := Items^[R1]^.FracDig;
      It^.Usage := Items^[R1]^.Usage;
    End
    Else
    Begin
      It^.IsGroup := True;
      It^.Cat := CAT_X;
    End;
    It^.Level := 1;
    It^.Parent := 0;
    It^.FirstChild := 0;
  End;
  { zones }
  A := -1; Used := 0;
  For I := P^.ItemFirst To P^.ItemLast Do
  Begin
    It := Items^[I];
    If (It^.Parent <> 0) Or (It^.Level In [66, 78, 88]) Or It^.IsConst Then Continue;
    If It^.Root <> I Then Continue;
    Sz := ItemTotal(I);
    If It^.Sect = SEC_LINK Then
    Begin
      Inc(P^.LinkN);
      It^.LinkNo := P^.LinkN;
      Continue;
    End;
    If It^.Based Then
    Begin
      Inc(P^.LinkN);
      It^.LinkNo := P^.LinkN;
      It^.Sect := SEC_LINK;
      Continue;
    End;
    If It^.Sect = SEC_LOCAL Then
    Begin
      If It^.RedefTok >= 0 Then
      Begin
        R := FindSibling(I, QTextAt(It^.RedefTok));
        If R > 0 Then Begin It^.AreaOfs := Items^[R]^.AreaOfs; Continue; End;
      End;
      It^.AreaOfs := P^.LocalSize;
      Inc(P^.LocalSize, Sz);
      Continue;
    End;
    If It^.IsExternal Then
    Begin
      K := 1;
      While (K <= ExtN) And (ExtName[K] <> It^.Name) Do Inc(K);
      If K > ExtN Then
      Begin
        If ExtN >= 64 Then Begin ErrorAt(It^.Ln, It^.Cl, 'trop de donn' + #130 + 'es EXTERNAL'); Continue; End;
        Inc(ExtN);
        ExtName[ExtN] := It^.Name;
        ExtSize[ExtN] := Sz;
      End
      Else If ExtSize[K] < Sz Then ExtSize[K] := Sz;
      It^.Area := K;
      Continue;
    End;
    { redefinition d'une racine, enregistrements d'un meme fichier }
    R := 0;
    If It^.RedefTok >= 0 Then
    Begin
      R := FindSibling(I, QTextAt(It^.RedefTok));
      If R = 0 Then ErrorAt(It^.Ln, It^.Cl, 'REDEFINES : article inconnu ' + QTextAt(It^.RedefTok));
    End
    Else If (It^.Sect = SEC_FILE) And (It^.FileNo > 0) Then
    Begin
      F := It^.FileNo;
      If Files[F]^.FirstRec = 0 Then Files[F]^.FirstRec := I
      Else R := Files[F]^.FirstRec;
      If Sz > Files[F]^.MaxRec Then Files[F]^.MaxRec := Sz;
      If (Files[F]^.MinRec = 0) Or (Sz < Files[F]^.MinRec) Then Files[F]^.MinRec := Sz;
    End;
    If R > 0 Then
    Begin
      It^.Area := Items^[R]^.Area;
      It^.AreaOfs := Items^[R]^.AreaOfs;
      E := It^.AreaOfs + Sz;
      If E > P^.AreaSize[It^.Area] Then
      Begin
        If E > Lim Then ErrorAt(It^.Ln, It^.Cl, 'zone de donn' + #130 + 'es trop grande pour la cible DOS : ' + It^.Name);
        P^.AreaSize[It^.Area] := E;
        If It^.Area = A Then Used := E;
      End;
      Continue;
    End;
    If Sz > Lim Then ErrorAt(It^.Ln, It^.Cl, 'article trop grand pour la cible DOS (' + IStr(Lim) + ' octets au plus) : ' + ItemName(I));
    { place pour le plus grand enregistrement d'un fichier }
    If (It^.Sect = SEC_FILE) And (It^.FileNo > 0) Then Sz := Sz;
    If (A < 0) Or (Used + Sz > Lim) Then NewArea(Pg, A, Used);
    If A < 0 Then Continue;
    It^.Area := A;
    It^.AreaOfs := Used;
    Inc(Used, Sz);
    { les enregistrements suivants du fichier peuvent etre plus grands }
    If (It^.Sect = SEC_FILE) And (It^.FileNo > 0) Then
    Begin
      K := I + 1;
      While K <= P^.ItemLast Do
      Begin
        If (Items^[K]^.Parent = 0) And (Items^[K]^.FileNo = It^.FileNo) And (Items^[K]^.Sect = SEC_FILE) And (ItemTotal(K) > Sz) And (Items^[K]^.Level = 1) Then
        Begin
          Inc(Used, ItemTotal(K) - Sz);
          Sz := ItemTotal(K);
        End;
        Inc(K);
      End;
    End;
    P^.AreaSize[A] := Used;
  End;
  { descripteurs, images d'edition }
  For I := P^.ItemFirst To P^.ItemLast Do
  Begin
    It := Items^[I];
    If (It^.Cat In [CAT_NE, CAT_XE]) And Not It^.IsGroup And (It^.PicNo = 0) Then
    Begin
      Inc(PicCnt);
      It^.PicNo := PicCnt;
      Pc := It^.PicTxt;
      Fl := 0;
      If P^.DecComma Then Fl := 1;
      If It^.BWZ Then Fl := Fl Or 2;
      Fl := Fl Or (P^.CurSign Shl 8);
      BufStr(PicDefs, 'CbPic(' + IStr(PicCnt) + ',' + KP(PoolAdd(Pc)) + ',' + IStr(Length(Pc)) + ',' + IStr(It^.IntDig) + ',' + IStr(It^.FracDig) + ',' + IStr(Fl) + ');'#10);
    End;
    It^.Desc := MakeDesc(I);
  End;
  { fichiers du programme }
  For F := 1 To FileCnt Do
    If Files[F]^.Prog = Pg Then
    Begin
      Files[F]^.RecKey := ResolveName(Files[F]^.RecKeyTok, Pg);
      Files[F]^.RelKey := ResolveName(Files[F]^.RelKeyTok, Pg);
      Files[F]^.Status := ResolveName(Files[F]^.StatusTok, Pg);
      Files[F]^.Vary := ResolveName(Files[F]^.VaryTok, Pg);
      For K := 1 To Files[F]^.AltN Do Files[F]^.AltKey[K] := ResolveName(Files[F]^.AltTok[K], Pg);
      If (Files[F]^.AssignKind = 2) Then
      Begin
        K := 0;
        If (Files[F]^.AssignTok >= 0) Then
        Begin
          CurProg := Pg;
          K := NameHash[NHash(UpStr(Files[F]^.AssignName))];
          While (K > 0) And Not ((Items^[K]^.Name = UpStr(Files[F]^.AssignName)) And ItemVisible(K, Pg)) Do K := Items^[K]^.HNext;
        End;
        If K > 0 Then Begin Files[F]^.AssignKind := 1; Files[F]^.AssignItem := K; End;
      End
      Else If Files[F]^.AssignKind = 1 Then Files[F]^.AssignItem := ResolveName(Files[F]^.AssignTok, Pg);
      If Not Files[F]^.HasFD Then WarnAt(Files[F]^.Ln, Files[F]^.Cl, 'fichier sans FD (inutilisable) : ' + Files[F]^.Name)
      Else If Files[F]^.FirstRec = 0 Then ErrorAt(Files[F]^.Ln, Files[F]^.Cl, 'fichier sans enregistrement : ' + Files[F]^.Name);
      If (Files[F]^.Org = ORG_IDX) And (Files[F]^.RecKey = 0) Then ErrorAt(Files[F]^.Ln, Files[F]^.Cl, 'fichier INDEXED sans RECORD KEY : ' + Files[F]^.Name);
    End;
End;

{ ---------------- passe 2 : production ---------------- }

Procedure DeclTemps(Var B : TBuf);
Var I : LongInt;
Begin
  If TmpI + TmpL > 0 Then
  Begin
    BufStr(B, 'VAR ');
    For I := 1 To TmpI Do Begin BufStr(B, 'ti' + IStr(I)); If (I < TmpI) Or (TmpL > 0) Then BufStr(B, ','); End;
    For I := 1 To TmpL Do Begin BufStr(B, 'tl' + IStr(I)); If I < TmpL Then BufStr(B, ','); End;
    BufStr(B, ':INTEGER;'#10);
  End;
  If TmpA > 0 Then
  Begin
    If TmpI + TmpL = 0 Then BufStr(B, 'VAR ');
    For I := 1 To TmpA Do Begin BufStr(B, 'ta' + IStr(I)); If I < TmpA Then BufStr(B, ','); End;
    BufStr(B, ':ADDRESS;'#10);
  End;
End;

Procedure ResetTemps;
Begin
  TmpI := 0; TmpA := 0; TmpL := 0; SlotTop := 0;
  MarkFile := -1; MarkLine := -1;
End;

{ fin du corps d'un paragraphe (debut du suivant ou fin de la division) }
Function ParaEndTok(J : LongInt) : LongInt;
Var Pg : PProg;
Begin
  Pg := Progs[Paras[J]^.Prog];
  If J < Pg^.ParaLast Then ParaEndTok := Paras[J + 1]^.Tok Else ParaEndTok := Pg^.ProcEnd;
End;

Function SentHasNext(I : LongInt) : Boolean;
Begin
  SentHasNext := False;
  While Not (QKAt(I) In [CK_DOT, CK_EOF]) Do
  Begin
    If QIsAt(I, 'NEXT') And QIsAt(I + 1, 'SENTENCE') Then Begin SentHasNext := True; Exit; End;
    Inc(I);
  End;
End;

Procedure GenParagraph(J : LongInt);
Var Body : TBuf; EndT : LongInt; Nm : String;
Begin
  CurPara := J;
  ResetTemps;
  BufInit(GB);
  Nm := 'P' + PgS + '_' + IStr(Paras[J]^.Num);
  QP := Paras[J]^.Tok;
  EndT := ParaEndTok(J);
  If Paras[J]^.Name <> '' Then
  Begin
    While (QP < EndT) And (QK <> CK_DOT) Do QNext;
    If QK = CK_DOT Then QNext;
  End;
  While QP < EndT Do
  Begin
    If QK = CK_DOT Then Begin QNext; Continue; End;
    If QIs('DECLARATIVES') Then Begin QNext; Continue; End;
    If QIs('END') And QIsAt(QP + 1, 'DECLARATIVES') Then Begin QNext; QNext; Continue; End;
    If QIs('USE') Then
    Begin
      While (QP < EndT) And (QK <> CK_DOT) Do QNext;
      Continue;
    End;
    If Not ((QK = CK_WORD) And IsStmtStart) Then
    Begin
      QErr('instruction attendue au lieu de ' + QTokDesc(QP));
      While (QP < EndT) And (QK <> CK_DOT) Do QNext;
      Continue;
    End;
    SentWrap := SentHasNext(QP);
    SentInline := InlineDepth;
    If SentWrap Then EL('LOOP');
    StmtList;
    If SentWrap Then EL('EXIT END;');
    SentWrap := False;
    If QK <> CK_DOT Then
    Begin
      If QP < EndT Then
      Begin
        QErr('point attendu au lieu de ' + QTokDesc(QP));
        While (QP < EndT) And (QK <> CK_DOT) Do QNext;
      End
      Else If Not ProcStop(QP) Then QWarnAt(QP, 'point attendu ' + #133 + ' la fin du paragraphe');
    End;
  End;
  BufStr(ModB, 'PROCEDURE ' + Nm + ';'#10);
  DeclTemps(ModB);
  BufStr(ModB, 'BEGIN'#10);
  BufAppend(ModB, GB);
  BufStr(ModB, #10'END ' + Nm + ';'#10#10);
End;

Function RootAddr(I : LongInt) : String;
Var Ofs : LongInt; B : String;
Begin
  B := RootBase(I, Ofs);
  If Ofs <> 0 Then RootAddr := B + '+' + IStr(Ofs) Else RootAddr := B;
End;

{ valeurs initiales d'une section (WS, FILE, LOCAL) }
Procedure GenSectInit(Pg, Sect : LongInt);
Var I : LongInt; RP : TInitRepl; It : PCItem;
Begin
  RP.N := 0;
  For I := Progs[Pg]^.ItemFirst To Progs[Pg]^.ItemLast Do
  Begin
    It := Items^[I];
    If (It^.Parent <> 0) Or (It^.Root <> I) Or (It^.Level In [66, 78, 88]) Or It^.IsConst Then Continue;
    If It^.Sect = SEC_HIDDEN Then
    Begin
      If Sect = SEC_WS Then EL('CbPushI(1);CbPop(' + RootAddr(I) + ',4,' + IStr(It^.Desc) + ',0);');
      Continue;
    End;
    If It^.Sect <> Sect Then Continue;
    If It^.IsExternal Then Continue;
    If It^.RedefTok >= 0 Then Continue;
    GenInit(I, RootAddr(I), IM_VALUE Or IM_DEFAULT Or IM_FILLER, RP);
  End;
End;

Procedure GenProgram(Pg : LongInt);
Var P : PProg; J, K, NFirst, NLast, I, Fn : LongInt; Ks, B : String; RP : TInitRepl; R : TRef;
Begin
  P := Progs[Pg];
  CurProg := Pg;
  Ks := IStr(Pg);
  { paragraphes }
  For J := P^.ParaFirst To P^.ParaLast Do
  Begin
    GenParagraph(J);
    If ErrLimitHit Then Exit;
  End;
  { R<k> : execution d'une plage }
  BufStr(ModB, 'PROCEDURE R' + Ks + '(a,b:INTEGER);'#10'VAR p:INTEGER;'#10'BEGIN'#10'p:=a;'#10'LOOP'#10'Gt:=0;'#10);
  If P^.ParaLast >= P^.ParaFirst Then
  Begin
    BufStr(ModB, 'CASE p OF'#10);
    For J := P^.ParaFirst To P^.ParaLast Do
    Begin
      If J > P^.ParaFirst Then BufStr(ModB, '|');
      BufStr(ModB, IStr(Paras[J]^.Num) + ':P' + Ks + '_' + IStr(Paras[J]^.Num) + #10);
    End;
    BufStr(ModB, 'ELSE END;'#10);
  End;
  BufStr(ModB, 'IF X' + Ks + ' THEN RETURN END;'#10'IF Gt>0 THEN p:=Gt ELSE'#10'IF Gt<0 THEN p:=-Gt END;'#10'IF p>=b THEN RETURN END;'#10'INC(p)'#10'END'#10'END'#10'END R' + Ks + ';'#10#10);
  { I<k> : valeurs initiales }
  ResetTemps;
  BufInit(GB);
  GenSectInit(Pg, SEC_WS);
  GenSectInit(Pg, SEC_FILE);
  BufStr(ModB, 'PROCEDURE I' + Ks + ';'#10);
  DeclTemps(ModB);
  BufStr(ModB, 'BEGIN'#10);
  BufAppend(ModB, GB);
  BufStr(ModB, #10'END I' + Ks + ';'#10#10);
  { G<k> : point d'entree }
  ResetTemps;
  BufInit(GB);
  NFirst := 0; NLast := 0;
  For J := P^.ParaFirst To P^.ParaLast Do
    If Not Paras[J]^.Decl Then
    Begin
      If NFirst = 0 Then NFirst := Paras[J]^.Num;
      NLast := Paras[J]^.Num;
    End;
  If P^.LocalSize > 0 Then
  Begin
    EL('os:=S' + Ks + ';S' + Ks + ':=CbAlloc(' + IStr(P^.LocalSize) + ');');
    GenSectInit(Pg, SEC_LOCAL);
  End;
  B := '';
  For K := 1 To P^.UsingN Do
    EL('L' + Ks + '_' + IStr(Items^[P^.UsingItem[K]]^.LinkNo) + ':=CbArgAddr(' + IStr(K) + ');');
  EL('CbSetArgc(argc);');
  EL('X' + Ks + ':=FALSE;');
  If NFirst > 0 Then EL('R' + Ks + '(' + IStr(NFirst) + ',' + IStr(NLast) + ');');
  If P^.ReturningTok >= 0 Then
  Begin
    QP := P^.ReturningTok;
    ParseRef(R, True);
    EL('CbSetRet(' + OpText(R) + ');');
  End;
  If P^.LocalSize > 0 Then EL('CbFree(S' + Ks + ',' + IStr(P^.LocalSize) + ');S' + Ks + ':=os;');
  BufStr(ModB, 'PROCEDURE G' + Ks + '(argc:INTEGER);'#10);
  BufStr(ModB, 'VAR ox:BOOLEAN; os:ADDRESS;');
  For K := 1 To P^.LinkN Do BufStr(ModB, 'ol' + IStr(K) + ',');
  If P^.LinkN > 0 Then BufStr(ModB, 'oz:ADDRESS;');
  BufStr(ModB, #10);
  DeclTemps(ModB);
  BufStr(ModB, 'BEGIN'#10);
  BufStr(ModB, 'ox:=X' + Ks + ';');
  For K := 1 To P^.LinkN Do BufStr(ModB, 'ol' + IStr(K) + ':=L' + Ks + '_' + IStr(K) + ';');
  BufStr(ModB, #10);
  If P^.IsInitial Then BufStr(ModB, 'I' + Ks + ';'#10)
  Else BufStr(ModB, 'IF NOT F' + Ks + ' OR C' + Ks + ' THEN F' + Ks + ':=TRUE;C' + Ks + ':=FALSE;I' + Ks + ' END;'#10);
  BufAppend(ModB, GB);
  BufStr(ModB, #10'X' + Ks + ':=ox;');
  For K := 1 To P^.LinkN Do BufStr(ModB, 'L' + Ks + '_' + IStr(K) + ':=ol' + IStr(K) + ';');
  BufStr(ModB, #10'END G' + Ks + ';'#10#10);
  { declarations globales du programme }
  BufStr(DeclB, 'X' + Ks + ',C' + Ks + ',F' + Ks + ':BOOLEAN;'#10);
  For K := 0 To P^.AreaN - 1 Do BufStr(DeclB, 'A' + Ks + '_' + IStr(K) + ':ADDRESS;'#10);
  If P^.LocalSize > 0 Then BufStr(DeclB, 'S' + Ks + ':ADDRESS;'#10);
  For K := 1 To P^.LinkN Do BufStr(DeclB, 'L' + Ks + '_' + IStr(K) + ':ADDRESS;'#10);
  { allocation des zones }
  For K := 0 To P^.AreaN - 1 Do
    BufStr(InitB, 'A' + Ks + '_' + IStr(K) + ':=CbAlloc(' + IStr(P^.AreaSize[K]) + ');'#10);
  BufStr(InitB, 'CbProg(' + Ks + ',' + KP(PoolAdd(P^.Name)) + ',' + IStr(Length(P^.Name)) + ');'#10);
End;

{ declarations des fichiers (corps du module) }
Procedure GenFiles;
Var F, K, Fl, It : LongInt; P : PCobFile; Nm, Ra, S : String;
Begin
  For F := 1 To FileCnt Do
  Begin
    P := Files[F];
    If P^.FirstRec = 0 Then Continue;
    CurProg := P^.Prog;
    Ra := SimpleAddr(P^.FirstRec);
    Nm := P^.AssignName;
    If (P^.AssignKind = 2) Then
    Begin
      S := UpStr(Nm);
      If (S = 'DISK') Or (S = 'RANDOM') Or (S = 'SEQUENTIAL') Or (S = '') Then Nm := P^.Name;
    End
    Else If P^.AssignKind = 3 Then Nm := ':KBD'
    Else If P^.AssignKind = 4 Then Nm := ':CON'
    Else If P^.AssignKind = 5 Then Nm := ':PRN'
    Else If P^.AssignKind = 1 Then Nm := '';
    If Nm = '' Then Nm := P^.Name;
    Fl := 0;
    If P^.Optional Then Fl := Fl Or 1;
    If P^.IsSort Then Fl := Fl Or 2;
    If P^.Status > 0 Then Fl := Fl Or 4;
    BufStr(InitB, 'CbFDef(' + IStr(P^.RtNo) + ',' + IStr(P^.Org) + ',' + IStr(P^.Access) + ',' + Ra + ',' + IStr(P^.MaxRec) + ',' + IStr(P^.MinRec) + ',' + IStr(Fl) + ',' +
      KP(PoolAdd(Nm)) + ',' + IStr(Length(Nm)) + ',' + NameLit(P^.Name) + ');'#10);
    If P^.Status > 0 Then BufStr(InitB, 'CbFStat(' + IStr(P^.RtNo) + ',' + SimpleAddr(P^.Status) + ');'#10);
    If P^.RecKey > 0 Then
      BufStr(InitB, 'CbFKey(' + IStr(P^.RtNo) + ',0,' + IStr(Items^[P^.RecKey]^.Ofs) + ',' + IStr(Items^[P^.RecKey]^.Size) + ',0);'#10);
    For K := 1 To P^.AltN Do
      If P^.AltKey[K] > 0 Then
      Begin
        If P^.AltDup[K] Then Fl := 1 Else Fl := 0;
        BufStr(InitB, 'CbFKey(' + IStr(P^.RtNo) + ',' + IStr(K) + ',' + IStr(Items^[P^.AltKey[K]]^.Ofs) + ',' + IStr(Items^[P^.AltKey[K]]^.Size) + ',' + IStr(Fl) + ');'#10);
      End;
    If P^.RelKey > 0 Then BufStr(InitB, 'CbFRelKey(' + IStr(P^.RtNo) + ',' + SimpleOp(P^.RelKey) + ');'#10);
    If P^.Vary > 0 Then BufStr(InitB, 'CbFVar(' + IStr(P^.RtNo) + ',' + SimpleOp(P^.Vary) + ');'#10);
  End;
End;

{ reserve de litteraux : en hexadecimal par morceaux }
Procedure GenPool;
Var I, N : LongInt; S : String; Hx : String[16];
Begin
  Hx := '0123456789ABCDEF';
  EL('KP:=CbAlloc(' + IStr(PoolB.Len + 1) + ');');
  I := 0;
  While I < PoolB.Len Do
  Begin
    S := 'CbPoolX(KP+' + IStr(I) + ',"';
    N := 0;
    While (I < PoolB.Len) And (N < 100) Do
    Begin
      S := S + Hx[PoolB.P^[I] Shr 4 + 1] + Hx[PoolB.P^[I] And 15 + 1];
      Inc(I); Inc(N);
    End;
    EL(S + '");');
  End;
End;

Const
  COBLIB_NAMES_N = 5;
  COBLIB_NAMES : Array[1..COBLIB_NAMES_N] Of String[210] = (
    'CbStart,CbStop,CbStopRun,CbPause,CbAlloc,CbFree,CbPoolX,CbPic,CbProg,CbSp,CbPush,CbPushI,CbAdd,CbSub,CbSubR,CbMul,CbDiv,CbDivR,CbPow,CbNeg,CbDup,CbPop,CbPopInt,CbDivRem,CbSzClr,CbSzErr,CbCmpTop,CbSgn',
    'CbSave,CbLoad,CbMove,CbInitItem,CbCmp,CbInt,CbSubN,CbRMo,CbRMl,CbIsNum,CbIsAlpha,CbIsClass,CbSign,CbDisp,CbDispN,CbDispEnd,CbAcc,CbAccept,CbStrInit,CbStrAdd,CbStrEnd,CbUnsInit,CbUnsDelim,CbUnsInto',
    'CbUnsEnd,CbInsInit,CbInsTal,CbInsRep,CbInsBA,CbInsConv,CbInsRun,CbFDef,CbFKey,CbFStat,CbFRelKey,CbFVar,CbOpen,CbClose,CbRead,CbWrite,CbRewrite,CbDelete,CbStartF,CbIoOk,CbRecLen,CbSrtNew,CbSrtKey',
    'CbSrtUsing,CbSrtRun,CbSrtGiving,CbSrtEnd,CbRelease,CbReturn,CbSrtTbl,CbSrtTblRun,CbArgN,CbArgX,CbFN,CbFX,CbArgBegin,CbArgSet,CbArgCopy,CbArgPtr,CbArgNum,CbArgEnd,CbArgAddr,CbSetArgc,CbSetRet,CbGetRet',
    'CbDynCall,CbDynCancel,CbSetDyn,CbGetPtr,CbPutPtr,CbSubs,CbPushA');

{ module complet }
Procedure GenModule;
Var Pg, K : LongInt; Names : String;
Begin
  BufInit(ModB); BufInit(DeclB); BufInit(InitB);
  For Pg := 1 To ProgCnt Do
  Begin
    LayoutProgram(Pg);
    If ErrLimitHit Then Exit;
  End;
  If ErrCnt > 0 Then Exit;
  { procedures en avant }
  For Pg := 1 To ProgCnt Do
  Begin
    BufStr(ModB, 'PROCEDURE R' + IStr(Pg) + '(a,b:INTEGER); FORWARD;'#10);
    BufStr(ModB, 'PROCEDURE G' + IStr(Pg) + '(argc:INTEGER); FORWARD;'#10);
  End;
  For Pg := 1 To ProgCnt Do
  Begin
    GenProgram(Pg);
    If ErrLimitHit Then Exit;
  End;
  { appel dynamique }
  BufStr(ModB, 'PROCEDURE Dyn(n,argc:INTEGER; cancel:BOOLEAN);'#10'BEGIN'#10'CASE n OF'#10);
  For Pg := 1 To ProgCnt Do
  Begin
    If Pg > 1 Then BufStr(ModB, '|');
    BufStr(ModB, IStr(Pg) + ':IF cancel THEN C' + IStr(Pg) + ':=TRUE ELSE G' + IStr(Pg) + '(argc) END'#10);
  End;
  BufStr(ModB, 'ELSE END'#10'END Dyn;'#10#10);
  GenFiles;
  { texte final : en-tete, declarations, procedures, corps }
  BufInit(GB);
  EL('MODULE CobProg;');
  EL('FROM SYSTEM IMPORT ADDRESS, ADR;');
  E('FROM COBLIB IMPORT ');
  For K := 1 To COBLIB_NAMES_N Do
  Begin
    E(COBLIB_NAMES[K]);
    If K < COBLIB_NAMES_N Then EL(',') Else EL(';');
  End;
  EL('VAR Gt:INTEGER; KP:ADDRESS;');
  For K := 1 To ExtN Do EL('E' + IStr(K) + ':ADDRESS;');
  BufAppend(GB, DeclB);
  BufAppend(GB, ModB);
  EL('BEGIN');
  EL('CbStart;');
  GenPool;
  BufAppend(GB, PicDefs);
  For K := 1 To ExtN Do EL('E' + IStr(K) + ':=CbAlloc(' + IStr(ExtSize[K]) + ');');
  BufAppend(GB, InitB);
  EL('CbSetDyn(Dyn);');
  EL('G1(0);');
  EL('CbStop');
  EL('END CobProg.');
  ModB := GB;
  BufInit(GB);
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

Function Z2(V : Word) : String;
Begin
  If V < 10 Then Z2 := '0' + IStr(V) Else Z2 := IStr(V);
End;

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
  PpSyms := ';M2C;COBOL;';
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
  NoChk := Opt.NoChecks;
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, Se, Cs);
  CompDate := IStr(Y) + Z2(Mo) + Z2(D) + Z2(H) + Z2(Mi) + Z2(Se) + '00+0000';
  InitUniverse;
  BackendInit;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  LoadLibrary;
  { lecture des sources COBOL (COPY et REPLACE compris) }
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
    LexMainFile(Nm, I);
  End;
  StepDone('lecture');
  If ErrCnt > 0 Then FailNow;
  { analyse des programmes, puis traduction en Modula-2 }
  PrgSet(2, 20);
  ParseAll;
  StepDone('syntaxe');
  If ErrCnt > 0 Then FailNow;
  PrgSet(3, 30);
  GenModule;
  StepDone('traduction');
  If ErrCnt > 0 Then FailNow;
  If KeepM2 Then SaveFile(ChangeExt(Opt.OutFile, '.M2'), ModB);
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
    OutLine('COBOLC: erreur: le code produit pour ce programme a ' + #130 + 't' + #130 + ' refus' + #130 + ' (d' + #130 + 'faut du traducteur)');
    FailNow;
  End;
  { bibliotheque COBLIB }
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(ProgCnt) + ' programme(s) COBOL, ' + IStr(ParaCnt) + ' paragraphe(s)');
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
  HelpLine('Usage : COBOLC [options] programme.cbl [autres sources .cbl/.cob]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des COPY (.CPY) et des sous-programmes, ou /I:A;B');
  HelpLine(' /FREE, /FIXED  format du source : libre ou fixe (colonnes 7 ' + #133 + ' 72) ; d' + #130 + 'faut : deviner');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (indices, r' + #130 + 'f' + #130 + 'rences partielles)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZCOBC.PRG (Cobol Developer)');
  HelpLine(' /M2            garde aussi le texte interm' + #130 + 'diaire (programme.M2)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('COBOL-85 et une partie de COBOL 2002 : format fixe et libre, COPY/REPLACE, fichiers');
  HelpLine('LINE SEQUENTIAL, SEQUENTIAL, RELATIVE et INDEXED, SORT/MERGE, fonctions intrins' + #138 + 'ques,');
  HelpLine('CALL de programmes contenus ou d''autres sources (NOM.CBL cherch' + #130 + ' dans le r' + #130 + 'pertoire).');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('COBOLC ' + M2C_VERSION + ' - compilateur COBOL pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('COBOLC: erreur: ' + S);
  OutLine('COBOLC /? pour l''aide');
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
      Else If (U = 'FREE') Then Begin CobFree := True; CobFixed := False; End
      Else If (U = 'FIXED') Then Begin CobFixed := True; CobFree := False; End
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
  If Opt.Version Then Begin OutLine('COBOLC ' + M2C_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
