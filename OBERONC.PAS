{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: OBERONC - compilateur Oberon pour OS/2, Windows et DOS.
}

{
  OBERONC - compilateur Oberon en un seul fichier pour OS2-Zero
  ==============================================================

  OBERONC lit des sources Oberon (.OBN, .OB, .MOD, .OBR) et ecrit lui-meme
  un executable, sans assembleur ni editeur de liens :

    OBERONC [options] fichier.obn [autres modules .obn ...]

    /T:OS2        executable LX 32 bits (OS/2 2.x et suivants, OS2-Zero),
                  n'important que DOSCALLS.DLL (par ordinal) - par defaut
    /T:WIN        executable PE 32 bits console (Windows, OS2-Zero), qui
                  importe KERNEL32.DLL
    /T:DOS        executable MZ 16 bits (8086) pour MS-DOS (et la machine
                  virtuelle DOS d'OS2-Zero)
    /O:fichier    nom de l'executable (defaut : nom du premier source)
    /I:rep        repertoire des modules importes ; repetable, ou plusieurs
                  repertoires separes par ; (/I:A;B)
    /SYNTAX       analyse seulement (syntaxe et semantique), sans executable
    /ERRLIMIT:n   arret apres n erreurs (100 par defaut)
    /FULLPATHS    noms de fichiers tels que donnes (chemins) dans les messages
    /NOLOGO       sans le titre ; /NOWARN sans avertissement ; /NOCHECKS sans
                  controle a l'execution ; /STACK:octets taille de la pile
    /PRG          progression dans \SHAREMEM\ZOBC.PRG (pour Oberon Developer)
    /V, /TIME     details et duree des etapes ; /?, /H aide

  Messages (comme MODULA2C, ADAC et CSC, lus par l'EDI Oberon Developer) :
    fichier.obn(ligne,colonne): erreur: message
    fichier.obn(ligne,colonne): avertissement: message
    OBERONC: erreur: message               (ligne de commande, fichiers)
    OBLIB(ligne,colonne): erreur: ...      (bibliotheque integree)
    Compilation reussie|echouee : n erreur(s), m avertissement(s) ...
  Code de sortie : 0 reussite, 1 erreurs, 2 ligne de commande incorrecte.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZOBC.PRG de 4096 octets,
  creee par DosAllocSharedMem ou ouverte par DosGetNamedSharedMem :
    +0 signature 5053435Ah, +4 etape (0 debut, 1 lecture, 2 syntaxe,
    3 semantique, 4 code, 5 bibliotheque, 6 ecriture, 7 reussi, 8 erreurs),
    +8 ligne, +12 lignes au total, +16 pourcentage, +20 erreurs,
    +24 avertissements, +28 numero du fichier, +32 nombre de fichiers,
    +36 compteur (change a chaque mise a jour), +40 nom du fichier (ASCIIZ).

  Modules : le premier fichier est le module principal ; son corps
  (BEGIN ... END Nom.) est le programme. Un module importe (IMPORT M ou
  IMPORT A := M) est cherche dans le repertoire du programme puis dans les
  repertoires /I: : M.Obn, .Ob, .Mod, .Obr (en majuscules, minuscules et
  sous la forme ecrite), avec les variantes 8.3 (8 premiers caracteres du
  nom) ; puis dans la bibliotheque integree. Les fichiers donnes apres le
  premier sont lus d'abord (ils remplacent une recherche). Un module est
  traduit en entier a sa premiere importation ; l'importation circulaire
  est refusee. Tout est lie dans un seul executable ; les modules sont
  initialises dans l'ordre des importations (le support d'execution OBRTS
  d'abord, le module principal en dernier).

  Langage : Oberon (Wirth 1990) avec les apports d'Oberon-2 et
  d'Oberon-07, sensible a la casse, commentaires (* *) emboitables.
  - Types : BOOLEAN, CHAR, SHORTINT (16 bits), INTEGER et LONGINT (32
    bits), BYTE, REAL (32 bits), LONGREAL (64 bits), SET (0..31) ;
    tableaux (ARRAY n, m OF T), articles et extension d'articles
    (RECORD (Base) ... END), pointeurs (POINTER TO, vers un article ou un
    tableau ouvert, POINTER TO ARRAY OF ARRAY OF T), types procedure.
  - Declarations : CONST, TYPE, VAR, PROCEDURE ; marques d'exportation *
    et - (lecture seule) ; declaration anticipee PROCEDURE ^ ; procedures
    emboitees ; procedures liees a un type (Oberon-2) avec recepteur
    (p : P) ou (VAR r : R), redefinition et appel du parent p.M^ ;
    tableaux ouverts a plusieurs dimensions en parametre (ARRAY OF ARRAY
    OF T, LEN(a, n)) ; parametres VAR de type article (avec leur type
    dynamique).
  - Instructions : affectation, appel, IF/ELSIF/ELSE, CASE (valeurs,
    intervalles a..b, ELSE ; CASE sur le type d'un pointeur d'Oberon-07),
    WHILE avec ELSIF (Oberon-07), REPEAT, FOR ... BY, LOOP/EXIT, WITH a
    gardes de type (Oberon-2 : v : T DO ... | v : U DO ... ELSE ...),
    RETURN (aussi en fin de corps, Oberon-07).
  - Expressions : + - * / DIV MOD & OR ~, comparaisons, IN, IS, gardes de
    type p(T), operations d'ensembles + - * /, comparaison de chaines,
    constantes calculees, conversion entier -> reel implicite (et /
    entre entiers rend un reel). Litteraux : 255, 0FFH (de 80000000H a
    0FFFFFFFFH : motif de 32 bits, donc negatif), 41X, 1.5E3, 1.5D3,
    "chaine" ou 'chaine'.
  - Procedures standard : ABS, ASH, ASR, LSL, ROR, CAP, CHR, ORD, ODD,
    ENTIER, FLOOR, FLT, LONG, SHORT, LEN, MAX, MIN, SIZE, NEW (NEW(p),
    NEW(p, n, ...) pour un tableau ouvert), DISPOSE (met le pointeur a NIL),
    COPY, INC, DEC, INCL, EXCL, HALT, ASSERT(b[, n]), PACK, UNPK ;
    SYSTEM : ADDRESS, BYTE, WORD, ADR, VAL, GET, PUT, MOVE, BIT, LSH, ROT,
    SIZE, NEW, et les extensions SHL, SHR, BITAND, BITOR, BITXOR
    (GETREG et PUTREG sont refuses : pas d'acces aux registres).
  - Controles a l'execution (/NOCHECKS pour les retirer) : indices,
    pointeur NIL, garde de type, WITH ou CASE de type sans branche,
    ASSERT, division par zero, pile ; le message donne le fichier et la
    ligne. L'arithmetique des entiers est modulo 2^32 (pas de controle de
    debordement, comme en Oberon).
  - Tas : NEW sans liberation (pas de ramasse-miettes) ; chaque bloc porte
    en tete le descripteur de son type (extension, table des methodes).
  - Ecarts volontaires (compatibilite avec les exemples de DEV-COOLS) : un
    CASE sur des valeurs sans ELSE ne fait rien si aucune branche ne
    convient ; CHAR, BOOLEAN et INTEGER se convertissent implicitement
    entre eux avec un avertissement (Out.Char(65), Out.Int(ODD(3))).
  - Non pris en charge : HUGEINT (entiers de 64 bits), ramasse-miettes,
    procedures de module chargees dynamiquement (commandes d'Oberon
    System), constructeurs d'articles.

  Bibliotheque integree (ecrite en Oberon, rangee plus bas dans les lignes
  OBLIB_LINES et compilee avec le programme, seulement les modules
  importes) : Out, In, Files, Math, MathL, Strings, Input (Oakwood), Err,
  Args, Bit, Timer, Random, Conv, Heap, DynLink et Coroutines (modules de
  DEV-COOLS), SYSTEM (dans le compilateur) ; deux modules internes : OBRTS
  (support d'execution : couche du systeme, DOSCALLS pour OS/2, KERNEL32
  pour Windows, INT 21h pour DOS ; sortie tamponnee, tas, erreurs
  d'execution, coroutines) et OBFMT (conversions des nombres). Les lignes
  de la bibliotheque passent par un preprocesseur (#IF OS2 / WIN32 / DOS
  / LINUX, #ELSIF, #ELSE, #END). OBRTS et OBFMT viennent du support
  d'execution de MODULA2C, traduit de Modula-2 en Oberon.

  Organisation du programme (parties) : 1 utilitaires, tampons, options
  et messages ; 2 lexeur ; 3 types, objets et portees ; 4 contexte de
  production du code, jetons et unites ; 5 expressions, designateurs,
  descripteurs de types ; 6 appels et instructions ; 7 declarations et
  corps differes ; 8 modules, fichiers et point d'entree ; 9
  representation intermediaire (machine a pile) ; 10 generateurs de code
  80386 (LX, PE) et 8086 (MZ) et ecriture des executables ; 11
  bibliotheque integree ; 12 programme principal. Pas d'arbre syntaxique :
  le source est traduit directement en code intermediaire pendant
  l'analyse (descente recursive), comme dans les compilateurs en une passe
  de Wirth ; les jetons sont gardes en memoire pour traduire le corps des
  procedures a la fin des declarations de leur bloc.

  Origine : les compilateurs Oberon du depot DEV-COOLS du meme auteur,
  OBERCW32 (Oberon vers 80386 / PE Win32), OBERON86 (Oberon vers 8086) et
  OBERON2C (Oberon-2 vers C), avec leurs exemples SAMPLES/OBERON (memes
  modules Out, In, Files, Math, Bit, Timer, Err, Args, Random, Conv, Heap,
  DynLink, Coroutines, memes conventions) ; l'infrastructure (options,
  messages, representation intermediaire, generateurs de code des trois
  cibles, support d'execution) vient de MODULA2C, le compilateur Modula-2
  d'OS2-Zero, dont l'arriere vient d'ADAC, de CSC, de TPCW32 et d'OS2PC.
  OBERONC y ajoute un avant Oberon complet (lexeur, analyse, semantique),
  les modules separes, les objets (extension, methodes) et les trois
  cibles.

  Compilation : OS2PC -Q OBERONC.PAS OBERONC.EXE (cible -COS2 par
  defaut) ; le meme source se compile avec Free Pascal (fpc -Mtp
  OBERONC.PAS) pour des essais sous Linux, ou OBERONC accepte en plus la
  cible cachee /T:LINUX (ELF i386, appels systeme int 80h).

  Optimisations d'OS2PC (demande 367) : directive OPTIMIZATION
  REGVAR,PEEPHOLE (sous IFDEF OS2PC) et des routines courtes marquees
  Register (parametres dans EAX, EDX et ECX) : tampons (BufB, BufW, BufD,
  BufZero, BufMem...), noms (NameHashOf, NameSame, NameIdP), lexeur
  (LxCh, IsIdCh, AddTok, LexStrLit...), table des objets (FindIn,
  AddToScope, ObjHashOf), sortes de types (BaseOf, TClass, IsInt,
  IsStructT, MemOfT...), jetons (TKAt, Accept, TkMulOp...) et emission du
  code (CB, CD, ModRM, LabRef, MovRM...). Ce qui empechait l'optimiseur a
  ete retire : le lexeur (LexText) lit le texte par un pointeur local,
  en codes ASCII, et forme les identificateurs sur place ; les messages
  d'erreur et les chaines sont dans des routines a part ; appartenance a
  un ensemble constant remplacee par des comparaisons. Grow ne remet a
  zero que la partie nouvelle ; FindIn lit un index de hachage (portee,
  nom) au lieu de parcourir la liste de la portee ; IndexLibrary ne
  traite a part que les lignes %%MOD ; StrToDbl divise en base 65536
  quand le denominateur tient sur 32 bits ; SearchModFile n'essaie pas
  deux fois la meme forme du nom. Les fichiers produits et les messages
  sont identiques octet pour octet (WIKI, page Programmes Developer Kit).
}

Program OBERONC;

{$IFDEF FPC}
  {$MODE TP}
  {$H-}
{$ENDIF}
{$R-,S-,I-}
{$M 16777216}

Uses Dos;

{$IFDEF OS2PC}
{ demande 367 : variables locales en registres (ESI, EDI, EBX) et
  optimisations a lucarne d'OS2PC ; parametres des routines Register
  dans EAX, EDX et ECX }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{ Partie 1 - Constantes, types de base et utilitaires                  }
{ ==================================================================== }

Const
  OBC_VERSION = '1.0';
  OBC_DATE    = '2026';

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
    { demande 367 : l'ancien contenu est recopie, seule la suite est mise a zero }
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

{ demande 367 : N octets en P ajoutes au tampon (sans copie de chaine) }
Procedure BufMem(Var B : TBuf; P : PByteArr; N : LongInt); Register;
Begin
  If N <= 0 Then Exit;
  BufNeed(B, N);
  Move(P^, B.P^[B.Len], N);
  Inc(B.Len, N);
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Begin
  { demande 367 : une reservation et une copie (meme contenu, meme
    capacite finale que BufB octet par octet) }
  If Length(S) = 0 Then Exit;
  BufNeed(B, Length(S));
  Move(S[1], B.P^[B.Len], Length(S));
  Inc(B.Len, Length(S));
End;

Procedure BufZero(Var B : TBuf; N : LongInt); Register;
Begin
  BufNeed(B, N);
  If N > 0 Then FillChar(B.P^[B.Len], N, 0);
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

{ demande 367 : le nom est lu par son adresse (N octets en P), sans
  copie de chaine : le lexeur le prend directement dans le texte }
Function NameHashOf(P : PByteArr; N : LongInt) : LongInt; Register;
Var H, I : LongInt;
Begin
  H := 5381;
  For I := 0 To N - 1 Do H := ((H Shl 5) + H + P^[I]) And $FFFFFF;
  NameHashOf := H And (NAME_HASH - 1);
End;

{ meme nom (N octets en P) que la chaine Q ? }
Function NameSame(Q, P : PByteArr; N : LongInt) : Boolean; Register;
Var I : LongInt;
Begin
  NameSame := False;
  If Q^[0] <> N Then Exit;
  For I := 0 To N - 1 Do If Q^[I + 1] <> P^[I] Then Exit;
  NameSame := True;
End;

Function NameIdP(P : PByteArr; N : LongInt) : LongInt; Register;
Var H, K : LongInt; B : PByteArr;
Begin
  H := NameHashOf(P, N);
  K := NameHead[H];
  While K > 0 Do
  Begin
    If NameSame(PByteArr(NameStr^[K]), P, N) Then Begin NameIdP := K; Exit; End;
    K := NameNext^[K];
  End;
  Inc(NameCnt);
  If NameCnt >= NameCap Then Grow(Pointer(NameStr), NameCap, NameCnt + 1, SizeOf(PStr));
  If NameCnt >= NameNCap Then Grow(Pointer(NameNext), NameNCap, NameCnt + 1, 4);
  { OS2PC lit aussi les chaines jusqu'au zero final : on le range }
  GetMem(B, N + 2);
  B^[0] := N;
  If N > 0 Then Move(P^, B^[1], N);
  B^[N + 1] := 0;
  NameStr^[NameCnt] := Pointer(B);
  NameNext^[NameCnt] := NameHead[H];
  NameHead[H] := NameCnt;
  NameIdP := NameCnt;
End;

Function NameId(Const S : String) : LongInt;
Begin
  NameId := NameIdP(PByteArr(@S[1]), Length(S));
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
  PrgMem : PLongArr;         { \SHAREMEM\ZOBC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZOBC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'OBERONC'; Exit; End;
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
    OutLine('OBERONC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('OBERONC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('OBERONC: erreur: ' + Msg);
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
  OutLine('OBERONC: erreur: erreur interne : ' + Msg);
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
  Q, M, Dropped, Half, Bits, DenV, RemV : Int64;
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
  If BigBits(BgDen) <= 32 Then
  Begin
    { demande 367 : denominateur de 32 bits au plus (cas courant : peu de
      decimales) : division en base 65536, chiffre par chiffre ; le meme
      quotient et le meme reste que la division binaire ci-dessous }
    DenV := 0;
    For I := BgDen.N - 1 DownTo 0 Do DenV := DenV * 65536 + BgDen.L[I];
    RemV := 0;
    While (BgNum.N > 0) And (BgNum.L[BgNum.N - 1] = 0) Do Dec(BgNum.N);
    For I := BgNum.N - 1 DownTo 0 Do
    Begin
      RemV := RemV * 65536 + BgNum.L[I];
      Q := Q * 65536 + RemV Div DenV;
      RemV := RemV Mod DenV;
    End;
    Sticky := RemV > 0;
  End
  Else
  Begin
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
  End;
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
{ Partie 2 - Lexeur Oberon                                             }
{ ==================================================================== }
{ Les jetons de tous les fichiers sont ranges dans des tableaux        }
{ communs (TokK, TokLn, TokCl...) : un module se relit en revenant a   }
{ son premier jeton, ce qui permet de traduire le corps d'une          }
{ procedure apres toutes les declarations de son bloc. Oberon          }
{ distingue majuscules et minuscules ; les mots reserves (en           }
{ majuscules) sont les premiers noms (KW_FIRST + numero). Litteraux :  }
{ entiers decimaux, hexadecimaux (0FFH), caracteres (41X), reels       }
{ (1.5E3, 1.5D3 : lus exactement par StrToDbl), chaines "..." ou '...' }
{ ; commentaires (* ... *) emboites.                                   }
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

  KW_COUNT = 34;
  KW_FIRST = 50;
  KW_NAMES : Array[1..KW_COUNT] Of String[14] = (
    'ARRAY', 'BEGIN', 'BY', 'CASE', 'CONST', 'DIV', 'DO', 'ELSE', 'ELSIF',
    'END', 'EXIT', 'FOR', 'IF', 'IMPORT', 'IN', 'IS', 'LOOP', 'MOD', 'MODULE',
    'NIL', 'OF', 'OR', 'POINTER', 'PROCEDURE', 'RECORD', 'REPEAT', 'RETURN',
    'THEN', 'TO', 'TYPE', 'UNTIL', 'VAR', 'WHILE', 'WITH');

  K_ARRAY = 51; K_BEGIN = 52; K_BY = 53; K_CASE = 54; K_CONST = 55;
  K_DIV = 56; K_DO = 57; K_ELSE = 58; K_ELSIF = 59; K_END = 60; K_EXIT = 61;
  K_FOR = 62; K_IF = 63; K_IMPORT = 64; K_IN = 65; K_IS = 66; K_LOOP = 67;
  K_MOD = 68; K_MODULE = 69; K_NIL = 70; K_OF = 71; K_OR = 72;
  K_POINTER = 73; K_PROCEDURE = 74; K_RECORD = 75; K_REPEAT = 76;
  K_RETURN = 77; K_THEN = 78; K_TO = 79; K_TYPE = 80; K_UNTIL = 81;
  K_VAR = 82; K_WHILE = 83; K_WITH = 84;

Var
  TokK, TokLn, TokCl, TokN : PLongArr;
  TokV : ^TInt64Arr;
  TokR : ^TDblArr;
  TokCnt, TokCap : LongInt;
  LxBuf : TBuf;
  LxPos, LxLine, LxLineStart, LxFile, LxEnd : LongInt;
  PpSyms : String;             { ;OS2;OBC; }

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
  If TokCnt + 1 >= TokCap Then TokGrow;
  TokK^[TokCnt] := K;
  TokLn^[TokCnt] := LxLine;
  TokCl^[TokCnt] := (LxFile Shl 16) Or Col;
  { demande 367 : TokN, TokV et TokR de ce jeton sont deja a zero (Grow
    met a zero la partie nouvelle des tableaux, TokCnt ne recule jamais) }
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
  Else If LxCh(0) = Ord('X') Then
  Begin
    Inc(LxPos);
    Base := -16;
  End
  Else
  Begin
    Base := 10;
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
  If Base = -16 Then
  Begin
    AddTok(T_CHR, Col);
    If V > 255 Then LxErr('code de caract' + #138 + 're trop grand : ' + S + 'X');
    TokV^[TokCnt - 1] := V And 255;
  End
  Else
  Begin
    AddTok(T_INT, Col);
    { 80000000H..0FFFFFFFFH : motif de 32 bits, lu comme entier negatif }
    If (Base = 16) And (V > $7FFFFFFF) Then V := V - $100000000;
    TokV^[TokCnt - 1] := V;
  End;
  C := St;
End;

{ ---------------- analyse d'un texte ---------------- }

{ demande 367 : jeton avec son nom (identificateur) ou son litteral
  (chaine) ; erreurs du lexeur dans des routines a part : les chaines des
  messages prennent ESI et EDI, LexText garde ainsi ses variables dans
  les registres }
Procedure AddTokN(K, Col, N : LongInt); Register;
Begin
  AddTok(K, Col);
  TokN^[TokCnt - 1] := N;
End;

Procedure AddTokStr(Col, SL, N : LongInt); Register;
Begin
  AddTok(T_STR, Col);
  TokN^[TokCnt - 1] := SL;
  TokV^[TokCnt - 1] := N;
End;

Procedure LxErrComment(St, FileNo, Col : LongInt); Register;
Begin
  ErrorAt(St, (FileNo Shl 16) Or Col, 'commentaire non termin' + #130 + ' (*');
End;

Procedure LxErrString(FileNo, Col : LongInt); Register;
Begin
  ErrorAt(LxLine, (FileNo Shl 16) Or Col, 'cha' + #140 + 'ne non termin' + #130 + 'e');
End;

Procedure LxErrChar(FileNo, Col, C : LongInt); Register;
Begin
  ErrorAt(LxLine, (FileNo Shl 16) Or Col, 'caract' + #138 + 're inattendu (code ' + IStr(C) + ')');
End;

Procedure LxErrIfEnd;
Begin
  LxErr('#IF sans #END');
End;

{ chaine "..." ou '...' (Q : guillemet) depuis Pos (apres le guillemet) ;
  rend la position qui suit }
Function LexStrLit(Pos, Q, Col : LongInt) : LongInt; Register;
Var N, E : LongInt; P : PByteArr;
Begin
  P := LxBuf.P; E := LxEnd;
  N := 0;
  While (Pos < E) And (P^[Pos] <> Q) And (P^[Pos] <> 10) Do
  Begin
    If N < 8000 Then Begin SCur[N] := P^[Pos]; N := N + 1; End;
    Pos := Pos + 1;
  End;
  If (Pos < E) And (P^[Pos] = Q) Then Pos := Pos + 1
  Else LxErrString(LxFile, Col);
  { retours de ligne avant la fin : ne pas compter le CR }
  If (N > 0) And (SCur[N - 1] = 13) Then N := N - 1;
  SCurLen := N;
  AddTokStr(Col, SLitAdd, N);
  LexStrLit := Pos;
End;

{ tampon du lexeur (champs d'un article global : EBX, hors de LexText) }
Procedure LxSetBuf(Var B : TBuf); Register;
Begin
  LxBuf.P := B.P; LxBuf.Len := B.Len; LxBuf.Cap := B.Cap;
End;

{ jetons du texte B[From..To-1] (fichier FileNo, premiere ligne Line0) }
Procedure LexText(Var B : TBuf; From, To_, FileNo, Line0 : LongInt);
Var C, Col, St, K, Depth, Q, N, E, Pos, AtLs, Nid : LongInt; P : PByteArr;
Begin
  LxSetBuf(B);
  LxPos := From; LxEnd := To_;
  LxLine := Line0; LxLineStart := From;
  LxFile := FileNo;
  PpTop := 0;
  { demande 367 : position, texte et fin dans des variables locales
    (registres) ; LxPos n'est mis a jour qu'autour des routines qui le
    lisent (preprocesseur, nombres). Caracteres en codes ASCII : une
    constante caractere (Ord('x')) prendrait EBX, comme un indice calcule
    (P^[Pos + 1] : on passe par Q). Le resultat d'une fonction va d'abord
    dans une variable a part (V := F(...) prend l'adresse de V), et
    Pos := Pos + 1 suit l'appel d'AddTok (avant un appel, OS2PC garde
    l'affectation par adresse). }
  P := B.P; E := To_; Pos := From;
  AtLs := 1;
  While Pos < E Do
  Begin
    C := P^[Pos];
    If C = 10 Then
    Begin
      Pos := Pos + 1; LxLine := LxLine + 1; LxLineStart := Pos;
      AtLs := 1;
      Continue;
    End;
    If (AtLs <> 0) And (FileNo = 0) Then
    Begin
      { # }
      If C = 35 Then Begin LxPos := Pos; PpDirective; Pos := LxPos; Continue; End;
      If Not PpActive Then Begin LxPos := Pos; PpSkipLine; Pos := LxPos; Continue; End;
    End;
    AtLs := 0;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 26) Then Begin Pos := Pos + 1; Continue; End;
    Col := Pos - LxLineStart + 1;
    { commentaires (* *) emboites et pragmas <* *> }
    Q := Pos + 1;
    If (C = 40) And (Q < E) And (P^[Q] = 42) Then
    Begin
      Depth := 1;
      St := LxLine;
      Pos := Pos + 2;
      While (Pos < E) And (Depth > 0) Do
      Begin
        C := P^[Pos];
        If C = 10 Then Begin Pos := Pos + 1; LxLine := LxLine + 1; LxLineStart := Pos; Continue; End;
        { ( * et * ) }
        Q := Pos + 1;
        If (C = 40) And (Q < E) And (P^[Q] = 42) Then Begin Depth := Depth + 1; Pos := Pos + 2; Continue; End;
        If (C = 42) And (Q < E) And (P^[Q] = 41) Then Begin Depth := Depth - 1; Pos := Pos + 2; Continue; End;
        Pos := Pos + 1;
      End;
      If Depth > 0 Then LxErrComment(St, FileNo, Col);
      Continue;
    End;
    { identificateur : A..Z, a..z, _ puis aussi 0..9 ; lu sur place, sans
      concatenation (le nom garde 250 caracteres au plus, comme avant) }
    If ((C >= 97) And (C <= 122)) Or ((C >= 65) And (C <= 90)) Or (C = 95) Then
    Begin
      Q := Pos + 1;
      While Q < E Do
      Begin
        K := P^[Q];
        If ((K >= 97) And (K <= 122)) Or ((K >= 65) And (K <= 90)) Or ((K >= 48) And (K <= 57)) Or (K = 95) Then
          Q := Q + 1
        Else Break;
      End;
      N := Q - Pos;
      If N > 250 Then N := 250;
      Nid := NameIdP(PByteArr(@P^[Pos]), N);
      Pos := Q;
      If Nid <= KW_COUNT Then AddTok(KW_FIRST + Nid, Col)
      Else AddTokN(T_ID, Col, Nid);
      Continue;
    End;
    If (C >= 48) And (C <= 57) Then Begin LxPos := Pos; LexNumber; Pos := LxPos; Continue; End;
    { ' et " }
    If (C = 39) Or (C = 34) Then
    Begin
      N := LexStrLit(Pos + 1, C, Col);
      Pos := N;
      Continue;
    End;
    Pos := Pos + 1;
    { suivant : caractere apres celui-ci (0 a la fin), comme LxCh(0) }
    If Pos < E Then N := P^[Pos] Else N := 0;
    Case C Of
      43 { + } : AddTok(T_PLUS, Col);
      45 { - } : AddTok(T_MINUS, Col);
      42 { * } : AddTok(T_STAR, Col);
      47 { / } : AddTok(T_SLASH, Col);
      38 { & } : AddTok(T_AMP, Col);
      44 { , } : AddTok(T_COMMA, Col);
      59 { ; } : AddTok(T_SEMI, Col);
      40 { ( } : AddTok(T_LPAR, Col);
      41 { ) } : AddTok(T_RPAR, Col);
      91 { [ } : AddTok(T_LBRACK, Col);
      93 { ] } : AddTok(T_RBRACK, Col);
      123 { accolade ouvrante } : AddTok(T_LBRACE, Col);
      125 { accolade fermante } : AddTok(T_RBRACE, Col);
      94 { ^ } : AddTok(T_CARET, Col);
      61 { = } : AddTok(T_EQ, Col);
      35 { # } : AddTok(T_NE, Col);
      124 { | } : AddTok(T_BAR, Col);
      126 { ~ } : AddTok(T_TILDE, Col);
      46 { . } : If N = 46 Then Begin AddTok(T_DOTDOT, Col); Pos := Pos + 1; End Else AddTok(T_DOT, Col);
      58 { : } : If N = 61 Then Begin AddTok(T_ASSIGN, Col); Pos := Pos + 1; End Else AddTok(T_COLON, Col);
      60 { < } : If N = 61 Then Begin AddTok(T_LE, Col); Pos := Pos + 1; End
            Else If N = 62 Then Begin AddTok(T_NE, Col); Pos := Pos + 1; End
            Else AddTok(T_LT, Col);
      62 { > } : If N = 61 Then Begin AddTok(T_GE, Col); Pos := Pos + 1; End Else AddTok(T_GT, Col);
    Else
      LxErrChar(FileNo, Col, C);
    End;
  End;
  LxPos := Pos;
  If (FileNo = 0) And (PpTop <> 0) Then LxErrIfEnd;
  AddTok(T_EOF, Pos - LxLineStart + 1);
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
  INX_SQRT = 15; INX_ATAN2 = 20; INX_FLOOR = 23; INX_FABS = 27;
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
{ Types (TType) : entiers (INTEGER et LONGINT 32 bits, SHORTINT 16   }
{ bits, BYTE et les types de SYSTEM), BOOLEAN et CHAR (1 octet), REAL  }
{ (4 octets, calcule en double), LONGREAL (8), SET (un mot), tableaux, }
{ tableaux ouverts, articles (avec leur niveau d'extension, leurs      }
{ methodes et leur descripteur de type), pointeurs, types procedure,   }
{ SYSTEM.ADDRESS. Objets (TObj) : constantes, types, variables,        }
{ champs, procedures (et procedures liees a un type), modules,         }
{ procedures standard, alias (noms importes). Portees (TScope) :       }
{ universelle, module (fermee : on passe directement a la portee       }
{ universelle), procedure (ouverte), article (champs).                 }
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

  { procedures standard (Oberon, Oberon-2, Oberon-07, SYSTEM) }
  SP_ABS = 1; SP_CAP = 2; SP_CHR = 3; SP_FLT = 4; SP_HALT = 5; SP_LEN = 6;
  SP_INC = 7; SP_DEC = 8; SP_INCL = 9; SP_EXCL = 10; SP_MAX = 11; SP_MIN = 12;
  SP_ODD = 13; SP_ORD = 14; SP_SIZE = 15; SP_ASH = 16; SP_VAL = 17;
  SP_NEW = 18; SP_DISPOSE = 19; SP_COPY = 20; SP_LONG = 21; SP_SHORT = 22;
  SP_ASR = 23; SP_LSL = 24; SP_ROR = 25; SP_ADR = 26; SP_PACK = 27;
  SP_UNPK = 28; SP_GET = 29; SP_PUT = 30; SP_MOVE = 31; SP_BIT = 32;
  SP_LSH = 33; SP_ROT = 34; SP_SYSNEW = 35;
  SP_ENTIER = 36; SP_FLOOR = 37; SP_ASSERT = 39;
  SP_GETREG = 40; SP_PUTREG = 41;
  SP_SHL = 42; SP_SHR = 43; SP_BITAND = 44; SP_BITOR = 45; SP_BITXOR = 46;

  MAXEXT = 16;              { niveaux d'extension des articles }
  TD_SIZE = 16 + 4 * MAXEXT;   { descripteur de type (voir EnsureTD) }

Type
  PObj = ^TObj;
  PType = ^TType;
  PScope = ^TScope;

  TType = Record
    Form, Size, Align : LongInt;
    Base : PType;          { intervalle : type de base ; pointeur : cible ; tableau : element ;
                             ensemble : elements ; article : article de base (extension) }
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
    { articles (Oberon) }
    ExtLev : LongInt;      { niveau d'extension (0 : article de base) }
    Meths : PObj;          { procedures liees au type (propres), liste par MNext }
    NMeth : LongInt;       { nombre de methodes (table) ; -1 : pas encore numerotees }
    TDOfs : LongInt;       { descripteur de type dans les donnees + 1 (0 : aucun) }
    TDNext : PType;        { liste des descripteurs produits }
    OwnUnit : LongInt;     { module de declaration (visibilite des champs) }
    OpenDims : LongInt;    { tableau ouvert : nombre de dimensions ouvertes }
    RecNext : PType;       { liste de tous les articles (numerotation des methodes) }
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
    { Oberon }
    IsMethod : Boolean;    { procedure liee a un type }
    MIdx : LongInt;        { numero dans la table des methodes (-1 : a attribuer) }
    MNext : PObj;          { methode suivante du meme article }
    RecvTyp : PType;       { article du recepteur }
    RecvPtr : Boolean;     { recepteur pointeur (sinon VAR article) }
    Overload : PObj;       { bibliotheque : autre procedure du meme nom }
    HasDef : Boolean;      { bibliotheque : parametre avec valeur par defaut }
    DefIV : Int64;
    DefRV : Double;
    HasTag : Boolean;      { parametre VAR article : descripteur de type cache (Ofs2) }
    OwnUnit : LongInt;     { module de declaration }
    HNext : PObj;          { demande 367 : chaine de l'index ObjHash }
    HScope : PScope;       { demande 367 : portee de l'objet dans l'index }
  End;

  TScope = Record
    First, Last : PObj;
    Parent : PScope;
    Kind, Lev : LongInt;
    ModObj : PObj;
    Id : LongInt;          { demande 367 : numero (index ObjHash) }
  End;

Var
  Universe, CurScope : PScope;
  TyInt, TyCard, TyBool, TyChar, TyReal, TyLReal, TyBitset, TyProc, TyNil,
  TyAddr, TyWord, TyByte, TyZInt, TyZReal, TyLInt, TyLCard, TyNone, TyStr1,
  TyShortInt, TyShortCard, TyInt8, TyCard8, TyInt16, TyCard16, TyPtr : PType;
  TDList : PType;        { articles dont le descripteur est produit }
  RecList : PType;       { tous les articles declares }
  SysScope : PScope;     { module SYSTEM }
  SysMod : PObj;

Const
  OBJ_HASH = 8192;         { demande 367 : index (portee, nom) des objets }

Var
  ObjHash : Array[0..OBJ_HASH - 1] Of PObj;
  ScopeIdCnt : LongInt;

Function NewType(Form, Size : LongInt) : PType;
Var T : PType;
Begin
  New(T);
  FillChar(T^, SizeOf(TType), 0);
  T^.Form := Form;
  T^.Size := Size;
  T^.NMeth := -1;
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
  O^.MIdx := -1;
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
  Inc(ScopeIdCnt);
  S^.Id := ScopeIdCnt;
  NewScope := S;
End;

Function ObjHashOf(S : PScope; Name : LongInt) : LongInt; Register;
Begin
  ObjHashOf := ((S^.Id * 4099) + Name) And (OBJ_HASH - 1);
End;

{ demande 367 : FindIn lit l'index de hachage (portee, nom) au lieu de
  parcourir la liste de la portee ; l'index garde, pour chaque nom d'une
  portee, le premier objet ajoute (celui que trouvait le parcours) }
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

Function Resolve(O : PObj) : PObj; Register;
Var K : LongInt;
Begin
  K := 0;
  While (O <> Nil) And (O^.Kind = OB_ALIAS) And (K < 32) Do Begin O := O^.Orig; Inc(K); End;
  Resolve := O;
End;

Procedure AddToScope(S : PScope; O : PObj); Register;
Var H : LongInt;
Begin
  If FindIn(S, O^.Name) = Nil Then
  Begin
    H := ObjHashOf(S, O^.Name);
    O^.HScope := S;
    O^.HNext := ObjHash[H];
    ObjHash[H] := O;
  End;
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
    TF_SET : TypeName := 'SET';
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

{ demande 367 : comparaisons au lieu de l'appartenance a un ensemble
  constant (In [...] appelle _TPRT_SETINCL et prend EDI) }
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
  IsSignedT := False;
  If T = Nil Then Exit;
  F := T^.Form;
  IsSignedT := (F = TF_INT) Or (F = TF_ZINT) Or (F = TF_LINT);
End;

Function IsRealT(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  IsRealT := False;
  If T = Nil Then Exit;
  F := T^.Form;
  IsRealT := (F = TF_REAL) Or (F = TF_LREAL) Or (F = TF_ZREAL);
End;

{ type ordinal (enumere, entier, caractere, booleen, intervalle) }
Function IsOrdinal(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  T := BaseOf(T);
  IsOrdinal := False;
  If T = Nil Then Exit;
  F := T^.Form;
  IsOrdinal := (F = TF_INT) Or (F = TF_CARD) Or (F = TF_BOOL) Or (F = TF_CHAR) Or (F = TF_ENUM) Or
    (F = TF_ZINT) Or (F = TF_LINT) Or (F = TF_LCARD);
End;

Function IsStructT(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  IsStructT := False;
  If T = Nil Then Exit;
  F := T^.Form;
  IsStructT := (F = TF_ARRAY) Or (F = TF_RECORD) Or (F = TF_OPEN) Or (F = TF_STR) Or
    ((F = TF_SET) And (T^.Size > 4));
End;

Function IsPtrLike(T : PType) : Boolean; Register;
Var F : LongInt;
Begin
  IsPtrLike := False;
  If T = Nil Then Exit;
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
  If T^.Form = TF_INT Then
  Begin
    If T^.Size = 1 Then Begin Lo := -128; Hi := 127; End
    Else If T^.Size = 2 Then Begin Lo := -32768; Hi := 32767; End;
  End
  Else If T^.Form = TF_CARD Then
  Begin
    If T^.Size = 1 Then Begin Lo := 0; Hi := 255; End
    Else If T^.Size = 2 Then Begin Lo := 0; Hi := 65535; End;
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
Function VKOf(T : PType) : LongInt;
Begin
  If IsRealT(T) Then VKOf := VK_R8 Else VKOf := VK_I4;
End;

{ ---------------- portees : declaration et recherche ---------------- }

Var
  WithN : LongInt;                                 { gardes de type en cours (WITH, CASE de type) }
  WithObj : Array[1..32] Of PObj;                  { variable gardee }
  WithTyp : Array[1..32] Of PType;                 { son type dans la branche }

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

{ champ ou methode d'un article (et de ses articles de base) }
Function FindField(T : PType; Name : LongInt) : PObj;
Var F : PObj; K : LongInt;
Begin
  FindField := Nil;
  K := 0;
  While (T <> Nil) And (T^.Form = TF_RECORD) And (K < 64) Do
  Begin
    F := T^.Fields;
    While F <> Nil Do
    Begin
      If F^.Name = Name Then Begin FindField := F; Exit; End;
      F := F^.Next;
    End;
    F := T^.Meths;
    While F <> Nil Do
    Begin
      If F^.Name = Name Then Begin FindField := F; Exit; End;
      F := F^.MNext;
    End;
    T := T^.Base;
    Inc(K);
  End;
End;

{ T est-il B ou une extension de B ? (articles) }
Function Extends(T, B : PType) : Boolean;
Var K : LongInt;
Begin
  Extends := False;
  If (T = Nil) Or (B = Nil) Then Exit;
  K := 0;
  While (T <> Nil) And (K < 64) Do
  Begin
    If T = B Then Begin Extends := True; Exit; End;
    If T^.Form <> TF_RECORD Then Exit;
    T := T^.Base;
    Inc(K);
  End;
End;

{ article designe par un pointeur ou un article (Nil sinon) }
Function RecOf(T : PType) : PType; Register;
Begin
  RecOf := Nil;
  If T = Nil Then Exit;
  If T^.Form = TF_POINTER Then T := T^.Base;
  If (T <> Nil) And (T^.Form = TF_RECORD) Then RecOf := T;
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
Begin
  Universe := NewScope(SK_UNIV, 0, Nil);
  CurScope := Universe;
  TDList := Nil;
  RecList := Nil;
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
  TyByte := NewType(TF_CARD, 1);
  TyAddr := NewType(TF_ADDR, 4);
  TyAddr^.Base := TyByte;
  TyPtr := NewType(TF_ADDR, 4);
  TyPtr^.Base := TyByte;
  TyWord := NewType(TF_WORD, 4);
  TyZInt := NewType(TF_ZINT, 4);
  TyZReal := NewType(TF_ZREAL, 8);
  TyStr1 := NewType(TF_STR, 1);
  TyProc := NewType(TF_PROC, 4);
  TyBitset := NewType(TF_SET, 4);
  TyBitset^.Lo := 0; TyBitset^.Hi := 31;
  TyBitset^.Base := TyInt;
  TyShortInt := NewType(TF_INT, 2);
  TyShortCard := NewType(TF_CARD, 2);
  TyInt8 := NewType(TF_INT, 1);
  TyCard8 := NewType(TF_CARD, 1);
  TyInt16 := TyShortInt;
  TyCard16 := TyShortCard;
  DeclType('INTEGER', TyInt);
  DeclType('LONGINT', TyInt);
  DeclType('SHORTINT', TyShortInt);
  DeclType('BYTE', TyByte);
  DeclType('BOOLEAN', TyBool);
  DeclType('CHAR', TyChar);
  DeclType('REAL', TyReal);
  DeclType('LONGREAL', TyLReal);
  DeclType('SET', TyBitset);
  DeclConstI('TRUE', TyBool, 1);
  DeclConstI('FALSE', TyBool, 0);
  DeclStd('ABS', SP_ABS); DeclStd('ASH', SP_ASH); DeclStd('CAP', SP_CAP);
  DeclStd('CHR', SP_CHR); DeclStd('ENTIER', SP_ENTIER); DeclStd('FLOOR', SP_FLOOR);
  DeclStd('FLT', SP_FLT); DeclStd('LEN', SP_LEN); DeclStd('LONG', SP_LONG);
  DeclStd('SHORT', SP_SHORT); DeclStd('MAX', SP_MAX); DeclStd('MIN', SP_MIN);
  DeclStd('ODD', SP_ODD); DeclStd('ORD', SP_ORD); DeclStd('SIZE', SP_SIZE);
  DeclStd('ASSERT', SP_ASSERT); DeclStd('COPY', SP_COPY); DeclStd('DEC', SP_DEC);
  DeclStd('INC', SP_INC); DeclStd('EXCL', SP_EXCL); DeclStd('INCL', SP_INCL);
  DeclStd('HALT', SP_HALT); DeclStd('NEW', SP_NEW); DeclStd('ASR', SP_ASR);
  DeclStd('LSL', SP_LSL); DeclStd('ROR', SP_ROR); DeclStd('PACK', SP_PACK);
  DeclStd('UNPK', SP_UNPK); DeclStd('DISPOSE', SP_DISPOSE);
  { module SYSTEM (pseudo-module du compilateur) }
  SysScope := NewScope(SK_MODULE, 0, Nil);
  SysMod := NewObj(OB_MODULE, NameId('SYSTEM'), Nil);
  SysMod^.Scope := SysScope;
  SysScope^.ModObj := SysMod;
  CurScope := SysScope;
  DeclType('ADDRESS', TyAddr);
  DeclType('PTR', TyPtr);
  DeclType('BYTE', TyByte);
  DeclType('WORD', TyWord);
  DeclType('INT8', TyInt8);
  DeclType('CARD8', TyCard8);
  DeclType('INT16', TyInt16);
  DeclType('CARD16', TyCard16);
  DeclType('INT32', TyInt);
  DeclType('CARD32', TyCard);
  DeclStd('ADR', SP_ADR); DeclStd('BIT', SP_BIT); DeclStd('GET', SP_GET);
  DeclStd('PUT', SP_PUT); DeclStd('MOVE', SP_MOVE); DeclStd('LSH', SP_LSH);
  DeclStd('ROT', SP_ROT); DeclStd('VAL', SP_VAL); DeclStd('NEW', SP_SYSNEW);
  DeclStd('SIZE', SP_SIZE); DeclStd('GETREG', SP_GETREG); DeclStd('PUTREG', SP_PUTREG);
  { extensions (bibliotheque integree) }
  DeclStd('SHL', SP_SHL); DeclStd('SHR', SP_SHR); DeclStd('BITAND', SP_BITAND);
  DeclStd('BITOR', SP_BITOR); DeclStd('BITXOR', SP_BITXOR);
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
  RtsScope : PScope;          { portee du module OBRTS }
  NoChecks : Boolean;
  CurPosOfs, SSPtrOfs : LongInt;
  StackLoOfs : LongInt;       { OBRTS.StackLo : limite basse de la pile (controle) }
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

{ ---------------- routines de la bibliotheque (OBRTS) ---------------- }

Function RtSub(Const Nm : String) : PObj;
Var O : PObj;
Begin
  RtSub := Nil;
  If RtsScope = Nil Then Exit;
  O := FindIn(RtsScope, NameId(Nm));
  If (O <> Nil) And (O^.Kind = OB_PROC) Then RtSub := O;
End;

{ numero de fonction d'une routine de OBRTS (aussi appele par la partie 9) }
Function RtLibFn(Const Nm : String) : LongInt;
Var O : PObj;
Begin
  O := RtSub(Nm);
  If (O = Nil) Or (O^.Fn = 0) Then Fatal('routine OBRTS.' + Nm + ' absente de la biblioth' + #138 + 'que');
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
  If TokK^[TP] = K Then Begin NextTok; Accept := True; End Else Accept := False;
End;

{ demande 367 : sortes de jetons (comparaisons au lieu d'ensembles) }
Function TkMulOp(K : LongInt) : Boolean; Register;
Begin
  TkMulOp := (K = T_STAR) Or (K = T_SLASH) Or (K = K_DIV) Or (K = K_MOD) Or (K = T_AMP);
End;

Function TkAddOp(K : LongInt) : Boolean; Register;
Begin
  TkAddOp := (K = T_PLUS) Or (K = T_MINUS) Or (K = K_OR);
End;

Function TkRelOp(K : LongInt) : Boolean; Register;
Begin
  TkRelOp := ((K >= T_EQ) And (K <= T_GE)) Or (K = K_IN);
End;

Function TkSelOp(K : LongInt) : Boolean; Register;
Begin
  TkSelOp := (K = T_DOT) Or (K = T_LBRACK) Or (K = T_CARET) Or (K = T_LPAR);
End;

Function TkSeqEnd(K : LongInt) : Boolean; Register;
Begin
  TkSeqEnd := (K = K_END) Or (K = K_ELSE) Or (K = K_ELSIF) Or (K = K_UNTIL) Or (K = T_BAR) Or (K = T_EOF);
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
{ debordement, pile) appellent les procedures de OBRTS (bibliotheque  }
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

Procedure PushR(R : LongInt); Register; Begin CB($50 + R); End;
Procedure PopR(R : LongInt); Register; Begin CB($58 + R); End;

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

Procedure PushM(Base, Disp : LongInt); Register; Begin OpM($FF, 6, Base, Disp); End;
Procedure PopM(Base, Disp : LongInt); Register; Begin OpM($8F, 0, Base, Disp); End;
Procedure MovRM(R, Base, Disp : LongInt); Register; Begin OpM($8B, R, Base, Disp); End;
Procedure MovMR(Base, Disp, R : LongInt); Register; Begin OpM($89, R, Base, Disp); End;
Procedure MovRR(Dst, Src : LongInt); Register; Begin If Dst <> Src Then OpRR($89, Dst, Src); End;
Procedure LeaR(R, Base, Disp : LongInt); Register; Begin OpM($8D, R, Base, Disp); End;

Procedure MovRI(R, V : LongInt); Register;
Begin
  If V = 0 Then OpRR($31, R, R)
  Else Begin CB($B8 + R); CD(V); End;
End;

{ ALU : 0 ADD 1 OR 2 ADC 3 SBB 4 AND 5 SUB 6 XOR 7 CMP }
Procedure AluRR(N, Dst, Src : LongInt); Register; Begin OpRR(N * 8 + 1, Dst, Src); End;
Procedure AluMR(N, Base, Disp, Src : LongInt); Begin OpM(N * 8 + 1, Src, Base, Disp); End;
Procedure AluRM(N, Dst, Base, Disp : LongInt); Begin OpM(N * 8 + 3, Dst, Base, Disp); End;

Procedure AluRI(N, R, V : LongInt); Register;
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

Procedure TestRR(A, B : LongInt); Register; Begin OpRR($85, A, B); End;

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

Procedure JmpL(L : LongInt); Register; Begin CB($E9); LabRef(L); End;
Procedure JccL(CC, L : LongInt); Register; Begin CB($0F); CB($80 + CC); LabRef(L); End;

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

Procedure OB(V : LongInt); Register; Begin BufB(OutB, V); End;
Procedure OW(V : LongInt); Register; Begin BufW(OutB, V); End;
Procedure OD(V : LongInt); Register; Begin BufD(OutB, V); End;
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('OBERONC: importations absentes d''OS/2 :' + NoLx);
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

  TG_NONE = 0; TG_STATIC = 1; TG_HEAP = 2; TG_SLOT = 3;   { descripteur d'un article }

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
    TagMode, TagLev, TagOfs : LongInt;   { article : origine de son descripteur de type }
    RecvSlot, RecvTag : LongInt;         { methode : cases du recepteur et de son descripteur }
    RecvStatic : PType;                  { methode : type exact connu (appel direct) }
    StatTyp : PType;                     { methode : type statique du recepteur }
    IsMeth, Super, StrPushed : Boolean;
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
  X.Ln := TokLn^[TP]; X.Cl := TokCl^[TP];
End;

Procedure ConstInt(Var X : TItem; T : PType; V : Int64);
Begin
  X.Mode := IM_CONST;
  X.Typ := T;
  X.IV := V;
  X.SL := 0;
End;

Function TClass(T : PType) : LongInt; Register;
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
Begin
  IsCharArray := (T <> Nil) And ((T^.Form = TF_ARRAY) Or (T^.Form = TF_OPEN)) And (BaseOf(T^.Base) <> Nil) And
    (BaseOf(T^.Base)^.Form = TF_CHAR);
End;

{ ---------------- compatibilite des types ---------------- }

Function SameProcSig(A, B : PType) : Boolean; Forward;

{ memes types (au sens de l'identite, ou equivalents) }
{ demande 367 : formes comparees par SameType (au lieu d'un ensemble) }
Function SameTypeForm(F : LongInt) : Boolean; Register;
Begin
  SameTypeForm := (F = TF_INT) Or (F = TF_CARD) Or (F = TF_BOOL) Or (F = TF_CHAR) Or (F = TF_REAL) Or
    (F = TF_LREAL) Or (F = TF_ADDR) Or (F = TF_WORD) Or (F = TF_BYTE);
End;

Function SameType(A, B : PType) : Boolean;
Begin
  SameType := False;
  If (A = Nil) Or (B = Nil) Then Begin SameType := True; Exit; End;
  If A = B Then Begin SameType := True; Exit; End;
  If (A^.Form = TF_OPEN) And (B^.Form = TF_OPEN) Then Begin SameType := SameType(A^.Base, B^.Base); Exit; End;
  If (A^.Form = TF_PROC) And (B^.Form = TF_PROC) Then Begin SameType := SameProcSig(A, B); Exit; End;
  If SameTypeForm(A^.Form) And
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
  If (CA = CL_REAL) And (CB In [CL_REAL, CL_INT]) Then Exit;
  If (CB = CL_REAL) And (CA = CL_INT) Then Exit;
  If (CA = CL_CHAR) And (CB = CL_STR) And (B^.Lo <= 1) Then Exit;
  If (CB = CL_CHAR) And (CA = CL_STR) And (A^.Lo <= 1) Then Exit;
  If (CA = CL_STR) And (CB = CL_STR) Then Exit;
  If (CA In [CL_PTR, CL_ADDR, CL_PROC]) And (B^.Form = TF_NIL) Then Exit;
  If (CB In [CL_PTR, CL_ADDR, CL_PROC]) And (A^.Form = TF_NIL) Then Exit;
  If (CA = CL_ADDR) And (CB In [CL_PTR, CL_INT, CL_ADDR]) Then Exit;
  If (CB = CL_ADDR) And (CA In [CL_PTR, CL_INT, CL_ADDR]) Then Exit;
  If (CA = CL_PTR) And (CB = CL_PTR) Then Exit;
  If (CA = CL_PROC) And (CB = CL_PROC) Then Exit;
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
  { CARD32 : un litteral hexadecimal 80000000H..0FFFFFFFFH est lu comme un
    entier negatif (motif de 32 bits) ; on l'accepte tel quel }
  If (BaseOf(T)^.Form = TF_CARD) And (BaseOf(T)^.Size = 4) And
     (V < 0) And (V >= -2147483647 - 1) Then InRange32 := True;
End;

{ ---------------- compatibilite d'affectation et conversion ---------------- }

{ pointeur S affectable a un pointeur T (extension) }
Function PtrAssignable(T, S : PType) : Boolean;
Begin
  PtrAssignable := False;
  If (T^.Base = Nil) Or (S^.Base = Nil) Then Exit;
  If T = S Then Begin PtrAssignable := True; Exit; End;
  If (T^.Base^.Form = TF_RECORD) And (S^.Base^.Form = TF_RECORD) Then PtrAssignable := Extends(S^.Base, T^.Base)
  Else PtrAssignable := SameType(T^.Base, S^.Base);
End;

{ X (expression) affectable a une case de type T ? (Lenient : CHAR <-> entier
  et BOOLEAN -> entier sont admis avec un avertissement, voir CoerceLoad) }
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
  If (CT = CL_REAL) And (CS In [CL_REAL, CL_INT]) Then Exit;
  If (CT = CL_CHAR) And IsCharConst(X) Then Exit;
  If (CT = CL_CHAR) And (CS = CL_INT) Then Exit;
  If (CT = CL_INT) And (CS In [CL_CHAR, CL_BOOL]) Then Exit;
  If (CT In [CL_PTR, CL_PROC]) And (S^.Form = TF_NIL) Then Exit;
  If (CT = CL_PTR) And (CS = CL_PTR) And (T^.Form = TF_POINTER) And (S^.Form = TF_POINTER) And PtrAssignable(T, S) Then Exit;
  If (CT = CL_ADDR) And (CS In [CL_PTR, CL_ADDR, CL_INT, CL_PROC]) Then Exit;
  If (CT In [CL_PTR, CL_INT, CL_PROC]) And (CS = CL_ADDR) Then Exit;
  If (T^.Form = TF_WORD) And (S^.Size = 4) And Not IsStructT(S) Then Exit;
  If (T^.Form In [TF_ARRAY]) And IsCharArray(T) And IsStrConst(X) And (X.Typ^.Lo <= T^.Size) Then Exit;
  If (T^.Form = TF_ARRAY) And IsCharArray(T) And IsCharConst(X) Then Exit;
  If (CT = CL_SET) And (CS = CL_SET) Then Exit;
  If (CT = CL_PROC) And (CS = CL_PROC) And (T^.Form = TF_PROC) And (S^.Form = TF_PROC) And SameProcSig(T, S) Then Exit;
  AssignOK := False;
End;

{ valeur entiere au sommet -> reel (R8) }
Procedure IntToRealIR(S : PType);
Begin
  If (BaseOf(S) <> Nil) And (BaseOf(S)^.Form In [TF_CARD, TF_LCARD, TF_ADDR]) And (BaseOf(S)^.Size = 4) Then
    Emit(IR_CONV, C_U4, C_R8, 0)
  Else Emit(IR_CONV, C_I4, C_R8, 0);
End;

{ X -> valeur de type T sur la pile (affectation, parametre valeur, RETURN) }
Procedure CoerceLoad(Var X : TItem; T : PType);
Var CT, CS : LongInt;
Begin
  If Not AssignOK(T, X) Then
    ErrorAt(X.Ln, X.Cl, 'types incompatibles : ' + TypeName(X.Typ) + ' au lieu de ' + TypeName(T))
  Else
  Begin
    CT := TClass(T); CS := TClass(X.Typ);
    If (CT = CL_CHAR) And (CS = CL_INT) And Not IsCharConst(X) And (BaseOf(X.Typ) <> TyByte) Then
      WarnAt(X.Ln, X.Cl, 'entier utilis' + #130 + ' comme CHAR (utiliser CHR)')
    Else If (CT = CL_INT) And (CS = CL_CHAR) And Not IsCharConst(X) And (BaseOf(T) <> TyByte) Then
      WarnAt(X.Ln, X.Cl, 'CHAR utilis' + #130 + ' comme entier (utiliser ORD)')
    Else If (CT = CL_INT) And (CS = CL_BOOL) Then
      WarnAt(X.Ln, X.Cl, 'BOOLEAN utilis' + #130 + ' comme entier (utiliser ORD)');
  End;
  If X.Mode = IM_CONST Then
  Begin
    If IsRealT(T) Then
    Begin
      ToRealConst(X, T);
      If (BaseOf(T)^.Form = TF_REAL) And ((X.RV > 3.4028235E38) Or (X.RV < -3.4028235E38)) Then
        ErrorAt(X.Ln, X.Cl, 'constante trop grande pour REAL');
      PushReal(X.RV);
    End
    Else If IsStrConst(X) And (TClass(T) In [CL_CHAR, CL_INT]) Then
      Emit(IR_PUSHI, LongInt(X.IV), 0, 0)
    Else
    Begin
      If IsOrdinal(T) And IsOrdinal(X.Typ) And Not IsStrConst(X) Then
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
  If IsRealT(T) And (TClass(X.Typ) = CL_INT) Then IntToRealIR(X.Typ)
  Else If IsOrdinal(T) Then AssignCheck(X.Typ, T);
  X.Typ := T;
End;

{ ---------------- descripteurs de type (articles) ---------------- }
{ Un descripteur (TD) est produit dans les donnees au premier besoin :
  +0 taille, +4 niveau d'extension, +8 table des methodes (corrigee par
  GenEntry), +12 nom du type (ASCIIZ), +16 table des ancetres : MAXEXT
  mots, le mot i est le TD du type de niveau i de la chaine (0 au-dela).
  Un article du tas est precede d'un mot (en-tete) qui contient son TD :
  le pointeur designe l'en-tete, l'article commence 4 octets plus loin
  (sous MS-DOS un bloc commence en seg:0000, l'en-tete evite un
  deplacement negatif). Test d'appartenance x IS T :
  [TD(x) + 16 + 4 * niveau(T)] = TD(T). }

Function EnsureTD(T : PType) : LongInt;
Var B : PType; Chain : Array[0..MAXEXT] Of PType; N, I, O, NmOfs : LongInt; S : String;
Begin
  If T^.TDOfs > 0 Then Begin EnsureTD := T^.TDOfs - 1; Exit; End;
  If (T^.Base <> Nil) And (T^.Base^.Form = TF_RECORD) Then I := EnsureTD(T^.Base);
  N := 0; B := T;
  While (B <> Nil) And (B^.Form = TF_RECORD) And (N <= MAXEXT) Do
  Begin
    Chain[N] := B; Inc(N);
    B := B^.Base;
  End;
  If T^.Name > 0 Then S := DispOf(T^.Name) Else S := 'RECORD';
  If T^.ModName > 0 Then S := DispOf(T^.ModName) + '.' + S;
  BufAlign(DataB, 4);
  NmOfs := DataB.Len;
  For I := 1 To Length(S) Do BufB(DataB, Ord(S[I]));
  BufB(DataB, 0);
  BufAlign(DataB, 4);
  O := DataB.Len;
  BufD(DataB, T^.Size);
  BufD(DataB, T^.ExtLev);
  BufD(DataB, 0);
  DataRef(FX_DATA, NmOfs);
  For I := 0 To MAXEXT - 1 Do
  Begin
    If I < N - 1 Then DataRef(FX_DATA, Chain[N - 1 - I]^.TDOfs - 1)
    Else If I = N - 1 Then DataRef(FX_DATA, O)
    Else BufD(DataB, 0);
  End;
  T^.TDOfs := O + 1;
  T^.TDNext := TDList;
  TDList := T;
  EnsureTD := O;
End;

{ numerotation des procedures liees a un type (base d'abord) }
Procedure NumberMethods(T : PType);
Var M, BM : PObj; N : LongInt; B : PType;
Begin
  If (T = Nil) Or (T^.Form <> TF_RECORD) Or (T^.NMeth >= 0) Then Exit;
  N := 0;
  B := T^.Base;
  If (B <> Nil) And (B^.Form = TF_RECORD) Then
  Begin
    NumberMethods(B);
    N := B^.NMeth;
  End
  Else B := Nil;
  M := T^.Meths;
  While M <> Nil Do
  Begin
    BM := Nil;
    If B <> Nil Then BM := FindField(B, M^.Name);
    If (BM <> Nil) And (BM^.Kind = OB_PROC) And BM^.IsMethod Then
    Begin
      M^.MIdx := BM^.MIdx;
      If Not SameProcSig(M^.Typ, BM^.Typ) Then
        ErrorAt(M^.Ln, M^.Cl, 'la red' + #130 + 'finition de ''' + DispOf(M^.Name) + ''' n''a pas la m' + #136 + 'me signature');
    End
    Else
    Begin
      M^.MIdx := N;
      Inc(N);
    End;
    M := M^.MNext;
  End;
  T^.NMeth := N;
End;

Procedure NumberAllMethods;
Var T : PType;
Begin
  T := RecList;
  While T <> Nil Do
  Begin
    If T^.NMeth < 0 Then NumberMethods(T);
    T := T^.RecNext;
  End;
End;

{ methode d'indice I pour le type T (la plus derivee) }
Function MethodImpl(T : PType; I : LongInt) : PObj;
Var M : PObj; K : LongInt;
Begin
  MethodImpl := Nil;
  K := 0;
  While (T <> Nil) And (T^.Form = TF_RECORD) And (K < 64) Do
  Begin
    M := T^.Meths;
    While M <> Nil Do
    Begin
      If M^.MIdx = I Then Begin MethodImpl := M; Exit; End;
      M := M^.MNext;
    End;
    T := T^.Base;
    Inc(K);
  End;
End;

{ descripteur au sommet -> BOOLEAN : est-il T ou une extension de T ? }
Procedure EmitTagTest(T : PType);
Begin
  Emit(IR_LDIND, 16 + 4 * T^.ExtLev, M_I4, 4);
  Emit(IR_PUSHDATA, EnsureTD(T), 0, 0);
  Emit(IR_CMP, CC_EQ, OK_U4, 0);
End;

{ empile le descripteur de l'article designe par X (adresse deja au sommet
  pour un article du tas) }
Procedure PushTag(Var X : TItem);
Begin
  Case X.TagMode Of
    TG_HEAP :
      Begin
        Emit(IR_DUP, 4, 0, 0);
        Emit(IR_ADDI, -4, 0, 0);
        Emit(IR_LDIND, 0, M_I4, 4);
      End;
    TG_SLOT : LoadSlot(X.TagLev, X.TagOfs, M_I4, 4);
  Else
    If (X.Typ <> Nil) And (X.Typ^.Form = TF_RECORD) Then Emit(IR_PUSHDATA, EnsureTD(X.Typ), 0, 0)
    Else Emit(IR_PUSHI, 0, 0, 0);
  End;
End;

{ ---------------- designateurs ---------------- }

{ element pour une variable }
Procedure VarItem(O : PObj; Var X : TItem);
Begin
  X.Typ := O^.Typ;
  X.Obj := O;
  X.IsOpen := False;
  X.TagMode := TG_STATIC;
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
  If O^.HasTag Then
  Begin
    X.TagMode := TG_SLOT;
    X.TagLev := O^.Lev; X.TagOfs := O^.Ofs2;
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

{ nombre de dimensions ouvertes d'un type }
Function OpenDimsOf(T : PType) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (T <> Nil) And (T^.Form = TF_OPEN) Do Begin Inc(K); T := T^.Base; End;
  OpenDimsOf := K;
End;

{ taille d'un element d'un tableau ouvert dont la dimension courante a
  son HIGH en (HLev, HOfs) : empilee (calculee pour les sous-tableaux ouverts) }
Procedure PushOpenElemSize(Var X : TItem; ET : PType);
Var K : LongInt;
Begin
  K := 0;
  While (ET <> Nil) And (ET^.Form = TF_OPEN) Do
  Begin
    Inc(K);
    ET := ET^.Base;
  End;
  Emit(IR_PUSHI, ET^.Size, 0, 0);
  While K > 0 Do
  Begin
    LoadSlot(X.HLev, X.HOfs - 4 * K, M_I4, 4);
    Emit(IR_ADDI, 1, 0, 0);
    Emit(IR_BIN, BO_MUL, OK_U4, 0);
    Dec(K);
  End;
End;

{ objet type designe par le nom qui commence en TP+Ofs (eventuellement M.T) }
Function TypeAt(Ofs : LongInt) : PObj;
Var O, P : PObj;
Begin
  TypeAt := Nil;
  If TKAt(Ofs) <> T_ID Then Exit;
  O := Resolve(Lookup(TokN^[TP + Ofs]));
  If O = Nil Then Exit;
  If (O^.Kind = OB_MODULE) And (TKAt(Ofs + 1) = T_DOT) And (TKAt(Ofs + 2) = T_ID) Then
  Begin
    P := FindIn(O^.Scope, TokN^[TP + Ofs + 2]);
    If P = Nil Then Exit;
    O := Resolve(P);
    If (O <> Nil) And (O^.Kind = OB_TYPE) And (TKAt(Ofs + 3) = T_RPAR) Then TypeAt := O;
    Exit;
  End;
  If (O^.Kind = OB_TYPE) And (TKAt(Ofs + 1) = T_RPAR) Then TypeAt := O;
End;

{ garde de type x(T) ou test x IS T : T convient-il ? }
Function GuardTypeOK(S, T : PType; Ln, Cl : LongInt) : Boolean;
Begin
  GuardTypeOK := False;
  If (S = Nil) Or (T = Nil) Then Exit;
  If (S^.Form = TF_POINTER) And (T^.Form = TF_POINTER) And (RecOf(S) <> Nil) And (RecOf(T) <> Nil) Then
  Begin
    If Not Extends(RecOf(T), RecOf(S)) Then
      ErrorAt(Ln, Cl, TypeName(T) + ' n''est pas une extension de ' + TypeName(S))
    Else GuardTypeOK := True;
    Exit;
  End;
  If (S^.Form = TF_RECORD) And (T^.Form = TF_RECORD) Then
  Begin
    If Not Extends(T, S) Then
      ErrorAt(Ln, Cl, TypeName(T) + ' n''est pas une extension de ' + TypeName(S))
    Else GuardTypeOK := True;
    Exit;
  End;
  ErrorAt(Ln, Cl, 'garde ou test de type : pointeur vers un article ou param' + #138 + 'tre VAR article attendu');
End;

{ x(T) : garde de type }
Procedure TypeGuard(Var X : TItem; T : PType; Ln, Cl : LongInt);
Var Tmp, L : LongInt;
Begin
  If Not GuardTypeOK(X.Typ, T, Ln, Cl) Then Begin X.Mode := IM_NONE; X.Typ := TyNone; Exit; End;
  If X.Typ^.Form = TF_POINTER Then
  Begin
    Load(X);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    If ChecksOn Then
    Begin
      L := NewLabel;
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      Emit(IR_NULLCHK, 0, 0, 0);
      Emit(IR_LDIND, 0, M_I4, 4);
      EmitTagTest(RecOf(T));
      Emit(IR_JT, L, 0, 0);
      CallRtIR('GuardError', VK_NONE);
      EmitLabel(L);
    End;
    X.Mode := IM_VAR;
    X.Lev := G.Level; X.Ofs := Tmp;
    X.Typ := T;
    X.TagMode := TG_STATIC;
    Exit;
  End;
  { article (parametre VAR ou article du tas) }
  If X.Mode = IM_VAR Then LoadAddr(X);
  If ChecksOn And (X.TagMode <> TG_STATIC) Then
  Begin
    L := NewLabel;
    PushTag(X);
    EmitTagTest(T);
    Emit(IR_JT, L, 0, 0);
    CallRtIR('GuardError', VK_NONE);
    EmitLabel(L);
  End;
  X.Typ := T;
End;

{ selection d'une methode : recepteur et descripteur dans des cases }
Procedure SelectMethod(Var X : TItem; F : PObj; FromPtr : Boolean);
Var RT : PType;
Begin
  RT := X.Typ;
  If X.Mode = IM_VAR Then LoadAddr(X);
  X.RecvStatic := Nil;
  X.RecvTag := 0;
  If X.TagMode = TG_STATIC Then X.RecvStatic := RT
  Else
  Begin
    PushTag(X);
    X.RecvTag := LocalAlloc(4, 4);
    Emit(IR_STLOC, X.RecvTag, M_I4, 4);
  End;
  If F^.RecvPtr Then
  Begin
    If X.TagMode <> TG_HEAP Then
      ErrorAt(X.Ln, X.Cl, 'le r' + #130 + 'cepteur de ''' + DispOf(F^.Name) + ''' doit ' + #136 + 'tre un pointeur');
    Emit(IR_ADDI, -4, 0, 0);
  End;
  X.RecvSlot := LocalAlloc(4, 4);
  Emit(IR_STLOC, X.RecvSlot, M_I4, 4);
  X.StatTyp := RT;
  X.Mode := IM_PROC;
  X.Obj := F;
  X.Typ := F^.Typ;
  X.IsMeth := True;
  X.Super := False;
End;

{ dereference d'un pointeur (valeur deja sur la pile ou dans X) }
Procedure Deref(Var X : TItem);
Var T, B : PType; K, D, Tmp, L : LongInt;
Begin
  T := X.Typ;
  Load(X);
  If ChecksOn Then Emit(IR_NULLCHK, 0, 0, 0);
  B := T^.Base;
  If B = Nil Then B := TyByte;
  X.IsOpen := False;
  X.TagMode := TG_STATIC;
  If T^.Form = TF_ADDR Then
  Begin
    X.Mode := IM_REF;
    X.Typ := B;
    Exit;
  End;
  If B^.Form = TF_OPEN Then
  Begin
    { bloc : [en-tete][HIGH 1]..[HIGH k][elements] ; les HIGH sont
      recopies dans des cases locales (comme un parametre ouvert) }
    K := OpenDimsOf(B);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    L := LocalAlloc(4 * K, 4);
    For D := 1 To K Do
    Begin
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      Emit(IR_LDIND, 4 * D, M_I4, 4);
      Emit(IR_STLOC, L + 4 * (K - D), M_I4, 4);
    End;
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_ADDI, 4 + 4 * K, 0, 0);
    X.Mode := IM_REF;
    X.Typ := B;
    X.IsOpen := True;
    X.HLev := G.Level; X.HOfs := L + 4 * (K - 1);
    Exit;
  End;
  Emit(IR_ADDI, 4, 0, 0);
  X.Mode := IM_REF;
  X.Typ := B;
  If B^.Form = TF_RECORD Then X.TagMode := TG_HEAP;
End;

{ le '(' qui suit est-il une garde de type ? }
Function GuardAhead(Var X : TItem) : Boolean;
Begin
  GuardAhead := False;
  If (X.Typ = Nil) Or Not (X.Typ^.Form In [TF_POINTER, TF_RECORD]) Then Exit;
  If Not (X.Mode In [IM_VAR, IM_REF]) Then Exit;
  GuardAhead := TypeAt(1) <> Nil;
End;

Procedure Selectors(Var X : TItem);
Var F, TO_ : PObj; Y : TItem; T, ET : PType; Lo, Hi, Esz, L, Ln, Cl : LongInt; SaveW, CI, FromPtr : Boolean;
Begin
  While TkSelOp(TK) Do
  Begin
    If X.IsMeth Then
    Begin
      { p.M^ : procedure redefinie du type de base }
      If TK = T_CARET Then Begin NextTok; X.Super := True; Continue; End;
      Exit;
    End;
    If TK = T_LPAR Then
    Begin
      If Not GuardAhead(X) Then Exit;
      Ln := CurLn; Cl := CurCl;
      NextTok;
      TO_ := TypeAt(0);
      NextTok;
      If TK = T_DOT Then Begin NextTok; NextTok; End;
      Expect(T_RPAR);
      TypeGuard(X, TO_^.Typ, Ln, Cl);
      Continue;
    End;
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
      Ln := CurLn; Cl := CurCl;
      L := ExpectId;
      FromPtr := False;
      If (T <> Nil) And (T^.Form = TF_POINTER) And (T^.Base <> Nil) And (T^.Base^.Form = TF_RECORD) Then
      Begin
        Deref(X);
        T := X.Typ;
        FromPtr := True;
      End;
      If (T = Nil) Or (T^.Form <> TF_RECORD) Then
      Begin
        If T <> TyNone Then Err('''.'' sur une variable qui n''est pas un article');
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      F := FindField(T, L);
      If F = Nil Then
      Begin
        ErrorAt(Ln, Cl, 'champ ''' + DispOf(L) + ''' inconnu dans ' + TypeName(T));
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      If (F^.OwnUnit <> CurUnit) And Not F^.Exported And (F^.OwnUnit > 0) Then
        ErrorAt(Ln, Cl, 'champ ''' + DispOf(L) + ''' non export' + #130);
      If F^.Kind = OB_PROC Then
      Begin
        SelectMethod(X, F, FromPtr);
        Continue;
      End;
      If DesigWrite And F^.ReadOnly And (F^.OwnUnit <> CurUnit) Then
        ErrorAt(Ln, Cl, 'champ ''' + DispOf(L) + ''' en lecture seule (export' + #130 + ' avec -)');
      If X.Mode = IM_VAR Then X.Ofs := X.Ofs + F^.Ofs
      Else If F^.Ofs <> 0 Then Emit(IR_ADDI, F^.Ofs, 0, 0);
      X.Typ := F^.Typ;
      X.IsOpen := False;
      X.TagMode := TG_STATIC;
    End
    Else If Accept(T_CARET) Then
    Begin
      If (T = Nil) Or Not (T^.Form In [TF_POINTER, TF_ADDR]) Then
      Begin
        If T <> TyNone Then Err('''^'' sur une variable qui n''est pas un pointeur');
        X.Mode := IM_NONE; X.Typ := TyNone;
        Continue;
      End;
      Deref(X);
    End
    Else
    Begin
      NextTok;   { [ }
      Repeat
        T := X.Typ;
        If (T <> Nil) And (T^.Form = TF_POINTER) And (T^.Base <> Nil) And (T^.Base^.Form In [TF_ARRAY, TF_OPEN]) Then
        Begin
          Deref(X);
          T := X.Typ;
        End;
        If (T = Nil) Or Not (T^.Form In [TF_ARRAY, TF_OPEN]) Then
        Begin
          If T <> TyNone Then Err('''['' sur une variable qui n''est pas un tableau');
          SaveW := DesigWrite; DesigWrite := False;
          Inc(NoEmit);
          ItemInit(Y);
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
          If Not IsInt(Y.Typ) And Not ExprCompat(Y.Typ, T^.Index) And Not (IsCharConst(Y) And (TClass(T^.Index) = CL_CHAR)) Then
            ErrorAt(Y.Ln, Y.Cl, 'type d''indice incorrect : ' + TypeName(Y.Typ));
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
          X.IsOpen := False;
        End
        Else
        Begin
          { tableau ouvert : 0 <= i <= HIGH }
          If Not IsInt(Y.Typ) And (TClass(Y.Typ) <> CL_CHAR) Then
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
          If ET^.Form = TF_OPEN Then
          Begin
            PushOpenElemSize(X, ET);
            Emit(IR_BIN, BO_MUL, OK_U4, 0);
          End
          Else If Esz <> 1 Then
          Begin
            Emit(IR_PUSHI, Esz, 0, 0);
            Emit(IR_BIN, BO_MUL, OK_U4, 0);
          End;
          Emit(IR_BIN, BO_ADD, OK_U4, 0);
          If ET^.Form = TF_OPEN Then X.HOfs := X.HOfs - 4 Else X.IsOpen := False;
        End;
        X.Typ := ET;
        X.TagMode := TG_STATIC;
      Until Not Accept(T_COMMA);
      Expect(T_RBRACK);
    End;
  End;
End;

{ objet designe par un nom (eventuellement qualifie : M.x) }
Function QualObj(Var Name : LongInt) : PObj;
Var O, P : PObj; Ln, Cl, K : LongInt;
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
  If (O^.Kind = OB_MODULE) And (TK = T_DOT) And (TKAt(1) = T_ID) Then
  Begin
    NextTok;
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    P := FindIn(O^.Scope, Name);
    If (P <> Nil) And (O <> SysMod) And Not P^.Exported And
       Not ((CurUnit > 0) And (Units[CurUnit]^.Obj = O)) Then P := Nil;
    If (P = Nil) And O^.IsFwd Then
    Begin
      { module introuvable (deja signale) : la suite du designateur est sautee }
      While (TK = T_LPAR) Or (TK = T_LBRACK) Or (TK = T_CARET) Or ((TK = T_DOT) And (TKAt(1) = T_ID)) Do
      Begin
        If (TK = T_LPAR) Or (TK = T_LBRACK) Then
        Begin
          K := 0;
          Repeat
            If TK In [T_LPAR, T_LBRACK] Then Inc(K)
            Else If TK In [T_RPAR, T_RBRACK] Then Dec(K);
            NextTok;
          Until (K <= 0) Or (TK = T_EOF);
        End
        Else If TK = T_DOT Then Begin NextTok; NextTok; End
        Else NextTok;
      End;
      QualObj := Nil;
      Exit;
    End;
    If P = Nil Then
    Begin
      ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' n''est pas export' + #130 + ' par ' + DispOf(O^.Name));
      QualObj := Nil;
      Exit;
    End;
    O := Resolve(P);
    O^.Used := True;
    If DesigWrite And O^.ReadOnly And (O^.Kind = OB_VAR) And (TK In [T_ASSIGN, T_COMMA, T_RPAR]) Then
      ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' est en lecture seule (export' + #130 + ' avec -)');
  End;
  QualObj := O;
End;

Procedure Designator(Var X : TItem);
Var Name, K : LongInt; O : PObj;
Begin
  ItemInit(X);
  If TK <> T_ID Then
  Begin
    Err('identificateur attendu au lieu de ' + Found(TK));
    Exit;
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
    OB_VAR :
      Begin
        VarItem(O, X);
        { gardes regionales (WITH, CASE de type) }
        For K := WithN DownTo 1 Do
          If WithObj[K] = O Then Begin X.Typ := WithTyp[K]; Break; End;
      End;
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
  Else If (CX = CL_REAL) And (CY = CL_INT) Then RT := BaseOf(X.Typ)
  Else If (CY = CL_REAL) And (CX = CL_INT) Then RT := BaseOf(Y.Typ)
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
  If (Op = T_SLASH) And (TClass(RT) In [CL_INT, CL_ADDR]) Then
  Begin
    { Oberon : x / y est toujours reel }
    If (X.Mode = IM_CONST) And (Y.Mode = IM_CONST) Then RT := TyZReal Else RT := TyLReal;
  End;
  If (BaseOf(RT)^.Form = TF_ZREAL) And Not ((X.Mode = IM_CONST) And (Y.Mode = IM_CONST)) Then RT := TyLReal;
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
  If TClass(RT) = CL_REAL Then
  Begin
    ToRealConst(X, RT); ToRealConst(Y, RT);
    If (X.Mode <> IM_CONST) And (TClass(X.Typ) = CL_INT) Then
    Begin
      { gauche entiere deja sur la pile : la droite est mise de cote }
      If Y.Mode In [IM_VAL, IM_REF] Then
      Begin
        Load(Y);
        LocalSlotFor(VKOf(Y.Typ), T1, Mem, Sz);
        Emit(IR_STLOC, T1, Mem, Sz);
        IntToRealIR(X.Typ);
        Emit(IR_LDLOC, T1, Mem, Sz);
        Y.Mode := IM_VAL;
      End
      Else IntToRealIR(X.Typ);
      X.Typ := TyLReal;
    End;
  End;
  Commut := Op In [T_PLUS, T_STAR];
  If X.Mode = IM_CONST Then
  Begin
    Load(Y);
    If (Kind = OK_R8) And (TClass(Y.Typ) = CL_INT) Then IntToRealIR(Y.Typ);
    If Commut Then Load(X)
    Else
    Begin
      LocalSlotFor(VKOf(RT), T1, Mem, Sz);
      Emit(IR_STLOC, T1, Mem, Sz);
      Load(X);
      Emit(IR_LDLOC, T1, Mem, Sz);
    End;
  End
  Else
  Begin
    Load(Y);
    If (Kind = OK_R8) And (TClass(Y.Typ) = CL_INT) Then IntToRealIR(Y.Typ);
  End;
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
      { Oberon : + - * entiers sans controle de debordement (arithmetique modulo 2^32) }
      Emit(IR_BIN, BO, Kind, 0);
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
    Emit(IR_UN, UO_NEG, OK_I4, 0);
  End
  Else If C = CL_SET Then Emit(IR_UN, UO_NOT, OK_U4, 0)
  Else ErrorAt(X.Ln, X.Cl, 'moins unaire sur un op' + #130 + 'rande non num' + #130 + 'rique');
End;

{ ---------------- facteurs ---------------- }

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
    T_TILDE :
      Begin
        NextTok;
        Factor(X);
        If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(Ln, Cl, '~ demande un BOOLEAN');
        If X.Mode = IM_CONST Then X.IV := 1 - X.IV
        Else Begin Load(X); Emit(IR_BOOLNOT, 0, 0, 0); End;
      End;
    K_NIL : Begin ConstInt(X, TyNil, 0); NextTok; End;
    T_ID :
      Begin
        Designator(X);
        If X.Mode = IM_TYPE Then
        Begin
          If Not (TK In [T_COMMA, T_RPAR]) Then Err('type utilis' + #130 + ' comme valeur');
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
  While TkMulOp(TK) Do
  Begin
    Op := TK;
    NextTok;
    If Op = T_AMP Then
    Begin
      If (TClass(X.Typ) <> CL_BOOL) And (X.Typ <> TyNone) Then ErrorAt(X.Ln, X.Cl, '& demande des BOOLEAN');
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
          If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, '& demande des BOOLEAN');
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
        If (TClass(Y.Typ) <> CL_BOOL) And (Y.Typ <> TyNone) Then ErrorAt(Y.Ln, Y.Cl, '& demande des BOOLEAN');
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
  While TkAddOp(TK) Do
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

{ chaine (tableau de CHAR ou litteral) : operande d'une comparaison de chaines }
Function IsStrOperand(Var X : TItem) : Boolean;
Begin
  IsStrOperand := (X.Mode In [IM_VAR, IM_REF, IM_CONST]) And (IsCharArray(X.Typ) Or IsStrConst(X));
End;

{ l'operande de droite est-il une chaine (variable tableau de CHAR) ? }
Function StrAhead : Boolean;
Var O : PObj;
Begin
  StrAhead := False;
  If TK = T_STR Then Begin StrAhead := TokV^[TP] <> 1; Exit; End;
  If TK <> T_ID Then Exit;
  O := Resolve(Lookup(TokN^[TP]));
  If (O <> Nil) And (O^.Kind = OB_VAR) And IsCharArray(O^.Typ) Then StrAhead := True;
  If (O <> Nil) And (O^.Kind = OB_MODULE) Then StrAhead := True;
End;

{ adresse et HIGH d'une chaine (comparaison, COPY) }
Procedure PushStrArg(Var X : TItem);
Var SL : LongInt;
Begin
  If IsCharConst(X) And Not IsStrConst(X) Then
  Begin
    SCurLen := 1; SCur[0] := Byte(X.IV);
    SL := SLitAdd;
    X.SL := SL;
    X.Typ := StrType(1);
  End;
  If IsStrConst(X) Then
  Begin
    Emit(IR_PUSHDATA, StrData(X.SL), 0, 0);
    Emit(IR_PUSHI, X.Typ^.Lo, 0, 0);
    Exit;
  End;
  If Not IsCharArray(X.Typ) Then
  Begin
    If X.Typ <> TyNone Then ErrorAt(X.Ln, X.Cl, 'cha' + #140 + 'ne attendue');
    Load(X);
    Emit(IR_PUSHI, 0, 0, 0);
    Exit;
  End;
  LoadAddr(X);
  If X.IsOpen Then LoadSlot(X.HLev, X.HOfs, M_I4, 4)
  Else Emit(IR_PUSHI, X.Typ^.Hi - X.Typ^.Lo, 0, 0);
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
  If X.StrPushed Then
  Begin
    { comparaison de chaines : OBRTS.StrCmp(a, HIGH a, b, HIGH b) }
    PushStrArg(Y);
    CallRtIR('StrCmp', VK_I4);
    Emit(IR_PUSHI, 0, 0, 0);
    Emit(IR_CMP, CC, OK_I4, 0);
    X.Mode := IM_VAL; X.Typ := TyBool; X.StrPushed := False;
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
      ErrorAt(Ln, Cl, 'comparaison de cha' + #140 + 'nes constantes');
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
    If (X.Mode <> IM_CONST) And (CX = CL_INT) Then
    Begin
      If Y.Mode In [IM_VAL, IM_REF] Then
      Begin
        Load(Y);
        T1 := LocalAlloc(8, 4);
        Emit(IR_STLOC, T1, M_R8, 8);
        IntToRealIR(X.Typ);
        Emit(IR_LDLOC, T1, M_R8, 8);
        Y.Mode := IM_VAL;
      End
      Else IntToRealIR(X.Typ);
      CX := CL_REAL;
    End;
    If (Y.Mode <> IM_CONST) And (CY = CL_INT) Then
    Begin
      Load(Y);
      IntToRealIR(Y.Typ);
      CY := CL_REAL;
    End;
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

{ x IS T }
Procedure IsTest(Var X : TItem);
Var O : PObj; T : PType; Tmp, LF, LE, Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { IS }
  O := TypeAt(0);
  If (O = Nil) And (TK = T_ID) Then
  Begin
    { nom qualifie suivi d'autre chose que ')' : chercher le type quand meme }
    O := Resolve(Lookup(TokN^[TP]));
    If (O <> Nil) And (O^.Kind = OB_MODULE) And (TKAt(1) = T_DOT) And (TKAt(2) = T_ID) Then
      O := Resolve(FindIn(O^.Scope, TokN^[TP + 2]));
    If (O <> Nil) And (O^.Kind <> OB_TYPE) Then O := Nil;
  End;
  If O = Nil Then
  Begin
    Err('type attendu apr' + #138 + 's IS');
    If TK = T_ID Then NextTok;
    X.Mode := IM_NONE; X.Typ := TyBool;
    Exit;
  End;
  NextTok;
  If TK = T_DOT Then Begin NextTok; NextTok; End;
  T := O^.Typ;
  If (Not (X.Mode In [IM_VAR, IM_REF])) Or Not GuardTypeOK(X.Typ, T, Ln, Cl) Then
  Begin
    X.Mode := IM_NONE; X.Typ := TyBool;
    Exit;
  End;
  If X.Typ^.Form = TF_POINTER Then
  Begin
    Load(X);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    LF := NewLabel; LE := NewLabel;
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_PUSHI, 0, 0, 0);
    Emit4(IR_JCMP, LF, CC_EQ, OK_U4, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_LDIND, 0, M_I4, 4);
    EmitTagTest(RecOf(T));
    Emit(IR_JMP, LE, 0, 0);
    EmitLabel(LF);
    Emit(IR_PUSHI, 0, 0, 0);
    EmitLabel(LE);
  End
  Else
  Begin
    If X.Mode = IM_VAR Then LoadAddr(X);
    PushTag(X);
    EmitTagTest(T);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Emit(IR_POP, 4, 0, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
  End;
  X.Mode := IM_VAL;
  X.Typ := TyBool;
End;

Procedure Expression(Var X : TItem);
Var Y : TItem; Op : LongInt;
Begin
  SimpleExpr(X);
  If TK = K_IS Then Begin IsTest(X); Exit; End;
  If TkRelOp(TK) Then
  Begin
    Op := TK;
    NextTok;
    If (Op <> K_IN) And IsStrOperand(X) And Not IsCharConst(X) Then
    Begin
      PushStrArg(X);
      X.StrPushed := True;
    End
    Else If (Op <> K_IN) And IsCharConst(X) And IsStrConst(X) And StrAhead Then
    Begin
      PushStrArg(X);
      X.StrPushed := True;
    End
    Else If Op = K_IN Then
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
{ valeur, que l'appele recopie ; adresse puis un HIGH par dimension    }
{ pour un tableau ouvert ; adresse puis descripteur de type pour un    }
{ parametre VAR article), puis le lien statique d'une procedure        }
{ imbriquee ; l'appele depile ses arguments (RET n). Procedure liee a  }
{ un type : le recepteur est le premier argument ; l'appel passe par   }
{ la table des methodes du descripteur (IR_CALLP). Procedures externes }
{ (EXTERNAL) : IR_CALLIMP (convention C sous OS/2, stdcall sous        }
{ Windows).                                                            }
{ ==================================================================== }

{ taille d'un parametre dans le cadre }
Function ParSize(F : PObj) : LongInt;
Begin
  If F^.Typ^.Form = TF_OPEN Then ParSize := 4 + 4 * OpenDimsOf(F^.Typ)
  Else If F^.VarPar And F^.HasTag Then ParSize := 8
  Else If F^.VarPar Then ParSize := 4
  Else If IsRealT(F^.Typ) Then ParSize := 8
  Else ParSize := 4;
End;

{ HIGH des dimensions d'un tableau effectif pour un formel ouvert a K dimensions }
Procedure PushHighs(Var A : TItem; AT : PType; K : LongInt);
Var D : LongInt;
Begin
  For D := 1 To K Do
  Begin
    If (AT <> Nil) And (AT^.Form = TF_OPEN) And A.IsOpen Then
      LoadSlot(A.HLev, A.HOfs - 4 * (D - 1), M_I4, 4)
    Else If (AT <> Nil) And (AT^.Form = TF_ARRAY) Then
      Emit(IR_PUSHI, AT^.Hi - AT^.Lo, 0, 0)
    Else Emit(IR_PUSHI, 0, 0, 0);
    If AT <> Nil Then AT := AT^.Base;
  End;
End;

{ le tableau effectif AT convient-il au formel ouvert FT ? }
Function OpenCompat(FT, AT : PType) : Boolean;
Begin
  OpenCompat := False;
  While (FT <> Nil) And (FT^.Form = TF_OPEN) Do
  Begin
    If (AT = Nil) Or Not (AT^.Form In [TF_ARRAY, TF_OPEN]) Then Exit;
    FT := FT^.Base; AT := AT^.Base;
  End;
  OpenCompat := SameType(FT, AT);
End;

{ un argument pour le parametre formel F }
Procedure PassArg(F : PObj);
Var A : TItem; T, ET, AT : PType; Tmp, N, SL, K : LongInt; SaveW : Boolean;
Begin
  T := F^.Typ;
  ItemInit(A);
  SaveW := DesigWrite;
  If T^.Form = TF_OPEN Then
  Begin
    ET := T^.Base;
    K := OpenDimsOf(T);
    DesigWrite := F^.VarPar;
    Expression(A);
    DesigWrite := SaveW;
    AT := A.Typ;
    If (K = 1) And ((ET = TyByte) Or (ET^.Form = TF_WORD)) Then
    Begin
      { ARRAY OF BYTE (SYSTEM.BYTE) : n'importe quelle variable }
      If A.Mode = IM_NONE Then Begin Emit(IR_PUSHI, 0, 0, 0); Emit(IR_PUSHI, 0, 0, 0); Exit; End;
      If A.IsOpen Then
      Begin
        LoadAddr(A);
        LoadSlot(A.HLev, A.HOfs, M_I4, 4);
        Emit(IR_ADDI, 1, 0, 0);
        PushOpenElemSize(A, AT^.Base);
        Emit(IR_BIN, BO_MUL, OK_U4, 0);
        If ET^.Size <> 1 Then Begin Emit(IR_PUSHI, ET^.Size, 0, 0); Emit(IR_BIN, BO_DIV, OK_U4, 0); End;
        Emit(IR_ADDI, -1, 0, 0);
        Exit;
      End;
      If IsStrConst(A) Then N := A.Typ^.Lo + 1 Else N := AT^.Size;
      If F^.VarPar And Not (A.Mode In [IM_VAR, IM_REF]) Then
        ErrorAt(A.Ln, A.Cl, 'variable attendue (param' + #138 + 'tre VAR)');
      If (A.Mode = IM_VAL) And (AT^.Form = TF_REAL) Then
      Begin
        Tmp := LocalAlloc(4, 4);
        Emit(IR_STLOC, Tmp, M_R4, 4);
        Emit(IR_LDLOCA, Tmp, 0, 0);
      End
      Else LoadAddr(A);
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
      If (TClass(ET) <> CL_CHAR) Or (K > 1) Then ErrorAt(A.Ln, A.Cl, 'cha' + #140 + 'ne pass' + #130 + 'e ' + #133 + ' un ' + TypeName(T));
      If F^.VarPar Then ErrorAt(A.Ln, A.Cl, 'une cha' + #140 + 'ne ne peut pas ' + #136 + 'tre pass' + #130 + 'e ' + #133 + ' un param' + #138 + 'tre VAR');
      Emit(IR_PUSHDATA, StrData(A.SL), 0, 0);
      N := A.Typ^.Lo;
      Emit(IR_PUSHI, N, 0, 0);
      Exit;
    End;
    If A.Mode = IM_NONE Then Begin For N := 0 To K Do Emit(IR_PUSHI, 0, 0, 0); Exit; End;
    If Not (A.Mode In [IM_VAR, IM_REF]) Then
    Begin
      ErrorAt(A.Ln, A.Cl, 'tableau attendu pour le param' + #138 + 'tre ' + TypeName(T));
      Load(A);
      For N := 1 To K Do Emit(IR_PUSHI, 0, 0, 0);
      Exit;
    End;
    If Not OpenCompat(T, AT) Then
      ErrorAt(A.Ln, A.Cl, 'types incompatibles : ' + TypeName(AT) + ' au lieu de ' + TypeName(T));
    LoadAddr(A);
    PushHighs(A, AT, K);
    Exit;
  End;
  If F^.VarPar Then
  Begin
    DesigWrite := True;
    Expression(A);
    DesigWrite := SaveW;
    If A.Mode = IM_NONE Then
    Begin
      Emit(IR_PUSHI, 0, 0, 0);
      If F^.HasTag Then Emit(IR_PUSHI, 0, 0, 0);
      Exit;
    End;
    If Not (A.Mode In [IM_VAR, IM_REF]) Then
    Begin
      ErrorAt(A.Ln, A.Cl, 'variable attendue (param' + #138 + 'tre VAR ' + DispOf(F^.Name) + ')');
      Load(A);
      If F^.HasTag Then Emit(IR_PUSHI, 0, 0, 0);
      Exit;
    End;
    AT := A.Typ;
    If Not SameType(T, AT) And Not SameType(BaseOf(T), BaseOf(AT)) And
       Not ((T^.Form = TF_WORD) And (AT^.Size = 4)) And Not ((T = TyByte) And (AT^.Size = 1)) And
       Not ((T^.Form = TF_ADDR) And (TClass(AT) In [CL_PTR, CL_ADDR, CL_INT])) And
       Not ((TClass(T) = CL_INT) And (TClass(AT) In [CL_INT, CL_ADDR]) And (BaseOf(T)^.Size = BaseOf(AT)^.Size)) And
       Not ((T^.Form = TF_RECORD) And (AT^.Form = TF_RECORD) And Extends(AT, T)) Then
      ErrorAt(A.Ln, A.Cl, 'types incompatibles pour le param' + #138 + 'tre VAR ' + DispOf(F^.Name) + ' : ' + TypeName(AT) + ' au lieu de ' + TypeName(T));
    LoadAddr(A);
    If F^.HasTag Then PushTag(A);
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
    If (IsStrConst(A) Or IsCharConst(A)) And IsCharArray(T) Then
    Begin
      { chaine constante -> copie a la taille du parametre }
      If IsCharConst(A) And Not IsStrConst(A) Then
      Begin
        SCurLen := 1; SCur[0] := Byte(A.IV);
        A.SL := SLitAdd;
        A.Typ := StrType(1);
      End;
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
    If Not SameType(T, A.Typ) And Not ((T^.Form = TF_RECORD) And (A.Typ^.Form = TF_RECORD) And Extends(A.Typ, T)) And
       Not ((TClass(T) = CL_SET) And (TClass(A.Typ) = CL_SET)) Then
      ErrorAt(A.Ln, A.Cl, 'types incompatibles : ' + TypeName(A.Typ) + ' pass' + #130 + ' pour ' + TypeName(T));
    LoadAddr(A);
    Exit;
  End;
  CoerceLoad(A, T);
End;

{ valeur par defaut d'un parametre (bibliotheque) }
Procedure PassDefault(F : PObj);
Begin
  If IsRealT(F^.Typ) Then PushReal(F^.DefRV)
  Else Emit(IR_PUSHI, LongInt(F^.DefIV), 0, 0);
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
        Inc(B, ParSize(F));
        F := F^.Next;
      End;
      Inc(N);
    Until Not Accept(T_COMMA);
    Expect(T_RPAR);
  End;
  While (F <> Nil) And F^.HasDef Do
  Begin
    PassDefault(F);
    Inc(B, ParSize(F));
    F := F^.Next;
  End;
  If F <> Nil Then ErrorAt(Ln, Cl, 'arguments manquants (' + IStr(PT^.NPar) + ' attendus)');
  PassArgs := B;
End;

{ surcharge (bibliotheque) : choix d'apres le premier argument }
Function ChooseOverload(O : PObj) : PObj;
Var A : TItem; P, F : PObj; SaveTP, SaveSup, SaveErr : LongInt; AT, FT : PType; Ok : Boolean;
Begin
  ChooseOverload := O;
  If (O^.Overload = Nil) Or (TK <> T_LPAR) Then Exit;
  SaveTP := TP; SaveSup := SupErrs; SaveErr := ErrTok;
  NextTok;
  Inc(NoEmit); Inc(Suppress);
  ItemInit(A);
  Expression(A);
  Dec(NoEmit); Dec(Suppress);
  SupErrs := SaveSup; ErrTok := SaveErr;
  TP := SaveTP;
  AT := A.Typ;
  P := O;
  While P <> Nil Do
  Begin
    F := P^.Typ^.Fields;
    Ok := F <> Nil;
    If Ok Then
    Begin
      FT := F^.Typ;
      If FT^.Form = TF_OPEN Then Ok := IsCharArray(AT) Or IsStrConst(A) Or ((FT^.Base = TyByte))
      Else If FT^.Form = TF_POINTER Then Ok := (AT <> Nil) And (AT^.Form = TF_POINTER) And PtrAssignable(FT, AT)
      Else If FT^.Form = TF_RECORD Then Ok := (AT <> Nil) And (AT^.Form = TF_RECORD) And Extends(AT, FT)
      Else Ok := (TClass(FT) = TClass(AT)) Or ((TClass(FT) = CL_INT) And (TClass(AT) = CL_INT));
    End;
    If Ok Then Begin ChooseOverload := P; Exit; End;
    P := P^.Overload;
  End;
End;

Procedure CallProc(Var X : TItem; WantResult : Boolean);
Var O, M : PObj; PT : PType; Tmp, VK, NB, Ln, Cl : LongInt; IsVar : Boolean;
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
    If Not X.IsMeth Then O := ChooseOverload(O);
    PT := O^.Typ;
  End;
  If PT^.Ret <> Nil Then VK := VKOf(PT^.Ret) Else VK := VK_NONE;
  If WantResult And (PT^.Ret = Nil) Then ErrorAt(Ln, Cl, 'la proc' + #130 + 'dure ne renvoie pas de valeur');
  NB := 0;
  If X.IsMeth Then
  Begin
    { recepteur }
    Emit(IR_LDLOC, X.RecvSlot, M_I4, 4);
    If Not O^.RecvPtr Then
    Begin
      If X.RecvStatic <> Nil Then Emit(IR_PUSHDATA, EnsureTD(X.RecvStatic), 0, 0)
      Else Emit(IR_LDLOC, X.RecvTag, M_I4, 4);
    End;
  End;
  NB := PassArgs(PT, Ln, Cl);
  If (PT^.Ret <> Nil) And IsStructT(PT^.Ret) Then
  Begin
    If (O <> Nil) And ((O^.Intr > 0) Or (O^.ExtImp > 0)) Then
      ErrorAt(Ln, Cl, 'r' + #130 + 'sultat structur' + #130 + ' impossible pour une proc' + #130 + 'dure externe');
    Emit(IR_LDLOCA, LocalAlloc(PT^.Ret^.Size, PT^.Ret^.Align), 0, 0);
    NB := NB + 4;
  End;
  If X.IsMeth Then
  Begin
    M := Nil;
    If X.Super Then
    Begin
      If (X.StatTyp <> Nil) And (X.StatTyp^.Base <> Nil) Then M := FindField(X.StatTyp^.Base, O^.Name);
      If (M = Nil) Or (M^.Kind <> OB_PROC) Then
      Begin
        ErrorAt(Ln, Cl, '''' + DispOf(O^.Name) + '^'' : pas de proc' + #130 + 'dure dans le type de base');
        M := O;
      End;
    End
    Else If X.RecvStatic <> Nil Then M := FindField(X.RecvStatic, O^.Name);
    If M <> Nil Then Emit(IR_CALL, M^.Fn, VK, 0)
    Else
    Begin
      { appel dynamique : table des methodes du descripteur }
      If O^.MIdx < 0 Then Fatal('m' + #130 + 'thode non num' + #130 + 'rot' + #130 + 'e : ' + DispOf(O^.Name));
      Emit(IR_LDLOC, X.RecvTag, M_I4, 4);
      Emit(IR_LDIND, 8, M_I4, 4);
      Emit(IR_LDIND, 4 * O^.MIdx, M_I4, 4);
      Emit(IR_CALLP, VK, 0, 0);
    End;
  End
  Else If IsVar Then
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
  X.IsMeth := False;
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
Var Id, Ln, Cl, L, Tmp, Esz, K, D, Blk : LongInt; A, B, C : TItem; T, AT, ET : PType;
    Lo, Hi : Int64; R : Double; NTmp : Array[1..16] Of LongInt;

  Procedure NeedFunc;
  Begin
    If Not IsFunc Then ErrorAt(Ln, Cl, 'la fonction standard ' + DispOf(X.Obj^.Name) + ' ne peut pas servir d''instruction');
  End;

  Procedure NeedProc;
  Begin
    If IsFunc Then ErrorAt(Ln, Cl, 'la proc' + #130 + 'dure standard ' + DispOf(X.Obj^.Name) + ' ne renvoie pas de valeur');
  End;

  { argument entier sur la pile }
  Procedure IntArg(Var A : TItem);
  Begin
    StdArg(A);
    If Not IsInt(A.Typ) And (A.Typ <> TyNone) And (TClass(A.Typ) <> CL_ADDR) Then ErrorAt(A.Ln, A.Cl, 'entier attendu');
  End;

  { deux arguments entiers (x, n) empiles ; rend False si tous deux constants (A, B) }
  Function TwoInts(Var A, B : TItem) : Boolean;
  Begin
    IntArg(A);
    Expect(T_COMMA);
    If A.Mode <> IM_CONST Then Load(A);
    IntArg(B);
    If (A.Mode = IM_CONST) And (B.Mode = IM_CONST) Then Begin TwoInts := False; Exit; End;
    TwoInts := True;
    If A.Mode = IM_CONST Then
    Begin
      Load(B);
      Tmp := LocalAlloc(4, 4);
      Emit(IR_STLOC, Tmp, M_I4, 4);
      Load(A);
      Emit(IR_LDLOC, Tmp, M_I4, 4);
    End
    Else Load(B);
  End;

  { decalage x par n (n > 0 a gauche) : Kind 0 LSL/LSH, 1 ASR/ASH, 2 ROT }
  Procedure ShiftOp(Kind : LongInt; RightIsPos : Boolean);
  Var V, N : Int64;
  Begin
    NeedFunc;
    If TwoInts(A, B) Then
    Begin
      If RightIsPos Then Emit(IR_UN, UO_NEG, OK_I4, 0);
      Case Kind Of
        0 : CallRtIR('Shift', VK_I4);
        1 : CallRtIR('AShift', VK_I4);
      Else CallRtIR('Rotate', VK_I4);
      End;
      X.Mode := IM_VAL;
      X.Typ := TyInt;
      If (Kind <> 1) And (TClass(A.Typ) = CL_SET) Then X.Typ := TyBitset;
    End
    Else
    Begin
      V := A.IV And $FFFFFFFF;
      N := B.IV;
      If RightIsPos Then N := -N;
      If Kind = 1 Then
      Begin
        V := A.IV;
        If N >= 0 Then Begin If N < 32 Then V := V Shl N Else V := 0; End
        Else If -N < 63 Then V := V Div (Int64(1) Shl (-N)) - Ord((V < 0) And ((V Mod (Int64(1) Shl (-N))) <> 0))
        Else If V < 0 Then V := -1 Else V := 0;
      End
      Else If Kind = 0 Then
      Begin
        If N >= 32 Then V := 0
        Else If N >= 0 Then V := (V Shl N) And $FFFFFFFF
        Else If -N >= 32 Then V := 0
        Else V := V Shr (-N);
      End
      Else
      Begin
        N := N And 31;
        V := ((V Shl N) Or (V Shr (32 - N))) And $FFFFFFFF;
      End;
      V := V And $FFFFFFFF;
      If V > $7FFFFFFF Then V := V - $100000000;
      ConstInt(X, TyZInt, V);
    End;
  End;

  { operation bit a bit (bibliotheque) }
  Procedure BitOp(BO : LongInt);
  Begin
    NeedFunc;
    If TwoInts(A, B) Then
    Begin
      Emit(IR_BIN, BO, OK_U4, 0);
      X.Mode := IM_VAL;
      X.Typ := TyCard;
    End
    Else
    Begin
      Case BO Of
        BO_AND : ConstInt(X, TyZInt, A.IV And B.IV);
        BO_OR : ConstInt(X, TyZInt, A.IV Or B.IV);
        BO_XOR : ConstInt(X, TyZInt, A.IV Xor B.IV);
        BO_SHL : ConstInt(X, TyZInt, (A.IV Shl (B.IV And 31)) And $FFFFFFFF);
      Else ConstInt(X, TyZInt, (A.IV And $FFFFFFFF) Shr (B.IV And 31));
      End;
    End;
  End;

  { entier -> REAL ou LONGREAL }
  Procedure ToReal(RT : PType);
  Begin
    StdArg(A);
    X.Typ := RT;
    If A.Mode = IM_CONST Then
    Begin
      X.Mode := IM_CONST;
      X.RV := ConstReal(A);
    End
    Else If IsRealT(A.Typ) Then Load(A)
    Else If IsInt(A.Typ) Then Begin Load(A); IntToRealIR(A.Typ); End
    Else ErrorAt(A.Ln, A.Cl, 'nombre attendu');
  End;

Begin
  Id := X.Obj^.Std;
  Ln := X.Ln; Cl := X.Cl;
  ItemInit(A); ItemInit(B); ItemInit(C);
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
            Emit(IR_UN, UO_NEG, OK_I4, 0);
            EmitLabel(L);
          End;
        End
        Else ErrorAt(A.Ln, A.Cl, 'ABS demande un nombre');
      End;
    SP_CAP :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsCharConst(A) And (TClass(A.Typ) <> CL_CHAR) Then
        Begin
          If IsInt(A.Typ) Then WarnAt(A.Ln, A.Cl, 'CAP appliqu' + #130 + ' ' + #133 + ' un entier')
          Else ErrorAt(A.Ln, A.Cl, 'CAP demande un CHAR');
        End;
        X.Typ := TyChar;
        If A.Mode = IM_CONST Then
        Begin
          ConstInt(X, TyChar, A.IV And 255);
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
    SP_FLT : Begin NeedFunc; ToReal(TyLReal); End;
    SP_LONG, SP_SHORT :
      Begin
        NeedFunc;
        StdArg(A);
        X := A;
        If IsRealT(A.Typ) Then
        Begin
          If A.Mode <> IM_CONST Then Begin Load(A); X.Mode := IM_VAL; End;
          If Id = SP_LONG Then X.Typ := TyLReal Else X.Typ := TyReal;
          If (Id = SP_SHORT) And (A.Mode <> IM_CONST) Then Emit(IR_CONV, C_R8, C_R4, 0);
        End
        Else If IsInt(A.Typ) Then
        Begin
          If A.Mode <> IM_CONST Then Begin Load(A); X.Mode := IM_VAL; End;
          If Id = SP_LONG Then X.Typ := TyInt
          Else
          Begin
            If BaseOf(A.Typ)^.Size = 2 Then X.Typ := TyInt8 Else X.Typ := TyShortInt;
            If A.Mode <> IM_CONST Then
            Begin
              If X.Typ = TyInt8 Then RangeCheckIR(-128, 127, 'RangeError')
              Else RangeCheckIR(-32768, 32767, 'RangeError');
            End;
          End;
        End
        Else ErrorAt(A.Ln, A.Cl, 'LONG et SHORT demandent un nombre');
      End;
    SP_HALT :
      Begin
        NeedProc;
        StdArg(A);
        CoerceLoad(A, TyInt);
        CallRtIR('Halt', VK_NONE);
        X.Mode := IM_NONE;
      End;
    SP_LEN :
      Begin
        NeedFunc;
        StdArg(A);
        D := 0;
        If Accept(T_COMMA) Then
        Begin
          ItemInit(B);
          ConstExpr(B);
          If B.Mode = IM_CONST Then D := LongInt(B.IV);
          If (D < 0) Or (D > 15) Then Begin ErrorAt(B.Ln, B.Cl, 'dimension incorrecte'); D := 0; End;
        End;
        T := A.Typ;
        If (T <> Nil) And (T^.Form = TF_POINTER) And (T^.Base <> Nil) And (T^.Base^.Form In [TF_ARRAY, TF_OPEN]) Then
        Begin
          { LEN(p) : p^ implicite }
          Deref(A);
          T := A.Typ;
        End;
        For K := 1 To D Do If (T <> Nil) And (T^.Form In [TF_ARRAY, TF_OPEN]) Then T := T^.Base;
        If (T <> Nil) And (T^.Form = TF_OPEN) And A.IsOpen Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          LoadSlot(A.HLev, A.HOfs - 4 * D, M_I4, 4);
          Emit(IR_ADDI, 1, 0, 0);
          X.Typ := TyInt;
        End
        Else If (T <> Nil) And (T^.Form = TF_ARRAY) Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          ConstInt(X, TyZInt, T^.Hi - T^.Lo + 1);
        End
        Else If IsStrConst(A) Then ConstInt(X, TyZInt, A.Typ^.Lo + 1)
        Else
        Begin
          If A.Mode <> IM_NONE Then ErrorAt(A.Ln, A.Cl, 'LEN demande un tableau');
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          ConstInt(X, TyZInt, 0);
        End;
      End;
    SP_INC, SP_DEC :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        If Not (A.Mode In [IM_VAR, IM_REF]) Then ErrorAt(A.Ln, A.Cl, 'variable attendue')
        Else If Not IsOrdinal(A.Typ) And (TClass(A.Typ) <> CL_ADDR) Then ErrorAt(A.Ln, A.Cl, 'INC et DEC demandent une variable enti' + #138 + 're')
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
          If Id = SP_INC Then Emit(IR_BIN, BO_ADD, OK_U4, 0) Else Emit(IR_BIN, BO_SUB, OK_U4, 0);
          If ChecksOn And (TClass(A.Typ) <> CL_ADDR) And ((A.Typ^.Form In [TF_SUBR, TF_ENUM, TF_CHAR, TF_BOOL]) Or (A.Typ^.Size < 4)) Then
          Begin
            OrdBounds(A.Typ, Lo, Hi);
            RangeCheckIR(Lo, Hi, 'RangeError');
          End;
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
        Else
        Begin
          RmwLoad(A);
          StdArg(B);
          If Not IsInt(B.Typ) Then ErrorAt(B.Ln, B.Cl, 'entier attendu');
          If B.Mode = IM_CONST Then
          Begin
            If (B.IV < 0) Or (B.IV > 31) Then ErrorAt(B.Ln, B.Cl, #130 + 'l' + #130 + 'ment hors de l''ensemble (0..31)');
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
        If A.Mode = IM_TYPE Then
        Begin
          If TClass(A.Typ) = CL_SET Then
          Begin
            If Id = SP_MAX Then ConstInt(X, TyZInt, 31) Else ConstInt(X, TyZInt, 0);
          End
          Else MaxMin(A.Typ, Id = SP_MAX, X);
        End
        Else If TK = T_COMMA Then
        Begin
          { MAX(a, b) : extension }
          NextTok;
          If A.Mode <> IM_CONST Then Load(A);
          StdArg(B);
          If IsRealT(A.Typ) Or IsRealT(B.Typ) Then
          Begin
            If A.Mode = IM_CONST Then Begin ToRealConst(A, TyLReal); Load(A); End
            Else If Not IsRealT(A.Typ) Then
            Begin
              { gauche entiere deja empilee : rarement utile }
              ErrorAt(A.Ln, A.Cl, 'MAX/MIN : m' + #130 + 'lange entier et r' + #130 + 'el');
            End;
            ToRealConst(B, TyLReal);
            Load(B);
            If Not IsRealT(B.Typ) And (B.Mode <> IM_CONST) Then IntToRealIR(B.Typ);
            If Id = SP_MAX Then CallRtIR('MaxR', VK_R8) Else CallRtIR('MinR', VK_R8);
            X.Typ := TyLReal;
          End
          Else
          Begin
            If A.Mode = IM_CONST Then
            Begin
              Load(B);
              Load(A);
              Emit(IR_SWAP, 0, 0, 0);
            End
            Else Load(B);
            If Id = SP_MAX Then CallRtIR('MaxI', VK_I4) Else CallRtIR('MinI', VK_I4);
            X.Typ := TyInt;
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
    SP_ORD :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsOrdinal(A.Typ) And Not IsCharConst(A) And (TClass(A.Typ) <> CL_SET) Then ErrorAt(A.Ln, A.Cl, 'ORD demande un CHAR, un BOOLEAN ou un SET');
        If A.Mode = IM_CONST Then ConstInt(X, TyZInt, A.IV)
        Else Begin Load(A); X.Typ := TyInt; End;
      End;
    SP_SIZE :
      Begin
        NeedFunc;
        StdArg(A);
        If A.Mode = IM_TYPE Then ConstInt(X, TyZInt, A.Typ^.Size)
        Else If A.IsOpen Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          LoadSlot(A.HLev, A.HOfs, M_I4, 4);
          Emit(IR_ADDI, 1, 0, 0);
          PushOpenElemSize(A, A.Typ^.Base);
          Emit(IR_BIN, BO_MUL, OK_U4, 0);
          X.Typ := TyInt;
        End
        Else If A.Mode In [IM_VAR, IM_REF] Then
        Begin
          If A.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
          ConstInt(X, TyZInt, A.Typ^.Size);
        End
        Else If IsStrConst(A) Then ConstInt(X, TyZInt, A.Typ^.Lo + 1)
        Else
        Begin
          If A.Mode <> IM_NONE Then ErrorAt(A.Ln, A.Cl, 'SIZE demande un type ou une variable');
          ConstInt(X, TyZInt, 0);
        End;
      End;
    SP_ENTIER, SP_FLOOR :
      Begin
        NeedFunc;
        StdArg(A);
        If Not IsRealT(A.Typ) And Not IsInt(A.Typ) Then ErrorAt(A.Ln, A.Cl, DispOf(X.Obj^.Name) + ' demande un r' + #130 + 'el');
        X.Typ := TyInt;
        If A.Mode = IM_CONST Then
        Begin
          R := ConstReal(A);
          If Abs(R) >= 2147483647.0 Then Begin ErrorAt(A.Ln, A.Cl, 'valeur trop grande'); R := 0; End;
          If (R < 0) And (Frac(R) <> 0) Then ConstInt(X, TyInt, Trunc(R) - 1) Else ConstInt(X, TyInt, Trunc(R));
        End
        Else If IsInt(A.Typ) Then Load(A)
        Else
        Begin
          Load(A);
          Emit(IR_INTR, INX_FLOOR, 0, 0);
          If ChecksOn Then Emit(IR_CONV, C_R8, C_I4, 1) Else Emit(IR_CONV, C_R8, C_I4, 0);
        End;
      End;
    SP_ASH : ShiftOp(1, False);
    SP_ASR : ShiftOp(1, True);
    SP_LSL, SP_LSH : ShiftOp(0, False);
    SP_ROR : ShiftOp(2, True);
    SP_ROT : ShiftOp(2, False);
    SP_SHL : BitOp(BO_SHL);
    SP_SHR : BitOp(BO_SHR);
    SP_BITAND : BitOp(BO_AND);
    SP_BITOR : BitOp(BO_OR);
    SP_BITXOR : BitOp(BO_XOR);
    SP_ASSERT :
      Begin
        NeedProc;
        StdArg(A);
        If (TClass(A.Typ) <> CL_BOOL) And (A.Typ <> TyNone) Then ErrorAt(A.Ln, A.Cl, 'ASSERT demande un BOOLEAN');
        If Accept(T_COMMA) Then Begin ItemInit(B); ConstExpr(B); End Else ConstInt(B, TyZInt, 0);
        If A.Mode = IM_CONST Then
        Begin
          If A.IV = 0 Then Begin Emit(IR_PUSHI, LongInt(B.IV), 0, 0); CallRtIR('AssertFail', VK_NONE); End;
        End
        Else If ChecksOn Then
        Begin
          Load(A);
          L := NewLabel;
          Emit(IR_JT, L, 0, 0);
          Emit(IR_PUSHI, LongInt(B.IV), 0, 0);
          CallRtIR('AssertFail', VK_NONE);
          EmitLabel(L);
        End
        Else If A.Mode = IM_VAL Then Emit(IR_POP, 4, 0, 0);
        X.Mode := IM_NONE;
      End;
    SP_COPY :
      Begin
        NeedProc;
        StdArg(A);
        PushStrArg(A);
        Expect(T_COMMA);
        DesigWrite := True;
        StdArg(B);
        DesigWrite := False;
        If Not (B.Mode In [IM_VAR, IM_REF]) Or Not IsCharArray(B.Typ) Then ErrorAt(B.Ln, B.Cl, 'COPY : tableau de CHAR attendu');
        PushStrArg(B);
        CallRtIR('StrCopy', VK_NONE);
        X.Mode := IM_NONE;
      End;
    SP_NEW, SP_SYSNEW :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        T := A.Typ;
        If Not (A.Mode In [IM_VAR, IM_REF]) Or (T = Nil) Or Not (T^.Form In [TF_POINTER, TF_ADDR]) Then
        Begin
          If A.Mode <> IM_NONE Then ErrorAt(A.Ln, A.Cl, 'NEW demande une variable pointeur');
          While Accept(T_COMMA) Do StdArg(B);
          X.Mode := IM_NONE;
        End
        Else
        Begin
          LoadAddr(A);
          ET := T^.Base;
          If (Id = SP_SYSNEW) Or (T^.Form = TF_ADDR) Then
          Begin
            { SYSTEM.NEW(p, n) : n octets (sans en-tete) }
            Expect(T_COMMA);
            StdArg(B);
            CoerceLoad(B, TyInt);
            CallRtIR('NewBlock', VK_I4);
            If T^.Form = TF_ADDR Then Emit(IR_ADDI, 4, 0, 0);
          End
          Else If (ET <> Nil) And (ET^.Form = TF_OPEN) Then
          Begin
            { NEW(p, n1, ..., nk) : [en-tete][HIGH 1..k][elements] }
            K := OpenDimsOf(ET);
            For D := 1 To K Do
            Begin
              Expect(T_COMMA);
              StdArg(B);
              CoerceLoad(B, TyInt);
              If D <= 16 Then
              Begin
                NTmp[D] := LocalAlloc(4, 4);
                Emit(IR_STLOC, NTmp[D], M_I4, 4);
              End;
            End;
            If K > 16 Then K := 16;
            AT := ET;
            While (AT <> Nil) And (AT^.Form = TF_OPEN) Do AT := AT^.Base;
            Emit(IR_PUSHI, AT^.Size, 0, 0);
            For D := 1 To K Do
            Begin
              Emit(IR_LDLOC, NTmp[D], M_I4, 4);
              Emit(IR_BIN, BO_MUL, OK_U4, 0);
            End;
            Emit(IR_ADDI, 4 * K, 0, 0);
            CallRtIR('NewBlock', VK_I4);
            Blk := LocalAlloc(4, 4);
            Emit(IR_STLOC, Blk, M_I4, 4);
            For D := 1 To K Do
            Begin
              Emit(IR_LDLOC, Blk, M_I4, 4);
              Emit(IR_ADDI, 4 * D, 0, 0);
              Emit(IR_LDLOC, NTmp[D], M_I4, 4);
              Emit(IR_ADDI, -1, 0, 0);
              Emit(IR_STIND, 0, M_I4, 4);
            End;
            Emit(IR_LDLOC, Blk, M_I4, 4);
          End
          Else
          Begin
            If ET = Nil Then ET := TyByte;
            Emit(IR_PUSHI, ET^.Size, 0, 0);
            CallRtIR('NewBlock', VK_I4);
            If ET^.Form = TF_RECORD Then
            Begin
              Blk := LocalAlloc(4, 4);
              Emit(IR_STLOC, Blk, M_I4, 4);
              Emit(IR_LDLOC, Blk, M_I4, 4);
              Emit(IR_PUSHDATA, EnsureTD(ET), 0, 0);
              Emit(IR_STIND, 0, M_I4, 4);
              Emit(IR_LDLOC, Blk, M_I4, 4);
            End;
          End;
          Emit(IR_STIND, 0, M_I4, 4);
          X.Mode := IM_NONE;
        End;
      End;
    SP_DISPOSE :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        If Not (A.Mode In [IM_VAR, IM_REF]) Or (TClass(A.Typ) <> CL_PTR) Then ErrorAt(A.Ln, A.Cl, 'variable pointeur attendue')
        Else
        Begin
          { sans ramasse-miettes : le pointeur est seulement remis a NIL }
          If A.Mode = IM_VAR Then LoadAddr(A);
          Emit(IR_PUSHI, 0, 0, 0);
          Emit(IR_STIND, 0, M_I4, 4);
        End;
        X.Mode := IM_NONE;
      End;
    SP_PACK, SP_UNPK :
      Begin
        NeedProc;
        DesigWrite := True;
        StdArg(A);
        DesigWrite := False;
        If Not (A.Mode In [IM_VAR, IM_REF]) Or Not IsRealT(A.Typ) Then ErrorAt(A.Ln, A.Cl, 'variable r' + #130 + 'elle attendue');
        Expect(T_COMMA);
        If A.Mode = IM_VAR Then LoadAddr(A);
        If A.Typ^.Form = TF_REAL Then Emit(IR_PUSHI, 4, 0, 0) Else Emit(IR_PUSHI, 8, 0, 0);
        If Id = SP_PACK Then
        Begin
          StdArg(B);
          CoerceLoad(B, TyInt);
          CallRtIR('PackReal', VK_NONE);
        End
        Else
        Begin
          DesigWrite := True;
          StdArg(B);
          DesigWrite := False;
          If Not (B.Mode In [IM_VAR, IM_REF]) Or Not IsInt(B.Typ) Or (B.Typ^.Size <> 4) Then ErrorAt(B.Ln, B.Cl, 'variable INTEGER attendue');
          LoadAddr(B);
          CallRtIR('UnpkReal', VK_NONE);
        End;
        X.Mode := IM_NONE;
      End;
    SP_ADR :
      Begin
        NeedFunc;
        StdArg(A);
        If A.Mode = IM_PROC Then Begin Load(A); X.Mode := IM_VAL; End
        Else If (A.Mode In [IM_VAR, IM_REF]) Or IsStrConst(A) Then LoadAddr(A)
        Else ErrorAt(A.Ln, A.Cl, 'ADR demande une variable');
        X.Mode := IM_VAL;
        X.Typ := TyAddr;
      End;
    SP_BIT :
      Begin
        NeedFunc;
        StdArg(A);
        CoerceLoad(A, TyAddr);
        Expect(T_COMMA);
        StdArg(B);
        CoerceLoad(B, TyInt);
        CallRtIR('BitTest', VK_I4);
        X.Typ := TyBool;
      End;
    SP_GET, SP_PUT :
      Begin
        NeedProc;
        StdArg(A);
        If Not (TClass(A.Typ) In [CL_INT, CL_ADDR, CL_PTR]) Then ErrorAt(A.Ln, A.Cl, 'adresse attendue');
        Load(A);
        Expect(T_COMMA);
        If Id = SP_GET Then
        Begin
          DesigWrite := True;
          StdArg(B);
          DesigWrite := False;
          If Not (B.Mode In [IM_VAR, IM_REF]) Then ErrorAt(B.Ln, B.Cl, 'variable attendue')
          Else If IsStructT(B.Typ) Then
          Begin
            { bloc : MOVE(a, ADR(v), SIZE(v)) }
            LoadAddr(B);
            Emit(IR_SWAP, 0, 0, 0);
            Emit(IR_PUSHI, B.Typ^.Size, 0, 0);
            Emit(IR_INTR, INX_MEMMOVE, 0, 0);
          End
          Else
          Begin
            T := B.Typ;
            Emit(IR_LDIND, 0, MemOfT(T), MemSize(MemOfT(T), T^.Size));
            Tmp := LocalAlloc(8, 4);
            If VKOf(T) = VK_R8 Then Emit(IR_STLOC, Tmp, M_R8, 8) Else Emit(IR_STLOC, Tmp, M_I4, 4);
            LoadAddr(B);
            If VKOf(T) = VK_R8 Then Emit(IR_LDLOC, Tmp, M_R8, 8) Else Emit(IR_LDLOC, Tmp, M_I4, 4);
            Emit(IR_STIND, 0, MemOfT(T), MemSize(MemOfT(T), T^.Size));
          End;
        End
        Else
        Begin
          StdArg(B);
          If IsStrConst(B) And (B.Typ^.Lo > 1) Then ErrorAt(B.Ln, B.Cl, 'valeur scalaire attendue');
          T := B.Typ;
          If T^.Form = TF_ZINT Then T := TyInt;
          If T^.Form = TF_ZREAL Then T := TyLReal;
          If IsStrConst(B) Then T := TyChar;
          If IsStructT(T) Then
          Begin
            LoadAddr(B);
            Emit(IR_PUSHI, T^.Size, 0, 0);
            Emit(IR_INTR, INX_MEMMOVE, 0, 0);
          End
          Else
          Begin
            CoerceLoad(B, T);
            Emit(IR_STIND, 0, MemOfT(T), MemSize(MemOfT(T), T^.Size));
          End;
        End;
        X.Mode := IM_NONE;
      End;
    SP_MOVE :
      Begin
        NeedProc;
        { SYSTEM.MOVE(source, destination, n) ; MEMMOVE(dst, src, n) }
        StdArg(A); CoerceLoad(A, TyAddr);
        Tmp := LocalAlloc(4, 4);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        Expect(T_COMMA);
        StdArg(B); CoerceLoad(B, TyAddr);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        Expect(T_COMMA);
        StdArg(C); CoerceLoad(C, TyInt);
        Emit(IR_INTR, INX_MEMMOVE, 0, 0);
        X.Mode := IM_NONE;
      End;
    SP_VAL :
      Begin
        NeedFunc;
        T := TypeArg;
        Expect(T_COMMA);
        StdArg(A);
        X := A;
        If (T = TyNone) Or (A.Mode = IM_NONE) Then Begin X.Mode := IM_NONE; X.Typ := TyNone; End
        Else If A.Mode = IM_CONST Then
        Begin
          If IsRealT(T) And Not IsRealT(A.Typ) Then X.RV := A.IV
          Else If Not IsRealT(T) And IsRealT(A.Typ) Then
          Begin
            ErrorAt(A.Ln, A.Cl, 'SYSTEM.VAL d''une constante r' + #130 + 'elle');
            X.IV := 0;
          End
          Else If Not IsRealT(T) Then
          Begin
            X.IV := A.IV And $FFFFFFFF;
            If (BaseOf(T)^.Form = TF_INT) And (X.IV > $7FFFFFFF) Then X.IV := X.IV - $100000000
            Else If T^.Size = 1 Then X.IV := X.IV And $FF
            Else If T^.Size = 2 Then X.IV := X.IV And $FFFF;
          End;
          X.Typ := T;
        End
        Else If IsStructT(T) Or IsStructT(A.Typ) Then
        Begin
          { meme memoire vue sous un autre type }
          If Not (A.Mode In [IM_VAR, IM_REF]) Then ErrorAt(A.Ln, A.Cl, 'SYSTEM.VAL : variable attendue');
          X.Typ := T;
          X.IsOpen := False;
          X.TagMode := TG_STATIC;
        End
        Else
        Begin
          Load(X);
          If IsRealT(T) <> IsRealT(A.Typ) Then
          Begin
            Tmp := LocalAlloc(8, 4);
            If IsRealT(A.Typ) Then
            Begin
              If T^.Size = 8 Then ErrorAt(A.Ln, A.Cl, 'SYSTEM.VAL : tailles diff' + #130 + 'rentes');
              Emit(IR_STLOC, Tmp, M_R4, 4);
              Emit(IR_LDLOC, Tmp, M_I4, 4);
            End
            Else
            Begin
              Emit(IR_STLOC, Tmp, M_I4, 4);
              If T^.Form = TF_REAL Then Emit(IR_LDLOC, Tmp, M_R4, 4)
              Else ErrorAt(A.Ln, A.Cl, 'SYSTEM.VAL : tailles diff' + #130 + 'rentes');
            End;
          End
          Else If Not IsRealT(T) Then
          Begin
            If T^.Size = 1 Then Begin Emit(IR_PUSHI, $FF, 0, 0); Emit(IR_BIN, BO_AND, OK_U4, 0); End
            Else If T^.Size = 2 Then Begin Emit(IR_PUSHI, $FFFF, 0, 0); Emit(IR_BIN, BO_AND, OK_U4, 0); End;
          End
          Else If T^.Form = TF_REAL Then Emit(IR_CONV, C_R8, C_R4, 0);
          X.Mode := IM_VAL;
          X.Typ := T;
        End;
      End;
    SP_GETREG, SP_PUTREG :
      Begin
        ErrorAt(Ln, Cl, 'SYSTEM.GETREG et SYSTEM.PUTREG ne sont pas disponibles');
        StdArg(A); Expect(T_COMMA); StdArg(B);
        X.Mode := IM_NONE;
      End;
  Else
    ErrorAt(Ln, Cl, 'proc' + #130 + 'dure standard non disponible');
    X.Mode := IM_NONE;
  End;
  Expect(T_RPAR);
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
Var X : TItem; T : PType; N, Ln, Cl, Tmp : LongInt;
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
    If IsCharArray(T) And IsCharArray(X.Typ) And Not SameType(T, X.Typ) And (X.Mode In [IM_VAR, IM_REF]) Then
    Begin
      { tableaux de CHAR de longueurs differentes : copie de la chaine }
      If T^.Form = TF_ARRAY Then
      Begin
        Tmp := LocalAlloc(4, 4);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        PushStrArg(X);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        Emit(IR_PUSHI, T^.Hi - T^.Lo, 0, 0);
        CallRtIR('StrCopy', VK_NONE);
        Exit;
      End;
    End;
    If Not SameType(T, X.Typ) And Not ((TClass(T) = CL_SET) And (TClass(X.Typ) = CL_SET) And (T^.Size = X.Typ^.Size)) And
       Not ((T^.Form = TF_RECORD) And (X.Typ^.Form = TF_RECORD) And Extends(X.Typ, T)) Then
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
Var LTop, LEnd, LNext : LongInt;
Begin
  NextTok;
  LTop := NewLabel; LEnd := NewLabel;
  EmitLabel(LTop);
  LNext := NewLabel;
  CondJumpFalse(LNext);
  Expect(K_DO);
  StatSeq;
  Emit(IR_JMP, LTop, 0, 0);
  { Oberon-07 : WHILE c1 DO s1 ELSIF c2 DO s2 ... END }
  While TK = K_ELSIF Do
  Begin
    EmitLabel(LNext);
    NextTok;
    LNext := NewLabel;
    CondJumpFalse(LNext);
    Expect(K_DO);
    StatSeq;
    Emit(IR_JMP, LTop, 0, 0);
  End;
  EmitLabel(LNext);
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

Function TypeAtColon : PObj; Forward;
Procedure TypeCase(Var X : TItem); Forward;

Procedure CaseStmt;
Var X, A, B : TItem; T : PType; Sel, LEnd, LBody, LNext, Kind, I, N : LongInt;
    LoV, HiV : Array[0..MAX_CASE_LAB - 1] Of LongInt;
    LoI, HiI : Int64; HasElse, Dup : Boolean; SaveTP : LongInt;
Begin
  NextTok;
  ItemInit(X);
  If (TK = T_ID) And (TKAt(1) = K_OF) Then
  Begin
    { CASE de type (Oberon-07) : CASE v OF T1 : ... | T2 : ... END }
    SaveTP := TP;
    NextTok; NextTok;
    If (TypeAtColon <> Nil) Then
    Begin
      TP := SaveTP;
      Designator(X);
      TypeCase(X);
      Exit;
    End;
    TP := SaveTP;
  End;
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
  { sans ELSE : une valeur non prevue ne fait rien (comme les exemples de
    DEV-COOLS ; le rapport d'Oberon demanderait une erreur) }
  EmitLabel(LEnd);
  Expect(K_END);
End;

{ type designe par le nom courant, suivi de ':' (etiquette de CASE de type) }
Function TypeAtColon : PObj;
Var O, P : PObj;
Begin
  TypeAtColon := Nil;
  If TK <> T_ID Then Exit;
  O := Resolve(Lookup(TokN^[TP]));
  If O = Nil Then Exit;
  If (O^.Kind = OB_MODULE) And (TKAt(1) = T_DOT) And (TKAt(2) = T_ID) Then
  Begin
    P := FindIn(O^.Scope, TokN^[TP + 2]);
    If P = Nil Then Exit;
    O := Resolve(P);
    If (O <> Nil) And (O^.Kind = OB_TYPE) And (TKAt(3) In [T_COLON, T_COMMA]) Then TypeAtColon := O;
    Exit;
  End;
  If (O^.Kind = OB_TYPE) And (TKAt(1) In [T_COLON, T_COMMA]) Then TypeAtColon := O;
End;

{ une branche gardee : v : T DO (WITH) ou T : (CASE) ; test, saut si faux }
Procedure GuardBranch(V : PObj; Var X : TItem; T : PType; LNext : LongInt);
Var Y : TItem; Ln, Cl, Tmp : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  If Not GuardTypeOK(V^.Typ, T, Ln, Cl) Then Exit;
  ItemInit(Y);
  VarItem(V, Y);
  If V^.Typ^.Form = TF_POINTER Then
  Begin
    Load(Y);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_PUSHI, 0, 0, 0);
    Emit4(IR_JCMP, LNext, CC_EQ, OK_U4, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_LDIND, 0, M_I4, 4);
    EmitTagTest(RecOf(T));
  End
  Else
  Begin
    If Y.Mode = IM_VAR Then LoadAddr(Y);
    PushTag(Y);
    EmitTagTest(T);
    Emit(IR_SWAP, 0, 0, 0);
    Emit(IR_POP, 4, 0, 0);
  End;
  Emit(IR_JF, LNext, 0, 0);
End;

{ corps d'une branche gardee }
Procedure GuardedBody(V : PObj; T : PType);
Begin
  If WithN < 32 Then
  Begin
    Inc(WithN);
    WithObj[WithN] := V;
    WithTyp[WithN] := T;
  End;
  StatSeq;
  Dec(WithN);
End;

{ WITH v : T DO ... | v : T DO ... ELSE ... END (Oberon-2) }
Procedure WithStmt;
Var LEnd, LNext, LPop, Ln, Cl, Name : LongInt; V, O : PObj; T : PType; X : TItem; IsPtr, HasElse : Boolean;
Begin
  NextTok;
  LEnd := NewLabel;
  HasElse := False;
  Repeat
    If TK In [T_BAR, K_ELSE, K_END] Then Continue;
    Ln := CurLn; Cl := CurCl;
    V := QualObj(Name);
    Expect(T_COLON);
    O := QualObj(Name);
    If (V = Nil) Or (V^.Kind <> OB_VAR) Or (O = Nil) Or (O^.Kind <> OB_TYPE) Then
    Begin
      If (V <> Nil) And (O <> Nil) Then ErrorAt(Ln, Cl, 'WITH v : T DO attendu (variable et type)');
      Expect(K_DO);
      StatSeq;
      Continue;
    End;
    T := O^.Typ;
    IsPtr := V^.Typ^.Form = TF_POINTER;
    LNext := NewLabel;
    ItemInit(X);
    GuardBranch(V, X, T, LNext);
    Expect(K_DO);
    GuardedBody(V, T);
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
  Until Not Accept(T_BAR);
  If Accept(K_ELSE) Then
  Begin
    HasElse := True;
    StatSeq;
  End;
  If Not HasElse Then CallRtIR('GuardError', VK_NONE);
  EmitLabel(LEnd);
  Expect(K_END);
End;

{ CASE de type (Oberon-07) }
Procedure TypeCase(Var X : TItem);
Var LEnd, LNext, LBody, Name : LongInt; V, O : PObj; T : PType; Y : TItem; HasElse : Boolean;
Begin
  V := X.Obj;
  If (V = Nil) Or (V^.Kind <> OB_VAR) Or Not (X.Typ^.Form In [TF_POINTER, TF_RECORD]) Then
  Begin
    ErrorAt(X.Ln, X.Cl, 'CASE de type : variable pointeur ou param' + #138 + 'tre VAR article attendu');
    V := Nil;
  End;
  If X.Mode = IM_REF Then Emit(IR_POP, 4, 0, 0);
  Expect(K_OF);
  LEnd := NewLabel;
  Repeat
    If TK In [T_BAR, K_ELSE, K_END] Then Continue;
    O := QualObj(Name);
    T := Nil;
    If (O <> Nil) And (O^.Kind = OB_TYPE) Then T := O^.Typ
    Else If O <> Nil Then Err('type attendu (CASE de type)');
    Expect(T_COLON);
    LNext := NewLabel;
    If (V <> Nil) And (T <> Nil) Then
    Begin
      GuardBranch(V, Y, T, LNext);
      GuardedBody(V, T);
      Emit(IR_JMP, LEnd, 0, 0);
    End
    Else StatSeq;
    EmitLabel(LNext);
  Until Not Accept(T_BAR);
  HasElse := False;
  If Accept(K_ELSE) Then Begin HasElse := True; StatSeq; End;
  EmitLabel(LEnd);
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
    Else If TkSeqEnd(TK) Then Break
    Else If (TK = K_RETURN) And (TP <> Last) Then Continue   { Oberon-07 : ... RETURN x END }
    Else
    Begin
      Err(''';'' attendu au lieu de ' + Found(TK));
      If TP = Last Then NextTok;
    End;
  Until TkSeqEnd(TK);
End;
{ ==================================================================== }
{ Partie 7 - Declarations : constantes, types, variables, procedures   }
{ (et procedures liees a un type) ; traduction differee des corps      }
{ ==================================================================== }
{ Le corps d'une procedure est saute a la lecture de son en-tete       }
{ (SkipBody) et traduit quand toutes les declarations du bloc sont     }
{ connues (CompilePending) : un appel a une procedure declaree plus    }
{ loin dans le bloc est donc permis. Parametres dans le cadre :        }
{ [EBP+8] lien statique (procedure imbriquee), puis le dernier         }
{ argument ... jusqu'au premier ; tableau ouvert : adresse et un HIGH  }
{ par dimension ; parametre VAR article : adresse et descripteur ;     }
{ parametre valeur structure : adresse, copie par l'appele ; un        }
{ tableau ouvert passe par valeur et modifie est recopie dans la pile  }
{ secondaire de OBRTS (passe d'essai muette des instructions).         }
{ ==================================================================== }

Var
  DeclLev : LongInt;             { niveau des variables : 0 module (BSS), k procedure }
  PendHead, PendTail : PObj;     { corps en attente du bloc courant }
  InitN : LongInt;               { modules locaux du bloc courant : corps a appeler }
  InitFn, InitLev : Array[1..64] Of LongInt;
  CurModName : LongInt;          { module (unite) en cours }
  CurIsLib : Boolean;            { unite de la bibliotheque integree }
  FwdT : Array[1..512] Of PType; { pointeurs vers des types pas encore declares }
  FwdN : LongInt;
  DummyX : TItem;

Function ParseType : PType; Forward;
Function ProcTypeTail(Named : Boolean) : PType; Forward;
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

{ marque d'exportation apres un nom : * (exporte) ou - (lecture seule) }
Function ExportMark(Var RO : Boolean) : Boolean;
Var R : Boolean;
Begin
  RO := False;
  R := False;
  If TK = T_STAR Then Begin NextTok; R := True; End
  Else If (TK = T_MINUS) And (TKAt(1) In [T_COLON, T_COMMA, T_EQ, T_SEMI, T_LPAR]) Then
  Begin
    NextTok;
    R := True;
    RO := True;
  End;
  If (DeclLev > 0) And R Then Err('seuls les objets du module peuvent ' + #136 + 'tre export' + #130 + 's');
  ExportMark := R;
End;

{ ARRAY n, m OF T ; ARRAY OF T (tableau ouvert : pointeur ou parametre) }
Function ArrayType : PType;
Var Lens : Array[1..16] Of LongInt; N, I, Ln, Cl : LongInt; T, E : PType; X : TItem;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { ARRAY }
  If Accept(K_OF) Then
  Begin
    T := NewType(TF_OPEN, 8);
    T^.Base := ParseType;
    T^.Align := 4;
    ArrayType := T;
    Exit;
  End;
  N := 0;
  Repeat
    Inc(N);
    If N > 16 Then Begin Err('trop de dimensions'); N := 16; End;
    ItemInit(X);
    ConstExpr(X);
    Lens[N] := 1;
    If (X.Mode = IM_CONST) And IsInt(X.Typ) Then
    Begin
      If X.IV <= 0 Then ErrorAt(X.Ln, X.Cl, 'longueur de tableau positive attendue')
      Else If X.IV > MaxObjSize Then ErrorAt(X.Ln, X.Cl, 'tableau trop grand')
      Else Lens[N] := LongInt(X.IV);
    End
    Else If X.Mode <> IM_NONE Then ErrorAt(X.Ln, X.Cl, 'longueur constante enti' + #138 + 're attendue');
  Until Not Accept(T_COMMA);
  Expect(K_OF);
  E := ParseType;
  For I := N DownTo 1 Do
  Begin
    T := NewType(TF_ARRAY, 4);
    T^.Base := E;
    T^.Index := TyInt;
    T^.Align := E^.Align;
    If E^.Form = TF_OPEN Then ErrorAt(Ln, Cl, 'un tableau ouvert ne peut pas ' + #136 + 'tre un ' + #130 + 'l' + #130 + 'ment');
    If Int64(Lens[I]) * E^.Size > MaxObjSize Then
    Begin
      ErrorAt(Ln, Cl, 'tableau trop grand (' + IStr(Lens[I]) + ' ' + #130 + 'l' + #130 + 'ments de ' + IStr(E^.Size) + ' octets)');
      Lens[I] := 1;
    End;
    T^.Lo := 0; T^.Hi := Lens[I] - 1;
    T^.Size := Lens[I] * E^.Size;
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

Procedure FieldList(RT : PType; Var Tail : PObj; Var Ofs : LongInt);
Var Names : Array[1..64] Of LongInt; Lns, Cls : Array[1..64] Of LongInt; N, I : LongInt;
    Exps, ROs : Array[1..64] Of Boolean; T : PType; F : PObj;
Begin
  If TK <> T_ID Then Exit;   { liste vide }
  N := 0;
  Repeat
    Inc(N);
    If N > 64 Then Begin Err('trop de champs dans une liste'); N := 64; End;
    Lns[N] := CurLn; Cls[N] := CurCl;
    Names[N] := ExpectId;
    Exps[N] := ExportMark(ROs[N]);
  Until Not Accept(T_COMMA);
  Expect(T_COLON);
  T := ParseType;
  If T^.Form = TF_OPEN Then Err('tableau ouvert interdit dans un article');
  For I := 1 To N Do
  Begin
    If Names[I] = 0 Then Continue;
    If FindField(RT, Names[I]) <> Nil Then ErrorAt(Lns[I], Cls[I], 'champ ''' + DispOf(Names[I]) + ''' en double');
    Ofs := AlignUp4(Ofs, T^.Align);
    F := NewObj(OB_FIELD, Names[I], T);
    F^.Ofs := Ofs;
    F^.Ln := Lns[I]; F^.Cl := Cls[I];
    F^.Exported := Exps[I];
    F^.ReadOnly := ROs[I];
    F^.OwnUnit := CurUnit;
    AddField(RT, Tail, F);
    Ofs := Ofs + T^.Size;
    If T^.Align > RT^.Align Then RT^.Align := T^.Align;
  End;
End;

{ RECORD [(Base)] champs END }
Function RecordType : PType;
Var RT, BT : PType; Tail : PObj; Ofs, Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;   { RECORD }
  RT := NewType(TF_RECORD, 0);
  RT^.Align := 1;
  RT^.OwnUnit := CurUnit;
  RT^.ModName := CurModName;
  Ofs := 0;
  If Accept(T_LPAR) Then
  Begin
    BT := TypeIdent;
    Expect(T_RPAR);
    If (BT <> Nil) And (BT^.Form = TF_POINTER) And (BT^.Base <> Nil) And (BT^.Base^.Form = TF_RECORD) Then BT := BT^.Base;
    If (BT = Nil) Or (BT^.Form <> TF_RECORD) Then
    Begin
      If BT <> TyNone Then ErrorAt(Ln, Cl, 'type de base : article attendu');
    End
    Else
    Begin
      RT^.Base := BT;
      RT^.ExtLev := BT^.ExtLev + 1;
      If RT^.ExtLev >= MAXEXT Then ErrorAt(Ln, Cl, 'trop de niveaux d''extension (' + IStr(MAXEXT) + ' au plus)');
      Ofs := BT^.Size;
      RT^.Align := BT^.Align;
    End;
  End;
  Tail := Nil;
  Repeat
    FieldList(RT, Tail, Ofs);
    If TK = T_SEMI Then NextTok Else Break;
  Until False;
  Expect(K_END);
  Ofs := AlignUp4(Ofs, RT^.Align);
  If Ofs > MaxObjSize Then ErrorAt(Ln, Cl, 'article trop grand (' + IStr(Ofs) + ' octets)');
  RT^.Size := Ofs;
  RT^.RecNext := RecList;
  RecList := RT;
  RecordType := RT;
End;

Function PointerTypeInto(T : PType) : PType;
Var O : PObj; Name : LongInt;
Begin
  NextTok;   { POINTER }
  Expect(K_TO);
  If (TK = T_ID) And (TKAt(1) <> T_DOT) Then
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
      PointerTypeInto := T;
      Exit;
    End;
  End;
  T^.Base := ParseType;
  PointerTypeInto := T;
End;

Function PointerType : PType;
Begin
  PointerType := PointerTypeInto(NewType(TF_POINTER, 4));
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

{ type d'un parametre formel : [ARRAY OF]* identificateur de type }
Function FormalType : PType;
Var T : PType;
Begin
  If TK = K_ARRAY Then
  Begin
    NextTok;
    Expect(K_OF);
    T := NewType(TF_OPEN, 8);
    T^.Base := FormalType;
    T^.Align := 4;
    FormalType := T;
  End
  Else If TK = K_PROCEDURE Then
  Begin
    NextTok;
    FormalType := ProcTypeTail(False);
  End
  Else FormalType := TypeIdent;
End;

Procedure AddParam(PT : PType; Var Tail : PObj; Name : LongInt; T : PType; IsVar : Boolean; Ln, Cl : LongInt);
Var F : PObj;
Begin
  F := NewObj(OB_VAR, Name, T);
  F^.VarPar := IsVar;
  F^.IsPar := True;
  F^.HasTag := IsVar And (T <> Nil) And (T^.Form = TF_RECORD);
  F^.Ln := Ln; F^.Cl := Cl;
  F^.Next := Nil;
  If Tail = Nil Then PT^.Fields := F Else Tail^.Next := F;
  Tail := F;
  Inc(PT^.NPar);
End;

Function ProcTypeTail(Named : Boolean) : PType;
Var PT, T : PType; Tail : PObj; IsVar : Boolean; Names : Array[1..64] Of LongInt;
    Lns, Cls : Array[1..64] Of LongInt; N, I : LongInt; X : TItem;
Begin
  PT := NewType(TF_PROC, 4);
  Tail := Nil;
  If Accept(T_LPAR) Then
  Begin
    If TK <> T_RPAR Then
    Repeat
      IsVar := Accept(K_VAR);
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
      If (TK = T_ASSIGN) And CurIsLib Then
      Begin
        { bibliotheque integree : valeur par defaut (Out.Real(x[, n])) }
        NextTok;
        ItemInit(X);
        ConstExpr(X);
        Tail^.HasDef := True;
        Tail^.DefIV := X.IV;
        If IsRealT(X.Typ) Then Tail^.DefRV := X.RV Else Tail^.DefRV := X.IV;
      End;
      If TK = T_SEMI Then NextTok Else Break;
    Until TK = T_RPAR;
    Expect(T_RPAR);
  End;
  If Accept(T_COLON) Then PT^.Ret := TypeIdent;
  ProcTypeTail := PT;
End;

Function ParseType : PType;
Begin
  Case TK Of
    T_ID : ParseType := TypeIdent;
    K_ARRAY : ParseType := ArrayType;
    K_RECORD : ParseType := RecordType;
    K_POINTER : ParseType := PointerType;
    K_PROCEDURE : Begin NextTok; ParseType := ProcTypeTail(False); End;
  Else
    Err('type attendu au lieu de ' + Found(TK));
    ParseType := TyNone;
  End;
End;

{ ---------------- CONST, TYPE, VAR ---------------- }

Procedure ConstDecls;
Var Name, Ln, Cl : LongInt; X : TItem; O : PObj; Ex, RO : Boolean;
Begin
  NextTok;   { CONST }
  While TK = T_ID Do
  Begin
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    Ex := ExportMark(RO);
    Expect(T_EQ);
    ItemInit(X);
    ConstExpr(X);
    O := Declare(OB_CONST, Name, X.Typ, Ln, Cl);
    O^.Exported := Ex;
    If X.Mode = IM_CONST Then
    Begin
      O^.IV := X.IV; O^.RV := X.RV; O^.SL := X.SL; O^.Ofs := X.Ofs;
    End
    Else O^.Typ := TyNone;
    Expect(T_SEMI);
  End;
End;

Procedure TypeDecls;
Var Name, Ln, Cl : LongInt; T : PType; O : PObj; Ex, RO : Boolean;
Begin
  NextTok;   { TYPE }
  While TK = T_ID Do
  Begin
    Ln := CurLn; Cl := CurCl;
    Name := ExpectId;
    Ex := ExportMark(RO);
    Expect(T_EQ);
    If TK = K_POINTER Then
    Begin
      { T = POINTER TO RECORD ... suivant : T END : nom connu des le debut }
      T := NewType(TF_POINTER, 4);
      O := Declare(OB_TYPE, Name, T, Ln, Cl);
      T^.Name := Name; T^.ModName := CurModName;
      T := PointerTypeInto(T);
    End
    Else
    Begin
      T := ParseType;
      O := Declare(OB_TYPE, Name, T, Ln, Cl);
    End;
    O^.Exported := Ex;
    If (T^.Name = 0) And (T <> TyNone) Then Begin T^.Name := Name; T^.ModName := CurModName; End;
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
    Exps, ROs : Array[1..64] Of Boolean; T : PType; O : PObj;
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
      Exps[N] := ExportMark(ROs[N]);
    Until Not Accept(T_COMMA);
    Expect(T_COLON);
    T := ParseType;
    If T^.Form = TF_OPEN Then Err('tableau ouvert : seulement pour un pointeur ou un param' + #138 + 'tre');
    If (DeclLev > 0) And (T^.Size > MaxObjSize) Then ErrorAt(Lns[1], Cls[1], 'variable locale trop grande');
    For I := 1 To N Do
    Begin
      If Names[I] = 0 Then Continue;
      O := Declare(OB_VAR, Names[I], T, Lns[I], Cls[I]);
      O^.Lev := DeclLev;
      O^.Exported := Exps[I];
      O^.ReadOnly := ROs[I];
      O^.Ofs := VarAlloc(T);
    End;
    Expect(T_SEMI);
  End;
End;

{ ---------------- procedures ---------------- }

{ le corps commence-t-il ici ? (PROCEDURE ... ; puis pas EXTERNAL / FORWARD,
  ni PROCEDURE ^ ) }
Function ProcHasBodyAt(P : LongInt) : Boolean;
Var D, K : LongInt; S : String;
Begin
  ProcHasBodyAt := True;
  If (P + 1 < TokCnt) And (TokK^[P + 1] = T_CARET) Then Begin ProcHasBodyAt := False; Exit; End;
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

{ demande 367 : fin du corps saute par SkipBody (messages a part : les
  chaines prendraient ESI et EDI dans la boucle) }
Procedure SkipBodyEnd(Name : LongInt); Register;
Begin
  NextTok;
  If TK = T_ID Then
  Begin
    If TokN^[TP] <> Name Then Err('''END ' + DispOf(Name) + ''' attendu au lieu de ''END ' + DispOf(TokN^[TP]) + '''');
    NextTok;
  End
  Else Err('nom de la proc' + #130 + 'dure attendu apr' + #138 + 's END');
End;

Procedure SkipBodyEof(Name : LongInt); Register;
Begin
  Err('fin de fichier dans le corps de ' + DispOf(Name));
End;

{ saute un corps jusqu'a END Nom (inclus) }
Procedure SkipBody(Name : LongInt);
Var Depth, K : LongInt;
Begin
  Depth := 1;
  K := TokK^[TP];
  While K <> T_EOF Do
  Begin
    Case K Of
      K_RECORD, K_CASE, K_IF, K_WHILE, K_FOR, K_LOOP, K_WITH : Depth := Depth + 1;
      K_PROCEDURE :
        If (TKAt(-1) = T_SEMI) And ProcHasBodyAt(TP) Then Depth := Depth + 1;
      K_END :
        Begin
          Depth := Depth - 1;
          If Depth = 0 Then
          Begin
            SkipBodyEnd(Name);
            Exit;
          End;
        End;
    End;
    { NextTok : K n'est pas T_EOF ici }
    TP := TP + 1;
    K := TokK^[TP];
  End;
  SkipBodyEof(Name);
End;

{ PROCEDURE [^|*] [(recepteur)] Nom[*|-] [parametres] [: Type] ; ... }
Procedure ProcDecl;
Var Name, Ln, Cl, Dll, Fnc, Conv, K, RName, RLn, RCl, TName : LongInt; PT, BT, RT, RTT : PType;
    O, P, Prev, M, R : PObj; S, D : String; IsExt, IsIntr, IsFwd, Existing, RVar, Ex, RO, IsMeth : Boolean;
Begin
  NextTok;   { PROCEDURE }
  IsFwd := False;
  If Accept(T_CARET) Then IsFwd := True
  Else If (TK = T_STAR) Or (TK = T_MINUS) Then NextTok;   { PROCEDURE* (interruption) : ignore }
  IsMeth := False;
  RT := Nil; RTT := Nil; RName := 0; RVar := False; RLn := 0; RCl := 0;
  If TK = T_LPAR Then
  Begin
    { recepteur : (VAR r : T) ou (p : P) }
    NextTok;
    IsMeth := True;
    RVar := Accept(K_VAR);
    RLn := CurLn; RCl := CurCl;
    RName := ExpectId;
    Expect(T_COLON);
    RTT := TypeIdent;
    Expect(T_RPAR);
    If (RTT <> Nil) And (RTT^.Form = TF_POINTER) And (RTT^.Base <> Nil) And (RTT^.Base^.Form = TF_RECORD) Then RT := RTT^.Base
    Else If (RTT <> Nil) And (RTT^.Form = TF_RECORD) Then
    Begin
      RT := RTT;
      If Not RVar Then ErrorAt(RLn, RCl, 'r' + #130 + 'cepteur article : VAR attendu');
    End
    Else If RTT <> TyNone Then ErrorAt(RLn, RCl, 'r' + #130 + 'cepteur : article ou pointeur vers un article attendu');
    If (RT <> Nil) And (RT^.OwnUnit <> CurUnit) Then
      ErrorAt(RLn, RCl, 'une proc' + #130 + 'dure li' + #130 + 'e doit ' + #136 + 'tre d' + #130 + 'clar' + #130 + 'e dans le module du type');
    If DeclLev > 0 Then ErrorAt(RLn, RCl, 'une proc' + #130 + 'dure li' + #130 + 'e doit ' + #136 + 'tre d' + #130 + 'clar' + #130 + 'e au niveau du module');
  End;
  Ln := CurLn; Cl := CurCl;
  Name := ExpectId;
  Ex := ExportMark(RO);
  PT := ProcTypeTail(True);
  Expect(T_SEMI);
  IsExt := False; IsIntr := False;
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
      { pas de descripteur cache pour une procedure externe }
      P := PT^.Fields;
      While P <> Nil Do Begin P^.HasTag := False; P := P^.Next; End;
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
      P := PT^.Fields;
      While P <> Nil Do Begin P^.HasTag := False; P := P^.Next; End;
    End
    Else If S = 'FORWARD' Then
    Begin
      NextTok;
      IsFwd := True;
      Expect(T_SEMI);
    End;
  End;
  If IsMeth Then
  Begin
    { procedure liee au type RT }
    BT := NewType(TF_PROC, 4);
    BT^ := PT^;
    R := NewObj(OB_VAR, RName, RTT);
    R^.VarPar := RVar; R^.IsPar := True;
    R^.HasTag := RVar And (RTT <> Nil) And (RTT^.Form = TF_RECORD);
    R^.Ln := RLn; R^.Cl := RCl;
    R^.Next := PT^.Fields;
    BT^.Fields := R;
    BT^.NPar := PT^.NPar + 1;
    O := Nil;
    If RT <> Nil Then
    Begin
      M := RT^.Meths;
      While M <> Nil Do
      Begin
        If M^.Name = Name Then O := M;
        M := M^.MNext;
      End;
      If FindField(RT, Name) <> Nil Then
        If (FindField(RT, Name)^.Kind = OB_FIELD) Then ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' est d' + #130 + 'j' + #133 + ' un champ de ' + TypeName(RT));
    End;
    If (O <> Nil) And O^.IsFwd And Not O^.Defined Then
    Begin
      If Not SameProcSig(O^.Typ, PT) Then ErrorAt(Ln, Cl, 'l''en-t' + #136 + 'te de ''' + DispOf(Name) + ''' diff' + #138 + 're de sa d' + #130 + 'claration');
      O^.BodyTyp := BT;
      If IsFwd Then Begin ErrorAt(Ln, Cl, 'd' + #130 + 'claration ^ en double'); Exit; End;
    End
    Else
    Begin
      If O <> Nil Then ErrorAt(Ln, Cl, 'proc' + #130 + 'dure li' + #130 + 'e ''' + DispOf(Name) + ''' en double');
      O := NewObj(OB_PROC, Name, PT);
      O^.Ln := Ln; O^.Cl := Cl;
      O^.IsMethod := True;
      O^.RecvTyp := RT;
      O^.RecvPtr := Not RVar;
      O^.Exported := Ex;
      O^.OwnUnit := CurUnit;
      O^.PLev := 1;
      O^.DeclScope := CurScope;
      O^.BodyTyp := BT;
      O^.MIdx := -1;
      If RT <> Nil Then
      Begin
        O^.MNext := RT^.Meths;
        RT^.Meths := O;
      End;
      O^.Fn := FuncNew(FK_SUB);
      If (RT <> Nil) And (RT^.Name > 0) Then TName := RT^.Name Else TName := 0;
      If TName > 0 Then Fn^[O^.Fn]^.Name := Copy(FnName(TName) + '.' + DispOf(Name), 1, 63)
      Else Fn^[O^.Fn]^.Name := FnName(Name);
      Fn^[O^.Fn]^.Level := 1;
      If IsExt Or IsIntr Then ErrorAt(Ln, Cl, 'une proc' + #130 + 'dure li' + #130 + 'e ne peut pas ' + #136 + 'tre EXTERNAL');
      If IsFwd Then Begin O^.IsFwd := True; Exit; End;
    End;
  End
  Else
  Begin
    O := Resolve(FindIn(CurScope, Name));
    Existing := (O <> Nil) And (O^.Kind = OB_PROC) And O^.IsFwd And Not O^.Defined And
      (FindIn(CurScope, Name)^.Kind = OB_PROC);
    If (O <> Nil) And (O^.Kind = OB_PROC) And Not Existing And CurIsLib And (FindIn(CurScope, Name)^.Kind = OB_PROC) And
       (O^.Defined Or (O^.ExtImp > 0) Or (O^.Intr > 0)) Then
    Begin
      { bibliotheque : surcharge (meme nom, autre premier parametre) }
      Prev := O;
      While Prev^.Overload <> Nil Do Prev := Prev^.Overload;
      O := NewObj(OB_PROC, Name, PT);
      O^.Ln := Ln; O^.Cl := Cl;
      Prev^.Overload := O;
      Existing := False;
    End
    Else If Existing Then
    Begin
      If Not SameProcSig(O^.Typ, PT) Then
        ErrorAt(Ln, Cl, 'l''en-t' + #136 + 'te de ''' + DispOf(Name) + ''' diff' + #138 + 're de sa d' + #130 + 'claration');
      If IsExt Or IsIntr Then ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' : d' + #130 + 'claration ^ d''une proc' + #130 + 'dure externe');
      O^.BodyTyp := PT;
      O^.DeclScope := CurScope;
      If Ex Then O^.Exported := True;
      If IsFwd Then Begin ErrorAt(Ln, Cl, 'd' + #130 + 'claration ^ en double'); Exit; End;
    End
    Else O := Declare(OB_PROC, Name, PT, Ln, Cl);
    If Not Existing Then
    Begin
      O^.PLev := DeclLev + 1;
      O^.Exported := Ex;
      O^.OwnUnit := CurUnit;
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
      If IsFwd Then Begin O^.IsFwd := True; Exit; End;
    End;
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

{ ---------------- blocs ---------------- }

Procedure CompilePending; Forward;
Procedure BodyStart(Proc : PObj); Forward;

Procedure Declarations;
Begin
  Repeat
    Case TK Of
      K_CONST : ConstDecls;
      K_TYPE : TypeDecls;
      K_VAR : VarDecls;
      K_PROCEDURE : Begin ResolveFwd(CurScope); ProcDecl; End;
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
      prologue) : EBP < OBRTS.StackLo -> OBRTS.StackOverflow }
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
        ItemInit(DummyX);
        DummyX.HLev := G.Level; DummyX.HOfs := S^.Ofs2;
        PushOpenElemSize(DummyX, S^.Typ^.Base);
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
  If Not IsProc Then NumberAllMethods;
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
      V^.HasTag := P^.HasTag;
      If P^.Typ^.Form = TF_OPEN Then
      Begin
        { adresse, puis HIGH de chaque dimension (le premier en Ofs2) }
        V^.Indir := True;
        V^.Ofs := Cur + Sz - 4;
        V^.Ofs2 := Cur + Sz - 8;
      End
      Else If P^.VarPar And P^.HasTag Then
      Begin
        { adresse, puis descripteur de type }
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
{ Partie 11 - Bibliotheque Oberon integree (texte source Oberon, en    }
{ sections %%MOD Nom) : OBRTS (support d'execution), OBFMT (formats  }
{ des nombres), Out, Err, In, Input, Strings, Math, MathL, Files,     }
{ Args, Bit, Timer, Random, Conv, Heap, DynLink, Coroutines.          }
{ Un module n'est traduit que s'il est importe. Les lignes #IF OS2,   }
{ WIN32, DOS, LINUX choisissent le code de chaque cible.              }
{ ==================================================================== }

Const
  OBLIB_COUNT = 634;
  OBLIB_LINES : Array[1..OBLIB_COUNT] Of String[240] = (
    '%%MOD OBRTS'#10'MODULE OBRTS;'#10#10'IMPORT SYSTEM;'#10#10'TYPE'#10'  CARDINAL = SYSTEM.CARD32; ADDRESS = SYSTEM.ADDRESS; PROC = PROCEDURE;'#10,
    '  SHORTCARD = SYSTEM.CARD16; BITSET = SET;'#10#10'CONST'#10'  EOL* = 1EX;'#10'VAR'#10'  CurPos* : CARDINAL;   (* fichier * 65536 + ligne de l''instruction en cours *)'#10,
    '  FileTab* : ADDRESS;    (* noms des fichiers (point d''entree) *)'#10'  FileCnt* : CARDINAL;'#10'  StackSize* : CARDINAL;'#10,
    '  StackLo* : CARDINAL;   (* limite basse de la pile (controle de debordement) *)'#10'  OsError* : INTEGER;'#10'  ExitCode* : INTEGER;'#10,
    'PROCEDURE Peek*(a : ADDRESS) : INTEGER; INTRINSIC ''PEEK'';'#10'PROCEDURE Poke*(a : ADDRESS; v : INTEGER); INTRINSIC ''POKE'';'#10,
    'PROCEDURE PeekW*(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKW'';'#10'PROCEDURE PokeW*(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEW'';'#10,
    'PROCEDURE PeekB*(a : ADDRESS) : CARDINAL; INTRINSIC ''PEEKB'';'#10'PROCEDURE PokeB*(a : ADDRESS; v : CARDINAL); INTRINSIC ''POKEB'';'#10,
    'PROCEDURE MemMove*(dst, src : ADDRESS; n : CARDINAL); INTRINSIC ''MEMMOVE'';'#10'PROCEDURE MemSet*(dst : ADDRESS; v, n : CARDINAL); INTRINSIC ''MEMSET'';'#10,
    'PROCEDURE HeapAlloc*(n : CARDINAL) : ADDRESS; INTRINSIC ''ALLOC'';'#10'PROCEDURE FSqrt*(x : LONGREAL) : LONGREAL; INTRINSIC ''SQRT'';'#10,
    'PROCEDURE FSin*(x : LONGREAL) : LONGREAL; INTRINSIC ''SIN'';'#10'PROCEDURE FCos*(x : LONGREAL) : LONGREAL; INTRINSIC ''COS'';'#10,
    'PROCEDURE FTan*(x : LONGREAL) : LONGREAL; INTRINSIC ''TAN'';'#10'PROCEDURE FArcTan*(x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN'';'#10,
    'PROCEDURE FArcTan2*(y, x : LONGREAL) : LONGREAL; INTRINSIC ''ATAN2'';'#10'PROCEDURE FExp*(x : LONGREAL) : LONGREAL; INTRINSIC ''EXP'';'#10,
    'PROCEDURE FLn*(x : LONGREAL) : LONGREAL; INTRINSIC ''LOG'';'#10'PROCEDURE FFloor*(x : LONGREAL) : LONGREAL; INTRINSIC ''FLOOR'';'#10,
    'PROCEDURE FCeiling*(x : LONGREAL) : LONGREAL; INTRINSIC ''CEILING'';'#10'PROCEDURE FTrunc*(x : LONGREAL) : LONGREAL; INTRINSIC ''TRUNCATE'';'#10,
    'PROCEDURE FAbs*(x : LONGREAL) : LONGREAL; INTRINSIC ''FABS'';'#10'PROCEDURE FIsNaN*(x : LONGREAL) : BOOLEAN; INTRINSIC ''ISNAN'';'#10#10'CONST'#10'  OUTMAX = 512;'#10,
    '  INMAX = 512;'#10'#IF DOS'#10'  SSSIZE = 32768;'#10'#ELSE'#10'  SSSIZE = 65536;'#10'#END'#10#10'VAR'#10'  OutBuf : ARRAY OUTMAX OF CHAR;'#10'  OutLen : CARDINAL;'#10'  OutFd : INTEGER;'#10,
    '  InBuf : ARRAY INMAX OF CHAR;'#10'  InPos, InLen : CARDINAL;'#10'  InFd : INTEGER;'#10'  Scr : ARRAY 32 OF INTEGER;'#10'  SSPtr, SSEnd : CARDINAL;'#10,
    '  ExitN : CARDINAL;'#10'  ExitProcs : ARRAY 16 OF PROC;'#10'  Finishing : BOOLEAN;'#10'  ArgsDone : BOOLEAN;'#10'  NArgs : CARDINAL;'#10,
    '  ArgPos, ArgLen : ARRAY 64 OF CARDINAL;'#10'  ArgBuf : ARRAY 2048 OF CHAR;'#10'  ArgTop : CARDINAL;'#10'  FreeList : ARRAY 65 OF ADDRESS;'#10'  BigFree : ADDRESS;'#10#10,
    '#IF LINUX'#10'PROCEDURE Syscall(a, b, c, d : INTEGER) : INTEGER; INTRINSIC ''SYSCALL'';'#10'#END'#10,
    'PROCEDURE StartupInfo(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPINFO'';'#10'PROCEDURE StartupAddr(i : CARDINAL) : ADDRESS; INTRINSIC ''STARTUPADDR'';'#10,
    'PROCEDURE SetHeap(p, e : ADDRESS); INTRINSIC ''SETHEAP'';'#10'PROCEDURE CoSwitch(save, target : ADDRESS); INTRINSIC ''COSWITCH'';'#10,
    'PROCEDURE GetEbp() : CARDINAL; INTRINSIC ''GETEBP'';'#10#10'#IF WIN32'#10'VAR HIn, HOut, HErr : INTEGER;'#10,
    'PROCEDURE GetStdHandle(n : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.GetStdHandle'';'#10,
    'PROCEDURE WriteFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pw, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.WriteFile'';'#10,
    'PROCEDURE ReadFile(h : INTEGER; buf : ADDRESS; n : INTEGER; pr, ov : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.ReadFile'';'#10,
    'PROCEDURE CreateFileA(nm : ADDRESS; acc, share : CARDINAL; sec : ADDRESS; disp, flags : CARDINAL; tmpl : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.Create',
    'FileA'';'#10'PROCEDURE CloseHandle(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.CloseHandle'';'#10,
    'PROCEDURE DeleteFileA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.DeleteFileA'';'#10,
    'PROCEDURE MoveFileA(a, b : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.MoveFileA'';'#10,
    'PROCEDURE GetFileAttributesA(nm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetFileAttributesA'';'#10,
    'PROCEDURE SetFilePointer(h, lo : INTEGER; phi : ADDRESS; m : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.SetFilePointer'';'#10,
    'PROCEDURE GetProcessHeap() : INTEGER; EXTERNAL ''KERNEL32.GetProcessHeap'';'#10,
    'PROCEDURE WHeapAlloc(h, f : INTEGER; n : CARDINAL) : ADDRESS; EXTERNAL ''KERNEL32.HeapAlloc'';'#10,
    'PROCEDURE ExitProcess(c : INTEGER); EXTERNAL ''KERNEL32.ExitProcess'';'#10'PROCEDURE GetTickCount() : CARDINAL; EXTERNAL ''KERNEL32.GetTickCount'';'#10,
    'PROCEDURE WSleep(ms : CARDINAL); EXTERNAL ''KERNEL32.Sleep'';'#10'PROCEDURE GetLocalTime(p : ADDRESS); EXTERNAL ''KERNEL32.GetLocalTime'';'#10,
    'PROCEDURE GetCommandLineA() : ADDRESS; EXTERNAL ''KERNEL32.GetCommandLineA'';'#10,
    'PROCEDURE GetEnvironmentVariableA(nm, buf : ADDRESS; n : CARDINAL) : CARDINAL; EXTERNAL ''KERNEL32.GetEnvironmentVariableA'';'#10,
    'PROCEDURE GetConsoleMode(h : INTEGER; pm : ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetConsoleMode'';'#10'#END'#10'#IF OS2'#10,
    'PROCEDURE DosWrite(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosWrite'';'#10,
    'PROCEDURE DosRead(h : INTEGER; buf : ADDRESS; n : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosRead'';'#10,
    'PROCEDURE DosOpen(nm, ph, pact : ADDRESS; size, attr, flags, mode : CARDINAL; ea : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosOpen'';'#10,
    'PROCEDURE DosClose(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosClose'';'#10'PROCEDURE DosDelete(nm : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosDelete'';'#10,
    'PROCEDURE DosMove(a, b : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosMove'';'#10,
    'PROCEDURE DosQueryPathInfo(nm : ADDRESS; level : INTEGER; buf : ADDRESS; cb : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryPathInfo'';'#10,
    'PROCEDURE DosSetFilePtr(h, ofs, m : INTEGER; pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosSetFilePtr'';'#10,
    'PROCEDURE DosAllocMem(pp : ADDRESS; cb, flags : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosAllocMem'';'#10,
    'PROCEDURE DosExit(act, code : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosExit'';'#10,
    'PROCEDURE DosSleep(ms : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosSleep'';'#10,
    'PROCEDURE DosGetDateTime(p : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosGetDateTime'';'#10,
    'PROCEDURE DosQuerySysInfo(a, b : CARDINAL; buf : ADDRESS; cb : CARDINAL) : INTEGER; EXTERNAL ''DOSCALLS.DosQuerySysInfo'';'#10,
    'PROCEDURE DosScanEnv(nm, pv : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosScanEnv'';'#10,
    'PROCEDURE DosQueryHType(h : INTEGER; pt, pa : ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryHType'';'#10'#END'#10'#IF DOS'#10,
    'PROCEDURE Intr(no : INTEGER; regs : ADDRESS); INTRINSIC ''INTR'';'#10'VAR'#10'  Regs : ARRAY 16 OF SHORTCARD;  (* AX BX CX DX SI DI DS ES drapeaux *)'#10,
    '  RDs : CARDINAL;'#10#10'PROCEDURE SetRegs(ax, bx, cx, dx : CARDINAL);'#10'BEGIN'#10'  Regs[0] := ax; Regs[1] := bx; Regs[2] := cx; Regs[3] := dx;'#10,
    '  Regs[4] := 0; Regs[5] := 0; Regs[6] := RDs; Regs[7] := RDs'#10'END SetRegs;'#10#10'PROCEDURE SetPtr(ko, ks : CARDINAL; p : ADDRESS);'#10'BEGIN'#10,
    '  Regs[ko] := SYSTEM.VAL(CARDINAL, p) MOD 65536;'#10'  Regs[ks] := SYSTEM.VAL(CARDINAL, p) DIV 65536'#10'END SetPtr;'#10#10,
    'PROCEDURE DoInt(no : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  Intr(no, SYSTEM.ADR(Regs));'#10'  RETURN ~ ODD(Regs[8])'#10'END DoInt;'#10#10,
    'PROCEDURE Dos(ax, bx, cx : CARDINAL; p : ADDRESS) : BOOLEAN;'#10'VAR ok : BOOLEAN;'#10'BEGIN'#10'  SetRegs(ax, bx, cx, 0);'#10'  SetPtr(3, 6, p);'#10'  ok := DoInt(21H);'#10,
    '  IF ok THEN OsError := 0 ELSE OsError := Regs[0] END;'#10'  RETURN ok'#10'END Dos;'#10'#END'#10#10'PROCEDURE ToZ(s : ARRAY OF CHAR; VAR z : ARRAY OF CHAR);'#10,
    'VAR i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i <= (LEN(s) - 1)) & (i < (LEN(z) - 1)) & (s[i] # 0X) DO z[i] := s[i]; INC(i) END;'#10'  z[i] := 0X'#10'END ToZ;'#10#10,
    'PROCEDURE ZLen(p : ADDRESS) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  IF p = NIL THEN RETURN 0 END;'#10'  WHILE PeekB(p + n) # 0 DO INC(n) END;'#10,
    '  RETURN n'#10'END ZLen;'#10#10'PROCEDURE StrLen*(a : ADDRESS; high : CARDINAL) : CARDINAL;'#10'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10,
    '  WHILE (n <= high) & (PeekB(a + n) # 0) DO INC(n) END;'#10'  RETURN n'#10'END StrLen;'#10#10'(* ---------------- couche du systeme ---------------- *)'#10#10,
    'PROCEDURE OsWrite*(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(4, fd, SYSTEM.VAL(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosWrite(fd, a, n, SYSTEM.ADR(Scr[0]));'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF WriteFile(r, a, n, SYSTEM.ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10,
    '  IF ~ Dos(4000H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsWrite;'#10#10,
    'PROCEDURE OsRead*(fd : INTEGER; a : ADDRESS; n : INTEGER) : INTEGER;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(3, fd, SYSTEM.VAL(INTEGER, a), n)'#10'#ELSIF OS2'#10'  Scr[0] := 0;'#10'  OsError := DosRead(fd, a, n, SYSTEM.ADR(Scr[0]));'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSIF WIN32'#10'  r := fd;'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSIF fd = 2 THEN r := HErr END;'#10'  Scr[0] := 0;'#10,
    '  IF ReadFile(r, a, n, SYSTEM.ADR(Scr[0]), NIL) = 0 THEN OsError := 5; RETURN -1 END;'#10'  RETURN Scr[0]'#10'#ELSE'#10,
    '  IF ~ Dos(3F00H, fd, n, a) THEN RETURN -1 END;'#10'  RETURN Regs[0]'#10'#END'#10'END OsRead;'#10#10'PROCEDURE OsSeek*(fd, ofs, origin : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '#IF LINUX'#10'  RETURN Syscall(19, fd, ofs, origin)'#10'#ELSIF OS2'#10'  Scr[2] := 0;'#10,
    '  IF DosSetFilePtr(fd, ofs, origin, SYSTEM.ADR(Scr[2])) # 0 THEN RETURN -1 END;'#10'  RETURN Scr[2]'#10'#ELSIF WIN32'#10,
    '  RETURN SetFilePointer(fd, ofs, NIL, origin)'#10'#ELSE'#10,
    '  SetRegs(4200H + SYSTEM.VAL(CARDINAL, origin), fd, SYSTEM.VAL(CARDINAL, ofs) DIV 65536, SYSTEM.VAL(CARDINAL, ofs) MOD 65536);'#10,
    '  IF ~ DoInt(21H) THEN RETURN -1 END;'#10'  RETURN SYSTEM.VAL(INTEGER, Regs[3]) * 65536 + SYSTEM.VAL(INTEGER, Regs[0])'#10'#END'#10'END OsSeek;'#10#10,
    'PROCEDURE OsOpen*(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10'VAR z : ARRAY 260 OF CHAR; h, r : INTEGER; fl, acc : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10,
    '  ToZ(name, z);'#10'#IF LINUX'#10'  IF mode = 0 THEN fl := 0 ELSIF mode = 1 THEN fl := 241H ELSIF mode = 2 THEN fl := 441H ELSE fl := 42H END;'#10,
    '  h := Syscall(5, SYSTEM.VAL(INTEGER, SYSTEM.ADR(z)), fl, 420);'#10'  IF h < 0 THEN OsError := -h; RETURN -1 END;'#10'  RETURN h'#10'#ELSIF OS2'#10,
    '  IF mode = 0 THEN fl := 1; acc := 40H'#10'  ELSIF mode = 1 THEN fl := 12H; acc := 41H'#10'  ELSIF mode = 2 THEN fl := 11H; acc := 41H'#10,
    '  ELSE fl := 11H; acc := 42H'#10'  END;'#10'  Scr[1] := 0;'#10'  OsError := DosOpen(SYSTEM.ADR(z), SYSTEM.ADR(Scr[1]), SYSTEM.ADR(Scr[2]), 0, 0, fl, acc, NIL);'#10,
    '  IF OsError # 0 THEN RETURN -1 END;'#10'  h := Scr[1];'#10'  IF mode = 2 THEN r := DosSetFilePtr(h, 0, 2, SYSTEM.ADR(Scr[2])) END;'#10'  RETURN h'#10'#ELSIF WIN32'#10,
    '  IF mode = 0 THEN acc := 80000000H; fl := 3'#10'  ELSIF mode = 1 THEN acc := 40000000H; fl := 2'#10'  ELSIF mode = 2 THEN acc := 40000000H; fl := 4'#10,
    '  ELSE acc := 0C0000000H; fl := 4'#10'  END;'#10'  h := CreateFileA(SYSTEM.ADR(z), acc, 3, NIL, fl, 80H, NIL);'#10'  IF h = -1 THEN OsError := 2; RETURN -1 END;'#10,
    '  IF mode = 2 THEN r := SetFilePointer(h, 0, NIL, 2) END;'#10'  RETURN h'#10'#ELSE'#10'  IF mode = 0 THEN ok := Dos(3D00H, 0, 0, SYSTEM.ADR(z))'#10,
    '  ELSIF mode = 1 THEN ok := Dos(3C00H, 0, 0, SYSTEM.ADR(z))'#10'  ELSE'#10,
    '    IF mode = 2 THEN ok := Dos(3D01H, 0, 0, SYSTEM.ADR(z)) ELSE ok := Dos(3D02H, 0, 0, SYSTEM.ADR(z)) END;'#10,
    '    IF ~ ok THEN ok := Dos(3C00H, 0, 0, SYSTEM.ADR(z)) END'#10'  END;'#10'  IF ~ ok THEN RETURN -1 END;'#10'  h := Regs[0];'#10,
    '  IF mode = 2 THEN r := OsSeek(h, 0, 2) END;'#10'  RETURN h'#10'#END'#10'END OsOpen;'#10#10'PROCEDURE OsClose*(fd : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10'BEGIN'#10,
    '#IF LINUX'#10'  r := Syscall(6, fd, 0, 0)'#10'#ELSIF OS2'#10'  r := DosClose(fd)'#10'#ELSIF WIN32'#10'  r := CloseHandle(fd)'#10'#ELSE'#10'  ok := Dos(3E00H, fd, 0, NIL)'#10'#END'#10,
    'END OsClose;'#10#10'PROCEDURE OsDelete*(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY 260 OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10,
    '  RETURN Syscall(10, SYSTEM.VAL(INTEGER, SYSTEM.ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosDelete(SYSTEM.ADR(z)) = 0'#10'#ELSIF WIN32'#10,
    '  RETURN DeleteFileA(SYSTEM.ADR(z)) # 0'#10'#ELSE'#10'  RETURN Dos(4100H, 0, 0, SYSTEM.ADR(z))'#10'#END'#10'END OsDelete;'#10#10,
    'PROCEDURE OsRename*(old, new : ARRAY OF CHAR) : BOOLEAN;'#10'VAR za, zb : ARRAY 260 OF CHAR;'#10'BEGIN'#10'  ToZ(old, za);'#10'  ToZ(new, zb);'#10'#IF LINUX'#10,
    '  RETURN Syscall(38, SYSTEM.VAL(INTEGER, SYSTEM.ADR(za)), SYSTEM.VAL(INTEGER, SYSTEM.ADR(zb)), 0) = 0'#10'#ELSIF OS2'#10,
    '  RETURN DosMove(SYSTEM.ADR(za), SYSTEM.ADR(zb)) = 0'#10'#ELSIF WIN32'#10'  RETURN MoveFileA(SYSTEM.ADR(za), SYSTEM.ADR(zb)) # 0'#10'#ELSE'#10,
    '  SetRegs(5600H, 0, 0, 0);'#10'  SetPtr(3, 6, SYSTEM.ADR(za));'#10'  SetPtr(5, 7, SYSTEM.ADR(zb));'#10'  RETURN DoInt(21H)'#10'#END'#10'END OsRename;'#10#10,
    'PROCEDURE OsExists*(name : ARRAY OF CHAR) : BOOLEAN;'#10'VAR z : ARRAY 260 OF CHAR;'#10'BEGIN'#10'  ToZ(name, z);'#10'#IF LINUX'#10,
    '  RETURN Syscall(33, SYSTEM.VAL(INTEGER, SYSTEM.ADR(z)), 0, 0) = 0'#10'#ELSIF OS2'#10'  RETURN DosQueryPathInfo(SYSTEM.ADR(z), 1, SYSTEM.ADR(Scr[8]), 24) = 0'#10,
    '#ELSIF WIN32'#10'  RETURN GetFileAttributesA(SYSTEM.ADR(z)) # -1'#10'#ELSE'#10'  RETURN Dos(4300H, 0, 0, SYSTEM.ADR(z))'#10'#END'#10'END OsExists;'#10#10,
    'PROCEDURE OsAlloc*(n : CARDINAL) : ADDRESS;'#10'VAR p, q : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10'  p := Syscall(45, 0, 0, 0);'#10,
    '  q := Syscall(45, p + SYSTEM.VAL(INTEGER, n), 0, 0);'#10'  IF q < p + SYSTEM.VAL(INTEGER, n) THEN RETURN NIL END;'#10'  RETURN SYSTEM.VAL(ADDRESS, p)'#10,
    '#ELSIF OS2'#10'  Scr[3] := 0;'#10'  IF DosAllocMem(SYSTEM.ADR(Scr[3]), n, 13H) # 0 THEN RETURN NIL END;'#10'  RETURN SYSTEM.VAL(ADDRESS, Scr[3])'#10'#ELSIF WIN32'#10,
    '  RETURN WHeapAlloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  RETURN NIL'#10'#END'#10'END OsAlloc;'#10#10'PROCEDURE OsExit*(code : INTEGER);'#10'VAR r : INTEGER; ok : BOOLEAN;'#10,
    'BEGIN'#10'#IF LINUX'#10'  r := Syscall(1, code, 0, 0)'#10'#ELSIF OS2'#10'  r := DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10,
    '  SetRegs(4C00H + SYSTEM.VAL(CARDINAL, code) MOD 256, 0, 0, 0);'#10'  ok := DoInt(21H)'#10'#END'#10'END OsExit;'#10#10'PROCEDURE OsSleep*(ms : CARDINAL);'#10,
    'VAR r : INTEGER; t0 : CARDINAL;'#10'BEGIN'#10'  IF ms = 0 THEN RETURN END;'#10'#IF LINUX'#10'  Scr[4] := ms DIV 1000;'#10'  Scr[5] := (ms MOD 1000) * 1000000;'#10,
    '  r := Syscall(162, SYSTEM.VAL(INTEGER, SYSTEM.ADR(Scr[4])), 0, 0)'#10'#ELSIF OS2'#10'  r := DosSleep(ms)'#10'#ELSIF WIN32'#10'  WSleep(ms)'#10'#ELSE'#10'  t0 := OsTicks();'#10,
    '  WHILE OsTicks() - t0 < ms DO END'#10'#END'#10'END OsSleep;'#10#10'PROCEDURE OsTicks*() : CARDINAL;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  r := Syscall(78, SYSTEM.VAL(INTEGER, SYSTEM.ADR(Scr[0])), 0, 0);'#10,
    '  RETURN SYSTEM.VAL(CARDINAL, Scr[0]) * 1000 + SYSTEM.VAL(CARDINAL, Scr[1]) DIV 1000'#10'#ELSIF OS2'#10'  Scr[9] := 0;'#10,
    '  r := DosQuerySysInfo(14, 14, SYSTEM.ADR(Scr[9]), 4);'#10'  RETURN Scr[9]'#10'#ELSIF WIN32'#10'  RETURN GetTickCount()'#10'#ELSE'#10,
    '  RETURN SYSTEM.VAL(CARDINAL, Peek(SYSTEM.VAL(ADDRESS, 0040006CH))) * 55'#10'#END'#10'END OsTicks;'#10#10,
    'PROCEDURE OsDateTime*(VAR y, mo, d, h, mi, s, ms : CARDINAL);'#10'VAR r, z, era, doe, yoe, doy, mp : INTEGER; t : CARDINAL;'#10'BEGIN'#10,
    '  y := 1970; mo := 1; d := 1; h := 0; mi := 0; s := 0; ms := 0;'#10'#IF LINUX'#10'  r := Syscall(78, SYSTEM.VAL(INTEGER, SYSTEM.ADR(Scr[0])), 0, 0);'#10,
    '  t := Scr[0];'#10'  ms := SYSTEM.VAL(CARDINAL, Scr[1]) DIV 1000;'#10'  s := t MOD 60; t := t DIV 60;'#10'  mi := t MOD 60; t := t DIV 60;'#10,
    '  h := t MOD 24; t := t DIV 24;'#10'  z := SYSTEM.VAL(INTEGER, t) + 719468;'#10'  era := z DIV 146097;'#10'  doe := z - era * 146097;'#10,
    '  yoe := (doe - doe DIV 1460 + doe DIV 36524 - doe DIV 146096) DIV 365;'#10'  doy := doe - (365 * yoe + yoe DIV 4 - yoe DIV 100);'#10,
    '  mp := (5 * doy + 2) DIV 153;'#10'  d := doy - (153 * mp + 2) DIV 5 + 1;'#10'  IF mp < 10 THEN mo := mp + 3 ELSE mo := mp - 9 END;'#10'  y := yoe + era * 400;'#10,
    '  IF mo <= 2 THEN INC(y) END'#10'#ELSIF OS2'#10'  r := DosGetDateTime(SYSTEM.ADR(Scr[6]));'#10,
    '  h := PeekB(SYSTEM.ADR(Scr[6])); mi := PeekB(SYSTEM.ADR(Scr[6]) + 1);'#10,
    '  s := PeekB(SYSTEM.ADR(Scr[6]) + 2); ms := PeekB(SYSTEM.ADR(Scr[6]) + 3) * 10;'#10,
    '  d := PeekB(SYSTEM.ADR(Scr[6]) + 4); mo := PeekB(SYSTEM.ADR(Scr[6]) + 5);'#10'  y := PeekW(SYSTEM.ADR(Scr[6]) + 6)'#10'#ELSIF WIN32'#10,
    '  GetLocalTime(SYSTEM.ADR(Scr[6]));'#10'  y := PeekW(SYSTEM.ADR(Scr[6])); mo := PeekW(SYSTEM.ADR(Scr[6]) + 2);'#10,
    '  d := PeekW(SYSTEM.ADR(Scr[6]) + 6); h := PeekW(SYSTEM.ADR(Scr[6]) + 8);'#10,
    '  mi := PeekW(SYSTEM.ADR(Scr[6]) + 10); s := PeekW(SYSTEM.ADR(Scr[6]) + 12);'#10'  ms := PeekW(SYSTEM.ADR(Scr[6]) + 14)'#10'#ELSE'#10'  SetRegs(2A00H, 0, 0, 0);'#10,
    '  IF DoInt(21H) THEN'#10'    y := Regs[2]; mo := Regs[3] DIV 256; d := Regs[3] MOD 256'#10'  END;'#10'  SetRegs(2C00H, 0, 0, 0);'#10'  IF DoInt(21H) THEN'#10,
    '    h := Regs[2] DIV 256; mi := Regs[2] MOD 256;'#10'    s := Regs[3] DIV 256; ms := (Regs[3] MOD 256) * 10'#10'  END'#10'#END'#10'END OsDateTime;'#10#10,
    'PROCEDURE OsIsConsole*(fd : INTEGER) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'#IF LINUX'#10,
    '  RETURN Syscall(54, fd, 5401H, SYSTEM.VAL(INTEGER, SYSTEM.ADR(Scr[16]))) = 0'#10'#ELSIF OS2'#10'  Scr[6] := 0;'#10,
    '  r := DosQueryHType(fd, SYSTEM.ADR(Scr[6]), SYSTEM.ADR(Scr[7]));'#10'  RETURN Scr[6] MOD 256 = 1'#10'#ELSIF WIN32'#10,
    '  IF fd = 0 THEN r := HIn ELSIF fd = 1 THEN r := HOut ELSE r := HErr END;'#10'  RETURN GetConsoleMode(r, SYSTEM.ADR(Scr[6])) # 0'#10'#ELSE'#10,
    '  IF ~ Dos(4400H, fd, 0, NIL) THEN RETURN FALSE END;'#10'  RETURN Regs[3] MOD 256 >= 128'#10'#END'#10'END OsIsConsole;'#10#10,
    '(* ---------------- arguments, environnement ---------------- *)'#10#10'PROCEDURE ArgAdd(p : ADDRESS; n : CARDINAL);'#10'VAR i : CARDINAL;'#10'BEGIN'#10,
    '  IF NArgs > 63 THEN RETURN END;'#10'  ArgPos[NArgs] := ArgTop;'#10'  i := 0;'#10'  WHILE (i < n) & (ArgTop < 2047) DO'#10,
    '    ArgBuf[ArgTop] := CHR(PeekB(p + i)); INC(ArgTop); INC(i)'#10'  END;'#10'  ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10'  INC(NArgs)'#10'END ArgAdd;'#10#10,
    'PROCEDURE SplitArgs(p : ADDRESS; n : CARDINAL);'#10'VAR i, c : CARDINAL; quote : BOOLEAN;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10,
    '    (* blancs et caracteres de controle (CR de la queue de commande DOS) *)'#10'    WHILE (i < n) & (PeekB(p + i) <= 32) DO INC(i) END;'#10,
    '    IF (i >= n) OR (NArgs > 63) THEN EXIT END;'#10'    ArgPos[NArgs] := ArgTop;'#10'    quote := FALSE;'#10'    LOOP'#10'      IF i >= n THEN EXIT END;'#10,
    '      c := PeekB(p + i);'#10'      IF (c < 32) OR ((c = 32) OR (c = 9)) & ~ quote THEN EXIT END;'#10'      IF c = 34 THEN quote := ~ quote'#10,
    '      ELSIF ArgTop < 2047 THEN ArgBuf[ArgTop] := CHR(c); INC(ArgTop)'#10'      END;'#10'      INC(i)'#10'    END;'#10'    ArgLen[NArgs] := ArgTop - ArgPos[NArgs];'#10,
    '    INC(NArgs)'#10'  END'#10'END SplitArgs;'#10#10'PROCEDURE LoadArgs;'#10'VAR p, q : ADDRESS; n, i : CARDINAL;'#10'BEGIN'#10'  IF ArgsDone THEN RETURN END;'#10,
    '  ArgsDone := TRUE;'#10'  NArgs := 0; ArgTop := 0;'#10'#IF LINUX'#10'  p := StartupInfo(0);'#10'  n := Peek(p);'#10'  i := 0;'#10'  WHILE i < n DO'#10,
    '    q := SYSTEM.VAL(ADDRESS, Peek(p + 4 + 4 * i));'#10'    ArgAdd(q, ZLen(q));'#10'    INC(i)'#10'  END'#10'#ELSIF OS2'#10'  p := StartupInfo(0);'#10'  IF p # NIL THEN'#10,
    '    n := ZLen(p);'#10'    ArgAdd(p, n);'#10'    q := p + n + 1;'#10'    SplitArgs(q, ZLen(q))'#10'  END'#10'#ELSIF WIN32'#10'  p := GetCommandLineA();'#10,
    '  SplitArgs(p, ZLen(p))'#10'#ELSE'#10'  p := StartupInfo(0);   (* PSP:0000 (pointeur long) *)'#10,
    '  (* nom du programme : apres l''environnement (deux 0, puis un mot) *)'#10'  q := SYSTEM.VAL(ADDRESS, PeekW(p + 2CH) * 65536);'#10'  IF q # NIL THEN'#10,
    '    i := 0;'#10'    WHILE (i < 32000) & ~ ((PeekB(q + i) = 0) & (PeekB(q + i + 1) = 0)) DO INC(i) END;'#10'    q := q + i + 4;'#10'    ArgAdd(q, ZLen(q))'#10'  ELSE'#10,
    '    ArgAdd(p, 0)'#10'  END;'#10'  n := PeekB(p + 80H);'#10'  SplitArgs(p + 81H, n)'#10'#END'#10'END LoadArgs;'#10#10'PROCEDURE ArgCount*() : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10,
    '  IF NArgs = 0 THEN RETURN 0 END;'#10'  RETURN NArgs - 1'#10'END ArgCount;'#10#10'PROCEDURE GetArg*(n : CARDINAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR i : CARDINAL;'#10'BEGIN'#10'  LoadArgs;'#10'  IF n >= NArgs THEN s[0] := 0X; RETURN FALSE END;'#10'  i := 0;'#10,
    '  WHILE (i < ArgLen[n]) & (i <= (LEN(s) - 1)) DO s[i] := ArgBuf[ArgPos[n] + i]; INC(i) END;'#10'  IF i <= (LEN(s) - 1) THEN s[i] := 0X END;'#10'  RETURN TRUE'#10,
    'END GetArg;'#10#10'PROCEDURE CapC(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') & (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  RETURN c'#10'END CapC;'#10#10,
    'PROCEDURE GetEnv*(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10,
    'VAR z : ARRAY 260 OF CHAR; p, e : ADDRESS; i, k, n : CARDINAL; ok : BOOLEAN;'#10'BEGIN'#10'  ToZ(name, z);'#10'  n := ZLen(SYSTEM.ADR(z));'#10'  v[0] := 0X;'#10,
    '  p := NIL;'#10'#IF OS2'#10'  Scr[7] := 0;'#10'  IF DosScanEnv(SYSTEM.ADR(z), SYSTEM.ADR(Scr[7])) # 0 THEN RETURN FALSE END;'#10'  p := SYSTEM.VAL(ADDRESS, Scr[7]);'#10,
    '#ELSIF WIN32'#10'  k := GetEnvironmentVariableA(SYSTEM.ADR(z), SYSTEM.ADR(v), (LEN(v) - 1) + 1);'#10'  RETURN (k > 0) & (k <= (LEN(v) - 1));'#10'#ELSE'#10'#IF LINUX'#10,
    '  e := StartupInfo(0);'#10'  e := e + 8 + 4 * SYSTEM.VAL(CARDINAL, Peek(e));'#10'  k := 0;'#10'  WHILE (p = NIL) & (Peek(e + 4 * k) # 0) DO'#10,
    '    p := SYSTEM.VAL(ADDRESS, Peek(e + 4 * k));'#10'#ELSE'#10'  e := SYSTEM.VAL(ADDRESS, PeekW(StartupInfo(0) + 2CH) * 65536);'#10'  k := 0;'#10,
    '  WHILE (p = NIL) & (e # NIL) & (PeekB(e + k) # 0) DO'#10'    p := e + k;'#10'#END'#10'    ok := TRUE;'#10'    i := 0;'#10'    WHILE ok & (i < n) DO'#10,
    '      IF CapC(CHR(PeekB(p + i))) # CapC(z[i]) THEN ok := FALSE END;'#10'      INC(i)'#10'    END;'#10'    IF ok & (PeekB(p + n) = 61) THEN p := p + n + 1'#10,
    '    ELSE'#10'#IF LINUX'#10'      INC(k);'#10'#ELSE'#10'      k := k + ZLen(p) + 1;'#10'#END'#10'      p := NIL'#10'    END'#10'  END;'#10'#END'#10'  IF p = NIL THEN RETURN FALSE END;'#10,
    '  i := 0;'#10'  WHILE (i <= (LEN(v) - 1)) & (PeekB(p + i) # 0) DO v[i] := CHR(PeekB(p + i)); INC(i) END;'#10'  IF i <= (LEN(v) - 1) THEN v[i] := 0X END;'#10,
    '  RETURN TRUE'#10'END GetEnv;'#10#10'(* ---------------- sortie et entree standard ---------------- *)'#10#10'PROCEDURE OutFlush*;'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  IF OutLen > 0 THEN'#10'    r := OsWrite(OutFd, SYSTEM.ADR(OutBuf), OutLen);'#10'    OutLen := 0'#10'  END'#10'END OutFlush;'#10#10'PROCEDURE OutChar*(c : CHAR);'#10'BEGIN'#10,
    '  IF OutLen >= OUTMAX THEN OutFlush END;'#10'  OutBuf[OutLen] := c;'#10'  INC(OutLen)'#10'END OutChar;'#10#10'PROCEDURE OutStr*(s : ARRAY OF CHAR);'#10'VAR i : CARDINAL;'#10,
    'BEGIN'#10'  i := 0;'#10'  WHILE (i <= (LEN(s) - 1)) & (s[i] # 0X) DO OutChar(s[i]); INC(i) END'#10'END OutStr;'#10#10'PROCEDURE OutLn*;'#10'BEGIN'#10'#IF NOT LINUX'#10,
    '  OutChar(0DX);'#10'#END'#10'  OutChar(0AX);'#10'  IF OsIsConsole(OutFd) THEN OutFlush END'#10'END OutLn;'#10#10'PROCEDURE OutCard*(n : CARDINAL);'#10,
    'VAR b : ARRAY 12 OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  REPEAT b[i] := CHR(ORD(''0'') + n MOD 10); n := n DIV 10; INC(i) UNTIL n = 0;'#10,
    '  WHILE i > 0 DO DEC(i); OutChar(b[i]) END'#10'END OutCard;'#10#10'PROCEDURE OutInt*(n : INTEGER);'#10'BEGIN'#10'  IF n < 0 THEN'#10'    OutChar(''-'');'#10,
    '    OutCard(SYSTEM.VAL(CARDINAL, -(n + 1)) + 1)'#10'  ELSE OutCard(n)'#10'  END'#10'END OutInt;'#10#10'PROCEDURE SetOutput*(fd : INTEGER);'#10'BEGIN'#10'  OutFlush;'#10,
    '  OutFd := fd'#10'END SetOutput;'#10#10'PROCEDURE SetInput*(fd : INTEGER);'#10'BEGIN'#10'  InFd := fd;'#10'  InPos := 0; InLen := 0'#10'END SetInput;'#10#10,
    'PROCEDURE InChar*(VAR c : CHAR) : BOOLEAN;'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF InPos >= InLen THEN'#10'    IF InFd = 0 THEN OutFlush END;'#10,
    '    r := OsRead(InFd, SYSTEM.ADR(InBuf), INMAX);'#10'    IF r <= 0 THEN InLen := 0; InPos := 0; c := 0X; RETURN FALSE END;'#10'    InLen := r; InPos := 0'#10,
    '  END;'#10'  c := InBuf[InPos];'#10'  INC(InPos);'#10'  RETURN TRUE'#10'END InChar;'#10#10'(* ---------------- fin du programme, erreurs ---------------- *)'#10#10,
    'PROCEDURE AtExit*(p : PROC);'#10'BEGIN'#10'  IF ExitN <= 15 THEN ExitProcs[ExitN] := p; INC(ExitN) END'#10'END AtExit;'#10#10'PROCEDURE RunExit;'#10'VAR p : PROC;'#10'BEGIN'#10,
    '  IF Finishing THEN RETURN END;'#10'  Finishing := TRUE;'#10'  WHILE ExitN > 0 DO'#10'    DEC(ExitN);'#10'    p := ExitProcs[ExitN];'#10'    p'#10'  END;'#10'  OutFlush'#10,
    'END RunExit;'#10#10'PROCEDURE Halt*(code : INTEGER);'#10'BEGIN'#10'  RunExit;'#10'  OsExit(code)'#10'END Halt;'#10#10'PROCEDURE Finish;'#10'BEGIN'#10'  RunExit;'#10'  OsExit(ExitCode)'#10,
    'END Finish;'#10#10'PROCEDURE Error*(msg : ARRAY OF CHAR);'#10'VAR f, l : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  OutFlush;'#10'  OutFd := 2;'#10'  OutLn;'#10,
    '  OutStr("Erreur d''ex'#130'cution : ");'#10'  OutStr(msg);'#10'  f := CurPos DIV 65536;'#10'  l := CurPos MOD 65536;'#10,
    '  IF (l > 0) & (FileTab # NIL) & (f < FileCnt) THEN'#10'    OutStr('' ('');'#10'    p := SYSTEM.VAL(ADDRESS, Peek(FileTab + 4 * f));'#10,
    '    WHILE PeekB(p) # 0 DO OutChar(CHR(PeekB(p))); p := p + 1 END;'#10'    OutStr('', ligne '');'#10'    OutCard(l);'#10'    OutChar('')'')'#10'  END;'#10'  OutLn;'#10,
    '  OutFlush;'#10'  OutFd := 1;'#10'  RunExit;'#10'  OsExit(1)'#10'END Error;'#10#10'PROCEDURE IndexError;'#10'BEGIN'#10'  Error(''indice hors des bornes du tableau'')'#10'END IndexError;'#10,
    #10'PROCEDURE RangeError;'#10'BEGIN'#10'  Error("valeur hors de l''intervalle")'#10'END RangeError;'#10#10'PROCEDURE CaseError;'#10'BEGIN'#10,
    '  Error(''aucune branche du CASE pour cette valeur'')'#10'END CaseError;'#10#10'PROCEDURE NoReturn;'#10'BEGIN'#10'  Error(''fin de fonction sans RETURN'')'#10'END NoReturn;'#10#10#10#10,
    'PROCEDURE ThrowOverflow;'#10'BEGIN'#10'  Error(''d'#130'bordement arithm'#130'tique'')'#10'END ThrowOverflow;'#10#10'PROCEDURE ThrowNull;'#10'BEGIN'#10'  Error(''pointeur NIL d'#130'r'#130'f'#130'renc'#130''')'#10,
    'END ThrowNull;'#10#10'PROCEDURE ThrowDivZero;'#10'BEGIN'#10'  Error(''division par z'#130'ro'')'#10'END ThrowDivZero;'#10#10'PROCEDURE ThrowCast;'#10'BEGIN'#10,
    '  Error(''conversion impossible'')'#10'END ThrowCast;'#10#10'PROCEDURE ThrowTooBig;'#10'BEGIN'#10'  Error(''bloc trop grand pour le tas'')'#10'END ThrowTooBig;'#10#10,
    'PROCEDURE StackOverflow;'#10'BEGIN'#10'  StackLo := 0;'#10'  Error(''d'#130'bordement de la pile'')'#10'END StackOverflow;'#10#10'PROCEDURE Unhandled(e : INTEGER);'#10'BEGIN'#10,
    '  Error(''exception'')'#10'END Unhandled;'#10#10'PROCEDURE MoreHeap(size : CARDINAL);'#10'VAR n : CARDINAL; p : ADDRESS;'#10'BEGIN'#10'  n := size + 64;'#10,
    '  IF n < 1048576 THEN n := 1048576 END;'#10'  p := OsAlloc(n);'#10'  IF p = NIL THEN Error(''m'#130'moire insuffisante'') END;'#10'  MemSet(p, 0, n);'#10,
    '  SetHeap(p, p + (n - 16))'#10'END MoreHeap;'#10#10'PROCEDURE MulOvf4(a, b : INTEGER) : INTEGER;'#10'VAR r : INTEGER; neg : BOOLEAN; ua, ub : CARDINAL;'#10'BEGIN'#10,
    '  neg := (a < 0) # (b < 0);'#10'  IF a < 0 THEN ua := SYSTEM.VAL(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10,
    '  IF b < 0 THEN ub := SYSTEM.VAL(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10'  IF (ua # 0) & (ub > 0FFFFFFFFH DIV ua) THEN ThrowOverflow END;'#10,
    '  ua := ua * ub;'#10'  IF neg THEN'#10'    IF ua > 80000000H THEN ThrowOverflow END;'#10'    RETURN -SYSTEM.VAL(INTEGER, ua - 1) - 1'#10'  END;'#10,
    '  IF ua > 7FFFFFFFH THEN ThrowOverflow END;'#10'  RETURN ua'#10'END MulOvf4;'#10#10'PROCEDURE MulOvfU4(a, b : CARDINAL) : CARDINAL;'#10'BEGIN'#10,
    '  IF (a # 0) & (b > 0FFFFFFFFH DIV a) THEN ThrowOverflow END;'#10'  RETURN a * b'#10'END MulOvfU4;'#10#10,
    '(* ---------------- operations du langage ---------------- *)'#10#10'PROCEDURE DivI(a, b : INTEGER) : INTEGER;'#10,
    '(* division entiere arrondie vers moins l''infini (DIV de Modula-2) *)'#10'VAR ua, ub, q : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10,
    '  IF a < 0 THEN ua := SYSTEM.VAL(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := SYSTEM.VAL(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10,
    '  q := ua DIV ub;'#10'  IF (a < 0) = (b < 0) THEN RETURN q END;'#10'  IF ua MOD ub # 0 THEN INC(q) END;'#10'  RETURN -SYSTEM.VAL(INTEGER, q)'#10'END DivI;'#10#10,
    'PROCEDURE ModI(a, b : INTEGER) : INTEGER;'#10'(* reste du meme signe que le diviseur *)'#10'VAR ua, ub, r : CARDINAL;'#10'BEGIN'#10'  IF b = 0 THEN ThrowDivZero END;'#10,
    '  IF a < 0 THEN ua := SYSTEM.VAL(CARDINAL, -(a + 1)) + 1 ELSE ua := a END;'#10'  IF b < 0 THEN ub := SYSTEM.VAL(CARDINAL, -(b + 1)) + 1 ELSE ub := b END;'#10,
    '  r := ua MOD ub;'#10'  IF r = 0 THEN RETURN 0 END;'#10'  IF (a < 0) = (b < 0) THEN'#10'    IF b < 0 THEN RETURN -SYSTEM.VAL(INTEGER, r) END;'#10'    RETURN r'#10'  END;'#10,
    '  IF b < 0 THEN RETURN SYSTEM.VAL(INTEGER, r) - SYSTEM.VAL(INTEGER, ub) END;'#10'  RETURN SYSTEM.VAL(INTEGER, ub - r)'#10'END ModI;'#10#10,
    'PROCEDURE Cap(c : CHAR) : CHAR;'#10'BEGIN'#10'  IF (c >= ''a'') & (c <= ''z'') THEN RETURN CHR(ORD(c) - 32) END;'#10'  CASE ORD(c) OF'#10'    130 : RETURN 90X'#10,
    '  | 138 : RETURN 0D4X'#10'  | 133 : RETURN 0B7X'#10'  | 135 : RETURN 80X'#10'  | 136 : RETURN 0D2X'#10'  | 129 : RETURN 9AX'#10'  ELSE'#10'  END;'#10'  RETURN c'#10'END Cap;'#10#10,
    'PROCEDURE SetRange(lo, hi : INTEGER) : BITSET;'#10'VAR s : BITSET; i : INTEGER;'#10'BEGIN'#10'  s := {};'#10'  IF lo < 0 THEN lo := 0 END;'#10,
    '  IF hi > 31 THEN hi := 31 END;'#10'  i := lo;'#10'  WHILE i <= hi DO INCL(s, i); INC(i) END;'#10'  RETURN s'#10'END SetRange;'#10#10,
    'PROCEDURE SmallIn(e : INTEGER; s : BITSET) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RETURN FALSE END;'#10,
    '  RETURN ODD(SYSTEM.SHR(SYSTEM.VAL(CARDINAL, s), e))'#10'END SmallIn;'#10#10'PROCEDURE SetIncl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 31) THEN RangeError END;'#10'  RETURN SYSTEM.VAL(BITSET, SYSTEM.BITOR(SYSTEM.VAL(CARDINAL, s), SYSTEM.SHL(1, e)))'#10'END SetIncl;'#10#10,
    'PROCEDURE SetExcl(s : BITSET; e : INTEGER) : BITSET;'#10'BEGIN'#10'  IF (e < 0) OR (e > 31) THEN RangeError END;'#10,
    '  RETURN SYSTEM.VAL(BITSET, SYSTEM.BITAND(SYSTEM.VAL(CARDINAL, s), SYSTEM.BITXOR(0FFFFFFFFH, SYSTEM.SHL(1, e))))'#10'END SetExcl;'#10#10,
    'PROCEDURE BigIn(e : INTEGER; s : ADDRESS) : BOOLEAN;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RETURN FALSE END;'#10,
    '  RETURN ODD(PeekB(s + SYSTEM.VAL(CARDINAL, e) DIV 8) DIV SYSTEM.VAL(CARDINAL, SYSTEM.SHL(1, e MOD 8)))'#10'END BigIn;'#10#10,
    'PROCEDURE BigInR(s : ADDRESS; e : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN BigIn(e, s)'#10'END BigInR;'#10#10'PROCEDURE BigIncl(s : ADDRESS; e : INTEGER);'#10,
    'VAR p : ADDRESS;'#10'BEGIN'#10'  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + SYSTEM.VAL(CARDINAL, e) DIV 8;'#10,
    '  PokeB(p, SYSTEM.BITOR(PeekB(p), SYSTEM.SHL(1, e MOD 8)))'#10'END BigIncl;'#10#10'PROCEDURE BigExcl(s : ADDRESS; e : INTEGER);'#10'VAR p : ADDRESS;'#10'BEGIN'#10,
    '  IF (e < 0) OR (e > 255) THEN RangeError END;'#10'  p := s + SYSTEM.VAL(CARDINAL, e) DIV 8;'#10,
    '  PokeB(p, SYSTEM.BITAND(PeekB(p), 255 - SYSTEM.SHL(1, e MOD 8)))'#10'END BigExcl;'#10#10'PROCEDURE BigInclRange(s : ADDRESS; lo, hi : INTEGER);'#10'BEGIN'#10,
    '  IF lo < 0 THEN lo := 0 END;'#10'  IF hi > 255 THEN hi := 255 END;'#10'  WHILE lo <= hi DO BigIncl(s, lo); INC(lo) END'#10'END BigInclRange;'#10#10,
    'PROCEDURE BigSetOp(a, b, d : ADDRESS; op : INTEGER);'#10'VAR i : CARDINAL; x, y, r : CARDINAL;'#10'BEGIN'#10'  FOR i := 0 TO 7 DO'#10,
    '    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    CASE op OF'#10'      1 : r := SYSTEM.BITOR(x, y)'#10'    | 2 : r := SYSTEM.BITAND(x, y)'#10,
    '    | 3 : r := SYSTEM.BITAND(x, SYSTEM.BITXOR(y, 0FFFFFFFFH))'#10'    ELSE r := SYSTEM.BITXOR(x, y)'#10'    END;'#10'    Poke(d + 4 * i, r)'#10'  END'#10'END BigSetOp;'#10#10,
    'PROCEDURE BigSetCmp(a, b : ADDRESS; cc : INTEGER) : BOOLEAN;'#10'VAR i : CARDINAL; x, y : CARDINAL; eq, le, ge : BOOLEAN;'#10'BEGIN'#10,
    '  eq := TRUE; le := TRUE; ge := TRUE;'#10'  FOR i := 0 TO 7 DO'#10'    x := Peek(a + 4 * i); y := Peek(b + 4 * i);'#10'    IF x # y THEN eq := FALSE END;'#10,
    '    IF SYSTEM.BITAND(x, SYSTEM.BITXOR(y, 0FFFFFFFFH)) # 0 THEN le := FALSE END;'#10,
    '    IF SYSTEM.BITAND(y, SYSTEM.BITXOR(x, 0FFFFFFFFH)) # 0 THEN ge := FALSE END'#10'  END;'#10'  CASE cc OF'#10'    1 : RETURN eq'#10'  | 2 : RETURN ~ eq'#10,
    '  | 4 : RETURN le'#10'  | 6 : RETURN ge'#10'  ELSE RETURN FALSE'#10'  END'#10'END BigSetCmp;'#10#10'PROCEDURE MaxI(a, b : INTEGER) : INTEGER;'#10,
    'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxI;'#10'PROCEDURE MinI(a, b : INTEGER) : INTEGER;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinI;'#10,
    'PROCEDURE MaxC(a, b : CARDINAL) : CARDINAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxC;'#10'PROCEDURE MinC(a, b : CARDINAL) : CARDINAL;'#10,
    'BEGIN IF a < b THEN RETURN a END; RETURN b END MinC;'#10'PROCEDURE MaxR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a > b THEN RETURN a END; RETURN b END MaxR;'#10,
    'PROCEDURE MinR(a, b : LONGREAL) : LONGREAL;'#10'BEGIN IF a < b THEN RETURN a END; RETURN b END MinR;'#10#10'PROCEDURE RoundR(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10,
    '  IF x >= 0.0 THEN RETURN FFloor(x + 0.5) END;'#10'  RETURN -FFloor(-x + 0.5)'#10'END RoundR;'#10#10'PROCEDURE Shift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10,
    '  IF n >= 32 THEN RETURN 0 ELSIF n <= -32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SYSTEM.SHL(v, n)'#10'  ELSE RETURN SYSTEM.SHR(v, -n)'#10'  END'#10'END Shift;'#10#10,
    'PROCEDURE Rotate(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  n := n MOD 32;'#10'  IF n = 0 THEN RETURN v END;'#10,
    '  RETURN SYSTEM.BITOR(SYSTEM.SHL(v, n), SYSTEM.SHR(v, 32 - n))'#10'END Rotate;'#10#10'(* ---------------- pile secondaire ---------------- *)'#10#10,
    'PROCEDURE SSInit;'#10'VAR a : ADDRESS;'#10'BEGIN'#10'  a := HeapAlloc(SSSIZE);'#10'  SSPtr := SYSTEM.VAL(CARDINAL, a);'#10'  SSEnd := SSPtr + SSSIZE'#10'END SSInit;'#10#10,
    'PROCEDURE SSMark() : CARDINAL;'#10'BEGIN'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  RETURN SSPtr'#10'END SSMark;'#10#10'PROCEDURE SSAlloc(n : CARDINAL) : ADDRESS;'#10,
    'VAR p : CARDINAL;'#10'BEGIN'#10'  n := (n + 3) DIV 4 * 4;'#10'  IF SSPtr = 0 THEN SSInit END;'#10'  IF (n > SSEnd - SSPtr) THEN'#10'    (* trop petit : un bloc du tas *)'#10,
    '    RETURN HeapAlloc(n)'#10'  END;'#10'  p := SSPtr;'#10'  SSPtr := SSPtr + n;'#10'  RETURN SYSTEM.VAL(ADDRESS, p)'#10'END SSAlloc;'#10#10'PROCEDURE SSRelease(m : CARDINAL);'#10,
    'BEGIN'#10'  IF m # 0 THEN SSPtr := m END'#10'END SSRelease;'#10#10'(* ---------------- tas (NEW, DISPOSE, Storage) ---------------- *)'#10#10,
    'PROCEDURE Allocate*(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL; q, prev : ADDRESS;'#10'BEGIN'#10'  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10,
    '  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    IF FreeList[k] # NIL THEN'#10'      p := FreeList[k];'#10'      FreeList[k] := SYSTEM.VAL(ADDRESS, Peek(p));'#10,
    '      MemSet(p, 0, n);'#10'      RETURN'#10'    END'#10'  ELSE'#10'    q := BigFree; prev := NIL;'#10'    WHILE q # NIL DO'#10,
    '      IF SYSTEM.VAL(CARDINAL, Peek(q + 4)) = n THEN'#10'        IF prev = NIL THEN BigFree := SYSTEM.VAL(ADDRESS, Peek(q)) ELSE Poke(prev, Peek(q)) END;'#10,
    '        MemSet(q, 0, n);'#10'        p := q;'#10'        RETURN'#10'      END;'#10'      prev := q;'#10'      q := SYSTEM.VAL(ADDRESS, Peek(q))'#10'    END'#10'  END;'#10,
    '  p := HeapAlloc(n)'#10'END Allocate;'#10#10'PROCEDURE Deallocate*(VAR p : ADDRESS; n : CARDINAL);'#10'VAR k : CARDINAL;'#10'BEGIN'#10'  IF p = NIL THEN RETURN END;'#10,
    '  IF n = 0 THEN n := 1 END;'#10'  n := (n + 7) DIV 8 * 8;'#10'  k := n DIV 8;'#10'  IF k <= 64 THEN'#10'    Poke(p, SYSTEM.VAL(INTEGER, FreeList[k]));'#10,
    '    FreeList[k] := p'#10'  ELSE'#10'    Poke(p, SYSTEM.VAL(INTEGER, BigFree));'#10'    Poke(p + 4, n);'#10'    BigFree := p'#10'  END;'#10'  p := NIL'#10'END Deallocate;'#10#10,
    'PROCEDURE HeapAvailable*(n : CARDINAL) : BOOLEAN;'#10'BEGIN'#10'#IF DOS'#10'  RETURN n < 65000'#10'#ELSE'#10'  RETURN n < 40000000H'#10'#END'#10'END HeapAvailable;'#10#10,
    '(* ---------------- coroutines ---------------- *)'#10#10'PROCEDURE CoStart(p : PROC);'#10'BEGIN'#10'  p;'#10'  Halt(0)'#10'END CoStart;'#10#10,
    'PROCEDURE NewProcess*(p : PROC; ws : ADDRESS; n : CARDINAL; VAR prc : ADDRESS);'#10'VAR top : ADDRESS; lin, seg : CARDINAL;'#10'BEGIN'#10,
    '  IF n < 256 THEN Error(''espace de travail trop petit (NEWPROCESS)'') END;'#10'  StackLo := 0;   (* coroutines : plus de controle de la pile *)'#10'#IF DOS'#10,
    '  lin := (SYSTEM.VAL(CARDINAL, ws) DIV 65536) * 16 + SYSTEM.VAL(CARDINAL, ws) MOD 65536 + n - 32;'#10,
    '  IF lin >= 0FFE0H THEN seg := (lin - 0FFE0H + 15) DIV 16 ELSE seg := 0 END;  (* cadre sous FFFFh *)'#10,
    '  top := SYSTEM.VAL(ADDRESS, seg * 65536 + (lin - seg * 16));'#10'#ELSE'#10'  top := ws + ((n - 32) DIV 4 * 4);'#10'#END'#10'  MemSet(top, 0, 32);'#10,
    '  Poke(top + 20, SYSTEM.VAL(INTEGER, SYSTEM.ADR(CoStart)));'#10'  Poke(top + 24, 0);'#10'  Poke(top + 28, SYSTEM.VAL(INTEGER, p));'#10'  prc := top'#10,
    'END NewProcess;'#10#10'PROCEDURE Transfer*(VAR from, to : ADDRESS);'#10'VAR t : ADDRESS;'#10'BEGIN'#10'  t := to;'#10'  CoSwitch(SYSTEM.ADR(from), t)'#10'END Transfer;'#10#10,
    '(* ---------------- complements Oberon ---------------- *)'#10#10'(* bloc du tas : [etiquette][n octets], mis a zero ; renvoie l''adresse du bloc *)'#10,
    'PROCEDURE NewBlock(n : INTEGER) : ADDRESS;'#10'VAR p : ADDRESS;'#10'BEGIN'#10'  IF n < 0 THEN Error(''NEW : taille n'#130'gative'') END;'#10,
    '  Allocate(p, SYSTEM.VAL(CARDINAL, n) + 4);'#10'  IF p = NIL THEN Error("m'#130'moire insuffisante (NEW)") END;'#10'  RETURN p'#10'END NewBlock;'#10#10,
    '(* comparaison de deux chaines (tableaux de CHAR termines par 0X) *)'#10,
    'PROCEDURE StrCmp(a : ADDRESS; ha : INTEGER; b : ADDRESS; hb : INTEGER) : INTEGER;'#10'VAR i : INTEGER; ca, cb : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  LOOP'#10,
    '    IF i <= ha THEN ca := PeekB(a + i) ELSE ca := 0 END;'#10'    IF i <= hb THEN cb := PeekB(b + i) ELSE cb := 0 END;'#10'    IF ca # cb THEN'#10,
    '      IF ca < cb THEN RETURN -1 END;'#10'      RETURN 1'#10'    END;'#10'    IF ca = 0 THEN RETURN 0 END;'#10'    INC(i)'#10'  END'#10'END StrCmp;'#10#10,
    '(* COPY(src, dst) : copie tronquee, toujours terminee par 0X *)'#10'PROCEDURE StrCopy(s : ADDRESS; hs : INTEGER; d : ADDRESS; hd : INTEGER);'#10,
    'VAR i : INTEGER; c : CARDINAL;'#10'BEGIN'#10'  i := 0;'#10'  WHILE i < hd DO'#10'    IF i <= hs THEN c := PeekB(s + i) ELSE c := 0 END;'#10,
    '    IF c = 0 THEN PokeB(d + i, 0); RETURN END;'#10'    PokeB(d + i, c);'#10'    INC(i)'#10'  END;'#10'  IF hd >= 0 THEN PokeB(d + hd, 0) END'#10'END StrCopy;'#10#10,
    'PROCEDURE GuardError;'#10'BEGIN'#10'  Error(''garde de type : type dynamique incompatible'')'#10'END GuardError;'#10#10'PROCEDURE AssertFail(code : INTEGER);'#10'BEGIN'#10,
    '  OutFlush;'#10'  IF code # 0 THEN'#10'    OutFd := 2; OutLn; OutStr(''ASSERT : code ''); OutInt(code); OutFd := 1;'#10'    ExitCode := code;'#10'  END;'#10,
    '  Error("assertion non v'#130'rifi'#130'e (ASSERT)")'#10'END AssertFail;'#10#10'(* decalage arithmetique : n > 0 a gauche, n < 0 a droite (signe conserve) *)'#10,
    'PROCEDURE AShift(v, n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n >= 32 THEN RETURN 0'#10'  ELSIF n >= 0 THEN RETURN SYSTEM.SHL(v, n)'#10'  ELSIF n <= -31 THEN'#10,
    '    IF v < 0 THEN RETURN -1 END;'#10'    RETURN 0'#10'  ELSIF v >= 0 THEN RETURN SYSTEM.SHR(v, -n)'#10'  ELSE RETURN -1 - SYSTEM.SHR(-1 - v, -n)'#10'  END'#10,
    'END AShift;'#10#10'(* PACK(x, n) : x := x * 2^n *)'#10'PROCEDURE PackReal(a : ADDRESS; size, n : INTEGER);'#10'VAR x : LONGREAL; r : REAL;'#10'BEGIN'#10,
    '  IF size = 4 THEN SYSTEM.GET(a, r); x := r ELSE SYSTEM.GET(a, x) END;'#10'  WHILE n > 0 DO x := x * 2.0; DEC(n) END;'#10,
    '  WHILE n < 0 DO x := x / 2.0; INC(n) END;'#10'  IF size = 4 THEN r := SHORT(x); SYSTEM.PUT(a, r) ELSE SYSTEM.PUT(a, x) END'#10'END PackReal;'#10#10,
    '(* UNPK(x, n) : 1.0 <= x < 2.0 et x(entree) = x * 2^n *)'#10'PROCEDURE UnpkReal(a : ADDRESS; size : INTEGER; pn : ADDRESS);'#10,
    'VAR x : LONGREAL; r : REAL; n : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  IF size = 4 THEN SYSTEM.GET(a, r); x := r ELSE SYSTEM.GET(a, x) END;'#10'  n := 0;'#10,
    '  neg := x < 0.0;'#10'  IF neg THEN x := -x END;'#10'  IF x # 0.0 THEN'#10'    WHILE (x >= 2.0) & (n < 5000) DO x := x / 2.0; INC(n) END;'#10,
    '    WHILE (x < 1.0) & (n > -5000) DO x := x * 2.0; DEC(n) END'#10'  END;'#10'  IF neg THEN x := -x END;'#10,
    '  IF size = 4 THEN r := SHORT(x); SYSTEM.PUT(a, r) ELSE SYSTEM.PUT(a, x) END;'#10'  Poke(pn, n)'#10'END UnpkReal;'#10#10'(* SYSTEM.BIT(a, n) *)'#10,
    'PROCEDURE BitTest(a : ADDRESS; n : INTEGER) : BOOLEAN;'#10'BEGIN'#10'  RETURN SYSTEM.BITAND(PeekB(a + n DIV 8), SYSTEM.SHL(1, n MOD 8)) # 0'#10'END BitTest;'#10#10,
    '(* caractere en attente dans le tampon d''entree (-1 : aucun), sans lire *)'#10'PROCEDURE InPending*() : INTEGER;'#10'BEGIN'#10,
    '  IF InPos >= InLen THEN RETURN -1 END;'#10'  RETURN ORD(InBuf[InPos])'#10'END InPending;'#10#10#10'BEGIN'#10'  OutLen := 0;'#10'  OutFd := 1;'#10'  InFd := 0;'#10'  StackLo := 0;'#10,
    '#IF NOT DOS'#10'  IF StackSize >= 65536 THEN StackLo := GetEbp() - StackSize + 32768 END;'#10'#END'#10'#IF WIN32'#10'  HIn := GetStdHandle(-10);'#10,
    '  HOut := GetStdHandle(-11);'#10'  HErr := GetStdHandle(-12);'#10'#END'#10'#IF DOS'#10'  RDs := SYSTEM.VAL(CARDINAL, StartupAddr(0)) DIV 65536;'#10'#END'#10'END OBRTS.'#10,
    '%%MOD OBFMT'#10'MODULE OBFMT;'#10#10'IMPORT SYSTEM, OBRTS;'#10#10'TYPE'#10'  CARDINAL = SYSTEM.CARD32; ADDRESS = SYSTEM.ADDRESS; PROC = PROCEDURE;'#10,
    '  SHORTCARD = SYSTEM.CARD16; BITSET = SET;'#10#10'VAR'#10'  P : ARRAY 9 OF LONGREAL;   (* 10^(2^i) *)'#10#10'PROCEDURE Len*(s : ARRAY OF CHAR) : CARDINAL;'#10,
    'VAR n : CARDINAL;'#10'BEGIN'#10'  n := 0;'#10'  WHILE (n <= (LEN(s) - 1)) & (s[n] # 0X) DO INC(n) END;'#10'  RETURN n'#10'END Len;'#10#10,
    'PROCEDURE Put(VAR s : ARRAY OF CHAR; VAR k : CARDINAL; c : CHAR);'#10'BEGIN'#10'  IF k <= (LEN(s) - 1) THEN s[k] := c END;'#10'  INC(k)'#10'END Put;'#10#10,
    'PROCEDURE Fin(VAR s : ARRAY OF CHAR; k : CARDINAL);'#10'BEGIN'#10'  IF k <= (LEN(s) - 1) THEN s[k] := 0X END'#10'END Fin;'#10#10,
    'PROCEDURE CardToStr*(n, base : CARDINAL; VAR s : ARRAY OF CHAR);'#10'VAR b : ARRAY 36 OF CHAR; i, k, d : CARDINAL;'#10'BEGIN'#10,
    '  IF (base < 2) OR (base > 16) THEN base := 10 END;'#10'  i := 0;'#10'  REPEAT'#10'    d := n MOD base;'#10,
    '    IF d < 10 THEN b[i] := CHR(ORD(''0'') + d) ELSE b[i] := CHR(ORD(''A'') + d - 10) END;'#10'    n := n DIV base;'#10'    INC(i)'#10'  UNTIL n = 0;'#10'  k := 0;'#10,
    '  WHILE i > 0 DO DEC(i); Put(s, k, b[i]) END;'#10'  Fin(s, k)'#10'END CardToStr;'#10#10'PROCEDURE IntToStr*(n : INTEGER; VAR s : ARRAY OF CHAR);'#10,
    'VAR t : ARRAY 16 OF CHAR; k, i : CARDINAL; u : CARDINAL;'#10'BEGIN'#10'  k := 0;'#10'  IF n < 0 THEN'#10'    Put(s, k, ''-'');'#10,
    '    u := SYSTEM.VAL(CARDINAL, -(n + 1)) + 1'#10'  ELSE u := n'#10'  END;'#10'  CardToStr(u, 10, t);'#10'  i := 0;'#10'  WHILE t[i] # 0X DO Put(s, k, t[i]); INC(i) END;'#10,
    '  Fin(s, k)'#10'END IntToStr;'#10#10'PROCEDURE PutPadded*(s : ARRAY OF CHAR; w : CARDINAL);'#10'VAR n, i : CARDINAL;'#10'BEGIN'#10'  n := Len(s);'#10,
    '  WHILE w > n DO OBRTS.OutChar('' ''); DEC(w) END;'#10'  FOR i := 1 TO n DO OBRTS.OutChar(s[i - 1]) END'#10'END PutPadded;'#10#10,
    'PROCEDURE PadLeft*(VAR s : ARRAY OF CHAR; w : CARDINAL);'#10'VAR n, d, i : CARDINAL;'#10'BEGIN'#10'  n := Len(s);'#10,
    '  IF (w <= n) OR (w > (LEN(s) - 1)) THEN RETURN END;'#10'  d := w - n;'#10'  i := n + 1;'#10'  WHILE i > 0 DO'#10'    DEC(i);'#10,
    '    IF i + d <= (LEN(s) - 1) THEN s[i + d] := s[i] END'#10'  END;'#10'  FOR i := 0 TO d - 1 DO s[i] := '' '' END'#10'END PadLeft;'#10#10,
    'PROCEDURE DigitVal(c : CHAR) : CARDINAL;'#10'BEGIN'#10'  IF (c >= ''0'') & (c <= ''9'') THEN RETURN ORD(c) - ORD(''0'')'#10,
    '  ELSIF (c >= ''A'') & (c <= ''F'') THEN RETURN ORD(c) - ORD(''A'') + 10'#10'  ELSIF (c >= ''a'') & (c <= ''f'') THEN RETURN ORD(c) - ORD(''a'') + 10'#10'  END;'#10,
    '  RETURN 99'#10'END DigitVal;'#10#10'PROCEDURE StrToCard*(s : ARRAY OF CHAR; base : CARDINAL; VAR n : CARDINAL) : BOOLEAN;'#10'VAR i, d, k : CARDINAL;'#10'BEGIN'#10,
    '  n := 0; i := 0; k := 0;'#10'  WHILE (i <= (LEN(s) - 1)) & (s[i] = '' '') DO INC(i) END;'#10'  IF (i <= (LEN(s) - 1)) & (s[i] = ''+'') THEN INC(i) END;'#10,
    '  WHILE (i <= (LEN(s) - 1)) & (s[i] # 0X) DO'#10'    d := DigitVal(s[i]);'#10'    IF d >= base THEN'#10'      IF s[i] = '' '' THEN RETURN k > 0 END;'#10,
    '      RETURN FALSE'#10'    END;'#10'    IF n > (0FFFFFFFFH - d) DIV base THEN RETURN FALSE END;'#10'    n := n * base + d;'#10'    INC(k); INC(i)'#10'  END;'#10,
    '  RETURN k > 0'#10'END StrToCard;'#10#10'PROCEDURE StrToInt*(s : ARRAY OF CHAR; VAR n : INTEGER) : BOOLEAN;'#10,
    'VAR i, d, k : CARDINAL; neg : BOOLEAN; u : CARDINAL;'#10'BEGIN'#10'  n := 0; i := 0; k := 0; u := 0;'#10,
    '  WHILE (i <= (LEN(s) - 1)) & (s[i] = '' '') DO INC(i) END;'#10'  neg := FALSE;'#10,
    '  IF (i <= (LEN(s) - 1)) & ((s[i] = ''-'') OR (s[i] = ''+'')) THEN neg := s[i] = ''-''; INC(i) END;'#10,
    '  WHILE (i <= (LEN(s) - 1)) & (s[i] # 0X) & (s[i] # '' '') DO'#10'    d := DigitVal(s[i]);'#10'    IF d >= 10 THEN RETURN FALSE END;'#10,
    '    IF u > (80000000H - d) DIV 10 THEN RETURN FALSE END;'#10'    u := u * 10 + d;'#10'    INC(k); INC(i)'#10'  END;'#10'  IF k = 0 THEN RETURN FALSE END;'#10,
    '  IF neg THEN'#10'    IF u = 80000000H THEN n := MIN(INTEGER) ELSE n := -SYSTEM.VAL(INTEGER, u) END'#10'  ELSE'#10'    IF u > 7FFFFFFFH THEN RETURN FALSE END;'#10,
    '    n := u'#10'  END;'#10'  RETURN TRUE'#10'END StrToInt;'#10#10'PROCEDURE Pow10*(n : INTEGER) : LONGREAL;'#10'VAR r : LONGREAL; i : CARDINAL; neg : BOOLEAN;'#10'BEGIN'#10,
    '  r := 1.0;'#10'  neg := n < 0;'#10'  IF neg THEN n := -n END;'#10'  IF n > 511 THEN n := 511 END;'#10'  i := 0;'#10'  WHILE n > 0 DO'#10,
    '    IF ODD(n) THEN r := r * P[i] END;'#10'    n := n DIV 2;'#10'    INC(i)'#10'  END;'#10'  IF neg THEN RETURN 1.0 / r END;'#10'  RETURN r'#10'END Pow10;'#10#10,
    '(* n chiffres significatifs de x > 0 (arrondis) : x = d0.d1d2... * 10^e *)'#10,
    'PROCEDURE Digits(x : LONGREAL; n : CARDINAL; VAR d : ARRAY OF CHAR; VAR e : INTEGER);'#10'VAR i, k, dg : CARDINAL; carry : BOOLEAN;'#10'BEGIN'#10'  e := 0;'#10,
    '  IF x = 0.0 THEN'#10'    FOR i := 0 TO n DO d[i] := ''0'' END;'#10'    RETURN'#10'  END;'#10'  IF x >= 10.0 THEN'#10'    i := 9;'#10'    WHILE i > 0 DO'#10'      DEC(i);'#10,
    '      IF x >= P[i] THEN x := x / P[i]; e := e + SYSTEM.VAL(INTEGER, SYSTEM.SHL(1, i)) END'#10'    END'#10'  ELSIF x < 1.0 THEN'#10'    i := 9;'#10'    WHILE i > 0 DO'#10,
    '      DEC(i);'#10'      IF x * P[i] < 10.0 THEN x := x * P[i]; e := e - SYSTEM.VAL(INTEGER, SYSTEM.SHL(1, i)) END'#10'    END'#10'  END;'#10,
    '  IF x >= 10.0 THEN x := x / 10.0; INC(e) END;'#10'  IF x < 1.0 THEN x := x * 10.0; DEC(e) END;'#10'  FOR k := 0 TO n DO'#10'    dg := ENTIER(x);'#10,
    '    IF dg > 9 THEN dg := 9 END;'#10'    d[k] := CHR(ORD(''0'') + dg);'#10'    x := (x - FLT(dg)) * 10.0'#10'  END;'#10'  (* arrondi sur le chiffre n *)'#10,
    '  IF d[n] >= ''5'' THEN'#10'    k := n;'#10'    carry := TRUE;'#10'    WHILE carry & (k > 0) DO'#10'      DEC(k);'#10'      IF d[k] = ''9'' THEN d[k] := ''0'''#10,
    '      ELSE d[k] := CHR(ORD(d[k]) + 1); carry := FALSE'#10'      END'#10'    END;'#10'    IF carry THEN'#10'      d[0] := ''1'';'#10,
    '      FOR k := 1 TO n - 1 DO d[k] := ''0'' END;'#10'      INC(e)'#10'    END'#10'  END'#10'END Digits;'#10#10,
    'PROCEDURE Special(x : LONGREAL; VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'VAR k : CARDINAL;'#10'BEGIN'#10'  k := 0;'#10'  IF OBRTS.FIsNaN(x) THEN'#10,
    '    Put(s, k, ''N''); Put(s, k, ''a''); Put(s, k, ''N''); Fin(s, k); RETURN TRUE'#10'  END;'#10'  IF OBRTS.FAbs(x) > 1.7976931348623157E308 THEN'#10,
    '    IF x < 0.0 THEN Put(s, k, ''-'') END;'#10'    Put(s, k, ''I''); Put(s, k, ''n''); Put(s, k, ''f''); Fin(s, k); RETURN TRUE'#10'  END;'#10'  RETURN FALSE'#10'END Special;'#10,
    #10'PROCEDURE PutExp(VAR s : ARRAY OF CHAR; VAR k : CARDINAL; e : INTEGER);'#10'VAR t : ARRAY 16 OF CHAR; i : CARDINAL;'#10'BEGIN'#10'  Put(s, k, ''E'');'#10,
    '  IF e < 0 THEN Put(s, k, ''-''); e := -e ELSE Put(s, k, ''+'') END;'#10'  IF e < 10 THEN Put(s, k, ''0'') END;'#10'  CardToStr(e, 10, t);'#10'  i := 0;'#10,
    '  WHILE t[i] # 0X DO Put(s, k, t[i]); INC(i) END'#10'END PutExp;'#10#10'PROCEDURE RealToSci*(x : LONGREAL; sig : CARDINAL; VAR s : ARRAY OF CHAR);'#10,
    'VAR d : ARRAY 41 OF CHAR; e : INTEGER; k, i : CARDINAL;'#10'BEGIN'#10'  IF Special(x, s) THEN RETURN END;'#10'  IF sig < 1 THEN sig := 1 END;'#10,
    '  IF sig > 17 THEN sig := 17 END;'#10'  k := 0;'#10'  IF x < 0.0 THEN Put(s, k, ''-''); x := -x END;'#10'  Digits(x, sig, d, e);'#10'  Put(s, k, d[0]);'#10,
    '  IF sig > 1 THEN'#10'    Put(s, k, ''.'');'#10'    FOR i := 1 TO sig - 1 DO Put(s, k, d[i]) END'#10'  END;'#10'  PutExp(s, k, e);'#10'  Fin(s, k)'#10'END RealToSci;'#10#10,
    'PROCEDURE RealToEng*(x : LONGREAL; sig : CARDINAL; VAR s : ARRAY OF CHAR);'#10'VAR d : ARRAY 41 OF CHAR; e, m : INTEGER; k, i : CARDINAL;'#10'BEGIN'#10,
    '  IF Special(x, s) THEN RETURN END;'#10'  IF sig < 1 THEN sig := 1 END;'#10'  IF sig > 17 THEN sig := 17 END;'#10'  k := 0;'#10,
    '  IF x < 0.0 THEN Put(s, k, ''-''); x := -x END;'#10'  Digits(x, sig, d, e);'#10'  m := e MOD 3;'#10'  IF sig < SYSTEM.VAL(CARDINAL, m) + 1 THEN'#10,
    '    FOR i := sig TO SYSTEM.VAL(CARDINAL, m) DO d[i] := ''0'' END;'#10'    sig := m + 1'#10'  END;'#10,
    '  FOR i := 0 TO SYSTEM.VAL(CARDINAL, m) DO Put(s, k, d[i]) END;'#10'  IF sig > SYSTEM.VAL(CARDINAL, m) + 1 THEN'#10'    Put(s, k, ''.'');'#10,
    '    FOR i := m + 1 TO sig - 1 DO Put(s, k, d[i]) END'#10'  END;'#10'  PutExp(s, k, e - m);'#10'  Fin(s, k)'#10'END RealToEng;'#10#10,
    'PROCEDURE RealToFix*(x : LONGREAL; place : INTEGER; VAR s : ARRAY OF CHAR);'#10,
    'VAR d : ARRAY 41 OF CHAR; y, q : LONGREAL; k, i, n, dg : CARDINAL; neg : BOOLEAN;'#10'BEGIN'#10'  IF Special(x, s) THEN RETURN END;'#10,
    '  IF place < 0 THEN place := 0 END;'#10'  IF place > 17 THEN place := 17 END;'#10'  neg := x < 0.0;'#10'  IF neg THEN x := -x END;'#10,
    '  y := OBRTS.FFloor(x * Pow10(place) + 0.5);'#10'  IF y >= 9.0E15 THEN'#10'    IF neg THEN x := -x END;'#10'    RealToSci(x, 15, s);'#10'    RETURN'#10'  END;'#10,
    '  (* chiffres de l''entier y, a l''envers *)'#10'  n := 0;'#10'  REPEAT'#10'    q := OBRTS.FFloor(y / 10.0);'#10'    dg := ENTIER(y - q * 10.0 + 0.5);'#10,
    '    IF dg > 9 THEN dg := 9 END;'#10'    d[n] := CHR(ORD(''0'') + dg);'#10'    INC(n);'#10'    y := q'#10'  UNTIL (y < 0.5) & (n > SYSTEM.VAL(CARDINAL, place));'#10,
    '  k := 0;'#10'  IF neg THEN'#10'    i := 0;'#10'    WHILE (i < n) & (d[i] = ''0'') DO INC(i) END;'#10'    IF i < n THEN Put(s, k, ''-'') END'#10'  END;'#10'  i := n;'#10,
    '  WHILE i > 0 DO'#10'    DEC(i);'#10'    IF (i + 1 = SYSTEM.VAL(CARDINAL, place)) & (place > 0) THEN'#10,
    '      IF k = 0 THEN Put(s, k, ''0'') ELSIF (k = 1) & neg & (s[0] = ''-'') THEN Put(s, k, ''0'') END;'#10'      Put(s, k, ''.'')'#10'    END;'#10'    Put(s, k, d[i])'#10,
    '  END;'#10'  Fin(s, k)'#10'END RealToFix;'#10#10'(* forme courte : 15 chiffres au plus, sans zeros inutiles *)'#10,
    'PROCEDURE RealToStr*(x : LONGREAL; VAR s : ARRAY OF CHAR);'#10'VAR d : ARRAY 41 OF CHAR; e : INTEGER; k, i, n : CARDINAL;'#10'BEGIN'#10,
    '  IF Special(x, s) THEN RETURN END;'#10'  k := 0;'#10'  IF x < 0.0 THEN Put(s, k, ''-''); x := -x END;'#10'  Digits(x, 15, d, e);'#10'  n := 15;'#10,
    '  WHILE (n > 1) & (d[n - 1] = ''0'') DO DEC(n) END;'#10'  IF (x # 0.0) & ((e < -5) OR (e >= 15)) THEN'#10'    Put(s, k, d[0]);'#10'    IF n > 1 THEN'#10,
    '      Put(s, k, ''.'');'#10'      FOR i := 1 TO n - 1 DO Put(s, k, d[i]) END'#10'    END;'#10'    PutExp(s, k, e)'#10'  ELSIF e < 0 THEN'#10,
    '    Put(s, k, ''0''); Put(s, k, ''.'');'#10'    FOR i := 1 TO SYSTEM.VAL(CARDINAL, -e - 1) DO Put(s, k, ''0'') END;'#10,
    '    FOR i := 0 TO n - 1 DO Put(s, k, d[i]) END'#10'  ELSE'#10'    FOR i := 0 TO SYSTEM.VAL(CARDINAL, e) DO'#10,
    '      IF i < n THEN Put(s, k, d[i]) ELSE Put(s, k, ''0'') END'#10'    END;'#10'    IF n > SYSTEM.VAL(CARDINAL, e) + 1 THEN'#10'      Put(s, k, ''.'');'#10,
    '      FOR i := e + 1 TO n - 1 DO Put(s, k, d[i]) END'#10'    ELSE'#10'      Put(s, k, ''.''); Put(s, k, ''0'')'#10'    END'#10'  END;'#10'  Fin(s, k)'#10'END RealToStr;'#10#10,
    'PROCEDURE StrToReal*(s : ARRAY OF CHAR; VAR x : LONGREAL) : BOOLEAN;'#10'VAR i, nd : CARDINAL; neg, eneg, any : BOOLEAN; m : LONGREAL; e, ex : INTEGER;'#10,
    'BEGIN'#10'  x := 0.0;'#10'  i := 0;'#10'  WHILE (i <= (LEN(s) - 1)) & (s[i] = '' '') DO INC(i) END;'#10'  neg := FALSE;'#10,
    '  IF (i <= (LEN(s) - 1)) & ((s[i] = ''-'') OR (s[i] = ''+'')) THEN neg := s[i] = ''-''; INC(i) END;'#10'  m := 0.0; e := 0; nd := 0; any := FALSE;'#10,
    '  WHILE (i <= (LEN(s) - 1)) & (s[i] >= ''0'') & (s[i] <= ''9'') DO'#10'    any := TRUE;'#10,
    '    IF nd < 18 THEN m := m * 10.0 + FLT(ORD(s[i]) - ORD(''0'')); IF m > 0.0 THEN INC(nd) END'#10'    ELSE INC(e)'#10'    END;'#10'    INC(i)'#10'  END;'#10,
    '  IF (i <= (LEN(s) - 1)) & (s[i] = ''.'') THEN'#10'    INC(i);'#10'    WHILE (i <= (LEN(s) - 1)) & (s[i] >= ''0'') & (s[i] <= ''9'') DO'#10'      any := TRUE;'#10,
    '      IF nd < 18 THEN m := m * 10.0 + FLT(ORD(s[i]) - ORD(''0'')); DEC(e); IF m > 0.0 THEN INC(nd) END END;'#10'      INC(i)'#10'    END'#10'  END;'#10,
    '  IF ~ any THEN RETURN FALSE END;'#10'  IF (i <= (LEN(s) - 1)) & ((s[i] = ''E'') OR (s[i] = ''e'') OR (s[i] = ''D'') OR (s[i] = ''d'')) THEN'#10'    INC(i);'#10,
    '    eneg := FALSE;'#10'    IF (i <= (LEN(s) - 1)) & ((s[i] = ''-'') OR (s[i] = ''+'')) THEN eneg := s[i] = ''-''; INC(i) END;'#10,
    '    IF ~ ((i <= (LEN(s) - 1)) & (s[i] >= ''0'') & (s[i] <= ''9'')) THEN RETURN FALSE END;'#10'    ex := 0;'#10,
    '    WHILE (i <= (LEN(s) - 1)) & (s[i] >= ''0'') & (s[i] <= ''9'') DO'#10,
    '      IF ex < 10000 THEN ex := ex * 10 + SYSTEM.VAL(INTEGER, ORD(s[i]) - ORD(''0'')) END;'#10'      INC(i)'#10'    END;'#10,
    '    IF eneg THEN e := e - ex ELSE e := e + ex END'#10'  END;'#10'  IF (i <= (LEN(s) - 1)) & (s[i] # 0X) & (s[i] # '' '') THEN RETURN FALSE END;'#10,
    '  IF e < -300 THEN m := m * Pow10(-300); e := e + 300 END;'#10'  IF e # 0 THEN m := m * Pow10(e) END;'#10'  IF neg THEN m := -m END;'#10'  x := m;'#10'  RETURN TRUE'#10,
    'END StrToReal;'#10#10'BEGIN'#10'  P[0] := 1.0E1; P[1] := 1.0E2; P[2] := 1.0E4; P[3] := 1.0E8; P[4] := 1.0E16;'#10,
    '  P[5] := 1.0E32; P[6] := 1.0E64; P[7] := 1.0E128; P[8] := 1.0E256'#10'END OBFMT.'#10'%%MOD Out'#10'MODULE Out;'#10#10,
    '(* Sortie standard (Oakwood, avec les ajouts de DEV-COOLS : Char accepte'#10'   un INTEGER, Hex, Real(x[, n])). *)'#10#10'IMPORT SYSTEM, OBRTS, OBFMT;'#10#10,
    'PROCEDURE Open*;'#10'END Open;'#10#10'PROCEDURE Char*(c : CHAR);'#10'BEGIN'#10'  OBRTS.OutChar(c)'#10'END Char;'#10#10'PROCEDURE Char*(c : INTEGER);'#10'BEGIN'#10,
    '  OBRTS.OutChar(CHR(c MOD 256))'#10'END Char;'#10#10'PROCEDURE String*(s : ARRAY OF CHAR);'#10'BEGIN'#10'  OBRTS.OutStr(s)'#10'END String;'#10#10,
    'PROCEDURE Pad(VAR s : ARRAY OF CHAR; n : INTEGER);'#10'VAR l : INTEGER;'#10'BEGIN'#10'  l := OBFMT.Len(s);'#10'  WHILE n > l DO OBRTS.OutChar('' ''); DEC(n) END;'#10,
    '  OBRTS.OutStr(s)'#10'END Pad;'#10#10'PROCEDURE Int*(x : INTEGER; n : INTEGER := 0);'#10'VAR s : ARRAY 16 OF CHAR;'#10'BEGIN'#10'  OBFMT.IntToStr(x, s);'#10'  Pad(s, n)'#10,
    'END Int;'#10#10'PROCEDURE Hex*(x : INTEGER);'#10'VAR s : ARRAY 12 OF CHAR; i, d : INTEGER;'#10'BEGIN'#10'  FOR i := 7 TO 0 BY -1 DO'#10'    d := x MOD 16;'#10,
    '    IF d < 10 THEN s[i] := CHR(ORD(''0'') + d) ELSE s[i] := CHR(ORD(''A'') + d - 10) END;'#10'    x := SYSTEM.SHR(x, 4)'#10'  END;'#10'  s[8] := 0X;'#10,
    '  OBRTS.OutStr(s)'#10'END Hex;'#10#10'PROCEDURE Bool*(b : BOOLEAN);'#10'BEGIN'#10'  IF b THEN OBRTS.OutStr(''TRUE'') ELSE OBRTS.OutStr(''FALSE'') END'#10'END Bool;'#10#10,
    'PROCEDURE Set*(s : SET);'#10'VAR i : INTEGER; first : BOOLEAN;'#10'BEGIN'#10'  OBRTS.OutChar(''{''); first := TRUE;'#10'  FOR i := 0 TO 31 DO'#10'    IF i IN s THEN'#10,
    '      IF ~first THEN OBRTS.OutStr('', '') END;'#10'      first := FALSE;'#10'      OBRTS.OutInt(i)'#10'    END'#10'  END;'#10'  OBRTS.OutChar(''}'')'#10'END Set;'#10#10,
    '(* reel en virgule fixe, 6 decimales, aligne a droite sur n caracteres *)'#10'PROCEDURE Real*(x : LONGREAL; n : INTEGER := 0);'#10'VAR s : ARRAY 48 OF CHAR;'#10,
    'BEGIN'#10'  OBFMT.RealToFix(x, 6, s);'#10'  Pad(s, n)'#10'END Real;'#10#10'PROCEDURE LongReal*(x : LONGREAL; n : INTEGER := 0);'#10'BEGIN'#10'  Real(x, n)'#10'END LongReal;'#10#10,
    '(* virgule fixe, k decimales, largeur n *)'#10'PROCEDURE Fixed*(x : LONGREAL; n, k : INTEGER);'#10'VAR s : ARRAY 48 OF CHAR;'#10'BEGIN'#10,
    '  OBFMT.RealToFix(x, k, s);'#10'  Pad(s, n)'#10'END Fixed;'#10#10'(* notation scientifique, largeur n *)'#10'PROCEDURE RealSci*(x : LONGREAL; n : INTEGER := 0);'#10,
    'VAR s : ARRAY 48 OF CHAR;'#10'BEGIN'#10'  OBFMT.RealToSci(x, 7, s);'#10'  Pad(s, n)'#10'END RealSci;'#10#10'PROCEDURE Ln*;'#10'BEGIN'#10'  OBRTS.OutLn'#10'END Ln;'#10#10'PROCEDURE Flush*;'#10,
    'BEGIN'#10'  OBRTS.OutFlush'#10'END Flush;'#10#10'END Out.'#10'%%MOD Err'#10'MODULE Err;'#10#10'(* Sortie sur le canal d''erreur (stderr). *)'#10#10'IMPORT OBRTS, OBFMT, Out;'#10#10,
    'PROCEDURE String*(s : ARRAY OF CHAR);'#10'BEGIN'#10'  OBRTS.SetOutput(2); OBRTS.OutStr(s); OBRTS.SetOutput(1)'#10'END String;'#10#10'PROCEDURE Char*(c : CHAR);'#10'BEGIN'#10,
    '  OBRTS.SetOutput(2); OBRTS.OutChar(c); OBRTS.SetOutput(1)'#10'END Char;'#10#10'PROCEDURE Int*(x : INTEGER; n : INTEGER := 0);'#10'BEGIN'#10,
    '  OBRTS.SetOutput(2); Out.Int(x, n); OBRTS.SetOutput(1)'#10'END Int;'#10#10'PROCEDURE Hex*(x : INTEGER);'#10'BEGIN'#10,
    '  OBRTS.SetOutput(2); Out.Hex(x); OBRTS.SetOutput(1)'#10'END Hex;'#10#10'PROCEDURE Real*(x : LONGREAL; n : INTEGER := 0);'#10'BEGIN'#10,
    '  OBRTS.SetOutput(2); Out.Real(x, n); OBRTS.SetOutput(1)'#10'END Real;'#10#10'PROCEDURE Ln*;'#10'BEGIN'#10'  OBRTS.SetOutput(2); OBRTS.OutLn; OBRTS.SetOutput(1)'#10,
    'END Ln;'#10#10'END Err.'#10'%%MOD In'#10'MODULE In;'#10#10'(* Entree standard (Oakwood). In.Int, In.Real, In.Char : apres la lecture,'#10,
    '   le reste de la ligne est saute s''il ne contient que des blancs (ainsi'#10'   In.Line lit bien la ligne suivante). *)'#10#10'IMPORT SYSTEM, OBRTS, OBFMT;'#10#10,
    'VAR'#10'  Done- : BOOLEAN;'#10'  back : INTEGER;   (* caractere remis (-1 : aucun) *)'#10#10'PROCEDURE Open*;'#10'BEGIN'#10'  Done := TRUE'#10'END Open;'#10#10,
    'PROCEDURE Get(VAR c : CHAR) : BOOLEAN;'#10'BEGIN'#10'  IF back >= 0 THEN c := CHR(back); back := -1; RETURN TRUE END;'#10'  RETURN OBRTS.InChar(c)'#10'END Get;'#10#10,
    'PROCEDURE Unget(c : CHAR);'#10'BEGIN'#10'  back := ORD(c)'#10'END Unget;'#10#10'(* saute les blancs restants de la ligne, sans attendre de nouvelle saisie *)'#10,
    'PROCEDURE EndLine;'#10'VAR c : CHAR;'#10'BEGIN'#10'  LOOP'#10'    IF back >= 0 THEN c := CHR(back); back := -1'#10'    ELSIF OBRTS.InPending() < 0 THEN RETURN'#10,
    '    ELSIF ~OBRTS.InChar(c) THEN RETURN'#10'    END;'#10'    IF c = 0AX THEN RETURN END;'#10'    IF c = 0DX THEN'#10,
    '      IF OBRTS.InPending() = 0AH THEN IF OBRTS.InChar(c) THEN END END;'#10'      RETURN'#10'    END;'#10'    IF (c # '' '') & (c # 9X) THEN Unget(c); RETURN END'#10,
    '  END'#10'END EndLine;'#10#10'PROCEDURE SkipBlanks(VAR c : CHAR) : BOOLEAN;'#10'BEGIN'#10'  REPEAT'#10'    IF ~Get(c) THEN RETURN FALSE END'#10'  UNTIL c > '' '';'#10'  RETURN TRUE'#10,
    'END SkipBlanks;'#10#10'PROCEDURE Char*(VAR ch : CHAR);'#10'BEGIN'#10'  Done := Get(ch);'#10'  IF Done THEN EndLine END'#10'END Char;'#10#10'PROCEDURE Char*(VAR ch : INTEGER);'#10,
    'VAR c : CHAR;'#10'BEGIN'#10'  Done := Get(c);'#10'  IF Done THEN ch := ORD(c); EndLine ELSE ch := 0 END'#10'END Char;'#10#10,
    'PROCEDURE Token(VAR s : ARRAY OF CHAR) : BOOLEAN;'#10'VAR c : CHAR; i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  IF ~SkipBlanks(c) THEN s[0] := 0X; RETURN FALSE END;'#10,
    '  REPEAT'#10'    IF i < LEN(s) - 1 THEN s[i] := c; INC(i) END;'#10'    IF ~Get(c) THEN c := 0X END'#10'  UNTIL c <= '' '';'#10'  IF c # 0X THEN Unget(c) END;'#10,
    '  s[i] := 0X;'#10'  RETURN TRUE'#10'END Token;'#10#10'PROCEDURE Int*(VAR i : INTEGER);'#10'VAR s : ARRAY 64 OF CHAR; n, k, d : INTEGER; neg, hex : BOOLEAN;'#10'BEGIN'#10,
    '  Done := Token(s);'#10'  i := 0;'#10'  IF ~Done THEN RETURN END;'#10'  k := 0; neg := FALSE;'#10,
    '  IF (s[0] = ''-'') OR (s[0] = ''+'') THEN neg := s[0] = ''-''; k := 1 END;'#10'  n := OBFMT.Len(s);'#10'  hex := (n > k) & (CAP(s[n - 1]) = ''H'');'#10,
    '  IF hex THEN DEC(n) END;'#10'  IF n <= k THEN Done := FALSE END;'#10'  WHILE Done & (k < n) DO'#10'    d := ORD(CAP(s[k]));'#10,
    '    IF (d >= ORD(''0'')) & (d <= ORD(''9'')) THEN d := d - ORD(''0'')'#10'    ELSIF hex & (d >= ORD(''A'')) & (d <= ORD(''F'')) THEN d := d - ORD(''A'') + 10'#10,
    '    ELSE Done := FALSE'#10'    END;'#10'    IF hex THEN i := i * 16 + d ELSE i := i * 10 + d END;'#10'    INC(k)'#10'  END;'#10'  IF neg THEN i := -i END;'#10,
    '  IF Done THEN EndLine END'#10'END Int;'#10#10'PROCEDURE LongInt*(VAR i : INTEGER);'#10'BEGIN'#10'  Int(i)'#10'END LongInt;'#10#10'PROCEDURE LongReal*(VAR x : LONGREAL);'#10,
    'VAR s : ARRAY 64 OF CHAR;'#10'BEGIN'#10'  Done := Token(s);'#10'  x := 0.0;'#10'  IF Done THEN Done := OBFMT.StrToReal(s, x) END;'#10'  IF Done THEN EndLine END'#10,
    'END LongReal;'#10#10'PROCEDURE Real*(VAR x : REAL);'#10'VAR y : LONGREAL;'#10'BEGIN'#10'  LongReal(y);'#10'  x := SHORT(y)'#10'END Real;'#10#10'(* chaine entre guillemets, ou mot *)'#10,
    'PROCEDURE String*(VAR s : ARRAY OF CHAR);'#10'VAR c : CHAR; i : INTEGER;'#10'BEGIN'#10'  Done := SkipBlanks(c);'#10'  i := 0;'#10'  IF Done & (c = ''"'') THEN'#10'    LOOP'#10,
    '      IF ~Get(c) OR (c = 0AX) OR (c = 0DX) THEN Done := FALSE; EXIT END;'#10'      IF c = ''"'' THEN EXIT END;'#10,
    '      IF i < LEN(s) - 1 THEN s[i] := c; INC(i) END'#10'    END;'#10'    s[i] := 0X;'#10'    IF Done THEN EndLine END'#10'  ELSIF Done THEN'#10'    Unget(c);'#10,
    '    Done := Token(s);'#10'    IF Done THEN EndLine END'#10'  ELSE s[0] := 0X'#10'  END'#10'END String;'#10#10'PROCEDURE Name*(VAR s : ARRAY OF CHAR);'#10'BEGIN'#10,
    '  Done := Token(s);'#10'  IF Done THEN EndLine END'#10'END Name;'#10#10'(* ligne entiere, sans la fin de ligne *)'#10'PROCEDURE Line*(VAR s : ARRAY OF CHAR);'#10,
    'VAR c : CHAR; i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  Done := Get(c);'#10'  WHILE Done & (c # 0AX) & (c # 0DX) DO'#10,
    '    IF i < LEN(s) - 1 THEN s[i] := c; INC(i) END;'#10'    IF ~Get(c) THEN c := 0AX END'#10'  END;'#10,
    '  IF (c = 0DX) & (OBRTS.InPending() = 0AH) THEN IF OBRTS.InChar(c) THEN END END;'#10'  s[i] := 0X'#10'END Line;'#10#10'BEGIN'#10'  Done := TRUE;'#10'  back := -1'#10'END In.'#10,
    '%%MOD Input'#10'MODULE Input;'#10#10'(* Clavier, souris et temps (Oakwood). Souris : non geree en mode texte'#10'   (touches vides, position 0, 0). *)'#10#10,
    'IMPORT OBRTS;'#10#10'CONST'#10'  TimeUnit* = 1000;'#10#10'PROCEDURE Available*() : INTEGER;'#10'BEGIN'#10'  IF OBRTS.InPending() >= 0 THEN RETURN 1 END;'#10'  RETURN 0'#10,
    'END Available;'#10#10'PROCEDURE Read*(VAR ch : CHAR);'#10'BEGIN'#10'  IF ~OBRTS.InChar(ch) THEN ch := 0X END'#10'END Read;'#10#10,
    'PROCEDURE Mouse*(VAR keys : SET; VAR x, y : INTEGER);'#10'BEGIN'#10'  keys := {}; x := 0; y := 0'#10'END Mouse;'#10#10'PROCEDURE SetMouseLimits*(w, h : INTEGER);'#10,
    'END SetMouseLimits;'#10#10'PROCEDURE Time*() : INTEGER;'#10'BEGIN'#10'  RETURN OBRTS.OsTicks()'#10'END Time;'#10#10'END Input.'#10'%%MOD Strings'#10'MODULE Strings;'#10#10,
    '(* Chaines (Oakwood) : tableaux de CHAR termines par 0X. *)'#10#10'PROCEDURE Length*(s : ARRAY OF CHAR) : INTEGER;'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i < LEN(s)) & (s[i] # 0X) DO INC(i) END;'#10'  RETURN i'#10'END Length;'#10#10,
    'PROCEDURE Insert*(src : ARRAY OF CHAR; pos : INTEGER; VAR dst : ARRAY OF CHAR);'#10'VAR ls, ld, i, n : INTEGER;'#10'BEGIN'#10,
    '  ls := Length(src); ld := Length(dst);'#10'  IF pos < 0 THEN pos := 0 END;'#10'  IF pos > ld THEN pos := ld END;'#10'  n := ld + ls;'#10,
    '  IF n > LEN(dst) - 1 THEN n := LEN(dst) - 1 END;'#10'  dst[n] := 0X;'#10'  i := n - 1;'#10'  WHILE i >= pos + ls DO dst[i] := dst[i - ls]; DEC(i) END;'#10'  i := 0;'#10,
    '  WHILE (i < ls) & (pos + i < n) DO dst[pos + i] := src[i]; INC(i) END'#10'END Insert;'#10#10,
    'PROCEDURE Append*(extra : ARRAY OF CHAR; VAR dst : ARRAY OF CHAR);'#10'BEGIN'#10'  Insert(extra, Length(dst), dst)'#10'END Append;'#10#10,
    'PROCEDURE Delete*(VAR s : ARRAY OF CHAR; pos, n : INTEGER);'#10'VAR l, i : INTEGER;'#10'BEGIN'#10'  l := Length(s);'#10,
    '  IF (pos < 0) OR (pos >= l) OR (n <= 0) THEN RETURN END;'#10'  IF pos + n > l THEN n := l - pos END;'#10'  i := pos;'#10,
    '  WHILE i + n <= l DO s[i] := s[i + n]; INC(i) END'#10'END Delete;'#10#10'PROCEDURE Replace*(src : ARRAY OF CHAR; pos : INTEGER; VAR dst : ARRAY OF CHAR);'#10,
    'VAR ls, ld, i : INTEGER;'#10'BEGIN'#10'  ls := Length(src); ld := Length(dst);'#10'  IF (pos < 0) OR (pos > ld) THEN RETURN END;'#10'  i := 0;'#10,
    '  WHILE (i < ls) & (pos + i < LEN(dst) - 1) DO dst[pos + i] := src[i]; INC(i) END;'#10'  IF pos + i > ld THEN dst[pos + i] := 0X END'#10'END Replace;'#10#10,
    'PROCEDURE Extract*(src : ARRAY OF CHAR; pos, n : INTEGER; VAR dst : ARRAY OF CHAR);'#10'VAR ls, i : INTEGER;'#10'BEGIN'#10'  ls := Length(src);'#10'  i := 0;'#10,
    '  IF pos < 0 THEN pos := 0 END;'#10'  WHILE (i < n) & (pos + i < ls) & (i < LEN(dst) - 1) DO dst[i] := src[pos + i]; INC(i) END;'#10'  dst[i] := 0X'#10,
    'END Extract;'#10#10'PROCEDURE Pos*(pat, s : ARRAY OF CHAR; pos : INTEGER) : INTEGER;'#10'VAR lp, ls, i, j : INTEGER;'#10'BEGIN'#10,
    '  lp := Length(pat); ls := Length(s);'#10'  IF pos < 0 THEN pos := 0 END;'#10'  i := pos;'#10'  WHILE i + lp <= ls DO'#10'    j := 0;'#10,
    '    WHILE (j < lp) & (s[i + j] = pat[j]) DO INC(j) END;'#10'    IF j = lp THEN RETURN i END;'#10'    INC(i)'#10'  END;'#10'  RETURN -1'#10'END Pos;'#10#10,
    'PROCEDURE Cap*(VAR s : ARRAY OF CHAR);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i < LEN(s)) & (s[i] # 0X) DO'#10,
    '    IF (s[i] >= ''a'') & (s[i] <= ''z'') THEN s[i] := CAP(s[i]) END;'#10'    INC(i)'#10'  END'#10'END Cap;'#10#10'END Strings.'#10'%%MOD Math'#10'MODULE Math;'#10#10,
    '(* Fonctions mathematiques sur REAL (Oakwood, noms en minuscules) et'#10'   noms de DEV-COOLS (Pi, Sqrt, Sin, Cos, Ln, Exp, ArcTan, Abs). *)'#10#10,
    'IMPORT OBRTS;'#10#10'CONST'#10'  pi* = 3.14159265358979323846;'#10'  e* = 2.71828182845904523536;'#10'  Pi* = pi;'#10'  E* = e;'#10#10'PROCEDURE sqrt*(x : REAL) : REAL;'#10'BEGIN'#10,
    '  IF x < 0.0 THEN OBRTS.Error(''Math.sqrt : argument n'#130'gatif'') END;'#10'  RETURN SHORT(OBRTS.FSqrt(x))'#10'END sqrt;'#10#10'PROCEDURE exp*(x : REAL) : REAL;'#10'BEGIN'#10,
    '  RETURN SHORT(OBRTS.FExp(x))'#10'END exp;'#10#10'PROCEDURE ln*(x : REAL) : REAL;'#10'BEGIN'#10,
    '  IF x <= 0.0 THEN OBRTS.Error(''Math.ln : argument n'#130'gatif ou nul'') END;'#10'  RETURN SHORT(OBRTS.FLn(x))'#10'END ln;'#10#10'PROCEDURE log*(x, base : REAL) : REAL;'#10,
    'BEGIN'#10'  RETURN SHORT(OBRTS.FLn(x) / OBRTS.FLn(base))'#10'END log;'#10#10'PROCEDURE power*(x, y : REAL) : REAL;'#10'BEGIN'#10'  IF x = 0.0 THEN RETURN 0.0 END;'#10,
    '  RETURN SHORT(OBRTS.FExp(y * OBRTS.FLn(x)))'#10'END power;'#10#10'PROCEDURE round*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FFloor(x + 0.5))'#10'END round;'#10#10,
    'PROCEDURE sin*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FSin(x))'#10'END sin;'#10#10'PROCEDURE cos*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FCos(x))'#10,
    'END cos;'#10#10'PROCEDURE tan*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FTan(x))'#10'END tan;'#10#10'PROCEDURE arctan*(x : REAL) : REAL;'#10'BEGIN'#10,
    '  RETURN SHORT(OBRTS.FArcTan(x))'#10'END arctan;'#10#10'PROCEDURE arctan2*(y, x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FArcTan2(y, x))'#10'END arctan2;'#10#10,
    'PROCEDURE arcsin*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FArcTan2(x, OBRTS.FSqrt(1.0 - x * x)))'#10'END arcsin;'#10#10,
    'PROCEDURE arccos*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FArcTan2(OBRTS.FSqrt(1.0 - x * x), x))'#10'END arccos;'#10#10'PROCEDURE sinh*(x : REAL) : REAL;'#10,
    'BEGIN'#10'  RETURN SHORT((OBRTS.FExp(x) - OBRTS.FExp(-x)) / 2.0)'#10'END sinh;'#10#10'PROCEDURE cosh*(x : REAL) : REAL;'#10'BEGIN'#10,
    '  RETURN SHORT((OBRTS.FExp(x) + OBRTS.FExp(-x)) / 2.0)'#10'END cosh;'#10#10'PROCEDURE tanh*(x : REAL) : REAL;'#10'VAR a, b : LONGREAL;'#10'BEGIN'#10,
    '  IF x > 40.0 THEN RETURN 1.0 ELSIF x < -40.0 THEN RETURN -1.0 END;'#10'  a := OBRTS.FExp(x); b := OBRTS.FExp(-x);'#10'  RETURN SHORT((a - b) / (a + b))'#10,
    'END tanh;'#10#10'PROCEDURE arcsinh*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FLn(x + OBRTS.FSqrt(x * x + 1.0)))'#10'END arcsinh;'#10#10,
    'PROCEDURE arccosh*(x : REAL) : REAL;'#10'BEGIN'#10'  RETURN SHORT(OBRTS.FLn(x + OBRTS.FSqrt(x * x - 1.0)))'#10'END arccosh;'#10#10'PROCEDURE arctanh*(x : REAL) : REAL;'#10,
    'BEGIN'#10'  RETURN SHORT(0.5 * OBRTS.FLn((1.0 + x) / (1.0 - x)))'#10'END arctanh;'#10#10'PROCEDURE Sqrt*(x : REAL) : REAL;'#10'BEGIN RETURN sqrt(x) END Sqrt;'#10#10,
    'PROCEDURE Sin*(x : REAL) : REAL;'#10'BEGIN RETURN sin(x) END Sin;'#10#10'PROCEDURE Cos*(x : REAL) : REAL;'#10'BEGIN RETURN cos(x) END Cos;'#10#10,
    'PROCEDURE Tan*(x : REAL) : REAL;'#10'BEGIN RETURN tan(x) END Tan;'#10#10'PROCEDURE Ln*(x : REAL) : REAL;'#10'BEGIN RETURN ln(x) END Ln;'#10#10,
    'PROCEDURE Exp*(x : REAL) : REAL;'#10'BEGIN RETURN exp(x) END Exp;'#10#10'PROCEDURE ArcTan*(x : REAL) : REAL;'#10'BEGIN RETURN arctan(x) END ArcTan;'#10#10,
    'PROCEDURE Power*(x, y : REAL) : REAL;'#10'BEGIN RETURN power(x, y) END Power;'#10#10'PROCEDURE Abs*(x : REAL) : REAL;'#10'BEGIN'#10'  IF x < 0.0 THEN RETURN -x END;'#10,
    '  RETURN x'#10'END Abs;'#10#10'END Math.'#10'%%MOD MathL'#10'MODULE MathL;'#10#10'(* Fonctions mathematiques sur LONGREAL (Oakwood). *)'#10#10'IMPORT OBRTS;'#10#10'CONST'#10,
    '  pi* = 3.14159265358979323846;'#10'  e* = 2.71828182845904523536;'#10'  Pi* = pi;'#10'  E* = e;'#10#10'PROCEDURE sqrt*(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10,
    '  IF x < 0.0 THEN OBRTS.Error(''MathL.sqrt : argument n'#130'gatif'') END;'#10'  RETURN OBRTS.FSqrt(x)'#10'END sqrt;'#10#10'PROCEDURE exp*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN OBRTS.FExp(x) END exp;'#10#10'PROCEDURE ln*(x : LONGREAL) : LONGREAL;'#10'BEGIN'#10,
    '  IF x <= 0.0 THEN OBRTS.Error(''MathL.ln : argument n'#130'gatif ou nul'') END;'#10'  RETURN OBRTS.FLn(x)'#10'END ln;'#10#10,
    'PROCEDURE log*(x, base : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FLn(x) / OBRTS.FLn(base) END log;'#10#10'PROCEDURE power*(x, y : LONGREAL) : LONGREAL;'#10,
    'BEGIN'#10'  IF x = 0.0 THEN RETURN 0.0 END;'#10'  RETURN OBRTS.FExp(y * OBRTS.FLn(x))'#10'END power;'#10#10'PROCEDURE round*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN OBRTS.FFloor(x + 0.5) END round;'#10#10'PROCEDURE sin*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FSin(x) END sin;'#10#10,
    'PROCEDURE cos*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FCos(x) END cos;'#10#10'PROCEDURE tan*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN OBRTS.FTan(x) END tan;'#10#10'PROCEDURE arctan*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FArcTan(x) END arctan;'#10#10,
    'PROCEDURE arctan2*(y, x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FArcTan2(y, x) END arctan2;'#10#10'PROCEDURE arcsin*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN OBRTS.FArcTan2(x, OBRTS.FSqrt(1.0 - x * x)) END arcsin;'#10#10'PROCEDURE arccos*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN OBRTS.FArcTan2(OBRTS.FSqrt(1.0 - x * x), x) END arccos;'#10#10'PROCEDURE sinh*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN (OBRTS.FExp(x) - OBRTS.FExp(-x)) / 2.0 END sinh;'#10#10'PROCEDURE cosh*(x : LONGREAL) : LONGREAL;'#10,
    'BEGIN RETURN (OBRTS.FExp(x) + OBRTS.FExp(-x)) / 2.0 END cosh;'#10#10'PROCEDURE tanh*(x : LONGREAL) : LONGREAL;'#10'VAR a, b : LONGREAL;'#10'BEGIN'#10,
    '  IF x > 40.0 THEN RETURN 1.0 ELSIF x < -40.0 THEN RETURN -1.0 END;'#10'  a := OBRTS.FExp(x); b := OBRTS.FExp(-x);'#10'  RETURN (a - b) / (a + b)'#10'END tanh;'#10#10,
    'PROCEDURE arcsinh*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FLn(x + OBRTS.FSqrt(x * x + 1.0)) END arcsinh;'#10#10,
    'PROCEDURE arccosh*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FLn(x + OBRTS.FSqrt(x * x - 1.0)) END arccosh;'#10#10,
    'PROCEDURE arctanh*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN 0.5 * OBRTS.FLn((1.0 + x) / (1.0 - x)) END arctanh;'#10#10,
    'PROCEDURE Abs*(x : LONGREAL) : LONGREAL;'#10'BEGIN RETURN OBRTS.FAbs(x) END Abs;'#10#10'END MathL.'#10'%%MOD Files'#10'MODULE Files;'#10#10,
    '(* Fichiers (Oakwood : File, Rider, Old, New, Register, Set, Read...,'#10'   Write...) et interface par numeros de DEV-COOLS (Open, Close, Read,'#10,
    '   Write, Seek, Size sur des INTEGER). Un fichier cree par New porte'#10'   tout de suite son nom (Register vide les tampons). *)'#10#10'IMPORT SYSTEM, OBRTS;'#10#10,
    'CONST'#10'  BUFSZ = 512;'#10#10'TYPE'#10'  File* = POINTER TO FileDesc;'#10'  FileDesc = RECORD'#10'    fd : INTEGER;'#10'    len : INTEGER;'#10'    bpos, blen : INTEGER;'#10,
    '    dirty : BOOLEAN;'#10'    name : ARRAY 260 OF CHAR;'#10'    buf : ARRAY BUFSZ OF CHAR'#10'  END;'#10'  Rider* = RECORD'#10'    eof* : BOOLEAN;'#10'    res* : INTEGER;'#10,
    '    file : File;'#10'    pos : INTEGER'#10'  END;'#10#10'(* ---------------- interface par numeros ---------------- *)'#10#10,
    '(* mode 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture ; -1 si erreur *)'#10'PROCEDURE Open*(name : ARRAY OF CHAR; mode : INTEGER) : INTEGER;'#10,
    'BEGIN'#10'  RETURN OBRTS.OsOpen(name, mode)'#10'END Open;'#10#10'PROCEDURE Close*(h : INTEGER);'#10'BEGIN'#10'  IF h >= 0 THEN OBRTS.OsClose(h) END'#10'END Close;'#10#10,
    'PROCEDURE Read*(h : INTEGER; VAR buf : ARRAY OF SYSTEM.BYTE; n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n > LEN(buf) THEN n := LEN(buf) END;'#10,
    '  IF n <= 0 THEN RETURN 0 END;'#10'  RETURN OBRTS.OsRead(h, SYSTEM.ADR(buf), n)'#10'END Read;'#10#10,
    'PROCEDURE Write*(h : INTEGER; VAR buf : ARRAY OF SYSTEM.BYTE; n : INTEGER) : INTEGER;'#10'BEGIN'#10'  IF n > LEN(buf) THEN n := LEN(buf) END;'#10,
    '  IF n <= 0 THEN RETURN 0 END;'#10'  RETURN OBRTS.OsWrite(h, SYSTEM.ADR(buf), n)'#10'END Write;'#10#10'PROCEDURE Seek*(h, pos : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  r := OBRTS.OsSeek(h, pos, 0)'#10'END Seek;'#10#10'PROCEDURE Size*(h : INTEGER) : INTEGER;'#10'VAR cur, n, r : INTEGER;'#10'BEGIN'#10'  cur := OBRTS.OsSeek(h, 0, 1);'#10,
    '  n := OBRTS.OsSeek(h, 0, 2);'#10'  r := OBRTS.OsSeek(h, cur, 0);'#10'  RETURN n'#10'END Size;'#10#10'(* ---------------- Oakwood ---------------- *)'#10#10,
    'PROCEDURE Flush(f : File);'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF f.dirty THEN'#10'    r := OBRTS.OsSeek(f.fd, f.bpos, 0);'#10,
    '    r := OBRTS.OsWrite(f.fd, SYSTEM.ADR(f.buf), f.blen);'#10'    f.dirty := FALSE'#10'  END'#10'END Flush;'#10#10'(* tampon couvrant la position pos *)'#10,
    'PROCEDURE Load(f : File; pos : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10,
    '  IF (pos >= f.bpos) & (pos < f.bpos + BUFSZ) & ((pos < f.bpos + f.blen) OR (f.bpos + f.blen >= f.len)) THEN RETURN END;'#10'  Flush(f);'#10,
    '  f.bpos := pos - pos MOD BUFSZ;'#10'  r := OBRTS.OsSeek(f.fd, f.bpos, 0);'#10'  f.blen := 0;'#10'  IF f.bpos < f.len THEN'#10,
    '    r := OBRTS.OsRead(f.fd, SYSTEM.ADR(f.buf), BUFSZ);'#10'    IF r > 0 THEN f.blen := r END'#10'  END'#10'END Load;'#10#10,
    'PROCEDURE Make(name : ARRAY OF CHAR; fd : INTEGER) : File;'#10'VAR f : File;'#10'BEGIN'#10'  NEW(f);'#10'  f.fd := fd;'#10'  COPY(name, f.name);'#10,
    '  f.len := OBRTS.OsSeek(fd, 0, 2);'#10'  IF f.len < 0 THEN f.len := 0 END;'#10'  f.bpos := 0; f.blen := 0; f.dirty := FALSE;'#10'  RETURN f'#10'END Make;'#10#10,
    'PROCEDURE Old*(name : ARRAY OF CHAR) : File;'#10'VAR fd : INTEGER;'#10'BEGIN'#10'  IF ~OBRTS.OsExists(name) THEN RETURN NIL END;'#10'  fd := OBRTS.OsOpen(name, 3);'#10,
    '  IF fd < 0 THEN fd := OBRTS.OsOpen(name, 0) END;'#10'  IF fd < 0 THEN RETURN NIL END;'#10'  RETURN Make(name, fd)'#10'END Old;'#10#10,
    'PROCEDURE New*(name : ARRAY OF CHAR) : File;'#10'VAR fd : INTEGER;'#10'BEGIN'#10'  fd := OBRTS.OsOpen(name, 1);'#10'  IF fd < 0 THEN RETURN NIL END;'#10,
    '  OBRTS.OsClose(fd);'#10'  fd := OBRTS.OsOpen(name, 3);'#10'  IF fd < 0 THEN RETURN NIL END;'#10'  RETURN Make(name, fd)'#10'END New;'#10#10'PROCEDURE Register*(f : File);'#10,
    'BEGIN'#10'  IF f # NIL THEN Flush(f) END'#10'END Register;'#10#10'PROCEDURE Close*(f : File);'#10'BEGIN'#10'  IF (f # NIL) & (f.fd >= 0) THEN'#10'    Flush(f);'#10,
    '    OBRTS.OsClose(f.fd);'#10'    f.fd := -1'#10'  END'#10'END Close;'#10#10'PROCEDURE Purge*(f : File);'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF f # NIL THEN'#10'    Close(f);'#10,
    '    r := OBRTS.OsOpen(f.name, 1);'#10'    IF r >= 0 THEN OBRTS.OsClose(r) END;'#10'    f.fd := OBRTS.OsOpen(f.name, 3);'#10,
    '    f.len := 0; f.bpos := 0; f.blen := 0'#10'  END'#10'END Purge;'#10#10'PROCEDURE Delete*(name : ARRAY OF CHAR; VAR res : INTEGER);'#10'BEGIN'#10,
    '  IF OBRTS.OsDelete(name) THEN res := 0 ELSE res := 2 END'#10'END Delete;'#10#10'PROCEDURE Rename*(old, new : ARRAY OF CHAR; VAR res : INTEGER);'#10'BEGIN'#10,
    '  IF OBRTS.OsRename(old, new) THEN res := 0 ELSE res := 2 END'#10'END Rename;'#10#10'PROCEDURE Length*(f : File) : INTEGER;'#10'BEGIN'#10'  RETURN f.len'#10'END Length;'#10#10,
    'PROCEDURE GetDate*(f : File; VAR t, d : INTEGER);'#10'VAR y, mo, dd, h, mi, s, ms : SYSTEM.CARD32;'#10'BEGIN'#10'  OBRTS.OsDateTime(y, mo, dd, h, mi, s, ms);'#10,
    '  t := (h * 64 + mi) * 64 + s;'#10'  d := ((y MOD 100) * 16 + mo) * 32 + dd'#10'END GetDate;'#10#10'PROCEDURE Set*(VAR r : Rider; f : File; pos : INTEGER);'#10'BEGIN'#10,
    '  r.file := f; r.eof := FALSE; r.res := 0;'#10'  IF pos < 0 THEN pos := 0 END;'#10'  IF (f # NIL) & (pos > f.len) THEN pos := f.len END;'#10'  r.pos := pos'#10,
    'END Set;'#10#10'PROCEDURE Pos*(VAR r : Rider) : INTEGER;'#10'BEGIN'#10'  RETURN r.pos'#10'END Pos;'#10#10'PROCEDURE Base*(VAR r : Rider) : File;'#10'BEGIN'#10'  RETURN r.file'#10,
    'END Base;'#10#10'PROCEDURE Read*(VAR r : Rider; VAR x : SYSTEM.BYTE);'#10'VAR f : File;'#10'BEGIN'#10'  f := r.file;'#10'  IF (f = NIL) OR (r.pos >= f.len) THEN'#10,
    '    x := 0; r.eof := TRUE; r.res := 1; RETURN'#10'  END;'#10'  Load(f, r.pos);'#10'  x := f.buf[r.pos - f.bpos];'#10'  INC(r.pos)'#10'END Read;'#10#10,
    'PROCEDURE ReadBytes*(VAR r : Rider; VAR x : ARRAY OF SYSTEM.BYTE; n : INTEGER);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i < n) & (i < LEN(x)) & ~r.eof DO Read(r, x[i]); INC(i) END;'#10'  r.res := n - i;'#10'  IF r.eof THEN r.res := n - i + 1 END'#10'END ReadBytes;'#10#10,
    'PROCEDURE ReadInt*(VAR r : Rider; VAR x : SHORTINT);'#10'VAR a, b : CHAR;'#10'BEGIN'#10'  Read(r, a); Read(r, b);'#10'  x := SHORT(ORD(a) + ORD(b) * 256)'#10,
    'END ReadInt;'#10#10'PROCEDURE ReadLInt*(VAR r : Rider; VAR x : INTEGER);'#10'BEGIN'#10'  ReadBytes(r, x, 4)'#10'END ReadLInt;'#10#10,
    'PROCEDURE ReadReal*(VAR r : Rider; VAR x : REAL);'#10'BEGIN'#10'  ReadBytes(r, x, 4)'#10'END ReadReal;'#10#10'PROCEDURE ReadLReal*(VAR r : Rider; VAR x : LONGREAL);'#10,
    'BEGIN'#10'  ReadBytes(r, x, 8)'#10'END ReadLReal;'#10#10'PROCEDURE ReadSet*(VAR r : Rider; VAR x : SET);'#10'BEGIN'#10'  ReadBytes(r, x, 4)'#10'END ReadSet;'#10#10,
    'PROCEDURE ReadBool*(VAR r : Rider; VAR x : BOOLEAN);'#10'VAR c : CHAR;'#10'BEGIN'#10'  Read(r, c);'#10'  x := c # 0X'#10'END ReadBool;'#10#10,
    'PROCEDURE ReadNum*(VAR r : Rider; VAR x : INTEGER);'#10'VAR s, n : INTEGER; c : CHAR;'#10'BEGIN'#10'  s := 0; n := 0;'#10'  Read(r, c);'#10,
    '  WHILE (ORD(c) >= 128) & ~r.eof DO'#10'    INC(n, ASH(ORD(c) - 128, s)); INC(s, 7); Read(r, c)'#10'  END;'#10,
    '  x := n + ASH(ORD(c) MOD 64 - ORD(c) DIV 64 * 64, s)'#10'END ReadNum;'#10#10'PROCEDURE ReadString*(VAR r : Rider; VAR x : ARRAY OF CHAR);'#10,
    'VAR i : INTEGER; c : CHAR;'#10'BEGIN'#10'  i := 0;'#10'  REPEAT'#10'    Read(r, c);'#10'    IF i < LEN(x) THEN x[i] := c END;'#10'    INC(i)'#10'  UNTIL (c = 0X) OR r.eof;'#10,
    '  IF i > LEN(x) THEN x[LEN(x) - 1] := 0X ELSIF r.eof & (i > 0) THEN x[i - 1] := 0X END'#10'END ReadString;'#10#10,
    'PROCEDURE Write*(VAR r : Rider; x : SYSTEM.BYTE);'#10'VAR f : File;'#10'BEGIN'#10'  f := r.file;'#10'  IF f = NIL THEN r.res := 1; RETURN END;'#10'  Load(f, r.pos);'#10,
    '  f.buf[r.pos - f.bpos] := SYSTEM.VAL(CHAR, x);'#10'  IF r.pos - f.bpos >= f.blen THEN f.blen := r.pos - f.bpos + 1 END;'#10'  f.dirty := TRUE;'#10'  INC(r.pos);'#10,
    '  IF r.pos > f.len THEN f.len := r.pos END'#10'END Write;'#10#10'PROCEDURE WriteBytes*(VAR r : Rider; VAR x : ARRAY OF SYSTEM.BYTE; n : INTEGER);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i < n) & (i < LEN(x)) DO Write(r, x[i]); INC(i) END;'#10'  r.res := n - i'#10'END WriteBytes;'#10#10,
    'PROCEDURE WriteInt*(VAR r : Rider; x : SHORTINT);'#10'BEGIN'#10'  Write(r, SYSTEM.VAL(SYSTEM.BYTE, x MOD 256));'#10,
    '  Write(r, SYSTEM.VAL(SYSTEM.BYTE, (x DIV 256) MOD 256))'#10'END WriteInt;'#10#10'PROCEDURE WriteLInt*(VAR r : Rider; x : INTEGER);'#10'BEGIN'#10'  WriteBytes(r, x, 4)'#10,
    'END WriteLInt;'#10#10'PROCEDURE WriteReal*(VAR r : Rider; x : REAL);'#10'BEGIN'#10'  WriteBytes(r, x, 4)'#10'END WriteReal;'#10#10,
    'PROCEDURE WriteLReal*(VAR r : Rider; x : LONGREAL);'#10'BEGIN'#10'  WriteBytes(r, x, 8)'#10'END WriteLReal;'#10#10'PROCEDURE WriteSet*(VAR r : Rider; x : SET);'#10'BEGIN'#10,
    '  WriteBytes(r, x, 4)'#10'END WriteSet;'#10#10'PROCEDURE WriteBool*(VAR r : Rider; x : BOOLEAN);'#10'BEGIN'#10'  IF x THEN Write(r, 1) ELSE Write(r, 0) END'#10,
    'END WriteBool;'#10#10'PROCEDURE WriteNum*(VAR r : Rider; x : INTEGER);'#10'BEGIN'#10'  WHILE (x < -64) OR (x > 63) DO'#10,
    '    Write(r, SYSTEM.VAL(SYSTEM.BYTE, x MOD 128 + 128));'#10'    x := x DIV 128'#10'  END;'#10'  Write(r, SYSTEM.VAL(SYSTEM.BYTE, x MOD 128))'#10'END WriteNum;'#10#10,
    'PROCEDURE WriteString*(VAR r : Rider; x : ARRAY OF CHAR);'#10'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10,
    '  WHILE (i < LEN(x)) & (x[i] # 0X) DO Write(r, x[i]); INC(i) END;'#10'  Write(r, 0X)'#10'END WriteString;'#10#10'END Files.'#10'%%MOD Args'#10'MODULE Args;'#10#10,
    '(* Arguments de la ligne de commande. Count() compte aussi le nom du'#10'   programme (comme DEV-COOLS) ; Get(0, s) donne le nom du programme. *)'#10#10,
    'IMPORT OBRTS;'#10#10'PROCEDURE Count*() : INTEGER;'#10'BEGIN'#10'  RETURN OBRTS.ArgCount() + 1'#10'END Count;'#10#10'PROCEDURE Get*(n : INTEGER; VAR s : ARRAY OF CHAR);'#10,
    'BEGIN'#10'  IF (n < 0) OR ~OBRTS.GetArg(n, s) THEN s[0] := 0X END'#10'END Get;'#10#10'PROCEDURE GetEnv*(name : ARRAY OF CHAR; VAR v : ARRAY OF CHAR) : BOOLEAN;'#10,
    'BEGIN'#10'  RETURN OBRTS.GetEnv(name, v)'#10'END GetEnv;'#10#10'END Args.'#10'%%MOD Bit'#10'MODULE Bit;'#10#10'(* Operations binaires sur 32 bits (INTEGER). *)'#10#10'IMPORT SYSTEM;'#10#10,
    'PROCEDURE And*(a, b : INTEGER) : INTEGER;'#10'BEGIN RETURN SYSTEM.BITAND(a, b) END And;'#10#10'PROCEDURE Or*(a, b : INTEGER) : INTEGER;'#10,
    'BEGIN RETURN SYSTEM.BITOR(a, b) END Or;'#10#10'PROCEDURE Xor*(a, b : INTEGER) : INTEGER;'#10'BEGIN RETURN SYSTEM.BITXOR(a, b) END Xor;'#10#10,
    'PROCEDURE Not*(a : INTEGER) : INTEGER;'#10'BEGIN RETURN -1 - a END Not;'#10#10'PROCEDURE Shl*(a, n : INTEGER) : INTEGER;'#10'BEGIN RETURN SYSTEM.SHL(a, n) END Shl;'#10,
    #10'PROCEDURE Shr*(a, n : INTEGER) : INTEGER;'#10'BEGIN RETURN SYSTEM.SHR(a, n) END Shr;'#10#10'PROCEDURE Test*(a, n : INTEGER) : INTEGER;'#10,
    'BEGIN RETURN SYSTEM.BITAND(SYSTEM.SHR(a, n), 1) END Test;'#10#10'PROCEDURE Set*(a, n : INTEGER) : INTEGER;'#10,
    'BEGIN RETURN SYSTEM.BITOR(a, SYSTEM.SHL(1, n)) END Set;'#10#10'PROCEDURE Clear*(a, n : INTEGER) : INTEGER;'#10,
    'BEGIN RETURN SYSTEM.BITAND(a, -1 - SYSTEM.SHL(1, n)) END Clear;'#10#10'END Bit.'#10'%%MOD Timer'#10'MODULE Timer;'#10#10'(* Temps en millisecondes et attente. *)'#10#10,
    'IMPORT SYSTEM, OBRTS;'#10#10'PROCEDURE Time*() : INTEGER;'#10'BEGIN'#10'  RETURN OBRTS.OsTicks()'#10'END Time;'#10#10'PROCEDURE Sleep*(ms : INTEGER);'#10'BEGIN'#10'  OBRTS.OutFlush;'#10,
    '  IF ms > 0 THEN OBRTS.OsSleep(ms) END'#10'END Sleep;'#10#10'PROCEDURE GetDate*(VAR y, m, d : INTEGER);'#10'VAR a, b, c, h, mi, s, ms : SYSTEM.CARD32;'#10'BEGIN'#10,
    '  OBRTS.OsDateTime(a, b, c, h, mi, s, ms);'#10'  y := a; m := b; d := c'#10'END GetDate;'#10#10'PROCEDURE GetTime*(VAR h, m, s : INTEGER);'#10,
    'VAR a, b, c, hh, mi, ss, ms : SYSTEM.CARD32;'#10'BEGIN'#10'  OBRTS.OsDateTime(a, b, c, hh, mi, ss, ms);'#10'  h := hh; m := mi; s := ss'#10'END GetTime;'#10#10'END Timer.'#10,
    '%%MOD Random'#10'MODULE Random;'#10#10'(* Generateur congruentiel 32 bits (constantes de Numerical Recipes),'#10,
    '   comme DEV-COOLS : Int(n) = (graine SHR 1) MOD n ; Real() dans [0, 1). *)'#10#10'IMPORT SYSTEM, OBRTS;'#10#10'VAR'#10'  seed : INTEGER;'#10#10,
    'PROCEDURE Init*(s : INTEGER);'#10'BEGIN'#10'  seed := s'#10'END Init;'#10#10'PROCEDURE Int*(n : INTEGER) : INTEGER;'#10'BEGIN'#10'  seed := seed * 1664525 + 1013904223;'#10,
    '  IF n <= 0 THEN RETURN 0 END;'#10'  RETURN SYSTEM.VAL(INTEGER, SYSTEM.VAL(SYSTEM.CARD32, SYSTEM.SHR(seed, 1)) MOD SYSTEM.VAL(SYSTEM.CARD32, n))'#10'END Int;'#10,
    #10'PROCEDURE Real*() : REAL;'#10'BEGIN'#10'  seed := seed * 1103515245 + 12345;'#10'  RETURN SHORT(FLT(SYSTEM.SHR(seed, 1)) / 2147483648.0)'#10'END Real;'#10#10'BEGIN'#10,
    '  seed := OBRTS.OsTicks()'#10'END Random.'#10'%%MOD Conv'#10'MODULE Conv;'#10#10'(* Conversions entre nombres et chaines. *)'#10#10'IMPORT SYSTEM, OBFMT;'#10#10,
    'PROCEDURE IntToString*(n : INTEGER; VAR s : ARRAY OF CHAR);'#10'BEGIN'#10'  OBFMT.IntToStr(n, s)'#10'END IntToString;'#10#10,
    'PROCEDURE HexToString*(n : INTEGER; VAR s : ARRAY OF CHAR);'#10'VAR i, d : INTEGER;'#10'BEGIN'#10'  IF LEN(s) < 9 THEN s[0] := 0X; RETURN END;'#10,
    '  FOR i := 7 TO 0 BY -1 DO'#10'    d := n MOD 16;'#10'    IF d < 10 THEN s[i] := CHR(ORD(''0'') + d) ELSE s[i] := CHR(ORD(''A'') + d - 10) END;'#10,
    '    n := SYSTEM.SHR(n, 4)'#10'  END;'#10'  s[8] := 0X'#10'END HexToString;'#10#10'(* ok = 1 si au moins un chiffre a ete lu, 0 sinon *)'#10,
    'PROCEDURE StringToInt*(s : ARRAY OF CHAR; VAR n, ok : INTEGER);'#10'VAR i : INTEGER; neg : BOOLEAN;'#10'BEGIN'#10'  i := 0; n := 0; ok := 0; neg := FALSE;'#10,
    '  WHILE (i < LEN(s)) & ((s[i] = '' '') OR (s[i] = 9X)) DO INC(i) END;'#10,
    '  IF (i < LEN(s)) & ((s[i] = ''-'') OR (s[i] = ''+'')) THEN neg := s[i] = ''-''; INC(i) END;'#10'  WHILE (i < LEN(s)) & (s[i] >= ''0'') & (s[i] <= ''9'') DO'#10,
    '    n := n * 10 + (ORD(s[i]) - ORD(''0''));'#10'    ok := 1;'#10'    INC(i)'#10'  END;'#10'  IF neg THEN n := -n END'#10'END StringToInt;'#10#10,
    'PROCEDURE RealToString*(x : LONGREAL; VAR s : ARRAY OF CHAR);'#10'BEGIN'#10'  OBFMT.RealToStr(x, s)'#10'END RealToString;'#10#10,
    'PROCEDURE FixToString*(x : LONGREAL; k : INTEGER; VAR s : ARRAY OF CHAR);'#10'BEGIN'#10'  OBFMT.RealToFix(x, k, s)'#10'END FixToString;'#10#10,
    'PROCEDURE StringToReal*(s : ARRAY OF CHAR; VAR x : LONGREAL; VAR ok : INTEGER);'#10'BEGIN'#10,
    '  IF OBFMT.StrToReal(s, x) THEN ok := 1 ELSE ok := 0; x := 0.0 END'#10'END StringToReal;'#10#10'END Conv.'#10'%%MOD Heap'#10'MODULE Heap;'#10#10,
    '(* Blocs de memoire du tas, adresses en INTEGER, mis a zero. *)'#10#10'IMPORT SYSTEM, OBRTS;'#10#10'PROCEDURE Alloc*(n : INTEGER) : INTEGER;'#10,
    'VAR p : SYSTEM.ADDRESS;'#10'BEGIN'#10'  IF n <= 0 THEN RETURN 0 END;'#10'  OBRTS.Allocate(p, n + 8);'#10'  IF p = NIL THEN RETURN 0 END;'#10'  OBRTS.Poke(p, n + 8);'#10,
    '  RETURN SYSTEM.VAL(INTEGER, p + 8)'#10'END Alloc;'#10#10'PROCEDURE Free*(a : INTEGER);'#10'VAR p : SYSTEM.ADDRESS;'#10'BEGIN'#10'  IF a = 0 THEN RETURN END;'#10,
    '  p := SYSTEM.VAL(SYSTEM.ADDRESS, a - 8);'#10'  OBRTS.Deallocate(p, OBRTS.Peek(p))'#10'END Free;'#10#10'END Heap.'#10'%%MOD DynLink'#10'MODULE DynLink;'#10#10,
    '(* Chargement dynamique de bibliotheques : DosLoadModule sous OS/2,'#10'   LoadLibraryA sous Windows ; sous MS-DOS, Load renvoie toujours 0. *)'#10#10,
    'IMPORT SYSTEM;'#10#10'#IF OS2'#10,
    'PROCEDURE DosLoadModule(err : SYSTEM.ADDRESS; n : INTEGER; name, ph : SYSTEM.ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosLoadModule'';'#10,
    'PROCEDURE DosQueryProcAddr(h, ord : INTEGER; name, pa : SYSTEM.ADDRESS) : INTEGER; EXTERNAL ''DOSCALLS.DosQueryProcAddr'';'#10,
    'PROCEDURE DosFreeModule(h : INTEGER) : INTEGER; EXTERNAL ''DOSCALLS.DosFreeModule'';'#10'#ELSIF WIN32'#10,
    'PROCEDURE LoadLibraryA(name : SYSTEM.ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.LoadLibraryA'';'#10,
    'PROCEDURE GetProcAddress(h : INTEGER; name : SYSTEM.ADDRESS) : INTEGER; EXTERNAL ''KERNEL32.GetProcAddress'';'#10,
    'PROCEDURE FreeLibrary(h : INTEGER) : INTEGER; EXTERNAL ''KERNEL32.FreeLibrary'';'#10'#END'#10#10'PROCEDURE ToZ(s : ARRAY OF CHAR; VAR z : ARRAY OF CHAR);'#10,
    'VAR i : INTEGER;'#10'BEGIN'#10'  i := 0;'#10'  WHILE (i < LEN(s)) & (s[i] # 0X) & (i < LEN(z) - 1) DO z[i] := s[i]; INC(i) END;'#10'  z[i] := 0X'#10'END ToZ;'#10#10,
    'PROCEDURE Load*(name : ARRAY OF CHAR) : INTEGER;'#10'VAR z : ARRAY 260 OF CHAR; err : ARRAY 64 OF CHAR; h, r, i, n : INTEGER;'#10'BEGIN'#10'  ToZ(name, z);'#10,
    '  h := 0;'#10'#IF OS2'#10'  (* OS/2 : nom du module sans l''extension .DLL *)'#10'  n := 0;'#10'  WHILE z[n] # 0X DO INC(n) END;'#10,
    '  IF (n > 4) & (z[n - 4] = ''.'') & (CAP(z[n - 3]) = ''D'') & (CAP(z[n - 2]) = ''L'') & (CAP(z[n - 1]) = ''L'') THEN z[n - 4] := 0X END;'#10,
    '  FOR i := 0 TO n - 1 DO z[i] := CAP(z[i]) END;'#10'  r := DosLoadModule(SYSTEM.ADR(err), 64, SYSTEM.ADR(z), SYSTEM.ADR(h));'#10'  IF r # 0 THEN h := 0 END;'#10,
    '#ELSIF WIN32'#10'  h := LoadLibraryA(SYSTEM.ADR(z));'#10'#END'#10'  RETURN h'#10'END Load;'#10#10'PROCEDURE GetProc*(h : INTEGER; name : ARRAY OF CHAR) : INTEGER;'#10,
    'VAR z : ARRAY 260 OF CHAR; a, r : INTEGER;'#10'BEGIN'#10'  IF h = 0 THEN RETURN 0 END;'#10'  ToZ(name, z);'#10'  a := 0;'#10'#IF OS2'#10,
    '  r := DosQueryProcAddr(h, 0, SYSTEM.ADR(z), SYSTEM.ADR(a));'#10'  IF r # 0 THEN a := 0 END;'#10'#ELSIF WIN32'#10'  a := GetProcAddress(h, SYSTEM.ADR(z));'#10'#END'#10,
    '  RETURN a'#10'END GetProc;'#10#10'PROCEDURE Free*(h : INTEGER);'#10'VAR r : INTEGER;'#10'BEGIN'#10'  IF h = 0 THEN RETURN END;'#10'#IF OS2'#10'  r := DosFreeModule(h);'#10,
    '#ELSIF WIN32'#10'  r := FreeLibrary(h);'#10'#END'#10'END Free;'#10#10'END DynLink.'#10'%%MOD Coroutines'#10'MODULE Coroutines;'#10#10,
    '(* Coroutines cooperatives (sur les primitives NEWPROCESS / TRANSFER du'#10'   support d''execution, sur les trois cibles). Les numeros sont des'#10,
    '   INTEGER. Une coroutine execute PROCEDURE (param : INTEGER) ; Body est'#10'   le corps generique de DEV-COOLS : il rend la main, en boucle, a la'#10,
    '   coroutine dont le numero est son parametre. *)'#10#10'IMPORT SYSTEM, OBRTS;'#10#10'CONST'#10'#IF DOS'#10'  WSSIZE = 8192;'#10'#ELSE'#10'  WSSIZE = 65536;'#10'#END'#10#10'TYPE'#10,
    '  Entry* = PROCEDURE (param : INTEGER);'#10'  Co = POINTER TO CoDesc;'#10'  CoDesc = RECORD'#10'    ctx : SYSTEM.ADDRESS;'#10'    entry : INTEGER;'#10,
    '    param : INTEGER;'#10'    ws : SYSTEM.ADDRESS'#10'  END;'#10#10'VAR'#10'  Body- : INTEGER;'#10'  cur, main : Co;'#10#10'PROCEDURE Switch*(h : INTEGER);'#10'VAR old, c : Co;'#10'BEGIN'#10,
    '  IF (h = 0) OR (cur = NIL) THEN RETURN END;'#10'  c := SYSTEM.VAL(Co, h);'#10'  old := cur;'#10'  IF c = old THEN RETURN END;'#10'  cur := c;'#10'  OBRTS.OutFlush;'#10,
    '  OBRTS.Transfer(old.ctx, c.ctx)'#10'END Switch;'#10#10'PROCEDURE BodyProc(param : INTEGER);'#10'BEGIN'#10'  LOOP Switch(param) END'#10'END BodyProc;'#10#10'PROCEDURE Start;'#10,
    'VAR c : Co; p : Entry;'#10'BEGIN'#10'  c := cur;'#10'  p := SYSTEM.VAL(Entry, c.entry);'#10'  p(c.param);'#10,
    '  (* fin du corps : retour definitif a la coroutine principale *)'#10'  LOOP Switch(SYSTEM.VAL(INTEGER, main)) END'#10'END Start;'#10#10,
    'PROCEDURE Init*() : INTEGER;'#10'BEGIN'#10'  IF main = NIL THEN'#10'    NEW(main);'#10'    cur := main'#10'  END;'#10'  RETURN SYSTEM.VAL(INTEGER, main)'#10'END Init;'#10#10,
    'PROCEDURE New*(entry, param : INTEGER) : INTEGER;'#10'VAR c : Co; h : INTEGER;'#10'BEGIN'#10'  IF main = NIL THEN h := Init() END;'#10,
    '  IF entry = 0 THEN RETURN 0 END;'#10'  NEW(c);'#10'  c.entry := entry;'#10'  c.param := param;'#10'  OBRTS.Allocate(c.ws, WSSIZE);'#10,
    '  IF c.ws = NIL THEN RETURN 0 END;'#10'  OBRTS.NewProcess(Start, c.ws, WSSIZE, c.ctx);'#10'  RETURN SYSTEM.VAL(INTEGER, c)'#10'END New;'#10#10,
    'PROCEDURE Delete*(h : INTEGER);'#10'VAR c : Co;'#10'BEGIN'#10'  IF h = 0 THEN RETURN END;'#10'  c := SYSTEM.VAL(Co, h);'#10'  IF (c = cur) OR (c = main) THEN RETURN END;'#10,
    '  IF c.ws # NIL THEN OBRTS.Deallocate(c.ws, WSSIZE) END;'#10'  c.ws := NIL'#10'END Delete;'#10#10'BEGIN'#10'  Body := SYSTEM.VAL(INTEGER, SYSTEM.ADR(BodyProc))'#10,
    'END Coroutines.'#10);

{ ==================================================================== }
{ Partie 8 - Modules : bibliotheque integree, fichiers, unites         }
{ ==================================================================== }
{ Un module importe (IMPORT M ou IMPORT A := M) est cherche : M.Obn    }
{ (ou .Ob, .Mod, .Obr) dans le repertoire du programme et les          }
{ repertoires /I: (avec les variantes 8.3 : 8 premiers caracteres du   }
{ nom, en majuscules ou minuscules), parmi les fichiers donnes sur la  }
{ ligne de commande, puis dans la bibliotheque integree (texte Oberon  }
{ en sections %%MOD Nom). Un module est traduit en entier (en-tete,    }
{ declarations, corps) a sa premiere importation : ses exportations    }
{ (marques * et -) sont alors connues. Importation circulaire :        }
{ erreur. Ordre d'initialisation : OBRTS, puis les modules dans        }
{ l'ordre des importations (parcours en profondeur), le module         }
{ principal (premier fichier) en dernier.                              }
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
  CmdFiles : LongInt;       { fichiers donnes sur la ligne de commande }
  CmdTok : Array[1..MAX_FILES] Of LongInt;

{ ---------------- bibliotheque integree ---------------- }

{ demande 367 : ligne %%MOD Nom (de St a I - 1, ligne LineNo) : nouvelle
  section, traitee a part (la chaine du nom prendrait ESI et EDI) ; le
  premier % est verifie par IndexLibrary, le second ici }
Procedure IndexLibSec(St, I, LineNo : LongInt); Register;
Var S : String; C : LongInt;
Begin
  If LibB.P^[St + 1] <> Ord('%') Then Exit;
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

Procedure IndexLibrary;
Var I, LineNo, St, N : LongInt; P : PByteArr;
Begin
  LibSecN := 0;
  I := 0; LineNo := 1;
  { demande 367 : texte et longueur dans des variables locales (registres) }
  P := LibB.P; N := LibB.Len;
  While I < N Do
  Begin
    St := I;
    { une ligne }
    While (I < N) And (P^[I] <> 10) Do I := I + 1;
    { %% (code 37) en tete d'une ligne de 7 caracteres au moins }
    If (I - St >= 7) And (P^[St] = 37) Then IndexLibSec(St, I, LineNo);
    I := I + 1;
    LineNo := LineNo + 1;
  End;
  SrcLines[0] := LineNo;
End;

Procedure LoadLibrary;
Var I : LongInt;
Begin
  BufInit(LibB);
  For I := 1 To OBLIB_COUNT Do BufMem(LibB, PByteArr(@OBLIB_LINES[I][1]), Length(OBLIB_LINES[I]));
  SrcName[0] := 'OBLIB';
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

{ fichier d'un module ; '' si introuvable. Extensions essayees : .Obn, .Ob,
  .Mod, .Obr (en majuscules, en minuscules, et sous la forme ecrite), noms
  complets puis 8.3 (8 premiers caracteres) }
Function SearchModFile(Name : LongInt) : String;
Var D, N, N8, R : String; I, K, J : LongInt; Bases : Array[1..6] Of String[64]; Exts : Array[1..12] Of String[8];
    Dup : Array[1..6] Of Boolean;
Begin
  SearchModFile := '';
  N := NameOf(Name);
  N8 := Copy(N, 1, 8);
  Bases[1] := N; Bases[2] := N8; Bases[3] := UpStr(N8); Bases[4] := LoStr(N8);
  Bases[5] := UpStr(N); Bases[6] := LoStr(N);
  Exts[1] := '.OBN'; Exts[2] := '.obn'; Exts[3] := '.Obn';
  Exts[4] := '.OB'; Exts[5] := '.ob'; Exts[6] := '.Ob';
  Exts[7] := '.MOD'; Exts[8] := '.mod'; Exts[9] := '.Mod';
  Exts[10] := '.OBR'; Exts[11] := '.obr'; Exts[12] := '.Obr';
  { demande 367 : une forme du nom egale a une forme precedente (OBRTS,
    OBRTS, OBRTS, obrts...) donnerait les memes chemins, deja essayes sans
    succes : elle est sautee (chaque essai ouvre un fichier) }
  For K := 1 To 6 Do
  Begin
    Dup[K] := False;
    For J := 1 To K - 1 Do If Bases[J] = Bases[K] Then Dup[K] := True;
  End;
  For I := 0 To Opt.IncCnt Do
  Begin
    If I = 0 Then D := MainDir
    Else
    Begin
      D := Opt.IncDirs[I];
      If (D <> '') And Not (D[Length(D)] In ['\', '/', ':']) Then
      Begin
        If (Pos('/', D) > 0) Or (Pos('/', MainDir) > 0) Or (Opt.Platform = PL_LINUX) Then D := D + '/' Else D := D + '\';
      End;
    End;
    For K := 1 To 6 Do
      If Not Dup[K] Then
        For J := 1 To 12 Do
          If TryPath(D + Bases[K] + Exts[J], R) Then Begin SearchModFile := R; Exit; End;
  End;
End;

{ en-tete d'un fichier : MODULE Nom ; Kind = 3 (module) ou 0 }
Procedure PeekHeader(T : LongInt; Var Kind, Name : LongInt);
Begin
  Kind := 0; Name := 0;
  If T < 0 Then Exit;
  If (TokK^[T] = K_MODULE) And (TokK^[T + 1] = T_ID) Then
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
    CurIsLib, UnitChecks : Boolean;
    PendHead, PendTail : PObj;
  End;

Procedure SaveParse(Var S : TParseState);
Begin
  S.TP := TP; S.CurUnit := CurUnit; S.DeclLev := DeclLev; S.CurModName := CurModName;
  S.InitN := InitN; S.ErrTok := ErrTok; S.CurScope := CurScope;
  S.CurIsLib := CurIsLib; S.UnitChecks := UnitChecks; S.PendHead := PendHead; S.PendTail := PendTail;
  InitN := 0; PendHead := Nil; PendTail := Nil;
End;

Procedure RestoreParse(Var S : TParseState);
Begin
  TP := S.TP; CurUnit := S.CurUnit; DeclLev := S.DeclLev; CurModName := S.CurModName;
  InitN := S.InitN; ErrTok := S.ErrTok; CurScope := S.CurScope;
  CurIsLib := S.CurIsLib; UnitChecks := S.UnitChecks; PendHead := S.PendHead; PendTail := S.PendTail;
End;

Procedure CompileModule(U : LongInt; Ln, Cl : LongInt); Forward;

Function IsSystemName(N : LongInt) : Boolean;
Begin
  IsSystemName := NameOf(N) = 'SYSTEM';
End;

{ IMPORT A, B := C, SYSTEM ; }
Procedure UnitImports(U : LongInt);
Var X, M, D, Ln, Cl, MLn, MCl : LongInt;
Begin
  If Not Accept(K_IMPORT) Then Exit;
  Repeat
    Ln := CurLn; Cl := CurCl;
    X := ExpectId;
    M := X; MLn := Ln; MCl := Cl;
    If Accept(T_ASSIGN) Then
    Begin
      MLn := CurLn; MCl := CurCl;
      M := ExpectId;
    End;
    If (X > 0) And (M > 0) Then
    Begin
      If IsSystemName(M) Then AliasIn(CurScope, X, SysMod, Ln, Cl, False)
      Else
      Begin
        D := UnitOf(M);
        CompileModule(D, MLn, MCl);
        AddDep(U, D);
        If Units[D]^.Obj <> Nil Then AliasIn(CurScope, X, Units[D]^.Obj, Ln, Cl, False);
      End;
    End;
  Until Not Accept(T_COMMA);
  Expect(T_SEMI);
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

{ corps d'un module : fonction d'initialisation }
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
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  Units[U]^.ElabFn := F;
End;

{ procedures declarees par ^ sans corps }
Procedure CheckDefined(U : LongInt);
Var O : PObj; T : PType;
Begin
  O := Units[U]^.Obj^.Scope^.First;
  While O <> Nil Do
  Begin
    If (O^.Kind = OB_PROC) And Not O^.Defined And O^.IsFwd Then
      ErrorAt(O^.Ln, O^.Cl, 'corps absent pour ''' + DispOf(O^.Name) + ''' (d' + #130 + 'claration ^)');
    O := O^.Next;
  End;
  T := RecList;
  While T <> Nil Do
  Begin
    If T^.OwnUnit = U Then
    Begin
      O := T^.Meths;
      While O <> Nil Do
      Begin
        If Not O^.Defined Then
          ErrorAt(O^.Ln, O^.Cl, 'corps absent pour ''' + DispOf(O^.Name) + ''' (d' + #130 + 'claration ^)');
        O := O^.MNext;
      End;
    End;
    T := T^.RecNext;
  End;
End;

{ compilation complete d'un module (a sa premiere importation) }
Procedure CompileModule(U : LongInt; Ln, Cl : LongInt);
Var S : TParseState; Path : String; K, N : LongInt; P : PUnit;
Begin
  P := Units[U];
  If P^.State = US_IMP Then
  Begin
    ErrorAt(Ln, Cl, 'importation circulaire du module ' + DispOf(P^.Name));
    Exit;
  End;
  If P^.State <> US_NONE Then Exit;
  UnitObj(U);
  If P^.ImpTok < 0 Then
  Begin
    Path := SearchModFile(P^.Name);
    If Path <> '' Then
    Begin
      P^.ImpTok := AddSource(Path);
      P^.ImpFile := SrcCnt;
    End
    Else
    Begin
      P^.ImpTok := LibSection(P^.Name, False);
      P^.ImpFile := 0;
      P^.IsLib := P^.ImpTok >= 0;
    End;
  End;
  If P^.ImpTok < 0 Then
  Begin
    ErrorAt(Ln, Cl, 'module introuvable : ' + DispOf(P^.Name) + ' (' + Copy(DispOf(P^.Name), 1, 8) + '.OBN)');
    P^.Obj^.IsFwd := True;   { module absent : pas d'erreurs en cascade }
    P^.State := US_IMPDONE;
    Exit;
  End;
  PeekHeader(P^.ImpTok, K, N);
  If (K <> 3) Or (N <> P^.Name) Then
  Begin
    ErrTokAt(P^.ImpTok, '''MODULE ' + DispOf(P^.Name) + ''' attendu');
    P^.State := US_IMPDONE;
    Exit;
  End;
  P^.State := US_IMP;
  SaveParse(S);
  If P^.ImpFile > 0 Then PrgSet(3, 40);
  TP := P^.ImpTok + 2;
  CurUnit := U;
  CurScope := P^.Obj^.Scope;
  If NameOf(P^.Name) = 'OBRTS' Then RtsScope := CurScope;
  DeclLev := 0;
  CurModName := P^.Name;
  CurIsLib := P^.ImpFile = 0;
  UnitChecks := Not NoChecks And Not CurIsLib;
  Expect(T_SEMI);
  UnitImports(U);
  ModuleBody(U);
  Expect(T_DOT);
  CheckDefined(U);
  If (P^.ImpFile > 0) And (TK <> T_EOF) Then Err('texte apr' + #138 + 's la fin du module');
  RestoreParse(S);
  P^.State := US_IMPDONE;
End;

{ module principal (premier fichier) }
Procedure CompileProgram(T0 : LongInt);
Var K, N, U : LongInt;
Begin
  PeekHeader(T0, K, N);
  U := UnitOf(N);
  MainUnit := U;
  Units[U]^.IsMain := True;
  Units[U]^.ImpTok := T0;
  Units[U]^.ImpFile := 1;
  CompileModule(U, 0, 0);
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
  R := FindUnit(NameId('OBRTS'));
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

{ tables des methodes des descripteurs produits }
Procedure EmitMethodTables;
Var T : PType; I, MT, O : LongInt; M : PObj;
Begin
  T := TDList;
  While T <> Nil Do
  Begin
    If T^.NMeth < 0 Then NumberMethods(T);
    If T^.NMeth > 0 Then
    Begin
      BufAlign(DataB, 4);
      MT := DataB.Len;
      For I := 0 To T^.NMeth - 1 Do
      Begin
        M := MethodImpl(T, I);
        If (M = Nil) Or (M^.Fn <= 0) Then BufD(DataB, 0)
        Else DataRef(FX_FUNC, M^.Fn);
      End;
      O := T^.TDOfs - 1;
      BufPutD(DataB, O + 8, MT);
      AddFix(True, O + 8, FX_DATA, MT);
    End;
    T := T^.TDNext;
  End;
End;

Procedure GenEntry;
Var I, Tab, V, K : LongInt; Saved : TGenCtx; Ofs : Array[0..MAX_FILES] Of LongInt; Nm : String;
Begin
  EmitMethodTables;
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

Procedure Compile;
Var I, K, N, U, R : LongInt; Nm : String;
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
  PpSyms := ';OBC;';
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
  InitUniverse;
  BackendInit;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  LoadLibrary;
  { lecture des fichiers de la ligne de commande }
  CmdFiles := SrcCnt;
  For I := 1 To CmdFiles Do
  Begin
    CmdTok[I] := -1;
    Nm := SrcName[I];
    If Not FileExists(Nm) Then
    Begin
      ErrorNoPos('fichier source introuvable : ' + Nm);
      Continue;
    End;
    CmdTok[I] := LexFile(Nm, I);
  End;
  StepDone('lecture');
  If ErrCnt > 0 Then FailNow;
  PrgSet(2, 20);
  For I := 1 To CmdFiles Do
  Begin
    PeekHeader(CmdTok[I], K, N);
    If K <> 3 Then
    Begin
      ErrorAt(TokLn^[CmdTok[I]], TokCl^[CmdTok[I]], '''MODULE Nom;'' attendu');
      Continue;
    End;
    If I > 1 Then
    Begin
      U := UnitOf(N);
      If Units[U]^.ImpTok >= 0 Then
        ErrorAt(TokLn^[CmdTok[I]], TokCl^[CmdTok[I]], 'module ' + DispOf(N) + ' donn' + #130 + ' deux fois');
      Units[U]^.ImpTok := CmdTok[I];
      Units[U]^.ImpFile := I;
    End;
  End;
  If ErrCnt > 0 Then FailNow;
  { support d'execution }
  R := UnitOf(NameId('OBRTS'));
  CompileModule(R, 0, 0);
  If (Units[R]^.Obj = Nil) Or (RtsScope = Nil) Then Fatal('biblioth' + #138 + 'que : OBRTS absent');
  CurPosOfs := RtsVarOfs('CurPos');
  StackLoOfs := RtsVarOfs('StackLo');
  If LibErrors > 0 Then FailNow;
  { module principal et ses importations }
  PrgSet(3, 30);
  CompileProgram(CmdTok[1]);
  { modules donnes sur la ligne de commande mais pas importes }
  For I := 1 To UnitCnt Do
    If (Units[I]^.State = US_NONE) And (Units[I]^.ImpTok >= 0) And (Units[I]^.ImpFile > 0) Then
    Begin
      CompileModule(I, 0, 0);
      AddDep(MainUnit, I);
    End;
  StepDone('code');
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions, ' + IStr(UnitCnt) + ' modules');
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
  HelpLine('Usage : OBERONC [options] fichier.obn [autres modules .obn]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des modules import' + #130 + 's, r' + #130 + 'p' + #130 + 'table, ou /I:A;B');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (indices, NIL, gardes, ASSERT...)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZOBC.PRG (Oberon Developer)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Modules : r' + #130 + 'pertoire du source, puis /I: ; Nom.OBN (ou .OB, .MOD, .OBR, et 8.3).');
  HelpLine('Biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e : SYSTEM, Out, In, Files, Math, MathL, Strings, Input,');
  HelpLine('Args, Err, Timer, Random, Conv, Bit, Heap, DynLink, Coroutines (et OBRTS).');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('OBERONC ' + OBC_VERSION + ' - compilateur Oberon pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('OBERONC: erreur: ' + S);
  OutLine('OBERONC /? pour l''aide');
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
  If Opt.Version Then Begin OutLine('OBERONC ' + OBC_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
