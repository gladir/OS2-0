{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CPPC - Compilateur C++ (C++98/03 et apports de C++11)
                pour OS/2 (LX), Windows (PE) et MS-DOS (MZ 8086), avec
                les bibliotheques C et C++ integrees.
}

{ CPPC - compilateur C++ d'OS2-Zero
  ==================================

  Origine : les compilateurs C/C++ du depot DEV-COOLS de l'auteur
  (CPP86.PAS : C++ vers 8086, CCW32.PAS : C pour Win32, CC8086.PAS : C
  pour MS-DOS). CPPC en reprend l'idee d'un compilateur complet en un seul
  fichier, mais le frontal C++ a ete reecrit pour couvrir un sous-ensemble
  bien plus large du langage, et l'arriere (representation intermediaire a
  pile, generateurs 80386 et 8086, ecrivains LX, PE et MZ) est celui des
  autres compilateurs d'OS2-Zero (MODULA2C, OBERONC...). Tout est dans ce
  fichier : preprocesseur, analyseur, semantique, generation de code,
  editeur de liens, et les bibliotheques C et C++ (en source C++, dans la
  table CPPLIB_LINES, compilees a la demande).

  Usage
  -----
    CPPC [options] programme.cpp [autres.cpp ...]
      /T:OS2         executable LX 32 bits (OS/2 2.x et plus, OS2-Zero),
                     n'importe que DOSCALLS.DLL (par ordinal) ; defaut
      /T:WIN         executable PE 32 bits console (Windows, OS2-Zero),
                     n'importe que KERNEL32.DLL
      /T:DOS         executable MZ 8086 (MS-DOS 2 et plus) : pointeurs
                     segment:decalage de 32 bits, objets de 64 Ko au plus,
                     tas pris a DOS par paragraphes
      /O:fichier     nom de l'executable (defaut : nom du premier source,
                     extension .EXE)
      /I:rep[;rep]   repertoires des #include "..." (repetable)
      /D:NOM[=val]   definit une macro (repetable)
      /E             preprocesseur seulement, sur la sortie standard
      /SYNTAX        analyse complete sans produire d'executable
      /ERRLIMIT:n    arret apres n erreurs (defaut 100)
      /FULLPATHS     chemins complets dans les messages
      /NOLOGO        sans la ligne de titre
      /NOWARN        sans avertissements
      /NOCHECKS      sans controles a l'execution (pointeur nul...)
      /STACK:octets  taille de la pile (defaut 1 Mo ; 65520 au plus sous DOS)
      /PRG           progression dans la memoire partagee
                     \SHAREMEM\ZCPPC.PRG (lue par C++ Developer)
      /V, /TIME      details et duree des etapes
      /MAP, /LIST    (caches) carte nom.MAP ; listage nom.LST (IR et code)
      /?, /H         aide
    Plusieurs sources sont des unites de traduction liees ensemble
    (fonctions et variables globales partagees, inline et templates
    fusionnes). Extensions .CPP .CC .CXX .C (un .C est compile en C++),
    en-tetes .H .HPP. Les options s'ecrivent aussi avec '-'.

  Messages et codes de sortie
  ---------------------------
    fichier.cpp(ligne,colonne): erreur: message
    fichier.cpp(ligne,colonne): avertissement: message
    CPPC: erreur: message            (sans position : fichier, edition)
    CPPLIB(ligne,colonne): erreur: ...  (dans une bibliotheque integree)
    Bilan : "Compilation reussie|echouee : n erreur(s), m avertissement(s)"
    Code de sortie : 0 reussite, 1 erreurs de compilation, 2 usage.

  Memoire partagee de /PRG (\SHAREMEM\ZCPPC.PRG, mots de 32 bits)
  ---------------------------------------------------------------
    +0 signature 5053435Ah ; +4 etape (0 debut, 1 lecture, 2 syntaxe,
    3 semantique, 4 code, 5 bibliotheque, 6 ecriture, 7 reussi,
    8 erreurs) ; +8 ligne ; +12 total des lignes ; +16 pourcentage ;
    +20 erreurs ; +24 avertissements ; +28 fichier n ; +32 sur m ;
    +36 compteur ; +40 nom du fichier en ASCIIZ.

  Langage pris en charge
  ----------------------
    Preprocesseur complet : #include "..." et <...>, #define objet et
    fonction (#, ##, __VA_ARGS__), #undef, #if/#elif/#else/#endif avec
    defined, #ifdef/#ifndef, #error, #warning, #line, #pragma once (les
    autres #pragma sont ignores) ; __FILE__, __LINE__, __DATE__, __TIME__,
    __cplusplus (201103), __CPPC__, et __OS2__, __WIN32__/_WIN32 ou
    __MSDOS__ selon la cible.
    Types : bool, char, signed/unsigned char, wchar_t, char16_t, char32_t,
    short, int, long (32 bits), long long (64 bits), float, double, long
    double (= double), pointeurs, references, references rvalue (&&),
    tableaux, fonctions, enum et enum class (type sous-jacent), struct,
    class, union (et unions anonymes), typedef, using alias, auto,
    decltype, nullptr_t ; const, volatile, mutable.
    Classes : membres, fonctions membres const, static (donnees et
    fonctions), constructeurs (liste d'initialisation, delegation,
    explicit, = default, = delete), initialiseurs de membres (C++11),
    destructeurs, constructeurs de copie et de deplacement, operateurs
    d'affectation implicites, heritage simple et multiple (public,
    protected, private), fonctions virtuelles et virtuelles pures, classes
    abstraites, override et final, friend, surcharge de tous les
    operateurs (y compris (), [], ->, new/delete de classe, conversions
    et explicit operator bool), classes imbriquees et locales.
    RTTI : typeid, type_info (name, ==, before), dynamic_cast (pointeurs et
    references, y compris vers une base soeur), static_cast, const_cast,
    reinterpret_cast, conversions fonctionnelles.
    Templates : de fonctions et de classes, parametres type, valeur et
    template, arguments par defaut, deduction (y compris depuis un nom de
    fonction), specialisations explicites et partielles, membres
    templates, using alias templates, instanciation a la demande, SFINAE
    sur la declaration (type de retour, parametres) ; typename, template
    dans les noms dependants ; recherche dependante des arguments (ADL).
    C++11 : auto, decltype, type de retour en suffixe (-> decltype(...)),
    for sur intervalle, lambdas (captures par valeur, par reference, [=],
    [&], this, mutable), listes d'initialisation et std::initializer_list,
    initialisation uniforme, nullptr, constexpr (variables et fonctions
    evaluees comme constantes quand c'est possible), static_assert,
    enum class, noexcept (specification ignoree), override, final,
    = default, = delete, references rvalue et std::move/std::forward,
    litteraux bruts R"(...)", long long, alignof, char16_t/char32_t.
    Exceptions : try/catch/throw, throw; (relance), catch (...), blocs
    try de fonction (constructeurs compris), destruction des objets
    automatiques pendant la remontee, std::terminate, exceptions de
    bibliotheque (bad_alloc, bad_cast, out_of_range...).
    Instructions : if, switch, while, do, for, break, continue, return,
    goto et etiquettes, blocs, declarations dans if/for/while.
    Fonctions : surcharge (rangs exacts de C++ : exact, promotion,
    conversion, conversion par l'utilisateur, ellipse), arguments par
    defaut, inline, fonctions variadiques C (va_list, va_arg), pointeurs
    de fonctions, espaces de noms (imbriques, anonymes, alias, using),
    extern "C", new/delete (et [], placement, nothrow).
    Controles a l'execution (sauf /NOCHECKS) : pointeur nul
    dereference, debordement de pile, division par zero, memoire epuisee
    (std::bad_alloc).

  Limites connues
  ---------------
    Pas de templates variadiques (la bibliotheque offre des surcharges de
    0 a 4 arguments : emplace_back, make_unique, make_shared, function),
    pas de lambdas generiques (auto en parametre), pas de templates de
    variables, pas de pointeurs de membres (.* et ->*), pas de C++14/17
    (liaisons structurees, if constexpr, string_view...). Le controle
    d'acces (private/protected) n'est pas verifie. Heritage virtuel traite
    comme non virtuel. Les champs de bits occupent leur type entier. Les
    constructeurs herites (using Base::Base) sont ignores. Pas d'optimisation
    de la valeur de retour nommee (NRVO) : un objet rendu est copie ou
    deplace. Les membres templates d'un template de classe definis hors de
    la classe sont ignores (les definir dans la classe). Les arguments
    sont evalues de gauche a droite. goto ne detruit pas les objets dont
    il sort. noexcept(expr) vaut false. long double = double. Pas de flux
    larges (wcout, wstring) ni de locale.

  Bibliotheques integrees (en-tetes)
  ----------------------------------
    C : cstdio/stdio.h (printf, scanf et familles, fichiers FILE, fopen,
    freopen, fread, fwrite, fseek...), cstdlib/stdlib.h (malloc, free,
    qsort, bsearch, atoi, strtol, strtod, rand, exit, atexit, getenv,
    system...), cstring/string.h/memory.h/strings.h, cctype/ctype.h,
    cmath/math.h (fonctions de C99 comprises), ctime/time.h, cassert,
    climits, cfloat, cstddef, cstdint/cinttypes, cstdarg, csetjmp
    (setjmp, longjmp), csignal, cerrno, ciso646, cstdbool, clocale,
    cwchar, cwctype, ccomplex (vides).
    C++ : iostream, istream, ostream, ios, iosfwd, streambuf, iomanip,
    sstream, strstream, fstream, string, vector, list, forward_list,
    deque, stack, queue (et priority_queue), map, set (et multimap,
    multiset), unordered_map, unordered_set (arbres ordonnes), array,
    utility (pair, move, forward, swap), initializer_list, type_traits,
    iterator, algorithm, numeric, functional (function, foncteurs, ref,
    bind1st/bind2nd), memory (unique_ptr, shared_ptr, weak_ptr,
    make_unique, make_shared, auto_ptr), limits (numeric_limits),
    exception, stdexcept, new, typeinfo ; les noms en .h historiques
    (iostream.h, fstream.h) sont acceptes. Les programmes sans #include
    qui utilisent cout, cin, endl, string... (style des exemples de
    DEV-COOLS) compilent aussi : les noms de std sont cherches en dernier
    recours.

  Organisation du source
  ----------------------
    1. Utilitaires, messages, table des en-tetes integres (CPPLIB_LINES)
    2. Analyseur lexical et preprocesseur
    3. Representation intermediaire (IR a pile) et arriere : 80386 (LX,
       PE, ELF pour les essais) et 8086 (MZ), editeur de liens, routines
       d'execution (exceptions, tas, conversions flottantes)
    4. Types, portees, symboles
    5. Analyse des declarations, des classes et des templates
    6. Semantique des expressions (surcharge, conversions)
    7. Generation de l'IR : expressions, instructions, classes
       (constructeurs, destructeurs, tables virtuelles, RTTI)
    8. Programme principal : options, unites, edition, progression
}

Program CPPC;

{$R-,S-,I-}
{$IFDEF FPC}{$MODE TP}{$H-}{$ENDIF}
{$M 16777216}

Uses Dos;

{ Partie 1 - Constantes, types de base et utilitaires                  }
{ ==================================================================== }

Const
  CPPC_VERSION = '1.0';
  CPPC_DATE   = '2026';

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
    DefCnt, UndefCnt : LongInt;
    Defs : Array[1..64] Of String[127];
    Undefs : Array[1..32] Of String[63];
    PreOnly : Boolean;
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
  PrgMem : PLongArr;         { \SHAREMEM\ZCPPC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZCPPC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'CPPC'; Exit; End;
  If F = 0 Then N := 'CPPLIB' Else N := SrcName[F];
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
    OutLine('CPPC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('CPPC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('CPPC: erreur: ' + Msg);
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
  OutLine('CPPC: erreur: erreur interne : ' + Msg);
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
{ Bibliotheque integree : en-tetes C et C++ (texte C++, 6200 lignes)      }
{ Chaque en-tete commence par une ligne "%%HEADER nom ..." ; le code   }
{ d'une fonction n'est traduit que si le programme l'utilise.         }
{ ==================================================================== }

Const
  CPPLIB_COUNT = 1544;
  CPPLIB_LINES : Array[1..CPPLIB_COUNT] Of String[240] = (
    '%%HEADER __cppc.h'#10'// Support d''execution de CPPC : couche du systeme (DOSCALLS sous OS/2,'#10'// KERNEL32 sous Windows, INT 21h sous MS-DOS, appels Linux pour les'#10,
    '// essais), tas, arguments, sortie du programme, exceptions, RTTI et'#10'// routines appelees par le code produit. Inclus avant chaque unite.'#10'#ifndef __CPPC_H'#10'#define __CPPC_H'#10,
    'typedef unsigned int size_t;'#10'typedef int ptrdiff_t;'#10'typedef int intptr_t;'#10'typedef unsigned int uintptr_t;'#10'#define NULL 0'#10'#define __CPPC_EXIT_TERMINATE 3'#10#10'extern "C" {'#10,
    '__intrinsic("PEEK") int __peek(const void* a);'#10'__intrinsic("POKE") void __poke(void* a, int v);'#10'__intrinsic("PEEKW") unsigned __peekw(const void* a);'#10,
    '__intrinsic("POKEW") void __pokew(void* a, unsigned v);'#10'__intrinsic("PEEKB") unsigned __peekb(const void* a);'#10'__intrinsic("POKEB") void __pokeb(void* a, unsigned v);'#10,
    '__intrinsic("MEMMOVE") void __memmove(void* d, const void* s, size_t n);'#10'__intrinsic("MEMSET") void __memset(void* d, int v, size_t n);'#10'__intrinsic("ALLOC") void* __alloc(size_t n);'#10,
    '__intrinsic("THROWRAW") void __throwraw(void* e);'#10'__intrinsic("STARTUPINFO") void* __startup(int i);'#10'__intrinsic("SETHEAP") void __setheap(void* p, void* e);'#10,
    '__intrinsic("SQRT") double __fsqrt(double x);'#10'__intrinsic("SIN") double __fsin(double x);'#10'__intrinsic("COS") double __fcos(double x);'#10'__intrinsic("TAN") double __ftan(double x);'#10,
    '__intrinsic("ATAN") double __fatan(double x);'#10'__intrinsic("ATAN2") double __fatan2(double y, double x);'#10'__intrinsic("EXP") double __fexp(double x);'#10'__intrinsic("LOG") double __flog(double x);'#10,
    '__intrinsic("FLOOR") double __ffloor(double x);'#10'__intrinsic("CEILING") double __fceil(double x);'#10'__intrinsic("TRUNCATE") double __ftrunc(double x);'#10'__intrinsic("ROUNDEVEN") double __frint(double x);'#10,
    '__intrinsic("FABS") double __ffabs(double x);'#10'__intrinsic("ISNAN") int __fisnan(double x);'#10'__intrinsic("FMOD") double __ffmod(double x, double y);'#10'#if defined(__linux__)'#10,
    '__intrinsic("SYSCALL") int __syscall(int n, int a, int b, int c);'#10'#endif'#10'#if defined(__MSDOS__)'#10'__intrinsic("INTR") void __intr(int no, void* regs);'#10'#endif'#10#10'#if defined(_WIN32)'#10,
    '__import("KERNEL32", 1) int GetStdHandle(int n);'#10'__import("KERNEL32", 1) int WriteFile(int h, const void* b, int n, int* pw, void* ov);'#10,
    '__import("KERNEL32", 1) int ReadFile(int h, void* b, int n, int* pr, void* ov);'#10,
    '__import("KERNEL32", 1) int CreateFileA(const char* nm, unsigned acc, unsigned sh, void* sec, unsigned disp, unsigned fl, void* t);'#10'__import("KERNEL32", 1) int CloseHandle(int h);'#10,
    '__import("KERNEL32", 1) int DeleteFileA(const char* nm);'#10'__import("KERNEL32", 1) int MoveFileA(const char* a, const char* b);'#10'__import("KERNEL32", 1) int GetFileAttributesA(const char* nm);'#10,
    '__import("KERNEL32", 1) int SetFilePointer(int h, int lo, int* phi, int m);'#10'__import("KERNEL32", 1) int GetProcessHeap();'#10'__import("KERNEL32", 1) void* HeapAlloc(int h, int f, unsigned n);'#10,
    '__import("KERNEL32", 1) void ExitProcess(int c);'#10'__import("KERNEL32", 1) unsigned GetTickCount();'#10'__import("KERNEL32", 1) void Sleep(unsigned ms);'#10'__import("KERNEL32", 1) void GetLocalTime(void* p);'#10,
    '__import("KERNEL32", 1) char* GetCommandLineA();'#10'__import("KERNEL32", 1) unsigned GetEnvironmentVariableA(const char* nm, char* b, unsigned n);'#10,
    '__import("KERNEL32", 1) int GetConsoleMode(int h, int* pm);'#10'#endif'#10'#if defined(__OS2__)'#10'__import("DOSCALLS", 0) int DosWrite(int h, const void* b, int n, int* pa);'#10,
    '__import("DOSCALLS", 0) int DosRead(int h, void* b, int n, int* pa);'#10,
    '__import("DOSCALLS", 0) int DosOpen(const char* nm, int* ph, int* pact, unsigned sz, unsigned attr, unsigned fl, unsigned mode, void* ea);'#10'__import("DOSCALLS", 0) int DosClose(int h);'#10,
    '__import("DOSCALLS", 0) int DosDelete(const char* nm);'#10'__import("DOSCALLS", 0) int DosMove(const char* a, const char* b);'#10,
    '__import("DOSCALLS", 0) int DosQueryPathInfo(const char* nm, int lvl, void* b, int cb);'#10'__import("DOSCALLS", 0) int DosSetFilePtr(int h, int ofs, int m, int* pa);'#10,
    '__import("DOSCALLS", 0) int DosAllocMem(void** pp, unsigned cb, unsigned fl);'#10'__import("DOSCALLS", 0) int DosExit(int act, int code);'#10'__import("DOSCALLS", 0) int DosSleep(unsigned ms);'#10,
    '__import("DOSCALLS", 0) int DosGetDateTime(void* p);'#10'__import("DOSCALLS", 0) int DosQuerySysInfo(unsigned a, unsigned b, void* buf, unsigned cb);'#10,
    '__import("DOSCALLS", 0) int DosScanEnv(const char* nm, char** pv);'#10'__import("DOSCALLS", 0) int DosQueryHType(int h, int* pt, int* pa);'#10'#endif'#10#10'int __os_error = 0;'#10,
    'int __os_hin = 0, __os_hout = 1, __os_herr = 2;'#10#10'#if defined(__MSDOS__)'#10'unsigned short __os_regs[16];'#10'// AX BX CX DX SI DI DS ES drapeaux'#10,
    'void __os_setregs(unsigned ax, unsigned bx, unsigned cx, unsigned dx)'#10'{'#10'  __os_regs[0] = ax; __os_regs[1] = bx; __os_regs[2] = cx; __os_regs[3] = dx;'#10'  __os_regs[4] = 0; __os_regs[5] = 0;'#10,
    '  unsigned ds = ((unsigned)(void*)__os_regs) >> 16;'#10'  __os_regs[6] = ds; __os_regs[7] = ds;'#10'}'#10'void __os_setptr(int ko, int ks, const void* p)'#10'{'#10'  __os_regs[ko] = (unsigned)p & 0xFFFF;'#10,
    '  __os_regs[ks] = (unsigned)p >> 16;'#10'}'#10'int __os_int(int no)'#10'{'#10'  __intr(no, __os_regs);'#10'  return (__os_regs[8] & 1) == 0;'#10'}'#10'int __os_dos(unsigned ax, unsigned bx, unsigned cx, const void* p)'#10'{'#10,
    '  __os_setregs(ax, bx, cx, 0);'#10'  __os_setptr(3, 6, p);'#10'  int ok = __os_int(0x21);'#10'  __os_error = ok ? 0 : __os_regs[0];'#10'  return ok;'#10'}'#10'#endif'#10#10'int __os_write(int fd, const void* a, int n)'#10'{'#10,
    '#if defined(__linux__)'#10'  return __syscall(4, fd, (int)a, n);'#10'#elif defined(__OS2__)'#10'  int w = 0;'#10'  __os_error = DosWrite(fd, a, n, &w);'#10'  if (__os_error) return -1;'#10'  return w;'#10'#elif defined(_WIN32)'#10,
    '  int h = fd, w = 0;'#10'  if (fd == 0) h = __os_hin; else if (fd == 1) h = __os_hout; else if (fd == 2) h = __os_herr;'#10'  if (WriteFile(h, a, n, &w, 0) == 0) { __os_error = 5; return -1; }'#10'  return w;'#10,
    '#else'#10'  if (!__os_dos(0x4000, fd, n, a)) return -1;'#10'  return __os_regs[0];'#10'#endif'#10'}'#10#10'int __os_read(int fd, void* a, int n)'#10'{'#10'#if defined(__linux__)'#10'  return __syscall(3, fd, (int)a, n);'#10,
    '#elif defined(__OS2__)'#10'  int r = 0;'#10'  __os_error = DosRead(fd, a, n, &r);'#10'  if (__os_error) return -1;'#10'  return r;'#10'#elif defined(_WIN32)'#10'  int h = fd, r = 0;'#10,
    '  if (fd == 0) h = __os_hin; else if (fd == 1) h = __os_hout; else if (fd == 2) h = __os_herr;'#10'  if (ReadFile(h, a, n, &r, 0) == 0) { __os_error = 5; return -1; }'#10'  return r;'#10'#else'#10,
    '  if (!__os_dos(0x3F00, fd, n, a)) return -1;'#10'  return __os_regs[0];'#10'#endif'#10'}'#10#10'int __os_seek(int fd, int ofs, int origin)'#10'{'#10'#if defined(__linux__)'#10'  return __syscall(19, fd, ofs, origin);'#10,
    '#elif defined(__OS2__)'#10'  int r = 0;'#10'  if (DosSetFilePtr(fd, ofs, origin, &r) != 0) return -1;'#10'  return r;'#10'#elif defined(_WIN32)'#10'  return SetFilePointer(fd, ofs, 0, origin);'#10'#else'#10,
    '  __os_setregs(0x4200 + origin, fd, (unsigned)ofs >> 16, (unsigned)ofs & 0xFFFF);'#10'  if (!__os_int(0x21)) return -1;'#10'  return (int)(((unsigned)__os_regs[3] << 16) | __os_regs[0]);'#10'#endif'#10'}'#10#10,
    '// mode : 0 lecture, 1 creation, 2 ajout, 3 lecture et ecriture, 4 lecture et ecriture (creation)'#10'int __os_open(const char* z, int mode)'#10'{'#10'#if defined(__linux__)'#10'  int fl;'#10,
    '  if (mode == 0) fl = 0; else if (mode == 1) fl = 0x241; else if (mode == 2) fl = 0x441; else if (mode == 3) fl = 2; else fl = 0x42;'#10'  int h = __syscall(5, (int)z, fl, 420);'#10,
    '  if (h < 0) { __os_error = -h; return -1; }'#10'  return h;'#10'#elif defined(__OS2__)'#10'  unsigned fl, acc;'#10'  if (mode == 0) { fl = 1; acc = 0x40; }'#10'  else if (mode == 1) { fl = 0x12; acc = 0x41; }'#10,
    '  else if (mode == 2) { fl = 0x11; acc = 0x41; }'#10'  else if (mode == 3) { fl = 0x01; acc = 0x42; }'#10'  else { fl = 0x11; acc = 0x42; }'#10'  int h = 0, act = 0;'#10,
    '  __os_error = DosOpen(z, &h, &act, 0, 0, fl, acc, 0);'#10'  if (__os_error) return -1;'#10'  if (mode == 2) DosSetFilePtr(h, 0, 2, &act);'#10'  return h;'#10'#elif defined(_WIN32)'#10'  unsigned acc, fl;'#10,
    '  if (mode == 0) { acc = 0x80000000; fl = 3; }'#10'  else if (mode == 1) { acc = 0x40000000; fl = 2; }'#10'  else if (mode == 2) { acc = 0x40000000; fl = 4; }'#10,
    '  else if (mode == 3) { acc = 0xC0000000; fl = 3; }'#10'  else { acc = 0xC0000000; fl = 4; }'#10'  int h = CreateFileA(z, acc, 3, 0, fl, 0x80, 0);'#10'  if (h == -1) { __os_error = 2; return -1; }'#10,
    '  if (mode == 2) SetFilePointer(h, 0, 0, 2);'#10'  return h;'#10'#else'#10'  int ok;'#10'  if (mode == 0) ok = __os_dos(0x3D00, 0, 0, z);'#10'  else if (mode == 1) ok = __os_dos(0x3C00, 0, 0, z);'#10,
    '  else if (mode == 3) ok = __os_dos(0x3D02, 0, 0, z);'#10'  else {'#10'    ok = __os_dos(mode == 2 ? 0x3D01 : 0x3D02, 0, 0, z);'#10'    if (!ok) ok = __os_dos(0x3C00, 0, 0, z);'#10'  }'#10'  if (!ok) return -1;'#10,
    '  int h = __os_regs[0];'#10'  if (mode == 2) __os_seek(h, 0, 2);'#10'  return h;'#10'#endif'#10'}'#10#10'void __os_close(int fd)'#10'{'#10'#if defined(__linux__)'#10'  __syscall(6, fd, 0, 0);'#10'#elif defined(__OS2__)'#10'  DosClose(fd);'#10,
    '#elif defined(_WIN32)'#10'  CloseHandle(fd);'#10'#else'#10'  __os_dos(0x3E00, fd, 0, 0);'#10'#endif'#10'}'#10#10'int __os_delete(const char* z)'#10'{'#10'#if defined(__linux__)'#10'  return __syscall(10, (int)z, 0, 0) == 0;'#10,
    '#elif defined(__OS2__)'#10'  return DosDelete(z) == 0;'#10'#elif defined(_WIN32)'#10'  return DeleteFileA(z) != 0;'#10'#else'#10'  return __os_dos(0x4100, 0, 0, z);'#10'#endif'#10'}'#10#10,
    'int __os_rename(const char* a, const char* b)'#10'{'#10'#if defined(__linux__)'#10'  return __syscall(38, (int)a, (int)b, 0) == 0;'#10'#elif defined(__OS2__)'#10'  return DosMove(a, b) == 0;'#10'#elif defined(_WIN32)'#10,
    '  return MoveFileA(a, b) != 0;'#10'#else'#10'  __os_setregs(0x5600, 0, 0, 0);'#10'  __os_setptr(3, 6, a);'#10'  __os_setptr(5, 7, b);'#10'  return __os_int(0x21);'#10'#endif'#10'}'#10#10'int __os_exists(const char* z)'#10'{'#10,
    '#if defined(__linux__)'#10'  return __syscall(33, (int)z, 0, 0) == 0;'#10'#elif defined(__OS2__)'#10'  char buf[32];'#10'  return DosQueryPathInfo(z, 1, buf, 24) == 0;'#10'#elif defined(_WIN32)'#10,
    '  return GetFileAttributesA(z) != -1;'#10'#else'#10'  return __os_dos(0x4300, 0, 0, z);'#10'#endif'#10'}'#10#10'void* __os_alloc(unsigned n)'#10'{'#10'#if defined(__linux__)'#10'  int p = __syscall(45, 0, 0, 0);'#10,
    '  int q = __syscall(45, p + (int)n, 0, 0);'#10'  if (q < p + (int)n) return 0;'#10'  return (void*)p;'#10'#elif defined(__OS2__)'#10'  void* p = 0;'#10'  if (DosAllocMem(&p, n, 0x13) != 0) return 0;'#10'  return p;'#10,
    '#elif defined(_WIN32)'#10'  return HeapAlloc(GetProcessHeap(), 8, n);'#10'#else'#10'  return 0;'#10'#endif'#10'}'#10#10'void __os_exit(int code)'#10'{'#10'#if defined(__linux__)'#10'  __syscall(1, code, 0, 0);'#10'#elif defined(__OS2__)'#10,
    '  DosExit(1, code);'#10'#elif defined(_WIN32)'#10'  ExitProcess(code);'#10'#else'#10'  __os_setregs(0x4C00 + (code & 255), 0, 0, 0);'#10'  __os_int(0x21);'#10'#endif'#10'}'#10#10'unsigned __os_ticks()'#10'{'#10'#if defined(__linux__)'#10,
    '  int tv[2];'#10'  __syscall(78, (int)tv, 0, 0);'#10'  return (unsigned)tv[0] * 1000 + (unsigned)tv[1] / 1000;'#10'#elif defined(__OS2__)'#10'  unsigned t = 0;'#10'  DosQuerySysInfo(14, 14, &t, 4);'#10'  return t;'#10,
    '#elif defined(_WIN32)'#10'  return GetTickCount();'#10'#else'#10'  return (unsigned)__peek((void*)0x0040006C) * 55;'#10'#endif'#10'}'#10#10'void __os_sleep(unsigned ms)'#10'{'#10'  if (ms == 0) return;'#10'#if defined(__linux__)'#10,
    '  int ts[2];'#10'  ts[0] = ms / 1000; ts[1] = (ms % 1000) * 1000000;'#10'  __syscall(162, (int)ts, 0, 0);'#10'#elif defined(__OS2__)'#10'  DosSleep(ms);'#10'#elif defined(_WIN32)'#10'  Sleep(ms);'#10'#else'#10,
    '  unsigned t0 = __os_ticks();'#10'  while (__os_ticks() - t0 < ms) { }'#10'#endif'#10'}'#10#10'// secondes depuis 1970 (heure locale), et la date decomposee'#10'int __os_datetime(int* d)'#10'{'#10,
    '  // d : annee, mois, jour, heure, minute, seconde, millieme'#10'  d[0] = 1970; d[1] = 1; d[2] = 1; d[3] = 0; d[4] = 0; d[5] = 0; d[6] = 0;'#10'#if defined(__linux__)'#10'  int tv[2];'#10,
    '  __syscall(78, (int)tv, 0, 0);'#10'  unsigned t = tv[0];'#10'  d[6] = tv[1] / 1000;'#10'  d[5] = t % 60; t /= 60;'#10'  d[4] = t % 60; t /= 60;'#10'  d[3] = t % 24; t /= 24;'#10'  int z = (int)t + 719468;'#10,
    '  int era = z / 146097;'#10'  int doe = z - era * 146097;'#10'  int yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;'#10'  int doy = doe - (365 * yoe + yoe / 4 - yoe / 100);'#10,
    '  int mp = (5 * doy + 2) / 153;'#10'  d[2] = doy - (153 * mp + 2) / 5 + 1;'#10'  d[1] = mp < 10 ? mp + 3 : mp - 9;'#10'  d[0] = yoe + era * 400 + (d[1] <= 2 ? 1 : 0);'#10'#elif defined(__OS2__)'#10,
    '  unsigned char b[12];'#10'  DosGetDateTime(b);'#10'  d[3] = b[0]; d[4] = b[1]; d[5] = b[2]; d[6] = b[3] * 10;'#10'  d[2] = b[4]; d[1] = b[5]; d[0] = b[6] + b[7] * 256;'#10'#elif defined(_WIN32)'#10,
    '  unsigned short w[8];'#10'  GetLocalTime(w);'#10'  d[0] = w[0]; d[1] = w[1]; d[2] = w[3]; d[3] = w[4]; d[4] = w[5]; d[5] = w[6]; d[6] = w[7];'#10'#else'#10'  __os_setregs(0x2A00, 0, 0, 0);'#10,
    '  if (__os_int(0x21)) { d[0] = __os_regs[2]; d[1] = __os_regs[3] >> 8; d[2] = __os_regs[3] & 255; }'#10'  __os_setregs(0x2C00, 0, 0, 0);'#10,
    '  if (__os_int(0x21)) { d[3] = __os_regs[2] >> 8; d[4] = __os_regs[2] & 255; d[5] = __os_regs[3] >> 8; d[6] = (__os_regs[3] & 255) * 10; }'#10'#endif'#10'  // jours depuis 1970'#10'  int y = d[0], m = d[1];'#10,
    '  if (m <= 2) y--;'#10'  int era2 = y / 400;'#10'  int yoe2 = y - era2 * 400;'#10'  int doy2 = (153 * (m > 2 ? m - 3 : m + 9) + 2) / 5 + d[2] - 1;'#10'  int doe2 = yoe2 * 365 + yoe2 / 4 - yoe2 / 100 + doy2;'#10,
    '  int days = era2 * 146097 + doe2 - 719468;'#10'  return ((days * 24 + d[3]) * 60 + d[4]) * 60 + d[5];'#10'}'#10#10'int __os_isconsole(int fd)'#10'{'#10'#if defined(__linux__)'#10'  int buf[16];'#10,
    '  return __syscall(54, fd, 0x5401, (int)buf) == 0;'#10'#elif defined(__OS2__)'#10'  int t = 0, a = 0;'#10'  DosQueryHType(fd, &t, &a);'#10'  return (t & 255) == 1;'#10'#elif defined(_WIN32)'#10'  int h, m;'#10,
    '  if (fd == 0) h = __os_hin; else if (fd == 1) h = __os_hout; else h = __os_herr;'#10'  return GetConsoleMode(h, &m) != 0;'#10'#else'#10'  if (!__os_dos(0x4400, fd, 0, 0)) return 0;'#10,
    '  return (__os_regs[3] & 255) >= 128;'#10'#endif'#10'}'#10#10'unsigned __cppc_strlen(const char* s)'#10'{'#10'  unsigned n = 0;'#10'  if (!s) return 0;'#10'  while (s[n]) n++;'#10'  return n;'#10'}'#10#10'void __cppc_errstr(const char* s)'#10'{'#10,
    '  __os_write(2, s, __cppc_strlen(s));'#10'}'#10#10'void __cppc_errnum(unsigned n)'#10'{'#10'  char b[12];'#10'  int i = 11;'#10'  b[i] = 0;'#10'  do { b[--i] = (char)(''0'' + n % 10); n /= 10; } while (n);'#10'  __cppc_errstr(b + i);'#10'}'#10,
    #10'#if defined(__linux__)'#10'#define __CPPC_NL "\n"'#10'#else'#10'#define __CPPC_NL "\r\n"'#10'#endif'#10#10'// ---------------- tas ----------------'#10#10'char __cppc_reserve[4096];'#10'int __cppc_reserve_used = 0;'#10,
    'void __cppc_bad_alloc();'#10#10'void MoreHeap(unsigned size)'#10'{'#10'  unsigned n = size + 64;'#10'  if (n < 1048576) n = 1048576;'#10'  char* p = (char*)__os_alloc(n);'#10'  if (!p) {'#10'    if (!__cppc_reserve_used) {'#10,
    '      __cppc_reserve_used = 1;'#10'      __memset(__cppc_reserve, 0, sizeof(__cppc_reserve));'#10'      __setheap(__cppc_reserve, __cppc_reserve + sizeof(__cppc_reserve) - 16);'#10'      __cppc_bad_alloc();'#10,
    '    }'#10'    __cppc_errstr("Erreur : m\x82moire insuffisante" __CPPC_NL);'#10'    __os_exit(__CPPC_EXIT_TERMINATE);'#10'  }'#10'  __memset(p, 0, n);'#10'  __setheap(p, p + (n - 16));'#10'}'#10#10'void ThrowTooBig()'#10'{'#10,
    '  __cppc_bad_alloc();'#10'}'#10#10'// blocs : en-tete de 8 octets [classe][taille], classes 2^k (k = 4..30)'#10'void* __cppc_freel[32];'#10'void* __cppc_bigfree = 0;'#10#10'void* malloc(size_t n)'#10'{'#10'  unsigned k = 4;'#10,
    '  if (n > 0x3FFFFFF0) return 0;'#10'  while (((unsigned)1 << k) < n + 8) k++;'#10'#if defined(__MSDOS__)'#10'  if (n > 65000) return 0;'#10'  if (k >= 15) {'#10'    // gros bloc (MS-DOS) : premier qui convient'#10,
    '    void** pp = &__cppc_bigfree;'#10'    while (*pp) {'#10'      unsigned* h = (unsigned*)*pp;'#10'      if (h[1] >= n) { *pp = *(void**)(h + 2); return h + 2; }'#10'      pp = (void**)(h + 2);'#10'    }'#10,
    '    unsigned* h = (unsigned*)__alloc(n + 8);'#10'    h[0] = 99; h[1] = n;'#10'    return h + 2;'#10'  }'#10'#endif'#10'  void* p = __cppc_freel[k];'#10'  if (p) {'#10'    __cppc_freel[k] = *(void**)p;'#10'    return p;'#10'  }'#10,
    '  unsigned* h = (unsigned*)__alloc(((unsigned)1 << k));'#10'  h[0] = k; h[1] = n;'#10'  return h + 2;'#10'}'#10#10'void free(void* p)'#10'{'#10'  if (!p) return;'#10'  unsigned* h = (unsigned*)p - 2;'#10,
    '  if (h[0] == 99) { *(void**)p = __cppc_bigfree; __cppc_bigfree = h; return; }'#10'  if (h[0] < 4 || h[0] > 31) {'#10'    __cppc_errstr("Erreur : free() d''un bloc invalide" __CPPC_NL);'#10,
    '    __os_exit(__CPPC_EXIT_TERMINATE);'#10'  }'#10'  *(void**)p = __cppc_freel[h[0]];'#10'  __cppc_freel[h[0]] = p;'#10'}'#10#10'void* calloc(size_t n, size_t m)'#10'{'#10'  void* p = malloc(n * m);'#10'  if (p) __memset(p, 0, n * m);'#10,
    '  return p;'#10'}'#10#10'void* realloc(void* p, size_t n)'#10'{'#10'  if (!p) return malloc(n);'#10'  if (n == 0) { free(p); return 0; }'#10'  unsigned* h = (unsigned*)p - 2;'#10,
    '  unsigned cap = h[0] == 99 ? h[1] : ((unsigned)1 << h[0]) - 8;'#10'  if (n <= cap) return p;'#10'  void* q = malloc(n);'#10'  if (!q) return 0;'#10'  __memmove(q, p, cap);'#10'  free(p);'#10'  return q;'#10'}'#10#10,
    '// ---------------- arguments, environnement ----------------'#10#10'int __cppc_nargs = 0;'#10'char** __cppc_args = 0;'#10#10'void __cppc_argadd(const char* p, int n)'#10'{'#10'  if ((__cppc_nargs & 15) == 0)'#10,
    '    __cppc_args = (char**)realloc(__cppc_args, (__cppc_nargs + 17) * sizeof(char*));'#10'  char* s = (char*)malloc(n + 1);'#10'  __memmove(s, p, n);'#10'  s[n] = 0;'#10'  __cppc_args[__cppc_nargs++] = s;'#10,
    '  __cppc_args[__cppc_nargs] = 0;'#10'}'#10#10'void __cppc_splitargs(const char* p, int n)'#10'{'#10'  char* buf = (char*)malloc(n + 1);'#10'  int i = 0;'#10'  for (;;) {'#10'    while (i < n && (unsigned char)p[i] <= 32) i++;'#10,
    '    if (i >= n) break;'#10'    int k = 0, q = 0;'#10'    while (i < n) {'#10'      unsigned char c = p[i];'#10'      if (c < 32 || ((c == 32 || c == 9) && !q)) break;'#10'      if (c == 34) q = !q; else buf[k++] = c;'#10,
    '      i++;'#10'    }'#10'    __cppc_argadd(buf, k);'#10'  }'#10'  free(buf);'#10'}'#10#10'void __cppc_loadargs()'#10'{'#10'#if defined(__linux__)'#10'  int* p = (int*)__startup(0);'#10'  int n = p[0];'#10'  for (int i = 0; i < n; i++) {'#10,
    '    const char* a = (const char*)p[1 + i];'#10'    __cppc_argadd(a, __cppc_strlen(a));'#10'  }'#10'#elif defined(__OS2__)'#10'  const char* p = (const char*)__startup(0);'#10'  if (p) {'#10'    int n = __cppc_strlen(p);'#10,
    '    __cppc_argadd(p, n);'#10'    const char* q = p + n + 1;'#10'    __cppc_splitargs(q, __cppc_strlen(q));'#10'  } else __cppc_argadd("", 0);'#10'#elif defined(_WIN32)'#10'  const char* p = GetCommandLineA();'#10,
    '  __cppc_splitargs(p, __cppc_strlen(p));'#10'  if (__cppc_nargs == 0) __cppc_argadd("", 0);'#10'#else'#10'  const unsigned char* psp = (const unsigned char*)__startup(0);'#10,
    '  const char* q = (const char*)((unsigned)__peekw(psp + 0x2C) << 16);'#10'  if (q) {'#10'    int i = 0;'#10'    while (i < 32000 && !(q[i] == 0 && q[i + 1] == 0)) i++;'#10'    q = q + i + 4;'#10,
    '    __cppc_argadd(q, __cppc_strlen(q));'#10'  } else __cppc_argadd("", 0);'#10'  __cppc_splitargs((const char*)psp + 0x81, psp[0x80]);'#10'#endif'#10'}'#10#10'int __cppc_argc() { return __cppc_nargs; }'#10,
    'char** __cppc_argv() { return __cppc_args; }'#10#10'int __cppc_upc(int c) { return c >= ''a'' && c <= ''z'' ? c - 32 : c; }'#10#10'char __cppc_envbuf[512];'#10'char* getenv(const char* name)'#10'{'#10,
    '  int n = __cppc_strlen(name);'#10'#if defined(__OS2__)'#10'  char* v = 0;'#10'  if (DosScanEnv(name, &v) != 0) return 0;'#10'  return v;'#10'#elif defined(_WIN32)'#10,
    '  unsigned k = GetEnvironmentVariableA(name, __cppc_envbuf, sizeof(__cppc_envbuf));'#10'  if (k == 0 || k >= sizeof(__cppc_envbuf)) return 0;'#10'  return __cppc_envbuf;'#10'#elif defined(__linux__)'#10,
    '  int* sp = (int*)__startup(0);'#10'  char** e = (char**)(sp + 2 + sp[0]);'#10'  for (int k = 0; e[k]; k++) {'#10'    char* p = e[k];'#10'    int i = 0;'#10,
    '    while (i < n && __cppc_upc(p[i]) == __cppc_upc(name[i])) i++;'#10'    if (i == n && p[n] == ''='') return p + n + 1;'#10'  }'#10'  return 0;'#10'#else'#10,
    '  const unsigned char* psp = (const unsigned char*)__startup(0);'#10'  char* e = (char*)((unsigned)__peekw(psp + 0x2C) << 16);'#10'  if (!e) return 0;'#10'  int k = 0;'#10'  while (e[k]) {'#10'    char* p = e + k;'#10,
    '    int i = 0;'#10'    while (i < n && __cppc_upc(p[i]) == __cppc_upc(name[i])) i++;'#10'    if (i == n && p[n] == ''='') return p + n + 1;'#10'    k += __cppc_strlen(p) + 1;'#10'  }'#10'  return 0;'#10'#endif'#10'}'#10#10,
    '// ---------------- fin du programme ----------------'#10#10'typedef void (*__cppc_dtor_fn)(void*);'#10'struct __cppc_exitrec { __cppc_dtor_fn fn; void* obj; int kind; };'#10'__cppc_exitrec* __cppc_exits = 0;'#10,
    'int __cppc_nexits = 0;'#10'void (*__cppc_flushall)() = 0;'#10'int __cppc_exiting = 0;'#10#10'void __cppc_addexit(__cppc_dtor_fn fn, void* obj, int kind)'#10'{'#10'  if ((__cppc_nexits & 15) == 0)'#10,
    '    __cppc_exits = (__cppc_exitrec*)realloc(__cppc_exits, (__cppc_nexits + 16) * sizeof(__cppc_exitrec));'#10'  __cppc_exits[__cppc_nexits].fn = fn;'#10'  __cppc_exits[__cppc_nexits].obj = obj;'#10,
    '  __cppc_exits[__cppc_nexits].kind = kind;'#10'  __cppc_nexits++;'#10'}'#10#10'void __cppc_atexit_dtor(__cppc_dtor_fn fn, void* obj) { __cppc_addexit(fn, obj, 0); }'#10#10'int atexit(void (*fn)())'#10'{'#10,
    '  __cppc_addexit((__cppc_dtor_fn)fn, 0, 1);'#10'  return 0;'#10'}'#10#10'void _Exit(int code)'#10'{'#10'  if (__cppc_flushall) __cppc_flushall();'#10'  __os_exit(code);'#10'}'#10#10'void exit(int code)'#10'{'#10'  if (!__cppc_exiting) {'#10,
    '    __cppc_exiting = 1;'#10'    while (__cppc_nexits > 0) {'#10'      __cppc_nexits--;'#10'      __cppc_exitrec r = __cppc_exits[__cppc_nexits];'#10'      if (r.kind == 0) r.fn(r.obj); else ((void (*)())r.fn)();'#10,
    '    }'#10'  }'#10'  if (__cppc_flushall) __cppc_flushall();'#10'  __os_exit(code);'#10'}'#10#10'void abort()'#10'{'#10'  if (__cppc_flushall) __cppc_flushall();'#10'  __cppc_errstr("abort() : fin anormale du programme" __CPPC_NL);'#10,
    '  __os_exit(__CPPC_EXIT_TERMINATE);'#10'}'#10#10'void __cppc_init()'#10'{'#10'#if defined(_WIN32)'#10'  __os_hin = GetStdHandle(-10);'#10'  __os_hout = GetStdHandle(-11);'#10'  __os_herr = GetStdHandle(-12);'#10'#endif'#10,
    '  __cppc_loadargs();'#10'}'#10#10'void __cppc_fatal(const char* msg)'#10'{'#10'  if (__cppc_flushall) __cppc_flushall();'#10'  __cppc_errstr("Erreur d''ex\x82" "cution : ");'#10'  __cppc_errstr(msg);'#10,
    '  __cppc_errstr(__CPPC_NL);'#10'  __os_exit(__CPPC_EXIT_TERMINATE);'#10'}'#10#10'void ThrowDivZero() { __cppc_fatal("division enti\x8Are par z\x82ro"); }'#10,
    'void ThrowNull() { __cppc_fatal("acc\x8As par un pointeur nul"); }'#10'void ThrowOverflow() { __cppc_fatal("d\x82passement de capacit\x82"); }'#10,
    'void StackOverflow() { __cppc_fatal("d\x82passement de la pile"); }'#10'void __cppc_pure_virtual() { __cppc_fatal("appel d''une fonction virtuelle pure"); }'#10#10,
    '// ---------------- arithmetique sur 64 bits ----------------'#10#10'int MulOvf4(int a, int b)'#10'{'#10'  long long r = (long long)a * b;'#10'  if (r < -2147483647LL - 1 || r > 2147483647LL) ThrowOverflow();'#10,
    '  return (int)r;'#10'}'#10'unsigned MulOvfU4(unsigned a, unsigned b)'#10'{'#10'  unsigned long long r = (unsigned long long)a * b;'#10'  if (r > 0xFFFFFFFFULL) ThrowOverflow();'#10'  return (unsigned)r;'#10'}'#10,
    'long long MulOvf8(long long a, long long b)'#10'{'#10'  if (a == 0 || b == 0) return 0;'#10'  long long r = a * b;'#10'  if (r / b != a) ThrowOverflow();'#10'  return r;'#10'}'#10,
    'unsigned long long __cppc_udivmod8(unsigned long long a, unsigned long long b, int rem)'#10'{'#10'  if (b == 0) ThrowDivZero();'#10'  if ((a >> 32) == 0 && (b >> 32) == 0) {'#10,
    '    unsigned x = (unsigned)a, y = (unsigned)b;'#10'    return rem ? x % y : x / y;'#10'  }'#10'  if (b > a) return rem ? a : 0ULL;'#10'  unsigned long long r = 0, q = 0;'#10'  for (int i = 0; i < 64; i++) {'#10,
    '    int c = (long long)r < 0;'#10'    r = (r << 1) | (a >> 63);'#10'    a <<= 1;'#10'    q <<= 1;'#10'    if (c || r >= b) { r -= b; q |= 1ULL; }'#10'  }'#10'  return rem ? r : q;'#10'}'#10,
    'unsigned long long UDiv8(unsigned long long a, unsigned long long b) { return __cppc_udivmod8(a, b, 0); }'#10,
    'unsigned long long URem8(unsigned long long a, unsigned long long b) { return __cppc_udivmod8(a, b, 1); }'#10'long long Div8(long long a, long long b)'#10'{'#10'  if (b == -1) return -a;'#10,
    '  unsigned long long q = __cppc_udivmod8(a < 0 ? (unsigned long long)(-a) : (unsigned long long)a,'#10'    b < 0 ? (unsigned long long)(-b) : (unsigned long long)b, 0);'#10,
    '  return (a < 0) != (b < 0) ? -(long long)q : (long long)q;'#10'}'#10'long long Rem8(long long a, long long b)'#10'{'#10'  if (b == -1) return 0;'#10,
    '  unsigned long long r = __cppc_udivmod8(a < 0 ? (unsigned long long)(-a) : (unsigned long long)a,'#10'    b < 0 ? (unsigned long long)(-b) : (unsigned long long)b, 1);'#10,
    '  return a < 0 ? -(long long)r : (long long)r;'#10'}'#10'} // extern "C"'#10#10'// ---------------- RTTI et exceptions ----------------'#10#10'namespace std {'#10'  typedef decltype(nullptr) nullptr_t;'#10,
    '  typedef unsigned int size_t;'#10'  typedef int ptrdiff_t;'#10#10'  class type_info {'#10'    const char* __nm;'#10'    int __kind;'#10'    int __n;'#10'  public:'#10'    const char* name() const { return __nm; }'#10,
    '    bool operator==(const type_info& o) const { return this == &o || __cppc_streq(__nm, o.__nm); }'#10'    bool operator!=(const type_info& o) const { return !(*this == o); }'#10,
    '    bool before(const type_info& o) const { return __cppc_strcmp(__nm, o.__nm) < 0; }'#10'    static bool __cppc_streq(const char* a, const char* b) { return __cppc_strcmp(a, b) == 0; }'#10,
    '    static int __cppc_strcmp(const char* a, const char* b)'#10'    {'#10'      while (*a && *a == *b) { a++; b++; }'#10'      return (unsigned char)*a - (unsigned char)*b;'#10'    }'#10'  };'#10#10'  class exception {'#10,
    '  public:'#10'    exception() {}'#10'    exception(const exception&) {}'#10'    exception& operator=(const exception&) { return *this; }'#10'    virtual ~exception() {}'#10,
    '    virtual const char* what() const { return "std::exception"; }'#10'  };'#10'  class bad_alloc : public exception {'#10'  public:'#10'    bad_alloc() {}'#10,
    '    virtual const char* what() const { return "std::bad_alloc"; }'#10'  };'#10'  class bad_cast : public exception {'#10'  public:'#10'    bad_cast() {}'#10,
    '    virtual const char* what() const { return "std::bad_cast"; }'#10'  };'#10'  class bad_typeid : public exception {'#10'  public:'#10'    bad_typeid() {}'#10,
    '    virtual const char* what() const { return "std::bad_typeid"; }'#10'  };'#10'  class bad_exception : public exception {'#10'  public:'#10'    bad_exception() {}'#10,
    '    virtual const char* what() const { return "std::bad_exception"; }'#10'  };'#10'  typedef void (*terminate_handler)();'#10'  terminate_handler __cppc_term = 0;'#10,
    '  inline terminate_handler set_terminate(terminate_handler f) { terminate_handler o = __cppc_term; __cppc_term = f; return o; }'#10'  void terminate();'#10'  inline bool uncaught_exception();'#10'}'#10#10'extern "C" {'#10,
    #10'// typeinfo : [+0 nom][+4 genre 0 classe / 1 pointeur / 2 autre][+8 n][paires]'#10'struct __cppc_ti;'#10'struct __cppc_tib { const __cppc_ti* ti; int ofs; };'#10,
    'struct __cppc_ti { const char* nm; int kind; int n; __cppc_tib b[1]; };'#10#10'int __cppc_tisame(const __cppc_ti* a, const __cppc_ti* b)'#10'{'#10'  if (a == b) return 1;'#10,
    '  const char* x = a->nm; const char* y = b->nm;'#10'  while (*x && *x == *y) { x++; y++; }'#10'  return *x == *y;'#10'}'#10#10'// cherche la base "to" dans "from" ; decalage dans *ofs'#10,
    'int __cppc_tifind(const __cppc_ti* from, const __cppc_ti* to, int* ofs)'#10'{'#10'  if (__cppc_tisame(from, to)) { *ofs = 0; return 1; }'#10'  if (from->kind != 0) return 0;'#10'  for (int i = 0; i < from->n; i++) {'#10,
    '    int o;'#10'    if (__cppc_tifind(from->b[i].ti, to, &o)) { *ofs = from->b[i].ofs + o; return 1; }'#10'  }'#10'  return 0;'#10'}'#10#10'// exception : en-tete de 16 octets avant l''objet [ti][dtor][compte][suivant]'#10,
    'struct __cppc_exh { const __cppc_ti* ti; __cppc_dtor_fn dtor; int handlers; void* next; };'#10#10'void* __cppc_caught[64];'#10'int __cppc_ncaught = 0;'#10'int __cppc_uncaught = 0;'#10#10,
    'void* __cppc_alloc_exc(unsigned size, const __cppc_ti* ti, __cppc_dtor_fn dtor)'#10'{'#10'  __cppc_exh* h = (__cppc_exh*)malloc(size + sizeof(__cppc_exh));'#10'  __memset(h, 0, size + sizeof(__cppc_exh));'#10,
    '  h->ti = ti;'#10'  h->dtor = dtor;'#10'  return h + 1;'#10'}'#10#10'void __cppc_throw(void* p)'#10'{'#10'  __cppc_uncaught++;'#10'  __throwraw(p);'#10'}'#10#10'void __cppc_destroy_exc(void* p)'#10'{'#10'  __cppc_exh* h = (__cppc_exh*)p - 1;'#10,
    '  if (h->dtor) h->dtor(p);'#10'  free(h);'#10'}'#10#10'int __cppc_catch_match(void* exc, const __cppc_ti* ti, int isptr, void** out)'#10'{'#10'  __cppc_exh* h = (__cppc_exh*)exc - 1;'#10'  const __cppc_ti* et = h->ti;'#10,
    '  int ofs = 0;'#10'  if (!isptr) {'#10'    if (!__cppc_tifind(et, ti, &ofs)) return 0;'#10'    *out = (char*)exc + ofs;'#10'    return 1;'#10'  }'#10'  // pointeur : meme type pointe, ou base, ou void*'#10,
    '  // le pointeur ajuste est range dans l''en-tete ; *out = son adresse'#10'  void* v = *(void**)exc;'#10'  if (et->kind != 1 || ti->kind != 1) return 0;'#10'  const __cppc_ti* from = et->b[0].ti;'#10,
    '  const __cppc_ti* to = ti->b[0].ti;'#10'  if (et->b[0].ofs && !ti->b[0].ofs) return 0;   // const perdu'#10,
    '  if (to->kind == 2 && to->nm[0] == ''v'' && to->nm[1] == ''o'' && to->nm[2] == ''i'' && to->nm[3] == ''d'' && to->nm[4] == 0) ofs = 0;'#10'  else if (!__cppc_tifind(from, to, &ofs)) return 0;'#10,
    '  h->next = v ? (char*)v + ofs : v;'#10'  *out = &h->next;'#10'  return 1;'#10'}'#10#10'int __cppc_begin_catch(void* exc)'#10'{'#10'  int d = __cppc_ncaught;'#10'  __cppc_exh* h = (__cppc_exh*)exc - 1;'#10'  h->handlers++;'#10,
    '  if (__cppc_uncaught > 0) __cppc_uncaught--;'#10'  if (__cppc_ncaught < 64) __cppc_caught[__cppc_ncaught] = exc;'#10'  __cppc_ncaught++;'#10'  return d;'#10'}'#10#10'void __cppc_end_catch()'#10'{'#10,
    '  if (__cppc_ncaught <= 0) return;'#10'  __cppc_ncaught--;'#10'  void* exc = __cppc_ncaught < 64 ? __cppc_caught[__cppc_ncaught] : 0;'#10'  if (!exc) return;'#10'  __cppc_exh* h = (__cppc_exh*)exc - 1;'#10,
    '  if (--h->handlers <= 0) __cppc_destroy_exc(exc);'#10'}'#10#10'// une exception exc2 sort d''un gestionnaire : on revient a la profondeur d'#10'void __cppc_catch_unwind(int d, void* exc2)'#10'{'#10,
    '  while (__cppc_ncaught > d) {'#10'    __cppc_ncaught--;'#10'    void* exc = __cppc_ncaught < 64 ? __cppc_caught[__cppc_ncaught] : 0;'#10'    if (!exc) continue;'#10'    __cppc_exh* h = (__cppc_exh*)exc - 1;'#10,
    '    if (--h->handlers <= 0 && exc != exc2) __cppc_destroy_exc(exc);'#10'  }'#10'}'#10#10'void __cppc_rethrow()'#10'{'#10'  if (__cppc_ncaught <= 0 || __cppc_ncaught > 64) std::terminate();'#10,
    '  void* exc = __cppc_caught[__cppc_ncaught - 1];'#10'  __cppc_uncaught++;'#10'  __throwraw(exc);'#10'}'#10#10'void Unhandled(void* exc)'#10'{'#10'  if (__cppc_flushall) __cppc_flushall();'#10,
    '  __cppc_exh* h = (__cppc_exh*)exc - 1;'#10'  __cppc_errstr("Exception C++ non intercept\x82" "e : ");'#10'  __cppc_errstr(h->ti->nm);'#10'  void* o;'#10,
    '  if (__cppc_catch_match(exc, (const __cppc_ti*)&typeid(std::exception), 0, &o)) {'#10'    __cppc_errstr(" : ");'#10'    __cppc_errstr(((std::exception*)o)->what());'#10'  }'#10'  __cppc_errstr(__CPPC_NL);'#10,
    '  std::terminate();'#10'}'#10#10'void* __cppc_dyncast(void* obj, const __cppc_ti* ti, int isref)'#10'{'#10'  if (!obj) return 0;'#10'  int* vt = *(int**)obj;'#10'  char* top = (char*)obj + vt[-2];'#10,
    '  const __cppc_ti* dyn = (const __cppc_ti*)vt[-1];'#10'  if (ti->kind == 2) return top;'#10'  int ofs;'#10'  if (__cppc_tifind(dyn, ti, &ofs)) return top + ofs;'#10'  if (isref) throw std::bad_cast();'#10'  return 0;'#10'}'#10#10,
    'void ThrowCast() { throw std::bad_cast(); }'#10'void __cppc_bad_alloc() { throw std::bad_alloc(); }'#10'}'#10#10'namespace std {'#10'  void terminate()'#10'  {'#10,
    '    if (__cppc_term) { terminate_handler f = __cppc_term; __cppc_term = 0; f(); }'#10'    if (__cppc_flushall) __cppc_flushall();'#10'    __cppc_errstr("terminate() : fin anormale du programme" __CPPC_NL);'#10,
    '    __os_exit(__CPPC_EXIT_TERMINATE);'#10'  }'#10'  inline bool uncaught_exception() { return __cppc_uncaught > 0; }'#10'}'#10#10'// ---------------- new et delete ----------------'#10#10'void* operator new(size_t n)'#10'{'#10,
    '  void* p = malloc(n ? n : 1);'#10'  if (!p) throw std::bad_alloc();'#10'  return p;'#10'}'#10'void* operator new[](size_t n)'#10'{'#10'  void* p = malloc(n ? n : 1);'#10'  if (!p) throw std::bad_alloc();'#10'  return p;'#10'}'#10,
    'void operator delete(void* p) { free(p); }'#10'void operator delete[](void* p) { free(p); }'#10'inline void* operator new(size_t, void* p) { return p; }'#10,
    'inline void* operator new[](size_t, void* p) { return p; }'#10'inline void operator delete(void*, void*) { }'#10'inline void operator delete[](void*, void*) { }'#10#10'#endif'#10'%%HEADER __cppc_fmt.h'#10,
    '// conversions de nombres en texte et de texte en nombres (printf,'#10'// scanf, strtod, flux C++)'#10'#ifndef __CPPC_FMT'#10'#define __CPPC_FMT'#10'extern "C" {'#10#10,
    'double __cppc_p10[23] = { 1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10,'#10'  1e11, 1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21, 1e22 };'#10#10'double __cppc_pow10(int k)'#10'{'#10,
    '  if (k < 0) return 1.0 / __cppc_pow10(-k);'#10'  double r = 1.0;'#10'  while (k > 22) { r *= 1e22; k -= 22; }'#10'  return r * __cppc_p10[k];'#10'}'#10#10'double __cppc_scale10(double v, int k)'#10'{'#10,
    '  // v * 10^k en limitant les debordements intermediaires'#10'  while (k > 300) { v *= 1e300; k -= 300; }'#10'  while (k < -300) { v /= 1e300; k += 300; }'#10'  if (k >= 0) return v * __cppc_pow10(k);'#10,
    '  if (k >= -22) return v / __cppc_p10[-k];'#10'  return v / __cppc_pow10(-k);'#10'}'#10#10'int __cppc_isinf(double v) { return v > 1.7976931348623157e308 || v < -1.7976931348623157e308; }'#10#10,
    '// v > 0, fini : 17 chiffres dans d, valeur = 0.d0d1d2... x 10^(*e)'#10'void __cppc_dtoa17(double v, char* d, int* e)'#10'{'#10'  int e10 = (int)__ffloor(__flog(v) * 0.43429448190325182765);'#10,
    '  double s = __cppc_scale10(v, 16 - e10);'#10'  while (s >= 1e17) { s /= 10.0; e10++; }'#10'  while (s < 1e16) { s *= 10.0; e10--; }'#10'  long long u = (long long)(s + 0.5);'#10,
    '  if (u >= 100000000000000000LL) { u /= 10; e10++; }'#10'  for (int i = 16; i >= 0; i--) { d[i] = (char)(u % 10); u /= 10; }'#10'  *e = e10 + 1;'#10'}'#10#10,
    '// arrondit d (n chiffres gardes) ; rend 1 si l''exposant augmente'#10'int __cppc_dround(char* d, int n, double v, int k)'#10'{'#10'  if (n >= 17) return 0;'#10,
    '  if (n < 0) { for (int i = 0; i < 17; i++) d[i] = 0; return 0; }'#10'  int up = d[n] >= 5;'#10'  if (d[n] == 5) {'#10'    // egalite apparente : on decide sur la valeur binaire exacte'#10'    int tie = 1;'#10,
    '    for (int i = n + 1; i < 17; i++) if (d[i]) tie = 0;'#10'    if (tie && k > -300 && k < 300) {'#10'      double x = __cppc_scale10(v, k);'#10'      if (x < 4e15) up = x - __ffloor(x) >= 0.5;'#10'    }'#10'  }'#10,
    '  for (int i = n; i < 17; i++) d[i] = 0;'#10'  if (!up) return 0;'#10'  int i = n - 1;'#10'  while (i >= 0) {'#10'    if (d[i] < 9) { d[i]++; return 0; }'#10'    d[i] = 0;'#10'    i--;'#10'  }'#10'  // 99..9 -> 100..0'#10,
    '  for (int k = 16; k > 0; k--) d[k] = d[k - 1];'#10'  d[0] = 1;'#10'  return 1;'#10'}'#10#10'// conversion d''un double : conv ''f'', ''e'', ''g'' (ou majuscules), alt = drapeau #'#10,
    '// rend la longueur ecrite dans out (sans le signe)'#10'int __cppc_fcvt(double v, int conv, int prec, int alt, char* out)'#10'{'#10'  int n = 0;'#10'  int upper = conv == ''E'' || conv == ''G'' || conv == ''F'';'#10,
    '  int c = conv | 32;'#10'  if (__fisnan(v)) { const char* s = upper ? "NAN" : "nan"; while (*s) out[n++] = *s++; return n; }'#10,
    '  if (__cppc_isinf(v)) { const char* s = upper ? "INF" : "inf"; while (*s) out[n++] = *s++; return n; }'#10'  if (prec < 0) prec = 6;'#10'  char d[17];'#10'  int e = 1;'#10,
    '  if (v == 0.0) { for (int i = 0; i < 17; i++) d[i] = 0; e = 1; }'#10'  else __cppc_dtoa17(v, d, &e);'#10'  int strip = 0;'#10'  if (c == ''g'') {'#10'    int P = prec == 0 ? 1 : prec;'#10'    char t[17];'#10,
    '    for (int i = 0; i < 17; i++) t[i] = d[i];'#10'    int te = e;'#10'    if (v != 0.0 && __cppc_dround(t, P, v, P - e)) te++;'#10'    int X = te - 1;'#10'    if (v == 0.0) X = 0;'#10,
    '    if (P > X && X >= -4) { c = ''f''; prec = P - 1 - X; }'#10'    else { c = ''e''; prec = P - 1; }'#10'    strip = !alt;'#10'  }'#10'  if (c == ''e'') {'#10,
    '    if (v != 0.0 && __cppc_dround(d, prec + 1, v, prec + 1 - e)) e++;'#10'    int x = v == 0.0 ? 0 : e - 1;'#10'    out[n++] = (char)(''0'' + d[0]);'#10'    if (prec > 0 || alt) out[n++] = ''.'';'#10,
    '    for (int i = 1; i <= prec; i++) out[n++] = (char)(''0'' + (i < 17 ? d[i] : 0));'#10'    if (strip) {'#10'      while (n > 1 && out[n - 1] == ''0'') n--;'#10'      if (out[n - 1] == ''.'') n--;'#10'    }'#10,
    '    out[n++] = upper ? ''E'' : ''e'';'#10'    if (x < 0) { out[n++] = ''-''; x = -x; } else out[n++] = ''+'';'#10'    if (x >= 100) { out[n++] = (char)(''0'' + x / 100); x %= 100; }'#10,
    '    out[n++] = (char)(''0'' + x / 10);'#10'    out[n++] = (char)(''0'' + x % 10);'#10'    return n;'#10'  }'#10'  // ''f'''#10'  int keep = e + prec;'#10'  if (v != 0.0) {'#10,
    '    if (keep < 0) { for (int i = 0; i < 17; i++) d[i] = 0; }'#10'    else if (keep == 0) {'#10'      int up = d[0] >= 5;'#10'      for (int i = 0; i < 17; i++) d[i] = 0;'#10'      if (up) { d[0] = 1; e++; }'#10'    }'#10,
    '    else if (__cppc_dround(d, keep, v, prec)) e++;'#10'  }'#10'  if (e <= 0 || v == 0.0) out[n++] = ''0'';'#10'  else for (int i = 0; i < e; i++) out[n++] = (char)(''0'' + (i < 17 ? d[i] : 0));'#10,
    '  if (prec > 0 || alt) out[n++] = ''.'';'#10'  for (int j = 1; j <= prec; j++) {'#10'    int i = (v == 0.0 ? -1 : e - 1 + j);'#10'    out[n++] = (char)(''0'' + (i >= 0 && i < 17 ? d[i] : 0));'#10'  }'#10,
    '  if (strip && (prec > 0)) {'#10'    while (out[n - 1] == ''0'') n--;'#10'    if (out[n - 1] == ''.'') n--;'#10'  }'#10'  return n;'#10'}'#10#10,
    '// entier non signe en base 8, 10 ou 16 ; rend la longueur (chiffres a la fin de buf[24])'#10'int __cppc_utoa(unsigned long long v, int base, int upper, char* out)'#10'{'#10'  char t[24];'#10'  int n = 0;'#10,
    '  const char* dg = upper ? "0123456789ABCDEF" : "0123456789abcdef";'#10'  if ((v >> 32) == 0) {'#10'    unsigned w = (unsigned)v;'#10'    do { t[n++] = dg[w % base]; w /= base; } while (w);'#10'  } else {'#10,
    '    do { t[n++] = dg[(int)(v % base)]; v /= base; } while (v);'#10'  }'#10'  for (int i = 0; i < n; i++) out[i] = t[n - 1 - i];'#10'  return n;'#10'}'#10#10'// sortie : tampon (sprintf) ou fonction (fichier)'#10,
    'struct __cppc_sink {'#10'  char* buf;'#10'  size_t cap;'#10'  size_t n;'#10'  void* f;'#10'  void (*put)(void* f, const char* s, int n);'#10'};'#10#10'void __cppc_sput(__cppc_sink* o, const char* s, int n)'#10'{'#10,
    '  if (o->put) o->put(o->f, s, n);'#10'  else {'#10'    for (int i = 0; i < n; i++) {'#10'      if (o->n + 1 < o->cap) o->buf[o->n] = s[i];'#10'      o->n++;'#10'    }'#10'    return;'#10'  }'#10'  o->n += n;'#10'}'#10#10,
    'void __cppc_spad(__cppc_sink* o, char c, int n)'#10'{'#10'  char b[16];'#10'  for (int i = 0; i < 16; i++) b[i] = c;'#10'  while (n > 0) { int k = n > 16 ? 16 : n; __cppc_sput(o, b, k); n -= k; }'#10'}'#10#10,
    'typedef char* __cppc_va;'#10#10'int __cppc_vformat(__cppc_sink* o, const char* fmt, __cppc_va ap)'#10'{'#10'  size_t start = o->n;'#10'  char num[400];'#10'  while (*fmt) {'#10'    if (*fmt != ''%'') {'#10,
    '      const char* p = fmt;'#10'      while (*p && *p != ''%'') p++;'#10'      __cppc_sput(o, fmt, p - fmt);'#10'      fmt = p;'#10'      continue;'#10'    }'#10'    fmt++;'#10,
    '    if (*fmt == ''%'') { __cppc_sput(o, "%", 1); fmt++; continue; }'#10'    int left = 0, plus = 0, space = 0, alt = 0, zero = 0;'#10'    for (;;) {'#10'      if (*fmt == ''-'') left = 1;'#10,
    '      else if (*fmt == ''+'') plus = 1;'#10'      else if (*fmt == '' '') space = 1;'#10'      else if (*fmt == ''#'') alt = 1;'#10'      else if (*fmt == ''0'') zero = 1;'#10'      else break;'#10'      fmt++;'#10'    }'#10,
    '    int width = 0;'#10'    if (*fmt == ''*'') { width = __builtin_va_arg(ap, int); if (width < 0) { left = 1; width = -width; } fmt++; }'#10,
    '    else while (*fmt >= ''0'' && *fmt <= ''9'') width = width * 10 + (*fmt++ - ''0'');'#10'    int prec = -1;'#10'    if (*fmt == ''.'') {'#10'      fmt++;'#10'      prec = 0;'#10,
    '      if (*fmt == ''*'') { prec = __builtin_va_arg(ap, int); fmt++; }'#10'      else while (*fmt >= ''0'' && *fmt <= ''9'') prec = prec * 10 + (*fmt++ - ''0'');'#10'    }'#10'    int lng = 0;'#10'    for (;;) {'#10,
    '      if (*fmt == ''l'') lng++;'#10'      else if (*fmt == ''L'' || *fmt == ''q'') lng = 2;'#10'      else if (*fmt == ''h'' || *fmt == ''z'' || *fmt == ''t'' || *fmt == ''j'') { if (*fmt == ''j'') lng = 2; }'#10,
    '      else break;'#10'      fmt++;'#10'    }'#10'    char c = *fmt;'#10'    if (!c) break;'#10'    fmt++;'#10'    const char* body = num;'#10'    int len = 0;'#10'    char sign = 0;'#10'    const char* pre = "";'#10'    int numeric = 0;'#10,
    '    switch (c) {'#10'      case ''d'': case ''i'': {'#10'        long long v;'#10'        if (lng >= 2) v = __builtin_va_arg(ap, long long); else v = __builtin_va_arg(ap, int);'#10'        unsigned long long u;'#10,
    '        if (v < 0) { sign = ''-''; u = (unsigned long long)(-(v + 1)) + 1; }'#10'        else { u = v; if (plus) sign = ''+''; else if (space) sign = '' ''; }'#10,
    '        len = (u == 0 && prec == 0) ? 0 : __cppc_utoa(u, 10, 0, num);'#10'        numeric = 1;'#10'        break;'#10'      }'#10'      case ''u'': case ''o'': case ''x'': case ''X'': {'#10'        unsigned long long u;'#10,
    '        if (lng >= 2) u = __builtin_va_arg(ap, unsigned long long); else u = __builtin_va_arg(ap, unsigned);'#10'        int base = c == ''u'' ? 10 : c == ''o'' ? 8 : 16;'#10,
    '        len = (u == 0 && prec == 0) ? 0 : __cppc_utoa(u, base, c == ''X'', num);'#10'        if (alt && u != 0) { if (c == ''x'') pre = "0x"; else if (c == ''X'') pre = "0X"; }'#10,
    '        if (alt && c == ''o'' && num[0] != ''0'') pre = "0";'#10'        numeric = 1;'#10'        break;'#10'      }'#10'      case ''p'': {'#10'        unsigned u = (unsigned)__builtin_va_arg(ap, void*);'#10,
    '        num[0] = ''0''; num[1] = ''x'';'#10'        len = 2 + __cppc_utoa(u, 16, 0, num + 2);'#10'        break;'#10'      }'#10'      case ''c'': {'#10'        num[0] = (char)__builtin_va_arg(ap, int);'#10'        len = 1;'#10,
    '        break;'#10'      }'#10'      case ''s'': {'#10'        const char* s = __builtin_va_arg(ap, const char*);'#10'        if (!s) s = "(null)";'#10'        len = 0;'#10,
    '        while (s[len] && (prec < 0 || len < prec)) len++;'#10'        body = s;'#10'        break;'#10'      }'#10'      case ''f'': case ''F'': case ''e'': case ''E'': case ''g'': case ''G'': case ''a'': case ''A'': {'#10,
    '        double v = __builtin_va_arg(ap, double);'#10'        if (v < 0 || (v == 0.0 && 1.0 / v < 0)) { sign = ''-''; v = -v; }'#10'        else if (plus) sign = ''+''; else if (space) sign = '' '';'#10,
    '        if (c == ''a'') c = ''e''; if (c == ''A'') c = ''E'';'#10'        if (prec > 340) prec = 340;'#10'        len = __cppc_fcvt(v, c, prec, alt, num);'#10'        if (!(num[0] >= ''0'' && num[0] <= ''9'')) zero = 0;'#10,
    '        prec = -1;'#10'        numeric = 2;'#10'        break;'#10'      }'#10'      case ''n'': {'#10'        int* p = __builtin_va_arg(ap, int*);'#10'        *p = (int)(o->n - start);'#10'        continue;'#10'      }'#10,
    '      default:'#10'        num[0] = ''%''; num[1] = c; len = 2;'#10'        break;'#10'    }'#10'    int zeros = 0;'#10'    if (numeric == 1 && prec > len) zeros = prec - len;'#10'    int plen = 0;'#10,
    '    while (pre[plen]) plen++;'#10'    int total = (sign ? 1 : 0) + plen + zeros + len;'#10'    int pad = width > total ? width - total : 0;'#10,
    '    if (numeric && zero && !left && !(numeric == 1 && prec >= 0)) { zeros += pad; pad = 0; }'#10'    if (!left) __cppc_spad(o, '' '', pad);'#10'    if (sign) __cppc_sput(o, &sign, 1);'#10,
    '    if (plen) __cppc_sput(o, pre, plen);'#10'    __cppc_spad(o, ''0'', zeros);'#10'    __cppc_sput(o, body, len);'#10'    if (left) __cppc_spad(o, '' '', pad);'#10'  }'#10,
    '  if (!o->put && o->cap > 0) o->buf[o->n < o->cap ? o->n : o->cap - 1] = 0;'#10'  return (int)(o->n - start);'#10'}'#10#10'// ---------------- lecture des nombres ----------------'#10#10'int __cppc_digval(int c)'#10'{'#10,
    '  if (c >= ''0'' && c <= ''9'') return c - ''0'';'#10'  if (c >= ''a'' && c <= ''z'') return c - ''a'' + 10;'#10'  if (c >= ''A'' && c <= ''Z'') return c - ''A'' + 10;'#10'  return 99;'#10'}'#10#10,
    '// texte -> double ; *endp = fin de la partie lue (ou s si rien)'#10'double __cppc_strtod(const char* s, const char** endp)'#10'{'#10'  const char* p = s;'#10'  while (*p == '' '' || (*p >= 9 && *p <= 13)) p++;'#10,
    '  int neg = 0;'#10'  if (*p == ''+'' || *p == ''-'') { neg = *p == ''-''; p++; }'#10'  if ((p[0] | 32) == ''i'' && (p[1] | 32) == ''n'' && (p[2] | 32) == ''f'') {'#10'    p += 3;'#10,
    '    if ((p[0] | 32) == ''i'' && (p[1] | 32) == ''n'' && (p[2] | 32) == ''i'' && (p[3] | 32) == ''t'' && (p[4] | 32) == ''y'') p += 5;'#10'    if (endp) *endp = p;'#10'    double inf = 1e300 * 1e300;'#10,
    '    return neg ? -inf : inf;'#10'  }'#10'  if ((p[0] | 32) == ''n'' && (p[1] | 32) == ''a'' && (p[2] | 32) == ''n'') {'#10'    if (endp) *endp = p + 3;'#10'    double z = 0.0;'#10'    return z / z;'#10'  }'#10,
    '  unsigned long long m = 0;'#10'  int nd = 0, ex = 0, any = 0;'#10'  while (*p >= ''0'' && *p <= ''9'') {'#10'    any = 1;'#10'    if (nd < 19) { m = m * 10 + (*p - ''0''); if (m) nd++; } else ex++;'#10'    p++;'#10'  }'#10,
    '  if (*p == ''.'') {'#10'    p++;'#10'    while (*p >= ''0'' && *p <= ''9'') {'#10'      any = 1;'#10'      if (nd < 19) { m = m * 10 + (*p - ''0''); if (m) nd++; ex--; }'#10'      p++;'#10'    }'#10'  }'#10,
    '  if (!any) { if (endp) *endp = s; return 0.0; }'#10'  if (*p == ''e'' || *p == ''E'') {'#10'    const char* q = p + 1;'#10'    int en = 0, x = 0;'#10'    if (*q == ''+'' || *q == ''-'') { en = *q == ''-''; q++; }'#10,
    '    if (*q >= ''0'' && *q <= ''9'') {'#10'      while (*q >= ''0'' && *q <= ''9'') { if (x < 10000) x = x * 10 + (*q - ''0''); q++; }'#10'      ex += en ? -x : x;'#10'      p = q;'#10'    }'#10'  }'#10'  if (endp) *endp = p;'#10,
    '  double v = (double)(long long)(m >> 1) * 2.0 + (double)(int)(m & 1);'#10'  if (m == 0) v = 0.0;'#10'  else if (ex != 0) {'#10'    if (ex < -330) v = 0.0;'#10'    else if (ex > 330) v = 1e300 * 1e300;'#10,
    '    else v = __cppc_scale10(v, ex);'#10'  }'#10'  return neg ? -v : v;'#10'}'#10#10'// texte -> entier ; base 0 = automatique ; *ok = chiffres lus'#10,
    'unsigned long long __cppc_strtou(const char* s, const char** endp, int base, int* neg, int* ovf)'#10'{'#10'  const char* p = s;'#10'  while (*p == '' '' || (*p >= 9 && *p <= 13)) p++;'#10'  *neg = 0; *ovf = 0;'#10,
    '  if (*p == ''+'' || *p == ''-'') { *neg = *p == ''-''; p++; }'#10'  if ((base == 0 || base == 16) && p[0] == ''0'' && (p[1] | 32) == ''x'' && __cppc_digval(p[2]) < 16) { p += 2; base = 16; }'#10,
    '  else if (base == 0 && p[0] == ''0'') base = 8;'#10'  else if (base == 0) base = 10;'#10'  unsigned long long v = 0;'#10'  const char* st = p;'#10'  while (__cppc_digval(*p) < base) {'#10,
    '    unsigned long long nv = v * base + __cppc_digval(*p);'#10'    if (nv / base != v) *ovf = 1;'#10'    v = nv;'#10'    p++;'#10'  }'#10'  if (p == st) { if (endp) *endp = s; return 0; }'#10'  if (endp) *endp = p;'#10,
    '  return v;'#10'}'#10'}'#10'#endif'#10'%%HEADER cstdarg stdarg.h'#10'// <cstdarg> : arguments variables (...)'#10'#ifndef __CPPC_CSTDARG'#10'#define __CPPC_CSTDARG'#10'typedef char* va_list;'#10,
    '#define va_start(ap, last) __builtin_va_start(ap, last)'#10'#define va_arg(ap, T) __builtin_va_arg(ap, T)'#10'#define va_end(ap) ((void)0)'#10'#define va_copy(d, s) ((d) = (s))'#10'namespace std { using ::va_list; }'#10,
    '#endif'#10'%%HEADER cstring string.h memory.h strings.h'#10'// <cstring> : chaines de caracteres a zero final et blocs de memoire'#10'#ifndef __CPPC_CSTRING'#10'#define __CPPC_CSTRING'#10'extern "C" {'#10,
    'inline size_t strlen(const char* s) { const char* p = s; while (*p) p++; return p - s; }'#10'inline void* memcpy(void* d, const void* s, size_t n) { __memmove(d, s, n); return d; }'#10,
    'inline void* memmove(void* d, const void* s, size_t n) { __memmove(d, s, n); return d; }'#10'inline void* memset(void* d, int c, size_t n) { __memset(d, c, n); return d; }'#10,
    'int memcmp(const void* a, const void* b, size_t n)'#10'{'#10'  const unsigned char* x = (const unsigned char*)a;'#10'  const unsigned char* y = (const unsigned char*)b;'#10,
    '  for (size_t i = 0; i < n; i++) if (x[i] != y[i]) return x[i] - y[i];'#10'  return 0;'#10'}'#10'void* memchr(const void* s, int c, size_t n)'#10'{'#10'  const unsigned char* p = (const unsigned char*)s;'#10,
    '  for (size_t i = 0; i < n; i++) if (p[i] == (unsigned char)c) return (void*)(p + i);'#10'  return 0;'#10'}'#10'char* strcpy(char* d, const char* s) { char* r = d; while ((*d++ = *s++) != 0) { } return r; }'#10,
    'char* strncpy(char* d, const char* s, size_t n)'#10'{'#10'  size_t i = 0;'#10'  for (; i < n && s[i]; i++) d[i] = s[i];'#10'  for (; i < n; i++) d[i] = 0;'#10'  return d;'#10'}'#10,
    'char* strcat(char* d, const char* s) { strcpy(d + strlen(d), s); return d; }'#10'char* strncat(char* d, const char* s, size_t n)'#10'{'#10'  char* p = d + strlen(d);'#10'  size_t i = 0;'#10,
    '  for (; i < n && s[i]; i++) p[i] = s[i];'#10'  p[i] = 0;'#10'  return d;'#10'}'#10'int strcmp(const char* a, const char* b)'#10'{'#10'  while (*a && *a == *b) { a++; b++; }'#10'  return (unsigned char)*a - (unsigned char)*b;'#10'}'#10,
    'int strncmp(const char* a, const char* b, size_t n)'#10'{'#10'  for (size_t i = 0; i < n; i++) {'#10'    if (a[i] != b[i] || !a[i]) return (unsigned char)a[i] - (unsigned char)b[i];'#10'  }'#10'  return 0;'#10'}'#10,
    'int __cppc_lower(int c) { return c >= ''A'' && c <= ''Z'' ? c + 32 : c; }'#10'int stricmp(const char* a, const char* b)'#10'{'#10'  while (*a && __cppc_lower(*a) == __cppc_lower(*b)) { a++; b++; }'#10,
    '  return __cppc_lower((unsigned char)*a) - __cppc_lower((unsigned char)*b);'#10'}'#10'int strcasecmp(const char* a, const char* b) { return stricmp(a, b); }'#10,
    'int strnicmp(const char* a, const char* b, size_t n)'#10'{'#10'  for (size_t i = 0; i < n; i++) {'#10'    int x = __cppc_lower((unsigned char)a[i]), y = __cppc_lower((unsigned char)b[i]);'#10,
    '    if (x != y || !x) return x - y;'#10'  }'#10'  return 0;'#10'}'#10'int strncasecmp(const char* a, const char* b, size_t n) { return strnicmp(a, b, n); }'#10,
    'int strcoll(const char* a, const char* b) { return strcmp(a, b); }'#10'size_t strxfrm(char* d, const char* s, size_t n)'#10'{'#10'  size_t l = strlen(s);'#10'  if (n) strncpy(d, s, n);'#10'  return l;'#10'}'#10,
    'char* strchr(const char* s, int c)'#10'{'#10'  for (;; s++) { if (*s == (char)c) return (char*)s; if (!*s) return 0; }'#10'}'#10'char* strrchr(const char* s, int c)'#10'{'#10'  const char* r = 0;'#10,
    '  for (;; s++) { if (*s == (char)c) r = s; if (!*s) return (char*)r; }'#10'}'#10'char* strstr(const char* h, const char* n)'#10'{'#10'  size_t l = strlen(n);'#10'  if (!l) return (char*)h;'#10,
    '  for (; *h; h++) if (*h == *n && strncmp(h, n, l) == 0) return (char*)h;'#10'  return 0;'#10'}'#10'size_t strspn(const char* s, const char* a)'#10'{'#10'  size_t n = 0;'#10'  while (s[n] && strchr(a, s[n])) n++;'#10,
    '  return n;'#10'}'#10'size_t strcspn(const char* s, const char* r)'#10'{'#10'  size_t n = 0;'#10'  while (s[n] && !strchr(r, s[n])) n++;'#10'  return n;'#10'}'#10'char* strpbrk(const char* s, const char* a)'#10'{'#10,
    '  for (; *s; s++) if (strchr(a, *s)) return (char*)s;'#10'  return 0;'#10'}'#10'char* __cppc_tok = 0;'#10'char* strtok(char* s, const char* d)'#10'{'#10'  if (s) __cppc_tok = s;'#10'  if (!__cppc_tok) return 0;'#10,
    '  char* p = __cppc_tok + strspn(__cppc_tok, d);'#10'  if (!*p) { __cppc_tok = 0; return 0; }'#10'  char* e = p + strcspn(p, d);'#10'  if (*e) { *e = 0; __cppc_tok = e + 1; } else __cppc_tok = 0;'#10'  return p;'#10'}'#10,
    'char* strdup(const char* s)'#10'{'#10'  size_t n = strlen(s) + 1;'#10'  char* p = (char*)malloc(n);'#10'  if (p) __memmove(p, s, n);'#10'  return p;'#10'}'#10,
    'char* strupr(char* s) { for (char* p = s; *p; p++) if (*p >= ''a'' && *p <= ''z'') *p -= 32; return s; }'#10,
    'char* strlwr(char* s) { for (char* p = s; *p; p++) if (*p >= ''A'' && *p <= ''Z'') *p += 32; return s; }'#10'char* strrev(char* s)'#10'{'#10'  size_t n = strlen(s);'#10,
    '  for (size_t i = 0; i < n / 2; i++) { char c = s[i]; s[i] = s[n - 1 - i]; s[n - 1 - i] = c; }'#10'  return s;'#10'}'#10'char* strerror(int e)'#10'{'#10'  switch (e) {'#10'    case 0: return (char*)"pas d''erreur";'#10,
    '    case 2: return (char*)"fichier introuvable";'#10'    case 5: return (char*)"acc\x8As refus\x82";'#10'    case 12: return (char*)"m\x82moire insuffisante";'#10'    case 22: return (char*)"argument invalide";'#10,
    '    case 33: return (char*)"argument hors du domaine";'#10'    case 34: return (char*)"r\x82sultat hors limites";'#10'  }'#10'  return (char*)"erreur inconnue";'#10'}'#10'}'#10'namespace std {'#10,
    '  using ::strlen; using ::memcpy; using ::memmove; using ::memset; using ::memcmp; using ::memchr;'#10'  using ::strcpy; using ::strncpy; using ::strcat; using ::strncat; using ::strcmp; using ::strncmp;'#10,
    '  using ::strcoll; using ::strxfrm; using ::strchr; using ::strrchr; using ::strstr; using ::strspn;'#10'  using ::strcspn; using ::strpbrk; using ::strtok; using ::strerror;'#10'}'#10'#endif'#10,
    '%%HEADER cctype ctype.h'#10'// <cctype> : classes de caracteres (page de code ASCII)'#10'#ifndef __CPPC_CCTYPE'#10'#define __CPPC_CCTYPE'#10'extern "C" {'#10'inline int isdigit(int c) { return c >= ''0'' && c <= ''9''; }'#10,
    'inline int isupper(int c) { return c >= ''A'' && c <= ''Z''; }'#10'inline int islower(int c) { return c >= ''a'' && c <= ''z''; }'#10'inline int isalpha(int c) { return isupper(c) || islower(c); }'#10,
    'inline int isalnum(int c) { return isalpha(c) || isdigit(c); }'#10'inline int isxdigit(int c) { return isdigit(c) || (c >= ''a'' && c <= ''f'') || (c >= ''A'' && c <= ''F''); }'#10,
    'inline int isspace(int c) { return c == '' '' || (c >= 9 && c <= 13); }'#10'inline int isblank(int c) { return c == '' '' || c == 9; }'#10'inline int iscntrl(int c) { return (c >= 0 && c < 32) || c == 127; }'#10,
    'inline int isprint(int c) { return c >= 32 && c < 127; }'#10'inline int isgraph(int c) { return c > 32 && c < 127; }'#10'inline int ispunct(int c) { return isgraph(c) && !isalnum(c); }'#10,
    'inline int isascii(int c) { return c >= 0 && c < 128; }'#10'inline int toupper(int c) { return islower(c) ? c - 32 : c; }'#10'inline int tolower(int c) { return isupper(c) ? c + 32 : c; }'#10'}'#10'namespace std {'#10,
    '  using ::isdigit; using ::isupper; using ::islower; using ::isalpha; using ::isalnum;'#10'  using ::isxdigit; using ::isspace; using ::isblank; using ::iscntrl; using ::isprint;'#10,
    '  using ::isgraph; using ::ispunct; using ::toupper; using ::tolower;'#10'}'#10'#endif'#10'%%HEADER cerrno errno.h'#10'// <cerrno> : numero de la derniere erreur'#10'#ifndef __CPPC_CERRNO'#10'#define __CPPC_CERRNO'#10,
    'extern "C" { int errno = 0; }'#10'#define EPERM 1'#10'#define ENOENT 2'#10'#define EIO 5'#10'#define EBADF 9'#10'#define ENOMEM 12'#10'#define EACCES 13'#10'#define EEXIST 17'#10'#define EINVAL 22'#10'#define EMFILE 24'#10,
    '#define ENOSPC 28'#10'#define EDOM 33'#10'#define ERANGE 34'#10'#endif'#10'%%HEADER cstdio stdio.h'#10'// <cstdio> : fichiers FILE, printf, scanf et leurs variantes'#10'#ifndef __CPPC_CSTDIO'#10'#define __CPPC_CSTDIO'#10,
    '#include <__cppc_fmt.h>'#10'#include <cstdarg>'#10'extern "C" {'#10'#define EOF (-1)'#10'#define BUFSIZ 512'#10'#define FILENAME_MAX 260'#10'#define FOPEN_MAX 64'#10'#define L_tmpnam 16'#10'#define TMP_MAX 1000'#10'#define SEEK_SET 0'#10,
    '#define SEEK_CUR 1'#10'#define SEEK_END 2'#10'#define _IOFBF 0'#10'#define _IOLBF 1'#10'#define _IONBF 2'#10#10'// drapeaux : 1 lecture, 2 ecriture, 4 fin, 8 erreur, 16 texte (CR LF),'#10,
    '// 32 ligne par ligne, 64 sans tampon, 128 mode en cours = ecriture'#10'struct FILE {'#10'  int fd;'#10'  int flags;'#10'  unsigned char* buf;'#10'  int pos, len, cap;'#10'  int ungot;'#10'  int open;'#10'};'#10'typedef long fpos_t;'#10#10,
    'FILE __cppc_files[FOPEN_MAX];'#10'unsigned char __cppc_iobuf[3][BUFSIZ];'#10'int __cppc_stdinit = 0;'#10#10'#if defined(__linux__)'#10'#define __CPPC_TEXT 0'#10'#else'#10'#define __CPPC_TEXT 16'#10'#endif'#10#10,
    'void __cppc_fflushall();'#10#10'void __cppc_stdio_init()'#10'{'#10'  if (__cppc_stdinit) return;'#10'  __cppc_stdinit = 1;'#10'  for (int i = 0; i < 3; i++) {'#10'    FILE* f = &__cppc_files[i];'#10'    f->fd = i;'#10,
    '    f->buf = __cppc_iobuf[i];'#10'    f->cap = BUFSIZ;'#10'    f->pos = f->len = 0;'#10'    f->ungot = -1;'#10'    f->open = 1;'#10'    f->flags = (i == 0 ? 1 : 2) | __CPPC_TEXT;'#10'    if (i == 2) f->flags |= 64;'#10,
    '    else if (__os_isconsole(i)) f->flags |= 32;'#10'  }'#10'  __cppc_flushall = __cppc_fflushall;'#10'}'#10#10'FILE* __cppc_stdf(int i) { __cppc_stdio_init(); return &__cppc_files[i]; }'#10'#define stdin (__cppc_stdf(0))'#10,
    '#define stdout (__cppc_stdf(1))'#10'#define stderr (__cppc_stdf(2))'#10#10'int __cppc_rawflush(FILE* f)'#10'{'#10'  if ((f->flags & 128) && f->len > 0) {'#10'    int n = __os_write(f->fd, f->buf, f->len);'#10,
    '    if (n != f->len) { f->flags |= 8; f->len = 0; return EOF; }'#10'    f->len = 0;'#10'  }'#10'  return 0;'#10'}'#10#10'int fflush(FILE* f)'#10'{'#10'  if (!f) { __cppc_fflushall(); return 0; }'#10'  if (!f->open) return EOF;'#10,
    '  if (f->flags & 128) return __cppc_rawflush(f);'#10'  // lecture : on rend ce qui n''a pas ete lu'#10'  if (f->len > f->pos && f->fd > 2) __os_seek(f->fd, -(f->len - f->pos), 1);'#10'  f->pos = f->len = 0;'#10,
    '  return 0;'#10'}'#10#10'void __cppc_fflushall()'#10'{'#10'  for (int i = 0; i < FOPEN_MAX; i++)'#10'    if (__cppc_files[i].open && (__cppc_files[i].flags & 128)) __cppc_rawflush(&__cppc_files[i]);'#10'}'#10#10,
    'void __cppc_towrite(FILE* f)'#10'{'#10'  if (!(f->flags & 128)) {'#10'    if (f->len > f->pos && f->fd > 2) __os_seek(f->fd, -(f->len - f->pos), 1);'#10'    f->pos = f->len = 0;'#10'    f->ungot = -1;'#10,
    '    f->flags |= 128;'#10'  }'#10'}'#10#10'void __cppc_fwrite_raw(FILE* f, const char* s, int n)'#10'{'#10'  __cppc_towrite(f);'#10'  for (int i = 0; i < n; i++) {'#10'    char c = s[i];'#10'    if (c == ''\n'' && (f->flags & 16)) {'#10,
    '      if (f->len >= f->cap) __cppc_rawflush(f);'#10'      f->buf[f->len++] = ''\r'';'#10'    }'#10'    if (f->len >= f->cap) __cppc_rawflush(f);'#10'    f->buf[f->len++] = c;'#10,
    '    if (c == ''\n'' && (f->flags & 32)) __cppc_rawflush(f);'#10'  }'#10'  if (f->flags & 64) __cppc_rawflush(f);'#10'}'#10#10'void __cppc_fput(void* f, const char* s, int n) { __cppc_fwrite_raw((FILE*)f, s, n); }'#10#10,
    'int __cppc_fill(FILE* f)'#10'{'#10'  if (f->flags & 128) { __cppc_rawflush(f); f->flags &= ~128; }'#10'  if (f->fd == 0) __cppc_rawflush(&__cppc_files[1]);'#10'  int n = __os_read(f->fd, f->buf, f->cap);'#10,
    '  f->pos = 0;'#10'  f->len = n > 0 ? n : 0;'#10'  if (n < 0) f->flags |= 8;'#10'  return n > 0;'#10'}'#10#10'int fgetc(FILE* f)'#10'{'#10'  if (!f->open) return EOF;'#10,
    '  if (f->ungot >= 0) { int c = f->ungot; f->ungot = -1; return c; }'#10'  for (;;) {'#10'    if (f->flags & 128) { __cppc_rawflush(f); f->flags &= ~128; f->pos = f->len = 0; }'#10'    if (f->pos >= f->len) {'#10,
    '      if (!__cppc_fill(f)) { f->flags |= 4; return EOF; }'#10'    }'#10'    int c = f->buf[f->pos++];'#10'    if (c == ''\r'' && (f->flags & 16)) continue;'#10'    return c;'#10'  }'#10'}'#10#10'int ungetc(int c, FILE* f)'#10'{'#10,
    '  if (c == EOF) return EOF;'#10'  f->ungot = (unsigned char)c;'#10'  f->flags &= ~4;'#10'  return c;'#10'}'#10#10'int getc(FILE* f) { return fgetc(f); }'#10'int getchar() { return fgetc(stdin); }'#10#10'int fputc(int c, FILE* f)'#10'{'#10,
    '  char ch = (char)c;'#10'  if (!f->open) return EOF;'#10'  __cppc_fwrite_raw(f, &ch, 1);'#10'  return (unsigned char)ch;'#10'}'#10'int putc(int c, FILE* f) { return fputc(c, f); }'#10,
    'int putchar(int c) { return fputc(c, stdout); }'#10#10'int fputs(const char* s, FILE* f)'#10'{'#10'  if (!f->open) return EOF;'#10'  __cppc_fwrite_raw(f, s, __cppc_strlen(s));'#10'  return (f->flags & 8) ? EOF : 1;'#10'}'#10#10,
    'int puts(const char* s)'#10'{'#10'  FILE* f = stdout;'#10'  __cppc_fwrite_raw(f, s, __cppc_strlen(s));'#10'  __cppc_fwrite_raw(f, "\n", 1);'#10'  return (f->flags & 8) ? EOF : 1;'#10'}'#10#10'char* fgets(char* s, int n, FILE* f)'#10,
    '{'#10'  int i = 0;'#10'  if (n <= 0) return 0;'#10'  while (i < n - 1) {'#10'    int c = fgetc(f);'#10'    if (c == EOF) break;'#10'    s[i++] = (char)c;'#10'    if (c == ''\n'') break;'#10'  }'#10'  if (i == 0) return 0;'#10'  s[i] = 0;'#10,
    '  return s;'#10'}'#10#10'char* gets(char* s)'#10'{'#10'  int i = 0;'#10'  for (;;) {'#10'    int c = fgetc(stdin);'#10'    if (c == EOF) { if (i == 0) return 0; break; }'#10'    if (c == ''\n'') break;'#10'    s[i++] = (char)c;'#10'  }'#10,
    '  s[i] = 0;'#10'  return s;'#10'}'#10#10'size_t fwrite(const void* p, size_t sz, size_t n, FILE* f)'#10'{'#10'  if (!f->open || sz == 0) return 0;'#10'  // binaire : pas de conversion des fins de ligne'#10'  int fl = f->flags;'#10,
    '  f->flags &= ~(16 | 32);'#10'  __cppc_fwrite_raw(f, (const char*)p, sz * n);'#10'  f->flags = (f->flags & ~(16 | 32)) | (fl & (16 | 32));'#10'  if (f->flags & 8) return 0;'#10'  return n;'#10'}'#10#10,
    'size_t fread(void* p, size_t sz, size_t n, FILE* f)'#10'{'#10'  if (!f->open || sz == 0) return 0;'#10'  unsigned char* d = (unsigned char*)p;'#10'  size_t total = sz * n, k = 0;'#10'  int fl = f->flags;'#10,
    '  f->flags &= ~16;'#10'  while (k < total) {'#10'    int c = fgetc(f);'#10'    if (c == EOF) break;'#10'    d[k++] = (unsigned char)c;'#10'  }'#10'  f->flags = (f->flags & ~16) | (fl & 16);'#10'  return k / sz;'#10'}'#10#10,
    '// ouvre le fichier dans l''emplacement f (fopen, freopen)'#10'FILE* __cppc_fopen_in(FILE* f, const char* name, const char* mode)'#10'{'#10'  int m = 0, plus = 0, bin = 0;'#10'  char k = mode[0];'#10,
    '  for (const char* p = mode + 1; *p; p++) { if (*p == ''+'') plus = 1; if (*p == ''b'') bin = 1; }'#10'  int fd;'#10'  if (k == ''r'') fd = __os_open(name, plus ? 3 : 0);'#10'  else if (k == ''w'') {'#10,
    '    fd = __os_open(name, 1);'#10'    if (fd >= 0 && plus) { __os_close(fd); fd = __os_open(name, 3); }'#10'  }'#10,
    '  else if (k == ''a'') { fd = __os_open(name, plus ? 4 : 2); if (fd >= 0 && plus) __os_seek(fd, 0, 2); }'#10'  else return 0;'#10'  if (fd < 0) return 0;'#10'  f->fd = fd;'#10,
    '  if (!f->buf) f->buf = (unsigned char*)malloc(BUFSIZ);'#10'  f->cap = BUFSIZ;'#10'  f->pos = f->len = 0;'#10'  f->ungot = -1;'#10'  f->open = 1;'#10'  m = (k == ''r'' ? 1 : 2) | (plus ? 3 : 0);'#10,
    '  f->flags = m | (bin ? 0 : __CPPC_TEXT) | (k == ''r'' ? 0 : 128);'#10'  return f;'#10'}'#10#10'FILE* fopen(const char* name, const char* mode)'#10'{'#10'  __cppc_stdio_init();'#10'  for (int i = 3; i < FOPEN_MAX; i++)'#10,
    '    if (!__cppc_files[i].open) return __cppc_fopen_in(&__cppc_files[i], name, mode);'#10'  return 0;'#10'}'#10#10'int fclose(FILE* f)'#10'{'#10'  if (!f || !f->open) return EOF;'#10'  int r = 0;'#10,
    '  if (f->flags & 128) r = __cppc_rawflush(f);'#10'  if (f->fd > 2) __os_close(f->fd);'#10'  f->open = 0;'#10'  f->flags = 0;'#10'  return r;'#10'}'#10#10'FILE* freopen(const char* name, const char* mode, FILE* f)'#10'{'#10,
    '  __cppc_stdio_init();'#10'  if (!f) return fopen(name, mode);'#10'  fclose(f);'#10'  return __cppc_fopen_in(f, name, mode);'#10'}'#10#10'int fseek(FILE* f, long ofs, int origin)'#10'{'#10,
    '  if (f->flags & 128) __cppc_rawflush(f);'#10'  else if (origin == 1) ofs -= (f->len - f->pos) + (f->ungot >= 0 ? 1 : 0);'#10'  f->pos = f->len = 0;'#10'  f->ungot = -1;'#10'  f->flags &= ~4;'#10,
    '  return __os_seek(f->fd, ofs, origin) < 0 ? -1 : 0;'#10'}'#10#10'long ftell(FILE* f)'#10'{'#10'  int p = __os_seek(f->fd, 0, 1);'#10'  if (p < 0) return -1;'#10'  if (f->flags & 128) return p + f->len;'#10,
    '  return p - (f->len - f->pos) - (f->ungot >= 0 ? 1 : 0);'#10'}'#10#10'void rewind(FILE* f) { fseek(f, 0, 0); f->flags &= ~8; }'#10'int fgetpos(FILE* f, fpos_t* p) { *p = ftell(f); return 0; }'#10,
    'int fsetpos(FILE* f, const fpos_t* p) { return fseek(f, *p, 0); }'#10'int feof(FILE* f) { return (f->flags & 4) != 0; }'#10'int ferror(FILE* f) { return (f->flags & 8) != 0; }'#10,
    'void clearerr(FILE* f) { f->flags &= ~(4 | 8); }'#10'int fileno(FILE* f) { return f->fd; }'#10'void setbuf(FILE* f, char* b) { if (!b) f->flags |= 64; }'#10'int setvbuf(FILE* f, char* b, int mode, size_t n)'#10'{'#10,
    '  if (mode == _IONBF) f->flags |= 64;'#10'  else if (mode == _IOLBF) f->flags |= 32;'#10'  return 0;'#10'}'#10#10'int remove(const char* name) { return __os_delete(name) ? 0 : -1; }'#10,
    'int rename(const char* a, const char* b) { return __os_rename(a, b) ? 0 : -1; }'#10'int __cppc_tmpn = 0;'#10'char __cppc_tmpbuf[L_tmpnam];'#10'char* tmpnam(char* s)'#10'{'#10'  if (!s) s = __cppc_tmpbuf;'#10'  for (;;) {'#10,
    '    __cppc_tmpn++;'#10'    s[0] = ''T''; s[1] = ''M''; s[2] = ''P'';'#10'    int n = __cppc_tmpn;'#10'    for (int i = 7; i >= 3; i--) { s[i] = (char)(''0'' + n % 10); n /= 10; }'#10,
    '    s[8] = ''.''; s[9] = ''T''; s[10] = ''M''; s[11] = ''P''; s[12] = 0;'#10'    if (!__os_exists(s)) return s;'#10'  }'#10'}'#10'FILE* tmpfile() { return fopen(tmpnam(0), "w+b"); }'#10#10'void perror(const char* s)'#10'{'#10,
    '  if (s && *s) { fputs(s, stderr); fputs(": ", stderr); }'#10'  fputs(__os_error ? "erreur du syst\x8Ame" : "erreur", stderr);'#10'  fputs("\n", stderr);'#10'}'#10#10'// ---------------- printf ----------------'#10#10,
    'int vfprintf(FILE* f, const char* fmt, va_list ap)'#10'{'#10'  __cppc_sink o;'#10'  o.buf = 0; o.cap = 0; o.n = 0; o.f = f; o.put = __cppc_fput;'#10'  return __cppc_vformat(&o, fmt, ap);'#10'}'#10,
    'int vprintf(const char* fmt, va_list ap) { return vfprintf(stdout, fmt, ap); }'#10'int vsnprintf(char* s, size_t n, const char* fmt, va_list ap)'#10'{'#10'  __cppc_sink o;'#10,
    '  o.buf = s; o.cap = n; o.n = 0; o.f = 0; o.put = 0;'#10'  return __cppc_vformat(&o, fmt, ap);'#10'}'#10'int vsprintf(char* s, const char* fmt, va_list ap) { return vsnprintf(s, 0x7FFFFFFF, fmt, ap); }'#10#10,
    'int printf(const char* fmt, ...)'#10'{'#10'  va_list ap;'#10'  va_start(ap, fmt);'#10'  int r = vfprintf(stdout, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10'int fprintf(FILE* f, const char* fmt, ...)'#10'{'#10'  va_list ap;'#10,
    '  va_start(ap, fmt);'#10'  int r = vfprintf(f, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10'int sprintf(char* s, const char* fmt, ...)'#10'{'#10'  va_list ap;'#10'  va_start(ap, fmt);'#10,
    '  int r = vsnprintf(s, 0x7FFFFFFF, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10'int snprintf(char* s, size_t n, const char* fmt, ...)'#10'{'#10'  va_list ap;'#10'  va_start(ap, fmt);'#10'  int r = vsnprintf(s, n, fmt, ap);'#10,
    '  va_end(ap);'#10'  return r;'#10'}'#10#10'// ---------------- scanf ----------------'#10#10'struct __cppc_src { FILE* f; const char* s; int pos; int cnt; };'#10#10'int __cppc_sget(__cppc_src* in)'#10'{'#10'  int c;'#10,
    '  if (in->f) c = fgetc(in->f);'#10'  else { c = (unsigned char)in->s[in->pos]; if (c) in->pos++; else c = EOF; }'#10'  if (c != EOF) in->cnt++;'#10'  return c;'#10'}'#10'void __cppc_sunget(__cppc_src* in, int c)'#10'{'#10,
    '  if (c == EOF) return;'#10'  in->cnt--;'#10'  if (in->f) ungetc(c, in->f); else in->pos--;'#10'}'#10#10'int __cppc_vscan(__cppc_src* in, const char* fmt, va_list ap)'#10'{'#10'  int count = 0, c;'#10'  char tok[400];'#10,
    '  while (*fmt) {'#10'    if (*fmt == '' '' || (*fmt >= 9 && *fmt <= 13)) {'#10'      do c = __cppc_sget(in); while (c == '' '' || (c >= 9 && c <= 13));'#10'      __cppc_sunget(in, c);'#10'      fmt++;'#10'      continue;'#10,
    '    }'#10'    if (*fmt != ''%'' || fmt[1] == ''%'') {'#10'      if (*fmt == ''%'') fmt++;'#10'      c = __cppc_sget(in);'#10,
    '      if (c != (unsigned char)*fmt) { __cppc_sunget(in, c); return c == EOF && count == 0 ? EOF : count; }'#10'      fmt++;'#10'      continue;'#10'    }'#10'    fmt++;'#10,
    '    int skip = 0, width = 0, lng = 0, half = 0;'#10'    if (*fmt == ''*'') { skip = 1; fmt++; }'#10'    while (*fmt >= ''0'' && *fmt <= ''9'') width = width * 10 + (*fmt++ - ''0'');'#10'    for (;;) {'#10,
    '      if (*fmt == ''l'') lng++;'#10'      else if (*fmt == ''L'' || *fmt == ''q'' || *fmt == ''j'') lng = 2;'#10'      else if (*fmt == ''h'') half++;'#10'      else if (*fmt == ''z'' || *fmt == ''t'') { }'#10'      else break;'#10,
    '      fmt++;'#10'    }'#10'    char k = *fmt++;'#10'    if (k == ''n'') { if (!skip) *__builtin_va_arg(ap, int*) = in->cnt; continue; }'#10'    if (k != ''c'' && k != ''['') {'#10,
    '      do c = __cppc_sget(in); while (c == '' '' || (c >= 9 && c <= 13));'#10'      __cppc_sunget(in, c);'#10'      if (c == EOF) return count == 0 ? EOF : count;'#10'    }'#10,
    '    if (width <= 0) width = k == ''c'' ? 1 : 390;'#10'    if (width > 390) width = 390;'#10'    if (k == ''c'') {'#10'      char* d = skip ? 0 : __builtin_va_arg(ap, char*);'#10'      for (int i = 0; i < width; i++) {'#10,
    '        c = __cppc_sget(in);'#10'        if (c == EOF) return count == 0 ? EOF : count;'#10'        if (d) d[i] = (char)c;'#10'      }'#10'      if (d) count++;'#10'      continue;'#10'    }'#10'    if (k == ''s'' || k == ''['') {'#10,
    '      char set[256];'#10'      int neg = 0;'#10'      for (int i = 0; i < 256; i++) set[i] = 0;'#10'      if (k == ''['') {'#10'        if (*fmt == ''^'') { neg = 1; fmt++; }'#10,
    '        if (*fmt == '']'') { set['']''] = 1; fmt++; }'#10'        while (*fmt && *fmt != '']'') {'#10'          if (fmt[1] == ''-'' && fmt[2] && fmt[2] != '']'') {'#10,
    '            for (int ch = (unsigned char)fmt[0]; ch <= (unsigned char)fmt[2]; ch++) set[ch] = 1;'#10'            fmt += 3;'#10'          } else set[(unsigned char)*fmt++] = 1;'#10'        }'#10,
    '        if (*fmt) fmt++;'#10'      } else {'#10'        neg = 1;'#10'        set['' ''] = 1; for (int i = 9; i <= 13; i++) set[i] = 1;'#10'      }'#10'      char* d = skip ? 0 : __builtin_va_arg(ap, char*);'#10,
    '      int n = 0;'#10'      while (n < width) {'#10'        c = __cppc_sget(in);'#10'        if (c == EOF || (set[c] != 0) == (neg != 0)) { __cppc_sunget(in, c); break; }'#10'        if (d) d[n] = (char)c;'#10,
    '        n++;'#10'      }'#10'      if (n == 0) return count;'#10'      if (d) { d[n] = 0; count++; }'#10'      continue;'#10'    }'#10'    // nombre : on lit le plus long prefixe plausible'#10'    int n = 0;'#10,
    '    int isf = k == ''f'' || k == ''e'' || k == ''g'' || k == ''E'' || k == ''G'' || k == ''a'';'#10'    c = __cppc_sget(in);'#10'    if ((c == ''+'' || c == ''-'') && n < width) { tok[n++] = (char)c; c = __cppc_sget(in); }'#10,
    '    int base = k == ''x'' || k == ''X'' || k == ''p'' ? 16 : k == ''o'' ? 8 : k == ''i'' ? 0 : 10;'#10'    if (!isf) {'#10'      if ((base == 0 || base == 16) && c == ''0'' && n < width) {'#10,
    '        tok[n++] = (char)c; c = __cppc_sget(in);'#10'        if ((c == ''x'' || c == ''X'') && n < width) { tok[n++] = (char)c; c = __cppc_sget(in); base = 16; }'#10'        else if (base == 0) base = 8;'#10'      }'#10,
    '      if (base == 0) base = 10;'#10'      while (n < width && c != EOF && __cppc_digval(c) < base) { tok[n++] = (char)c; c = __cppc_sget(in); }'#10'    } else {'#10'      int dot = 0, ex = 0;'#10,
    '      while (n < width && c != EOF) {'#10'        if (c >= ''0'' && c <= ''9'') { }'#10'        else if (c == ''.'' && !dot && !ex) dot = 1;'#10'        else if ((c == ''e'' || c == ''E'') && !ex && n > 0) {'#10,
    '          ex = 1;'#10'          tok[n++] = (char)c; c = __cppc_sget(in);'#10'          if ((c == ''+'' || c == ''-'') && n < width) { tok[n++] = (char)c; c = __cppc_sget(in); }'#10'          continue;'#10'        }'#10,
    '        else break;'#10'        tok[n++] = (char)c;'#10'        c = __cppc_sget(in);'#10'      }'#10'    }'#10'    __cppc_sunget(in, c);'#10'    tok[n] = 0;'#10,
    '    if (n == 0 || (n == 1 && (tok[0] == ''+'' || tok[0] == ''-''))) return count;'#10'    if (skip) continue;'#10'    if (isf) {'#10'      double v = __cppc_strtod(tok, 0);'#10,
    '      if (lng) *__builtin_va_arg(ap, double*) = v;'#10'      else *__builtin_va_arg(ap, float*) = (float)v;'#10'    } else {'#10'      int ng, ov;'#10,
    '      unsigned long long u = __cppc_strtou(tok, 0, base, &ng, &ov);'#10'      if (ng) u = -u;'#10'      if (k == ''p'') *__builtin_va_arg(ap, void**) = (void*)(unsigned)u;'#10,
    '      else if (lng >= 2) *__builtin_va_arg(ap, long long*) = (long long)u;'#10'      else if (half >= 2) *__builtin_va_arg(ap, char*) = (char)u;'#10,
    '      else if (half == 1) *__builtin_va_arg(ap, short*) = (short)u;'#10'      else *__builtin_va_arg(ap, int*) = (int)u;'#10'    }'#10'    count++;'#10'  }'#10'  return count;'#10'}'#10#10,
    'int vfscanf(FILE* f, const char* fmt, va_list ap)'#10'{'#10'  __cppc_src in; in.f = f; in.s = 0; in.pos = 0; in.cnt = 0;'#10'  return __cppc_vscan(&in, fmt, ap);'#10'}'#10,
    'int vscanf(const char* fmt, va_list ap) { return vfscanf(stdin, fmt, ap); }'#10'int vsscanf(const char* s, const char* fmt, va_list ap)'#10'{'#10'  __cppc_src in; in.f = 0; in.s = s; in.pos = 0; in.cnt = 0;'#10,
    '  return __cppc_vscan(&in, fmt, ap);'#10'}'#10'int scanf(const char* fmt, ...)'#10'{'#10'  va_list ap;'#10'  va_start(ap, fmt);'#10'  int r = vfscanf(stdin, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10,
    'int fscanf(FILE* f, const char* fmt, ...)'#10'{'#10'  va_list ap;'#10'  va_start(ap, fmt);'#10'  int r = vfscanf(f, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10'int sscanf(const char* s, const char* fmt, ...)'#10'{'#10,
    '  va_list ap;'#10'  va_start(ap, fmt);'#10'  int r = vsscanf(s, fmt, ap);'#10'  va_end(ap);'#10'  return r;'#10'}'#10'}'#10'namespace std {'#10'  using ::FILE; using ::fpos_t;'#10,
    '  using ::fopen; using ::fclose; using ::freopen; using ::fflush; using ::fgetc; using ::getc;'#10'  using ::getchar; using ::ungetc; using ::fputc; using ::putc; using ::putchar; using ::fputs;'#10,
    '  using ::puts; using ::fgets; using ::fread; using ::fwrite; using ::fseek; using ::ftell;'#10'  using ::rewind; using ::fgetpos; using ::fsetpos; using ::feof; using ::ferror; using ::clearerr;'#10,
    '  using ::remove; using ::rename; using ::tmpnam; using ::tmpfile; using ::perror; using ::setbuf;'#10'  using ::setvbuf; using ::printf; using ::fprintf; using ::sprintf; using ::snprintf;'#10,
    '  using ::vprintf; using ::vfprintf; using ::vsprintf; using ::vsnprintf; using ::scanf;'#10'  using ::fscanf; using ::sscanf; using ::vscanf; using ::vfscanf; using ::vsscanf;'#10'}'#10'#endif'#10,
    '%%HEADER stdexcept exception new typeinfo typeinfo.h new.h'#10'// <stdexcept>, <exception>, <new>, <typeinfo> : classes d''exceptions de la'#10,
    '// bibliotheque (std::exception, bad_alloc, bad_cast... sont dans le support'#10'// d''execution)'#10'#ifndef __CPPC_STDEXCEPT'#10'#define __CPPC_STDEXCEPT'#10'namespace std {'#10,
    '  class __cppc_msgexc : public exception {'#10'    char* __m;'#10'  public:'#10'    __cppc_msgexc(const char* m)'#10'    {'#10'      unsigned n = __cppc_strlen(m);'#10'      __m = (char*)malloc(n + 1);'#10,
    '      __memmove(__m, m, n + 1);'#10'    }'#10'    __cppc_msgexc(const __cppc_msgexc& o)'#10'    {'#10'      unsigned n = __cppc_strlen(o.__m);'#10'      __m = (char*)malloc(n + 1);'#10'      __memmove(__m, o.__m, n + 1);'#10,
    '    }'#10'    __cppc_msgexc& operator=(const __cppc_msgexc& o)'#10'    {'#10'      if (this != &o) {'#10'        unsigned n = __cppc_strlen(o.__m);'#10'        char* p = (char*)malloc(n + 1);'#10,
    '        __memmove(p, o.__m, n + 1);'#10'        free(__m);'#10'        __m = p;'#10'      }'#10'      return *this;'#10'    }'#10'    virtual ~__cppc_msgexc() { free(__m); }'#10,
    '    virtual const char* what() const { return __m; }'#10'  };'#10'  class logic_error : public __cppc_msgexc { public: explicit logic_error(const char* m) : __cppc_msgexc(m) {} template <class __S> explicit l',
    'ogic_error(const __S& s) : __cppc_msgexc(s.c_str()) {} };'#10'  class domain_error : public logic_error { public: explicit domain_error(const char* m) : logic_error(m) {} template <class __S> explicit dom',
    'ain_error(const __S& s) : logic_error(s.c_str()) {} };'#10'  class invalid_argument : public logic_error { public: explicit invalid_argument(const char* m) : logic_error(m) {} template <class __S> explici',
    't invalid_argument(const __S& s) : logic_error(s.c_str()) {} };'#10,
    '  class length_error : public logic_error { public: explicit length_error(const char* m) : logic_error(m) {} template <class __S> explicit length_error(const __S& s) : logic_error(s.c_str()) {} };'#10,
    '  class out_of_range : public logic_error { public: explicit out_of_range(const char* m) : logic_error(m) {} template <class __S> explicit out_of_range(const __S& s) : logic_error(s.c_str()) {} };'#10,
    '  class runtime_error : public __cppc_msgexc { public: explicit runtime_error(const char* m) : __cppc_msgexc(m) {} template <class __S> explicit runtime_error(const __S& s) : __cppc_msgexc(s.c_str()) ',
    '{} };'#10'  class range_error : public runtime_error { public: explicit range_error(const char* m) : runtime_error(m) {} template <class __S> explicit range_error(const __S& s) : runtime_error(s.c_str()) ',
    '{} };'#10'  class overflow_error : public runtime_error { public: explicit overflow_error(const char* m) : runtime_error(m) {} template <class __S> explicit overflow_error(const __S& s) : runtime_error(s.',
    'c_str()) {} };'#10'  class underflow_error : public runtime_error { public: explicit underflow_error(const char* m) : runtime_error(m) {} template <class __S> explicit underflow_error(const __S& s) : runt',
    'ime_error(s.c_str()) {} };'#10'  struct nothrow_t { };'#10'  const nothrow_t nothrow = nothrow_t();'#10'}'#10'inline void* operator new(size_t n, const std::nothrow_t&) { return malloc(n ? n : 1); }'#10,
    'inline void* operator new[](size_t n, const std::nothrow_t&) { return malloc(n ? n : 1); }'#10'#endif'#10'%%HEADER cstdlib stdlib.h malloc.h'#10,
    '// <cstdlib> : conversions, nombres pseudo-aleatoires, tri, recherche,'#10'// memoire dynamique (malloc, free... sont dans le support d''execution)'#10'#ifndef __CPPC_CSTDLIB'#10'#define __CPPC_CSTDLIB'#10,
    '#include <__cppc_fmt.h>'#10'#include <cerrno>'#10'#define EXIT_SUCCESS 0'#10'#define EXIT_FAILURE 1'#10'#define RAND_MAX 32767'#10'#define MB_CUR_MAX 1'#10'extern "C" {'#10'struct div_t { int quot, rem; };'#10,
    'struct ldiv_t { long quot, rem; };'#10'struct lldiv_t { long long quot, rem; };'#10'inline int abs(int x) { return x < 0 ? -x : x; }'#10'inline long labs(long x) { return x < 0 ? -x : x; }'#10,
    'inline long long llabs(long long x) { return x < 0 ? -x : x; }'#10'inline div_t div(int a, int b) { div_t r; r.quot = a / b; r.rem = a % b; return r; }'#10,
    'inline ldiv_t ldiv(long a, long b) { ldiv_t r; r.quot = a / b; r.rem = a % b; return r; }'#10'inline lldiv_t lldiv(long long a, long long b) { lldiv_t r; r.quot = a / b; r.rem = a % b; return r; }'#10,
    'double strtod(const char* s, char** e)'#10'{'#10'  const char* p;'#10'  double v = __cppc_strtod(s, &p);'#10'  if (e) *e = (char*)p;'#10'  return v;'#10'}'#10,
    'float strtof(const char* s, char** e) { return (float)strtod(s, e); }'#10'long double strtold(const char* s, char** e) { return strtod(s, e); }'#10'double atof(const char* s) { return __cppc_strtod(s, 0); }'#10,
    'long long strtoll(const char* s, char** e, int base)'#10'{'#10'  const char* p; int ng, ov;'#10'  unsigned long long u = __cppc_strtou(s, &p, base, &ng, &ov);'#10'  if (e) *e = (char*)p;'#10,
    '  if (ov || u > (ng ? 0x8000000000000000ULL : 0x7FFFFFFFFFFFFFFFULL)) { errno = ERANGE; return ng ? (-0x7FFFFFFFFFFFFFFFLL - 1) : 0x7FFFFFFFFFFFFFFFLL; }'#10'  return ng ? -(long long)u : (long long)u;'#10'}'#10,
    'unsigned long long strtoull(const char* s, char** e, int base)'#10'{'#10'  const char* p; int ng, ov;'#10'  unsigned long long u = __cppc_strtou(s, &p, base, &ng, &ov);'#10'  if (e) *e = (char*)p;'#10,
    '  if (ov) { errno = ERANGE; return 0xFFFFFFFFFFFFFFFFULL; }'#10'  return ng ? -u : u;'#10'}'#10'long strtol(const char* s, char** e, int base)'#10'{'#10'  long long v = strtoll(s, e, base);'#10,
    '  if (v > 2147483647LL) { errno = ERANGE; return 2147483647; }'#10'  if (v < -2147483647LL - 1) { errno = ERANGE; return -2147483647 - 1; }'#10'  return (long)v;'#10'}'#10,
    'unsigned long strtoul(const char* s, char** e, int base)'#10'{'#10'  unsigned long long v = strtoull(s, e, base);'#10'  if (v > 0xFFFFFFFFULL && (long long)v > 0) { errno = ERANGE; return 0xFFFFFFFF; }'#10,
    '  return (unsigned long)v;'#10'}'#10'int atoi(const char* s) { return (int)strtol(s, 0, 10); }'#10'long atol(const char* s) { return strtol(s, 0, 10); }'#10,
    'long long atoll(const char* s) { return strtoll(s, 0, 10); }'#10'char* __cppc_itoa(long long v, char* s, int base, int sgn)'#10'{'#10'  char t[70];'#10'  unsigned long long u = (unsigned long long)v;'#10'  int neg = 0;'#10,
    '  if (sgn && v < 0 && base == 10) { neg = 1; u = (unsigned long long)(-v); }'#10'  int n = __cppc_utoa(u, base, 0, t);'#10'  int k = 0;'#10'  if (neg) s[k++] = ''-'';'#10'  for (int i = 0; i < n; i++) s[k++] = t[i];'#10,
    '  s[k] = 0;'#10'  return s;'#10'}'#10'char* itoa(int v, char* s, int base) { return __cppc_itoa(base == 10 ? (long long)v : (long long)(unsigned)v, s, base, 1); }'#10,
    'char* ltoa(long v, char* s, int base) { return itoa((int)v, s, base); }'#10'char* ultoa(unsigned long v, char* s, int base) { return __cppc_itoa((long long)v, s, base, 0); }'#10'unsigned __cppc_seed = 1;'#10,
    'int rand()'#10'{'#10'  __cppc_seed = __cppc_seed * 214013 + 2531011;'#10'  return (__cppc_seed >> 16) & 0x7FFF;'#10'}'#10'void srand(unsigned s) { __cppc_seed = s; }'#10'int random(int n) { return n > 0 ? rand() % n : 0; }'#10,
    'void __cppc_swapb(char* a, char* b, size_t n)'#10'{'#10'  for (size_t i = 0; i < n; i++) { char c = a[i]; a[i] = b[i]; b[i] = c; }'#10'}'#10,
    'void __cppc_qsort(char* b, size_t n, size_t sz, int (*cmp)(const void*, const void*))'#10'{'#10'  while (n > 1) {'#10'    if (n < 8) {'#10'      for (size_t i = 1; i < n; i++)'#10,
    '        for (size_t j = i; j > 0 && cmp(b + (j - 1) * sz, b + j * sz) > 0; j--)'#10'          __cppc_swapb(b + (j - 1) * sz, b + j * sz, sz);'#10'      return;'#10'    }'#10,
    '    __cppc_swapb(b, b + (n / 2) * sz, sz);'#10'    size_t last = 0;'#10'    for (size_t i = 1; i < n; i++)'#10'      if (cmp(b + i * sz, b) < 0) { last++; __cppc_swapb(b + last * sz, b + i * sz, sz); }'#10,
    '    __cppc_swapb(b, b + last * sz, sz);'#10'    // recursion sur la plus petite partie'#10'    if (last < n - last - 1) { __cppc_qsort(b, last, sz, cmp); b += (last + 1) * sz; n = n - last - 1; }'#10,
    '    else { __cppc_qsort(b + (last + 1) * sz, n - last - 1, sz, cmp); n = last; }'#10'  }'#10'}'#10,
    'void qsort(void* b, size_t n, size_t sz, int (*cmp)(const void*, const void*)) { __cppc_qsort((char*)b, n, sz, cmp); }'#10,
    'void* bsearch(const void* key, const void* b, size_t n, size_t sz, int (*cmp)(const void*, const void*))'#10'{'#10'  size_t lo = 0, hi = n;'#10'  while (lo < hi) {'#10'    size_t m = (lo + hi) / 2;'#10,
    '    const char* p = (const char*)b + m * sz;'#10'    int c = cmp(key, p);'#10'    if (c == 0) return (void*)p;'#10'    if (c < 0) hi = m; else lo = m + 1;'#10'  }'#10'  return 0;'#10'}'#10,
    'int system(const char* cmd) { return -1; }'#10'}'#10'namespace std {'#10'  using ::div_t; using ::ldiv_t; using ::lldiv_t; using ::abs; using ::labs; using ::llabs;'#10,
    '  using ::div; using ::ldiv; using ::lldiv; using ::strtod; using ::strtof; using ::strtold;'#10'  using ::atof; using ::strtol; using ::strtoul; using ::strtoll; using ::strtoull; using ::atoi;'#10,
    '  using ::atol; using ::atoll; using ::rand; using ::srand; using ::qsort; using ::bsearch;'#10'  using ::system; using ::getenv; using ::exit; using ::abort; using ::atexit; using ::_Exit;'#10,
    '  using ::malloc; using ::calloc; using ::realloc; using ::free;'#10'  inline long abs(long x) { return x < 0 ? -x : x; }'#10'  inline long long abs(long long x) { return x < 0 ? -x : x; }'#10'}'#10'#endif'#10,
    '%%HEADER cmath math.h'#10'// <cmath> : fonctions mathematiques (coprocesseur x87)'#10'#ifndef __CPPC_CMATH'#10'#define __CPPC_CMATH'#10'#define M_PI 3.14159265358979323846'#10'#define M_E 2.7182818284590452354'#10,
    '#define M_SQRT2 1.41421356237309504880'#10'#define M_LN2 0.69314718055994530942'#10'#define M_LN10 2.30258509299404568402'#10'#define HUGE_VAL (__cppc_inf())'#10'#define INFINITY (__cppc_inf())'#10,
    '#define NAN (__cppc_nan())'#10'extern "C" {'#10'inline double __cppc_nan() { double z = 0.0; return z / z; }'#10'inline double __cppc_inf() { double z = 0.0; return 1.0 / z; }'#10,
    'inline double sqrt(double x) { return __fsqrt(x); }'#10'inline double sin(double x) { return __fsin(x); }'#10'inline double cos(double x) { return __fcos(x); }'#10,
    'inline double tan(double x) { return __ftan(x); }'#10'inline double atan(double x) { return __fatan(x); }'#10'inline double atan2(double y, double x) { return __fatan2(y, x); }'#10,
    'inline double exp(double x) { return __fexp(x); }'#10'inline double log(double x) { return __flog(x); }'#10'inline double log10(double x) { return __flog(x) * 0.43429448190325182765; }'#10,
    'inline double log2(double x) { return __flog(x) * 1.44269504088896340736; }'#10'inline double log1p(double x) { return __flog(1.0 + x); }'#10'inline double expm1(double x) { return __fexp(x) - 1.0; }'#10,
    'inline double exp2(double x) { return __fexp(x * 0.69314718055994530942); }'#10'inline double floor(double x) { return __ffloor(x); }'#10'inline double ceil(double x) { return __fceil(x); }'#10,
    'inline double trunc(double x) { return __ftrunc(x); }'#10'inline double fabs(double x) { return __ffabs(x); }'#10'inline double fmod(double x, double y) { return __ffmod(x, y); }'#10,
    'inline double round(double x) { return x < 0 ? -__ffloor(-x + 0.5) : __ffloor(x + 0.5); }'#10'inline long lround(double x) { return (long)round(x); }'#10,
    'inline long long llround(double x) { return (long long)round(x); }'#10'inline double rint(double x) { return __frint(x); }'#10'inline double nearbyint(double x) { return __frint(x); }'#10,
    'inline long lrint(double x) { return (long)__frint(x); }'#10'inline double asin(double x) { return __fatan2(x, __fsqrt(1.0 - x * x)); }'#10,
    'inline double acos(double x) { return __fatan2(__fsqrt(1.0 - x * x), x); }'#10'inline double sinh(double x) { double e = __fexp(x); return (e - 1.0 / e) / 2.0; }'#10,
    'inline double cosh(double x) { double e = __fexp(x); return (e + 1.0 / e) / 2.0; }'#10'inline double tanh(double x)'#10'{'#10'  if (x > 20) return 1.0;'#10'  if (x < -20) return -1.0;'#10'  double e = __fexp(2.0 * x);'#10,
    '  return (e - 1.0) / (e + 1.0);'#10'}'#10'inline double asinh(double x) { return __flog(x + __fsqrt(x * x + 1.0)); }'#10'inline double acosh(double x) { return __flog(x + __fsqrt(x * x - 1.0)); }'#10,
    'inline double atanh(double x) { return 0.5 * __flog((1.0 + x) / (1.0 - x)); }'#10'double pow(double x, double y)'#10'{'#10'  if (y == 0.0) return 1.0;'#10'  if (x == 0.0) return y > 0 ? 0.0 : 1.0 / x;'#10,
    '  double iy = __ffloor(y);'#10'  if (iy == y && y >= -2147483647.0 && y <= 2147483647.0) {'#10'    // puissance entiere exacte par carres successifs'#10'    long long n = (long long)y;'#10'    int neg = n < 0;'#10,
    '    if (neg) n = -n;'#10'    double r = 1.0, b = x;'#10'    while (n) { if (n & 1) r *= b; b *= b; n >>= 1; }'#10'    return neg ? 1.0 / r : r;'#10'  }'#10'  if (x < 0) return __cppc_nan();'#10,
    '  return __fexp(y * __flog(x));'#10'}'#10'inline double cbrt(double x)'#10'{'#10'  if (x == 0.0) return 0.0;'#10'  double r = x < 0 ? -__fexp(__flog(-x) / 3.0) : __fexp(__flog(x) / 3.0);'#10,
    '  r = r - (r * r * r - x) / (3.0 * r * r);'#10'  return r;'#10'}'#10'inline double hypot(double x, double y) { return __fsqrt(x * x + y * y); }'#10'inline double frexp(double x, int* e)'#10'{'#10'  *e = 0;'#10,
    '  if (x == 0.0 || __fisnan(x)) return x;'#10'  double a = __ffabs(x);'#10'  while (a >= 1.0) { a /= 2.0; (*e)++; }'#10'  while (a < 0.5) { a *= 2.0; (*e)--; }'#10'  return x < 0 ? -a : a;'#10'}'#10,
    'inline double ldexp(double x, int e)'#10'{'#10'  while (e > 0) { x *= 2.0; e--; }'#10'  while (e < 0) { x /= 2.0; e++; }'#10'  return x;'#10'}'#10,
    'inline double modf(double x, double* ip) { double t = __ftrunc(x); *ip = t; return x - t; }'#10'inline double fmin(double a, double b) { return a < b ? a : b; }'#10,
    'inline double fmax(double a, double b) { return a > b ? a : b; }'#10'inline double fdim(double a, double b) { return a > b ? a - b : 0.0; }'#10,
    'inline double fma(double a, double b, double c) { return a * b + c; }'#10'inline double copysign(double a, double b) { a = __ffabs(a); return (b < 0 || (b == 0.0 && 1.0 / b < 0)) ? -a : a; }'#10,
    'inline double remainder(double x, double y) { return x - __frint(x / y) * y; }'#10'inline float sqrtf(float x) { return (float)__fsqrt(x); }'#10'inline float sinf(float x) { return (float)__fsin(x); }'#10,
    'inline float cosf(float x) { return (float)__fcos(x); }'#10'inline float fabsf(float x) { return (float)__ffabs(x); }'#10'inline float powf(float x, float y) { return (float)pow(x, y); }'#10,
    'inline float floorf(float x) { return (float)__ffloor(x); }'#10'inline float ceilf(float x) { return (float)__fceil(x); }'#10'}'#10'#define isnan(x) __fisnan(x)'#10'#define isinf(x) (__cppc_isinfd(x))'#10,
    '#define isfinite(x) (!__fisnan(x) && !__cppc_isinfd(x))'#10'#define signbit(x) ((x) < 0)'#10'inline int __cppc_isinfd(double x) { return x > 1.7976931348623157e308 || x < -1.7976931348623157e308; }'#10,
    'namespace std {'#10'  using ::sqrt; using ::sin; using ::cos; using ::tan; using ::atan; using ::atan2; using ::exp;'#10,
    '  using ::log; using ::log10; using ::log2; using ::floor; using ::ceil; using ::trunc; using ::fabs;'#10,
    '  using ::fmod; using ::round; using ::lround; using ::llround; using ::rint; using ::asin; using ::acos;'#10,
    '  using ::sinh; using ::cosh; using ::tanh; using ::asinh; using ::acosh; using ::atanh; using ::pow;'#10,
    '  using ::cbrt; using ::hypot; using ::frexp; using ::ldexp; using ::modf; using ::fmin; using ::fmax;'#10,
    '  using ::fdim; using ::fma; using ::copysign; using ::remainder; using ::exp2; using ::expm1; using ::log1p;'#10'  inline double abs(double x) { return __ffabs(x); }'#10,
    '  inline float abs(float x) { return (float)__ffabs(x); }'#10'  inline float sqrt(float x) { return (float)__fsqrt(x); }'#10'  inline double pow(double x, int n) { return ::pow(x, (double)n); }'#10'}'#10'#endif'#10,
    '%%HEADER ctime time.h'#10'// <ctime> : date et heure, mesure du temps'#10'#ifndef __CPPC_CTIME'#10'#define __CPPC_CTIME'#10'#define CLOCKS_PER_SEC 1000'#10'extern "C" {'#10'typedef long time_t;'#10'typedef long clock_t;'#10,
    'struct tm { int tm_sec, tm_min, tm_hour, tm_mday, tm_mon, tm_year, tm_wday, tm_yday, tm_isdst; };'#10'unsigned __cppc_t0 = 0;'#10'int __cppc_t0set = 0;'#10'clock_t clock()'#10'{'#10'  unsigned t = __os_ticks();'#10,
    '  if (!__cppc_t0set) { __cppc_t0set = 1; __cppc_t0 = t; }'#10'  return (clock_t)(t - __cppc_t0);'#10'}'#10'time_t time(time_t* t)'#10'{'#10'  int d[7];'#10'  time_t r = __os_datetime(d);'#10'  if (t) *t = r;'#10'  return r;'#10'}'#10,
    'double difftime(time_t a, time_t b) { return (double)a - (double)b; }'#10'tm __cppc_tm;'#10'tm* gmtime(const time_t* tp)'#10'{'#10'  long t = *tp;'#10'  int days = t / 86400, rem = t % 86400;'#10,
    '  if (rem < 0) { rem += 86400; days--; }'#10'  __cppc_tm.tm_hour = rem / 3600; __cppc_tm.tm_min = rem % 3600 / 60; __cppc_tm.tm_sec = rem % 60;'#10,
    '  __cppc_tm.tm_wday = (days + 4) % 7; if (__cppc_tm.tm_wday < 0) __cppc_tm.tm_wday += 7;'#10'  int z = days + 719468, era = (z >= 0 ? z : z - 146096) / 146097;'#10'  int doe = z - era * 146097;'#10,
    '  int yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;'#10'  int doy = doe - (365 * yoe + yoe / 4 - yoe / 100);'#10'  int mp = (5 * doy + 2) / 153;'#10'  int dd = doy - (153 * mp + 2) / 5 + 1;'#10,
    '  int mm = mp < 10 ? mp + 3 : mp - 9;'#10'  int yy = yoe + era * 400 + (mm <= 2 ? 1 : 0);'#10'  __cppc_tm.tm_mday = dd; __cppc_tm.tm_mon = mm - 1; __cppc_tm.tm_year = yy - 1900;'#10,
    '  static const int cum[12] = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 };'#10'  int leap = (yy % 4 == 0 && yy % 100 != 0) || yy % 400 == 0;'#10,
    '  __cppc_tm.tm_yday = cum[mm - 1] + dd - 1 + (leap && mm > 2 ? 1 : 0);'#10'  __cppc_tm.tm_isdst = 0;'#10'  return &__cppc_tm;'#10'}'#10'tm* localtime(const time_t* t) { return gmtime(t); }'#10'time_t mktime(tm* p)'#10'{'#10,
    '  int y = p->tm_year + 1900, m = p->tm_mon + 1;'#10'  while (m > 12) { m -= 12; y++; }'#10'  while (m < 1) { m += 12; y--; }'#10'  if (m <= 2) y--;'#10'  int era = (y >= 0 ? y : y - 399) / 400;'#10,
    '  int yoe = y - era * 400;'#10'  int doy = (153 * (m > 2 ? m - 3 : m + 9) + 2) / 5 + p->tm_mday - 1;'#10'  int doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;'#10'  long days = era * 146097 + doe - 719468;'#10,
    '  time_t t = ((days * 24 + p->tm_hour) * 60 + p->tm_min) * 60 + p->tm_sec;'#10'  *p = *gmtime(&t);'#10'  return t;'#10'}'#10'const char* __cppc_wday[7] = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" };'#10,
    'const char* __cppc_mon[12] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };'#10,
    'const char* __cppc_wdayl[7] = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" };'#10,
    'const char* __cppc_monl[12] = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" };'#10'char __cppc_asc[32];'#10,
    'void __cppc_put2(char* s, int v) { s[0] = (char)(''0'' + v / 10 % 10); s[1] = (char)(''0'' + v % 10); }'#10'char* asctime(const tm* p)'#10'{'#10'  char* s = __cppc_asc;'#10'  const char* w = __cppc_wday[p->tm_wday % 7];'#10,
    '  const char* m = __cppc_mon[p->tm_mon % 12];'#10'  s[0] = w[0]; s[1] = w[1]; s[2] = w[2]; s[3] = '' '';'#10'  s[4] = m[0]; s[5] = m[1]; s[6] = m[2]; s[7] = '' '';'#10,
    '  __cppc_put2(s + 8, p->tm_mday); if (s[8] == ''0'') s[8] = '' '';'#10'  s[10] = '' '';'#10'  __cppc_put2(s + 11, p->tm_hour); s[13] = '':'';'#10'  __cppc_put2(s + 14, p->tm_min); s[16] = '':'';'#10,
    '  __cppc_put2(s + 17, p->tm_sec); s[19] = '' '';'#10'  int y = p->tm_year + 1900;'#10'  s[20] = (char)(''0'' + y / 1000 % 10); s[21] = (char)(''0'' + y / 100 % 10);'#10'  __cppc_put2(s + 22, y % 100);'#10,
    '  s[24] = ''\n''; s[25] = 0;'#10'  return s;'#10'}'#10'char* ctime(const time_t* t) { return asctime(localtime(t)); }'#10'size_t strftime(char* s, size_t max, const char* f, const tm* p)'#10'{'#10'  size_t n = 0;'#10,
    '  char b[16];'#10'  for (; *f; f++) {'#10'    const char* add = b;'#10'    int len = 0;'#10'    if (*f != ''%'') { b[0] = *f; len = 1; }'#10'    else {'#10'      f++;'#10'      switch (*f) {'#10,
    '        case ''Y'': { int y = p->tm_year + 1900; __cppc_put2(b, y / 100); __cppc_put2(b + 2, y % 100); len = 4; break; }'#10'        case ''y'': __cppc_put2(b, p->tm_year % 100); len = 2; break;'#10,
    '        case ''m'': __cppc_put2(b, p->tm_mon + 1); len = 2; break;'#10'        case ''d'': __cppc_put2(b, p->tm_mday); len = 2; break;'#10,
    '        case ''e'': __cppc_put2(b, p->tm_mday); if (b[0] == ''0'') b[0] = '' ''; len = 2; break;'#10'        case ''H'': __cppc_put2(b, p->tm_hour); len = 2; break;'#10,
    '        case ''I'': __cppc_put2(b, (p->tm_hour + 11) % 12 + 1); len = 2; break;'#10'        case ''M'': __cppc_put2(b, p->tm_min); len = 2; break;'#10'        case ''S'': __cppc_put2(b, p->tm_sec); len = 2; break;'#10,
    '        case ''p'': add = p->tm_hour < 12 ? "AM" : "PM"; len = 2; break;'#10'        case ''j'': b[0] = (char)(''0'' + (p->tm_yday + 1) / 100); __cppc_put2(b + 1, (p->tm_yday + 1) % 100); len = 3; break;'#10,
    '        case ''a'': add = __cppc_wday[p->tm_wday % 7]; len = 3; break;'#10'        case ''A'': add = __cppc_wdayl[p->tm_wday % 7]; len = __cppc_strlen(add); break;'#10,
    '        case ''b'': case ''h'': add = __cppc_mon[p->tm_mon % 12]; len = 3; break;'#10'        case ''B'': add = __cppc_monl[p->tm_mon % 12]; len = __cppc_strlen(add); break;'#10,
    '        case ''w'': b[0] = (char)(''0'' + p->tm_wday); len = 1; break;'#10'        case ''c'': add = asctime(p); len = 24; break;'#10,
    '        case ''x'': __cppc_put2(b, p->tm_mon + 1); b[2] = ''/''; __cppc_put2(b + 3, p->tm_mday); b[5] = ''/''; __cppc_put2(b + 6, p->tm_year % 100); len = 8; break;'#10,
    '        case ''X'': case ''T'': __cppc_put2(b, p->tm_hour); b[2] = '':''; __cppc_put2(b + 3, p->tm_min); b[5] = '':''; __cppc_put2(b + 6, p->tm_sec); len = 8; break;'#10,
    '        case ''D'': __cppc_put2(b, p->tm_mon + 1); b[2] = ''/''; __cppc_put2(b + 3, p->tm_mday); b[5] = ''/''; __cppc_put2(b + 6, p->tm_year % 100); len = 8; break;'#10,
    '        case ''F'': { int y = p->tm_year + 1900; __cppc_put2(b, y / 100); __cppc_put2(b + 2, y % 100); b[4] = ''-''; __cppc_put2(b + 5, p->tm_mon + 1); b[7] = ''-''; __cppc_put2(b + 8, p->tm_mday); len = 10',
    '; break; }'#10'        case ''R'': __cppc_put2(b, p->tm_hour); b[2] = '':''; __cppc_put2(b + 3, p->tm_min); len = 5; break;'#10'        case ''n'': b[0] = ''\n''; len = 1; break;'#10,
    '        case ''t'': b[0] = ''\t''; len = 1; break;'#10'        case ''%'': b[0] = ''%''; len = 1; break;'#10'        case 0: f--; break;'#10'        default: b[0] = ''%''; b[1] = *f; len = 2; break;'#10'      }'#10'    }'#10,
    '    for (int i = 0; i < len; i++) { if (n + 1 >= max) return 0; s[n++] = add[i]; }'#10'  }'#10'  if (n < max) s[n] = 0;'#10'  return n;'#10'}'#10'}'#10'namespace std {'#10,
    '  using ::time_t; using ::clock_t; using ::tm; using ::clock; using ::time; using ::difftime;'#10'  using ::gmtime; using ::localtime; using ::mktime; using ::asctime; using ::ctime; using ::strftime;'#10'}'#10,
    '#endif'#10'%%HEADER cassert assert.h'#10'// <cassert> : verification a l''execution'#10'#undef assert'#10'#ifdef NDEBUG'#10'#define assert(e) ((void)0)'#10'#else'#10,
    '#define assert(e) ((e) ? (void)0 : __cppc_assert(#e, __FILE__, __LINE__))'#10'#endif'#10'#ifndef __CPPC_CASSERT'#10'#define __CPPC_CASSERT'#10'extern "C" void __cppc_assert(const char* e, const char* f, int l)'#10'{'#10,
    '  if (__cppc_flushall) __cppc_flushall();'#10'  __cppc_errstr("Assertion fausse : ");'#10'  __cppc_errstr(e);'#10'  __cppc_errstr(", fichier ");'#10'  __cppc_errstr(f);'#10'  __cppc_errstr(", ligne ");'#10,
    '  __cppc_errnum(l);'#10'  __cppc_errstr(__CPPC_NL);'#10'  abort();'#10'}'#10'#endif'#10'%%HEADER climits limits.h'#10'// <climits> : limites des types entiers'#10'#ifndef __CPPC_CLIMITS'#10'#define __CPPC_CLIMITS'#10'#define CHAR_BIT 8'#10,
    '#define SCHAR_MIN (-128)'#10'#define SCHAR_MAX 127'#10'#define UCHAR_MAX 255'#10'#define CHAR_MIN (-128)'#10'#define CHAR_MAX 127'#10'#define SHRT_MIN (-32768)'#10'#define SHRT_MAX 32767'#10'#define USHRT_MAX 65535'#10,
    '#define INT_MIN (-2147483647 - 1)'#10'#define INT_MAX 2147483647'#10'#define UINT_MAX 4294967295U'#10'#define LONG_MIN (-2147483647L - 1)'#10'#define LONG_MAX 2147483647L'#10'#define ULONG_MAX 4294967295UL'#10,
    '#define LLONG_MIN (-9223372036854775807LL - 1)'#10'#define LLONG_MAX 9223372036854775807LL'#10'#define ULLONG_MAX 18446744073709551615ULL'#10'#define MB_LEN_MAX 1'#10'#endif'#10'%%HEADER cfloat float.h'#10,
    '// <cfloat> : limites des types flottants'#10'#ifndef __CPPC_CFLOAT'#10'#define __CPPC_CFLOAT'#10'#define FLT_RADIX 2'#10'#define FLT_MANT_DIG 24'#10'#define DBL_MANT_DIG 53'#10'#define LDBL_MANT_DIG 53'#10'#define FLT_DIG 6'#10,
    '#define DBL_DIG 15'#10'#define LDBL_DIG 15'#10'#define FLT_EPSILON 1.19209290e-7F'#10'#define DBL_EPSILON 2.2204460492503131e-16'#10'#define LDBL_EPSILON 2.2204460492503131e-16'#10'#define FLT_MIN 1.17549435e-38F'#10,
    '#define FLT_MAX 3.40282347e+38F'#10'#define DBL_MIN 2.2250738585072014e-308'#10'#define DBL_MAX 1.7976931348623157e+308'#10'#define LDBL_MIN 2.2250738585072014e-308'#10'#define LDBL_MAX 1.7976931348623157e+308'#10,
    '#define FLT_MIN_EXP (-125)'#10'#define FLT_MAX_EXP 128'#10'#define DBL_MIN_EXP (-1021)'#10'#define DBL_MAX_EXP 1024'#10'#define FLT_MIN_10_EXP (-37)'#10'#define FLT_MAX_10_EXP 38'#10'#define DBL_MIN_10_EXP (-307)'#10,
    '#define DBL_MAX_10_EXP 308'#10'#endif'#10'%%HEADER cstddef stddef.h'#10'// <cstddef> : types de base (size_t, ptrdiff_t, NULL, offsetof)'#10'#ifndef __CPPC_CSTDDEF'#10'#define __CPPC_CSTDDEF'#10,
    '#define offsetof(T, m) __builtin_offsetof(T, m)'#10'#endif'#10'%%HEADER cstdint stdint.h cinttypes inttypes.h'#10'// <cstdint> : entiers de taille fixe'#10'#ifndef __CPPC_CSTDINT'#10'#define __CPPC_CSTDINT'#10,
    'typedef signed char int8_t;'#10'typedef short int16_t;'#10'typedef int int32_t;'#10'typedef long long int64_t;'#10'typedef unsigned char uint8_t;'#10'typedef unsigned short uint16_t;'#10'typedef unsigned int uint32_t;'#10,
    'typedef unsigned long long uint64_t;'#10'typedef long long intmax_t;'#10'typedef unsigned long long uintmax_t;'#10'typedef int int_fast32_t;'#10'typedef unsigned int uint_fast32_t;'#10'typedef int int_least32_t;'#10,
    'typedef unsigned int uint_least32_t;'#10'#define INT8_MIN (-128)'#10'#define INT8_MAX 127'#10'#define UINT8_MAX 255'#10'#define INT16_MIN (-32768)'#10'#define INT16_MAX 32767'#10'#define UINT16_MAX 65535'#10,
    '#define INT32_MIN (-2147483647 - 1)'#10'#define INT32_MAX 2147483647'#10'#define UINT32_MAX 4294967295U'#10'#define INT64_MIN (-9223372036854775807LL - 1)'#10'#define INT64_MAX 9223372036854775807LL'#10,
    '#define UINT64_MAX 18446744073709551615ULL'#10'#define SIZE_MAX 4294967295U'#10'#define PRId32 "d"'#10'#define PRIu32 "u"'#10'#define PRIx32 "x"'#10'#define PRId64 "lld"'#10'#define PRIu64 "llu"'#10'#define PRIx64 "llx"'#10,
    'namespace std {'#10'  using ::int8_t; using ::int16_t; using ::int32_t; using ::int64_t; using ::uint8_t;'#10'  using ::uint16_t; using ::uint32_t; using ::uint64_t; using ::intmax_t; using ::uintmax_t;'#10'}'#10,
    '#endif'#10'%%HEADER csetjmp setjmp.h'#10'// <csetjmp> : sauts non locaux (setjmp / longjmp)'#10'#ifndef __CPPC_CSETJMP'#10'#define __CPPC_CSETJMP'#10'typedef int jmp_buf[4];'#10'#define setjmp(env) __builtin_setjmp(env)'#10,
    'extern "C" void longjmp(int* env, int v) { __builtin_longjmp(env, v ? v : 1); }'#10'namespace std { using ::longjmp; }'#10'#endif'#10'%%HEADER csignal signal.h'#10,
    '// <csignal> : signaux (seul raise(SIGABRT) a un effet)'#10'#ifndef __CPPC_CSIGNAL'#10'#define __CPPC_CSIGNAL'#10'#define SIGINT 2'#10'#define SIGILL 4'#10'#define SIGABRT 22'#10'#define SIGFPE 8'#10'#define SIGSEGV 11'#10,
    '#define SIGTERM 15'#10'#define SIG_DFL ((void (*)(int))0)'#10'#define SIG_IGN ((void (*)(int))1)'#10'#define SIG_ERR ((void (*)(int))-1)'#10'typedef int sig_atomic_t;'#10'extern "C" {'#10'void (*__cppc_sig[32])(int);'#10,
    'void (*signal(int s, void (*f)(int)))(int)'#10'{'#10'  if (s < 0 || s >= 32) return SIG_ERR;'#10'  void (*o)(int) = __cppc_sig[s];'#10'  __cppc_sig[s] = f;'#10'  return o;'#10'}'#10'int raise(int s)'#10'{'#10,
    '  if (s < 0 || s >= 32) return -1;'#10'  void (*f)(int) = __cppc_sig[s];'#10'  if (f == SIG_IGN) return 0;'#10'  if (f) { __cppc_sig[s] = 0; f(s); return 0; }'#10,
    '  if (s == SIGABRT || s == SIGTERM || s == SIGINT) abort();'#10'  return 0;'#10'}'#10'}'#10'#endif'#10'%%HEADER ciso646 iso646.h cstdbool stdbool.h ccomplex clocale locale.h cwchar wchar.h cwctype wctype.h'#10,
    '// en-tetes presents pour la compatibilite (rien a declarer)'#10'%%HEADER utility initializer_list type_traits __cppc_util.h'#10'// <utility>, <initializer_list>, <type_traits> (partie) : pair, swap, move,'#10,
    '// forward, min, max, objets fonctions de comparaison'#10'#ifndef __CPPC_UTILITY'#10'#define __CPPC_UTILITY'#10'namespace std {'#10'  template <class E> class initializer_list {'#10'    const E* __p;'#10'    size_t __n;'#10,
    '  public:'#10'    typedef E value_type;'#10'    typedef const E& reference;'#10'    typedef const E& const_reference;'#10'    typedef size_t size_type;'#10'    typedef const E* iterator;'#10,
    '    typedef const E* const_iterator;'#10'    initializer_list() : __p(0), __n(0) {}'#10'    size_t size() const { return __n; }'#10'    const E* begin() const { return __p; }'#10,
    '    const E* end() const { return __p + __n; }'#10'  };'#10'  template <class E> const E* begin(initializer_list<E> l) { return l.begin(); }'#10,
    '  template <class E> const E* end(initializer_list<E> l) { return l.end(); }'#10#10'  template <class T> struct remove_reference { typedef T type; };'#10,
    '  template <class T> struct remove_reference<T&> { typedef T type; };'#10'  template <class T> struct remove_reference<T&&> { typedef T type; };'#10,
    '  template <class T> struct remove_const { typedef T type; };'#10'  template <class T> struct remove_const<const T> { typedef T type; };'#10'  template <class T> struct remove_cv { typedef T type; };'#10,
    '  template <class T> struct remove_cv<const T> { typedef T type; };'#10'  template <class T> struct remove_pointer { typedef T type; };'#10'  template <class T> struct remove_pointer<T*> { typedef T type; };'#10,
    '  template <class T> struct add_pointer { typedef T* type; };'#10'  template <class T> struct add_const { typedef const T type; };'#10,
    '  template <class T, T v> struct integral_constant { static const T value = v; typedef T value_type; typedef integral_constant type; operator T() const { return v; } };'#10,
    '  typedef integral_constant<bool, true> true_type;'#10'  typedef integral_constant<bool, false> false_type;'#10'  template <class A, class B> struct is_same : false_type {};'#10,
    '  template <class A> struct is_same<A, A> : true_type {};'#10'  template <class T> struct is_pointer : false_type {};'#10'  template <class T> struct is_pointer<T*> : true_type {};'#10,
    '  template <class T> struct is_reference : false_type {};'#10'  template <class T> struct is_reference<T&> : true_type {};'#10'  template <class T> struct is_const : false_type {};'#10,
    '  template <class T> struct is_const<const T> : true_type {};'#10'  template <class T> struct is_integral : false_type {};'#10'  template <> struct is_integral<bool> : true_type {};'#10,
    '  template <> struct is_integral<char> : true_type {};'#10'  template <> struct is_integral<signed char> : true_type {};'#10'  template <> struct is_integral<unsigned char> : true_type {};'#10,
    '  template <> struct is_integral<short> : true_type {};'#10'  template <> struct is_integral<unsigned short> : true_type {};'#10'  template <> struct is_integral<int> : true_type {};'#10,
    '  template <> struct is_integral<unsigned int> : true_type {};'#10'  template <> struct is_integral<long> : true_type {};'#10'  template <> struct is_integral<unsigned long> : true_type {};'#10,
    '  template <> struct is_integral<long long> : true_type {};'#10'  template <> struct is_integral<unsigned long long> : true_type {};'#10'  template <class T> struct is_floating_point : false_type {};'#10,
    '  template <> struct is_floating_point<float> : true_type {};'#10'  template <> struct is_floating_point<double> : true_type {};'#10'  template <> struct is_floating_point<long double> : true_type {};'#10,
    '  template <bool B, class T = void> struct enable_if {};'#10'  template <class T> struct enable_if<true, T> { typedef T type; };'#10,
    '  template <bool B, class T, class F> struct conditional { typedef T type; };'#10'  template <class T, class F> struct conditional<false, T, F> { typedef F type; };'#10#10,
    '  template <class T> typename remove_reference<T>::type&& move(T&& t)'#10'  {'#10'    return static_cast<typename remove_reference<T>::type&&>(t);'#10'  }'#10,
    '  template <class T> T&& forward(typename remove_reference<T>::type& t) { return static_cast<T&&>(t); }'#10'  template <class T> void swap(T& a, T& b) { T t(move(a)); a = move(b); b = move(t); }'#10,
    '  template <class T, size_t N> void swap(T (&a)[N], T (&b)[N]) { for (size_t i = 0; i < N; i++) swap(a[i], b[i]); }'#10#10,
    '  template <class T> const T& min(const T& a, const T& b) { return b < a ? b : a; }'#10'  template <class T> const T& max(const T& a, const T& b) { return a < b ? b : a; }'#10,
    '  template <class T, class C> const T& min(const T& a, const T& b, C c) { return c(b, a) ? b : a; }'#10'  template <class T, class C> const T& max(const T& a, const T& b, C c) { return c(a, b) ? b : a; }'#10,
    '  template <class T> T min(initializer_list<T> l)'#10'  {'#10'    const T* p = l.begin(); T r = *p;'#10'    for (++p; p != l.end(); ++p) if (*p < r) r = *p;'#10'    return r;'#10'  }'#10,
    '  template <class T> T max(initializer_list<T> l)'#10'  {'#10'    const T* p = l.begin(); T r = *p;'#10'    for (++p; p != l.end(); ++p) if (r < *p) r = *p;'#10'    return r;'#10'  }'#10#10,
    '  template <class T1, class T2> struct pair {'#10'    typedef T1 first_type;'#10'    typedef T2 second_type;'#10'    T1 first;'#10'    T2 second;'#10'    pair() : first(), second() {}'#10,
    '    pair(const T1& a, const T2& b) : first(a), second(b) {}'#10'    template <class U1, class U2> pair(const pair<U1, U2>& p) : first(p.first), second(p.second) {}'#10,
    '    void swap(pair& o) { std::swap(first, o.first); std::swap(second, o.second); }'#10'  };'#10'  template <class T1, class T2> pair<T1, T2> make_pair(T1 a, T2 b) { return pair<T1, T2>(a, b); }'#10,
    '  template <class T1, class T2> bool operator==(const pair<T1, T2>& a, const pair<T1, T2>& b) { return a.first == b.first && a.second == b.second; }'#10,
    '  template <class T1, class T2> bool operator!=(const pair<T1, T2>& a, const pair<T1, T2>& b) { return !(a == b); }'#10,
    '  template <class T1, class T2> bool operator<(const pair<T1, T2>& a, const pair<T1, T2>& b) { return a.first < b.first || (!(b.first < a.first) && a.second < b.second); }'#10,
    '  template <class T1, class T2> bool operator>(const pair<T1, T2>& a, const pair<T1, T2>& b) { return b < a; }'#10,
    '  template <class T1, class T2> bool operator<=(const pair<T1, T2>& a, const pair<T1, T2>& b) { return !(b < a); }'#10,
    '  template <class T1, class T2> bool operator>=(const pair<T1, T2>& a, const pair<T1, T2>& b) { return !(a < b); }'#10#10,
    '  template <class T = void> struct less { bool operator()(const T& a, const T& b) const { return a < b; } };'#10,
    '  template <class T = void> struct greater { bool operator()(const T& a, const T& b) const { return b < a; } };'#10,
    '  template <class T = void> struct less_equal { bool operator()(const T& a, const T& b) const { return !(b < a); } };'#10,
    '  template <class T = void> struct greater_equal { bool operator()(const T& a, const T& b) const { return !(a < b); } };'#10,
    '  template <class T = void> struct equal_to { bool operator()(const T& a, const T& b) const { return a == b; } };'#10,
    '  template <class T = void> struct not_equal_to { bool operator()(const T& a, const T& b) const { return !(a == b); } };'#10,
    '  template <class T = void> struct plus { T operator()(const T& a, const T& b) const { return a + b; } };'#10,
    '  template <class T = void> struct minus { T operator()(const T& a, const T& b) const { return a - b; } };'#10,
    '  template <class T = void> struct multiplies { T operator()(const T& a, const T& b) const { return a * b; } };'#10,
    '  template <class T = void> struct divides { T operator()(const T& a, const T& b) const { return a / b; } };'#10,
    '  template <class T = void> struct modulus { T operator()(const T& a, const T& b) const { return a % b; } };'#10,
    '  template <class T = void> struct negate { T operator()(const T& a) const { return -a; } };'#10,
    '  template <class T = void> struct logical_and { bool operator()(const T& a, const T& b) const { return a && b; } };'#10,
    '  template <class T = void> struct logical_or { bool operator()(const T& a, const T& b) const { return a || b; } };'#10,
    '  template <class T = void> struct logical_not { bool operator()(const T& a) const { return !a; } };'#10#10'  // etiquettes d''iterateurs'#10'  struct input_iterator_tag {};'#10'  struct output_iterator_tag {};'#10,
    '  struct forward_iterator_tag : input_iterator_tag {};'#10'  struct bidirectional_iterator_tag : forward_iterator_tag {};'#10'  struct random_access_iterator_tag : bidirectional_iterator_tag {};'#10,
    '  template <class It> struct iterator_traits {'#10'    typedef typename It::value_type value_type;'#10'    typedef typename It::difference_type difference_type;'#10'    typedef typename It::pointer pointer;'#10,
    '    typedef typename It::reference reference;'#10'    typedef typename It::iterator_category iterator_category;'#10'  };'#10'  template <class T> struct iterator_traits<T*> {'#10'    typedef T value_type;'#10,
    '    typedef ptrdiff_t difference_type;'#10'    typedef T* pointer;'#10'    typedef T& reference;'#10'    typedef random_access_iterator_tag iterator_category;'#10'  };'#10,
    '  template <class T> struct iterator_traits<const T*> {'#10'    typedef T value_type;'#10'    typedef ptrdiff_t difference_type;'#10'    typedef const T* pointer;'#10'    typedef const T& reference;'#10,
    '    typedef random_access_iterator_tag iterator_category;'#10'  };'#10'  // allocateur par defaut (operator new / operator delete)'#10'  template <class T> class allocator {'#10'  public:'#10'    typedef T value_type;'#10,
    '    typedef size_t size_type;'#10'    typedef long difference_type;'#10'    typedef T* pointer;'#10'    typedef const T* const_pointer;'#10'    typedef T& reference;'#10'    typedef const T& const_reference;'#10,
    '    allocator() {}'#10'    template <class U> allocator(const allocator<U>&) {}'#10'    T* allocate(size_t n) { return (T*)operator new(n * sizeof(T)); }'#10,
    '    void deallocate(T* p, size_t n) { operator delete(p); }'#10'    bool operator==(const allocator&) const { return true; }'#10'    bool operator!=(const allocator&) const { return false; }'#10'  };'#10#10'}'#10'#endif'#10,
    '%%HEADER string'#10'// <string> : std::string (tampon dynamique termine par un zero)'#10'#ifndef __CPPC_STRING'#10'#define __CPPC_STRING'#10'#include <__cppc_util.h>'#10'#include <stdexcept>'#10'#include <cctype>'#10,
    '#include <__cppc_fmt.h>'#10'namespace std {'#10'  class string {'#10'    char* __p;'#10'    size_t __n;'#10'    size_t __cap;'#10'    void __grow(size_t need)'#10'    {'#10'      if (need + 1 <= __cap) return;'#10,
    '      size_t c = __cap * 2;'#10'      if (c < need + 1) c = need + 1;'#10'      if (c < 16) c = 16;'#10'      char* q = (char*)malloc(c);'#10'      if (__p) { __memmove(q, __p, __n + 1); free(__p); } else q[0] = 0;'#10,
    '      __p = q;'#10'      __cap = c;'#10'    }'#10'    void __init(const char* s, size_t n)'#10'    {'#10'      __p = 0; __n = 0; __cap = 0;'#10'      __grow(n);'#10'      if (n) __memmove(__p, s, n);'#10'      __n = n;'#10,
    '      __p[n] = 0;'#10'    }'#10'    static size_t __len(const char* s) { size_t n = 0; while (s[n]) n++; return n; }'#10'  public:'#10'    typedef char value_type;'#10'    typedef size_t size_type;'#10,
    '    typedef ptrdiff_t difference_type;'#10'    typedef char& reference;'#10'    typedef const char& const_reference;'#10'    typedef char* pointer;'#10'    typedef const char* const_pointer;'#10,
    '    typedef char* iterator;'#10'    typedef const char* const_iterator;'#10'    static const size_t npos = 0xFFFFFFFF;'#10#10'    string() { __init("", 0); }'#10'    string(const char* s) { __init(s, __len(s)); }'#10,
    '    string(const char* s, size_t n) { __init(s, n); }'#10'    string(size_t n, char c) { __init("", 0); __grow(n); for (size_t i = 0; i < n; i++) __p[i] = c; __n = n; __p[n] = 0; }'#10,
    '    string(const string& o) { __init(o.__p, o.__n); }'#10'    string(const string& o, size_t pos, size_t n = npos)'#10'    {'#10'      if (pos > o.__n) throw out_of_range("string: position hors limites");'#10,
    '      if (n > o.__n - pos) n = o.__n - pos;'#10'      __init(o.__p + pos, n);'#10'    }'#10,
    '    string(string&& o) { __p = o.__p; __n = o.__n; __cap = o.__cap; o.__p = 0; o.__n = 0; o.__cap = 0; o.__init("", 0); }'#10'    string(const char* a, const char* b) { __init(a, b - a); }'#10,
    '    string(initializer_list<char> l) { __init(l.begin(), l.size()); }'#10'    ~string() { free(__p); }'#10'    string& operator=(const string& o) { if (this != &o) assign(o.__p, o.__n); return *this; }'#10,
    '    string& operator=(string&& o)'#10'    {'#10'      if (this != &o) { free(__p); __p = o.__p; __n = o.__n; __cap = o.__cap; o.__p = 0; o.__n = 0; o.__cap = 0; o.__init("", 0); }'#10'      return *this;'#10'    }'#10,
    '    string& operator=(const char* s) { return assign(s, __len(s)); }'#10'    string& operator=(char c) { return assign(&c, 1); }'#10'    string& assign(const char* s, size_t n)'#10'    {'#10,
    '      if (n + 1 > __cap) {'#10'        char* q = (char*)malloc(n + 1);'#10'        __memmove(q, s, n);'#10'        free(__p);'#10'        __p = q; __cap = n + 1;'#10'      } else __memmove(__p, s, n);'#10'      __n = n;'#10,
    '      __p[n] = 0;'#10'      return *this;'#10'    }'#10'    string& assign(const char* s) { return assign(s, __len(s)); }'#10'    string& assign(const string& o) { return assign(o.__p, o.__n); }'#10,
    '    string& assign(size_t n, char c) { clear(); return append(n, c); }'#10#10'    size_t size() const { return __n; }'#10'    size_t length() const { return __n; }'#10,
    '    size_t capacity() const { return __cap ? __cap - 1 : 0; }'#10'    size_t max_size() const { return 0x7FFFFFFF; }'#10'    bool empty() const { return __n == 0; }'#10'    void clear() { __n = 0; __p[0] = 0; }'#10,
    '    void reserve(size_t n) { __grow(n); }'#10'    void shrink_to_fit() {}'#10'    void resize(size_t n, char c = 0)'#10'    {'#10'      if (n > __n) { __grow(n); for (size_t i = __n; i < n; i++) __p[i] = c; }'#10,
    '      __n = n;'#10'      __p[n] = 0;'#10'    }'#10'    const char* c_str() const { return __p; }'#10'    const char* data() const { return __p; }'#10'    char& operator[](size_t i) { return __p[i]; }'#10,
    '    const char& operator[](size_t i) const { return __p[i]; }'#10'    char& at(size_t i) { if (i >= __n) throw out_of_range("string::at : indice hors limites"); return __p[i]; }'#10,
    '    const char& at(size_t i) const { if (i >= __n) throw out_of_range("string::at : indice hors limites"); return __p[i]; }'#10'    char& front() { return __p[0]; }'#10,
    '    char& back() { return __p[__n - 1]; }'#10'    const char& front() const { return __p[0]; }'#10'    const char& back() const { return __p[__n - 1]; }'#10'    char* begin() { return __p; }'#10,
    '    char* end() { return __p + __n; }'#10'    const char* begin() const { return __p; }'#10'    const char* end() const { return __p + __n; }'#10'    const char* cbegin() const { return __p; }'#10,
    '    const char* cend() const { return __p + __n; }'#10#10'    string& append(const char* s, size_t n)'#10'    {'#10'      if (n == 0) return *this;'#10,
    '      if (s >= __p && s < __p + __cap) { string t(s, n); return append(t.__p, n); }'#10'      __grow(__n + n);'#10'      __memmove(__p + __n, s, n);'#10'      __n += n;'#10'      __p[__n] = 0;'#10'      return *this;'#10,
    '    }'#10'    string& append(const char* s) { return append(s, __len(s)); }'#10'    string& append(const string& o) { return append(o.__p, o.__n); }'#10,
    '    string& append(const string& o, size_t pos, size_t n) { if (n > o.__n - pos) n = o.__n - pos; return append(o.__p + pos, n); }'#10,
    '    string& append(size_t n, char c) { __grow(__n + n); for (size_t i = 0; i < n; i++) __p[__n++] = c; __p[__n] = 0; return *this; }'#10,
    '    string& append(const char* a, const char* b) { return append(a, b - a); }'#10'    string& operator+=(const string& o) { return append(o.__p, o.__n); }'#10,
    '    string& operator+=(const char* s) { return append(s, __len(s)); }'#10'    string& operator+=(char c) { push_back(c); return *this; }'#10,
    '    void push_back(char c) { if (__n + 2 > __cap) __grow(__n + 1); __p[__n++] = c; __p[__n] = 0; }'#10'    void pop_back() { if (__n) __p[--__n] = 0; }'#10#10,
    '    string& insert(size_t pos, const char* s, size_t n)'#10'    {'#10'      if (pos > __n) throw out_of_range("string::insert : position hors limites");'#10'      string t(s, n);'#10'      __grow(__n + n);'#10,
    '      __memmove(__p + pos + n, __p + pos, __n - pos + 1);'#10'      __memmove(__p + pos, t.__p, n);'#10'      __n += n;'#10'      return *this;'#10'    }'#10,
    '    string& insert(size_t pos, const char* s) { return insert(pos, s, __len(s)); }'#10'    string& insert(size_t pos, const string& o) { return insert(pos, o.__p, o.__n); }'#10,
    '    string& insert(size_t pos, size_t n, char c) { string t(n, c); return insert(pos, t.__p, n); }'#10'    char* insert(char* it, char c) { size_t k = it - __p; insert(k, &c, 1); return __p + k; }'#10,
    '    string& erase(size_t pos = 0, size_t n = npos)'#10'    {'#10'      if (pos > __n) throw out_of_range("string::erase : position hors limites");'#10'      if (n > __n - pos) n = __n - pos;'#10,
    '      __memmove(__p + pos, __p + pos + n, __n - pos - n + 1);'#10'      __n -= n;'#10'      return *this;'#10'    }'#10'    char* erase(char* it) { size_t k = it - __p; erase(k, 1); return __p + k; }'#10,
    '    char* erase(char* a, char* b) { size_t k = a - __p; erase(k, b - a); return __p + k; }'#10'    string& replace(size_t pos, size_t n, const char* s, size_t m)'#10'    {'#10,
    '      if (pos > __n) throw out_of_range("string::replace : position hors limites");'#10'      if (n > __n - pos) n = __n - pos;'#10'      string t(__p, pos);'#10'      t.append(s, m);'#10,
    '      t.append(__p + pos + n, __n - pos - n);'#10'      swap(t);'#10'      return *this;'#10'    }'#10'    string& replace(size_t pos, size_t n, const char* s) { return replace(pos, n, s, __len(s)); }'#10,
    '    string& replace(size_t pos, size_t n, const string& o) { return replace(pos, n, o.__p, o.__n); }'#10,
    '    string& replace(size_t pos, size_t n, size_t m, char c) { string t(m, c); return replace(pos, n, t.__p, m); }'#10,
    '    string& replace(char* a, char* b, const string& o) { return replace(a - __p, b - a, o.__p, o.__n); }'#10,
    '    string& replace(char* a, char* b, const char* s) { return replace(a - __p, b - a, s, __len(s)); }'#10'    void swap(string& o)'#10'    {'#10'      char* p = __p; __p = o.__p; o.__p = p;'#10,
    '      size_t t = __n; __n = o.__n; o.__n = t;'#10'      t = __cap; __cap = o.__cap; o.__cap = t;'#10'    }'#10'    string substr(size_t pos = 0, size_t n = npos) const'#10'    {'#10,
    '      if (pos > __n) throw out_of_range("string::substr : position hors limites");'#10'      if (n > __n - pos) n = __n - pos;'#10'      return string(__p + pos, n);'#10'    }'#10,
    '    size_t copy(char* d, size_t n, size_t pos = 0) const'#10'    {'#10'      if (pos > __n) throw out_of_range("string::copy : position hors limites");'#10'      if (n > __n - pos) n = __n - pos;'#10,
    '      __memmove(d, __p + pos, n);'#10'      return n;'#10'    }'#10#10'    size_t find(const char* s, size_t pos, size_t n) const'#10'    {'#10'      if (n == 0) return pos <= __n ? pos : npos;'#10,
    '      for (size_t i = pos; i + n <= __n; i++) {'#10'        size_t k = 0;'#10'        while (k < n && __p[i + k] == s[k]) k++;'#10'        if (k == n) return i;'#10'      }'#10'      return npos;'#10'    }'#10,
    '    size_t find(const string& o, size_t pos = 0) const { return find(o.__p, pos, o.__n); }'#10'    size_t find(const char* s, size_t pos = 0) const { return find(s, pos, __len(s)); }'#10,
    '    size_t find(char c, size_t pos = 0) const { for (size_t i = pos; i < __n; i++) if (__p[i] == c) return i; return npos; }'#10'    size_t rfind(const char* s, size_t pos, size_t n) const'#10'    {'#10,
    '      if (n > __n) return npos;'#10'      size_t i = __n - n;'#10'      if (pos < i) i = pos;'#10'      for (;;) {'#10'        size_t k = 0;'#10'        while (k < n && __p[i + k] == s[k]) k++;'#10,
    '        if (k == n) return i;'#10'        if (i == 0) return npos;'#10'        i--;'#10'      }'#10'    }'#10'    size_t rfind(const string& o, size_t pos = npos) const { return rfind(o.__p, pos, o.__n); }'#10,
    '    size_t rfind(const char* s, size_t pos = npos) const { return rfind(s, pos, __len(s)); }'#10'    size_t rfind(char c, size_t pos = npos) const { return rfind(&c, pos, 1); }'#10,
    '    size_t find_first_of(const char* s, size_t pos, size_t n) const'#10'    {'#10'      for (size_t i = pos; i < __n; i++) for (size_t k = 0; k < n; k++) if (__p[i] == s[k]) return i;'#10'      return npos;'#10,
    '    }'#10'    size_t find_first_of(const string& o, size_t pos = 0) const { return find_first_of(o.__p, pos, o.__n); }'#10,
    '    size_t find_first_of(const char* s, size_t pos = 0) const { return find_first_of(s, pos, __len(s)); }'#10'    size_t find_first_of(char c, size_t pos = 0) const { return find(c, pos); }'#10,
    '    size_t find_last_of(const char* s, size_t pos, size_t n) const'#10'    {'#10'      if (__n == 0) return npos;'#10'      size_t i = __n - 1;'#10'      if (pos < i) i = pos;'#10'      for (;;) {'#10,
    '        for (size_t k = 0; k < n; k++) if (__p[i] == s[k]) return i;'#10'        if (i == 0) return npos;'#10'        i--;'#10'      }'#10'    }'#10,
    '    size_t find_last_of(const string& o, size_t pos = npos) const { return find_last_of(o.__p, pos, o.__n); }'#10,
    '    size_t find_last_of(const char* s, size_t pos = npos) const { return find_last_of(s, pos, __len(s)); }'#10'    size_t find_last_of(char c, size_t pos = npos) const { return rfind(c, pos); }'#10,
    '    size_t find_first_not_of(const char* s, size_t pos, size_t n) const'#10'    {'#10'      for (size_t i = pos; i < __n; i++) {'#10'        size_t k = 0;'#10'        while (k < n && __p[i] != s[k]) k++;'#10,
    '        if (k == n) return i;'#10'      }'#10'      return npos;'#10'    }'#10'    size_t find_first_not_of(const string& o, size_t pos = 0) const { return find_first_not_of(o.__p, pos, o.__n); }'#10,
    '    size_t find_first_not_of(const char* s, size_t pos = 0) const { return find_first_not_of(s, pos, __len(s)); }'#10,
    '    size_t find_first_not_of(char c, size_t pos = 0) const { return find_first_not_of(&c, pos, 1); }'#10'    size_t find_last_not_of(const char* s, size_t pos, size_t n) const'#10'    {'#10,
    '      if (__n == 0) return npos;'#10'      size_t i = __n - 1;'#10'      if (pos < i) i = pos;'#10'      for (;;) {'#10'        size_t k = 0;'#10'        while (k < n && __p[i] != s[k]) k++;'#10,
    '        if (k == n) return i;'#10'        if (i == 0) return npos;'#10'        i--;'#10'      }'#10'    }'#10,
    '    size_t find_last_not_of(const string& o, size_t pos = npos) const { return find_last_not_of(o.__p, pos, o.__n); }'#10,
    '    size_t find_last_not_of(const char* s, size_t pos = npos) const { return find_last_not_of(s, pos, __len(s)); }'#10,
    '    size_t find_last_not_of(char c, size_t pos = npos) const { return find_last_not_of(&c, pos, 1); }'#10#10'    int compare(const char* s, size_t m) const'#10'    {'#10'      size_t n = __n < m ? __n : m;'#10,
    '      for (size_t i = 0; i < n; i++)'#10'        if (__p[i] != s[i]) return (unsigned char)__p[i] < (unsigned char)s[i] ? -1 : 1;'#10'      return __n < m ? -1 : __n > m ? 1 : 0;'#10'    }'#10,
    '    int compare(const string& o) const { return compare(o.__p, o.__n); }'#10'    int compare(const char* s) const { return compare(s, __len(s)); }'#10,
    '    int compare(size_t pos, size_t n, const string& o) const { return substr(pos, n).compare(o); }'#10'    int compare(size_t pos, size_t n, const char* s) const { return substr(pos, n).compare(s); }'#10,
    '  };'#10#10'  inline string operator+(const string& a, const string& b) { string r(a); r.append(b); return r; }'#10,
    '  inline string operator+(const string& a, const char* b) { string r(a); r.append(b); return r; }'#10'  inline string operator+(const char* a, const string& b) { string r(a); r.append(b); return r; }'#10,
    '  inline string operator+(const string& a, char c) { string r(a); r.push_back(c); return r; }'#10'  inline string operator+(char c, const string& b) { string r(1, c); r.append(b); return r; }'#10,
    '  inline bool operator==(const string& a, const string& b) { return a.compare(b) == 0; }'#10'  inline bool operator==(const string& a, const char* b) { return a.compare(b) == 0; }'#10,
    '  inline bool operator==(const char* a, const string& b) { return b.compare(a) == 0; }'#10'  inline bool operator!=(const string& a, const string& b) { return a.compare(b) != 0; }'#10,
    '  inline bool operator!=(const string& a, const char* b) { return a.compare(b) != 0; }'#10'  inline bool operator!=(const char* a, const string& b) { return b.compare(a) != 0; }'#10,
    '  inline bool operator<(const string& a, const string& b) { return a.compare(b) < 0; }'#10'  inline bool operator<(const string& a, const char* b) { return a.compare(b) < 0; }'#10,
    '  inline bool operator<(const char* a, const string& b) { return b.compare(a) > 0; }'#10'  inline bool operator>(const string& a, const string& b) { return a.compare(b) > 0; }'#10,
    '  inline bool operator>(const string& a, const char* b) { return a.compare(b) > 0; }'#10'  inline bool operator>(const char* a, const string& b) { return b.compare(a) < 0; }'#10,
    '  inline bool operator<=(const string& a, const string& b) { return a.compare(b) <= 0; }'#10'  inline bool operator>=(const string& a, const string& b) { return a.compare(b) >= 0; }'#10,
    '  inline void swap(string& a, string& b) { a.swap(b); }'#10#10'  inline string to_string(long long v)'#10'  {'#10'    char b[32];'#10'    int k = 0;'#10'    unsigned long long u = v;'#10,
    '    if (v < 0) { b[k++] = ''-''; u = (unsigned long long)(-(v + 1)) + 1; }'#10'    k += __cppc_utoa(u, 10, 0, b + k);'#10'    return string(b, k);'#10'  }'#10,
    '  inline string to_string(int v) { return to_string((long long)v); }'#10'  inline string to_string(long v) { return to_string((long long)v); }'#10,
    '  inline string to_string(unsigned v) { return to_string((long long)v); }'#10'  inline string to_string(unsigned long v) { return to_string((long long)v); }'#10,
    '  inline string to_string(unsigned long long v) { char b[32]; int k = __cppc_utoa(v, 10, 0, b); return string(b, k); }'#10'  inline string to_string(double v)'#10'  {'#10'    char b[400];'#10'    int k = 0;'#10,
    '    if (v < 0) { b[k++] = ''-''; v = -v; }'#10'    k += __cppc_fcvt(v, ''f'', 6, 0, b + k);'#10'    return string(b, k);'#10'  }'#10'  inline string to_string(float v) { return to_string((double)v); }'#10,
    '  inline string to_string(long double v) { return to_string((double)v); }'#10'  inline long long __cppc_sto(const string& s, size_t* idx, int base, int sgn)'#10'  {'#10'    const char* e;'#10'    int ng, ov;'#10,
    '    unsigned long long u = __cppc_strtou(s.c_str(), &e, base, &ng, &ov);'#10'    if (e == s.c_str()) throw invalid_argument("sto* : aucune conversion");'#10'    if (idx) *idx = e - s.c_str();'#10,
    '    return ng ? -(long long)u : (long long)u;'#10'  }'#10'  inline int stoi(const string& s, size_t* idx = 0, int base = 10)'#10'  {'#10'    long long v = __cppc_sto(s, idx, base, 1);'#10,
    '    if (v > 2147483647LL || v < -2147483648LL) throw out_of_range("stoi : hors limites");'#10'    return (int)v;'#10'  }'#10,
    '  inline long stol(const string& s, size_t* idx = 0, int base = 10) { return stoi(s, idx, base); }'#10,
    '  inline long long stoll(const string& s, size_t* idx = 0, int base = 10) { return __cppc_sto(s, idx, base, 1); }'#10,
    '  inline unsigned long stoul(const string& s, size_t* idx = 0, int base = 10) { return (unsigned long)__cppc_sto(s, idx, base, 0); }'#10,
    '  inline unsigned long long stoull(const string& s, size_t* idx = 0, int base = 10) { return (unsigned long long)__cppc_sto(s, idx, base, 0); }'#10'  inline double stod(const string& s, size_t* idx = 0)'#10,
    '  {'#10'    const char* e;'#10'    double v = __cppc_strtod(s.c_str(), &e);'#10'    if (e == s.c_str()) throw invalid_argument("stod : aucune conversion");'#10'    if (idx) *idx = e - s.c_str();'#10'    return v;'#10'  }'#10,
    '  inline float stof(const string& s, size_t* idx = 0) { return (float)stod(s, idx); }'#10'  inline long double stold(const string& s, size_t* idx = 0) { return stod(s, idx); }'#10,
    '  inline string& __cppc_getline_dummy();'#10'}'#10'#endif'#10'%%HEADER iterator'#10'// <iterator> : adaptateurs d''iterateurs et fonctions advance, distance...'#10'#ifndef __CPPC_ITERATOR'#10'#define __CPPC_ITERATOR'#10,
    '#include <utility>'#10'namespace std {'#10'  template <class It> inline void __cppc_adv(It& i, long n, random_access_iterator_tag) { i += n; }'#10,
    '  template <class It, class Tag> inline void __cppc_adv(It& i, long n, Tag) { if (n >= 0) while (n-- > 0) ++i; else while (n++ < 0) --i; }'#10,
    '  template <class It> inline void advance(It& i, long n) { __cppc_adv(i, n, typename iterator_traits<It>::iterator_category()); }'#10,
    '  template <class It> inline long __cppc_dist(It a, It b, random_access_iterator_tag) { return b - a; }'#10,
    '  template <class It, class Tag> inline long __cppc_dist(It a, It b, Tag) { long n = 0; while (a != b) { ++a; ++n; } return n; }'#10,
    '  template <class It> inline long distance(It a, It b) { return __cppc_dist(a, b, typename iterator_traits<It>::iterator_category()); }'#10,
    '  template <class It> inline It next(It i, long n = 1) { advance(i, n); return i; }'#10'  template <class It> inline It prev(It i, long n = 1) { advance(i, -n); return i; }'#10#10,
    '  template <class C> inline auto begin(C& c) -> decltype(c.begin()) { return c.begin(); }'#10'  template <class C> inline auto begin(const C& c) -> decltype(c.begin()) { return c.begin(); }'#10,
    '  template <class C> inline auto end(C& c) -> decltype(c.end()) { return c.end(); }'#10'  template <class C> inline auto end(const C& c) -> decltype(c.end()) { return c.end(); }'#10,
    '  template <class T, size_t N> inline T* begin(T (&a)[N]) { return a; }'#10'  template <class T, size_t N> inline T* end(T (&a)[N]) { return a + N; }'#10,
    '  template <class C> inline auto size(const C& c) -> decltype(c.size()) { return c.size(); }'#10'  template <class T, size_t N> inline size_t size(const T (&a)[N]) { return N; }'#10#10,
    '  template <class It> class reverse_iterator {'#10'  public:'#10'    typedef typename iterator_traits<It>::value_type value_type;'#10'    typedef typename iterator_traits<It>::difference_type difference_type;'#10,
    '    typedef typename iterator_traits<It>::pointer pointer;'#10'    typedef typename iterator_traits<It>::reference reference;'#10,
    '    typedef typename iterator_traits<It>::iterator_category iterator_category;'#10'    It __i;'#10'    reverse_iterator() : __i() {}'#10'    explicit reverse_iterator(It i) : __i(i) {}'#10,
    '    template <class U> reverse_iterator(const reverse_iterator<U>& o) : __i(o.__i) {}'#10'    It base() const { return __i; }'#10'    reference operator*() const { It t = __i; --t; return *t; }'#10,
    '    pointer operator->() const { It t = __i; --t; return &*t; }'#10'    reverse_iterator& operator++() { --__i; return *this; }'#10,
    '    reverse_iterator operator++(int) { reverse_iterator t = *this; --__i; return t; }'#10'    reverse_iterator& operator--() { ++__i; return *this; }'#10,
    '    reverse_iterator operator--(int) { reverse_iterator t = *this; ++__i; return t; }'#10'    reverse_iterator operator+(difference_type n) const { return reverse_iterator(__i - n); }'#10,
    '    reverse_iterator operator-(difference_type n) const { return reverse_iterator(__i + n); }'#10'    reverse_iterator& operator+=(difference_type n) { __i -= n; return *this; }'#10,
    '    reverse_iterator& operator-=(difference_type n) { __i += n; return *this; }'#10'    reference operator[](difference_type n) const { return *(*this + n); }'#10,
    '    difference_type operator-(const reverse_iterator& o) const { return o.__i - __i; }'#10'    bool operator==(const reverse_iterator& o) const { return __i == o.__i; }'#10,
    '    bool operator!=(const reverse_iterator& o) const { return !(__i == o.__i); }'#10'    bool operator<(const reverse_iterator& o) const { return o.__i < __i; }'#10,
    '    bool operator>(const reverse_iterator& o) const { return __i < o.__i; }'#10'    bool operator<=(const reverse_iterator& o) const { return !(__i < o.__i); }'#10,
    '    bool operator>=(const reverse_iterator& o) const { return !(o.__i < __i); }'#10'  };'#10'  template <class It> inline reverse_iterator<It> make_reverse_iterator(It i) { return reverse_iterator<It>(i); }'#10#10,
    '  template <class C> class back_insert_iterator {'#10'  public:'#10'    typedef output_iterator_tag iterator_category;'#10'    typedef void value_type;'#10'    typedef long difference_type;'#10'    typedef void pointer;'#10,
    '    typedef void reference;'#10'    C* __c;'#10'    explicit back_insert_iterator(C& c) : __c(&c) {}'#10'    back_insert_iterator& operator=(const typename C::value_type& v) { __c->push_back(v); return *this; }'#10,
    '    back_insert_iterator& operator*() { return *this; }'#10'    back_insert_iterator& operator++() { return *this; }'#10'    back_insert_iterator operator++(int) { return *this; }'#10'  };'#10,
    '  template <class C> inline back_insert_iterator<C> back_inserter(C& c) { return back_insert_iterator<C>(c); }'#10'  template <class C> class front_insert_iterator {'#10'  public:'#10,
    '    typedef output_iterator_tag iterator_category;'#10'    typedef void value_type;'#10'    typedef long difference_type;'#10'    typedef void pointer;'#10'    typedef void reference;'#10'    C* __c;'#10,
    '    explicit front_insert_iterator(C& c) : __c(&c) {}'#10'    front_insert_iterator& operator=(const typename C::value_type& v) { __c->push_front(v); return *this; }'#10,
    '    front_insert_iterator& operator*() { return *this; }'#10'    front_insert_iterator& operator++() { return *this; }'#10'    front_insert_iterator operator++(int) { return *this; }'#10'  };'#10,
    '  template <class C> inline front_insert_iterator<C> front_inserter(C& c) { return front_insert_iterator<C>(c); }'#10'  template <class C> class insert_iterator {'#10'  public:'#10,
    '    typedef output_iterator_tag iterator_category;'#10'    typedef void value_type;'#10'    typedef long difference_type;'#10'    typedef void pointer;'#10'    typedef void reference;'#10'    C* __c;'#10,
    '    typename C::iterator __i;'#10'    insert_iterator(C& c, typename C::iterator i) : __c(&c), __i(i) {}'#10,
    '    insert_iterator& operator=(const typename C::value_type& v) { __i = __c->insert(__i, v); ++__i; return *this; }'#10'    insert_iterator& operator*() { return *this; }'#10,
    '    insert_iterator& operator++() { return *this; }'#10'    insert_iterator operator++(int) { return *this; }'#10'  };'#10,
    '  template <class C> inline insert_iterator<C> inserter(C& c, typename C::iterator i) { return insert_iterator<C>(c, i); }'#10'}'#10'#endif'#10'%%HEADER vector'#10,
    '// <vector> : tableau dynamique. L''iterateur est un pointeur T*.'#10'#ifndef __CPPC_VECTOR'#10'#define __CPPC_VECTOR'#10'#include <new>'#10'#include <iterator>'#10'#include <stdexcept>'#10'namespace std {'#10,
    '  template <class T, class A = allocator<T> > class vector {'#10'  public:'#10'    typedef T value_type;'#10'    typedef A allocator_type;'#10'    typedef size_t size_type;'#10'    typedef long difference_type;'#10,
    '    typedef T& reference;'#10'    typedef const T& const_reference;'#10'    typedef T* pointer;'#10'    typedef const T* const_pointer;'#10'    typedef T* iterator;'#10'    typedef const T* const_iterator;'#10,
    '    typedef std::reverse_iterator<T*> reverse_iterator;'#10'    typedef std::reverse_iterator<const T*> const_reverse_iterator;'#10'  private:'#10'    T* __p;'#10'    size_t __n, __cap;'#10,
    '    static T* __raw(size_t n) { return n ? (T*)operator new(n * sizeof(T)) : 0; }'#10'    void __grow(size_t want)'#10'    {'#10'      if (want <= __cap) return;'#10'      size_t c = __cap ? __cap * 2 : 4;'#10,
    '      if (c < want) c = want;'#10'      T* q = __raw(c);'#10'      for (size_t i = 0; i < __n; i++) { new (q + i) T(std::move(__p[i])); __p[i].~T(); }'#10'      if (__p) operator delete(__p);'#10'      __p = q;'#10,
    '      __cap = c;'#10'    }'#10'    void __destroy(size_t from) { for (size_t i = from; i < __n; i++) __p[i].~T(); if (from < __n) __n = from; }'#10'  public:'#10'    vector() : __p(0), __n(0), __cap(0) {}'#10,
    '    explicit vector(const A&) : __p(0), __n(0), __cap(0) {}'#10'    explicit vector(size_t n) : __p(0), __n(0), __cap(0) { __grow(n); for (; __n < n; __n++) new (__p + __n) T(); }'#10,
    '    vector(size_t n, const T& v) : __p(0), __n(0), __cap(0) { __grow(n); for (; __n < n; __n++) new (__p + __n) T(v); }'#10,
    '    vector(int n, const T& v) : __p(0), __n(0), __cap(0) { __grow(n); for (; __n < (size_t)n; __n++) new (__p + __n) T(v); }'#10,
    '    template <class It> void __rinit(It a, It b, false_type) { for (; a != b; ++a) push_back(*a); }'#10,
    '    template <class It> void __rinit(It a, It b, true_type) { size_t n = (size_t)a; __grow(n); for (; __n < n; __n++) new (__p + __n) T((T)b); }'#10,
    '    template <class It> vector(It a, It b) : __p(0), __n(0), __cap(0) { __rinit(a, b, typename is_integral<It>::type()); }'#10,
    '    vector(const vector& o) : __p(0), __n(0), __cap(0) { __grow(o.__n); for (; __n < o.__n; __n++) new (__p + __n) T(o.__p[__n]); }'#10,
    '    vector(vector&& o) : __p(o.__p), __n(o.__n), __cap(o.__cap) { o.__p = 0; o.__n = 0; o.__cap = 0; }'#10,
    '    vector(initializer_list<T> l) : __p(0), __n(0), __cap(0) { __grow(l.size()); for (const T* q = l.begin(); q != l.end(); ++q) new (__p + __n++) T(*q); }'#10,
    '    ~vector() { __destroy(0); if (__p) operator delete(__p); }'#10'    vector& operator=(const vector& o)'#10'    {'#10'      if (this == &o) return *this;'#10'      clear();'#10'      __grow(o.__n);'#10,
    '      for (; __n < o.__n; __n++) new (__p + __n) T(o.__p[__n]);'#10'      return *this;'#10'    }'#10'    vector& operator=(vector&& o)'#10'    {'#10'      if (this == &o) return *this;'#10'      __destroy(0);'#10,
    '      if (__p) operator delete(__p);'#10'      __p = o.__p; __n = o.__n; __cap = o.__cap;'#10'      o.__p = 0; o.__n = 0; o.__cap = 0;'#10'      return *this;'#10'    }'#10,
    '    vector& operator=(initializer_list<T> l) { assign(l.begin(), l.end()); return *this; }'#10'    void assign(size_t n, const T& v) { clear(); __grow(n); for (; __n < n; __n++) new (__p + __n) T(v); }'#10,
    '    template <class It> void assign(It a, It b) { clear(); __rinit(a, b, typename is_integral<It>::type()); }'#10'    void assign(initializer_list<T> l) { assign(l.begin(), l.end()); }'#10,
    '    A get_allocator() const { return A(); }'#10#10'    T& at(size_t i) { if (i >= __n) throw out_of_range("vector::at : indice hors limites"); return __p[i]; }'#10,
    '    const T& at(size_t i) const { if (i >= __n) throw out_of_range("vector::at : indice hors limites"); return __p[i]; }'#10'    T& operator[](size_t i) { return __p[i]; }'#10,
    '    const T& operator[](size_t i) const { return __p[i]; }'#10'    T& front() { return __p[0]; }'#10'    const T& front() const { return __p[0]; }'#10'    T& back() { return __p[__n - 1]; }'#10,
    '    const T& back() const { return __p[__n - 1]; }'#10'    T* data() { return __p; }'#10'    const T* data() const { return __p; }'#10#10'    iterator begin() { return __p; }'#10,
    '    const_iterator begin() const { return __p; }'#10'    const_iterator cbegin() const { return __p; }'#10'    iterator end() { return __p + __n; }'#10'    const_iterator end() const { return __p + __n; }'#10,
    '    const_iterator cend() const { return __p + __n; }'#10'    reverse_iterator rbegin() { return reverse_iterator(__p + __n); }'#10,
    '    const_reverse_iterator rbegin() const { return const_reverse_iterator(__p + __n); }'#10'    reverse_iterator rend() { return reverse_iterator(__p); }'#10,
    '    const_reverse_iterator rend() const { return const_reverse_iterator(__p); }'#10#10'    bool empty() const { return __n == 0; }'#10'    size_t size() const { return __n; }'#10,
    '    size_t max_size() const { return 0x7FFFFFFF / sizeof(T); }'#10'    void reserve(size_t n) { __grow(n); }'#10'    size_t capacity() const { return __cap; }'#10'    void shrink_to_fit() {}'#10#10,
    '    void clear() { __destroy(0); }'#10'    void push_back(const T& v)'#10'    {'#10'      if (__n == __cap) { T t(v); __grow(__n + 1); new (__p + __n) T(std::move(t)); }'#10'      else new (__p + __n) T(v);'#10,
    '      __n++;'#10'    }'#10'    void push_back(T&& v) { __grow(__n + 1); new (__p + __n) T(std::move(v)); __n++; }'#10'    // emplace : 0 a 4 arguments (pas de templates variadiques)'#10,
    '    void emplace_back() { __grow(__n + 1); new (__p + __n) T(); __n++; }'#10'    template <class A1> void emplace_back(A1&& a1) { __grow(__n + 1); new (__p + __n) T(std::forward<A1>(a1)); __n++; }'#10,
    '    template <class A1, class A2> void emplace_back(A1&& a1, A2&& a2) { __grow(__n + 1); new (__p + __n) T(std::forward<A1>(a1), std::forward<A2>(a2)); __n++; }'#10,
    '    template <class A1, class A2, class A3> void emplace_back(A1&& a1, A2&& a2, A3&& a3) { __grow(__n + 1); new (__p + __n) T(std::forward<A1>(a1), std::forward<A2>(a2), std::forward<A3>(a3)); __n++; ',
    '}'#10'    template <class A1, class A2, class A3, class A4> void emplace_back(A1&& a1, A2&& a2, A3&& a3, A4&& a4) { __grow(__n + 1); new (__p + __n) T(std::forward<A1>(a1), std::forward<A2>(a2), std::forw',
    'ard<A3>(a3), std::forward<A4>(a4)); __n++; }'#10'    void pop_back() { __n--; __p[__n].~T(); }'#10'    iterator insert(const_iterator pos, const T& v) { return insert(pos, (size_t)1, v); }'#10,
    '    iterator insert(const_iterator pos, T&& v)'#10'    {'#10'      size_t k = pos - __p;'#10'      __grow(__n + 1);'#10'      if (k == __n) { new (__p + __n) T(std::move(v)); __n++; return __p + k; }'#10,
    '      new (__p + __n) T(std::move(__p[__n - 1]));'#10'      for (size_t i = __n - 1; i > k; i--) __p[i] = std::move(__p[i - 1]);'#10'      __p[k] = std::move(v);'#10'      __n++;'#10'      return __p + k;'#10'    }'#10,
    '    iterator insert(const_iterator pos, size_t cnt, const T& v0)'#10'    {'#10'      size_t k = pos - __p;'#10'      if (cnt == 0) return __p + k;'#10'      T v(v0);'#10'      __grow(__n + cnt);'#10,
    '      for (size_t i = __n; i > k; i--) { new (__p + i - 1 + cnt) T(std::move(__p[i - 1])); __p[i - 1].~T(); }'#10'      for (size_t i = 0; i < cnt; i++) new (__p + k + i) T(v);'#10'      __n += cnt;'#10,
    '      return __p + k;'#10'    }'#10'    iterator insert(const_iterator pos, int cnt, const T& v) { return insert(pos, (size_t)cnt, v); }'#10,
    '    template <class It> iterator insert(const_iterator pos, It a, It b)'#10'    {'#10'      size_t k = pos - __p;'#10'      vector t;'#10'      t.__rinit(a, b, typename is_integral<It>::type());'#10,
    '      size_t cnt = t.size();'#10'      if (cnt == 0) return __p + k;'#10'      __grow(__n + cnt);'#10'      for (size_t i = __n; i > k; i--) { new (__p + i - 1 + cnt) T(std::move(__p[i - 1])); __p[i - 1].~T(); }'#10,
    '      for (size_t i = 0; i < cnt; i++) new (__p + k + i) T(std::move(t.__p[i]));'#10'      __n += cnt;'#10'      return __p + k;'#10'    }'#10,
    '    iterator insert(const_iterator pos, initializer_list<T> l) { return insert(pos, l.begin(), l.end()); }'#10,
    '    template <class A1> iterator emplace(const_iterator pos, A1&& a1) { return insert(pos, T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> iterator emplace(const_iterator pos, A1&& a1, A2&& a2) { return insert(pos, T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '    template <class A1, class A2, class A3> iterator emplace(const_iterator pos, A1&& a1, A2&& a2, A3&& a3) { return insert(pos, T(std::forward<A1>(a1), std::forward<A2>(a2), std::forward<A3>(a3))); }',
    #10'    iterator erase(const_iterator pos) { return erase(pos, pos + 1); }'#10'    iterator erase(const_iterator a, const_iterator b)'#10'    {'#10'      size_t k = a - __p, m = b - a;'#10,
    '      if (m == 0) return __p + k;'#10'      for (size_t i = k; i + m < __n; i++) __p[i] = std::move(__p[i + m]);'#10'      __destroy(__n - m);'#10'      return __p + k;'#10'    }'#10,
    '    void resize(size_t n) { if (n < __n) __destroy(n); else { __grow(n); for (; __n < n; __n++) new (__p + __n) T(); } }'#10,
    '    void resize(size_t n, const T& v) { if (n < __n) __destroy(n); else { __grow(n); for (; __n < n; __n++) new (__p + __n) T(v); } }'#10'    void swap(vector& o)'#10'    {'#10,
    '      T* p = __p; __p = o.__p; o.__p = p;'#10'      size_t t = __n; __n = o.__n; o.__n = t;'#10'      t = __cap; __cap = o.__cap; o.__cap = t;'#10'    }'#10'  };'#10,
    '  template <class T, class A> inline bool operator==(const vector<T, A>& a, const vector<T, A>& b)'#10'  {'#10'    if (a.size() != b.size()) return false;'#10,
    '    for (size_t i = 0; i < a.size(); i++) if (!(a[i] == b[i])) return false;'#10'    return true;'#10'  }'#10,
    '  template <class T, class A> inline bool operator!=(const vector<T, A>& a, const vector<T, A>& b) { return !(a == b); }'#10,
    '  template <class T, class A> inline bool operator<(const vector<T, A>& a, const vector<T, A>& b)'#10'  {'#10,
    '    for (size_t i = 0; i < a.size() && i < b.size(); i++) { if (a[i] < b[i]) return true; if (b[i] < a[i]) return false; }'#10'    return a.size() < b.size();'#10'  }'#10,
    '  template <class T, class A> inline bool operator>(const vector<T, A>& a, const vector<T, A>& b) { return b < a; }'#10,
    '  template <class T, class A> inline bool operator<=(const vector<T, A>& a, const vector<T, A>& b) { return !(b < a); }'#10,
    '  template <class T, class A> inline bool operator>=(const vector<T, A>& a, const vector<T, A>& b) { return !(a < b); }'#10,
    '  template <class T, class A> inline void swap(vector<T, A>& a, vector<T, A>& b) { a.swap(b); }'#10'}'#10'#endif'#10'%%HEADER iostream istream ostream ios iosfwd streambuf iostream.h'#10,
    '// <iostream>, <istream>, <ostream>, <ios> : flux d''entree et de sortie.'#10'// L''etat d''un flux (format, erreurs, fichier FILE* ou tampon de chaine)'#10,
    '// est dans ios_base ; __st designe l''objet qui le porte (iostream partage'#10'// l''etat de ses deux bases istream et ostream).'#10'#ifndef __CPPC_IOSTREAM'#10'#define __CPPC_IOSTREAM'#10'#include <cstdio>'#10,
    '#include <string>'#10'#include <iterator>'#10'namespace std {'#10'  typedef long streamsize;'#10'  typedef long streamoff;'#10'  typedef long streampos;'#10'  class ostream;'#10'  class ios_base {'#10'  public:'#10,
    '    typedef int fmtflags;'#10'    typedef int iostate;'#10'    typedef int openmode;'#10'    typedef int seekdir;'#10'    enum {'#10,
    '      boolalpha = 1, dec = 2, fixed = 4, hex = 8, internal = 16, left = 32, oct = 64, right = 128,'#10'      scientific = 256, showbase = 512, showpoint = 1024, showpos = 2048, skipws = 4096,'#10,
    '      unitbuf = 8192, uppercase = 16384,'#10'      adjustfield = 32 | 128 | 16, basefield = 2 | 64 | 8, floatfield = 256 | 4'#10'    };'#10'    enum { goodbit = 0, badbit = 1, eofbit = 2, failbit = 4 };'#10,
    '    enum { app = 1, ate = 2, binary = 4, in = 8, out = 16, trunc = 32 };'#10'    enum { beg = 0, cur = 1, end = 2 };'#10'    class failure : public exception {'#10'    public:'#10'      failure(const char* m) {}'#10,
    '      virtual const char* what() const { return "std::ios_base::failure"; }'#10'    };'#10'  protected:'#10'    ios_base* __st;'#10'    int __fl, __w, __pr;'#10'    char __fc;'#10'    int __state, __exc;'#10'    FILE* __f;'#10,
    '    string __sb;'#10'    size_t __rp;'#10'    int __kind;            // 0 rien, 1 FILE* (ouvert par le flux si 3), 2 chaine'#10'    int __last;'#10'    streamsize __gc;'#10'    ostream* __tie;'#10'  public:'#10,
    '    ios_base() : __st(this), __fl(dec | skipws), __w(0), __pr(6), __fc('' ''), __state(0), __exc(0),'#10'      __f(0), __rp(0), __kind(0), __last(-1), __gc(0), __tie(0) {}'#10,
    '    virtual ~ios_base() { if (__st == this && __kind == 3 && __f) fclose(__f); }'#10'    void __share(ios_base* o) { __st = o->__st; }'#10'    fmtflags flags() const { return __st->__fl; }'#10,
    '    fmtflags flags(fmtflags f) { fmtflags o = __st->__fl; __st->__fl = f; return o; }'#10'    fmtflags setf(fmtflags f) { fmtflags o = __st->__fl; __st->__fl |= f; return o; }'#10,
    '    fmtflags setf(fmtflags f, fmtflags mask) { fmtflags o = __st->__fl; __st->__fl = (__st->__fl & ~mask) | (f & mask); return o; }'#10'    void unsetf(fmtflags f) { __st->__fl &= ~f; }'#10,
    '    streamsize width() const { return __st->__w; }'#10'    streamsize width(streamsize w) { streamsize o = __st->__w; __st->__w = w; return o; }'#10'    streamsize precision() const { return __st->__pr; }'#10,
    '    streamsize precision(streamsize p) { streamsize o = __st->__pr; __st->__pr = p; return o; }'#10'    char fill() const { return __st->__fc; }'#10,
    '    char fill(char c) { char o = __st->__fc; __st->__fc = c; return o; }'#10'    iostate rdstate() const { return __st->__state; }'#10'    void clear(iostate s = 0)'#10'    {'#10'      __st->__state = s;'#10,
    '      if (__st->__state & __st->__exc) throw failure("flux");'#10'    }'#10'    void setstate(iostate s) { clear(__st->__state | s); }'#10'    bool good() const { return __st->__state == 0; }'#10,
    '    bool eof() const { return (__st->__state & eofbit) != 0; }'#10'    bool fail() const { return (__st->__state & (failbit | badbit)) != 0; }'#10,
    '    bool bad() const { return (__st->__state & badbit) != 0; }'#10'    bool operator!() const { return fail(); }'#10'    explicit operator bool() const { return !fail(); }'#10,
    '    iostate exceptions() const { return __st->__exc; }'#10'    void exceptions(iostate e) { __st->__exc = e; clear(__st->__state); }'#10'    ostream* tie() const { return __st->__tie; }'#10,
    '    ostream* tie(ostream* t) { ostream* o = __st->__tie; __st->__tie = t; return o; }'#10'    static bool sync_with_stdio(bool b = true) { return true; }'#10#10'    // primitives (sur l''etat partage)'#10,
    '    void __write(const char* s, int n)'#10'    {'#10'      ios_base* t = __st;'#10'      if (t->__kind == 2) t->__sb.append(s, n);'#10,
    '      else if (t->__f) { __cppc_fwrite_raw(t->__f, s, n); if (t->__f->flags & 8) t->__state |= badbit; }'#10'      else t->__state |= badbit;'#10'    }'#10,
    '    void __flushbuf() { if (__st->__f) fflush(__st->__f); }'#10'    void __tieflush();'#10'    int __getc()'#10'    {'#10'      ios_base* t = __st;'#10'      int c;'#10,
    '      if (t->__kind == 2) c = t->__rp < t->__sb.size() ? (unsigned char)t->__sb[t->__rp++] : -1;'#10'      else if (t->__f) { if (t->__tie) __tieflush(); c = fgetc(t->__f); }'#10'      else c = -1;'#10,
    '      t->__last = c;'#10'      return c;'#10'    }'#10'    int __peekc()'#10'    {'#10'      ios_base* t = __st;'#10'      if (t->__kind == 2) return t->__rp < t->__sb.size() ? (unsigned char)t->__sb[t->__rp] : -1;'#10,
    '      if (!t->__f) return -1;'#10'      if (t->__tie) __tieflush();'#10'      int c = fgetc(t->__f);'#10'      if (c != -1) ungetc(c, t->__f);'#10'      return c;'#10'    }'#10'    void __ungetc(int c)'#10'    {'#10,
    '      ios_base* t = __st;'#10'      if (c == -1) return;'#10'      if (t->__kind == 2) { if (t->__rp > 0) t->__rp--; }'#10'      else if (t->__f) ungetc(c, t->__f);'#10'    }'#10,
    '    // saute les blancs ; rend faux en fin de flux'#10'    bool __skip()'#10'    {'#10'      if (fail()) return false;'#10'      if (!(__st->__fl & skipws)) return true;'#10'      int c;'#10,
    '      do c = __getc(); while (c == '' '' || (c >= 9 && c <= 13));'#10'      if (c == -1) { setstate(eofbit | failbit); return false; }'#10'      __ungetc(c);'#10'      return true;'#10'    }'#10'  };'#10,
    '  typedef ios_base ios;'#10#10'  class ostream : public ios_base {'#10'  public:'#10'    ostream() {}'#10'    ostream(FILE* f) { __f = f; __kind = 1; }'#10'    ostream& put(char c) { __write(&c, 1); return *this; }'#10,
    '    ostream& write(const char* s, streamsize n) { __write(s, n); return *this; }'#10'    ostream& flush() { __flushbuf(); return *this; }'#10'    streampos tellp()'#10'    {'#10,
    '      if (__st->__kind == 2) return __st->__sb.size();'#10'      if (__st->__f) return ftell(__st->__f);'#10'      return -1;'#10'    }'#10'    ostream& seekp(streamoff o, int dir = 0)'#10'    {'#10,
    '      if (__st->__f) { if (fseek(__st->__f, o, dir) != 0) setstate(failbit); }'#10'      return *this;'#10'    }'#10'    void __pad(const char* s, int n, int numeric)'#10'    {'#10'      int w = __st->__w;'#10,
    '      __st->__w = 0;'#10'      if (w <= n) { __write(s, n); return; }'#10'      int pad = w - n;'#10'      int adj = __st->__fl & adjustfield;'#10'      char f = __st->__fc;'#10,
    '      if (adj == left) { __write(s, n); while (pad-- > 0) __write(&f, 1); return; }'#10'      if (adj == internal && numeric && n > 0) {'#10'        int k = 0;'#10'        if (s[0] == ''-'' || s[0] == ''+'') k = 1;'#10,
    '        if (n > k + 1 && s[k] == ''0'' && (s[k + 1] == ''x'' || s[k + 1] == ''X'')) k += 2;'#10'        __write(s, k);'#10'        while (pad-- > 0) __write(&f, 1);'#10'        __write(s + k, n - k);'#10'        return;'#10,
    '      }'#10'      while (pad-- > 0) __write(&f, 1);'#10'      __write(s, n);'#10'    }'#10'    ostream& __int(unsigned long long u, bool neg, bool sgn)'#10'    {'#10'      char b[80];'#10'      int k = 0, fl = __st->__fl;'#10,
    '      int base = (fl & hex) ? 16 : (fl & oct) ? 8 : 10;'#10'      if (base == 10 && sgn) {'#10'        if (neg) b[k++] = ''-''; else if (fl & showpos) b[k++] = ''+'';'#10'      }'#10,
    '      if ((fl & showbase) && u != 0) {'#10'        if (base == 16) { b[k++] = ''0''; b[k++] = (fl & uppercase) ? ''X'' : ''x''; }'#10'        else if (base == 8) b[k++] = ''0'';'#10'      }'#10,
    '      k += __cppc_utoa(u, base, (fl & uppercase) != 0, b + k);'#10'      __pad(b, k, 1);'#10'      return *this;'#10'    }'#10'    ostream& __dbl(double v)'#10'    {'#10'      char b[420];'#10'      int k = 0, fl = __st->__fl;'#10,
    '      if (v < 0 || (v == 0.0 && 1.0 / v < 0)) { b[k++] = ''-''; v = -v; }'#10'      else if (fl & showpos) b[k++] = ''+'';'#10'      int ff = fl & floatfield;'#10,
    '      int conv = ff == fixed ? ''f'' : ff == scientific ? ''e'' : ''g'';'#10'      if (fl & uppercase) conv -= 32;'#10'      int p = __st->__pr;'#10'      if (p > 340) p = 340;'#10'      if (p < 0) p = 6;'#10,
    '      k += __cppc_fcvt(v, conv, p, (fl & showpoint) != 0, b + k);'#10'      __pad(b, k, 1);'#10'      return *this;'#10'    }'#10,
    '    ostream& operator<<(int v) { return __int(v < 0 ? (unsigned long long)(-(long long)v) : (unsigned long long)v, v < 0, true); }'#10,
    '    ostream& operator<<(unsigned v) { return __int(v, false, false); }'#10'    ostream& operator<<(long v) { return *this << (int)v; }'#10,
    '    ostream& operator<<(unsigned long v) { return __int(v, false, false); }'#10'    ostream& operator<<(short v) { return *this << (int)v; }'#10,
    '    ostream& operator<<(unsigned short v) { return __int(v, false, false); }'#10'    ostream& operator<<(long long v)'#10'    {'#10,
    '      if ((__st->__fl & basefield) != dec && (__st->__fl & basefield) != 0) return __int((unsigned long long)v, false, false);'#10,
    '      return __int(v < 0 ? (unsigned long long)(-(v + 1)) + 1 : (unsigned long long)v, v < 0, true);'#10'    }'#10'    ostream& operator<<(unsigned long long v) { return __int(v, false, false); }'#10,
    '    ostream& operator<<(double v) { return __dbl(v); }'#10'    ostream& operator<<(float v) { return __dbl(v); }'#10'    ostream& operator<<(long double v) { return __dbl(v); }'#10,
    '    ostream& operator<<(bool b)'#10'    {'#10'      if (__st->__fl & boolalpha) { if (b) __pad("true", 4, 0); else __pad("false", 5, 0); return *this; }'#10'      return __int(b ? 1 : 0, false, true);'#10'    }'#10,
    '    ostream& operator<<(const void* p)'#10'    {'#10'      char b[16];'#10'      if (!p) { __pad("0", 1, 1); return *this; }'#10'      b[0] = ''0''; b[1] = ''x'';'#10,
    '      int k = 2 + __cppc_utoa((unsigned)p, 16, 0, b + 2);'#10'      __pad(b, k, 1);'#10'      return *this;'#10'    }'#10'    ostream& operator<<(decltype(nullptr)) { __pad("nullptr", 7, 0); return *this; }'#10,
    '    ostream& operator<<(ostream& (*m)(ostream&)) { return m(*this); }'#10'    ostream& operator<<(ios_base& (*m)(ios_base&)) { m(*this); return *this; }'#10'  };'#10#10,
    '  inline ostream& operator<<(ostream& o, char c) { o.__pad(&c, 1, 0); return o; }'#10'  inline ostream& operator<<(ostream& o, signed char c) { char x = c; o.__pad(&x, 1, 0); return o; }'#10,
    '  inline ostream& operator<<(ostream& o, unsigned char c) { char x = c; o.__pad(&x, 1, 0); return o; }'#10'  inline ostream& operator<<(ostream& o, const char* s)'#10'  {'#10,
    '    if (!s) { o.setstate(ios_base::badbit); return o; }'#10'    o.__pad(s, __cppc_strlen(s), 0);'#10'    return o;'#10'  }'#10,
    '  inline ostream& operator<<(ostream& o, const signed char* s) { return o << (const char*)s; }'#10'  inline ostream& operator<<(ostream& o, const unsigned char* s) { return o << (const char*)s; }'#10,
    '  inline ostream& operator<<(ostream& o, const string& s) { o.__pad(s.c_str(), s.size(), 0); return o; }'#10#10'  inline void ios_base::__tieflush() { if (__st->__tie) __st->__tie->flush(); }'#10#10,
    '  inline ostream& endl(ostream& o) { o.put(''\n''); o.flush(); return o; }'#10'  inline ostream& ends(ostream& o) { o.put(0); return o; }'#10'  inline ostream& flush(ostream& o) { o.flush(); return o; }'#10,
    '  inline ios_base& dec(ios_base& s) { s.setf(ios_base::dec, ios_base::basefield); return s; }'#10'  inline ios_base& hex(ios_base& s) { s.setf(ios_base::hex, ios_base::basefield); return s; }'#10,
    '  inline ios_base& oct(ios_base& s) { s.setf(ios_base::oct, ios_base::basefield); return s; }'#10'  inline ios_base& fixed(ios_base& s) { s.setf(ios_base::fixed, ios_base::floatfield); return s; }'#10,
    '  inline ios_base& scientific(ios_base& s) { s.setf(ios_base::scientific, ios_base::floatfield); return s; }'#10'  inline ios_base& defaultfloat(ios_base& s) { s.unsetf(ios_base::floatfield); return s; }'#10,
    '  inline ios_base& left(ios_base& s) { s.setf(ios_base::left, ios_base::adjustfield); return s; }'#10'  inline ios_base& right(ios_base& s) { s.setf(ios_base::right, ios_base::adjustfield); return s; }'#10,
    '  inline ios_base& internal(ios_base& s) { s.setf(ios_base::internal, ios_base::adjustfield); return s; }'#10'  inline ios_base& boolalpha(ios_base& s) { s.setf(ios_base::boolalpha); return s; }'#10,
    '  inline ios_base& noboolalpha(ios_base& s) { s.unsetf(ios_base::boolalpha); return s; }'#10'  inline ios_base& showbase(ios_base& s) { s.setf(ios_base::showbase); return s; }'#10,
    '  inline ios_base& noshowbase(ios_base& s) { s.unsetf(ios_base::showbase); return s; }'#10'  inline ios_base& showpoint(ios_base& s) { s.setf(ios_base::showpoint); return s; }'#10,
    '  inline ios_base& noshowpoint(ios_base& s) { s.unsetf(ios_base::showpoint); return s; }'#10'  inline ios_base& showpos(ios_base& s) { s.setf(ios_base::showpos); return s; }'#10,
    '  inline ios_base& noshowpos(ios_base& s) { s.unsetf(ios_base::showpos); return s; }'#10'  inline ios_base& uppercase(ios_base& s) { s.setf(ios_base::uppercase); return s; }'#10,
    '  inline ios_base& nouppercase(ios_base& s) { s.unsetf(ios_base::uppercase); return s; }'#10'  inline ios_base& skipws(ios_base& s) { s.setf(ios_base::skipws); return s; }'#10,
    '  inline ios_base& noskipws(ios_base& s) { s.unsetf(ios_base::skipws); return s; }'#10'  inline ios_base& unitbuf(ios_base& s) { s.setf(ios_base::unitbuf); return s; }'#10,
    '  inline ios_base& nounitbuf(ios_base& s) { s.unsetf(ios_base::unitbuf); return s; }'#10#10'  class istream : public ios_base {'#10'  public:'#10'    istream() {}'#10'    istream(FILE* f) { __f = f; __kind = 1; }'#10,
    '    streamsize gcount() const { return __st->__gc; }'#10'    int get()'#10'    {'#10'      __st->__gc = 0;'#10'      int c = __getc();'#10'      if (c == -1) setstate(eofbit | failbit); else __st->__gc = 1;'#10,
    '      return c;'#10'    }'#10'    istream& get(char& c) { int x = get(); if (x != -1) c = (char)x; return *this; }'#10'    istream& get(char* s, streamsize n, char d = ''\n'')'#10'    {'#10'      streamsize k = 0;'#10,
    '      while (k + 1 < n) {'#10'        int c = __getc();'#10'        if (c == -1) { setstate(eofbit); break; }'#10'        if (c == d) { __ungetc(c); break; }'#10'        s[k++] = (char)c;'#10'      }'#10,
    '      if (n > 0) s[k] = 0;'#10'      __st->__gc = k;'#10'      if (k == 0) setstate(failbit);'#10'      return *this;'#10'    }'#10'    istream& getline(char* s, streamsize n, char d = ''\n'')'#10'    {'#10,
    '      streamsize k = 0, used = 0;'#10'      for (;;) {'#10'        int c = __getc();'#10'        if (c == -1) { setstate(eofbit); if (used == 0) setstate(failbit); break; }'#10'        used++;'#10,
    '        if (c == d) break;'#10'        if (k + 1 >= n) { __ungetc(c); used--; setstate(failbit); break; }'#10'        s[k++] = (char)c;'#10'      }'#10'      if (n > 0) s[k] = 0;'#10'      __st->__gc = used;'#10,
    '      return *this;'#10'    }'#10'    int peek()'#10'    {'#10'      if (fail()) return -1;'#10'      int c = __peekc();'#10'      if (c == -1) setstate(eofbit);'#10'      return c;'#10'    }'#10,
    '    istream& unget() { __ungetc(__st->__last); return *this; }'#10'    istream& putback(char c) { __ungetc((unsigned char)c); return *this; }'#10'    istream& ignore(streamsize n = 1, int d = -1)'#10'    {'#10,
    '      streamsize k = 0;'#10'      while (n == 0x7FFFFFFF || k < n) {'#10'        int c = __getc();'#10'        if (c == -1) { setstate(eofbit); break; }'#10'        k++;'#10'        if (c == d) break;'#10'      }'#10,
    '      __st->__gc = k;'#10'      return *this;'#10'    }'#10'    istream& read(char* s, streamsize n)'#10'    {'#10'      streamsize k = 0;'#10'      while (k < n) {'#10'        int c = __getc();'#10,
    '        if (c == -1) { setstate(eofbit | failbit); break; }'#10'        s[k++] = (char)c;'#10'      }'#10'      __st->__gc = k;'#10'      return *this;'#10'    }'#10,
    '    streamsize readsome(char* s, streamsize n) { read(s, n); return gcount(); }'#10'    streampos tellg()'#10'    {'#10'      if (fail()) return -1;'#10'      if (__st->__kind == 2) return __st->__rp;'#10,
    '      if (__st->__f) return ftell(__st->__f);'#10'      return -1;'#10'    }'#10'    istream& seekg(streamoff o, int dir = 0)'#10'    {'#10'      __st->__state &= ~eofbit;'#10'      if (__st->__kind == 2) {'#10,
    '        long p = dir == 0 ? o : dir == 1 ? (long)__st->__rp + o : (long)__st->__sb.size() + o;'#10'        if (p < 0 || p > (long)__st->__sb.size()) setstate(failbit); else __st->__rp = p;'#10'      }'#10,
    '      else if (__st->__f) { if (fseek(__st->__f, o, dir) != 0) setstate(failbit); }'#10'      return *this;'#10'    }'#10'    // lecture d''un mot (sans blancs) dans b ; rend la longueur'#10,
    '    int __word(char* b, int max)'#10'    {'#10'      int n = 0;'#10'      if (!__skip()) return 0;'#10'      for (;;) {'#10'        int c = __getc();'#10'        if (c == -1) { setstate(eofbit); break; }'#10,
    '        if (c == '' '' || (c >= 9 && c <= 13)) { __ungetc(c); break; }'#10'        if (n < max - 1) b[n++] = (char)c;'#10'      }'#10'      b[n] = 0;'#10'      return n;'#10'    }'#10,
    '    // lecture d''un nombre entier ou flottant'#10'    int __num(char* b, int isf)'#10'    {'#10'      int n = 0;'#10'      if (!__skip()) return 0;'#10'      int c = __getc();'#10,
    '      if (c == ''+'' || c == ''-'') { b[n++] = (char)c; c = __getc(); }'#10'      int base = 10;'#10'      int bf = __st->__fl & basefield;'#10'      if (!isf) {'#10,
    '        if (bf == hex) base = 16; else if (bf == oct) base = 8; else if (bf == 0) base = 0;'#10'        if ((base == 16 || base == 0) && c == ''0'') {'#10'          b[n++] = (char)c; c = __getc();'#10,
    '          if (c == ''x'' || c == ''X'') { b[n++] = (char)c; c = __getc(); base = 16; }'#10'          else if (base == 0) base = 8;'#10'        }'#10'        if (base == 0) base = 10;'#10,
    '        while (c != -1 && __cppc_digval(c) < base && n < 70) { b[n++] = (char)c; c = __getc(); }'#10'      } else {'#10'        int dot = 0, ex = 0;'#10'        while (c != -1 && n < 300) {'#10,
    '          if (c >= ''0'' && c <= ''9'') { }'#10'          else if (c == ''.'' && !dot && !ex) dot = 1;'#10'          else if ((c == ''e'' || c == ''E'') && !ex && n > 0) {'#10'            ex = 1;'#10,
    '            b[n++] = (char)c; c = __getc();'#10'            if (c == ''+'' || c == ''-'') { b[n++] = (char)c; c = __getc(); }'#10'            continue;'#10'          }'#10'          else break;'#10,
    '          b[n++] = (char)c;'#10'          c = __getc();'#10'        }'#10'      }'#10'      if (c == -1) setstate(eofbit); else __ungetc(c);'#10'      b[n] = 0;'#10,
    '      if (n == 0 || (n == 1 && (b[0] == ''+'' || b[0] == ''-''))) { setstate(failbit); return 0; }'#10'      return base;'#10'    }'#10'    bool __sint(long long& v, long long lo, long long hi)'#10'    {'#10,
    '      char b[80];'#10'      int base = __num(b, 0);'#10'      if (!base) { v = 0; return false; }'#10'      int ng, ov;'#10'      unsigned long long u = __cppc_strtou(b, 0, base, &ng, &ov);'#10,
    '      long long r = ng ? -(long long)u : (long long)u;'#10'      if (ov || r < lo || r > hi) { setstate(failbit); v = r < lo || ng ? lo : hi; return false; }'#10'      v = r;'#10'      return true;'#10'    }'#10,
    '    bool __uint(unsigned long long& v, unsigned long long hi)'#10'    {'#10'      char b[80];'#10'      int base = __num(b, 0);'#10'      if (!base) { v = 0; return false; }'#10'      int ng, ov;'#10,
    '      unsigned long long u = __cppc_strtou(b, 0, base, &ng, &ov);'#10'      if (ng) u = -u;'#10'      if (ov || (!ng && u > hi)) { setstate(failbit); v = hi; return false; }'#10'      v = u;'#10'      return true;'#10,
    '    }'#10'    istream& operator>>(int& x) { long long v; __sint(v, -2147483647LL - 1, 2147483647LL); x = (int)v; return *this; }'#10,
    '    istream& operator>>(long& x) { long long v; __sint(v, -2147483647LL - 1, 2147483647LL); x = (long)v; return *this; }'#10,
    '    istream& operator>>(short& x) { long long v; __sint(v, -32768, 32767); x = (short)v; return *this; }'#10,
    '    istream& operator>>(long long& x) { long long v; __sint(v, -9223372036854775807LL - 1, 9223372036854775807LL); x = v; return *this; }'#10,
    '    istream& operator>>(unsigned& x) { unsigned long long v; __uint(v, 0xFFFFFFFFULL); x = (unsigned)v; return *this; }'#10,
    '    istream& operator>>(unsigned long& x) { unsigned long long v; __uint(v, 0xFFFFFFFFULL); x = (unsigned long)v; return *this; }'#10,
    '    istream& operator>>(unsigned short& x) { unsigned long long v; __uint(v, 65535); x = (unsigned short)v; return *this; }'#10,
    '    istream& operator>>(unsigned long long& x) { unsigned long long v; __uint(v, 0xFFFFFFFFFFFFFFFFULL); x = v; return *this; }'#10'    istream& operator>>(double& x)'#10'    {'#10'      char b[310];'#10,
    '      if (__num(b, 1)) x = __cppc_strtod(b, 0); else x = 0;'#10'      return *this;'#10'    }'#10'    istream& operator>>(float& x) { double d; *this >> d; x = (float)d; return *this; }'#10,
    '    istream& operator>>(long double& x) { double d; *this >> d; x = d; return *this; }'#10'    istream& operator>>(bool& x)'#10'    {'#10'      if (__st->__fl & boolalpha) {'#10'        char b[16];'#10,
    '        __word(b, 16);'#10'        if (b[0] == ''t'' && b[1] == ''r'' && b[2] == ''u'' && b[3] == ''e'' && !b[4]) x = true;'#10,
    '        else if (b[0] == ''f'' && b[1] == ''a'' && b[2] == ''l'' && b[3] == ''s'' && b[4] == ''e'' && !b[5]) x = false;'#10'        else setstate(failbit);'#10'        return *this;'#10'      }'#10'      long long v;'#10,
    '      if (__sint(v, -2147483647LL - 1, 2147483647LL)) {'#10'        if (v == 0 || v == 1) x = v != 0; else { x = true; setstate(failbit); }'#10'      }'#10'      return *this;'#10'    }'#10,
    '    istream& operator>>(istream& (*m)(istream&)) { return m(*this); }'#10'    istream& operator>>(ios_base& (*m)(ios_base&)) { m(*this); return *this; }'#10'  };'#10#10,
    '  inline istream& operator>>(istream& i, char& c)'#10'  {'#10'    if (!i.__skip()) return i;'#10'    int x = i.__getc();'#10'    if (x == -1) i.setstate(ios_base::eofbit | ios_base::failbit); else c = (char)x;'#10,
    '    return i;'#10'  }'#10'  inline istream& operator>>(istream& i, signed char& c) { char x; i >> x; if (i) c = x; return i; }'#10,
    '  inline istream& operator>>(istream& i, unsigned char& c) { char x; i >> x; if (i) c = x; return i; }'#10'  inline istream& operator>>(istream& i, char* s)'#10'  {'#10'    int w = i.width();'#10'    i.width(0);'#10,
    '    if (!i.__skip()) { s[0] = 0; return i; }'#10'    int n = 0;'#10'    for (;;) {'#10'      if (w > 0 && n >= w - 1) break;'#10'      int c = i.__getc();'#10'      if (c == -1) { i.setstate(ios_base::eofbit); break; }'#10,
    '      if (c == '' '' || (c >= 9 && c <= 13)) { i.__ungetc(c); break; }'#10'      s[n++] = (char)c;'#10'    }'#10'    s[n] = 0;'#10'    return i;'#10'  }'#10'  inline istream& operator>>(istream& i, string& s)'#10'  {'#10,
    '    s.clear();'#10'    if (!i.__skip()) return i;'#10'    for (;;) {'#10'      int c = i.__getc();'#10'      if (c == -1) { i.setstate(ios_base::eofbit); break; }'#10,
    '      if (c == '' '' || (c >= 9 && c <= 13)) { i.__ungetc(c); break; }'#10'      s.push_back((char)c);'#10'    }'#10'    return i;'#10'  }'#10'  inline istream& getline(istream& i, string& s, char d)'#10'  {'#10'    s.clear();'#10,
    '    if (i.fail()) return i;'#10'    int n = 0;'#10'    for (;;) {'#10'      int c = i.__getc();'#10'      if (c == -1) { i.setstate(ios_base::eofbit); if (n == 0) i.setstate(ios_base::failbit); break; }'#10'      n++;'#10,
    '      if (c == d) break;'#10'      s.push_back((char)c);'#10'    }'#10'    return i;'#10'  }'#10'  inline istream& getline(istream& i, string& s) { return getline(i, s, ''\n''); }'#10'  inline istream& ws(istream& i)'#10'  {'#10,
    '    int c;'#10'    do c = i.__getc(); while (c == '' '' || (c >= 9 && c <= 13));'#10'    if (c == -1) i.setstate(ios_base::eofbit); else i.__ungetc(c);'#10'    return i;'#10'  }'#10#10,
    '  // deux sous-objets ios_base : l''etat est celui de la partie istream'#10'  class iostream : public istream, public ostream {'#10'  public:'#10,
    '    iostream() { static_cast<ostream*>(this)->__share(static_cast<istream*>(this)); }'#10'    bool good() const { return istream::good(); }'#10'  };'#10#10,
    '  inline istream& __cppc_cin() { static istream s(__cppc_stdf(0)); return s; }'#10'  inline ostream& __cppc_cout() { static ostream s(__cppc_stdf(1)); return s; }'#10,
    '  inline ostream& __cppc_cerr() { static ostream s(__cppc_stdf(2)); return s; }'#10'  inline ostream& __cppc_clog() { static ostream s(__cppc_stdf(2)); return s; }'#10'  istream& cin = __cppc_cin();'#10,
    '  ostream& cout = __cppc_cout();'#10'  ostream& cerr = __cppc_cerr();'#10'  ostream& clog = __cppc_clog();'#10'  inline bool __cppc_tieinit() { cin.tie(&cout); cerr.tie(&cout); return true; }'#10,
    '  bool __cppc_tied = __cppc_tieinit();'#10'  // iterateurs de flux (<iterator>)'#10'  template <class T> class ostream_iterator {'#10'  public:'#10'    typedef output_iterator_tag iterator_category;'#10,
    '    typedef void value_type;'#10'    typedef long difference_type;'#10'    typedef void pointer;'#10'    typedef void reference;'#10'    ostream* __o;'#10'    const char* __d;'#10,
    '    ostream_iterator(ostream& o, const char* d = 0) : __o(&o), __d(d) {}'#10'    ostream_iterator& operator=(const T& v) { *__o << v; if (__d) *__o << __d; return *this; }'#10,
    '    ostream_iterator& operator*() { return *this; }'#10'    ostream_iterator& operator++() { return *this; }'#10'    ostream_iterator& operator++(int) { return *this; }'#10'  };'#10,
    '  template <class T> class istream_iterator {'#10'  public:'#10'    typedef input_iterator_tag iterator_category;'#10'    typedef T value_type;'#10'    typedef long difference_type;'#10'    typedef const T* pointer;'#10,
    '    typedef const T& reference;'#10'    istream* __i;'#10'    T __v;'#10'    istream_iterator() : __i(0), __v() {}'#10'    istream_iterator(istream& i) : __i(&i), __v() { __rd(); }'#10,
    '    void __rd() { if (__i && !(*__i >> __v)) __i = 0; }'#10'    const T& operator*() const { return __v; }'#10'    const T* operator->() const { return &__v; }'#10,
    '    istream_iterator& operator++() { __rd(); return *this; }'#10'    istream_iterator operator++(int) { istream_iterator t = *this; __rd(); return t; }'#10,
    '    bool operator==(const istream_iterator& o) const { return __i == o.__i; }'#10'    bool operator!=(const istream_iterator& o) const { return __i != o.__i; }'#10'  };'#10'}'#10'#endif'#10'%%HEADER iomanip'#10,
    '// <iomanip> : manipulateurs a argument (setw, setprecision, setfill...)'#10'#ifndef __CPPC_IOMANIP'#10'#define __CPPC_IOMANIP'#10'#include <iostream>'#10'namespace std {'#10'  struct __cppc_manip { int k; int v; };'#10,
    '  inline __cppc_manip setw(int n) { __cppc_manip m; m.k = 0; m.v = n; return m; }'#10'  inline __cppc_manip setprecision(int n) { __cppc_manip m; m.k = 1; m.v = n; return m; }'#10,
    '  inline __cppc_manip setfill(char c) { __cppc_manip m; m.k = 2; m.v = c; return m; }'#10'  inline __cppc_manip setbase(int b) { __cppc_manip m; m.k = 3; m.v = b; return m; }'#10,
    '  inline __cppc_manip setiosflags(int f) { __cppc_manip m; m.k = 4; m.v = f; return m; }'#10'  inline __cppc_manip resetiosflags(int f) { __cppc_manip m; m.k = 5; m.v = f; return m; }'#10,
    '  inline void __cppc_apply(ios_base& s, const __cppc_manip& m)'#10'  {'#10'    switch (m.k) {'#10'      case 0: s.width(m.v); break;'#10'      case 1: s.precision(m.v); break;'#10'      case 2: s.fill((char)m.v); break;'#10,
    '      case 3: s.setf(m.v == 16 ? ios_base::hex : m.v == 8 ? ios_base::oct : m.v == 10 ? ios_base::dec : 0, ios_base::basefield); break;'#10'      case 4: s.setf(m.v); break;'#10,
    '      case 5: s.unsetf(m.v); break;'#10'    }'#10'  }'#10'  inline ostream& operator<<(ostream& o, const __cppc_manip& m) { __cppc_apply(o, m); return o; }'#10,
    '  inline istream& operator>>(istream& i, const __cppc_manip& m) { __cppc_apply(i, m); return i; }'#10'  struct __cppc_quoted { const char* s; string* str; char d; char e; };'#10,
    '  inline __cppc_quoted quoted(const char* s, char d = ''"'', char e = ''\\'') { __cppc_quoted q; q.s = s; q.str = 0; q.d = d; q.e = e; return q; }'#10,
    '  inline __cppc_quoted quoted(const string& s, char d = ''"'', char e = ''\\'') { __cppc_quoted q; q.s = s.c_str(); q.str = 0; q.d = d; q.e = e; return q; }'#10,
    '  inline __cppc_quoted quoted(string& s, char d = ''"'', char e = ''\\'') { __cppc_quoted q; q.s = s.c_str(); q.str = &s; q.d = d; q.e = e; return q; }'#10,
    '  inline ostream& operator<<(ostream& o, const __cppc_quoted& q)'#10'  {'#10'    string t(1, q.d);'#10'    for (const char* p = q.s; *p; p++) { if (*p == q.d || *p == q.e) t.push_back(q.e); t.push_back(*p); }'#10,
    '    t.push_back(q.d);'#10'    return o << t;'#10'  }'#10'  inline istream& operator>>(istream& i, const __cppc_quoted& q)'#10'  {'#10'    if (!q.str) return i;'#10'    if (!i.__skip()) return i;'#10'    int c = i.__getc();'#10,
    '    if (c != q.d) { i.__ungetc(c); return i >> *q.str; }'#10'    q.str->clear();'#10'    for (;;) {'#10'      c = i.__getc();'#10'      if (c == -1) { i.setstate(ios_base::eofbit | ios_base::failbit); break; }'#10,
    '      if (c == q.e) { c = i.__getc(); if (c == -1) break; q.str->push_back((char)c); continue; }'#10'      if (c == q.d) break;'#10'      q.str->push_back((char)c);'#10'    }'#10'    return i;'#10'  }'#10'}'#10'#endif'#10,
    '%%HEADER sstream strstream'#10'// <sstream> : flux sur des chaines (ostringstream, istringstream, stringstream)'#10'#ifndef __CPPC_SSTREAM'#10'#define __CPPC_SSTREAM'#10'#include <iostream>'#10'namespace std {'#10,
    '  class ostringstream : public ostream {'#10'  public:'#10'    ostringstream() { __kind = 2; }'#10,
    '    explicit ostringstream(const string& s, int m = ios_base::out) { __kind = 2; __sb = s; if (m & ios_base::ate) { } else if (!(m & ios_base::app)) { } }'#10,
    '    string str() const { return __st->__sb; }'#10'    void str(const string& s) { __st->__sb = s; __st->__rp = 0; }'#10'  };'#10'  class istringstream : public istream {'#10'  public:'#10,
    '    istringstream() { __kind = 2; }'#10'    explicit istringstream(const string& s, int m = ios_base::in) { __kind = 2; __sb = s; }'#10'    string str() const { return __st->__sb; }'#10,
    '    void str(const string& s) { __st->__sb = s; __st->__rp = 0; __st->__state = 0; }'#10'  };'#10'  class stringstream : public iostream {'#10'  public:'#10'    stringstream() { __st->__kind = 2; }'#10,
    '    explicit stringstream(const string& s, int m = ios_base::in | ios_base::out) { __st->__kind = 2; __st->__sb = s; }'#10'    string str() const { return __st->__sb; }'#10,
    '    void str(const string& s) { __st->__sb = s; __st->__rp = 0; __st->__state = 0; }'#10'  };'#10'  typedef stringstream strstream;'#10'}'#10'#endif'#10'%%HEADER fstream fstream.h'#10,
    '// <fstream> : flux sur des fichiers (ifstream, ofstream, fstream)'#10'#ifndef __CPPC_FSTREAM'#10'#define __CPPC_FSTREAM'#10'#include <iostream>'#10'namespace std {'#10,
    '  inline FILE* __cppc_fopen(const char* name, int m)'#10'  {'#10'    char md[4];'#10'    int k = 0;'#10'    bool in = (m & ios_base::in) != 0, out = (m & ios_base::out) != 0;'#10,
    '    if (m & ios_base::app) { md[k++] = ''a''; if (in) md[k++] = ''+''; }'#10'    else if (in && out) { if (m & ios_base::trunc) { md[k++] = ''w''; md[k++] = ''+''; } else { md[k++] = ''r''; md[k++] = ''+''; } }'#10,
    '    else if (out) md[k++] = ''w'';'#10'    else md[k++] = ''r'';'#10'    if (m & ios_base::binary) md[k++] = ''b'';'#10'    md[k] = 0;'#10'    FILE* f = fopen(name, md);'#10'    if (f && (m & ios_base::ate)) fseek(f, 0, 2);'#10,
    '    return f;'#10'  }'#10'  inline void __cppc_fsopen(ios_base* s, FILE*& f, int& kind, const char* name, int m, int& state)'#10'  {'#10'    if (f && kind == 3) fclose(f);'#10'    f = __cppc_fopen(name, m);'#10,
    '    kind = 3;'#10'    state = f ? 0 : ios_base::failbit;'#10'  }'#10'  class ifstream : public istream {'#10'  public:'#10'    ifstream() { __kind = 3; }'#10,
    '    explicit ifstream(const char* n, int m = ios_base::in) { __kind = 3; open(n, m); }'#10'    explicit ifstream(const string& n, int m = ios_base::in) { __kind = 3; open(n.c_str(), m); }'#10,
    '    void open(const char* n, int m = ios_base::in) { __cppc_fsopen(this, __f, __kind, n, m | ios_base::in, __state); }'#10'    void open(const string& n, int m = ios_base::in) { open(n.c_str(), m); }'#10,
    '    bool is_open() const { return __f != 0; }'#10'    void close() { if (__f) { if (fclose(__f) != 0) setstate(failbit); __f = 0; } else setstate(failbit); }'#10'  };'#10'  class ofstream : public ostream {'#10,
    '  public:'#10'    ofstream() { __kind = 3; }'#10'    explicit ofstream(const char* n, int m = ios_base::out) { __kind = 3; open(n, m); }'#10,
    '    explicit ofstream(const string& n, int m = ios_base::out) { __kind = 3; open(n.c_str(), m); }'#10,
    '    void open(const char* n, int m = ios_base::out) { __cppc_fsopen(this, __f, __kind, n, m | ios_base::out, __state); }'#10'    void open(const string& n, int m = ios_base::out) { open(n.c_str(), m); }'#10,
    '    bool is_open() const { return __f != 0; }'#10'    void close() { if (__f) { if (fclose(__f) != 0) setstate(failbit); __f = 0; } else setstate(failbit); }'#10'  };'#10'  class fstream : public iostream {'#10,
    '  public:'#10'    fstream() { __st->__kind = 3; }'#10'    explicit fstream(const char* n, int m = ios_base::in | ios_base::out) { __st->__kind = 3; open(n, m); }'#10,
    '    explicit fstream(const string& n, int m = ios_base::in | ios_base::out) { __st->__kind = 3; open(n.c_str(), m); }'#10,
    '    void open(const char* n, int m = ios_base::in | ios_base::out) { __cppc_fsopen(this, __st->__f, __st->__kind, n, m, __st->__state); }'#10,
    '    void open(const string& n, int m = ios_base::in | ios_base::out) { open(n.c_str(), m); }'#10'    bool is_open() const { return __st->__f != 0; }'#10,
    '    void close() { if (__st->__f) { if (fclose(__st->__f) != 0) setstate(failbit); __st->__f = 0; } else setstate(failbit); }'#10'  };'#10'}'#10'#endif'#10'%%HEADER list forward_list'#10,
    '// <list> : liste doublement chainee avec noeud sentinelle.'#10'// <forward_list> est fourni par la meme classe (forward_list = list).'#10'#ifndef __CPPC_LIST'#10'#define __CPPC_LIST'#10'#include <new>'#10,
    '#include <iterator>'#10'namespace std {'#10'  struct __cppc_lnode { __cppc_lnode* __pv; __cppc_lnode* __nx; };'#10'  template <class T> struct __cppc_lnodet : __cppc_lnode { T __v; };'#10,
    '  template <class T, class R, class P> class __cppc_list_it {'#10'  public:'#10'    typedef bidirectional_iterator_tag iterator_category;'#10'    typedef T value_type;'#10'    typedef long difference_type;'#10,
    '    typedef P pointer;'#10'    typedef R reference;'#10'    __cppc_lnode* __n;'#10'    __cppc_list_it() : __n(0) {}'#10'    explicit __cppc_list_it(__cppc_lnode* n) : __n(n) {}'#10,
    '    __cppc_list_it(const __cppc_list_it<T, T&, T*>& o) : __n(o.__n) {}'#10'    R operator*() const { return static_cast<__cppc_lnodet<T>*>(__n)->__v; }'#10,
    '    P operator->() const { return &static_cast<__cppc_lnodet<T>*>(__n)->__v; }'#10'    __cppc_list_it& operator++() { __n = __n->__nx; return *this; }'#10,
    '    __cppc_list_it operator++(int) { __cppc_list_it t = *this; __n = __n->__nx; return t; }'#10'    __cppc_list_it& operator--() { __n = __n->__pv; return *this; }'#10,
    '    __cppc_list_it operator--(int) { __cppc_list_it t = *this; __n = __n->__pv; return t; }'#10'    bool operator==(const __cppc_list_it& o) const { return __n == o.__n; }'#10,
    '    bool operator!=(const __cppc_list_it& o) const { return __n != o.__n; }'#10'  };'#10#10'  template <class T, class A = allocator<T> > class list {'#10'  public:'#10'    typedef T value_type;'#10,
    '    typedef size_t size_type;'#10'    typedef long difference_type;'#10'    typedef T& reference;'#10'    typedef const T& const_reference;'#10'    typedef T* pointer;'#10'    typedef const T* const_pointer;'#10,
    '    typedef __cppc_list_it<T, T&, T*> iterator;'#10'    typedef __cppc_list_it<T, const T&, const T*> const_iterator;'#10'    typedef std::reverse_iterator<iterator> reverse_iterator;'#10,
    '    typedef std::reverse_iterator<const_iterator> const_reverse_iterator;'#10'  private:'#10'    __cppc_lnode __h;'#10'    size_t __sz;'#10'    typedef __cppc_lnodet<T> __node;'#10,
    '    void __init() { __h.__pv = &__h; __h.__nx = &__h; __sz = 0; }'#10,
    '    static void __link(__cppc_lnode* pos, __cppc_lnode* n) { n->__nx = pos; n->__pv = pos->__pv; pos->__pv->__nx = n; pos->__pv = n; }'#10,
    '    static void __unlink(__cppc_lnode* n) { n->__pv->__nx = n->__nx; n->__nx->__pv = n->__pv; }'#10,
    '    __cppc_lnode* __mk(const T& v) { __node* n = (__node*)operator new(sizeof(__node)); new (&n->__v) T(v); return n; }'#10,
    '    __cppc_lnode* __mkm(T&& v) { __node* n = (__node*)operator new(sizeof(__node)); new (&n->__v) T(std::move(v)); return n; }'#10,
    '    void __free(__cppc_lnode* n) { static_cast<__node*>(n)->__v.~T(); operator delete(n); }'#10'    template <class It> void __rinit(It a, It b, false_type) { for (; a != b; ++a) push_back(*a); }'#10,
    '    template <class It> void __rinit(It a, It b, true_type) { for (size_t i = 0; i < (size_t)a; i++) push_back((T)b); }'#10'  public:'#10'    list() { __init(); }'#10,
    '    explicit list(size_t n) { __init(); while (n--) push_back(T()); }'#10'    list(size_t n, const T& v) { __init(); while (n--) push_back(v); }'#10,
    '    template <class It> list(It a, It b) { __init(); __rinit(a, b, typename is_integral<It>::type()); }'#10,
    '    list(const list& o) { __init(); for (const_iterator i = o.begin(); i != o.end(); ++i) push_back(*i); }'#10'    list(list&& o) { __init(); splice(end(), o); }'#10,
    '    list(initializer_list<T> l) { __init(); for (const T* p = l.begin(); p != l.end(); ++p) push_back(*p); }'#10'    ~list() { clear(); }'#10,
    '    list& operator=(const list& o) { if (this != &o) { clear(); for (const_iterator i = o.begin(); i != o.end(); ++i) push_back(*i); } return *this; }'#10,
    '    list& operator=(list&& o) { if (this != &o) { clear(); splice(end(), o); } return *this; }'#10,
    '    list& operator=(initializer_list<T> l) { clear(); for (const T* p = l.begin(); p != l.end(); ++p) push_back(*p); return *this; }'#10,
    '    void assign(size_t n, const T& v) { clear(); while (n--) push_back(v); }'#10'    template <class It> void assign(It a, It b) { clear(); __rinit(a, b, typename is_integral<It>::type()); }'#10#10,
    '    iterator begin() { return iterator(__h.__nx); }'#10'    const_iterator begin() const { return const_iterator(__h.__nx); }'#10'    const_iterator cbegin() const { return const_iterator(__h.__nx); }'#10,
    '    iterator end() { return iterator(&__h); }'#10'    const_iterator end() const { return const_iterator((__cppc_lnode*)&__h); }'#10,
    '    const_iterator cend() const { return const_iterator((__cppc_lnode*)&__h); }'#10'    reverse_iterator rbegin() { return reverse_iterator(end()); }'#10,
    '    const_reverse_iterator rbegin() const { return const_reverse_iterator(end()); }'#10'    reverse_iterator rend() { return reverse_iterator(begin()); }'#10,
    '    const_reverse_iterator rend() const { return const_reverse_iterator(begin()); }'#10#10'    bool empty() const { return __sz == 0; }'#10'    size_t size() const { return __sz; }'#10,
    '    size_t max_size() const { return 0x0FFFFFFF; }'#10'    T& front() { return *begin(); }'#10'    const T& front() const { return *begin(); }'#10'    T& back() { return static_cast<__node*>(__h.__pv)->__v; }'#10,
    '    const T& back() const { return static_cast<__node*>(__h.__pv)->__v; }'#10#10'    void push_back(const T& v) { __link(&__h, __mk(v)); __sz++; }'#10,
    '    void push_back(T&& v) { __link(&__h, __mkm(std::move(v))); __sz++; }'#10'    void push_front(const T& v) { __link(__h.__nx, __mk(v)); __sz++; }'#10,
    '    void push_front(T&& v) { __link(__h.__nx, __mkm(std::move(v))); __sz++; }'#10'    void emplace_back() { push_back(T()); }'#10,
    '    template <class A1> void emplace_back(A1&& a1) { push_back(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace_back(A1&& a1, A2&& a2) { push_back(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '    template <class A1, class A2, class A3> void emplace_back(A1&& a1, A2&& a2, A3&& a3) { push_back(T(std::forward<A1>(a1), std::forward<A2>(a2), std::forward<A3>(a3))); }'#10,
    '    template <class A1> void emplace_front(A1&& a1) { push_front(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace_front(A1&& a1, A2&& a2) { push_front(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '    void pop_back() { __cppc_lnode* n = __h.__pv; __unlink(n); __free(n); __sz--; }'#10'    void pop_front() { __cppc_lnode* n = __h.__nx; __unlink(n); __free(n); __sz--; }'#10,
    '    iterator insert(const_iterator pos, const T& v) { __cppc_lnode* n = __mk(v); __link(pos.__n, n); __sz++; return iterator(n); }'#10,
    '    iterator insert(const_iterator pos, T&& v) { __cppc_lnode* n = __mkm(std::move(v)); __link(pos.__n, n); __sz++; return iterator(n); }'#10,
    '    iterator insert(const_iterator pos, size_t cnt, const T& v)'#10'    {'#10'      iterator r(pos.__n);'#10'      bool first = true;'#10,
    '      while (cnt--) { iterator k = insert(pos, v); if (first) { r = k; first = false; } }'#10'      return r;'#10'    }'#10'    template <class It> iterator insert(const_iterator pos, It a, It b)'#10'    {'#10,
    '      list t(a, b);'#10'      iterator r(pos.__n);'#10'      if (!t.empty()) r = t.begin();'#10'      splice(pos, t);'#10'      return r;'#10'    }'#10,
    '    iterator insert(const_iterator pos, initializer_list<T> l) { return insert(pos, l.begin(), l.end()); }'#10,
    '    template <class A1> iterator emplace(const_iterator pos, A1&& a1) { return insert(pos, T(std::forward<A1>(a1))); }'#10,
    '    iterator erase(const_iterator pos) { __cppc_lnode* n = pos.__n; __cppc_lnode* nx = n->__nx; __unlink(n); __free(n); __sz--; return iterator(nx); }'#10,
    '    iterator erase(const_iterator a, const_iterator b) { while (a != b) a = erase(a); return iterator(b.__n); }'#10'    void clear() { while (__sz) pop_front(); }'#10,
    '    void resize(size_t n) { while (__sz > n) pop_back(); while (__sz < n) push_back(T()); }'#10'    void resize(size_t n, const T& v) { while (__sz > n) pop_back(); while (__sz < n) push_back(v); }'#10,
    '    void swap(list& o)'#10'    {'#10'      list t;'#10'      t.splice(t.end(), *this);'#10'      splice(end(), o);'#10'      o.splice(o.end(), t);'#10'    }'#10#10'    void splice(const_iterator pos, list& o)'#10'    {'#10,
    '      if (o.empty() || &o == this) return;'#10'      __cppc_lnode* f = o.__h.__nx;'#10'      __cppc_lnode* l = o.__h.__pv;'#10'      o.__h.__nx = &o.__h; o.__h.__pv = &o.__h;'#10'      __cppc_lnode* p = pos.__n;'#10,
    '      f->__pv = p->__pv; p->__pv->__nx = f;'#10'      l->__nx = p; p->__pv = l;'#10'      __sz += o.__sz; o.__sz = 0;'#10'    }'#10'    void splice(const_iterator pos, list&& o) { splice(pos, o); }'#10,
    '    void splice(const_iterator pos, list& o, const_iterator i)'#10'    {'#10'      __cppc_lnode* n = i.__n;'#10'      if (n == pos.__n || n->__nx == pos.__n) return;'#10'      __unlink(n); o.__sz--;'#10,
    '      __link(pos.__n, n); __sz++;'#10'    }'#10'    void splice(const_iterator pos, list& o, const_iterator a, const_iterator b)'#10'    {'#10,
    '      while (a != b) { const_iterator nx = a; ++nx; splice(pos, o, a); a = nx; }'#10'    }'#10'    void remove(const T& v)'#10'    {'#10'      iterator i = begin();'#10,
    '      while (i != end()) { if (*i == v) i = erase(i); else ++i; }'#10'    }'#10'    template <class Pr> void remove_if(Pr p)'#10'    {'#10'      iterator i = begin();'#10,
    '      while (i != end()) { if (p(*i)) i = erase(i); else ++i; }'#10'    }'#10'    void unique()'#10'    {'#10'      if (__sz < 2) return;'#10'      iterator i = begin(), j = i;'#10'      ++j;'#10,
    '      while (j != end()) { if (*i == *j) j = erase(j); else { i = j; ++j; } }'#10'    }'#10'    template <class Pr> void unique(Pr p)'#10'    {'#10'      if (__sz < 2) return;'#10'      iterator i = begin(), j = i;'#10,
    '      ++j;'#10'      while (j != end()) { if (p(*i, *j)) j = erase(j); else { i = j; ++j; } }'#10'    }'#10'    void reverse()'#10'    {'#10'      __cppc_lnode* n = &__h;'#10,
    '      do { __cppc_lnode* t = n->__nx; n->__nx = n->__pv; n->__pv = t; n = t; } while (n != &__h);'#10'    }'#10'    template <class C> void merge(list& o, C cmp)'#10'    {'#10'      if (&o == this) return;'#10,
    '      iterator a = begin();'#10'      while (!o.empty()) {'#10'        iterator b = o.begin();'#10'        while (a != end() && !cmp(*b, *a)) ++a;'#10'        splice(a, o, b);'#10'      }'#10'    }'#10,
    '    void merge(list& o) { merge(o, less<T>()); }'#10'    void merge(list&& o) { merge(o, less<T>()); }'#10'    // tri par fusion stable'#10'    template <class C> void sort(C cmp)'#10'    {'#10,
    '      if (__sz < 2) return;'#10'      list a, b;'#10'      size_t h = __sz / 2;'#10'      iterator m = begin();'#10'      for (size_t i = 0; i < h; i++) ++m;'#10'      a.splice(a.end(), *this, begin(), m);'#10,
    '      b.splice(b.end(), *this);'#10'      a.sort(cmp);'#10'      b.sort(cmp);'#10'      a.merge(b, cmp);'#10'      splice(end(), a);'#10'    }'#10'    void sort() { sort(less<T>()); }'#10'    // forward_list'#10,
    '    iterator before_begin() { return end(); }'#10'    iterator insert_after(const_iterator pos, const T& v) { const_iterator n = pos; ++n; return insert(n, v); }'#10,
    '    iterator erase_after(const_iterator pos) { const_iterator n = pos; ++n; return erase(n); }'#10,
    '    template <class A1> iterator emplace_after(const_iterator pos, A1&& a1) { const_iterator n = pos; ++n; return insert(n, T(std::forward<A1>(a1))); }'#10'  };'#10,
    '  template <class T, class A> inline bool operator==(const list<T, A>& a, const list<T, A>& b)'#10'  {'#10'    if (a.size() != b.size()) return false;'#10,
    '    typename list<T, A>::const_iterator i = a.begin(), j = b.begin();'#10'    for (; i != a.end(); ++i, ++j) if (!(*i == *j)) return false;'#10'    return true;'#10'  }'#10,
    '  template <class T, class A> inline bool operator!=(const list<T, A>& a, const list<T, A>& b) { return !(a == b); }'#10,
    '  template <class T, class A> inline bool operator<(const list<T, A>& a, const list<T, A>& b)'#10'  {'#10'    typename list<T, A>::const_iterator i = a.begin(), j = b.begin();'#10,
    '    for (; i != a.end() && j != b.end(); ++i, ++j) { if (*i < *j) return true; if (*j < *i) return false; }'#10'    return i == a.end() && j != b.end();'#10'  }'#10,
    '  template <class T, class A> inline void swap(list<T, A>& a, list<T, A>& b) { a.swap(b); }'#10'  template <class T, class A = allocator<T> > class forward_list : public list<T, A> {'#10'  public:'#10,
    '    forward_list() {}'#10'    forward_list(initializer_list<T> l) : list<T, A>(l) {}'#10'    template <class It> forward_list(It a, It b) : list<T, A>(a, b) {}'#10'  };'#10'}'#10'#endif'#10'%%HEADER deque'#10,
    '// <deque> : file a double extremite dans un tampon circulaire.'#10'// Iterateur a acces direct (deque, indice). Note : un agrandissement'#10'// deplace les elements (references invalidees).'#10,
    '#ifndef __CPPC_DEQUE'#10'#define __CPPC_DEQUE'#10'#include <new>'#10'#include <iterator>'#10'#include <stdexcept>'#10'namespace std {'#10'  template <class D, class T, class R, class P> class __cppc_deque_it {'#10'  public:'#10,
    '    typedef random_access_iterator_tag iterator_category;'#10'    typedef T value_type;'#10'    typedef long difference_type;'#10'    typedef P pointer;'#10'    typedef R reference;'#10'    D* __d;'#10'    long __i;'#10,
    '    __cppc_deque_it() : __d(0), __i(0) {}'#10'    __cppc_deque_it(D* d, long i) : __d(d), __i(i) {}'#10,
    '    template <class R2, class P2> __cppc_deque_it(const __cppc_deque_it<D, T, R2, P2>& o) : __d(o.__d), __i(o.__i) {}'#10'    R operator*() const { return (*__d)[__i]; }'#10,
    '    P operator->() const { return &(*__d)[__i]; }'#10'    R operator[](long n) const { return (*__d)[__i + n]; }'#10'    __cppc_deque_it& operator++() { __i++; return *this; }'#10,
    '    __cppc_deque_it operator++(int) { __cppc_deque_it t = *this; __i++; return t; }'#10'    __cppc_deque_it& operator--() { __i--; return *this; }'#10,
    '    __cppc_deque_it operator--(int) { __cppc_deque_it t = *this; __i--; return t; }'#10'    __cppc_deque_it& operator+=(long n) { __i += n; return *this; }'#10,
    '    __cppc_deque_it& operator-=(long n) { __i -= n; return *this; }'#10'    __cppc_deque_it operator+(long n) const { return __cppc_deque_it(__d, __i + n); }'#10,
    '    __cppc_deque_it operator-(long n) const { return __cppc_deque_it(__d, __i - n); }'#10'    long operator-(const __cppc_deque_it& o) const { return __i - o.__i; }'#10,
    '    bool operator==(const __cppc_deque_it& o) const { return __i == o.__i; }'#10'    bool operator!=(const __cppc_deque_it& o) const { return __i != o.__i; }'#10,
    '    bool operator<(const __cppc_deque_it& o) const { return __i < o.__i; }'#10'    bool operator>(const __cppc_deque_it& o) const { return __i > o.__i; }'#10,
    '    bool operator<=(const __cppc_deque_it& o) const { return __i <= o.__i; }'#10'    bool operator>=(const __cppc_deque_it& o) const { return __i >= o.__i; }'#10'  };'#10,
    '  template <class D, class T, class R, class P> inline __cppc_deque_it<D, T, R, P> operator+(long n, const __cppc_deque_it<D, T, R, P>& i) { return i + n; }'#10#10,
    '  template <class T, class A = allocator<T> > class deque {'#10'  public:'#10'    typedef T value_type;'#10'    typedef size_t size_type;'#10'    typedef long difference_type;'#10'    typedef T& reference;'#10,
    '    typedef const T& const_reference;'#10'    typedef T* pointer;'#10'    typedef const T* const_pointer;'#10'    typedef __cppc_deque_it<deque, T, T&, T*> iterator;'#10,
    '    typedef __cppc_deque_it<deque, T, const T&, const T*> const_iterator;'#10'    typedef std::reverse_iterator<iterator> reverse_iterator;'#10,
    '    typedef std::reverse_iterator<const_iterator> const_reverse_iterator;'#10'  private:'#10'    T* __b;'#10'    size_t __cap, __hd, __n;'#10,
    '    T* __at(size_t i) const { size_t k = __hd + i; if (k >= __cap) k -= __cap; return __b + k; }'#10'    void __grow(size_t want)'#10'    {'#10'      if (want <= __cap) return;'#10,
    '      size_t c = __cap ? __cap * 2 : 8;'#10'      if (c < want) c = want;'#10'      T* q = (T*)operator new(c * sizeof(T));'#10,
    '      for (size_t i = 0; i < __n; i++) { T* s = __at(i); new (q + i) T(std::move(*s)); s->~T(); }'#10'      if (__b) operator delete(__b);'#10'      __b = q; __cap = c; __hd = 0;'#10'    }'#10,
    '    template <class It> void __rinit(It a, It b, false_type) { for (; a != b; ++a) push_back(*a); }'#10,
    '    template <class It> void __rinit(It a, It b, true_type) { for (size_t i = 0; i < (size_t)a; i++) push_back((T)b); }'#10'  public:'#10'    deque() : __b(0), __cap(0), __hd(0), __n(0) {}'#10,
    '    explicit deque(size_t n) : __b(0), __cap(0), __hd(0), __n(0) { resize(n); }'#10'    deque(size_t n, const T& v) : __b(0), __cap(0), __hd(0), __n(0) { resize(n, v); }'#10,
    '    template <class It> deque(It a, It b) : __b(0), __cap(0), __hd(0), __n(0) { __rinit(a, b, typename is_integral<It>::type()); }'#10,
    '    deque(const deque& o) : __b(0), __cap(0), __hd(0), __n(0) { __grow(o.__n); for (size_t i = 0; i < o.__n; i++) push_back(o[i]); }'#10,
    '    deque(deque&& o) : __b(o.__b), __cap(o.__cap), __hd(o.__hd), __n(o.__n) { o.__b = 0; o.__cap = o.__hd = o.__n = 0; }'#10,
    '    deque(initializer_list<T> l) : __b(0), __cap(0), __hd(0), __n(0) { for (const T* p = l.begin(); p != l.end(); ++p) push_back(*p); }'#10'    ~deque() { clear(); if (__b) operator delete(__b); }'#10,
    '    deque& operator=(const deque& o) { if (this != &o) { clear(); for (size_t i = 0; i < o.__n; i++) push_back(o[i]); } return *this; }'#10,
    '    deque& operator=(deque&& o) { if (this != &o) { swap(o); o.clear(); } return *this; }'#10'    void assign(size_t n, const T& v) { clear(); resize(n, v); }'#10,
    '    template <class It> void assign(It a, It b) { clear(); __rinit(a, b, typename is_integral<It>::type()); }'#10#10'    T& operator[](size_t i) { return *__at(i); }'#10,
    '    const T& operator[](size_t i) const { return *__at(i); }'#10'    T& at(size_t i) { if (i >= __n) throw out_of_range("deque::at : indice hors limites"); return *__at(i); }'#10,
    '    const T& at(size_t i) const { if (i >= __n) throw out_of_range("deque::at : indice hors limites"); return *__at(i); }'#10'    T& front() { return *__at(0); }'#10,
    '    const T& front() const { return *__at(0); }'#10'    T& back() { return *__at(__n - 1); }'#10'    const T& back() const { return *__at(__n - 1); }'#10'    iterator begin() { return iterator(this, 0); }'#10,
    '    const_iterator begin() const { return const_iterator((deque*)this, 0); }'#10'    iterator end() { return iterator(this, __n); }'#10,
    '    const_iterator end() const { return const_iterator((deque*)this, __n); }'#10'    const_iterator cbegin() const { return begin(); }'#10'    const_iterator cend() const { return end(); }'#10,
    '    reverse_iterator rbegin() { return reverse_iterator(end()); }'#10'    const_reverse_iterator rbegin() const { return const_reverse_iterator(end()); }'#10,
    '    reverse_iterator rend() { return reverse_iterator(begin()); }'#10'    const_reverse_iterator rend() const { return const_reverse_iterator(begin()); }'#10'    bool empty() const { return __n == 0; }'#10,
    '    size_t size() const { return __n; }'#10'    size_t max_size() const { return 0x7FFFFFFF / sizeof(T); }'#10'    void shrink_to_fit() {}'#10#10,
    '    void push_back(const T& v) { T t(v); __grow(__n + 1); new (__at(__n)) T(std::move(t)); __n++; }'#10'    void push_back(T&& v) { __grow(__n + 1); new (__at(__n)) T(std::move(v)); __n++; }'#10,
    '    void push_front(const T& v) { T t(v); push_front(std::move(t)); }'#10'    void push_front(T&& v)'#10'    {'#10'      __grow(__n + 1);'#10'      __hd = __hd ? __hd - 1 : __cap - 1;'#10,
    '      new (__b + __hd) T(std::move(v));'#10'      __n++;'#10'    }'#10'    template <class A1> void emplace_back(A1&& a1) { push_back(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace_back(A1&& a1, A2&& a2) { push_back(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '    template <class A1> void emplace_front(A1&& a1) { push_front(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace_front(A1&& a1, A2&& a2) { push_front(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10'    void pop_back() { __n--; __at(__n)->~T(); }'#10,
    '    void pop_front() { __b[__hd].~T(); __hd++; if (__hd == __cap) __hd = 0; __n--; }'#10'    void clear() { while (__n) pop_back(); __hd = 0; }'#10,
    '    void resize(size_t n) { while (__n > n) pop_back(); while (__n < n) push_back(T()); }'#10'    void resize(size_t n, const T& v) { while (__n > n) pop_back(); while (__n < n) push_back(v); }'#10,
    '    iterator insert(const_iterator pos, const T& v)'#10'    {'#10'      long k = pos.__i;'#10'      push_back(v);'#10'      for (long i = __n - 1; i > k; i--) std::swap((*this)[i], (*this)[i - 1]);'#10,
    '      return iterator(this, k);'#10'    }'#10'    iterator insert(const_iterator pos, size_t cnt, const T& v) { long k = pos.__i; while (cnt--) insert(const_iterator(this, k), v); return iterator(this, k); }'#10,
    '    template <class It> iterator insert(const_iterator pos, It a, It b)'#10'    {'#10'      long k = pos.__i, j = k;'#10'      for (; a != b; ++a) insert(const_iterator(this, j++), *a);'#10,
    '      return iterator(this, k);'#10'    }'#10'    iterator erase(const_iterator pos) { return erase(pos, pos + 1); }'#10'    iterator erase(const_iterator a, const_iterator b)'#10'    {'#10,
    '      long k = a.__i, m = b.__i - a.__i;'#10'      if (m <= 0) return iterator(this, k);'#10'      for (long i = k; i + m < (long)__n; i++) (*this)[i] = std::move((*this)[i + m]);'#10,
    '      for (long i = 0; i < m; i++) pop_back();'#10'      return iterator(this, k);'#10'    }'#10'    void swap(deque& o)'#10'    {'#10'      T* p = __b; __b = o.__b; o.__b = p;'#10,
    '      size_t t = __cap; __cap = o.__cap; o.__cap = t;'#10'      t = __hd; __hd = o.__hd; o.__hd = t;'#10'      t = __n; __n = o.__n; o.__n = t;'#10'    }'#10'  };'#10,
    '  template <class T, class A> inline bool operator==(const deque<T, A>& a, const deque<T, A>& b)'#10'  {'#10'    if (a.size() != b.size()) return false;'#10,
    '    for (size_t i = 0; i < a.size(); i++) if (!(a[i] == b[i])) return false;'#10'    return true;'#10'  }'#10,
    '  template <class T, class A> inline bool operator!=(const deque<T, A>& a, const deque<T, A>& b) { return !(a == b); }'#10,
    '  template <class T, class A> inline bool operator<(const deque<T, A>& a, const deque<T, A>& b)'#10'  {'#10,
    '    for (size_t i = 0; i < a.size() && i < b.size(); i++) { if (a[i] < b[i]) return true; if (b[i] < a[i]) return false; }'#10'    return a.size() < b.size();'#10'  }'#10,
    '  template <class T, class A> inline void swap(deque<T, A>& a, deque<T, A>& b) { a.swap(b); }'#10'}'#10'#endif'#10'%%HEADER stack queue'#10'// <stack>, <queue> : adaptateurs stack, queue, priority_queue'#10,
    '#ifndef __CPPC_STACKQ'#10'#define __CPPC_STACKQ'#10'#include <deque>'#10'#include <vector>'#10'namespace std {'#10'  template <class T, class C = deque<T> > class stack {'#10'  public:'#10'    typedef T value_type;'#10,
    '    typedef size_t size_type;'#10'    typedef C container_type;'#10'    typedef T& reference;'#10'    typedef const T& const_reference;'#10'  protected:'#10'    C c;'#10'  public:'#10'    stack() {}'#10,
    '    explicit stack(const C& x) : c(x) {}'#10'    bool empty() const { return c.empty(); }'#10'    size_t size() const { return c.size(); }'#10'    T& top() { return c.back(); }'#10,
    '    const T& top() const { return c.back(); }'#10'    void push(const T& v) { c.push_back(v); }'#10'    void push(T&& v) { c.push_back(std::move(v)); }'#10,
    '    template <class A1> void emplace(A1&& a1) { c.push_back(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace(A1&& a1, A2&& a2) { c.push_back(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10'    void pop() { c.pop_back(); }'#10,
    '    void swap(stack& o) { c.swap(o.c); }'#10'    bool operator==(const stack& o) const { return c == o.c; }'#10'    bool operator!=(const stack& o) const { return !(c == o.c); }'#10'  };'#10,
    '  template <class T, class C = deque<T> > class queue {'#10'  public:'#10'    typedef T value_type;'#10'    typedef size_t size_type;'#10'    typedef C container_type;'#10'    typedef T& reference;'#10,
    '    typedef const T& const_reference;'#10'  protected:'#10'    C c;'#10'  public:'#10'    queue() {}'#10'    explicit queue(const C& x) : c(x) {}'#10'    bool empty() const { return c.empty(); }'#10,
    '    size_t size() const { return c.size(); }'#10'    T& front() { return c.front(); }'#10'    const T& front() const { return c.front(); }'#10'    T& back() { return c.back(); }'#10,
    '    const T& back() const { return c.back(); }'#10'    void push(const T& v) { c.push_back(v); }'#10'    void push(T&& v) { c.push_back(std::move(v)); }'#10,
    '    template <class A1> void emplace(A1&& a1) { c.push_back(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace(A1&& a1, A2&& a2) { c.push_back(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10'    void pop() { c.pop_front(); }'#10,
    '    void swap(queue& o) { c.swap(o.c); }'#10'  };'#10'  // tas binaire (le plus grand selon Cmp en tete)'#10,
    '  template <class T, class C = vector<T>, class Cmp = less<typename C::value_type> > class priority_queue {'#10'  public:'#10'    typedef T value_type;'#10'    typedef size_t size_type;'#10,
    '    typedef C container_type;'#10'    typedef const T& const_reference;'#10'  protected:'#10'    C c;'#10'    Cmp comp;'#10'    void __up(size_t i)'#10'    {'#10'      while (i > 0) {'#10'        size_t p = (i - 1) / 2;'#10,
    '        if (!comp(c[p], c[i])) break;'#10'        std::swap(c[p], c[i]);'#10'        i = p;'#10'      }'#10'    }'#10'    void __down(size_t i)'#10'    {'#10'      size_t n = c.size();'#10'      for (;;) {'#10,
    '        size_t l = 2 * i + 1, r = l + 1, m = i;'#10'        if (l < n && comp(c[m], c[l])) m = l;'#10'        if (r < n && comp(c[m], c[r])) m = r;'#10'        if (m == i) break;'#10'        std::swap(c[m], c[i]);'#10,
    '        i = m;'#10'      }'#10'    }'#10'  public:'#10'    priority_queue() {}'#10'    explicit priority_queue(const Cmp& k) : comp(k) {}'#10,
    '    priority_queue(const Cmp& k, const C& x) : c(x), comp(k) { for (size_t i = c.size() / 2; i-- > 0;) __down(i); }'#10,
    '    template <class It> priority_queue(It a, It b) { for (; a != b; ++a) push(*a); }'#10'    template <class It> priority_queue(It a, It b, const Cmp& k) : comp(k) { for (; a != b; ++a) push(*a); }'#10,
    '    bool empty() const { return c.empty(); }'#10'    size_t size() const { return c.size(); }'#10'    const T& top() const { return c.front(); }'#10,
    '    void push(const T& v) { c.push_back(v); __up(c.size() - 1); }'#10'    void push(T&& v) { c.push_back(std::move(v)); __up(c.size() - 1); }'#10,
    '    template <class A1> void emplace(A1&& a1) { push(T(std::forward<A1>(a1))); }'#10,
    '    template <class A1, class A2> void emplace(A1&& a1, A2&& a2) { push(T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10'    void pop()'#10'    {'#10'      size_t n = c.size();'#10,
    '      if (n > 1) std::swap(c[0], c[n - 1]);'#10'      c.pop_back();'#10'      if (c.size() > 1) __down(0);'#10'    }'#10'    void swap(priority_queue& o) { c.swap(o.c); std::swap(comp, o.comp); }'#10'  };'#10'}'#10'#endif'#10,
    '%%HEADER map set unordered_map unordered_set'#10'// <map>, <set> : arbres binaires de recherche equilibres (treap : priorites'#10'// pseudo-aleatoires, rotations, pointeurs vers le parent). map, multimap,'#10,
    '// set, multiset. <unordered_map> et <unordered_set> sont fournis par les'#10'// memes arbres (parcours dans l''ordre des cles).'#10'#ifndef __CPPC_MAP'#10'#define __CPPC_MAP'#10'#include <new>'#10'#include <iterator>'#10,
    '#include <stdexcept>'#10'namespace std {'#10'  struct __cppc_tn { __cppc_tn* l; __cppc_tn* r; __cppc_tn* p; unsigned pri; int hdr; };'#10,
    '  inline __cppc_tn* __cppc_tmin(__cppc_tn* x) { while (x->l) x = x->l; return x; }'#10'  inline __cppc_tn* __cppc_tmax(__cppc_tn* x) { while (x->r) x = x->r; return x; }'#10,
    '  inline __cppc_tn* __cppc_tnext(__cppc_tn* x)'#10'  {'#10'    if (x->hdr) return x->l ? __cppc_tmin(x->l) : x;'#10'    if (x->r) return __cppc_tmin(x->r);'#10'    __cppc_tn* y = x->p;'#10,
    '    while (!y->hdr && x == y->r) { x = y; y = y->p; }'#10'    return y;'#10'  }'#10'  inline __cppc_tn* __cppc_tprev(__cppc_tn* x)'#10'  {'#10'    if (x->hdr) return x->l ? __cppc_tmax(x->l) : x;'#10,
    '    if (x->l) return __cppc_tmax(x->l);'#10'    __cppc_tn* y = x->p;'#10'    while (!y->hdr && x == y->l) { x = y; y = y->p; }'#10'    return y;'#10'  }'#10'  // x monte d''un niveau (rotation)'#10,
    '  inline void __cppc_trot(__cppc_tn* x)'#10'  {'#10'    __cppc_tn* p = x->p;'#10'    __cppc_tn* g = p->p;'#10'    if (p->l == x) { p->l = x->r; if (x->r) x->r->p = p; x->r = p; }'#10,
    '    else { p->r = x->l; if (x->l) x->l->p = p; x->l = p; }'#10'    p->p = x;'#10'    x->p = g;'#10'    if (g->hdr) g->l = x; else if (g->l == p) g->l = x; else g->r = x;'#10'  }'#10,
    '  unsigned __cppc_tseed = 2463534242u;'#10'  // rattache x comme enfant de p (gauche si left), puis equilibre'#10'  inline void __cppc_tlink(__cppc_tn* x, __cppc_tn* p, bool left)'#10'  {'#10,
    '    x->l = 0; x->r = 0; x->p = p; x->hdr = 0;'#10'    __cppc_tseed ^= __cppc_tseed << 13; __cppc_tseed ^= __cppc_tseed >> 17; __cppc_tseed ^= __cppc_tseed << 5;'#10'    x->pri = __cppc_tseed;'#10,
    '    if (p->hdr || left) p->l = x; else p->r = x;'#10'    while (!x->p->hdr && x->p->pri < x->pri) __cppc_trot(x);'#10'  }'#10'  // detache x de l''arbre'#10'  inline void __cppc_tunlink(__cppc_tn* x)'#10'  {'#10,
    '    while (x->l || x->r) {'#10'      __cppc_tn* c;'#10'      if (!x->r) c = x->l;'#10'      else if (!x->l) c = x->r;'#10'      else c = x->l->pri > x->r->pri ? x->l : x->r;'#10'      __cppc_trot(c);'#10'    }'#10,
    '    __cppc_tn* p = x->p;'#10'    if (p->hdr) p->l = 0; else if (p->l == x) p->l = 0; else p->r = 0;'#10'  }'#10'  template <class V> struct __cppc_tnv : __cppc_tn { V v; };'#10#10,
    '  template <class V, class R, class P> class __cppc_tree_it {'#10'  public:'#10'    typedef bidirectional_iterator_tag iterator_category;'#10'    typedef V value_type;'#10'    typedef long difference_type;'#10,
    '    typedef P pointer;'#10'    typedef R reference;'#10'    __cppc_tn* __n;'#10'    __cppc_tree_it() : __n(0) {}'#10'    explicit __cppc_tree_it(__cppc_tn* n) : __n(n) {}'#10,
    '    __cppc_tree_it(const __cppc_tree_it<V, V&, V*>& o) : __n(o.__n) {}'#10'    R operator*() const { return static_cast<__cppc_tnv<V>*>(__n)->v; }'#10,
    '    P operator->() const { return &static_cast<__cppc_tnv<V>*>(__n)->v; }'#10'    __cppc_tree_it& operator++() { __n = __cppc_tnext(__n); return *this; }'#10,
    '    __cppc_tree_it operator++(int) { __cppc_tree_it t = *this; __n = __cppc_tnext(__n); return t; }'#10'    __cppc_tree_it& operator--() { __n = __cppc_tprev(__n); return *this; }'#10,
    '    __cppc_tree_it operator--(int) { __cppc_tree_it t = *this; __n = __cppc_tprev(__n); return t; }'#10'    bool operator==(const __cppc_tree_it& o) const { return __n == o.__n; }'#10,
    '    bool operator!=(const __cppc_tree_it& o) const { return __n != o.__n; }'#10'  };'#10#10'  template <class K, class V> struct __cppc_kfirst { static const K& get(const V& v) { return v.first; } };'#10,
    '  template <class K> struct __cppc_kself { static const K& get(const K& v) { return v; } };'#10#10'  // arbre commun ; KOf extrait la cle d''une valeur ; Multi : cles multiples'#10,
    '  template <class K, class V, class KOf, class Cmp, bool Multi> class __cppc_tree {'#10'  public:'#10'    typedef K key_type;'#10'    typedef V value_type;'#10'    typedef Cmp key_compare;'#10,
    '    typedef size_t size_type;'#10'    typedef long difference_type;'#10'    typedef V& reference;'#10'    typedef const V& const_reference;'#10'    typedef __cppc_tree_it<V, V&, V*> iterator;'#10,
    '    typedef __cppc_tree_it<V, const V&, const V*> const_iterator;'#10'    typedef std::reverse_iterator<iterator> reverse_iterator;'#10,
    '    typedef std::reverse_iterator<const_iterator> const_reverse_iterator;'#10'  protected:'#10'    __cppc_tn __h;'#10'    size_t __sz;'#10'    Cmp __c;'#10'    typedef __cppc_tnv<V> __node;'#10,
    '    void __init() { __h.l = 0; __h.r = 0; __h.p = 0; __h.pri = 0; __h.hdr = 1; __sz = 0; }'#10'    static const K& __key(__cppc_tn* n) { return KOf::get(static_cast<__node*>(n)->v); }'#10,
    '    void __kill(__cppc_tn* n)'#10'    {'#10'      while (n) {'#10'        __kill(n->r);'#10'        __cppc_tn* l = n->l;'#10'        static_cast<__node*>(n)->v.~V();'#10'        operator delete(n);'#10'        n = l;'#10'      }'#10,
    '    }'#10'    __cppc_tn* __lb(const K& k) const'#10'    {'#10'      __cppc_tn* x = __h.l;'#10'      __cppc_tn* y = (__cppc_tn*)&__h;'#10'      while (x) { if (!__c(__key(x), k)) { y = x; x = x->l; } else x = x->r; }'#10,
    '      return y;'#10'    }'#10'    __cppc_tn* __ub(const K& k) const'#10'    {'#10'      __cppc_tn* x = __h.l;'#10'      __cppc_tn* y = (__cppc_tn*)&__h;'#10,
    '      while (x) { if (__c(k, __key(x))) { y = x; x = x->l; } else x = x->r; }'#10'      return y;'#10'    }'#10'    // insertion d''un noeud deja construit ; rend (noeud, insere ?)'#10,
    '    pair<iterator, bool> __ins(__node* z)'#10'    {'#10'      const K& k = __key(z);'#10'      __cppc_tn* x = __h.l;'#10'      __cppc_tn* y = &__h;'#10'      bool left = true;'#10'      while (x) {'#10'        y = x;'#10,
    '        left = __c(k, __key(x));'#10'        if (!Multi && !left && !__c(__key(x), k)) {'#10'          z->v.~V();'#10'          operator delete(z);'#10'          return pair<iterator, bool>(iterator(x), false);'#10,
    '        }'#10'        x = left ? x->l : x->r;'#10'      }'#10'      __cppc_tlink(z, y, left);'#10'      __sz++;'#10'      return pair<iterator, bool>(iterator(z), true);'#10'    }'#10,
    '    static __node* __mk(const V& v) { __node* n = (__node*)operator new(sizeof(__node)); new (&n->v) V(v); return n; }'#10,
    '    static __node* __mkm(V&& v) { __node* n = (__node*)operator new(sizeof(__node)); new (&n->v) V(std::move(v)); return n; }'#10'  public:'#10'    __cppc_tree() { __init(); }'#10,
    '    explicit __cppc_tree(const Cmp& c) : __c(c) { __init(); }'#10'    __cppc_tree(const __cppc_tree& o) : __c(o.__c) { __init(); for (const_iterator i = o.begin(); i != o.end(); ++i) __ins(__mk(*i)); }'#10,
    '    __cppc_tree(__cppc_tree&& o) : __c(o.__c) { __init(); swap(o); }'#10'    ~__cppc_tree() { clear(); }'#10'    __cppc_tree& operator=(const __cppc_tree& o)'#10'    {'#10,
    '      if (this != &o) { clear(); __c = o.__c; for (const_iterator i = o.begin(); i != o.end(); ++i) __ins(__mk(*i)); }'#10'      return *this;'#10'    }'#10,
    '    __cppc_tree& operator=(__cppc_tree&& o) { if (this != &o) { clear(); swap(o); } return *this; }'#10#10'    iterator begin() { return iterator(__cppc_tnext(&__h)); }'#10,
    '    const_iterator begin() const { return const_iterator(__cppc_tnext((__cppc_tn*)&__h)); }'#10'    const_iterator cbegin() const { return begin(); }'#10'    iterator end() { return iterator(&__h); }'#10,
    '    const_iterator end() const { return const_iterator((__cppc_tn*)&__h); }'#10'    const_iterator cend() const { return end(); }'#10'    reverse_iterator rbegin() { return reverse_iterator(end()); }'#10,
    '    const_reverse_iterator rbegin() const { return const_reverse_iterator(end()); }'#10'    reverse_iterator rend() { return reverse_iterator(begin()); }'#10,
    '    const_reverse_iterator rend() const { return const_reverse_iterator(begin()); }'#10'    bool empty() const { return __sz == 0; }'#10'    size_t size() const { return __sz; }'#10,
    '    size_t max_size() const { return 0x0FFFFFFF; }'#10'    Cmp key_comp() const { return __c; }'#10#10'    void clear() { __kill(__h.l); __h.l = 0; __sz = 0; }'#10'    void swap(__cppc_tree& o)'#10'    {'#10,
    '      __cppc_tn* r = __h.l; __h.l = o.__h.l; o.__h.l = r;'#10'      if (__h.l) __h.l->p = &__h;'#10'      if (o.__h.l) o.__h.l->p = &o.__h;'#10'      size_t s = __sz; __sz = o.__sz; o.__sz = s;'#10,
    '      Cmp c = __c; __c = o.__c; o.__c = c;'#10'    }'#10'    iterator erase(const_iterator pos)'#10'    {'#10'      __cppc_tn* n = pos.__n;'#10'      iterator nx(__cppc_tnext(n));'#10'      __cppc_tunlink(n);'#10,
    '      static_cast<__node*>(n)->v.~V();'#10'      operator delete(n);'#10'      __sz--;'#10'      return nx;'#10'    }'#10'    iterator erase(iterator pos) { return erase(const_iterator(pos)); }'#10,
    '    iterator erase(const_iterator a, const_iterator b) { while (a != b) a = erase(a); return iterator(b.__n); }'#10'    size_t erase(const K& k)'#10'    {'#10'      size_t n = 0;'#10,
    '      iterator a(__lb(k)), b(__ub(k));'#10'      while (a != b) { a = erase(a); n++; }'#10'      return n;'#10'    }'#10,
    '    iterator find(const K& k) { __cppc_tn* y = __lb(k); if (y == &__h || __c(k, __key(y))) return end(); return iterator(y); }'#10,
    '    const_iterator find(const K& k) const { __cppc_tn* y = __lb(k); if (y == &__h || __c(k, __key(y))) return end(); return const_iterator(y); }'#10,
    '    size_t count(const K& k) const { size_t n = 0; for (const_iterator a(__lb(k)), b(__ub(k)); a != b; ++a) n++; return n; }'#10'    bool contains(const K& k) const { return find(k) != end(); }'#10,
    '    iterator lower_bound(const K& k) { return iterator(__lb(k)); }'#10'    const_iterator lower_bound(const K& k) const { return const_iterator(__lb(k)); }'#10,
    '    iterator upper_bound(const K& k) { return iterator(__ub(k)); }'#10'    const_iterator upper_bound(const K& k) const { return const_iterator(__ub(k)); }'#10,
    '    pair<iterator, iterator> equal_range(const K& k) { return pair<iterator, iterator>(iterator(__lb(k)), iterator(__ub(k))); }'#10,
    '    pair<const_iterator, const_iterator> equal_range(const K& k) const { return pair<const_iterator, const_iterator>(const_iterator(__lb(k)), const_iterator(__ub(k))); }'#10'  };'#10,
    '  template <class K, class V, class KOf, class C, bool M> inline bool operator==(const __cppc_tree<K, V, KOf, C, M>& a, const __cppc_tree<K, V, KOf, C, M>& b)'#10'  {'#10,
    '    if (a.size() != b.size()) return false;'#10'    typename __cppc_tree<K, V, KOf, C, M>::const_iterator i = a.begin(), j = b.begin();'#10'    for (; i != a.end(); ++i, ++j) if (!(*i == *j)) return false;'#10,
    '    return true;'#10'  }'#10'  template <class K, class V, class KOf, class C, bool M> inline bool operator!=(const __cppc_tree<K, V, KOf, C, M>& a, const __cppc_tree<K, V, KOf, C, M>& b) { return !(a == b); ',
    '}'#10'  template <class K, class V, class KOf, class C, bool M> inline bool operator<(const __cppc_tree<K, V, KOf, C, M>& a, const __cppc_tree<K, V, KOf, C, M>& b)'#10'  {'#10,
    '    typename __cppc_tree<K, V, KOf, C, M>::const_iterator i = a.begin(), j = b.begin();'#10'    for (; i != a.end() && j != b.end(); ++i, ++j) { if (*i < *j) return true; if (*j < *i) return false; }'#10,
    '    return i == a.end() && j != b.end();'#10'  }'#10#10'  template <class K, class T, class Cmp = less<K> > class map : public __cppc_tree<K, pair<const K, T>, __cppc_kfirst<K, pair<const K, T> >, Cmp, false> {',
    #10'    typedef __cppc_tree<K, pair<const K, T>, __cppc_kfirst<K, pair<const K, T> >, Cmp, false> __base;'#10'  public:'#10'    typedef T mapped_type;'#10'    typedef pair<const K, T> value_type;'#10,
    '    typedef typename __base::iterator iterator;'#10'    typedef typename __base::const_iterator const_iterator;'#10'    map() {}'#10'    explicit map(const Cmp& c) : __base(c) {}'#10,
    '    map(const map& o) : __base(o) {}'#10'    map(map&& o) : __base(std::move(o)) {}'#10'    template <class It> map(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    map(initializer_list<value_type> l) { for (const value_type* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10'    map& operator=(const map& o) { __base::operator=(o); return *this; }'#10,
    '    map& operator=(map&& o) { __base::operator=(std::move(o)); return *this; }'#10'    T& operator[](const K& k)'#10'    {'#10'      iterator i = this->find(k);'#10,
    '      if (i == this->end()) i = this->__ins(this->__mk(value_type(k, T()))).first;'#10'      return i->second;'#10'    }'#10,
    '    T& at(const K& k) { iterator i = this->find(k); if (i == this->end()) throw out_of_range("map::at : cl" "\x82" " absente"); return i->second; }'#10,
    '    const T& at(const K& k) const { const_iterator i = this->find(k); if (i == this->end()) throw out_of_range("map::at : cl" "\x82" " absente"); return i->second; }'#10,
    '    pair<iterator, bool> insert(const value_type& v) { return this->__ins(this->__mk(v)); }'#10,
    '    template <class P> pair<iterator, bool> insert(const P& v) { return this->__ins(this->__mk(value_type(v.first, v.second))); }'#10,
    '    iterator insert(const_iterator hint, const value_type& v) { return insert(v).first; }'#10'    template <class It> void insert(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    void insert(initializer_list<value_type> l) { for (const value_type* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10,
    '    template <class A1, class A2> pair<iterator, bool> emplace(A1&& a1, A2&& a2) { return insert(value_type(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '    template <class A2> pair<iterator, bool> try_emplace(const K& k, A2&& a2)'#10'    {'#10'      iterator i = this->find(k);'#10'      if (i != this->end()) return pair<iterator, bool>(i, false);'#10,
    '      return insert(value_type(k, std::forward<A2>(a2)));'#10'    }'#10'    template <class A2> pair<iterator, bool> insert_or_assign(const K& k, A2&& a2)'#10'    {'#10'      iterator i = this->find(k);'#10,
    '      if (i != this->end()) { i->second = std::forward<A2>(a2); return pair<iterator, bool>(i, false); }'#10'      return insert(value_type(k, std::forward<A2>(a2)));'#10'    }'#10'  };'#10,
    '  template <class K, class T, class Cmp = less<K> > class multimap : public __cppc_tree<K, pair<const K, T>, __cppc_kfirst<K, pair<const K, T> >, Cmp, true> {'#10,
    '    typedef __cppc_tree<K, pair<const K, T>, __cppc_kfirst<K, pair<const K, T> >, Cmp, true> __base;'#10'  public:'#10'    typedef T mapped_type;'#10'    typedef pair<const K, T> value_type;'#10,
    '    typedef typename __base::iterator iterator;'#10'    typedef typename __base::const_iterator const_iterator;'#10'    multimap() {}'#10'    explicit multimap(const Cmp& c) : __base(c) {}'#10,
    '    multimap(const multimap& o) : __base(o) {}'#10'    template <class It> multimap(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    multimap(initializer_list<value_type> l) { for (const value_type* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10,
    '    multimap& operator=(const multimap& o) { __base::operator=(o); return *this; }'#10'    iterator insert(const value_type& v) { return this->__ins(this->__mk(v)).first; }'#10,
    '    template <class P> iterator insert(const P& v) { return this->__ins(this->__mk(value_type(v.first, v.second))).first; }'#10,
    '    template <class It> void insert(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    template <class A1, class A2> iterator emplace(A1&& a1, A2&& a2) { return insert(value_type(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10'  };'#10,
    '  template <class K, class Cmp = less<K> > class set : public __cppc_tree<K, K, __cppc_kself<K>, Cmp, false> {'#10'    typedef __cppc_tree<K, K, __cppc_kself<K>, Cmp, false> __base;'#10'  public:'#10,
    '    typedef typename __base::const_iterator iterator;'#10'    typedef typename __base::const_iterator const_iterator;'#10'    typedef std::reverse_iterator<const_iterator> reverse_iterator;'#10,
    '    typedef Cmp value_compare;'#10'    set() {}'#10'    explicit set(const Cmp& c) : __base(c) {}'#10'    set(const set& o) : __base(o) {}'#10'    set(set&& o) : __base(std::move(o)) {}'#10,
    '    template <class It> set(It a, It b) { for (; a != b; ++a) insert(*a); }'#10'    set(initializer_list<K> l) { for (const K* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10,
    '    set& operator=(const set& o) { __base::operator=(o); return *this; }'#10'    set& operator=(set&& o) { __base::operator=(std::move(o)); return *this; }'#10,
    '    const_iterator begin() const { return __base::begin(); }'#10'    const_iterator end() const { return __base::end(); }'#10'    reverse_iterator rbegin() const { return reverse_iterator(end()); }'#10,
    '    reverse_iterator rend() const { return reverse_iterator(begin()); }'#10'    const_iterator find(const K& k) const { return __base::find(k); }'#10,
    '    const_iterator lower_bound(const K& k) const { return __base::lower_bound(k); }'#10'    const_iterator upper_bound(const K& k) const { return __base::upper_bound(k); }'#10,
    '    pair<const_iterator, bool> insert(const K& v)'#10'    {'#10'      pair<typename __base::iterator, bool> r = this->__ins(this->__mk(v));'#10,
    '      return pair<const_iterator, bool>(const_iterator(r.first), r.second);'#10'    }'#10'    const_iterator insert(const_iterator hint, const K& v) { return insert(v).first; }'#10,
    '    template <class It> void insert(It a, It b) { for (; a != b; ++a) insert(*a); }'#10'    void insert(initializer_list<K> l) { for (const K* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10,
    '    template <class A1> pair<const_iterator, bool> emplace(A1&& a1) { return insert(K(std::forward<A1>(a1))); }'#10,
    '    const_iterator erase(const_iterator pos) { return const_iterator(__base::erase(pos)); }'#10,
    '    const_iterator erase(const_iterator a, const_iterator b) { return const_iterator(__base::erase(a, b)); }'#10'    size_t erase(const K& k) { return __base::erase(k); }'#10'  };'#10,
    '  template <class K, class Cmp = less<K> > class multiset : public __cppc_tree<K, K, __cppc_kself<K>, Cmp, true> {'#10'    typedef __cppc_tree<K, K, __cppc_kself<K>, Cmp, true> __base;'#10'  public:'#10,
    '    typedef typename __base::const_iterator iterator;'#10'    typedef typename __base::const_iterator const_iterator;'#10'    multiset() {}'#10'    explicit multiset(const Cmp& c) : __base(c) {}'#10,
    '    multiset(const multiset& o) : __base(o) {}'#10'    template <class It> multiset(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    multiset(initializer_list<K> l) { for (const K* p = l.begin(); p != l.end(); ++p) insert(*p); }'#10'    multiset& operator=(const multiset& o) { __base::operator=(o); return *this; }'#10,
    '    const_iterator begin() const { return __base::begin(); }'#10'    const_iterator end() const { return __base::end(); }'#10'    const_iterator find(const K& k) const { return __base::find(k); }'#10,
    '    const_iterator insert(const K& v) { return const_iterator(this->__ins(this->__mk(v)).first); }'#10'    template <class It> void insert(It a, It b) { for (; a != b; ++a) insert(*a); }'#10,
    '    template <class A1> const_iterator emplace(A1&& a1) { return insert(K(std::forward<A1>(a1))); }'#10'    const_iterator erase(const_iterator pos) { return const_iterator(__base::erase(pos)); }'#10,
    '    size_t erase(const K& k) { return __base::erase(k); }'#10'  };'#10'  // hachage (pour la compatibilite des declarations)'#10,
    '  template <class T> struct hash { size_t operator()(const T& v) const { return (size_t)v; } };'#10,
    '  template <class K, class T, class H = hash<K>, class E = equal_to<K> > class unordered_map : public map<K, T> {'#10'  public:'#10'    typedef typename map<K, T>::value_type value_type;'#10,
    '    unordered_map() {}'#10'    unordered_map(initializer_list<value_type> l) : map<K, T>(l) {}'#10'    template <class It> unordered_map(It a, It b) : map<K, T>(a, b) {}'#10'    void reserve(size_t) {}'#10,
    '    size_t bucket_count() const { return 1; }'#10'  };'#10'  template <class K, class T, class H = hash<K>, class E = equal_to<K> > class unordered_multimap : public multimap<K, T> {'#10'  public:'#10,
    '    unordered_multimap() {}'#10'  };'#10'  template <class K, class H = hash<K>, class E = equal_to<K> > class unordered_set : public set<K> {'#10'  public:'#10'    unordered_set() {}'#10,
    '    unordered_set(initializer_list<K> l) : set<K>(l) {}'#10'    template <class It> unordered_set(It a, It b) : set<K>(a, b) {}'#10'    void reserve(size_t) {}'#10'  };'#10,
    '  template <class K, class H = hash<K>, class E = equal_to<K> > class unordered_multiset : public multiset<K> {'#10'  public:'#10'    unordered_multiset() {}'#10'  };'#10'}'#10'#endif'#10'%%HEADER algorithm'#10,
    '// <algorithm> : algorithmes generiques sur des intervalles [a, b).'#10'#ifndef __CPPC_ALGORITHM'#10'#define __CPPC_ALGORITHM'#10'#include <iterator>'#10'#include <cstdlib>'#10'namespace std {'#10,
    '  template <class It, class F> inline F for_each(It a, It b, F f) { for (; a != b; ++a) f(*a); return f; }'#10,
    '  template <class It, class T> inline It find(It a, It b, const T& v) { for (; a != b; ++a) if (*a == v) break; return a; }'#10,
    '  template <class It, class P> inline It find_if(It a, It b, P p) { for (; a != b; ++a) if (p(*a)) break; return a; }'#10,
    '  template <class It, class P> inline It find_if_not(It a, It b, P p) { for (; a != b; ++a) if (!p(*a)) break; return a; }'#10,
    '  template <class It, class It2> inline It find_first_of(It a, It b, It2 c, It2 d)'#10'  {'#10'    for (; a != b; ++a) for (It2 i = c; i != d; ++i) if (*a == *i) return a;'#10'    return b;'#10'  }'#10,
    '  template <class It> inline It adjacent_find(It a, It b)'#10'  {'#10'    if (a == b) return b;'#10'    It n = a;'#10'    for (++n; n != b; ++a, ++n) if (*a == *n) return a;'#10'    return b;'#10'  }'#10,
    '  template <class It, class T> inline long count(It a, It b, const T& v) { long n = 0; for (; a != b; ++a) if (*a == v) n++; return n; }'#10,
    '  template <class It, class P> inline long count_if(It a, It b, P p) { long n = 0; for (; a != b; ++a) if (p(*a)) n++; return n; }'#10,
    '  template <class It, class P> inline bool all_of(It a, It b, P p) { for (; a != b; ++a) if (!p(*a)) return false; return true; }'#10,
    '  template <class It, class P> inline bool any_of(It a, It b, P p) { for (; a != b; ++a) if (p(*a)) return true; return false; }'#10,
    '  template <class It, class P> inline bool none_of(It a, It b, P p) { for (; a != b; ++a) if (p(*a)) return false; return true; }'#10,
    '  template <class It, class It2> inline pair<It, It2> mismatch(It a, It b, It2 c)'#10'  {'#10'    while (a != b && *a == *c) { ++a; ++c; }'#10'    return pair<It, It2>(a, c);'#10'  }'#10,
    '  template <class It, class It2> inline bool equal(It a, It b, It2 c) { for (; a != b; ++a, ++c) if (!(*a == *c)) return false; return true; }'#10,
    '  template <class It, class It2, class P> inline bool equal(It a, It b, It2 c, P p) { for (; a != b; ++a, ++c) if (!p(*a, *c)) return false; return true; }'#10,
    '  template <class It, class It2> inline It search(It a, It b, It2 c, It2 d)'#10'  {'#10'    for (;; ++a) {'#10'      It i = a;'#10'      It2 j = c;'#10'      for (;; ++i, ++j) {'#10'        if (j == d) return a;'#10,
    '        if (i == b) return b;'#10'        if (!(*i == *j)) break;'#10'      }'#10'    }'#10'  }'#10'  template <class It, class O> inline O copy(It a, It b, O o) { for (; a != b; ++a, ++o) *o = *a; return o; }'#10,
    '  template <class It, class O, class P> inline O copy_if(It a, It b, O o, P p) { for (; a != b; ++a) if (p(*a)) { *o = *a; ++o; } return o; }'#10,
    '  template <class It, class O> inline O copy_n(It a, long n, O o) { for (; n > 0; --n, ++a, ++o) *o = *a; return o; }'#10,
    '  template <class It, class O> inline O copy_backward(It a, It b, O o) { while (a != b) *--o = *--b; return o; }'#10,
    '  template <class It, class O> inline O move(It a, It b, O o) { for (; a != b; ++a, ++o) *o = std::move(*a); return o; }'#10,
    '  template <class It, class T> inline void fill(It a, It b, const T& v) { for (; a != b; ++a) *a = v; }'#10,
    '  template <class It, class T> inline It fill_n(It a, long n, const T& v) { for (; n > 0; --n, ++a) *a = v; return a; }'#10,
    '  template <class It, class G> inline void generate(It a, It b, G g) { for (; a != b; ++a) *a = g(); }'#10,
    '  template <class It, class G> inline It generate_n(It a, long n, G g) { for (; n > 0; --n, ++a) *a = g(); return a; }'#10,
    '  template <class It, class O, class F> inline O transform(It a, It b, O o, F f) { for (; a != b; ++a, ++o) *o = f(*a); return o; }'#10,
    '  template <class It, class It2, class O, class F> inline O transform(It a, It b, It2 c, O o, F f) { for (; a != b; ++a, ++c, ++o) *o = f(*a, *c); return o; }'#10,
    '  template <class It, class T> inline void replace(It a, It b, const T& x, const T& y) { for (; a != b; ++a) if (*a == x) *a = y; }'#10,
    '  template <class It, class P, class T> inline void replace_if(It a, It b, P p, const T& y) { for (; a != b; ++a) if (p(*a)) *a = y; }'#10,
    '  template <class It, class O, class T> inline O replace_copy(It a, It b, O o, const T& x, const T& y) { for (; a != b; ++a, ++o) *o = (*a == x) ? y : *a; return o; }'#10,
    '  template <class It, class T> inline It remove(It a, It b, const T& v)'#10'  {'#10'    It o = a;'#10'    for (; a != b; ++a) if (!(*a == v)) { *o = std::move(*a); ++o; }'#10'    return o;'#10'  }'#10,
    '  template <class It, class P> inline It remove_if(It a, It b, P p)'#10'  {'#10'    It o = a;'#10'    for (; a != b; ++a) if (!p(*a)) { *o = std::move(*a); ++o; }'#10'    return o;'#10'  }'#10,
    '  template <class It, class O, class T> inline O remove_copy(It a, It b, O o, const T& v) { for (; a != b; ++a) if (!(*a == v)) { *o = *a; ++o; } return o; }'#10,
    '  template <class It, class O, class P> inline O remove_copy_if(It a, It b, O o, P p) { for (; a != b; ++a) if (!p(*a)) { *o = *a; ++o; } return o; }'#10,
    '  template <class It> inline It unique(It a, It b)'#10'  {'#10'    if (a == b) return b;'#10'    It o = a;'#10'    while (++a != b) if (!(*o == *a)) *++o = std::move(*a);'#10'    return ++o;'#10'  }'#10,
    '  template <class It, class P> inline It unique(It a, It b, P p)'#10'  {'#10'    if (a == b) return b;'#10'    It o = a;'#10'    while (++a != b) if (!p(*o, *a)) *++o = std::move(*a);'#10'    return ++o;'#10'  }'#10,
    '  template <class It, class O> inline O unique_copy(It a, It b, O o)'#10'  {'#10'    if (a == b) return o;'#10'    typename iterator_traits<It>::value_type v = *a;'#10'    *o = v; ++o;'#10,
    '    while (++a != b) if (!(v == *a)) { v = *a; *o = v; ++o; }'#10'    return o;'#10'  }'#10'  template <class A, class B> inline void iter_swap(A a, B b) { std::swap(*a, *b); }'#10,
    '  template <class It, class It2> inline It2 swap_ranges(It a, It b, It2 c) { for (; a != b; ++a, ++c) std::swap(*a, *c); return c; }'#10,
    '  template <class It> inline void reverse(It a, It b) { while (a != b && a != --b) { std::swap(*a, *b); ++a; } }'#10,
    '  template <class It, class O> inline O reverse_copy(It a, It b, O o) { while (a != b) { --b; *o = *b; ++o; } return o; }'#10'  template <class It> inline It rotate(It a, It m, It b)'#10'  {'#10,
    '    if (a == m) return b;'#10'    if (m == b) return a;'#10'    It r = a;'#10'    long n = 0;'#10'    for (It i = m; i != b; ++i) n++;'#10'    std::advance(r, n);'#10'    reverse(a, m); reverse(m, b); reverse(a, b);'#10,
    '    return r;'#10'  }'#10'  template <class It, class O> inline O rotate_copy(It a, It m, It b, O o) { return copy(a, m, copy(m, b, o)); }'#10'  template <class It, class P> inline It partition(It a, It b, P p)'#10,
    '  {'#10'    It o = a;'#10'    for (; a != b; ++a) if (p(*a)) { std::swap(*o, *a); ++o; }'#10'    return o;'#10'  }'#10'  template <class It, class P> inline bool is_partitioned(It a, It b, P p)'#10'  {'#10,
    '    for (; a != b; ++a) if (!p(*a)) break;'#10'    for (; a != b; ++a) if (p(*a)) return false;'#10'    return true;'#10'  }'#10#10'  // ---- min / max sur des intervalles ----'#10,
    '  template <class It> inline It min_element(It a, It b) { if (a == b) return b; It m = a; while (++a != b) if (*a < *m) m = a; return m; }'#10,
    '  template <class It, class C> inline It min_element(It a, It b, C c) { if (a == b) return b; It m = a; while (++a != b) if (c(*a, *m)) m = a; return m; }'#10,
    '  template <class It> inline It max_element(It a, It b) { if (a == b) return b; It m = a; while (++a != b) if (*m < *a) m = a; return m; }'#10,
    '  template <class It, class C> inline It max_element(It a, It b, C c) { if (a == b) return b; It m = a; while (++a != b) if (c(*m, *a)) m = a; return m; }'#10,
    '  template <class It> inline pair<It, It> minmax_element(It a, It b) { return pair<It, It>(min_element(a, b), max_element(a, b)); }'#10,
    '  template <class T> inline const T& clamp(const T& v, const T& lo, const T& hi) { return v < lo ? lo : hi < v ? hi : v; }'#10,
    '  template <class It, class It2> inline bool lexicographical_compare(It a, It b, It2 c, It2 d)'#10'  {'#10'    for (; a != b && c != d; ++a, ++c) { if (*a < *c) return true; if (*c < *a) return false; }'#10,
    '    return a == b && c != d;'#10'  }'#10'  template <class It, class It2, class C> inline bool lexicographical_compare(It a, It b, It2 c, It2 d, C cmp)'#10'  {'#10,
    '    for (; a != b && c != d; ++a, ++c) { if (cmp(*a, *c)) return true; if (cmp(*c, *a)) return false; }'#10'    return a == b && c != d;'#10'  }'#10#10'  // ---- tri ----'#10,
    '  template <class It, class C> inline void __cppc_isort(It a, It b, C c)'#10'  {'#10'    if (a == b) return;'#10'    for (It i = a + 1; i != b; ++i) {'#10,
    '      typename iterator_traits<It>::value_type v = std::move(*i);'#10'      It j = i;'#10'      while (j != a && c(v, *(j - 1))) { *j = std::move(*(j - 1)); --j; }'#10'      *j = std::move(v);'#10'    }'#10'  }'#10,
    '  template <class It, class C> inline void __cppc_sift(It a, long i, long n, C c)'#10'  {'#10'    for (;;) {'#10'      long l = 2 * i + 1, r = l + 1, m = i;'#10'      if (l < n && c(a[m], a[l])) m = l;'#10,
    '      if (r < n && c(a[m], a[r])) m = r;'#10'      if (m == i) return;'#10'      std::swap(a[i], a[m]);'#10'      i = m;'#10'    }'#10'  }'#10,
    '  template <class It, class C> inline void make_heap(It a, It b, C c) { long n = b - a; for (long i = n / 2; i-- > 0;) __cppc_sift(a, i, n, c); }'#10,
    '  template <class It> inline void make_heap(It a, It b) { make_heap(a, b, less<typename iterator_traits<It>::value_type>()); }'#10'  template <class It, class C> inline void push_heap(It a, It b, C c)'#10,
    '  {'#10'    long i = (b - a) - 1;'#10'    while (i > 0) { long p = (i - 1) / 2; if (!c(a[p], a[i])) break; std::swap(a[p], a[i]); i = p; }'#10'  }'#10,
    '  template <class It> inline void push_heap(It a, It b) { push_heap(a, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  template <class It, class C> inline void pop_heap(It a, It b, C c) { long n = b - a; if (n < 2) return; std::swap(a[0], a[n - 1]); __cppc_sift(a, 0, n - 1, c); }'#10,
    '  template <class It> inline void pop_heap(It a, It b) { pop_heap(a, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  template <class It, class C> inline void sort_heap(It a, It b, C c) { while (b - a > 1) { pop_heap(a, b, c); --b; } }'#10,
    '  template <class It> inline void sort_heap(It a, It b) { sort_heap(a, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  template <class It, class C> inline bool is_heap(It a, It b, C c) { long n = b - a; for (long i = 1; i < n; i++) if (c(a[(i - 1) / 2], a[i])) return false; return true; }'#10,
    '  template <class It> inline bool is_heap(It a, It b) { return is_heap(a, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  // tri rapide (mediane de trois), insertion pour les petits morceaux,'#10'  // tri par tas si la recursion devient trop profonde'#10,
    '  template <class It, class C> inline void __cppc_qsort(It a, It b, C c, int depth)'#10'  {'#10'    while (b - a > 16) {'#10'      if (depth-- <= 0) { make_heap(a, b, c); sort_heap(a, b, c); return; }'#10,
    '      It m = a + (b - a) / 2, l = b - 1;'#10'      if (c(*m, *a)) std::swap(*m, *a);'#10'      if (c(*l, *m)) { std::swap(*l, *m); if (c(*m, *a)) std::swap(*m, *a); }'#10,
    '      typename iterator_traits<It>::value_type p = *m;'#10'      It i = a, j = b - 1;'#10'      for (;;) {'#10'        while (c(*i, p)) ++i;'#10'        while (c(p, *j)) --j;'#10'        if (!(i < j)) break;'#10,
    '        std::swap(*i, *j);'#10'        ++i; --j;'#10'      }'#10'      ++j;'#10'      if (j - a < b - j) { __cppc_qsort(a, j, c, depth); a = j; }'#10'      else { __cppc_qsort(j, b, c, depth); b = j; }'#10'    }'#10,
    '    __cppc_isort(a, b, c);'#10'  }'#10'  template <class It, class C> inline void sort(It a, It b, C c) { __cppc_qsort(a, b, c, 64); }'#10,
    '  template <class It> inline void sort(It a, It b) { sort(a, b, less<typename iterator_traits<It>::value_type>()); }'#10'  // tri stable : fusion avec tampon'#10,
    '  template <class It, class C> inline void stable_sort(It a, It b, C c)'#10'  {'#10'    long n = b - a;'#10'    if (n < 2) return;'#10'    if (n <= 16) { __cppc_isort(a, b, c); return; }'#10'    It m = a + n / 2;'#10,
    '    stable_sort(a, m, c);'#10'    stable_sort(m, b, c);'#10'    typedef typename iterator_traits<It>::value_type V;'#10'    V* t = (V*)operator new(sizeof(V) * n);'#10'    It i = a, j = m;'#10'    long k = 0;'#10,
    '    while (i != m && j != b) { if (c(*j, *i)) new (t + k++) V(std::move(*j++)); else new (t + k++) V(std::move(*i++)); }'#10'    while (i != m) new (t + k++) V(std::move(*i++));'#10,
    '    while (j != b) new (t + k++) V(std::move(*j++));'#10'    for (long x = 0; x < n; x++) { a[x] = std::move(t[x]); t[x].~V(); }'#10'    operator delete(t);'#10'  }'#10,
    '  template <class It> inline void stable_sort(It a, It b) { stable_sort(a, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  template <class It, class C> inline void partial_sort(It a, It m, It b, C c)'#10'  {'#10'    make_heap(a, m, c);'#10,
    '    for (It i = m; i < b; ++i) if (c(*i, *a)) { std::swap(*i, *a); __cppc_sift(a, 0, m - a, c); }'#10'    sort_heap(a, m, c);'#10'  }'#10,
    '  template <class It> inline void partial_sort(It a, It m, It b) { partial_sort(a, m, b, less<typename iterator_traits<It>::value_type>()); }'#10,
    '  template <class It, class C> inline void nth_element(It a, It m, It b, C c) { sort(a, b, c); }'#10'  template <class It> inline void nth_element(It a, It m, It b) { sort(a, b); }'#10,
    '  template <class It, class C> inline bool is_sorted(It a, It b, C c)'#10'  {'#10'    if (a == b) return true;'#10'    It n = a;'#10'    for (++n; n != b; ++a, ++n) if (c(*n, *a)) return false;'#10'    return true;'#10'  }'#10,
    '  template <class It> inline bool is_sorted(It a, It b) { return is_sorted(a, b, less<typename iterator_traits<It>::value_type>()); }'#10#10'  // ---- recherche dichotomique ----'#10,
    '  template <class It, class T, class C> inline It lower_bound(It a, It b, const T& v, C c)'#10'  {'#10'    long n = std::distance(a, b);'#10,
    '    while (n > 0) { long h = n / 2; It m = a; std::advance(m, h); if (c(*m, v)) { a = ++m; n -= h + 1; } else n = h; }'#10'    return a;'#10'  }'#10,
    '  template <class It, class T> inline It lower_bound(It a, It b, const T& v)'#10'  {'#10'    long n = std::distance(a, b);'#10,
    '    while (n > 0) { long h = n / 2; It m = a; std::advance(m, h); if (*m < v) { a = ++m; n -= h + 1; } else n = h; }'#10'    return a;'#10'  }'#10,
    '  template <class It, class T, class C> inline It upper_bound(It a, It b, const T& v, C c)'#10'  {'#10'    long n = std::distance(a, b);'#10,
    '    while (n > 0) { long h = n / 2; It m = a; std::advance(m, h); if (!c(v, *m)) { a = ++m; n -= h + 1; } else n = h; }'#10'    return a;'#10'  }'#10,
    '  template <class It, class T> inline It upper_bound(It a, It b, const T& v)'#10'  {'#10'    long n = std::distance(a, b);'#10,
    '    while (n > 0) { long h = n / 2; It m = a; std::advance(m, h); if (!(v < *m)) { a = ++m; n -= h + 1; } else n = h; }'#10'    return a;'#10'  }'#10,
    '  template <class It, class T> inline bool binary_search(It a, It b, const T& v) { a = lower_bound(a, b, v); return a != b && !(v < *a); }'#10,
    '  template <class It, class T, class C> inline bool binary_search(It a, It b, const T& v, C c) { a = lower_bound(a, b, v, c); return a != b && !c(v, *a); }'#10,
    '  template <class It, class T> inline pair<It, It> equal_range(It a, It b, const T& v) { return pair<It, It>(lower_bound(a, b, v), upper_bound(a, b, v)); }'#10#10'  // ---- fusion et ensembles tries ----'#10,
    '  template <class A, class B, class O> inline O merge(A a, A ae, B b, B be, O o)'#10'  {'#10'    while (a != ae && b != be) { if (*b < *a) { *o = *b; ++b; } else { *o = *a; ++a; } ++o; }'#10,
    '    return copy(b, be, copy(a, ae, o));'#10'  }'#10'  template <class A, class B, class O, class C> inline O merge(A a, A ae, B b, B be, O o, C c)'#10'  {'#10,
    '    while (a != ae && b != be) { if (c(*b, *a)) { *o = *b; ++b; } else { *o = *a; ++a; } ++o; }'#10'    return copy(b, be, copy(a, ae, o));'#10'  }'#10,
    '  template <class It> inline void inplace_merge(It a, It m, It b) { stable_sort(a, b); }'#10'  template <class A, class B> inline bool includes(A a, A ae, B b, B be)'#10'  {'#10,
    '    for (; b != be; ++a) { if (a == ae || *b < *a) return false; if (!(*a < *b)) ++b; }'#10'    return true;'#10'  }'#10'  template <class A, class B, class O> inline O set_union(A a, A ae, B b, B be, O o)'#10'  {'#10,
    '    for (; a != ae; ++o) {'#10'      if (b == be) return copy(a, ae, o);'#10'      if (*b < *a) { *o = *b; ++b; }'#10'      else { *o = *a; if (!(*a < *b)) ++b; ++a; }'#10'    }'#10'    return copy(b, be, o);'#10'  }'#10,
    '  template <class A, class B, class O> inline O set_intersection(A a, A ae, B b, B be, O o)'#10'  {'#10'    while (a != ae && b != be) {'#10'      if (*a < *b) ++a;'#10,
    '      else { if (!(*b < *a)) { *o = *a; ++o; ++a; } ++b; }'#10'    }'#10'    return o;'#10'  }'#10'  template <class A, class B, class O> inline O set_difference(A a, A ae, B b, B be, O o)'#10'  {'#10'    while (a != ae) {'#10,
    '      if (b == be) return copy(a, ae, o);'#10'      if (*a < *b) { *o = *a; ++o; ++a; }'#10'      else { if (!(*b < *a)) ++a; ++b; }'#10'    }'#10'    return o;'#10'  }'#10,
    '  template <class A, class B, class O> inline O set_symmetric_difference(A a, A ae, B b, B be, O o)'#10'  {'#10'    while (a != ae) {'#10'      if (b == be) return copy(a, ae, o);'#10,
    '      if (*a < *b) { *o = *a; ++o; ++a; }'#10'      else { if (*b < *a) { *o = *b; ++o; } else ++a; ++b; }'#10'    }'#10'    return copy(b, be, o);'#10'  }'#10#10'  // ---- permutations ----'#10,
    '  template <class It, class C> inline bool next_permutation(It a, It b, C c)'#10'  {'#10'    if (a == b) return false;'#10'    It i = b;'#10'    if (a == --i) return false;'#10'    for (;;) {'#10'      It j = i;'#10,
    '      if (c(*--i, *j)) {'#10'        It k = b;'#10'        while (!c(*i, *--k)) {}'#10'        std::swap(*i, *k);'#10'        reverse(j, b);'#10'        return true;'#10'      }'#10,
    '      if (i == a) { reverse(a, b); return false; }'#10'    }'#10'  }'#10'  template <class It> inline bool next_permutation(It a, It b) { return next_permutation(a, b, less<typename iterator_traits<It>::value_typ',
    'e>()); }'#10'  template <class It, class C> inline bool prev_permutation(It a, It b, C c)'#10'  {'#10'    if (a == b) return false;'#10'    It i = b;'#10'    if (a == --i) return false;'#10'    for (;;) {'#10'      It j = i;'#10,
    '      if (c(*j, *--i)) {'#10'        It k = b;'#10'        while (!c(*--k, *i)) {}'#10'        std::swap(*i, *k);'#10'        reverse(j, b);'#10'        return true;'#10'      }'#10,
    '      if (i == a) { reverse(a, b); return false; }'#10'    }'#10'  }'#10'  template <class It> inline bool prev_permutation(It a, It b) { return prev_permutation(a, b, less<typename iterator_traits<It>::value_typ',
    'e>()); }'#10'  template <class It> inline void random_shuffle(It a, It b) { long n = b - a; for (long i = n - 1; i > 0; i--) std::swap(a[i], a[rand() % (i + 1)]); }'#10,
    '  template <class It, class G> inline void shuffle(It a, It b, G& g) { long n = b - a; for (long i = n - 1; i > 0; i--) std::swap(a[i], a[g() % (i + 1)]); }'#10'}'#10'#endif'#10'%%HEADER numeric'#10,
    '// <numeric> : accumulate, inner_product, partial_sum, iota, gcd, lcm...'#10'#ifndef __CPPC_NUMERIC'#10'#define __CPPC_NUMERIC'#10'#include <iterator>'#10'namespace std {'#10,
    '  template <class It, class T> inline T accumulate(It a, It b, T v) { for (; a != b; ++a) v = v + *a; return v; }'#10,
    '  template <class It, class T, class F> inline T accumulate(It a, It b, T v, F f) { for (; a != b; ++a) v = f(v, *a); return v; }'#10,
    '  template <class It, class It2, class T> inline T inner_product(It a, It b, It2 c, T v) { for (; a != b; ++a, ++c) v = v + *a * *c; return v; }'#10,
    '  template <class It, class It2, class T, class F, class G> inline T inner_product(It a, It b, It2 c, T v, F f, G g) { for (; a != b; ++a, ++c) v = f(v, g(*a, *c)); return v; }'#10,
    '  template <class It, class O> inline O partial_sum(It a, It b, O o)'#10'  {'#10'    if (a == b) return o;'#10'    typename iterator_traits<It>::value_type s = *a;'#10'    *o = s; ++o;'#10,
    '    while (++a != b) { s = s + *a; *o = s; ++o; }'#10'    return o;'#10'  }'#10'  template <class It, class O, class F> inline O partial_sum(It a, It b, O o, F f)'#10'  {'#10'    if (a == b) return o;'#10,
    '    typename iterator_traits<It>::value_type s = *a;'#10'    *o = s; ++o;'#10'    while (++a != b) { s = f(s, *a); *o = s; ++o; }'#10'    return o;'#10'  }'#10,
    '  template <class It, class O> inline O adjacent_difference(It a, It b, O o)'#10'  {'#10'    if (a == b) return o;'#10'    typename iterator_traits<It>::value_type p = *a;'#10'    *o = p; ++o;'#10,
    '    while (++a != b) { typename iterator_traits<It>::value_type v = *a; *o = v - p; ++o; p = v; }'#10'    return o;'#10'  }'#10,
    '  template <class It, class T> inline void iota(It a, It b, T v) { for (; a != b; ++a, ++v) *a = v; }'#10,
    '  template <class T> inline T gcd(T a, T b) { if (a < 0) a = -a; if (b < 0) b = -b; while (b) { T t = a % b; a = b; b = t; } return a; }'#10,
    '  template <class T> inline T lcm(T a, T b) { if (!a || !b) return 0; T g = gcd(a, b); T r = a / g * b; return r < 0 ? -r : r; }'#10,
    '  template <class It, class T> inline T reduce(It a, It b, T v) { return accumulate(a, b, v); }'#10'}'#10'#endif'#10'%%HEADER functional'#10'// <functional> : objets fonctions (plus, minus...), function<R(A...)>'#10,
    '// pour 0 a 3 arguments, bind1st/bind2nd, ref.'#10'#ifndef __CPPC_FUNCTIONAL'#10'#define __CPPC_FUNCTIONAL'#10'#include <utility>'#10'#include <stdexcept>'#10'namespace std {'#10,
    '  template <class T = void> struct plus { T operator()(const T& a, const T& b) const { return a + b; } };'#10,
    '  template <class T = void> struct minus { T operator()(const T& a, const T& b) const { return a - b; } };'#10,
    '  template <class T = void> struct multiplies { T operator()(const T& a, const T& b) const { return a * b; } };'#10,
    '  template <class T = void> struct divides { T operator()(const T& a, const T& b) const { return a / b; } };'#10,
    '  template <class T = void> struct modulus { T operator()(const T& a, const T& b) const { return a % b; } };'#10,
    '  template <class T = void> struct negate { T operator()(const T& a) const { return -a; } };'#10,
    '  template <class T = void> struct logical_and { bool operator()(const T& a, const T& b) const { return a && b; } };'#10,
    '  template <class T = void> struct logical_or { bool operator()(const T& a, const T& b) const { return a || b; } };'#10,
    '  template <class T = void> struct bit_and { T operator()(const T& a, const T& b) const { return a & b; } };'#10,
    '  template <class T = void> struct bit_or { T operator()(const T& a, const T& b) const { return a | b; } };'#10,
    '  template <class T = void> struct bit_xor { T operator()(const T& a, const T& b) const { return a ^ b; } };'#10'  class bad_function_call : public exception {'#10'  public:'#10,
    '    virtual const char* what() const { return "bad_function_call"; }'#10'  };'#10'  // enveloppe polymorphe : une classe de base abstraite par arite'#10,
    '  template <class R> struct __cppc_fb0 { virtual ~__cppc_fb0() {} virtual R call() = 0; virtual __cppc_fb0* clone() const = 0; };'#10,
    '  template <class R, class F> struct __cppc_fi0 : __cppc_fb0<R> { F f; __cppc_fi0(const F& x) : f(x) {} R call() { return f(); } __cppc_fb0<R>* clone() const { return new __cppc_fi0(f); } };'#10,
    '  template <class R, class A> struct __cppc_fb1 { virtual ~__cppc_fb1() {} virtual R call(A a) = 0; virtual __cppc_fb1* clone() const = 0; };'#10,
    '  template <class R, class A, class F> struct __cppc_fi1 : __cppc_fb1<R, A> { F f; __cppc_fi1(const F& x) : f(x) {} R call(A a) { return f(a); } __cppc_fb1<R, A>* clone() const { return new __cppc_fi1',
    '(f); } };'#10'  template <class R, class A, class B> struct __cppc_fb2 { virtual ~__cppc_fb2() {} virtual R call(A a, B b) = 0; virtual __cppc_fb2* clone() const = 0; };'#10,
    '  template <class R, class A, class B, class F> struct __cppc_fi2 : __cppc_fb2<R, A, B> { F f; __cppc_fi2(const F& x) : f(x) {} R call(A a, B b) { return f(a, b); } __cppc_fb2<R, A, B>* clone() const ',
    '{ return new __cppc_fi2(f); } };'#10'  template <class R, class A, class B, class C> struct __cppc_fb3 { virtual ~__cppc_fb3() {} virtual R call(A a, B b, C c) = 0; virtual __cppc_fb3* clone() const = 0; ',
    '};'#10'  template <class R, class A, class B, class C, class F> struct __cppc_fi3 : __cppc_fb3<R, A, B, C> { F f; __cppc_fi3(const F& x) : f(x) {} R call(A a, B b, C c) { return f(a, b, c); } __cppc_fb3<R',
    ', A, B, C>* clone() const { return new __cppc_fi3(f); } };'#10#10'  template <class Sig> class function;'#10'  template <class R> class function<R()> {'#10'    __cppc_fb0<R>* __f;'#10'  public:'#10,
    '    typedef R result_type;'#10'    function() : __f(0) {}'#10'    function(decltype(nullptr)) : __f(0) {}'#10'    template <class F> function(F f) : __f(new __cppc_fi0<R, F>(f)) {}'#10,
    '    function(const function& o) : __f(o.__f ? o.__f->clone() : 0) {}'#10'    function(function&& o) : __f(o.__f) { o.__f = 0; }'#10'    ~function() { delete __f; }'#10,
    '    function& operator=(const function& o) { if (this != &o) { delete __f; __f = o.__f ? o.__f->clone() : 0; } return *this; }'#10,
    '    function& operator=(function&& o) { if (this != &o) { delete __f; __f = o.__f; o.__f = 0; } return *this; }'#10'    function& operator=(decltype(nullptr)) { delete __f; __f = 0; return *this; }'#10,
    '    template <class F> function& operator=(F f) { delete __f; __f = new __cppc_fi0<R, F>(f); return *this; }'#10'    explicit operator bool() const { return __f != 0; }'#10,
    '    R operator()() const { if (!__f) throw bad_function_call(); return __f->call(); }'#10'    void swap(function& o) { __cppc_fb0<R>* t = __f; __f = o.__f; o.__f = t; }'#10'  };'#10,
    '  template <class R, class A> class function<R(A)> {'#10'    __cppc_fb1<R, A>* __f;'#10'  public:'#10'    typedef R result_type;'#10'    function() : __f(0) {}'#10'    function(decltype(nullptr)) : __f(0) {}'#10,
    '    template <class F> function(F f) : __f(new __cppc_fi1<R, A, F>(f)) {}'#10'    function(const function& o) : __f(o.__f ? o.__f->clone() : 0) {}'#10'    function(function&& o) : __f(o.__f) { o.__f = 0; }'#10,
    '    ~function() { delete __f; }'#10'    function& operator=(const function& o) { if (this != &o) { delete __f; __f = o.__f ? o.__f->clone() : 0; } return *this; }'#10,
    '    function& operator=(function&& o) { if (this != &o) { delete __f; __f = o.__f; o.__f = 0; } return *this; }'#10'    function& operator=(decltype(nullptr)) { delete __f; __f = 0; return *this; }'#10,
    '    template <class F> function& operator=(F f) { delete __f; __f = new __cppc_fi1<R, A, F>(f); return *this; }'#10'    explicit operator bool() const { return __f != 0; }'#10,
    '    R operator()(A a) const { if (!__f) throw bad_function_call(); return __f->call(a); }'#10'    void swap(function& o) { __cppc_fb1<R, A>* t = __f; __f = o.__f; o.__f = t; }'#10'  };'#10,
    '  template <class R, class A, class B> class function<R(A, B)> {'#10'    __cppc_fb2<R, A, B>* __f;'#10'  public:'#10'    typedef R result_type;'#10'    function() : __f(0) {}'#10,
    '    function(decltype(nullptr)) : __f(0) {}'#10'    template <class F> function(F f) : __f(new __cppc_fi2<R, A, B, F>(f)) {}'#10'    function(const function& o) : __f(o.__f ? o.__f->clone() : 0) {}'#10,
    '    function(function&& o) : __f(o.__f) { o.__f = 0; }'#10'    ~function() { delete __f; }'#10,
    '    function& operator=(const function& o) { if (this != &o) { delete __f; __f = o.__f ? o.__f->clone() : 0; } return *this; }'#10,
    '    function& operator=(function&& o) { if (this != &o) { delete __f; __f = o.__f; o.__f = 0; } return *this; }'#10'    function& operator=(decltype(nullptr)) { delete __f; __f = 0; return *this; }'#10,
    '    template <class F> function& operator=(F f) { delete __f; __f = new __cppc_fi2<R, A, B, F>(f); return *this; }'#10'    explicit operator bool() const { return __f != 0; }'#10,
    '    R operator()(A a, B b) const { if (!__f) throw bad_function_call(); return __f->call(a, b); }'#10'    void swap(function& o) { __cppc_fb2<R, A, B>* t = __f; __f = o.__f; o.__f = t; }'#10'  };'#10,
    '  template <class R, class A, class B, class C> class function<R(A, B, C)> {'#10'    __cppc_fb3<R, A, B, C>* __f;'#10'  public:'#10'    typedef R result_type;'#10'    function() : __f(0) {}'#10,
    '    function(decltype(nullptr)) : __f(0) {}'#10'    template <class F> function(F f) : __f(new __cppc_fi3<R, A, B, C, F>(f)) {}'#10'    function(const function& o) : __f(o.__f ? o.__f->clone() : 0) {}'#10,
    '    function(function&& o) : __f(o.__f) { o.__f = 0; }'#10'    ~function() { delete __f; }'#10,
    '    function& operator=(const function& o) { if (this != &o) { delete __f; __f = o.__f ? o.__f->clone() : 0; } return *this; }'#10'    explicit operator bool() const { return __f != 0; }'#10,
    '    R operator()(A a, B b, C c) const { if (!__f) throw bad_function_call(); return __f->call(a, b, c); }'#10'  };'#10'  template <class T> class reference_wrapper {'#10'    T* __p;'#10'  public:'#10'    typedef T type;'#10,
    '    reference_wrapper(T& r) : __p(&r) {}'#10'    operator T&() const { return *__p; }'#10'    T& get() const { return *__p; }'#10'  };'#10,
    '  template <class T> inline reference_wrapper<T> ref(T& r) { return reference_wrapper<T>(r); }'#10,
    '  template <class T> inline reference_wrapper<const T> cref(const T& r) { return reference_wrapper<const T>(r); }'#10,
    '  template <class F, class T> struct __cppc_bind1 { F f; T v; __cppc_bind1(F g, const T& x) : f(g), v(x) {} template <class A> auto operator()(const A& a) const -> decltype(f(v, a)) { return f(v, a); ',
    '} };'#10'  template <class F, class T> struct __cppc_bind2 { F f; T v; __cppc_bind2(F g, const T& x) : f(g), v(x) {} template <class A> auto operator()(const A& a) const -> decltype(f(a, v)) { return f(a,',
    ' v); } };'#10'  template <class F, class T> inline __cppc_bind1<F, T> bind1st(F f, const T& v) { return __cppc_bind1<F, T>(f, v); }'#10,
    '  template <class F, class T> inline __cppc_bind2<F, T> bind2nd(F f, const T& v) { return __cppc_bind2<F, T>(f, v); }'#10,
    '  template <class P> struct __cppc_not1 { P p; __cppc_not1(P q) : p(q) {} template <class A> bool operator()(const A& a) const { return !p(a); } };'#10,
    '  template <class P> inline __cppc_not1<P> not1(P p) { return __cppc_not1<P>(p); }'#10'}'#10'#endif'#10'%%HEADER memory'#10'// <memory> : unique_ptr, shared_ptr, weak_ptr, make_unique, make_shared'#10,
    '// (0 a 4 arguments), auto_ptr.'#10'#ifndef __CPPC_MEMORY'#10'#define __CPPC_MEMORY'#10'#include <utility>'#10'#include <new>'#10'#include <stdexcept>'#10'namespace std {'#10,
    '  template <class T> struct default_delete { void operator()(T* p) const { delete p; } };'#10'  template <class T> struct default_delete<T[]> { void operator()(T* p) const { delete[] p; } };'#10,
    '  template <class T, class D = default_delete<T> > class unique_ptr {'#10'    T* __p;'#10'    D __d;'#10'  public:'#10'    typedef T element_type;'#10'    typedef T* pointer;'#10'    unique_ptr() : __p(0) {}'#10,
    '    unique_ptr(decltype(nullptr)) : __p(0) {}'#10'    explicit unique_ptr(T* p) : __p(p) {}'#10'    unique_ptr(T* p, const D& d) : __p(p), __d(d) {}'#10,
    '    unique_ptr(unique_ptr&& o) : __p(o.__p), __d(o.__d) { o.__p = 0; }'#10'    template <class U> unique_ptr(unique_ptr<U>&& o) : __p(o.release()) {}'#10'    unique_ptr(const unique_ptr&) = delete;'#10,
    '    unique_ptr& operator=(const unique_ptr&) = delete;'#10'    ~unique_ptr() { if (__p) __d(__p); }'#10'    unique_ptr& operator=(unique_ptr&& o) { if (this != &o) reset(o.release()); return *this; }'#10,
    '    template <class U> unique_ptr& operator=(unique_ptr<U>&& o) { reset(o.release()); return *this; }'#10'    unique_ptr& operator=(decltype(nullptr)) { reset(); return *this; }'#10,
    '    T& operator*() const { return *__p; }'#10'    T* operator->() const { return __p; }'#10'    T* get() const { return __p; }'#10'    D& get_deleter() { return __d; }'#10,
    '    explicit operator bool() const { return __p != 0; }'#10'    T* release() { T* p = __p; __p = 0; return p; }'#10'    void reset(T* p = 0) { T* o = __p; __p = p; if (o) __d(o); }'#10,
    '    void swap(unique_ptr& o) { T* t = __p; __p = o.__p; o.__p = t; }'#10'  };'#10'  template <class T, class D> class unique_ptr<T[], D> {'#10'    T* __p;'#10'    D __d;'#10'  public:'#10'    typedef T element_type;'#10,
    '    unique_ptr() : __p(0) {}'#10'    unique_ptr(decltype(nullptr)) : __p(0) {}'#10'    explicit unique_ptr(T* p) : __p(p) {}'#10'    unique_ptr(unique_ptr&& o) : __p(o.__p) { o.__p = 0; }'#10,
    '    unique_ptr(const unique_ptr&) = delete;'#10'    unique_ptr& operator=(const unique_ptr&) = delete;'#10'    ~unique_ptr() { if (__p) __d(__p); }'#10,
    '    unique_ptr& operator=(unique_ptr&& o) { if (this != &o) reset(o.release()); return *this; }'#10'    T& operator[](size_t i) const { return __p[i]; }'#10'    T* get() const { return __p; }'#10,
    '    explicit operator bool() const { return __p != 0; }'#10'    T* release() { T* p = __p; __p = 0; return p; }'#10'    void reset(T* p = 0) { T* o = __p; __p = p; if (o) __d(o); }'#10'  };'#10,
    '  template <class T, class U> inline bool operator==(const unique_ptr<T>& a, const unique_ptr<U>& b) { return a.get() == b.get(); }'#10,
    '  template <class T, class U> inline bool operator!=(const unique_ptr<T>& a, const unique_ptr<U>& b) { return a.get() != b.get(); }'#10,
    '  template <class T> inline bool operator==(const unique_ptr<T>& a, decltype(nullptr)) { return !a; }'#10,
    '  template <class T> inline bool operator!=(const unique_ptr<T>& a, decltype(nullptr)) { return (bool)a; }'#10'  template <class T> inline unique_ptr<T> make_unique() { return unique_ptr<T>(new T()); }'#10,
    '  template <class T, class A1> inline unique_ptr<T> make_unique(A1&& a1) { return unique_ptr<T>(new T(std::forward<A1>(a1))); }'#10,
    '  template <class T, class A1, class A2> inline unique_ptr<T> make_unique(A1&& a1, A2&& a2) { return unique_ptr<T>(new T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '  template <class T, class A1, class A2, class A3> inline unique_ptr<T> make_unique(A1&& a1, A2&& a2, A3&& a3) { return unique_ptr<T>(new T(std::forward<A1>(a1), std::forward<A2>(a2), std::forward<A3>',
    '(a3))); }'#10'  template <class T, class A1, class A2, class A3, class A4> inline unique_ptr<T> make_unique(A1&& a1, A2&& a2, A3&& a3, A4&& a4) { return unique_ptr<T>(new T(std::forward<A1>(a1), std::forw',
    'ard<A2>(a2), std::forward<A3>(a3), std::forward<A4>(a4))); }'#10#10'  // bloc de controle : compteurs et destruction de l''objet'#10'  struct __cppc_cb {'#10'    long __use, __weak;'#10,
    '    __cppc_cb() : __use(1), __weak(1) {}'#10'    virtual ~__cppc_cb() {}'#10'    virtual void __dispose() = 0;'#10'    void __add() { __use++; }'#10'    void __rel() { if (--__use == 0) { __dispose(); __wrel(); } }'#10,
    '    void __wrel() { if (--__weak == 0) delete this; }'#10'  };'#10'  template <class T> struct __cppc_cbp : __cppc_cb { T* p; __cppc_cbp(T* q) : p(q) {} void __dispose() { delete p; } };'#10,
    '  template <class T, class D> struct __cppc_cbd : __cppc_cb { T* p; D d; __cppc_cbd(T* q, D e) : p(q), d(e) {} void __dispose() { d(p); } };'#10,
    '  class bad_weak_ptr : public exception { public: virtual const char* what() const { return "bad_weak_ptr"; } };'#10'  template <class T> class weak_ptr;'#10'  template <class T> class shared_ptr {'#10'  public:'#10,
    '    T* __p;'#10'    __cppc_cb* __c;'#10'    typedef T element_type;'#10'    shared_ptr() : __p(0), __c(0) {}'#10'    shared_ptr(decltype(nullptr)) : __p(0), __c(0) {}'#10,
    '    template <class U> explicit shared_ptr(U* p) : __p(p), __c(new __cppc_cbp<U>(p)) {}'#10'    template <class U, class D> shared_ptr(U* p, D d) : __p(p), __c(new __cppc_cbd<U, D>(p, d)) {}'#10,
    '    shared_ptr(const shared_ptr& o) : __p(o.__p), __c(o.__c) { if (__c) __c->__add(); }'#10'    template <class U> shared_ptr(const shared_ptr<U>& o) : __p(o.__p), __c(o.__c) { if (__c) __c->__add(); }'#10,
    '    shared_ptr(shared_ptr&& o) : __p(o.__p), __c(o.__c) { o.__p = 0; o.__c = 0; }'#10'    template <class U> shared_ptr(shared_ptr<U>&& o) : __p(o.__p), __c(o.__c) { o.__p = 0; o.__c = 0; }'#10,
    '    template <class U> shared_ptr(unique_ptr<U>&& o) : __p(o.get()), __c(0) { U* q = o.release(); if (q) __c = new __cppc_cbp<U>(q); }'#10,
    '    template <class U> shared_ptr(const shared_ptr<U>& o, T* p) : __p(p), __c(o.__c) { if (__c) __c->__add(); }'#10'    explicit shared_ptr(const weak_ptr<T>& w);'#10,
    '    ~shared_ptr() { if (__c) __c->__rel(); }'#10'    shared_ptr& operator=(const shared_ptr& o) { shared_ptr t(o); swap(t); return *this; }'#10,
    '    template <class U> shared_ptr& operator=(const shared_ptr<U>& o) { shared_ptr t(o); swap(t); return *this; }'#10,
    '    shared_ptr& operator=(shared_ptr&& o) { shared_ptr t(std::move(o)); swap(t); return *this; }'#10,
    '    void swap(shared_ptr& o) { T* p = __p; __p = o.__p; o.__p = p; __cppc_cb* c = __c; __c = o.__c; o.__c = c; }'#10'    void reset() { shared_ptr t; swap(t); }'#10,
    '    template <class U> void reset(U* p) { shared_ptr t(p); swap(t); }'#10'    T& operator*() const { return *__p; }'#10'    T* operator->() const { return __p; }'#10'    T* get() const { return __p; }'#10,
    '    long use_count() const { return __c ? __c->__use : 0; }'#10'    bool unique() const { return use_count() == 1; }'#10'    explicit operator bool() const { return __p != 0; }'#10,
    '    template <class U> bool owner_before(const shared_ptr<U>& o) const { return __c < o.__c; }'#10'  };'#10'  template <class T> class weak_ptr {'#10'  public:'#10'    T* __p;'#10'    __cppc_cb* __c;'#10,
    '    weak_ptr() : __p(0), __c(0) {}'#10'    template <class U> weak_ptr(const shared_ptr<U>& s) : __p(s.__p), __c(s.__c) { if (__c) __c->__weak++; }'#10,
    '    weak_ptr(const weak_ptr& o) : __p(o.__p), __c(o.__c) { if (__c) __c->__weak++; }'#10'    ~weak_ptr() { if (__c) __c->__wrel(); }'#10,
    '    weak_ptr& operator=(const weak_ptr& o) { if (o.__c) o.__c->__weak++; if (__c) __c->__wrel(); __p = o.__p; __c = o.__c; return *this; }'#10,
    '    template <class U> weak_ptr& operator=(const shared_ptr<U>& s) { if (s.__c) s.__c->__weak++; if (__c) __c->__wrel(); __p = s.__p; __c = s.__c; return *this; }'#10,
    '    long use_count() const { return __c ? __c->__use : 0; }'#10'    bool expired() const { return use_count() == 0; }'#10,
    '    shared_ptr<T> lock() const { if (expired()) return shared_ptr<T>(); shared_ptr<T> r; r.__p = __p; r.__c = __c; __c->__add(); return r; }'#10,
    '    void reset() { if (__c) __c->__wrel(); __p = 0; __c = 0; }'#10'  };'#10'  template <class T> shared_ptr<T>::shared_ptr(const weak_ptr<T>& w) : __p(w.__p), __c(w.__c)'#10'  {'#10,
    '    if (!__c || __c->__use == 0) throw bad_weak_ptr();'#10'    __c->__add();'#10'  }'#10,
    '  template <class T, class U> inline bool operator==(const shared_ptr<T>& a, const shared_ptr<U>& b) { return a.get() == b.get(); }'#10,
    '  template <class T, class U> inline bool operator!=(const shared_ptr<T>& a, const shared_ptr<U>& b) { return a.get() != b.get(); }'#10,
    '  template <class T, class U> inline bool operator<(const shared_ptr<T>& a, const shared_ptr<U>& b) { return a.get() < b.get(); }'#10,
    '  template <class T> inline bool operator==(const shared_ptr<T>& a, decltype(nullptr)) { return !a; }'#10,
    '  template <class T> inline bool operator!=(const shared_ptr<T>& a, decltype(nullptr)) { return (bool)a; }'#10'  template <class T> inline shared_ptr<T> make_shared() { return shared_ptr<T>(new T()); }'#10,
    '  template <class T, class A1> inline shared_ptr<T> make_shared(A1&& a1) { return shared_ptr<T>(new T(std::forward<A1>(a1))); }'#10,
    '  template <class T, class A1, class A2> inline shared_ptr<T> make_shared(A1&& a1, A2&& a2) { return shared_ptr<T>(new T(std::forward<A1>(a1), std::forward<A2>(a2))); }'#10,
    '  template <class T, class A1, class A2, class A3> inline shared_ptr<T> make_shared(A1&& a1, A2&& a2, A3&& a3) { return shared_ptr<T>(new T(std::forward<A1>(a1), std::forward<A2>(a2), std::forward<A3>',
    '(a3))); }'#10'  template <class T, class A1, class A2, class A3, class A4> inline shared_ptr<T> make_shared(A1&& a1, A2&& a2, A3&& a3, A4&& a4) { return shared_ptr<T>(new T(std::forward<A1>(a1), std::forw',
    'ard<A2>(a2), std::forward<A3>(a3), std::forward<A4>(a4))); }'#10'  template <class T, class U> inline shared_ptr<T> static_pointer_cast(const shared_ptr<U>& s) { return shared_ptr<T>(s, static_cast<T*>(s.',
    'get())); }'#10'  template <class T, class U> inline shared_ptr<T> dynamic_pointer_cast(const shared_ptr<U>& s)'#10'  {'#10'    T* p = dynamic_cast<T*>(s.get());'#10'    if (!p) return shared_ptr<T>();'#10,
    '    return shared_ptr<T>(s, p);'#10'  }'#10'  template <class T> class enable_shared_from_this {};'#10'  template <class T> class auto_ptr {'#10'    T* __p;'#10'  public:'#10'    explicit auto_ptr(T* p = 0) : __p(p) {}'#10,
    '    auto_ptr(auto_ptr& o) : __p(o.release()) {}'#10'    ~auto_ptr() { delete __p; }'#10'    auto_ptr& operator=(auto_ptr& o) { reset(o.release()); return *this; }'#10'    T& operator*() const { return *__p; }'#10,
    '    T* operator->() const { return __p; }'#10'    T* get() const { return __p; }'#10'    T* release() { T* p = __p; __p = 0; return p; }'#10'    void reset(T* p = 0) { if (p != __p) { delete __p; __p = p; } }'#10,
    '  };'#10'  template <class T> inline T* addressof(T& r) { return &r; }'#10'}'#10'#endif'#10'%%HEADER limits'#10'// <limits> : numeric_limits pour les types arithmetiques'#10'#ifndef __CPPC_LIMITS'#10'#define __CPPC_LIMITS'#10,
    '#include <cmath>'#10'namespace std {'#10'  template <class T> struct numeric_limits {'#10'    static const bool is_specialized = false;'#10'    static T min() { return T(); }'#10'    static T max() { return T(); }'#10,
    '    static T lowest() { return T(); }'#10'  };'#10'  template <class T, long long Lo, unsigned long long Hi, bool S, int D> struct __cppc_ilim {'#10'    static const bool is_specialized = true;'#10,
    '    static const bool is_signed = S;'#10'    static const bool is_integer = true;'#10'    static const bool is_exact = true;'#10'    static const bool has_infinity = false;'#10,
    '    static const bool has_quiet_NaN = false;'#10'    static const bool is_bounded = true;'#10'    static const bool is_modulo = !S;'#10'    static const int digits = D;'#10,
    '    static const int digits10 = D * 301 / 1000;'#10'    static const int radix = 2;'#10'    static T min() { return (T)Lo; }'#10'    static T max() { return (T)Hi; }'#10'    static T lowest() { return (T)Lo; }'#10,
    '    static T epsilon() { return 0; }'#10'    static T round_error() { return 0; }'#10'  };'#10'  template <> struct numeric_limits<bool> : __cppc_ilim<bool, 0, 1, false, 1> {};'#10,
    '  template <> struct numeric_limits<char> : __cppc_ilim<char, -128, 127, true, 7> {};'#10'  template <> struct numeric_limits<signed char> : __cppc_ilim<signed char, -128, 127, true, 7> {};'#10,
    '  template <> struct numeric_limits<unsigned char> : __cppc_ilim<unsigned char, 0, 255, false, 8> {};'#10'  template <> struct numeric_limits<short> : __cppc_ilim<short, -32768, 32767, true, 15> {};'#10,
    '  template <> struct numeric_limits<unsigned short> : __cppc_ilim<unsigned short, 0, 65535, false, 16> {};'#10,
    '  template <> struct numeric_limits<int> : __cppc_ilim<int, -2147483647LL - 1, 2147483647ULL, true, 31> {};'#10,
    '  template <> struct numeric_limits<unsigned int> : __cppc_ilim<unsigned int, 0, 4294967295ULL, false, 32> {};'#10,
    '  template <> struct numeric_limits<long> : __cppc_ilim<long, -2147483647LL - 1, 2147483647ULL, true, 31> {};'#10,
    '  template <> struct numeric_limits<unsigned long> : __cppc_ilim<unsigned long, 0, 4294967295ULL, false, 32> {};'#10,
    '  template <> struct numeric_limits<long long> : __cppc_ilim<long long, -9223372036854775807LL - 1, 9223372036854775807ULL, true, 63> {};'#10,
    '  template <> struct numeric_limits<unsigned long long> : __cppc_ilim<unsigned long long, 0, 18446744073709551615ULL, false, 64> {};'#10'  template <> struct numeric_limits<double> {'#10,
    '    static const bool is_specialized = true;'#10'    static const bool is_signed = true;'#10'    static const bool is_integer = false;'#10'    static const bool is_exact = false;'#10,
    '    static const bool has_infinity = true;'#10'    static const bool has_quiet_NaN = true;'#10'    static const bool is_bounded = true;'#10'    static const int digits = 53;'#10'    static const int digits10 = 15;'#10,
    '    static const int max_digits10 = 17;'#10'    static const int radix = 2;'#10'    static const int min_exponent10 = -307;'#10'    static const int max_exponent10 = 308;'#10,
    '    static double min() { return 2.2250738585072014e-308; }'#10'    static double max() { return 1.7976931348623157e308; }'#10'    static double lowest() { return -1.7976931348623157e308; }'#10,
    '    static double epsilon() { return 2.220446049250313e-16; }'#10'    static double round_error() { return 0.5; }'#10'    static double infinity() { return __cppc_inf(); }'#10,
    '    static double quiet_NaN() { return __cppc_nan(); }'#10'    static double denorm_min() { return 4.9406564584124654e-324; }'#10'  };'#10,
    '  template <> struct numeric_limits<long double> : numeric_limits<double> {};'#10'  template <> struct numeric_limits<float> {'#10'    static const bool is_specialized = true;'#10,
    '    static const bool is_signed = true;'#10'    static const bool is_integer = false;'#10'    static const bool is_exact = false;'#10'    static const bool has_infinity = true;'#10,
    '    static const bool has_quiet_NaN = true;'#10'    static const bool is_bounded = true;'#10'    static const int digits = 24;'#10'    static const int digits10 = 6;'#10'    static const int max_digits10 = 9;'#10,
    '    static const int radix = 2;'#10'    static float min() { return 1.17549435e-38f; }'#10'    static float max() { return 3.40282347e38f; }'#10'    static float lowest() { return -3.40282347e38f; }'#10,
    '    static float epsilon() { return 1.19209290e-7f; }'#10'    static float round_error() { return 0.5f; }'#10'    static float infinity() { return (float)__cppc_inf(); }'#10,
    '    static float quiet_NaN() { return (float)__cppc_nan(); }'#10'  };'#10'}'#10'#endif'#10'%%HEADER array'#10'// <array> : tableau de taille fixe'#10'#ifndef __CPPC_ARRAY'#10'#define __CPPC_ARRAY'#10'#include <iterator>'#10,
    '#include <stdexcept>'#10'namespace std {'#10'  template <class T, size_t N> struct array {'#10'    typedef T value_type;'#10'    typedef size_t size_type;'#10'    typedef long difference_type;'#10'    typedef T& reference;'#10,
    '    typedef const T& const_reference;'#10'    typedef T* iterator;'#10'    typedef const T* const_iterator;'#10'    typedef std::reverse_iterator<T*> reverse_iterator;'#10,
    '    typedef std::reverse_iterator<const T*> const_reverse_iterator;'#10'    T __a[N ? N : 1];'#10'    T& operator[](size_t i) { return __a[i]; }'#10'    const T& operator[](size_t i) const { return __a[i]; }'#10,
    '    T& at(size_t i) { if (i >= N) throw out_of_range("array::at : indice hors limites"); return __a[i]; }'#10,
    '    const T& at(size_t i) const { if (i >= N) throw out_of_range("array::at : indice hors limites"); return __a[i]; }'#10'    T& front() { return __a[0]; }'#10'    const T& front() const { return __a[0]; }'#10,
    '    T& back() { return __a[N - 1]; }'#10'    const T& back() const { return __a[N - 1]; }'#10'    T* data() { return __a; }'#10'    const T* data() const { return __a; }'#10'    iterator begin() { return __a; }'#10,
    '    const_iterator begin() const { return __a; }'#10'    iterator end() { return __a + N; }'#10'    const_iterator end() const { return __a + N; }'#10'    const_iterator cbegin() const { return __a; }'#10,
    '    const_iterator cend() const { return __a + N; }'#10'    reverse_iterator rbegin() { return reverse_iterator(__a + N); }'#10'    reverse_iterator rend() { return reverse_iterator(__a); }'#10,
    '    bool empty() const { return N == 0; }'#10'    size_t size() const { return N; }'#10'    size_t max_size() const { return N; }'#10'    void fill(const T& v) { for (size_t i = 0; i < N; i++) __a[i] = v; }'#10,
    '    void swap(array& o) { for (size_t i = 0; i < N; i++) std::swap(__a[i], o.__a[i]); }'#10'  };'#10,
    '  template <class T, size_t N> inline bool operator==(const array<T, N>& a, const array<T, N>& b) { for (size_t i = 0; i < N; i++) if (!(a[i] == b[i])) return false; return true; }'#10,
    '  template <class T, size_t N> inline bool operator!=(const array<T, N>& a, const array<T, N>& b) { return !(a == b); }'#10,
    '  template <class T, size_t N> inline bool operator<(const array<T, N>& a, const array<T, N>& b)'#10'  {'#10,
    '    for (size_t i = 0; i < N; i++) { if (a[i] < b[i]) return true; if (b[i] < a[i]) return false; }'#10'    return false;'#10'  }'#10'}'#10'#endif'#10
  );
{ ==================================================================== }
{ Partie 2 - Lexeur et preprocesseur C++                               }
{ ==================================================================== }
{ Le lexeur decoupe un fichier (ou un en-tete de la bibliotheque       }
{ integree) en une liste chainee de jetons de pretraitement (TPPTok) : }
{ chaque jeton garde sa graphie (pour # et ##), sa position et deux    }
{ drapeaux : debut de ligne (directives) et espace avant. Le           }
{ preprocesseur suit l'algorithme classique des "hidesets" : une macro }
{ n'est pas developpee de nouveau dans son propre developpement ; les  }
{ arguments sont developpes avant substitution sauf autour de # et ##. }
{ Les directives (#include, #define, #if...) sont traitees au fil de   }
{ la liste. Le resultat d'une unite de compilation est ensuite range   }
{ dans les tableaux TokK, TokN, TokLn, TokCl, TokF (mots reserves      }
{ reconnus, chaines adjacentes concatenees).                           }
{ Les mots reserves sont les premiers noms (1..KW_COUNT) ; le jeton    }
{ d'un mot reserve vaut KW_FIRST + numero.                             }
{ ==================================================================== }

Const
  T_EOF = 0; T_ID = 1; T_INT = 2; T_FLT = 3; T_CHR = 4; T_STR = 5;
  T_LPAR = 10; T_RPAR = 11; T_LBRK = 12; T_RBRK = 13; T_LBRC = 14; T_RBRC = 15;
  T_SEMI = 16; T_COMMA = 17; T_COLON = 18; T_SCOPE = 19; T_DOT = 20; T_ARROW = 21;
  T_ELLIP = 22; T_QUEST = 23; T_PLUS = 24; T_MINUS = 25; T_STAR = 26; T_SLASH = 27;
  T_PCT = 28; T_AMP = 29; T_BAR = 30; T_CARET = 31; T_TILDE = 32; T_NOT = 33;
  T_ASSIGN = 34; T_LT = 35; T_GT = 36; T_LE = 37; T_GE = 38; T_EQ = 39; T_NE = 40;
  T_ANDAND = 41; T_OROR = 42; T_SHL = 43; T_SHR = 44; T_INC = 45; T_DEC = 46;
  T_ADDA = 47; T_SUBA = 48; T_MULA = 49; T_DIVA = 50; T_MODA = 51; T_ANDA = 52;
  T_ORA = 53; T_XORA = 54; T_SHLA = 55; T_SHRA = 56; T_DOTSTAR = 57; T_ARROWSTAR = 58;
  T_HASH = 59; T_HASHHASH = 60; T_OTHER = 61;
  T_LAST_PUNCT = 61;

  PUNCT_TXT : Array[T_LPAR..T_LAST_PUNCT] Of String[3] = (
    '(', ')', '[', ']', '{', '}', ';', ',', ':', '::', '.', '->', '...', '?',
    '+', '-', '*', '/', '%', '&', '|', '^', '~', '!', '=', '<', '>', '<=', '>=',
    '==', '!=', '&&', '||', '<<', '>>', '++', '--', '+=', '-=', '*=', '/=', '%=',
    '&=', '|=', '^=', '<<=', '>>=', '.*', '->*', '#', '##', '?');

  KW_COUNT = 74;
  KW_FIRST = 100;
  KW_NAMES : Array[1..KW_COUNT] Of String[16] = (
    'alignas', 'alignof', 'asm', 'auto', 'bool', 'break', 'case', 'catch',
    'char', 'char16_t', 'char32_t', 'class', 'const', 'constexpr', 'const_cast',
    'continue', 'decltype', 'default', 'delete', 'do', 'double', 'dynamic_cast',
    'else', 'enum', 'explicit', 'export', 'extern', 'false', 'float', 'for',
    'friend', 'goto', 'if', 'inline', 'int', 'long', 'mutable', 'namespace',
    'new', 'noexcept', 'nullptr', 'operator', 'private', 'protected', 'public',
    'register', 'reinterpret_cast', 'return', 'short', 'signed', 'sizeof',
    'static', 'static_assert', 'static_cast', 'struct', 'switch', 'template',
    'this', 'thread_local', 'throw', 'true', 'try', 'typedef', 'typeid',
    'typename', 'union', 'unsigned', 'using', 'virtual', 'void', 'volatile',
    'wchar_t', 'while', '__int64');

  K_ALIGNAS = 101; K_ALIGNOF = 102; K_ASM = 103; K_AUTO = 104; K_BOOL = 105;
  K_BREAK = 106; K_CASE = 107; K_CATCH = 108; K_CHAR = 109; K_CHAR16 = 110;
  K_CHAR32 = 111; K_CLASS = 112; K_CONST = 113; K_CONSTEXPR = 114;
  K_CONST_CAST = 115; K_CONTINUE = 116; K_DECLTYPE = 117; K_DEFAULT = 118;
  K_DELETE = 119; K_DO = 120; K_DOUBLE = 121; K_DYNAMIC_CAST = 122; K_ELSE = 123;
  K_ENUM = 124; K_EXPLICIT = 125; K_EXPORT = 126; K_EXTERN = 127; K_FALSE = 128;
  K_FLOAT = 129; K_FOR = 130; K_FRIEND = 131; K_GOTO = 132; K_IF = 133;
  K_INLINE = 134; K_INT = 135; K_LONG = 136; K_MUTABLE = 137; K_NAMESPACE = 138;
  K_NEW = 139; K_NOEXCEPT = 140; K_NULLPTR = 141; K_OPERATOR = 142;
  K_PRIVATE = 143; K_PROTECTED = 144; K_PUBLIC = 145; K_REGISTER = 146;
  K_REINTERPRET_CAST = 147; K_RETURN = 148; K_SHORT = 149; K_SIGNED = 150;
  K_SIZEOF = 151; K_STATIC = 152; K_STATIC_ASSERT = 153; K_STATIC_CAST = 154;
  K_STRUCT = 155; K_SWITCH = 156; K_TEMPLATE = 157; K_THIS = 158;
  K_THREAD_LOCAL = 159; K_THROW = 160; K_TRUE = 161; K_TRY = 162; K_TYPEDEF = 163;
  K_TYPEID = 164; K_TYPENAME = 165; K_UNION = 166; K_UNSIGNED = 167; K_USING = 168;
  K_VIRTUAL = 169; K_VOID = 170; K_VOLATILE = 171; K_WCHAR = 172; K_WHILE = 173;
  K_INT64 = 174;

  { drapeaux des jetons }
  TF_BOL = 1; TF_SPACE = 2;
  { sous-types des litteraux (TokF Shr 8) }
  LT_INT = 0; LT_UINT = 1; LT_LONG = 2; LT_ULONG = 3; LT_LLONG = 4; LT_ULLONG = 5;
  LT_DOUBLE = 0; LT_FLOAT = 1; LT_LDOUBLE = 2;
  LT_CHAR = 0; LT_MCHAR = 1; LT_WCHAR = 2; LT_CHAR16 = 3; LT_CHAR32 = 4;
  LT_NARROW = 0; LT_WIDE = 1;

Type
  PHide = ^THide;
  THide = Record
    Name : LongInt;
    Next : PHide;
  End;

  PPTok = ^TPPTok;
  TPPTok = Record
    K, N, Ln, Cl, F : LongInt;
    Sp, SpLen : LongInt;      { graphie dans TextPool }
    Hs : PHide;
    Next : PPTok;
  End;

  PMacro = ^TMacro;
  TMacro = Record
    Name : LongInt;
    IsFunc, Variadic : Boolean;
    NPar : LongInt;
    Par : Array[0..31] Of LongInt;
    Body : PPTok;
    Builtin : LongInt;        { 1 __FILE__, 2 __LINE__, 3 __DATE__, 4 __TIME__, 5 __COUNTER__ }
  End;

Var
  { jetons de toutes les unites (apres pretraitement) }
  TokK, TokN, TokLn, TokCl, TokF : PLongArr;
  TokCnt, TokCap : LongInt;
  { litteraux numeriques }
  IntPool : ^TInt64Arr;
  IntCnt, IntCap : LongInt;
  DblPool : ^TDblArr;
  DblCnt, DblCap : LongInt;
  { graphies }
  TextPool : TBuf;
  { macros }
  MacTab : PPtrArr;
  MacCap : LongInt;
  CounterVal : LongInt;
  { noms utiles }
  NmDefined, NmInclude, NmDefine, NmUndef, NmIfdef, NmIfndef, NmIf, NmElif,
  NmElse, NmEndif, NmError, NmWarning, NmPragma, NmLine, NmOnce, NmVaArgs,
  NmHasInclude, NmIncludeNext, NmVaOpt : LongInt;
  NmAnd, NmOr, NmNot, NmNotEq, NmBitAnd, NmBitOr, NmXor, NmCompl, NmAndEq,
  NmOrEq, NmXorEq : LongInt;
  PpFile : LongInt;           { fichier en cours (pour __FILE__) }
  PpTU : LongInt;             { unite en cours }
  PpDateStr, PpTimeStr : String[20];

Function TokName(K : LongInt) : String;
Begin
  If (K >= T_LPAR) And (K <= T_LAST_PUNCT) Then TokName := PUNCT_TXT[K]
  Else If (K > KW_FIRST) And (K <= KW_FIRST + KW_COUNT) Then TokName := KW_NAMES[K - KW_FIRST]
  Else
    Case K Of
      T_EOF : TokName := 'fin du fichier';
      T_ID : TokName := 'identificateur';
      T_INT, T_FLT : TokName := 'nombre';
      T_CHR : TokName := 'caract' + #138 + 're';
      T_STR : TokName := 'cha' + #140 + 'ne';
    Else TokName := '?';
    End;
End;

Procedure TokGrow;
Var C1, C2, C3, C4, C5 : LongInt;
Begin
  If TokCnt + 1 < TokCap Then Exit;
  C1 := TokCap; C2 := TokCap; C3 := TokCap; C4 := TokCap; C5 := TokCap;
  Grow(Pointer(TokK), C1, TokCnt + 2, 4);
  Grow(Pointer(TokN), C2, TokCnt + 2, 4);
  Grow(Pointer(TokLn), C3, TokCnt + 2, 4);
  Grow(Pointer(TokCl), C4, TokCnt + 2, 4);
  Grow(Pointer(TokF), C5, TokCnt + 2, 4);
  TokCap := C1;
End;

Function IntAdd(V : Int64) : LongInt;
Begin
  If IntCnt + 1 >= IntCap Then Grow(Pointer(IntPool), IntCap, IntCnt + 2, 8);
  IntPool^[IntCnt] := V;
  IntAdd := IntCnt;
  Inc(IntCnt);
End;

Function DblAdd(V : Double) : LongInt;
Begin
  If DblCnt + 1 >= DblCap Then Grow(Pointer(DblPool), DblCap, DblCnt + 2, 8);
  DblPool^[DblCnt] := V;
  DblAdd := DblCnt;
  Inc(DblCnt);
End;

Procedure LexInitNames;
Var I : LongInt;
Begin
  For I := 1 To KW_COUNT Do
    If NameId(KW_NAMES[I]) <> I Then Fatal('mots r' + #130 + 'serv' + #130 + 's');
  NmDefined := NameId('defined'); NmInclude := NameId('include');
  NmDefine := NameId('define'); NmUndef := NameId('undef');
  NmIfdef := NameId('ifdef'); NmIfndef := NameId('ifndef');
  NmIf := K_IF - KW_FIRST; NmElif := NameId('elif'); NmElse := K_ELSE - KW_FIRST;
  NmEndif := NameId('endif'); NmError := NameId('error'); NmWarning := NameId('warning');
  NmPragma := NameId('pragma'); NmLine := NameId('line'); NmOnce := NameId('once');
  NmVaArgs := NameId('__VA_ARGS__'); NmHasInclude := NameId('__has_include');
  NmIncludeNext := NameId('include_next'); NmVaOpt := NameId('__VA_OPT__');
  NmAnd := NameId('and'); NmOr := NameId('or'); NmNot := NameId('not');
  NmNotEq := NameId('not_eq'); NmBitAnd := NameId('bitand'); NmBitOr := NameId('bitor');
  NmXor := NameId('xor'); NmCompl := NameId('compl'); NmAndEq := NameId('and_eq');
  NmOrEq := NameId('or_eq'); NmXorEq := NameId('xor_eq');
End;

{ ---------------- jetons de pretraitement ---------------- }

Function NewPPTok(K : LongInt) : PPTok;
Var T : PPTok;
Begin
  New(T);
  FillChar(T^, SizeOf(TPPTok), 0);
  T^.K := K;
  NewPPTok := T;
End;

Function CopyPPTok(S : PPTok) : PPTok;
Var T : PPTok;
Begin
  New(T);
  T^ := S^;
  T^.Next := Nil;
  CopyPPTok := T;
End;

Function SpellOf(T : PPTok) : String;
Var R : String; I, N : LongInt;
Begin
  N := T^.SpLen;
  If N > 250 Then N := 250;
  R := '';
  For I := 0 To N - 1 Do R := R + Chr(TextPool.P^[T^.Sp + I]);
  SpellOf := R;
End;

Procedure SetSpell(T : PPTok; Const S : String);
Begin
  T^.Sp := TextPool.Len;
  T^.SpLen := Length(S);
  BufStr(TextPool, S);
End;

Function PPEOF(T : PPTok) : Boolean;
Begin
  PPEOF := T^.K = T_EOF;
End;

{ ---------------- lexeur ---------------- }

Var
  LxB : PByteArr;
  LxPos, LxEnd, LxLine, LxLineStart, LxFile : LongInt;
  LxBOL, LxSpace : Boolean;

Function LxCh(Ofs : LongInt) : LongInt;
Begin
  If LxPos + Ofs < LxEnd Then LxCh := LxB^[LxPos + Ofs] Else LxCh := 0;
End;

Procedure LxErrAt(P : LongInt; Const Msg : String);
Begin
  ErrorAt(LxLine, (LxFile Shl 16) Or (P - LxLineStart + 1), Msg);
End;

Function IsIdStart(C : LongInt) : Boolean;
Begin
  IsIdStart := ((C >= Ord('a')) And (C <= Ord('z'))) Or ((C >= Ord('A')) And (C <= Ord('Z'))) Or
    (C = Ord('_')) Or (C = Ord('$')) Or (C >= 128);
End;

Function IsIdChar(C : LongInt) : Boolean;
Begin
  IsIdChar := IsIdStart(C) Or ((C >= Ord('0')) And (C <= Ord('9')));
End;

Function IsDigitC(C : LongInt) : Boolean;
Begin
  IsDigitC := (C >= Ord('0')) And (C <= Ord('9'));
End;

Function HexVal(C : LongInt) : LongInt;
Begin
  If (C >= Ord('0')) And (C <= Ord('9')) Then HexVal := C - Ord('0')
  Else If (C >= Ord('a')) And (C <= Ord('f')) Then HexVal := C - Ord('a') + 10
  Else If (C >= Ord('A')) And (C <= Ord('F')) Then HexVal := C - Ord('A') + 10
  Else HexVal := -1;
End;

{ saute les blancs, commentaires et continuations ; met a jour LxBOL/LxSpace }
Procedure LxSkip;
Var C : LongInt;
Begin
  While LxPos < LxEnd Do
  Begin
    C := LxB^[LxPos];
    If C = 10 Then
    Begin
      Inc(LxPos); Inc(LxLine); LxLineStart := LxPos;
      LxBOL := True; LxSpace := False;
    End
    Else If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 11) Or (C = 26) Then
    Begin
      Inc(LxPos); LxSpace := True;
    End
    Else If (C = Ord('\')) And ((LxCh(1) = 10) Or ((LxCh(1) = 13) And (LxCh(2) = 10))) Then
    Begin
      If LxCh(1) = 13 Then Inc(LxPos);
      Inc(LxPos, 2); Inc(LxLine); LxLineStart := LxPos;
      LxSpace := True;
    End
    Else If (C = Ord('/')) And (LxCh(1) = Ord('/')) Then
    Begin
      While (LxPos < LxEnd) And (LxB^[LxPos] <> 10) Do
      Begin
        { commentaire // continue par \ }
        If (LxB^[LxPos] = Ord('\')) And (LxCh(1) = 10) Then
        Begin
          Inc(LxPos); Inc(LxLine); LxLineStart := LxPos + 1;
        End;
        Inc(LxPos);
      End;
      LxSpace := True;
    End
    Else If (C = Ord('/')) And (LxCh(1) = Ord('*')) Then
    Begin
      Inc(LxPos, 2);
      While (LxPos < LxEnd) And Not ((LxB^[LxPos] = Ord('*')) And (LxCh(1) = Ord('/'))) Do
      Begin
        If LxB^[LxPos] = 10 Then Begin Inc(LxLine); LxLineStart := LxPos + 1; End;
        Inc(LxPos);
      End;
      If LxPos >= LxEnd Then LxErrAt(LxPos, 'commentaire non termin' + #130)
      Else Inc(LxPos, 2);
      LxSpace := True;
    End
    Else Exit;
  End;
End;

{ sequence d'echappement apres \ : rend la valeur }
Function LxEscape : LongInt;
Var C, V, N : LongInt;
Begin
  C := LxCh(0);
  Inc(LxPos);
  Case Chr(C) Of
    'n' : LxEscape := 10;
    't' : LxEscape := 9;
    'r' : LxEscape := 13;
    'a' : LxEscape := 7;
    'b' : LxEscape := 8;
    'f' : LxEscape := 12;
    'v' : LxEscape := 11;
    'e' : LxEscape := 27;
    '0'..'7' :
      Begin
        V := C - Ord('0'); N := 1;
        While (N < 3) And (LxCh(0) >= Ord('0')) And (LxCh(0) <= Ord('7')) Do
        Begin
          V := V * 8 + LxCh(0) - Ord('0'); Inc(LxPos); Inc(N);
        End;
        LxEscape := V;
      End;
    'x' :
      Begin
        V := 0; N := 0;
        While HexVal(LxCh(0)) >= 0 Do
        Begin
          V := (V * 16 + HexVal(LxCh(0))) And $FFFF; Inc(LxPos); Inc(N);
        End;
        If N = 0 Then LxErrAt(LxPos, 'chiffre hexad' + #130 + 'cimal attendu apr' + #138 + 's \x');
        LxEscape := V;
      End;
    'u', 'U' :
      Begin
        V := 0;
        If C = Ord('u') Then N := 4 Else N := 8;
        While (N > 0) And (HexVal(LxCh(0)) >= 0) Do
        Begin
          V := V * 16 + HexVal(LxCh(0)); Inc(LxPos); Dec(N);
        End;
        LxEscape := V;
      End;
  Else
    LxEscape := C;
  End;
End;

{ nombre : entier ou reel }
Procedure LxNumber(T : PPTok);
Var S : String; Start, C, I, Base, Sfx, D : LongInt; IsF, Uns, Ovf : Boolean;
    V : Int64; UV : Int64; X : Double; NL : LongInt; HexF : Boolean; M : Double; E, ESign : LongInt;
Begin
  Start := LxPos;
  S := '';
  IsF := False;
  HexF := False;
  If (LxCh(0) = Ord('0')) And ((LxCh(1) = Ord('x')) Or (LxCh(1) = Ord('X'))) Then HexF := True;
  While LxPos < LxEnd Do
  Begin
    C := LxCh(0);
    If IsIdChar(C) Or (C = Ord('.')) Then
    Begin
      If (C = Ord('.')) Then IsF := True;
      If Not HexF And ((C = Ord('e')) Or (C = Ord('E'))) And ((LxCh(1) = Ord('+')) Or (LxCh(1) = Ord('-'))) Then
      Begin
        IsF := True;
        If Length(S) < 250 Then S := S + Chr(C);
        Inc(LxPos);
        C := LxCh(0);
      End
      Else If HexF And ((C = Ord('p')) Or (C = Ord('P'))) Then
      Begin
        IsF := True;
        If (LxCh(1) = Ord('+')) Or (LxCh(1) = Ord('-')) Then
        Begin
          If Length(S) < 250 Then S := S + Chr(C);
          Inc(LxPos);
          C := LxCh(0);
        End;
      End;
      If Length(S) < 250 Then S := S + Chr(C);
      Inc(LxPos);
    End
    Else If (C = 39) And IsIdChar(LxCh(1)) Then Inc(LxPos)    { separateur C++14 }
    Else Break;
  End;
  T^.Sp := TextPool.Len; T^.SpLen := LxPos - Start;
  For I := Start To LxPos - 1 Do BufB(TextPool, LxB^[I]);
  If Not HexF Then
  Begin
    For I := 1 To Length(S) Do
      If ((S[I] = 'e') Or (S[I] = 'E')) Then IsF := True;
  End;
  If IsF Then
  Begin
    T^.K := T_FLT;
    NL := Length(S);
    Sfx := LT_DOUBLE;
    If (NL > 0) And ((S[NL] = 'f') Or (S[NL] = 'F')) And Not HexF Then Begin Sfx := LT_FLOAT; Dec(NL); End
    Else If (NL > 0) And ((S[NL] = 'l') Or (S[NL] = 'L')) Then Begin Sfx := LT_LDOUBLE; Dec(NL); End
    Else If HexF And (NL > 0) And ((S[NL] = 'f') Or (S[NL] = 'F')) Then Begin Sfx := LT_FLOAT; Dec(NL); End;
    S := Copy(S, 1, NL);
    X := 0;
    If HexF Then
    Begin
      { reel hexadecimal 0x1.8p3 }
      M := 0; E := 0; I := 3; D := 0;
      While (I <= Length(S)) And (S[I] <> 'p') And (S[I] <> 'P') Do
      Begin
        If S[I] = '.' Then D := 1
        Else Begin M := M * 16 + HexVal(Ord(S[I])); If D > 0 Then E := E - 4; End;
        Inc(I);
      End;
      If I <= Length(S) Then
      Begin
        Inc(I); ESign := 1; C := 0;
        If (I <= Length(S)) And (S[I] = '-') Then Begin ESign := -1; Inc(I); End
        Else If (I <= Length(S)) And (S[I] = '+') Then Inc(I);
        While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do Begin C := C * 10 + Ord(S[I]) - 48; Inc(I); End;
        E := E + ESign * C;
      End;
      X := M;
      While E > 0 Do Begin X := X * 2; Dec(E); End;
      While E < 0 Do Begin X := X / 2; Inc(E); End;
    End
    Else If Not StrToDbl(S, X) Then LxErrAt(Start, 'nombre r' + #130 + 'el trop grand');
    If Sfx = LT_FLOAT Then
    Begin
      If (X > 3.4028235E38) Or (X < -3.4028235E38) Then LxErrAt(Start, 'nombre r' + #130 + 'el trop grand pour float');
    End;
    T^.N := DblAdd(X);
    T^.F := T^.F Or (Sfx Shl 8);
    Exit;
  End;
  T^.K := T_INT;
  { entier : base, chiffres, suffixe }
  I := 1; Base := 10;
  If (Length(S) >= 2) And (S[1] = '0') And ((S[2] = 'x') Or (S[2] = 'X')) Then Begin Base := 16; I := 3; End
  Else If (Length(S) >= 2) And (S[1] = '0') And ((S[2] = 'b') Or (S[2] = 'B')) Then Begin Base := 2; I := 3; End
  Else If (Length(S) >= 1) And (S[1] = '0') Then Base := 8;
  V := 0; Ovf := False;
  While I <= Length(S) Do
  Begin
    D := HexVal(Ord(S[I]));
    If (D < 0) Or (D >= Base) Then Break;
    UV := V;
    If Base = 10 Then
    Begin
      If (V > (Int64($7FFFFFFFFFFFFFFF) Div 5)) Then Ovf := True;
      V := V * 10 + D;
    End
    Else
    Begin
      If (Base = 16) And ((V Shr 60) <> 0) Then Ovf := True;
      If (Base = 8) And ((V Shr 61) <> 0) Then Ovf := True;
      If (Base = 2) And ((V Shr 63) <> 0) Then Ovf := True;
      V := V * Base + D;
    End;
    Inc(I);
  End;
  If Ovf Then LxErrAt(Start, 'constante enti' + #138 + 're trop grande');
  { suffixe }
  Uns := False; NL := 0;
  While I <= Length(S) Do
  Begin
    Case S[I] Of
      'u', 'U' : Uns := True;
      'l', 'L' : Inc(NL);
      'i', 'I' : ;   { i64 (Microsoft) }
      '6', '4' : NL := 2;
    Else
      LxErrAt(Start, 'suffixe de nombre incorrect : ' + S);
      Break;
    End;
    Inc(I);
  End;
  { type selon la valeur }
  If NL >= 2 Then
  Begin
    If Uns Or ((Base <> 10) And (V < 0)) Then Sfx := LT_ULLONG Else Sfx := LT_LLONG;
  End
  Else
  Begin
    If Uns Then
    Begin
      If (V >= 0) And (V <= $FFFFFFFF) Then
      Begin
        If NL = 1 Then Sfx := LT_ULONG Else Sfx := LT_UINT;
      End
      Else Sfx := LT_ULLONG;
    End
    Else If (V >= 0) And (V <= $7FFFFFFF) Then
    Begin
      If NL = 1 Then Sfx := LT_LONG Else Sfx := LT_INT;
    End
    Else If (Base <> 10) And (V >= 0) And (V <= $FFFFFFFF) Then
    Begin
      If NL = 1 Then Sfx := LT_ULONG Else Sfx := LT_UINT;
    End
    Else If (Base <> 10) And (V < 0) Then Sfx := LT_ULLONG
    Else Sfx := LT_LLONG;
  End;
  T^.N := IntAdd(V);
  T^.F := T^.F Or (Sfx Shl 8);
End;

{ chaine ou caractere ; Pfx : 0 aucun, 1 L, 2 u, 3 U, 4 u8 }
Procedure LxQuoted(T : PPTok; Pfx, Start : LongInt);
Var Q, C, V, N, I : LongInt; Raw : Boolean; Delim : String; DL, K : LongInt; Ok : Boolean;
Begin
  Raw := False;
  If LxCh(0) = Ord('R') Then Begin Raw := True; Inc(LxPos); End;
  Q := LxCh(0);
  Inc(LxPos);
  SCurLen := 0;
  N := 0; V := 0;
  If Raw Then
  Begin
    { R"delim( ... )delim" }
    Delim := '';
    While (LxPos < LxEnd) And (LxCh(0) <> Ord('(')) And (Length(Delim) < 16) Do
    Begin
      Delim := Delim + Chr(LxCh(0)); Inc(LxPos);
    End;
    Inc(LxPos);
    DL := Length(Delim);
    While LxPos < LxEnd Do
    Begin
      C := LxCh(0);
      If C = Ord(')') Then
      Begin
        Ok := True;
        For K := 1 To DL Do If LxCh(K) <> Ord(Delim[K]) Then Ok := False;
        If Ok And (LxCh(DL + 1) = Ord('"')) Then Begin Inc(LxPos, DL + 2); Break; End;
      End;
      If C = 10 Then Begin Inc(LxLine); LxLineStart := LxPos + 1; End;
      If C <> 13 Then
        If SCurLen < 8190 Then Begin SCur[SCurLen] := C; Inc(SCurLen); End;
      Inc(LxPos);
    End;
  End
  Else
  While True Do
  Begin
    If LxPos >= LxEnd Then Begin LxErrAt(Start, 'cha' + #140 + 'ne non termin' + #130 + 'e'); Break; End;
    C := LxCh(0);
    If (C = 10) Then Begin LxErrAt(Start, 'cha' + #140 + 'ne ou caract' + #138 + 're non termin' + #130); Break; End;
    If C = Q Then Begin Inc(LxPos); Break; End;
    If C = Ord('\') Then
    Begin
      Inc(LxPos);
      If LxCh(0) = 10 Then Begin Inc(LxPos); Inc(LxLine); LxLineStart := LxPos; Continue; End;
      C := LxEscape;
      If (C > 255) And ((Pfx = 0) Or (Pfx = 4)) And (Q = Ord('"')) Then
      Begin
        { \u en UTF-8 dans une chaine etroite }
        If C < $800 Then
        Begin
          If SCurLen < 8190 Then Begin SCur[SCurLen] := $C0 Or (C Shr 6); Inc(SCurLen); End;
          C := $80 Or (C And $3F);
        End
        Else
        Begin
          If SCurLen < 8189 Then
          Begin
            SCur[SCurLen] := $E0 Or ((C Shr 12) And 15); Inc(SCurLen);
            SCur[SCurLen] := $80 Or ((C Shr 6) And $3F); Inc(SCurLen);
          End;
          C := $80 Or (C And $3F);
        End;
      End;
    End
    Else Inc(LxPos);
    If Q = 39 Then
    Begin
      Inc(N);
      If (Pfx = 0) Or (Pfx = 4) Then V := (V Shl 8) Or (C And $FF) Else V := C;
    End
    Else
    Begin
      If (Pfx = 1) Or (Pfx = 2) Or (Pfx = 3) Then
      Begin
        If SCurLen < 8189 Then
        Begin
          SCur[SCurLen] := C And $FF; SCur[SCurLen + 1] := (C Shr 8) And $FF; Inc(SCurLen, 2);
        End;
      End
      Else If SCurLen < 8190 Then Begin SCur[SCurLen] := C And $FF; Inc(SCurLen); End;
    End;
  End;
  T^.Sp := TextPool.Len; T^.SpLen := LxPos - Start;
  For I := Start To LxPos - 1 Do BufB(TextPool, LxB^[I]);
  If Q = 39 Then
  Begin
    T^.K := T_CHR;
    If N = 0 Then LxErrAt(Start, 'caract' + #138 + 're vide');
    If (Pfx = 0) Or (Pfx = 4) Then
    Begin
      If N > 1 Then T^.F := T^.F Or (LT_MCHAR Shl 8)
      Else If V > 127 Then V := V - 256;     { char signe }
    End
    Else If Pfx = 1 Then T^.F := T^.F Or (LT_WCHAR Shl 8)
    Else If Pfx = 2 Then T^.F := T^.F Or (LT_CHAR16 Shl 8)
    Else T^.F := T^.F Or (LT_CHAR32 Shl 8);
    T^.N := IntAdd(V);
  End
  Else
  Begin
    T^.K := T_STR;
    If (Pfx = 1) Or (Pfx = 2) Or (Pfx = 3) Then T^.F := T^.F Or (LT_WIDE Shl 8);
    T^.N := SLitAdd;
  End;
End;

Function PunctAt : LongInt;
Var C, C1, C2 : LongInt;
Begin
  C := LxCh(0); C1 := LxCh(1); C2 := LxCh(2);
  PunctAt := 0;
  Case Chr(C) Of
    '(' : PunctAt := T_LPAR;
    ')' : PunctAt := T_RPAR;
    '[' : PunctAt := T_LBRK;
    ']' : PunctAt := T_RBRK;
    '{' : PunctAt := T_LBRC;
    '}' : PunctAt := T_RBRC;
    ';' : PunctAt := T_SEMI;
    ',' : PunctAt := T_COMMA;
    '?' : PunctAt := T_QUEST;
    '~' : PunctAt := T_TILDE;
    ':' : If C1 = Ord(':') Then PunctAt := T_SCOPE Else PunctAt := T_COLON;
    '.' : If (C1 = Ord('.')) And (C2 = Ord('.')) Then PunctAt := T_ELLIP
          Else If C1 = Ord('*') Then PunctAt := T_DOTSTAR Else PunctAt := T_DOT;
    '-' : If C1 = Ord('>') Then Begin If C2 = Ord('*') Then PunctAt := T_ARROWSTAR Else PunctAt := T_ARROW; End
          Else If C1 = Ord('-') Then PunctAt := T_DEC Else If C1 = Ord('=') Then PunctAt := T_SUBA Else PunctAt := T_MINUS;
    '+' : If C1 = Ord('+') Then PunctAt := T_INC Else If C1 = Ord('=') Then PunctAt := T_ADDA Else PunctAt := T_PLUS;
    '*' : If C1 = Ord('=') Then PunctAt := T_MULA Else PunctAt := T_STAR;
    '/' : If C1 = Ord('=') Then PunctAt := T_DIVA Else PunctAt := T_SLASH;
    '%' : If C1 = Ord('=') Then PunctAt := T_MODA Else PunctAt := T_PCT;
    '&' : If C1 = Ord('&') Then PunctAt := T_ANDAND Else If C1 = Ord('=') Then PunctAt := T_ANDA Else PunctAt := T_AMP;
    '|' : If C1 = Ord('|') Then PunctAt := T_OROR Else If C1 = Ord('=') Then PunctAt := T_ORA Else PunctAt := T_BAR;
    '^' : If C1 = Ord('=') Then PunctAt := T_XORA Else PunctAt := T_CARET;
    '!' : If C1 = Ord('=') Then PunctAt := T_NE Else PunctAt := T_NOT;
    '=' : If C1 = Ord('=') Then PunctAt := T_EQ Else PunctAt := T_ASSIGN;
    '<' : If C1 = Ord('<') Then Begin If C2 = Ord('=') Then PunctAt := T_SHLA Else PunctAt := T_SHL; End
          Else If C1 = Ord('=') Then PunctAt := T_LE Else PunctAt := T_LT;
    '>' : If C1 = Ord('>') Then Begin If C2 = Ord('=') Then PunctAt := T_SHRA Else PunctAt := T_SHR; End
          Else If C1 = Ord('=') Then PunctAt := T_GE Else PunctAt := T_GT;
    '#' : If C1 = Ord('#') Then PunctAt := T_HASHHASH Else PunctAt := T_HASH;
  End;
End;

{ decoupe B[Start..Stop[ en jetons ; Line : premiere ligne }
Function LexBuffer(B : PByteArr; Start, Stop, Line, FileNo : LongInt) : PPTok;
Var Head, Cur, T : PPTok; C, K, S, Pfx : LongInt; Id : String;
Begin
  LxB := B; LxPos := Start; LxEnd := Stop; LxLine := Line; LxLineStart := Start; LxFile := FileNo;
  LxBOL := True; LxSpace := False;
  Head := NewPPTok(T_EOF); Cur := Head;
  While True Do
  Begin
    LxSkip;
    T := NewPPTok(T_EOF);
    T^.Ln := LxLine;
    T^.Cl := (FileNo Shl 16) Or (LxPos - LxLineStart + 1);
    If LxBOL Then T^.F := T^.F Or TF_BOL;
    If LxSpace Then T^.F := T^.F Or TF_SPACE;
    LxBOL := False; LxSpace := False;
    Cur^.Next := T; Cur := T;
    If LxPos >= LxEnd Then Break;
    C := LxCh(0);
    S := LxPos;
    { prefixes des chaines et caracteres }
    Pfx := -1;
    If (C = Ord('L')) And ((LxCh(1) = 34) Or (LxCh(1) = 39)) Then Pfx := 1
    Else If (C = Ord('u')) And (LxCh(1) = Ord('8')) And (LxCh(2) = 34) Then Pfx := 4
    Else If (C = Ord('u')) And ((LxCh(1) = 34) Or (LxCh(1) = 39)) Then Pfx := 2
    Else If (C = Ord('U')) And ((LxCh(1) = 34) Or (LxCh(1) = 39)) Then Pfx := 3
    Else If (C = Ord('R')) And (LxCh(1) = 34) Then Pfx := 0
    Else If ((C = Ord('L')) Or (C = Ord('u')) Or (C = Ord('U'))) And (LxCh(1) = Ord('R')) And (LxCh(2) = 34) Then
    Begin
      If C = Ord('L') Then Pfx := 1 Else If C = Ord('u') Then Pfx := 2 Else Pfx := 3;
    End;
    If Pfx >= 0 Then
    Begin
      If (C = Ord('R')) And (Pfx = 0) Then
      Else If Pfx = 4 Then Inc(LxPos, 2)
      Else Inc(LxPos);
      LxQuoted(T, Pfx, S);
      Continue;
    End;
    If (C = 34) Or (C = 39) Then
    Begin
      LxQuoted(T, 0, S);
      Continue;
    End;
    If IsDigitC(C) Or ((C = Ord('.')) And IsDigitC(LxCh(1))) Then
    Begin
      LxNumber(T);
      Continue;
    End;
    If IsIdStart(C) Then
    Begin
      Id := '';
      While (LxPos < LxEnd) And IsIdChar(LxB^[LxPos]) Do
      Begin
        If Length(Id) < 250 Then Id := Id + Chr(LxB^[LxPos]);
        Inc(LxPos);
      End;
      T^.K := T_ID;
      T^.N := NameId(Id);
      T^.Sp := TextPool.Len; T^.SpLen := LxPos - S;
      For K := S To LxPos - 1 Do BufB(TextPool, LxB^[K]);
      Continue;
    End;
    K := PunctAt;
    If K = 0 Then
    Begin
      T^.K := T_OTHER;
      Inc(LxPos);
    End
    Else
    Begin
      T^.K := K;
      Inc(LxPos, Length(PUNCT_TXT[K]));
    End;
    T^.Sp := TextPool.Len; T^.SpLen := LxPos - S;
    For K := S To LxPos - 1 Do BufB(TextPool, LxB^[K]);
  End;
  LexBuffer := Head^.Next;
  Dispose(Head);
End;

{ ---------------- hidesets ---------------- }

Function NewHide(Name : LongInt) : PHide;
Var H : PHide;
Begin
  New(H);
  H^.Name := Name; H^.Next := Nil;
  NewHide := H;
End;

Function HideHas(H : PHide; Name : LongInt) : Boolean;
Begin
  HideHas := False;
  While H <> Nil Do
  Begin
    If H^.Name = Name Then Begin HideHas := True; Exit; End;
    H := H^.Next;
  End;
End;

Function HideUnion(A, B : PHide) : PHide;
Var Head : THide; Cur, H : PHide;
Begin
  Head.Next := Nil; Cur := @Head;
  While A <> Nil Do
  Begin
    H := NewHide(A^.Name); Cur^.Next := H; Cur := H;
    A := A^.Next;
  End;
  Cur^.Next := B;
  HideUnion := Head.Next;
End;

Function HideInter(A, B : PHide) : PHide;
Var Head : THide; Cur, H : PHide;
Begin
  Head.Next := Nil; Cur := @Head;
  While A <> Nil Do
  Begin
    If HideHas(B, A^.Name) Then Begin H := NewHide(A^.Name); Cur^.Next := H; Cur := H; End;
    A := A^.Next;
  End;
  HideInter := Head.Next;
End;

{ copie la liste (jusqu'a EOF exclu) avec le hideset H ajoute ; position Ln/Cl }
Function AddHideset(T : PPTok; H : PHide; Ln, Cl : LongInt) : PPTok;
Var Head : TPPTok; Cur, N : PPTok;
Begin
  Head.Next := Nil; Cur := @Head;
  While (T <> Nil) And (T^.K <> T_EOF) Do
  Begin
    N := CopyPPTok(T);
    N^.Hs := HideUnion(N^.Hs, H);
    If Ln > 0 Then Begin N^.Ln := Ln; N^.Cl := Cl; End;
    Cur^.Next := N; Cur := N;
    T := T^.Next;
  End;
  AddHideset := Head.Next;
End;

{ A (liste sans EOF, peut etre Nil) suivie de B }
Function AppendTok(A, B : PPTok) : PPTok;
Var Head : TPPTok; Cur : PPTok;
Begin
  If A = Nil Then Begin AppendTok := B; Exit; End;
  Head.Next := A; Cur := A;
  While (Cur^.Next <> Nil) And (Cur^.Next^.K <> T_EOF) Do Cur := Cur^.Next;
  { A ne contient pas d'EOF : son dernier jeton pointe sur Nil }
  Cur := A;
  While Cur^.Next <> Nil Do Cur := Cur^.Next;
  Cur^.Next := B;
  AppendTok := Head.Next;
End;

{ ---------------- macros ---------------- }

Function FindMacro(Name : LongInt) : PMacro;
Begin
  If (Name <= 0) Or (Name >= MacCap) Then Begin FindMacro := Nil; Exit; End;
  FindMacro := PMacro(MacTab^[Name]);
End;

Procedure SetMacro(Name : LongInt; M : PMacro);
Var I : LongInt;
Begin
  If Name >= MacCap Then
  Begin
    I := MacCap;
    Grow(Pointer(MacTab), MacCap, Name + 256, SizeOf(Pointer));
    While I < MacCap Do Begin MacTab^[I] := Nil; Inc(I); End;
  End;
  MacTab^[Name] := M;
End;

Procedure ClearMacros;
Var I : LongInt;
Begin
  For I := 0 To MacCap - 1 Do MacTab^[I] := Nil;
End;

{ definit une macro objet a partir d'un texte (macros predefinies, /D) }
Procedure DefineText(Const Nm, Val : String);
Var M : PMacro; B : TBuf; I : LongInt; T, P : PPTok;
Begin
  New(M);
  FillChar(M^, SizeOf(TMacro), 0);
  M^.Name := NameId(Nm);
  BufInit(B);
  BufStr(B, Val);
  BufB(B, 10);
  T := LexBuffer(B.P, 0, B.Len, 1, 0);
  { retirer l'EOF final : remplacer par Nil }
  If T^.K = T_EOF Then M^.Body := Nil
  Else
  Begin
    M^.Body := T;
    P := T;
    While (P^.Next <> Nil) And (P^.Next^.K <> T_EOF) Do P := P^.Next;
    P^.Next := Nil;
  End;
  If M^.Body <> Nil Then M^.Body^.F := M^.Body^.F And Not TF_BOL;
  SetMacro(M^.Name, M);
  I := 0;
End;

Procedure DefineBuiltin(Const Nm : String; Kind : LongInt);
Var M : PMacro;
Begin
  New(M);
  FillChar(M^, SizeOf(TMacro), 0);
  M^.Name := NameId(Nm);
  M^.Builtin := Kind;
  SetMacro(M^.Name, M);
End;

{ ---------------- inclusions : fichiers et en-tetes integres ---------------- }

Const
  MAX_HDR = 120;
  MAX_ONCE = 400;

Var
  { en-tetes integres : noms (minuscules) -> segment du texte de la bibliotheque }
  HdrCnt : LongInt;
  HdrName : Array[1..MAX_HDR] Of String[40];
  HdrStart, HdrStop, HdrLine, HdrLineEnd : Array[1..MAX_HDR] Of LongInt;
  LibText : TBuf;              { texte de la bibliotheque (fichier 0) }
  OnceCnt : LongInt;
  OnceKey : Array[1..MAX_ONCE] Of String[127];
  { sources lus (chemin -> tampon) }
  SrcBuf : Array[0..MAX_FILES] Of TBuf;
  SrcLoaded : Array[0..MAX_FILES] Of Boolean;
  IncDepth : LongInt;
  CmdFiles : LongInt;          { fichiers de la ligne de commande }
  PpOnly : Boolean;

Function OnceHas(Const K : String) : Boolean;
Var I : LongInt;
Begin
  OnceHas := False;
  For I := 1 To OnceCnt Do If OnceKey[I] = K Then Begin OnceHas := True; Exit; End;
End;

Procedure OnceAdd(Const K : String);
Begin
  If OnceHas(K) Then Exit;
  If OnceCnt < MAX_ONCE Then Begin Inc(OnceCnt); OnceKey[OnceCnt] := K; End;
End;

Function FindHdr(Const Nm : String) : LongInt;
Var I : LongInt; L : String;
Begin
  L := LoStr(Nm);
  FindHdr := 0;
  For I := 1 To HdrCnt Do If HdrName[I] = L Then Begin FindHdr := I; Exit; End;
End;

{ numero de fichier d'un chemin (lu une seule fois) }
Function FileNoOf(Const Path : String) : LongInt;
Var I : LongInt; U : String;
Begin
  U := UpStr(Path);
  For I := 1 To SrcCnt Do
    If UpStr(SrcName[I]) = U Then Begin FileNoOf := I; Exit; End;
  If SrcCnt >= MAX_FILES Then Begin ErrorNoPos('trop de fichiers'); FileNoOf := 0; Exit; End;
  Inc(SrcCnt);
  SrcName[SrcCnt] := Path;
  SrcLoaded[SrcCnt] := False;
  FileNoOf := SrcCnt;
End;

Function LoadSrc(F : LongInt) : Boolean;
Begin
  If Not SrcLoaded[F] Then
  Begin
    If Not LoadFile(SrcName[F], SrcBuf[F]) Then Begin LoadSrc := False; Exit; End;
    SrcLoaded[F] := True;
    SrcLines[F] := BufLines(SrcBuf[F]);
  End;
  LoadSrc := True;
End;

{ jetons d'un fichier source (EOF final) }
Function LexSrcFile(F : LongInt) : PPTok;
Var B : PByteArr; N : LongInt;
Begin
  B := SrcBuf[F].P;
  N := SrcBuf[F].Len;
  { BOM UTF-8 }
  If (N >= 3) And (B^[0] = $EF) And (B^[1] = $BB) And (B^[2] = $BF) Then
    LexSrcFile := LexBuffer(B, 3, N, 1, F)
  Else
    LexSrcFile := LexBuffer(B, 0, N, 1, F);
End;

{ ---------------- pretraitement ---------------- }

Const
  MAX_COND = 64;

Var
  CondN : LongInt;
  CondKind : Array[1..MAX_COND] Of LongInt;     { 1 then, 2 elif, 3 else }
  CondInc : Array[1..MAX_COND] Of Boolean;      { une branche a ete prise }
  CondTok : Array[1..MAX_COND] Of PPTok;

Function IsHash(T : PPTok) : Boolean;
Begin
  IsHash := (T^.K = T_HASH) And ((T^.F And TF_BOL) <> 0);
End;

Function PPIsId(T : PPTok; Nm : LongInt) : Boolean;
Begin
  PPIsId := (T^.K = T_ID) And (T^.N = Nm);
End;

Procedure PPErr(T : PPTok; Const Msg : String);
Begin
  ErrorAt(T^.Ln, T^.Cl, Msg);
End;

Procedure PPWarn(T : PPTok; Const Msg : String);
Begin
  WarnAt(T^.Ln, T^.Cl, Msg);
End;

{ saute jusqu'au debut de la ligne suivante }
Function SkipLine(T : PPTok) : PPTok;
Begin
  While (T^.K <> T_EOF) And ((T^.F And TF_BOL) = 0) Do T := T^.Next;
  SkipLine := T;
End;

{ copie les jetons de la ligne (jusqu'a BOL) ; Rest : la suite }
Function CopyLine(Var Rest : PPTok; T : PPTok) : PPTok;
Var Head : TPPTok; Cur, N : PPTok;
Begin
  Head.Next := Nil; Cur := @Head;
  While (T^.K <> T_EOF) And ((T^.F And TF_BOL) = 0) Do
  Begin
    N := CopyPPTok(T);
    Cur^.Next := N; Cur := N;
    T := T^.Next;
  End;
  N := NewPPTok(T_EOF);
  N^.Ln := T^.Ln; N^.Cl := T^.Cl;
  Cur^.Next := N;
  Rest := T;
  CopyLine := Head.Next;
End;

{ saute un bloc conditionnel jusqu'au #elif/#else/#endif correspondant }
Function SkipCondIncl(T : PPTok) : PPTok;
Var Depth : LongInt;
Begin
  Depth := 0;
  While T^.K <> T_EOF Do
  Begin
    If IsHash(T) Then
    Begin
      If PPIsId(T^.Next, NmIf) Or PPIsId(T^.Next, NmIfdef) Or PPIsId(T^.Next, NmIfndef) Then
      Begin
        Inc(Depth);
        T := SkipLine(T^.Next);
        Continue;
      End;
      If PPIsId(T^.Next, NmEndif) Then
      Begin
        If Depth = 0 Then Break;
        Dec(Depth);
        T := SkipLine(T^.Next);
        Continue;
      End;
      If (Depth = 0) And (PPIsId(T^.Next, NmElif) Or PPIsId(T^.Next, NmElse)) Then Break;
    End;
    T := T^.Next;
  End;
  SkipCondIncl := T;
End;

Function ExpandList(T : PPTok) : PPTok; Forward;
Function Preprocess2(T : PPTok) : PPTok; Forward;

{ ---- expressions de #if ---- }

Var
  PeT : PPTok;

Function PeVal(T : PPTok) : Int64;
Begin
  If T^.K = T_INT Then PeVal := IntPool^[T^.N]
  Else If T^.K = T_CHR Then PeVal := IntPool^[T^.N]
  Else PeVal := 0;
End;

Function PeCond : Int64; Forward;

Function PePrimary : Int64;
Var V : Int64;
Begin
  PePrimary := 0;
  Case PeT^.K Of
    T_LPAR :
      Begin
        PeT := PeT^.Next;
        V := PeCond;
        If PeT^.K = T_RPAR Then PeT := PeT^.Next Else PPErr(PeT, ''')'' attendu dans #if');
        PePrimary := V;
      End;
    T_INT, T_CHR : Begin PePrimary := PeVal(PeT); PeT := PeT^.Next; End;
    T_PLUS : Begin PeT := PeT^.Next; PePrimary := PePrimary; End;
    T_MINUS : Begin PeT := PeT^.Next; PePrimary := -PePrimary; End;
    T_NOT : Begin PeT := PeT^.Next; If PePrimary = 0 Then PePrimary := 1 Else PePrimary := 0; End;
    T_TILDE : Begin PeT := PeT^.Next; PePrimary := Not PePrimary; End;
    T_ID : Begin PeT := PeT^.Next; PePrimary := 0; End;
  Else
    If PeT^.K = K_TRUE Then Begin PeT := PeT^.Next; PePrimary := 1; End
    Else If PeT^.K = K_FALSE Then Begin PeT := PeT^.Next; PePrimary := 0; End
    Else
    Begin
      PPErr(PeT, 'expression incorrecte dans #if');
      If PeT^.K <> T_EOF Then PeT := PeT^.Next;
    End;
  End;
End;

Function PeBin(Prec : LongInt) : Int64;
Var A, B : Int64; Op, P : LongInt;
Begin
  A := PePrimary;
  While True Do
  Begin
    Op := PeT^.K;
    Case Op Of
      T_STAR, T_SLASH, T_PCT : P := 10;
      T_PLUS, T_MINUS : P := 9;
      T_SHL, T_SHR : P := 8;
      T_LT, T_GT, T_LE, T_GE : P := 7;
      T_EQ, T_NE : P := 6;
      T_AMP : P := 5;
      T_CARET : P := 4;
      T_BAR : P := 3;
      T_ANDAND : P := 2;
      T_OROR : P := 1;
    Else P := 0;
    End;
    If (P = 0) Or (P < Prec) Then Break;
    PeT := PeT^.Next;
    B := PeBin(P + 1);
    Case Op Of
      T_STAR : A := A * B;
      T_SLASH : If B = 0 Then Begin PPErr(PeT, 'division par z' + #130 + 'ro dans #if'); A := 0; End Else A := A Div B;
      T_PCT : If B = 0 Then Begin PPErr(PeT, 'division par z' + #130 + 'ro dans #if'); A := 0; End Else A := A Mod B;
      T_PLUS : A := A + B;
      T_MINUS : A := A - B;
      T_SHL : A := A Shl B;
      T_SHR : A := A Shr B;
      T_LT : A := Ord(A < B);
      T_GT : A := Ord(A > B);
      T_LE : A := Ord(A <= B);
      T_GE : A := Ord(A >= B);
      T_EQ : A := Ord(A = B);
      T_NE : A := Ord(A <> B);
      T_AMP : A := A And B;
      T_CARET : A := A Xor B;
      T_BAR : A := A Or B;
      T_ANDAND : A := Ord((A <> 0) And (B <> 0));
      T_OROR : A := Ord((A <> 0) Or (B <> 0));
    End;
  End;
  PeBin := A;
End;

Function PeCond : Int64;
Var C, A, B : Int64;
Begin
  C := PeBin(1);
  If PeT^.K = T_QUEST Then
  Begin
    PeT := PeT^.Next;
    A := PeCond;
    If PeT^.K = T_COLON Then PeT := PeT^.Next Else PPErr(PeT, ''':'' attendu dans #if');
    B := PeCond;
    If C <> 0 Then PeCond := A Else PeCond := B;
  End
  Else PeCond := C;
End;

Function MakeNumTok(V : Int64; Ref : PPTok) : PPTok;
Var T : PPTok;
Begin
  T := NewPPTok(T_INT);
  T^.N := IntAdd(V);
  T^.Ln := Ref^.Ln; T^.Cl := Ref^.Cl;
  T^.F := Ref^.F And (TF_SPACE Or TF_BOL);
  SetSpell(T, I64Str(V));
  MakeNumTok := T;
End;

Function IncludeExists(Const Nm : String; Angle : Boolean; FromFile : LongInt) : Boolean; Forward;

{ lit l'expression d'un #if et l'evalue }
Function EvalConstLine(Var Rest : PPTok; T : PPTok) : Boolean;
Var Start, L, P, Head, Cur, N : PPTok; HT : TPPTok; Has, Paren : Boolean; Nm : String; Ang : Boolean;
Begin
  Start := T;
  L := CopyLine(Rest, T);
  { defined X, defined(X), __has_include(<x>) }
  HT.Next := Nil; Cur := @HT;
  P := L;
  While P^.K <> T_EOF Do
  Begin
    If PPIsId(P, NmDefined) Then
    Begin
      P := P^.Next;
      Paren := False;
      If P^.K = T_LPAR Then Begin Paren := True; P := P^.Next; End;
      If P^.K <> T_ID Then
      Begin
        If (P^.K > KW_FIRST) Or (P^.K = T_ID) Then
        Else PPErr(P, 'nom de macro attendu apr' + #138 + 's defined');
      End;
      Has := FindMacro(P^.N) <> Nil;
      N := MakeNumTok(Ord(Has), P);
      P := P^.Next;
      If Paren Then
      Begin
        If P^.K = T_RPAR Then P := P^.Next Else PPErr(P, ''')'' attendu apr' + #138 + 's defined');
      End;
      Cur^.Next := N; Cur := N;
      Continue;
    End;
    If PPIsId(P, NmHasInclude) Then
    Begin
      P := P^.Next;
      If P^.K = T_LPAR Then P := P^.Next;
      Nm := ''; Ang := False;
      If P^.K = T_STR Then Begin Nm := SLitStr(P^.N); P := P^.Next; End
      Else If P^.K = T_LT Then
      Begin
        Ang := True;
        P := P^.Next;
        While (P^.K <> T_GT) And (P^.K <> T_EOF) Do Begin Nm := Nm + SpellOf(P); P := P^.Next; End;
        If P^.K = T_GT Then P := P^.Next;
      End;
      If P^.K = T_RPAR Then P := P^.Next;
      N := MakeNumTok(Ord(IncludeExists(Nm, Ang, PpFile)), Start);
      Cur^.Next := N; Cur := N;
      Continue;
    End;
    N := CopyPPTok(P);
    Cur^.Next := N; Cur := N;
    P := P^.Next;
  End;
  Cur^.Next := P;
  L := ExpandList(HT.Next);
  { identificateurs restants : 0 }
  PeT := L;
  EvalConstLine := PeCond <> 0;
  If PeT^.K <> T_EOF Then PPErr(PeT, 'fin de ligne attendue dans #if');
End;

{ ---- macros a parametres ---- }

Type
  PMArg = ^TMArg;
  TMArg = Record
    Name : LongInt;
    Tok : PPTok;          { jetons bruts (EOF final) }
    Exp : PPTok;          { developpes (Nil si pas encore) }
    Next : PMArg;
  End;

Function ReadMacroArgOne(Var Rest : PPTok; T : PPTok; ReadRest : Boolean) : PPTok;
Var Head : TPPTok; Cur, N : PPTok; Level : LongInt;
Begin
  Head.Next := Nil; Cur := @Head;
  Level := 0;
  While True Do
  Begin
    If (Level = 0) And (T^.K = T_RPAR) Then Break;
    If (Level = 0) And Not ReadRest And (T^.K = T_COMMA) Then Break;
    If T^.K = T_EOF Then Begin PPErr(T, 'arguments de macro non termin' + #130 + 's'); Break; End;
    If T^.K = T_LPAR Then Inc(Level)
    Else If T^.K = T_RPAR Then Dec(Level);
    N := CopyPPTok(T);
    N^.F := N^.F And Not TF_BOL;
    Cur^.Next := N; Cur := N;
    T := T^.Next;
  End;
  N := NewPPTok(T_EOF);
  N^.Ln := T^.Ln; N^.Cl := T^.Cl;
  Cur^.Next := N;
  Rest := T;
  ReadMacroArgOne := Head.Next;
End;

{ T pointe sur '(' ; Rest : jeton ')' }
Function ReadMacroArgs(Var Rest : PPTok; T : PPTok; M : PMacro) : PMArg;
Var Head, A : PMArg; Cur : PMArg; I : LongInt; Start : PPTok;
Begin
  Start := T;
  T := T^.Next;   { apres ( }
  New(Head); FillChar(Head^, SizeOf(TMArg), 0);
  Cur := Head;
  For I := 0 To M^.NPar - 1 Do
  Begin
    If I > 0 Then
    Begin
      If T^.K = T_COMMA Then T := T^.Next
      Else PPErr(T, 'trop peu d''arguments pour la macro ' + NameOf(M^.Name));
    End;
    New(A); FillChar(A^, SizeOf(TMArg), 0);
    A^.Name := M^.Par[I];
    A^.Tok := ReadMacroArgOne(T, T, False);
    Cur^.Next := A; Cur := A;
  End;
  If M^.Variadic Then
  Begin
    New(A); FillChar(A^, SizeOf(TMArg), 0);
    A^.Name := NmVaArgs;
    If T^.K = T_RPAR Then
    Begin
      A^.Tok := NewPPTok(T_EOF);
      A^.Tok^.Ln := T^.Ln; A^.Tok^.Cl := T^.Cl;
    End
    Else
    Begin
      If M^.NPar > 0 Then
      Begin
        If T^.K = T_COMMA Then T := T^.Next Else PPErr(T, ''','' attendu');
      End;
      A^.Tok := ReadMacroArgOne(T, T, True);
    End;
    Cur^.Next := A; Cur := A;
  End
  Else If (M^.NPar = 0) And (T^.K <> T_RPAR) Then
  Begin
    { macro sans parametre appelee avec un argument vide autorise : F() }
    PPErr(T, 'trop d''arguments pour la macro ' + NameOf(M^.Name));
    While (T^.K <> T_RPAR) And (T^.K <> T_EOF) Do T := T^.Next;
  End;
  If (M^.NPar > 0) And (T^.K <> T_RPAR) Then
  Begin
    PPErr(T, 'trop d''arguments pour la macro ' + NameOf(M^.Name));
    While (T^.K <> T_RPAR) And (T^.K <> T_EOF) Do T := T^.Next;
  End;
  Rest := T;
  ReadMacroArgs := Head^.Next;
  Dispose(Head);
End;

Function FindArg(Args : PMArg; T : PPTok) : PMArg;
Begin
  FindArg := Nil;
  If T^.K <> T_ID Then
  Begin
    { un parametre peut porter le nom d'un mot reserve : il reste T_ID au pretraitement }
    Exit;
  End;
  While Args <> Nil Do
  Begin
    If Args^.Name = T^.N Then Begin FindArg := Args; Exit; End;
    Args := Args^.Next;
  End;
End;

{ #arg : chaine litterale }
Function Stringize(Hash : PPTok; Arg : PPTok) : PPTok;
Var S, P : String; T : PPTok; I : LongInt; N : PPTok;
Begin
  S := '';
  T := Arg;
  While T^.K <> T_EOF Do
  Begin
    If (T <> Arg) And ((T^.F And TF_SPACE) <> 0) Then S := S + ' ';
    P := SpellOf(T);
    If (T^.K = T_STR) Or (T^.K = T_CHR) Then
    Begin
      For I := 1 To Length(P) Do
      Begin
        If (P[I] = '"') Or (P[I] = '\') Then S := S + '\';
        S := S + P[I];
      End;
    End
    Else S := S + P;
    T := T^.Next;
  End;
  N := NewPPTok(T_STR);
  N^.Ln := Hash^.Ln; N^.Cl := Hash^.Cl;
  SCurLen := Length(S);
  For I := 1 To Length(S) Do SCur[I - 1] := Ord(S[I]);
  N^.N := SLitAdd;
  SetSpell(N, '"' + S + '"');
  Stringize := N;
End;

{ A ## B : nouveau jeton }
Function PasteTok(A, B : PPTok) : PPTok;
Var S : String; Bf : TBuf; T : PPTok; SaveB : PByteArr; SP, SE, SL, SLS, SF : LongInt; SBOL, SSP : Boolean;
Begin
  S := SpellOf(A) + SpellOf(B);
  BufInit(Bf);
  BufStr(Bf, S);
  BufB(Bf, 10);
  { sauver l'etat du lexeur }
  SaveB := LxB; SP := LxPos; SE := LxEnd; SL := LxLine; SLS := LxLineStart; SF := LxFile;
  SBOL := LxBOL; SSP := LxSpace;
  T := LexBuffer(Bf.P, 0, Bf.Len, A^.Ln, (A^.Cl Shr 16) And $FF);
  LxB := SaveB; LxPos := SP; LxEnd := SE; LxLine := SL; LxLineStart := SLS; LxFile := SF;
  LxBOL := SBOL; LxSpace := SSP;
  If (T^.K <> T_EOF) And (T^.Next^.K <> T_EOF) Then
    PPErr(A, 'le collage par ## donne un jeton incorrect : ' + S);
  T^.Next := Nil;
  T^.Ln := A^.Ln; T^.Cl := A^.Cl;
  T^.F := A^.F And (TF_SPACE Or TF_BOL);
  PasteTok := T;
End;

Function ArgExpanded(A : PMArg) : PPTok;
Begin
  If A^.Exp = Nil Then A^.Exp := ExpandList(AppendTok(AddHideset(A^.Tok, Nil, 0, 0), NewPPTok(T_EOF)));
  ArgExpanded := A^.Exp;
End;

{ liste sans EOF : copie de L (jusqu'a EOF) }
Function CopyList(L : PPTok) : PPTok;
Begin
  CopyList := AddHideset(L, Nil, 0, 0);
End;

Function LastOf(L : PPTok) : PPTok;
Begin
  If L = Nil Then Begin LastOf := Nil; Exit; End;
  While L^.Next <> Nil Do L := L^.Next;
  LastOf := L;
End;

{ substitution du corps (liste sans EOF terminee par Nil) }
Function Subst(Body : PPTok; Args : PMArg) : PPTok;
Var Head : TPPTok; Cur, T, N, L, Rhs : PPTok; A, A2 : PMArg; HasArgs : Boolean;
Begin
  Head.Next := Nil; Cur := @Head;
  T := Body;
  While T <> Nil Do
  Begin
    { # parametre }
    If (T^.K = T_HASH) And (T^.Next <> Nil) Then
    Begin
      A := FindArg(Args, T^.Next);
      If A <> Nil Then
      Begin
        N := Stringize(T, A^.Tok);
        N^.F := T^.F And TF_SPACE;
        Cur^.Next := N; Cur := N;
        T := T^.Next^.Next;
        Continue;
      End;
    End;
    { x ## y }
    If (T^.K = T_HASHHASH) Then
    Begin
      If Cur = @Head Then PPErr(T, '## en d' + #130 + 'but de macro');
      Rhs := T^.Next;
      If Rhs = Nil Then Begin PPErr(T, '## en fin de macro'); Break; End;
      A := FindArg(Args, Rhs);
      If A <> Nil Then
      Begin
        If A^.Tok^.K <> T_EOF Then
        Begin
          If Cur <> @Head Then
          Begin
            { remplacer le dernier jeton par le collage }
            N := PasteTok(Cur, A^.Tok);
            L := @Head;
            While L^.Next <> Cur Do L := L^.Next;
            L^.Next := N; Cur := N;
            L := CopyList(A^.Tok^.Next);
            If L <> Nil Then Begin Cur^.Next := L; Cur := LastOf(L); End;
          End;
        End;
        T := Rhs^.Next;
        Continue;
      End;
      If Cur <> @Head Then
      Begin
        N := PasteTok(Cur, Rhs);
        L := @Head;
        While L^.Next <> Cur Do L := L^.Next;
        L^.Next := N; Cur := N;
      End;
      T := Rhs^.Next;
      Continue;
    End;
    A := FindArg(Args, T);
    { parametre suivi de ## : jetons bruts }
    If (A <> Nil) And (T^.Next <> Nil) And (T^.Next^.K = T_HASHHASH) Then
    Begin
      Rhs := T^.Next^.Next;
      If A^.Tok^.K = T_EOF Then
      Begin
        { argument vide : ## colle rien ; le cote droit est copie tel quel }
        If Rhs <> Nil Then
        Begin
          A2 := FindArg(Args, Rhs);
          If A2 <> Nil Then
          Begin
            L := CopyList(A2^.Tok);
            If L <> Nil Then Begin Cur^.Next := L; Cur := LastOf(L); End;
          End
          Else
          Begin
            N := CopyPPTok(Rhs);
            Cur^.Next := N; Cur := N;
          End;
          T := Rhs^.Next;
        End
        Else T := Nil;
        Continue;
      End;
      L := CopyList(A^.Tok);
      If L <> Nil Then
      Begin
        L^.F := (L^.F And Not TF_SPACE) Or (T^.F And TF_SPACE);
        Cur^.Next := L; Cur := LastOf(L);
      End;
      T := T^.Next;
      Continue;
    End;
    If A <> Nil Then
    Begin
      L := CopyList(ArgExpanded(A));
      If L <> Nil Then
      Begin
        L^.F := (L^.F And Not TF_SPACE) Or (T^.F And TF_SPACE);
        Cur^.Next := L; Cur := LastOf(L);
      End;
      T := T^.Next;
      Continue;
    End;
    { __VA_OPT__(x) }
    If (T^.K = T_ID) And (T^.N = NmVaOpt) And (T^.Next <> Nil) And (T^.Next^.K = T_LPAR) Then
    Begin
      A := Args;
      While (A <> Nil) And (A^.Name <> NmVaArgs) Do A := A^.Next;
      HasArgs := (A <> Nil) And (A^.Tok^.K <> T_EOF);
      T := T^.Next^.Next;
      While (T <> Nil) And (T^.K <> T_RPAR) Do
      Begin
        If HasArgs Then
        Begin
          A2 := FindArg(Args, T);
          If A2 <> Nil Then
          Begin
            L := CopyList(ArgExpanded(A2));
            If L <> Nil Then Begin Cur^.Next := L; Cur := LastOf(L); End;
          End
          Else Begin N := CopyPPTok(T); Cur^.Next := N; Cur := N; End;
        End;
        T := T^.Next;
      End;
      If T <> Nil Then T := T^.Next;
      Continue;
    End;
    N := CopyPPTok(T);
    Cur^.Next := N; Cur := N;
    T := T^.Next;
  End;
  Cur^.Next := Nil;
  Subst := Head.Next;
End;

Function DateStr : String;
Const MN : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec');
Var Y, M, D, W : Word; S : String;
Begin
  GetDate(Y, M, D, W);
  S := IStr(D);
  If D < 10 Then S := ' ' + S;
  DateStr := MN[M] + ' ' + S + ' ' + IStr(Y);
End;

Function TimeStr : String;
Var H, M, S, C : Word;
  Function Two(V : Word) : String;
  Begin
    If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
  End;
Begin
  GetTime(H, M, S, C);
  TimeStr := Two(H) + ':' + Two(M) + ':' + Two(S);
End;

Function BuiltinTok(M : PMacro; T : PPTok) : PPTok;
Var N : PPTok; S : String; I, F : LongInt;
Begin
  Case M^.Builtin Of
    1 :
      Begin
        F := (T^.Cl Shr 16) And $FF;
        If F = 0 Then S := 'CPPLIB' Else S := SrcName[F];
        N := NewPPTok(T_STR);
        SCurLen := Length(S);
        For I := 1 To Length(S) Do SCur[I - 1] := Ord(S[I]);
        N^.N := SLitAdd;
        SetSpell(N, '"' + S + '"');
      End;
    2 : N := MakeNumTok(T^.Ln, T);
    3, 4 :
      Begin
        If M^.Builtin = 3 Then S := PpDateStr Else S := PpTimeStr;
        N := NewPPTok(T_STR);
        SCurLen := Length(S);
        For I := 1 To Length(S) Do SCur[I - 1] := Ord(S[I]);
        N^.N := SLitAdd;
        SetSpell(N, '"' + S + '"');
      End;
  Else
    Begin
      N := MakeNumTok(CounterVal, T);
      Inc(CounterVal);
    End;
  End;
  N^.Ln := T^.Ln; N^.Cl := T^.Cl;
  N^.F := T^.F And (TF_SPACE Or TF_BOL);
  BuiltinTok := N;
End;

{ developpe la macro en T si c'en est une ; Rest : la suite a reexaminer }
Function ExpandMacro(Var Rest : PPTok; T : PPTok) : Boolean;
Var M : PMacro; H : PHide; Body, RP, N : PPTok; Args : PMArg; Fl : LongInt;
Begin
  ExpandMacro := False;
  If T^.K <> T_ID Then Exit;
  If HideHas(T^.Hs, T^.N) Then Exit;
  M := FindMacro(T^.N);
  If M = Nil Then Exit;
  Fl := T^.F And (TF_SPACE Or TF_BOL);
  If M^.Builtin <> 0 Then
  Begin
    N := BuiltinTok(M, T);
    N^.Next := T^.Next;
    Rest := N;
    ExpandMacro := True;
    Exit;
  End;
  If Not M^.IsFunc Then
  Begin
    H := HideUnion(T^.Hs, NewHide(M^.Name));
    Body := AddHideset(M^.Body, H, T^.Ln, T^.Cl);
    If Body <> Nil Then Body^.F := (Body^.F And Not (TF_SPACE Or TF_BOL)) Or Fl;
    Rest := AppendTok(Body, T^.Next);
    If Body = Nil Then
    Begin
      { macro vide : transmettre les drapeaux au jeton suivant }
      If (Fl And TF_BOL) <> 0 Then Rest^.F := Rest^.F Or TF_BOL;
    End;
    ExpandMacro := True;
    Exit;
  End;
  { macro a parametres : il faut '(' }
  If T^.Next^.K <> T_LPAR Then Exit;
  Args := ReadMacroArgs(RP, T^.Next, M);
  H := HideInter(T^.Hs, RP^.Hs);
  H := HideUnion(H, NewHide(M^.Name));
  Body := Subst(M^.Body, Args);
  Body := AddHideset(Body, H, T^.Ln, T^.Cl);
  If Body <> Nil Then Body^.F := (Body^.F And Not (TF_SPACE Or TF_BOL)) Or Fl;
  Rest := AppendTok(Body, RP^.Next);
  If (Body = Nil) And ((Fl And TF_BOL) <> 0) Then Rest^.F := Rest^.F Or TF_BOL;
  ExpandMacro := True;
End;

{ developpe seulement les macros d'une liste terminee par EOF (arguments, #if) }
Function ExpandList(T : PPTok) : PPTok;
Var Head : TPPTok; Cur : PPTok;
Begin
  Head.Next := Nil; Cur := @Head;
  While T^.K <> T_EOF Do
  Begin
    If ExpandMacro(T, T) Then Continue;
    Cur^.Next := T; Cur := T;
    T := T^.Next;
  End;
  Cur^.Next := T;
  ExpandList := Head.Next;
End;

{ #define }
Procedure ReadMacroDef(Var Rest : PPTok; T : PPTok);
Var M, Old : PMacro; Name : LongInt; Body, P : PPTok; Same : Boolean; A, B : PPTok;
Begin
  If T^.K <> T_ID Then
  Begin
    PPErr(T, 'nom de macro attendu');
    Rest := SkipLine(T);
    Exit;
  End;
  Name := T^.N;
  New(M);
  FillChar(M^, SizeOf(TMacro), 0);
  M^.Name := Name;
  T := T^.Next;
  If (T^.K = T_LPAR) And ((T^.F And TF_SPACE) = 0) And ((T^.F And TF_BOL) = 0) Then
  Begin
    M^.IsFunc := True;
    T := T^.Next;
    While (T^.K <> T_RPAR) And ((T^.F And TF_BOL) = 0) And (T^.K <> T_EOF) Do
    Begin
      If M^.NPar > 0 Then
      Begin
        If T^.K = T_COMMA Then T := T^.Next Else PPErr(T, ''','' attendu dans les param' + #138 + 'tres de la macro');
      End;
      If T^.K = T_ELLIP Then
      Begin
        M^.Variadic := True;
        T := T^.Next;
        Break;
      End;
      If T^.K <> T_ID Then Begin PPErr(T, 'nom de param' + #138 + 'tre attendu'); Break; End;
      If (T^.Next^.K = T_ELLIP) Then
      Begin
        { nom... (extension GNU) : on le traite comme __VA_ARGS__ }
        M^.Variadic := True;
        T := T^.Next^.Next;
        Break;
      End;
      If M^.NPar <= 31 Then Begin M^.Par[M^.NPar] := T^.N; Inc(M^.NPar); End;
      T := T^.Next;
    End;
    If T^.K = T_RPAR Then T := T^.Next Else PPErr(T, ''')'' attendu');
  End;
  Body := CopyLine(Rest, T);
  { retirer l'EOF de la copie }
  If Body^.K = T_EOF Then M^.Body := Nil
  Else
  Begin
    M^.Body := Body;
    P := Body;
    While P^.Next^.K <> T_EOF Do P := P^.Next;
    P^.Next := Nil;
    Body^.F := Body^.F And Not TF_SPACE;
  End;
  Old := FindMacro(Name);
  If (Old <> Nil) And (Old^.Builtin = 0) Then
  Begin
    { redefinition identique : permise }
    Same := (Old^.IsFunc = M^.IsFunc) And (Old^.NPar = M^.NPar);
    A := Old^.Body; B := M^.Body;
    While Same And (A <> Nil) And (B <> Nil) Do
    Begin
      If (A^.K <> B^.K) Or (SpellOf(A) <> SpellOf(B)) Then Same := False;
      A := A^.Next; B := B^.Next;
    End;
    If (A <> Nil) Or (B <> Nil) Then Same := False;
    If Not Same Then PPWarn(T, 'macro ' + NameOf(Name) + ' red' + #130 + 'finie');
  End;
  SetMacro(Name, M);
End;

Function IncludeFile(T : PPTok; Const Path : String; FileNo, HdrNo : LongInt; Tail : PPTok) : PPTok;
Var L, P : PPTok; Key : String;
Begin
  If HdrNo > 0 Then Key := '<' + HdrName[HdrNo] Else Key := UpStr(SrcName[FileNo]);
  If OnceHas(Key) Then Begin IncludeFile := Tail; Exit; End;
  If IncDepth > 60 Then
  Begin
    PPErr(T, 'inclusions trop profondes (inclusion r' + #130 + 'cursive ?)');
    IncludeFile := Tail;
    Exit;
  End;
  If HdrNo > 0 Then
    L := LexBuffer(LibText.P, HdrStart[HdrNo], HdrStop[HdrNo], HdrLine[HdrNo], 0)
  Else
  Begin
    If Not LoadSrc(FileNo) Then
    Begin
      PPErr(T, 'impossible de lire ' + Path);
      IncludeFile := Tail;
      Exit;
    End;
    L := LexSrcFile(FileNo);
  End;
  { remplacer l'EOF par un marqueur de fin d'inclusion (pour __FILE__ et #pragma once) }
  P := L;
  If P^.K = T_EOF Then Begin IncludeFile := Tail; Exit; End;
  While P^.Next^.K <> T_EOF Do P := P^.Next;
  P^.Next := Tail;
  IncludeFile := L;
End;

{ recherche d'un fichier inclus ; rend le numero de fichier ou d'en-tete (negatif) }
Function FindInclude(Const Nm : String; Angle : Boolean; FromFile : LongInt; Var FileNo, HdrNo : LongInt; Var Path : String) : Boolean;
Var I : LongInt; D, P, N2 : String;
Begin
  FindInclude := False;
  FileNo := 0; HdrNo := 0;
  { les en-tetes integres d'abord pour <...> }
  If Angle Then
  Begin
    HdrNo := FindHdr(Nm);
    If HdrNo > 0 Then Begin FindInclude := True; Exit; End;
  End;
  { repertoire du fichier qui inclut }
  If Not Angle And (FromFile > 0) Then
  Begin
    D := FileDir(SrcName[FromFile]);
    P := D + Nm;
    If FileExists(P) Then Begin FileNo := FileNoOf(P); Path := P; FindInclude := True; Exit; End;
    { variante 8.3 en majuscules }
    N2 := UpStr(Nm);
    P := D + N2;
    If FileExists(P) Then Begin FileNo := FileNoOf(P); Path := P; FindInclude := True; Exit; End;
  End;
  For I := 1 To Opt.IncCnt Do
  Begin
    D := Opt.IncDirs[I];
    If (D <> '') And Not (D[Length(D)] In ['\', '/', ':']) Then D := D + '\';
    P := D + Nm;
    If FileExists(P) Then Begin FileNo := FileNoOf(P); Path := P; FindInclude := True; Exit; End;
    P := D + UpStr(Nm);
    If FileExists(P) Then Begin FileNo := FileNoOf(P); Path := P; FindInclude := True; Exit; End;
  End;
  If Not Angle Then
  Begin
    HdrNo := FindHdr(Nm);
    If HdrNo > 0 Then Begin FindInclude := True; Exit; End;
    { repertoire courant }
    If FileExists(Nm) Then Begin FileNo := FileNoOf(Nm); Path := Nm; FindInclude := True; Exit; End;
  End;
End;

Function IncludeExists(Const Nm : String; Angle : Boolean; FromFile : LongInt) : Boolean;
Var F, H : LongInt; P : String;
Begin
  IncludeExists := FindInclude(Nm, Angle, FromFile, F, H, P);
End;

{ fichier d'un jeton (pour les inclusions relatives) }
Function TokFile(T : PPTok) : LongInt;
Begin
  TokFile := (T^.Cl Shr 16) And $FF;
End;

Function Preprocess2(T : PPTok) : PPTok;
Var Head : TPPTok; Cur, Start, P, L : PPTok; Nm : String; Angle, B : Boolean;
    FNo, HNo, I : LongInt; Path : String; M : PMacro; S : String;
Begin
  Head.Next := Nil; Cur := @Head;
  While T^.K <> T_EOF Do
  Begin
    If ExpandMacro(T, T) Then Continue;
    If Not IsHash(T) Then
    Begin
      Cur^.Next := T; Cur := T;
      T := T^.Next;
      Continue;
    End;
    Start := T;
    T := T^.Next;
    { directive vide }
    If (T^.F And TF_BOL) <> 0 Then Continue;
    If T^.K = T_EOF Then Break;
    If PPIsId(T, NmInclude) Or PPIsId(T, NmIncludeNext) Then
    Begin
      T := T^.Next;
      Nm := ''; Angle := False;
      If T^.K = T_STR Then
      Begin
        Nm := SLitStr(T^.N);
        T := SkipLine(T^.Next);
      End
      Else If T^.K = T_LT Then
      Begin
        Angle := True;
        P := T^.Next;
        While (P^.K <> T_GT) And ((P^.F And TF_BOL) = 0) And (P^.K <> T_EOF) Do
        Begin
          Nm := Nm + SpellOf(P);
          P := P^.Next;
        End;
        If P^.K <> T_GT Then PPErr(T, '''>'' attendu');
        T := SkipLine(P);
      End
      Else
      Begin
        { #include MACRO }
        L := CopyLine(T, T);
        L := ExpandList(L);
        If L^.K = T_STR Then Nm := SLitStr(L^.N)
        Else If L^.K = T_LT Then
        Begin
          Angle := True;
          P := L^.Next;
          While (P^.K <> T_GT) And (P^.K <> T_EOF) Do Begin Nm := Nm + SpellOf(P); P := P^.Next; End;
        End
        Else PPErr(Start, 'nom de fichier attendu apr' + #138 + 's #include');
      End;
      If Nm = '' Then Continue;
      If FindInclude(Nm, Angle, TokFile(Start), FNo, HNo, Path) Then
      Begin
        Inc(IncDepth);
        T := IncludeFile(Start, Path, FNo, HNo, T);
        Dec(IncDepth);
      End
      Else PPErr(Start, 'fichier inclus introuvable : ' + Nm);
      Continue;
    End;
    If PPIsId(T, NmDefine) Then
    Begin
      ReadMacroDef(T, T^.Next);
      Continue;
    End;
    If PPIsId(T, NmUndef) Then
    Begin
      T := T^.Next;
      If T^.K <> T_ID Then PPErr(T, 'nom de macro attendu')
      Else
      Begin
        M := FindMacro(T^.N);
        If M <> Nil Then SetMacro(T^.N, Nil);
      End;
      T := SkipLine(T^.Next);
      Continue;
    End;
    If PPIsId(T, NmIf) Then
    Begin
      B := EvalConstLine(T, T^.Next);
      If CondN >= MAX_COND Then Fatal('#if trop imbriqu' + #130 + 's');
      Inc(CondN); CondKind[CondN] := 1; CondInc[CondN] := B; CondTok[CondN] := Start;
      If Not B Then T := SkipCondIncl(T);
      Continue;
    End;
    If PPIsId(T, NmIfdef) Or PPIsId(T, NmIfndef) Then
    Begin
      B := PPIsId(T, NmIfdef);
      T := T^.Next;
      If T^.K <> T_ID Then PPErr(T, 'nom de macro attendu')
      Else If B Then B := FindMacro(T^.N) <> Nil
      Else B := FindMacro(T^.N) = Nil;
      T := SkipLine(T^.Next);
      If CondN >= MAX_COND Then Fatal('#if trop imbriqu' + #130 + 's');
      Inc(CondN); CondKind[CondN] := 1; CondInc[CondN] := B; CondTok[CondN] := Start;
      If Not B Then T := SkipCondIncl(T);
      Continue;
    End;
    If PPIsId(T, NmElif) Then
    Begin
      If (CondN = 0) Or (CondKind[CondN] = 3) Then
      Begin
        PPErr(Start, '#elif sans #if');
        T := SkipLine(T^.Next);
        Continue;
      End;
      CondKind[CondN] := 2;
      If Not CondInc[CondN] Then
      Begin
        B := EvalConstLine(T, T^.Next);
        If B Then CondInc[CondN] := True Else T := SkipCondIncl(T);
      End
      Else
      Begin
        T := SkipLine(T^.Next);
        T := SkipCondIncl(T);
      End;
      Continue;
    End;
    If PPIsId(T, NmElse) Then
    Begin
      If (CondN = 0) Or (CondKind[CondN] = 3) Then
      Begin
        PPErr(Start, '#else sans #if');
        T := SkipLine(T^.Next);
        Continue;
      End;
      CondKind[CondN] := 3;
      T := SkipLine(T^.Next);
      If CondInc[CondN] Then T := SkipCondIncl(T);
      CondInc[CondN] := True;
      Continue;
    End;
    If PPIsId(T, NmEndif) Then
    Begin
      If CondN = 0 Then PPErr(Start, '#endif sans #if') Else Dec(CondN);
      T := SkipLine(T^.Next);
      Continue;
    End;
    If PPIsId(T, NmLine) Then
    Begin
      T := SkipLine(T^.Next);
      Continue;
    End;
    If PPIsId(T, NmError) Or PPIsId(T, NmWarning) Then
    Begin
      B := PPIsId(T, NmError);
      S := '';
      P := T^.Next;
      While (P^.K <> T_EOF) And ((P^.F And TF_BOL) = 0) Do
      Begin
        If (S <> '') And ((P^.F And TF_SPACE) <> 0) Then S := S + ' ';
        S := S + SpellOf(P);
        P := P^.Next;
      End;
      If B Then PPErr(Start, '#error ' + S) Else PPWarn(Start, '#warning ' + S);
      T := P;
      Continue;
    End;
    If PPIsId(T, NmPragma) Then
    Begin
      If PPIsId(T^.Next, NmOnce) Then
      Begin
        I := TokFile(Start);
        If I = 0 Then
        Begin
          { en-tete integre : celui qui contient la ligne, et ses autres noms }
          For FNo := 1 To HdrCnt Do
            If (Start^.Ln >= HdrLine[FNo]) And (Start^.Ln < HdrLineEnd[FNo]) Then
              OnceAdd('<' + HdrName[FNo]);
        End
        Else OnceAdd(UpStr(SrcName[I]));
      End;
      T := SkipLine(T^.Next);
      Continue;
    End;
    { directive inconnue }
    If (T^.K = T_INT) Then
    Begin
      { # 12 "fichier" (marqueur de ligne) }
      T := SkipLine(T);
      Continue;
    End;
    PPErr(T, 'directive de pr' + #130 + 'processeur inconnue : #' + SpellOf(T));
    T := SkipLine(T);
  End;
  Cur^.Next := T;
  Preprocess2 := Head.Next;
End;
{ ---------------- bibliotheque integree : en-tetes ---------------- }

{ LibText recoit les lignes de CPPLIB_LINES ; chaque en-tete commence
  par une ligne "%%HEADER nom1 nom2 ..." (noms de #include). }
Procedure LoadLibrary;
Var I, K, Ln, P, Q, LStart, NStart, LastHdr : LongInt; S, W : String;
Begin
  BufInit(LibText);
  For I := 1 To CPPLIB_COUNT Do BufStr(LibText, CPPLIB_LINES[I]);
  BufB(LibText, 10);
  HdrCnt := 0;
  Ln := 1;
  P := 0;
  LastHdr := 0;
  While P < LibText.Len Do
  Begin
    LStart := P;
    While (P < LibText.Len) And (LibText.P^[P] <> 10) Do Inc(P);
    { ligne [LStart, P[ }
    If (P - LStart > 9) And (LibText.P^[LStart] = Ord('%')) And (LibText.P^[LStart + 1] = Ord('%')) Then
    Begin
      S := '';
      For K := LStart + 9 To P - 1 Do If Length(S) < 250 Then S := S + Chr(LibText.P^[K]);
      { fin de l'en-tete precedent }
      For K := LastHdr + 1 To HdrCnt Do Begin HdrStop[K] := LStart; HdrLineEnd[K] := Ln; End;
      LastHdr := HdrCnt;
      NStart := P + 1;
      { noms }
      S := S + ' ';
      While S <> '' Do
      Begin
        Q := Pos(' ', S);
        W := Copy(S, 1, Q - 1);
        Delete(S, 1, Q);
        If W <> '' Then
        Begin
          If HdrCnt >= MAX_HDR Then Fatal('trop d''en-t' + #136 + 'tes int' + #130 + 'gr' + #130 + 's');
          Inc(HdrCnt);
          HdrName[HdrCnt] := LoStr(W);
          HdrStart[HdrCnt] := NStart;
          HdrLine[HdrCnt] := Ln + 1;
        End;
      End;
    End;
    Inc(P);
    Inc(Ln);
  End;
  For K := LastHdr + 1 To HdrCnt Do Begin HdrStop[K] := LibText.Len; HdrLineEnd[K] := Ln + 1; End;
  SrcLines[0] := Ln;
End;

{ ---------------- macros predefinies ---------------- }

Procedure DefineUser(Const D : String);
Var P : LongInt;
Begin
  P := Pos('=', D);
  If P = 0 Then DefineText(D, '1')
  Else DefineText(Copy(D, 1, P - 1), Copy(D, P + 1, 255));
End;

Procedure InitMacros;
Var I : LongInt;
Begin
  ClearMacros;
  CounterVal := 0;
  DefineText('__cplusplus', '201103L');
  DefineText('__CPPC__', '100');
  DefineText('__STDC_HOSTED__', '1');
  DefineText('__i386__', '1');
  DefineText('_M_IX86', '300');
  DefineText('__SIZEOF_POINTER__', '4');
  DefineText('__SIZEOF_INT__', '4');
  DefineText('__SIZEOF_LONG__', '4');
  DefineText('__SIZEOF_LONG_LONG__', '8');
  Case Opt.Platform Of
    PL_OS2 : Begin DefineText('__OS2__', '1'); DefineText('OS2', '1'); DefineText('__EMX__', '0'); End;
    PL_WIN32 : Begin DefineText('_WIN32', '1'); DefineText('WIN32', '1'); DefineText('__WIN32__', '1'); End;
    PL_DOS : Begin DefineText('__MSDOS__', '1'); DefineText('MSDOS', '1'); DefineText('__DOS__', '1'); DefineText('_DOS', '1'); End;
    PL_LINUX : Begin DefineText('__linux__', '1'); DefineText('__unix__', '1'); End;
  End;
  DefineBuiltin('__FILE__', 1);
  DefineBuiltin('__LINE__', 2);
  DefineBuiltin('__DATE__', 3);
  DefineBuiltin('__TIME__', 4);
  DefineBuiltin('__COUNTER__', 5);
  For I := 1 To Opt.DefCnt Do DefineUser(Opt.Defs[I]);
  For I := 1 To Opt.UndefCnt Do SetMacro(NameId(Opt.Undefs[I]), Nil);
End;

{ ---------------- conversion en tableaux de jetons ---------------- }

Procedure PushTok(K, N, Ln, Cl, F : LongInt);
Begin
  TokGrow;
  TokK^[TokCnt] := K;
  TokN^[TokCnt] := N;
  TokLn^[TokCnt] := Ln;
  TokCl^[TokCnt] := Cl;
  TokF^[TokCnt] := F;
  Inc(TokCnt);
End;

{ chaine litterale Q ajoutee a SCur (en unites de 1 ou 2 octets) }
Procedure AppendLit(Q : LongInt; FromWide, ToWide : Boolean);
Var I, N, C : LongInt;
Begin
  N := SLitLen^[Q];
  If FromWide = ToWide Then
  Begin
    For I := 0 To N - 1 Do
      If SCurLen < 8190 Then Begin SCur[SCurLen] := SPool^[SLitStart^[Q] + I]; Inc(SCurLen); End;
  End
  Else
  Begin
    { etroite vers large }
    For I := 0 To N - 1 Do
    Begin
      C := SPool^[SLitStart^[Q] + I];
      If SCurLen < 8189 Then Begin SCur[SCurLen] := C; SCur[SCurLen + 1] := 0; Inc(SCurLen, 2); End;
    End;
  End;
End;

Procedure ConvertTokens(T : PPTok);
Var K, N, F : LongInt; P : PPTok; Wide : Boolean;
Begin
  While T^.K <> T_EOF Do
  Begin
    K := T^.K; N := T^.N; F := T^.F;
    If K = T_ID Then
    Begin
      If (N >= 1) And (N <= KW_COUNT) Then K := KW_FIRST + N
      Else If N = NmAnd Then K := T_ANDAND
      Else If N = NmOr Then K := T_OROR
      Else If N = NmNot Then K := T_NOT
      Else If N = NmNotEq Then K := T_NE
      Else If N = NmBitAnd Then K := T_AMP
      Else If N = NmBitOr Then K := T_BAR
      Else If N = NmXor Then K := T_CARET
      Else If N = NmCompl Then K := T_TILDE
      Else If N = NmAndEq Then K := T_ANDA
      Else If N = NmOrEq Then K := T_ORA
      Else If N = NmXorEq Then K := T_XORA;
    End
    Else If K = T_STR Then
    Begin
      If T^.Next^.K = T_STR Then
      Begin
        { concatenation des chaines adjacentes }
        Wide := False;
        P := T;
        While P^.K = T_STR Do
        Begin
          If ((P^.F Shr 8) And 15) = LT_WIDE Then Wide := True;
          P := P^.Next;
        End;
        SCurLen := 0;
        P := T;
        While P^.K = T_STR Do
        Begin
          AppendLit(P^.N, ((P^.F Shr 8) And 15) = LT_WIDE, Wide);
          P := P^.Next;
        End;
        N := SLitAdd;
        F := F And 255;
        If Wide Then F := F Or (LT_WIDE Shl 8);
        PushTok(K, N, T^.Ln, T^.Cl, F);
        T := P;
        Continue;
      End;
    End
    Else If (K = T_HASH) Or (K = T_HASHHASH) Or (K = T_OTHER) Then
    Begin
      ErrorAt(T^.Ln, T^.Cl, 'caract' + #138 + 're inattendu : ' + SpellOf(T));
      T := T^.Next;
      Continue;
    End;
    PushTok(K, N, T^.Ln, T^.Cl, F);
    T := T^.Next;
  End;
  PushTok(T_EOF, 0, T^.Ln, T^.Cl, 0);
End;

{ ecrit la liste pretraitee sur la sortie standard (/E) }
Procedure PrintTokens(T : PPTok);
Var S : String; LastF, LastLn : LongInt;
Begin
  S := '';
  LastF := -1; LastLn := 0;
  While T^.K <> T_EOF Do
  Begin
    If ((T^.F And TF_BOL) <> 0) Or (Length(S) > 200) Then
    Begin
      If S <> '' Then OutLine(S);
      S := '';
    End
    Else If (T^.F And TF_SPACE) <> 0 Then S := S + ' ';
    S := S + SpellOf(T);
    T := T^.Next;
  End;
  If S <> '' Then OutLine(S);
End;

{ le source contient-il l'un des mots cout, cin, cerr, clog, endl ? }
Function MentionsStreams(F : LongInt) : Boolean;
Var B : PByteArr; I, N, J : LongInt; W : String;
Begin
  MentionsStreams := False;
  B := SrcBuf[F].P; N := SrcBuf[F].Len;
  I := 0;
  While I < N Do
  Begin
    If IsIdStart(B^[I]) Then
    Begin
      J := I; W := '';
      While (J < N) And IsIdChar(B^[J]) Do Begin If Length(W) < 20 Then W := W + Chr(B^[J]); Inc(J); End;
      If (W = 'cout') Or (W = 'cin') Or (W = 'cerr') Or (W = 'clog') Or (W = 'endl') Then
      Begin
        MentionsStreams := True;
        Exit;
      End;
      I := J;
    End
    Else Inc(I);
  End;
End;

{ pretraite l'unite du fichier F ; rend l'indice du premier jeton }
Function PreprocessTU(F : LongInt) : LongInt;
Var Pre : TBuf; L, P, Body : PPTok;
Begin
  PreprocessTU := TokCnt;
  PpTU := F;
  InitMacros;
  OnceCnt := 0;
  CondN := 0;
  IncDepth := 0;
  If Not LoadSrc(F) Then
  Begin
    ErrorNoPos('fichier source introuvable : ' + SrcName[F]);
    PushTok(T_EOF, 0, 0, F Shl 16, 0);
    Exit;
  End;
  { en-tetes implicites : support d'execution, et <iostream> pour les
    sources qui utilisent cout/cin sans l'inclure (comme CPP86) }
  BufInit(Pre);
  BufStr(Pre, '#include <__cppc.h>'#10);
  If MentionsStreams(F) Then BufStr(Pre, '#include <iostream>'#10);
  L := LexBuffer(Pre.P, 0, Pre.Len, 1, 0);
  Body := LexSrcFile(F);
  P := L;
  If P^.K = T_EOF Then L := Body
  Else
  Begin
    While P^.Next^.K <> T_EOF Do P := P^.Next;
    P^.Next := Body;
  End;
  L := Preprocess2(L);
  If CondN > 0 Then
  Begin
    PPErr(CondTok[CondN], '#if sans #endif');
    CondN := 0;
  End;
  If PpOnly Then
  Begin
    PrintTokens(L);
    Exit;
  End;
  ConvertTokens(L);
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
  FK_ADJ = 13;      { ajustement de this (Frame octets) puis saut vers Target }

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

Function RtLibFn(Const Nm : String) : LongInt; Forward;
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
    FK_ADJ :
      Begin
        CB($8B); CB($DC);                         { mov bx, sp }
        CB($36); CB($81); CB($6F); CB($04); CW(P^.Frame And $FFFF);  { sub word ss:[bx+4], ajustement }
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
    FK_ADJ :
      Begin
        CB($81); CB($6C); CB($24); CB($04); CD(P^.Frame);   { sub dword [esp+4], ajustement }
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('CPPC: importations absentes d''OS/2 :' + NoLx);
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
{ Partie 3 - Types, portees, symboles, edition des liens               }
{ ==================================================================== }
{ Les types sont des noeuds TType partages : les types derives         }
{ (pointeur, reference, const) sont gardes en cache sur leur base, si  }
{ bien qu'un meme type est presque toujours le meme noeud. SameType    }
{ compare quand meme la structure (types de fonctions, instances).     }
{ Portees : espaces de noms, classes, blocs, prototypes, instances de  }
{ templates. Une table de hachage unique associe (portee, nom) aux     }
{ symboles. Les surcharges d'un meme nom forment une liste (Over).     }
{ Chaque unite de compilation a ses propres portees ; les entites a    }
{ liaison externe (fonctions, variables, tables virtuelles, infos de   }
{ type) sont reliees entre unites par leur nom long (LinkKey), qui     }
{ sert aussi aux messages ("std::vector<int>::push_back(const int&)"). }
{ ==================================================================== }

Const
  TY_VOID = 1; TY_BOOL = 2; TY_CHAR = 3; TY_SCHAR = 4; TY_UCHAR = 5;
  TY_SHORT = 6; TY_USHORT = 7; TY_INT = 8; TY_UINT = 9; TY_LONG = 10;
  TY_ULONG = 11; TY_LLONG = 12; TY_ULLONG = 13; TY_WCHAR = 14;
  TY_CHAR16 = 15; TY_CHAR32 = 16; TY_FLOAT = 17; TY_DOUBLE = 18;
  TY_LDOUBLE = 19; TY_NULLPTR = 20; TY_ENUM = 21; TY_PTR = 22; TY_REF = 23;
  TY_RREF = 24; TY_ARRAY = 25; TY_FUNC = 26; TY_CLASS = 27; TY_TPARAM = 28;
  TY_DEP = 29; TY_AUTO = 30; TY_MEMPTR = 31; TY_ERR = 32;

  SK_VAR = 1; SK_FUNC = 2; SK_TYPEDEF = 3; SK_CLASS = 4; SK_ENUM = 5;
  SK_ECONST = 6; SK_NAMESPACE = 7; SK_TEMPLATE = 8; SK_FIELD = 9;
  SK_ALIAS = 10; SK_LABEL = 11;

  SC_NS = 1; SC_CLASS = 2; SC_BLOCK = 3; SC_FUNC = 4; SC_TMPL = 5; SC_PROTO = 6;

  { drapeaux des symboles }
  SF_STATIC = 1; SF_EXTERN = 2; SF_INLINE = 4; SF_VIRTUAL = 8; SF_PURE = 16;
  SF_CONST = 32; SF_EXPLICIT = 64; SF_DEFINED = 128; SF_MEMBER = 256;
  SF_CTOR = 512; SF_DTOR = 1024; SF_OPER = 2048; SF_CONV = 4096;
  SF_EXTC = 8192; SF_IMPLICIT = 16384; SF_FRIEND = 32768; SF_DELETED = 65536;
  SF_DEFAULTED = $20000; SF_LIB = $40000; SF_TEMPLINST = $80000;
  SF_CONSTEXPR = $100000; SF_HASCONST = $200000; SF_REFPARAM = $400000;
  SF_MUTABLE = $800000; SF_LAMBDA = $1000000; SF_NOEXCEPT = $2000000;
  SF_OVERRIDE = $4000000; SF_THREADLOCAL = $8000000;

  { stockage }
  ST_NONE = 0; ST_LOCAL = 1; ST_DATA = 2; ST_BSS = 3; ST_FIELD = 4;
  ST_REFSLOT = 5;   { case qui contient l'adresse de l'objet (references, classes par valeur) }

  MAX_PARAMS = 48;
  MAX_TARGS = 16;

Type
  PType = ^TType;
  PSym = ^TSym;
  PScope = ^TScope;
  PClassInfo = ^TClassInfo;
  PTmpl = ^TTmpl;
  PFInfo = ^TFInfo;
  TTypeArr = Array[0..MAX_PARAMS] Of PType;
  PTypeArr = ^TTypeArr;

  TType = Record
    Kind : LongInt;
    Size, Align : LongInt;
    Cnst, Vol : Boolean;
    Base : PType;             { pointe, element, resultat, reference, sous-jacent }
    Unq : PType;              { version sans qualificatif }
    CnstOf, VolOf, CVOf : PType;
    PtrTo, RefTo, RRefTo : PType;
    ArrN : LongInt;           { tableau : nombre d'elements (-1 inconnu) }
    NP : LongInt;             { fonction : parametres }
    PT : PTypeArr;
    Variadic, FCnst : Boolean;
    FNext : PType;            { chaine des types de fonctions (unicite) }
    Cls : PClassInfo;         { classe ou enumeration }
    Sym : PSym;
    TPIdx : LongInt;          { parametre de template (TY_TPARAM) }
    TPName : LongInt;
    MemCls : PType;           { pointeur de membre : classe }
    Id : LongInt;
  End;

  TBaseRec = Record
    Ty : PType;
    Ofs : LongInt;
    Virt : Boolean;
  End;

  TVEnt = Record
    F : PSym;
    Adj : LongInt;
  End;
  TVEntArr = Array[0..4095] Of TVEnt;
  PVEntArr = ^TVEntArr;

  TVGroup = Record
    Ofs : LongInt;            { position du pointeur de table dans l'objet }
    N, Cap : LongInt;
    E : PVEntArr;
    DataOfs : LongInt;        { table emise (donnees) ou -1 }
  End;

  TClassInfo = Record
    Name : LongInt;
    Scope : PScope;
    NB : LongInt;
    B : Array[0..15] Of TBaseRec;
    Complete, IsUnion, IsStruct, Being : Boolean;
    Poly : Boolean;           { a un pointeur de table virtuelle }
    OwnVptr : Boolean;        { la classe a son propre vptr en 0 (pas de base polymorphe premiere) }
    NG : LongInt;
    G : Array[0..15] Of TVGroup;
    Fields : PSym;            { premier champ (liste SNext dans la portee, Kind = SK_FIELD) }
    NF : LongInt;
    FArr : Array[0..255] Of PSym;   { champs non statiques dans l'ordre }
    UserCopy, UserAssign, UserDtor, UserCtor, UserMove, UserMoveAssign : Boolean;
    TrivCopy, TrivDtor, TrivCtor : Boolean;
    Abstract : Boolean;
    TI : LongInt;             { lien (LinkKey) des infos de type }
    TmplOf : PSym;            { template dont c'est une instance }
    NTA : LongInt;
    TA : Array[0..MAX_TARGS - 1] Of PType;     { arguments (types) }
    TAV : Array[0..MAX_TARGS - 1] Of Int64;    { arguments (valeurs) si TA = Nil }
    IsPattern : Boolean;      { instance dependante (motif de deduction) }
    Key : String[200];        { nom complet }
    Enum : Boolean;
    EnumScoped : Boolean;
    Lambda : Boolean;
    DefTU : LongInt;
    Members : PSym;           { liste des membres dans l'ordre (SNext) }
    LastMember : PSym;
    Local : Boolean;
  End;

  TScope = Record
    Kind : LongInt;
    Parent : PScope;
    Id : LongInt;
    Name : LongInt;
    Cls : PType;              { portee de classe }
    Sym : PSym;               { espace de noms }
    First, Last : PSym;
    NUse : LongInt;
    UseNs : Array[0..7] Of PScope;
    InlineNs : Boolean;
    Fn : PSym;                { portee de fonction : la fonction }
    TU : LongInt;
  End;

  TFInfo = Record
    NP : LongInt;
    PName : Array[0..MAX_PARAMS - 1] Of LongInt;
    DefS, DefE : Array[0..MAX_PARAMS - 1] Of LongInt;
    DefScope : PScope;
    InitS : LongInt;          { constructeur : debut de la liste d'initialisation (':') }
    TryBody : Boolean;
  End;

  TTParam = Record
    Name : LongInt;
    IsType : Boolean;
    NTy : PType;              { type du parametre non-type }
    NTyS, NTyE : LongInt;     { jetons du type du parametre non-type }
    DefS, DefE : LongInt;     { argument par defaut }
    IsTT : Boolean;           { parametre template de template }
    Pack : Boolean;
  End;

  PInst = ^TInst;
  TInst = Record
    NA : LongInt;
    A : Array[0..MAX_TARGS - 1] Of PType;
    AV : Array[0..MAX_TARGS - 1] Of Int64;
    Ty : PType;               { classe }
    S : PSym;                 { fonction }
    Next : PInst;
  End;

  PMDef = ^TMDef;
  TMDef = Record              { definition hors classe d'un membre de template }
    NP : LongInt;
    PN : Array[0..MAX_TARGS - 1] Of LongInt;
    S, E : LongInt;
    Scope : PScope;
    Next : PMDef;
    Spec : Boolean;           { specialisation explicite d'un membre }
  End;

  PSpec = ^TSpec;
  TTmpl = Record
    NP : LongInt;
    P : Array[0..MAX_TARGS - 1] Of TTParam;
    S, E : LongInt;           { jetons de la declaration (apres template<...>) }
    Scope : PScope;           { portee de declaration }
    IsClass : Boolean;
    IsAlias : Boolean;        { template<...> using X = ... }
    IsVar : Boolean;
    Insts : PInst;
    MDefs, MDLast : PMDef;
    Specs : PSpec;
    Pattern : PSym;           { fonction : signature avec parametres TY_TPARAM }
    TU : LongInt;
    Lib : Boolean;
    Dummy : LongInt;
  End;

  TSpec = Record              { specialisation partielle ou explicite de classe }
    T : PTmpl;                { parametres propres (Nil si explicite) }
    NA : LongInt;
    A : Array[0..MAX_TARGS - 1] Of PType;
    AV : Array[0..MAX_TARGS - 1] Of Int64;
    S, E : LongInt;
    Scope : PScope;
    Next : PSpec;
  End;

  TSym = Record
    Kind, Name : LongInt;
    Scope : PScope;
    Ty : PType;
    HNext, SNext, Over : PSym;
    MNext : PSym;             { ordre des membres d'une classe }
    Flags : LongInt;
    Access : LongInt;
    Stor, Ofs : LongInt;
    Link : LongInt;
    VSlot, VGrp : LongInt;
    BodyS, BodyE : LongInt;
    BodyScope : PScope;
    FI : PFInfo;
    Tmpl : PTmpl;
    Alias : PSym;
    CVal : Int64;
    InitS, InitE : LongInt;   { initialiseur (champ : NSDMI ; variable statique de classe) }
    InitScope : PScope;
    Intr : LongInt;           { fonction integree (__builtin...) }
    Imp : LongInt;            { importation de DLL + 1 }
    ImpConv : LongInt;
    Ln, Cl : LongInt;
    TU : LongInt;
    TArgsN : LongInt;         { instance de template de fonction : arguments }
    TArgs : PInst;
    Lev : LongInt;            { niveau de la fonction (variables locales) }
    Guard : LongInt;          { variable statique locale : garde }
    Captured : LongInt;       { lambda : variable capturee }
  End;

Var
  { types de base }
  TyVoid, TyBool, TyChar, TySChar, TyUChar, TyShort, TyUShort, TyInt, TyUInt,
  TyLong, TyULong, TyLLong, TyULLong, TyWChar, TyChar16, TyChar32, TyFloat,
  TyDouble, TyLDouble, TyNull, TyErr, TyDep, TyAuto, TyCharP, TyCCharP, TyVoidP,
  TySizeT, TyPtrDiff : PType;
  FuncTypes : PType;
  TypeIdCnt : LongInt;
  ScopeIdCnt : LongInt;
  GlobalScope : PScope;       { portee globale de l'unite en cours }
  StdScope : PScope;          { espace de noms std de l'unite en cours }
  CurTU : LongInt;

Const
  SYM_HASH = 16384;

Var
  SymHash : Array[0..SYM_HASH - 1] Of PSym;

Function NewType(K, Sz, Al : LongInt) : PType;
Var T : PType;
Begin
  New(T);
  FillChar(T^, SizeOf(TType), 0);
  T^.Kind := K; T^.Size := Sz; T^.Align := Al;
  T^.Unq := T;
  Inc(TypeIdCnt);
  T^.Id := TypeIdCnt;
  T^.ArrN := -1;
  NewType := T;
End;

Function Unqual(T : PType) : PType;
Begin
  If T = Nil Then Unqual := Nil Else Unqual := T^.Unq;
End;

{ T avec les qualificatifs C (const) et V (volatile) en plus }
Function Qualify(T : PType; C, V : Boolean) : PType;
Var U, R : PType;
Begin
  If T = Nil Then Begin Qualify := Nil; Exit; End;
  C := C Or T^.Cnst; V := V Or T^.Vol;
  If (C = T^.Cnst) And (V = T^.Vol) Then Begin Qualify := T; Exit; End;
  U := T^.Unq;
  If T^.Kind = TY_ARRAY Then
  Begin
    { const s'applique aux elements }
    R := NewType(TY_ARRAY, 0, 0);
    R^ := T^;
    Inc(TypeIdCnt); R^.Id := TypeIdCnt;
    R^.Base := Qualify(T^.Base, C, V);
    R^.Unq := R; R^.CnstOf := Nil; R^.VolOf := Nil; R^.CVOf := Nil;
    R^.PtrTo := Nil; R^.RefTo := Nil; R^.RRefTo := Nil;
    Qualify := R;
    Exit;
  End;
  If C And V Then
  Begin
    If U^.CVOf = Nil Then
    Begin
      R := NewType(U^.Kind, 0, 0); R^ := U^; Inc(TypeIdCnt); R^.Id := TypeIdCnt;
      R^.Cnst := True; R^.Vol := True; R^.Unq := U;
      R^.CnstOf := Nil; R^.VolOf := Nil; R^.CVOf := Nil; R^.PtrTo := Nil; R^.RefTo := Nil; R^.RRefTo := Nil;
      U^.CVOf := R;
    End;
    Qualify := U^.CVOf;
  End
  Else If C Then
  Begin
    If U^.CnstOf = Nil Then
    Begin
      R := NewType(U^.Kind, 0, 0); R^ := U^; Inc(TypeIdCnt); R^.Id := TypeIdCnt;
      R^.Cnst := True; R^.Vol := False; R^.Unq := U;
      R^.CnstOf := Nil; R^.VolOf := Nil; R^.CVOf := Nil; R^.PtrTo := Nil; R^.RefTo := Nil; R^.RRefTo := Nil;
      U^.CnstOf := R;
    End;
    Qualify := U^.CnstOf;
  End
  Else If V Then
  Begin
    If U^.VolOf = Nil Then
    Begin
      R := NewType(U^.Kind, 0, 0); R^ := U^; Inc(TypeIdCnt); R^.Id := TypeIdCnt;
      R^.Cnst := False; R^.Vol := True; R^.Unq := U;
      R^.CnstOf := Nil; R^.VolOf := Nil; R^.CVOf := Nil; R^.PtrTo := Nil; R^.RefTo := Nil; R^.RRefTo := Nil;
      U^.VolOf := R;
    End;
    Qualify := U^.VolOf;
  End
  Else Qualify := U;
End;

Function ConstOf(T : PType) : PType;
Begin
  ConstOf := Qualify(T, True, False);
End;

Function PtrTo(T : PType) : PType;
Var P : PType;
Begin
  If T^.PtrTo = Nil Then
  Begin
    P := NewType(TY_PTR, 4, 4);
    P^.Base := T;
    T^.PtrTo := P;
  End;
  PtrTo := T^.PtrTo;
End;

Function RefTo(T : PType) : PType;
Var P : PType;
Begin
  If (T^.Kind = TY_REF) Or (T^.Kind = TY_RREF) Then Begin RefTo := RefTo(T^.Base); Exit; End;
  If T^.RefTo = Nil Then
  Begin
    P := NewType(TY_REF, 4, 4);
    P^.Base := T;
    T^.RefTo := P;
  End;
  RefTo := T^.RefTo;
End;

Function RRefTo(T : PType) : PType;
Var P : PType;
Begin
  If T^.Kind = TY_REF Then Begin RRefTo := T; Exit; End;
  If T^.Kind = TY_RREF Then Begin RRefTo := T; Exit; End;
  If T^.RRefTo = Nil Then
  Begin
    P := NewType(TY_RREF, 4, 4);
    P^.Base := T;
    T^.RRefTo := P;
  End;
  RRefTo := T^.RRefTo;
End;

Function ArrayOf(T : PType; N : LongInt) : PType;
Var P : PType;
Begin
  P := NewType(TY_ARRAY, 0, T^.Align);
  P^.Base := T;
  P^.ArrN := N;
  If N >= 0 Then P^.Size := T^.Size * N Else P^.Size := 0;
  If P^.Align = 0 Then P^.Align := 1;
  ArrayOf := P;
End;

Function IsRef(T : PType) : Boolean;
Begin
  IsRef := (T <> Nil) And ((T^.Kind = TY_REF) Or (T^.Kind = TY_RREF));
End;

Function NoRef(T : PType) : PType;
Begin
  If IsRef(T) Then NoRef := T^.Base Else NoRef := T;
End;

Function IsIntegral(T : PType) : Boolean;
Begin
  IsIntegral := (T <> Nil) And (T^.Kind >= TY_BOOL) And (T^.Kind <= TY_CHAR32);
End;

Function IsFloat(T : PType) : Boolean;
Begin
  IsFloat := (T <> Nil) And (T^.Kind >= TY_FLOAT) And (T^.Kind <= TY_LDOUBLE);
End;

Function IsArith(T : PType) : Boolean;
Begin
  IsArith := IsIntegral(T) Or IsFloat(T);
End;

Function IsEnum(T : PType) : Boolean;
Begin
  IsEnum := (T <> Nil) And (T^.Kind = TY_ENUM);
End;

Function IsPtr(T : PType) : Boolean;
Begin
  IsPtr := (T <> Nil) And (T^.Kind = TY_PTR);
End;

Function IsClass(T : PType) : Boolean;
Begin
  IsClass := (T <> Nil) And (T^.Kind = TY_CLASS);
End;

Function IsScalar(T : PType) : Boolean;
Begin
  IsScalar := (T <> Nil) And (IsArith(T) Or (T^.Kind In [TY_ENUM, TY_PTR, TY_NULLPTR, TY_MEMPTR]));
End;

Function IsVoid(T : PType) : Boolean;
Begin
  IsVoid := (T <> Nil) And (T^.Kind = TY_VOID);
End;

Function IsUnsignedT(T : PType) : Boolean;
Begin
  IsUnsignedT := (T <> Nil) And (T^.Kind In [TY_BOOL, TY_UCHAR, TY_USHORT, TY_UINT, TY_ULONG, TY_ULLONG,
    TY_WCHAR, TY_CHAR16, TY_CHAR32, TY_PTR]);
End;

Function Is64(T : PType) : Boolean;
Begin
  Is64 := (T <> Nil) And (T^.Kind In [TY_LLONG, TY_ULLONG]);
End;

Function IsDependent(T : PType) : Boolean; Forward;

{ ---------------- types de fonctions (uniques) ---------------- }

Function SameType(A, B : PType) : Boolean; Forward;

Function FuncType(Ret : PType; NP : LongInt; Var PT : TTypeArr; Variadic, FCnst : Boolean) : PType;
Var F : PType; I : LongInt; Ok : Boolean;
Begin
  F := FuncTypes;
  While F <> Nil Do
  Begin
    If (F^.NP = NP) And (F^.Variadic = Variadic) And (F^.FCnst = FCnst) And SameType(F^.Base, Ret) Then
    Begin
      Ok := True;
      For I := 0 To NP - 1 Do
        If Not SameType(F^.PT^[I], PT[I]) Then Begin Ok := False; Break; End;
      If Ok Then Begin FuncType := F; Exit; End;
    End;
    F := F^.FNext;
  End;
  F := NewType(TY_FUNC, 1, 1);
  F^.Base := Ret;
  F^.NP := NP;
  GetMem(F^.PT, (NP + 1) * SizeOf(PType));
  For I := 0 To NP - 1 Do F^.PT^[I] := PT[I];
  F^.Variadic := Variadic;
  F^.FCnst := FCnst;
  F^.FNext := FuncTypes;
  FuncTypes := F;
  FuncType := F;
End;

Function SameTArgs(NA : LongInt; Var A1 : Array Of PType; Var V1 : Array Of Int64;
  Var A2 : Array Of PType; Var V2 : Array Of Int64) : Boolean;
Var I : LongInt;
Begin
  SameTArgs := False;
  For I := 0 To NA - 1 Do
  Begin
    If (A1[I] = Nil) <> (A2[I] = Nil) Then Exit;
    If A1[I] = Nil Then Begin If V1[I] <> V2[I] Then Exit; End
    Else If Not SameType(A1[I], A2[I]) Then Exit;
  End;
  SameTArgs := True;
End;

Function SameType(A, B : PType) : Boolean;
Var I : LongInt;
Begin
  SameType := False;
  If A = B Then Begin SameType := True; Exit; End;
  If (A = Nil) Or (B = Nil) Then Exit;
  If (A^.Kind <> B^.Kind) Or (A^.Cnst <> B^.Cnst) Or (A^.Vol <> B^.Vol) Then Exit;
  Case A^.Kind Of
    TY_PTR, TY_REF, TY_RREF : SameType := SameType(A^.Base, B^.Base);
    TY_ARRAY : SameType := (A^.ArrN = B^.ArrN) And SameType(A^.Base, B^.Base);
    TY_FUNC :
      Begin
        If (A^.NP <> B^.NP) Or (A^.Variadic <> B^.Variadic) Or (A^.FCnst <> B^.FCnst) Then Exit;
        If Not SameType(A^.Base, B^.Base) Then Exit;
        For I := 0 To A^.NP - 1 Do If Not SameType(A^.PT^[I], B^.PT^[I]) Then Exit;
        SameType := True;
      End;
    TY_CLASS :
      Begin
        If A^.Unq = B^.Unq Then Begin SameType := True; Exit; End;
        { instances de motifs : meme template et memes arguments }
        If (A^.Cls <> Nil) And (B^.Cls <> Nil) And (A^.Cls^.TmplOf <> Nil) And
          (A^.Cls^.TmplOf = B^.Cls^.TmplOf) And (A^.Cls^.NTA = B^.Cls^.NTA) And
          (A^.Cls^.IsPattern Or B^.Cls^.IsPattern) Then
          SameType := SameTArgs(A^.Cls^.NTA, A^.Cls^.TA, A^.Cls^.TAV, B^.Cls^.TA, B^.Cls^.TAV);
      End;
    TY_ENUM : SameType := A^.Unq = B^.Unq;
    TY_TPARAM : SameType := A^.TPIdx = B^.TPIdx;
    TY_MEMPTR : SameType := SameType(A^.Base, B^.Base) And SameType(A^.MemCls, B^.MemCls);
  Else
    SameType := A^.Unq = B^.Unq;
  End;
End;

Function SameUnq(A, B : PType) : Boolean;
Begin
  SameUnq := SameType(Unqual(A), Unqual(B));
End;

Function IsDependent(T : PType) : Boolean;
Var I : LongInt;
Begin
  IsDependent := False;
  If T = Nil Then Exit;
  Case T^.Kind Of
    TY_TPARAM, TY_DEP : IsDependent := True;
    TY_PTR, TY_REF, TY_RREF : IsDependent := IsDependent(T^.Base);
    TY_ARRAY : IsDependent := (T^.ArrN <= -2) Or IsDependent(T^.Base);
    TY_FUNC :
      Begin
        If IsDependent(T^.Base) Then Begin IsDependent := True; Exit; End;
        For I := 0 To T^.NP - 1 Do If IsDependent(T^.PT^[I]) Then Begin IsDependent := True; Exit; End;
      End;
    TY_CLASS : IsDependent := (T^.Cls <> Nil) And T^.Cls^.IsPattern;
  End;
End;

{ ---------------- portees et symboles ---------------- }

Function NewScope(Kind : LongInt; Parent : PScope) : PScope;
Var S : PScope;
Begin
  New(S);
  FillChar(S^, SizeOf(TScope), 0);
  S^.Kind := Kind;
  S^.Parent := Parent;
  Inc(ScopeIdCnt);
  S^.Id := ScopeIdCnt;
  S^.TU := CurTU;
  NewScope := S;
End;

Function HashOf(Sc : PScope; Name : LongInt) : LongInt;
Begin
  HashOf := ((Sc^.Id * 7919) Xor (Name * 31)) And (SYM_HASH - 1);
End;

Function NewSym(Kind, Name : LongInt) : PSym;
Var S : PSym;
Begin
  New(S);
  FillChar(S^, SizeOf(TSym), 0);
  S^.Kind := Kind;
  S^.Name := Name;
  S^.TU := CurTU;
  NewSym := S;
End;

{ premier symbole de ce nom dans la portee (sans remonter) }
Function FindLocal(Sc : PScope; Name : LongInt) : PSym;
Var S : PSym;
Begin
  FindLocal := Nil;
  If (Sc = Nil) Or (Name <= 0) Then Exit;
  S := SymHash[HashOf(Sc, Name)];
  While S <> Nil Do
  Begin
    If (S^.Scope = Sc) And (S^.Name = Name) Then Begin FindLocal := S; Exit; End;
    S := S^.HNext;
  End;
End;

{ ajoute S a la portee (en tete de la liste du hachage) }
Procedure AddSym(Sc : PScope; S : PSym);
Var H : LongInt;
Begin
  S^.Scope := Sc;
  If S^.Name > 0 Then
  Begin
    H := HashOf(Sc, S^.Name);
    S^.HNext := SymHash[H];
    SymHash[H] := S;
  End;
  S^.SNext := Nil;
  If Sc^.Last = Nil Then Sc^.First := S Else Sc^.Last^.SNext := S;
  Sc^.Last := S;
End;

{ ajoute une surcharge (ou un premier symbole) }
Procedure AddOverload(Sc : PScope; S : PSym);
Var F, P : PSym;
Begin
  F := FindLocal(Sc, S^.Name);
  While (F <> Nil) And Not (F^.Kind In [SK_FUNC, SK_TEMPLATE]) Do
  Begin
    { chercher un autre symbole du meme nom qui soit une fonction }
    P := F^.HNext;
    F := Nil;
    While P <> Nil Do
    Begin
      If (P^.Scope = Sc) And (P^.Name = S^.Name) Then Begin F := P; Break; End;
      P := P^.HNext;
    End;
    If F = Nil Then Break;
  End;
  If (F = Nil) Then Begin AddSym(Sc, S); Exit; End;
  P := F;
  While P^.Over <> Nil Do P := P^.Over;
  P^.Over := S;
  S^.Scope := Sc;
  S^.SNext := Nil;
  If Sc^.Last = Nil Then Sc^.First := S Else Sc^.Last^.SNext := S;
  Sc^.Last := S;
End;

{ ---------------- noms des types (messages, liens) ---------------- }

Type
  TKeyAcc = Record
    S : String;
    H : LongInt;
    Over : Boolean;
  End;

Procedure KInit(Var K : TKeyAcc);
Begin
  K.S := ''; K.H := 0; K.Over := False;
End;

Procedure KAdd(Var K : TKeyAcc; Const P : String);
Var I : LongInt;
Begin
  If Not K.Over And (Length(K.S) + Length(P) <= 190) Then K.S := K.S + P
  Else
  Begin
    K.Over := True;
    For I := 1 To Length(P) Do K.H := ((K.H Shl 5) - K.H + Ord(P[I])) And $7FFFFFFF;
  End;
End;

Function KStr(Var K : TKeyAcc) : String;
Begin
  If K.Over Then KStr := K.S + '#' + HexStr8(K.H) Else KStr := K.S;
End;

Procedure TypeKey(Var K : TKeyAcc; T : PType); Forward;

Procedure ScopeKey(Var K : TKeyAcc; Sc : PScope);
Begin
  If Sc = Nil Then Exit;
  Case Sc^.Kind Of
    SC_NS :
      Begin
        If Sc^.Sym = Nil Then Exit;   { global }
        ScopeKey(K, Sc^.Parent);
        If Sc^.Name > 0 Then KAdd(K, NameOf(Sc^.Name)) Else KAdd(K, '(anonyme' + IStr(Sc^.TU) + ')');
        KAdd(K, '::');
      End;
    SC_CLASS :
      Begin
        If Sc^.Cls <> Nil Then
        Begin
          TypeKey(K, Sc^.Cls);
          KAdd(K, '::');
        End;
      End;
    SC_TMPL : ScopeKey(K, Sc^.Parent);
    SC_FUNC, SC_BLOCK :
      Begin
        If Sc^.Fn <> Nil Then
        Begin
          ScopeKey(K, Sc^.Fn^.Scope);
          KAdd(K, NameOf(Sc^.Fn^.Name) + '#' + IStr(Sc^.Id) + '::');
        End
        Else ScopeKey(K, Sc^.Parent);
      End;
  End;
End;

Procedure TArgsKey(Var K : TKeyAcc; N : LongInt; Var A : Array Of PType; Var AV : Array Of Int64);
Var I : LongInt;
Begin
  KAdd(K, '<');
  For I := 0 To N - 1 Do
  Begin
    If I > 0 Then KAdd(K, ',');
    If A[I] = Nil Then KAdd(K, I64Str(AV[I])) Else TypeKey(K, A[I]);
  End;
  KAdd(K, '>');
End;

Function BuiltinName(K : LongInt) : String;
Begin
  Case K Of
    TY_VOID : BuiltinName := 'void';
    TY_BOOL : BuiltinName := 'bool';
    TY_CHAR : BuiltinName := 'char';
    TY_SCHAR : BuiltinName := 'signed char';
    TY_UCHAR : BuiltinName := 'unsigned char';
    TY_SHORT : BuiltinName := 'short';
    TY_USHORT : BuiltinName := 'unsigned short';
    TY_INT : BuiltinName := 'int';
    TY_UINT : BuiltinName := 'unsigned int';
    TY_LONG : BuiltinName := 'long';
    TY_ULONG : BuiltinName := 'unsigned long';
    TY_LLONG : BuiltinName := 'long long';
    TY_ULLONG : BuiltinName := 'unsigned long long';
    TY_WCHAR : BuiltinName := 'wchar_t';
    TY_CHAR16 : BuiltinName := 'char16_t';
    TY_CHAR32 : BuiltinName := 'char32_t';
    TY_FLOAT : BuiltinName := 'float';
    TY_DOUBLE : BuiltinName := 'double';
    TY_LDOUBLE : BuiltinName := 'long double';
    TY_NULLPTR : BuiltinName := 'std::nullptr_t';
    TY_AUTO : BuiltinName := 'auto';
    TY_DEP : BuiltinName := '<d' + #130 + 'pendant>';
    TY_ERR : BuiltinName := '<erreur>';
  Else BuiltinName := '?';
  End;
End;

Procedure TypeKey(Var K : TKeyAcc; T : PType);
Var I : LongInt; C : PClassInfo;
Begin
  If T = Nil Then Begin KAdd(K, '?'); Exit; End;
  If T^.Cnst And Not (T^.Kind In [TY_PTR]) Then KAdd(K, 'const ');
  If T^.Vol And Not (T^.Kind In [TY_PTR]) Then KAdd(K, 'volatile ');
  Case T^.Kind Of
    TY_PTR :
      Begin
        If T^.Base^.Kind = TY_FUNC Then
        Begin
          TypeKey(K, T^.Base^.Base);
          KAdd(K, '(*)(');
          For I := 0 To T^.Base^.NP - 1 Do
          Begin
            If I > 0 Then KAdd(K, ',');
            TypeKey(K, T^.Base^.PT^[I]);
          End;
          If T^.Base^.Variadic Then KAdd(K, ',...');
          KAdd(K, ')');
        End
        Else
        Begin
          TypeKey(K, T^.Base);
          KAdd(K, '*');
        End;
        If T^.Cnst Then KAdd(K, ' const');
      End;
    TY_REF : Begin TypeKey(K, T^.Base); KAdd(K, '&'); End;
    TY_RREF : Begin TypeKey(K, T^.Base); KAdd(K, '&&'); End;
    TY_ARRAY :
      Begin
        TypeKey(K, T^.Base);
        If T^.ArrN >= 0 Then KAdd(K, '[' + IStr(T^.ArrN) + ']') Else KAdd(K, '[]');
      End;
    TY_FUNC :
      Begin
        TypeKey(K, T^.Base);
        KAdd(K, '(');
        For I := 0 To T^.NP - 1 Do
        Begin
          If I > 0 Then KAdd(K, ',');
          TypeKey(K, T^.PT^[I]);
        End;
        If T^.Variadic Then KAdd(K, ',...');
        KAdd(K, ')');
      End;
    TY_CLASS, TY_ENUM :
      Begin
        C := T^.Cls;
        If C = Nil Then KAdd(K, '?')
        Else If (C^.Key <> '') And Not C^.IsPattern Then KAdd(K, C^.Key)
        Else
        Begin
          If C^.Scope <> Nil Then ScopeKey(K, C^.Scope^.Parent);
          KAdd(K, NameOf(C^.Name));
          If C^.TmplOf <> Nil Then TArgsKey(K, C^.NTA, C^.TA, C^.TAV);
        End;
      End;
    TY_TPARAM : KAdd(K, NameOf(T^.TPName));
    TY_MEMPTR : Begin TypeKey(K, T^.Base); KAdd(K, ' '); TypeKey(K, T^.MemCls); KAdd(K, '::*'); End;
  Else
    KAdd(K, BuiltinName(T^.Kind));
  End;
End;

Function TypeStr(T : PType) : String;
Var K : TKeyAcc;
Begin
  KInit(K);
  TypeKey(K, T);
  TypeStr := KStr(K);
End;

{ nom qualifie d'un symbole }
Function SymQName(S : PSym) : String;
Var K : TKeyAcc;
Begin
  KInit(K);
  ScopeKey(K, S^.Scope);
  If S^.Flags And SF_DTOR <> 0 Then KAdd(K, '~');
  KAdd(K, NameOf(S^.Name));
  SymQName := KStr(K);
End;

{ nom de lien d'une fonction : nom qualifie et types des parametres }
Function FuncKey(S : PSym) : String;
Var K : TKeyAcc; I : LongInt; T : PType;
Begin
  KInit(K);
  If (S^.Flags And SF_STATIC <> 0) And (S^.Flags And SF_MEMBER = 0) Then KAdd(K, '[' + IStr(S^.TU) + ']');
  If S^.Flags And SF_EXTC <> 0 Then
  Begin
    KAdd(K, NameOf(S^.Name));
    FuncKey := KStr(K);
    Exit;
  End;
  ScopeKey(K, S^.Scope);
  If S^.Flags And SF_DTOR <> 0 Then KAdd(K, '~');
  KAdd(K, NameOf(S^.Name));
  If S^.TArgs <> Nil Then TArgsKey(K, S^.TArgs^.NA, S^.TArgs^.A, S^.TArgs^.AV);
  T := S^.Ty;
  KAdd(K, '(');
  If T <> Nil Then
  Begin
    For I := 0 To T^.NP - 1 Do
    Begin
      If I > 0 Then KAdd(K, ',');
      TypeKey(K, T^.PT^[I]);
    End;
    If T^.Variadic Then KAdd(K, ',...');
  End;
  KAdd(K, ')');
  If (T <> Nil) And T^.FCnst Then KAdd(K, ' const');
  { les conversions se distinguent par leur resultat }
  If (S^.Flags And SF_CONV <> 0) And (T <> Nil) Then Begin KAdd(K, '->'); TypeKey(K, T^.Base); End;
  If (S^.TArgs <> Nil) And (T <> Nil) Then Begin KAdd(K, '->'); TypeKey(K, T^.Base); End;
  FuncKey := KStr(K);
End;

{ ---------------- table des liens (entre unites) ---------------- }

Const
  LK_FUNC = 1; LK_VAR = 2; LK_VTBL = 3; LK_TI = 4; LK_GUARD = 5;
  LINK_HASH = 8192;

Type
  TLink = Record
    Key : LongInt;            { NameId du nom long }
    Kind : LongInt;
    Fn : LongInt;             { fonction }
    Stor, Ofs, Size : LongInt;{ variable / donnees }
    Def : PSym;               { definition (corps a compiler) }
    Defined : Boolean;
    Used : Boolean;
    Queued : Boolean;
    Next : LongInt;
    Ty : PType;
    Dummy : LongInt;
  End;
  TLinkArr = Array[0..$FFFFF] Of TLink;
  PLinkArr = ^TLinkArr;

Var
  Links : PLinkArr;
  LinkCnt, LinkCap : LongInt;
  LinkHead : Array[0..LINK_HASH - 1] Of LongInt;

Function LinkFind(Kind : LongInt; Const Key : String) : LongInt;
Var Id, H, I : LongInt;
Begin
  Id := NameId(Key);
  H := (Id * 13 + Kind) And (LINK_HASH - 1);
  I := LinkHead[H];
  While I > 0 Do
  Begin
    If (Links^[I].Key = Id) And (Links^[I].Kind = Kind) Then Begin LinkFind := I; Exit; End;
    I := Links^[I].Next;
  End;
  Inc(LinkCnt);
  If LinkCnt >= LinkCap Then Grow(Pointer(Links), LinkCap, LinkCnt + 1, SizeOf(TLink));
  FillChar(Links^[LinkCnt], SizeOf(TLink), 0);
  Links^[LinkCnt].Key := Id;
  Links^[LinkCnt].Kind := Kind;
  Links^[LinkCnt].Ofs := -1;
  Links^[LinkCnt].Next := LinkHead[H];
  LinkHead[H] := LinkCnt;
  LinkFind := LinkCnt;
End;

{ ---------------- types de base ---------------- }

Procedure InitTypes;
Begin
  TyVoid := NewType(TY_VOID, 1, 1);
  TyBool := NewType(TY_BOOL, 1, 1);
  TyChar := NewType(TY_CHAR, 1, 1);
  TySChar := NewType(TY_SCHAR, 1, 1);
  TyUChar := NewType(TY_UCHAR, 1, 1);
  TyShort := NewType(TY_SHORT, 2, 2);
  TyUShort := NewType(TY_USHORT, 2, 2);
  TyInt := NewType(TY_INT, 4, 4);
  TyUInt := NewType(TY_UINT, 4, 4);
  TyLong := NewType(TY_LONG, 4, 4);
  TyULong := NewType(TY_ULONG, 4, 4);
  TyLLong := NewType(TY_LLONG, 8, 4);
  TyULLong := NewType(TY_ULLONG, 8, 4);
  TyWChar := NewType(TY_WCHAR, 2, 2);
  TyChar16 := NewType(TY_CHAR16, 2, 2);
  TyChar32 := NewType(TY_CHAR32, 4, 4);
  TyFloat := NewType(TY_FLOAT, 4, 4);
  TyDouble := NewType(TY_DOUBLE, 8, 4);
  TyLDouble := NewType(TY_LDOUBLE, 8, 4);
  TyNull := NewType(TY_NULLPTR, 4, 4);
  TyErr := NewType(TY_ERR, 4, 4);
  TyDep := NewType(TY_DEP, 4, 4);
  TyAuto := NewType(TY_AUTO, 4, 4);
  TyCharP := PtrTo(TyChar);
  TyCCharP := PtrTo(ConstOf(TyChar));
  TyVoidP := PtrTo(TyVoid);
  TySizeT := TyUInt;
  TyPtrDiff := TyInt;
End;

{ ---------------- valeurs : sortes de l'IR ---------------- }

Function VKOf(T : PType) : LongInt;
Begin
  T := NoRef(T);
  If T = Nil Then Begin VKOf := VK_I4; Exit; End;
  Case T^.Kind Of
    TY_VOID : VKOf := VK_NONE;
    TY_LLONG, TY_ULLONG : VKOf := VK_I8;
    TY_FLOAT, TY_DOUBLE, TY_LDOUBLE : VKOf := VK_R8;
  Else
    VKOf := VK_I4;
  End;
End;

{ taille d'une valeur sur la pile d'evaluation }
Function VSize(T : PType) : LongInt;
Begin
  Case VKOf(T) Of
    VK_NONE : VSize := 0;
    VK_I8, VK_R8 : VSize := 8;
  Else VSize := 4;
  End;
End;

Function MemOf(T : PType) : LongInt;
Begin
  T := NoRef(T);
  Case T^.Kind Of
    TY_CHAR, TY_SCHAR : MemOf := M_I1;
    TY_BOOL, TY_UCHAR : MemOf := M_U1;
    TY_SHORT : MemOf := M_I2;
    TY_USHORT, TY_WCHAR, TY_CHAR16 : MemOf := M_U2;
    TY_LLONG, TY_ULLONG : MemOf := M_I8;
    TY_FLOAT : MemOf := M_R4;
    TY_DOUBLE, TY_LDOUBLE : MemOf := M_R8;
    TY_ENUM : If T^.Base <> Nil Then MemOf := MemOf(T^.Base) Else MemOf := M_I4;
    TY_CLASS, TY_ARRAY : MemOf := M_ST;
  Else
    MemOf := M_I4;
  End;
End;

Function MemSz(M, Sz : LongInt) : LongInt;
Begin
  Case M Of
    M_I1, M_U1 : MemSz := 1;
    M_I2, M_U2 : MemSz := 2;
    M_I8, M_R8 : MemSz := 8;
    M_R4 : MemSz := 4;
    M_ST : MemSz := Sz;
  Else MemSz := 4;
  End;
End;

{ sorte d'operation (OK_*) d'un type arithmetique deja promu }
Function OKOf(T : PType) : LongInt;
Begin
  T := NoRef(T);
  Case T^.Kind Of
    TY_LLONG : OKOf := OK_I8;
    TY_ULLONG : OKOf := OK_U8;
    TY_FLOAT, TY_DOUBLE, TY_LDOUBLE : OKOf := OK_R8;
    TY_UINT, TY_ULONG, TY_PTR, TY_NULLPTR : OKOf := OK_U4;
    TY_ENUM : If (T^.Base <> Nil) Then OKOf := OKOf(T^.Base) Else OKOf := OK_I4;
  Else
    If IsUnsignedT(T) And (T^.Size >= 4) Then OKOf := OK_U4 Else OKOf := OK_I4;
  End;
End;

{ code de conversion C_* d'un type }
Function CKOf(T : PType) : LongInt;
Begin
  T := NoRef(T);
  Case T^.Kind Of
    TY_CHAR, TY_SCHAR : CKOf := C_I1;
    TY_UCHAR : CKOf := C_U1;
    TY_SHORT : CKOf := C_I2;
    TY_USHORT, TY_WCHAR, TY_CHAR16 : CKOf := C_U2;
    TY_INT, TY_LONG : CKOf := C_I4;
    TY_UINT, TY_ULONG, TY_CHAR32, TY_PTR, TY_NULLPTR : CKOf := C_U4;
    TY_LLONG : CKOf := C_I8;
    TY_ULLONG : CKOf := C_U8;
    TY_FLOAT : CKOf := C_R4;
    TY_DOUBLE, TY_LDOUBLE : CKOf := C_R8;
    TY_BOOL : CKOf := C_U1;
    TY_ENUM : If T^.Base <> Nil Then CKOf := CKOf(T^.Base) Else CKOf := C_I4;
  Else CKOf := C_I4;
  End;
End;

{ classe complete ? }
Function ClassOf(T : PType) : PClassInfo;
Begin
  T := NoRef(T);
  If (T <> Nil) And (T^.Kind = TY_CLASS) Then ClassOf := T^.Cls Else ClassOf := Nil;
End;

{ B est une base (directe ou non) de D ; Ofs : position de B dans D }
Function BaseOffset(D, B : PType; Var Ofs : LongInt) : Boolean;
Var C : PClassInfo; I, O : LongInt;
Begin
  BaseOffset := False;
  D := Unqual(D); B := Unqual(B);
  If (D = Nil) Or (B = Nil) Then Exit;
  If SameType(D, B) Then Begin Ofs := 0; BaseOffset := True; Exit; End;
  C := ClassOf(D);
  If C = Nil Then Exit;
  For I := 0 To C^.NB - 1 Do
    If BaseOffset(C^.B[I].Ty, B, O) Then
    Begin
      Ofs := C^.B[I].Ofs + O;
      BaseOffset := True;
      Exit;
    End;
End;

Function IsBaseOf(B, D : PType) : Boolean;
Var O : LongInt;
Begin
  IsBaseOf := (ClassOf(B) <> Nil) And (ClassOf(D) <> Nil) And BaseOffset(D, B, O);
End;
{ ==================================================================== }
{ Partie 4 - Analyse : curseur, recherche des noms, declarations       }
{ ==================================================================== }
{ Analyse descendante recursive. Les declarations sont traitees au fil }
{ de l'eau ; les corps des fonctions, les arguments par defaut, les    }
{ initialiseurs de membres et les templates sont gardes comme          }
{ intervalles de jetons et relus plus tard (une fonction n'est         }
{ traduite qu'une fois toute l'unite lue ; un template a chaque        }
{ instanciation, avec ses parametres lies dans une portee SC_TMPL).    }
{ Les expressions forment un arbre type (TNode) construit pendant      }
{ l'analyse ; la partie 6 en produit le code.                          }
{ ==================================================================== }

Const
  N_INT = 1; N_FLT = 2; N_STR = 3; N_VAR = 4; N_FIELD = 5; N_DEREF = 6;
  N_ADDR = 7; N_BIN = 8; N_CMP = 9; N_LAND = 10; N_LOR = 11; N_NOT = 12;
  N_NEG = 13; N_BITNOT = 14; N_COND = 15; N_ASSIGN = 16; N_OPASSIGN = 17;
  N_INCDEC = 18; N_CAST = 19; N_CALL = 20; N_COMMA = 21; N_CONSTRUCT = 22;
  N_NEW = 23; N_DELETE = 24; N_THROW = 25; N_TYPEID = 26; N_DYNCAST = 27;
  N_LAMBDA = 28; N_VAARG = 29; N_OVL = 30; N_TYPE = 31; N_INITLIST = 32;
  N_BASEADJ = 33; N_PTRADD = 34; N_PTRDIFF = 35; N_DECAY = 36; N_FUNCADDR = 37;
  N_NULLV = 38; N_SLOT = 39; N_BUILTIN = 40; N_VALINIT = 41; N_COPYOBJ = 42;
  N_CONDOP = 43; N_VACOPY = 44; N_EMPTY = 45; N_ZEROCLS = 46; N_STMTEXPR = 47;

Type
  PNode = ^TNode;
  TNode = Record
    Op : LongInt;
    Ty : PType;
    Lv, Xv : Boolean;
    L, R, X, Args, Next : PNode;
    Sym : PSym;
    IV : Int64;
    DV : Double;
    Aux, Aux2, Aux3 : LongInt;
    Ln, Cl : LongInt;
    TA : PInst;
    Qual : Boolean;           { appel qualifie (pas de liaison dynamique) }
    IsConst : Boolean;        { expression constante (IV valide) }
  End;

  TDeclSpec = Record
    Ty : PType;
    Flags : LongInt;          { SF_* }
    IsTypedef, IsFriend, IsUsing : Boolean;
    Defined : Boolean;        { classe ou enumeration definie }
    HasType : Boolean;
    TagOnly : Boolean;        { "struct X;" }
    ImpDll, ImpName : LongInt;
    ImpConv : LongInt;
    Intr : LongInt;
    Ln, Cl : LongInt;
  End;

  TDeclName = Record
    Name : LongInt;
    Scope : PScope;           { qualification (Nil : non qualifie) }
    IsCtor, IsDtor, IsOper, IsConv : Boolean;
    ConvTy : PType;
    FI : PFInfo;              { parametres du dernier declarateur de fonction }
    IsFunc : Boolean;         { le declarateur le plus externe est une fonction }
    Pure, Deflt, Deleted, Override : Boolean;
    TArgs : PInst;            { f<int> (specialisation explicite) }
    Ln, Cl : LongInt;
    TmplOwner : PSym;         { X<T>::f : template de classe }
    HasTA : Boolean;
  End;

Var
  TP, HalfGT : LongInt;
  CurScope : PScope;
  PatternMode : LongInt;      { > 0 : signature de template (types dependants permis) }
  InTemplHdr : LongInt;
  NmCtor, NmDtor, NmConv, NmThis, NmMain, NmStd, NmOperNew, NmOperDel,
  NmOperNewA, NmOperDelA, NmOperCall, NmOperIdx, NmOperAssign, NmOperArrow,
  NmBegin, NmEnd, NmInitList, NmVaStart, NmVaArg, NmVaEnd, NmVaCopy, NmOverride, NmFinal,
  NmTypeInfo, NmImport, NmIntrinsic, NmOffsetof, NmSizeT, NmDummy, NmDefault0,
  NmBuiltinVaList, NmBadCast, NmSize, NmData, NmLambda, NmGet, NmCdecl, NmStdcall,
  NmAttr, NmDeclspec, NmNullptrT, NmExpect : LongInt;
  LinkageC : LongInt;          { > 0 : extern "C" }
  CurAccess : LongInt;
  FileIsLib : Boolean;
  LastQualTmpl : PSym;         { X<T>:: dependant (definition hors classe) }
  AllowInitParen : Boolean;    { T x(args) : '(' peut ouvrir un initialiseur }

{ ---------------- curseur ---------------- }

Function TK : LongInt;
Begin
  If (HalfGT = TP) Then TK := T_GT Else TK := TokK^[TP];
End;

Function TKAt(I : LongInt) : LongInt;
Begin
  If (I = 0) Then TKAt := TK
  Else If (TP + I >= 0) And (TP + I < TokCnt) Then TKAt := TokK^[TP + I]
  Else TKAt := T_EOF;
End;

Function TNAt(I : LongInt) : LongInt;
Begin
  If (TP + I >= 0) And (TP + I < TokCnt) Then TNAt := TokN^[TP + I] Else TNAt := 0;
End;

Function TN : LongInt;
Begin
  TN := TokN^[TP];
End;

Procedure Next;
Begin
  If HalfGT = TP Then Begin HalfGT := -1; Inc(TP); Exit; End;
  If TokK^[TP] <> T_EOF Then Inc(TP);
End;

Function CurLn : LongInt;
Begin
  CurLn := TokLn^[TP];
End;

Function CurCl : LongInt;
Begin
  CurCl := TokCl^[TP];
End;

Procedure Err(Const Msg : String);
Begin
  ErrorAt(TokLn^[TP], TokCl^[TP], Msg);
End;

Procedure ErrN(N : PNode; Const Msg : String);
Begin
  If N = Nil Then Err(Msg) Else ErrorAt(N^.Ln, N^.Cl, Msg);
End;

Procedure Warn(Const Msg : String);
Begin
  WarnAt(TokLn^[TP], TokCl^[TP], Msg);
End;

Function Accept(K : LongInt) : Boolean;
Begin
  If TK = K Then Begin Next; Accept := True; End Else Accept := False;
End;

Function TokDesc : String;
Begin
  If TK = T_ID Then TokDesc := '''' + NameOf(TN) + ''''
  Else If TK = T_EOF Then TokDesc := 'la fin du fichier'
  Else TokDesc := '''' + TokName(TK) + '''';
End;

Procedure Expect(K : LongInt);
Begin
  If TK = K Then Begin Next; Exit; End;
  Err('''' + TokName(K) + ''' attendu au lieu de ' + TokDesc);
End;

{ '>' qui ferme une liste d'arguments de template (coupe '>>') }
Procedure ExpectGT;
Begin
  If TK = T_GT Then Begin Next; Exit; End;
  If (TokK^[TP] = T_SHR) And (HalfGT <> TP) Then Begin HalfGT := TP; Exit; End;
  If TokK^[TP] = T_GE Then Begin Next; Err('''>'' attendu'); Exit; End;
  Err('''>'' attendu au lieu de ' + TokDesc);
End;

Function IsIdTok(N : LongInt) : Boolean;
Begin
  IsIdTok := (TK = T_ID) And (TN = N);
End;

{ saute un groupe equilibre a partir de ( [ < (le jeton courant) }
Procedure SkipBalanced;
Var D : LongInt; K : LongInt;
Begin
  D := 0;
  Repeat
    K := TokK^[TP];
    If K = T_EOF Then Exit;
    If (K = T_LPAR) Or (K = T_LBRK) Or (K = T_LBRC) Then Inc(D)
    Else If (K = T_RPAR) Or (K = T_RBRK) Or (K = T_RBRC) Then Dec(D);
    HalfGT := -1;
    Inc(TP);
  Until D <= 0;
End;

{ saute jusqu'a ; (inclus) ou une accolade fermante au niveau 0 }
Procedure SkipToSemi;
Var K : LongInt;
Begin
  While True Do
  Begin
    K := TokK^[TP];
    If K = T_EOF Then Exit;
    If K = T_SEMI Then Begin Inc(TP); Exit; End;
    If K = T_RBRC Then Exit;
    If (K = T_LPAR) Or (K = T_LBRK) Or (K = T_LBRC) Then
    Begin
      SkipBalanced;
      If K = T_LBRC Then
      Begin
        { fin d'une definition : ';' facultatif apres }
        If TokK^[TP] = T_SEMI Then Inc(TP);
        Exit;
      End;
      Continue;
    End;
    Inc(TP);
  End;
  HalfGT := -1;
End;

{ ---------------- noeuds ---------------- }

Function NewNode(Op : LongInt; Ty : PType) : PNode;
Var N : PNode;
Begin
  New(N);
  FillChar(N^, SizeOf(TNode), 0);
  N^.Op := Op;
  N^.Ty := Ty;
  N^.Ln := TokLn^[TP];
  N^.Cl := TokCl^[TP];
  NewNode := N;
End;

Function IntNode(V : Int64; Ty : PType) : PNode;
Var N : PNode;
Begin
  N := NewNode(N_INT, Ty);
  N^.IV := V;
  N^.IsConst := True;
  IntNode := N;
End;

Function ErrNode : PNode;
Begin
  ErrNode := IntNode(0, TyErr);
End;

{ ---------------- recherche des noms ---------------- }

Function LookupInClass(C : PType; Name : LongInt) : PSym; Forward;

Function ResolveAlias(S : PSym) : PSym;
Var K : LongInt;
Begin
  K := 0;
  While (S <> Nil) And (S^.Kind = SK_ALIAS) And (K < 20) Do Begin S := S^.Alias; Inc(K); End;
  ResolveAlias := S;
End;

{ recherche dans un espace de noms et ses directives using (profondeur bornee) }
Function LookupInNs(Sc : PScope; Name : LongInt; Depth : LongInt) : PSym;
Var S : PSym; I : LongInt; P : PSym;
Begin
  LookupInNs := Nil;
  If (Sc = Nil) Or (Depth > 6) Then Exit;
  S := FindLocal(Sc, Name);
  If S <> Nil Then Begin LookupInNs := S; Exit; End;
  For I := 0 To Sc^.NUse - 1 Do
  Begin
    S := LookupInNs(Sc^.UseNs[I], Name, Depth + 1);
    If S <> Nil Then Begin LookupInNs := S; Exit; End;
  End;
  { espaces de noms en ligne }
  P := Sc^.First;
  While P <> Nil Do
  Begin
    If (P^.Kind = SK_NAMESPACE) And (P^.BodyScope <> Nil) And P^.BodyScope^.InlineNs Then
    Begin
      S := LookupInNs(P^.BodyScope, Name, Depth + 1);
      If S <> Nil Then Begin LookupInNs := S; Exit; End;
    End;
    P := P^.SNext;
  End;
End;

{ recherche d'un membre dans une classe et ses bases }
Function LookupInClass(C : PType; Name : LongInt) : PSym;
Var CI : PClassInfo; S : PSym; I : LongInt;
Begin
  LookupInClass := Nil;
  CI := ClassOf(C);
  If (CI = Nil) Or (CI^.Scope = Nil) Then Exit;
  S := FindLocal(CI^.Scope, Name);
  If S <> Nil Then Begin LookupInClass := S; Exit; End;
  For I := 0 To CI^.NB - 1 Do
  Begin
    S := LookupInClass(CI^.B[I].Ty, Name);
    If S <> Nil Then Begin LookupInClass := S; Exit; End;
  End;
End;

{ classe qui declare le membre S trouve depuis C (pour le decalage) }
Function LookupOwner(C : PType; S : PSym) : PType;
Var CI : PClassInfo; I : LongInt; R : PType;
Begin
  LookupOwner := Nil;
  CI := ClassOf(C);
  If CI = Nil Then Exit;
  If S^.Scope = CI^.Scope Then Begin LookupOwner := Unqual(NoRef(C)); Exit; End;
  For I := 0 To CI^.NB - 1 Do
  Begin
    R := LookupOwner(CI^.B[I].Ty, S);
    If R <> Nil Then Begin LookupOwner := R; Exit; End;
  End;
End;

{ recherche qualifiee dans une portee (espace de noms ou classe) }
Function LookupQual(Sc : PScope; Name : LongInt) : PSym;
Begin
  If Sc = Nil Then Begin LookupQual := Nil; Exit; End;
  If (Sc^.Kind = SC_CLASS) And (Sc^.Cls <> Nil) And (Sc^.Cls^.Kind = TY_CLASS) Then LookupQual := LookupInClass(Sc^.Cls, Name)
  Else If Sc^.Kind = SC_NS Then LookupQual := LookupInNs(Sc, Name, 0)
  Else LookupQual := FindLocal(Sc, Name);
End;

Var
  LookupScope : PScope;       { portee ou le dernier nom a ete trouve }

{ recherche non qualifiee depuis Sc }
Function LookupFrom(Sc : PScope; Name : LongInt) : PSym;
Var S : PSym;
Begin
  LookupFrom := Nil;
  While Sc <> Nil Do
  Begin
    If Sc^.Kind = SC_CLASS Then S := LookupInClass(Sc^.Cls, Name)
    Else If Sc^.Kind = SC_NS Then S := LookupInNs(Sc, Name, 0)
    Else
    Begin
      S := FindLocal(Sc, Name);
      { instance de template de fonction : son nom designe l'ensemble des
        surcharges de la portee du template (qui contient le template) }
      If (S <> Nil) And (Sc^.Kind = SC_TMPL) And (ResolveAlias(S) <> Nil) And (ResolveAlias(S)^.Kind = SK_FUNC) Then S := Nil;
      If (S = Nil) And (Sc^.NUse > 0) Then S := LookupInNs(Sc, Name, 0);
    End;
    If S <> Nil Then
    Begin
      LookupScope := Sc;
      LookupFrom := S;
      Exit;
    End;
    Sc := Sc^.Parent;
  End;
  { extension : repli sur std }
  If (StdScope <> Nil) Then
  Begin
    S := LookupInNs(StdScope, Name, 0);
    If S <> Nil Then Begin LookupScope := StdScope; LookupFrom := S; End;
  End;
End;

Function Lookup(Name : LongInt) : PSym;
Begin
  Lookup := LookupFrom(CurScope, Name);
End;

{ espace de noms englobant le plus proche }
Function NsScope(Sc : PScope) : PScope;
Begin
  While (Sc <> Nil) And (Sc^.Kind <> SC_NS) Do Sc := Sc^.Parent;
  NsScope := Sc;
End;

{ classe englobante (portee de classe la plus proche) }
Function EnclosingClass(Sc : PScope) : PScope;
Begin
  While (Sc <> Nil) And (Sc^.Kind <> SC_CLASS) And (Sc^.Kind <> SC_NS) Do Sc := Sc^.Parent;
  If (Sc <> Nil) And (Sc^.Kind = SC_CLASS) Then EnclosingClass := Sc Else EnclosingClass := Nil;
End;

{ ---------------- formes utiles ---------------- }

Function IsTypeSym(S : PSym) : Boolean;
Begin
  S := ResolveAlias(S);
  IsTypeSym := (S <> Nil) And ((S^.Kind In [SK_TYPEDEF, SK_CLASS, SK_ENUM]) Or
    ((S^.Kind = SK_TEMPLATE) And (S^.Tmpl <> Nil) And (S^.Tmpl^.IsClass Or S^.Tmpl^.IsAlias)));
End;

Function OperName(K : LongInt) : LongInt;
Begin
  OperName := NameId('operator' + TokName(K));
End;

{ ---------------- declarations anticipees ---------------- }

Function ParseExpr : PNode; Forward;
Function ParseAssign : PNode; Forward;
Function ParseCondExpr : PNode; Forward;
Function ParseTypeId : PType; Forward;
Function ConstEval(N : PNode; Var V : Int64) : Boolean; Forward;
Function ParseConstInt : Int64; Forward;
Procedure ParseDeclaration(Sc : PScope); Forward;
Function InstantiateClass(T : PSym; NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : PType; Forward;
Procedure CompleteClass(T : PType); Forward;
Function ParseTemplateArgs(Tm : PSym; Var NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : Boolean; Forward;
Procedure ParseClassBody(T : PType); Forward;
Function FinishBaseList(T : PType) : Boolean; Forward;
Procedure GlobalVarInit(S : PSym; Init : PNode; InitKind : LongInt); Forward;
Function DeclareFunc(Sc : PScope; Var DS : TDeclSpec; Var DN : TDeclName; FT : PType) : PSym; Forward;
Function ExprTypeOf(N : PNode) : PType; Forward;
Procedure QueueFunc(S : PSym); Forward;
Function NewClassType(Name : LongInt; Sc : PScope; IsUnion, IsStruct : Boolean) : PType; Forward;
Function DecltypeOf(N : PNode) : PType; Forward;

{ ---------------- specificateurs de declaration ---------------- }

{ nom qualifie : A::B<..>::C ; rend la portee de qualification (Sc) et le dernier nom (Nm)
  sans consommer le dernier identificateur }
Function ScopeOfSym(S : PSym) : PScope;
Var CI : PClassInfo;
Begin
  ScopeOfSym := Nil;
  S := ResolveAlias(S);
  If S = Nil Then Exit;
  Case S^.Kind Of
    SK_NAMESPACE : ScopeOfSym := S^.BodyScope;
    SK_CLASS, SK_ENUM, SK_TYPEDEF :
      Begin
        If (S^.Ty <> Nil) And (Unqual(S^.Ty)^.Kind In [TY_CLASS, TY_ENUM]) Then
        Begin
          CI := Unqual(S^.Ty)^.Cls;
          If CI <> Nil Then
          Begin
            If (Unqual(S^.Ty)^.Kind = TY_CLASS) And Not CI^.Complete And Not CI^.Being And (CI^.TmplOf <> Nil) Then
              CompleteClass(Unqual(S^.Ty));
            ScopeOfSym := CI^.Scope;
          End;
        End;
      End;
  End;
End;

Function ScopeOfType(T : PType) : PScope;
Var CI : PClassInfo;
Begin
  ScopeOfType := Nil;
  T := Unqual(NoRef(T));
  If (T = Nil) Or Not (T^.Kind In [TY_CLASS, TY_ENUM]) Then Exit;
  CI := T^.Cls;
  If CI = Nil Then Exit;
  If (T^.Kind = TY_CLASS) And Not CI^.Complete And Not CI^.Being And (CI^.TmplOf <> Nil) Then CompleteClass(T);
  ScopeOfType := CI^.Scope;
End;

Var
  QualDep : Boolean;          { la qualification est dependante (motif) }

{ lit une qualification "A::B::" ; rend la portee ou Nil si aucune ;
  s'arrete devant le dernier identificateur (non suivi de ::) }
Function TypeOfSym(S : PSym) : PType; Forward;

Function ParseNestedQual(Var Sc : PScope; Var Global : Boolean) : Boolean;
Var S : PSym; Save, NA : LongInt; T : PType; A : Array[0..MAX_TARGS - 1] Of PType;
    AV : Array[0..MAX_TARGS - 1] Of Int64; First : Boolean;
Begin
  ParseNestedQual := False;
  Sc := Nil; Global := False; QualDep := False;
  If TK = T_SCOPE Then
  Begin
    Next;
    Sc := GlobalScope;
    Global := True;
    ParseNestedQual := True;
  End;
  First := True;
  While True Do
  Begin
    If TK = K_TEMPLATE Then Next;
    If TK <> T_ID Then Break;
    { identificateur suivi de :: ou de <...>:: }
    If TKAt(1) = T_SCOPE Then
    Begin
      If QualDep Then Begin Next; Next; Continue; End;
      If Sc = Nil Then S := Lookup(TN) Else S := LookupQual(Sc, TN);
      S := ResolveAlias(S);
      If S = Nil Then
      Begin
        If PatternMode > 0 Then Begin QualDep := True; Next; Next; ParseNestedQual := True; Continue; End;
        Err('nom inconnu : ' + NameOf(TN));
        Next; Next;
        Sc := Nil;
        ParseNestedQual := True;
        QualDep := True;
        Continue;
      End;
      If (S^.Kind = SK_TYPEDEF) And (S^.Ty <> Nil) And IsDependent(S^.Ty) Then
      Begin
        QualDep := True; Next; Next; ParseNestedQual := True; Continue;
      End;
      Sc := ScopeOfSym(S);
      If Sc = Nil Then
      Begin
        If (S^.Kind = SK_TYPEDEF) Then Err(NameOf(TN) + ' n''est pas une classe')
        Else Err(NameOf(TN) + ' n''est ni une classe ni un espace de noms');
        QualDep := True;
      End;
      Next; Next;
      ParseNestedQual := True;
      Continue;
    End;
    If TKAt(1) = T_LT Then
    Begin
      If QualDep Then
      Begin
        { sauter <...>:: }
        Save := TP;
        Next;
        S := Nil;
        Break;
      End;
      If Sc = Nil Then S := Lookup(TN) Else S := LookupQual(Sc, TN);
      S := ResolveAlias(S);
      { nom injecte d'un template de classe : le template }
      If (S <> Nil) And (S^.Kind <> SK_TEMPLATE) And (TypeOfSym(S) <> Nil) And (TypeOfSym(S)^.Kind = TY_CLASS) And
        (TypeOfSym(S)^.Cls <> Nil) And (TypeOfSym(S)^.Cls^.TmplOf <> Nil) And (TypeOfSym(S)^.Cls^.Name = TN) Then
        S := TypeOfSym(S)^.Cls^.TmplOf;
      If (S = Nil) Or (S^.Kind <> SK_TEMPLATE) Or Not S^.Tmpl^.IsClass Then Break;
      Save := TP;
      Next; Next;
      If Not ParseTemplateArgs(S, NA, A, AV) Then Begin TP := Save; HalfGT := -1; Break; End;
      If TK <> T_SCOPE Then Begin TP := Save; HalfGT := -1; Break; End;
      Next;
      T := InstantiateClass(S, NA, A, AV);
      ParseNestedQual := True;
      If (T = Nil) Or IsDependent(T) Then Begin QualDep := True; LastQualTmpl := S; Sc := Nil; Continue; End;
      Sc := ScopeOfType(T);
      Continue;
    End;
    Break;
  End;
End;

{ type nomme par un symbole de type }
Function TypeOfSym(S : PSym) : PType;
Begin
  S := ResolveAlias(S);
  TypeOfSym := Nil;
  If S = Nil Then Exit;
  If S^.Kind In [SK_TYPEDEF, SK_CLASS, SK_ENUM] Then TypeOfSym := S^.Ty;
End;

{ applique les qualificatifs et types simples accumules }
Const
  BT_VOID = 1; BT_BOOL = 2; BT_CHAR = 4; BT_SHORT = 8; BT_INT = 16; BT_LONG = 32;
  BT_LONG2 = 64; BT_FLOAT = 128; BT_DOUBLE = 256; BT_SIGNED = 512; BT_UNSIGNED = 1024;
  BT_WCHAR = 2048; BT_CHAR16 = 4096; BT_CHAR32 = 8192; BT_INT64 = 16384; BT_AUTO = 32768;

Function BuiltinFromBits(B : LongInt) : PType;
Begin
  BuiltinFromBits := Nil;
  If B And BT_VOID <> 0 Then BuiltinFromBits := TyVoid
  Else If B And BT_BOOL <> 0 Then BuiltinFromBits := TyBool
  Else If B And BT_WCHAR <> 0 Then BuiltinFromBits := TyWChar
  Else If B And BT_CHAR16 <> 0 Then BuiltinFromBits := TyChar16
  Else If B And BT_CHAR32 <> 0 Then BuiltinFromBits := TyChar32
  Else If B And BT_AUTO <> 0 Then BuiltinFromBits := TyAuto
  Else If B And BT_CHAR <> 0 Then
  Begin
    If B And BT_UNSIGNED <> 0 Then BuiltinFromBits := TyUChar
    Else If B And BT_SIGNED <> 0 Then BuiltinFromBits := TySChar
    Else BuiltinFromBits := TyChar;
  End
  Else If B And BT_FLOAT <> 0 Then BuiltinFromBits := TyFloat
  Else If B And BT_DOUBLE <> 0 Then
  Begin
    If B And BT_LONG <> 0 Then BuiltinFromBits := TyLDouble Else BuiltinFromBits := TyDouble;
  End
  Else If B And BT_SHORT <> 0 Then
  Begin
    If B And BT_UNSIGNED <> 0 Then BuiltinFromBits := TyUShort Else BuiltinFromBits := TyShort;
  End
  Else If (B And BT_LONG2 <> 0) Or (B And BT_INT64 <> 0) Then
  Begin
    If B And BT_UNSIGNED <> 0 Then BuiltinFromBits := TyULLong Else BuiltinFromBits := TyLLong;
  End
  Else If B And BT_LONG <> 0 Then
  Begin
    If B And BT_UNSIGNED <> 0 Then BuiltinFromBits := TyULong Else BuiltinFromBits := TyLong;
  End
  Else If B And (BT_INT Or BT_SIGNED Or BT_UNSIGNED) <> 0 Then
  Begin
    If B And BT_UNSIGNED <> 0 Then BuiltinFromBits := TyUInt Else BuiltinFromBits := TyInt;
  End;
End;

Procedure ParseEnumSpec(Var DS : TDeclSpec); Forward;
Procedure ParseClassSpec(Var DS : TDeclSpec); Forward;

{ chaine litterale courante (pour extern "C", __import) }
Function StrTokVal : String;
Begin
  StrTokVal := SLitStr(TN);
End;

{ attributs [[...]] et __attribute__((...)), __declspec(...) : ignores }
Procedure SkipAttributes;
Begin
  While True Do
  Begin
    If (TK = T_LBRK) And (TKAt(1) = T_LBRK) Then
    Begin
      Next;
      SkipBalanced;
      If TK = T_RBRK Then Next;
      Continue;
    End;
    If (TK = T_ID) And ((TN = NmAttr) Or (TN = NmDeclspec)) And (TKAt(1) = T_LPAR) Then
    Begin
      Next;
      SkipBalanced;
      Continue;
    End;
    If (TK = T_ID) And ((TN = NmCdecl) Or (TN = NmStdcall)) Then Begin Next; Continue; End;
    If (TK = K_ALIGNAS) Then Begin Next; SkipBalanced; Continue; End;
    Break;
  End;
End;

{ specificateur "typename A::B" ou nom de type eventuellement qualifie }
Function ParseNamedType(Var Ty : PType; AllowFail : Boolean) : Boolean;
Var Save, SaveH : LongInt; Sc : PScope; G : Boolean; S : PSym; NA : LongInt; IT : PType;
    A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64;
    Qual : Boolean;
Begin
  ParseNamedType := False;
  Save := TP; SaveH := HalfGT;
  Qual := ParseNestedQual(Sc, G);
  If TK <> T_ID Then Begin TP := Save; HalfGT := SaveH; Exit; End;
  If QualDep Then
  Begin
    If PatternMode > 0 Then
    Begin
      Next;
      If TK = T_LT Then Begin SkipBalanced; End;
      Ty := TyDep;
      ParseNamedType := True;
      Exit;
    End;
    TP := Save; HalfGT := SaveH;
    Exit;
  End;
  If Qual Then S := LookupQual(Sc, TN) Else S := Lookup(TN);
  S := ResolveAlias(S);
  If (S = Nil) Or Not IsTypeSym(S) Then
  Begin
    TP := Save; HalfGT := SaveH;
    Exit;
  End;
  If (S^.Kind <> SK_TEMPLATE) And (TKAt(1) = T_LT) Then
  Begin
    { nom injecte d'un template de classe suivi d'arguments : le template }
    IT := TypeOfSym(S);
    If (IT <> Nil) And (IT^.Kind = TY_CLASS) And (IT^.Cls <> Nil) And (IT^.Cls^.TmplOf <> Nil) And
      (IT^.Cls^.Name = TN) Then S := IT^.Cls^.TmplOf;
  End;
  If S^.Kind = SK_TEMPLATE Then
  Begin
    { template de classe : X<args> ou nom injecte }
    Next;
    If TK <> T_LT Then
    Begin
      { nom de template sans arguments : dans la classe, la classe elle-meme }
      Sc := EnclosingClass(CurScope);
      While Sc <> Nil Do
      Begin
        If (Sc^.Cls <> Nil) And (Sc^.Cls^.Cls^.TmplOf = S) Then
        Begin
          Ty := Sc^.Cls;
          ParseNamedType := True;
          Exit;
        End;
        Sc := EnclosingClass(Sc^.Parent);
      End;
      If AllowFail Then Begin TP := Save; HalfGT := SaveH; Exit; End;
      Err('arguments du template ' + NameOf(S^.Name) + ' attendus');
      Ty := TyErr;
      ParseNamedType := True;
      Exit;
    End;
    Next;
    If Not ParseTemplateArgs(S, NA, A, AV) Then
    Begin
      TP := Save; HalfGT := SaveH;
      Exit;
    End;
    Ty := InstantiateClass(S, NA, A, AV);
    If Ty = Nil Then Ty := TyErr;
    ParseNamedType := True;
    Exit;
  End;
  Next;
  Ty := TypeOfSym(S);
  If Ty = Nil Then Ty := TyErr;
  ParseNamedType := True;
End;

{ lit les specificateurs ; rend False s'il n'y en a aucun }
{ portee de classe ou peut se declarer un constructeur (a travers les
  portees de parametres d'un template membre) }
Function CtorScope : PScope;
Var S : PScope;
Begin
  S := CurScope;
  While (S <> Nil) And (S^.Kind = SC_TMPL) Do S := S^.Parent;
  If (S <> Nil) And (S^.Kind = SC_CLASS) And (S^.Cls <> Nil) Then CtorScope := S Else CtorScope := Nil;
End;

Function ParseDeclSpec(Var DS : TDeclSpec; AllowNoType : Boolean) : Boolean;
Var Bits, K : LongInt; C, V, Any : Boolean; T : PType; S : PSym; N : PNode; Save : LongInt;
    Imp : String;
Begin
  FillChar(DS, SizeOf(DS), 0);
  DS.Ln := CurLn; DS.Cl := CurCl;
  Bits := 0; C := False; V := False; Any := False; T := Nil;
  While True Do
  Begin
    SkipAttributes;
    K := TK;
    Case K Of
      K_CONST : Begin C := True; Next; Any := True; End;
      K_VOLATILE : Begin V := True; Next; Any := True; End;
      K_STATIC : Begin DS.Flags := DS.Flags Or SF_STATIC; Next; Any := True; End;
      K_EXTERN :
        Begin
          Next; Any := True;
          DS.Flags := DS.Flags Or SF_EXTERN;
          If TK = T_STR Then
          Begin
            If StrTokVal = 'C' Then DS.Flags := DS.Flags Or SF_EXTC;
            Next;
          End;
        End;
      K_INLINE : Begin DS.Flags := DS.Flags Or SF_INLINE; Next; Any := True; End;
      K_VIRTUAL : Begin DS.Flags := DS.Flags Or SF_VIRTUAL; Next; Any := True; End;
      K_EXPLICIT :
        Begin
          DS.Flags := DS.Flags Or SF_EXPLICIT; Next; Any := True;
          If TK = T_LPAR Then SkipBalanced;
        End;
      K_FRIEND : Begin DS.IsFriend := True; Next; Any := True; End;
      K_TYPEDEF : Begin DS.IsTypedef := True; Next; Any := True; End;
      K_CONSTEXPR : Begin DS.Flags := DS.Flags Or SF_CONSTEXPR Or SF_INLINE; C := C; Next; Any := True; End;
      K_MUTABLE : Begin DS.Flags := DS.Flags Or SF_MUTABLE; Next; Any := True; End;
      K_REGISTER, K_THREAD_LOCAL : Begin Next; Any := True; End;
      K_VOID : Begin Bits := Bits Or BT_VOID; Next; Any := True; End;
      K_BOOL : Begin Bits := Bits Or BT_BOOL; Next; Any := True; End;
      K_CHAR : Begin Bits := Bits Or BT_CHAR; Next; Any := True; End;
      K_WCHAR : Begin Bits := Bits Or BT_WCHAR; Next; Any := True; End;
      K_CHAR16 : Begin Bits := Bits Or BT_CHAR16; Next; Any := True; End;
      K_CHAR32 : Begin Bits := Bits Or BT_CHAR32; Next; Any := True; End;
      K_SHORT : Begin Bits := Bits Or BT_SHORT; Next; Any := True; End;
      K_INT : Begin Bits := Bits Or BT_INT; Next; Any := True; End;
      K_INT64 : Begin Bits := Bits Or BT_INT64; Next; Any := True; End;
      K_LONG :
        Begin
          If Bits And BT_LONG <> 0 Then Bits := Bits Or BT_LONG2 Else Bits := Bits Or BT_LONG;
          Next; Any := True;
        End;
      K_FLOAT : Begin Bits := Bits Or BT_FLOAT; Next; Any := True; End;
      K_DOUBLE : Begin Bits := Bits Or BT_DOUBLE; Next; Any := True; End;
      K_SIGNED : Begin Bits := Bits Or BT_SIGNED; Next; Any := True; End;
      K_UNSIGNED : Begin Bits := Bits Or BT_UNSIGNED; Next; Any := True; End;
      K_AUTO :
        Begin
          Next; Any := True;
          If (T = Nil) And (Bits = 0) Then Bits := Bits Or BT_AUTO;
        End;
      K_CLASS, K_STRUCT, K_UNION :
        Begin
          If (T <> Nil) Or (Bits <> 0) Then Break;
          ParseClassSpec(DS);
          T := DS.Ty;
          Any := True;
        End;
      K_ENUM :
        Begin
          If (T <> Nil) Or (Bits <> 0) Then Break;
          ParseEnumSpec(DS);
          T := DS.Ty;
          Any := True;
        End;
      K_TYPENAME :
        Begin
          If (T <> Nil) Or (Bits <> 0) Then Break;
          Next;
          If Not ParseNamedType(T, False) Then
          Begin
            If PatternMode > 0 Then
            Begin
              { typename dependant }
              While (TK = T_ID) Or (TK = T_SCOPE) Or (TK = K_TEMPLATE) Do
              Begin
                Next;
                If TK = T_LT Then SkipBalanced;
              End;
              T := TyDep;
            End
            Else
            Begin
              Err('type attendu apr' + #138 + 's typename');
              T := TyErr;
              While (TK = T_ID) Or (TK = T_SCOPE) Do Next;
            End;
          End;
          Any := True;
        End;
      K_DECLTYPE :
        Begin
          If (T <> Nil) Or (Bits <> 0) Then Break;
          Next;
          Expect(T_LPAR);
          If (TK = K_AUTO) And (TKAt(1) = T_RPAR) Then Begin Next; T := TyAuto; End
          Else
          Begin
            Inc(NoEmit);
            N := ParseExpr;
            Dec(NoEmit);
            T := DecltypeOf(N);
          End;
          Expect(T_RPAR);
          Any := True;
        End;
      T_ID, T_SCOPE :
        Begin
          If (K = T_ID) And (TN = NmImport) And (TKAt(1) = T_LPAR) Then
          Begin
            { __import("DLL", convention) : fonction importee (bibliotheque) }
            Next; Next;
            If TK = T_STR Then Begin DS.ImpDll := NameId(UpStr(StrTokVal)); Next; End;
            If Accept(T_COMMA) Then
            Begin
              If TK = T_INT Then Begin DS.ImpConv := IntPool^[TN]; Next; End;
            End;
            Expect(T_RPAR);
            Any := True;
            Continue;
          End;
          If (K = T_ID) And (TN = NmIntrinsic) And (TKAt(1) = T_LPAR) Then
          Begin
            Next; Next;
            If TK = T_STR Then
            Begin
              Imp := StrTokVal;
              DS.Intr := IntrinsicByName(Imp);
              If DS.Intr = 0 Then Err('fonction int' + #130 + 'gr' + #130 + 'e inconnue : ' + Imp);
              Next;
            End;
            Expect(T_RPAR);
            Any := True;
            Continue;
          End;
          If (T <> Nil) Or (Bits <> 0) Then Break;
          { nom de type ? (pas un constructeur X::X) }
          Save := TP;
          If ParseNamedType(T, True) Then
          Begin
            { "X(" dans une classe X : constructeur, pas un type }
            If (TK = T_LPAR) And (T^.Kind = TY_CLASS) And (CtorScope <> Nil) And
              (Unqual(T) = Unqual(CtorScope^.Cls)) And
              (TokK^[TP - 1] = T_ID) Then
            Begin
              TP := Save; HalfGT := -1; T := Nil;
              Break;
            End;
            { X::X( : constructeur hors classe }
            If (TK = T_LPAR) And (TP - Save >= 3) And (TokK^[TP - 2] = T_SCOPE) And
              (TokK^[TP - 1] = T_ID) And (TokK^[TP - 3] = T_ID) And (TokN^[TP - 1] = TokN^[TP - 3]) Then
            Begin
              TP := Save; HalfGT := -1; T := Nil;
              Break;
            End;
            If (TK = T_LPAR) And (TP - Save >= 3) And (TokK^[TP - 2] = T_SCOPE) And
              (TokK^[TP - 1] = T_ID) And (TokK^[TP - 3] = T_GT) And (T^.Kind = TY_CLASS) And
              (T^.Cls <> Nil) And (T^.Cls^.Name = TokN^[TP - 1]) Then
            Begin
              TP := Save; HalfGT := -1; T := Nil;
              Break;
            End;
            Any := True;
            Continue;
          End;
          Break;
        End;
    Else
      Break;
    End;
  End;
  If T = Nil Then
  Begin
    T := BuiltinFromBits(Bits);
    If T <> Nil Then DS.HasType := True;
  End
  Else DS.HasType := True;
  If T = Nil Then
  Begin
    If Any And AllowNoType Then T := TyInt   { int implicite (constructeurs, conversions) }
    Else If Any Then
    Begin
      If Not AllowNoType Then Err('type attendu');
      T := TyInt;
    End;
  End;
  If T <> Nil Then T := Qualify(T, C, V);
  DS.Ty := T;
  ParseDeclSpec := Any;
End;

{ ---------------- declarateurs ---------------- }

Function ParseParams(Var FI : PFInfo; Var NP : LongInt; Var PT : TTypeArr; Var Variadic : Boolean) : Boolean; Forward;

Var
  DeclDepth : LongInt;

{ nom d'operateur apres le mot operator }
Function ParseOperatorName(Var DN : TDeclName) : Boolean;
Var K : LongInt; DS : TDeclSpec; T : PType;
Begin
  ParseOperatorName := True;
  K := TK;
  DN.IsOper := True;
  Case K Of
    K_NEW, K_DELETE :
      Begin
        Next;
        If (TK = T_LBRK) And (TKAt(1) = T_RBRK) Then
        Begin
          Next; Next;
          If K = K_NEW Then DN.Name := NmOperNewA Else DN.Name := NmOperDelA;
        End
        Else If K = K_NEW Then DN.Name := NmOperNew Else DN.Name := NmOperDel;
      End;
    T_LPAR : Begin Next; Expect(T_RPAR); DN.Name := NmOperCall; End;
    T_LBRK : Begin Next; Expect(T_RBRK); DN.Name := NmOperIdx; End;
    T_STR :
      Begin
        { operator "" _suffixe : non pris en charge }
        Next;
        DN.Name := NameId('operator""' + NameOf(TN));
        If TK = T_ID Then Next;
      End;
  Else
    If (K >= T_LPAR) And (K <= T_LAST_PUNCT) Then
    Begin
      Next;
      DN.Name := OperName(K);
      If (K = T_GT) And (TokK^[TP] = T_GT) Then Begin Next; DN.Name := OperName(T_SHR); End;
    End
    Else
    Begin
      { conversion : operator T() }
      DN.IsOper := False;
      DN.IsConv := True;
      If Not ParseDeclSpec(DS, False) Then Begin Err('type attendu apr' + #138 + 's operator'); ParseOperatorName := False; Exit; End;
      T := DS.Ty;
      While (TK = T_STAR) Or (TK = T_AMP) Or (TK = T_ANDAND) Or (TK = K_CONST) Do
      Begin
        If TK = T_STAR Then T := PtrTo(T)
        Else If TK = T_AMP Then T := RefTo(T)
        Else If TK = T_ANDAND Then T := RRefTo(T)
        Else T := ConstOf(T);
        Next;
      End;
      DN.ConvTy := T;
      DN.Name := NmConv;
    End;
  End;
End;

{ nom d'un declarateur (eventuellement qualifie) }
Procedure ParseDeclId(Var DN : TDeclName);
Var Sc : PScope; G, Q : Boolean; S : PSym; ClsName : LongInt; Save, NA : LongInt;
    A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64;
Begin
  DN.Ln := CurLn; DN.Cl := CurCl;
  Q := ParseNestedQual(Sc, G);
  If Q Then
  Begin
    If QualDep And (PatternMode = 0) Then Err('qualification incorrecte');
    DN.Scope := Sc;
  End;
  If TK = T_TILDE Then
  Begin
    Next;
    If TK = T_ID Then
    Begin
      DN.Name := NmDtor;
      DN.IsDtor := True;
      Next;
      If TK = T_LT Then SkipBalanced;
    End
    Else Err('nom de destructeur attendu');
    Exit;
  End;
  If TK = K_OPERATOR Then
  Begin
    Next;
    ParseOperatorName(DN);
    If (TK = T_LT) And DN.IsOper Then
    Begin
      { operator< <T> : arguments explicites }
    End;
    Exit;
  End;
  If TK = T_ID Then
  Begin
    DN.Name := TN;
    { constructeur : X::X ou X dans la classe X }
    If (DN.Scope <> Nil) And (DN.Scope^.Kind = SC_CLASS) And (DN.Scope^.Cls <> Nil) Then
    Begin
      ClsName := DN.Scope^.Cls^.Cls^.Name;
      If (TN = ClsName) And (TKAt(1) = T_LPAR) Then
      Begin
        DN.IsCtor := True;
        DN.Name := NmCtor;
      End;
    End
    Else If (DN.Scope = Nil) And (CtorScope <> Nil) And
      (TN = CtorScope^.Cls^.Cls^.Name) And (TKAt(1) = T_LPAR) Then
    Begin
      DN.IsCtor := True;
      DN.Name := NmCtor;
    End;
    Next;
    { f<int> : specialisation explicite }
    If (TK = T_LT) And Not DN.IsCtor Then
    Begin
      If DN.Scope <> Nil Then S := LookupQual(DN.Scope, DN.Name) Else S := Lookup(DN.Name);
      S := ResolveAlias(S);
      If (S <> Nil) And (S^.Kind = SK_TEMPLATE) And Not S^.Tmpl^.IsClass Then
      Begin
        Save := TP;
        Next;
        If ParseTemplateArgs(S, NA, A, AV) Then
        Begin
          New(DN.TArgs);
          FillChar(DN.TArgs^, SizeOf(TInst), 0);
          DN.TArgs^.NA := NA;
          For Save := 0 To NA - 1 Do Begin DN.TArgs^.A[Save] := A[Save]; DN.TArgs^.AV[Save] := AV[Save]; End;
          DN.HasTA := True;
        End
        Else Begin TP := Save; HalfGT := -1; End;
      End;
    End;
    Exit;
  End;
End;

Function ParseDeclarator(Base : PType; Var DN : TDeclName; Abstr : Boolean) : PType; Forward;

{ suffixes : [N] et (parametres) }
Function StartsType : Boolean; Forward;

Function ParseDeclSuffix(Base : PType; Var DN : TDeclName) : PType;
Var N : Int64; T : PType; FI : PFInfo; NP : LongInt; PT : TTypeArr; Vd, FC : Boolean; E : PNode;
    Known : Boolean; DS : TDeclSpec; TT : PType; Dn2 : TDeclName; SaveSc, PSc : PScope; PS : PSym; I : LongInt;
Begin
  If TK = T_LBRK Then
  Begin
    Next;
    Known := False;
    N := -1;
    If TK <> T_RBRK Then
    Begin
      E := ParseExpr;
      If (PatternMode > 0) And (E^.Op = N_INT) And (E^.Ty = TyDep) And (E^.Sym <> Nil) Then N := -2 - E^.Sym^.Ofs
      Else If ConstEval(E, N) Then Known := True
      Else If PatternMode = 0 Then Err('taille de tableau non constante')
      Else N := 1;
      If Known And (N < 0) Then Begin Err('taille de tableau n' + #130 + 'gative'); N := 1; End;
    End;
    Expect(T_RBRK);
    T := ParseDeclSuffix(Base, DN);
    ParseDeclSuffix := ArrayOf(T, N);
    Exit;
  End;
  If TK = T_LPAR Then
  Begin
    If AllowInitParen And (TKAt(1) <> T_RPAR) Then
    Begin
      Inc(TP);
      Known := StartsType Or (TK = T_ELLIP);
      Dec(TP);
      If Not Known Then Begin ParseDeclSuffix := Base; Exit; End;
    End;
    AllowInitParen := False;
    Next;
    FI := Nil;
    ParseParams(FI, NP, PT, Vd);
    Expect(T_RPAR);
    FC := False;
    { qualificatifs de la fonction membre }
    While True Do
    Begin
      If TK = K_CONST Then Begin FC := True; Next; End
      Else If TK = K_VOLATILE Then Next
      Else If (TK = T_AMP) Or (TK = T_ANDAND) Then Next
      Else If TK = K_NOEXCEPT Then
      Begin
        Next;
        If TK = T_LPAR Then SkipBalanced;
      End
      Else If TK = K_THROW Then
      Begin
        Next;
        If TK = T_LPAR Then SkipBalanced;
      End
      Else If (TK = T_ID) And ((TN = NmOverride) Or (TN = NmFinal)) Then
      Begin
        If TN = NmOverride Then DN.Override := True;
        Next;
      End
      Else If (TK = T_LBRK) And (TKAt(1) = T_LBRK) Then SkipAttributes
      Else Break;
    End;
    { type de retour en suffixe }
    If TK = T_ARROW Then
    Begin
      Next;
      { les parametres sont visibles dans le type de retour (decltype) }
      SaveSc := CurScope;
      PSc := NewScope(SC_PROTO, CurScope);
      If FI <> Nil Then
        For I := 0 To NP - 1 Do
          If (I < MAX_PARAMS) And (FI^.PName[I] <> 0) Then
          Begin
            PS := NewSym(SK_VAR, FI^.PName[I]);
            PS^.Ty := PT[I];
            AddSym(PSc, PS);
          End;
      CurScope := PSc;
      If ParseDeclSpec(DS, False) Then
      Begin
        FillChar(Dn2, SizeOf(Dn2), 0);
        TT := ParseDeclarator(DS.Ty, Dn2, True);
        Base := TT;
      End;
      CurScope := SaveSc;
      While (TK = T_ID) And ((TN = NmOverride) Or (TN = NmFinal)) Do Next;
    End;
    T := ParseDeclSuffix(Base, DN);
    If DN.FI = Nil Then DN.FI := FI;
    If (Unqual(T)^.Kind = TY_ARRAY) Then Err('une fonction ne peut pas rendre un tableau');
    ParseDeclSuffix := FuncType(T, NP, PT, Vd, FC);
    Exit;
  End;
  ParseDeclSuffix := Base;
End;

{ le '(' courant ouvre-t-il un declarateur imbrique (et non des parametres) ? }
Function IsNestedDeclParen : Boolean;
Var K : LongInt; S : PSym;
Begin
  IsNestedDeclParen := False;
  K := TKAt(1);
  If (K = T_STAR) Or (K = T_AMP) Or (K = T_ANDAND) Or (K = T_CARET) Then
  Begin
    IsNestedDeclParen := True;
    Exit;
  End;
  If (K = T_ID) Then
  Begin
    { (nom) : declarateur si nom n'est pas un type }
    S := Lookup(TokN^[TP + 1]);
    If (S = Nil) Or Not IsTypeSym(S) Then
      If (TokK^[TP + 2] = T_RPAR) Or (TokK^[TP + 2] = T_LBRK) Or (TokK^[TP + 2] = T_LPAR) Then
        IsNestedDeclParen := True;
    { ( X::* ) }
    If (TokK^[TP + 2] = T_SCOPE) And (TokK^[TP + 3] = T_STAR) Then IsNestedDeclParen := True;
  End;
  If (K = T_SCOPE) Then IsNestedDeclParen := True;
End;

Function ParseDeclarator(Base : PType; Var DN : TDeclName; Abstr : Boolean) : PType;
Var T : PType; C, V : Boolean; Start, Save, Fin : LongInt; Sc : PScope; G : Boolean; Ty2 : PType;
Begin
  SkipAttributes;
  T := Base;
  { operateurs de pointeur }
  While True Do
  Begin
    If TK = T_STAR Then
    Begin
      Next;
      C := False; V := False;
      While (TK = K_CONST) Or (TK = K_VOLATILE) Do
      Begin
        If TK = K_CONST Then C := True Else V := True;
        Next;
      End;
      T := Qualify(PtrTo(T), C, V);
      Continue;
    End;
    If TK = T_AMP Then Begin Next; T := RefTo(T); Continue; End;
    If TK = T_ANDAND Then Begin Next; T := RRefTo(T); Continue; End;
    If (TK = T_ID) And (TKAt(1) = T_SCOPE) Then
    Begin
      { X::* (pointeur de membre) }
      Save := TP;
      If ParseNestedQual(Sc, G) And (TK = T_STAR) Then
      Begin
        Next;
        Ty2 := NewType(TY_MEMPTR, 4, 4);
        Ty2^.Base := T;
        If (Sc <> Nil) And (Sc^.Cls <> Nil) Then Ty2^.MemCls := Sc^.Cls;
        If Unqual(T)^.Kind = TY_FUNC Then Ty2^.Size := 4;
        T := Ty2;
        While (TK = K_CONST) Or (TK = K_VOLATILE) Do Next;
        Continue;
      End;
      TP := Save; HalfGT := -1;
    End;
    Break;
  End;
  SkipAttributes;
  { declarateur imbrique }
  If (TK = T_LPAR) And IsNestedDeclParen Then
  Begin
    Start := TP;
    SkipBalanced;
    T := ParseDeclSuffix(T, DN);
    Fin := TP;
    TP := Start + 1;
    T := ParseDeclarator(T, DN, Abstr);
    Expect(T_RPAR);
    TP := Fin;
    ParseDeclarator := T;
    Exit;
  End;
  If (TK = T_ID) Or (TK = T_SCOPE) Or (TK = T_TILDE) Or (TK = K_OPERATOR) Then
    ParseDeclId(DN)
  Else If (TK = T_ELLIP) Then
  Begin
    { parametre variadique de template : non pris en charge }
    Next;
    If TK = T_ID Then ParseDeclId(DN);
  End
  Else If Not Abstr Then
  Begin
    If Not ((TK = T_LPAR) Or (TK = T_LBRK)) Then Err('nom attendu dans la d' + #130 + 'claration au lieu de ' + TokDesc);
  End;
  SkipAttributes;
  T := ParseDeclSuffix(T, DN);
  SkipAttributes;
  ParseDeclarator := T;
End;

{ type-id (sizeof, casts, arguments de template, new) }
Function ParseTypeId : PType;
Var DS : TDeclSpec; DN : TDeclName;
Begin
  If Not ParseDeclSpec(DS, False) Then
  Begin
    Err('type attendu au lieu de ' + TokDesc);
    ParseTypeId := TyErr;
    Exit;
  End;
  FillChar(DN, SizeOf(DN), 0);
  ParseTypeId := ParseDeclarator(DS.Ty, DN, True);
End;

{ le jeton courant commence-t-il un type ? }
Function StartsType : Boolean;
Var S : PSym; Save : LongInt; Sc : PScope; G : Boolean;
Begin
  StartsType := True;
  Case TK Of
    K_VOID, K_BOOL, K_CHAR, K_WCHAR, K_CHAR16, K_CHAR32, K_SHORT, K_INT, K_LONG, K_FLOAT,
    K_DOUBLE, K_SIGNED, K_UNSIGNED, K_CONST, K_VOLATILE, K_CLASS, K_STRUCT, K_UNION, K_ENUM,
    K_TYPENAME, K_DECLTYPE, K_INT64, K_AUTO : Exit;
    T_ID, T_SCOPE :
      Begin
        Save := TP;
        If ParseNestedQual(Sc, G) Then
        Begin
          If QualDep Then
          Begin
            TP := Save; HalfGT := -1;
            StartsType := PatternMode > 0;
            Exit;
          End;
          If TK = T_ID Then S := LookupQual(Sc, TN) Else S := Nil;
        End
        Else S := Lookup(TN);
        TP := Save; HalfGT := -1;
        StartsType := (S <> Nil) And IsTypeSym(S);
        Exit;
      End;
  End;
  StartsType := False;
End;

{ ---------------- parametres ---------------- }

Procedure RecordDefault(Var S, E : LongInt);
Var D : LongInt; K : LongInt;
Begin
  S := TP;
  D := 0;
  While True Do
  Begin
    K := TokK^[TP];
    If K = T_EOF Then Break;
    If (D = 0) And ((K = T_COMMA) Or (K = T_RPAR)) Then Break;
    If (K = T_LPAR) Or (K = T_LBRK) Or (K = T_LBRC) Then Inc(D)
    Else If (K = T_RPAR) Or (K = T_RBRK) Or (K = T_RBRC) Then Dec(D);
    Inc(TP);
  End;
  E := TP;
  HalfGT := -1;
End;

Function AdjustParamType(T : PType) : PType;
Begin
  If T^.Kind = TY_ARRAY Then AdjustParamType := PtrTo(T^.Base)
  Else If T^.Kind = TY_FUNC Then AdjustParamType := PtrTo(T)
  Else AdjustParamType := Unqual(T);
End;

Function ParseParamsIn(Var FI : PFInfo; Var NP : LongInt; Var PT : TTypeArr; Var Variadic : Boolean) : Boolean;
Var DS : TDeclSpec; DN : TDeclName; T : PType;
Begin
  NP := 0; Variadic := False;
  New(FI);
  FillChar(FI^, SizeOf(TFInfo), 0);
  FI^.DefScope := CurScope;
  ParseParamsIn := True;
  If TK = T_RPAR Then Exit;
  If (TK = K_VOID) And (TKAt(1) = T_RPAR) Then Begin Next; Exit; End;
  While True Do
  Begin
    If TK = T_ELLIP Then Begin Next; Variadic := True; Break; End;
    If Not ParseDeclSpec(DS, False) Then
    Begin
      Err('type de param' + #138 + 'tre attendu au lieu de ' + TokDesc);
      While (TK <> T_RPAR) And (TK <> T_EOF) And (TK <> T_SEMI) And (TK <> T_LBRC) Do
        If TK = T_LPAR Then SkipBalanced Else Next;
      Break;
    End;
    FillChar(DN, SizeOf(DN), 0);
    T := ParseDeclarator(DS.Ty, DN, True);
    T := AdjustParamType(T);
    If NP < MAX_PARAMS Then
    Begin
      PT[NP] := T;
      FI^.PName[NP] := DN.Name;
      If TK = T_ASSIGN Then
      Begin
        Next;
        RecordDefault(FI^.DefS[NP], FI^.DefE[NP]);
      End;
      Inc(NP);
    End
    Else Err('trop de param' + #138 + 'tres');
    If TK = T_ELLIP Then Begin Next; Variadic := True; Break; End;
    If Not Accept(T_COMMA) Then Break;
  End;
  FI^.NP := NP;
End;

{ les types des parametres ne designent pas le proprietaire d'une definition }
Function ParseParams(Var FI : PFInfo; Var NP : LongInt; Var PT : TTypeArr; Var Variadic : Boolean) : Boolean;
Var SaveQ : PSym;
Begin
  SaveQ := LastQualTmpl;
  ParseParams := ParseParamsIn(FI, NP, PT, Variadic);
  LastQualTmpl := SaveQ;
End;
{ ---------------- classes ---------------- }

Var
  InstTarget : PType;          { classe instanciee : son en-tete ne cree pas de type }
  ExplicitSpec : Boolean;      { template<> ... }
  TUInitFn : LongInt;
  LocalClassCnt : LongInt;

Function NewClassType(Name : LongInt; Sc : PScope; IsUnion, IsStruct : Boolean) : PType;
Var T : PType; C : PClassInfo; K : TKeyAcc;
Begin
  T := NewType(TY_CLASS, 0, 1);
  New(C);
  FillChar(C^, SizeOf(TClassInfo), 0);
  C^.Name := Name;
  C^.IsUnion := IsUnion;
  C^.IsStruct := IsStruct;
  C^.Scope := NewScope(SC_CLASS, Sc);
  C^.Scope^.Cls := T;
  C^.Scope^.Name := Name;
  C^.TI := 0;
  C^.DefTU := CurTU;
  T^.Cls := C;
  KInit(K);
  ScopeKey(K, Sc);
  If Name > 0 Then KAdd(K, NameOf(Name)) Else KAdd(K, '(anonyme' + IStr(T^.Id) + ')');
  C^.Key := KStr(K);
  NewClassType := T;
End;

Function ClassSize(T : PType) : LongInt;
Begin
  T := Unqual(NoRef(T));
  If (T^.Kind = TY_CLASS) And Not T^.Cls^.Complete And (T^.Cls^.TmplOf <> Nil) Then CompleteClass(T);
  If T^.Kind = TY_ARRAY Then
  Begin
    If T^.ArrN < 0 Then ClassSize := 0 Else ClassSize := ClassSize(T^.Base) * T^.ArrN;
    Exit;
  End;
  ClassSize := T^.Size;
End;

{ taille d'un type pour une variable (complete la classe si besoin) }
Function TypeSize(T : PType) : LongInt;
Begin
  TypeSize := ClassSize(T);
End;

Function TypeAlign(T : PType) : LongInt;
Begin
  T := Unqual(NoRef(T));
  While T^.Kind = TY_ARRAY Do T := Unqual(T^.Base);
  If T^.Align <= 0 Then TypeAlign := 1 Else TypeAlign := T^.Align;
End;

Procedure EnsureComplete(T : PType);
Begin
  T := Unqual(NoRef(T));
  While (T <> Nil) And (T^.Kind = TY_ARRAY) Do T := Unqual(T^.Base);
  If (T <> Nil) And (T^.Kind = TY_CLASS) And Not T^.Cls^.Complete Then
  Begin
    If T^.Cls^.TmplOf <> Nil Then CompleteClass(T);
  End;
End;

Function IsComplete(T : PType) : Boolean;
Begin
  EnsureComplete(T);
  T := Unqual(NoRef(T));
  While (T <> Nil) And (T^.Kind = TY_ARRAY) Do T := Unqual(T^.Base);
  IsComplete := (T = Nil) Or (T^.Kind <> TY_CLASS) Or T^.Cls^.Complete Or T^.Cls^.Being;
End;

{ ---------------- tables virtuelles ---------------- }

Procedure GroupAdd(Var G : TVGroup; F : PSym; Adj : LongInt);
Begin
  If G.N >= G.Cap Then Grow(Pointer(G.E), G.Cap, G.N + 1, SizeOf(TVEnt));
  G.E^[G.N].F := F;
  G.E^[G.N].Adj := Adj;
  Inc(G.N);
End;

Procedure GroupCopy(Var D : TVGroup; Var S : TVGroup; Ofs : LongInt);
Var I : LongInt;
Begin
  FillChar(D, SizeOf(D), 0);
  D.Ofs := S.Ofs + Ofs;
  D.DataOfs := -1;
  For I := 0 To S.N - 1 Do GroupAdd(D, S.E^[I].F, S.E^[I].Adj);
End;

{ meme signature (pour la redefinition virtuelle) }
Function SameSig(A, B : PSym) : Boolean;
Var I : LongInt; TA, TB : PType;
Begin
  SameSig := False;
  If (A^.Flags And SF_DTOR <> 0) Or (B^.Flags And SF_DTOR <> 0) Then
  Begin
    SameSig := (A^.Flags And SF_DTOR <> 0) And (B^.Flags And SF_DTOR <> 0);
    Exit;
  End;
  If A^.Name <> B^.Name Then Exit;
  TA := A^.Ty; TB := B^.Ty;
  If (TA = Nil) Or (TB = Nil) Then Exit;
  If (TA^.NP <> TB^.NP) Or (TA^.FCnst <> TB^.FCnst) Then Exit;
  For I := 0 To TA^.NP - 1 Do If Not SameType(TA^.PT^[I], TB^.PT^[I]) Then Exit;
  If (A^.Flags And SF_CONV <> 0) And Not SameType(TA^.Base, TB^.Base) Then Exit;
  SameSig := True;
End;

{ ajoute un membre a la liste ordonnee de la classe }
Procedure AddMember(C : PClassInfo; S : PSym);
Begin
  S^.MNext := Nil;
  If C^.LastMember = Nil Then C^.Members := S Else C^.LastMember^.MNext := S;
  C^.LastMember := S;
End;

{ ---------------- membres implicites ---------------- }

Function MakeMember(T : PType; Name : LongInt; FT : PType; Fl : LongInt) : PSym;
Var S : PSym; FI : PFInfo;
Begin
  S := NewSym(SK_FUNC, Name);
  S^.Ty := FT;
  S^.Flags := Fl Or SF_MEMBER Or SF_IMPLICIT Or SF_DEFINED Or SF_INLINE Or SF_LIB;
  New(FI);
  FillChar(FI^, SizeOf(TFInfo), 0);
  FI^.NP := FT^.NP;
  S^.FI := FI;
  S^.Access := 0;
  S^.BodyScope := T^.Cls^.Scope;
  AddOverload(T^.Cls^.Scope, S);
  AddMember(T^.Cls, S);
  MakeMember := S;
End;

Function FieldNeedsDtor(T : PType) : Boolean;
Var C : PClassInfo;
Begin
  T := Unqual(T);
  While T^.Kind = TY_ARRAY Do T := Unqual(T^.Base);
  C := ClassOf(T);
  FieldNeedsDtor := (C <> Nil) And Not C^.TrivDtor;
End;

Function FieldTrivCopy(T : PType) : Boolean;
Var C : PClassInfo;
Begin
  T := Unqual(T);
  While T^.Kind = TY_ARRAY Do T := Unqual(T^.Base);
  C := ClassOf(T);
  FieldTrivCopy := (C = Nil) Or C^.TrivCopy;
End;

Function FieldTrivCtor(T : PType) : Boolean;
Var C : PClassInfo;
Begin
  T := Unqual(T);
  While T^.Kind = TY_ARRAY Do T := Unqual(T^.Base);
  C := ClassOf(T);
  FieldTrivCtor := (C = Nil) Or C^.TrivCtor;
End;

{ ---------------- fin d'une classe : disposition, tables, membres implicites ---------------- }

Procedure FinishClass(T : PType);
Var C, BC : PClassInfo; I, J, K, G, Ofs, Al, Sz, MaxAl, Prim : LongInt; F, M : PSym;
    Found, NeedV, VDtor : Boolean; Tmp : TBaseRec; FT : PType; PT : TTypeArr;
Begin
  C := T^.Cls;
  { base polymorphe premiere }
  Prim := -1;
  For I := 0 To C^.NB - 1 Do
  Begin
    EnsureComplete(C^.B[I].Ty);
    BC := ClassOf(C^.B[I].Ty);
    If (BC <> Nil) And BC^.Poly Then Begin Prim := I; Break; End;
  End;
  If Prim > 0 Then
  Begin
    Tmp := C^.B[Prim];
    For I := Prim DownTo 1 Do C^.B[I] := C^.B[I - 1];
    C^.B[0] := Tmp;
    Prim := 0;
  End;
  { la classe a-t-elle des fonctions virtuelles propres ? }
  NeedV := False;
  M := C^.Members;
  While M <> Nil Do
  Begin
    If (M^.Kind = SK_FUNC) And (M^.Flags And SF_VIRTUAL <> 0) Then NeedV := True;
    M := M^.MNext;
  End;
  Ofs := 0; MaxAl := 1;
  C^.Poly := (Prim = 0) Or NeedV;
  C^.OwnVptr := (Prim < 0) And NeedV;
  If Not C^.Poly Then
    For I := 0 To C^.NB - 1 Do
    Begin
      BC := ClassOf(C^.B[I].Ty);
      If (BC <> Nil) And BC^.Poly Then C^.Poly := True;
    End;
  If C^.Poly And (Prim < 0) Then C^.OwnVptr := True;
  If C^.OwnVptr Then Begin Ofs := 4; MaxAl := 4; End;
  { bases }
  For I := 0 To C^.NB - 1 Do
  Begin
    BC := ClassOf(C^.B[I].Ty);
    If BC = Nil Then Continue;
    Al := TypeAlign(C^.B[I].Ty);
    If Al > MaxAl Then MaxAl := Al;
    Sz := C^.B[I].Ty^.Size;
    { base vide : aucune place }
    If (BC^.NF = 0) And Not BC^.Poly And (Sz <= 1) And (BC^.NB = 0) Then
    Begin
      C^.B[I].Ofs := Ofs;
      Continue;
    End;
    Ofs := (Ofs + Al - 1) And Not (Al - 1);
    C^.B[I].Ofs := Ofs;
    Ofs := Ofs + Sz;
  End;
  { champs }
  For I := 0 To C^.NF - 1 Do
  Begin
    F := C^.FArr[I];
    Sz := TypeSize(F^.Ty);
    If IsRef(F^.Ty) Then Sz := 4;
    If (Unqual(F^.Ty)^.Kind = TY_ARRAY) And (Unqual(F^.Ty)^.ArrN < 0) Then Sz := 0;   { membre tableau flexible }
    Al := TypeAlign(F^.Ty);
    If IsRef(F^.Ty) Then Al := 4;
    If Al > MaxAl Then MaxAl := Al;
    If (F^.Ty^.Kind = TY_CLASS) And Not IsComplete(F^.Ty) Then
      ErrorAt(F^.Ln, F^.Cl, 'champ de type incomplet : ' + TypeStr(F^.Ty));
    If C^.IsUnion Then
    Begin
      F^.Ofs := 0;
      If Sz > Ofs Then Ofs := Sz;
    End
    Else
    Begin
      If F^.Ofs < 0 Then
      Begin
        { membre d'une union ou structure anonyme : position relative deja connue }
        F^.Ofs := Ofs + (-F^.Ofs - 1);
        Continue;
      End;
      Ofs := (Ofs + Al - 1) And Not (Al - 1);
      F^.Ofs := Ofs;
      Ofs := Ofs + Sz;
    End;
  End;
  If MaxAl > 4 Then MaxAl := 4;
  Ofs := (Ofs + MaxAl - 1) And Not (MaxAl - 1);
  If Ofs = 0 Then Ofs := 1;
  T^.Size := Ofs;
  T^.Align := MaxAl;
  { les variantes qualifiees partagent la taille }
  If T^.CnstOf <> Nil Then Begin T^.CnstOf^.Size := Ofs; T^.CnstOf^.Align := MaxAl; End;
  If T^.VolOf <> Nil Then Begin T^.VolOf^.Size := Ofs; T^.VolOf^.Align := MaxAl; End;
  If T^.CVOf <> Nil Then Begin T^.CVOf^.Size := Ofs; T^.CVOf^.Align := MaxAl; End;
  { membres speciaux declares }
  VDtor := False;
  M := C^.Members;
  While M <> Nil Do
  Begin
    If M^.Kind = SK_FUNC Then
    Begin
      If M^.Flags And SF_CTOR <> 0 Then
      Begin
        C^.UserCtor := True;
        If (M^.Ty^.NP >= 1) And IsRef(M^.Ty^.PT^[0]) And SameUnq(M^.Ty^.PT^[0]^.Base, T) And
          ((M^.Ty^.NP = 1) Or (M^.FI^.DefS[1] > 0)) Then
        Begin
          If M^.Ty^.PT^[0]^.Kind = TY_RREF Then C^.UserMove := True Else C^.UserCopy := True;
        End;
      End;
      If M^.Flags And SF_DTOR <> 0 Then C^.UserDtor := True;
      If (M^.Name = NmOperAssign) And (M^.Ty^.NP = 1) Then
      Begin
        If IsRef(M^.Ty^.PT^[0]) And SameUnq(M^.Ty^.PT^[0]^.Base, T) Then
        Begin
          If M^.Ty^.PT^[0]^.Kind = TY_RREF Then C^.UserMoveAssign := True Else C^.UserAssign := True;
        End
        Else If SameUnq(M^.Ty^.PT^[0], T) Then C^.UserAssign := True;
      End;
    End;
    M := M^.MNext;
  End;
  { trivialite }
  C^.TrivDtor := Not C^.UserDtor;
  C^.TrivCopy := Not C^.UserCopy And Not C^.Poly And Not C^.UserMove;
  C^.TrivCtor := Not C^.UserCtor And Not C^.Poly;
  For I := 0 To C^.NB - 1 Do
  Begin
    BC := ClassOf(C^.B[I].Ty);
    If BC = Nil Then Continue;
    If Not BC^.TrivDtor Then C^.TrivDtor := False;
    If Not BC^.TrivCopy Then C^.TrivCopy := False;
    If Not BC^.TrivCtor Then C^.TrivCtor := False;
  End;
  For I := 0 To C^.NF - 1 Do
  Begin
    F := C^.FArr[I];
    If IsRef(F^.Ty) Then Begin C^.TrivCtor := False; Continue; End;
    If FieldNeedsDtor(F^.Ty) Then C^.TrivDtor := False;
    If Not FieldTrivCopy(F^.Ty) Then C^.TrivCopy := False;
    If Not FieldTrivCtor(F^.Ty) Then C^.TrivCtor := False;
    If F^.InitS > 0 Then C^.TrivCtor := False;
  End;
  If C^.UserAssign Or C^.UserMoveAssign Then ;
  { membres implicites }
  If Not C^.UserCtor Then
    MakeMember(T, NmCtor, FuncType(TyVoid, 0, PT, False, False), SF_CTOR);
  If Not C^.UserCopy Then
  Begin
    PT[0] := RefTo(ConstOf(T));
    M := MakeMember(T, NmCtor, FuncType(TyVoid, 1, PT, False, False), SF_CTOR);
    If C^.UserMove Then M^.Flags := M^.Flags Or SF_DELETED;
  End;
  If Not C^.UserAssign Then
  Begin
    PT[0] := RefTo(ConstOf(T));
    M := MakeMember(T, NmOperAssign, FuncType(RefTo(T), 1, PT, False, False), SF_OPER);
    If C^.UserMoveAssign Or C^.UserMove Then M^.Flags := M^.Flags Or SF_DELETED;
  End;
  If Not C^.UserDtor Then
    MakeMember(T, NmDtor, FuncType(TyVoid, 0, PT, False, False), SF_DTOR);
  { groupes de la table virtuelle }
  C^.NG := 0;
  If C^.Poly Then
  Begin
    If C^.OwnVptr Then
    Begin
      FillChar(C^.G[0], SizeOf(TVGroup), 0);
      C^.G[0].DataOfs := -1;
      C^.NG := 1;
    End;
    For I := 0 To C^.NB - 1 Do
    Begin
      BC := ClassOf(C^.B[I].Ty);
      If (BC = Nil) Or Not BC^.Poly Then Continue;
      For J := 0 To BC^.NG - 1 Do
      Begin
        If C^.NG > 15 Then Break;
        GroupCopy(C^.G[C^.NG], BC^.G[J], C^.B[I].Ofs);
        Inc(C^.NG);
      End;
    End;
    { redefinitions et nouvelles fonctions virtuelles }
    M := C^.Members;
    While M <> Nil Do
    Begin
      If (M^.Kind = SK_FUNC) And (M^.Flags And SF_STATIC = 0) And
        (M^.Flags And SF_CTOR = 0) And (M^.Scope = C^.Scope) Then
      Begin
        Found := False;
        For G := 0 To C^.NG - 1 Do
          For K := 0 To C^.G[G].N - 1 Do
            If SameSig(C^.G[G].E^[K].F, M) Then
            Begin
              C^.G[G].E^[K].F := M;
              C^.G[G].E^[K].Adj := C^.G[G].Ofs;
              If Not Found Then Begin M^.VGrp := G; M^.VSlot := K; End;
              Found := True;
              M^.Flags := M^.Flags Or SF_VIRTUAL;
            End;
        If Not Found And (M^.Flags And SF_VIRTUAL <> 0) Then
        Begin
          If C^.NG = 0 Then
          Begin
            FillChar(C^.G[0], SizeOf(TVGroup), 0);
            C^.G[0].DataOfs := -1;
            C^.NG := 1;
          End;
          M^.VGrp := 0;
          M^.VSlot := C^.G[0].N;
          GroupAdd(C^.G[0], M, 0);
        End;
      End;
      M := M^.MNext;
    End;
    { classe abstraite }
    For G := 0 To C^.NG - 1 Do
      For K := 0 To C^.G[G].N - 1 Do
        If C^.G[G].E^[K].F^.Flags And SF_PURE <> 0 Then C^.Abstract := True;
  End;
  C^.Complete := True;
End;

Function CurClassInfo : PClassInfo;
Begin
  If (CurScope^.Kind = SC_CLASS) And (CurScope^.Cls <> Nil) Then CurClassInfo := CurScope^.Cls^.Cls
  Else CurClassInfo := Nil;
End;

{ ajoute un champ non statique }
Function AddField(T : PType; Name : LongInt; FTy : PType; Ln, Cl : LongInt) : PSym;
Var S : PSym; C : PClassInfo;
Begin
  C := T^.Cls;
  S := NewSym(SK_FIELD, Name);
  S^.Ty := FTy;
  S^.Stor := ST_FIELD;
  S^.Access := CurAccess;
  S^.Ln := Ln; S^.Cl := Cl;
  If Name > 0 Then
  Begin
    If FindLocal(C^.Scope, Name) <> Nil Then ErrorAt(Ln, Cl, 'membre red' + #130 + 'fini : ' + NameOf(Name));
    AddSym(C^.Scope, S);
  End
  Else S^.Scope := C^.Scope;
  If C^.NF < 256 Then Begin C^.FArr[C^.NF] := S; Inc(C^.NF); End
  Else ErrorAt(Ln, Cl, 'trop de champs dans la classe (256 au plus)');
  AddMember(C, S);
  AddField := S;
End;

{ liste des bases }
Procedure ParseBaseList(T : PType);
Var C : PClassInfo; BT : PType; Virt : Boolean; Acc : LongInt;
Begin
  C := T^.Cls;
  Repeat
    Virt := False;
    While (TK = K_VIRTUAL) Or (TK = K_PUBLIC) Or (TK = K_PRIVATE) Or (TK = K_PROTECTED) Do
    Begin
      If TK = K_VIRTUAL Then Virt := True;
      Acc := TK;
      Next;
    End;
    If Not ParseNamedType(BT, False) Then
    Begin
      Err('classe de base attendue au lieu de ' + TokDesc);
      While (TK <> T_LBRC) And (TK <> T_COMMA) And (TK <> T_EOF) And (TK <> T_SEMI) Do Next;
    End
    Else
    Begin
      BT := Unqual(BT);
      EnsureComplete(BT);
      If BT^.Kind <> TY_CLASS Then Err('une base doit ' + #136 + 'tre une classe')
      Else If Not BT^.Cls^.Complete Then Err('classe de base incompl' + #138 + 'te : ' + TypeStr(BT))
      Else If C^.NB < 16 Then
      Begin
        C^.B[C^.NB].Ty := BT;
        C^.B[C^.NB].Virt := Virt;
        Inc(C^.NB);
      End;
    End;
    If TK = T_ELLIP Then Next;
  Until Not Accept(T_COMMA);
End;

Function FinishBaseList(T : PType) : Boolean;
Begin
  FinishBaseList := True;
End;

Procedure ParseMemberDecl(T : PType); Forward;

Procedure ParseClassBody(T : PType);
Var SaveSc : PScope; SaveAcc, SaveLC : LongInt; C : PClassInfo;
Begin
  C := T^.Cls;
  SaveSc := CurScope;
  SaveAcc := CurAccess;
  SaveLC := LinkageC;
  LinkageC := 0;
  CurScope := C^.Scope;
  If C^.IsStruct Or C^.IsUnion Then CurAccess := K_PUBLIC Else CurAccess := K_PRIVATE;
  C^.Being := True;
  Expect(T_LBRC);
  While (TK <> T_RBRC) And (TK <> T_EOF) Do
  Begin
    ParseMemberDecl(T);
    If ErrLimitHit Then Break;
  End;
  Expect(T_RBRC);
  FinishClass(T);
  C^.Being := False;
  CurScope := SaveSc;
  CurAccess := SaveAcc;
  LinkageC := SaveLC;
End;

Function FindTag(Sc : PScope; Name : LongInt) : PSym;
Var S : PSym;
Begin
  FindTag := Nil;
  S := FindLocal(Sc, Name);
  While S <> Nil Do
  Begin
    If (S^.Name = Name) And (S^.Scope = Sc) And (S^.Kind In [SK_CLASS, SK_ENUM]) Then Begin FindTag := S; Exit; End;
    If (S^.Name = Name) And (S^.Scope = Sc) And (S^.Kind = SK_TYPEDEF) And (S^.Ty <> Nil) And
      (Unqual(S^.Ty)^.Kind = TY_CLASS) Then Begin FindTag := S; Exit; End;
    S := S^.HNext;
  End;
End;

Procedure ParseClassSpec(Var DS : TDeclSpec);
Var K, Name : LongInt; IsU, IsS : Boolean; T : PType; S : PSym; Sc, Q : PScope; G, Def : Boolean;
    NA, I : LongInt; A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64;
    Tm : PSym; P : PInst; Save : LongInt;
Begin
  K := TK;
  IsU := K = K_UNION;
  IsS := K = K_STRUCT;
  Next;
  SkipAttributes;
  Name := 0;
  Q := Nil;
  T := Nil;
  If (TK = T_ID) Or (TK = T_SCOPE) Then
  Begin
    If ParseNestedQual(Q, G) Then ;
    If TK = T_ID Then Begin Name := TN; Next; End;
  End;
  { specialisation explicite : class X<int> }
  If (TK = T_LT) And (Name > 0) Then
  Begin
    If Q <> Nil Then Tm := LookupQual(Q, Name) Else Tm := Lookup(Name);
    Tm := ResolveAlias(Tm);
    If (Tm <> Nil) And (Tm^.Kind = SK_TEMPLATE) And Tm^.Tmpl^.IsClass Then
    Begin
      Next;
      ParseTemplateArgs(Tm, NA, A, AV);
      If InstTarget <> Nil Then
      Begin
        T := InstTarget;
        InstTarget := Nil;
      End
      Else
      Begin
        { creer l'instance (vide) et la remplir avec ce corps }
        P := Tm^.Tmpl^.Insts;
        While P <> Nil Do
        Begin
          If (P^.NA = NA) And SameTArgs(NA, P^.A, P^.AV, A, AV) Then Break;
          P := P^.Next;
        End;
        If P <> Nil Then T := P^.Ty
        Else
        Begin
          T := NewClassType(Name, Tm^.Tmpl^.Scope, IsU, IsS);
          T^.Cls^.TmplOf := Tm;
          T^.Cls^.NTA := NA;
          For I := 0 To NA - 1 Do Begin T^.Cls^.TA[I] := A[I]; T^.Cls^.TAV[I] := AV[I]; End;
          T^.Cls^.Key := '';
          T^.Cls^.Key := TypeStr(T);
          New(P);
          FillChar(P^, SizeOf(TInst), 0);
          P^.NA := NA;
          For I := 0 To NA - 1 Do Begin P^.A[I] := A[I]; P^.AV[I] := AV[I]; End;
          P^.Ty := T;
          P^.Next := Tm^.Tmpl^.Insts;
          Tm^.Tmpl^.Insts := P;
        End;
      End;
      T^.Cls^.IsUnion := IsU;
      T^.Cls^.IsStruct := IsS;
      T^.Cls^.Scope^.Parent := CurScope;
      If (TK = T_COLON) Or (TK = T_LBRC) Then
      Begin
        If T^.Cls^.Complete Then Err('sp' + #130 + 'cialisation d' + #130 + 'j' + #133 + ' d' + #130 + 'finie : ' + TypeStr(T))
        Else
        Begin
          If Accept(T_COLON) Then ParseBaseList(T);
          ParseClassBody(T);
        End;
        DS.Defined := True;
      End;
      DS.Ty := T;
      Exit;
    End;
  End;
  While (TK = T_ID) And (TN = NmFinal) Do Next;
  Def := (TK = T_LBRC) Or (TK = T_COLON);
  If InstTarget <> Nil Then
  Begin
    T := InstTarget;
    InstTarget := Nil;
    T^.Cls^.IsUnion := IsU;
    T^.Cls^.IsStruct := IsS;
    T^.Cls^.Scope^.Parent := CurScope;
    { nom injecte : X designe l'instance dans son corps }
    S := NewSym(SK_CLASS, Name);
    S^.Ty := T;
    AddSym(T^.Cls^.Scope, S);
  End
  Else If Def Then
  Begin
    If Q <> Nil Then Sc := Q Else Sc := CurScope;
    While (Sc^.Kind = SC_TMPL) Or (Sc^.Kind = SC_PROTO) Do Sc := Sc^.Parent;
    S := Nil;
    If Name > 0 Then S := FindTag(Sc, Name);
    If (S <> Nil) And (Unqual(S^.Ty)^.Kind = TY_CLASS) And Not Unqual(S^.Ty)^.Cls^.Complete And
      (S^.Kind = SK_CLASS) Then
    Begin
      T := Unqual(S^.Ty);
      T^.Cls^.IsUnion := IsU; T^.Cls^.IsStruct := IsS;
    End
    Else
    Begin
      If (S <> Nil) And (S^.Kind = SK_CLASS) Then Err('classe red' + #130 + 'finie : ' + NameOf(Name));
      T := NewClassType(Name, Sc, IsU, IsS);
      If (Sc^.Kind = SC_BLOCK) Or (Sc^.Kind = SC_FUNC) Then
      Begin
        Inc(LocalClassCnt);
        T^.Cls^.Local := True;
        T^.Cls^.Key := T^.Cls^.Key + '#' + IStr(LocalClassCnt);
      End;
      If Name > 0 Then
      Begin
        S := NewSym(SK_CLASS, Name);
        S^.Ty := T;
        S^.Access := CurAccess;
        AddSym(Sc, S);
      End;
    End;
  End
  Else
  Begin
    { reference ou declaration anticipee }
    If Name = 0 Then Begin Err('nom de classe attendu'); DS.Ty := TyErr; Exit; End;
    S := Nil;
    If TK = T_SEMI Then
    Begin
      Sc := CurScope;
      While (Sc^.Kind = SC_TMPL) Or (Sc^.Kind = SC_PROTO) Do Sc := Sc^.Parent;
      If Q <> Nil Then S := FindTag(Q, Name) Else S := FindTag(Sc, Name);
      DS.TagOnly := True;
    End
    Else If Q <> Nil Then S := LookupQual(Q, Name)
    Else S := Lookup(Name);
    S := ResolveAlias(S);
    If (S <> Nil) And (S^.Kind = SK_TEMPLATE) And (TK = T_LT) Then
    Begin
      Next;
      ParseTemplateArgs(S, NA, A, AV);
      DS.Ty := InstantiateClass(S, NA, A, AV);
      Exit;
    End;
    If (S <> Nil) And (S^.Kind In [SK_CLASS, SK_TYPEDEF]) And (S^.Ty <> Nil) Then
    Begin
      DS.Ty := S^.Ty;
      Exit;
    End;
    { nouvelle classe incomplete dans l'espace de noms englobant }
    If DS.TagOnly Then Sc := CurScope Else Sc := NsScope(CurScope);
    While (Sc^.Kind = SC_TMPL) Or (Sc^.Kind = SC_PROTO) Do Sc := Sc^.Parent;
    T := NewClassType(Name, Sc, IsU, IsS);
    S := NewSym(SK_CLASS, Name);
    S^.Ty := T;
    AddSym(Sc, S);
    DS.Ty := T;
    Exit;
  End;
  If Accept(T_COLON) Then ParseBaseList(T);
  ParseClassBody(T);
  DS.Ty := T;
  DS.Defined := True;
End;

{ ---------------- enumerations ---------------- }

Procedure ParseEnumSpec(Var DS : TDeclSpec);
Var Scoped : Boolean; Name : LongInt; T, UT : PType; C : PClassInfo; S, E : PSym; V : Int64;
    Sc, Q : PScope; G : Boolean; N : PNode; DS2 : TDeclSpec; K : TKeyAcc;
Begin
  Next;
  Scoped := False;
  If (TK = K_CLASS) Or (TK = K_STRUCT) Then Begin Scoped := True; Next; End;
  SkipAttributes;
  Name := 0; Q := Nil;
  If (TK = T_ID) Or (TK = T_SCOPE) Then
  Begin
    If ParseNestedQual(Q, G) Then ;
    If TK = T_ID Then Begin Name := TN; Next; End;
  End;
  UT := Nil;
  If TK = T_COLON Then
  Begin
    Next;
    If ParseDeclSpec(DS2, False) Then UT := DS2.Ty;
  End;
  If TK <> T_LBRC Then
  Begin
    If Q <> Nil Then S := LookupQual(Q, Name) Else S := Lookup(Name);
    S := ResolveAlias(S);
    If (S <> Nil) And (S^.Kind In [SK_ENUM, SK_TYPEDEF]) Then Begin DS.Ty := S^.Ty; Exit; End;
    If TK <> T_SEMI Then Err('enum inconnu : ' + NameOf(Name));
    { declaration opaque : enum X : int; }
  End;
  Sc := CurScope;
  While (Sc^.Kind = SC_TMPL) Or (Sc^.Kind = SC_PROTO) Do Sc := Sc^.Parent;
  T := NewType(TY_ENUM, 4, 4);
  New(C);
  FillChar(C^, SizeOf(TClassInfo), 0);
  C^.Name := Name;
  C^.Enum := True;
  C^.EnumScoped := Scoped;
  C^.Scope := NewScope(SC_CLASS, Sc);
  C^.Scope^.Cls := T;
  C^.Complete := True;
  KInit(K);
  ScopeKey(K, Sc);
  If Name > 0 Then KAdd(K, NameOf(Name)) Else KAdd(K, '(enum' + IStr(T^.Id) + ')');
  C^.Key := KStr(K);
  T^.Cls := C;
  If UT = Nil Then UT := TyInt;
  T^.Base := Unqual(UT);
  T^.Size := UT^.Size; T^.Align := UT^.Align;
  If Name > 0 Then
  Begin
    S := NewSym(SK_ENUM, Name);
    S^.Ty := T;
    AddSym(Sc, S);
  End;
  DS.Ty := T;
  If TK <> T_LBRC Then Exit;
  DS.Defined := True;
  Next;
  V := 0;
  While (TK <> T_RBRC) And (TK <> T_EOF) Do
  Begin
    If TK <> T_ID Then Begin Err('nom d''' + #130 + 'num' + #130 + 'ration attendu'); SkipToSemi; Exit; End;
    E := NewSym(SK_ECONST, TN);
    E^.Ty := T;
    E^.Ln := CurLn; E^.Cl := CurCl;
    Next;
    SkipAttributes;
    If Accept(T_ASSIGN) Then
    Begin
      N := ParseAssign;
      If Not ConstEval(N, V) Then Err('valeur d''' + #130 + 'num' + #130 + 'ration non constante');
    End;
    E^.CVal := V;
    AddSym(C^.Scope, E);
    If Not Scoped Then
    Begin
      { visible aussi dans la portee englobante }
      S := NewSym(SK_ALIAS, E^.Name);
      S^.Alias := E;
      AddSym(Sc, S);
    End;
    Inc(V);
    If Not Accept(T_COMMA) Then Break;
  End;
  Expect(T_RBRC);
  { type sous-jacent assez grand }
  If (V > $7FFFFFFF) Or (V < -$7FFFFFFF) Then Begin T^.Base := TyLLong; T^.Size := 8; End;
End;
{ ---------------- templates : parametres, enregistrement, instances ---------------- }

Var
  InstDepth : LongInt;         { > 0 : analyse d'une instance de template }
  InstFunc : Boolean;          { instance de fonction : declarer dans la portee de liaison }
  LastFuncDecl : PSym;
  NoGT : Boolean;              { '>' termine l'expression (arguments de template) }
  TParamCnt : LongInt;

Function MakeTParamType(Idx, Name : LongInt) : PType;
Var T : PType;
Begin
  T := NewType(TY_TPARAM, 4, 4);
  T^.TPIdx := Idx;
  T^.TPName := Name;
  MakeTParamType := T;
End;

{ portee qui lie les parametres d'un template a des arguments }
Function BindScope(Tm : PTmpl; NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64; Parent : PScope) : PScope;
Var Sc : PScope; S : PSym; I : LongInt;
Begin
  Sc := NewScope(SC_TMPL, Parent);
  For I := 0 To Tm^.NP - 1 Do
  Begin
    If I >= NA Then Break;
    If Tm^.P[I].Name = 0 Then Continue;
    If Tm^.P[I].IsType Or Tm^.P[I].IsTT Then
    Begin
      S := NewSym(SK_TYPEDEF, Tm^.P[I].Name);
      S^.Ty := A[I];
      If S^.Ty = Nil Then S^.Ty := TyErr;
      If Tm^.P[I].IsTT And (A[I] <> Nil) And (A[I]^.Kind = TY_CLASS) And (A[I]^.Cls^.TmplOf <> Nil) Then
      Begin
        S^.Kind := SK_ALIAS;
        S^.Alias := A[I]^.Cls^.TmplOf;
      End;
    End
    Else
    Begin
      S := NewSym(SK_ECONST, Tm^.P[I].Name);
      S^.Ofs := I;
      S^.Ty := Tm^.P[I].NTy;
      If (S^.Ty = Nil) Or IsDependent(S^.Ty) Then S^.Ty := TyInt;
      If A[I] <> Nil Then
      Begin
        { argument dependant (motif) }
        S^.Flags := SF_TEMPLINST;
        S^.CVal := 1;
      End
      Else S^.CVal := AV[I];
    End;
    AddSym(Sc, S);
  End;
  BindScope := Sc;
End;

{ portee de motif : parametres de type -> TY_TPARAM }
Function PatternScope(Tm : PTmpl; Parent : PScope; Var A : Array Of PType; Var AV : Array Of Int64) : PScope;
Var I : LongInt;
Begin
  For I := 0 To Tm^.NP - 1 Do
  Begin
    If Tm^.P[I].IsType Or Tm^.P[I].IsTT Then A[I] := MakeTParamType(I, Tm^.P[I].Name)
    Else A[I] := TyDep;
    AV[I] := 0;
  End;
  PatternScope := BindScope(Tm, Tm^.NP, A, AV, Parent);
End;

Procedure ParseTemplateParams(Tm : PTmpl);
Var DS : TDeclSpec; DN : TDeclName; T : PType; I, Depth : LongInt; A : Array[0..MAX_TARGS - 1] Of PType;
    AV : Array[0..MAX_TARGS - 1] Of Int64; Sc, SaveSc : PScope; Dummy : TTmpl;
Begin
  Tm^.NP := 0;
  Expect(T_LT);
  If TK = T_GT Then Begin Next; Exit; End;
  Repeat
    If Tm^.NP >= MAX_TARGS Then Begin Err('trop de param' + #138 + 'tres de template'); Break; End;
    I := Tm^.NP;
    FillChar(Tm^.P[I], SizeOf(TTParam), 0);
    If TK = K_TEMPLATE Then
    Begin
      { template<...> class TT }
      Next;
      FillChar(Dummy, SizeOf(Dummy), 0);
      ParseTemplateParams(@Dummy);
      If (TK = K_CLASS) Or (TK = K_TYPENAME) Then Next;
      Tm^.P[I].IsTT := True;
      If TK = T_ELLIP Then Begin Next; Tm^.P[I].Pack := True; End;
      If TK = T_ID Then Begin Tm^.P[I].Name := TN; Next; End;
      If Accept(T_ASSIGN) Then RecordDefault(Tm^.P[I].DefS, Tm^.P[I].DefE);
    End
    Else If ((TK = K_CLASS) Or (TK = K_TYPENAME)) And
      ((TKAt(1) = T_ID) Or (TKAt(1) = T_COMMA) Or (TKAt(1) = T_GT) Or (TKAt(1) = T_ASSIGN) Or (TKAt(1) = T_ELLIP)) And
      Not ((TKAt(1) = T_ID) And (TokK^[TP + 2] = T_SCOPE)) Then
    Begin
      Next;
      Tm^.P[I].IsType := True;
      If TK = T_ELLIP Then
      Begin
        Next;
        Tm^.P[I].Pack := True;
        Err('templates variadiques non pris en charge');
      End;
      If TK = T_ID Then Begin Tm^.P[I].Name := TN; Next; End;
      If Accept(T_ASSIGN) Then
      Begin
        Tm^.P[I].DefS := TP;
        { type par defaut : jusqu'a , ou > au niveau 0 des chevrons }
        Depth := 0;
        While TK <> T_EOF Do
        Begin
          If (Depth = 0) And ((TK = T_COMMA) Or (TK = T_GT)) Then Break;
          If (Depth = 0) And (TK = T_SHR) And (HalfGT <> TP) Then Break;
          If (TK = T_LPAR) Or (TK = T_LBRK) Then SkipBalanced
          Else If TK = T_LT Then Begin Inc(Depth); Next; End
          Else If TK = T_GT Then Begin Dec(Depth); Next; End
          Else If TK = T_SHR Then
          Begin
            { >> : ferme deux niveaux, ou un seul et laisse le second }
            If HalfGT = TP Then Begin Dec(Depth); Next; End
            Else If Depth >= 2 Then Begin Dec(Depth, 2); Next; End
            Else Begin Dec(Depth); HalfGT := TP; End;
          End
          Else Next;
        End;
        Tm^.P[I].DefE := TP;
      End;
    End
    Else
    Begin
      { parametre non-type }
      SaveSc := CurScope;
      Sc := PatternScope(Tm, CurScope, A, AV);
      CurScope := Sc;
      Inc(PatternMode);
      Tm^.P[I].NTyS := TP;
      If ParseDeclSpec(DS, False) Then
      Begin
        FillChar(DN, SizeOf(DN), 0);
        T := ParseDeclarator(DS.Ty, DN, True);
        Tm^.P[I].NTy := T;
        Tm^.P[I].Name := DN.Name;
      End
      Else Err('param' + #138 + 'tre de template attendu');
      Tm^.P[I].NTyE := TP;
      Dec(PatternMode);
      CurScope := SaveSc;
      If Accept(T_ASSIGN) Then
      Begin
        Tm^.P[I].DefS := TP;
        While Not ((TK = T_COMMA) Or (TK = T_GT) Or (TK = T_EOF)) Do
          If (TK = T_LPAR) Or (TK = T_LBRK) Then SkipBalanced Else Next;
        Tm^.P[I].DefE := TP;
      End;
    End;
    Inc(Tm^.NP);
  Until Not Accept(T_COMMA);
  ExpectGT;
End;

{ arguments explicites <...> (apres '<') }
Function ParseTemplateArgs(Tm : PSym; Var NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : Boolean;
Var IsT, SaveNoGT : Boolean; N : PNode; V : Int64; T : PTmpl;
Begin
  ParseTemplateArgs := True;
  NA := 0;
  T := Nil;
  If Tm <> Nil Then T := Tm^.Tmpl;
  If TK = T_GT Then Begin ExpectGT; Exit; End;
  If (TokK^[TP] = T_SHR) And (HalfGT <> TP) Then Begin ExpectGT; Exit; End;
  Repeat
    If NA >= MAX_TARGS Then Begin Err('trop d''arguments de template'); Break; End;
    If (T <> Nil) And (NA < T^.NP) Then IsT := T^.P[NA].IsType Or T^.P[NA].IsTT
    Else IsT := StartsType;
    If IsT And Not StartsType And (TK = T_ID) Then IsT := StartsType;
    If IsT Then
    Begin
      If (T <> Nil) And (NA < T^.NP) And T^.P[NA].IsTT Then
      Begin
        { argument template de template : nom d'un template de classe }
        N := Nil;
        A[NA] := Nil;
        If TK = T_ID Then
        Begin
          Tm := ResolveAlias(Lookup(TN));
          If (Tm <> Nil) And (Tm^.Kind = SK_TEMPLATE) Then
          Begin
            { represente par une instance vide marquee }
            A[NA] := NewType(TY_CLASS, 4, 4);
            New(A[NA]^.Cls);
            FillChar(A[NA]^.Cls^, SizeOf(TClassInfo), 0);
            A[NA]^.Cls^.TmplOf := Tm;
            A[NA]^.Cls^.Name := Tm^.Name;
            A[NA]^.Cls^.Key := 'template ' + NameOf(Tm^.Name);
          End;
          Next;
        End;
        If A[NA] = Nil Then A[NA] := TyErr;
      End
      Else A[NA] := ParseTypeId;
      AV[NA] := 0;
    End
    Else
    Begin
      SaveNoGT := NoGT;
      NoGT := True;
      N := ParseCondExpr;
      NoGT := SaveNoGT;
      A[NA] := Nil;
      If ConstEval(N, V) Then AV[NA] := V
      Else If PatternMode > 0 Then A[NA] := TyDep
      Else
      Begin
        Err('argument de template non constant');
        AV[NA] := 0;
      End;
    End;
    If TK = T_ELLIP Then Next;
    Inc(NA);
  Until Not Accept(T_COMMA);
  ExpectGT;
End;

{ etat de l'analyseur (relecture de jetons) }
Type
  TParseState = Record
    TP, HalfGT : LongInt;
    Sc : PScope;
    Acc, LC : LongInt;
    NoGT : Boolean;
    PM, ITH : LongInt;
    IF_ : Boolean;
    ES : Boolean;
    Sup : LongInt;
  End;

Procedure SaveParse(Var S : TParseState);
Begin
  S.TP := TP; S.HalfGT := HalfGT; S.Sc := CurScope; S.Acc := CurAccess; S.LC := LinkageC;
  S.NoGT := NoGT; S.PM := PatternMode; S.ITH := InTemplHdr; S.IF_ := InstFunc; S.ES := ExplicitSpec;
  S.Sup := Suppress;
  HalfGT := -1; NoGT := False; InstFunc := False; ExplicitSpec := False;
End;

Procedure RestoreParse(Var S : TParseState);
Begin
  TP := S.TP; HalfGT := S.HalfGT; CurScope := S.Sc; CurAccess := S.Acc; LinkageC := S.LC;
  NoGT := S.NoGT; PatternMode := S.PM; InTemplHdr := S.ITH; InstFunc := S.IF_; ExplicitSpec := S.ES;
  Suppress := S.Sup;
End;

{ arguments par defaut manquants }
Function FillDefaults(Tm : PTmpl; Var NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : Boolean;
Var St : TParseState; I : LongInt; Sc : PScope; N : PNode; V : Int64;
Begin
  FillDefaults := True;
  If NA >= Tm^.NP Then Exit;
  For I := NA To Tm^.NP - 1 Do
  Begin
    If Tm^.P[I].DefS = 0 Then Begin FillDefaults := False; Exit; End;
    SaveParse(St);
    Sc := BindScope(Tm, I, A, AV, Tm^.Scope);
    CurScope := Sc;
    TP := Tm^.P[I].DefS;
    NoGT := True;
    If Tm^.P[I].IsType Then
    Begin
      A[I] := ParseTypeId;
      AV[I] := 0;
    End
    Else
    Begin
      N := ParseCondExpr;
      A[I] := Nil;
      If ConstEval(N, V) Then AV[I] := V Else AV[I] := 0;
    End;
    RestoreParse(St);
    NA := I + 1;
  End;
End;

Function DeduceArgs(Tm : PTmpl; NP : LongInt; Var PT : Array Of PType; NAct : LongInt; Var AT : Array Of PType;
  Var A : Array Of PType; Var AV : Array Of Int64; Var Bound : Array Of Boolean) : Boolean; Forward;
Function DeduceType(P, A : PType; Var Res : Array Of PType; Var ResV : Array Of Int64; Var Bound : Array Of Boolean) : Boolean; Forward;

Procedure ApplyMemberDefs(T : PType; MD : PMDef); Forward;

{ instance de template de classe }
Function InstantiateClass(T : PSym; NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : PType;
Var Tm : PTmpl; P : PInst; R : PType; I : LongInt; Dep : Boolean; Sp, Best : PSpec;
    B : Array[0..MAX_TARGS - 1] Of PType; BV : Array[0..MAX_TARGS - 1] Of Int64;
    Bd : Array[0..MAX_TARGS - 1] Of Boolean; St : TParseState; Sc : PScope;
Begin
  T := ResolveAlias(T);
  Tm := T^.Tmpl;
  InstantiateClass := Nil;
  If Tm = Nil Then Exit;
  If Tm^.IsAlias Then
  Begin
    { template<...> using X = ... }
    If Not FillDefaults(Tm, NA, A, AV) Then ;
    SaveParse(St);
    Sc := BindScope(Tm, NA, A, AV, Tm^.Scope);
    CurScope := Sc;
    TP := Tm^.S;
    R := ParseTypeId;
    RestoreParse(St);
    InstantiateClass := R;
    Exit;
  End;
  If NA < Tm^.NP Then
    If Not FillDefaults(Tm, NA, A, AV) Then
    Begin
      If PatternMode = 0 Then Err('trop peu d''arguments pour le template ' + NameOf(T^.Name));
      InstantiateClass := TyErr;
      Exit;
    End;
  Dep := False;
  For I := 0 To NA - 1 Do If (A[I] <> Nil) And IsDependent(A[I]) Then Dep := True;
  P := Tm^.Insts;
  While P <> Nil Do
  Begin
    If (P^.NA = NA) And SameTArgs(NA, P^.A, P^.AV, A, AV) Then
    Begin
      InstantiateClass := P^.Ty;
      Exit;
    End;
    P := P^.Next;
  End;
  R := NewClassType(T^.Name, Tm^.Scope, False, False);
  R^.Cls^.TmplOf := T;
  R^.Cls^.NTA := NA;
  For I := 0 To NA - 1 Do Begin R^.Cls^.TA[I] := A[I]; R^.Cls^.TAV[I] := AV[I]; End;
  R^.Cls^.IsPattern := Dep;
  R^.Cls^.Key := '';
  R^.Cls^.Key := TypeStr(R);
  New(P);
  FillChar(P^, SizeOf(TInst), 0);
  P^.NA := NA;
  For I := 0 To NA - 1 Do Begin P^.A[I] := A[I]; P^.AV[I] := AV[I]; End;
  P^.Ty := R;
  P^.Next := Tm^.Insts;
  Tm^.Insts := P;
  If Dep Then R^.Cls^.Complete := False;
  InstantiateClass := R;
End;

{ analyse du corps d'une instance (a la demande) }
Procedure CompleteClass(T : PType);
Var C : PClassInfo; Tm : PTmpl; St : TParseState; Sc : PScope; Sp, Best : PSpec; I, NB : LongInt;
    B : Array[0..MAX_TARGS - 1] Of PType; BV : Array[0..MAX_TARGS - 1] Of Int64;
    Bd : Array[0..MAX_TARGS - 1] Of Boolean; Ok : Boolean; SaveTU : LongInt;
Begin
  T := Unqual(T);
  C := T^.Cls;
  If (C = Nil) Or C^.Complete Or C^.Being Or C^.IsPattern Or (C^.TmplOf = Nil) Then Exit;
  Tm := C^.TmplOf^.Tmpl;
  If (Tm = Nil) Or (Tm^.S = 0) Then Exit;
  If InstDepth > 40 Then Begin Err('instanciations trop profondes (r' + #130 + 'cursion ?)'); Exit; End;
  SaveParse(St);
  Inc(InstDepth);
  SaveTU := CurTU;
  C^.Being := True;
  { specialisations : explicite, puis partielles }
  Best := Nil;
  Sp := Tm^.Specs;
  While Sp <> Nil Do
  Begin
    If Sp^.NA = C^.NTA Then
    Begin
      If Sp^.T = Nil Then
      Begin
        If SameTArgs(C^.NTA, Sp^.A, Sp^.AV, C^.TA, C^.TAV) Then Begin Best := Sp; Break; End;
      End
      Else
      Begin
        For I := 0 To MAX_TARGS - 1 Do Begin B[I] := Nil; BV[I] := 0; Bd[I] := False; End;
        Ok := True;
        For I := 0 To C^.NTA - 1 Do
        Begin
          If Sp^.A[I] = Nil Then
          Begin
            If (C^.TA[I] <> Nil) Or (C^.TAV[I] <> Sp^.AV[I]) Then Ok := False;
          End
          Else If Sp^.A[I] = TyDep Then
          Begin
            { valeur non-type liee a un parametre de la specialisation : ignoree }
          End
          Else If (C^.TA[I] = Nil) Then Ok := False
          Else If Not DeduceType(Sp^.A[I], C^.TA[I], B, BV, Bd) Then Ok := False;
          If Not Ok Then Break;
        End;
        For I := 0 To Sp^.T^.NP - 1 Do If Ok And Not Bd[I] And Sp^.T^.P[I].IsType Then Ok := False;
        If Ok And (Best = Nil) Then Best := Sp;
      End;
    End;
    Sp := Sp^.Next;
  End;
  If Best <> Nil Then
  Begin
    If Best^.T = Nil Then Sc := NewScope(SC_TMPL, Best^.Scope)
    Else
    Begin
      { relier de nouveau pour les parametres de la specialisation }
      For I := 0 To MAX_TARGS - 1 Do Begin B[I] := Nil; BV[I] := 0; Bd[I] := False; End;
      For I := 0 To C^.NTA - 1 Do
        If (Best^.A[I] <> Nil) And (Best^.A[I] <> TyDep) And (C^.TA[I] <> Nil) Then
          DeduceType(Best^.A[I], C^.TA[I], B, BV, Bd);
      For I := 0 To C^.NTA - 1 Do
        If (Best^.A[I] = TyDep) And (C^.TA[I] = Nil) Then
        Begin
          { premier parametre non-type non lie }
          For NB := 0 To Best^.T^.NP - 1 Do
            If Not Best^.T^.P[NB].IsType And Not Bd[NB] Then
            Begin
              BV[NB] := C^.TAV[I]; Bd[NB] := True; B[NB] := Nil;
              Break;
            End;
        End;
      Sc := BindScope(Best^.T, Best^.T^.NP, B, BV, Best^.Scope);
    End;
    CurScope := Sc;
    TP := Best^.S;
    InstTarget := T;
  End
  Else
  Begin
    Sc := BindScope(Tm, C^.NTA, C^.TA, C^.TAV, Tm^.Scope);
    CurScope := Sc;
    TP := Tm^.S;
    InstTarget := T;
  End;
  CurAccess := K_PUBLIC;
  LinkageC := 0;
  ParseDeclaration(Sc);
  InstTarget := Nil;
  C^.Being := False;
  If Not C^.Complete Then
  Begin
    { la declaration n'etait qu'anticipee }
    Err('template ' + NameOf(C^.Name) + ' sans d' + #130 + 'finition');
    FinishClass(T);
  End;
  If Best = Nil Then ApplyMemberDefs(T, Tm^.MDefs);
  Dec(InstDepth);
  RestoreParse(St);
  CurTU := SaveTU;
End;

{ applique les definitions hors classe d'un template a une instance }
Procedure ApplyMemberDefs(T : PType; MD : PMDef);
Var C : PClassInfo; St : TParseState; Sc : PScope; I : LongInt; Tm : TTmpl;
Begin
  C := T^.Cls;
  While MD <> Nil Do
  Begin
    If Not MD^.Spec Then
    Begin
      SaveParse(St);
      Inc(InstDepth);
      FillChar(Tm, SizeOf(Tm), 0);
      Tm.NP := MD^.NP;
      For I := 0 To MD^.NP - 1 Do
      Begin
        Tm.P[I].Name := MD^.PN[I];
        Tm.P[I].IsType := C^.TA[I] <> Nil;
        Tm.P[I].NTy := TyInt;
      End;
      Sc := BindScope(@Tm, C^.NTA, C^.TA, C^.TAV, MD^.Scope);
      CurScope := Sc;
      TP := MD^.S;
      ParseDeclaration(Sc);
      Dec(InstDepth);
      RestoreParse(St);
    End;
    MD := MD^.Next;
  End;
End;

{ instance d'un template de fonction }
Function InstantiateFunc(T : PSym; NA : LongInt; Var A : Array Of PType; Var AV : Array Of Int64) : PSym;
Var Tm : PTmpl; P : PInst; I : LongInt; St : TParseState; Sc : PScope; S : PSym; SaveTU, SaveSE : LongInt;
Begin
  InstantiateFunc := Nil;
  Tm := T^.Tmpl;
  If NA < Tm^.NP Then If Not FillDefaults(Tm, NA, A, AV) Then Exit;
  For I := 0 To NA - 1 Do If (A[I] <> Nil) And IsDependent(A[I]) Then Exit;
  P := Tm^.Insts;
  While P <> Nil Do
  Begin
    If (P^.NA = NA) And SameTArgs(NA, P^.A, P^.AV, A, AV) Then
    Begin
      InstantiateFunc := P^.S;
      Exit;
    End;
    P := P^.Next;
  End;
  If InstDepth > 40 Then Begin Err('instanciations trop profondes (r' + #130 + 'cursion ?)'); Exit; End;
  New(P);
  FillChar(P^, SizeOf(TInst), 0);
  P^.NA := NA;
  For I := 0 To NA - 1 Do Begin P^.A[I] := A[I]; P^.AV[I] := AV[I]; End;
  SaveParse(St);
  SaveTU := CurTU;
  Inc(InstDepth);
  Sc := BindScope(Tm, NA, A, AV, Tm^.Scope);
  CurScope := Sc;
  TP := Tm^.S;
  InstFunc := True;
  LastFuncDecl := Nil;
  CurAccess := K_PUBLIC;
  LinkageC := 0;
  { SFINAE : une erreur dans la declaration (type de retour, parametres)
    ecarte le candidat sans message ; le corps est analyse plus tard }
  SaveSE := SupErrs;
  Inc(Suppress);
  ParseDeclaration(Sc);
  Dec(Suppress);
  S := LastFuncDecl;
  Dec(InstDepth);
  RestoreParse(St);
  CurTU := SaveTU;
  If SupErrs <> SaveSE Then S := Nil;
  If S = Nil Then Exit;
  S^.Flags := S^.Flags Or SF_TEMPLINST Or SF_LIB;
  S^.TArgs := P;
  P^.S := S;
  P^.Next := Tm^.Insts;
  Tm^.Insts := P;
  InstantiateFunc := S;
End;

{ ---------------- declaration de fonctions ---------------- }

Function SameParams(A, B : PType) : Boolean;
Var I : LongInt;
Begin
  SameParams := False;
  If (A = Nil) Or (B = Nil) Then Exit;
  If (A^.NP <> B^.NP) Or (A^.Variadic <> B^.Variadic) Or (A^.FCnst <> B^.FCnst) Then Exit;
  For I := 0 To A^.NP - 1 Do If Not SameType(A^.PT^[I], B^.PT^[I]) Then Exit;
  SameParams := True;
End;

{ symbole de la portee Sc avec le meme nom et les memes parametres }
Function FindSameFunc(Sc : PScope; Name : LongInt; FT : PType; Conv : Boolean) : PSym;
Var S : PSym;
Begin
  FindSameFunc := Nil;
  S := FindLocal(Sc, Name);
  While S <> Nil Do
  Begin
    If (S^.Scope = Sc) And (S^.Name = Name) Then
    Begin
      If (S^.Kind = SK_FUNC) And SameParams(S^.Ty, FT) And
        (Not Conv Or SameType(S^.Ty^.Base, FT^.Base)) Then
      Begin
        FindSameFunc := S;
        Exit;
      End;
      If S^.Over <> Nil Then
      Begin
        S := S^.Over;
        Continue;
      End;
    End;
    S := S^.HNext;
  End;
End;

{ fonction membre de classe de template : X<T>::f -> enregistre la definition }
Procedure AddMemberDef(Owner : PSym; Tm : PTmpl; S, E : LongInt);
Var MD : PMDef; I : LongInt; P : PInst; Tt : PTmpl;
Begin
  Tt := Owner^.Tmpl;
  New(MD);
  FillChar(MD^, SizeOf(TMDef), 0);
  MD^.NP := Tm^.NP;
  For I := 0 To Tm^.NP - 1 Do MD^.PN[I] := Tm^.P[I].Name;
  MD^.S := S;
  MD^.E := E;
  MD^.Scope := Tm^.Scope;
  If Tt^.MDLast = Nil Then Tt^.MDefs := MD Else Tt^.MDLast^.Next := MD;
  Tt^.MDLast := MD;
  { instances deja analysees }
  P := Tt^.Insts;
  While P <> Nil Do
  Begin
    If (P^.Ty <> Nil) And P^.Ty^.Cls^.Complete And Not P^.Ty^.Cls^.IsPattern Then
    Begin
      MD^.Next := Nil;
      ApplyMemberDefs(P^.Ty, MD);
    End;
    P := P^.Next;
  End;
  MD^.Next := Nil;
End;

Procedure RecordBody(S : PSym);
Var K : LongInt;
Begin
  If S^.FI = Nil Then
  Begin
    New(S^.FI);
    FillChar(S^.FI^, SizeOf(TFInfo), 0);
  End;
  S^.FI^.InitS := 0;
  S^.FI^.TryBody := False;
  If TK = K_TRY Then Begin S^.FI^.TryBody := True; Next; End;
  S^.BodyS := TP;
  If TK = T_COLON Then
  Begin
    S^.FI^.InitS := TP;
    Next;
    { liste d'initialisation : nom(...) ou nom<...> }
    While (TK <> T_EOF) Do
    Begin
      K := TK;
      If K = T_LBRC Then
      Begin
        If (TokK^[TP - 1] = T_RPAR) Or (TokK^[TP - 1] = T_RBRC) Then Break;
        SkipBalanced;
        Continue;
      End;
      If (K = T_LPAR) Or (K = T_LBRK) Then Begin SkipBalanced; Continue; End;
      Next;
    End;
    S^.BodyS := TP;
  End;
  If TK <> T_LBRC Then
  Begin
    Err('''{'' attendu (corps de la fonction)');
    SkipToSemi;
    Exit;
  End;
  SkipBalanced;
  If S^.FI^.TryBody Then
    While TK = K_CATCH Do
    Begin
      Next;
      If TK = T_LPAR Then SkipBalanced;
      If TK = T_LBRC Then SkipBalanced;
    End;
  S^.BodyE := TP;
  S^.Flags := S^.Flags Or SF_DEFINED;
  { les fonctions de l'utilisateur sont toujours traduites }
  If (S^.Flags And (SF_LIB Or SF_TEMPLINST) = 0) And (InstDepth = 0) Then QueueFunc(S);
End;

Function DeclareFunc(Sc : PScope; Var DS : TDeclSpec; Var DN : TDeclName; FT : PType) : PSym;
Var S, Old : PSym; Target, OwnerCls : PScope; Fl, I : LongInt; PT : TTypeArr; Member : Boolean;
    Ret : PType;
Begin
  Target := Sc;
  If DN.Scope <> Nil Then Target := DN.Scope;
  If DS.IsFriend And (DN.Scope = Nil) Then Target := NsScope(Sc);
  If InstFunc Then Target := Sc;
  While (Target^.Kind = SC_PROTO) Do Target := Target^.Parent;
  { classe proprietaire }
  OwnerCls := Nil;
  If Not DS.IsFriend Then
  Begin
    If Target^.Kind = SC_CLASS Then OwnerCls := Target
    Else If (Target^.Kind = SC_TMPL) And (Target^.Parent <> Nil) And (Target^.Parent^.Kind = SC_CLASS) And InstFunc Then
      OwnerCls := Target^.Parent
    Else If InstFunc And (DN.Scope <> Nil) And (DN.Scope^.Kind = SC_CLASS) Then OwnerCls := DN.Scope;
  End;
  Member := OwnerCls <> Nil;
  Fl := DS.Flags And (SF_STATIC Or SF_EXTERN Or SF_INLINE Or SF_VIRTUAL Or SF_EXPLICIT Or SF_EXTC Or SF_CONSTEXPR);
  If LinkageC > 0 Then Fl := Fl Or SF_EXTC;
  If Member Then
  Begin
    Fl := (Fl Or SF_MEMBER) And Not SF_EXTC;
    If DN.Scope <> Nil Then Fl := Fl And Not SF_STATIC;   { static n'est repete que dans la classe }
  End;
  If DN.IsCtor Then Fl := Fl Or SF_CTOR;
  If DN.IsDtor Then Fl := Fl Or SF_DTOR;
  If DN.IsOper Then Fl := Fl Or SF_OPER;
  If DN.IsConv Then
  Begin
    Fl := Fl Or SF_CONV;
    For I := 0 To FT^.NP - 1 Do PT[I] := FT^.PT^[I];
    FT := FuncType(DN.ConvTy, FT^.NP, PT, FT^.Variadic, FT^.FCnst);
  End;
  If (DN.IsCtor Or DN.IsDtor) And (FT^.Base <> TyVoid) Then
  Begin
    For I := 0 To FT^.NP - 1 Do PT[I] := FT^.PT^[I];
    FT := FuncType(TyVoid, FT^.NP, PT, FT^.Variadic, FT^.FCnst);
  End;
  If DS.IsFriend Then Fl := Fl Or SF_FRIEND;
  If FileIsLib Then Fl := Fl Or SF_LIB;
  If (DN.Name = NmOperNew) Or (DN.Name = NmOperDel) Or (DN.Name = NmOperNewA) Or (DN.Name = NmOperDelA) Then
    If Member Then Fl := Fl Or SF_STATIC;
  { declaration existante }
  Old := Nil;
  If Not InstFunc And Not DN.HasTA Then
  Begin
    If DS.IsFriend And (DN.Scope = Nil) Then Old := FindSameFunc(Target, DN.Name, FT, DN.IsConv)
    Else Old := FindSameFunc(Target, DN.Name, FT, DN.IsConv);
  End;
  If (Old = Nil) And (DN.Scope <> Nil) And (DN.Scope^.Kind = SC_CLASS) And Not InstFunc Then
  Begin
    Err('aucune d' + #130 + 'claration de ' + NameOf(DN.Name) + ' dans ' + TypeStr(DN.Scope^.Cls) + ' avec ces param' + #138 + 'tres');
  End;
  If Old <> Nil Then
  Begin
    S := Old;
    { arguments par defaut de la nouvelle declaration }
    If (DN.FI <> Nil) And (S^.FI <> Nil) Then
      For I := 0 To DN.FI^.NP - 1 Do
        If (DN.FI^.DefS[I] > 0) And (S^.FI^.DefS[I] = 0) Then
        Begin
          S^.FI^.DefS[I] := DN.FI^.DefS[I];
          S^.FI^.DefE[I] := DN.FI^.DefE[I];
          S^.FI^.DefScope := DN.FI^.DefScope;
        End;
    { les noms des parametres de la definition }
    If (DN.FI <> Nil) And (S^.FI <> Nil) Then
      For I := 0 To DN.FI^.NP - 1 Do S^.FI^.PName[I] := DN.FI^.PName[I];
    If (TK = T_LBRC) Or (TK = T_COLON) Or (TK = K_TRY) Then
    Begin
      If (S^.Flags And SF_DEFINED <> 0) And (S^.BodyS > 0) And (S^.Flags And SF_LIB = 0) Then
        Err('fonction red' + #130 + 'finie : ' + NameOf(DN.Name));
      If DN.Scope <> Nil Then S^.BodyScope := DN.Scope Else If Not DS.IsFriend Then S^.BodyScope := Sc;
      S^.Ln := DN.Ln; S^.Cl := DN.Cl;
      S^.TU := CurTU;
      S^.Flags := S^.Flags Or (Fl And (SF_INLINE Or SF_LIB));
    End;
    LastFuncDecl := S;
    DeclareFunc := S;
    Exit;
  End;
  S := NewSym(SK_FUNC, DN.Name);
  S^.Ty := FT;
  S^.Flags := Fl;
  S^.FI := DN.FI;
  If S^.FI = Nil Then
  Begin
    New(S^.FI);
    FillChar(S^.FI^, SizeOf(TFInfo), 0);
    S^.FI^.NP := FT^.NP;
  End;
  S^.Access := CurAccess;
  S^.Ln := DN.Ln; S^.Cl := DN.Cl;
  S^.Imp := 0;
  If DS.ImpDll > 0 Then
  Begin
    S^.Imp := ImportIndex(DS.ImpDll, DN.Name) + 1;
    S^.ImpConv := DS.ImpConv;
  End;
  S^.Intr := DS.Intr;
  If DN.Scope <> Nil Then S^.BodyScope := DN.Scope Else S^.BodyScope := Sc;
  If DS.IsFriend Then S^.BodyScope := Sc;
  If InstFunc And (OwnerCls <> Nil) Then
  Begin
    { membre template instancie : rattache a la classe pour le nom de lien }
    S^.Flags := S^.Flags Or SF_MEMBER;
  End;
  AddOverload(Target, S);
  If InstFunc Then
  Begin
    { l'instance garde la classe comme portee de lien }
    If OwnerCls <> Nil Then S^.Scope := OwnerCls;
  End;
  If (Target^.Kind = SC_CLASS) And (Target^.Cls <> Nil) And (Target^.Cls^.Cls <> Nil) And Not InstFunc Then
    AddMember(Target^.Cls^.Cls, S);
  LastFuncDecl := S;
  DeclareFunc := S;
End;

{ suite d'une declaration de fonction : corps, = 0, = default, = delete, ; }
Function FuncTail(S : PSym) : Boolean;
Begin
  FuncTail := False;
  If (TK = T_LBRC) Or (TK = T_COLON) Or (TK = K_TRY) Then
  Begin
    RecordBody(S);
    FuncTail := True;
    Exit;
  End;
  If TK = T_ASSIGN Then
  Begin
    Next;
    If (TK = T_INT) And (IntPool^[TN] = 0) Then
    Begin
      Next;
      S^.Flags := S^.Flags Or SF_PURE Or SF_VIRTUAL;
    End
    Else If TK = K_DEFAULT Then
    Begin
      Next;
      S^.Flags := S^.Flags Or SF_DEFAULTED Or SF_DEFINED Or SF_INLINE Or SF_LIB;
    End
    Else If TK = K_DELETE Then
    Begin
      Next;
      S^.Flags := S^.Flags Or SF_DELETED Or SF_DEFINED;
    End
    Else Err('0, default ou delete attendu');
  End;
End;

{ ---------------- espaces de noms, using ---------------- }

Procedure ParseNamespace;
Var Name : LongInt; S : PSym; Sc, SaveSc : PScope; Inl : Boolean; Target : PScope; G : Boolean;
Begin
  Inl := False;
  If TK = K_INLINE Then Begin Inl := True; Next; End;
  Next;
  SkipAttributes;
  Name := 0;
  If TK = T_ID Then
  Begin
    Name := TN;
    Next;
    { namespace A::B < > }
    While TK = T_SCOPE Do
    Begin
      Next;
      If TK = T_ID Then
      Begin
        S := FindLocal(CurScope, Name);
        If (S = Nil) Or (S^.Kind <> SK_NAMESPACE) Then
        Begin
          S := NewSym(SK_NAMESPACE, Name);
          S^.BodyScope := NewScope(SC_NS, CurScope);
          S^.BodyScope^.Sym := S;
          S^.BodyScope^.Name := Name;
          AddSym(CurScope, S);
        End;
        CurScope := S^.BodyScope;
        Name := TN;
        Next;
      End;
    End;
  End;
  { alias : namespace X = Y; }
  If TK = T_ASSIGN Then
  Begin
    Next;
    If ParseNestedQual(Target, G) Then ;
    If TK = T_ID Then
    Begin
      If Target <> Nil Then S := LookupQual(Target, TN) Else S := Lookup(TN);
      S := ResolveAlias(S);
      Next;
      If (S <> Nil) And (S^.Kind = SK_NAMESPACE) Then
      Begin
        S := NewSym(SK_ALIAS, Name);
        S^.Alias := ResolveAlias(S);
        S^.Alias := ResolveAlias(Lookup(TokN^[TP - 1]));
        AddSym(CurScope, S);
      End
      Else Err('espace de noms inconnu');
    End;
    Expect(T_SEMI);
    Exit;
  End;
  SaveSc := CurScope;
  If Name > 0 Then
  Begin
    S := FindLocal(CurScope, Name);
    While (S <> Nil) And Not ((S^.Kind = SK_NAMESPACE) And (S^.Scope = CurScope) And (S^.Name = Name)) Do S := S^.HNext;
  End
  Else
  Begin
    { anonyme : un par unite, utilise par defaut }
    S := FindLocal(CurScope, NmDummy);
  End;
  If (S = Nil) Or (S^.Kind <> SK_NAMESPACE) Then
  Begin
    If Name > 0 Then S := NewSym(SK_NAMESPACE, Name) Else S := NewSym(SK_NAMESPACE, NmDummy);
    Sc := NewScope(SC_NS, CurScope);
    Sc^.Sym := S;
    Sc^.Name := Name;
    Sc^.InlineNs := Inl;
    S^.BodyScope := Sc;
    AddSym(CurScope, S);
    If Name = 0 Then
    Begin
      If CurScope^.NUse < 8 Then Begin CurScope^.UseNs[CurScope^.NUse] := Sc; Inc(CurScope^.NUse); End;
    End;
    If (Name = NmStd) And (CurScope = GlobalScope) Then StdScope := Sc;
  End;
  Sc := S^.BodyScope;
  CurScope := Sc;
  Expect(T_LBRC);
  While (TK <> T_RBRC) And (TK <> T_EOF) Do
  Begin
    ParseDeclaration(CurScope);
    If ErrLimitHit Then Break;
  End;
  Expect(T_RBRC);
  CurScope := SaveSc;
  { namespace A::B : revenir a la portee d'origine }
  While (CurScope^.Kind = SC_NS) And (CurScope <> GlobalScope) And (CurScope^.Parent <> Nil) And
    (TokK^[TP] <> T_EOF) And False Do CurScope := CurScope^.Parent;
End;

Procedure AddUsingDirective(Sc, Ns : PScope);
Var I : LongInt;
Begin
  For I := 0 To Sc^.NUse - 1 Do If Sc^.UseNs[I] = Ns Then Exit;
  If Sc^.NUse < 8 Then Begin Sc^.UseNs[Sc^.NUse] := Ns; Inc(Sc^.NUse); End
  Else Err('trop de directives using dans cette port' + #130 + 'e');
End;

Procedure ParseUsing(Sc : PScope);
Var Q : PScope; G : Boolean; S, A, F : PSym; Name : LongInt; T : PType; DS : TDeclSpec;
Begin
  Next;
  If TK = K_NAMESPACE Then
  Begin
    Next;
    If ParseNestedQual(Q, G) Then ;
    If TK = T_ID Then
    Begin
      If Q <> Nil Then S := LookupQual(Q, TN) Else S := Lookup(TN);
      S := ResolveAlias(S);
      If (S = Nil) Or (S^.Kind <> SK_NAMESPACE) Then Err('espace de noms inconnu : ' + NameOf(TN))
      Else AddUsingDirective(Sc, S^.BodyScope);
      Next;
    End
    Else Err('nom d''espace de noms attendu');
    Expect(T_SEMI);
    Exit;
  End;
  { alias de type : using X = type; }
  If (TK = T_ID) And (TKAt(1) = T_ASSIGN) Then
  Begin
    Name := TN;
    Next; Next;
    T := ParseTypeId;
    S := NewSym(SK_TYPEDEF, Name);
    S^.Ty := T;
    S^.Access := CurAccess;
    AddSym(Sc, S);
    Expect(T_SEMI);
    Exit;
  End;
  { declaration using : using A::b; }
  If TK = K_TYPENAME Then Next;
  If Not ParseNestedQual(Q, G) Or (Q = Nil) Then
  Begin
    If Not QualDep Then Err('nom qualifi' + #130 + ' attendu apr' + #138 + 's using');
    SkipToSemi;
    Exit;
  End;
  If TK = K_OPERATOR Then
  Begin
    Next;
    If (TK >= T_LPAR) And (TK <= T_LAST_PUNCT) Then Begin Name := OperName(TK); Next; End
    Else Begin Name := NmConv; SkipToSemi; Exit; End;
    If (Name = OperName(T_LPAR)) Then Begin Expect(T_RPAR); Name := NmOperCall; End;
    If (Name = OperName(T_LBRK)) Then Begin Expect(T_RBRK); Name := NmOperIdx; End;
  End
  Else If TK = T_ID Then
  Begin
    Name := TN;
    Next;
  End
  Else Begin Err('nom attendu'); SkipToSemi; Exit; End;
  { constructeurs herites : non pris en charge (ignores) }
  If (Q^.Kind = SC_CLASS) And (Q^.Cls <> Nil) And (Q^.Cls^.Cls^.Name = Name) Then
  Begin
    Expect(T_SEMI);
    Exit;
  End;
  S := LookupQual(Q, Name);
  If S = Nil Then
  Begin
    Err(NameOf(Name) + ' introuvable');
    Expect(T_SEMI);
    Exit;
  End;
  { toutes les surcharges }
  F := ResolveAlias(S);
  While F <> Nil Do
  Begin
    A := NewSym(SK_ALIAS, Name);
    A^.Alias := F;
    A^.Access := CurAccess;
    If (F^.Kind = SK_FUNC) Or (F^.Kind = SK_TEMPLATE) Then AddOverload(Sc, A) Else AddSym(Sc, A);
    If (F^.Kind = SK_FUNC) Or (F^.Kind = SK_TEMPLATE) Then F := ResolveAlias(F^.Over) Else F := Nil;
  End;
  Expect(T_SEMI);
End;

Procedure ParseStaticAssert;
Var N : PNode; V : Int64; Msg : String;
Begin
  Next;
  Expect(T_LPAR);
  N := ParseAssign;
  Msg := '';
  If Accept(T_COMMA) Then
  Begin
    If TK = T_STR Then Begin Msg := SLitStr(TN); Next; End;
  End;
  Expect(T_RPAR);
  Expect(T_SEMI);
  If PatternMode > 0 Then Exit;
  If Not ConstEval(N, V) Then ErrN(N, 'static_assert : expression non constante')
  Else If V = 0 Then ErrN(N, 'static_assert : ' + Msg);
End;

{ ---------------- template<...> ---------------- }

Procedure ParseTemplateDecl(Sc : PScope);
Var Tm : PTmpl; S, Ex, Owner : PSym; St : TParseState; PSc : PScope; DS : TDeclSpec; DN : TDeclName;
    T : PType; A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64;
    Start, Fin, Name, I, NA : LongInt; Sp : PSpec; IsCls : Boolean; Save : LongInt; Q : PScope; G : Boolean;
Begin
  Next;
  If TK <> T_LT Then
  Begin
    { instanciation explicite : ignoree }
    SkipToSemi;
    Exit;
  End;
  If (TKAt(1) = T_GT) Then
  Begin
    { specialisation explicite }
    Next; Next;
    ExplicitSpec := True;
    ParseDeclaration(Sc);
    ExplicitSpec := False;
    Exit;
  End;
  New(Tm);
  FillChar(Tm^, SizeOf(TTmpl), 0);
  Tm^.Scope := Sc;
  Tm^.TU := CurTU;
  Tm^.Lib := FileIsLib;
  Inc(InTemplHdr);
  ParseTemplateParams(Tm);
  Dec(InTemplHdr);
  { template<...> template<...> : membre template d'un template de classe (ignore) }
  If TK = K_TEMPLATE Then
  Begin
    Next;
    If TK = T_LT Then SkipBalanced;
    While (TK <> T_GT) And (TK <> T_EOF) Do Next;
    SkipToSemi;
    Exit;
  End;
  Start := TP;
  SkipToSemi;
  Fin := TP;
  Tm^.S := Start;
  Tm^.E := Fin;
  TP := Start;
  HalfGT := -1;
  { alias : template<...> using X = ... ; }
  If (TK = K_USING) And (TKAt(1) = T_ID) And (TokK^[TP + 2] = T_ASSIGN) Then
  Begin
    Name := TokN^[TP + 1];
    Tm^.IsAlias := True;
    Tm^.S := TP + 3;
    S := NewSym(SK_TEMPLATE, Name);
    S^.Tmpl := Tm;
    AddSym(Sc, S);
    TP := Fin;
    Exit;
  End;
  { template de classe ? }
  Save := TP;
  While (TK = T_LBRK) And (TKAt(1) = T_LBRK) Do SkipAttributes;
  IsCls := False;
  If (TK = K_CLASS) Or (TK = K_STRUCT) Or (TK = K_UNION) Then
  Begin
    Next;
    SkipAttributes;
    If TK = T_ID Then
    Begin
      Name := TN;
      Next;
      If (TK = T_LBRC) Or (TK = T_COLON) Or (TK = T_SEMI) Or ((TK = T_ID) And (TN = NmFinal)) Then IsCls := True
      Else If TK = T_LT Then
      Begin
        { specialisation partielle }
        Ex := ResolveAlias(Lookup(Name));
        If (Ex <> Nil) And (Ex^.Kind = SK_TEMPLATE) And Ex^.Tmpl^.IsClass Then
        Begin
          New(Sp);
          FillChar(Sp^, SizeOf(TSpec), 0);
          Sp^.T := Tm;
          Sp^.Scope := Sc;
          Sp^.S := Start;
          Sp^.E := Fin;
          SaveParse(St);
          PSc := PatternScope(Tm, Sc, A, AV);
          CurScope := PSc;
          Inc(PatternMode); Inc(Suppress);
          Next;
          ParseTemplateArgs(Ex, NA, Sp^.A, Sp^.AV);
          Sp^.NA := NA;
          RestoreParse(St);
          Sp^.Next := Ex^.Tmpl^.Specs;
          Ex^.Tmpl^.Specs := Sp;
          TP := Fin;
          Exit;
        End;
      End;
    End;
  End;
  TP := Save;
  If IsCls Then
  Begin
    Ex := FindLocal(Sc, Name);
    While (Ex <> Nil) And Not ((Ex^.Name = Name) And (Ex^.Scope = Sc) And (Ex^.Kind = SK_TEMPLATE)) Do Ex := Ex^.HNext;
    If Ex <> Nil Then
    Begin
      { declaration anticipee puis definition : garder la definition }
      If TokK^[Fin - 1] <> T_SEMI Then ;
      If (Ex^.Tmpl^.S > 0) And Not ((TokK^[Fin - 1] = T_SEMI) And (TokK^[Fin - 2] = T_ID)) Then
      Begin
        { la nouvelle declaration a un corps ? }
        I := Start;
        While (I < Fin) And (TokK^[I] <> T_LBRC) Do Inc(I);
        If I < Fin Then
        Begin
          Ex^.Tmpl^.S := Start;
          Ex^.Tmpl^.E := Fin;
          { les parametres de la definition (noms et valeurs par defaut) }
          For I := 0 To Tm^.NP - 1 Do
          Begin
            If (Tm^.P[I].DefS = 0) And (I < Ex^.Tmpl^.NP) Then
            Begin
              Tm^.P[I].DefS := Ex^.Tmpl^.P[I].DefS; Tm^.P[I].DefE := Ex^.Tmpl^.P[I].DefE;
            End;
            Ex^.Tmpl^.P[I] := Tm^.P[I];
          End;
          Ex^.Tmpl^.Scope := Sc;
        End;
      End;
      TP := Fin;
      Exit;
    End;
    Tm^.IsClass := True;
    S := NewSym(SK_TEMPLATE, Name);
    S^.Tmpl := Tm;
    S^.Access := CurAccess;
    AddSym(Sc, S);
    TP := Fin;
    Exit;
  End;
  { fonction, membre hors classe, variable statique d'un template de classe }
  SaveParse(St);
  PSc := PatternScope(Tm, Sc, A, AV);
  CurScope := PSc;
  Inc(PatternMode); Inc(Suppress);
  LastQualTmpl := Nil;
  FillChar(DN, SizeOf(DN), 0);
  If ParseDeclSpec(DS, True) Then ;
  If DS.Ty = Nil Then DS.Ty := TyVoid;
  { seule la qualification du nom declare designe un template proprietaire }
  LastQualTmpl := Nil;
  T := ParseDeclarator(DS.Ty, DN, False);
  Owner := LastQualTmpl;
  Dec(PatternMode); Dec(Suppress);
  RestoreParse(St);
  If Owner <> Nil Then
  Begin
    AddMemberDef(Owner, Tm, Start, Fin);
    TP := Fin;
    Exit;
  End;
  If (T = Nil) Or (T^.Kind <> TY_FUNC) Then
  Begin
    { template de variable (C++14) : non pris en charge }
    If DN.Scope = Nil Then Err('templates de variables non pris en charge');
    TP := Fin;
    Exit;
  End;
  If DN.Name = 0 Then Begin TP := Fin; Exit; End;
  { template de fonction }
  S := NewSym(SK_TEMPLATE, DN.Name);
  S^.Tmpl := Tm;
  S^.Access := CurAccess;
  Ex := NewSym(SK_FUNC, DN.Name);
  Ex^.Ty := T;
  Ex^.FI := DN.FI;
  If Ex^.FI = Nil Then Begin New(Ex^.FI); FillChar(Ex^.FI^, SizeOf(TFInfo), 0); End;
  Ex^.Flags := DS.Flags;
  If DN.IsCtor Then Ex^.Flags := Ex^.Flags Or SF_CTOR;
  If DN.IsConv Then Ex^.Flags := Ex^.Flags Or SF_CONV;
  If (Sc^.Kind = SC_CLASS) And Not DS.IsFriend Then Ex^.Flags := Ex^.Flags Or SF_MEMBER;
  Ex^.Scope := PSc;
  Tm^.Pattern := Ex;
  S^.Flags := Ex^.Flags;
  If DN.Scope <> Nil Then
  Begin
    { definition hors classe d'un membre template d'une classe ordinaire }
    Ex := FindLocal(DN.Scope, DN.Name);
    While (Ex <> Nil) And Not ((Ex^.Scope = DN.Scope) And (Ex^.Name = DN.Name) And (Ex^.Kind = SK_TEMPLATE)) Do Ex := Ex^.HNext;
    If (Ex <> Nil) And (Ex^.Kind = SK_TEMPLATE) Then
    Begin
      Ex^.Tmpl^.S := Start;
      Ex^.Tmpl^.E := Fin;
      For I := 0 To Tm^.NP - 1 Do Ex^.Tmpl^.P[I].Name := Tm^.P[I].Name;
    End;
    TP := Fin;
    Exit;
  End;
  If DS.IsFriend Then
  Begin
    { template ami : visible dans l'espace de noms }
    Tm^.Scope := Sc;
    AddOverload(NsScope(Sc), S);
    TP := Fin;
    Exit;
  End;
  { declaration puis definition du meme template : garder la definition }
  Ex := FindLocal(Sc, DN.Name);
  While Ex <> Nil Do
  Begin
    If (Ex^.Scope = Sc) And (Ex^.Name = DN.Name) Then
    Begin
      If (Ex^.Kind = SK_TEMPLATE) And Not Ex^.Tmpl^.IsClass And (Ex^.Tmpl^.Pattern <> Nil) And
        (Ex^.Tmpl^.NP = Tm^.NP) And SameParams(Ex^.Tmpl^.Pattern^.Ty, T) And
        SameType(Ex^.Tmpl^.Pattern^.Ty^.Base, T^.Base) Then
      Begin
        I := Start;
        While (I < Fin) And (TokK^[I] <> T_LBRC) Do Inc(I);
        If I < Fin Then
        Begin
          For I := 0 To Tm^.NP - 1 Do
            If (Tm^.P[I].DefS = 0) Then Begin Tm^.P[I].DefS := Ex^.Tmpl^.P[I].DefS; Tm^.P[I].DefE := Ex^.Tmpl^.P[I].DefE; End;
          Ex^.Tmpl^ := Tm^;
        End;
        TP := Fin;
        Exit;
      End;
      Ex := Ex^.Over;
      Continue;
    End;
    Ex := Ex^.HNext;
  End;
  AddOverload(Sc, S);
  TP := Fin;
End;

{ ---------------- declarations generales ---------------- }

Procedure ParseLinkageSpec;
Var SaveLC : LongInt;
Begin
  { extern "C" ... }
  Next;
  SaveLC := LinkageC;
  If StrTokVal = 'C' Then LinkageC := 1 Else LinkageC := 0;
  Next;
  If TK = T_LBRC Then
  Begin
    Next;
    While (TK <> T_RBRC) And (TK <> T_EOF) Do
    Begin
      ParseDeclaration(CurScope);
      If ErrLimitHit Then Break;
    End;
    Expect(T_RBRC);
  End
  Else ParseDeclaration(CurScope);
  LinkageC := SaveLC;
End;

Procedure DeclareTypedef(Sc : PScope; Name : LongInt; T : PType);
Var S, Old : PSym; C : PClassInfo;
Begin
  If Name = 0 Then Begin Err('nom de type attendu'); Exit; End;
  Old := FindLocal(Sc, Name);
  If (Old <> Nil) And (Old^.Kind = SK_TYPEDEF) And SameType(Old^.Ty, T) Then Exit;
  If (Old <> Nil) And (Old^.Kind In [SK_CLASS, SK_ENUM]) And SameType(Old^.Ty, T) Then Exit;
  { typedef struct < > X; : la classe anonyme prend le nom }
  C := ClassOf(T);
  If (C = Nil) And (T^.Kind = TY_ENUM) Then C := T^.Cls;
  If (C <> Nil) And (C^.Name = 0) Then
  Begin
    C^.Name := Name;
    C^.Key := '';
    C^.Key := TypeStr(T);
    If C^.Scope <> Nil Then C^.Scope^.Name := Name;
  End;
  S := NewSym(SK_TYPEDEF, Name);
  S^.Ty := T;
  S^.Access := CurAccess;
  If (Old <> Nil) And (Old^.Kind = SK_TYPEDEF) And (PatternMode = 0) Then
    Err('type red' + #130 + 'fini : ' + NameOf(Name));
  AddSym(Sc, S);
End;

Procedure DeclareGlobalVar(Sc : PScope; Var DS : TDeclSpec; Var DN : TDeclName; T : PType); Forward;
Procedure DeclareMember(Cls : PType; Var DS : TDeclSpec; Var DN : TDeclName; T : PType; Var Done : Boolean); Forward;

Procedure ParseDeclaration(Sc : PScope);
Var DS : TDeclSpec; DN : TDeclName; T, Base : PType; S : PSym; Done : Boolean; Start : LongInt;
Begin
  SkipAttributes;
  FileIsLib := ((TokCl^[TP] Shr 16) And $FF) = 0;
  Case TK Of
    T_SEMI : Begin Next; Exit; End;
    K_NAMESPACE : Begin ParseNamespace; Exit; End;
    K_INLINE :
      If TKAt(1) = K_NAMESPACE Then Begin ParseNamespace; Exit; End;
    K_USING : Begin ParseUsing(Sc); Exit; End;
    K_TEMPLATE : Begin ParseTemplateDecl(Sc); Exit; End;
    K_STATIC_ASSERT : Begin ParseStaticAssert; Exit; End;
    K_EXPORT : Begin Next; ParseDeclaration(Sc); Exit; End;
    K_ASM : Begin SkipToSemi; Exit; End;
    K_EXTERN :
      If TKAt(1) = T_STR Then
      Begin
        If TokK^[TP + 2] = T_LBRC Then Begin ParseLinkageSpec; Exit; End;
        If SLitStr(TokN^[TP + 1]) = 'C' Then
        Begin
          Next; Next;
          LinkageC := LinkageC + 1;
          ParseDeclaration(Sc);
          LinkageC := LinkageC - 1;
          Exit;
        End;
      End
      Else If TKAt(1) = K_TEMPLATE Then Begin SkipToSemi; Exit; End;
  End;
  Start := TP;
  If Not ParseDeclSpec(DS, True) Then
  Begin
    { constructeur ou destructeur hors classe, conversion }
    If Not ((TK = T_ID) Or (TK = T_SCOPE) Or (TK = T_TILDE) Or (TK = K_OPERATOR)) Then
    Begin
      Err('d' + #130 + 'claration attendue au lieu de ' + TokDesc);
      Next;
      SkipToSemi;
      Exit;
    End;
  End;
  If TK = T_SEMI Then
  Begin
    Next;
    Exit;
  End;
  If (Sc^.Kind = SC_CLASS) And (Sc^.Cls <> Nil) Then
  Begin
    { ne devrait pas arriver : voir ParseMemberDecl }
  End;
  Base := DS.Ty;
  If Base = Nil Then Base := TyVoid;
  Repeat
    FillChar(DN, SizeOf(DN), 0);
    LastQualTmpl := Nil;
    AllowInitParen := Not DS.IsTypedef;
    T := ParseDeclarator(Base, DN, False);
    AllowInitParen := False;
    If ErrLimitHit Then Exit;
    If DS.IsTypedef Then
    Begin
      DeclareTypedef(CurScope, DN.Name, T);
    End
    Else If (T <> Nil) And (T^.Kind = TY_FUNC) Then
    Begin
      If (DS.Ty = Nil) And Not (DN.IsCtor Or DN.IsDtor Or DN.IsConv) And (PatternMode = 0) Then
        Err('type attendu pour ' + NameOf(DN.Name));
      If (DN.Scope <> Nil) And (DN.Scope^.Kind = SC_CLASS) And Not InstFunc And (DN.Scope^.Cls <> Nil) And
        (DN.Scope^.Cls^.Cls <> Nil) And Not DN.IsCtor And Not DN.IsDtor Then
      Begin
        { X::X sans liste : le nom de la classe }
        If DN.Name = DN.Scope^.Cls^.Cls^.Name Then Begin DN.IsCtor := True; DN.Name := NmCtor; End;
      End;
      If ExplicitSpec Or DN.HasTA Then
      Begin
        S := DeclareFunc(CurScope, DS, DN, T);
        { specialisation explicite d'un template de fonction : instance enregistree en partie 5 }
        If FuncTail(S) Then Exit;
      End
      Else
      Begin
        S := DeclareFunc(CurScope, DS, DN, T);
        If FuncTail(S) Then Exit;
      End;
    End
    Else
    Begin
      If (DS.Ty = Nil) And (PatternMode = 0) Then Err('type attendu');
      If DN.Name = 0 Then Err('nom de variable attendu')
      Else DeclareGlobalVar(CurScope, DS, DN, T);
    End;
  Until Not Accept(T_COMMA);
  Expect(T_SEMI);
End;
{ ---------------- initialiseurs ---------------- }

Const
  IK_NONE = 0; IK_EXPR = 1; IK_PAREN = 2; IK_LIST = 3;

Function ParseBraceList : PNode;
Var L, Item, Last : PNode; Name : LongInt; V : Int64;
Begin
  L := NewNode(N_INITLIST, Nil);
  Expect(T_LBRC);
  Last := Nil;
  While (TK <> T_RBRC) And (TK <> T_EOF) Do
  Begin
    Name := 0; V := -1;
    If (TK = T_DOT) And (TKAt(1) = T_ID) Then
    Begin
      Next;
      Name := TN;
      Next;
      Expect(T_ASSIGN);
    End
    Else If (TK = T_LBRK) And (PatternMode = 0) Then
    Begin
      Next;
      V := ParseConstInt;
      Expect(T_RBRK);
      Expect(T_ASSIGN);
    End;
    If TK = T_LBRC Then Item := ParseBraceList Else Item := ParseAssign;
    If Name > 0 Then Begin Item^.Aux3 := Name; End;
    If V >= 0 Then Begin Item^.Aux3 := -1 - V; End;
    If TK = T_ELLIP Then Next;
    If Last = Nil Then L^.Args := Item Else Last^.Next := Item;
    Last := Item;
    Inc(L^.Aux2);
    If Not Accept(T_COMMA) Then Break;
  End;
  Expect(T_RBRC);
  ParseBraceList := L;
End;

{ liste ( ... ) d'un initialiseur direct }
Function ParseParenList : PNode;
Var L, Item, Last : PNode;
Begin
  L := NewNode(N_INITLIST, Nil);
  L^.Aux := 1;
  Expect(T_LPAR);
  Last := Nil;
  While (TK <> T_RPAR) And (TK <> T_EOF) Do
  Begin
    If TK = T_LBRC Then Item := ParseBraceList Else Item := ParseAssign;
    If Last = Nil Then L^.Args := Item Else Last^.Next := Item;
    Last := Item;
    Inc(L^.Aux2);
    If Not Accept(T_COMMA) Then Break;
  End;
  Expect(T_RPAR);
  ParseParenList := L;
End;

Function ParseInitializer(Var Kind : LongInt) : PNode;
Begin
  ParseInitializer := Nil;
  Kind := IK_NONE;
  If TK = T_ASSIGN Then
  Begin
    Next;
    If TK = T_LBRC Then Begin Kind := IK_LIST; ParseInitializer := ParseBraceList; End
    Else Begin Kind := IK_EXPR; ParseInitializer := ParseAssign; End;
  End
  Else If TK = T_LPAR Then
  Begin
    Kind := IK_PAREN;
    ParseInitializer := ParseParenList;
  End
  Else If TK = T_LBRC Then
  Begin
    Kind := IK_LIST;
    ParseInitializer := ParseBraceList;
  End;
End;

{ type d'un tableau sans taille complete par son initialiseur }
Function CompleteArrayType(T : PType; Init : PNode; Kind : LongInt) : PType;
Var N : LongInt; P : PNode; Mx : LongInt;
Begin
  CompleteArrayType := T;
  If (Unqual(T)^.Kind <> TY_ARRAY) Or (T^.ArrN >= 0) Or (Init = Nil) Then Exit;
  If (Init^.Op = N_INITLIST) Then
  Begin
    { une chaine entre accolades : char s[] = <"abc"> }
    If (Init^.Aux2 = 1) And (Init^.Args^.Op = N_STR) And IsIntegral(T^.Base) Then
    Begin
      Init := Init^.Args;
    End
    Else
    Begin
      N := 0; Mx := 0;
      P := Init^.Args;
      While P <> Nil Do
      Begin
        If P^.Aux3 < 0 Then N := -1 - P^.Aux3;
        Inc(N);
        If N > Mx Then Mx := N;
        P := P^.Next;
      End;
      CompleteArrayType := ArrayOf(T^.Base, Mx);
      Exit;
    End;
  End;
  If Init^.Op = N_STR Then
  Begin
    If Init^.Aux2 <> 0 Then N := SLitLen^[Init^.Aux] Div 2 Else N := SLitLen^[Init^.Aux];
    CompleteArrayType := ArrayOf(T^.Base, N + 1);
  End;
End;

{ type d'une variable auto selon son initialiseur }
Function DeduceAuto(T : PType; Init : PNode; Kind : LongInt) : PType;
Var E : PType; C : Boolean;
Begin
  DeduceAuto := T;
  If Init = Nil Then Begin Err('auto sans initialiseur'); DeduceAuto := TyInt; Exit; End;
  If (Kind = IK_PAREN) Or ((Kind = IK_LIST) And (Init^.Op = N_INITLIST)) Then
  Begin
    If (Init^.Op = N_INITLIST) And (Init^.Args <> Nil) Then Init := Init^.Args;
  End;
  E := ExprTypeOf(Init);
  If T^.Kind = TY_AUTO Then
  Begin
    { auto : type sans reference ni const, tableau -> pointeur }
    E := Unqual(NoRef(E));
    If E^.Kind = TY_ARRAY Then E := PtrTo(E^.Base)
    Else If E^.Kind = TY_FUNC Then E := PtrTo(E);
    DeduceAuto := Qualify(E, T^.Cnst, T^.Vol);
  End
  Else If IsRef(T) And (Unqual(T^.Base)^.Kind = TY_AUTO) Then
  Begin
    C := T^.Base^.Cnst;
    E := NoRef(E);
    If T^.Kind = TY_RREF Then
    Begin
      { auto&& : reference universelle }
      If Init^.Lv Then DeduceAuto := RefTo(E) Else DeduceAuto := RRefTo(Unqual(E));
    End
    Else DeduceAuto := RefTo(Qualify(E, C, False));
  End
  Else If (T^.Kind = TY_PTR) And (Unqual(T^.Base)^.Kind = TY_AUTO) Then
  Begin
    E := Unqual(NoRef(E));
    If E^.Kind = TY_ARRAY Then E := PtrTo(E^.Base);
    DeduceAuto := Qualify(E, T^.Cnst, T^.Vol);
  End;
End;

Function HasAuto(T : PType) : Boolean;
Begin
  HasAuto := False;
  While T <> Nil Do
  Begin
    If T^.Kind = TY_AUTO Then Begin HasAuto := True; Exit; End;
    If T^.Kind In [TY_PTR, TY_REF, TY_RREF] Then T := T^.Base Else Exit;
  End;
End;

{ ---------------- variables globales ---------------- }

Function VarLinkKey(S : PSym) : String;
Var K : TKeyAcc; Internal : Boolean;
Begin
  KInit(K);
  Internal := (S^.Flags And SF_STATIC <> 0) And (S^.Flags And SF_MEMBER = 0);
  { const de portee d'espace de noms sans extern : liaison interne }
  If (S^.Ty <> Nil) And S^.Ty^.Cnst And (S^.Flags And (SF_EXTERN Or SF_MEMBER) = 0) And
    (S^.Flags And SF_INLINE = 0) Then Internal := True;
  If (S^.Flags And SF_LIB <> 0) Then Internal := False;
  If Internal Then KAdd(K, '[' + IStr(S^.TU) + ']');
  If S^.Flags And SF_EXTC <> 0 Then KAdd(K, NameOf(S^.Name))
  Else
  Begin
    ScopeKey(K, S^.Scope);
    KAdd(K, NameOf(S^.Name));
  End;
  VarLinkKey := KStr(K);
End;

{ place de la variable (donnees initialisees si <= 64 Ko, sinon zone a zero) }
Procedure GlobalStorage(S : PSym);
Var L, Sz, Al : LongInt;
Begin
  If S^.Link = 0 Then S^.Link := LinkFind(LK_VAR, VarLinkKey(S));
  L := S^.Link;
  If Links^[L].Ofs >= 0 Then
  Begin
    S^.Stor := Links^[L].Stor;
    S^.Ofs := Links^[L].Ofs;
    If (TypeSize(S^.Ty) > Links^[L].Size) And (Links^[L].Size > 0) Then
      ErrorAt(S^.Ln, S^.Cl, 'taille de ' + NameOf(S^.Name) + ' diff' + #130 + 'rente de sa d' + #130 + 'claration');
    Exit;
  End;
  Sz := TypeSize(S^.Ty);
  If IsRef(S^.Ty) Then Sz := 4;
  If Sz <= 0 Then Exit;
  Al := TypeAlign(S^.Ty);
  If Al < 4 Then Al := 4;
  If Sz <= 65536 Then
  Begin
    Links^[L].Stor := ST_DATA;
    Links^[L].Ofs := DataAlloc(Sz, Al);
  End
  Else
  Begin
    Links^[L].Stor := ST_BSS;
    Links^[L].Ofs := BssAlloc(Sz, Al);
  End;
  Links^[L].Size := Sz;
  Links^[L].Ty := S^.Ty;
  S^.Stor := Links^[L].Stor;
  S^.Ofs := Links^[L].Ofs;
End;

Procedure DeclareGlobalVar(Sc : PScope; Var DS : TDeclSpec; Var DN : TDeclName; T : PType);
Var S, Old : PSym; Init : PNode; Kind : LongInt; Target : PScope; V : Int64; Def : Boolean;
Begin
  Target := Sc;
  While Target^.Kind = SC_TMPL Do Target := Target^.Parent;
  Old := Nil;
  If DN.Scope <> Nil Then
  Begin
    Old := LookupQual(DN.Scope, DN.Name);
    Old := ResolveAlias(Old);
    If (Old = Nil) Or (Old^.Kind <> SK_VAR) Then
    Begin
      Err(NameOf(DN.Name) + ' n''est pas un membre statique de ' + TypeStr(DN.Scope^.Cls));
      Old := Nil;
    End;
  End
  Else
  Begin
    Old := FindLocal(Target, DN.Name);
    While (Old <> Nil) And Not ((Old^.Scope = Target) And (Old^.Name = DN.Name)) Do Old := Old^.HNext;
    If (Old <> Nil) And (Old^.Kind <> SK_VAR) Then
    Begin
      If PatternMode = 0 Then Err('nom d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' : ' + NameOf(DN.Name));
      Old := Nil;
    End;
  End;
  { constexpr : objet constant }
  If (DS.Flags And SF_CONSTEXPR <> 0) And (T <> Nil) And Not T^.Cnst And Not IsRef(T) Then T := ConstOf(T);
  { initialiseur }
  AllowInitParen := False;
  Init := ParseInitializer(Kind);
  If Kind <> IK_NONE Then
  Begin
    T := CompleteArrayType(T, Init, Kind);
    If HasAuto(T) Then T := DeduceAuto(T, Init, Kind);
  End
  Else If HasAuto(T) Then Begin Err('auto sans initialiseur'); T := TyInt; End;
  If Old <> Nil Then
  Begin
    S := Old;
    If (Unqual(S^.Ty)^.Kind = TY_ARRAY) And (S^.Ty^.ArrN < 0) Then S^.Ty := T;
  End
  Else
  Begin
    S := NewSym(SK_VAR, DN.Name);
    S^.Ty := T;
    S^.Flags := DS.Flags And (SF_STATIC Or SF_EXTERN Or SF_CONSTEXPR Or SF_INLINE);
    If LinkageC > 0 Then S^.Flags := S^.Flags Or SF_EXTC;
    If FileIsLib Then S^.Flags := S^.Flags Or SF_LIB;
    S^.Ln := DN.Ln; S^.Cl := DN.Cl;
    AddSym(Target, S);
  End;
  Def := (Kind <> IK_NONE) Or (DS.Flags And SF_EXTERN = 0);
  If (S^.Flags And SF_MEMBER <> 0) Then Def := True;
  If Not Def Then
  Begin
    { simple declaration : la place sera prise a la definition }
    If TypeSize(T) > 0 Then GlobalStorage(S);
    Exit;
  End;
  If (Unqual(T)^.Kind = TY_CLASS) And Not IsComplete(T) Then
  Begin
    Err('variable de type incomplet : ' + TypeStr(T));
    Exit;
  End;
  If (Unqual(T)^.Kind = TY_VOID) Then Begin Err('variable de type void'); Exit; End;
  GlobalStorage(S);
  If S^.Link > 0 Then
  Begin
    If Links^[S^.Link].Defined Then
    Begin
      { definition repetee (en-tete inclus deux fois dans des unites, inline) }
      If (S^.Flags And (SF_LIB Or SF_INLINE) <> 0) Or (InstDepth > 0) Then Exit;
      If S^.TU = Links^[S^.Link].Fn Then
        Err('variable red' + #130 + 'finie : ' + NameOf(DN.Name))
      Else
        Err('variable d' + #130 + 'finie dans deux unit' + #130 + 's : ' + NameOf(DN.Name));
      Exit;
    End;
    Links^[S^.Link].Defined := True;
    Links^[S^.Link].Fn := CurTU;
  End;
  { constante entiere : valeur connue }
  If T^.Cnst And IsScalar(T) And (Kind = IK_EXPR) And ConstEval(Init, V) Then
  Begin
    S^.Flags := S^.Flags Or SF_HASCONST;
    S^.CVal := V;
  End;
  GlobalVarInit(S, Init, Kind);
End;

{ ---------------- membres d'une classe ---------------- }

Procedure ParseAnonMember(Cls : PType; Inner : PType);
Var C, IC : PClassInfo; Holder, F, A : PSym; I : LongInt;
Begin
  C := Cls^.Cls;
  IC := Inner^.Cls;
  Holder := AddField(Cls, 0, Inner, CurLn, CurCl);
  For I := 0 To IC^.NF - 1 Do
  Begin
    F := IC^.FArr[I];
    A := NewSym(SK_FIELD, F^.Name);
    A^.Ty := F^.Ty;
    A^.Stor := ST_NONE;
    A^.Alias := Holder;
    A^.CVal := F^.Ofs;
    If F^.Name > 0 Then AddSym(C^.Scope, A);
  End;
  { membres anonymes imbriques }
  F := IC^.Scope^.First;
  While F <> Nil Do
  Begin
    If (F^.Kind = SK_FIELD) And (F^.Stor = ST_NONE) And (F^.Alias <> Nil) Then
    Begin
      A := NewSym(SK_FIELD, F^.Name);
      A^.Ty := F^.Ty;
      A^.Stor := ST_NONE;
      A^.Alias := Holder;
      A^.CVal := F^.CVal + F^.Alias^.Ofs;
      AddSym(C^.Scope, A);
    End;
    F := F^.SNext;
  End;
End;

Procedure DeclareMember(Cls : PType; Var DS : TDeclSpec; Var DN : TDeclName; T : PType; Var Done : Boolean);
Var S : PSym; Init : PNode; Kind : LongInt; V : Int64; C : PClassInfo;
Begin
  C := Cls^.Cls;
  Done := False;
  If DS.Flags And SF_STATIC <> 0 Then
  Begin
    { membre statique }
    S := NewSym(SK_VAR, DN.Name);
    S^.Ty := T;
    S^.Flags := SF_STATIC Or SF_MEMBER Or (DS.Flags And (SF_INLINE Or SF_CONSTEXPR));
    If FileIsLib Or (InstDepth > 0) Then S^.Flags := S^.Flags Or SF_LIB;
    S^.Access := CurAccess;
    S^.Ln := DN.Ln; S^.Cl := DN.Cl;
    AddSym(C^.Scope, S);
    AddMember(C, S);
    If (TK = T_ASSIGN) Or (TK = T_LBRC) Then
    Begin
      Init := ParseInitializer(Kind);
      If HasAuto(T) Then Begin T := DeduceAuto(T, Init, Kind); S^.Ty := T; End;
      If T^.Cnst And IsScalar(T) And (Kind = IK_EXPR) And ConstEval(Init, V) Then
      Begin
        S^.Flags := S^.Flags Or SF_HASCONST;
        S^.CVal := V;
      End;
      If (S^.Flags And (SF_INLINE Or SF_CONSTEXPR) <> 0) Or (S^.Flags And SF_HASCONST <> 0) Then
      Begin
        { defini dans la classe }
        If IsComplete(T) Then
        Begin
          GlobalStorage(S);
          If (S^.Link > 0) And Not Links^[S^.Link].Defined Then
          Begin
            Links^[S^.Link].Defined := True;
            GlobalVarInit(S, Init, Kind);
          End;
        End;
      End;
    End;
    Exit;
  End;
  { champ }
  If DN.Name = 0 Then Begin Err('nom de membre attendu'); Exit; End;
  If (T^.Kind = TY_CLASS) And Not IsComplete(T) Then
  Begin
    If Unqual(T) = Unqual(Cls) Then Err('une classe ne peut pas se contenir elle-m' + #136 + 'me')
    Else Err('membre de type incomplet : ' + TypeStr(T));
  End;
  S := AddField(Cls, DN.Name, T, DN.Ln, DN.Cl);
  If DS.Flags And SF_MUTABLE <> 0 Then S^.Flags := S^.Flags Or SF_MUTABLE;
  { champ de bits : largeur ignoree }
  If TK = T_COLON Then
  Begin
    Next;
    ParseConstInt;
  End;
  { initialiseur de membre (C++11) }
  If (TK = T_ASSIGN) Or (TK = T_LBRC) Then
  Begin
    { InitS sur le signe egal ou l'accolade : relu par ParseInitializer }
    S^.InitS := TP;
    If TK = T_ASSIGN Then Next;
    If TK = T_LBRC Then SkipBalanced
    Else
      While Not ((TK = T_COMMA) Or (TK = T_SEMI) Or (TK = T_EOF) Or (TK = T_RBRC)) Do
        If (TK = T_LPAR) Or (TK = T_LBRK) Or (TK = T_LBRC) Then SkipBalanced Else Next;
    S^.InitE := TP;
    S^.InitScope := C^.Scope;
  End;
End;

Procedure ParseMemberDecl(T : PType);
Var DS : TDeclSpec; DN : TDeclName; MT, Base : PType; S : PSym; Done : Boolean; C : PClassInfo;
    SaveSc : PScope;
Begin
  C := T^.Cls;
  SkipAttributes;
  FileIsLib := ((TokCl^[TP] Shr 16) And $FF) = 0;
  Case TK Of
    K_PUBLIC, K_PRIVATE, K_PROTECTED :
      Begin
        CurAccess := TK;
        Next;
        Expect(T_COLON);
        Exit;
      End;
    T_SEMI : Begin Next; Exit; End;
    K_USING : Begin ParseUsing(C^.Scope); Exit; End;
    K_TEMPLATE : Begin ParseTemplateDecl(C^.Scope); Exit; End;
    K_STATIC_ASSERT : Begin ParseStaticAssert; Exit; End;
  End;
  If Not ParseDeclSpec(DS, True) Then
  Begin
    If Not ((TK = T_ID) Or (TK = T_TILDE) Or (TK = K_OPERATOR) Or (TK = T_SCOPE)) Then
    Begin
      Err('d' + #130 + 'claration de membre attendue au lieu de ' + TokDesc);
      Next;
      SkipToSemi;
      Exit;
    End;
  End;
  If TK = T_SEMI Then
  Begin
    Next;
    If DS.IsFriend Then Exit;
    { union ou structure anonyme }
    If DS.Defined And (DS.Ty <> Nil) And (DS.Ty^.Kind = TY_CLASS) And (DS.Ty^.Cls^.Name = 0) Then
      ParseAnonMember(T, DS.Ty);
    Exit;
  End;
  Base := DS.Ty;
  If Base = Nil Then Base := TyVoid;
  Repeat
    FillChar(DN, SizeOf(DN), 0);
    MT := ParseDeclarator(Base, DN, False);
    If ErrLimitHit Then Exit;
    If DS.IsTypedef Then
      DeclareTypedef(C^.Scope, DN.Name, MT)
    Else If (MT <> Nil) And (MT^.Kind = TY_FUNC) Then
    Begin
      If DS.IsFriend Then
      Begin
        SaveSc := CurScope;
        S := DeclareFunc(C^.Scope, DS, DN, MT);
        If FuncTail(S) Then Exit;
      End
      Else
      Begin
        If (DS.Ty = Nil) And Not (DN.IsCtor Or DN.IsDtor Or DN.IsConv) Then
          Err('type attendu pour le membre ' + NameOf(DN.Name));
        S := DeclareFunc(C^.Scope, DS, DN, MT);
        If FuncTail(S) Then Exit;
      End;
    End
    Else If DS.IsFriend Then
    Begin
      { friend class X; deja traite }
    End
    Else DeclareMember(T, DS, DN, MT, Done);
  Until Not Accept(T_COMMA);
  Expect(T_SEMI);
End;
{ ==================================================================== }
{ Partie 5 - Semantique des expressions : conversions, surcharge       }
{ ==================================================================== }
{ Rangs des conversions implicites (du meilleur au pire) : identite,   }
{ promotion, conversion standard, conversion definie par l'utilisateur }
{ (constructeur ou operateur de conversion), points de suspension.     }
{ Un candidat l'emporte s'il n'est pire sur aucun argument et meilleur }
{ sur au moins un ; a egalite, une fonction ordinaire passe avant une  }
{ instance de template. Les templates de fonctions sont deduits par    }
{ comparaison structurelle de la signature-motif avec les types des    }
{ arguments, puis instancies.                                          }
{ ==================================================================== }

Const
  RK_EXACT = 0; RK_QUAL = 1; RK_PROMO = 10; RK_CONV = 20; RK_USER = 30; RK_ELLIP = 40; RK_NONE = -1;

Var
  NoUserConv : LongInt;        { > 0 : pas de conversion utilisateur (une seule par sequence) }

Function IsNullConst(N : PNode) : Boolean;
Var V : Int64;
Begin
  IsNullConst := False;
  If N = Nil Then Exit;
  If N^.Ty^.Kind = TY_NULLPTR Then Begin IsNullConst := True; Exit; End;
  If (N^.Op = N_INT) And IsIntegral(N^.Ty) And (N^.IV = 0) And Not N^.Lv Then IsNullConst := True;
  If (N^.Op = N_CAST) And IsIntegral(N^.Ty) And ConstEval(N, V) And (V = 0) Then IsNullConst := True;
End;

{ type apres decrochage tableau -> pointeur, fonction -> pointeur }
Function DecayType(T : PType) : PType;
Begin
  T := NoRef(T);
  If T^.Kind = TY_ARRAY Then DecayType := PtrTo(T^.Base)
  Else If T^.Kind = TY_FUNC Then DecayType := PtrTo(T)
  Else DecayType := T;
End;

Function Decay(N : PNode) : PNode;
Var R : PNode;
Begin
  Decay := N;
  If N = Nil Then Exit;
  If N^.Ty^.Kind = TY_ARRAY Then
  Begin
    R := NewNode(N_DECAY, PtrTo(N^.Ty^.Base));
    R^.L := N;
    R^.Ln := N^.Ln; R^.Cl := N^.Cl;
    Decay := R;
  End
  Else If (N^.Ty^.Kind = TY_FUNC) And (N^.Op = N_VAR) Then
  Begin
    R := NewNode(N_FUNCADDR, PtrTo(N^.Ty));
    R^.Sym := N^.Sym;
    R^.Ln := N^.Ln; R^.Cl := N^.Cl;
    Decay := R;
  End;
End;

Function PromotedType(T : PType) : PType;
Begin
  T := Unqual(T);
  Case T^.Kind Of
    TY_BOOL, TY_CHAR, TY_SCHAR, TY_UCHAR, TY_SHORT, TY_USHORT, TY_WCHAR, TY_CHAR16 : PromotedType := TyInt;
    TY_CHAR32 : PromotedType := TyUInt;
    TY_ENUM : If (T^.Base <> Nil) And (T^.Base^.Size > 4) Then PromotedType := T^.Base Else
      If (T^.Base <> Nil) And IsUnsignedT(T^.Base) And (T^.Base^.Size = 4) Then PromotedType := TyUInt Else PromotedType := TyInt;
  Else PromotedType := T;
  End;
End;

Function RankOfArith(T : PType) : LongInt;
Begin
  Case Unqual(T)^.Kind Of
    TY_INT : RankOfArith := 1;
    TY_UINT : RankOfArith := 2;
    TY_LONG : RankOfArith := 3;
    TY_ULONG : RankOfArith := 4;
    TY_LLONG : RankOfArith := 5;
    TY_ULLONG : RankOfArith := 6;
    TY_FLOAT : RankOfArith := 7;
    TY_DOUBLE : RankOfArith := 8;
    TY_LDOUBLE : RankOfArith := 9;
  Else RankOfArith := 0;
  End;
End;

{ type commun des conversions arithmetiques usuelles }
Function CommonType(A, B : PType) : PType;
Var RA, RB : LongInt;
Begin
  A := PromotedType(A); B := PromotedType(B);
  RA := RankOfArith(A); RB := RankOfArith(B);
  If (RA >= 7) Or (RB >= 7) Then
  Begin
    If RA > RB Then CommonType := A Else CommonType := B;
    Exit;
  End;
  { long et unsigned int ont la meme taille : unsigned long }
  If ((RA = 3) And (RB = 2)) Or ((RA = 2) And (RB = 3)) Then Begin CommonType := TyULong; Exit; End;
  If RA >= RB Then CommonType := A Else CommonType := B;
End;

{ ---------------- evaluation constante ---------------- }

Function ConstEval(N : PNode; Var V : Int64) : Boolean;
Var A, B : Int64; D : Double;
Begin
  ConstEval := False;
  If N = Nil Then Exit;
  If N^.IsConst Then
  Begin
    If N^.Op = N_FLT Then Exit;
    V := N^.IV;
    ConstEval := True;
    Exit;
  End;
  Case N^.Op Of
    N_CAST :
      Begin
        If IsFloat(N^.Ty) Then Exit;
        If N^.L^.Op = N_FLT Then
        Begin
          D := N^.L^.DV;
          If (D > 9.2E18) Or (D < -9.2E18) Then Exit;
          V := Trunc(D);
        End
        Else If Not ConstEval(N^.L, V) Then Exit;
        If Not (IsIntegral(N^.Ty) Or IsEnum(N^.Ty) Or (N^.Ty^.Kind = TY_PTR)) Then Exit;
        Case Unqual(N^.Ty)^.Kind Of
          TY_BOOL : V := Ord(V <> 0);
          TY_CHAR, TY_SCHAR : Begin V := V And 255; If V > 127 Then V := V - 256; End;
          TY_UCHAR : V := V And 255;
          TY_SHORT : Begin V := V And $FFFF; If V > 32767 Then V := V - 65536; End;
          TY_USHORT, TY_WCHAR, TY_CHAR16 : V := V And $FFFF;
          TY_INT, TY_LONG : Begin V := V And $FFFFFFFF; If V > $7FFFFFFF Then V := V - $100000000; End;
          TY_UINT, TY_ULONG, TY_CHAR32, TY_PTR : V := V And $FFFFFFFF;
        End;
        ConstEval := True;
      End;
    N_BIN :
      Begin
        If Not ConstEval(N^.L, A) Then Exit;
        If Not ConstEval(N^.R, B) Then Exit;
        Case N^.Aux Of
          BO_ADD : V := A + B;
          BO_SUB : V := A - B;
          BO_MUL : V := A * B;
          BO_DIV : Begin If B = 0 Then Exit; If N^.Aux2 In [OK_U4, OK_U8] Then V := A Div B Else V := A Div B; End;
          BO_REM : Begin If B = 0 Then Exit; V := A Mod B; End;
          BO_AND : V := A And B;
          BO_OR : V := A Or B;
          BO_XOR : V := A Xor B;
          BO_SHL : V := A Shl (B And 63);
          BO_SHR : If N^.Aux2 In [OK_U4, OK_U8] Then V := A Shr (B And 63)
                   Else If A < 0 Then V := Not ((Not A) Shr (B And 63)) Else V := A Shr (B And 63);
        End;
        If N^.Aux2 = OK_I4 Then Begin V := V And $FFFFFFFF; If V > $7FFFFFFF Then V := V - $100000000; End
        Else If N^.Aux2 = OK_U4 Then V := V And $FFFFFFFF;
        ConstEval := True;
      End;
    N_CMP :
      Begin
        If N^.Aux2 = OK_R8 Then Exit;
        If Not ConstEval(N^.L, A) Then Exit;
        If Not ConstEval(N^.R, B) Then Exit;
        If N^.Aux2 In [OK_U4, OK_U8] Then
        Begin
          { comparaison non signee : decaler dans le signe }
          If N^.Aux2 = OK_U4 Then Begin A := A And $FFFFFFFF; B := B And $FFFFFFFF; End
          Else Begin A := A Xor Int64($8000000000000000); B := B Xor Int64($8000000000000000); End;
        End;
        Case N^.Aux Of
          CC_EQ : V := Ord(A = B);
          CC_NE : V := Ord(A <> B);
          CC_LT : V := Ord(A < B);
          CC_LE : V := Ord(A <= B);
          CC_GT : V := Ord(A > B);
          CC_GE : V := Ord(A >= B);
        End;
        ConstEval := True;
      End;
    N_LAND, N_LOR :
      Begin
        If Not ConstEval(N^.L, A) Then Exit;
        If (N^.Op = N_LAND) And (A = 0) Then Begin V := 0; ConstEval := True; Exit; End;
        If (N^.Op = N_LOR) And (A <> 0) Then Begin V := 1; ConstEval := True; Exit; End;
        If Not ConstEval(N^.R, B) Then Exit;
        V := Ord(B <> 0);
        ConstEval := True;
      End;
    N_NOT : If ConstEval(N^.L, A) Then Begin V := Ord(A = 0); ConstEval := True; End;
    N_NEG :
      If ConstEval(N^.L, A) Then
      Begin
        V := -A;
        If N^.Aux2 = OK_I4 Then Begin V := V And $FFFFFFFF; If V > $7FFFFFFF Then V := V - $100000000; End
        Else If N^.Aux2 = OK_U4 Then V := V And $FFFFFFFF;
        ConstEval := True;
      End;
    N_BITNOT :
      If ConstEval(N^.L, A) Then
      Begin
        V := Not A;
        If N^.Aux2 = OK_U4 Then V := V And $FFFFFFFF;
        ConstEval := True;
      End;
    N_COND :
      If ConstEval(N^.X, A) Then
      Begin
        If A <> 0 Then ConstEval := ConstEval(N^.L, V) Else ConstEval := ConstEval(N^.R, V);
      End;
    N_COMMA : ConstEval := ConstEval(N^.R, V);
  End;
End;

Function ConstEvalF(N : PNode; Var D : Double) : Boolean;
Var V : Int64; A, B : Double;
Begin
  ConstEvalF := False;
  If N = Nil Then Exit;
  If N^.Op = N_FLT Then Begin D := N^.DV; ConstEvalF := True; Exit; End;
  If ConstEval(N, V) Then
  Begin
    If IsUnsignedT(N^.Ty) And (N^.Ty^.Size = 8) And (V < 0) Then D := V + 18446744073709551616.0
    Else D := V;
    ConstEvalF := True;
    Exit;
  End;
  If (N^.Op = N_CAST) And IsFloat(N^.Ty) Then
  Begin
    If ConstEvalF(N^.L, D) Then
    Begin
      If Unqual(N^.Ty)^.Kind = TY_FLOAT Then
        If (D < 3.4E38) And (D > -3.4E38) Then D := Single(D);
      ConstEvalF := True;
    End;
    Exit;
  End;
  If (N^.Op = N_NEG) And (N^.Aux2 = OK_R8) And ConstEvalF(N^.L, A) Then Begin D := -A; ConstEvalF := True; Exit; End;
  If (N^.Op = N_BIN) And (N^.Aux2 = OK_R8) Then
  Begin
    If Not ConstEvalF(N^.L, A) Or Not ConstEvalF(N^.R, B) Then Exit;
    Case N^.Aux Of
      BO_ADD : D := A + B;
      BO_SUB : D := A - B;
      BO_MUL : If (Abs(A) < 1E150) And (Abs(B) < 1E150) Then D := A * B Else Exit;
      BO_DIV : If (B <> 0) And (Abs(B) > 1E-150) And (Abs(A) < 1E150) Then D := A / B Else Exit;
    Else Exit;
    End;
    ConstEvalF := True;
  End;
End;

Function ParseConstInt : Int64;
Var N : PNode; V : Int64;
Begin
  N := ParseCondExpr;
  If Not ConstEval(N, V) Then
  Begin
    If PatternMode = 0 Then ErrN(N, 'expression constante attendue');
    V := 0;
  End;
  ParseConstInt := V;
End;

Function ExprTypeOf(N : PNode) : PType;
Begin
  If N = Nil Then ExprTypeOf := TyErr
  Else If N^.Op = N_INITLIST Then ExprTypeOf := TyErr
  Else ExprTypeOf := N^.Ty;
End;

Function DecltypeOf(N : PNode) : PType;
Begin
  If N = Nil Then Begin DecltypeOf := TyErr; Exit; End;
  If (N^.Op = N_VAR) And (N^.Sym <> Nil) Then Begin DecltypeOf := N^.Sym^.Ty; Exit; End;
  If (N^.Op = N_FIELD) And (N^.Sym <> Nil) Then Begin DecltypeOf := N^.Sym^.Ty; Exit; End;
  If N^.Lv Then DecltypeOf := RefTo(N^.Ty)
  Else If N^.Xv Then DecltypeOf := RRefTo(N^.Ty)
  Else DecltypeOf := N^.Ty;
End;

{ ---------------- utilitaires de classes ---------------- }

{ constructeurs de la classe (tete de liste) }
Function CtorsOf(T : PType) : PSym;
Var C : PClassInfo;
Begin
  CtorsOf := Nil;
  EnsureComplete(T);
  C := ClassOf(T);
  If (C = Nil) Or (C^.Scope = Nil) Then Exit;
  CtorsOf := FindLocal(C^.Scope, NmCtor);
End;

Function DtorOf(T : PType) : PSym;
Var C : PClassInfo; S : PSym;
Begin
  DtorOf := Nil;
  C := ClassOf(T);
  If (C = Nil) Or (C^.Scope = Nil) Then Exit;
  S := FindLocal(C^.Scope, NmDtor);
  DtorOf := S;
End;

Function ConvOpsOf(T : PType) : PSym;
Begin
  EnsureComplete(T);
  ConvOpsOf := LookupInClass(T, NmConv);
End;

Function ImplicitRank(N : PNode; T : PType) : LongInt; Forward;
Function ConvertTo(N : PNode; T : PType; Explicit : Boolean) : PNode; Forward;
Function ResolveOverload(Cands : PSym; Obj : PNode; Args : PNode; TA : PInst; Var Best : PSym; Quiet : Boolean) : Boolean; Forward;
Function MakeCallTo(F : PSym; Obj : PNode; Args : PNode; Qual : Boolean; Ref : PNode) : PNode; Forward;
Function MakeDeref(N : PNode) : PNode; Forward;

{ le nombre d'elements d'une liste }
Function ListLen(N : PNode) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While N <> Nil Do Begin Inc(K); N := N^.Next; End;
  ListLen := K;
End;

{ un agregat : pas de constructeur declare, pas de virtuelles }
Function IsAggregate(T : PType) : Boolean;
Var C : PClassInfo;
Begin
  T := Unqual(T);
  If T^.Kind = TY_ARRAY Then Begin IsAggregate := True; Exit; End;
  C := ClassOf(T);
  IsAggregate := (C <> Nil) And Not C^.UserCtor And Not C^.Poly And (C^.NB = 0);
End;

{ classe avec constructeur prenant std::initializer_list<E> }
Function InitListCtor(T : PType; Var E : PType) : PSym;
Var S : PSym; P : PType;
Begin
  InitListCtor := Nil;
  If (Unqual(T)^.Kind = TY_CLASS) And (Unqual(T)^.Cls^.Name = NmInitList) And (Unqual(T)^.Cls^.TmplOf <> Nil) Then Exit;
  S := CtorsOf(T);
  While S <> Nil Do
  Begin
    S := ResolveAlias(S);
    If (S^.Kind = SK_FUNC) And (S^.Ty^.NP >= 1) Then
    Begin
      P := Unqual(NoRef(S^.Ty^.PT^[0]));
      If (P^.Kind = TY_CLASS) And (P^.Cls^.Name = NmInitList) And (P^.Cls^.TmplOf <> Nil) And
        ((S^.Ty^.NP = 1) Or (S^.FI^.DefS[1] > 0)) Then
      Begin
        E := P^.Cls^.TA[0];
        InitListCtor := S;
        Exit;
      End;
    End;
    S := S^.Over;
  End;
End;

{ ---------------- rangs des conversions ---------------- }

{ conversion standard d'un type A (valeur) vers T ; N pour la constante nulle }
Function StdRank(N : PNode; A, T : PType) : LongInt;
Var UA, UT : PType; O : LongInt;
Begin
  StdRank := RK_NONE;
  UA := Unqual(DecayType(A)); UT := Unqual(T);
  If (UA^.Kind = TY_ERR) Or (UT^.Kind = TY_ERR) Or (UA^.Kind = TY_DEP) Or (UT^.Kind = TY_DEP) Then
  Begin
    StdRank := RK_EXACT;
    Exit;
  End;
  If SameType(UA, UT) Then
  Begin
    StdRank := RK_EXACT;
    Exit;
  End;
  If IsArith(UT) And (IsArith(UA) Or ((UA^.Kind = TY_ENUM) And Not UA^.Cls^.EnumScoped)) Then
  Begin
    If SameType(PromotedType(UA), UT) And Not SameType(UA, UT) Then StdRank := RK_PROMO
    Else If (UA^.Kind = TY_FLOAT) And (UT^.Kind = TY_DOUBLE) Then StdRank := RK_PROMO
    Else StdRank := RK_CONV;
    Exit;
  End;
  If (UT^.Kind = TY_BOOL) And ((UA^.Kind In [TY_PTR, TY_MEMPTR]) Or IsArith(UA) Or (UA^.Kind = TY_ENUM)) Then
  Begin
    If UA^.Kind = TY_ENUM Then If UA^.Cls^.EnumScoped Then Exit;
    StdRank := RK_CONV;
    Exit;
  End;
  If UT^.Kind = TY_PTR Then
  Begin
    If (N <> Nil) And IsNullConst(N) Then Begin StdRank := RK_CONV; Exit; End;
    If UA^.Kind = TY_NULLPTR Then Begin StdRank := RK_CONV; Exit; End;
    If UA^.Kind = TY_PTR Then
    Begin
      { qualification }
      If SameUnq(UA^.Base, UT^.Base) Then
      Begin
        If (UA^.Base^.Cnst And Not UT^.Base^.Cnst) Or (UA^.Base^.Vol And Not UT^.Base^.Vol) Then Exit;
        StdRank := RK_QUAL;
        Exit;
      End;
      If (Unqual(UT^.Base)^.Kind = TY_VOID) And (Unqual(UA^.Base)^.Kind <> TY_FUNC) Then
      Begin
        If UA^.Base^.Cnst And Not UT^.Base^.Cnst Then Exit;
        StdRank := RK_CONV;
        Exit;
      End;
      If IsBaseOf(UT^.Base, UA^.Base) Then
      Begin
        If UA^.Base^.Cnst And Not UT^.Base^.Cnst Then Exit;
        StdRank := RK_CONV + 1;
        Exit;
      End;
      { types de fonctions identiques (pointeurs) }
      If (Unqual(UA^.Base)^.Kind = TY_FUNC) And SameType(UA^.Base, UT^.Base) Then Begin StdRank := RK_EXACT; Exit; End;
      If (UA^.Base^.Kind = TY_DEP) Or (UT^.Base^.Kind = TY_DEP) Then Begin StdRank := RK_CONV; Exit; End;
    End;
    Exit;
  End;
  If (UT^.Kind = TY_MEMPTR) And (N <> Nil) And IsNullConst(N) Then Begin StdRank := RK_CONV; Exit; End;
  If (UT^.Kind = TY_NULLPTR) And (N <> Nil) And IsNullConst(N) Then Begin StdRank := RK_CONV; Exit; End;
  If (UT^.Kind = TY_MEMPTR) And (UA^.Kind = TY_MEMPTR) Then Begin StdRank := RK_EXACT; Exit; End;
End;

{ conversion definie par l'utilisateur de N vers la classe T }
Function UserToClassRank(N : PNode; T : PType) : LongInt;
Var C : PSym; Best : PSym; One : PNode; Save : PNode; E : PType;
Begin
  UserToClassRank := RK_NONE;
  If NoUserConv > 0 Then Exit;
  EnsureComplete(T);
  If N^.Op = N_INITLIST Then
  Begin
    { liste entre accolades }
    If (N^.Aux2 = 0) Then Begin UserToClassRank := RK_USER; Exit; End;
    If InitListCtor(T, E) <> Nil Then Begin UserToClassRank := RK_USER; Exit; End;
    If IsAggregate(T) Then Begin UserToClassRank := RK_USER; Exit; End;
    Inc(NoUserConv);
    Save := N^.Next;
    If ResolveOverload(CtorsOf(T), Nil, N^.Args, Nil, Best, True) Then UserToClassRank := RK_USER;
    Dec(NoUserConv);
    Exit;
  End;
  { constructeur de conversion }
  Inc(NoUserConv);
  Save := N^.Next;
  N^.Next := Nil;
  If ResolveOverload(CtorsOf(T), Nil, N, Nil, Best, True) Then
    If (Best^.Flags And SF_EXPLICIT = 0) And (Best^.Ty^.NP >= 1) Then
    Begin
      N^.Next := Save;
      Dec(NoUserConv);
      UserToClassRank := RK_USER;
      Exit;
    End;
  N^.Next := Save;
  Dec(NoUserConv);
  { operateur de conversion de la classe source }
  If ClassOf(N^.Ty) <> Nil Then
  Begin
    C := ResolveAlias(ConvOpsOf(N^.Ty));
    While C <> Nil Do
    Begin
      If (C^.Kind = SK_FUNC) And (SameUnq(NoRef(C^.Ty^.Base), T) Or IsBaseOf(T, NoRef(C^.Ty^.Base))) Then
      Begin
        UserToClassRank := RK_USER;
        Exit;
      End;
      C := ResolveAlias(C^.Over);
    End;
  End;
End;

{ operateur de conversion de la classe de N vers le scalaire T }
Function FindConvOp(N : PNode; T : PType; Var Rank : LongInt) : PSym;
Var C, Best : PSym; R, BR : LongInt; RT : PType;
Begin
  FindConvOp := Nil;
  Rank := RK_NONE;
  If ClassOf(N^.Ty) = Nil Then Exit;
  C := ResolveAlias(ConvOpsOf(N^.Ty));
  Best := Nil; BR := 1000;
  While C <> Nil Do
  Begin
    If C^.Kind = SK_FUNC Then
    Begin
      If (C^.Flags And SF_EXPLICIT <> 0) And (Unqual(T)^.Kind <> TY_BOOL) Then
      Begin
        C := ResolveAlias(C^.Over);
        Continue;
      End;
      RT := NoRef(C^.Ty^.Base);
      If SameUnq(RT, T) Then R := 0
      Else If IsRef(T) And SameUnq(RT, NoRef(T)) Then R := 0
      Else R := StdRank(Nil, RT, NoRef(T));
      { const prefere pour un objet const }
      If (R >= 0) And N^.Ty^.Cnst And Not C^.Ty^.FCnst Then R := R + 5;
      If (R >= 0) And (R < BR) Then Begin BR := R; Best := C; End;
    End;
    C := ResolveAlias(C^.Over);
  End;
  If Best <> Nil Then Begin FindConvOp := Best; Rank := RK_USER + BR Div 10; End;
End;

Function ImplicitRank(N : PNode; T : PType) : LongInt;
Var B, A : PType; R : LongInt; Ok : Boolean; Cv : PSym; P : PNode; E : PType;
Begin
  ImplicitRank := RK_NONE;
  If (N = Nil) Or (T = Nil) Then Exit;
  If (N^.Ty <> Nil) And (N^.Ty^.Kind = TY_ERR) Then Begin ImplicitRank := RK_EXACT; Exit; End;
  If T^.Kind = TY_DEP Then Begin ImplicitRank := RK_EXACT; Exit; End;
  { liste entre accolades }
  If N^.Op = N_INITLIST Then
  Begin
    B := Unqual(NoRef(T));
    If (B^.Kind = TY_CLASS) And (B^.Cls^.Name = NmInitList) And (B^.Cls^.TmplOf <> Nil) Then ImplicitRank := RK_EXACT
    Else If B^.Kind = TY_CLASS Then ImplicitRank := UserToClassRank(N, B)
    Else If B^.Kind = TY_ARRAY Then ImplicitRank := RK_USER
    Else If N^.Aux2 = 0 Then ImplicitRank := RK_EXACT
    Else If N^.Aux2 = 1 Then ImplicitRank := ImplicitRank(N^.Args, B);
    Exit;
  End;
  If N^.Op = N_OVL Then
  Begin
    { adresse de fonction surchargee : vers un pointeur de fonction }
    B := Unqual(NoRef(T));
    If (B^.Kind = TY_PTR) And (Unqual(B^.Base)^.Kind = TY_FUNC) Then ImplicitRank := RK_EXACT;
    Exit;
  End;
  A := N^.Ty;
  If IsRef(T) Then
  Begin
    B := T^.Base;
    If (B^.Kind = TY_DEP) Or (B^.Kind = TY_TPARAM) Then Begin ImplicitRank := RK_EXACT; Exit; End;
    { T (&)[n] -> const T (&)[n] }
    If (Unqual(A)^.Kind = TY_ARRAY) And (Unqual(B)^.Kind = TY_ARRAY) And (Unqual(A)^.ArrN = Unqual(B)^.ArrN) And
      SameUnq(Unqual(A)^.Base, Unqual(B)^.Base) And N^.Lv And (T^.Kind = TY_REF) Then
    Begin
      If Unqual(A)^.Base^.Cnst And Not Unqual(B)^.Base^.Cnst Then Exit;
      If Unqual(A)^.Base^.Cnst = Unqual(B)^.Base^.Cnst Then ImplicitRank := RK_EXACT Else ImplicitRank := RK_EXACT + 1;
      Exit;
    End;
    If SameUnq(A, B) Or ((ClassOf(A) <> Nil) And IsBaseOf(B, A)) Then
    Begin
      If SameUnq(A, B) Then R := RK_EXACT Else R := RK_CONV;
      If T^.Kind = TY_REF Then
      Begin
        If Not B^.Cnst Then
        Begin
          If Not N^.Lv Then Exit;
          If A^.Cnst Then Exit;
          ImplicitRank := R;
          Exit;
        End;
        { const T& }
        If N^.Lv Then
        Begin
          If A^.Cnst Then ImplicitRank := R Else ImplicitRank := R + 1;
        End
        Else ImplicitRank := R + 2;
        Exit;
      End;
      { T&& : seulement une valeur temporaire ou std::move }
      If N^.Lv And Not N^.Xv Then Exit;
      If A^.Cnst And Not B^.Cnst Then Exit;
      ImplicitRank := R;
      Exit;
    End;
    { reference non const vers un autre type : impossible }
    If (T^.Kind = TY_REF) And Not B^.Cnst Then
    Begin
      { tableau vers reference de tableau de taille inconnue }
      If (Unqual(A)^.Kind = TY_ARRAY) And (Unqual(B)^.Kind = TY_ARRAY) And SameType(A^.Base, B^.Base) Then ImplicitRank := RK_EXACT;
      { operateur de conversion vers T& }
      If ClassOf(A) <> Nil Then
      Begin
        Cv := FindConvOp(N, T, R);
        If (Cv <> Nil) And (Cv^.Ty^.Base^.Kind = TY_REF) Then ImplicitRank := R;
      End;
      Exit;
    End;
    { const T& ou T&& vers une valeur convertie (temporaire) : la liaison
      d'un temporaire a T&& est preferee a const T& }
    R := ImplicitRank(N, Unqual(B));
    If (R >= 0) And (T^.Kind = TY_REF) Then Inc(R);
    ImplicitRank := R;
    Exit;
  End;
  { par valeur }
  B := Unqual(T);
  If (B^.Kind = TY_TPARAM) Then Begin ImplicitRank := RK_EXACT; Exit; End;
  If B^.Kind = TY_CLASS Then
  Begin
    If SameUnq(A, B) Then Begin ImplicitRank := RK_EXACT; Exit; End;
    If (ClassOf(A) <> Nil) And IsBaseOf(B, A) Then Begin ImplicitRank := RK_CONV; Exit; End;
    If B^.Cls^.IsPattern Or (ClassOf(A) <> Nil) And ClassOf(A)^.IsPattern Then
    Begin
      If (B^.Cls^.TmplOf <> Nil) And (ClassOf(A) <> Nil) And (ClassOf(A)^.TmplOf = B^.Cls^.TmplOf) Then
        ImplicitRank := RK_EXACT;
      Exit;
    End;
    ImplicitRank := UserToClassRank(N, B);
    Exit;
  End;
  If ClassOf(A) <> Nil Then
  Begin
    If NoUserConv > 0 Then Exit;
    Cv := FindConvOp(N, B, R);
    If Cv <> Nil Then ImplicitRank := R;
    Exit;
  End;
  ImplicitRank := StdRank(N, A, B);
End;

{ ---------------- conversions (construction des noeuds) ---------------- }

Function CastNode(N : PNode; T : PType) : PNode;
Var R : PNode; D : Double; V : Int64;
Begin
  If SameUnq(N^.Ty, T) And Not N^.Lv Then
  Begin
    N^.Ty := T;
    CastNode := N;
    Exit;
  End;
  { repli des constantes }
  If (IsIntegral(T) Or IsEnum(T)) And (N^.Op = N_INT) And Not N^.Lv Then
  Begin
    R := NewNode(N_CAST, T);
    R^.L := N;
    R^.Ln := N^.Ln; R^.Cl := N^.Cl;
    If ConstEval(R, V) Then
    Begin
      R := IntNode(V, T);
      R^.Ln := N^.Ln; R^.Cl := N^.Cl;
      CastNode := R;
      Exit;
    End;
  End;
  If IsFloat(T) And Not N^.Lv And ((N^.Op = N_INT) Or (N^.Op = N_FLT)) And ConstEvalF(N, D) Then
  Begin
    R := NewNode(N_FLT, T);
    If (Unqual(T)^.Kind = TY_FLOAT) And (D < 3.4E38) And (D > -3.4E38) Then D := Single(D);
    R^.DV := D;
    R^.Ln := N^.Ln; R^.Cl := N^.Cl;
    CastNode := R;
    Exit;
  End;
  R := NewNode(N_CAST, T);
  R^.L := N;
  R^.Ln := N^.Ln; R^.Cl := N^.Cl;
  CastNode := R;
End;

{ objet derive -> sous-objet de base (lvalue) }
Function BaseAdjust(N : PNode; B : PType) : PNode;
Var O : LongInt; R : PNode;
Begin
  BaseAdjust := N;
  If Not BaseOffset(N^.Ty, B, O) Then Exit;
  If SameUnq(N^.Ty, B) Then Exit;
  R := NewNode(N_BASEADJ, Qualify(Unqual(B), N^.Ty^.Cnst, N^.Ty^.Vol));
  R^.L := N;
  R^.Aux := O;
  R^.Lv := N^.Lv;
  R^.Xv := N^.Xv;
  R^.Ln := N^.Ln; R^.Cl := N^.Cl;
  BaseAdjust := R;
End;

{ pointeur derive -> pointeur de base (nul conserve) }
Function PtrBaseAdjust(N : PNode; T : PType) : PNode;
Var O : LongInt; R : PNode;
Begin
  PtrBaseAdjust := N;
  If Not BaseOffset(N^.Ty^.Base, T^.Base, O) Then Exit;
  R := NewNode(N_BASEADJ, T);
  R^.L := N;
  R^.Aux := O;
  R^.Aux2 := 1;
  R^.Ln := N^.Ln; R^.Cl := N^.Cl;
  PtrBaseAdjust := R;
End;

Function ConstructNode(T : PType; Ctor : PSym; Args : PNode; Ref : PNode) : PNode; Forward;
Function ListToClass(N : PNode; T : PType) : PNode; Forward;
Function ResolveFuncAddr(N : PNode; T : PType) : PNode; Forward;

Function ConvertTo(N : PNode; T : PType; Explicit : Boolean) : PNode;
Var A, B, UT : PType; Best, Cv : PSym; R : LongInt; Save, P : PNode; E : PType;
Begin
  ConvertTo := N;
  If (N = Nil) Or (T = Nil) Then Exit;
  If (N^.Ty <> Nil) And (N^.Ty^.Kind = TY_ERR) Then Exit;
  If (T^.Kind = TY_ERR) Or (T^.Kind = TY_DEP) Then Exit;
  If N^.Op = N_OVL Then
  Begin
    ConvertTo := ResolveFuncAddr(N, NoRef(T));
    Exit;
  End;
  { references }
  If IsRef(T) Then
  Begin
    B := T^.Base;
    If N^.Op = N_INITLIST Then
    Begin
      ConvertTo := ConvertTo(N, Unqual(B), Explicit);
      Exit;
    End;
    A := N^.Ty;
    If SameUnq(A, B) Then
    Begin
      If (T^.Kind = TY_REF) And Not B^.Cnst And Not N^.Lv And Not Explicit Then
        ErrN(N, 'une r' + #130 + 'f' + #130 + 'rence non const demande une variable (lvalue)');
      Exit;
    End;
    If (ClassOf(A) <> Nil) And IsBaseOf(B, A) Then
    Begin
      ConvertTo := BaseAdjust(N, B);
      Exit;
    End;
    If (Unqual(A)^.Kind = TY_ARRAY) And (Unqual(B)^.Kind = TY_ARRAY) Then Exit;
    If ClassOf(A) <> Nil Then
    Begin
      Cv := FindConvOp(N, T, R);
      If (Cv <> Nil) And IsRef(Cv^.Ty^.Base) Then
      Begin
        ConvertTo := ConvertTo(MakeCallTo(Cv, N, Nil, False, N), T, Explicit);
        Exit;
      End;
    End;
    If (T^.Kind = TY_REF) And Not B^.Cnst And Not Explicit Then
    Begin
      ErrN(N, 'r' + #130 + 'f' + #130 + 'rence ' + TypeStr(T) + ' impossible vers une expression de type ' + TypeStr(A));
      Exit;
    End;
    { temporaire }
    ConvertTo := ConvertTo(N, Unqual(B), Explicit);
    Exit;
  End;
  UT := Unqual(T);
  If UT^.Kind = TY_VOID Then
  Begin
    ConvertTo := CastNode(N, TyVoid);
    Exit;
  End;
  If N^.Op = N_INITLIST Then
  Begin
    If UT^.Kind = TY_CLASS Then ConvertTo := ListToClass(N, UT)
    Else If N^.Aux2 = 0 Then ConvertTo := IntNode(0, UT)
    Else If UT^.Kind = TY_ARRAY Then
    Begin
      { reste une liste (initialisation d'agregat) }
      N^.Ty := UT;
    End
    Else
    Begin
      If N^.Aux2 > 1 Then ErrN(N, 'trop de valeurs dans l''initialiseur');
      ConvertTo := ConvertTo(N^.Args, T, Explicit);
    End;
    Exit;
  End;
  A := N^.Ty;
  { classes }
  If UT^.Kind = TY_CLASS Then
  Begin
    If SameUnq(A, UT) Then Exit;
    If (ClassOf(A) <> Nil) And IsBaseOf(UT, A) Then
    Begin
      ConvertTo := BaseAdjust(N, UT);
      Exit;
    End;
    If UT^.Cls^.IsPattern Then Exit;
    { constructeur de conversion }
    Save := N^.Next;
    N^.Next := Nil;
    Inc(NoUserConv);
    If ResolveOverload(CtorsOf(UT), Nil, N, Nil, Best, True) And (Explicit Or (Best^.Flags And SF_EXPLICIT = 0)) Then
    Begin
      Dec(NoUserConv);
      ConvertTo := ConstructNode(UT, Best, N, N);
      N^.Next := Save;
      Exit;
    End;
    Dec(NoUserConv);
    N^.Next := Save;
    If ClassOf(A) <> Nil Then
    Begin
      Cv := ResolveAlias(ConvOpsOf(A));
      While Cv <> Nil Do
      Begin
        If (Cv^.Kind = SK_FUNC) And (SameUnq(NoRef(Cv^.Ty^.Base), UT) Or IsBaseOf(UT, NoRef(Cv^.Ty^.Base))) Then
        Begin
          ConvertTo := ConvertTo(MakeCallTo(Cv, N, Nil, False, N), UT, Explicit);
          Exit;
        End;
        Cv := ResolveAlias(Cv^.Over);
      End;
    End;
    ErrN(N, 'conversion impossible de ' + TypeStr(A) + ' vers ' + TypeStr(UT));
    ConvertTo := ErrNode;
    Exit;
  End;
  If ClassOf(A) <> Nil Then
  Begin
    Cv := FindConvOp(N, UT, R);
    If (Cv = Nil) And Explicit Then
    Begin
      { explicite : operateurs explicit aussi }
      Cv := ResolveAlias(ConvOpsOf(A));
      While (Cv <> Nil) And Not ((Cv^.Kind = SK_FUNC) And (StdRank(Nil, NoRef(Cv^.Ty^.Base), UT) >= 0)) Do Cv := ResolveAlias(Cv^.Over);
    End;
    If Cv = Nil Then
    Begin
      ErrN(N, 'conversion impossible de ' + TypeStr(A) + ' vers ' + TypeStr(UT));
      ConvertTo := ErrNode;
      Exit;
    End;
    N := MakeCallTo(Cv, N, Nil, False, N);
    ConvertTo := ConvertTo(N, UT, Explicit);
    Exit;
  End;
  { scalaires }
  N := Decay(N);
  A := N^.Ty;
  If SameUnq(A, UT) Then Begin ConvertTo := N; Exit; End;
  If (UT^.Kind = TY_PTR) And (A^.Kind = TY_PTR) Then
  Begin
    If (ClassOf(A^.Base) <> Nil) And (ClassOf(UT^.Base) <> Nil) And IsBaseOf(UT^.Base, A^.Base) Then
    Begin
      ConvertTo := PtrBaseAdjust(N, UT);
      Exit;
    End;
    If Explicit And (ClassOf(A^.Base) <> Nil) And (ClassOf(UT^.Base) <> Nil) And IsBaseOf(A^.Base, UT^.Base) Then
    Begin
      { base -> derive (static_cast) }
      Save := PtrBaseAdjust(N, UT);
      ConvertTo := Save;
      If Save^.Op = N_BASEADJ Then Save^.Aux := -Save^.Aux
      Else
      Begin
        If BaseOffset(UT^.Base, A^.Base, R) And (R <> 0) Then
        Begin
          Save := NewNode(N_BASEADJ, UT);
          Save^.L := N; Save^.Aux := -R; Save^.Aux2 := 1;
          ConvertTo := Save;
        End
        Else ConvertTo := CastNode(N, UT);
      End;
      Exit;
    End;
  End;
  If Not Explicit Then
  Begin
    R := StdRank(N, A, UT);
    If R < 0 Then
    Begin
      If (UT^.Kind = TY_ENUM) And IsIntegral(A) Then
        ErrN(N, 'conversion implicite de ' + TypeStr(A) + ' vers l''' + #130 + 'num' + #130 + 'ration ' + TypeStr(UT) + ' (utiliser static_cast)')
      Else
        ErrN(N, 'conversion impossible de ' + TypeStr(A) + ' vers ' + TypeStr(UT));
      ConvertTo := ErrNode;
      Exit;
    End;
  End;
  ConvertTo := CastNode(N, UT);
End;

{ valeur (rvalue) de N : decrochage et suppression du qualificatif }
Function RVal(N : PNode) : PNode;
Begin
  RVal := Decay(N);
End;

{ ---------------- deduction des arguments de template ---------------- }

Function DeduceType(P, A : PType; Var Res : Array Of PType; Var ResV : Array Of Int64; Var Bound : Array Of Boolean) : Boolean;
Var I : LongInt; PC, AC : PClassInfo; D : PType; Ok : Boolean;
Begin
  DeduceType := True;
  If (P = Nil) Or (A = Nil) Then Exit;
  If Not IsDependent(P) Then Exit;
  If P^.Kind = TY_DEP Then Exit;
  If P^.Kind = TY_TPARAM Then
  Begin
    I := P^.TPIdx;
    { const T contre const X : T = X }
    D := A;
    If P^.Cnst Then D := Qualify(Unqual(A), False, A^.Vol And Not P^.Vol);
    If P^.Cnst And Not A^.Cnst Then D := A;
    If Bound[I] Then
    Begin
      If Res[I] = Nil Then Begin DeduceType := False; Exit; End;
      { T&& deja lie a X& (reference universelle) }
      If IsRef(Res[I]) And SameUnq(NoRef(Res[I]), D) Then Exit;
      If Not SameType(Res[I], D) Then
      Begin
        { tolerance : les qualificatifs }
        If Not SameUnq(Res[I], D) Then DeduceType := False;
      End;
      Exit;
    End;
    Res[I] := D;
    Bound[I] := True;
    Exit;
  End;
  Case P^.Kind Of
    TY_PTR :
      Begin
        A := Unqual(A);
        If A^.Kind = TY_ARRAY Then A := PtrTo(A^.Base);
        If A^.Kind = TY_FUNC Then A := PtrTo(A);
        If A^.Kind <> TY_PTR Then Begin DeduceType := A^.Kind = TY_ERR; Exit; End;
        DeduceType := DeduceType(P^.Base, A^.Base, Res, ResV, Bound);
      End;
    TY_REF, TY_RREF :
      Begin
        If IsRef(A) Then A := A^.Base;
        DeduceType := DeduceType(P^.Base, A, Res, ResV, Bound);
      End;
    TY_ARRAY :
      Begin
        A := Unqual(A);
        If A^.Kind <> TY_ARRAY Then Begin DeduceType := False; Exit; End;
        If (P^.ArrN <= -2) And (A^.ArrN >= 0) Then
        Begin
          { T (&a)[N] : N deduit de la taille }
          I := -2 - P^.ArrN;
          If Bound[I] Then
          Begin
            If ResV[I] <> A^.ArrN Then Begin DeduceType := False; Exit; End;
          End
          Else Begin ResV[I] := A^.ArrN; Res[I] := Nil; Bound[I] := True; End;
        End;
        DeduceType := DeduceType(P^.Base, A^.Base, Res, ResV, Bound);
      End;
    TY_FUNC :
      Begin
        A := Unqual(A);
        If (A^.Kind = TY_PTR) Then A := A^.Base;
        If (A^.Kind <> TY_FUNC) Or (A^.NP <> P^.NP) Then Begin DeduceType := False; Exit; End;
        If Not DeduceType(P^.Base, A^.Base, Res, ResV, Bound) Then Begin DeduceType := False; Exit; End;
        For I := 0 To P^.NP - 1 Do
          If Not DeduceType(P^.PT^[I], A^.PT^[I], Res, ResV, Bound) Then Begin DeduceType := False; Exit; End;
      End;
    TY_CLASS :
      Begin
        PC := P^.Cls;
        AC := ClassOf(A);
        If (AC = Nil) Or (PC^.TmplOf = Nil) Then Begin DeduceType := False; Exit; End;
        { A ou une de ses bases est une instance du meme template }
        If (AC^.TmplOf <> Nil) And (ResolveAlias(AC^.TmplOf) = ResolveAlias(PC^.TmplOf)) Then
        Begin
          For I := 0 To PC^.NTA - 1 Do
          Begin
            If I >= AC^.NTA Then Break;
            If PC^.TA[I] = Nil Then Continue;
            If PC^.TA[I] = TyDep Then Continue;
            If (PC^.TA[I]^.Kind = TY_DEP) Then Continue;
            If AC^.TA[I] = Nil Then
            Begin
              { parametre non-type : TA = TY_TPARAM ? }
              Continue;
            End;
            If Not DeduceType(PC^.TA[I], AC^.TA[I], Res, ResV, Bound) Then Begin DeduceType := False; Exit; End;
          End;
          Exit;
        End;
        { template de template : P = TT<...> avec TT parametre }
        For I := 0 To AC^.NB - 1 Do
          If DeduceType(P, AC^.B[I].Ty, Res, ResV, Bound) Then Exit;
        DeduceType := False;
      End;
  End;
End;

Function DeduceArgs(Tm : PTmpl; NP : LongInt; Var PT : Array Of PType; NAct : LongInt; Var AT : Array Of PType;
  Var A : Array Of PType; Var AV : Array Of Int64; Var Bound : Array Of Boolean) : Boolean;
Var I : LongInt; P, X : PType;
Begin
  DeduceArgs := False;
  For I := 0 To NAct - 1 Do
  Begin
    If I >= NP Then Break;
    P := PT[I];
    X := AT[I];
    If X = Nil Then Continue;
    { parametre par valeur : decrochage et sans qualificatif }
    If Not IsRef(P) Then
    Begin
      X := DecayType(X);
      X := Unqual(X);
    End
    Else If (P^.Kind = TY_RREF) And (Unqual(P^.Base)^.Kind = TY_TPARAM) And Not P^.Base^.Cnst Then
    Begin
      { reference universelle : T&& avec une lvalue -> T = X& }
    End;
    If Not DeduceType(P, X, A, AV, Bound) Then Exit;
  End;
  DeduceArgs := True;
End;

{ ---------------- resolution de la surcharge ---------------- }

Const
  MAX_CANDS = 64;

Type
  TCand = Record
    F : PSym;
    R : Array[0..MAX_PARAMS] Of LongInt;   { 0 : objet }
    Viable : Boolean;
    Tmpl : Boolean;
  End;

Var
  CandBuf : Array[0..MAX_CANDS * 16 - 1] Of TCand;
  CandTop : LongInt;

{ type d'argument (pour la deduction) }
Function ArgTypeForDeduce(N : PNode) : PType;
Var S : PSym;
Begin
  If N^.Op = N_INITLIST Then ArgTypeForDeduce := Nil
  Else If N^.Op = N_OVL Then
  Begin
    { nom d'une fonction non surchargee : pointeur de fonction }
    ArgTypeForDeduce := Nil;
    S := ResolveAlias(N^.Sym);
    If (S <> Nil) And (S^.Kind = SK_FUNC) And (S^.Over = Nil) And (S^.Ty <> Nil) Then ArgTypeForDeduce := PtrTo(S^.Ty);
  End
  Else ArgTypeForDeduce := N^.Ty;
End;

{ instance d'un template de fonction pour ces arguments (ou Nil) }
Function DeduceAndInstantiate(T : PSym; Args : PNode; TA : PInst) : PSym;
Var Tm : PTmpl; NA, I, NAct : LongInt; A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64;
    Bound : Array[0..MAX_TARGS - 1] Of Boolean; AT : Array[0..MAX_PARAMS] Of PType; P : PNode; FT, PT0 : PType;
    Ok : Boolean;
Begin
  DeduceAndInstantiate := Nil;
  Tm := T^.Tmpl;
  If (Tm = Nil) Or (Tm^.Pattern = Nil) Then Exit;
  For I := 0 To MAX_TARGS - 1 Do Begin A[I] := Nil; AV[I] := 0; Bound[I] := False; End;
  If TA <> Nil Then
    For I := 0 To TA^.NA - 1 Do
    Begin
      If I >= MAX_TARGS Then Break;
      A[I] := TA^.A[I]; AV[I] := TA^.AV[I]; Bound[I] := True;
    End;
  FT := Tm^.Pattern^.Ty;
  NAct := 0;
  P := Args;
  While (P <> Nil) And (NAct < MAX_PARAMS) Do
  Begin
    AT[NAct] := ArgTypeForDeduce(P);
    { liste entre accolades vers std::initializer_list<T> : T = type du premier element }
    If (P^.Op = N_INITLIST) And (P^.Args <> Nil) And (NAct < FT^.NP) Then
    Begin
      PT0 := Unqual(NoRef(FT^.PT^[NAct]));
      If (PT0^.Kind = TY_CLASS) And (PT0^.Cls^.TmplOf <> Nil) And (PT0^.Cls^.Name = NmInitList) And
        (PT0^.Cls^.NTA > 0) And (PT0^.Cls^.TA[0] <> Nil) And (PT0^.Cls^.TA[0]^.Kind = TY_TPARAM) Then
      Begin
        I := PT0^.Cls^.TA[0]^.TPIdx;
        If Not Bound[I] Then Begin A[I] := Unqual(DecayType(P^.Args^.Ty)); Bound[I] := True; End;
      End;
    End;
    { T&& avec une lvalue : T = X& }
    If (NAct < FT^.NP) And (FT^.PT^[NAct]^.Kind = TY_RREF) And (Unqual(FT^.PT^[NAct]^.Base)^.Kind = TY_TPARAM) And
      Not FT^.PT^[NAct]^.Base^.Cnst And (AT[NAct] <> Nil) And P^.Lv And Not P^.Xv Then
    Begin
      I := FT^.PT^[NAct]^.Base^.TPIdx;
      If Not Bound[I] Then Begin A[I] := RefTo(AT[NAct]); Bound[I] := True; End;
    End;
    Inc(NAct);
    P := P^.Next;
  End;
  If NAct > FT^.NP Then
    If Not FT^.Variadic Then Exit;
  If Not DeduceArgs(Tm, FT^.NP, FT^.PT^, NAct, AT, A, AV, Bound) Then Exit;
  { parametres non deduits : valeurs par defaut }
  NA := 0;
  For I := 0 To Tm^.NP - 1 Do
  Begin
    If Not Bound[I] Then Break;
    NA := I + 1;
  End;
  If NA < Tm^.NP Then
  Begin
    For I := NA To Tm^.NP - 1 Do
      If Bound[I] Then
      Begin
        { trou : un parametre non deduit au milieu }
        If Tm^.P[NA].DefS = 0 Then Exit;
      End;
    If Not FillDefaults(Tm, NA, A, AV) Then Exit;
  End;
  DeduceAndInstantiate := InstantiateFunc(T, NA, A, AV);
End;

{ rang de l'objet implicite pour une fonction membre }
Function ObjRank(F : PSym; Obj : PNode) : LongInt;
Var R : LongInt;
Begin
  ObjRank := RK_EXACT;
  If (Obj = Nil) Or (F^.Flags And SF_MEMBER = 0) Or (F^.Flags And SF_STATIC <> 0) Then Exit;
  If F^.Flags And SF_CTOR <> 0 Then Exit;
  R := RK_EXACT;
  If Obj^.Ty^.Cnst And Not F^.Ty^.FCnst Then R := RK_CONV + 5
  Else If Not Obj^.Ty^.Cnst And F^.Ty^.FCnst Then R := RK_QUAL;
  { membre herite d'une base : conversion derivee -> base de l'objet }
  If (F^.Scope <> Nil) And (F^.Scope^.Cls <> Nil) And (ClassOf(Obj^.Ty) <> Nil) Then
    If Not SameUnq(Obj^.Ty, F^.Scope^.Cls) Then
      If R < RK_CONV Then R := RK_CONV + R;
  ObjRank := R;
End;

{ compare deux candidats : 1 si A meilleur, -1 si B meilleur, 0 sinon }
Function CompareCands(Var A, B : TCand; N : LongInt) : LongInt;
Var I, Better, Worse : LongInt;
Begin
  Better := 0; Worse := 0;
  For I := 0 To N Do
  Begin
    If A.R[I] < B.R[I] Then Inc(Better)
    Else If A.R[I] > B.R[I] Then Inc(Worse);
  End;
  If (Better > 0) And (Worse = 0) Then CompareCands := 1
  Else If (Worse > 0) And (Better = 0) Then CompareCands := -1
  Else If (Better = 0) And (Worse = 0) Then
  Begin
    If Not A.Tmpl And B.Tmpl Then CompareCands := 1
    Else If A.Tmpl And Not B.Tmpl Then CompareCands := -1
    Else CompareCands := 0;
  End
  Else CompareCands := 0;
End;

Var
  OvlNoViable, OvlAmbig : Boolean;

Function ResolveOverload(Cands : PSym; Obj : PNode; Args : PNode; TA : PInst; Var Best : PSym; Quiet : Boolean) : Boolean;
Var NC, I, J, K, NAct, NP, BI : LongInt; S, F : PSym; P : PNode; FT : PType; R : LongInt; Ok : Boolean;
    Cmp : LongInt; Dup : Boolean; CB0 : LongInt;
Begin
  CB0 := CandTop;
  If CB0 + MAX_CANDS > MAX_CANDS * 16 Then Begin Err('surcharge trop imbriqu' + #130 + 'e'); ResolveOverload := False; Best := Nil; Exit; End;
  CandTop := CB0 + MAX_CANDS;
  ResolveOverload := False;
  Best := Nil;
  OvlNoViable := True; OvlAmbig := False;
  NAct := ListLen(Args);
  NC := 0;
  S := Cands;
  While (S <> Nil) And (NC < MAX_CANDS) Do
  Begin
    F := ResolveAlias(S);
    If (F <> Nil) And ((F^.Kind = SK_FUNC) Or (F^.Kind = SK_TEMPLATE)) Then
    Begin
      If F^.Kind = SK_TEMPLATE Then
      Begin
        If F^.Tmpl^.IsClass Then F := Nil
        Else F := DeduceAndInstantiate(F, Args, TA);
        If F <> Nil Then CandBuf[CB0 + NC].Tmpl := True;
      End
      Else
      Begin
        CandBuf[CB0 + NC].Tmpl := False;
        If (TA <> Nil) Then F := Nil;   { f<int>(...) : seulement les templates }
      End;
      If F <> Nil Then
      Begin
        Dup := False;
        For I := 0 To NC - 1 Do If CandBuf[CB0 + I].F = F Then Dup := True;
        If Not Dup Then
        Begin
          CandBuf[CB0 + NC].F := F;
          Inc(NC);
        End;
      End;
    End;
    If S^.Over <> Nil Then S := S^.Over
    Else
    Begin
      { alias successifs dans la meme portee }
      S := Nil;
    End;
  End;
  BI := -1;
  For I := 0 To NC - 1 Do
  Begin
    F := CandBuf[CB0 + I].F;
    FT := F^.Ty;
    CandBuf[CB0 + I].Viable := False;
    If FT = Nil Then Continue;
    If F^.Flags And SF_DELETED <> 0 Then
    Begin
      { candidat supprime : reste candidat (erreur s'il est choisi) }
    End;
    NP := FT^.NP;
    If (NAct > NP) And Not FT^.Variadic Then Continue;
    If NAct < NP Then
    Begin
      If (F^.FI = Nil) Or (F^.FI^.DefS[NAct] = 0) Then Continue;
    End;
    Ok := True;
    CandBuf[CB0 + I].R[0] := ObjRank(F, Obj);
    P := Args;
    For J := 0 To NAct - 1 Do
    Begin
      If J < NP Then R := ImplicitRank(P, FT^.PT^[J])
      Else R := RK_ELLIP;
      If R < 0 Then Begin Ok := False; Break; End;
      If J < MAX_PARAMS Then CandBuf[CB0 + I].R[J + 1] := R;
      P := P^.Next;
    End;
    For J := NAct To MAX_PARAMS - 1 Do CandBuf[CB0 + I].R[J + 1] := 0;
    If Not Ok Then Continue;
    CandBuf[CB0 + I].Viable := True;
    OvlNoViable := False;
    If BI < 0 Then BI := I
    Else
    Begin
      K := NAct;
      If K > MAX_PARAMS - 1 Then K := MAX_PARAMS - 1;
      Cmp := CompareCands(CandBuf[CB0 + I], CandBuf[CB0 + BI], K);
      If Cmp > 0 Then BI := I;
    End;
  End;
  CandTop := CB0;
  OvlNoViable := BI < 0; OvlAmbig := False;
  If BI < 0 Then Exit;
  { ambiguite : un autre candidat non pire }
  K := NAct;
  If K > MAX_PARAMS - 1 Then K := MAX_PARAMS - 1;
  For I := 0 To NC - 1 Do
    If (I <> BI) And CandBuf[CB0 + I].Viable Then
      If CompareCands(CandBuf[CB0 + BI], CandBuf[CB0 + I], K) <= 0 Then
      Begin
        If CompareCands(CandBuf[CB0 + I], CandBuf[CB0 + BI], K) = 0 Then
        Begin
          { meme rang partout : ambigu (on garde le premier) }
          OvlAmbig := True;
        End;
      End;
  Best := CandBuf[CB0 + BI].F;
  ResolveOverload := True;
End;
{ ==================================================================== }
{ Partie 6 - Expressions : analyse et construction de l'arbre type     }
{ ==================================================================== }
{ Chaque expression produit un noeud TNode type ; les operateurs sur   }
{ des classes deviennent des appels (surcharge), les conversions sont  }
{ rendues explicites (N_CAST, N_BASEADJ, N_CONSTRUCT...). Les          }
{ expressions de classe designent un objet : la partie 7 les traite    }
{ par leur adresse (objet nomme, temporaire ou resultat d'appel).      }
{ ==================================================================== }

Const
  MAX_CLEAN = 256;
  MAX_TEMPS = 256;
  MAX_LOOPS = 64;

  CK_DTOR = 1;      { objet local a detruire : Slot (adresse = LDLOCA), Ty, TryOfs }
  CK_TRY = 2;       { bloc try : TryOfs }
  CK_CATCH = 3;     { gestionnaire en cours : TryOfs, Slot = profondeur }
  CK_DTORP = 4;     { objet dont l'adresse est dans Slot (reference prolongee) }

Type
  TClean = Record
    Kind : LongInt;
    Slot, TryOfs : LongInt;
    Ty : PType;
    Flag : LongInt;           { case drapeau (0 : sans) }
  End;

  TTemp = Record
    Slot, Flag : LongInt;
    Ty : PType;
  End;

  TGenCtx = Record
    IRP : PIRArr;
    IRN : LongInt;
    Fn_ : LongInt;
    FS : PSym;                { fonction en cours }
    ThisSym : PSym;           { parametre cache this }
    Cls : PType;              { classe de la fonction membre }
    RetTy : PType;
    RetSlot, RetLab : LongInt;
    HidSlot : LongInt;        { adresse du resultat (classe par valeur) }
    VaSlot : LongInt;         { pointeur de la zone des arguments en trop }
    AutoRet : Boolean;        { type du resultat a deduire (auto, lambda) }
    NLoop : LongInt;
    BrkLab, ContLab, BrkDepth, ContDepth : Array[1..MAX_LOOPS] Of LongInt;
    NClean : LongInt;
    Clean : Array[1..MAX_CLEAN] Of TClean;
    NTemp : LongInt;
    Temps : Array[1..MAX_TEMPS] Of TTemp;
    Level : LongInt;
    InCatchVar : LongInt;
    Checks : Boolean;
    Lambda : PType;           { fermeture en cours de construction (captures) }
    ParamEnd : LongInt;       { fin des parametres ([EBP+ParamEnd] : adresse du resultat) }
    LabBase : LongInt;        { etiquettes (goto) de la fonction : LabBase+1..LabCnt }
    Done : Boolean;
  End;

Var
  G : TGenCtx;
  FuncLevelCnt : LongInt;
  CaptureDepth : LongInt;      { lambdas en cours de traduction }

Function CaptureVar(V : PSym) : PNode; Forward;
Function CaptureThis : PSym; Forward;
Var
  CaptureDummy : LongInt;
  NoChecks : Boolean;
  CurLambdaCap : LongInt;

Procedure SaveCtx(Var C : TGenCtx);
Begin
  C := G;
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
End;

Procedure RestoreCtx(Var C : TGenCtx);
Begin
  G := C;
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

{ ---------------- constructions de noeuds ---------------- }

Function MakeDeref(N : PNode) : PNode;
Var R : PNode; T : PType;
Begin
  T := Unqual(NoRef(N^.Ty));
  If T^.Kind = TY_ARRAY Then N := Decay(N);
  T := Unqual(N^.Ty);
  If T^.Kind <> TY_PTR Then
  Begin
    If T^.Kind <> TY_ERR Then ErrN(N, 'indirection d''une expression qui n''est pas un pointeur (' + TypeStr(N^.Ty) + ')');
    MakeDeref := ErrNode;
    Exit;
  End;
  If (N^.Op = N_ADDR) Then
  Begin
    MakeDeref := N^.L;
    Exit;
  End;
  R := NewNode(N_DEREF, T^.Base);
  R^.L := N;
  R^.Lv := True;
  R^.Ln := N^.Ln; R^.Cl := N^.Cl;
  If Unqual(T^.Base)^.Kind = TY_FUNC Then R^.Lv := True;
  MakeDeref := R;
End;

Function MakeAddr(N : PNode) : PNode;
Var R : PNode;
Begin
  If (N^.Op = N_DEREF) Then
  Begin
    MakeAddr := N^.L;
    If Not SameUnq(N^.L^.Ty, PtrTo(N^.Ty)) Then
    Begin
      R := NewNode(N_CAST, PtrTo(N^.Ty));
      R^.L := N^.L;
      MakeAddr := R;
    End;
    Exit;
  End;
  R := NewNode(N_ADDR, PtrTo(N^.Ty));
  R^.L := N;
  R^.Ln := N^.Ln; R^.Cl := N^.Cl;
  MakeAddr := R;
End;

{ noeud de this (pointeur) }
Function ThisNode : PNode;
Var N : PNode;
Begin
  If G.ThisSym = Nil Then
  Begin
    Err('this n''existe pas ici');
    ThisNode := ErrNode;
    Exit;
  End;
  N := NewNode(N_VAR, G.ThisSym^.Ty);
  N^.Sym := G.ThisSym;
  ThisNode := N;
End;

Function VarNode(S : PSym) : PNode;
Var N : PNode;
Begin
  N := NewNode(N_VAR, NoRef(S^.Ty));
  N^.Sym := S;
  N^.Lv := True;
  If (S^.Ty^.Kind = TY_RREF) Then N^.Lv := True;
  If (S^.Flags And SF_HASCONST <> 0) And IsScalar(S^.Ty) And (S^.Ty^.Kind <> TY_PTR) Then
  Begin
    N^.IV := S^.CVal;
    N^.IsConst := True;
  End;
  VarNode := N;
End;

{ champ F de l'objet Obj (classe) }
Function FieldNode(Obj : PNode; F : PSym) : PNode;
Var Owner : PType; N : PNode; Ofs : LongInt; FT : PType; C, V : Boolean;
Begin
  Ofs := 0;
  { membre d'une union anonyme : le champ porteur }
  If (F^.Stor = ST_NONE) And (F^.Alias <> Nil) Then
  Begin
    Ofs := F^.CVal;
    Owner := Nil;
    N := FieldNode(Obj, F^.Alias);
    Obj := N;
    FT := F^.Ty;
    N := NewNode(N_FIELD, FT);
    N^.L := Obj^.L;
    N^.Sym := F;
    N^.Aux := Obj^.Aux + Ofs;
    N^.Lv := Obj^.Lv; N^.Xv := Obj^.Xv;
    C := Obj^.Ty^.Cnst;
    If C And Not IsRef(FT) Then N^.Ty := Qualify(FT, True, False);
    FieldNode := N;
    Exit;
  End;
  Owner := Nil;
  If F^.Scope <> Nil Then Owner := F^.Scope^.Cls;
  If (Owner <> Nil) And Not SameUnq(Obj^.Ty, Owner) Then Obj := BaseAdjust(Obj, Owner);
  FT := F^.Ty;
  N := NewNode(N_FIELD, NoRef(FT));
  N^.L := Obj;
  N^.Sym := F;
  N^.Aux := F^.Ofs;
  If IsRef(FT) Then N^.Lv := True
  Else
  Begin
    N^.Lv := Obj^.Lv;
    N^.Xv := Obj^.Xv;
    C := Obj^.Ty^.Cnst And (F^.Flags And SF_MUTABLE = 0);
    V := Obj^.Ty^.Vol;
    If C Or V Then N^.Ty := Qualify(FT, C, V);
  End;
  N^.Ln := Obj^.Ln; N^.Cl := Obj^.Cl;
  FieldNode := N;
End;

{ fonction de la classe de la fermeture (lambda) qui capture this }
Function CapturedThisField : PSym;
Var C : PClassInfo; S : PSym;
Begin
  CapturedThisField := Nil;
  If (G.Cls = Nil) Then Exit;
  C := ClassOf(G.Cls);
  If (C = Nil) Or Not C^.Lambda Then Exit;
  S := FindLocal(C^.Scope, NmThis);
  CapturedThisField := S;
End;

{ objet implicite pour un membre de la classe Owner }
Function ImplicitObject(Owner : PType; Quiet : Boolean) : PNode;
Var F : PSym; N : PNode; Cur : PType;
Begin
  ImplicitObject := Nil;
  If (G.ThisSym <> Nil) And (G.Cls <> Nil) Then
  Begin
    If (Owner = Nil) Or SameUnq(G.Cls, Owner) Or IsBaseOf(Owner, G.Cls) Then
    Begin
      ImplicitObject := MakeDeref(ThisNode);
      Exit;
    End;
    { lambda qui capture this }
    F := CapturedThisField;
    If (F = Nil) And (CaptureDepth > 0) Then F := CaptureThis;
    If F <> Nil Then
    Begin
      N := FieldNode(MakeDeref(ThisNode), F);
      Cur := Unqual(NoRef(N^.Ty));
      If (Cur^.Kind = TY_PTR) And ((Owner = Nil) Or SameUnq(Cur^.Base, Owner) Or IsBaseOf(Owner, Cur^.Base)) Then
      Begin
        ImplicitObject := MakeDeref(N);
        Exit;
      End;
    End;
  End;
  If Not Quiet Then Err('membre non statique utilis' + #130 + ' sans objet');
End;

{ type de litteral selon le sous-type }
Function IntLitType(F : LongInt) : PType;
Begin
  Case (F Shr 8) And 15 Of
    LT_UINT : IntLitType := TyUInt;
    LT_LONG : IntLitType := TyLong;
    LT_ULONG : IntLitType := TyULong;
    LT_LLONG : IntLitType := TyLLong;
    LT_ULLONG : IntLitType := TyULLong;
  Else IntLitType := TyInt;
  End;
End;

Function StrNode(Lit : LongInt; Wide : Boolean) : PNode;
Var N : PNode; L : LongInt; E : PType;
Begin
  L := SLitLen^[Lit];
  If Wide Then Begin E := ConstOf(TyWChar); L := L Div 2; End Else E := ConstOf(TyChar);
  N := NewNode(N_STR, ArrayOf(E, L + 1));
  N^.Aux := Lit;
  N^.Aux2 := Ord(Wide);
  N^.Lv := True;
  StrNode := N;
End;

{ ---------------- liste d'arguments ---------------- }

Function ParseArgList(Close : LongInt) : PNode;
Var Head, Last, N : PNode;
Begin
  Head := Nil; Last := Nil;
  If TK <> Close Then
    Repeat
      If TK = T_LBRC Then N := ParseBraceList Else N := ParseAssign;
      If TK = T_ELLIP Then Next;
      If Last = Nil Then Head := N Else Last^.Next := N;
      Last := N;
      N^.Next := Nil;
    Until Not Accept(T_COMMA);
  Expect(Close);
  ParseArgList := Head;
End;

{ ---------------- appels ---------------- }

{ argument par defaut numero I de F }
Function DefaultArg(F : PSym; I : LongInt) : PNode;
Var St : TParseState; N : PNode; Sc : PScope;
Begin
  SaveParse(St);
  TP := F^.FI^.DefS[I];
  Sc := F^.FI^.DefScope;
  If Sc = Nil Then Sc := F^.BodyScope;
  CurScope := Sc;
  If TK = T_LBRC Then N := ParseBraceList Else N := ParseAssign;
  RestoreParse(St);
  DefaultArg := N;
End;

{ argument converti vers le type du parametre }
Function ConvArg(N : PNode; P : PType) : PNode;
Var R : PNode; B : PType;
Begin
  If IsRef(P) Then
  Begin
    B := P^.Base;
    N := ConvertTo(N, P, False);
    { la valeur liee : lvalue du bon type ou temporaire a creer }
    If Not N^.Lv Or Not SameUnq(N^.Ty, B) Then
    Begin
      If Not SameUnq(N^.Ty, B) And (ClassOf(B) = Nil) And Not ((Unqual(N^.Ty)^.Kind = TY_ARRAY) And (Unqual(B)^.Kind = TY_ARRAY)) Then N := ConvertTo(N, Unqual(B), False);
    End;
    ConvArg := N;
    Exit;
  End;
  ConvArg := ConvertTo(N, P, False);
End;

Function IsVirtualCall(F : PSym; Qual : Boolean) : Boolean;
Begin
  IsVirtualCall := (F^.Flags And SF_VIRTUAL <> 0) And Not Qual And (F^.Flags And SF_STATIC = 0);
End;

{ promotion d'un argument passe dans les points de suspension }
Function VarArgPromote(N : PNode) : PNode;
Var T : PType;
Begin
  If N^.Op = N_OVL Then N := ResolveFuncAddr(N, TyVoidP);
  N := Decay(N);
  T := Unqual(N^.Ty);
  If T^.Kind = TY_FLOAT Then N := CastNode(N, TyDouble)
  Else If (T^.Kind = TY_NULLPTR) Then N := CastNode(N, TyVoidP)
  Else If IsIntegral(T) Or (T^.Kind = TY_ENUM) Then
  Begin
    If T^.Size < 4 Then N := CastNode(N, PromotedType(T))
    Else If T^.Kind = TY_ENUM Then N := CastNode(N, PromotedType(T));
  End;
  VarArgPromote := N;
End;

Function MakeCallTo(F : PSym; Obj : PNode; Args : PNode; Qual : Boolean; Ref : PNode) : PNode;
Var N, A, Head, Last, Nx : PNode; FT, Owner : PType; I, NA : LongInt;
Begin
  FT := F^.Ty;
  If F^.Flags And SF_DELETED <> 0 Then ErrN(Ref, 'appel d''une fonction supprim' + #130 + 'e : ' + SymQName(F));
  N := NewNode(N_CALL, NoRef(FT^.Base));
  If Ref <> Nil Then Begin N^.Ln := Ref^.Ln; N^.Cl := Ref^.Cl; End;
  N^.Sym := F;
  If IsRef(FT^.Base) Then
  Begin
    N^.Lv := True;
    If FT^.Base^.Kind = TY_RREF Then N^.Xv := True;
  End;
  { objet }
  If (F^.Flags And SF_MEMBER <> 0) And (F^.Flags And SF_STATIC = 0) Then
  Begin
    Owner := Nil;
    If (F^.Scope <> Nil) Then Owner := F^.Scope^.Cls;
    If Obj = Nil Then Obj := ImplicitObject(Owner, False);
    If Obj = Nil Then Obj := ErrNode
    Else If (Owner <> Nil) And (ClassOf(Obj^.Ty) <> Nil) And Not SameUnq(Obj^.Ty, Owner) Then
      Obj := BaseAdjust(Obj, Owner);
    N^.L := Obj;
    If IsVirtualCall(F, Qual) Then N^.Aux := 1;
  End;
  { arguments }
  Head := Nil; Last := Nil;
  A := Args;
  I := 0;
  NA := 0;
  While A <> Nil Do
  Begin
    Nx := A^.Next;
    A^.Next := Nil;
    If I < FT^.NP Then A := ConvArg(A, FT^.PT^[I])
    Else
    Begin
      A := VarArgPromote(A);
      If ClassOf(A^.Ty) <> Nil Then
      Begin
        { objet par valeur dans ... : copie brute (trivial) }
      End;
      Inc(NA);
    End;
    If Last = Nil Then Head := A Else Last^.Next := A;
    Last := A;
    A^.Next := Nil;
    A := Nx;
    Inc(I);
  End;
  { arguments par defaut }
  While I < FT^.NP Do
  Begin
    If (F^.FI = Nil) Or (F^.FI^.DefS[I] = 0) Then
    Begin
      ErrN(Ref, 'trop peu d''arguments pour ' + SymQName(F));
      Break;
    End;
    A := ConvArg(DefaultArg(F, I), FT^.PT^[I]);
    If Last = Nil Then Head := A Else Last^.Next := A;
    Last := A;
    A^.Next := Nil;
    Inc(I);
  End;
  N^.Args := Head;
  N^.Aux2 := NA;
  N^.Qual := Qual;
  MakeCallTo := N;
End;

{ appel d'un ensemble de candidats (N_OVL) }
Function CallOverload(Ov : PNode; Args : PNode) : PNode;
Var Best : PSym; Obj : PNode; S : String;
Begin
  If Not ResolveOverload(Ov^.Sym, Ov^.L, Args, Ov^.TA, Best, False) Then
  Begin
    If PatternMode > 0 Then Begin CallOverload := ErrNode; Exit; End;
    S := NameOf(Ov^.Sym^.Name);
    If Ov^.Sym^.Name = NmCtor Then S := 'constructeur';
    If OvlNoViable Then
    Begin
      If ListLen(Args) = 0 Then ErrN(Ov, 'aucune fonction ' + S + ' ne convient (sans argument)')
      Else ErrN(Ov, 'aucune fonction ' + S + ' ne convient pour ces arguments (' + IStr(ListLen(Args)) + ')');
    End;
    CallOverload := ErrNode;
    Exit;
  End;
  If OvlAmbig And (PatternMode = 0) And (Suppress = 0) Then
    WarnAt(Ov^.Ln, Ov^.Cl, 'appel ambigu de ' + NameOf(Best^.Name) + ' (premier candidat retenu)');
  Obj := Ov^.L;
  If (Best^.Flags And SF_MEMBER = 0) Or (Best^.Flags And SF_STATIC <> 0) Then Obj := Nil;
  CallOverload := MakeCallTo(Best, Obj, Args, Ov^.Qual, Ov);
End;

{ ---------------- construction d'objets ---------------- }

Function ConstructNode(T : PType; Ctor : PSym; Args : PNode; Ref : PNode) : PNode;
Var N, A, Head, Last, Nx : PNode; I : LongInt; FT : PType;
Begin
  N := NewNode(N_CONSTRUCT, Unqual(T));
  If Ref <> Nil Then Begin N^.Ln := Ref^.Ln; N^.Cl := Ref^.Cl; End;
  N^.Sym := Ctor;
  If Ctor <> Nil Then
  Begin
    If Ctor^.Flags And SF_DELETED <> 0 Then ErrN(Ref, 'constructeur supprim' + #130 + ' : ' + TypeStr(T));
    FT := Ctor^.Ty;
    Head := Nil; Last := Nil;
    A := Args; I := 0;
    While A <> Nil Do
    Begin
      Nx := A^.Next;
      A^.Next := Nil;
      If I < FT^.NP Then A := ConvArg(A, FT^.PT^[I]) Else A := VarArgPromote(A);
      If Last = Nil Then Head := A Else Last^.Next := A;
      Last := A;
      A := Nx;
      Inc(I);
    End;
    While I < FT^.NP Do
    Begin
      If (Ctor^.FI = Nil) Or (Ctor^.FI^.DefS[I] = 0) Then Begin ErrN(Ref, 'trop peu d''arguments pour le constructeur'); Break; End;
      A := ConvArg(DefaultArg(Ctor, I), FT^.PT^[I]);
      If Last = Nil Then Head := A Else Last^.Next := A;
      Last := A;
      Inc(I);
    End;
    N^.Args := Head;
  End
  Else N^.Args := Args;
  ConstructNode := N;
End;

{ T(args) / T<args> pour une classe }
Var AllowAbstract : LongInt;

Function ConstructClass(T : PType; Args : PNode; Brace : Boolean; Ref : PNode) : PNode;
Var Best : PSym; L : PNode; E : PType; C : PClassInfo; N : PNode;
Begin
  T := Unqual(T);
  EnsureComplete(T);
  C := ClassOf(T);
  If C^.IsPattern Then Begin ConstructClass := ConstructNode(T, Nil, Nil, Ref); Exit; End;
  If C^.Abstract And (AllowAbstract = 0) Then ErrN(Ref, 'classe abstraite : ' + TypeStr(T) + ' ne peut pas ' + #136 + 'tre instanci' + #130 + 'e');
  If Brace Then
  Begin
    L := NewNode(N_INITLIST, Nil);
    L^.Args := Args;
    L^.Aux2 := ListLen(Args);
    ConstructClass := ListToClass(L, T);
    Exit;
  End;
  If (Args <> Nil) And (Args^.Next = Nil) And SameUnq(Args^.Ty, T) And Not Args^.Lv Then
  Begin
    { T(prvalue de T) : la meme valeur }
    ConstructClass := Args;
    Exit;
  End;
  If Not ResolveOverload(CtorsOf(T), Nil, Args, Nil, Best, False) Then
  Begin
    If (Args = Nil) And C^.TrivCtor Then
    Begin
      ConstructClass := ConstructNode(T, Nil, Nil, Ref);
      Exit;
    End;
    If PatternMode = 0 Then ErrN(Ref, 'aucun constructeur de ' + TypeStr(T) + ' ne convient pour ces arguments');
    ConstructClass := ErrNode;
    Exit;
  End;
  N := ConstructNode(T, Best, Args, Ref);
  { T() d'un agregat ou d'une classe triviale : mise a zero puis constructeur }
  If (Args = Nil) Then N^.Aux3 := 1;
  ConstructClass := N;
End;

{ liste entre accolades vers une classe }
Function ListToClass(N : PNode; T : PType) : PNode;
Var E : PType; Ctor, Best : PSym; R : PNode; C : PClassInfo; Arr : PNode; P : PNode; K : LongInt;
Begin
  EnsureComplete(T);
  C := ClassOf(T);
  { std::initializer_list<E> elle-meme : tableau temporaire }
  If (C^.Name = NmInitList) And (C^.TmplOf <> Nil) And (C^.NTA > 0) And (C^.TA[0] <> Nil) Then
  Begin
    R := NewNode(N_INITLIST, Unqual(T));
    R^.Args := N^.Args;
    R^.Aux2 := N^.Aux2;
    R^.Aux := 2;
    R^.X := NewNode(N_TYPE, C^.TA[0]);
    ListToClass := R;
    Exit;
  End;
  { constructeur a initializer_list }
  Ctor := InitListCtor(T, E);
  If (Ctor <> Nil) And Not ((N^.Aux2 = 0) And C^.UserCtor) Then
  Begin
    If (N^.Aux2 > 0) Or (CtorsOf(T) = Nil) Then
    Begin
      { tableau temporaire puis initializer_list<E><ptr, n> }
      R := NewNode(N_INITLIST, Unqual(NoRef(Ctor^.Ty^.PT^[0])));
      R^.Args := N^.Args;
      R^.Aux2 := N^.Aux2;
      R^.Aux := 2;              { liste d'initialisation std }
      R^.X := NewNode(N_TYPE, E);
      P := N^.Args;
      While P <> Nil Do P := P^.Next;
      R^.Next := Nil;
      ListToClass := ConstructNode(T, Ctor, R, N);
      Exit;
    End;
  End;
  If C^.UserCtor Or C^.Poly Or (C^.NB > 0) Then
  Begin
    If Not ResolveOverload(CtorsOf(T), Nil, N^.Args, Nil, Best, False) Then
    Begin
      If (N^.Args = Nil) And C^.TrivCtor Then Begin ListToClass := ConstructNode(T, Nil, Nil, N); Exit; End;
      ErrN(N, 'aucun constructeur de ' + TypeStr(T) + ' ne convient pour cette liste');
      ListToClass := ErrNode;
      Exit;
    End;
    R := ConstructNode(T, Best, N^.Args, N);
    If N^.Args = Nil Then R^.Aux3 := 1;
    ListToClass := R;
    Exit;
  End;
  { agregat : la liste reste (initialisation membre a membre) }
  N^.Ty := Unqual(T);
  ListToClass := N;
End;

{ adresse d'une fonction surchargee vers le type de pointeur T }
Function ResolveFuncAddr(N : PNode; T : PType) : PNode;
Var S, F : PSym; FT : PType; R : PNode;
Begin
  ResolveFuncAddr := ErrNode;
  T := Unqual(T);
  If (T^.Kind <> TY_PTR) Or (Unqual(T^.Base)^.Kind <> TY_FUNC) Then
  Begin
    { choix sans contexte : unique }
    S := ResolveAlias(N^.Sym);
    If (S <> Nil) And (S^.Kind = SK_FUNC) And (S^.Over = Nil) Then
    Begin
      R := NewNode(N_FUNCADDR, PtrTo(S^.Ty));
      R^.Sym := S;
      ResolveFuncAddr := R;
      Exit;
    End;
    ErrN(N, 'adresse d''une fonction surcharg' + #130 + 'e sans type cible');
    Exit;
  End;
  FT := Unqual(T^.Base);
  S := N^.Sym;
  While S <> Nil Do
  Begin
    F := ResolveAlias(S);
    If (F <> Nil) And (F^.Kind = SK_FUNC) And SameType(F^.Ty, FT) Then
    Begin
      R := NewNode(N_FUNCADDR, T);
      R^.Sym := F;
      ResolveFuncAddr := R;
      Exit;
    End;
    S := S^.Over;
  End;
  ErrN(N, 'aucune surcharge de ' + NameOf(N^.Sym^.Name) + ' ne correspond au type ' + TypeStr(T));
End;

{ ---------------- operateurs surcharges ---------------- }

Function NeedsOverload(N : PNode) : Boolean;
Var T : PType;
Begin
  T := Unqual(NoRef(N^.Ty));
  NeedsOverload := (T^.Kind = TY_CLASS) Or (T^.Kind = TY_ENUM);
End;

{ ajoute les candidats de la liste S a la chaine (alias temporaires) }
Procedure AddCands(Var Head : PSym; S : PSym);
Var A, F : PSym;
Begin
  While S <> Nil Do
  Begin
    F := ResolveAlias(S);
    If (F <> Nil) And ((F^.Kind = SK_FUNC) Or ((F^.Kind = SK_TEMPLATE) And Not F^.Tmpl^.IsClass)) Then
    Begin
      { deja present ? }
      A := Head;
      While (A <> Nil) And (A^.Alias <> F) Do A := A^.Over;
      If A = Nil Then
      Begin
        New(A);
        FillChar(A^, SizeOf(TSym), 0);
        A^.Kind := SK_ALIAS;
        A^.Name := F^.Name;
        A^.Alias := F;
        A^.Over := Head;
        Head := A;
      End;
    End;
    If (S^.Kind = SK_FUNC) Or (S^.Kind = SK_TEMPLATE) Or (S^.Kind = SK_ALIAS) Then S := S^.Over Else S := Nil;
  End;
End;

{ candidats non membres : recherche ordinaire et espaces de noms des classes (ADL) }
Procedure NonMemberCands(Var Head : PSym; Name : LongInt; A, B : PNode);
Var S : PSym; C : PClassInfo; Sc : PScope; I : LongInt; T : PType;
Begin
  S := Lookup(Name);
  If (S <> Nil) And (ResolveAlias(S) <> Nil) And ((ResolveAlias(S)^.Flags And SF_MEMBER) = 0) Then AddCands(Head, S);
  For I := 0 To 1 Do
  Begin
    If I = 0 Then T := A^.Ty Else If B <> Nil Then T := B^.Ty Else T := Nil;
    If T = Nil Then Continue;
    T := Unqual(NoRef(T));
    If T^.Kind = TY_PTR Then T := Unqual(T^.Base);
    If Not (T^.Kind In [TY_CLASS, TY_ENUM]) Then Continue;
    C := T^.Cls;
    If (C = Nil) Or (C^.Scope = Nil) Then Continue;
    Sc := NsScope(C^.Scope);
    If Sc <> Nil Then AddCands(Head, LookupInNs(Sc, Name, 0));
    { arguments de template : leurs espaces de noms aussi }
    If (C^.NTA > 0) And (C^.TA[0] <> Nil) And (ClassOf(C^.TA[0]) <> Nil) Then
    Begin
      Sc := NsScope(ClassOf(C^.TA[0])^.Scope);
      If Sc <> Nil Then AddCands(Head, LookupInNs(Sc, Name, 0));
    End;
    { bases }
    If (T^.Kind = TY_CLASS) And (C^.NB > 0) Then
    Begin
      Sc := NsScope(ClassOf(C^.B[0].Ty)^.Scope);
      If Sc <> Nil Then AddCands(Head, LookupInNs(Sc, Name, 0));
    End;
  End;
End;

{ resolution d'un operateur : membre de A ou non membre ; Nil si aucun }
Function TryOperator(Name : LongInt; A, B : PNode; Ref : PNode) : PNode;
Var MC, NC, BM, BN : PSym; Args, Arg2 : PNode; Ok1, Ok2 : Boolean; R1, R2 : Array[0..2] Of LongInt;
    Better, Worse, I : LongInt; T : PType; Pick : LongInt;
Begin
  TryOperator := Nil;
  BM := Nil; BN := Nil;
  Ok1 := False; Ok2 := False;
  { membres }
  If ClassOf(A^.Ty) <> Nil Then
  Begin
    EnsureComplete(A^.Ty);
    MC := LookupInClass(A^.Ty, Name);
    If MC <> Nil Then
    Begin
      If B <> Nil Then B^.Next := Nil;
      Ok1 := ResolveOverload(MC, A, B, Nil, BM, True);
      If Ok1 Then
      Begin
        R1[0] := ObjRank(BM, A);
        If B <> Nil Then R1[1] := ImplicitRank(B, BM^.Ty^.PT^[0]) Else R1[1] := 0;
      End;
    End;
  End;
  { non membres }
  NC := Nil;
  NonMemberCands(NC, Name, A, B);
  If NC <> Nil Then
  Begin
    A^.Next := B;
    If B <> Nil Then B^.Next := Nil;
    Ok2 := ResolveOverload(NC, Nil, A, Nil, BN, True);
    A^.Next := Nil;
    If Ok2 Then
    Begin
      R2[0] := ImplicitRank(A, BN^.Ty^.PT^[0]);
      If (B <> Nil) And (BN^.Ty^.NP > 1) Then R2[1] := ImplicitRank(B, BN^.Ty^.PT^[1]) Else R2[1] := 0;
    End;
  End;
  If Not Ok1 And Not Ok2 Then Exit;
  Pick := 1;
  If Ok1 And Ok2 Then
  Begin
    Better := 0; Worse := 0;
    For I := 0 To 1 Do
      If R1[I] < R2[I] Then Inc(Better) Else If R1[I] > R2[I] Then Inc(Worse);
    If (Worse > 0) And (Better = 0) Then Pick := 2;
    If (Better = 0) And (Worse = 0) And (BM^.Flags And SF_TEMPLINST <> 0) And (BN^.Flags And SF_TEMPLINST = 0) Then Pick := 2;
  End
  Else If Ok2 Then Pick := 2;
  If Pick = 1 Then
  Begin
    If B <> Nil Then B^.Next := Nil;
    TryOperator := MakeCallTo(BM, A, B, False, Ref);
  End
  Else
  Begin
    A^.Next := B;
    If B <> Nil Then B^.Next := Nil;
    TryOperator := MakeCallTo(BN, Nil, A, False, Ref);
  End;
End;

{ ---------------- operateurs predefinis ---------------- }

Function ToBool(N : PNode) : PNode;
Var T : PType; R : PNode; Cv : PSym; Rk : LongInt;
Begin
  N := Decay(N);
  T := Unqual(NoRef(N^.Ty));
  If T^.Kind = TY_BOOL Then Begin ToBool := N; Exit; End;
  If T^.Kind = TY_ERR Then Begin ToBool := N; Exit; End;
  If T^.Kind = TY_CLASS Then
  Begin
    { conversion contextuelle : operator bool (explicit permis) }
    ToBool := ConvertTo(N, TyBool, True);
    Exit;
  End;
  If Not IsScalar(T) And (T^.Kind <> TY_ENUM) And (T^.Kind <> TY_NULLPTR) Then
  Begin
    If T^.Kind <> TY_DEP Then ErrN(N, 'valeur bool' + #130 + 'enne attendue (' + TypeStr(T) + ')');
    ToBool := ErrNode;
    Exit;
  End;
  ToBool := CastNode(N, TyBool);
End;

Function ArithOperand(N : PNode) : PNode;
Var T : PType;
Begin
  N := Decay(N);
  T := Unqual(NoRef(N^.Ty));
  If ClassOf(T) <> Nil Then
  Begin
    { classe convertible en scalaire }
    N := ConvertTo(N, TyInt, False);
  End;
  ArithOperand := N;
End;

{ classe convertible vers un scalaire : choisit le type de son operateur de conversion }
Function ClassToScalar(N : PNode) : PNode;
Var Cv : PSym;
Begin
  ClassToScalar := N;
  If ClassOf(N^.Ty) = Nil Then Exit;
  Cv := ResolveAlias(ConvOpsOf(N^.Ty));
  While (Cv <> Nil) And Not ((Cv^.Kind = SK_FUNC) And (Cv^.Flags And SF_EXPLICIT = 0)) Do Cv := ResolveAlias(Cv^.Over);
  If Cv = Nil Then Exit;
  ClassToScalar := ConvertTo(MakeCallTo(Cv, N, Nil, False, N), NoRef(Cv^.Ty^.Base), False);
End;

Function ScopedEnum(T : PType) : Boolean;
Begin
  T := Unqual(NoRef(T));
  ScopedEnum := (T^.Kind = TY_ENUM) And (T^.Cls <> Nil) And T^.Cls^.EnumScoped;
End;

Function BuildBinary(K : LongInt; A, B : PNode; Ref : PNode) : PNode;
Var R, Ov : PNode; TA, TB, CT : PType; Op, CC : LongInt; Sz : LongInt; IsCmp : Boolean;
Begin
  BuildBinary := ErrNode;
  { fonction (surchargee ou non) comparee a un pointeur de fonction }
  If (A^.Op = N_OVL) And (B^.Op <> N_OVL) And (Unqual(B^.Ty)^.Kind = TY_PTR) Then A := ResolveFuncAddr(A, B^.Ty)
  Else If (A^.Op = N_OVL) Then A := ResolveFuncAddr(A, TyVoidP);
  If (B^.Op = N_OVL) And (Unqual(A^.Ty)^.Kind = TY_PTR) Then B := ResolveFuncAddr(B, A^.Ty)
  Else If (B^.Op = N_OVL) Then B := ResolveFuncAddr(B, TyVoidP);
  If (A^.Ty^.Kind = TY_ERR) Or (B^.Ty^.Kind = TY_ERR) Then Exit;
  If NeedsOverload(A) Or NeedsOverload(B) Then
  Begin
    A^.Next := Nil; B^.Next := Nil;
    Ov := TryOperator(OperName(K), A, B, Ref);
    If Ov <> Nil Then Begin BuildBinary := Ov; Exit; End;
    A := ClassToScalar(A);
    B := ClassToScalar(B);
    If (ClassOf(A^.Ty) <> Nil) Or (ClassOf(B^.Ty) <> Nil) Then
    Begin
      If PatternMode = 0 Then
        ErrN(Ref, 'aucun op' + #130 + 'rateur ' + TokName(K) + ' pour ' + TypeStr(A^.Ty) + ' et ' + TypeStr(B^.Ty));
      Exit;
    End;
  End;
  If (A^.Ty^.Kind = TY_DEP) Or (B^.Ty^.Kind = TY_DEP) Then
  Begin
    R := NewNode(N_BIN, TyDep);
    R^.L := A; R^.R := B;
    BuildBinary := R;
    Exit;
  End;
  A := Decay(A); B := Decay(B);
  TA := Unqual(NoRef(A^.Ty)); TB := Unqual(NoRef(B^.Ty));
  IsCmp := K In [T_LT, T_GT, T_LE, T_GE, T_EQ, T_NE];
  Case K Of
    T_PLUS : Op := BO_ADD; T_MINUS : Op := BO_SUB; T_STAR : Op := BO_MUL; T_SLASH : Op := BO_DIV;
    T_PCT : Op := BO_REM; T_AMP : Op := BO_AND; T_BAR : Op := BO_OR; T_CARET : Op := BO_XOR;
    T_SHL : Op := BO_SHL; T_SHR : Op := BO_SHR;
  Else Op := 0;
  End;
  Case K Of
    T_LT : CC := CC_LT; T_GT : CC := CC_GT; T_LE : CC := CC_LE; T_GE : CC := CC_GE;
    T_EQ : CC := CC_EQ; T_NE : CC := CC_NE;
  Else CC := 0;
  End;
  { pointeurs }
  If (TA^.Kind = TY_PTR) Or (TB^.Kind = TY_PTR) Or (TA^.Kind = TY_NULLPTR) Or (TB^.Kind = TY_NULLPTR) Then
  Begin
    If IsCmp Then
    Begin
      If (TA^.Kind = TY_PTR) And (TB^.Kind = TY_PTR) Then
      Begin
        If Not SameUnq(TA^.Base, TB^.Base) Then
        Begin
          If IsBaseOf(TA^.Base, TB^.Base) Then B := ConvertTo(B, TA, False)
          Else If IsBaseOf(TB^.Base, TA^.Base) Then A := ConvertTo(A, TB, False)
          Else If (Unqual(TA^.Base)^.Kind <> TY_VOID) And (Unqual(TB^.Base)^.Kind <> TY_VOID) Then
            WarnAt(Ref^.Ln, Ref^.Cl, 'comparaison de pointeurs de types diff' + #130 + 'rents');
        End;
      End
      Else If TA^.Kind = TY_PTR Then
      Begin
        If Not IsNullConst(B) And Not IsIntegral(TB) Then ErrN(Ref, 'comparaison d''un pointeur et de ' + TypeStr(TB));
        B := CastNode(B, TA);
      End
      Else If TB^.Kind = TY_PTR Then
      Begin
        If Not IsNullConst(A) And Not IsIntegral(TA) Then ErrN(Ref, 'comparaison d''un pointeur et de ' + TypeStr(TA));
        A := CastNode(A, TB);
      End
      Else
      Begin
        A := CastNode(A, TyVoidP); B := CastNode(B, TyVoidP);
      End;
      R := NewNode(N_CMP, TyBool);
      R^.L := A; R^.R := B; R^.Aux := CC; R^.Aux2 := OK_U4;
      BuildBinary := R;
      Exit;
    End;
    If (K = T_PLUS) Or (K = T_MINUS) Then
    Begin
      If (TA^.Kind = TY_PTR) And (TB^.Kind = TY_PTR) And (K = T_MINUS) Then
      Begin
        Sz := TypeSize(TA^.Base);
        If Sz <= 0 Then Sz := 1;
        R := NewNode(N_PTRDIFF, TyInt);
        R^.L := A; R^.R := B; R^.Aux := Sz;
        BuildBinary := R;
        Exit;
      End;
      If (TB^.Kind = TY_PTR) And (K = T_PLUS) Then Begin R := A; A := B; B := R; TA := Unqual(A^.Ty); TB := Unqual(B^.Ty); End;
      If (TA^.Kind = TY_PTR) And (IsIntegral(TB) Or (TB^.Kind = TY_ENUM) And Not ScopedEnum(TB)) Then
      Begin
        Sz := TypeSize(TA^.Base);
        If Unqual(TA^.Base)^.Kind = TY_VOID Then Sz := 1;
        If Sz <= 0 Then Begin ErrN(Ref, 'arithm' + #130 + 'tique sur un pointeur de type incomplet'); Sz := 1; End;
        R := NewNode(N_PTRADD, TA);
        R^.L := A; R^.R := CastNode(B, TyInt); R^.Aux := Sz;
        If K = T_MINUS Then R^.Aux2 := 1;
        BuildBinary := R;
        Exit;
      End;
    End;
    ErrN(Ref, 'op' + #130 + 'rateur ' + TokName(K) + ' impossible entre ' + TypeStr(TA) + ' et ' + TypeStr(TB));
    Exit;
  End;
  If ScopedEnum(TA) Or ScopedEnum(TB) Then
  Begin
    If IsCmp And SameUnq(TA, TB) Then
    Begin
      R := NewNode(N_CMP, TyBool);
      CT := PromotedType(TA);
      R^.L := CastNode(A, CT); R^.R := CastNode(B, CT); R^.Aux := CC; R^.Aux2 := OKOf(CT);
      BuildBinary := R;
      Exit;
    End;
    ErrN(Ref, 'op' + #130 + 'rateur ' + TokName(K) + ' sur une ' + #130 + 'num' + #130 + 'ration d' + #130 + 'limit' + #130 + 'e');
    Exit;
  End;
  If Not ((IsArith(TA) Or (TA^.Kind = TY_ENUM)) And (IsArith(TB) Or (TB^.Kind = TY_ENUM))) Then
  Begin
    ErrN(Ref, 'op' + #130 + 'rateur ' + TokName(K) + ' impossible entre ' + TypeStr(TA) + ' et ' + TypeStr(TB));
    Exit;
  End;
  If (Op = BO_SHL) Or (Op = BO_SHR) Then
  Begin
    CT := PromotedType(TA);
    If IsFloat(CT) Or IsFloat(TB) Then Begin ErrN(Ref, 'd' + #130 + 'calage d''un r' + #130 + 'el'); Exit; End;
    R := NewNode(N_BIN, CT);
    R^.L := CastNode(A, CT); R^.R := CastNode(B, TyInt);
    R^.Aux := Op; R^.Aux2 := OKOf(CT);
  End
  Else
  Begin
    CT := CommonType(TA, TB);
    If (Op In [BO_REM, BO_AND, BO_OR, BO_XOR]) And IsFloat(CT) Then
    Begin
      ErrN(Ref, 'op' + #130 + 'rateur ' + TokName(K) + ' sur des r' + #130 + 'els');
      Exit;
    End;
    If IsCmp Then
    Begin
      R := NewNode(N_CMP, TyBool);
      R^.L := CastNode(A, CT); R^.R := CastNode(B, CT);
      R^.Aux := CC; R^.Aux2 := OKOf(CT);
    End
    Else
    Begin
      R := NewNode(N_BIN, CT);
      R^.L := CastNode(A, CT); R^.R := CastNode(B, CT);
      R^.Aux := Op; R^.Aux2 := OKOf(CT);
    End;
  End;
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  { repli des constantes }
  If ConstEval(R, R^.IV) Then R^.IsConst := True
  Else If (R^.Op = N_BIN) And IsFloat(CT) And (R^.L^.Op = N_FLT) And (R^.R^.Op = N_FLT) And ConstEvalF(R, R^.DV) Then
  Begin
    R^.Op := N_FLT;
    If Unqual(CT)^.Kind = TY_FLOAT Then If (R^.DV < 3.4E38) And (R^.DV > -3.4E38) Then R^.DV := Single(R^.DV);
  End;
  If R^.IsConst And Not IsFloat(R^.Ty) Then
  Begin
    R^.Op := N_INT;
    R^.L := Nil; R^.R := Nil;
  End;
  BuildBinary := R;
End;

Function BuildLogic(K : LongInt; A, B : PNode; Ref : PNode) : PNode;
Var R, Ov : PNode; V : Int64;
Begin
  If ClassOf(A^.Ty) <> Nil Then
  Begin
    A^.Next := Nil; B^.Next := Nil;
    Ov := TryOperator(OperName(K), A, B, Ref);
    If Ov <> Nil Then Begin BuildLogic := Ov; Exit; End;
  End;
  If K = T_ANDAND Then R := NewNode(N_LAND, TyBool) Else R := NewNode(N_LOR, TyBool);
  R^.L := ToBool(A);
  R^.R := ToBool(B);
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  If ConstEval(R, V) Then
  Begin
    R := IntNode(V, TyBool);
  End;
  BuildLogic := R;
End;

Function CheckModifiable(N : PNode) : Boolean;
Begin
  CheckModifiable := True;
  If N^.Ty^.Kind = TY_ERR Then Exit;
  If Not N^.Lv Then
  Begin
    ErrN(N, 'affectation d''une valeur qui n''est pas une variable');
    CheckModifiable := False;
  End
  Else If N^.Ty^.Cnst Then
  Begin
    ErrN(N, 'modification d''un objet constant');
    CheckModifiable := False;
  End;
End;

Function BuildAssign(K : LongInt; A, B : PNode; Ref : PNode) : PNode;
Var R, Ov : PNode; Op : LongInt; TA, CT : PType; Bin : PNode;
Begin
  BuildAssign := ErrNode;
  If (A^.Ty^.Kind = TY_ERR) Then Exit;
  If (ClassOf(A^.Ty) <> Nil) Or ((K <> T_ASSIGN) And NeedsOverload(A)) Or (NeedsOverload(B) And (ClassOf(B^.Ty) <> Nil) And (ClassOf(A^.Ty) <> Nil)) Then
  Begin
    A^.Next := Nil; B^.Next := Nil;
    If ClassOf(A^.Ty) <> Nil Then
    Begin
      Ov := TryOperator(OperName(K), A, B, Ref);
      If Ov <> Nil Then Begin BuildAssign := Ov; Exit; End;
      If PatternMode = 0 Then ErrN(Ref, 'aucun op' + #130 + 'rateur ' + TokName(K) + ' pour ' + TypeStr(A^.Ty) + ' et ' + TypeStr(B^.Ty));
      Exit;
    End;
    If NeedsOverload(A) Then
    Begin
      Ov := TryOperator(OperName(K), A, B, Ref);
      If Ov <> Nil Then Begin BuildAssign := Ov; Exit; End;
    End;
  End;
  If A^.Ty^.Kind = TY_DEP Then Begin BuildAssign := A; Exit; End;
  CheckModifiable(A);
  TA := Unqual(A^.Ty);
  If TA^.Kind = TY_ARRAY Then Begin ErrN(Ref, 'affectation d''un tableau'); Exit; End;
  If K = T_ASSIGN Then
  Begin
    R := NewNode(N_ASSIGN, A^.Ty);
    R^.L := A;
    R^.R := ConvertTo(B, TA, False);
    R^.Lv := True;
    R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
    BuildAssign := R;
    Exit;
  End;
  Case K Of
    T_ADDA : Op := T_PLUS; T_SUBA : Op := T_MINUS; T_MULA : Op := T_STAR; T_DIVA : Op := T_SLASH;
    T_MODA : Op := T_PCT; T_ANDA : Op := T_AMP; T_ORA : Op := T_BAR; T_XORA : Op := T_CARET;
    T_SHLA : Op := T_SHL; T_SHRA : Op := T_SHR;
  Else Op := T_PLUS;
  End;
  { calcul a part puis conversion vers le type de A }
  R := NewNode(N_OPASSIGN, A^.Ty);
  R^.L := A;
  R^.Lv := True;
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  { un noeud de lecture de A pour construire l'operation }
  Bin := BuildBinary(Op, NewNode(N_SLOT, A^.Ty), B, Ref);
  If Bin^.Ty^.Kind = TY_ERR Then Exit;
  R^.R := Bin;
  BuildAssign := R;
End;

Function BuildIncDec(Inc_, Post : Boolean; A : PNode; Ref : PNode) : PNode;
Var R, Ov, Z : PNode; T : PType; K : LongInt;
Begin
  BuildIncDec := ErrNode;
  If Inc_ Then K := T_INC Else K := T_DEC;
  If NeedsOverload(A) Then
  Begin
    A^.Next := Nil;
    If Post Then
    Begin
      Z := IntNode(0, TyInt);
      Ov := TryOperator(OperName(K), A, Z, Ref);
    End
    Else Ov := TryOperator(OperName(K), A, Nil, Ref);
    If Ov <> Nil Then Begin BuildIncDec := Ov; Exit; End;
    If ClassOf(A^.Ty) <> Nil Then
    Begin
      ErrN(Ref, 'aucun op' + #130 + 'rateur ' + TokName(K) + ' pour ' + TypeStr(A^.Ty));
      Exit;
    End;
  End;
  If A^.Ty^.Kind = TY_DEP Then Begin BuildIncDec := A; Exit; End;
  CheckModifiable(A);
  T := Unqual(A^.Ty);
  R := NewNode(N_INCDEC, A^.Ty);
  R^.L := A;
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  If T^.Kind = TY_PTR Then
  Begin
    R^.Aux := TypeSize(T^.Base);
    If R^.Aux <= 0 Then R^.Aux := 1;
  End
  Else If IsArith(T) Or (T^.Kind = TY_ENUM) Then R^.Aux := 1
  Else Begin ErrN(Ref, TokName(K) + ' impossible sur ' + TypeStr(T)); Exit; End;
  If Not Inc_ Then R^.Aux := -R^.Aux;
  If Post Then R^.Aux2 := 1 Else R^.Lv := True;
  BuildIncDec := R;
End;

Function BuildUnary(K : LongInt; A : PNode; Ref : PNode) : PNode;
Var R, Ov : PNode; T : PType; V : Int64; D : Double;
Begin
  BuildUnary := ErrNode;
  If (A^.Ty^.Kind = TY_ERR) And Not ((A^.Op = N_OVL) And (K = T_AMP)) Then Exit;
  If NeedsOverload(A) And (K <> T_AMP) Then
  Begin
    A^.Next := Nil;
    Ov := TryOperator(OperName(K), A, Nil, Ref);
    If Ov <> Nil Then Begin BuildUnary := Ov; Exit; End;
    A := ClassToScalar(A);
    If ClassOf(A^.Ty) <> Nil Then
    Begin
      ErrN(Ref, 'aucun op' + #130 + 'rateur ' + TokName(K) + ' pour ' + TypeStr(A^.Ty));
      Exit;
    End;
  End;
  If A^.Ty^.Kind = TY_DEP Then Begin BuildUnary := A; Exit; End;
  Case K Of
    T_STAR :
      Begin
        If NoChecks Or Not G.Checks Then BuildUnary := MakeDeref(A)
        Else
        Begin
          R := MakeDeref(A);
          If R^.Op = N_DEREF Then R^.Aux := 1;   { controle du pointeur nul }
          BuildUnary := R;
        End;
      End;
    T_AMP :
      Begin
        If A^.Op = N_OVL Then
        Begin
          R := NewNode(N_OVL, TyErr);
          R^ := A^;
          R^.Aux3 := 1;
          BuildUnary := R;
          Exit;
        End;
        If A^.Op = N_FUNCADDR Then Begin BuildUnary := A; Exit; End;
        If (A^.Op = N_VAR) And (A^.Sym <> Nil) And (A^.Sym^.Kind = SK_FUNC) Then
        Begin
          R := NewNode(N_FUNCADDR, PtrTo(A^.Sym^.Ty));
          R^.Sym := A^.Sym;
          BuildUnary := R;
          Exit;
        End;
        If Not A^.Lv Then
        Begin
          ErrN(Ref, 'adresse d''une valeur temporaire');
          Exit;
        End;
        BuildUnary := MakeAddr(A);
      End;
    T_PLUS, T_MINUS :
      Begin
        A := Decay(A);
        T := Unqual(A^.Ty);
        If (K = T_PLUS) And (T^.Kind = TY_PTR) Then Begin BuildUnary := A; Exit; End;
        If Not (IsArith(T) Or (T^.Kind = TY_ENUM) And Not ScopedEnum(T)) Then
        Begin
          ErrN(Ref, 'op' + #130 + 'rateur ' + TokName(K) + ' impossible sur ' + TypeStr(T));
          Exit;
        End;
        T := PromotedType(T);
        A := CastNode(A, T);
        If K = T_PLUS Then Begin BuildUnary := A; Exit; End;
        If A^.Op = N_FLT Then
        Begin
          R := NewNode(N_FLT, T); R^.DV := -A^.DV;
          BuildUnary := R;
          Exit;
        End;
        R := NewNode(N_NEG, T);
        R^.L := A; R^.Aux2 := OKOf(T);
        If ConstEval(R, V) Then R := IntNode(V, T);
        BuildUnary := R;
      End;
    T_TILDE :
      Begin
        T := Unqual(A^.Ty);
        If Not (IsIntegral(T) Or (T^.Kind = TY_ENUM) And Not ScopedEnum(T)) Then
        Begin
          ErrN(Ref, 'op' + #130 + 'rateur ~ impossible sur ' + TypeStr(T));
          Exit;
        End;
        T := PromotedType(T);
        R := NewNode(N_BITNOT, T);
        R^.L := CastNode(A, T); R^.Aux2 := OKOf(T);
        If ConstEval(R, V) Then R := IntNode(V, T);
        BuildUnary := R;
      End;
    T_NOT :
      Begin
        R := NewNode(N_NOT, TyBool);
        R^.L := ToBool(A);
        If ConstEval(R, V) Then R := IntNode(V, TyBool);
        BuildUnary := R;
      End;
  End;
End;

{ ---------------- conditionnelle ---------------- }

Function BuildCond(C, A, B : PNode; Ref : PNode) : PNode;
Var R : PNode; TA, TB, T : PType; V : Int64;
Begin
  R := NewNode(N_COND, TyErr);
  R^.X := ToBool(C);
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  TA := A^.Ty; TB := B^.Ty;
  If (Unqual(TA)^.Kind = TY_VOID) Or (Unqual(TB)^.Kind = TY_VOID) Then
  Begin
    R^.Ty := TyVoid;
    R^.L := A; R^.R := B;
    BuildCond := R;
    Exit;
  End;
  If A^.Lv And B^.Lv And SameType(TA, TB) Then
  Begin
    R^.Ty := TA; R^.Lv := True;
    R^.L := A; R^.R := B;
    BuildCond := R;
    Exit;
  End;
  If (ClassOf(TA) <> Nil) Or (ClassOf(TB) <> Nil) Then
  Begin
    If SameUnq(TA, TB) Then T := Unqual(TA)
    Else If (ClassOf(TA) <> Nil) And (ImplicitRank(B, Unqual(TA)) >= 0) Then T := Unqual(TA)
    Else If (ClassOf(TB) <> Nil) And (ImplicitRank(A, Unqual(TB)) >= 0) Then T := Unqual(TB)
    Else Begin ErrN(Ref, 'types incompatibles dans ?: (' + TypeStr(TA) + ', ' + TypeStr(TB) + ')'); T := TyErr; End;
    R^.Ty := T;
    R^.L := ConvertTo(A, T, False);
    R^.R := ConvertTo(B, T, False);
    { les branches de classe sont materialisees dans un temporaire commun }
    R^.Op := N_CONDOP;
    BuildCond := R;
    Exit;
  End;
  A := Decay(A); B := Decay(B);
  TA := Unqual(A^.Ty); TB := Unqual(B^.Ty);
  If (IsArith(TA) Or (TA^.Kind = TY_ENUM)) And (IsArith(TB) Or (TB^.Kind = TY_ENUM)) Then
  Begin
    If SameUnq(TA, TB) Then T := TA Else T := CommonType(TA, TB);
  End
  Else If (TA^.Kind = TY_PTR) And (TB^.Kind = TY_PTR) Then
  Begin
    If SameUnq(TA, TB) Then T := TA
    Else If IsBaseOf(TA^.Base, TB^.Base) Then T := TA
    Else If IsBaseOf(TB^.Base, TA^.Base) Then T := TB
    Else If Unqual(TA^.Base)^.Kind = TY_VOID Then T := TA
    Else If Unqual(TB^.Base)^.Kind = TY_VOID Then T := TB
    Else If SameUnq(TA^.Base, TB^.Base) Then T := PtrTo(Qualify(TA^.Base, TB^.Base^.Cnst, False))
    Else T := TA;
  End
  Else If (TA^.Kind = TY_PTR) Then T := TA
  Else If (TB^.Kind = TY_PTR) Then T := TB
  Else If SameUnq(TA, TB) Then T := TA
  Else
  Begin
    If (TA^.Kind <> TY_ERR) And (TB^.Kind <> TY_ERR) Then
      ErrN(Ref, 'types incompatibles dans ?: (' + TypeStr(TA) + ', ' + TypeStr(TB) + ')');
    T := TyErr;
  End;
  R^.Ty := T;
  R^.L := ConvertTo(A, T, False);
  R^.R := ConvertTo(B, T, False);
  If ConstEval(R, V) And Not IsFloat(T) Then
  Begin
    R^.IV := V;
    R^.IsConst := True;
  End;
  BuildCond := R;
End;

{ ---------------- conversions explicites ---------------- }

Function DynCastNode(N : PNode; T : PType; Ref : PNode) : PNode;
Var R : PNode; TT, ST : PType; IsRefT : Boolean;
Begin
  IsRefT := IsRef(T);
  TT := T;
  If IsRefT Then TT := T^.Base Else TT := Unqual(T)^.Base;
  If IsRefT Then ST := N^.Ty Else ST := Unqual(Decay(N)^.Ty)^.Base;
  If (ClassOf(TT) = Nil) And Not (IsVoid(TT) And Not IsRefT) Then
  Begin
    ErrN(Ref, 'dynamic_cast vers un type qui n''est pas une classe');
    DynCastNode := ErrNode;
    Exit;
  End;
  If (ST = Nil) Or (ClassOf(ST) = Nil) Then
  Begin
    ErrN(Ref, 'dynamic_cast d''une expression qui n''est pas une classe');
    DynCastNode := ErrNode;
    Exit;
  End;
  { vers une base : conversion ordinaire }
  If IsBaseOf(TT, ST) Then
  Begin
    DynCastNode := ConvertTo(N, T, True);
    Exit;
  End;
  EnsureComplete(ST);
  If Not ClassOf(ST)^.Poly Then
  Begin
    ErrN(Ref, 'dynamic_cast d''une classe non polymorphe (' + TypeStr(ST) + ')');
    DynCastNode := ErrNode;
    Exit;
  End;
  R := NewNode(N_DYNCAST, T);
  If IsRefT Then
  Begin
    R^.L := MakeAddr(N);
    R^.Aux := 1;
    R^.Ty := NoRef(T);
    R^.Lv := True;
  End
  Else R^.L := Decay(N);
  R^.X := NewNode(N_TYPE, TT);
  DynCastNode := R;
End;

Function ExplicitCast(N : PNode; T : PType; Kind : LongInt; Ref : PNode) : PNode;
Var TU, NT : PType; R : PNode;
Begin
  { Kind : 0 C ou fonctionnel, 1 static_cast, 2 const_cast, 3 reinterpret_cast }
  ExplicitCast := N;
  If (N^.Op = N_OVL) And (T^.Kind <> TY_ERR) Then N := ResolveFuncAddr(N, T);
  If (T^.Kind = TY_ERR) Or (N^.Ty^.Kind = TY_ERR) Then Begin ExplicitCast := ErrNode; Exit; End;
  If (T^.Kind = TY_DEP) Or (N^.Ty^.Kind = TY_DEP) Or IsDependent(T) Then
  Begin
    R := NewNode(N_CAST, T); R^.L := N;
    ExplicitCast := R;
    Exit;
  End;
  If N^.Op = N_OVL Then Begin ExplicitCast := ResolveFuncAddr(N, T); Exit; End;
  TU := Unqual(NoRef(T));
  If IsRef(T) Then
  Begin
    { (T&)x : meme objet vu autrement }
    NT := NoRef(N^.Ty);
    If (ClassOf(NT) <> Nil) And (ClassOf(TU) <> Nil) And (IsBaseOf(TU, NT) Or IsBaseOf(NT, TU)) Then
    Begin
      R := MakeDeref(ConvertTo(MakeAddr(N), PtrTo(T^.Base), True));
      If T^.Kind = TY_RREF Then R^.Xv := True;
      ExplicitCast := R;
      Exit;
    End;
    If SameUnq(NT, TU) Then
    Begin
      If N^.Lv Then
      Begin
        R := NewNode(N_CAST, T^.Base);
        R^.L := N;
        R^.Lv := True;
        R^.Aux3 := 1;            { meme objet }
        If T^.Kind = TY_RREF Then R^.Xv := True;
        ExplicitCast := R;
      End
      Else ExplicitCast := N;
      Exit;
    End;
    If N^.Lv Then
    Begin
      R := MakeDeref(CastNode(MakeAddr(N), PtrTo(T^.Base)));
      If T^.Kind = TY_RREF Then R^.Xv := True;
      ExplicitCast := R;
      Exit;
    End;
    ExplicitCast := ConvertTo(N, T, True);
    Exit;
  End;
  If TU^.Kind = TY_VOID Then Begin ExplicitCast := CastNode(N, TyVoid); Exit; End;
  If (TU^.Kind = TY_CLASS) Then
  Begin
    R := N;
    R^.Next := Nil;
    If SameUnq(N^.Ty, TU) And Not N^.Lv Then Begin ExplicitCast := N; Exit; End;
    ExplicitCast := ConstructClass(TU, R, False, Ref);
    Exit;
  End;
  N := Decay(N);
  NT := Unqual(N^.Ty);
  If ClassOf(NT) <> Nil Then Begin ExplicitCast := ConvertTo(N, TU, True); Exit; End;
  If (TU^.Kind = TY_PTR) And (NT^.Kind = TY_PTR) Then
  Begin
    If (ClassOf(TU^.Base) <> Nil) And (ClassOf(NT^.Base) <> Nil) And (Kind <> 3) And
      (IsBaseOf(TU^.Base, NT^.Base) Or IsBaseOf(NT^.Base, TU^.Base)) Then
    Begin
      ExplicitCast := ConvertTo(N, TU, True);
      Exit;
    End;
    ExplicitCast := CastNode(N, TU);
    Exit;
  End;
  If (TU^.Kind = TY_PTR) Or (NT^.Kind = TY_PTR) Or (TU^.Kind = TY_ENUM) Or (NT^.Kind = TY_ENUM) Or
    IsArith(TU) And IsArith(NT) Or (NT^.Kind = TY_NULLPTR) Then
  Begin
    ExplicitCast := CastNode(N, TU);
    Exit;
  End;
  ExplicitCast := ConvertTo(N, TU, True);
End;

{ ---------------- expressions primaires ---------------- }

Function ParseUnary : PNode; Forward;
Function ParseLambda : PNode; Forward;
Function ParsePostfixOn(N : PNode) : PNode; Forward;

{ ensemble de candidats -> noeud N_OVL (ou appel direct) }
Function OvlNode(S : PSym; Obj : PNode; Qual : Boolean) : PNode;
Var N : PNode;
Begin
  N := NewNode(N_OVL, TyErr);
  N^.Sym := S;
  N^.L := Obj;
  N^.Qual := Qual;
  OvlNode := N;
End;

{ un nom trouve -> noeud }
Function NameNode(S : PSym; Obj : PNode; Qual : Boolean; Ref : LongInt) : PNode;
Var R, O : PNode; F : PSym; Owner : PType; V : Int64; St : TParseState;
Begin
  F := ResolveAlias(S);
  NameNode := ErrNode;
  If F = Nil Then Exit;
  Case F^.Kind Of
    SK_VAR :
      Begin
        If (F^.Stor = ST_LOCAL) Or (F^.Stor = ST_REFSLOT) Then
          If (F^.Lev <> 0) And (F^.Lev <> G.Level) Then
          Begin
            If CaptureDepth > 0 Then
            Begin
              R := CaptureVar(F);
              If R <> Nil Then Begin NameNode := R; Exit; End;
            End;
            Err('variable locale d''une autre fonction : ' + NameOf(F^.Name) + ' (capture absente ?)');
            Exit;
          End;
        { membre statique d'une instance : place au premier usage }
        If (F^.Flags And SF_MEMBER <> 0) And (F^.Link = 0) And (PatternMode = 0) And (NoEmit = 0) Then
        Begin
          If TypeSize(F^.Ty) > 0 Then GlobalStorage(F);
        End;
        NameNode := VarNode(F);
      End;
    SK_FIELD :
      Begin
        If Obj = Nil Then
        Begin
          Owner := Nil;
          If F^.Scope <> Nil Then Owner := F^.Scope^.Cls;
          If (F^.Stor = ST_NONE) And (F^.Alias <> Nil) And (F^.Alias^.Scope <> Nil) Then Owner := F^.Alias^.Scope^.Cls;
          Obj := ImplicitObject(Owner, PatternMode > 0);
          If Obj = Nil Then
          Begin
            { sizeof(X::champ), decltype : un objet fictif }
            If (NoEmit > 0) Or (PatternMode > 0) Then
            Begin
              R := NewNode(N_VAR, NoRef(F^.Ty));
              R^.Lv := True;
              NameNode := R;
            End;
            Exit;
          End;
        End;
        NameNode := FieldNode(Obj, F);
      End;
    SK_ECONST :
      Begin
        If (F^.Flags And SF_TEMPLINST <> 0) Then
        Begin
          { parametre non-type dependant }
          R := NewNode(N_INT, TyDep);
          R^.Sym := F;
          NameNode := R;
          Exit;
        End;
        R := IntNode(F^.CVal, F^.Ty);
        NameNode := R;
      End;
    SK_FUNC, SK_TEMPLATE :
      Begin
        If (F^.Kind = SK_TEMPLATE) And F^.Tmpl^.IsClass Then
        Begin
          Err(NameOf(F^.Name) + ' est un template de classe');
          Exit;
        End;
        { membre : l'objet est implicite si absent }
        If (Obj = Nil) And (F^.Flags And SF_MEMBER <> 0) Then
        Begin
          Owner := Nil;
          If F^.Scope <> Nil Then Owner := F^.Scope^.Cls;
          If F^.Kind = SK_TEMPLATE Then
          Begin
            If (F^.Tmpl^.Scope <> Nil) And (F^.Tmpl^.Scope^.Kind = SC_CLASS) Then Owner := F^.Tmpl^.Scope^.Cls;
          End;
          Obj := ImplicitObject(Owner, True);
        End;
        NameNode := OvlNode(S, Obj, Qual);
      End;
  Else
    Err(NameOf(F^.Name) + ' n''est pas une valeur');
  End;
End;

{ type nomme suivi de ( ou < : construction / conversion fonctionnelle }
Function FunctionalCast(T : PType) : PNode;
Var Args, R : PNode; Ref : PNode; Brace : Boolean;
Begin
  Ref := NewNode(N_EMPTY, T);
  Brace := TK = T_LBRC;
  If Brace Then Begin Next; Args := ParseArgList(T_RBRC); End
  Else Begin Next; Args := ParseArgList(T_RPAR); End;
  If (T^.Kind = TY_DEP) Or IsDependent(T) Then
  Begin
    R := NewNode(N_CONSTRUCT, T);
    FunctionalCast := R;
    Exit;
  End;
  If ClassOf(T) <> Nil Then
  Begin
    FunctionalCast := ConstructClass(T, Args, Brace, Ref);
    Exit;
  End;
  If Args = Nil Then
  Begin
    { T() : valeur nulle }
    If IsFloat(T) Then Begin R := NewNode(N_FLT, T); R^.DV := 0; FunctionalCast := R; End
    Else FunctionalCast := IntNode(0, Unqual(T));
    Exit;
  End;
  If Args^.Next <> Nil Then
  Begin
    ErrN(Ref, 'trop de valeurs pour ' + TypeStr(T));
    FunctionalCast := ErrNode;
    Exit;
  End;
  If Brace Then FunctionalCast := ConvertTo(Args, T, False)
  Else FunctionalCast := ExplicitCast(Args, T, 0, Ref);
End;

Function ParseSizeofType : PType;
Begin
  ParseSizeofType := ParseTypeId;
End;

{ new T, new T(args), new T[n], new (place) T }
Function ParseNew(Global : Boolean) : PNode;
Var R, Place, Cnt, Args : PNode; T : PType; Brace : Boolean; DS : TDeclSpec; DN : TDeclName;
Begin
  R := NewNode(N_NEW, TyErr);
  Next;
  Place := Nil;
  If TK = T_LPAR Then
  Begin
    { placement ou (type) }
    Next;
    If StartsType Then
    Begin
      T := ParseTypeId;
      Expect(T_RPAR);
    End
    Else
    Begin
      Place := ParseExpr;
      Expect(T_RPAR);
      If TK = T_LPAR Then Begin Next; T := ParseTypeId; Expect(T_RPAR); End
      Else
      Begin
        If Not ParseDeclSpec(DS, False) Then Begin Err('type attendu apr' + #138 + 's new'); T := TyErr; End
        Else
        Begin
          T := DS.Ty;
          While (TK = T_STAR) Do Begin Next; T := PtrTo(T); End;
        End;
      End;
    End;
  End
  Else
  Begin
    If Not ParseDeclSpec(DS, False) Then Begin Err('type attendu apr' + #138 + 's new'); T := TyErr; End
    Else
    Begin
      T := DS.Ty;
      While (TK = T_STAR) Or (TK = K_CONST) Do
      Begin
        If TK = T_STAR Then T := PtrTo(T) Else T := ConstOf(T);
        Next;
      End;
    End;
  End;
  Cnt := Nil;
  If TK = T_LBRK Then
  Begin
    Next;
    Cnt := ParseExpr;
    Expect(T_RBRK);
    { dimensions suivantes constantes }
    While TK = T_LBRK Do
    Begin
      Next;
      T := ArrayOf(T, ParseConstInt);
      Expect(T_RBRK);
    End;
    { new T[n][m] : T[m] est l'element }
  End;
  Args := Nil;
  Brace := False;
  R^.Aux3 := 0;
  If TK = T_LPAR Then
  Begin
    Next;
    Args := ParseArgList(T_RPAR);
    R^.Aux3 := 1;               { initialisation explicite (valeur) }
  End
  Else If TK = T_LBRC Then
  Begin
    Next;
    Args := ParseArgList(T_RBRC);
    Brace := True;
    R^.Aux3 := 1;
  End;
  If (T^.Kind = TY_AUTO) And (Args <> Nil) Then T := Unqual(NoRef(Decay(Args)^.Ty));
  R^.X := NewNode(N_TYPE, T);
  R^.L := Place;
  R^.R := Cnt;
  If Global Then R^.Aux2 := 1;
  If PatternMode > 0 Then Begin R^.Ty := PtrTo(T); ParseNew := R; Exit; End;
  If Unqual(T)^.Kind = TY_CLASS Then EnsureComplete(T);
  If Cnt <> Nil Then
  Begin
    R^.R := ConvertTo(Cnt, TyUInt, False);
    R^.Aux := 1;
    R^.Ty := PtrTo(T);
    If (ClassOf(T) <> Nil) Then
    Begin
      If Args <> Nil Then
      Begin
        If Brace Then
        Begin
          R^.Args := Args;      { valeurs des premiers elements }
        End
        Else Err('new[] avec des arguments de constructeur');
      End;
      { constructeur par defaut de chaque element }
      R^.Sym := Nil;
      If Not ClassOf(T)^.TrivCtor Or ClassOf(T)^.Poly Then
      Begin
        If ResolveOverload(CtorsOf(T), Nil, Nil, Nil, R^.Sym, False) = False Then
          Err('pas de constructeur par d' + #130 + 'faut pour ' + TypeStr(T));
      End;
    End
    Else If Args <> Nil Then R^.Args := Args;
    ParseNew := R;
    Exit;
  End;
  R^.Ty := PtrTo(T);
  If ClassOf(T) <> Nil Then
  Begin
    If Brace Then R^.Args := ConstructClass(T, Args, True, R)
    Else If (Args = Nil) And (R^.Aux3 = 0) And ClassOf(T)^.TrivCtor Then R^.Args := Nil
    Else R^.Args := ConstructClass(T, Args, False, R);
    If (R^.Args <> Nil) And (R^.Args^.Ty^.Kind = TY_ERR) Then R^.Args := Nil;
  End
  Else If Args <> Nil Then
  Begin
    If Args^.Next <> Nil Then Err('trop de valeurs pour new ' + TypeStr(T));
    R^.Args := ConvertTo(Args, Unqual(T), False);
  End
  Else If R^.Aux3 = 1 Then R^.Args := ConvertTo(IntNode(0, TyInt), Unqual(T), True);
  ParseNew := R;
End;

Function ParseDelete(Global : Boolean) : PNode;
Var R, A : PNode; T : PType;
Begin
  Next;
  R := NewNode(N_DELETE, TyVoid);
  If (TK = T_LBRK) And (TKAt(1) = T_RBRK) Then Begin Next; Next; R^.Aux := 1; End;
  A := Decay(ParseUnary);
  If ClassOf(A^.Ty) <> Nil Then A := ClassToScalar(A);
  T := Unqual(A^.Ty);
  If (T^.Kind <> TY_PTR) And (T^.Kind <> TY_ERR) And (T^.Kind <> TY_DEP) Then
    ErrN(A, 'delete d''une expression qui n''est pas un pointeur');
  If (T^.Kind = TY_PTR) Then EnsureComplete(T^.Base);
  R^.L := A;
  ParseDelete := R;
End;

Function ParseCastKw : PNode;
Var K : LongInt; T : PType; N : PNode; Ref : PNode;
Begin
  K := TK;
  Ref := NewNode(N_EMPTY, TyVoid);
  Next;
  Expect(T_LT);
  T := ParseTypeId;
  ExpectGT;
  Expect(T_LPAR);
  N := ParseExpr;
  Expect(T_RPAR);
  Case K Of
    K_DYNAMIC_CAST : ParseCastKw := DynCastNode(N, T, Ref);
    K_STATIC_CAST : ParseCastKw := ExplicitCast(N, T, 1, Ref);
    K_CONST_CAST : ParseCastKw := ExplicitCast(N, T, 2, Ref);
  Else ParseCastKw := ExplicitCast(N, T, 3, Ref);
  End;
End;

Function TypeIdNode(T : PType; Obj : PNode) : PNode;
Var R : PNode; TI : PSym;
Begin
  TI := ResolveAlias(LookupInNs(StdScope, NmTypeInfo, 0));
  R := NewNode(N_TYPEID, TyErr);
  If (TI <> Nil) And (TI^.Ty <> Nil) Then R^.Ty := ConstOf(TI^.Ty)
  Else Err('typeid demande <typeinfo>');
  R^.Lv := True;
  R^.X := NewNode(N_TYPE, Unqual(NoRef(T)));
  If (Obj <> Nil) And (ClassOf(Obj^.Ty) <> Nil) And ClassOf(Obj^.Ty)^.Poly Then
  Begin
    R^.L := MakeAddr(Obj);
    If Obj^.Op = N_DEREF Then R^.Aux := 1;
  End;
  TypeIdNode := R;
End;

{ __builtin_va_start(ap), __builtin_va_arg(ap, T), __builtin_offsetof(T, m) }
Function ParseBuiltin(Name : LongInt) : PNode;
Var R, A : PNode; T : PType; S : String; F : PSym; C : PClassInfo; Ofs, NA : LongInt;
Begin
  S := NameOf(Name);
  Next;
  Expect(T_LPAR);
  If S = '__builtin_va_start' Then
  Begin
    A := ParseAssign;
    If Accept(T_COMMA) Then ParseAssign;
    Expect(T_RPAR);
    R := NewNode(N_BUILTIN, TyVoid);
    R^.Aux := 1;
    R^.L := A;
    If (G.VaSlot = 0) And (PatternMode = 0) Then Err('va_start dans une fonction sans ...');
    ParseBuiltin := R;
    Exit;
  End;
  If S = '__builtin_va_arg' Then
  Begin
    A := ParseAssign;
    Expect(T_COMMA);
    T := ParseTypeId;
    Expect(T_RPAR);
    R := NewNode(N_VAARG, T);
    R^.L := A;
    R^.Lv := True;
    ParseBuiltin := R;
    Exit;
  End;
  If S = '__builtin_offsetof' Then
  Begin
    T := ParseTypeId;
    Expect(T_COMMA);
    Ofs := 0;
    If TK = T_ID Then
    Begin
      F := LookupInClass(T, TN);
      If (F <> Nil) And (F^.Kind = SK_FIELD) Then
      Begin
        Ofs := F^.Ofs;
        If (F^.Scope <> Nil) And (F^.Scope^.Cls <> Nil) Then
          If BaseOffset(T, F^.Scope^.Cls, NA) Then Ofs := Ofs + NA;
      End
      Else Err('champ inconnu dans offsetof');
      Next;
    End;
    Expect(T_RPAR);
    ParseBuiltin := IntNode(Ofs, TySizeT);
    Exit;
  End;
  If (S = '__builtin_setjmp') Or (S = '__builtin_longjmp') Then
  Begin
    A := Decay(ParseAssign);
    R := NewNode(N_BUILTIN, TyInt);
    R^.L := A;
    If S = '__builtin_setjmp' Then R^.Aux := 2
    Else
    Begin
      R^.Aux := 3;
      R^.Ty := TyVoid;
      Expect(T_COMMA);
      R^.R := ConvertTo(ParseAssign, TyInt, False);
    End;
    Expect(T_RPAR);
    ParseBuiltin := R;
    Exit;
  End;
  { __builtin_expect(x, v) et autres : premier argument }
  A := ParseAssign;
  While Accept(T_COMMA) Do ParseAssign;
  Expect(T_RPAR);
  ParseBuiltin := A;
End;

Function IsBuiltinName(N : LongInt) : Boolean;
Var S : String;
Begin
  S := NameOf(N);
  IsBuiltinName := (Length(S) > 10) And (Copy(S, 1, 10) = '__builtin_');
End;

Function ParsePrimary : PNode;
Var N, R, Obj : PNode; S, F : PSym; T : PType; Sc : PScope; Gl, Q : Boolean; Name, NA, I, Save : LongInt;
    A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64; TA : PInst;
    DN : TDeclName; Ref : PNode; PDS : TDeclSpec;
Begin
  ParsePrimary := ErrNode;
  Case TK Of
    T_INT :
      Begin
        N := IntNode(IntPool^[TN], IntLitType(TokF^[TP]));
        Next;
        ParsePrimary := N;
      End;
    T_FLT :
      Begin
        Case (TokF^[TP] Shr 8) And 15 Of
          LT_FLOAT : T := TyFloat;
          LT_LDOUBLE : T := TyLDouble;
        Else T := TyDouble;
        End;
        N := NewNode(N_FLT, T);
        N^.DV := DblPool^[TN];
        Next;
        ParsePrimary := N;
      End;
    T_CHR :
      Begin
        Case (TokF^[TP] Shr 8) And 15 Of
          LT_MCHAR : T := TyInt;
          LT_WCHAR : T := TyWChar;
          LT_CHAR16 : T := TyChar16;
          LT_CHAR32 : T := TyChar32;
        Else T := TyChar;
        End;
        If T = TyChar Then
        Begin
          I := IntPool^[TN] And 255;
          If I > 127 Then I := I - 256;
          N := IntNode(I, T);
        End
        Else N := IntNode(IntPool^[TN], T);
        Next;
        ParsePrimary := N;
      End;
    T_STR :
      Begin
        N := StrNode(TN, ((TokF^[TP] Shr 8) And 15) = LT_WIDE);
        Next;
        ParsePrimary := N;
      End;
    K_TRUE : Begin Next; ParsePrimary := IntNode(1, TyBool); End;
    K_FALSE : Begin Next; ParsePrimary := IntNode(0, TyBool); End;
    K_NULLPTR : Begin Next; ParsePrimary := IntNode(0, TyNull); End;
    K_THIS :
      Begin
        Next;
        If (G.ThisSym = Nil) And (PatternMode = 0) And (NoEmit = 0) Then Err('this hors d''une fonction membre');
        If G.ThisSym = Nil Then Begin ParsePrimary := ErrNode; Exit; End;
        { lambda qui capture this : this de la classe englobante }
        F := CapturedThisField;
        If (F = Nil) And (CaptureDepth > 0) Then F := CaptureThis;
        If F <> Nil Then ParsePrimary := FieldNode(MakeDeref(ThisNode), F)
        Else ParsePrimary := ThisNode;
      End;
    T_LPAR :
      Begin
        Next;
        N := ParseExpr;
        Expect(T_RPAR);
        If N^.Op = N_OVL Then ParsePrimary := N
        Else
        Begin
          { (x) : pas une valeur nommee pour decltype ; garder lvalue }
          ParsePrimary := N;
        End;
      End;
    T_LBRK : ParsePrimary := ParseLambda;
    K_STATIC_CAST, K_DYNAMIC_CAST, K_CONST_CAST, K_REINTERPRET_CAST : ParsePrimary := ParseCastKw;
    K_TYPEID :
      Begin
        Next;
        Expect(T_LPAR);
        If StartsType Then
        Begin
          T := ParseTypeId;
          Expect(T_RPAR);
          ParsePrimary := TypeIdNode(T, Nil);
        End
        Else
        Begin
          N := ParseExpr;
          Expect(T_RPAR);
          ParsePrimary := TypeIdNode(N^.Ty, N);
        End;
      End;
    K_NOEXCEPT :
      Begin
        Next;
        Expect(T_LPAR);
        Inc(NoEmit);
        ParseExpr;
        Dec(NoEmit);
        Expect(T_RPAR);
        ParsePrimary := IntNode(0, TyBool);
      End;
    K_SIZEOF, K_ALIGNOF :
      Begin
        I := TK;
        Next;
        If TK = T_ELLIP Then
        Begin
          Next;
          Err('sizeof... non pris en charge');
          If TK = T_LPAR Then SkipBalanced;
          ParsePrimary := IntNode(0, TySizeT);
          Exit;
        End;
        Save := TP;
        T := Nil;
        If TK = T_LPAR Then
        Begin
          Next;
          If StartsType Then
          Begin
            T := ParseTypeId;
            Expect(T_RPAR);
          End
          Else TP := Save;
        End;
        If T = Nil Then
        Begin
          Inc(NoEmit);
          N := ParseUnary;
          Dec(NoEmit);
          T := N^.Ty;
          If (N^.Op = N_STR) Then T := N^.Ty;
        End;
        If (T^.Kind = TY_DEP) Or IsDependent(T) Then
        Begin
          ParsePrimary := IntNode(4, TySizeT);
          If PatternMode > 0 Then ParsePrimary := NewNode(N_INT, TyDep);
          Exit;
        End;
        If I = K_ALIGNOF Then ParsePrimary := IntNode(TypeAlign(T), TySizeT)
        Else
        Begin
          T := NoRef(T);
          If (Unqual(T)^.Kind = TY_CLASS) And Not IsComplete(T) Then Err('sizeof d''un type incomplet : ' + TypeStr(T));
          If Unqual(T)^.Kind = TY_FUNC Then Err('sizeof d''une fonction');
          ParsePrimary := IntNode(TypeSize(T), TySizeT);
        End;
      End;
    K_NEW : ParsePrimary := ParseNew(False);
    K_DELETE : ParsePrimary := ParseDelete(False);
    K_OPERATOR :
      Begin
        { operator+(a, b) : appel direct }
        Next;
        FillChar(DN, SizeOf(DN), 0);
        ParseOperatorName(DN);
        S := Lookup(DN.Name);
        If S = Nil Then Begin Err('op' + #130 + 'rateur inconnu : ' + NameOf(DN.Name)); Exit; End;
        ParsePrimary := NameNode(S, Nil, False, 0);
      End;
    T_TILDE :
      Begin
        Err('expression attendue');
        Next;
      End;
    K_VOID, K_BOOL, K_CHAR, K_WCHAR, K_CHAR16, K_CHAR32, K_SHORT, K_INT, K_LONG, K_FLOAT, K_DOUBLE,
    K_SIGNED, K_UNSIGNED, K_INT64, K_TYPENAME, K_DECLTYPE :
      Begin
        { type simple (sans declarateur) suivi d une parenthese ou d une accolade }
        FillChar(PDS, SizeOf(PDS), 0);
        If ParseDeclSpec(PDS, False) Then ;
        T := PDS.Ty;
        If T = Nil Then T := TyInt;
        If (TK = T_LPAR) Or (TK = T_LBRC) Then ParsePrimary := FunctionalCast(T)
        Else Err('( attendue apr' + #138 + 's le type ' + TypeStr(T));
      End;
    T_ID, T_SCOPE :
      Begin
        If (TK = T_ID) And IsBuiltinName(TN) And (TKAt(1) = T_LPAR) Then
        Begin
          ParsePrimary := ParseBuiltin(TN);
          Exit;
        End;
        If (TK = T_SCOPE) And ((TKAt(1) = K_NEW) Or (TKAt(1) = K_DELETE)) Then
        Begin
          Next;
          If TK = K_NEW Then ParsePrimary := ParseNew(True) Else ParsePrimary := ParseDelete(True);
          Exit;
        End;
        { type nomme ? }
        If StartsType Then
        Begin
          Save := TP;
          If ParseNamedType(T, True) Then
          Begin
            If (TK = T_LPAR) Or (TK = T_LBRC) Then
            Begin
              ParsePrimary := FunctionalCast(T);
              Exit;
            End;
            If TK = T_SCOPE Then
            Begin
              { X<...>::membre : reprise par la qualification }
              TP := Save; HalfGT := -1;
            End
            Else
            Begin
              If PatternMode = 0 Then Err('expression attendue (type ' + TypeStr(T) + ')');
              ParsePrimary := ErrNode;
              Exit;
            End;
          End
          Else Begin TP := Save; HalfGT := -1; End;
        End;
        Q := ParseNestedQual(Sc, Gl);
        If Q And QualDep Then
        Begin
          { nom dependant (motif) }
          If TK = T_ID Then Next;
          If TK = T_TILDE Then Begin Next; Next; End;
          If (TK = T_LT) And (PatternMode > 0) Then SkipBalanced;
          ParsePrimary := NewNode(N_INT, TyDep);
          Exit;
        End;
        If TK = K_OPERATOR Then
        Begin
          Next;
          FillChar(DN, SizeOf(DN), 0);
          ParseOperatorName(DN);
          If Q Then S := LookupQual(Sc, DN.Name) Else S := Lookup(DN.Name);
          If S = Nil Then Begin Err('op' + #130 + 'rateur inconnu : ' + NameOf(DN.Name)); Exit; End;
          ParsePrimary := NameNode(S, Nil, Q, 0);
          Exit;
        End;
        If TK = T_TILDE Then
        Begin
          { X::~X : destructeur qualifie }
          Next;
          If TK = T_ID Then Next;
          If Q Then S := LookupQual(Sc, NmDtor) Else S := Nil;
          If S = Nil Then Begin Err('destructeur inconnu'); Exit; End;
          ParsePrimary := NameNode(S, Nil, True, 0);
          Exit;
        End;
        If TK <> T_ID Then Begin Err('nom attendu au lieu de ' + TokDesc); Exit; End;
        Name := TN;
        If Q Then S := LookupQual(Sc, Name) Else S := Lookup(Name);
        Ref := NewNode(N_EMPTY, TyVoid);
        Next;
        If S = Nil Then
        Begin
          If (PatternMode > 0) Or ((TK = T_LPAR) And (InstDepth > 0)) Then
          Begin
            { nom dependant (resolu par ADL a l'instanciation) }
            If TK = T_LT Then SkipBalanced;
            If (TK = T_LPAR) And (PatternMode = 0) Then
            Begin
              { appel par recherche dependante des arguments }
              Next;
              N := ParseArgList(T_RPAR);
              S := Nil;
              If N <> Nil Then NonMemberCands(S, Name, N, N^.Next);
              If S <> Nil Then
              Begin
                ParsePrimary := ParsePostfixOn(CallOverload(OvlNode(S, Nil, False), N));
                Exit;
              End;
            End;
            If PatternMode = 0 Then ErrorAt(Ref^.Ln, Ref^.Cl, 'nom inconnu : ' + NameOf(Name));
            ParsePrimary := NewNode(N_INT, TyDep);
            Exit;
          End;
          { appel : recherche dans les espaces de noms des arguments }
          If TK = T_LPAR Then
          Begin
            Next;
            N := ParseArgList(T_RPAR);
            S := Nil;
            If N <> Nil Then NonMemberCands(S, Name, N, N^.Next);
            If S <> Nil Then
            Begin
              ParsePrimary := ParsePostfixOn(CallOverload(OvlNode(S, Nil, False), N));
              Exit;
            End;
          End;
          ErrorAt(Ref^.Ln, Ref^.Cl, 'nom inconnu : ' + NameOf(Name));
          Exit;
        End;
        F := ResolveAlias(S);
        { f<args> }
        If (TK = T_LT) And (F <> Nil) And (F^.Kind = SK_TEMPLATE) And Not F^.Tmpl^.IsClass Then
        Begin
          Next;
          ParseTemplateArgs(F, NA, A, AV);
          New(TA);
          FillChar(TA^, SizeOf(TInst), 0);
          TA^.NA := NA;
          For I := 0 To NA - 1 Do Begin TA^.A[I] := A[I]; TA^.AV[I] := AV[I]; End;
          N := NameNode(S, Nil, Q, 0);
          N^.TA := TA;
          N^.Ln := Ref^.Ln; N^.Cl := Ref^.Cl;
          ParsePrimary := N;
          Exit;
        End;
        N := NameNode(S, Nil, Q, 0);
        N^.Ln := Ref^.Ln; N^.Cl := Ref^.Cl;
        ParsePrimary := N;
      End;
  Else
    Err('expression attendue au lieu de ' + TokDesc);
    If (TK <> T_SEMI) And (TK <> T_RBRC) And (TK <> T_RPAR) And (TK <> T_EOF) Then Next;
  End;
End;

{ ---------------- suffixes ---------------- }

Function MemberAccess(Obj : PNode; Arrow : Boolean; Ref : PNode) : PNode;
Var T : PType; S, F : PSym; N : PNode; Name, NA, I : LongInt; Sc : PScope; Gl, Q : Boolean;
    A : Array[0..MAX_TARGS - 1] Of PType; AV : Array[0..MAX_TARGS - 1] Of Int64; TA : PInst;
    DN : TDeclName; K : LongInt;
Begin
  MemberAccess := ErrNode;
  If Arrow Then
  Begin
    { operator-> des classes }
    K := 0;
    While (ClassOf(Obj^.Ty) <> Nil) And (K < 8) Do
    Begin
      Obj^.Next := Nil;
      N := TryOperator(NmOperArrow, Obj, Nil, Ref);
      If N = Nil Then
      Begin
        ErrN(Ref, 'op' + #130 + 'rateur -> absent pour ' + TypeStr(Obj^.Ty));
        Exit;
      End;
      Obj := N;
      Inc(K);
    End;
    If Obj^.Ty^.Kind = TY_DEP Then
    Begin
      If TK = K_TEMPLATE Then Next;
      If (TK = T_ID) Or (TK = T_TILDE) Then Next;
      If TK = T_ID Then Next;
      If TK = T_LT Then SkipBalanced;
      MemberAccess := NewNode(N_INT, TyDep);
      Exit;
    End;
    If NoChecks Or Not G.Checks Then Obj := MakeDeref(Obj)
    Else
    Begin
      Obj := MakeDeref(Obj);
      If Obj^.Op = N_DEREF Then Obj^.Aux := 1;
    End;
  End;
  If TK = K_TEMPLATE Then Next;
  T := Unqual(NoRef(Obj^.Ty));
  If (T^.Kind = TY_DEP) Or (T^.Kind = TY_TPARAM) Or (T^.Kind = TY_CLASS) And T^.Cls^.IsPattern Then
  Begin
    If (TK = T_ID) Or (TK = T_TILDE) Then Next;
    If TK = T_ID Then Next;
    If TK = T_LT Then SkipBalanced;
    MemberAccess := NewNode(N_INT, TyDep);
    Exit;
  End;
  If T^.Kind <> TY_CLASS Then
  Begin
    { pseudo-destructeur : p->~int() }
    If TK = T_TILDE Then
    Begin
      Next; ParseTypeId;
      MemberAccess := NewNode(N_EMPTY, TyVoid);
      Exit;
    End;
    If T^.Kind <> TY_ERR Then ErrN(Ref, 'acc' + #138 + 's ' + #133 + ' un membre d''une expression de type ' + TypeStr(T));
    If TK = T_ID Then Next;
    Exit;
  End;
  EnsureComplete(T);
  If TK = T_TILDE Then
  Begin
    Next;
    If TK = T_ID Then Next;
    If TK = T_LT Then SkipBalanced;
    S := DtorOf(T);
    If S = Nil Then Begin Err('destructeur absent'); Exit; End;
    MemberAccess := OvlNode(S, Obj, False);
    Exit;
  End;
  If TK = K_OPERATOR Then
  Begin
    Next;
    FillChar(DN, SizeOf(DN), 0);
    ParseOperatorName(DN);
    S := LookupInClass(T, DN.Name);
    If S = Nil Then Begin Err('membre inconnu : ' + NameOf(DN.Name)); Exit; End;
    MemberAccess := NameNode(S, Obj, False, 0);
    Exit;
  End;
  { obj.Base::membre }
  Q := False;
  If (TK = T_ID) And (TKAt(1) = T_SCOPE) Then
  Begin
    Q := ParseNestedQual(Sc, Gl);
    If TK <> T_ID Then Begin Err('nom de membre attendu'); Exit; End;
    S := LookupQual(Sc, TN);
  End
  Else
  Begin
    If TK <> T_ID Then Begin Err('nom de membre attendu au lieu de ' + TokDesc); Exit; End;
    S := LookupInClass(T, TN);
  End;
  Name := TN;
  If S = Nil Then
  Begin
    ErrN(Ref, NameOf(Name) + ' n''est pas un membre de ' + TypeStr(T));
    Next;
    Exit;
  End;
  Next;
  F := ResolveAlias(S);
  If (TK = T_LT) And (F^.Kind = SK_TEMPLATE) Then
  Begin
    Next;
    ParseTemplateArgs(F, NA, A, AV);
    New(TA);
    FillChar(TA^, SizeOf(TInst), 0);
    TA^.NA := NA;
    For I := 0 To NA - 1 Do Begin TA^.A[I] := A[I]; TA^.AV[I] := AV[I]; End;
    N := NameNode(S, Obj, Q, 0);
    N^.TA := TA;
    MemberAccess := N;
    Exit;
  End;
  If (F^.Kind = SK_VAR) Or (F^.Kind = SK_ECONST) Then
  Begin
    MemberAccess := NameNode(S, Nil, Q, 0);
    Exit;
  End;
  If (F^.Kind In [SK_TYPEDEF, SK_CLASS, SK_ENUM]) Then
  Begin
    ErrN(Ref, NameOf(Name) + ' est un type');
    Exit;
  End;
  MemberAccess := NameNode(S, Obj, Q, 0);
End;

{ appel de N avec Args }
Function BuildCall(N : PNode; Args : PNode; Ref : PNode) : PNode;
Var T, FT : PType; R, Ov : PNode; I : LongInt; A, Nx, Head, Last : PNode;
Begin
  BuildCall := ErrNode;
  If N^.Op = N_OVL Then
  Begin
    BuildCall := CallOverload(N, Args);
    Exit;
  End;
  T := Unqual(NoRef(N^.Ty));
  If (T^.Kind = TY_DEP) Or (T^.Kind = TY_ERR) Then
  Begin
    R := NewNode(N_INT, T);
    BuildCall := R;
    Exit;
  End;
  If T^.Kind = TY_CLASS Then
  Begin
    { objet fonction : operator() }
    EnsureComplete(T);
    Ov := Nil;
    If LookupInClass(T, NmOperCall) <> Nil Then
      Ov := OvlNode(LookupInClass(T, NmOperCall), N, False);
    If Ov = Nil Then
    Begin
      ErrN(Ref, 'l''objet de type ' + TypeStr(T) + ' n''est pas appelable');
      Exit;
    End;
    BuildCall := CallOverload(Ov, Args);
    Exit;
  End;
  { pointeur de fonction }
  If T^.Kind = TY_PTR Then T := Unqual(T^.Base);
  If T^.Kind <> TY_FUNC Then
  Begin
    ErrN(Ref, 'appel d''une expression qui n''est pas une fonction (' + TypeStr(N^.Ty) + ')');
    Exit;
  End;
  FT := T;
  R := NewNode(N_CALL, NoRef(FT^.Base));
  R^.Ln := Ref^.Ln; R^.Cl := Ref^.Cl;
  R^.R := Decay(N);
  If IsRef(FT^.Base) Then R^.Lv := True;
  Head := Nil; Last := Nil; I := 0;
  A := Args;
  While A <> Nil Do
  Begin
    Nx := A^.Next;
    A^.Next := Nil;
    If I < FT^.NP Then A := ConvArg(A, FT^.PT^[I]) Else
    Begin
      If Not FT^.Variadic Then Begin ErrN(Ref, 'trop d''arguments'); Break; End;
      A := VarArgPromote(A);
      Inc(R^.Aux2);
    End;
    If Last = Nil Then Head := A Else Last^.Next := A;
    Last := A;
    A := Nx;
    Inc(I);
  End;
  If I < FT^.NP Then ErrN(Ref, 'trop peu d''arguments');
  R^.Args := Head;
  R^.TA := Nil;
  R^.X := NewNode(N_TYPE, FT);
  BuildCall := R;
End;

Function BuildIndex(A, B : PNode; Ref : PNode) : PNode;
Var Ov, P, R : PNode; TA : PType;
Begin
  BuildIndex := ErrNode;
  If ClassOf(A^.Ty) <> Nil Then
  Begin
    A^.Next := Nil; B^.Next := Nil;
    Ov := TryOperator(NmOperIdx, A, B, Ref);
    If Ov = Nil Then
    Begin
      If PatternMode = 0 Then ErrN(Ref, 'op' + #130 + 'rateur [] absent pour ' + TypeStr(A^.Ty));
      Exit;
    End;
    BuildIndex := Ov;
    Exit;
  End;
  A := Decay(A); B := Decay(B);
  If (Unqual(B^.Ty)^.Kind = TY_PTR) And (Unqual(A^.Ty)^.Kind <> TY_PTR) Then
  Begin
    P := A; A := B; B := P;
  End;
  If A^.Ty^.Kind = TY_DEP Then Begin BuildIndex := A; Exit; End;
  P := BuildBinary(T_PLUS, A, B, Ref);
  If P^.Ty^.Kind = TY_ERR Then Exit;
  R := MakeDeref(P);
  If Not NoChecks And G.Checks And (R^.Op = N_DEREF) And (A^.Op <> N_DECAY) Then R^.Aux := 1;
  BuildIndex := R;
End;

Function ParsePostfixOn(N : PNode) : PNode;
Var Args, B, Ref : PNode;
Begin
  While True Do
  Begin
    Ref := NewNode(N_EMPTY, TyVoid);
    Case TK Of
      T_LPAR :
        Begin
          Next;
          Args := ParseArgList(T_RPAR);
          N := BuildCall(N, Args, Ref);
        End;
      T_LBRK :
        Begin
          Next;
          If TK = T_LBRC Then B := ParseBraceList Else B := ParseExpr;
          Expect(T_RBRK);
          N := BuildIndex(N, B, Ref);
        End;
      T_DOT :
        Begin
          Next;
          N := MemberAccess(N, False, Ref);
        End;
      T_ARROW :
        Begin
          Next;
          N := MemberAccess(N, True, Ref);
        End;
      T_INC, T_DEC :
        Begin
          N := BuildIncDec(TK = T_INC, True, N, Ref);
          Next;
        End;
    Else
      Break;
    End;
  End;
  If (N^.Op = N_OVL) And (N^.Aux3 = 0) Then
  Begin
    { nom de fonction sans appel : unique ? }
  End;
  ParsePostfixOn := N;
End;

Function ParsePostfix : PNode;
Begin
  ParsePostfix := ParsePostfixOn(ParsePrimary);
End;

{ (type) expression ? }
Function IsCastParen : Boolean;
Var Save, SaveH : LongInt; R : Boolean;
Begin
  IsCastParen := False;
  If TK <> T_LPAR Then Exit;
  Save := TP; SaveH := HalfGT;
  Next;
  R := StartsType;
  If R And ((TK = T_ID) Or (TK = T_SCOPE)) Then
  Begin
    { T(x) dans des parentheses : (T(x)) n'est pas un transtypage }
  End;
  TP := Save; HalfGT := SaveH;
  IsCastParen := R;
End;

Function ParseUnary : PNode;
Var K : LongInt; N, Ref : PNode; T : PType; Save : LongInt;
Begin
  K := TK;
  Ref := NewNode(N_EMPTY, TyVoid);
  Case K Of
    T_INC, T_DEC :
      Begin
        Next;
        N := ParseUnary;
        ParseUnary := BuildIncDec(K = T_INC, False, N, Ref);
      End;
    T_STAR, T_AMP, T_PLUS, T_MINUS, T_NOT, T_TILDE :
      Begin
        Next;
        N := ParseUnary;
        ParseUnary := BuildUnary(K, N, Ref);
      End;
    T_ANDAND :
      Begin
        Err('&& unaire (adresse d''une etiquette) non pris en charge');
        Next;
        ParseUnary := ParseUnary;
      End;
    K_THROW :
      Begin
        Next;
        N := NewNode(N_THROW, TyVoid);
        If (TK <> T_SEMI) And (TK <> T_RPAR) And (TK <> T_COMMA) And (TK <> T_COLON) Then
        Begin
          N^.L := ParseAssign;
          If ClassOf(N^.L^.Ty) <> Nil Then EnsureComplete(N^.L^.Ty);
        End;
        ParseUnary := N;
      End;
    T_LPAR :
      Begin
        If IsCastParen Then
        Begin
          Next;
          T := ParseTypeId;
          Expect(T_RPAR);
          If TK = T_LBRC Then
          Begin
            { litteral compose (C99) : (T)<...> }
            N := ParseBraceList;
            ParseUnary := ParsePostfixOn(ConvertTo(N, T, False));
            Exit;
          End;
          N := ParseUnary;
          ParseUnary := ExplicitCast(N, T, 0, Ref);
          Exit;
        End;
        ParseUnary := ParsePostfix;
      End;
  Else
    ParseUnary := ParsePostfix;
  End;
End;

{ ---------------- binaires par priorite ---------------- }

Function BinPrec(K : LongInt) : LongInt;
Begin
  Case K Of
    T_OROR : BinPrec := 1;
    T_ANDAND : BinPrec := 2;
    T_BAR : BinPrec := 3;
    T_CARET : BinPrec := 4;
    T_AMP : BinPrec := 5;
    T_EQ, T_NE : BinPrec := 6;
    T_LT, T_LE, T_GE : BinPrec := 7;
    T_GT : If NoGT Then BinPrec := 0 Else BinPrec := 7;
    T_SHL : BinPrec := 8;
    T_SHR : If NoGT Then BinPrec := 0 Else BinPrec := 8;
    T_PLUS, T_MINUS : BinPrec := 9;
    T_STAR, T_SLASH, T_PCT : BinPrec := 10;
    T_DOTSTAR, T_ARROWSTAR : BinPrec := 11;
  Else BinPrec := 0;
  End;
End;

Function ParseBinary(MinPrec : LongInt) : PNode;
Var L, R, Ref : PNode; K, P : LongInt;
Begin
  L := ParseUnary;
  While True Do
  Begin
    If HalfGT = TP Then Break;
    K := TK;
    P := BinPrec(K);
    If (P = 0) Or (P < MinPrec) Then Break;
    Ref := NewNode(N_EMPTY, TyVoid);
    Next;
    R := ParseBinary(P + 1);
    If (K = T_ANDAND) Or (K = T_OROR) Then L := BuildLogic(K, L, R, Ref)
    Else If (K = T_DOTSTAR) Or (K = T_ARROWSTAR) Then
    Begin
      ErrN(Ref, 'pointeurs de membres non pris en charge');
      L := ErrNode;
    End
    Else L := BuildBinary(K, L, R, Ref);
  End;
  ParseBinary := L;
End;

Function ParseCondExpr : PNode;
Var C, A, B, Ref : PNode; SaveNoGT : Boolean;
Begin
  C := ParseBinary(1);
  If TK <> T_QUEST Then Begin ParseCondExpr := C; Exit; End;
  Ref := NewNode(N_EMPTY, TyVoid);
  Next;
  SaveNoGT := NoGT;
  NoGT := False;
  A := ParseExpr;
  NoGT := SaveNoGT;
  Expect(T_COLON);
  B := ParseAssign;
  ParseCondExpr := BuildCond(C, A, B, Ref);
End;

Function ParseAssign : PNode;
Var L, R, Ref : PNode; K : LongInt;
Begin
  If TK = K_THROW Then Begin ParseAssign := ParseUnary; Exit; End;
  L := ParseCondExpr;
  K := TK;
  If (K = T_ASSIGN) Or ((K >= T_ADDA) And (K <= T_SHRA)) Then
  Begin
    Ref := NewNode(N_EMPTY, TyVoid);
    Next;
    If TK = T_LBRC Then R := ParseBraceList Else R := ParseAssign;
    ParseAssign := BuildAssign(K, L, R, Ref);
    Exit;
  End;
  { a > = b coupe : '>=' n'existe pas ici }
  ParseAssign := L;
End;

Function ParseExpr : PNode;
Var L, R, N, Ov : PNode;
Begin
  L := ParseAssign;
  While TK = T_COMMA Do
  Begin
    If NoGT Then Break;
    Next;
    R := ParseAssign;
    If (ClassOf(L^.Ty) <> Nil) And (LookupInClass(L^.Ty, OperName(T_COMMA)) <> Nil) Then
    Begin
      L^.Next := Nil; R^.Next := Nil;
      Ov := TryOperator(OperName(T_COMMA), L, R, R);
      If Ov <> Nil Then Begin L := Ov; Continue; End;
    End;
    N := NewNode(N_COMMA, R^.Ty);
    N^.L := L; N^.R := R;
    N^.Lv := R^.Lv;
    L := N;
  End;
  ParseExpr := L;
End;
{ ==================================================================== }
{ Partie 7 - Production de l'IR : valeurs, adresses, appels, objets    }
{ ==================================================================== }
{ GenVal empile la valeur d'une expression (I4, I8 ou R8 ; l'adresse   }
{ pour une classe ou un tableau), GenAddr l'adresse d'une lvalue (un   }
{ temporaire est cree pour une valeur de classe), GenInitAt construit  }
{ un objet a une destination (variable, champ, resultat, tas) en       }
{ evitant les copies inutiles (appel qui rend une classe, T(...)).     }
{ Appels : les arguments sont empiles de gauche a droite, puis le      }
{ pointeur de la zone des arguments en trop (...), puis l'adresse du   }
{ resultat (classe rendue par valeur), puis this ; l'appele depile.    }
{ ==================================================================== }

Const
  D_NONE = 0; D_LOCAL = 1; D_DATA = 2; D_BSS = 3; D_PTR = 4;

Type
  TDest = Record
    Kind, Ofs, Add : LongInt;
  End;

Var
  StrOfs : PLongArr;
  StrOfsCap : LongInt;
  OpSlot : LongInt;            { case de l'adresse de la cible d'un operateur compose }
  CondDepth : LongInt;
  WorkL : PLongArr;
  WorkCnt, WorkCap, WorkPos : LongInt;
  TUGlobal, TUStd : Array[0..MAX_FILES] Of PScope;
  TUInit : Array[0..MAX_FILES] Of LongInt;
  ExtraInit : PLongArr;
  ExtraCnt, ExtraCap : LongInt;
  CurTUInit : LongInt;
  ExtSlot : LongInt;           { temporaire lie a une reference (vie prolongee) }
  ExtTy : PType;

Procedure GenVal(N : PNode); Forward;
Procedure GenAddr(N : PNode); Forward;
Procedure GenDiscard(N : PNode); Forward;
Procedure GenCond(N : PNode; Lab : LongInt; JumpIf : Boolean); Forward;
Procedure GenInitAt(Var D : TDest; T : PType; Init : PNode; Kind : LongInt); Forward;
Procedure GenConstructAt(Var D : TDest; N : PNode); Forward;
Procedure CompileFunction(S : PSym; F : LongInt); Forward;
Function VTableOfs(T : PType; G_ : LongInt) : LongInt; Forward;
Function TypeInfoOfs(T : PType) : LongInt; Forward;

Procedure PushDest(Var D : TDest);
Begin
  Case D.Kind Of
    D_LOCAL : Emit(IR_LDLOCA, D.Ofs + D.Add, 0, 0);
    D_DATA : Emit(IR_PUSHDATA, D.Ofs + D.Add, 0, 0);
    D_BSS : Emit(IR_PUSHBSS, D.Ofs + D.Add, 0, 0);
    D_PTR : Begin Emit(IR_LDLOC, D.Ofs, M_I4, 4); If D.Add <> 0 Then Emit(IR_ADDI, D.Add, 0, 0); End;
  End;
End;

Procedure DestLocal(Var D : TDest; Ofs : LongInt);
Begin
  D.Kind := D_LOCAL; D.Ofs := Ofs; D.Add := 0;
End;

{ destination designee par l'adresse au sommet de la pile (rangee dans une case) }
Procedure DestFromStack(Var D : TDest);
Begin
  D.Kind := D_PTR;
  D.Ofs := LocalAlloc(4, 4);
  D.Add := 0;
  Emit(IR_STLOC, D.Ofs, M_I4, 4);
End;

{ ---------------- chaines litterales ---------------- }

Function StrData(Lit : LongInt; Wide : Boolean) : LongInt;
Var I, N : LongInt;
Begin
  If Lit >= StrOfsCap Then
  Begin
    N := StrOfsCap;
    Grow(Pointer(StrOfs), StrOfsCap, Lit + 1, 4);
    For I := N To StrOfsCap - 1 Do StrOfs^[I] := -1;
  End;
  If StrOfs^[Lit] >= 0 Then Begin StrData := StrOfs^[Lit]; Exit; End;
  If Wide Then BufAlign(DataB, 2);
  StrData := DataB.Len;
  StrOfs^[Lit] := DataB.Len;
  N := SLitLen^[Lit];
  For I := 0 To N - 1 Do BufB(DataB, SPool^[SLitStart^[Lit] + I]);
  BufB(DataB, 0);
  If Wide Then BufB(DataB, 0);
End;

{ chaine Pascal vers les donnees (noms des types...) }
Function PStrData(Const S : String) : LongInt;
Var I : LongInt;
Begin
  PStrData := DataB.Len;
  For I := 1 To Length(S) Do BufB(DataB, Ord(S[I]));
  BufB(DataB, 0);
End;

{ ---------------- fonctions : numeros et file de travail ---------------- }

Function HasBody(S : PSym) : Boolean;
Begin
  HasBody := (S^.BodyS > 0) Or ((S^.Flags And (SF_IMPLICIT Or SF_DEFAULTED) <> 0) And (S^.Flags And SF_DELETED = 0));
End;

Function FuncLinkKey(S : PSym) : String;
Begin
  If (S^.Flags And SF_EXTC <> 0) And (S^.Flags And SF_MEMBER = 0) Then FuncLinkKey := NameOf(S^.Name)
  Else If (S^.Flags And SF_STATIC <> 0) And (S^.Flags And SF_MEMBER = 0) And (S^.Flags And SF_LIB = 0) Then
    FuncLinkKey := '[' + IStr(S^.TU) + ']' + FuncKey(S)
  Else FuncLinkKey := FuncKey(S);
End;

Procedure WorkAdd(L : LongInt);
Begin
  If WorkCnt >= WorkCap Then Grow(Pointer(WorkL), WorkCap, WorkCnt + 1, 4);
  WorkL^[WorkCnt] := L;
  Inc(WorkCnt);
End;

Function FnOfSym(S : PSym) : LongInt;
Var L : LongInt; D : PSym; Nm : String;
Begin
  If S^.Link = 0 Then S^.Link := LinkFind(LK_FUNC, FuncLinkKey(S));
  L := S^.Link;
  If Links^[L].Fn = 0 Then
  Begin
    Links^[L].Fn := FuncNew(FK_SUB);
    Nm := SymQName(S);
    Fn^[Links^[L].Fn]^.Name := Copy(Nm, 1, 63);
  End;
  If HasBody(S) Then
  Begin
    D := Links^[L].Def;
    If (D = Nil) Or Not HasBody(D) Then Links^[L].Def := S
    Else If (D <> S) And (D^.TU <> S^.TU) And (S^.Flags And (SF_INLINE Or SF_LIB Or SF_TEMPLINST Or SF_IMPLICIT) = 0) And
      (D^.Flags And (SF_INLINE Or SF_LIB Or SF_TEMPLINST Or SF_IMPLICIT) = 0) And (S^.BodyS > 0) And (D^.BodyS > 0) And
      (S^.Flags And SF_MEMBER = 0) And Not Links^[L].Defined Then
    Begin
      Links^[L].Defined := True;
      ErrorAt(S^.Ln, S^.Cl, 'fonction d' + #130 + 'finie dans deux unit' + #130 + 's : ' + SymQName(S));
    End;
  End
  Else If Links^[L].Def = Nil Then Links^[L].Def := S;
  If Not Links^[L].Queued And (Links^[L].Def <> Nil) And HasBody(Links^[L].Def) Then
  Begin
    Links^[L].Queued := True;
    WorkAdd(L);
  End;
  FnOfSym := Links^[L].Fn;
End;

Procedure QueueFunc(S : PSym);
Begin
  If (S^.Flags And SF_DELETED = 0) And (S^.Intr = 0) And (S^.Imp = 0) Then FnOfSym(S);
End;

{ fonction de la bibliotheque (extern "C", declaree dans <__cppc.h>) par son nom }
Function LibFunc(Const Nm : String) : PSym;
Var S : PSym;
Begin
  S := ResolveAlias(LookupInNs(GlobalScope, NameId(Nm), 0));
  If (S = Nil) Or (S^.Kind <> SK_FUNC) Then Fatal('fonction ' + Nm + ' absente de la biblioth' + #138 + 'que');
  LibFunc := S;
End;

{ routine d'execution appelee par l'arriere (division 64 bits, exceptions...) }
Function RtLibFn(Const Nm : String) : LongInt;
Begin
  RtLibFn := FnOfSym(LibFunc(Nm));
End;

Procedure CallLibIR(Const Nm : String; VK : LongInt);
Begin
  If NoEmit > 0 Then Exit;
  Emit(IR_CALL, FnOfSym(LibFunc(Nm)), VK, 0);
End;

{ ---------------- memoire ---------------- }

Function MemKind(T : PType) : LongInt;
Begin
  T := NoRef(T);
  If Unqual(T)^.Kind = TY_CLASS Then MemKind := M_ST Else MemKind := MemOf(T);
End;

Function MemSizeOf(T : PType) : LongInt;
Begin
  MemSizeOf := MemSz(MemOf(T), TypeSize(T));
End;

{ type "valeur" : classe, tableau ou fonction -> manipule par adresse }
Function ByAddr(T : PType) : Boolean;
Begin
  T := Unqual(NoRef(T));
  ByAddr := (T^.Kind = TY_CLASS) Or (T^.Kind = TY_ARRAY) Or (T^.Kind = TY_FUNC);
End;

Function ValVK(T : PType) : LongInt;
Begin
  If IsRef(T) Then Begin ValVK := VK_I4; Exit; End;
  If ByAddr(T) Then ValVK := VK_I4 Else ValVK := VKOf(T);
End;

Function ValSize(T : PType) : LongInt;
Begin
  Case ValVK(T) Of
    VK_NONE : ValSize := 0;
    VK_I8, VK_R8 : ValSize := 8;
  Else ValSize := 4;
  End;
End;

{ charge une valeur scalaire de type T depuis l'adresse au sommet }
Procedure LoadInd(T : PType);
Begin
  T := NoRef(T);
  If ByAddr(T) Then Exit;
  Emit(IR_LDIND, 0, MemOf(T), MemSizeOf(T));
End;

{ range : pile = adresse valeur }
Procedure StoreInd(T : PType);
Begin
  Emit(IR_STIND, 0, MemOf(T), MemSizeOf(T));
End;

Procedure PushZero(T : PType);
Begin
  Case ValVK(T) Of
    VK_I8 : Emit(IR_PUSHL, 0, 0, 0);
    VK_R8 : Emit(IR_PUSHR, 0, 0, 0);
    VK_NONE : ;
  Else Emit(IR_PUSHI, 0, 0, 0);
  End;
End;

Procedure PopVal(T : PType);
Var Sz : LongInt;
Begin
  Sz := ValSize(T);
  If Sz > 0 Then Emit(IR_POP, Sz, 0, 0);
End;

{ copie brute : pile = destination source }
Procedure EmitCopy(Size : LongInt);
Begin
  Emit(IR_PUSHI, Size, 0, 0);
  Emit(IR_INTR, INX_MEMMOVE, 0, 0);
End;

{ ---------------- conversions ---------------- }

Procedure GenConvert(From, ToT : PType);
Var F, T : PType; CF, CT : LongInt;
Begin
  F := Unqual(NoRef(From)); T := Unqual(NoRef(ToT));
  If (F^.Kind = TY_ERR) Or (T^.Kind = TY_ERR) Or (T^.Kind = TY_VOID) Then Exit;
  If F^.Kind = TY_ARRAY Then F := TyVoidP;
  If F^.Kind = TY_FUNC Then F := TyVoidP;
  If T^.Kind = TY_BOOL Then
  Begin
    If F^.Kind = TY_BOOL Then Exit;
    Case VKOf(F) Of
      VK_I8 : Begin Emit(IR_PUSHL, 0, 0, 0); Emit(IR_CMP, CC_NE, OK_I8, 0); End;
      VK_R8 : Begin Emit(IR_PUSHR, 0, 0, 0); Emit(IR_CMP, CC_NE, OK_R8, 0); End;
    Else
      Emit(IR_PUSHI, 0, 0, 0); Emit(IR_CMP, CC_NE, OK_U4, 0);
    End;
    Exit;
  End;
  If (T^.Kind = TY_CLASS) Or (F^.Kind = TY_CLASS) Then Exit;
  CF := CKOf(F); CT := CKOf(T);
  If F^.Kind = TY_BOOL Then CF := C_U1;
  If CF = CT Then Exit;
  { meme taille, meme representation }
  If (CF In [C_I4, C_U4]) And (CT In [C_I4, C_U4]) Then Exit;
  If (CF In [C_I8, C_U8]) And (CT In [C_I8, C_U8]) Then Exit;
  { elargissement entier sans changement : petites valeurs deja etendues }
  If (CT In [C_I4, C_U4]) And (CF In [C_I1, C_U1, C_I2, C_U2]) Then Exit;
  If (CF = C_R4) And (CT = C_R8) Then Exit;
  Emit(IR_CONV, CF, CT, 0);
End;

{ ---------------- temporaires ---------------- }

Function NeedsDtor(T : PType) : Boolean;
Var C : PClassInfo;
Begin
  T := Unqual(NoRef(T));
  While T^.Kind = TY_ARRAY Do T := Unqual(T^.Base);
  C := ClassOf(T);
  If C = Nil Then Begin NeedsDtor := False; Exit; End;
  EnsureComplete(T);
  NeedsDtor := Not C^.TrivDtor;
End;

{ appel du destructeur de l'objet dont l'adresse est au sommet }
Procedure CallDtorOn(T : PType);
Var S : PSym; Lp, Le, Cnt, Sz, Slot : LongInt; E : PType;
Begin
  T := Unqual(NoRef(T));
  If T^.Kind = TY_ARRAY Then
  Begin
    { elements en ordre inverse }
    E := T;
    Cnt := 1;
    While Unqual(E)^.Kind = TY_ARRAY Do Begin Cnt := Cnt * Unqual(E)^.ArrN; E := Unqual(E)^.Base; End;
    Sz := TypeSize(E);
    Slot := LocalAlloc(8, 4);
    Emit(IR_STLOC, Slot, M_I4, 4);
    Emit(IR_PUSHI, Cnt, 0, 0);
    Emit(IR_STLOC, Slot + 4, M_I4, 4);
    Lp := NewLabel; Le := NewLabel;
    EmitLabel(Lp);
    Emit(IR_LDLOC, Slot + 4, M_I4, 4);
    Emit(IR_JF, Le, 0, 0);
    Emit(IR_LDLOC, Slot + 4, M_I4, 4);
    Emit(IR_ADDI, -1, 0, 0);
    Emit(IR_STLOC, Slot + 4, M_I4, 4);
    Emit(IR_LDLOC, Slot, M_I4, 4);
    Emit(IR_LDLOC, Slot + 4, M_I4, 4);
    Emit(IR_PUSHI, Sz, 0, 0);
    Emit(IR_BIN, BO_MUL, OK_I4, 0);
    Emit(IR_BIN, BO_ADD, OK_I4, 0);
    CallDtorOn(E);
    Emit(IR_JMP, Lp, 0, 0);
    EmitLabel(Le);
    Exit;
  End;
  If Not NeedsDtor(T) Then Begin Emit(IR_POP, 4, 0, 0); Exit; End;
  S := DtorOf(T);
  If S = Nil Then Begin Emit(IR_POP, 4, 0, 0); Exit; End;
  Emit(IR_CALL, FnOfSym(S), VK_NONE, 0);
End;

{ nouveau temporaire de type T ; enregistre pour destruction }
Function TempAlloc(T : PType) : LongInt;
Var Slot : LongInt;
Begin
  Slot := LocalAlloc(Round4(TypeSize(T)), TypeAlign(T));
  TempAlloc := Slot;
End;

Procedure TempRegister(Slot : LongInt; T : PType);
Var F : LongInt;
Begin
  If Not NeedsDtor(T) Then Exit;
  If G.NTemp >= MAX_TEMPS Then Begin Err('expression trop complexe (temporaires)'); Exit; End;
  Inc(G.NTemp);
  F := 0;
  If CondDepth > 0 Then
  Begin
    F := LocalAlloc(4, 4);
    Emit(IR_PUSHI, 1, 0, 0);
    Emit(IR_STLOC, F, M_I4, 4);
  End;
  G.Temps[G.NTemp].Slot := Slot;
  G.Temps[G.NTemp].Flag := F;
  G.Temps[G.NTemp].Ty := T;
End;

Procedure TempsDestroy(Mark : LongInt);
Var I, L : LongInt;
Begin
  For I := G.NTemp DownTo Mark + 1 Do
  Begin
    If G.Temps[I].Flag <> 0 Then
    Begin
      L := NewLabel;
      Emit(IR_LDLOC, G.Temps[I].Flag, M_I4, 4);
      Emit(IR_JF, L, 0, 0);
      Emit(IR_PUSHI, 0, 0, 0);
      Emit(IR_STLOC, G.Temps[I].Flag, M_I4, 4);
      Emit(IR_LDLOCA, G.Temps[I].Slot, 0, 0);
      CallDtorOn(G.Temps[I].Ty);
      EmitLabel(L);
    End
    Else
    Begin
      Emit(IR_LDLOCA, G.Temps[I].Slot, 0, 0);
      CallDtorOn(G.Temps[I].Ty);
    End;
  End;
  If Mark < G.NTemp Then G.NTemp := Mark;
End;

{ objet de classe (prvalue) construit dans un temporaire ; empile son adresse }
Procedure GenTempObj(N : PNode);
Var Slot : LongInt; D : TDest; T : PType;
Begin
  T := Unqual(NoRef(N^.Ty));
  Slot := TempAlloc(T);
  DestLocal(D, Slot);
  GenConstructAt(D, N);
  TempRegister(Slot, T);
  Emit(IR_LDLOCA, Slot, 0, 0);
End;

{ une valeur scalaire materialisee (liaison a const T&) }
Procedure GenTempScalar(N : PNode; T : PType);
Var Slot : LongInt;
Begin
  T := Unqual(NoRef(T));
  Slot := LocalAlloc(Round4(TypeSize(T)), 4);
  GenVal(N);
  GenConvert(N^.Ty, T);
  Emit(IR_STLOC, Slot, MemOf(T), MemSizeOf(T));
  Emit(IR_LDLOCA, Slot, 0, 0);
End;

{ ---------------- variables ---------------- }

Procedure GenVarAddr(S : PSym);
Begin
  Case S^.Stor Of
    ST_LOCAL :
      If IsRef(S^.Ty) Then Emit(IR_LDLOC, S^.Ofs, M_I4, 4)
      Else Emit(IR_LDLOCA, S^.Ofs, 0, 0);
    ST_REFSLOT : Emit(IR_LDLOC, S^.Ofs, M_I4, 4);
    ST_DATA :
      Begin
        Emit(IR_PUSHDATA, S^.Ofs, 0, 0);
        If IsRef(S^.Ty) Then Emit(IR_LDIND, 0, M_I4, 4);
      End;
    ST_BSS :
      If IsRef(S^.Ty) Then Emit(IR_LDBSS, S^.Ofs, M_I4, 4)
      Else Emit(IR_PUSHBSS, S^.Ofs, 0, 0);
  Else
    { pas encore de place (extern sans definition) : place maintenant }
    If (S^.Kind = SK_VAR) And (S^.Stor = ST_NONE) And (TypeSize(S^.Ty) > 0) Then
    Begin
      GlobalStorage(S);
      If S^.Stor <> ST_NONE Then GenVarAddr(S) Else Emit(IR_PUSHI, 0, 0, 0);
    End
    Else
    Begin
      If NoEmit = 0 Then Err('variable sans emplacement : ' + NameOf(S^.Name));
      Emit(IR_PUSHI, 0, 0, 0);
    End;
  End;
End;

Procedure GenVarVal(S : PSym; T : PType);
Begin
  If Not IsRef(S^.Ty) And Not ByAddr(T) Then
  Begin
    If S^.Stor = ST_LOCAL Then Begin Emit(IR_LDLOC, S^.Ofs, MemOf(T), MemSizeOf(T)); Exit; End;
    If S^.Stor = ST_BSS Then Begin Emit(IR_LDBSS, S^.Ofs, MemOf(T), MemSizeOf(T)); Exit; End;
  End;
  GenVarAddr(S);
  LoadInd(T);
End;

{ ---------------- appels ---------------- }

Function RetVK(FT : PType) : LongInt;
Var R : PType;
Begin
  R := FT^.Base;
  If IsRef(R) Then RetVK := VK_I4
  Else If Unqual(R)^.Kind = TY_CLASS Then RetVK := VK_NONE
  Else RetVK := VKOf(R);
End;

Function ReturnsClass(FT : PType) : Boolean;
Begin
  ReturnsClass := Not IsRef(FT^.Base) And (Unqual(FT^.Base)^.Kind = TY_CLASS);
End;

{ adresse a lier a une reference de type T& (temporaire si besoin) }
Procedure GenBindRef(A : PNode; P : PType);
Var B : PType;
Begin
  B := NoRef(P);
  If A^.Lv And (SameUnq(A^.Ty, B) Or (ClassOf(B) <> Nil) Or (Unqual(B)^.Kind = TY_ARRAY)) Then GenAddr(A)
  Else If ClassOf(A^.Ty) <> Nil Then GenAddr(A)
  Else GenTempScalar(A, B);
End;

{ argument de classe passe par valeur : copie dans un temporaire }
Procedure GenClassArg(A : PNode; P : PType);
Var Slot : LongInt; D : TDest;
Begin
  P := Unqual(P);
  Slot := TempAlloc(P);
  DestLocal(D, Slot);
  GenInitAt(D, P, A, 1);
  TempRegister(Slot, P);
  Emit(IR_LDLOCA, Slot, 0, 0);
End;

Procedure GenArgs(FT : PType; Args : PNode; NExtra : LongInt);
Var A : PNode; I, Area, Ofs, Sz : LongInt; P : PType; Extra : PNode;
Begin
  A := Args; I := 0;
  Extra := Nil;
  While A <> Nil Do
  Begin
    If I >= FT^.NP Then Begin Extra := A; Break; End;
    P := FT^.PT^[I];
    If IsRef(P) Then GenBindRef(A, P)
    Else If Unqual(P)^.Kind = TY_CLASS Then GenClassArg(A, P)
    Else
    Begin
      If (A^.Op = N_INITLIST) And (A^.Aux = 2) Then GenAddr(A)
      Else
      Begin
        GenVal(A);
        GenConvert(A^.Ty, P);
      End;
    End;
    A := A^.Next;
    Inc(I);
  End;
  If FT^.Variadic Then
  Begin
    If Extra = Nil Then Emit(IR_PUSHI, 0, 0, 0)
    Else
    Begin
      { zone des arguments en trop dans le cadre de l'appelant }
      Sz := 0;
      A := Extra;
      While A <> Nil Do
      Begin
        If ClassOf(A^.Ty) <> Nil Then Sz := Sz + Round4(TypeSize(A^.Ty)) Else Sz := Sz + Round4(ValSize(A^.Ty));
        A := A^.Next;
      End;
      Area := LocalAlloc(Sz + 4, 4);
      Ofs := 0;
      A := Extra;
      While A <> Nil Do
      Begin
        If ClassOf(A^.Ty) <> Nil Then
        Begin
          Emit(IR_LDLOCA, Area + Ofs, 0, 0);
          GenAddr(A);
          EmitCopy(TypeSize(A^.Ty));
          Ofs := Ofs + Round4(TypeSize(A^.Ty));
        End
        Else
        Begin
          GenVal(A);
          Case ValVK(A^.Ty) Of
            VK_I8 : Emit(IR_STLOC, Area + Ofs, M_I8, 8);
            VK_R8 : Emit(IR_STLOC, Area + Ofs, M_R8, 8);
          Else Emit(IR_STLOC, Area + Ofs, M_I4, 4);
          End;
          Ofs := Ofs + Round4(ValSize(A^.Ty));
        End;
        A := A^.Next;
      End;
      Emit(IR_LDLOCA, Area, 0, 0);
    End;
  End;
End;

{ appel ; HasD : le resultat de classe est construit en D }
Procedure GenCallTo(N : PNode; HasD : Boolean; Var D : TDest);
Var F : PSym; FT, C : PType; Slot, VK, K, GOfs : LongInt; A : PNode; Cls : PClassInfo; TD : TDest;
Begin
  F := N^.Sym;
  If F <> Nil Then FT := F^.Ty Else FT := N^.X^.Ty;
  VK := RetVK(FT);
  If (F <> Nil) And (F^.Intr > 0) Then
  Begin
    A := N^.Args;
    K := 0;
    While A <> Nil Do
    Begin
      GenVal(A);
      If K < FT^.NP Then GenConvert(A^.Ty, FT^.PT^[K]);
      A := A^.Next;
      Inc(K);
    End;
    Emit(IR_INTR, F^.Intr, 0, 0);
    Exit;
  End;
  If (F <> Nil) And (F^.Imp > 0) Then
  Begin
    A := N^.Args;
    K := 0;
    While A <> Nil Do
    Begin
      If (K < FT^.NP) And IsRef(FT^.PT^[K]) Then GenBindRef(A, FT^.PT^[K])
      Else
      Begin
        GenVal(A);
        If K < FT^.NP Then GenConvert(A^.Ty, FT^.PT^[K]);
      End;
      A := A^.Next;
      Inc(K);
    End;
    Emit4(IR_CALLIMP, F^.Imp - 1, K, F^.ImpConv, VK);
    Exit;
  End;
  { adresse du resultat (classe) : empilee en premier }
  Slot := 0;
  If ReturnsClass(FT) Then
  Begin
    If HasD Then PushDest(D)
    Else
    Begin
      Slot := TempAlloc(FT^.Base);
      Emit(IR_LDLOCA, Slot, 0, 0);
    End;
  End;
  GenArgs(FT, N^.Args, N^.Aux2);
  If (F <> Nil) And (F^.Flags And SF_MEMBER <> 0) And (F^.Flags And SF_STATIC = 0) Then
  Begin
    GenAddr(N^.L);
    If (N^.L <> Nil) And (N^.L^.Op = N_DEREF) And (N^.L^.Aux = 1) Then Emit(IR_NULLCHK, 0, 0, 0);
    If N^.Aux = 1 Then
    Begin
      { appel virtuel : this ajuste vers le pointeur de table du groupe }
      C := F^.Scope^.Cls;
      Cls := ClassOf(C);
      GOfs := 0;
      If (Cls <> Nil) And (F^.VGrp < Cls^.NG) Then GOfs := Cls^.G[F^.VGrp].Ofs;
      If GOfs <> 0 Then Emit(IR_ADDI, GOfs, 0, 0);
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDIND, 0, M_I4, 4);
      Emit(IR_LDIND, 4 * F^.VSlot, M_I4, 4);
      Emit(IR_CALLP, VK, 0, 0);
    End
    Else Emit(IR_CALL, FnOfSym(F), VK, 0);
  End
  Else If F <> Nil Then Emit(IR_CALL, FnOfSym(F), VK, 0)
  Else
  Begin
    GenVal(N^.R);
    Emit(IR_CALLP, VK, 0, 0);
  End;
  If Slot <> 0 Then
  Begin
    TempRegister(Slot, Unqual(FT^.Base));
    Emit(IR_LDLOCA, Slot, 0, 0);
  End;
End;

Procedure GenCall(N : PNode);
Var D : TDest;
Begin
  D.Kind := D_NONE;
  GenCallTo(N, False, D);
End;

{ ---------------- construction ---------------- }

Procedure ZeroAt(Var D : TDest; Size : LongInt);
Begin
  If Size <= 0 Then Exit;
  PushDest(D);
  Emit(IR_MEMZERO, Size, 0, 0);
End;

{ constructeur Ctor applique a D avec Args (deja convertis) }
Procedure CallCtorAt(Var D : TDest; Ctor : PSym; Args : PNode);
Begin
  GenArgs(Ctor^.Ty, Args, 0);
  PushDest(D);
  Emit(IR_CALL, FnOfSym(Ctor), VK_NONE, 0);
End;

{ copie de l'objet Src (lvalue de classe T ou derivee) vers D }
Procedure CopyConstructAt(Var D : TDest; T : PType; Src : PNode);
Var C : PClassInfo; Best : PSym; Save : PNode;
Begin
  T := Unqual(T);
  C := ClassOf(T);
  EnsureComplete(T);
  If (ClassOf(Src^.Ty) <> Nil) And Not SameUnq(Src^.Ty, T) And IsBaseOf(T, Src^.Ty) Then Src := BaseAdjust(Src, T);
  If C^.TrivCopy Then
  Begin
    PushDest(D);
    GenAddr(Src);
    EmitCopy(TypeSize(T));
    Exit;
  End;
  Save := Src^.Next;
  Src^.Next := Nil;
  If Not ResolveOverload(CtorsOf(T), Nil, Src, Nil, Best, False) Then
  Begin
    ErrN(Src, 'pas de constructeur de copie pour ' + TypeStr(T));
    Src^.Next := Save;
    Exit;
  End;
  Src^.Next := Save;
  If Best^.Flags And SF_DELETED <> 0 Then ErrN(Src, 'constructeur de copie supprim' + #130 + ' : ' + TypeStr(T));
  If Best^.Ty^.NP >= 1 Then Src := ConvArg(Src, Best^.Ty^.PT^[0]);
  Src^.Next := Nil;
  CallCtorAt(D, Best, Src);
End;

{ initialisation d'un agregat (classe sans constructeur) par une liste }
Procedure AggregateAt(Var D : TDest; T : PType; L : PNode);
Var C : PClassInfo; I, K : LongInt; E, Nx : PNode; F : PSym; FD : TDest; Done : Array[0..255] Of Boolean;
    FT : PType;
Begin
  T := Unqual(T);
  C := ClassOf(T);
  EnsureComplete(T);
  For I := 0 To 255 Do Done[I] := False;
  { mise a zero d'abord si la liste est incomplete }
  If (L^.Aux2 < C^.NF) Or C^.IsUnion Then ZeroAt(D, TypeSize(T));
  E := L^.Args;
  K := 0;
  While E <> Nil Do
  Begin
    Nx := E^.Next;
    E^.Next := Nil;
    { designateur .x = }
    If E^.Aux3 > 0 Then
    Begin
      For I := 0 To C^.NF - 1 Do If C^.FArr[I]^.Name = E^.Aux3 Then K := I;
    End;
    If K >= C^.NF Then
    Begin
      ErrN(E, 'trop de valeurs pour ' + TypeStr(T));
      Break;
    End;
    F := C^.FArr[K];
    FT := F^.Ty;
    FD := D;
    FD.Add := D.Add + F^.Ofs;
    { elision des accolades : un sous-agregat lit plusieurs valeurs }
    If (E^.Op <> N_INITLIST) And ((Unqual(FT)^.Kind = TY_ARRAY) And Not ((E^.Op = N_STR)) Or
       (ClassOf(FT) <> Nil) And IsAggregate(FT) And Not SameUnq(E^.Ty, FT)) Then
    Begin
      ErrN(E, 'accolades attendues pour le membre ' + NameOf(F^.Name));
    End;
    GenInitAt(FD, FT, E, IK_LIST);
    Done[K] := True;
    Inc(K);
    E := Nx;
  End;
  { membres restants : initialiseur de membre ou constructeur par defaut }
  For I := 0 To C^.NF - 1 Do
    If Not Done[I] Then
    Begin
      F := C^.FArr[I];
      If ClassOf(F^.Ty) <> Nil Then
      Begin
        FD := D;
        FD.Add := D.Add + F^.Ofs;
        GenInitAt(FD, F^.Ty, Nil, IK_NONE);
      End;
    End;
End;

{ tableau initialise par une liste }
Procedure ArrayAt(Var D : TDest; T : PType; L : PNode);
Var E, Nx : PNode; N, I, Sz, K : LongInt; ED : TDest; ET : PType; Lp, Le, Cnt : LongInt;
Begin
  T := Unqual(T);
  ET := T^.Base;
  Sz := TypeSize(ET);
  N := T^.ArrN;
  If (L^.Op = N_STR) Then
  Begin
    { char s[N] = "..." }
    PushDest(D);
    GenAddr(L);
    K := TypeSize(L^.Ty);
    If K > TypeSize(T) Then K := TypeSize(T);
    EmitCopy(K);
    If TypeSize(T) > K Then
    Begin
      ED := D; ED.Add := D.Add + K;
      ZeroAt(ED, TypeSize(T) - K);
    End;
    Exit;
  End;
  If L^.Op <> N_INITLIST Then
  Begin
    ErrN(L, 'initialisation d''un tableau sans accolades');
    Exit;
  End;
  { une chaine entre accolades }
  If (L^.Aux2 = 1) And (L^.Args^.Op = N_STR) And IsIntegral(ET) Then
  Begin
    ArrayAt(D, T, L^.Args);
    Exit;
  End;
  If L^.Aux2 < N Then
  Begin
    If ClassOf(ET) = Nil Then ZeroAt(D, TypeSize(T));
  End;
  E := L^.Args;
  K := 0;
  While E <> Nil Do
  Begin
    Nx := E^.Next;
    E^.Next := Nil;
    If E^.Aux3 < 0 Then K := -1 - E^.Aux3;
    If (N >= 0) And (K >= N) Then Begin ErrN(E, 'trop de valeurs pour le tableau'); Break; End;
    ED := D;
    ED.Add := D.Add + K * Sz;
    GenInitAt(ED, ET, E, IK_LIST);
    Inc(K);
    E := Nx;
  End;
  { elements de classe restants : constructeur par defaut }
  If (ClassOf(ET) <> Nil) And (K < N) Then
    For I := K To N - 1 Do
    Begin
      ED := D;
      ED.Add := D.Add + I * Sz;
      GenInitAt(ED, ET, Nil, IK_NONE);
    End;
End;

{ construction par defaut d'un tableau d'objets (boucle) }
Procedure DefaultArrayAt(Var D : TDest; T : PType; Value : Boolean);
Var ET : PType; Cnt, Sz, Slot, Lp, Le : LongInt; ED : TDest; Best : PSym;
Begin
  ET := T;
  Cnt := 1;
  While Unqual(ET)^.Kind = TY_ARRAY Do Begin Cnt := Cnt * Unqual(ET)^.ArrN; ET := Unqual(ET)^.Base; End;
  If ClassOf(ET) = Nil Then
  Begin
    If Value Then ZeroAt(D, TypeSize(T));
    Exit;
  End;
  EnsureComplete(ET);
  If ClassOf(ET)^.TrivCtor Then
  Begin
    If Value Then ZeroAt(D, TypeSize(T));
    Exit;
  End;
  If Not ResolveOverload(CtorsOf(ET), Nil, Nil, Nil, Best, False) Then
  Begin
    Err('pas de constructeur par d' + #130 + 'faut pour ' + TypeStr(ET));
    Exit;
  End;
  Sz := TypeSize(ET);
  Slot := LocalAlloc(8, 4);
  PushDest(D);
  Emit(IR_STLOC, Slot, M_I4, 4);
  Emit(IR_PUSHI, Cnt, 0, 0);
  Emit(IR_STLOC, Slot + 4, M_I4, 4);
  Lp := NewLabel; Le := NewLabel;
  EmitLabel(Lp);
  Emit(IR_LDLOC, Slot + 4, M_I4, 4);
  Emit(IR_JF, Le, 0, 0);
  ED.Kind := D_PTR; ED.Ofs := Slot; ED.Add := 0;
  CallCtorAt(ED, Best, Nil);
  Emit(IR_LDLOC, Slot, M_I4, 4);
  Emit(IR_ADDI, Sz, 0, 0);
  Emit(IR_STLOC, Slot, M_I4, 4);
  Emit(IR_LDLOC, Slot + 4, M_I4, 4);
  Emit(IR_ADDI, -1, 0, 0);
  Emit(IR_STLOC, Slot + 4, M_I4, 4);
  Emit(IR_JMP, Lp, 0, 0);
  EmitLabel(Le);
End;

Procedure GenLambdaAt(Var D : TDest; N : PNode); Forward;

{ construit la valeur de classe N (prvalue ou lvalue) en D }
Procedure GenConstructAt(Var D : TDest; N : PNode);
Var T : PType; L1, L2 : LongInt; C : PClassInfo; Ctor : PSym; E : PType; Slot, Cnt, Sz : LongInt;
    A : PNode; ED : TDest;
Begin
  T := Unqual(NoRef(N^.Ty));
  Case N^.Op Of
    N_CONSTRUCT :
      Begin
        Ctor := N^.Sym;
        If Ctor = Nil Then
        Begin
          ZeroAt(D, TypeSize(T));
          Exit;
        End;
        C := ClassOf(T);
        If (N^.Aux3 = 1) And (Ctor^.Flags And SF_IMPLICIT <> 0) Then ZeroAt(D, TypeSize(T));
        CallCtorAt(D, Ctor, N^.Args);
        Exit;
      End;
  End;
  If (N^.Op = N_CALL) And Not N^.Lv Then
  Begin
    GenCallTo(N, True, D);
    Exit;
  End;
  If (N^.Op = N_INITLIST) Then
  Begin
    If N^.Aux = 2 Then
    Begin
      { std::initializer_list<E> : tableau temporaire puis <ptr, n> }
      E := N^.X^.Ty;
      Cnt := N^.Aux2;
      Sz := TypeSize(E);
      Slot := LocalAlloc(Round4(Sz * Cnt) + 4, 4);
      A := N^.Args;
      Cnt := 0;
      While A <> Nil Do
      Begin
        DestLocal(ED, Slot + Cnt * Sz);
        GenInitAt(ED, E, A, IK_LIST);
        { les elements de classe sont detruits avec l'expression }
        If NeedsDtor(E) Then TempRegister(Slot + Cnt * Sz, E);
        Inc(Cnt);
        A := A^.Next;
      End;
      PushDest(D);
      Emit(IR_LDLOCA, Slot, 0, 0);
      StoreInd(TyVoidP);
      ED := D; ED.Add := D.Add + 4;
      PushDest(ED);
      Emit(IR_PUSHI, Cnt, 0, 0);
      StoreInd(TyInt);
      Exit;
    End;
    AggregateAt(D, T, N);
    Exit;
  End;
  If N^.Op = N_CONDOP Then
  Begin
    L1 := NewLabel; L2 := NewLabel;
    GenCond(N^.X, L1, False);
    Inc(CondDepth);
    GenConstructAt(D, N^.L);
    Emit(IR_JMP, L2, 0, 0);
    EmitLabel(L1);
    GenConstructAt(D, N^.R);
    Dec(CondDepth);
    EmitLabel(L2);
    Exit;
  End;
  If N^.Op = N_COMMA Then
  Begin
    GenDiscard(N^.L);
    GenConstructAt(D, N^.R);
    Exit;
  End;
  If N^.Op = N_LAMBDA Then
  Begin
    GenLambdaAt(D, N);
    Exit;
  End;
  If (N^.Op = N_CAST) And (Unqual(N^.Ty)^.Kind = TY_CLASS) And (N^.Aux3 = 0) And (N^.L <> Nil) Then
  Begin
    GenConstructAt(D, N^.L);
    Exit;
  End;
  { lvalue ou xvalue : copie (ou deplacement) }
  CopyConstructAt(D, T, N);
End;

{ initialise la destination D (type T) par Init selon la forme Kind }
Procedure GenInitAt(Var D : TDest; T : PType; Init : PNode; Kind : LongInt);
Var U : PType; N, R : PNode; Best : PSym; Slot : LongInt; TD : TDest;
Begin
  U := Unqual(NoRef(T));
  If (U^.Kind = TY_ERR) Or (U^.Kind = TY_DEP) Then Exit;
  If (Init <> Nil) And (Init^.Op <> N_OVL) And (Init^.Ty <> Nil) And (Init^.Ty^.Kind = TY_ERR) Then Exit;
  If IsRef(T) Then
  Begin
    If Init = Nil Then Begin Err('r' + #130 + 'f' + #130 + 'rence non initialis' + #130 + 'e'); Exit; End;
    If (Init^.Op = N_INITLIST) Then
    Begin
      If Init^.Aux2 = 1 Then Init := Init^.Args
      Else Init := ConvertTo(Init, T^.Base, False);
    End;
    N := ConvertTo(Init, T, False);
    PushDest(D);
    If N^.Lv And (SameUnq(N^.Ty, T^.Base) Or (ClassOf(T^.Base) <> Nil) And IsBaseOf(T^.Base, N^.Ty)) Then
    Begin
      If Not SameUnq(N^.Ty, T^.Base) And (ClassOf(T^.Base) <> Nil) Then N := BaseAdjust(N, T^.Base);
      GenAddr(N);
    End
    Else If ClassOf(T^.Base) <> Nil Then
    Begin
      { temporaire dont la vie est prolongee : retire de la liste des temporaires }
      N := ConvertTo(N, Unqual(T^.Base), False);
      If N^.Lv Then GenAddr(N)
      Else
      Begin
        Slot := TempAlloc(T^.Base);
        DestLocal(TD, Slot);
        GenConstructAt(TD, N);
        ExtSlot := Slot;
        ExtTy := Unqual(T^.Base);
        Emit(IR_LDLOCA, Slot, 0, 0);
      End;
    End
    Else GenTempScalar(ConvertTo(N, Unqual(T^.Base), False), T^.Base);
    StoreInd(TyVoidP);
    Exit;
  End;
  If U^.Kind = TY_ARRAY Then
  Begin
    If Init = Nil Then Begin DefaultArrayAt(D, U, False); Exit; End;
    If (Init^.Op = N_INITLIST) And (Init^.Aux2 = 0) Then Begin DefaultArrayAt(D, U, True); Exit; End;
    ArrayAt(D, U, Init);
    Exit;
  End;
  If U^.Kind = TY_CLASS Then
  Begin
    EnsureComplete(U);
    If Init = Nil Then
    Begin
      If ClassOf(U)^.IsPattern Then Exit;
      If ClassOf(U)^.TrivCtor Then Exit;
      If Not ResolveOverload(CtorsOf(U), Nil, Nil, Nil, Best, False) Then
      Begin
        Err('pas de constructeur par d' + #130 + 'faut pour ' + TypeStr(U));
        Exit;
      End;
      CallCtorAt(D, Best, Nil);
      Exit;
    End;
    If Kind = IK_PAREN Then
    Begin
      { T x(args) }
      N := ConstructClass(U, Init^.Args, False, Init);
      If N^.Ty^.Kind = TY_ERR Then Exit;
      GenConstructAt(D, N);
      Exit;
    End;
    If Init^.Op = N_INITLIST Then
    Begin
      N := ListToClass(Init, U);
      If N^.Ty^.Kind = TY_ERR Then Exit;
      GenConstructAt(D, N);
      Exit;
    End;
    N := ConvertTo(Init, U, False);
    If N^.Ty^.Kind = TY_ERR Then Exit;
    GenConstructAt(D, N);
    Exit;
  End;
  { scalaire }
  If Init = Nil Then Exit;
  If (Init^.Op = N_INITLIST) Then
  Begin
    If Init^.Aux2 = 0 Then Begin PushDest(D); PushZero(U); StoreInd(U); Exit; End;
    If Init^.Aux2 > 1 Then ErrN(Init, 'trop de valeurs pour ' + TypeStr(U));
    Init := Init^.Args;
  End;
  If Kind = IK_PAREN Then
  Begin
    If Init^.Op = N_INITLIST Then
    Begin
      If Init^.Aux2 <> 1 Then Begin ErrN(Init, 'une seule valeur attendue'); Exit; End;
      Init := Init^.Args;
    End;
    N := ExplicitCast(Init, U, 0, Init);
  End
  Else N := ConvertTo(Init, U, False);
  If (D.Kind = D_LOCAL) And (MemOf(U) <> M_ST) Then
  Begin
    { variable locale : la valeur, puis rangement direct (rien sous la valeur,
      ce qui permet setjmp dans l'initialisation) }
    GenVal(N);
    GenConvert(N^.Ty, U);
    Emit(IR_STLOC, D.Ofs + D.Add, MemOf(U), MemSizeOf(U));
    Exit;
  End;
  PushDest(D);
  GenVal(N);
  GenConvert(N^.Ty, U);
  StoreInd(U);
End;

{ ---------------- adresses ---------------- }

Procedure GenAssignOp(N : PNode; Want : LongInt); Forward;

Procedure GenAddr(N : PNode);
Var S : PSym; L1, L2 : LongInt; T : PType;
Begin
  If N = Nil Then Begin Emit(IR_PUSHI, 0, 0, 0); Exit; End;
  T := NoRef(N^.Ty);
  Case N^.Op Of
    N_VAR :
      Begin
        S := N^.Sym;
        If S = Nil Then Begin Emit(IR_PUSHI, 0, 0, 0); Exit; End;
        If S^.Kind = SK_FUNC Then Begin Emit(IR_PUSHFN, FnOfSym(S), 0, 0); Exit; End;
        If S = G.ThisSym Then Begin Emit(IR_LDLOC, S^.Ofs, M_I4, 4); Exit; End;
        GenVarAddr(S);
      End;
    N_FIELD :
      Begin
        If N^.L = Nil Then Begin Emit(IR_PUSHI, 0, 0, 0); Exit; End;
        GenAddr(N^.L);
        If N^.Aux <> 0 Then Emit(IR_ADDI, N^.Aux, 0, 0);
        If (N^.Sym <> Nil) And IsRef(N^.Sym^.Ty) Then Emit(IR_LDIND, 0, M_I4, 4);
      End;
    N_DEREF :
      Begin
        GenVal(N^.L);
        If (N^.Aux = 1) And Not NoChecks Then Emit(IR_NULLCHK, 0, 0, 0);
      End;
    N_STR : Emit(IR_PUSHDATA, StrData(N^.Aux, N^.Aux2 <> 0), 0, 0);
    N_BASEADJ :
      Begin
        GenAddr(N^.L);
        If N^.Aux <> 0 Then Emit(IR_ADDI, N^.Aux, 0, 0);
      End;
    N_CAST :
      If (N^.Aux3 = 1) Or (N^.Lv And (N^.L <> Nil) And N^.L^.Lv) Then GenAddr(N^.L)
      Else If ClassOf(T) <> Nil Then GenTempObj(N)
      Else GenTempScalar(N, T);
    N_COMMA :
      Begin
        GenDiscard(N^.L);
        GenAddr(N^.R);
      End;
    N_COND :
      If N^.Lv Then
      Begin
        L1 := NewLabel; L2 := NewLabel;
        GenCond(N^.X, L1, False);
        Inc(CondDepth);
        GenAddr(N^.L);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        GenAddr(N^.R);
        Dec(CondDepth);
        EmitLabel(L2);
      End
      Else GenTempScalar(N, T);
    N_CALL :
      If N^.Lv Then GenCall(N)
      Else If ClassOf(T) <> Nil Then GenCall(N)
      Else GenTempScalar(N, T);
    N_ASSIGN, N_OPASSIGN : GenAssignOp(N, 2);
    N_INCDEC :
      If N^.Aux2 = 0 Then GenAssignOp(N, 2) Else GenTempScalar(N, T);
    N_VAARG :
      Begin
        { adresse courante puis ap += taille }
        GenAddr(N^.L);
        OpSlot := LocalAlloc(4, 4);
        Emit(IR_STLOC, OpSlot, M_I4, 4);
        Emit(IR_LDLOC, OpSlot, M_I4, 4);
        Emit(IR_LDIND, 0, M_I4, 4);
        Emit(IR_LDLOC, OpSlot, M_I4, 4);
        Emit(IR_LDLOC, OpSlot, M_I4, 4);
        Emit(IR_LDIND, 0, M_I4, 4);
        Emit(IR_ADDI, Round4(TypeSize(N^.Ty)), 0, 0);
        Emit(IR_STIND, 0, M_I4, 4);
      End;
    N_TYPEID :
      Begin
        If N^.L <> Nil Then
        Begin
          { type dynamique : [vptr - 4] }
          GenVal(N^.L);
          If N^.Aux = 1 Then Emit(IR_NULLCHK, 0, 0, 0);
          Emit(IR_LDIND, 0, M_I4, 4);
          Emit(IR_LDIND, -4, M_I4, 4);
        End
        Else Emit(IR_PUSHDATA, TypeInfoOfs(N^.X^.Ty), 0, 0);
      End;
    N_DYNCAST : GenVal(N);
    N_SLOT : Emit(IR_LDLOC, OpSlot, M_I4, 4);
    N_DECAY : GenAddr(N^.L);
  Else
    If ClassOf(T) <> Nil Then GenTempObj(N)
    Else If Unqual(T)^.Kind = TY_ARRAY Then GenVal(N)
    Else GenTempScalar(N, T);
  End;
End;

{ ---------------- affectations ---------------- }

{ Want : 0 rien, 1 valeur, 2 adresse }
Procedure GenAssignOp(N : PNode; Want : LongInt);
Var Slot, SaveOp : LongInt; T : PType; VK : LongInt;
Begin
  T := NoRef(N^.L^.Ty);
  Slot := LocalAlloc(4, 4);
  GenAddr(N^.L);
  Emit(IR_STLOC, Slot, M_I4, 4);
  Case N^.Op Of
    N_ASSIGN :
      If (N^.R^.Op = N_BUILTIN) And (N^.R^.Aux = 2) And (TypeSize(T) <= 4) And IsIntegral(T) Then
      Begin
        { x = setjmp(env) : rien en attente sur la pile au retour de longjmp }
        VK := LocalAlloc(4, 4);
        GenVal(N^.R);
        Emit(IR_STLOC, VK, M_I4, 4);
        Emit(IR_LDLOC, Slot, M_I4, 4);
        Emit(IR_LDLOC, VK, M_I4, 4);
        GenConvert(N^.R^.Ty, T);
        StoreInd(T);
      End
      Else
      Begin
        Emit(IR_LDLOC, Slot, M_I4, 4);
        GenVal(N^.R);
        GenConvert(N^.R^.Ty, T);
        StoreInd(T);
      End;
    N_OPASSIGN :
      Begin
        Emit(IR_LDLOC, Slot, M_I4, 4);
        SaveOp := OpSlot;
        OpSlot := Slot;
        GenVal(N^.R);
        OpSlot := SaveOp;
        GenConvert(N^.R^.Ty, T);
        StoreInd(T);
      End;
    N_INCDEC :
      Begin
        VK := VKOf(T);
        If (N^.Aux2 = 1) And (Want = 1) Then
        Begin
          Emit(IR_LDLOC, Slot, M_I4, 4);
          LoadInd(T);
        End;
        Emit(IR_LDLOC, Slot, M_I4, 4);
        Emit(IR_LDLOC, Slot, M_I4, 4);
        LoadInd(T);
        If Unqual(T)^.Kind = TY_BOOL Then
        Begin
          Emit(IR_POP, 4, 0, 0);
          Emit(IR_PUSHI, Ord(N^.Aux > 0), 0, 0);
        End
        Else If VK = VK_I8 Then
        Begin
          If N^.Aux < 0 Then Emit(IR_PUSHL, N^.Aux, -1, 0) Else Emit(IR_PUSHL, N^.Aux, 0, 0);
          Emit(IR_BIN, BO_ADD, OK_I8, 0);
        End
        Else If VK = VK_R8 Then
        Begin
          If N^.Aux > 0 Then Emit(IR_PUSHR, 0, $3FF00000, 0) Else Emit(IR_PUSHR, 0, LongInt($BFF00000), 0);
          Emit(IR_BIN, BO_ADD, OK_R8, 0);
        End
        Else
        Begin
          Emit(IR_ADDI, N^.Aux, 0, 0);
          GenConvert(TyInt, T);
        End;
        StoreInd(T);
        If (N^.Aux2 = 1) And (Want = 1) Then Exit;
      End;
  End;
  If Want = 2 Then Emit(IR_LDLOC, Slot, M_I4, 4)
  Else If Want = 1 Then
  Begin
    Emit(IR_LDLOC, Slot, M_I4, 4);
    LoadInd(T);
  End;
End;

{ ---------------- valeurs ---------------- }

Procedure PushInt(V : Int64; T : PType);
Var Lo, Hi : LongInt;
Begin
  Case ValVK(T) Of
    VK_I8 :
      Begin
        Lo := LongInt(V And $FFFFFFFF);
        Hi := LongInt((V Shr 32) And $FFFFFFFF);
        Emit(IR_PUSHL, Lo, Hi, 0);
      End;
    VK_R8 : Emit(IR_PUSHR, 0, 0, 0);
    VK_NONE : ;
  Else Emit(IR_PUSHI, LongInt(V And $FFFFFFFF), 0, 0);
  End;
End;

Procedure PushDbl(D : Double);
Var B : Array[0..1] Of LongInt;
Begin
  Move(D, B, 8);
  Emit(IR_PUSHR, B[0], B[1], 0);
End;

Procedure GenNew(N : PNode); Forward;
Procedure GenDelete(N : PNode); Forward;
Procedure GenThrow(N : PNode); Forward;

Procedure GenVal(N : PNode);
Var T, FT : PType; L1, L2, Lh, Le : LongInt; D : Double; S : PSym;
Begin
  If N = Nil Then Exit;
  T := NoRef(N^.Ty);
  If N^.IsConst And Not IsFloat(T) And (N^.Op <> N_VAR) Or (N^.Op = N_INT) Then
  Begin
    If (N^.Op = N_INT) Or N^.IsConst Then
    Begin
      If IsFloat(T) Then PushDbl(N^.IV) Else PushInt(N^.IV, T);
      Exit;
    End;
  End;
  If (N^.Op = N_VAR) And N^.IsConst And Not IsFloat(T) Then Begin PushInt(N^.IV, T); Exit; End;
  Case N^.Op Of
    N_FLT : PushDbl(N^.DV);
    N_STR : GenAddr(N);
    N_VAR :
      Begin
        S := N^.Sym;
        If S = Nil Then Begin PushZero(T); Exit; End;
        If S^.Kind = SK_FUNC Then Begin Emit(IR_PUSHFN, FnOfSym(S), 0, 0); Exit; End;
        If S = G.ThisSym Then Begin Emit(IR_LDLOC, S^.Ofs, M_I4, 4); Exit; End;
        If ByAddr(T) Then GenVarAddr(S) Else GenVarVal(S, T);
      End;
    N_FIELD, N_DEREF, N_BASEADJ, N_TYPEID :
      Begin
        If (N^.Op = N_BASEADJ) And (N^.Aux2 = 1) Then
        Begin
          { pointeur vers base : le pointeur nul reste nul }
          GenVal(N^.L);
          If N^.Aux <> 0 Then
          Begin
            L1 := NewLabel;
            Emit(IR_DUP, 4, 0, 0);
            Emit(IR_JF, L1, 0, 0);
            Emit(IR_ADDI, N^.Aux, 0, 0);
            EmitLabel(L1);
          End;
          Exit;
        End;
        GenAddr(N);
        If Unqual(T)^.Kind = TY_FUNC Then Exit;
        LoadInd(T);
      End;
    N_ADDR : GenAddr(N^.L);
    N_DECAY : GenAddr(N^.L);
    N_FUNCADDR :
      Begin
        If N^.Sym^.Imp > 0 Then Err('adresse d''une fonction import' + #130 + 'e');
        Emit(IR_PUSHFN, FnOfSym(N^.Sym), 0, 0);
      End;
    N_BIN :
      Begin
        If (N^.Ty^.Kind = TY_DEP) Then Begin Emit(IR_PUSHI, 0, 0, 0); Exit; End;
        GenVal(N^.L);
        GenVal(N^.R);
        Emit(IR_BIN, N^.Aux, N^.Aux2, 0);
      End;
    N_CMP :
      Begin
        GenVal(N^.L);
        GenVal(N^.R);
        Emit(IR_CMP, N^.Aux, N^.Aux2, 0);
      End;
    N_NEG :
      Begin
        GenVal(N^.L);
        Emit(IR_UN, UO_NEG, N^.Aux2, 0);
      End;
    N_BITNOT :
      Begin
        GenVal(N^.L);
        Emit(IR_UN, UO_NOT, N^.Aux2, 0);
      End;
    N_NOT :
      Begin
        GenVal(N^.L);
        Emit(IR_BOOLNOT, 0, 0, 0);
      End;
    N_LAND, N_LOR :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        GenCond(N, L1, False);
        Emit(IR_PUSHI, 1, 0, 0);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        Emit(IR_PUSHI, 0, 0, 0);
        EmitLabel(L2);
      End;
    N_COND :
      Begin
        If N^.Lv And ByAddr(T) Then Begin GenAddr(N); Exit; End;
        If N^.IsConst Then Begin PushInt(N^.IV, T); Exit; End;
        L1 := NewLabel; L2 := NewLabel;
        GenCond(N^.X, L1, False);
        Inc(CondDepth);
        If Unqual(T)^.Kind = TY_VOID Then GenDiscard(N^.L) Else Begin GenVal(N^.L); GenConvert(N^.L^.Ty, T); End;
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        If Unqual(T)^.Kind = TY_VOID Then GenDiscard(N^.R) Else Begin GenVal(N^.R); GenConvert(N^.R^.Ty, T); End;
        Dec(CondDepth);
        EmitLabel(L2);
      End;
    N_CAST :
      Begin
        If Unqual(T)^.Kind = TY_VOID Then Begin GenDiscard(N^.L); Exit; End;
        If N^.Aux3 = 1 Then Begin GenAddr(N); LoadInd(T); Exit; End;
        If ClassOf(T) <> Nil Then Begin GenAddr(N); Exit; End;
        GenVal(N^.L);
        GenConvert(N^.L^.Ty, T);
      End;
    N_PTRADD :
      Begin
        GenVal(N^.L);
        If N^.R^.Op = N_INT Then
        Begin
          If N^.Aux2 = 1 Then Emit(IR_ADDI, -LongInt(N^.R^.IV) * N^.Aux, 0, 0)
          Else Emit(IR_ADDI, LongInt(N^.R^.IV) * N^.Aux, 0, 0);
          Exit;
        End;
        GenVal(N^.R);
        GenConvert(N^.R^.Ty, TyInt);
        If N^.Aux <> 1 Then
        Begin
          Emit(IR_PUSHI, N^.Aux, 0, 0);
          Emit(IR_BIN, BO_MUL, OK_I4, 0);
        End;
        If N^.Aux2 = 1 Then Emit(IR_BIN, BO_SUB, OK_I4, 0) Else Emit(IR_BIN, BO_ADD, OK_I4, 0);
      End;
    N_PTRDIFF :
      Begin
        GenVal(N^.L);
        GenVal(N^.R);
        Emit(IR_BIN, BO_SUB, OK_I4, 0);
        If N^.Aux > 1 Then
        Begin
          Emit(IR_PUSHI, N^.Aux, 0, 0);
          Emit(IR_BIN, BO_DIV, OK_I4, 0);
        End;
      End;
    N_ASSIGN, N_OPASSIGN :
      If ByAddr(T) Then GenAssignOp(N, 2) Else GenAssignOp(N, 1);
    N_INCDEC : GenAssignOp(N, 1);
    N_CALL :
      Begin
        GenCall(N);
        If N^.Lv And Not ByAddr(T) Then LoadInd(T);
      End;
    N_COMMA :
      Begin
        GenDiscard(N^.L);
        GenVal(N^.R);
      End;
    N_CONSTRUCT, N_INITLIST, N_CONDOP, N_LAMBDA : GenAddr(N);
    N_NEW : GenNew(N);
    N_DELETE : GenDelete(N);
    N_THROW : GenThrow(N);
    N_SLOT :
      Begin
        Emit(IR_LDLOC, OpSlot, M_I4, 4);
        LoadInd(T);
      End;
    N_VAARG :
      Begin
        GenAddr(N);
        LoadInd(T);
      End;
    N_DYNCAST :
      Begin
        GenVal(N^.L);
        Emit(IR_PUSHDATA, TypeInfoOfs(N^.X^.Ty), 0, 0);
        Emit(IR_PUSHI, N^.Aux, 0, 0);
        CallLibIR('__cppc_dyncast', VK_I4);
      End;
    N_BUILTIN :
      If N^.Aux = 1 Then
      Begin
        GenAddr(N^.L);
        Emit(IR_LDLOC, G.VaSlot, M_I4, 4);
        StoreInd(TyVoidP);
      End
      Else If N^.Aux = 2 Then
      Begin
        { setjmp : un enregistrement de gestionnaire recopie dans env }
        L1 := LocalAlloc(4, 4);
        GenVal(N^.L);
        Emit(IR_STLOC, L1, M_I4, 4);
        L2 := LocalAlloc(16, 4);
        Lh := NewLabel; Le := NewLabel;
        Emit(IR_TRYENTER, L2, Lh, 0);
        Emit(IR_LDLOC, L1, M_I4, 4);
        Emit(IR_LDLOCA, L2, 0, 0);
        EmitCopy(16);
        Emit(IR_TRYLEAVE, L2, 0, 0);
        Emit(IR_PUSHI, 0, 0, 0);
        Emit(IR_JMP, Le, 0, 0);
        EmitLabel(Lh);
        Emit(IR_CATCH, 0, 0, 0);
        EmitLabel(Le);
      End
      Else If N^.Aux = 3 Then
      Begin
        { longjmp : le sommet des gestionnaires devient env, puis remontee }
        L1 := LocalAlloc(4, 4);
        GenVal(N^.L);
        Emit(IR_STLOC, L1, M_I4, 4);
        Emit(IR_TRYLEAVE, L1, 0, 0);
        GenVal(N^.R);
        Emit(IR_INTR, INX_THROWRAW, 0, 0);
      End;
    N_EMPTY, N_TYPE : ;
    N_OVL :
      Begin
        S := ResolveAlias(N^.Sym);
        If (S <> Nil) And (S^.Kind = SK_FUNC) Then Emit(IR_PUSHFN, FnOfSym(S), 0, 0)
        Else Begin ErrN(N, 'fonction surcharg' + #130 + 'e utilis' + #130 + 'e sans appel'); Emit(IR_PUSHI, 0, 0, 0); End;
      End;
  Else
    If NoEmit = 0 Then ErrN(N, 'expression non traduite (' + IStr(N^.Op) + ')');
    PushZero(T);
  End;
End;

Procedure GenDiscard(N : PNode);
Var T : PType; Mark : LongInt;
Begin
  If N = Nil Then Exit;
  T := NoRef(N^.Ty);
  Case N^.Op Of
    N_ASSIGN, N_OPASSIGN, N_INCDEC : GenAssignOp(N, 0);
    N_COMMA : Begin GenDiscard(N^.L); GenDiscard(N^.R); End;
    N_CAST : If Unqual(T)^.Kind = TY_VOID Then GenDiscard(N^.L) Else Begin GenVal(N); PopVal(T); End;
    N_INT, N_FLT, N_STR, N_EMPTY, N_TYPE : ;
    N_VAR : If (N^.Sym <> Nil) And (N^.Sym^.Ty^.Vol) Then Begin GenVal(N); PopVal(T); End;
    N_CALL :
      Begin
        GenCall(N);
        If N^.Lv Or ByAddr(T) Then Emit(IR_POP, 4, 0, 0)
        Else PopVal(T);
      End;
    N_COND :
      Begin
        If Unqual(T)^.Kind = TY_VOID Then GenVal(N)
        Else Begin GenVal(N); If N^.Lv And ByAddr(T) Then Emit(IR_POP, 4, 0, 0) Else PopVal(T); End;
      End;
    N_DELETE, N_THROW : GenVal(N);
    N_BUILTIN : Begin GenVal(N); If N^.Aux = 2 Then Emit(IR_POP, 4, 0, 0); End;
  Else
    GenVal(N);
    If ByAddr(T) Then Emit(IR_POP, 4, 0, 0) Else PopVal(T);
  End;
End;

Procedure GenCond(N : PNode; Lab : LongInt; JumpIf : Boolean);
Var L : LongInt; V : Int64;
Begin
  If ConstEval(N, V) Then
  Begin
    If (V <> 0) = JumpIf Then Emit(IR_JMP, Lab, 0, 0);
    Exit;
  End;
  Case N^.Op Of
    N_NOT : GenCond(N^.L, Lab, Not JumpIf);
    N_LAND :
      If JumpIf Then
      Begin
        L := NewLabel;
        GenCond(N^.L, L, False);
        Inc(CondDepth);
        GenCond(N^.R, Lab, True);
        Dec(CondDepth);
        EmitLabel(L);
      End
      Else
      Begin
        GenCond(N^.L, Lab, False);
        Inc(CondDepth);
        GenCond(N^.R, Lab, False);
        Dec(CondDepth);
      End;
    N_LOR :
      If JumpIf Then
      Begin
        GenCond(N^.L, Lab, True);
        Inc(CondDepth);
        GenCond(N^.R, Lab, True);
        Dec(CondDepth);
      End
      Else
      Begin
        L := NewLabel;
        GenCond(N^.L, L, True);
        Inc(CondDepth);
        GenCond(N^.R, Lab, False);
        Dec(CondDepth);
        EmitLabel(L);
      End;
    N_CMP :
      Begin
        GenVal(N^.L);
        GenVal(N^.R);
        If JumpIf Then Emit4(IR_JCMP, Lab, N^.Aux, N^.Aux2, 0)
        Else
        Begin
          { condition inverse (les NaN ne sont pas ordonnes : comparaison puis JF) }
          If N^.Aux2 = OK_R8 Then
          Begin
            Emit(IR_CMP, N^.Aux, N^.Aux2, 0);
            Emit(IR_JF, Lab, 0, 0);
          End
          Else
            Case N^.Aux Of
              CC_EQ : Emit4(IR_JCMP, Lab, CC_NE, N^.Aux2, 0);
              CC_NE : Emit4(IR_JCMP, Lab, CC_EQ, N^.Aux2, 0);
              CC_LT : Emit4(IR_JCMP, Lab, CC_GE, N^.Aux2, 0);
              CC_LE : Emit4(IR_JCMP, Lab, CC_GT, N^.Aux2, 0);
              CC_GT : Emit4(IR_JCMP, Lab, CC_LE, N^.Aux2, 0);
              CC_GE : Emit4(IR_JCMP, Lab, CC_LT, N^.Aux2, 0);
            End;
        End;
      End;
  Else
    GenVal(N);
    GenConvert(N^.Ty, TyBool);
    If JumpIf Then Emit(IR_JT, Lab, 0, 0) Else Emit(IR_JF, Lab, 0, 0);
  End;
End;

{ ---------------- new, delete, throw ---------------- }

{ operator new de la classe ou global }
Function AllocFunc(T : PType; Arr : Boolean; Global : Boolean) : PSym;
Var S, Best : PSym; Nm : LongInt; A : PNode;
Begin
  If Arr Then Nm := NmOperNewA Else Nm := NmOperNew;
  S := Nil;
  If Not Global And (ClassOf(T) <> Nil) Then S := LookupInClass(T, Nm);
  If S = Nil Then S := LookupInNs(TUGlobal[CurTU], Nm, 0);
  A := IntNode(0, TySizeT);
  If (S = Nil) Or Not ResolveOverload(S, Nil, A, Nil, Best, True) Then
  Begin
    Err('operator new absent');
    AllocFunc := Nil;
    Exit;
  End;
  AllocFunc := Best;
End;

Function FreeFunc(T : PType; Arr : Boolean; Global : Boolean) : PSym;
Var S, Best : PSym; Nm : LongInt; A : PNode;
Begin
  If Arr Then Nm := NmOperDelA Else Nm := NmOperDel;
  S := Nil;
  If Not Global And (ClassOf(T) <> Nil) Then S := LookupInClass(T, Nm);
  If S = Nil Then S := LookupInNs(TUGlobal[CurTU], Nm, 0);
  A := IntNode(0, TyVoidP);
  If (S = Nil) Or Not ResolveOverload(S, Nil, A, Nil, Best, True) Then
  Begin
    Err('operator delete absent');
    FreeFunc := Nil;
    Exit;
  End;
  FreeFunc := Best;
End;

Procedure CallAlloc(F : PSym);
Begin
  If F = Nil Then Begin Emit(IR_POP, 4, 0, 0); Emit(IR_PUSHI, 0, 0, 0); Exit; End;
  If F^.Flags And SF_MEMBER <> 0 Then Emit(IR_CALL, FnOfSym(F), VK_I4, 0)
  Else Emit(IR_CALL, FnOfSym(F), VK_I4, 0);
End;

Procedure GenNew(N : PNode);
Var T, ET : PType; Slot, CntSlot, Sz, Lp, Le : LongInt; D : TDest; Cls : Boolean; A : PNode; K : LongInt;
Begin
  T := N^.X^.Ty;
  Cls := ClassOf(T) <> Nil;
  Slot := LocalAlloc(4, 4);
  If N^.Aux = 1 Then
  Begin
    { new T[n] }
    Sz := TypeSize(T);
    CntSlot := LocalAlloc(4, 4);
    GenVal(N^.R);
    Emit(IR_STLOC, CntSlot, M_I4, 4);
    Emit(IR_LDLOC, CntSlot, M_I4, 4);
    Emit(IR_PUSHI, Sz, 0, 0);
    Emit(IR_BIN, BO_MUL, OK_U4, 0);
    If Cls Then Emit(IR_ADDI, 4, 0, 0);
    If N^.L <> Nil Then Begin Emit(IR_POP, 4, 0, 0); GenVal(N^.L); End
    Else CallAlloc(AllocFunc(T, True, N^.Aux2 = 1));
    Emit(IR_STLOC, Slot, M_I4, 4);
    If Cls Then
    Begin
      { cookie : nombre d'elements }
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_LDLOC, CntSlot, M_I4, 4);
      Emit(IR_STIND, 0, M_I4, 4);
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_ADDI, 4, 0, 0);
      Emit(IR_STLOC, Slot, M_I4, 4);
    End;
    { valeurs initiales }
    K := 0;
    A := N^.Args;
    While A <> Nil Do
    Begin
      D.Kind := D_PTR; D.Ofs := Slot; D.Add := K * Sz;
      GenInitAt(D, T, A, IK_LIST);
      A := A^.Next;
      Inc(K);
    End;
    If (N^.Sym <> Nil) Then
    Begin
      { constructeur par defaut des elements restants }
      Lp := NewLabel; Le := NewLabel;
      D.Kind := D_PTR; D.Ofs := LocalAlloc(4, 4); D.Add := 0;
      Emit(IR_LDLOC, Slot, M_I4, 4);
      If K > 0 Then Emit(IR_ADDI, K * Sz, 0, 0);
      Emit(IR_STLOC, D.Ofs, M_I4, 4);
      If K > 0 Then
      Begin
        Emit(IR_LDLOC, CntSlot, M_I4, 4);
        Emit(IR_ADDI, -K, 0, 0);
        Emit(IR_STLOC, CntSlot, M_I4, 4);
      End;
      EmitLabel(Lp);
      Emit(IR_LDLOC, CntSlot, M_I4, 4);
      Emit(IR_PUSHI, 0, 0, 0);
      Emit4(IR_JCMP, Le, CC_LE, OK_I4, 0);
      CallCtorAt(D, N^.Sym, Nil);
      Emit(IR_LDLOC, D.Ofs, M_I4, 4);
      Emit(IR_ADDI, Sz, 0, 0);
      Emit(IR_STLOC, D.Ofs, M_I4, 4);
      Emit(IR_LDLOC, CntSlot, M_I4, 4);
      Emit(IR_ADDI, -1, 0, 0);
      Emit(IR_STLOC, CntSlot, M_I4, 4);
      Emit(IR_JMP, Lp, 0, 0);
      EmitLabel(Le);
    End
    Else If (N^.Aux3 = 1) And (N^.Args = Nil) Then
    Begin
      { new T[n]() : mise a zero }
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_PUSHI, 0, 0, 0);
      Emit(IR_LDLOC, CntSlot, M_I4, 4);
      Emit(IR_PUSHI, Sz, 0, 0);
      Emit(IR_BIN, BO_MUL, OK_U4, 0);
      Emit(IR_INTR, INX_MEMSET, 0, 0);
    End;
    Emit(IR_LDLOC, Slot, M_I4, 4);
    Exit;
  End;
  { new T(...) }
  If N^.L <> Nil Then GenVal(N^.L)
  Else
  Begin
    Emit(IR_PUSHI, TypeSize(T), 0, 0);
    CallAlloc(AllocFunc(T, False, N^.Aux2 = 1));
  End;
  Emit(IR_STLOC, Slot, M_I4, 4);
  D.Kind := D_PTR; D.Ofs := Slot; D.Add := 0;
  If N^.Args <> Nil Then
  Begin
    If Cls Then GenConstructAt(D, N^.Args)
    Else GenInitAt(D, T, N^.Args, IK_EXPR);
  End
  Else If Cls And Not ClassOf(T)^.TrivCtor Then GenInitAt(D, T, Nil, IK_NONE);
  Emit(IR_LDLOC, Slot, M_I4, 4);
End;

Procedure GenDelete(N : PNode);
Var T : PType; Slot, Top, Cnt, Lp, Le, Sz : LongInt; C : PClassInfo; S : PSym; L : LongInt; D : TDest;
Begin
  T := Unqual(N^.L^.Ty);
  If T^.Kind <> TY_PTR Then Begin GenDiscard(N^.L); Exit; End;
  T := Unqual(T^.Base);
  Slot := LocalAlloc(4, 4);
  GenVal(N^.L);
  Emit(IR_STLOC, Slot, M_I4, 4);
  L := NewLabel;
  Emit(IR_LDLOC, Slot, M_I4, 4);
  Emit(IR_JF, L, 0, 0);
  C := ClassOf(T);
  If N^.Aux = 1 Then
  Begin
    If C <> Nil Then
    Begin
      Sz := TypeSize(T);
      Cnt := LocalAlloc(4, 4);
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_LDIND, -4, M_I4, 4);
      Emit(IR_STLOC, Cnt, M_I4, 4);
      If NeedsDtor(T) Then
      Begin
        Lp := NewLabel; Le := NewLabel;
        EmitLabel(Lp);
        Emit(IR_LDLOC, Cnt, M_I4, 4);
        Emit(IR_PUSHI, 0, 0, 0);
        Emit4(IR_JCMP, Le, CC_LE, OK_I4, 0);
        Emit(IR_LDLOC, Cnt, M_I4, 4);
        Emit(IR_ADDI, -1, 0, 0);
        Emit(IR_STLOC, Cnt, M_I4, 4);
        Emit(IR_LDLOC, Slot, M_I4, 4);
        Emit(IR_LDLOC, Cnt, M_I4, 4);
        Emit(IR_PUSHI, Sz, 0, 0);
        Emit(IR_BIN, BO_MUL, OK_I4, 0);
        Emit(IR_BIN, BO_ADD, OK_I4, 0);
        CallDtorOn(T);
        Emit(IR_JMP, Lp, 0, 0);
        EmitLabel(Le);
      End;
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_ADDI, -4, 0, 0);
    End
    Else Emit(IR_LDLOC, Slot, M_I4, 4);
    S := FreeFunc(T, True, False);
    If S <> Nil Then Emit(IR_CALL, FnOfSym(S), VK_NONE, 0) Else Emit(IR_POP, 4, 0, 0);
    EmitLabel(L);
    Exit;
  End;
  Top := Slot;
  If (C <> Nil) Then
  Begin
    EnsureComplete(T);
    If C^.Poly Then
    Begin
      { debut de l'objet complet : this + [vptr - 8] }
      Top := LocalAlloc(4, 4);
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_LDIND, 0, M_I4, 4);
      Emit(IR_LDIND, -8, M_I4, 4);
      Emit(IR_BIN, BO_ADD, OK_I4, 0);
      Emit(IR_STLOC, Top, M_I4, 4);
    End;
    If NeedsDtor(T) Then
    Begin
      S := DtorOf(T);
      If (S <> Nil) And (S^.Flags And SF_VIRTUAL <> 0) Then
      Begin
        Emit(IR_LDLOC, Slot, M_I4, 4);
        If S^.VGrp < C^.NG Then If C^.G[S^.VGrp].Ofs <> 0 Then Emit(IR_ADDI, C^.G[S^.VGrp].Ofs, 0, 0);
        Emit(IR_DUP, 4, 0, 0);
        Emit(IR_LDIND, 0, M_I4, 4);
        Emit(IR_LDIND, 4 * S^.VSlot, M_I4, 4);
        Emit(IR_CALLP, VK_NONE, 0, 0);
      End
      Else
      Begin
        Emit(IR_LDLOC, Slot, M_I4, 4);
        CallDtorOn(T);
      End;
    End;
  End;
  Emit(IR_LDLOC, Top, M_I4, 4);
  S := FreeFunc(T, False, False);
  If S <> Nil Then Emit(IR_CALL, FnOfSym(S), VK_NONE, 0) Else Emit(IR_POP, 4, 0, 0);
  EmitLabel(L);
End;

Procedure GenThrow(N : PNode);
Var T : PType; Slot : LongInt; D : TDest; S : PSym; E : PNode;
Begin
  If N^.L = Nil Then
  Begin
    CallLibIR('__cppc_rethrow', VK_NONE);
    Exit;
  End;
  E := N^.L;
  T := Unqual(NoRef(E^.Ty));
  If T^.Kind = TY_ARRAY Then T := PtrTo(T^.Base);
  If T^.Kind = TY_FUNC Then T := PtrTo(T);
  If T^.Kind = TY_NULLPTR Then T := TyVoidP;
  EnsureComplete(T);
  Slot := LocalAlloc(4, 4);
  Emit(IR_PUSHI, TypeSize(T), 0, 0);
  Emit(IR_PUSHDATA, TypeInfoOfs(T), 0, 0);
  If NeedsDtor(T) Then Emit(IR_PUSHFN, FnOfSym(DtorOf(T)), 0, 0) Else Emit(IR_PUSHI, 0, 0, 0);
  CallLibIR('__cppc_alloc_exc', VK_I4);
  Emit(IR_STLOC, Slot, M_I4, 4);
  D.Kind := D_PTR; D.Ofs := Slot; D.Add := 0;
  If ClassOf(T) <> Nil Then
  Begin
    { une variable locale lancee : deplacement prefere }
    If (E^.Op = N_VAR) And (E^.Sym <> Nil) And (E^.Sym^.Stor = ST_LOCAL) And Not IsRef(E^.Sym^.Ty) Then E^.Xv := True;
    GenInitAt(D, T, E, IK_EXPR);
  End
  Else GenInitAt(D, T, Decay(E), IK_EXPR);
  Emit(IR_LDLOC, Slot, M_I4, 4);
  CallLibIR('__cppc_throw', VK_NONE);
End;

{ ---------------- expression complete ---------------- }

Procedure GenFullDiscard(N : PNode);
Var Mark : LongInt;
Begin
  Mark := G.NTemp;
  GenDiscard(N);
  TempsDestroy(Mark);
End;
{ ==================================================================== }
{ Partie 8 - Instructions, fonctions, exceptions, lambdas              }
{ ==================================================================== }
{ Les instructions sont analysees et traduites en une seule passe : un }
{ corps de fonction est relu (jetons BodyS..BodyE) au moment ou la     }
{ fonction est traduite. La pile de nettoyage (G.Clean) decrit ce que  }
{ la sortie d'une portee doit faire : detruire un objet local, quitter }
{ un bloc try (TRYLEAVE) ou terminer un gestionnaire (end_catch).      }
{ Un objet local a destructeur est protege par un gestionnaire en      }
{ ligne qui le detruit puis relance l'exception (remontee de pile).    }
{ ==================================================================== }

Type
  TCaseRec = Record
    V : Int64;
    L : LongInt;
  End;
  TCaseArr = Array[0..$FFFFF] Of TCaseRec;
  PCaseArr = ^TCaseArr;

  TLamRec = Record
    T : PType;                { classe de fermeture }
    DefMode : LongInt;        { 0 aucune capture par defaut, 1 [=], 2 [&] }
    OuterLevel : LongInt;     { niveau de la fonction englobante }
    OuterThis : PSym;         { this de la fonction englobante }
    BodyThis : PSym;          { this du corps de la lambda }
    InitHead, InitTail : PNode;
  End;

Var
  Cases : PCaseArr;
  CaseCnt, CaseCap : LongInt;
  SwBase, SwDefault : LongInt;
  InSwitch : Boolean;
  GLabNames, GLabIds, GLabDef : PLongArr;
  GLabCnt, GLabCap, GLabCap2, GLabCap3 : LongInt;
  Lams : Array[1..16] Of TLamRec;

Procedure ParseStatement; Forward;
Procedure ParseCompound; Forward;
Procedure GenCtorPrologue(S : PSym); Forward;
Procedure GenDtorPrologue(S : PSym); Forward;
Procedure GenDtorEpilogue(S : PSym); Forward;
Procedure GenImplicitBody(S : PSym); Forward;

{ ---------------- pile de nettoyage ---------------- }

Procedure CleanPush(Kind, Slot, TryOfs : LongInt; Ty : PType);
Begin
  If G.NClean >= MAX_CLEAN Then Begin Err('trop de blocs imbriqu' + #130 + 's'); Exit; End;
  Inc(G.NClean);
  G.Clean[G.NClean].Kind := Kind;
  G.Clean[G.NClean].Slot := Slot;
  G.Clean[G.NClean].TryOfs := TryOfs;
  G.Clean[G.NClean].Ty := Ty;
  G.Clean[G.NClean].Flag := 0;
End;

Procedure EmitCleanOne(I : LongInt);
Begin
  With G.Clean[I] Do
    Case Kind Of
      CK_DTOR :
        Begin
          If TryOfs <> 0 Then Emit(IR_TRYLEAVE, TryOfs, 0, 0);
          Emit(IR_LDLOCA, Slot, 0, 0);
          CallDtorOn(Ty);
        End;
      CK_DTORP :
        Begin
          If TryOfs <> 0 Then Emit(IR_TRYLEAVE, TryOfs, 0, 0);
          Emit(IR_LDLOC, Slot, M_I4, 4);
          CallDtorOn(Ty);
        End;
      CK_TRY : Emit(IR_TRYLEAVE, TryOfs, 0, 0);
      CK_CATCH :
        Begin
          Emit(IR_TRYLEAVE, TryOfs, 0, 0);
          CallLibIR('__cppc_end_catch', VK_NONE);
        End;
    End;
End;

Procedure EmitCleanTo(Depth : LongInt);
Var I : LongInt;
Begin
  For I := G.NClean DownTo Depth + 1 Do EmitCleanOne(I);
End;

Procedure PopCleanTo(Depth : LongInt);
Begin
  EmitCleanTo(Depth);
  If G.NClean > Depth Then G.NClean := Depth;
End;

{ protege l'objet local (case Slot, ou adresse dans Slot si ByPtr) contre
  une exception : gestionnaire en ligne qui le detruit et relance }
Procedure ProtectObj(Slot : LongInt; T : PType; ByPtr : Boolean);
Var R, Lh, Lc, E : LongInt;
Begin
  R := LocalAlloc(16, 4);
  Lh := NewLabel; Lc := NewLabel;
  Emit(IR_TRYENTER, R, Lh, 0);
  Emit(IR_JMP, Lc, 0, 0);
  EmitLabel(Lh);
  Emit(IR_CATCH, 0, 0, 0);
  E := LocalAlloc(4, 4);
  Emit(IR_STLOC, E, M_I4, 4);
  If ByPtr Then Emit(IR_LDLOC, Slot, M_I4, 4) Else Emit(IR_LDLOCA, Slot, 0, 0);
  CallDtorOn(T);
  Emit(IR_LDLOC, E, M_I4, 4);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
  EmitLabel(Lc);
  If ByPtr Then CleanPush(CK_DTORP, Slot, R, T) Else CleanPush(CK_DTOR, Slot, R, T);
End;

{ ---------------- portees ---------------- }

Procedure PushBlock;
Begin
  CurScope := NewScope(SC_BLOCK, CurScope);
End;

Procedure PopBlock;
Begin
  If CurScope^.Parent <> Nil Then CurScope := CurScope^.Parent;
End;

{ ---------------- initialisation statique (donnees constantes) ---------------- }

Procedure PutBytes(Ofs : LongInt; V : Int64; Sz : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Sz - 1 Do
  Begin
    DataB.P^[Ofs + I] := Byte(V And $FF);
    V := V Shr 8;
  End;
End;

{ adresse constante : chaine, variable globale, fonction (+ decalage) }
Function StaticAddr(N : PNode; Var Kind, Target : LongInt; Wr : Boolean) : Boolean;
Var S : PSym; V : Int64; K2, T2 : LongInt;
Begin
  StaticAddr := False;
  While (N^.Op = N_CAST) And (N^.L <> Nil) And IsPtr(N^.Ty) Do N := N^.L;
  Case N^.Op Of
    N_STR :
      Begin
        Kind := FX_DATA;
        If Wr Then Target := StrData(N^.Aux, N^.Aux2 <> 0) Else Target := 0;
        StaticAddr := True;
      End;
    N_DECAY, N_ADDR :
      Begin
        If N^.L = Nil Then Exit;
        If N^.L^.Op = N_STR Then Begin StaticAddr := StaticAddr(N^.L, Kind, Target, Wr); Exit; End;
        If N^.L^.Op = N_VAR Then
        Begin
          S := N^.L^.Sym;
          If (S = Nil) Then Exit;
          If S^.Kind = SK_FUNC Then
          Begin
            Kind := FX_FUNC;
            If Wr Then Target := FnOfSym(S) Else Target := 0;
            StaticAddr := True;
            Exit;
          End;
          If (S^.Kind <> SK_VAR) Or IsRef(S^.Ty) Then Exit;
          If (S^.Stor = ST_NONE) And (TypeSize(S^.Ty) > 0) Then GlobalStorage(S);
          If S^.Stor = ST_DATA Then Kind := FX_DATA
          Else If S^.Stor = ST_BSS Then Kind := FX_BSS
          Else Exit;
          Target := S^.Ofs;
          StaticAddr := True;
          Exit;
        End;
        If (N^.L^.Op = N_FIELD) Or (N^.L^.Op = N_DEREF) Then
        Begin
          { &tab[3], &s.champ : adresse de base + decalage }
          If N^.L^.Op = N_FIELD Then
          Begin
            If StaticAddr(MakeAddr(N^.L^.L), Kind, Target, Wr) Then
            Begin
              Target := Target + N^.L^.Aux;
              StaticAddr := True;
            End;
            Exit;
          End;
          StaticAddr := StaticAddr(N^.L^.L, Kind, Target, Wr);
          Exit;
        End;
      End;
    N_FUNCADDR :
      Begin
        Kind := FX_FUNC;
        If Wr Then Target := FnOfSym(N^.Sym) Else Target := 0;
        StaticAddr := True;
      End;
    N_VAR :
      If (N^.Sym <> Nil) And (N^.Sym^.Kind = SK_FUNC) Then
      Begin
        Kind := FX_FUNC;
        If Wr Then Target := FnOfSym(N^.Sym) Else Target := 0;
        StaticAddr := True;
      End;
    N_PTRADD :
      If ConstEval(N^.R, V) Then
        If StaticAddr(N^.L, K2, T2, Wr) And (K2 <> FX_FUNC) Then
        Begin
          Kind := K2;
          If N^.Aux2 = 1 Then Target := T2 - LongInt(V) * N^.Aux Else Target := T2 + LongInt(V) * N^.Aux;
          StaticAddr := True;
        End;
  End;
End;

Function StaticInitAt(Ofs : LongInt; T : PType; Init : PNode; Kind : LongInt; Wr : Boolean) : Boolean;
Var U, ET : PType; N, E : PNode; V : Int64; D : Double; F : Single; Sz, I, K, FK, FTg : LongInt; C : PClassInfo;
    Fld : PSym;
Begin
  StaticInitAt := False;
  U := Unqual(T);
  If IsRef(T) Then Exit;
  If Init = Nil Then
  Begin
    If ClassOf(U) <> Nil Then
    Begin
      EnsureComplete(U);
      If Not ClassOf(U)^.TrivCtor Then Exit;
    End;
    If U^.Kind = TY_ARRAY Then
    Begin
      ET := U;
      While Unqual(ET)^.Kind = TY_ARRAY Do ET := Unqual(ET)^.Base;
      If (ClassOf(ET) <> Nil) And Not ClassOf(ET)^.TrivCtor Then Exit;
    End;
    StaticInitAt := True;
    Exit;
  End;
  If U^.Kind = TY_ARRAY Then
  Begin
    ET := U^.Base;
    Sz := TypeSize(ET);
    If Init^.Op = N_STR Then
    Begin
      If Not IsIntegral(ET) Then Exit;
      K := SLitLen^[Init^.Aux];
      If K > TypeSize(U) Then K := TypeSize(U);
      If Wr Then For I := 0 To K - 1 Do DataB.P^[Ofs + I] := SPool^[SLitStart^[Init^.Aux] + I];
      StaticInitAt := True;
      Exit;
    End;
    If Init^.Op <> N_INITLIST Then Exit;
    If (Init^.Aux2 = 1) And (Init^.Args^.Op = N_STR) Then
    Begin
      StaticInitAt := StaticInitAt(Ofs, U, Init^.Args, Kind, Wr);
      Exit;
    End;
    If (ClassOf(ET) <> Nil) And (Init^.Aux2 < U^.ArrN) Then
      If Not ClassOf(ET)^.TrivCtor Then Exit;
    E := Init^.Args;
    K := 0;
    While E <> Nil Do
    Begin
      If E^.Aux3 < 0 Then K := -1 - E^.Aux3;
      If (U^.ArrN >= 0) And (K >= U^.ArrN) Then Exit;
      N := E^.Next;
      E^.Next := Nil;
      If Not StaticInitAt(Ofs + K * Sz, ET, E, IK_LIST, Wr) Then Begin E^.Next := N; Exit; End;
      E^.Next := N;
      Inc(K);
      E := N;
    End;
    StaticInitAt := True;
    Exit;
  End;
  If U^.Kind = TY_CLASS Then
  Begin
    EnsureComplete(U);
    C := ClassOf(U);
    If Not IsAggregate(U) Or (Init^.Op <> N_INITLIST) Or Not C^.TrivCtor Then Exit;
    If C^.IsUnion And (Init^.Aux2 > 1) Then Exit;
    E := Init^.Args;
    K := 0;
    While E <> Nil Do
    Begin
      If E^.Aux3 > 0 Then
        For I := 0 To C^.NF - 1 Do If C^.FArr[I]^.Name = E^.Aux3 Then K := I;
      If K >= C^.NF Then Exit;
      Fld := C^.FArr[K];
      N := E^.Next;
      E^.Next := Nil;
      If Not StaticInitAt(Ofs + Fld^.Ofs, Fld^.Ty, E, IK_LIST, Wr) Then Begin E^.Next := N; Exit; End;
      E^.Next := N;
      Inc(K);
      E := N;
    End;
    StaticInitAt := True;
    Exit;
  End;
  { scalaire }
  If Init^.Op = N_INITLIST Then
  Begin
    If Init^.Aux2 = 0 Then Begin StaticInitAt := True; Exit; End;
    If Init^.Aux2 > 1 Then Exit;
    Init := Init^.Args;
  End;
  If (Init^.Op <> N_OVL) And (Init^.Ty <> Nil) And (Init^.Ty^.Kind = TY_ERR) Then Exit;
  N := ConvertTo(Init, U, Kind = IK_PAREN);
  If N^.Ty^.Kind = TY_ERR Then Exit;
  Sz := TypeSize(U);
  If IsFloat(U) Then
  Begin
    If Not ConstEvalF(N, D) Then Exit;
    If Wr Then
    Begin
      If Sz = 4 Then
      Begin
        F := D;
        Move(F, DataB.P^[Ofs], 4);
      End
      Else Move(D, DataB.P^[Ofs], 8);
    End;
    StaticInitAt := True;
    Exit;
  End;
  If ConstEval(N, V) Then
  Begin
    If Unqual(U)^.Kind = TY_BOOL Then If V <> 0 Then V := 1;
    If Wr Then PutBytes(Ofs, V, Sz);
    StaticInitAt := True;
    Exit;
  End;
  If (U^.Kind = TY_PTR) And StaticAddr(N, FK, FTg, Wr) Then
  Begin
    If Wr Then
    Begin
      AddFix(True, Ofs, FK, FTg);
      If (FK = FX_DATA) Or (FK = FX_BSS) Then BufPutD(DataB, Ofs, FTg) Else BufPutD(DataB, Ofs, 0);
    End;
    StaticInitAt := True;
  End;
End;

Function TryStaticInit(Ofs : LongInt; T : PType; Init : PNode; Kind : LongInt) : Boolean;
Var Ok : Boolean;
Begin
  Inc(Suppress);
  Ok := StaticInitAt(Ofs, T, Init, Kind, False);
  Dec(Suppress);
  If Ok Then Ok := StaticInitAt(Ofs, T, Init, Kind, True);
  TryStaticInit := Ok;
End;

{ ---------------- fonctions d'initialisation des globales ---------------- }

Procedure ExtraAdd(F : LongInt);
Begin
  If ExtraCnt >= ExtraCap Then Grow(Pointer(ExtraInit), ExtraCap, ExtraCnt + 1, 4);
  ExtraInit^[ExtraCnt] := F;
  Inc(ExtraCnt);
End;

{ debut et fin d'une petite fonction d'initialisation (code des globales) }
Procedure InitFnBegin(Var C : TGenCtx; Const Nm : String);
Begin
  SaveCtx(C);
  G.Fn_ := FuncNew(FK_SUB);
  Fn^[G.Fn_]^.Name := Copy('init ' + Nm, 1, 63);
  CurFn := G.Fn_;
  Inc(FuncLevelCnt);
  G.Level := FuncLevelCnt;
  G.ParamEnd := 8;
  G.Checks := Not NoChecks;
End;

Procedure InitFnEnd(Var C : TGenCtx);
Begin
  TempsDestroy(0);
  Emit(IR_RET, 0, VK_NONE, 0);
  Fn^[G.Fn_]^.Done := True;
  ExtraAdd(G.Fn_);
  BackendFunc(G.Fn_);
  RestoreCtx(C);
End;

Procedure GlobalVarInit(S : PSym; Init : PNode; InitKind : LongInt);
Var C : TGenCtx; D : TDest; T : PType; Dt : PSym; SaveNE : LongInt;
Begin
  If (S^.Stor <> ST_DATA) And (S^.Stor <> ST_BSS) Then Exit;
  T := S^.Ty;
  If (S^.Stor = ST_DATA) And Not IsRef(T) Then
    If TryStaticInit(S^.Ofs, T, Init, InitKind) Then
      If Not NeedsDtor(T) Then Exit
      Else
      Begin
        InitFnBegin(C, NameOf(S^.Name));
        Emit(IR_PUSHFN, FnOfSym(DtorOf(T)), 0, 0);
        Emit(IR_PUSHDATA, S^.Ofs, 0, 0);
        CallLibIR('__cppc_atexit_dtor', VK_NONE);
        InitFnEnd(C);
        Exit;
      End;
  SaveNE := NoEmit;
  NoEmit := 0;
  InitFnBegin(C, NameOf(S^.Name));
  If S^.Stor = ST_DATA Then D.Kind := D_DATA Else D.Kind := D_BSS;
  D.Ofs := S^.Ofs; D.Add := 0;
  ExtSlot := 0;
  GenInitAt(D, T, Init, InitKind);
  If (ExtSlot <> 0) And NeedsDtor(ExtTy) Then
    Warn('temporaire li' + #130 + ' ' + #133 + ' une r' + #130 + 'f' + #130 + 'rence globale : d' + #130 + 'truit trop t' + #147 + 't');
  If ExtSlot <> 0 Then TempRegister(ExtSlot, ExtTy);
  ExtSlot := 0;
  If Not IsRef(T) And NeedsDtor(T) Then
  Begin
    Dt := DtorOf(T);
    If Unqual(T)^.Kind = TY_ARRAY Then Dt := Nil;
    If Dt <> Nil Then
    Begin
      Emit(IR_PUSHFN, FnOfSym(Dt), 0, 0);
      PushDest(D);
      CallLibIR('__cppc_atexit_dtor', VK_NONE);
    End;
  End;
  InitFnEnd(C);
  NoEmit := SaveNE;
End;

{ ---------------- declarations locales ---------------- }

Function NewLocal(Name : LongInt; T : PType; Ln, Cl : LongInt) : PSym;
Var S : PSym;
Begin
  S := NewSym(SK_VAR, Name);
  S^.Ty := T;
  S^.Stor := ST_LOCAL;
  S^.Lev := G.Level;
  S^.Ln := Ln; S^.Cl := Cl;
  If IsRef(T) Then S^.Ofs := LocalAlloc(4, 4)
  Else S^.Ofs := LocalAlloc(Round4(TypeSize(T)), TypeAlign(T));
  NewLocal := S;
End;

Procedure CheckRedecl(Name : LongInt);
Var Old : PSym;
Begin
  If Name = 0 Then Exit;
  Old := FindLocal(CurScope, Name);
  While (Old <> Nil) And Not ((Old^.Scope = CurScope) And (Old^.Name = Name)) Do Old := Old^.HNext;
  If (Old <> Nil) And (Old^.Kind = SK_VAR) Then Err('variable red' + #130 + 'finie : ' + NameOf(Name));
End;

{ variable locale initialisee ; rend le symbole }
Function LocalVar(Name : LongInt; T : PType; Init : PNode; Kind, Ln, Cl : LongInt) : PSym;
Var S : PSym; D : TDest; Mark : LongInt;
Begin
  LocalVar := Nil;
  If Kind <> IK_NONE Then
  Begin
    T := CompleteArrayType(T, Init, Kind);
    If HasAuto(T) Then T := DeduceAuto(T, Init, Kind);
  End
  Else If HasAuto(T) Then Begin Err('auto sans initialiseur'); T := TyInt; End;
  If (Unqual(T)^.Kind = TY_VOID) Then Begin Err('variable de type void'); Exit; End;
  If Not IsRef(T) And (ClassOf(T) <> Nil) Then
  Begin
    EnsureComplete(T);
    If Not IsComplete(T) Then Begin Err('variable de type incomplet : ' + TypeStr(T)); Exit; End;
    If ClassOf(T)^.Abstract Then Err('variable d''une classe abstraite : ' + TypeStr(T));
  End;
  If (Unqual(T)^.Kind = TY_ARRAY) And (Unqual(T)^.ArrN < 0) Then
  Begin
    Err('taille du tableau inconnue : ' + NameOf(Name));
    T := ArrayOf(Unqual(T)^.Base, 1);
  End;
  CheckRedecl(Name);
  S := NewLocal(Name, T, Ln, Cl);
  Mark := G.NTemp;
  ExtSlot := 0;
  DestLocal(D, S^.Ofs);
  GenInitAt(D, T, Init, Kind);
  If (ExtSlot <> 0) Then
  Begin
    { temporaire lie a la reference : detruit a la fin de la portee }
    If NeedsDtor(ExtTy) Then ProtectObj(ExtSlot, ExtTy, False);
    ExtSlot := 0;
  End;
  TempsDestroy(Mark);
  AddSym(CurScope, S);
  If Not IsRef(T) And NeedsDtor(T) Then ProtectObj(S^.Ofs, T, False);
  LocalVar := S;
End;

{ variable statique locale : initialisee une fois (garde en zone a zero) }
Procedure LocalStatic(Var DS : TDeclSpec; Name : LongInt; T : PType; Init : PNode; Kind : LongInt);
Var S : PSym; Guard, Ld : LongInt; D : TDest; Mark : LongInt; V : Int64; Dt : PSym;
Begin
  If Kind <> IK_NONE Then
  Begin
    T := CompleteArrayType(T, Init, Kind);
    If HasAuto(T) Then T := DeduceAuto(T, Init, Kind);
  End;
  S := NewSym(SK_VAR, Name);
  S^.Ty := T;
  S^.Flags := SF_STATIC;
  S^.Ln := CurLn; S^.Cl := CurCl;
  AddSym(CurScope, S);
  GlobalStorage(S);
  If S^.Stor = ST_NONE Then Exit;
  If T^.Cnst And IsScalar(T) And (Kind = IK_EXPR) And ConstEval(Init, V) Then
  Begin
    S^.Flags := S^.Flags Or SF_HASCONST;
    S^.CVal := V;
  End;
  If (S^.Stor = ST_DATA) And Not IsRef(T) And Not NeedsDtor(T) Then
    If TryStaticInit(S^.Ofs, T, Init, Kind) Then Exit;
  Guard := BssAlloc(4, 4);
  Ld := NewLabel;
  Emit(IR_LDBSS, Guard, M_I4, 4);
  Emit(IR_JT, Ld, 0, 0);
  Emit(IR_PUSHI, 1, 0, 0);
  Emit(IR_STBSS, Guard, M_I4, 4);
  If S^.Stor = ST_DATA Then D.Kind := D_DATA Else D.Kind := D_BSS;
  D.Ofs := S^.Ofs; D.Add := 0;
  Mark := G.NTemp;
  Inc(CondDepth);
  GenInitAt(D, T, Init, Kind);
  Dec(CondDepth);
  ExtSlot := 0;
  TempsDestroy(Mark);
  If Not IsRef(T) And NeedsDtor(T) And (Unqual(T)^.Kind <> TY_ARRAY) Then
  Begin
    Dt := DtorOf(T);
    If Dt <> Nil Then
    Begin
      Emit(IR_PUSHFN, FnOfSym(Dt), 0, 0);
      PushDest(D);
      CallLibIR('__cppc_atexit_dtor', VK_NONE);
    End;
  End;
  EmitLabel(Ld);
End;

Function IsDeclStatement : Boolean;
Var Save, SaveH : LongInt; T : PType; K : LongInt;
Begin
  IsDeclStatement := True;
  Case TK Of
    K_STATIC, K_EXTERN, K_REGISTER, K_TYPEDEF, K_CONSTEXPR, K_THREAD_LOCAL, K_INLINE, K_MUTABLE,
    K_CONST, K_VOLATILE, K_VOID, K_BOOL, K_CHAR, K_WCHAR, K_CHAR16, K_CHAR32, K_SHORT, K_INT, K_LONG,
    K_FLOAT, K_DOUBLE, K_SIGNED, K_UNSIGNED, K_CLASS, K_STRUCT, K_UNION, K_ENUM, K_AUTO,
    K_TYPENAME, K_INT64 : Exit;
    K_DECLTYPE : Exit;
    T_ID, T_SCOPE :
      Begin
        If (TK = T_ID) And (TKAt(1) = T_COLON) Then Begin IsDeclStatement := False; Exit; End;
        If Not StartsType Then Begin IsDeclStatement := False; Exit; End;
        Save := TP; SaveH := HalfGT;
        Inc(Suppress);
        If ParseNamedType(T, True) Then
        Begin
          K := TK;
          Case K Of
            T_LPAR : IsDeclStatement := (TKAt(1) = T_STAR) Or (TKAt(1) = T_AMP) Or (TKAt(1) = T_ANDAND);
            T_DOT, T_ARROW, T_ASSIGN, T_LBRC, T_INC, T_DEC, T_SEMI, T_SCOPE, T_RPAR, T_COMMA,
            T_LBRK : IsDeclStatement := False;
          End;
        End
        Else IsDeclStatement := False;
        Dec(Suppress);
        TP := Save; HalfGT := SaveH;
        Exit;
      End;
  End;
  IsDeclStatement := False;
End;

{ declaration dans un bloc ; Single : une seule variable (condition) -> symbole }
Function ParseLocalDecl(Single : Boolean) : PSym;
Var DS : TDeclSpec; DN : TDeclName; T, Base : PType; S : PSym; Init : PNode; Kind : LongInt;
Begin
  ParseLocalDecl := Nil;
  If TK = K_USING Then Begin ParseUsing(CurScope); Exit; End;
  If TK = K_STATIC_ASSERT Then Begin ParseStaticAssert; Exit; End;
  If (TK = K_NAMESPACE) Then Begin ParseNamespace; Exit; End;
  ParseDeclSpec(DS, False);
  If (TK = T_SEMI) And Not Single Then Begin Next; Exit; End;
  Base := DS.Ty;
  If Base = Nil Then Base := TyInt;
  Repeat
    FillChar(DN, SizeOf(DN), 0);
    AllowInitParen := Not DS.IsTypedef;
    T := ParseDeclarator(Base, DN, False);
    AllowInitParen := False;
    If ErrLimitHit Then Exit;
    If DS.IsTypedef Then DeclareTypedef(CurScope, DN.Name, T)
    Else If (T <> Nil) And (T^.Kind = TY_FUNC) Then
    Begin
      { declaration de fonction dans un bloc : portee de l'espace de noms }
      S := DeclareFunc(NsScope(CurScope), DS, DN, T);
      If (S <> Nil) And (FindLocal(CurScope, DN.Name) = Nil) Then
      Begin
        { visible dans le bloc par un alias }
      End;
    End
    Else If DN.Name = 0 Then Err('nom de variable attendu')
    Else If DS.Flags And SF_EXTERN <> 0 Then DeclareGlobalVar(NsScope(CurScope), DS, DN, T)
    Else
    Begin
      If (DS.Flags And SF_CONSTEXPR <> 0) And (T <> Nil) And Not T^.Cnst And Not IsRef(T) Then T := ConstOf(T);
      Init := ParseInitializer(Kind);
      If DS.Flags And SF_STATIC <> 0 Then LocalStatic(DS, DN.Name, T, Init, Kind)
      Else
      Begin
        S := LocalVar(DN.Name, T, Init, Kind, DN.Ln, DN.Cl);
        If Single Then Begin ParseLocalDecl := S; Exit; End;
      End;
    End;
  Until Not Accept(T_COMMA);
  If Not Single Then Expect(T_SEMI);
End;

{ ---------------- expressions dans les instructions ---------------- }

{ l'expression cree-t-elle des temporaires de classe ? }
Function HasTemps(N : PNode) : Boolean;
Var A : PNode;
Begin
  HasTemps := False;
  If N = Nil Then Exit;
  If (N^.Ty <> Nil) And (ClassOf(N^.Ty) <> Nil) And Not N^.Lv Then
    If NeedsDtor(N^.Ty) Then Begin HasTemps := True; Exit; End;
  If (N^.Op = N_CALL) Or (N^.Op = N_CONSTRUCT) Then
  Begin
    A := N^.Args;
    While A <> Nil Do
    Begin
      If (ClassOf(A^.Ty) <> Nil) Or HasTemps(A) Then Begin HasTemps := True; Exit; End;
      A := A^.Next;
    End;
  End;
  If HasTemps(N^.L) Or HasTemps(N^.R) Or HasTemps(N^.X) Then HasTemps := True;
End;

{ saut selon une condition (expression complete) }
Procedure GenFullCond(N : PNode; Lab : LongInt; JumpIf : Boolean);
Var Mark, Slot : LongInt;
Begin
  N := ToBool(N);
  If Not HasTemps(N) Then
  Begin
    Mark := G.NTemp;
    GenCond(N, Lab, JumpIf);
    TempsDestroy(Mark);
    Exit;
  End;
  Mark := G.NTemp;
  Slot := LocalAlloc(4, 4);
  GenVal(N);
  GenConvert(N^.Ty, TyBool);
  Emit(IR_STLOC, Slot, M_I4, 4);
  TempsDestroy(Mark);
  Emit(IR_LDLOC, Slot, M_I4, 4);
  If JumpIf Then Emit(IR_JT, Lab, 0, 0) Else Emit(IR_JF, Lab, 0, 0);
End;

{ condition de if/while/switch : expression ou declaration }
Function ParseCondition : PNode;
Var S : PSym;
Begin
  If IsDeclStatement Then
  Begin
    S := ParseLocalDecl(True);
    If S = Nil Then ParseCondition := ErrNode Else ParseCondition := VarNode(S);
  End
  Else ParseCondition := ParseExpr;
End;

{ ---------------- boucles ---------------- }

Procedure LoopPush(Brk, Cont : LongInt);
Begin
  If G.NLoop >= MAX_LOOPS Then Begin Err('trop de boucles imbriqu' + #130 + 'es'); Exit; End;
  Inc(G.NLoop);
  G.BrkLab[G.NLoop] := Brk;
  G.ContLab[G.NLoop] := Cont;
  G.BrkDepth[G.NLoop] := G.NClean;
  G.ContDepth[G.NLoop] := G.NClean;
End;

Procedure LoopPop;
Begin
  If G.NLoop > 0 Then Dec(G.NLoop);
End;

Procedure ParseIf;
Var C : PNode; Lelse, Lend, Mark : LongInt;
Begin
  Next;
  If TK = K_CONSTEXPR Then Next;
  Expect(T_LPAR);
  PushBlock;
  Mark := G.NClean;
  C := ParseCondition;
  Expect(T_RPAR);
  Lelse := NewLabel;
  GenFullCond(C, Lelse, False);
  ParseStatement;
  If TK = K_ELSE Then
  Begin
    Next;
    Lend := NewLabel;
    Emit(IR_JMP, Lend, 0, 0);
    EmitLabel(Lelse);
    ParseStatement;
    EmitLabel(Lend);
  End
  Else EmitLabel(Lelse);
  PopCleanTo(Mark);
  PopBlock;
End;

Procedure ParseWhile;
Var C : PNode; Ltop, Lend, Mark, Mark2, Lexit : LongInt;
Begin
  Next;
  Expect(T_LPAR);
  Ltop := NewLabel; Lend := NewLabel;
  PushBlock;
  Mark := G.NClean;
  EmitLabel(Ltop);
  C := ParseCondition;
  Expect(T_RPAR);
  Lexit := NewLabel;
  GenFullCond(C, Lexit, False);
  Mark2 := G.NClean;
  LoopPush(Lend, Ltop);
  { la variable de condition est detruite a chaque tour }
  G.BrkDepth[G.NLoop] := Mark;
  G.ContDepth[G.NLoop] := Mark;
  ParseStatement;
  LoopPop;
  EmitCleanTo(Mark);
  Emit(IR_JMP, Ltop, 0, 0);
  EmitLabel(Lexit);
  EmitCleanTo(Mark);
  G.NClean := Mark;
  EmitLabel(Lend);
  PopBlock;
End;

Procedure ParseDo;
Var C : PNode; Ltop, Lcont, Lend : LongInt;
Begin
  Next;
  Ltop := NewLabel; Lcont := NewLabel; Lend := NewLabel;
  EmitLabel(Ltop);
  LoopPush(Lend, Lcont);
  ParseStatement;
  LoopPop;
  If TK <> K_WHILE Then Err('while attendu apr' + #138 + 's do') Else Next;
  Expect(T_LPAR);
  EmitLabel(Lcont);
  C := ParseExpr;
  Expect(T_RPAR);
  Expect(T_SEMI);
  GenFullCond(C, Ltop, True);
  EmitLabel(Lend);
End;

{ for (decl : plage) }
Procedure ParseRangeFor(Var DS : TDeclSpec; Var DN : TDeclName; VT : PType; Mark : LongInt);
Var R, BN, EN, Cond, Elem, IncN : PNode; RT : PType; RS, BS, ES : PSym; Head : PSym;
    Ltop, Lcont, Lend, Mark2 : LongInt; Ref : PNode; N : LongInt;
Begin
  R := ParseExpr;
  Expect(T_RPAR);
  Ref := R;
  RT := Unqual(NoRef(R^.Ty));
  { __plage : reference sur l'objet (prolonge si temporaire) }
  RS := LocalVar(0, RRefTo(NoRef(R^.Ty)), R, IK_EXPR, CurLn, CurCl);
  If RS = Nil Then Begin ParseStatement; Exit; End;
  If R^.Lv Then RS^.Ty := RefTo(NoRef(R^.Ty));
  R := VarNode(RS);
  If RT^.Kind = TY_ARRAY Then
  Begin
    N := RT^.ArrN;
    BN := Decay(R);
    EN := BuildBinary(T_PLUS, Decay(VarNode(RS)), IntNode(N, TyInt), Ref);
  End
  Else If ClassOf(RT) <> Nil Then
  Begin
    If LookupInClass(RT, NmBegin) <> Nil Then
    Begin
      BN := CallOverload(OvlNode(LookupInClass(RT, NmBegin), R, False), Nil);
      EN := CallOverload(OvlNode(LookupInClass(RT, NmEnd), VarNode(RS), False), Nil);
    End
    Else
    Begin
      Head := Nil;
      NonMemberCands(Head, NmBegin, R, Nil);
      R^.Next := Nil;
      BN := CallOverload(OvlNode(Head, Nil, False), R);
      Head := Nil;
      R := VarNode(RS);
      NonMemberCands(Head, NmEnd, R, Nil);
      EN := CallOverload(OvlNode(Head, Nil, False), R);
    End;
  End
  Else
  Begin
    ErrN(Ref, 'for de plage sur un type qui n''est pas une plage : ' + TypeStr(RT));
    ParseStatement;
    Exit;
  End;
  BS := LocalVar(0, Unqual(NoRef(BN^.Ty)), BN, IK_EXPR, CurLn, CurCl);
  ES := LocalVar(0, Unqual(NoRef(EN^.Ty)), EN, IK_EXPR, CurLn, CurCl);
  If (BS = Nil) Or (ES = Nil) Then Begin ParseStatement; Exit; End;
  Ltop := NewLabel; Lcont := NewLabel; Lend := NewLabel;
  EmitLabel(Ltop);
  Cond := BuildBinary(T_NE, VarNode(BS), VarNode(ES), Ref);
  GenFullCond(Cond, Lend, False);
  PushBlock;
  Mark2 := G.NClean;
  Elem := BuildUnary(T_STAR, VarNode(BS), Ref);
  LocalVar(DN.Name, VT, Elem, IK_EXPR, DN.Ln, DN.Cl);
  LoopPush(Lend, Lcont);
  G.BrkDepth[G.NLoop] := Mark2;
  G.ContDepth[G.NLoop] := Mark2;
  ParseStatement;
  LoopPop;
  PopCleanTo(Mark2);
  PopBlock;
  EmitLabel(Lcont);
  IncN := BuildIncDec(True, False, VarNode(BS), Ref);
  GenFullDiscard(IncN);
  Emit(IR_JMP, Ltop, 0, 0);
  EmitLabel(Lend);
End;

Procedure ParseFor;
Var C, Step : PNode; Ltop, Lcont, Lend, Mark, StepS, StepE, SaveTP : LongInt;
    DS : TDeclSpec; DN : TDeclName; T : PType; Save, SaveH : LongInt; St : TParseState;
Begin
  Next;
  Expect(T_LPAR);
  PushBlock;
  Mark := G.NClean;
  { initialisation }
  If TK = T_SEMI Then Next
  Else If IsDeclStatement Then
  Begin
    { for de plage ? }
    Save := TP; SaveH := HalfGT;
    Inc(Suppress);
    ParseDeclSpec(DS, False);
    FillChar(DN, SizeOf(DN), 0);
    T := ParseDeclarator(DS.Ty, DN, False);
    Dec(Suppress);
    If TK = T_COLON Then
    Begin
      TP := Save; HalfGT := SaveH;
      ParseDeclSpec(DS, False);
      FillChar(DN, SizeOf(DN), 0);
      T := ParseDeclarator(DS.Ty, DN, False);
      Next;
      ParseRangeFor(DS, DN, T, Mark);
      PopCleanTo(Mark);
      PopBlock;
      Exit;
    End;
    TP := Save; HalfGT := SaveH;
    ParseLocalDecl(False);
  End
  Else
  Begin
    GenFullDiscard(ParseExpr);
    Expect(T_SEMI);
  End;
  Ltop := NewLabel; Lcont := NewLabel; Lend := NewLabel;
  EmitLabel(Ltop);
  If TK <> T_SEMI Then
  Begin
    C := ParseCondition;
    GenFullCond(C, Lend, False);
  End;
  Expect(T_SEMI);
  { pas : relu apres le corps }
  StepS := TP;
  While (TK <> T_RPAR) And (TK <> T_EOF) And (TK <> T_LBRC) Do
    If (TK = T_LPAR) Or (TK = T_LBRK) Then SkipBalanced Else Next;
  StepE := TP;
  Expect(T_RPAR);
  LoopPush(Lend, Lcont);
  ParseStatement;
  LoopPop;
  EmitLabel(Lcont);
  If StepE > StepS Then
  Begin
    SaveParse(St);
    TP := StepS;
    Step := ParseExpr;
    GenFullDiscard(Step);
    RestoreParse(St);
  End;
  Emit(IR_JMP, Ltop, 0, 0);
  EmitLabel(Lend);
  PopCleanTo(Mark);
  PopBlock;
End;

{ ---------------- switch ---------------- }

Procedure ParseSwitch;
Var C : PNode; T : PType; Slot, Ltab, Lend, Mark, SaveBase, SaveDef, I, Mark2 : LongInt; SaveIn : Boolean;
    VK, OK : LongInt; Lo, Hi : LongInt;
Begin
  Next;
  Expect(T_LPAR);
  PushBlock;
  Mark := G.NClean;
  C := ParseCondition;
  Expect(T_RPAR);
  If ClassOf(C^.Ty) <> Nil Then C := ClassToScalar(C);
  T := PromotedType(Unqual(NoRef(C^.Ty)));
  If Not IsIntegral(T) And Not IsEnum(T) Then
  Begin
    If C^.Ty^.Kind <> TY_ERR Then ErrN(C, 'switch sur une valeur non enti' + #138 + 're');
    T := TyInt;
  End;
  If IsEnum(T) Then T := TyInt;
  C := ConvertTo(C, T, True);
  VK := VKOf(T);
  Slot := LocalAlloc(8, 4);
  Mark2 := G.NTemp;
  GenVal(C);
  If VK = VK_I8 Then Emit(IR_STLOC, Slot, M_I8, 8) Else Emit(IR_STLOC, Slot, M_I4, 4);
  TempsDestroy(Mark2);
  Ltab := NewLabel; Lend := NewLabel;
  Emit(IR_JMP, Ltab, 0, 0);
  SaveBase := SwBase; SaveDef := SwDefault; SaveIn := InSwitch;
  SwBase := CaseCnt; SwDefault := 0; InSwitch := True;
  LoopPush(Lend, -1);
  ParseStatement;
  LoopPop;
  Emit(IR_JMP, Lend, 0, 0);
  EmitLabel(Ltab);
  OK := OKOf(T);
  For I := SwBase To CaseCnt - 1 Do
  Begin
    If VK = VK_I8 Then
    Begin
      Emit(IR_LDLOC, Slot, M_I8, 8);
      Lo := LongInt(Cases^[I].V And $FFFFFFFF);
      Hi := LongInt((Cases^[I].V Shr 32) And $FFFFFFFF);
      Emit(IR_PUSHL, Lo, Hi, 0);
    End
    Else
    Begin
      Emit(IR_LDLOC, Slot, M_I4, 4);
      Emit(IR_PUSHI, LongInt(Cases^[I].V And $FFFFFFFF), 0, 0);
    End;
    Emit4(IR_JCMP, Cases^[I].L, CC_EQ, OK, 0);
  End;
  If SwDefault <> 0 Then Emit(IR_JMP, SwDefault, 0, 0);
  EmitLabel(Lend);
  CaseCnt := SwBase;
  SwBase := SaveBase; SwDefault := SaveDef; InSwitch := SaveIn;
  PopCleanTo(Mark);
  PopBlock;
End;

Procedure ParseCase;
Var V : Int64; L, I : LongInt;
Begin
  Next;
  V := ParseConstInt;
  Expect(T_COLON);
  If Not InSwitch Then Begin Err('case hors d''un switch'); Exit; End;
  For I := SwBase To CaseCnt - 1 Do
    If Cases^[I].V = V Then Begin Err('case r' + #130 + 'p' + #130 + 't' + #130 + ' : ' + IStr(LongInt(V))); Break; End;
  L := NewLabel;
  If CaseCnt >= CaseCap Then Grow(Pointer(Cases), CaseCap, CaseCnt + 1, SizeOf(TCaseRec));
  Cases^[CaseCnt].V := V;
  Cases^[CaseCnt].L := L;
  Inc(CaseCnt);
  EmitLabel(L);
End;

{ ---------------- sauts ---------------- }

Function LabelOf(Name : LongInt; Def : Boolean) : LongInt;
Var I : LongInt;
Begin
  For I := G.LabBase To GLabCnt - 1 Do
    If GLabNames^[I] = Name Then
    Begin
      If Def Then
      Begin
        If GLabDef^[I] <> 0 Then Err('' + #130 + 'tiquette red' + #130 + 'finie : ' + NameOf(Name));
        GLabDef^[I] := 1;
      End;
      LabelOf := GLabIds^[I];
      Exit;
    End;
  If GLabCnt >= GLabCap Then Grow(Pointer(GLabNames), GLabCap, GLabCnt + 1, 4);
  If GLabCnt >= GLabCap2 Then Grow(Pointer(GLabIds), GLabCap2, GLabCnt + 1, 4);
  If GLabCnt >= GLabCap3 Then Grow(Pointer(GLabDef), GLabCap3, GLabCnt + 1, 4);
  GLabNames^[GLabCnt] := Name;
  GLabIds^[GLabCnt] := NewLabel;
  GLabDef^[GLabCnt] := Ord(Def);
  LabelOf := GLabIds^[GLabCnt];
  Inc(GLabCnt);
End;

Procedure CheckLabels;
Var I : LongInt;
Begin
  For I := G.LabBase To GLabCnt - 1 Do
    If GLabDef^[I] = 0 Then
    Begin
      Err('' + #130 + 'tiquette non d' + #130 + 'finie : ' + NameOf(GLabNames^[I]));
      EmitLabel(GLabIds^[I]);
    End;
  GLabCnt := G.LabBase;
End;

{ type du resultat deduit (lambda, auto) au premier return }
Procedure SetRetType(T : PType);
Var FT : PType; PT : TTypeArr; I : LongInt;
Begin
  If T = Nil Then T := TyVoid;
  T := Unqual(NoRef(T));
  If (T^.Kind = TY_ARRAY) Or (T^.Kind = TY_FUNC) Then T := DecayType(T);
  If T^.Kind = TY_NULLPTR Then T := TyNull;
  G.RetTy := T;
  G.AutoRet := False;
  FT := G.FS^.Ty;
  For I := 0 To FT^.NP - 1 Do PT[I] := FT^.PT^[I];
  G.FS^.Ty := FuncType(T, FT^.NP, PT, FT^.Variadic, FT^.FCnst);
  If ReturnsClass(G.FS^.Ty) Then G.HidSlot := G.ParamEnd
  Else If T^.Kind <> TY_VOID Then G.RetSlot := LocalAlloc(8, 4);
End;

Procedure ParseReturn;
Var E : PNode; T : PType; D : TDest; Mark : LongInt; S : PSym;
Begin
  Next;
  E := Nil;
  If TK <> T_SEMI Then
  Begin
    If TK = T_LBRC Then E := ParseBraceList Else E := ParseExpr;
  End;
  Expect(T_SEMI);
  If G.AutoRet Then
  Begin
    If E = Nil Then SetRetType(TyVoid)
    Else If E^.Op = N_INITLIST Then Begin ErrN(E, 'type du r' + #130 + 'sultat non d' + #130 + 'ductible d''une liste'); SetRetType(TyInt); End
    Else SetRetType(E^.Ty);
  End;
  T := G.RetTy;
  Mark := G.NTemp;
  If E <> Nil Then
  Begin
    If Unqual(T)^.Kind = TY_VOID Then
    Begin
      If Unqual(NoRef(E^.Ty))^.Kind <> TY_VOID Then ErrN(E, 'return avec une valeur dans une fonction void');
      GenDiscard(E);
    End
    Else If IsRef(T) Then
    Begin
      D.Kind := D_LOCAL; D.Ofs := G.RetSlot; D.Add := 0;
      GenInitAt(D, T, E, IK_EXPR);
    End
    Else If ClassOf(T) <> Nil Then
    Begin
      { objet local rendu : deplacement }
      If (E^.Op = N_VAR) And (E^.Sym <> Nil) And (E^.Sym^.Kind = SK_VAR) And (E^.Sym^.Stor = ST_LOCAL) And
        Not IsRef(E^.Sym^.Ty) Then E^.Xv := True;
      D.Kind := D_PTR; D.Ofs := G.HidSlot; D.Add := 0;
      If E^.Op = N_INITLIST Then GenInitAt(D, T, E, IK_LIST) Else GenInitAt(D, T, E, IK_EXPR);
    End
    Else
    Begin
      If E^.Op = N_INITLIST Then
      Begin
        If E^.Aux2 = 1 Then E := E^.Args Else If E^.Aux2 = 0 Then E := IntNode(0, T);
      End;
      E := ConvertTo(E, Unqual(T), False);
      GenVal(E);
      GenConvert(E^.Ty, T);
      Emit(IR_STLOC, G.RetSlot, MemOf(T), MemSizeOf(T));
    End;
  End
  Else If (Unqual(T)^.Kind <> TY_VOID) And (G.FS <> Nil) And (G.FS^.Flags And (SF_CTOR Or SF_DTOR) = 0) Then
    Err('return sans valeur dans une fonction qui rend ' + TypeStr(T));
  TempsDestroy(Mark);
  EmitCleanTo(0);
  Emit(IR_JMP, G.RetLab, 0, 0);
End;

{ ---------------- try / catch ---------------- }

Procedure ParseHandlers(Lh, Lend : LongInt; Rethrow : Boolean);
Var ExcSlot, OutSlot, DepthSlot, R2, Lh2, Lnext, Mark, E2 : LongInt; All, IsP : Boolean;
    DS : TDeclSpec; DN : TDeclName; T, CT : PType; S, H : PSym; D : TDest; Any : Boolean;
Begin
  EmitLabel(Lh);
  Emit(IR_CATCH, 0, 0, 0);
  ExcSlot := LocalAlloc(4, 4);
  Emit(IR_STLOC, ExcSlot, M_I4, 4);
  Any := False;
  If TK <> K_CATCH Then Err('catch attendu');
  While TK = K_CATCH Do
  Begin
    Any := True;
    Next;
    Expect(T_LPAR);
    PushBlock;
    Mark := G.NClean;
    Lnext := NewLabel;
    All := False;
    T := Nil;
    FillChar(DN, SizeOf(DN), 0);
    If TK = T_ELLIP Then Begin Next; All := True; End
    Else
    Begin
      ParseDeclSpec(DS, False);
      T := ParseDeclarator(DS.Ty, DN, True);
    End;
    Expect(T_RPAR);
    OutSlot := LocalAlloc(4, 4);
    If Not All Then
    Begin
      CT := Unqual(NoRef(T));
      If (CT^.Kind = TY_ARRAY) Or (CT^.Kind = TY_FUNC) Then CT := DecayType(CT);
      IsP := CT^.Kind = TY_PTR;
      EnsureComplete(CT);
      Emit(IR_LDLOC, ExcSlot, M_I4, 4);
      Emit(IR_PUSHDATA, TypeInfoOfs(CT), 0, 0);
      Emit(IR_PUSHI, Ord(IsP), 0, 0);
      Emit(IR_LDLOCA, OutSlot, 0, 0);
      CallLibIR('__cppc_catch_match', VK_I4);
      Emit(IR_JF, Lnext, 0, 0);
    End;
    DepthSlot := LocalAlloc(4, 4);
    Emit(IR_LDLOC, ExcSlot, M_I4, 4);
    CallLibIR('__cppc_begin_catch', VK_I4);
    Emit(IR_STLOC, DepthSlot, M_I4, 4);
    R2 := LocalAlloc(16, 4);
    Lh2 := NewLabel;
    Emit(IR_TRYENTER, R2, Lh2, 0);
    CleanPush(CK_CATCH, DepthSlot, R2, Nil);
    If Not All And (DN.Name > 0) Then
    Begin
      If IsRef(T) Then
      Begin
        S := NewSym(SK_VAR, DN.Name);
        S^.Ty := T;
        S^.Stor := ST_LOCAL;
        S^.Ofs := OutSlot;
        S^.Lev := G.Level;
        AddSym(CurScope, S);
      End
      Else
      Begin
        H := NewSym(SK_VAR, 0);
        H^.Ty := RefTo(CT);
        H^.Stor := ST_LOCAL;
        H^.Ofs := OutSlot;
        H^.Lev := G.Level;
        LocalVar(DN.Name, T, VarNode(H), IK_EXPR, DN.Ln, DN.Cl);
      End;
    End;
    If TK <> T_LBRC Then Err('''{'' attendu apr' + #138 + 's catch(...)');
    ParseCompound;
    If Rethrow Then CallLibIR('__cppc_rethrow', VK_NONE);
    PopCleanTo(Mark);
    PopBlock;
    Emit(IR_JMP, Lend, 0, 0);
    { exception sortant du gestionnaire }
    EmitLabel(Lh2);
    Emit(IR_CATCH, 0, 0, 0);
    E2 := LocalAlloc(4, 4);
    Emit(IR_STLOC, E2, M_I4, 4);
    Emit(IR_LDLOC, DepthSlot, M_I4, 4);
    Emit(IR_LDLOC, E2, M_I4, 4);
    CallLibIR('__cppc_catch_unwind', VK_NONE);
    Emit(IR_LDLOC, E2, M_I4, 4);
    Emit(IR_INTR, INX_THROWRAW, 0, 0);
    EmitLabel(Lnext);
    If All And (TK = K_CATCH) Then Err('catch(...) doit ' + #136 + 'tre le dernier');
  End;
  { aucun gestionnaire ne convient : l'exception continue }
  Emit(IR_LDLOC, ExcSlot, M_I4, 4);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
End;

Procedure ParseTry;
Var R, Lh, Lend, Mark : LongInt;
Begin
  Next;
  R := LocalAlloc(16, 4);
  Lh := NewLabel; Lend := NewLabel;
  Emit(IR_TRYENTER, R, Lh, 0);
  Mark := G.NClean;
  CleanPush(CK_TRY, 0, R, Nil);
  If TK <> T_LBRC Then Err('''{'' attendu apr' + #138 + 's try');
  ParseCompound;
  PopCleanTo(Mark);
  Emit(IR_JMP, Lend, 0, 0);
  ParseHandlers(Lh, Lend, False);
  EmitLabel(Lend);
End;

{ ---------------- instructions ---------------- }

Procedure ParseCompound;
Var Mark : LongInt;
Begin
  Expect(T_LBRC);
  PushBlock;
  Mark := G.NClean;
  While (TK <> T_RBRC) And (TK <> T_EOF) Do
  Begin
    ParseStatement;
    If ErrLimitHit Then Break;
  End;
  Expect(T_RBRC);
  PopCleanTo(Mark);
  PopBlock;
End;

Procedure ParseStatement;
Var N : PNode; I, Start : LongInt;
Begin
  SkipAttributes;
  Case TK Of
    T_LBRC : ParseCompound;
    T_SEMI : Next;
    K_IF : ParseIf;
    K_WHILE : ParseWhile;
    K_DO : ParseDo;
    K_FOR : ParseFor;
    K_SWITCH : ParseSwitch;
    K_CASE : Begin ParseCase; ParseStatement; End;
    K_DEFAULT :
      Begin
        Next;
        Expect(T_COLON);
        If Not InSwitch Then Err('default hors d''un switch')
        Else
        Begin
          If SwDefault <> 0 Then Err('default r' + #130 + 'p' + #130 + 't' + #130);
          SwDefault := NewLabel;
          EmitLabel(SwDefault);
        End;
        ParseStatement;
      End;
    K_BREAK :
      Begin
        Next;
        Expect(T_SEMI);
        If G.NLoop = 0 Then Err('break hors d''une boucle')
        Else
        Begin
          EmitCleanTo(G.BrkDepth[G.NLoop]);
          Emit(IR_JMP, G.BrkLab[G.NLoop], 0, 0);
        End;
      End;
    K_CONTINUE :
      Begin
        Next;
        Expect(T_SEMI);
        I := G.NLoop;
        While (I > 0) And (G.ContLab[I] < 0) Do Dec(I);
        If I = 0 Then Err('continue hors d''une boucle')
        Else
        Begin
          EmitCleanTo(G.ContDepth[I]);
          Emit(IR_JMP, G.ContLab[I], 0, 0);
        End;
      End;
    K_RETURN : ParseReturn;
    K_GOTO :
      Begin
        Next;
        If TK = T_ID Then Begin Emit(IR_JMP, LabelOf(TN, False), 0, 0); Next; End
        Else Err('' + #130 + 'tiquette attendue apr' + #138 + 's goto');
        Expect(T_SEMI);
      End;
    K_TRY : ParseTry;
    K_ASM : SkipToSemi;
    K_TYPEDEF, K_USING, K_STATIC_ASSERT, K_NAMESPACE : ParseLocalDecl(False);
    K_TEMPLATE : Begin Err('template dans un bloc'); SkipToSemi; End;
  Else
    If (TK = T_ID) And (TKAt(1) = T_COLON) Then
    Begin
      EmitLabel(LabelOf(TN, True));
      Next; Next;
      If TK = T_RBRC Then Exit;
      ParseStatement;
      Exit;
    End;
    If IsDeclStatement Then
    Begin
      ParseLocalDecl(False);
      Exit;
    End;
    Start := TP;
    N := ParseExpr;
    If (TK <> T_SEMI) And (TP = Start) Then
    Begin
      Err('instruction attendue au lieu de ' + TokDesc);
      Next;
      Exit;
    End;
    Expect(T_SEMI);
    GenFullDiscard(N);
  End;
End;

{ ---------------- fonctions ---------------- }

Procedure CompileFunction(S : PSym; F : LongInt);
Var C : TGenCtx; St : TParseState; SaveSc, Sc : PScope; SaveTU, SaveNE, SaveCond, SaveOp, SaveExt : LongInt;
    SaveGlob, SaveStd : PScope; SaveIn : Boolean; SaveBase, SaveDef, SaveCap, SaveAcc, SaveLC : LongInt;
    FT, Cls, PTy : PType; I, Ofs, NP, Sz, R, Lh, Lend, Mark, VK : LongInt; PO : Array[0..MAX_PARAMS - 1] Of LongInt;
    P, ThisS : PSym; SaveSup : LongInt; SaveExtTy : PType; IsLam : Boolean;
Begin
  If (F <= 0) Or Fn^[F]^.Done Then Exit;
  Fn^[F]^.Done := True;
  If (S^.Intr > 0) Or (S^.Imp > 0) Then Exit;
  SaveCtx(C);
  SaveParse(St);
  SaveSc := CurScope; SaveTU := CurTU; SaveGlob := GlobalScope; SaveStd := StdScope;
  SaveNE := NoEmit; SaveCond := CondDepth; SaveOp := OpSlot; SaveExt := ExtSlot; SaveExtTy := ExtTy;
  SaveIn := InSwitch; SaveBase := SwBase; SaveDef := SwDefault; SaveAcc := CurAccess; SaveLC := LinkageC;
  SaveSup := Suppress;
  NoEmit := 0; CondDepth := 0; ExtSlot := 0; InSwitch := False; LinkageC := 0;
  If (S^.TU >= 0) And (S^.TU <= MAX_FILES) And (TUGlobal[S^.TU] <> Nil) Then
  Begin
    CurTU := S^.TU;
    GlobalScope := TUGlobal[S^.TU];
    StdScope := TUStd[S^.TU];
  End;
  G.Fn_ := F;
  G.FS := S;
  CurFn := F;
  Inc(FuncLevelCnt);
  G.Level := FuncLevelCnt;
  G.Checks := Not NoChecks;
  G.LabBase := GLabCnt;
  Fn^[F]^.Frame := 0;
  FT := S^.Ty;
  Sc := NewScope(SC_FUNC, S^.BodyScope);
  Sc^.Fn := S;
  CurScope := Sc;
  IsLam := False;
  { this }
  Ofs := 8;
  ThisS := Nil;
  Cls := Nil;
  If (S^.Flags And SF_MEMBER <> 0) And (S^.Flags And SF_STATIC = 0) And (S^.Scope <> Nil) And (S^.Scope^.Cls <> Nil) Then
  Begin
    Cls := S^.Scope^.Cls;
    ThisS := NewSym(SK_VAR, NmThis);
    ThisS^.Ty := PtrTo(Qualify(Cls, FT^.FCnst, False));
    ThisS^.Stor := ST_LOCAL;
    ThisS^.Ofs := 8;
    ThisS^.Lev := G.Level;
    G.ThisSym := ThisS;
    G.Cls := Cls;
    Ofs := 12;
    IsLam := (ClassOf(Cls) <> Nil) And ClassOf(Cls)^.Lambda;
    If IsLam And (CaptureDepth > 0) Then Lams[CaptureDepth].BodyThis := ThisS;
  End;
  If FT^.Variadic Then Begin G.VaSlot := Ofs; Ofs := Ofs + 4; End;
  NP := FT^.NP;
  For I := NP - 1 DownTo 0 Do
  Begin
    PTy := FT^.PT^[I];
    PO[I] := Ofs;
    If IsRef(PTy) Or (ClassOf(PTy) <> Nil) Then Sz := 4 Else Sz := ValSize(PTy);
    If Sz < 4 Then Sz := 4;
    Ofs := Ofs + Sz;
  End;
  G.ParamEnd := Ofs;
  { resultat }
  G.RetTy := FT^.Base;
  G.AutoRet := (FT^.Base <> Nil) And (FT^.Base^.Kind = TY_AUTO);
  If Not G.AutoRet Then
  Begin
    If ReturnsClass(FT) Then G.HidSlot := G.ParamEnd
    Else If Unqual(FT^.Base)^.Kind <> TY_VOID Then G.RetSlot := LocalAlloc(8, 4);
  End;
  G.RetLab := NewLabel;
  { parametres nommes }
  For I := 0 To NP - 1 Do
  Begin
    PTy := FT^.PT^[I];
    P := NewSym(SK_VAR, 0);
    If (S^.FI <> Nil) And (I < MAX_PARAMS) Then P^.Name := S^.FI^.PName[I];
    P^.Ty := PTy;
    P^.Lev := G.Level;
    P^.Stor := ST_LOCAL;
    P^.Ofs := PO[I];
    P^.Ln := S^.Ln;
    If Not IsRef(PTy) And (ClassOf(PTy) <> Nil) Then P^.Stor := ST_REFSLOT
    Else If Not IsRef(PTy) And (CKOf(Unqual(PTy)) = C_R4) Then
    Begin
      P^.Ofs := LocalAlloc(4, 4);
      Emit(IR_LDLOC, PO[I], M_R8, 8);
      Emit(IR_STLOC, P^.Ofs, M_R4, 4);
    End;
    If P^.Name > 0 Then AddSym(Sc, P);
  End;
  { corps }
  If (S^.BodyS = 0) Or ((S^.Flags And SF_DEFAULTED <> 0) And (S^.BodyS = 0)) Then
  Begin
    GenImplicitBody(S);
  End
  Else
  Begin
    TP := S^.BodyS;
    HalfGT := -1;
    If S^.FI^.TryBody Then
    Begin
      R := LocalAlloc(16, 4);
      Lh := NewLabel; Lend := NewLabel;
      Emit(IR_TRYENTER, R, Lh, 0);
      Mark := G.NClean;
      CleanPush(CK_TRY, 0, R, Nil);
    End;
    If S^.Flags And SF_CTOR <> 0 Then GenCtorPrologue(S);
    If S^.Flags And SF_DTOR <> 0 Then GenDtorPrologue(S);
    TP := S^.BodyS;
    HalfGT := -1;
    ParseCompound;
    If S^.FI^.TryBody Then
    Begin
      If S^.Flags And SF_DTOR <> 0 Then
      Begin
        EmitLabel(G.RetLab);
        G.RetLab := NewLabel;
        GenDtorEpilogue(S);
      End;
      PopCleanTo(Mark);
      Emit(IR_JMP, Lend, 0, 0);
      ParseHandlers(Lh, Lend, (S^.Flags And (SF_CTOR Or SF_DTOR) <> 0));
      EmitLabel(Lend);
      If S^.Flags And SF_DTOR <> 0 Then
      Begin
        EmitLabel(G.RetLab);
        G.RetLab := NewLabel;
      End;
    End;
  End;
  If G.AutoRet Then SetRetType(TyVoid);
  EmitLabel(G.RetLab);
  If (S^.Flags And SF_DTOR <> 0) And (S^.BodyS > 0) And Not S^.FI^.TryBody Then GenDtorEpilogue(S);
  CheckLabels;
  FT := S^.Ty;
  VK := RetVK(FT);
  I := G.ParamEnd - 8;
  If ReturnsClass(FT) Then I := I + 4;
  { main : 0 par defaut }
  Fn^[F]^.ArgBytes := I;
  Fn^[F]^.RetVK := VK;
  Emit(IR_RET, I, VK, G.RetSlot);
  If ErrCnt = 0 Then BackendFunc(F) Else IRCnt := 0;
  Suppress := SaveSup;
  CurScope := SaveSc; CurTU := SaveTU; GlobalScope := SaveGlob; StdScope := SaveStd;
  NoEmit := SaveNE; CondDepth := SaveCond; OpSlot := SaveOp; ExtSlot := SaveExt; ExtTy := SaveExtTy;
  InSwitch := SaveIn; SwBase := SaveBase; SwDefault := SaveDef; CurAccess := SaveAcc; LinkageC := SaveLC;
  RestoreParse(St);
  RestoreCtx(C);
End;

{ fonctions en attente (file de travail) }
Procedure ProcessWork;
Var L, F : LongInt; D : PSym;
Begin
  While WorkPos < WorkCnt Do
  Begin
    L := WorkL^[WorkPos];
    Inc(WorkPos);
    D := Links^[L].Def;
    F := Links^[L].Fn;
    If (D <> Nil) And (F > 0) And Not Fn^[F]^.Done Then CompileFunction(D, F);
    If ErrLimitHit Then Exit;
  End;
End;

{ ---------------- lambdas ---------------- }

{ ajoute un champ de capture a la fermeture (disposition au fil de l'eau) }
Function LamField(T : PType; Name : LongInt; FTy : PType) : PSym;
Var F : PSym; Sz, Al, Ofs : LongInt; SaveAcc : LongInt;
Begin
  SaveAcc := CurAccess;
  CurAccess := K_PUBLIC;
  F := AddField(T, Name, FTy, CurLn, CurCl);
  CurAccess := SaveAcc;
  If IsRef(FTy) Then Begin Sz := 4; Al := 4; End
  Else Begin Sz := TypeSize(FTy); Al := TypeAlign(FTy); End;
  Ofs := T^.Size;
  If (Ofs = 1) And (T^.Cls^.NF = 1) Then Ofs := 0;
  Ofs := (Ofs + Al - 1) And Not (Al - 1);
  F^.Ofs := Ofs;
  T^.Size := Ofs + Sz;
  If Al > 4 Then Al := 4;
  If Al > T^.Align Then T^.Align := Al;
  LamField := F;
End;

Procedure LamAddInit(K : LongInt; N : PNode);
Begin
  N^.Next := Nil;
  If Lams[K].InitTail = Nil Then Lams[K].InitHead := N Else Lams[K].InitTail^.Next := N;
  Lams[K].InitTail := N;
End;

Function ThisOf(S : PSym) : PNode;
Var N : PNode;
Begin
  N := NewNode(N_VAR, S^.Ty);
  N^.Sym := S;
  ThisOf := N;
End;

{ capture de V par la lambda K ; rend un noeud valable dans son corps }
Function CaptureIn(K : LongInt; V : PSym) : PNode;
Var Init : PNode; F : PSym; FTy : PType; Obj : PNode;
Begin
  CaptureIn := Nil;
  If K < 1 Then Exit;
  { deja capturee ? }
  F := FindLocal(Lams[K].T^.Cls^.Scope, V^.Name);
  While (F <> Nil) And Not ((F^.Scope = Lams[K].T^.Cls^.Scope) And (F^.Name = V^.Name)) Do F := F^.HNext;
  If (F = Nil) Or (F^.Kind <> SK_FIELD) Then
  Begin
    If Lams[K].DefMode = 0 Then
    Begin
      Err('variable non captur' + #130 + 'e par la lambda : ' + NameOf(V^.Name));
      Exit;
    End;
    If V^.Lev = Lams[K].OuterLevel Then Init := VarNode(V)
    Else
    Begin
      Init := CaptureIn(K - 1, V);
      If Init = Nil Then Exit;
    End;
    If Lams[K].DefMode = 2 Then FTy := RefTo(NoRef(V^.Ty)) Else FTy := Unqual(NoRef(V^.Ty));
    F := LamField(Lams[K].T, V^.Name, FTy);
    LamAddInit(K, Init);
  End;
  If Lams[K].BodyThis = Nil Then Exit;
  Obj := MakeDeref(ThisOf(Lams[K].BodyThis));
  CaptureIn := FieldNode(Obj, F);
End;

Function CaptureVar(V : PSym) : PNode;
Begin
  CaptureVar := Nil;
  If (CaptureDepth < 1) Or (G.Cls = Nil) Or (ClassOf(G.Cls) = Nil) Or Not ClassOf(G.Cls)^.Lambda Then Exit;
  If Lams[CaptureDepth].T <> Unqual(G.Cls) Then Exit;
  CaptureVar := CaptureIn(CaptureDepth, V);
End;

Function CaptureThisIn(K : LongInt) : PSym;
Var F, OF_ : PSym; Init : PNode;
Begin
  CaptureThisIn := Nil;
  If K < 1 Then Exit;
  F := FindLocal(Lams[K].T^.Cls^.Scope, NmThis);
  If F <> Nil Then Begin CaptureThisIn := F; Exit; End;
  If Lams[K].DefMode = 0 Then Exit;
  If Lams[K].OuterThis = Nil Then Exit;
  { this de l'englobante : soit un vrai this, soit le this capture d'une lambda englobante }
  If (K > 1) And (Lams[K - 1].T <> Nil) And (Lams[K].OuterThis = Lams[K - 1].BodyThis) Then
  Begin
    OF_ := CaptureThisIn(K - 1);
    If OF_ = Nil Then Exit;
    Init := FieldNode(MakeDeref(ThisOf(Lams[K - 1].BodyThis)), OF_);
  End
  Else Init := ThisOf(Lams[K].OuterThis);
  F := LamField(Lams[K].T, NmThis, Unqual(NoRef(Init^.Ty)));
  LamAddInit(K, Init);
  CaptureThisIn := F;
End;

Function CaptureThis : PSym;
Begin
  CaptureThis := Nil;
  If (CaptureDepth < 1) Or (G.Cls = Nil) Then Exit;
  If Lams[CaptureDepth].T <> Unqual(G.Cls) Then Exit;
  CaptureThis := CaptureThisIn(CaptureDepth);
End;

Function ParseLambda : PNode;
Var T : PType; C : PClassInfo; S, V, F : PSym; N, Init, Ref : PNode; DefMode, Name, Kind : LongInt;
    ByRef : Boolean; FI : PFInfo; NP, I : LongInt; PT : TTypeArr; Vd, Mut : Boolean; Ret, FT : PType;
    K, Fno : LongInt; Ln, Cl : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  Ref := NewNode(N_EMPTY, TyVoid);
  Expect(T_LBRK);
  T := NewClassType(NmLambda, CurScope, False, True);
  Inc(LocalClassCnt);
  T^.Cls^.Key := T^.Cls^.Key + '#' + IStr(LocalClassCnt);
  C := T^.Cls;
  C^.Lambda := True;
  C^.Local := True;
  T^.Size := 1; T^.Align := 1;
  If CaptureDepth >= 16 Then Begin Err('lambdas trop imbriqu' + #130 + 'es'); ParseLambda := ErrNode; Exit; End;
  Inc(CaptureDepth);
  K := CaptureDepth;
  Lams[K].T := T;
  Lams[K].DefMode := 0;
  Lams[K].OuterLevel := G.Level;
  Lams[K].OuterThis := G.ThisSym;
  Lams[K].BodyThis := Nil;
  Lams[K].InitHead := Nil; Lams[K].InitTail := Nil;
  { captures }
  While (TK <> T_RBRK) And (TK <> T_EOF) Do
  Begin
    If (TK = T_ASSIGN) And ((TKAt(1) = T_COMMA) Or (TKAt(1) = T_RBRK)) Then
    Begin
      Lams[K].DefMode := 1; Next;
    End
    Else If (TK = T_AMP) And ((TKAt(1) = T_COMMA) Or (TKAt(1) = T_RBRK)) Then
    Begin
      Lams[K].DefMode := 2; Next;
    End
    Else If TK = K_THIS Then
    Begin
      Next;
      If G.ThisSym = Nil Then Err('this captur' + #130 + ' hors d''une fonction membre')
      Else
      Begin
        Dec(CaptureDepth);
        { dans le contexte englobant : this (ou this capture d'une lambda englobante) }
        If (K > 1) And (Lams[K - 1].BodyThis = G.ThisSym) Then
        Begin
          F := CaptureThisIn(K - 1);
          If F <> Nil Then Init := FieldNode(MakeDeref(ThisNode), F) Else Init := ThisNode;
        End
        Else Init := ThisNode;
        Inc(CaptureDepth);
        LamField(T, NmThis, Unqual(NoRef(Init^.Ty)));
        LamAddInit(K, Init);
      End;
    End
    Else If (TK = T_STAR) And (TKAt(1) = K_THIS) Then
    Begin
      Next; Next;
      Err('capture *this non prise en charge');
    End
    Else
    Begin
      ByRef := False;
      If TK = T_AMP Then Begin ByRef := True; Next; End;
      If TK <> T_ID Then Begin Err('nom attendu dans la liste de capture'); Break; End;
      Name := TN;
      Next;
      If TK = T_ELLIP Then Next;
      Dec(CaptureDepth);
      If (TK = T_ASSIGN) Or (TK = T_LPAR) Or (TK = T_LBRC) Then
      Begin
        { capture avec initialiseur (C++14) }
        Init := ParseInitializer(Kind);
        If (Kind <> IK_EXPR) And (Init <> Nil) And (Init^.Op = N_INITLIST) And (Init^.Aux2 = 1) Then Init := Init^.Args;
        If Init = Nil Then Init := ErrNode;
        If ByRef Then LamField(T, Name, RefTo(NoRef(Init^.Ty)))
        Else LamField(T, Name, DecayType(Unqual(NoRef(Init^.Ty))));
        LamAddInit(K, Init);
      End
      Else
      Begin
        V := ResolveAlias(Lookup(Name));
        If (V = Nil) Or (V^.Kind <> SK_VAR) Then
        Begin
          Err('variable inconnue dans la liste de capture : ' + NameOf(Name));
          Init := Nil;
        End
        Else Init := NameNode(V, Nil, False, 0);
        If Init <> Nil Then
        Begin
          If ByRef Then LamField(T, Name, RefTo(NoRef(V^.Ty)))
          Else LamField(T, Name, Unqual(NoRef(V^.Ty)));
          LamAddInit(K, Init);
        End;
      End;
      Inc(CaptureDepth);
    End;
    If Not Accept(T_COMMA) Then Break;
  End;
  Expect(T_RBRK);
  { parametres }
  NP := 0; Vd := False; FI := Nil;
  If TK = T_LPAR Then
  Begin
    Next;
    ParseParams(FI, NP, PT, Vd);
    Expect(T_RPAR);
  End;
  Mut := False;
  Ret := TyAuto;
  While True Do
  Begin
    If TK = K_MUTABLE Then Begin Mut := True; Next; End
    Else If TK = K_CONSTEXPR Then Next
    Else If TK = K_NOEXCEPT Then
    Begin
      Next;
      If TK = T_LPAR Then SkipBalanced;
    End
    Else If TK = K_THROW Then
    Begin
      Next;
      If TK = T_LPAR Then SkipBalanced;
    End
    Else Break;
  End;
  SkipAttributes;
  If TK = T_ARROW Then
  Begin
    Next;
    Ret := ParseTypeId;
  End;
  For I := 0 To NP - 1 Do
    If HasAuto(PT[I]) Then
    Begin
      Err('lambda g' + #130 + 'n' + #130 + 'rique (param' + #138 + 'tre auto) non prise en charge');
      PT[I] := TyInt;
    End;
  FT := FuncType(Ret, NP, PT, Vd, Not Mut);
  S := NewSym(SK_FUNC, NmOperCall);
  S^.Ty := FT;
  S^.Flags := SF_MEMBER Or SF_INLINE Or SF_DEFINED Or SF_LAMBDA Or SF_OPER;
  If FI = Nil Then
  Begin
    New(FI);
    FillChar(FI^, SizeOf(TFInfo), 0);
    FI^.NP := NP;
  End;
  S^.FI := FI;
  S^.Access := K_PUBLIC;
  S^.Ln := Ln; S^.Cl := Cl;
  S^.BodyScope := C^.Scope;
  AddOverload(C^.Scope, S);
  AddMember(C, S);
  C^.Complete := True;
  { corps }
  If TK <> T_LBRC Then
  Begin
    Err('''{'' attendu (corps de la lambda)');
    Dec(CaptureDepth);
    ParseLambda := ErrNode;
    Exit;
  End;
  S^.BodyS := TP;
  FI^.InitS := 0;
  FI^.TryBody := False;
  SkipBalanced;
  S^.BodyE := TP;
  { traduction immediate (type du resultat) }
  Fno := FnOfSym(S);
  CompileFunction(S, Fno);
  Dec(CaptureDepth);
  { fin de la classe : membres implicites (copie, destruction) }
  C^.Complete := False;
  FinishClass(T);
  N := NewNode(N_LAMBDA, T);
  N^.Args := Lams[K].InitHead;
  N^.Ln := Ln; N^.Cl := Cl;
  ParseLambda := N;
End;

{ construction de la fermeture : chaque champ par sa capture }
Procedure GenLambdaAt(Var D : TDest; N : PNode);
Var C : PClassInfo; I : LongInt; A, Nx : PNode; F : PSym; FD : TDest;
Begin
  C := ClassOf(N^.Ty);
  A := N^.Args;
  I := 0;
  While (A <> Nil) And (I < C^.NF) Do
  Begin
    Nx := A^.Next;
    A^.Next := Nil;
    F := C^.FArr[I];
    FD := D;
    FD.Add := D.Add + F^.Ofs;
    If Not IsRef(F^.Ty) And (Unqual(F^.Ty)^.Kind = TY_ARRAY) Then
    Begin
      PushDest(FD);
      GenAddr(A);
      EmitCopy(TypeSize(F^.Ty));
    End
    Else GenInitAt(FD, F^.Ty, A, IK_EXPR);
    A^.Next := Nx;
    A := Nx;
    Inc(I);
  End;
End;
{ ==================================================================== }
{ Partie 9 - Classes : constructeurs, destructeurs, membres implicites,}
{ tables virtuelles, informations de type, point d'entree              }
{ ==================================================================== }
{ Table virtuelle d'un groupe : [-8] decalage vers le debut de l'objet }
{ complet, [-4] informations de type, puis une adresse par fonction    }
{ (le pointeur de table vise la premiere). Une entree dont le this     }
{ doit etre corrige passe par une petite fonction FK_ADJ.              }
{ Informations de type : [+0] nom (char*), [+4] genre (0 classe,       }
{ 1 pointeur, 2 autre), [+8] nombre de paires, puis les paires         }
{ (informations de la base, decalage) ; pointeur : (pointe, const).    }
{ ==================================================================== }

Var
  EntryFn : LongInt;

{ ---------------- informations de type ---------------- }

Function TypeInfoOfs(T : PType) : LongInt;
Var K : TKeyAcc; L, Ofs, N, I, Kind, NameOfs, Sub : LongInt; U, P : PType; C : PClassInfo;
Begin
  U := Unqual(NoRef(T));
  If U^.Kind = TY_CLASS Then EnsureComplete(U);
  KInit(K);
  TypeKey(K, U);
  L := LinkFind(LK_TI, KStr(K));
  If Links^[L].Ofs >= 0 Then Begin TypeInfoOfs := Links^[L].Ofs; Exit; End;
  C := ClassOf(U);
  N := 0;
  If C <> Nil Then Begin Kind := 0; N := C^.NB; End
  Else If U^.Kind = TY_PTR Then Begin Kind := 1; N := 1; End
  Else Kind := 2;
  BufAlign(DataB, 4);
  Ofs := DataAlloc(12 + 8 * N, 4);
  Links^[L].Ofs := Ofs;
  Links^[L].Stor := ST_DATA;
  TypeInfoOfs := Ofs;
  NameOfs := PStrData(TypeStr(U));
  AddFix(True, Ofs, FX_DATA, NameOfs);
  BufPutD(DataB, Ofs, NameOfs);
  BufPutD(DataB, Ofs + 4, Kind);
  BufPutD(DataB, Ofs + 8, N);
  If C <> Nil Then
  Begin
    For I := 0 To C^.NB - 1 Do
    Begin
      Sub := TypeInfoOfs(C^.B[I].Ty);
      AddFix(True, Ofs + 12 + 8 * I, FX_DATA, Sub);
      BufPutD(DataB, Ofs + 12 + 8 * I, Sub);
      BufPutD(DataB, Ofs + 16 + 8 * I, C^.B[I].Ofs);
    End;
  End
  Else If Kind = 1 Then
  Begin
    P := U^.Base;
    Sub := TypeInfoOfs(P);
    AddFix(True, Ofs + 12, FX_DATA, Sub);
    BufPutD(DataB, Ofs + 12, Sub);
    BufPutD(DataB, Ofs + 16, Ord(P^.Cnst));
  End;
End;

{ ---------------- tables virtuelles ---------------- }

Function AdjThunk(Target, Adj : LongInt; Const Nm : String) : LongInt;
Var F : LongInt; C : TGenCtx;
Begin
  F := FuncNew(FK_ADJ);
  Fn^[F]^.Frame := Adj;
  Fn^[F]^.Target := Target;
  Fn^[F]^.Name := Copy('ajuste ' + Nm, 1, 63);
  Fn^[F]^.Done := True;
  SaveCtx(C);
  BackendFunc(F);
  RestoreCtx(C);
  AdjThunk := F;
End;

Function VTableOfs(T : PType; G_ : LongInt) : LongInt;
Var C : PClassInfo; Ofs, I, N, Tgt : LongInt; F : PSym;
Begin
  T := Unqual(T);
  C := ClassOf(T);
  VTableOfs := 0;
  If (C = Nil) Or (G_ >= C^.NG) Then Exit;
  If C^.G[G_].DataOfs >= 0 Then Begin VTableOfs := C^.G[G_].DataOfs; Exit; End;
  N := C^.G[G_].N;
  Ofs := DataAlloc(8 + 4 * N, 4);
  C^.G[G_].DataOfs := Ofs + 8;
  VTableOfs := Ofs + 8;
  BufPutD(DataB, Ofs, -C^.G[G_].Ofs);
  Tgt := TypeInfoOfs(T);
  AddFix(True, Ofs + 4, FX_DATA, Tgt);
  BufPutD(DataB, Ofs + 4, Tgt);
  For I := 0 To N - 1 Do
  Begin
    F := C^.G[G_].E^[I].F;
    If (F^.Flags And SF_PURE <> 0) Or (F^.Flags And SF_DELETED <> 0) Then
      Tgt := FnOfSym(LibFunc('__cppc_pure_virtual'))
    Else
    Begin
      Tgt := FnOfSym(F);
      If C^.G[G_].E^[I].Adj <> 0 Then Tgt := AdjThunk(Tgt, C^.G[G_].E^[I].Adj, NameOf(F^.Name));
    End;
    AddFix(True, Ofs + 8 + 4 * I, FX_FUNC, Tgt);
    BufPutD(DataB, Ofs + 8 + 4 * I, 0);
  End;
End;

{ ---------------- constructeurs ---------------- }

Function ThisDest(Add : LongInt) : TDest;
Var D : TDest;
Begin
  D.Kind := D_PTR; D.Ofs := 8; D.Add := Add;
  ThisDest := D;
End;

Procedure SetVptrs(T : PType);
Var C : PClassInfo; I : LongInt; D : TDest;
Begin
  C := ClassOf(T);
  If (C = Nil) Or Not C^.Poly Then Exit;
  For I := 0 To C^.NG - 1 Do
  Begin
    D := ThisDest(C^.G[I].Ofs);
    PushDest(D);
    Emit(IR_PUSHDATA, VTableOfs(T, I), 0, 0);
    StoreInd(TyVoidP);
  End;
End;

{ initialiseur par defaut d'un champ (NSDMI) ou construction par defaut }
Procedure InitFieldDefault(F : PSym; Var D : TDest);
Var St : TParseState; Init : PNode; Kind, Mark : LongInt; SaveSc : PScope;
Begin
  Mark := G.NTemp;
  If F^.InitS > 0 Then
  Begin
    SaveParse(St);
    SaveSc := CurScope;
    TP := F^.InitS;
    HalfGT := -1;
    If F^.InitScope <> Nil Then CurScope := F^.InitScope;
    Init := ParseInitializer(Kind);
    CurScope := SaveSc;
    RestoreParse(St);
    GenInitAt(D, F^.Ty, Init, Kind);
  End
  Else
  Begin
    If IsRef(F^.Ty) Then
    Begin
      Err('membre r' + #130 + 'f' + #130 + 'rence non initialis' + #130 + ' : ' + NameOf(F^.Name));
      Exit;
    End;
    If Unqual(F^.Ty)^.Kind = TY_CLASS Then
    Begin
      If ClassOf(F^.Ty)^.IsUnion And (F^.Name = 0) Then Exit;
      GenInitAt(D, F^.Ty, Nil, IK_NONE);
    End
    Else If Unqual(F^.Ty)^.Kind = TY_ARRAY Then GenInitAt(D, F^.Ty, Nil, IK_NONE);
  End;
  TempsDestroy(Mark);
End;

Const
  MAX_MEMINIT = 300;

Procedure GenCtorPrologue(S : PSym);
Var T, BT : PType; C : PClassInfo; St : TParseState; NI, I, J, K, Mark : LongInt;
    IKind : Array[0..MAX_MEMINIT - 1] Of LongInt;     { 1 base, 2 champ, 3 delegation }
    IIdx, IForm : Array[0..MAX_MEMINIT - 1] Of LongInt;
    IInit : Array[0..MAX_MEMINIT - 1] Of PNode;
    IFld : Array[0..MAX_MEMINIT - 1] Of PSym;
    F, Fd : PSym; Init, N : PNode; D : TDest; Found : Boolean; Name : LongInt; Save, SaveH : LongInt;
Begin
  T := S^.Scope^.Cls;
  C := ClassOf(T);
  NI := 0;
  If (S^.FI <> Nil) And (S^.FI^.InitS > 0) Then
  Begin
    SaveParse(St);
    TP := S^.FI^.InitS;
    HalfGT := -1;
    Expect(T_COLON);
    While (TK <> T_LBRC) And (TK <> T_EOF) Do
    Begin
      Found := False;
      Fd := Nil;
      BT := Nil;
      If (TK = T_ID) And ((TKAt(1) = T_LPAR) Or (TKAt(1) = T_LBRC)) Then
      Begin
        Name := TN;
        F := FindLocal(C^.Scope, Name);
        While (F <> Nil) And Not ((F^.Scope = C^.Scope) And (F^.Name = Name)) Do F := F^.HNext;
        If (F <> Nil) And (F^.Kind = SK_FIELD) Then
        Begin
          Fd := F;
          Next;
        End;
      End;
      If Fd = Nil Then
      Begin
        Save := TP; SaveH := HalfGT;
        If Not ParseNamedType(BT, True) Then
        Begin
          Err('membre ou base attendu dans la liste d''initialisation au lieu de ' + TokDesc);
          While (TK <> T_LPAR) And (TK <> T_LBRC) And (TK <> T_EOF) Do Next;
          BT := Nil;
        End;
      End;
      If TK = T_LPAR Then
      Begin
        Init := ParseParenList;
        K := IK_PAREN;
      End
      Else If TK = T_LBRC Then
      Begin
        Init := ParseBraceList;
        K := IK_LIST;
      End
      Else
      Begin
        Err('''('' ou ''{'' attendu dans la liste d''initialisation');
        Break;
      End;
      If TK = T_ELLIP Then Next;
      If NI >= MAX_MEMINIT Then Begin Err('liste d''initialisation trop longue'); Break; End;
      IInit[NI] := Init;
      IForm[NI] := K;
      IKind[NI] := 0;
      IFld[NI] := Fd;
      If Fd <> Nil Then
      Begin
        IKind[NI] := 2;
        For J := 0 To C^.NF - 1 Do If C^.FArr[J] = Fd Then IIdx[NI] := J;
        { membre d'une union anonyme : le champ porteur }
        If Fd^.Stor = ST_NONE Then
        Begin
          IKind[NI] := 4;
          IIdx[NI] := 0;
          IInit[NI] := Init;
        End;
      End
      Else If BT <> Nil Then
      Begin
        BT := Unqual(BT);
        If SameUnq(BT, T) Then IKind[NI] := 3
        Else
        Begin
          For J := 0 To C^.NB - 1 Do
            If SameUnq(C^.B[J].Ty, BT) Then Begin IKind[NI] := 1; IIdx[NI] := J; End;
          If IKind[NI] = 0 Then Err(TypeStr(BT) + ' n''est pas une base directe de ' + TypeStr(T));
        End;
      End;
      Inc(NI);
      If Not Accept(T_COMMA) Then Break;
    End;
    RestoreParse(St);
  End;
  { delegation : un autre constructeur fait tout }
  For I := 0 To NI - 1 Do
    If IKind[I] = 3 Then
    Begin
      If NI > 1 Then Err('un constructeur d' + #130 + 'l' + #130 + 'gu' + #130 + ' ne peut initialiser autre chose');
      Mark := G.NTemp;
      D := ThisDest(0);
      If IForm[I] = IK_PAREN Then N := ConstructClass(T, IInit[I]^.Args, False, IInit[I])
      Else N := ListToClass(IInit[I], T);
      If N^.Ty^.Kind <> TY_ERR Then GenConstructAt(D, N);
      TempsDestroy(Mark);
      Exit;
    End;
  { bases }
  For J := 0 To C^.NB - 1 Do
  Begin
    D := ThisDest(C^.B[J].Ofs);
    Init := Nil; K := IK_NONE;
    For I := 0 To NI - 1 Do
      If (IKind[I] = 1) And (IIdx[I] = J) Then Begin Init := IInit[I]; K := IForm[I]; End;
    Mark := G.NTemp;
    Inc(AllowAbstract);
    GenInitAt(D, C^.B[J].Ty, Init, K);
    Dec(AllowAbstract);
    TempsDestroy(Mark);
  End;
  { pointeurs de tables virtuelles }
  SetVptrs(T);
  { champs dans l'ordre de declaration }
  For J := 0 To C^.NF - 1 Do
  Begin
    F := C^.FArr[J];
    D := ThisDest(F^.Ofs);
    Init := Nil; K := IK_NONE;
    For I := 0 To NI - 1 Do
      If (IKind[I] = 2) And (IIdx[I] = J) Then Begin Init := IInit[I]; K := IForm[I]; End;
    If Init <> Nil Then
    Begin
      Mark := G.NTemp;
      ExtSlot := 0;
      GenInitAt(D, F^.Ty, Init, K);
      ExtSlot := 0;
      TempsDestroy(Mark);
    End
    Else
    Begin
      { union anonyme : un de ses membres est-il nomme ? }
      Found := False;
      For I := 0 To NI - 1 Do
        If (IKind[I] = 4) And (IFld[I]^.Alias = F) Then
        Begin
          Fd := IFld[I];
          D := ThisDest(F^.Ofs + Fd^.CVal);
          Mark := G.NTemp;
          GenInitAt(D, Fd^.Ty, IInit[I], IForm[I]);
          TempsDestroy(Mark);
          Found := True;
        End;
      If Not Found And Not C^.IsUnion Then InitFieldDefault(F, D)
      Else If Not Found And C^.IsUnion And (J = 0) And (F^.InitS > 0) Then InitFieldDefault(F, D);
    End;
  End;
End;

Procedure GenDtorPrologue(S : PSym);
Begin
  SetVptrs(S^.Scope^.Cls);
End;

Procedure GenDtorEpilogue(S : PSym);
Var T : PType; C : PClassInfo; J : LongInt; F : PSym; D : TDest;
Begin
  T := S^.Scope^.Cls;
  C := ClassOf(T);
  If C^.IsUnion Then Exit;
  For J := C^.NF - 1 DownTo 0 Do
  Begin
    F := C^.FArr[J];
    If IsRef(F^.Ty) Or Not NeedsDtor(F^.Ty) Then Continue;
    If (ClassOf(F^.Ty) <> Nil) And ClassOf(F^.Ty)^.IsUnion Then Continue;
    D := ThisDest(F^.Ofs);
    PushDest(D);
    CallDtorOn(F^.Ty);
  End;
  For J := C^.NB - 1 DownTo 0 Do
  Begin
    If Not NeedsDtor(C^.B[J].Ty) Then Continue;
    D := ThisDest(C^.B[J].Ofs);
    PushDest(D);
    CallDtorOn(C^.B[J].Ty);
  End;
End;

{ ---------------- membres implicites ---------------- }

{ noeud designant le premier parametre (reference) de la fonction en cours }
Function ParamRefNode(PT : PType; Move : Boolean) : PNode;
Var H : PSym; N : PNode;
Begin
  H := NewSym(SK_VAR, 0);
  H^.Ty := PT;
  H^.Stor := ST_LOCAL;
  H^.Ofs := 12;
  H^.Lev := G.Level;
  N := VarNode(H);
  N^.Xv := Move;
  ParamRefNode := N;
End;

{ copie (ou deplacement) d'un tableau element par element }
Procedure CopyArrayAt(Var D : TDest; T : PType; SrcAddr : PNode; Move, Assign : Boolean);
Var ET : PType; Cnt, Sz, SrcSlot, CntSlot, Lp, Le : LongInt; DD : TDest; H : PSym; Src, Dst, N : PNode;
    DH : PSym; Mark : LongInt; C : PClassInfo;
Begin
  ET := T;
  Cnt := 1;
  While Unqual(ET)^.Kind = TY_ARRAY Do Begin Cnt := Cnt * Unqual(ET)^.ArrN; ET := Unqual(ET)^.Base; End;
  Sz := TypeSize(ET);
  C := ClassOf(ET);
  If (C = Nil) Or (C^.TrivCopy And Not C^.Poly) Then
  Begin
    PushDest(D);
    GenVal(SrcAddr);
    EmitCopy(Cnt * Sz);
    Exit;
  End;
  SrcSlot := LocalAlloc(4, 4);
  CntSlot := LocalAlloc(4, 4);
  DD.Kind := D_PTR; DD.Ofs := LocalAlloc(4, 4); DD.Add := 0;
  GenVal(SrcAddr);
  Emit(IR_STLOC, SrcSlot, M_I4, 4);
  PushDest(D);
  Emit(IR_STLOC, DD.Ofs, M_I4, 4);
  Emit(IR_PUSHI, Cnt, 0, 0);
  Emit(IR_STLOC, CntSlot, M_I4, 4);
  H := NewSym(SK_VAR, 0);
  H^.Ty := PtrTo(ET); H^.Stor := ST_LOCAL; H^.Ofs := SrcSlot; H^.Lev := G.Level;
  DH := NewSym(SK_VAR, 0);
  DH^.Ty := PtrTo(ET); DH^.Stor := ST_LOCAL; DH^.Ofs := DD.Ofs; DH^.Lev := G.Level;
  Lp := NewLabel; Le := NewLabel;
  EmitLabel(Lp);
  Emit(IR_LDLOC, CntSlot, M_I4, 4);
  Emit(IR_JF, Le, 0, 0);
  Src := MakeDeref(VarNode(H));
  Src^.Xv := Move;
  Mark := G.NTemp;
  If Assign Then
  Begin
    Dst := MakeDeref(VarNode(DH));
    N := BuildAssign(T_ASSIGN, Dst, Src, Src);
    GenDiscard(N);
  End
  Else GenInitAt(DD, ET, Src, IK_EXPR);
  TempsDestroy(Mark);
  Emit(IR_LDLOC, SrcSlot, M_I4, 4);
  Emit(IR_ADDI, Sz, 0, 0);
  Emit(IR_STLOC, SrcSlot, M_I4, 4);
  Emit(IR_LDLOC, DD.Ofs, M_I4, 4);
  Emit(IR_ADDI, Sz, 0, 0);
  Emit(IR_STLOC, DD.Ofs, M_I4, 4);
  Emit(IR_LDLOC, CntSlot, M_I4, 4);
  Emit(IR_ADDI, -1, 0, 0);
  Emit(IR_STLOC, CntSlot, M_I4, 4);
  Emit(IR_JMP, Lp, 0, 0);
  EmitLabel(Le);
End;

Procedure GenImplicitBody(S : PSym);
Var T, PT, BT : PType; C : PClassInfo; Src, N, BS, ThisObj : PNode; J, Mark : LongInt; F : PSym; D : TDest;
    Move : Boolean;
Begin
  T := S^.Scope^.Cls;
  C := ClassOf(T);
  If S^.Flags And SF_DELETED <> 0 Then Exit;
  If S^.Flags And SF_DTOR <> 0 Then
  Begin
    GenDtorPrologue(S);
    EmitLabel(G.RetLab);
    G.RetLab := NewLabel;
    GenDtorEpilogue(S);
    Exit;
  End;
  If S^.Flags And SF_CTOR <> 0 Then
  Begin
    If (S^.Ty^.NP = 0) Or ((S^.Ty^.NP >= 1) And Not (IsRef(S^.Ty^.PT^[0]) And SameUnq(S^.Ty^.PT^[0]^.Base, T))) Then
    Begin
      GenCtorPrologue(S);
      Exit;
    End;
    { copie / deplacement }
    PT := S^.Ty^.PT^[0];
    Move := PT^.Kind = TY_RREF;
    If C^.TrivCopy And Not C^.Poly Then
    Begin
      D := ThisDest(0);
      PushDest(D);
      Emit(IR_LDLOC, 12, M_I4, 4);
      EmitCopy(TypeSize(T));
      Exit;
    End;
    For J := 0 To C^.NB - 1 Do
    Begin
      Src := ParamRefNode(PT, Move);
      BS := BaseAdjust(Src, C^.B[J].Ty);
      BS^.Xv := Move;
      D := ThisDest(C^.B[J].Ofs);
      Mark := G.NTemp;
      GenInitAt(D, C^.B[J].Ty, BS, IK_EXPR);
      TempsDestroy(Mark);
    End;
    SetVptrs(T);
    If C^.IsUnion Then
    Begin
      D := ThisDest(0);
      PushDest(D);
      Emit(IR_LDLOC, 12, M_I4, 4);
      EmitCopy(TypeSize(T));
      Exit;
    End;
    For J := 0 To C^.NF - 1 Do
    Begin
      F := C^.FArr[J];
      Src := ParamRefNode(PT, Move);
      N := FieldNode(Src, F);
      If Not IsRef(F^.Ty) Then N^.Xv := Move;
      D := ThisDest(F^.Ofs);
      Mark := G.NTemp;
      If Not IsRef(F^.Ty) And (Unqual(F^.Ty)^.Kind = TY_ARRAY) Then CopyArrayAt(D, F^.Ty, MakeAddr(N), Move, False)
      Else GenInitAt(D, F^.Ty, N, IK_EXPR);
      TempsDestroy(Mark);
    End;
    Exit;
  End;
  If S^.Name = NmOperAssign Then
  Begin
    PT := S^.Ty^.PT^[0];
    Move := PT^.Kind = TY_RREF;
    If (C^.TrivCopy And Not C^.Poly) Or C^.IsUnion Then
    Begin
      D := ThisDest(0);
      PushDest(D);
      Emit(IR_LDLOC, 12, M_I4, 4);
      EmitCopy(TypeSize(T));
    End
    Else
    Begin
      For J := 0 To C^.NB - 1 Do
      Begin
        Src := ParamRefNode(PT, Move);
        BS := BaseAdjust(Src, C^.B[J].Ty);
        BS^.Xv := Move;
        ThisObj := BaseAdjust(MakeDeref(ThisNode), C^.B[J].Ty);
        Mark := G.NTemp;
        N := BuildAssign(T_ASSIGN, ThisObj, BS, BS);
        GenDiscard(N);
        TempsDestroy(Mark);
      End;
      For J := 0 To C^.NF - 1 Do
      Begin
        F := C^.FArr[J];
        If IsRef(F^.Ty) Then Continue;
        Src := ParamRefNode(PT, Move);
        N := FieldNode(Src, F);
        N^.Xv := Move;
        Mark := G.NTemp;
        If Unqual(F^.Ty)^.Kind = TY_ARRAY Then
        Begin
          D := ThisDest(F^.Ofs);
          CopyArrayAt(D, F^.Ty, MakeAddr(N), Move, True);
        End
        Else
        Begin
          ThisObj := FieldNode(MakeDeref(ThisNode), F);
          ThisObj^.Ty := Unqual(ThisObj^.Ty);
          N := BuildAssign(T_ASSIGN, ThisObj, N, N);
          GenDiscard(N);
        End;
        TempsDestroy(Mark);
      End;
    End;
    { return *this }
    If G.RetSlot <> 0 Then
    Begin
      Emit(IR_LDLOC, 8, M_I4, 4);
      Emit(IR_STLOC, G.RetSlot, M_I4, 4);
    End;
    Exit;
  End;
  Err('membre implicite non pris en charge : ' + SymQName(S));
End;

{ ---------------- noms speciaux ---------------- }

Procedure InitNames;
Begin
  NmCtor := NameId('#ctor');
  NmDtor := NameId('#dtor');
  NmConv := NameId('operator #conv');
  NmThis := NameId('this');
  NmMain := NameId('main');
  NmStd := NameId('std');
  NmOperNew := NameId('operator new');
  NmOperDel := NameId('operator delete');
  NmOperNewA := NameId('operator new[]');
  NmOperDelA := NameId('operator delete[]');
  NmOperCall := NameId('operator()');
  NmOperIdx := NameId('operator[]');
  NmOperAssign := OperName(T_ASSIGN);
  NmOperArrow := OperName(T_ARROW);
  NmBegin := NameId('begin');
  NmEnd := NameId('end');
  NmInitList := NameId('initializer_list');
  NmVaStart := NameId('__builtin_va_start');
  NmVaArg := NameId('__builtin_va_arg');
  NmVaEnd := NameId('__builtin_va_end');
  NmVaCopy := NameId('__builtin_va_copy');
  NmOverride := NameId('override');
  NmFinal := NameId('final');
  NmTypeInfo := NameId('type_info');
  NmImport := NameId('__import');
  NmIntrinsic := NameId('__intrinsic');
  NmOffsetof := NameId('__builtin_offsetof');
  NmSizeT := NameId('size_t');
  NmDummy := NameId('#anonyme');
  NmDefault0 := NameId('#defaut');
  NmBuiltinVaList := NameId('__builtin_va_list');
  NmBadCast := NameId('bad_cast');
  NmSize := NameId('size');
  NmData := NameId('data');
  NmLambda := NameId('#lambda');
  NmGet := NameId('get');
  NmCdecl := NameId('__cdecl');
  NmStdcall := NameId('__stdcall');
  NmAttr := NameId('__attribute__');
  NmDeclspec := NameId('__declspec');
  NmNullptrT := NameId('nullptr_t');
  NmExpect := NameId('__builtin_expect');
End;

{ ---------------- point d'entree ---------------- }

Function FindMain : PSym;
Var I : LongInt; S, R : PSym;
Begin
  R := Nil;
  For I := 1 To SrcCnt Do
  Begin
    If TUGlobal[I] = Nil Then Continue;
    S := LookupInNs(TUGlobal[I], NmMain, 0);
    While S <> Nil Do
    Begin
      If (S^.Kind = SK_FUNC) And (S^.Name = NmMain) And (S^.BodyS > 0) And (S^.Scope = TUGlobal[I]) Then
      Begin
        If (R <> Nil) And (R <> S) Then ErrorAt(S^.Ln, S^.Cl, 'main d' + #130 + 'finie deux fois')
        Else R := S;
      End;
      S := S^.Over;
    End;
  End;
  FindMain := R;
End;

Procedure GenEntry(M : PSym);
Var C : TGenCtx; I, NP, VK : LongInt;
Begin
  SaveCtx(C);
  EntryFn := FuncNew(FK_ENTRY);
  Fn^[EntryFn]^.Name := 'entree';
  Fn^[EntryFn]^.Done := True;
  G.Fn_ := EntryFn; CurFn := EntryFn;
  Inc(FuncLevelCnt);
  G.Level := FuncLevelCnt;
  G.RetSlot := LocalAlloc(8, 4);
  Emit(IR_ENTRYOS, 0, 0, 0);
  CallLibIR('__cppc_init', VK_NONE);
  For I := 0 To ExtraCnt - 1 Do Emit(IR_CALL, ExtraInit^[I], VK_NONE, 0);
  NP := M^.Ty^.NP;
  If NP >= 1 Then CallLibIR('__cppc_argc', VK_I4);
  If NP >= 2 Then CallLibIR('__cppc_argv', VK_I4);
  For I := 3 To NP Do Emit(IR_PUSHI, 0, 0, 0);
  VK := RetVK(M^.Ty);
  Emit(IR_CALL, FnOfSym(M), VK, 0);
  If VK = VK_NONE Then Emit(IR_PUSHI, 0, 0, 0);
  CallLibIR('exit', VK_NONE);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If ErrCnt = 0 Then BackendFunc(EntryFn) Else IRCnt := 0;
  RestoreCtx(C);
End;
{ ==================================================================== }
{ Partie 10 - Fichier ELF (essais sous Linux), ligne de commande       }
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
    If (Fn^[I] <> Nil) And (Fn^[I]^.Code >= 0) Then WriteLn(F, HexStr8(CodeVA + Fn^[I]^.Code), ' ', Fn^[I]^.Name);
  Close(F);
  If Opt.Listing And (ListB.Len > 0) Then
  Begin
    Assign(F, Nm + '.LST');
    Rewrite(F);
    If IOResult <> 0 Then Exit;
    For I := 0 To ListB.Len - 1 Do
      If ListB.P^[I] <> 13 Then Write(F, Chr(ListB.P^[I]));
    Close(F);
  End;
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
  If Not Opt.PreOnly Then Bilan(Ok);
  If Ok Then Halt(EXIT_OK) Else Halt(EXIT_ERRORS);
End;

{ ---------------- compilation ---------------- }

Function CompileRtFuncs : Boolean;
Var I : LongInt; Changed : Boolean;
Begin
  Changed := False;
  For I := 1 To FnCnt Do
    If (Fn^[I]^.Code < 0) And ((Fn^[I]^.Kind = FK_RT) Or (Fn^[I]^.Kind = FK_THUNK)) Then
    Begin
      BackendFunc(I);
      Changed := True;
    End;
  CompileRtFuncs := Changed;
End;

{ fonctions appelees mais jamais definies }
Procedure CheckCode;
Var I : LongInt;
Begin
  For I := 1 To FnCnt Do
    If (Fn^[I]^.Code < 0) And (Fn^[I]^.Kind = FK_SUB) Then
    Begin
      ErrorNoPos('r' + #130 + 'f' + #130 + 'rence ' + #133 + ' une fonction non d' + #130 + 'finie : ' + Fn^[I]^.Name);
      Fn^[I]^.Frame := 0;
      IRCnt := 0;
      Emit(IR_RET, Fn^[I]^.ArgBytes, VK_NONE, 0);
      BackendFunc(I);
    End;
End;

Procedure FailNow;
Begin
  If Not Opt.SyntaxOnly And Not Opt.PreOnly Then DelFile(Opt.OutFile);
  Finish(False);
End;

Procedure ParseTU(I : LongInt);
Var Start : LongInt;
Begin
  CurTU := I;
  PrgFile(I, SrcCnt, 0, FileBase(SrcName[I]));
  PrgSet(1, 10 + (50 * (I - 1)) Div SrcCnt);
  Start := PreprocessTU(I);
  If Opt.PreOnly Then Exit;
  PrgSet(2, 10 + (50 * (I - 1)) Div SrcCnt);
  GlobalScope := NewScope(SC_NS, Nil);
  StdScope := Nil;
  CurScope := GlobalScope;
  TUGlobal[I] := GlobalScope;
  TUStd[I] := Nil;
  LinkageC := 0;
  CurAccess := K_PUBLIC;
  TP := Start;
  HalfGT := -1;
  While (TK <> T_EOF) And Not ErrLimitHit Do
  Begin
    ParseDeclaration(GlobalScope);
    If CurScope <> GlobalScope Then CurScope := GlobalScope;
  End;
  TUStd[I] := StdScope;
  PrgSet(3, 20 + (50 * I) Div SrcCnt);
  ProcessWork;
  PrgSet(4, 20 + (50 * I) Div SrcCnt);
End;

Procedure Compile;
Var I : LongInt; M : PSym; Nm : String; Changed : Boolean;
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
  If Opt.OutFile = '' Then
  Begin
    If Opt.Platform = PL_LINUX Then Opt.OutFile := ChangeExt(SrcName[1], '')
    Else Opt.OutFile := ChangeExt(SrcName[1], '.EXE');
  End;
  NoChecks := Opt.NoChecks;
  PpOnly := Opt.PreOnly;
  InitTypes;
  InitNames;
  BackendInit;
  LoadLibrary;
  Verbose(IStr(HdrCnt) + ' en-t' + #136 + 'tes int' + #130 + 'gr' + #130 + 's, ' + IStr(SrcLines[0]) + ' lignes');
  StrOfsCap := 0;
  For I := 1 To SrcCnt Do
  Begin
    If Not FileExists(SrcName[I]) Then
    Begin
      ErrorNoPos('fichier source introuvable : ' + SrcName[I]);
      Continue;
    End;
    ParseTU(I);
    If ErrLimitHit Then Break;
    If LibErrors > 0 Then Break;
  End;
  StepDone('analyse');
  If Opt.PreOnly Then
  Begin
    If ErrCnt > 0 Then Halt(EXIT_ERRORS);
    Halt(EXIT_OK);
  End;
  If ErrCnt > 0 Then FailNow;
  If Opt.SyntaxOnly Then Finish(True);
  { edition des liens }
  PrgSet(5, 80);
  M := FindMain;
  If M = Nil Then
  Begin
    ErrorNoPos('fonction main absente');
    FailNow;
  End;
  GenEntry(M);
  Repeat
    ProcessWork;
    Changed := CompileRtFuncs;
    If WorkPos < WorkCnt Then Changed := True;
  Until Not Changed Or ErrLimitHit;
  If ErrCnt > 0 Then FailNow;
  CheckCode;
  If ErrCnt > 0 Then FailNow;
  EntryCode := Fn^[EntryFn]^.Code;
  StepDone('code');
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions');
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
  HelpLine('Usage : CPPC [options] programme.cpp [autres.cpp ...]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des #include "...", r' + #130 + 'p' + #130 + 'table, ou /I:A;B');
  HelpLine(' /D:NOM[=val]   d' + #130 + 'finit une macro (r' + #130 + 'p' + #130 + 'table)');
  HelpLine(' /E             pr' + #130 + 'traitement seulement (sortie standard)');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (pointeur nul...)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZCPPC.PRG (C++ Developer)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Sources .CPP .CC .CXX .C (compil' + #130 + 's en C++), en-t' + #136 + 'tes .H .HPP ; plusieurs unit' + #130 + 's li' + #130 + 'es.');
  HelpLine('Biblioth' + #138 + 'ques int' + #130 + 'gr' + #130 + 'es : C (stdio stdlib string ctype math time assert limits');
  HelpLine('float stdarg stddef setjmp) et C++ (iostream iomanip fstream sstream string');
  HelpLine('vector list map set stack queue deque utility algorithm iterator exception');
  HelpLine('stdexcept memory typeinfo functional numeric cmath cstring cstdlib ...).');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Or Opt.PreOnly Then Exit;
  OutLine('CPPC ' + CPPC_VERSION + ' - compilateur C++ pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('CPPC: erreur: ' + S);
  OutLine('CPPC /? pour l''aide');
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
      Else If (U = 'D') Or (U = 'DEFINE') Then
      Begin
        If V = '' Then UsageError('nom de macro attendu apr' + #138 + 's /D:');
        If Opt.DefCnt >= 64 Then UsageError('trop de /D:');
        Inc(Opt.DefCnt);
        Opt.Defs[Opt.DefCnt] := V;
      End
      Else If (U = 'E') Then Opt.PreOnly := True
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
      Else If (U = 'LIST') Then Begin Opt.Listing := True; Opt.MapFile := True; End
      Else If (U = 'STACK') Then
      Begin
        If Not NumArg(V, Opt.StackSize) Then UsageError('nombre attendu apr' + #138 + 's /STACK:');
      End
      Else If (U = 'VERSION') Then Opt.Version := True
      Else UsageError('option inconnue : ' + A);
    End
    Else
    Begin
      If SrcCnt >= MAX_FILES - 1 Then UsageError('trop de fichiers');
      Inc(SrcCnt);
      SrcName[SrcCnt] := A;
    End;
  End;
End;

Begin
  ParseArgs;
  Logo;
  If Opt.Help Then Begin ShowHelp; Halt(EXIT_OK); End;
  If Opt.Version Then Begin OutLine('CPPC ' + CPPC_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
