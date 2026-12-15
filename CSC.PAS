{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: CSC - Zero C#, compilateur compatible C# pour OS/2, Windows et DOS.
}

(* ============================================================
  CSC.PAS - Zero C# : compilateur compatible C# pour OS2-Zero

  Reprend des parties de CSCW32.PAS et CSC86.PAS du depot DEV-COOLS
  (lexeur, conventions des messages, disposition d'un PE Win32) et,
  pour l'ecriture des executables LX et la table des ordinaux de
  DOSCALLS.DLL, TOOLS/OS2PC.PAS (cible -COS2LX) de ce depot. Zero C#
  va beaucoup plus loin que ces deux compilateurs : classes,
  heritage, interfaces, structures, generiques, delegues et
  fermetures, exceptions, chaines UTF-16, bibliotheque de classes.

  Usage : CSC [options] fichier.cs ...   (CSC /? pour l'aide)

  ------------------------------------------------------------
  1. Cibles
  ------------------------------------------------------------
  /platform:os2 (defaut) : executable LX 32 bits (format d'OS/2 2.x,
    Warp 3 et Warp 4) qui n'importe que DOSCALLS.DLL, par ordinal ;
    il fonctionne donc sur un OS/2 d'origine et dans OS2-Zero.
  /platform:win32 : executable PE 32 bits qui n'importe que des
    fonctions de KERNEL32.DLL que le noyau d'OS2-Zero exporte aussi
    (WriteFile, CreateFileA, HeapAlloc...) : il fonctionne sous
    Windows et dans OS2-Zero.
  /platform:dos : executable MZ 8086 (mode reel, 16 bits, sans
    386) pour MS-DOS 3.0 ou mieux et la machine virtuelle DOS (V86)
    d'OS2-Zero (voir plus bas, section 8).
  CSC ne lance aucun autre programme : il produit lui-meme le code
  machine et l'executable, en memoire, puis l'ecrit par blocs de
  32 Ko.

  ------------------------------------------------------------
  2. Phases
  ------------------------------------------------------------
  a) Lecture des sources (un seul BlockRead par fichier ; UTF-8,
     avec ou sans BOM, ou page de code 850 convertie en UTF-8).
  b) Lexeur et preprocesseur (#if/#elif/#else/#endif, #define,
     #undef, #region, #pragma warning, #error, #warning, #line,
     #nullable) : jetons dans un tableau ; chaines interpolees
     $"..{x,8:F2}.." decoupees en jetons (debut, texte, trou,
     alignement, format, fin) ; chaines verbatim @"..", litteraux
     u/l/ul/f/d/m, 0x, 0b, separateurs _, \u et \x.
  c) Analyseur syntaxique (descente recursive, retour arriere sur
     le tableau de jetons pour les generiques, les conversions et
     les lambdas) -> arbre syntaxique (enregistrements TNode
     alloues dans le tas, sans limite fixe).
  d) Declaration des types : espaces de noms, using (et les using
     implicites de .NET 6 : System, System.IO, System.Linq,
     System.Collections.Generic, System.Text, System.Threading),
     classes, structures, interfaces, enumerations, delegues,
     membres (champs, constantes, methodes, proprietes, indexeurs,
     constructeurs, operateurs, conversions, evenements).
     Generiques : specialisation (monomorphisation) a la demande :
     List<int> et List<string> sont deux types distincts, chacun
     avec son code.
  e) Generation : a partir de Main (et des constructeurs statiques),
     seules les methodes atteintes sont compilees (liste de travail) ;
     une classe instanciee fait compiler ses methodes virtuelles.
     Chaque methode est parcourue une fois : verification des types,
     surcharge, conversions, constantes, et emission du code
     intermediaire (IR) dans le meme parcours. Le type d'une
     sous-expression s'obtient par une passe "a blanc" de la meme
     fonction (aucune emission, aucun message).
  f) Representation intermediaire : machine a pile de mots de
     32 bits (voir "Partie 8 - IR") : valeurs I4 (entiers, booleens,
     caracteres, references), I8 (long), R8 (double ; float est
     arrondi a la simple precision au rangement), structures (N
     octets). Etiquettes symboliques, appels de fonctions par
     numero, appels virtuels par case de table, appels d'interface,
     blocs try (enregistrements de gestionnaire dans le cadre de
     pile), sous-programmes finally (CALL/RET dans le cadre).
  g) Generateur 80386 : traduit l'IR en code machine (sommet de pile
     garde dans EAX quand c'est possible, x87 pour les doubles).
     Le generateur 8086 (Partie 9 bis) traduit la meme IR.
  h) Ecrivains : LX (objets code, donnees, pile ; corrections
     internes 32 bits ; importations DOSCALLS par ordinal), PE
     (sections .text, .data, .idata ; image a 00400000h) et MZ
     (Partie 10, fin : en-tete, relocations de segments).

  ------------------------------------------------------------
  3. Convention d'appel du code produit
  ------------------------------------------------------------
  Arguments empiles de gauche a droite (ordre d'evaluation de C#),
  "this" empile en dernier ([EBP+8]), pile nettoyee par l'appele
  (RET n). Resultat : EAX (I4), EDX:EAX (I8), ST(0) (R8), ou, pour
  une structure, dans une zone reservee par l'appelant au-dessus
  des arguments. Un delegue est un objet [table][cible][fonction]
  [suivant] : l'appel empile les arguments, puis la cible, et
  appelle la fonction ; une methode statique est atteinte par un
  petit adaptateur qui retire la cible.

  ------------------------------------------------------------
  4. Objets en memoire
  ------------------------------------------------------------
  Objet : [table virtuelle][champs]. Table virtuelle : [+0 infos du
  type][+4 table des interfaces][+8 methodes : ToString, Equals,
  GetHashCode, puis celles de la classe]. Chaine : [table][longueur]
  [caracteres UTF-16][0]. Tableau : [table][longueur][elements] ;
  tableau a N dimensions : [table][longueur][dimensions][elements].
  Valeur encadree (boxing) : [table][valeur] ; les methodes virtuelles
  d'une structure encadree passent par un adaptateur qui decale
  "this" de 4 octets. Tas : blocs de 1 Mo (DosAllocMem sous OS/2,
  HeapAlloc sous Windows ; paragraphes de la memoire conventionnelle
  sous MS-DOS) decoupes en sequence ; pas de ramasse-
  miettes en phase 1 (la memoire est rendue a la fin du programme).

  ------------------------------------------------------------
  5. Bibliotheques integrees
  ------------------------------------------------------------
  L'essentiel de la bibliotheque (System.Object, String,
  StringBuilder, Console, Math, Convert, List<T>, Dictionary<K,V>,
  HashSet<T>, Queue<T>, Stack<T>, exceptions, File, StreamReader,
  LINQ...) est ecrit EN C# (Partie 50 : tableau ZLIB_LINES) et
  compile avec le programme par le meme compilateur ; seules les
  methodes atteintes produisent du code. En dessous, peu de
  primitives par cible :
    - les fonctions du systeme declarees [DllImport] dans la
      bibliotheque (DosWrite, DosOpen... pour os2 ; WriteFile,
      CreateFileA... pour win32), choisies par #if ZCS_OS2 /
      ZCS_WIN32 / ZCS_DOS ;
    - les intrinseques (methodes extern de la classe __Rt et de
      Math sans DllImport) traduites directement en code :
      lecture/ecriture de la memoire, copie de blocs, fonctions
      x87, cadre de pile, saut vers un gestionnaire d'exception.
  La cible DOS fournit ses primitives dans les blocs #if ZCS_DOS de
  la bibliotheque (int 21h) ; le reste de la bibliotheque est commun.

  ------------------------------------------------------------
  6. Extensions de Zero C# (refusees par /strict, erreur CS9001)
  ------------------------------------------------------------
  - fonctions et variables globales hors des classes :
      int Carre(int x) => x * x;
      int compteur = 0;
      void Main() { Console.WriteLine(Carre(4)); }
    elles sont rangees dans une classe implicite et appelables de
    partout (fichiers multiples compris) ;
  - Main global (static facultatif) ;
  - decimal est accepte mais calcule en double (avertissement
    CS9002).
  Un programme C# doit se compiler avec Zero C# ; l'inverse n'est
  pas necessairement vrai.

  ------------------------------------------------------------
  7. Limites connues
  ------------------------------------------------------------
  Pas de ramasse-miettes ; pas de reflexion (seulement GetType(),
  typeof, Name, FullName) ; pas de async/await ni de fils ; dynamic,
  unsafe/pointeurs, stackalloc et types anonymes ne sont pas pris en
  charge ; la culture est l'invariante (point decimal) ; decimal est
  calcule en double.
  Les iterateurs (yield return) sont des coroutines : chacun a sa
  propre pile de 64 Ko (bibliotheque : __IterBase, Partie 50),
  basculee par l'intrinseque CoSwitch ; les operateurs LINQ de
  filtrage et de projection (Where, Select, Take, Skip, Concat,
  Zip...) sont differes, les autres (OrderBy, GroupBy, ToList...)
  sont immediats. Les enregistrements (record, record struct) et
  "with" sont pris en charge : le compilateur ecrit lui-meme leurs
  membres (ToString, Equals, GetHashCode, ==, !=) en C#.
  Les nombres reels : les litteraux sont lus exactement (StrToDbl,
  Partie 1, grands entiers) ; a l'execution, double.Parse et
  ToString font leur mise a l'echelle en precision etendue
  (intrinseques ScaleX et ScaleRound). Un float est passe et rendu
  en double (8 octets) ; la fonction appelee le range en float.
  Sous MS-DOS (section 8) : un objet fait au plus 64 Ko, les
  variables statiques 64 Ko en tout, la pile 64 Ko, et un
  coprocesseur 8087 est exige pour les calculs en virgule flottante.

  ------------------------------------------------------------
  8. Phase 2 : cible MS-DOS 8086 (/platform:dos)
  ------------------------------------------------------------
  Le generateur 8086 (Partie 9 bis) traduit la meme IR que le
  generateur 80386, avec les memes conventions (arguments de gauche
  a droite, "this" en dernier, l'appele depile, structure rendue par
  un tampon, exceptions logicielles par la chaine HandlerTop).
  Seules instructions du 8086/8088 (et du 8087) : pas de 186, pas de
  386 ; le programme tourne sur un PC d'origine.
  Modele memoire (equivalent du modele "large" des compilateurs DOS) :
    - une valeur I4 de l'IR occupe deux mots ; une reference est un
      pointeur long segment:decalage de 32 bits (decalage dans le mot
      bas), ce qui garde les tailles de l'IR ; null = 0:0 (le controle
      de null teste le segment) ;
    - chaque fonction a son propre segment de code (debut aligne sur
      16 octets, IP = 0) : tous les appels sont longs (CALL FAR, RETF
      n) ; une fonction fait au plus 64 Ko (CS9022) ;
    - DS = segment des variables statiques et du runtime (64 Ko au
      plus, CS9023), adressees directement ; SS:BP pour le cadre ; le
      cadre a la meme disposition qu'en 32 bits ([BP+4] adresse de
      retour longue, [BP+8] premier argument) ;
    - pile : /stack, 64 Ko au plus ; chaque prologue verifie qu'il
      reste 1 Ko de pile, sinon StackOverflowException ;
    - tas : des paragraphes DOS, de la fin du programme a la fin de la
      memoire conventionnelle (mot 2 du PSP) ; chaque objet commence a
      un decalage 0 dans son segment et fait au plus 64 Ko (au-dela :
      OutOfMemoryException "Objet trop grand pour MS-DOS") ; les
      constantes (chaines...) sont des pointeurs normalises ;
    - resultats : DX:AX (32 bits), DX:CX:BX:AX (64 bits), ST(0) ;
      divisions de 32 bits par des routines du runtime (RT_UDIV32,
      RT_SDIV32) ; 64 bits et multiplications controlees en C# dans
      la bibliotheque (__Rt.Div8, UDiv8, MulOvf4...).
  Virgule flottante : un coprocesseur 8087 (ou mieux) est exige. Le
  programme ne le verifie que s'il contient des instructions x87 et
  s'arrete alors avec un message clair s'il n'y en a pas. Une
  emulation logicielle des double IEEE en code 8086 ecrit a la main
  aurait ete longue, lente et lourde pour 640 Ko ; tout PC qui fait
  tourner OS2-Zero (et sa machine virtuelle DOS) a un x87. Seules
  les instructions du 8087 sont produites (FWAIT avant chacune,
  FSTSW en memoire puis SAHF) : Sin, Cos, Tan, Atan, Atan2 et Exp,
  que le 8087 ne sait pas calculer, sont ecrits en C# (__M87,
  algorithmes de fdlibm, a 1 ou 2 ulp) ; Sqrt et Log utilisent FSQRT
  et FYL2X. Le symbole ZCS_SOFTMATH fait employer ces versions C#
  aussi sur les autres cibles (essais).
  Ecrivain MZ (Partie 10) : un petit code de demarrage (sauver le
  PSP, DS = ES = segment des statiques, mise a zero, tas, detection
  du 8087, mot de controle) puis saut a l'entree ; relocations MZ
  pour chaque mot de segment (65535 au plus) ; le programme sans son
  tas doit tenir sous 576 Ko (CS9024). [DllImport] est refuse
  (CS9021).
  Primitives DOS (bibliotheque, #if ZCS_DOS, classe __Os) : int 21h
  pour la console, les fichiers, les repertoires, la date et l'heure,
  l'environnement, les arguments du PSP et le code de sortie (4Ch) ;
  int 10h pour les couleurs et le curseur ; int 1Ah pour l'horloge ;
  l'intrinseque __Rt.Intr appelle une interruption avec un bloc de
  registres. Les iterateurs ont une pile de 16 Ko (64 Ko ailleurs).
  ============================================================ *)

Program CSC;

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
  ZCS_VERSION = '1.0';
  ZCS_DATE    = '2026';

  EXIT_OK      = 0;
  EXIT_ERRORS  = 1;
  EXIT_CMDLINE = 2;
  EXIT_INTERNAL = 3;

  PLAT_OS2   = 1;
  PLAT_WIN32 = 2;
  PLAT_DOS   = 3;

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

{ ==================================================================== }
{ Chaines litterales (UTF-16)                                          }
{ ==================================================================== }

Var
  SPool : PWordArr;
  SPoolLen, SPoolCap : LongInt;
  SLitStart, SLitLen : PLongArr;
  SLitCnt, SLitCap, SLitCap2 : LongInt;
  SCur : Array[0..4095] Of Word;   { chaine en construction (lexeur) }
  SCurLen : LongInt;

{ enregistre la chaine SCur et rend son numero (les doublons sont fusionnes
  plus tard, au moment de les placer dans les donnees) }
Function SLitAdd : LongInt;
Var I : LongInt;
Begin
  Inc(SLitCnt);
  If SLitCnt >= SLitCap Then Grow(Pointer(SLitStart), SLitCap, SLitCnt + 1, 4);
  If SLitCnt >= SLitCap2 Then Grow(Pointer(SLitLen), SLitCap2, SLitCnt + 1, 4);
  If SPoolLen + SCurLen + 1 > SPoolCap Then Grow(Pointer(SPool), SPoolCap, SPoolLen + SCurLen + 1, 2);
  SLitStart^[SLitCnt] := SPoolLen;
  SLitLen^[SLitCnt] := SCurLen;
  For I := 0 To SCurLen - 1 Do SPool^[SPoolLen + I] := SCur[I];
  Inc(SPoolLen, SCurLen);
  SLitAdd := SLitCnt;
End;

{ chaine ASCII -> litteral }
Function SLitOf(Const S : String) : LongInt;
Var I : LongInt;
Begin
  SCurLen := Length(S);
  For I := 1 To Length(S) Do SCur[I - 1] := Ord(S[I]);
  SLitOf := SLitAdd;
End;

{ litteral -> chaine courte (caracteres > 255 remplaces par ?) }
Function SLitStr(K : LongInt) : String;
Var R : String; I, N, C : LongInt;
Begin
  R := '';
  N := SLitLen^[K];
  If N > 250 Then N := 250;
  For I := 0 To N - 1 Do
  Begin
    C := SPool^[SLitStart^[K] + I];
    If C > 255 Then C := 63;
    R := R + Chr(C);
  End;
  SLitStr := R;
End;

{ Unicode -> page de code 850 (pour afficher un texte du programme) }
Const
  CP850_HI : Array[128..255] Of Word = (
    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);

Function UniTo850(C : LongInt) : LongInt;
Var I : LongInt;
Begin
  If C < 128 Then Begin UniTo850 := C; Exit; End;
  For I := 128 To 255 Do
    If CP850_HI[I] = C Then Begin UniTo850 := I; Exit; End;
  UniTo850 := 63;
End;

{ ==================================================================== }
{ Options de la ligne de commande                                      }
{ ==================================================================== }

Type
  TOptions = Record
    OutFile : String;
    Platform : LongInt;
    MainClass : String;
    Optimize, Debug, Checked, Unsafe, Strict : Boolean;
    WarnLevel : LongInt;
    WarnAsError : Boolean;
    ErrorLimit : LongInt;
    FullPaths, NoLogo, Quiet, Verbose, ShowTime : Boolean;
    Listing, AsmOut, MapFile : Boolean;
    StackSize, HeapSize : LongInt;
    SyntaxOnly, Prg, ListLib, Version, Help, Test : Boolean;
    HelpTopic : String;
    NoImplicitUsings, NoStdLib : Boolean;
    NoWarn : String;     { ;CS0168;CS0219; }
    Defines : String;    { ;A;B; }
  End;

Const
  PL_OS2 = 1; PL_WIN32 = 2; PL_DOS = 3;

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
  PrgMem : PLongArr;         { \SHAREMEM\ZCSC.PRG (ou Nil) }
  PrgCounter : LongInt;
  PragmaFile, PragmaLine, PragmaCode, PragmaOn : PLongArr;
  PragmaCnt, PragmaCap1, PragmaCap2, PragmaCap3, PragmaCap4 : LongInt;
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
  S := '\SHAREMEM\ZCSC.PRG';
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
  If N > 63 Then N := 63;
  For I := 0 To N - 1 Do P^[40 + I] := Ord(Nm[I + 1]);
  P^[40 + N] := 0;
  Inc(PrgCounter);
  PrgMem^[9] := PrgCounter;
End;

Procedure PrgLine(Ln : LongInt);
Var Pc : LongInt;
Begin
  If PrgMem = Nil Then Exit;
  PrgMem^[2] := Ln;
  { bibliotheque integree (fichier 0) : 0 a 20 % ; fichiers : 20 a 35 % }
  If PrgMem^[3] > 0 Then
  Begin
    If PrgMem^[7] = 0 Then Pc := Ln * 20 Div PrgMem^[3]
    Else If PrgMem^[8] > 0 Then
      Pc := 20 + ((PrgMem^[7] - 1) * 15 + Ln * 15 Div PrgMem^[3]) Div PrgMem^[8]
    Else Pc := 0;
    If (Pc > PrgMem^[4]) And (Pc <= 35) Then PrgMem^[4] := Pc;
  End;
  Inc(PrgCounter);
  PrgMem^[9] := PrgCounter;
End;

{ position : Cl = numero de fichier * 65536 + colonne }
Function PosText(Ln, Cl : LongInt) : String;
Var F : LongInt; N : String;
Begin
  F := (Cl Shr 16) And $FF;
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'CSC'; Exit; End;
  N := SrcName[F];
  If (F > 0) And Not Opt.FullPaths Then N := FileBase(N);
  PosText := N + '(' + IStr(Ln) + ',' + IStr(Cl And $FFFF) + ')';
End;

Procedure OutLine(Const S : String);
Begin
  WriteLn(S);
End;

Procedure ErrorAt(Ln, Cl, Code : LongInt; Const Msg : String);
Var C : String;
Begin
  If Suppress > 0 Then Begin Inc(SupErrs); Exit; End;
  If ErrLimitHit Then Exit;
  { une seule erreur par position }
  If (Ln > 0) And (Ln = LastErrLn) And (Cl = LastErrCl) Then Exit;
  LastErrLn := Ln; LastErrCl := Cl;
  Inc(ErrCnt);
  If ((Cl Shr 16) And $FF) = 0 Then If Ln > 0 Then Inc(LibErrors);
  C := IStr(Code);
  While Length(C) < 4 Do C := '0' + C;
  OutLine(PosText(Ln, Cl) + ': erreur CS' + C + ': ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('CSC: erreur CS2034: Trop d''erreurs : la compilation s''arr' + #136 + 'te.');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Code : LongInt; Const Msg : String);
Var C : String;
Begin
  Inc(ErrCnt);
  C := IStr(Code);
  While Length(C) < 4 Do C := '0' + C;
  OutLine('CSC: erreur CS' + C + ': ' + Msg);
End;

Function WarnDisabled(Ln, Cl, Code : LongInt) : Boolean;
Var I, F : LongInt; R : Boolean; C : String;
Begin
  C := IStr(Code);
  While Length(C) < 4 Do C := '0' + C;
  If Pos(';CS' + C + ';', Opt.NoWarn) > 0 Then Begin WarnDisabled := True; Exit; End;
  R := False;
  F := (Cl Shr 16) And $FF;
  For I := 0 To PragmaCnt - 1 Do
    If (PragmaFile^[I] = F) And (PragmaLine^[I] <= Ln) And
       ((PragmaCode^[I] = Code) Or (PragmaCode^[I] = 0)) Then
      R := PragmaOn^[I] = 0;
  WarnDisabled := R;
End;

Procedure WarnAt(Level, Ln, Cl, Code : LongInt; Const Msg : String);
Var C : String;
Begin
  If Suppress > 0 Then Exit;
  If ((Cl Shr 16) And $FF) = 0 Then Exit;   { pas d'avertissement dans la bibliotheque }
  If Level > Opt.WarnLevel Then Exit;
  If WarnDisabled(Ln, Cl, Code) Then Exit;
  If Opt.WarnAsError Then Begin ErrorAt(Ln, Cl, Code, Msg); Exit; End;
  Inc(WarnCnt);
  C := IStr(Code);
  While Length(C) < 4 Do C := '0' + C;
  OutLine(PosText(Ln, Cl) + ': avertissement CS' + C + ': ' + Msg);
  If PrgMem <> Nil Then PrgMem^[6] := WarnCnt;
End;

Procedure PragmaAdd(F, Ln, Code, OnOff : LongInt);
Begin
  If PragmaCnt >= PragmaCap1 Then Grow(Pointer(PragmaFile), PragmaCap1, PragmaCnt + 1, 4);
  If PragmaCnt >= PragmaCap2 Then Grow(Pointer(PragmaLine), PragmaCap2, PragmaCnt + 1, 4);
  If PragmaCnt >= PragmaCap3 Then Grow(Pointer(PragmaCode), PragmaCap3, PragmaCnt + 1, 4);
  If PragmaCnt >= PragmaCap4 Then Grow(Pointer(PragmaOn), PragmaCap4, PragmaCnt + 1, 4);
  PragmaFile^[PragmaCnt] := F;
  PragmaLine^[PragmaCnt] := Ln;
  PragmaCode^[PragmaCnt] := Code;
  PragmaOn^[PragmaCnt] := OnOff;
  Inc(PragmaCnt);
End;

Procedure Fatal(Const Msg : String);
Begin
  OutLine('CSC: erreur CS9999: erreur interne : ' + Msg);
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
{ Partie 2 - Lexeur et preprocesseur                                   }
{ ==================================================================== }

Const
  TK_EOF = 0; TK_ID = 1; TK_KW = 2; TK_INT = 3; TK_REAL = 4; TK_CHR = 5;
  TK_STR = 6; TK_OP = 7;
  TK_IBEG = 8; TK_ITEXT = 9; TK_IHOLE = 10; TK_IALIGN = 11; TK_IFMT = 12;
  TK_IHEND = 13; TK_IEND = 14;

  { operateurs }
  OP_LBRACE = 1; OP_RBRACE = 2; OP_LPAR = 3; OP_RPAR = 4; OP_LBRACK = 5;
  OP_RBRACK = 6; OP_SEMI = 7; OP_COMMA = 8; OP_DOT = 9; OP_COLON = 10;
  OP_DCOLON = 11; OP_QUEST = 12; OP_QQ = 13; OP_QQEQ = 14; OP_QDOT = 15;
  OP_QBRACK = 16; OP_PLUS = 17; OP_MINUS = 18; OP_STAR = 19; OP_SLASH = 20;
  OP_PERCENT = 21; OP_AMP = 22; OP_BAR = 23; OP_CARET = 24; OP_NOT = 25;
  OP_TILDE = 26; OP_ASSIGN = 27; OP_LT = 28; OP_GT = 29; OP_PLUSEQ = 30;
  OP_MINUSEQ = 31; OP_STAREQ = 32; OP_SLASHEQ = 33; OP_PERCENTEQ = 34;
  OP_AMPEQ = 35; OP_BAREQ = 36; OP_CARETEQ = 37; OP_SHLEQ = 38; OP_EQ = 39;
  OP_NE = 40; OP_LE = 41; OP_GE = 42; OP_ANDAND = 43; OP_OROR = 44;
  OP_INC = 45; OP_DEC = 46; OP_SHL = 47; OP_ARROW = 48; OP_LAMBDA = 49;
  OP_DOTDOT = 50; OP_SHR = 51; OP_SHRU = 52; OP_SHREQ = 53; OP_SHRUEQ = 54;
  OP_HAT = 55;

  OP_NAMES : Array[1..55] Of String[4] = (
    '{', '}', '(', ')', '[', ']', ';', ',', '.', ':', '::', '?', '??', '??=',
    '?.', '?[', '+', '-', '*', '/', '%', '&', '|', '^', '!', '~', '=', '<',
    '>', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '==', '!=',
    '<=', '>=', '&&', '||', '++', '--', '<<', '->', '=>', '..', '>>', '>>>',
    '>>=', '>>>=', '^');

  { mots-cles reserves : numerotes 1..KW_COUNT (= numero du nom) }
  KW_COUNT = 77;
  KW_NAMES : Array[1..KW_COUNT] Of String[10] = (
    'abstract', 'as', 'base', 'bool', 'break', 'byte', 'case', 'catch',
    'char', 'checked', 'class', 'const', 'continue', 'decimal', 'default',
    'delegate', 'do', 'double', 'else', 'enum', 'event', 'explicit',
    'extern', 'false', 'finally', 'fixed', 'float', 'for', 'foreach',
    'goto', 'if', 'implicit', 'in', 'int', 'interface', 'internal', 'is',
    'lock', 'long', 'namespace', 'new', 'null', 'object', 'operator', 'out',
    'override', 'params', 'private', 'protected', 'public', 'readonly',
    'ref', 'return', 'sbyte', 'sealed', 'short', 'sizeof', 'stackalloc',
    'static', 'string', 'struct', 'switch', 'this', 'throw', 'true', 'try',
    'typeof', 'uint', 'ulong', 'unchecked', 'unsafe', 'ushort', 'using',
    'virtual', 'void', 'volatile', 'while');

  KW_ABSTRACT = 1; KW_AS = 2; KW_BASE = 3; KW_BOOL = 4; KW_BREAK = 5;
  KW_BYTE = 6; KW_CASE = 7; KW_CATCH = 8; KW_CHAR = 9; KW_CHECKED = 10;
  KW_CLASS = 11; KW_CONST = 12; KW_CONTINUE = 13; KW_DECIMAL = 14;
  KW_DEFAULT = 15; KW_DELEGATE = 16; KW_DO = 17; KW_DOUBLE = 18;
  KW_ELSE = 19; KW_ENUM = 20; KW_EVENT = 21; KW_EXPLICIT = 22;
  KW_EXTERN = 23; KW_FALSE = 24; KW_FINALLY = 25; KW_FIXED = 26;
  KW_FLOAT = 27; KW_FOR = 28; KW_FOREACH = 29; KW_GOTO = 30; KW_IF = 31;
  KW_IMPLICIT = 32; KW_IN = 33; KW_INT = 34; KW_INTERFACE = 35;
  KW_INTERNAL = 36; KW_IS = 37; KW_LOCK = 38; KW_LONG = 39;
  KW_NAMESPACE = 40; KW_NEW = 41; KW_NULL = 42; KW_OBJECT = 43;
  KW_OPERATOR = 44; KW_OUT = 45; KW_OVERRIDE = 46; KW_PARAMS = 47;
  KW_PRIVATE = 48; KW_PROTECTED = 49; KW_PUBLIC = 50; KW_READONLY = 51;
  KW_REF = 52; KW_RETURN = 53; KW_SBYTE = 54; KW_SEALED = 55; KW_SHORT = 56;
  KW_SIZEOF = 57; KW_STACKALLOC = 58; KW_STATIC = 59; KW_STRING = 60;
  KW_STRUCT = 61; KW_SWITCH = 62; KW_THIS = 63; KW_THROW = 64; KW_TRUE = 65;
  KW_TRY = 66; KW_TYPEOF = 67; KW_UINT = 68; KW_ULONG = 69;
  KW_UNCHECKED = 70; KW_UNSAFE = 71; KW_USHORT = 72; KW_USING = 73;
  KW_VIRTUAL = 74; KW_VOID = 75; KW_VOLATILE = 76; KW_WHILE = 77;

Type
  TTok = Record
    K, V, Ln, Cl, F : LongInt;    { F bit 0 : precede d'un blanc }
    E : LongInt;                  { colonne qui suit le jeton }
    IV : Int64;
    FV : Double;
  End;
  TTokArr = Array[0..$FFFFFF] Of TTok;
  PTokArr = ^TTokArr;

Var
  Toks : PTokArr;
  TokCnt, TokCap : LongInt;

  { noms contextuels frequents }
  N_VAR, N_GET, N_SET, N_INIT, N_VALUE, N_ADD, N_REMOVE, N_PARTIAL, N_WHERE,
  N_YIELD, N_ASYNC, N_AWAIT, N_NAMEOF, N_WHEN, N_AND, N_OR, N_NOT, N_RECORD,
  N_GLOBAL, N_DYNAMIC, N_SYSTEM, N_MAIN, N_ARGS, N_ITEM, N_LENGTH, N_COUNT,
  N_TOSTRING, N_EQUALS, N_GETHASHCODE, N_INVOKE, N_DISPOSE, N_GETENUM,
  N_MOVENEXT, N_CURRENT, N_HASVALUE, N_VALUE2, N_NINT, N_NUINT, N_FILE,
  N_REQUIRED, N_WITH, N_UNMANAGED, N_NOTNULL, N_MANAGED, N_RT, N_CCTOR,
  N_CTOR, N_ZGLOBAL, N_RANK, N_EMPTY, N_DEALLOC, N_SCOPED : LongInt;

  { etat du lexeur }
  LxBuf : TBuf;
  LxPos, LxLn, LxLS, LxFile : LongInt;
  LxLineStart : Boolean;   { seuls des blancs depuis le debut de la ligne }
  LxSpace : Boolean;
  LxDefs : String;         { ;A;B; symboles definis dans ce fichier }
  LxCondAct, LxCondTaken, LxCondPar : Array[0..63] Of Boolean;
  LxCondDepth : LongInt;

Procedure TokAdd(K, V : LongInt; Ln, Cl : LongInt);
Begin
  If TokCnt >= TokCap Then Grow(Pointer(Toks), TokCap, TokCnt + 1, SizeOf(TTok));
  Toks^[TokCnt].K := K;
  Toks^[TokCnt].V := V;
  Toks^[TokCnt].Ln := Ln;
  Toks^[TokCnt].Cl := Cl;
  If LxSpace Then Toks^[TokCnt].F := 1 Else Toks^[TokCnt].F := 0;
  Toks^[TokCnt].IV := 0;
  Toks^[TokCnt].E := (LxFile Shl 16) + (LxPos - LxLS + 1);
  Toks^[TokCnt].FV := 0;
  Inc(TokCnt);
  LxSpace := False;
End;

Procedure LexInitNames;
Var I : LongInt;
Begin
  For I := 1 To KW_COUNT Do
    If NameId(KW_NAMES[I]) <> I Then Fatal('mots-cles');
  N_VAR := NameId('var'); N_GET := NameId('get'); N_SET := NameId('set');
  N_INIT := NameId('init'); N_VALUE := NameId('value'); N_ADD := NameId('add');
  N_REMOVE := NameId('remove'); N_PARTIAL := NameId('partial');
  N_WHERE := NameId('where'); N_YIELD := NameId('yield');
  N_ASYNC := NameId('async'); N_AWAIT := NameId('await');
  N_NAMEOF := NameId('nameof'); N_WHEN := NameId('when');
  N_AND := NameId('and'); N_OR := NameId('or'); N_NOT := NameId('not');
  N_RECORD := NameId('record'); N_GLOBAL := NameId('global');
  N_DYNAMIC := NameId('dynamic'); N_SYSTEM := NameId('System');
  N_MAIN := NameId('Main'); N_ARGS := NameId('args'); N_ITEM := NameId('Item');
  N_LENGTH := NameId('Length'); N_COUNT := NameId('Count');
  N_TOSTRING := NameId('ToString'); N_EQUALS := NameId('Equals');
  N_GETHASHCODE := NameId('GetHashCode'); N_INVOKE := NameId('Invoke');
  N_DISPOSE := NameId('Dispose'); N_GETENUM := NameId('GetEnumerator');
  N_MOVENEXT := NameId('MoveNext'); N_CURRENT := NameId('Current');
  N_HASVALUE := NameId('HasValue'); N_VALUE2 := NameId('Value');
  N_NINT := NameId('nint'); N_NUINT := NameId('nuint'); N_FILE := NameId('file');
  N_REQUIRED := NameId('required'); N_WITH := NameId('with');
  N_UNMANAGED := NameId('unmanaged'); N_NOTNULL := NameId('notnull');
  N_MANAGED := NameId('managed'); N_RT := NameId('__Rt');
  N_CCTOR := NameId('.cctor'); N_CTOR := NameId('.ctor');
  N_ZGLOBAL := NameId('__Global'); N_RANK := NameId('Rank');
  N_EMPTY := NameId('Empty'); N_DEALLOC := NameId('Finalize');
  N_SCOPED := NameId('scoped');
End;

{ ---------------- encodage : UTF-8 valide, sinon CP850 -> UTF-8 ------------ }

Function ValidUtf8(Var B : TBuf) : Boolean;
Var I, C, N, K : LongInt;
Begin
  ValidUtf8 := False;
  I := 0;
  While I < B.Len Do
  Begin
    C := B.P^[I];
    If C < $80 Then N := 0
    Else If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3
    Else Exit;
    For K := 1 To N Do
      If (I + K >= B.Len) Or ((B.P^[I + K] And $C0) <> $80) Then Exit;
    I := I + N + 1;
  End;
  ValidUtf8 := True;
End;

Procedure PutUtf8(Var B : TBuf; C : LongInt);
Begin
  If C < $80 Then BufB(B, C)
  Else If C < $800 Then
  Begin
    BufB(B, $C0 Or (C Shr 6)); BufB(B, $80 Or (C And $3F));
  End
  Else If C < $10000 Then
  Begin
    BufB(B, $E0 Or (C Shr 12)); BufB(B, $80 Or ((C Shr 6) And $3F)); BufB(B, $80 Or (C And $3F));
  End
  Else
  Begin
    BufB(B, $F0 Or (C Shr 18)); BufB(B, $80 Or ((C Shr 12) And $3F));
    BufB(B, $80 Or ((C Shr 6) And $3F)); BufB(B, $80 Or (C And $3F));
  End;
End;

Procedure NormalizeSource(Var B : TBuf);
Var R : TBuf; I : LongInt;
Begin
  If (B.Len >= 3) And (B.P^[0] = $EF) And (B.P^[1] = $BB) And (B.P^[2] = $BF) Then
  Begin
    Move(B.P^[3], B.P^[0], B.Len - 3);
    Dec(B.Len, 3);
  End;
  If ValidUtf8(B) Then Exit;
  BufInit(R);
  For I := 0 To B.Len - 1 Do
    If B.P^[I] < 128 Then BufB(R, B.P^[I]) Else PutUtf8(R, CP850_HI[B.P^[I]]);
  FreeMem(B.P, B.Cap);
  B := R;
End;

{ ---------------- caracteres ---------------- }

Function LxCh(Ofs : LongInt) : LongInt;
Begin
  If LxPos + Ofs < LxBuf.Len Then LxCh := LxBuf.P^[LxPos + Ofs] Else LxCh := 0;
End;

Function LxCol : LongInt;
Begin
  LxCol := (LxFile Shl 16) + (LxPos - LxLS + 1);
End;

Procedure LxNewLine;
Begin
  Inc(LxLn);
  LxLS := LxPos;
  LxLineStart := True;
  If (PrgMem <> Nil) And (LxLn Mod 50 = 0) Then PrgLine(LxLn);
End;

Function IsIdStart(C : LongInt) : Boolean;
Begin
  IsIdStart := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C = 95) Or (C >= 128);
End;

Function IsIdChar(C : LongInt) : Boolean;
Begin
  IsIdChar := IsIdStart(C) Or ((C >= 48) And (C <= 57));
End;

Function HexVal(C : LongInt) : LongInt;
Begin
  If (C >= 48) And (C <= 57) Then HexVal := C - 48
  Else If (C >= 65) And (C <= 70) Then HexVal := C - 55
  Else If (C >= 97) And (C <= 102) Then HexVal := C - 87
  Else HexVal := -1;
End;

{ lit un caractere UTF-8 a la position courante, rend le point de code }
Function LxGetCp : LongInt;
Var C, N, K, R : LongInt;
Begin
  C := LxCh(0);
  If C < $80 Then Begin Inc(LxPos); LxGetCp := C; Exit; End;
  If (C And $E0) = $C0 Then Begin N := 1; R := C And $1F; End
  Else If (C And $F0) = $E0 Then Begin N := 2; R := C And $0F; End
  Else Begin N := 3; R := C And $07; End;
  Inc(LxPos);
  For K := 1 To N Do
  Begin
    R := (R Shl 6) Or (LxCh(0) And $3F);
    Inc(LxPos);
  End;
  LxGetCp := R;
End;

Procedure SCurPut(C : LongInt);
Begin
  If SCurLen >= 4090 Then Exit;
  If C >= $10000 Then
  Begin
    C := C - $10000;
    SCur[SCurLen] := $D800 + (C Shr 10); Inc(SCurLen);
    SCur[SCurLen] := $DC00 + (C And $3FF); Inc(SCurLen);
  End
  Else
  Begin
    SCur[SCurLen] := C; Inc(SCurLen);
  End;
End;

{ sequence d'echappement apres la barre oblique inverse }
Function LxEscape : LongInt;
Var C, V, K, H : LongInt;
Begin
  C := LxCh(0); Inc(LxPos);
  Case Chr(C) Of
    'n' : LxEscape := 10;
    't' : LxEscape := 9;
    'r' : LxEscape := 13;
    '0' : LxEscape := 0;
    'a' : LxEscape := 7;
    'b' : LxEscape := 8;
    'f' : LxEscape := 12;
    'v' : LxEscape := 11;
    'e' : LxEscape := 27;
    '\', '''', '"' : LxEscape := C;
    'u', 'U', 'x' :
      Begin
        V := 0; K := 0;
        While True Do
        Begin
          H := HexVal(LxCh(0));
          If H < 0 Then Break;
          If (C = Ord('u')) And (K = 4) Then Break;
          If (C = Ord('U')) And (K = 8) Then Break;
          If (C = Ord('x')) And (K = 4) Then Break;
          V := V * 16 + H;
          Inc(LxPos); Inc(K);
        End;
        If K = 0 Then ErrorAt(LxLn, LxCol, 1009, 'S' + #130 + 'quence d''' + #130 + 'chappement non reconnue');
        LxEscape := V;
      End;
  Else
    ErrorAt(LxLn, LxCol, 1009, 'S' + #130 + 'quence d''' + #130 + 'chappement non reconnue');
    LxEscape := C;
  End;
End;

{ ---------------- preprocesseur ---------------- }

Function LxActive : Boolean;
Begin
  If LxCondDepth = 0 Then LxActive := True Else LxActive := LxCondAct[LxCondDepth];
End;

Function DefinedSym(Const S : String) : Boolean;
Begin
  DefinedSym := (Pos(';' + S + ';', LxDefs) > 0) Or (Pos(';' + S + ';', Opt.Defines) > 0);
End;

Var
  PpLine : String;
  PpPos : LongInt;

Procedure PpSkipSp;
Begin
  While (PpPos <= Length(PpLine)) And ((PpLine[PpPos] = ' ') Or (PpLine[PpPos] = #9)) Do Inc(PpPos);
End;

Function PpIdent : String;
Var S : String;
Begin
  PpSkipSp;
  S := '';
  While (PpPos <= Length(PpLine)) And IsIdChar(Ord(PpLine[PpPos])) Do
  Begin
    S := S + PpLine[PpPos];
    Inc(PpPos);
  End;
  PpIdent := S;
End;

Function PpOr : Boolean; Forward;

Function PpUnary : Boolean;
Var S : String;
Begin
  PpSkipSp;
  If (PpPos <= Length(PpLine)) And (PpLine[PpPos] = '!') Then
  Begin
    Inc(PpPos);
    PpUnary := Not PpUnary;
  End
  Else If (PpPos <= Length(PpLine)) And (PpLine[PpPos] = '(') Then
  Begin
    Inc(PpPos);
    PpUnary := PpOr;
    PpSkipSp;
    If (PpPos <= Length(PpLine)) And (PpLine[PpPos] = ')') Then Inc(PpPos);
  End
  Else
  Begin
    S := PpIdent;
    If S = 'true' Then PpUnary := True
    Else If S = 'false' Then PpUnary := False
    Else
    Begin
      If S = '' Then ErrorAt(LxLn, LxCol, 1517, 'Expression de pr' + #130 + 'processeur non valide');
      PpUnary := DefinedSym(S);
    End;
  End;
End;

Function PpEq : Boolean;
Var A, B : Boolean; Op : LongInt;
Begin
  A := PpUnary;
  While True Do
  Begin
    PpSkipSp;
    If Copy(PpLine, PpPos, 2) = '==' Then Op := 1
    Else If Copy(PpLine, PpPos, 2) = '!=' Then Op := 2
    Else Break;
    Inc(PpPos, 2);
    B := PpUnary;
    If Op = 1 Then A := A = B Else A := A <> B;
  End;
  PpEq := A;
End;

Function PpAnd : Boolean;
Var A, B : Boolean;
Begin
  A := PpEq;
  While True Do
  Begin
    PpSkipSp;
    If Copy(PpLine, PpPos, 2) <> '&&' Then Break;
    Inc(PpPos, 2);
    B := PpEq;
    A := A And B;
  End;
  PpAnd := A;
End;

Function PpOr : Boolean;
Var A, B : Boolean;
Begin
  A := PpAnd;
  While True Do
  Begin
    PpSkipSp;
    If Copy(PpLine, PpPos, 2) <> '||' Then Break;
    Inc(PpPos, 2);
    B := PpAnd;
    A := A Or B;
  End;
  PpOr := A;
End;

{ directive : LxPos est sur le '#' }
Procedure LxDirective;
Var D, S, Rest : String; C, Cl, K, Code : LongInt; V : Boolean;
Begin
  Cl := LxCol;
  Inc(LxPos);
  PpLine := '';
  While (LxPos < LxBuf.Len) And (LxCh(0) <> 10) And (LxCh(0) <> 13) Do
  Begin
    If Length(PpLine) < 250 Then PpLine := PpLine + Chr(LxCh(0));
    Inc(LxPos);
  End;
  { commentaire de fin de ligne }
  K := Pos('//', PpLine);
  If K > 0 Then PpLine := Copy(PpLine, 1, K - 1);
  PpPos := 1;
  D := PpIdent;
  PpSkipSp;
  Rest := Copy(PpLine, PpPos, 255);
  While (Length(Rest) > 0) And (Rest[Length(Rest)] = ' ') Do Rest := Copy(Rest, 1, Length(Rest) - 1);
  If D = 'if' Then
  Begin
    If LxCondDepth >= 63 Then Fatal('#if trop imbriques');
    Inc(LxCondDepth);
    LxCondPar[LxCondDepth] := (LxCondDepth = 1) Or LxCondAct[LxCondDepth - 1];
    V := PpOr;
    LxCondAct[LxCondDepth] := LxCondPar[LxCondDepth] And V;
    LxCondTaken[LxCondDepth] := V;
  End
  Else If D = 'elif' Then
  Begin
    If LxCondDepth = 0 Then ErrorAt(LxLn, Cl, 1028, 'Directive de pr' + #130 + 'processeur inattendue')
    Else
    Begin
      V := PpOr;
      If LxCondTaken[LxCondDepth] Then LxCondAct[LxCondDepth] := False
      Else
      Begin
        LxCondAct[LxCondDepth] := LxCondPar[LxCondDepth] And V;
        LxCondTaken[LxCondDepth] := V;
      End;
    End;
  End
  Else If D = 'else' Then
  Begin
    If LxCondDepth = 0 Then ErrorAt(LxLn, Cl, 1028, 'Directive de pr' + #130 + 'processeur inattendue')
    Else
    Begin
      LxCondAct[LxCondDepth] := LxCondPar[LxCondDepth] And Not LxCondTaken[LxCondDepth];
      LxCondTaken[LxCondDepth] := True;
    End;
  End
  Else If D = 'endif' Then
  Begin
    If LxCondDepth = 0 Then ErrorAt(LxLn, Cl, 1028, 'Directive de pr' + #130 + 'processeur inattendue')
    Else Dec(LxCondDepth);
  End
  Else If Not LxActive Then
  Begin
    { directives ignorees dans une partie inactive }
  End
  Else If D = 'define' Then
  Begin
    S := PpIdent;
    If (S <> '') And Not DefinedSym(S) Then LxDefs := LxDefs + S + ';';
  End
  Else If D = 'undef' Then
  Begin
    S := PpIdent;
    K := Pos(';' + S + ';', LxDefs);
    If K > 0 Then Delete(LxDefs, K, Length(S) + 1);
  End
  Else If D = 'error' Then ErrorAt(LxLn, Cl, 1029, '#error : ''' + Rest + '''')
  Else If D = 'warning' Then WarnAt(1, LxLn, Cl, 1030, '#warning : ''' + Rest + '''')
  Else If D = 'pragma' Then
  Begin
    S := PpIdent;
    If S = 'warning' Then
    Begin
      S := PpIdent;
      If (S = 'disable') Or (S = 'restore') Then
      Begin
        If S = 'disable' Then K := 0 Else K := 1;
        PpSkipSp;
        If PpPos > Length(PpLine) Then PragmaAdd(LxFile, LxLn, 0, K)
        Else
          While PpPos <= Length(PpLine) Do
          Begin
            S := PpIdent;
            If (Length(S) > 2) And ((S[1] = 'C') Or (S[1] = 'c')) Then S := Copy(S, 3, 255);
            Val(S, Code, C);
            If (C = 0) And (Code > 0) Then PragmaAdd(LxFile, LxLn, Code, K);
            PpSkipSp;
            If (PpPos <= Length(PpLine)) And (PpLine[PpPos] = ',') Then Inc(PpPos)
            Else Break;
          End;
      End;
    End;
  End
  Else If (D = 'region') Or (D = 'endregion') Or (D = 'line') Or (D = 'nullable') Then
  Begin
  End
  Else ErrorAt(LxLn, Cl, 1024, 'Directive de pr' + #130 + 'processeur attendue');
End;

{ ---------------- jetons ---------------- }

Procedure LexToken; Forward;

{ chaine normale (apres le guillemet ouvrant) ; Verb : @"..." }
Procedure LxString(Verb : Boolean; Ln, Cl : LongInt);
Var C : LongInt;
Begin
  SCurLen := 0;
  While True Do
  Begin
    C := LxCh(0);
    If LxPos >= LxBuf.Len Then
    Begin
      ErrorAt(Ln, Cl, 1010, 'Nouvelle ligne dans une constante');
      Break;
    End;
    If C = 34 Then
    Begin
      If Verb And (LxCh(1) = 34) Then
      Begin
        SCurPut(34); Inc(LxPos, 2); Continue;
      End;
      Inc(LxPos);
      Break;
    End;
    If (C = 10) And Not Verb Then
    Begin
      ErrorAt(Ln, Cl, 1010, 'Nouvelle ligne dans une constante');
      Break;
    End;
    If (C = 92) And Not Verb Then
    Begin
      Inc(LxPos);
      SCurPut(LxEscape);
      Continue;
    End;
    If C = 10 Then
    Begin
      Inc(LxPos); SCurPut(10); LxNewLine; LxLineStart := False; Continue;
    End;
    SCurPut(LxGetCp);
  End;
End;

{ chaine brute """...""" (C# 11) : LxPos apres les guillemets ouvrants }
Procedure LxRawString(NQ, Ln, Cl : LongInt);
Var C, K, Ind, I, Start, LastNl : LongInt; Multi : Boolean;
Begin
  SCurLen := 0;
  Multi := False;
  { contenu multiligne si la ligne d'ouverture se termine ici }
  K := 0;
  While (LxCh(K) = 32) Or (LxCh(K) = 9) Do Inc(K);
  If (LxCh(K) = 13) Or (LxCh(K) = 10) Then
  Begin
    Multi := True;
    LxPos := LxPos + K;
    If LxCh(0) = 13 Then Inc(LxPos);
    If LxCh(0) = 10 Then Begin Inc(LxPos); LxNewLine; LxLineStart := False; End;
  End;
  Start := SCurLen; LastNl := -1;
  While LxPos < LxBuf.Len Do
  Begin
    C := LxCh(0);
    If C = 34 Then
    Begin
      K := 0;
      While LxCh(K) = 34 Do Inc(K);
      If K >= NQ Then
      Begin
        Inc(LxPos, NQ);
        Break;
      End;
      For I := 1 To K Do SCurPut(34);
      Inc(LxPos, K);
      Continue;
    End;
    If C = 13 Then Begin Inc(LxPos); Continue; End;
    If C = 10 Then
    Begin
      Inc(LxPos); LastNl := SCurLen; SCurPut(10); LxNewLine; LxLineStart := False; Continue;
    End;
    SCurPut(LxGetCp);
  End;
  If Multi And (LastNl >= 0) Then
  Begin
    { retirer la derniere ligne (indentation de fermeture) et l'indentation commune }
    Ind := SCurLen - LastNl - 1;
    SCurLen := LastNl;
    If Ind > 0 Then
    Begin
      K := 0; I := Start;
      While I < SCurLen Do
      Begin
        C := 0;
        While (C < Ind) And (I < SCurLen) And ((SCur[I] = 32) Or (SCur[I] = 9)) Do Begin Inc(I); Inc(C); End;
        While (I < SCurLen) And (SCur[I] <> 10) Do Begin SCur[K] := SCur[I]; Inc(K); Inc(I); End;
        If I < SCurLen Then Begin SCur[K] := 10; Inc(K); Inc(I); End;
      End;
      SCurLen := K;
    End;
  End;
End;

{ chaine interpolee $"..." : LxPos apres le guillemet ouvrant }
Procedure LxInterp(Verb : Boolean; Ln, Cl : LongInt);
Var C, Depth, K, L0 : LongInt; Done : Boolean;
Begin
  TokAdd(TK_IBEG, 0, Ln, Cl);
  SCurLen := 0;
  While True Do
  Begin
    C := LxCh(0);
    If LxPos >= LxBuf.Len Then
    Begin
      ErrorAt(Ln, Cl, 1010, 'Nouvelle ligne dans une constante');
      Break;
    End;
    If C = 34 Then
    Begin
      If Verb And (LxCh(1) = 34) Then Begin SCurPut(34); Inc(LxPos, 2); Continue; End;
      Inc(LxPos);
      Break;
    End;
    If (C = 10) And Not Verb Then
    Begin
      ErrorAt(Ln, Cl, 1010, 'Nouvelle ligne dans une constante');
      Break;
    End;
    If (C = 92) And Not Verb Then Begin Inc(LxPos); SCurPut(LxEscape); Continue; End;
    If (C = 123) And (LxCh(1) = 123) Then Begin SCurPut(123); Inc(LxPos, 2); Continue; End;
    If (C = 125) And (LxCh(1) = 125) Then Begin SCurPut(125); Inc(LxPos, 2); Continue; End;
    If C = 10 Then Begin Inc(LxPos); SCurPut(10); LxNewLine; LxLineStart := False; Continue; End;
    If C = 123 Then
    Begin
      If SCurLen > 0 Then TokAdd(TK_ITEXT, SLitAdd, LxLn, LxCol);
      SCurLen := 0;
      TokAdd(TK_IHOLE, 0, LxLn, LxCol);
      Inc(LxPos);
      Depth := 0; Done := False;
      While Not Done Do
      Begin
        { blancs }
        While (LxPos < LxBuf.Len) And ((LxCh(0) = 32) Or (LxCh(0) = 9) Or (LxCh(0) = 13) Or (LxCh(0) = 10)) Do
        Begin
          If LxCh(0) = 10 Then Begin Inc(LxPos); LxNewLine; LxLineStart := False; End
          Else Inc(LxPos);
        End;
        If LxPos >= LxBuf.Len Then Break;
        C := LxCh(0);
        If (Depth = 0) And (C = 125) Then
        Begin
          TokAdd(TK_IHEND, 0, LxLn, LxCol);
          Inc(LxPos);
          Done := True;
        End
        Else If (Depth = 0) And (C = 44) Then
        Begin
          TokAdd(TK_IALIGN, 0, LxLn, LxCol);
          Inc(LxPos);
        End
        Else If (Depth = 0) And (C = 58) And (LxCh(1) <> 58) Then
        Begin
          Inc(LxPos);
          L0 := LxLn; K := LxCol;
          SCurLen := 0;
          While (LxPos < LxBuf.Len) And (LxCh(0) <> 125) And (LxCh(0) <> 34) Do SCurPut(LxGetCp);
          TokAdd(TK_IFMT, SLitAdd, L0, K);
          SCurLen := 0;
        End
        Else
        Begin
          If (C = 40) Or (C = 91) Or (C = 123) Then Inc(Depth);
          If (C = 41) Or (C = 93) Or (C = 125) Then Dec(Depth);
          LexToken;
        End;
      End;
      SCurLen := 0;
      Continue;
    End;
    SCurPut(LxGetCp);
  End;
  If SCurLen > 0 Then TokAdd(TK_ITEXT, SLitAdd, LxLn, LxCol);
  SCurLen := 0;
  TokAdd(TK_IEND, 0, LxLn, LxCol);
End;

Procedure LxNumber;
Var Ln, Cl, C, B, H, E, Suf : LongInt; V : Int64; S : String; D : Double; IsReal : Boolean;
    F : Single;
Begin
  Ln := LxLn; Cl := LxCol;
  V := 0; IsReal := False; Suf := 0;
  If (LxCh(0) = 48) And ((LxCh(1) = 120) Or (LxCh(1) = 88) Or (LxCh(1) = 98) Or (LxCh(1) = 66)) Then
  Begin
    If (LxCh(1) = 120) Or (LxCh(1) = 88) Then B := 16 Else B := 2;
    Inc(LxPos, 2);
    While True Do
    Begin
      C := LxCh(0);
      If C = 95 Then Begin Inc(LxPos); Continue; End;
      H := HexVal(C);
      If (H < 0) Or (H >= B) Then Break;
      V := V * B + H;
      Inc(LxPos);
    End;
  End
  Else
  Begin
    S := '';
    While True Do
    Begin
      C := LxCh(0);
      If C = 95 Then Begin Inc(LxPos); Continue; End;
      If (C >= 48) And (C <= 57) Then
      Begin
        If Length(S) < 250 Then S := S + Chr(C);
        If Not IsReal Then V := V * 10 + (C - 48);
        Inc(LxPos);
      End
      Else If (C = 46) And (LxCh(1) >= 48) And (LxCh(1) <= 57) And Not IsReal Then
      Begin
        IsReal := True; S := S + '.'; Inc(LxPos);
      End
      Else If ((C = 101) Or (C = 69)) And
              (((LxCh(1) >= 48) And (LxCh(1) <= 57)) Or
               (((LxCh(1) = 43) Or (LxCh(1) = 45)) And (LxCh(2) >= 48) And (LxCh(2) <= 57))) Then
      Begin
        IsReal := True; S := S + 'E'; Inc(LxPos);
        If (LxCh(0) = 43) Or (LxCh(0) = 45) Then Begin S := S + Chr(LxCh(0)); Inc(LxPos); End;
      End
      Else Break;
    End;
    C := LxCh(0);
    If (C = 102) Or (C = 70) Or (C = 100) Or (C = 68) Or (C = 109) Or (C = 77) Then
    Begin
      IsReal := True;
      If (C = 102) Or (C = 70) Then Suf := 1
      Else If (C = 109) Or (C = 77) Then Suf := 3
      Else Suf := 2;
      Inc(LxPos);
    End;
    If IsReal Then
    Begin
      If (Length(S) > 0) And (S[1] = '.') Then S := '0' + S;
      { lecture exacte (StrToDbl, Partie 1) plutot que Val : le strtod
        du systeme hote n'arrondit pas toujours au plus proche }
      If Not StrToDbl(S, D) Then
      Begin
        ErrorAt(Ln, Cl, 594, 'La constante '#133' virgule flottante est en dehors de la plage du type ''double''');
        D := 0;
      End;
      If Suf = 1 Then
      Begin
        If (D > 3.4028235E38) Or (D < -3.4028235E38) Then
        Begin
          ErrorAt(Ln, Cl, 594, 'La constante '#133' virgule flottante est en dehors de la plage du type ''float''');
          D := 0;
        End;
        F := D; D := F;
      End;
      TokAdd(TK_REAL, Suf, Ln, Cl);
      Toks^[TokCnt - 1].FV := D;
      If IsIdChar(LxCh(0)) Then ErrorAt(Ln, Cl, 1002, '; attendu');
      Exit;
    End;
  End;
  { suffixes entiers : u, l, ul, lu }
  While True Do
  Begin
    C := LxCh(0);
    If (C = 117) Or (C = 85) Then Begin Suf := Suf Or 1; Inc(LxPos); End
    Else If (C = 108) Or (C = 76) Then Begin Suf := Suf Or 2; Inc(LxPos); End
    Else Break;
  End;
  TokAdd(TK_INT, Suf, Ln, Cl);
  Toks^[TokCnt - 1].IV := V;
  If IsIdChar(LxCh(0)) Then ErrorAt(Ln, Cl, 1002, '; attendu');
End;

Procedure LexToken;
Var C, C1, C2, Ln, Cl, K, Op : LongInt; S : String; Verb : Boolean;
Begin
  Ln := LxLn; Cl := LxCol;
  C := LxCh(0); C1 := LxCh(1); C2 := LxCh(2);
  { identificateurs et mots-cles }
  If IsIdStart(C) Or ((C = 64) And IsIdStart(C1)) Then
  Begin
    Verb := C = 64;
    If Verb Then Inc(LxPos);
    S := '';
    While IsIdChar(LxCh(0)) Do
    Begin
      If Length(S) < 250 Then S := S + Chr(LxCh(0));
      Inc(LxPos);
    End;
    K := NameId(S);
    If (K <= KW_COUNT) And Not Verb Then TokAdd(TK_KW, K, Ln, Cl)
    Else TokAdd(TK_ID, K, Ln, Cl);
    Exit;
  End;
  If (C >= 48) And (C <= 57) Then Begin LxNumber; Exit; End;
  If (C = 46) And (C1 >= 48) And (C1 <= 57) Then Begin LxNumber; Exit; End;
  { chaines }
  If C = 34 Then
  Begin
    If (C1 = 34) And (C2 = 34) Then
    Begin
      K := 0;
      While LxCh(K) = 34 Do Inc(K);
      Inc(LxPos, K);
      LxRawString(K, Ln, Cl);
      TokAdd(TK_STR, SLitAdd, Ln, Cl);
      Exit;
    End;
    Inc(LxPos);
    LxString(False, Ln, Cl);
    TokAdd(TK_STR, SLitAdd, Ln, Cl);
    Exit;
  End;
  If (C = 64) And (C1 = 34) Then
  Begin
    Inc(LxPos, 2);
    LxString(True, Ln, Cl);
    TokAdd(TK_STR, SLitAdd, Ln, Cl);
    Exit;
  End;
  If (C = 36) And (C1 = 34) Then Begin Inc(LxPos, 2); LxInterp(False, Ln, Cl); Exit; End;
  If ((C = 36) And (C1 = 64) And (C2 = 34)) Or ((C = 64) And (C1 = 36) And (C2 = 34)) Then
  Begin
    Inc(LxPos, 3); LxInterp(True, Ln, Cl); Exit;
  End;
  { caractere }
  If C = 39 Then
  Begin
    Inc(LxPos);
    If LxCh(0) = 92 Then Begin Inc(LxPos); K := LxEscape; End
    Else K := LxGetCp;
    If LxCh(0) <> 39 Then
      ErrorAt(Ln, Cl, 1012, 'Trop de caract' + #138 + 'res dans le litt' + #130 + 'ral de caract' + #138 + 're')
    Else Inc(LxPos);
    If K >= $10000 Then K := 63;
    TokAdd(TK_CHR, 0, Ln, Cl);
    Toks^[TokCnt - 1].IV := K;
    Exit;
  End;
  { operateurs }
  Op := 0; K := 1;
  Case Chr(C) Of
    '{' : Op := OP_LBRACE;
    '}' : Op := OP_RBRACE;
    '(' : Op := OP_LPAR;
    ')' : Op := OP_RPAR;
    '[' : Op := OP_LBRACK;
    ']' : Op := OP_RBRACK;
    ';' : Op := OP_SEMI;
    ',' : Op := OP_COMMA;
    '.' : If C1 = 46 Then Begin Op := OP_DOTDOT; K := 2; End Else Op := OP_DOT;
    ':' : If C1 = 58 Then Begin Op := OP_DCOLON; K := 2; End Else Op := OP_COLON;
    '?' : If C1 = 63 Then
          Begin
            If C2 = 61 Then Begin Op := OP_QQEQ; K := 3; End
            Else Begin Op := OP_QQ; K := 2; End;
          End
          Else If (C1 = 46) And Not ((C2 >= 48) And (C2 <= 57)) Then Begin Op := OP_QDOT; K := 2; End
          Else If C1 = 91 Then Begin Op := OP_QBRACK; K := 2; End
          Else Op := OP_QUEST;
    '+' : If C1 = 43 Then Begin Op := OP_INC; K := 2; End
          Else If C1 = 61 Then Begin Op := OP_PLUSEQ; K := 2; End
          Else Op := OP_PLUS;
    '-' : If C1 = 45 Then Begin Op := OP_DEC; K := 2; End
          Else If C1 = 61 Then Begin Op := OP_MINUSEQ; K := 2; End
          Else If C1 = 62 Then Begin Op := OP_ARROW; K := 2; End
          Else Op := OP_MINUS;
    '*' : If C1 = 61 Then Begin Op := OP_STAREQ; K := 2; End Else Op := OP_STAR;
    '/' : If C1 = 61 Then Begin Op := OP_SLASHEQ; K := 2; End Else Op := OP_SLASH;
    '%' : If C1 = 61 Then Begin Op := OP_PERCENTEQ; K := 2; End Else Op := OP_PERCENT;
    '&' : If C1 = 38 Then Begin Op := OP_ANDAND; K := 2; End
          Else If C1 = 61 Then Begin Op := OP_AMPEQ; K := 2; End
          Else Op := OP_AMP;
    '|' : If C1 = 124 Then Begin Op := OP_OROR; K := 2; End
          Else If C1 = 61 Then Begin Op := OP_BAREQ; K := 2; End
          Else Op := OP_BAR;
    '^' : If C1 = 61 Then Begin Op := OP_CARETEQ; K := 2; End Else Op := OP_CARET;
    '!' : If C1 = 61 Then Begin Op := OP_NE; K := 2; End Else Op := OP_NOT;
    '~' : Op := OP_TILDE;
    '=' : If C1 = 61 Then Begin Op := OP_EQ; K := 2; End
          Else If C1 = 62 Then Begin Op := OP_LAMBDA; K := 2; End
          Else Op := OP_ASSIGN;
    '<' : If C1 = 60 Then
          Begin
            If C2 = 61 Then Begin Op := OP_SHLEQ; K := 3; End
            Else Begin Op := OP_SHL; K := 2; End;
          End
          Else If C1 = 61 Then Begin Op := OP_LE; K := 2; End
          Else Op := OP_LT;
    '>' : If C1 = 61 Then Begin Op := OP_GE; K := 2; End Else Op := OP_GT;
  End;
  If Op = 0 Then
  Begin
    ErrorAt(Ln, Cl, 1056, 'Caract' + #138 + 're inattendu ''' + Chr(C) + '''');
    Inc(LxPos);
    Exit;
  End;
  Inc(LxPos, K);
  TokAdd(TK_OP, Op, Ln, Cl);
End;

{ decoupe le fichier FileNo (deja dans LxBuf) en jetons }
Procedure LexFile(FileNo : LongInt);
Var C : LongInt;
Begin
  LxFile := FileNo;
  LxPos := 0; LxLn := 1; LxLS := 0; LxLineStart := True; LxSpace := True;
  LxDefs := ';';
  LxCondDepth := 0;
  While LxPos < LxBuf.Len Do
  Begin
    C := LxCh(0);
    If C = 10 Then
    Begin
      Inc(LxPos); LxNewLine; LxSpace := True; Continue;
    End;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 11) Then
    Begin
      Inc(LxPos); LxSpace := True; Continue;
    End;
    If (C = 35) And LxLineStart Then
    Begin
      LxDirective;
      Continue;
    End;
    If Not LxActive Then
    Begin
      { partie inactive : sauter la ligne }
      While (LxPos < LxBuf.Len) And (LxCh(0) <> 10) Do Inc(LxPos);
      Continue;
    End;
    LxLineStart := False;
    If (C = 47) And (LxCh(1) = 47) Then
    Begin
      While (LxPos < LxBuf.Len) And (LxCh(0) <> 10) Do Inc(LxPos);
      LxSpace := True;
      Continue;
    End;
    If (C = 47) And (LxCh(1) = 42) Then
    Begin
      Inc(LxPos, 2);
      While (LxPos < LxBuf.Len) And Not ((LxCh(0) = 42) And (LxCh(1) = 47)) Do
      Begin
        If LxCh(0) = 10 Then Begin Inc(LxPos); LxNewLine; LxLineStart := False; End
        Else Inc(LxPos);
      End;
      Inc(LxPos, 2);
      LxSpace := True;
      Continue;
    End;
    LexToken;
  End;
  If LxCondDepth > 0 Then ErrorAt(LxLn, LxCol, 1027, '#endif attendu');
  SrcLines[FileNo] := LxLn;
  LxSpace := True;
  TokAdd(TK_EOF, 0, LxLn, LxCol);
End;

{ ==================================================================== }
{ Partie 3 - Arbre syntaxique                                          }
{ ==================================================================== }

Const
  { expressions }
  NK_INT = 1; NK_REAL = 2; NK_CHR = 3; NK_STR = 4; NK_BOOL = 5; NK_NULL = 6;
  NK_DEFLIT = 7; NK_DEFAULT = 8; NK_THIS = 9; NK_BASE = 10; NK_NAME = 11;
  NK_MEMBER = 12; NK_TYPEREF = 13; NK_CALL = 14; NK_ARG = 15; NK_INDEX = 16;
  NK_UNARY = 17; NK_PREINC = 18; NK_POSTINC = 19; NK_BIN = 20; NK_COND = 21;
  NK_ASSIGN = 22; NK_CAST = 23; NK_IS = 24; NK_AS = 25; NK_TYPEOF = 26;
  NK_SIZEOF = 27; NK_NAMEOF = 28; NK_NEW = 29; NK_NEWARR = 30; NK_ARRINIT = 31;
  NK_OBJINIT = 32; NK_COLINIT = 33; NK_LAMBDA = 34; NK_INTERP = 35;
  NK_HOLE = 36; NK_CHECKEDX = 37; NK_THROWX = 38; NK_SWITCHX = 39; NK_ARM = 40;
  NK_TUPLE = 41; NK_DECLX = 42; NK_REFX = 43; NK_RANGE = 45; NK_FROMEND = 46;
  NK_STACKALLOC = 47; NK_WITHX = 48;
  { motifs }
  NK_PCONST = 50; NK_PTYPE = 51; NK_PDISCARD = 52; NK_PREL = 53; NK_PAND = 54;
  NK_POR = 55; NK_PNOT = 56; NK_PPROP = 57; NK_PSUB = 58; NK_PVAR = 59;
  { instructions }
  NK_BLOCK = 60; NK_EMPTY = 61; NK_EXPRST = 62; NK_LOCALS = 63; NK_VDECL = 64;
  NK_IF = 65; NK_WHILE = 66; NK_DO = 67; NK_FOR = 68; NK_FOREACH = 69;
  NK_SWITCH = 70; NK_SECTION = 71; NK_CASE = 72; NK_DEFCASE = 73;
  NK_BREAK = 74; NK_CONTINUE = 75; NK_RETURN = 76; NK_GOTO = 77;
  NK_LABELED = 78; NK_THROW = 79; NK_TRY = 80; NK_CATCH = 81; NK_USINGST = 82;
  NK_LOCK = 83; NK_CHECKEDST = 84; NK_YIELDRET = 85; NK_YIELDBRK = 86;
  NK_LOCALFUNC = 87; NK_UNSAFEST = 88; NK_ITERNEW = 89;
  { declarations }
  NK_UNIT = 90; NK_USING = 91; NK_NS = 92; NK_TYPEDECL = 93; NK_FIELD = 94;
  NK_METHOD = 95; NK_PARAM = 96; NK_PROP = 97; NK_ACCESSOR = 98; NK_CTOR = 99;
  NK_DTOR = 100; NK_OPDECL = 101; NK_EVENT = 102; NK_ENUMMEM = 103;
  NK_TPARAM = 104; NK_GLOBALST = 105; NK_ATTR = 106; NK_CTORINIT = 107;
  { types }
  NK_TYPE = 110; NK_TEMPV = 120;
  TS_PRED = 1; TS_NAME = 2; TS_ARRAY = 3; TS_NULL = 4; TS_TUPLE = 5; TS_PTR = 6;

  { sortes de declarations de types }
  TD_CLASS = 1; TD_STRUCT = 2; TD_INTERFACE = 3; TD_ENUM = 4; TD_DELEGATE = 5;
  TD_RECORD = 6; TD_RECSTRUCT = 7;

  { modificateurs }
  MF_PUBLIC = 1; MF_PRIVATE = 2; MF_PROTECTED = 4; MF_INTERNAL = 8;
  MF_STATIC = 16; MF_ABSTRACT = 32; MF_VIRTUAL = 64; MF_OVERRIDE = 128;
  MF_SEALED = 256; MF_NEW = 512; MF_READONLY = 1024; MF_CONST = 2048;
  MF_EXTERN = 4096; MF_PARTIAL = 8192; MF_UNSAFE = 16384; MF_VOLATILE = 32768;
  MF_ASYNC = 65536; MF_REF = 131072; MF_REQUIRED = 262144; MF_FILE = 524288;
  MF_EXPRBODY = $100000;  { corps => expression }
  MF_GLOBAL = $200000;    { membre global (extension Zero C#) }
  MF_IMPLICITMAIN = $400000;

  { modes des parametres }
  PM_VAL = 0; PM_REF = 1; PM_OUT = 2; PM_IN = 3; PM_PARAMS = 4;

Type
  PNode = ^TNode;
  TNode = Record
    K, Op, Ln, Cl, N, F, Y : LongInt;
    TC, TE : LongInt;          { type deja calcule (passe a blanc) et son epoque }
    A, B, C, D, L, Nx, T, At : PNode;
    IV : Int64;
    FV : Double;
    X : Pointer;
  End;

Var
  NodeBlk : PByteArr;
  NodeBlkUsed : LongInt;
  NodeCount : LongInt;

Function NewNode(K, Ln, Cl : LongInt) : PNode;
Var P : PNode;
Begin
  If (NodeBlk = Nil) Or (NodeBlkUsed + SizeOf(TNode) > 262144) Then
  Begin
    GetMem(NodeBlk, 262144);
    NodeBlkUsed := 0;
  End;
  P := PNode(@NodeBlk^[NodeBlkUsed]);
  Inc(NodeBlkUsed, (SizeOf(TNode) + 7) And Not 7);
  FillChar(P^, SizeOf(TNode), 0);
  P^.K := K; P^.Ln := Ln; P^.Cl := Cl;
  Inc(NodeCount);
  NewNode := P;
End;

{ ajoute N a la fin d'une liste chainee par Nx }
Procedure ListAdd(Var Head, Tail : PNode; N : PNode);
Begin
  If N = Nil Then Exit;
  If Head = Nil Then Head := N Else Tail^.Nx := N;
  Tail := N;
  While Tail^.Nx <> Nil Do Tail := Tail^.Nx;
End;

Function ListLen(P : PNode) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While P <> Nil Do Begin Inc(N); P := P^.Nx; End;
  ListLen := N;
End;

Function ListAt(P : PNode; I : LongInt) : PNode;
Begin
  While (P <> Nil) And (I > 0) Do Begin P := P^.Nx; Dec(I); End;
  ListAt := P;
End;

{ ==================================================================== }
{ Partie 4 - Analyseur syntaxique (descente recursive)                 }
{ ==================================================================== }

Var
  TP : LongInt;            { jeton courant }
  PQuiet : LongInt;        { > 0 : essai, pas de message }
  PFailed : Boolean;       { un essai a echoue }
  PFileHasStmts : Boolean;

Function TKind(I : LongInt) : LongInt;
Begin
  If TP + I < TokCnt Then TKind := Toks^[TP + I].K Else TKind := TK_EOF;
End;

Function TVal(I : LongInt) : LongInt;
Begin
  If TP + I < TokCnt Then TVal := Toks^[TP + I].V Else TVal := 0;
End;

Function IsOp(Op : LongInt) : Boolean;
Begin
  IsOp := (Toks^[TP].K = TK_OP) And (Toks^[TP].V = Op);
End;

Function IsOpAt(I, Op : LongInt) : Boolean;
Begin
  IsOpAt := (TKind(I) = TK_OP) And (TVal(I) = Op);
End;

Function IsKw(Kw : LongInt) : Boolean;
Begin
  IsKw := (Toks^[TP].K = TK_KW) And (Toks^[TP].V = Kw);
End;

Function IsKwAt(I, Kw : LongInt) : Boolean;
Begin
  IsKwAt := (TKind(I) = TK_KW) And (TVal(I) = Kw);
End;

Function IsId : Boolean;
Begin
  IsId := Toks^[TP].K = TK_ID;
End;

Function IsIdN(N : LongInt) : Boolean;
Begin
  IsIdN := (Toks^[TP].K = TK_ID) And (Toks^[TP].V = N);
End;

Function IsIdAt(I : LongInt) : Boolean;
Begin
  IsIdAt := TKind(I) = TK_ID;
End;

Procedure Adv;
Begin
  If Toks^[TP].K <> TK_EOF Then Inc(TP);
End;

Function CurLn : LongInt;
Begin
  CurLn := Toks^[TP].Ln;
End;

Function CurCl : LongInt;
Begin
  CurCl := Toks^[TP].Cl;
End;

Function TokText(I : LongInt) : String;
Begin
  Case Toks^[I].K Of
    TK_EOF : TokText := 'fin de fichier';
    TK_ID, TK_KW : TokText := NameOf(Toks^[I].V);
    TK_INT, TK_REAL, TK_CHR : TokText := 'constante';
    TK_STR, TK_IBEG : TokText := 'cha' + #140 + 'ne';
    TK_OP : TokText := OP_NAMES[Toks^[I].V];
  Else TokText := '?';
  End;
End;

Procedure PErr(Code : LongInt; Const Msg : String);
Begin
  If PQuiet > 0 Then Begin PFailed := True; Exit; End;
  ErrorAt(CurLn, CurCl, Code, Msg);
End;

Procedure Expect(Op : LongInt);
Begin
  If IsOp(Op) Then Adv
  Else
  Begin
    Case Op Of
      OP_SEMI :
        If (PQuiet = 0) And (TP > 0) And (Toks^[TP - 1].Ln < CurLn) Then
          ErrorAt(Toks^[TP - 1].Ln, Toks^[TP - 1].E, 1002, '; attendu')
        Else PErr(1002, '; attendu');
      OP_RPAR : PErr(1026, ') attendu');
      OP_RBRACE : PErr(1513, '} attendu');
      OP_LBRACE : PErr(1514, '{ attendu');
      OP_RBRACK : PErr(1003, '] attendu');
    Else PErr(1003, 'Erreur de syntaxe, ''' + OP_NAMES[Op] + ''' attendu');
    End;
  End;
End;

Function ExpectId : LongInt;
Begin
  If IsId Then
  Begin
    ExpectId := Toks^[TP].V;
    Adv;
  End
  Else
  Begin
    If Toks^[TP].K = TK_KW Then
      PErr(1041, 'Identificateur attendu ; ''' + TokText(TP) + ''' est un mot cl' + #130)
    Else PErr(1001, 'Identificateur attendu');
    ExpectId := NameId('?');
  End;
End;

{ fermeture de liste d'arguments de type : '>' }
Function IsCloseAngle : Boolean;
Begin
  IsCloseAngle := IsOp(OP_GT);
End;

Function IsPredefKw(K : LongInt) : Boolean;
Begin
  IsPredefKw := (K = KW_BOOL) Or (K = KW_BYTE) Or (K = KW_SBYTE) Or (K = KW_CHAR) Or
    (K = KW_DECIMAL) Or (K = KW_DOUBLE) Or (K = KW_FLOAT) Or (K = KW_INT) Or
    (K = KW_UINT) Or (K = KW_LONG) Or (K = KW_ULONG) Or (K = KW_OBJECT) Or
    (K = KW_SHORT) Or (K = KW_USHORT) Or (K = KW_STRING) Or (K = KW_VOID);
End;

Function ParseExpr : PNode; Forward;
Function ParseStatement : PNode; Forward;
Function ParseBlock : PNode; Forward;
Function ParseTypeQ(Quiet : Boolean) : PNode; Forward;
Function ParsePattern : PNode; Forward;
Function ParseUnary : PNode; Forward;
Function ParseTypeDecl(Mods : LongInt; Attrs : PNode) : PNode; Forward;
Function ParseMember(TypeKind : LongInt; TypeName : LongInt; TopLevel : Boolean) : PNode; Forward;

{ ---------------------------------------------------------------- }
{ Types                                                            }
{ ---------------------------------------------------------------- }

{ <T1, T2> : rend la liste ou Nil ; Ok faux si echec }
Function ParseTypeArgs(Var Ok : Boolean) : PNode;
Var H, Tl, T : PNode;
Begin
  H := Nil; Tl := Nil;
  Ok := False;
  ParseTypeArgs := Nil;
  If Not IsOp(OP_LT) Then Exit;
  Adv;
  { generique ouvert : <> ou <,> }
  If IsOp(OP_GT) Or IsOp(OP_COMMA) Then
  Begin
    T := NewNode(NK_TYPE, CurLn, CurCl); T^.Op := 0;
    ListAdd(H, Tl, T);
    While IsOp(OP_COMMA) Do
    Begin
      Adv;
      T := NewNode(NK_TYPE, CurLn, CurCl); T^.Op := 0;
      ListAdd(H, Tl, T);
    End;
    If Not IsOp(OP_GT) Then Exit;
    Adv;
    Ok := True;
    ParseTypeArgs := H;
    Exit;
  End;
  While True Do
  Begin
    T := ParseTypeQ(True);
    If T = Nil Then Exit;
    ListAdd(H, Tl, T);
    If IsOp(OP_COMMA) Then Begin Adv; Continue; End;
    Break;
  End;
  If Not IsOp(OP_GT) Then Exit;
  Adv;
  Ok := True;
  ParseTypeArgs := H;
End;

{ type de base sans suffixes : mot-cle predefini, nom qualifie ou tuple }
Function ParseTypeBase(Quiet : Boolean) : PNode;
Var T, Q, H, Tl, E : PNode; Ok : Boolean; Save : LongInt;
Begin
  ParseTypeBase := Nil;
  If (Toks^[TP].K = TK_KW) And IsPredefKw(Toks^[TP].V) Then
  Begin
    T := NewNode(NK_TYPE, CurLn, CurCl);
    T^.Op := TS_PRED; T^.IV := Toks^[TP].V;
    Adv;
    ParseTypeBase := T;
    Exit;
  End;
  If IsOp(OP_LPAR) Then
  Begin
    { type tuple (T1 a, T2 b) }
    Save := TP;
    Adv;
    H := Nil; Tl := Nil;
    While True Do
    Begin
      E := ParseTypeQ(True);
      If E = Nil Then Begin TP := Save; Exit; End;
      If IsId Then Begin E^.Y := Toks^[TP].V; Adv; End;
      ListAdd(H, Tl, E);
      If IsOp(OP_COMMA) Then Begin Adv; Continue; End;
      Break;
    End;
    If Not IsOp(OP_RPAR) Or (ListLen(H) < 2) Then Begin TP := Save; Exit; End;
    Adv;
    T := NewNode(NK_TYPE, Toks^[Save].Ln, Toks^[Save].Cl);
    T^.Op := TS_TUPLE; T^.L := H;
    ParseTypeBase := T;
    Exit;
  End;
  If Not IsId Then
  Begin
    If Not Quiet Then PErr(1031, 'Type attendu');
    Exit;
  End;
  T := Nil;
  { global:: }
  If IsIdN(N_GLOBAL) And IsOpAt(1, OP_DCOLON) Then Begin Adv; Adv; End;
  While True Do
  Begin
    If Not IsId Then
    Begin
      If Not Quiet Then PErr(1001, 'Identificateur attendu');
      ParseTypeBase := Nil;
      Exit;
    End;
    Q := NewNode(NK_TYPE, CurLn, CurCl);
    Q^.Op := TS_NAME; Q^.N := Toks^[TP].V;
    Q^.A := T;
    Adv;
    If IsOp(OP_LT) Then
    Begin
      Save := TP;
      Q^.L := ParseTypeArgs(Ok);
      If Not Ok Then
      Begin
        TP := Save;
        If Quiet Then Begin ParseTypeBase := Nil; Exit; End;
        PErr(1003, 'Erreur de syntaxe dans les arguments de type');
        ParseTypeBase := Q;
        Exit;
      End;
    End;
    T := Q;
    If IsOp(OP_DOT) And IsIdAt(1) Then Begin Adv; Continue; End;
    If IsOp(OP_DCOLON) And IsIdAt(1) Then Begin Adv; Continue; End;
    Break;
  End;
  ParseTypeBase := T;
End;

{ type complet avec ?, [] et [,] }
Function ParseTypeQ(Quiet : Boolean) : PNode;
Var T, A : PNode; R : LongInt;
Begin
  ParseTypeQ := Nil;
  T := ParseTypeBase(Quiet);
  If T = Nil Then Exit;
  While True Do
  Begin
    If IsOp(OP_QUEST) Then
    Begin
      { T? : pas si c'est l'operateur conditionnel (a ? b : c) }
      If Quiet And (TKind(1) In [TK_INT, TK_REAL, TK_STR, TK_CHR, TK_IBEG]) Then Break;
      If Quiet And (IsKwAt(1, KW_NEW) Or IsKwAt(1, KW_NULL) Or IsKwAt(1, KW_TRUE) Or
         IsKwAt(1, KW_FALSE) Or IsKwAt(1, KW_THIS) Or IsOpAt(1, OP_LPAR) Or
         IsOpAt(1, OP_MINUS) Or IsOpAt(1, OP_NOT)) Then Break;
      If Quiet And IsIdAt(1) And Not (IsOpAt(2, OP_ASSIGN) Or IsOpAt(2, OP_SEMI) Or
         IsOpAt(2, OP_COMMA) Or IsOpAt(2, OP_RPAR) Or IsKwAt(2, KW_IN) Or IsOpAt(2, OP_LBRACE) Or
         IsOpAt(2, OP_LAMBDA) Or IsOpAt(2, OP_COLON) Or IsOpAt(2, OP_LPAR) Or IsOpAt(2, OP_LT)) Then Break;
      A := NewNode(NK_TYPE, T^.Ln, T^.Cl);
      A^.Op := TS_NULL; A^.A := T;
      T := A;
      Adv;
      Continue;
    End;
    If IsOp(OP_LBRACK) And (IsOpAt(1, OP_RBRACK) Or IsOpAt(1, OP_COMMA)) Then
    Begin
      Adv;
      R := 1;
      While IsOp(OP_COMMA) Do Begin Inc(R); Adv; End;
      If Not IsOp(OP_RBRACK) Then
      Begin
        If Not Quiet Then PErr(1003, '] attendu');
        Exit;
      End;
      Adv;
      A := NewNode(NK_TYPE, T^.Ln, T^.Cl);
      A^.Op := TS_ARRAY; A^.A := T; A^.IV := R;
      T := A;
      Continue;
    End;
    If IsOp(OP_STAR) And Not Quiet Then
    Begin
      A := NewNode(NK_TYPE, T^.Ln, T^.Cl);
      A^.Op := TS_PTR; A^.A := T;
      T := A;
      Adv;
      Continue;
    End;
    Break;
  End;
  ParseTypeQ := T;
End;

Function ParseType : PNode;
Var T : PNode;
Begin
  T := ParseTypeQ(False);
  If T = Nil Then
  Begin
    T := NewNode(NK_TYPE, CurLn, CurCl);
    T^.Op := TS_PRED; T^.IV := KW_OBJECT;
    If Not IsOp(OP_SEMI) And Not IsOp(OP_RBRACE) Then Adv;
  End;
  ParseType := T;
End;

{ les arrays de dimensions dans new int[3][] : rend le type sans dimensions }

{ ---------------------------------------------------------------- }
{ Expressions                                                      }
{ ---------------------------------------------------------------- }

Function MkNode(K : LongInt) : PNode;
Begin
  MkNode := NewNode(K, CurLn, CurCl);
End;

Function ParseArgList(Close : LongInt) : PNode;
Var H, Tl, A, D, T : PNode; Save : LongInt;
Begin
  H := Nil; Tl := Nil;
  If Not IsOp(Close) Then
    While True Do
    Begin
      A := MkNode(NK_ARG);
      If IsId And IsOpAt(1, OP_COLON) And Not IsOpAt(1, OP_DCOLON) Then
      Begin
        A^.N := Toks^[TP].V;
        Adv; Adv;
      End;
      If IsKw(KW_REF) Then Begin A^.Op := PM_REF; Adv; End
      Else If IsKw(KW_OUT) Then Begin A^.Op := PM_OUT; Adv; End
      Else If IsKw(KW_IN) Then Begin A^.Op := PM_IN; Adv; End;
      A^.A := Nil;
      If A^.Op = PM_OUT Then
      Begin
        { out var x / out int x / out _ : declaration }
        Save := TP;
        If IsIdN(N_VAR) And IsIdAt(1) And (IsOpAt(2, OP_COMMA) Or IsOpAt(2, OP_RPAR)) Then
        Begin
          Adv;
          D := MkNode(NK_DECLX);
          D^.N := Toks^[TP].V; Adv;
          A^.A := D;
        End
        Else
        Begin
          Inc(PQuiet);
          T := ParseTypeQ(True);
          Dec(PQuiet);
          If (T <> Nil) And IsId And (IsOpAt(1, OP_COMMA) Or IsOpAt(1, OP_RPAR)) Then
          Begin
            D := MkNode(NK_DECLX);
            D^.T := T;
            D^.N := Toks^[TP].V; Adv;
            A^.A := D;
          End
          Else TP := Save;
        End;
      End;
      If A^.A = Nil Then A^.A := ParseExpr;
      ListAdd(H, Tl, A);
      If IsOp(OP_COMMA) Then Begin Adv; Continue; End;
      Break;
    End;
  Expect(Close);
  ParseArgList := H;
End;

Function LambdaAhead : Boolean;
Var I, Depth : LongInt;
Begin
  LambdaAhead := False;
  If IsId And IsOpAt(1, OP_LAMBDA) Then Begin LambdaAhead := True; Exit; End;
  If Not IsOp(OP_LPAR) Then Exit;
  I := 1; Depth := 1;
  While (TKind(I) <> TK_EOF) And (Depth > 0) Do
  Begin
    If IsOpAt(I, OP_LPAR) Then Inc(Depth)
    Else If IsOpAt(I, OP_RPAR) Then Dec(Depth)
    Else If IsOpAt(I, OP_SEMI) Or IsOpAt(I, OP_LBRACE) Then Exit;
    Inc(I);
  End;
  LambdaAhead := IsOpAt(I, OP_LAMBDA);
End;

Function ParseLambdaBody(L : PNode) : PNode;
Begin
  Expect(OP_LAMBDA);
  If IsOp(OP_LBRACE) Then L^.B := ParseBlock
  Else L^.A := ParseExpr;
  ParseLambdaBody := L;
End;

Function ParseLambda : PNode;
Var L, P, H, Tl : PNode;
Begin
  L := MkNode(NK_LAMBDA);
  If IsKw(KW_STATIC) Then Begin L^.Op := 1; Adv; End;
  If IsIdN(N_ASYNC) And (IsIdAt(1) Or IsOpAt(1, OP_LPAR)) Then Adv;
  If IsId Then
  Begin
    P := MkNode(NK_PARAM);
    P^.N := Toks^[TP].V;
    Adv;
    L^.L := P;
  End
  Else
  Begin
    Expect(OP_LPAR);
    H := Nil; Tl := Nil;
    While Not IsOp(OP_RPAR) And (Toks^[TP].K <> TK_EOF) Do
    Begin
      P := MkNode(NK_PARAM);
      If IsKw(KW_REF) Then Begin P^.Op := PM_REF; Adv; End
      Else If IsKw(KW_OUT) Then Begin P^.Op := PM_OUT; Adv; End
      Else If IsKw(KW_IN) Then Begin P^.Op := PM_IN; Adv; End;
      If IsId And (IsOpAt(1, OP_COMMA) Or IsOpAt(1, OP_RPAR)) Then
      Begin
        P^.N := Toks^[TP].V; Adv;
      End
      Else
      Begin
        P^.T := ParseType;
        P^.N := ExpectId;
      End;
      ListAdd(H, Tl, P);
      If IsOp(OP_COMMA) Then Adv Else Break;
    End;
    Expect(OP_RPAR);
    L^.L := H;
  End;
  ParseLambda := ParseLambdaBody(L);
End;

{ initialiseur (: ... :) d objet ou de collection apres new T(...) }
Function ParseInitializer : PNode;
Var R, H, Tl, E, A : PNode; IsObj : Boolean;
Begin
  R := MkNode(NK_OBJINIT);
  Expect(OP_LBRACE);
  IsObj := (IsId And IsOpAt(1, OP_ASSIGN)) Or IsOp(OP_LBRACK) Or IsOp(OP_RBRACE);
  If Not IsObj Then R^.K := NK_COLINIT;
  H := Nil; Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    If IsObj Then
    Begin
      A := MkNode(NK_ASSIGN);
      A^.Op := OP_ASSIGN;
      If IsOp(OP_LBRACK) Then
      Begin
        Adv;
        E := MkNode(NK_INDEX);
        E^.L := ParseArgList(OP_RBRACK);
        A^.A := E;
      End
      Else
      Begin
        E := MkNode(NK_NAME);
        E^.N := ExpectId;
        A^.A := E;
      End;
      Expect(OP_ASSIGN);
      If IsOp(OP_LBRACE) Then A^.B := ParseInitializer
      Else A^.B := ParseExpr;
      ListAdd(H, Tl, A);
    End
    Else
    Begin
      If IsOp(OP_LBRACE) Then
      Begin
        { (: k, v :) : appel de Add a plusieurs arguments }
        E := MkNode(NK_ARRINIT);
        Adv;
        E^.L := Nil;
        A := Nil;
        While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
        Begin
          ListAdd(E^.L, A, ParseExpr);
          If IsOp(OP_COMMA) Then Adv Else Break;
        End;
        Expect(OP_RBRACE);
        ListAdd(H, Tl, E);
      End
      Else ListAdd(H, Tl, ParseExpr);
    End;
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(OP_RBRACE);
  R^.L := H;
  ParseInitializer := R;
End;

{ (: a, b, (: c :) :) : initialiseur de tableau }
Function ParseArrayInit : PNode;
Var R, H, Tl : PNode;
Begin
  R := MkNode(NK_ARRINIT);
  Expect(OP_LBRACE);
  H := Nil; Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    If IsOp(OP_LBRACE) Then ListAdd(H, Tl, ParseArrayInit)
    Else ListAdd(H, Tl, ParseExpr);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(OP_RBRACE);
  R^.L := H;
  ParseArrayInit := R;
End;

Function ParseNew : PNode;
Var R, T, H, Tl, E : PNode; Ln, Cl, Rank : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  Adv;   { new }
  { new[] (: ... :) }
  If IsOp(OP_LBRACK) Then
  Begin
    Adv;
    Rank := 1;
    While IsOp(OP_COMMA) Do Begin Inc(Rank); Adv; End;
    Expect(OP_RBRACK);
    R := NewNode(NK_NEWARR, Ln, Cl);
    R^.T := Nil; R^.Op := Rank;
    R^.B := ParseArrayInit;
    ParseNew := R;
    Exit;
  End;
  { new() cible typee, new (: ... :) type anonyme }
  If IsOp(OP_LPAR) Then
  Begin
    R := NewNode(NK_NEW, Ln, Cl);
    Adv;
    R^.L := ParseArgList(OP_RPAR);
    If IsOp(OP_LBRACE) Then R^.B := ParseInitializer;
    ParseNew := R;
    Exit;
  End;
  If IsOp(OP_LBRACE) Then
  Begin
    R := NewNode(NK_NEW, Ln, Cl);
    R^.Op := 1;  { type anonyme }
    R^.B := ParseInitializer;
    ParseNew := R;
    Exit;
  End;
  T := ParseTypeBase(False);
  If T = Nil Then Begin ParseNew := MkNode(NK_NULL); Exit; End;
  { T? suffixe nullable }
  While IsOp(OP_QUEST) Do
  Begin
    E := NewNode(NK_TYPE, T^.Ln, T^.Cl); E^.Op := TS_NULL; E^.A := T; T := E; Adv;
  End;
  If IsOp(OP_LBRACK) And Not (IsOpAt(1, OP_RBRACK) Or IsOpAt(1, OP_COMMA)) Then
  Begin
    { new T[n, m][] ... }
    Adv;
    R := NewNode(NK_NEWARR, Ln, Cl);
    H := Nil; Tl := Nil;
    ListAdd(H, Tl, ParseExpr);
    Rank := 1;
    While IsOp(OP_COMMA) Do Begin Adv; ListAdd(H, Tl, ParseExpr); Inc(Rank); End;
    Expect(OP_RBRACK);
    R^.L := H; R^.Op := Rank;
    { rangs supplementaires (tableaux en escalier) : font partie du type d'element }
    While IsOp(OP_LBRACK) Do
    Begin
      Adv;
      E := NewNode(NK_TYPE, T^.Ln, T^.Cl); E^.Op := TS_ARRAY; E^.A := T; E^.IV := 1;
      While IsOp(OP_COMMA) Do Begin Inc(E^.IV); Adv; End;
      Expect(OP_RBRACK);
      T := E;
    End;
    R^.T := T;
    If IsOp(OP_LBRACE) Then R^.B := ParseArrayInit;
    ParseNew := R;
    Exit;
  End;
  If IsOp(OP_LBRACK) Then
  Begin
    { new T[] (: ... :) ou new T[,] (: ... :) }
    Adv;
    Rank := 1;
    While IsOp(OP_COMMA) Do Begin Inc(Rank); Adv; End;
    Expect(OP_RBRACK);
    While IsOp(OP_LBRACK) Do
    Begin
      Adv;
      E := NewNode(NK_TYPE, T^.Ln, T^.Cl); E^.Op := TS_ARRAY; E^.A := T; E^.IV := 1;
      While IsOp(OP_COMMA) Do Begin Inc(E^.IV); Adv; End;
      Expect(OP_RBRACK);
      { new int[][] (: :) : le premier rang est celui du tableau, les autres dans l element }
      T := E;
    End;
    R := NewNode(NK_NEWARR, Ln, Cl);
    R^.T := T; R^.Op := Rank;
    R^.B := ParseArrayInit;
    ParseNew := R;
    Exit;
  End;
  R := NewNode(NK_NEW, Ln, Cl);
  R^.T := T;
  If IsOp(OP_LPAR) Then
  Begin
    Adv;
    R^.L := ParseArgList(OP_RPAR);
  End
  Else If Not IsOp(OP_LBRACE) Then PErr(1526, 'Une expression new exige (), [] ou {} apr' + #138 + 's le type');
  If IsOp(OP_LBRACE) Then R^.B := ParseInitializer;
  ParseNew := R;
End;

{ $"..." }
Function ParseInterp : PNode;
Var R, H, Tl, P : PNode;
Begin
  R := MkNode(NK_INTERP);
  Adv;
  H := Nil; Tl := Nil;
  While (Toks^[TP].K <> TK_IEND) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    If Toks^[TP].K = TK_ITEXT Then
    Begin
      P := MkNode(NK_STR);
      P^.N := Toks^[TP].V;
      Adv;
      ListAdd(H, Tl, P);
    End
    Else If Toks^[TP].K = TK_IHOLE Then
    Begin
      P := MkNode(NK_HOLE);
      Adv;
      P^.A := ParseExpr;
      If Toks^[TP].K = TK_IALIGN Then
      Begin
        Adv;
        P^.B := ParseExpr;
      End;
      If Toks^[TP].K = TK_IFMT Then
      Begin
        P^.N := Toks^[TP].V;
        Adv;
      End;
      If Toks^[TP].K = TK_IHEND Then Adv
      Else
      Begin
        PErr(1003, '} attendu dans la cha' + #140 + 'ne interpol' + #130 + 'e');
        While Not (Toks^[TP].K In [TK_IHEND, TK_IEND, TK_EOF]) Do Adv;
        If Toks^[TP].K = TK_IHEND Then Adv;
      End;
      ListAdd(H, Tl, P);
    End
    Else
    Begin
      PErr(1003, 'Erreur dans la cha' + #140 + 'ne interpol' + #130 + 'e');
      Adv;
    End;
  End;
  If Toks^[TP].K = TK_IEND Then Adv;
  R^.L := H;
  ParseInterp := R;
End;

{ ( ... ) : conversion, tuple ou parentheses }
Function CastAhead : Boolean;
Var Save, J : LongInt; T : PNode; K : LongInt;
Begin
  CastAhead := False;
  Save := TP;
  Adv;
  Inc(PQuiet);
  T := ParseTypeQ(True);
  Dec(PQuiet);
  If (T = Nil) Or Not IsOp(OP_RPAR) Then Begin TP := Save; Exit; End;
  J := TP + 1;
  K := Toks^[J].K;
  If (T^.Op = TS_PRED) Or ((T^.Op = TS_NULL) And (T^.A^.Op = TS_PRED)) Or
     ((T^.Op = TS_ARRAY)) Then
  Begin
    { type predefini : conversion sauf si suivi d'un operateur binaire }
    If (K = TK_OP) And (Toks^[J].V In [OP_RPAR, OP_SEMI, OP_COMMA, OP_DOT, OP_RBRACK,
       OP_RBRACE, OP_STAR, OP_SLASH, OP_PERCENT, OP_EQ, OP_NE, OP_QUEST, OP_COLON]) Then
      CastAhead := False
    Else CastAhead := True;
  End
  Else If (K = TK_ID) Or (K = TK_INT) Or (K = TK_REAL) Or (K = TK_STR) Or (K = TK_CHR) Or (K = TK_IBEG) Then
    CastAhead := Not (IsIdAt(1) And ((Toks^[J].V = N_AND) Or (Toks^[J].V = N_OR) Or (Toks^[J].V = N_WHEN)))
  Else If (K = TK_KW) And (Toks^[J].V In [KW_THIS, KW_BASE, KW_NEW, KW_TYPEOF, KW_DEFAULT,
     KW_SIZEOF, KW_NULL, KW_TRUE, KW_FALSE, KW_CHECKED, KW_UNCHECKED, KW_BOOL, KW_BYTE,
     KW_CHAR, KW_DOUBLE, KW_FLOAT, KW_INT, KW_LONG, KW_OBJECT, KW_SBYTE, KW_SHORT,
     KW_STRING, KW_UINT, KW_ULONG, KW_USHORT, KW_DECIMAL]) Then CastAhead := True
  Else If (K = TK_OP) And (Toks^[J].V In [OP_LPAR, OP_NOT, OP_TILDE]) Then CastAhead := True;
  TP := Save;
End;

{ arguments de type generiques dans une expression : seulement si suivis
  d'un jeton qui ne peut pas continuer une comparaison }
Function TryGenericArgs(Var L : PNode) : Boolean;
Var Save, K, V : LongInt; Ok : Boolean;
Begin
  TryGenericArgs := False;
  Save := TP;
  Inc(PQuiet);
  L := ParseTypeArgs(Ok);
  Dec(PQuiet);
  If Ok Then
  Begin
    K := Toks^[TP].K; V := Toks^[TP].V;
    If (K = TK_OP) And (V In [OP_LPAR, OP_RPAR, OP_RBRACK, OP_RBRACE, OP_COLON, OP_SEMI,
       OP_COMMA, OP_DOT, OP_QUEST, OP_EQ, OP_NE, OP_BAR, OP_CARET, OP_ANDAND, OP_OROR,
       OP_AMP, OP_LBRACK, OP_QDOT, OP_QQ, OP_GT]) Then Ok := True
    Else If K In [TK_EOF, TK_IHEND, TK_IALIGN, TK_IFMT] Then Ok := True
    Else If (K = TK_KW) And ((V = KW_IS) Or (V = KW_AS)) Then Ok := True
    Else Ok := False;
  End;
  If Ok Then TryGenericArgs := True Else TP := Save;
End;

Function ParsePrimary : PNode;
Var R, E, T, Args, Tn, Tl2 : PNode; K, V, Ln, Cl, Save, Nm : LongInt; Ok : Boolean;
Begin
  Ln := CurLn; Cl := CurCl;
  K := Toks^[TP].K; V := Toks^[TP].V;
  R := Nil;
  Case K Of
    TK_INT :
      Begin
        R := MkNode(NK_INT); R^.IV := Toks^[TP].IV; R^.Op := V; Adv;
      End;
    TK_REAL :
      Begin
        R := MkNode(NK_REAL); R^.FV := Toks^[TP].FV; R^.Op := V; Adv;
      End;
    TK_CHR :
      Begin
        R := MkNode(NK_CHR); R^.IV := Toks^[TP].IV; Adv;
      End;
    TK_STR :
      Begin
        R := MkNode(NK_STR); R^.N := V; Adv;
      End;
    TK_IBEG : R := ParseInterp;
    TK_ID :
      Begin
        If LambdaAhead Then Begin ParsePrimary := ParseLambda; Exit; End;
        If (V = N_ASYNC) And (IsIdAt(1) Or IsOpAt(1, OP_LPAR)) And LambdaAhead Then
        Begin
          ParsePrimary := ParseLambda; Exit;
        End;
        If (V = N_NAMEOF) And IsOpAt(1, OP_LPAR) Then
        Begin
          R := MkNode(NK_NAMEOF);
          Adv; Adv;
          R^.A := ParseExpr;
          Expect(OP_RPAR);
        End
        Else If (V = N_AWAIT) And (IsIdAt(1) Or IsKwAt(1, KW_THIS) Or IsOpAt(1, OP_LPAR)) Then
        Begin
          PErr(9003, 'await n''est pas pris en charge par Zero C#');
          Adv;
          R := ParseUnary;
        End
        Else If (V = N_GLOBAL) And IsOpAt(1, OP_DCOLON) Then
        Begin
          Adv; Adv;
          R := MkNode(NK_NAME); R^.N := ExpectId;
        End
        Else
        Begin
          R := MkNode(NK_NAME); R^.N := V; Adv;
          If IsOp(OP_LT) Then
            If TryGenericArgs(Args) Then R^.L := Args;
        End;
      End;
    TK_KW :
      Case V Of
        KW_TRUE, KW_FALSE :
          Begin
            R := MkNode(NK_BOOL); If V = KW_TRUE Then R^.IV := 1; Adv;
          End;
        KW_NULL : Begin R := MkNode(NK_NULL); Adv; End;
        KW_THIS : Begin R := MkNode(NK_THIS); Adv; End;
        KW_BASE : Begin R := MkNode(NK_BASE); Adv; End;
        KW_NEW : R := ParseNew;
        KW_TYPEOF :
          Begin
            R := MkNode(NK_TYPEOF); Adv; Expect(OP_LPAR);
            R^.T := ParseType; Expect(OP_RPAR);
          End;
        KW_SIZEOF :
          Begin
            R := MkNode(NK_SIZEOF); Adv; Expect(OP_LPAR);
            R^.T := ParseType; Expect(OP_RPAR);
          End;
        KW_DEFAULT :
          Begin
            Adv;
            If IsOp(OP_LPAR) Then
            Begin
              R := NewNode(NK_DEFAULT, Ln, Cl); Adv;
              R^.T := ParseType; Expect(OP_RPAR);
            End
            Else R := NewNode(NK_DEFLIT, Ln, Cl);
          End;
        KW_CHECKED, KW_UNCHECKED :
          Begin
            R := MkNode(NK_CHECKEDX);
            If V = KW_CHECKED Then R^.Op := 1;
            Adv; Expect(OP_LPAR);
            R^.A := ParseExpr; Expect(OP_RPAR);
          End;
        KW_DELEGATE :
          Begin
            { methode anonyme delegate (params) (: ... :) }
            R := MkNode(NK_LAMBDA);
            Adv;
            If IsOp(OP_LPAR) Then
            Begin
              Adv;
              T := Nil; E := Nil;
              While Not IsOp(OP_RPAR) And (Toks^[TP].K <> TK_EOF) Do
              Begin
                Args := MkNode(NK_PARAM);
                If IsKw(KW_REF) Then Begin Args^.Op := PM_REF; Adv; End
                Else If IsKw(KW_OUT) Then Begin Args^.Op := PM_OUT; Adv; End;
                Args^.T := ParseType;
                Args^.N := ExpectId;
                ListAdd(T, E, Args);
                If IsOp(OP_COMMA) Then Adv Else Break;
              End;
              Expect(OP_RPAR);
              R^.L := T;
            End
            Else R^.Y := 1;  { sans liste de parametres }
            R^.B := ParseBlock;
          End;
        KW_STATIC :
          If LambdaAhead Or (IsOpAt(1, OP_LPAR) Or IsIdAt(1)) Then
          Begin
            R := ParseLambda;
          End
          Else
          Begin
            PErr(1525, 'Terme d''expression ''static'' non valide'); Adv;
            R := MkNode(NK_NULL);
          End;
        KW_THROW :
          Begin
            R := MkNode(NK_THROWX); Adv;
            R^.A := ParseExpr;
          End;
        KW_REF :
          Begin
            R := MkNode(NK_REFX); Adv;
            R^.A := ParseUnary;
          End;
        KW_STACKALLOC :
          Begin
            PErr(9004, 'stackalloc n''est pas pris en charge par Zero C#');
            Adv;
            R := ParseUnary;
          End;
      Else
        If IsPredefKw(V) Then
        Begin
          { int.Parse, string.Join ... }
          R := MkNode(NK_TYPEREF);
          R^.T := ParseTypeBase(False);
        End
        Else
        Begin
          PErr(1525, 'Terme d''expression ''' + TokText(TP) + ''' non valide');
          Adv;
          R := NewNode(NK_NULL, Ln, Cl);
        End;
      End;
    TK_OP :
      Case V Of
        OP_LPAR :
          Begin
            If LambdaAhead Then Begin ParsePrimary := ParseLambda; Exit; End;
            Adv;
            Nm := 0;
            If IsId And IsOpAt(1, OP_COLON) Then Begin Nm := Toks^[TP].V; Adv; Adv; End;
            E := ParseExpr;
            If IsOp(OP_COMMA) Then
            Begin
              { tuple (noms d'elements facultatifs dans D) }
              R := NewNode(NK_TUPLE, Ln, Cl);
              T := E; R^.L := E;
              Tn := NewNode(NK_TYPE, Ln, Cl); Tn^.Y := Nm; R^.D := Tn; Tl2 := Tn;
              While IsOp(OP_COMMA) Do
              Begin
                Adv;
                Nm := 0;
                If IsId And IsOpAt(1, OP_COLON) Then Begin Nm := Toks^[TP].V; Adv; Adv; End;
                Tn := NewNode(NK_TYPE, Ln, Cl); Tn^.Y := Nm; Tl2^.Nx := Tn; Tl2 := Tn;
                ListAdd(R^.L, T, ParseExpr);
              End;
              Expect(OP_RPAR);
            End
            Else
            Begin
              Expect(OP_RPAR);
              R := E;
              { (a) : marque comme parenthese pour certains avertissements }
              If R <> Nil Then R^.Y := R^.Y Or $10000;
            End;
          End;
        OP_LBRACK :
          Begin
            { expression de collection [a, b] (C# 12) }
            R := MkNode(NK_ARRINIT); R^.Op := 1;
            Adv;
            T := Nil;
            While Not IsOp(OP_RBRACK) And (Toks^[TP].K <> TK_EOF) Do
            Begin
              ListAdd(R^.L, T, ParseExpr);
              If IsOp(OP_COMMA) Then Adv Else Break;
            End;
            Expect(OP_RBRACK);
          End;
      Else
        PErr(1525, 'Terme d''expression ''' + TokText(TP) + ''' non valide');
        Adv;
        R := NewNode(NK_NULL, Ln, Cl);
      End;
  Else
    PErr(1525, 'Terme d''expression ''' + TokText(TP) + ''' non valide');
    If Toks^[TP].K <> TK_EOF Then Adv;
    R := NewNode(NK_NULL, Ln, Cl);
  End;
  { suffixes : . () [] ++ -- ?. ?[ ! }
  While True Do
  Begin
    If IsOp(OP_DOT) Or IsOp(OP_QDOT) Then
    Begin
      E := MkNode(NK_MEMBER);
      If IsOp(OP_QDOT) Then E^.Op := 1;
      Adv;
      E^.A := R;
      E^.N := ExpectId;
      If IsOp(OP_LT) Then
        If TryGenericArgs(Args) Then E^.L := Args;
      R := E;
    End
    Else If IsOp(OP_LPAR) Then
    Begin
      E := MkNode(NK_CALL);
      Adv;
      E^.A := R;
      E^.L := ParseArgList(OP_RPAR);
      R := E;
    End
    Else If IsOp(OP_LBRACK) Or IsOp(OP_QBRACK) Then
    Begin
      E := MkNode(NK_INDEX);
      If IsOp(OP_QBRACK) Then E^.Op := 1;
      Adv;
      E^.A := R;
      E^.L := ParseArgList(OP_RBRACK);
      R := E;
    End
    Else If IsOp(OP_INC) Or IsOp(OP_DEC) Then
    Begin
      E := MkNode(NK_POSTINC);
      E^.Op := Toks^[TP].V;
      Adv;
      E^.A := R;
      R := E;
    End
    Else If IsOp(OP_NOT) And Not (IsOpAt(1, OP_ASSIGN)) And
            ((TKind(1) = TK_OP) And (TVal(1) In [OP_DOT, OP_SEMI, OP_RPAR, OP_COMMA, OP_LBRACK, OP_RBRACK, OP_QDOT])) Then
    Begin
      { x! : operateur de suppression de null, sans effet }
      Adv;
    End
    Else If IsOp(OP_ARROW) Then
    Begin
      PErr(9004, 'Les pointeurs ne sont pas pris en charge par Zero C#');
      Adv;
    End
    Else Break;
  End;
  ParsePrimary := R;
End;

Function ParseUnary : PNode;
Var R, T : PNode; Save : LongInt;
Begin
  If Toks^[TP].K = TK_OP Then
    Case Toks^[TP].V Of
      OP_PLUS, OP_MINUS, OP_NOT, OP_TILDE :
        Begin
          R := MkNode(NK_UNARY);
          R^.Op := Toks^[TP].V;
          Adv;
          R^.A := ParseUnary;
          { -2147483648 et -9223372036854775808 }
          ParseUnary := R;
          Exit;
        End;
      OP_CARET :
        Begin
          R := MkNode(NK_FROMEND);
          Adv;
          R^.A := ParseUnary;
          ParseUnary := R;
          Exit;
        End;
      OP_INC, OP_DEC :
        Begin
          R := MkNode(NK_PREINC);
          R^.Op := Toks^[TP].V;
          Adv;
          R^.A := ParseUnary;
          ParseUnary := R;
          Exit;
        End;
      OP_AMP, OP_STAR :
        Begin
          PErr(9004, 'Les pointeurs ne sont pas pris en charge par Zero C#');
          Adv;
          ParseUnary := ParseUnary;
          Exit;
        End;
      OP_LPAR :
        If Not LambdaAhead And CastAhead Then
        Begin
          R := MkNode(NK_CAST);
          Adv;
          R^.T := ParseType;
          Expect(OP_RPAR);
          R^.A := ParseUnary;
          ParseUnary := R;
          Exit;
        End;
    End;
  ParseUnary := ParsePrimary;
End;

{ expression switch : sujet switch (: motif [when c] => expr, ... :) }
Function ParseSwitchExpr(Subj : PNode) : PNode;
Var R, A, Tl : PNode;
Begin
  R := MkNode(NK_SWITCHX);
  Adv;   { switch }
  R^.A := Subj;
  Expect(OP_LBRACE);
  Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    A := MkNode(NK_ARM);
    A^.B := ParsePattern;
    If IsIdN(N_WHEN) Then Begin Adv; A^.C := ParseExpr; End;
    Expect(OP_LAMBDA);
    A^.A := ParseExpr;
    ListAdd(R^.L, Tl, A);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(OP_RBRACE);
  ParseSwitchExpr := R;
End;

Function ParseRangeLevel : PNode;
Var R, E : PNode;
Begin
  If IsOp(OP_DOTDOT) Then
  Begin
    R := MkNode(NK_RANGE);
    Adv;
    If Not (IsOp(OP_RBRACK) Or IsOp(OP_RPAR) Or IsOp(OP_COMMA)) Then R^.B := ParseUnary;
    ParseRangeLevel := R;
    Exit;
  End;
  R := ParseUnary;
  If IsOp(OP_DOTDOT) Then
  Begin
    E := MkNode(NK_RANGE);
    Adv;
    E^.A := R;
    If Not (IsOp(OP_RBRACK) Or IsOp(OP_RPAR) Or IsOp(OP_COMMA)) Then E^.B := ParseUnary;
    R := E;
  End;
  While IsKw(KW_SWITCH) Do R := ParseSwitchExpr(R);
  ParseRangeLevel := R;
End;

{ operateur binaire au jeton courant : rend la precedence (0 si aucun) et
  le nombre de jetons de l'operateur (>> est fait de deux '>') }
Function BinOpAt(Var Op, Len : LongInt) : LongInt;
Var V : LongInt;
Begin
  BinOpAt := 0; Len := 1; Op := 0;
  If Toks^[TP].K = TK_KW Then
  Begin
    If Toks^[TP].V = KW_IS Then Begin Op := -1; BinOpAt := 7; End
    Else If Toks^[TP].V = KW_AS Then Begin Op := -2; BinOpAt := 7; End;
    Exit;
  End;
  If Toks^[TP].K <> TK_OP Then Exit;
  V := Toks^[TP].V;
  Op := V;
  Case V Of
    OP_QQ : BinOpAt := 1;
    OP_OROR : BinOpAt := 2;
    OP_ANDAND : BinOpAt := 3;
    OP_BAR : BinOpAt := 4;
    OP_CARET : BinOpAt := 5;
    OP_AMP : BinOpAt := 6;
    OP_EQ, OP_NE : BinOpAt := 65;
    OP_LT, OP_LE, OP_GE : BinOpAt := 7;
    OP_GT :
      Begin
        { > > (sans blanc) : decalage }
        If IsOpAt(1, OP_GT) And (Toks^[TP + 1].F And 1 = 0) Then
        Begin
          If IsOpAt(2, OP_GT) And (Toks^[TP + 2].F And 1 = 0) Then
          Begin
            If IsOpAt(3, OP_ASSIGN) Or IsOpAt(3, OP_GE) Then Begin Op := 0; Exit; End;
            Op := OP_SHRU; Len := 3; BinOpAt := 8;
          End
          Else If IsOpAt(2, OP_GE) And (Toks^[TP + 2].F And 1 = 0) Then Begin Op := 0; Exit; End
          Else Begin Op := OP_SHR; Len := 2; BinOpAt := 8; End;
        End
        Else If IsOpAt(1, OP_GE) And (Toks^[TP + 1].F And 1 = 0) Then
        Begin
          Op := 0; Exit;   { >>= : affectation }
        End
        Else BinOpAt := 7;
      End;
    OP_SHL : BinOpAt := 8;
    OP_PLUS, OP_MINUS : BinOpAt := 9;
    OP_STAR, OP_SLASH, OP_PERCENT : BinOpAt := 10;
  End;
End;

Function ParseBinary(MinPrec : LongInt) : PNode;
Var L, R, E : PNode; Prec, Op, Len, P2, Ln, Cl : LongInt;
Begin
  L := ParseRangeLevel;
  While True Do
  Begin
    Prec := BinOpAt(Op, Len);
    If Prec = 65 Then Prec := 6;   { == != }
    { precedences : ?? 1, || 2, && 3, | 4, ^ 5, & 6, == 6.5, relationnels 7 }
    If Prec = 0 Then Break;
    If Op = OP_EQ Then Prec := 6
    Else If Op = OP_NE Then Prec := 6;
    { ordre reel : & (6) < == (65 -> 6.5) : traite par un niveau separe }
    If (Op = OP_EQ) Or (Op = OP_NE) Then P2 := 13 Else
    Case Prec Of
      1 : P2 := 1;
      2 : P2 := 2;
      3 : P2 := 3;
      4 : P2 := 4;
      5 : P2 := 5;
      6 : P2 := 6;
      7 : P2 := 14;
      8 : P2 := 15;
      9 : P2 := 16;
      10 : P2 := 17;
    Else P2 := 0;
    End;
    If P2 < MinPrec Then Break;
    Ln := CurLn; Cl := CurCl;
    TP := TP + Len;
    If Op = -1 Then
    Begin
      { is motif }
      E := NewNode(NK_IS, Ln, Cl);
      E^.A := L;
      E^.B := ParsePattern;
      L := E;
      Continue;
    End;
    If Op = -2 Then
    Begin
      E := NewNode(NK_AS, Ln, Cl);
      E^.A := L;
      E^.T := ParseTypeQ(False);
      L := E;
      Continue;
    End;
    If Op = OP_QQ Then
      R := ParseBinary(P2)       { associatif a droite }
    Else
      R := ParseBinary(P2 + 1);
    E := NewNode(NK_BIN, Ln, Cl);
    E^.Op := Op; E^.A := L; E^.B := R;
    L := E;
  End;
  ParseBinary := L;
End;

Function IsAssignOp(Var Op, Len : LongInt) : Boolean;
Begin
  IsAssignOp := False; Len := 1;
  If Toks^[TP].K <> TK_OP Then Exit;
  Op := Toks^[TP].V;
  Case Op Of
    OP_ASSIGN, OP_PLUSEQ, OP_MINUSEQ, OP_STAREQ, OP_SLASHEQ, OP_PERCENTEQ,
    OP_AMPEQ, OP_BAREQ, OP_CARETEQ, OP_SHLEQ, OP_QQEQ : IsAssignOp := True;
    OP_GT :
      If (IsOpAt(1, OP_GE)) And (Toks^[TP + 1].F And 1 = 0) Then
      Begin
        Op := OP_SHREQ; Len := 2; IsAssignOp := True;
      End
      Else If IsOpAt(1, OP_GT) And IsOpAt(2, OP_GE) And (Toks^[TP + 1].F And 1 = 0) Then
      Begin
        Op := OP_SHRUEQ; Len := 3; IsAssignOp := True;
      End;
  End;
End;

{ ---------------- expressions de requete (LINQ) ----------------
  from x in E ... select/group : traduites des l'analyse en appels de
  methodes (Where, Select, SelectMany, OrderBy, ThenBy, GroupBy, Join,
  GroupJoin, Cast). Plusieurs variables de portee (from, let, join) : etat
  porte par un ValueTuple plat (identificateurs transparents) ; dans les
  lambdas, la variable i devient __qN.Itemi. }

Type
  TQState = Record
    K : LongInt;                      { nombre de variables de portee }
    Names : Array[1..7] Of LongInt;
    Param : LongInt;                  { nom du parametre d'etat (K > 1) }
  End;

Var
  QG : TQState;                       { etat courant pour QClone }
  QSerial : LongInt;

Function QClone(P : PNode) : PNode; Forward;

Function QCloneChain(P : PNode) : PNode;
Var H, T, C : PNode;
Begin
  H := Nil; T := Nil;
  While P <> Nil Do
  Begin
    C := QClone(P);
    If H = Nil Then H := C Else T^.Nx := C;
    T := C;
    P := P^.Nx;
  End;
  QCloneChain := H;
End;

{ copie profonde ; les variables de portee deviennent __qN.Itemi }
Function QClone(P : PNode) : PNode;
Var Q : PNode; I : LongInt;
Begin
  QClone := Nil;
  If P = Nil Then Exit;
  If (P^.K = NK_NAME) And (P^.L = Nil) And (QG.K > 1) Then
    For I := 1 To QG.K Do
      If P^.N = QG.Names[I] Then
      Begin
        Q := NewNode(NK_MEMBER, P^.Ln, P^.Cl);
        Q^.A := NewNode(NK_NAME, P^.Ln, P^.Cl);
        Q^.A^.N := QG.Param;
        Q^.N := NameId('Item' + IStr(I));
        QClone := Q;
        Exit;
      End;
  Q := NewNode(P^.K, P^.Ln, P^.Cl);
  Q^ := P^;
  Q^.Nx := Nil;
  Q^.A := QCloneChain(P^.A);
  Q^.B := QCloneChain(P^.B);
  Q^.C := QCloneChain(P^.C);
  Q^.D := QCloneChain(P^.D);
  Q^.L := QCloneChain(P^.L);
  QClone := Q;
End;

Function QBody(Var St : TQState; E : PNode) : PNode;
Begin
  QG := St;
  QBody := QClone(E);
End;

Function QParamName(Var St : TQState) : LongInt;
Begin
  If St.K = 1 Then QParamName := St.Names[1] Else QParamName := St.Param;
End;

{ lambda a un parametre (l'etat) }
Function QLam(Var St : TQState; Body : PNode) : PNode;
Var L, P : PNode;
Begin
  L := NewNode(NK_LAMBDA, Body^.Ln, Body^.Cl);
  P := NewNode(NK_PARAM, Body^.Ln, Body^.Cl);
  P^.N := QParamName(St);
  L^.L := P;
  L^.A := Body;
  QLam := L;
End;

{ lambda (etat, y) => corps }
Function QLam2(Var St : TQState; Y : LongInt; Body : PNode) : PNode;
Var L, P : PNode;
Begin
  L := QLam(St, Body);
  P := NewNode(NK_PARAM, Body^.Ln, Body^.Cl);
  P^.N := Y;
  L^.L^.Nx := P;
  QLam2 := L;
End;

{ (elements de l'etat..., E) }
Function QTuple(Var St : TQState; E : PNode; Ln, Cl : LongInt) : PNode;
Var R, Tl, X : PNode; I : LongInt;
Begin
  R := NewNode(NK_TUPLE, Ln, Cl);
  Tl := Nil;
  For I := 1 To St.K Do
  Begin
    X := NewNode(NK_NAME, Ln, Cl);
    X^.N := St.Names[I];
    QG := St;
    ListAdd(R^.L, Tl, QClone(X));
  End;
  ListAdd(R^.L, Tl, E);
  QTuple := R;
End;

Procedure QAddVar(Var St : TQState; Y, Ln, Cl : LongInt);
Begin
  If St.K >= 7 Then
  Begin
    ErrorAt(Ln, Cl, 9005, 'Requ' + #136 + 'te : 7 variables de port' + #130 + 'e au plus');
    Exit;
  End;
  Inc(St.K);
  St.Names[St.K] := Y;
  If St.K = 2 Then
  Begin
    Inc(QSerial);
    St.Param := NameId('__q' + IStr(QSerial));
  End;
End;

Function QArg(X : PNode) : PNode;
Var G : PNode;
Begin
  QArg := Nil;
  If X = Nil Then Exit;
  G := NewNode(NK_ARG, X^.Ln, X^.Cl);
  G^.A := X;
  QArg := G;
End;

{ S.Nom<TA>(args) }
Function QCall(S : PNode; Nm : String; TA : PNode; A1, A2, A3, A4 : PNode) : PNode;
Var C, M, Tl : PNode;
Begin
  M := NewNode(NK_MEMBER, S^.Ln, S^.Cl);
  M^.A := S; M^.N := NameId(Nm); M^.L := TA;
  C := NewNode(NK_CALL, S^.Ln, S^.Cl);
  C^.A := M;
  Tl := Nil;
  ListAdd(C^.L, Tl, QArg(A1));
  ListAdd(C^.L, Tl, QArg(A2));
  ListAdd(C^.L, Tl, QArg(A3));
  ListAdd(C^.L, Tl, QArg(A4));
  QCall := C;
End;

Function QIsKw(Const W : String) : Boolean;
Begin
  QIsKw := IsId And (NameOf(Toks^[TP].V) = W);
End;

{ from [T] x in ... : une requete commence-t-elle ici ? }
Function QueryAhead : Boolean;
Begin
  QueryAhead := False;
  If Not QIsKw('from') Then Exit;
  If IsIdAt(1) And IsKwAt(2, KW_IN) Then QueryAhead := True
  Else If ((Toks^[TP + 1].K = TK_KW) And IsPredefKw(Toks^[TP + 1].V) Or IsIdAt(1)) And IsIdAt(2) And IsKwAt(3, KW_IN) Then QueryAhead := True;
End;

Function ParseQuery : PNode;
Var St, St1 : TQState; S, E, E2, K1, K2, Ty, Lam : PNode; Y, G, Ln, Cl : LongInt; First, Desc, Done : Boolean;
Begin
  Ln := CurLn; Cl := CurCl;
  Adv;  { from }
  Ty := Nil;
  If Not (IsId And IsKwAt(1, KW_IN)) Then Ty := ParseType;
  St.K := 0; St.Param := 0;
  QAddVar(St, ExpectId, Ln, Cl);
  If IsKw(KW_IN) Then Adv Else PErr(1003, '''in'' attendu');
  S := ParseExpr;
  If Ty <> Nil Then S := QCall(S, 'Cast', Ty, Nil, Nil, Nil, Nil);
  Done := False;
  While Not Done And (Toks^[TP].K <> TK_EOF) Do
  Begin
    Ln := CurLn; Cl := CurCl;
    If QIsKw('from') Then
    Begin
      Adv;
      Ty := Nil;
      If Not (IsId And IsKwAt(1, KW_IN)) Then Ty := ParseType;
      Y := ExpectId;
      If IsKw(KW_IN) Then Adv Else PErr(1003, '''in'' attendu');
      E := ParseExpr;
      E2 := QBody(St, E);
      If Ty <> Nil Then E2 := QCall(E2, 'Cast', Ty, Nil, Nil, Nil, Nil);
      St1 := St;
      Lam := QLam(St, E2);
      E := NewNode(NK_NAME, Ln, Cl); E^.N := Y;
      S := QCall(S, 'SelectMany', Nil, Lam, QLam2(St1, Y, QTuple(St1, E, Ln, Cl)), Nil, Nil);
      QAddVar(St, Y, Ln, Cl);
    End
    Else If QIsKw('let') Then
    Begin
      Adv;
      Y := ExpectId;
      Expect(OP_ASSIGN);
      E := ParseExpr;
      S := QCall(S, 'Select', Nil, QLam(St, QTuple(St, QBody(St, E), Ln, Cl)), Nil, Nil, Nil);
      QAddVar(St, Y, Ln, Cl);
    End
    Else If QIsKw('where') Then
    Begin
      Adv;
      E := ParseExpr;
      S := QCall(S, 'Where', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil);
    End
    Else If QIsKw('join') Then
    Begin
      Adv;
      Ty := Nil;
      If Not (IsId And IsKwAt(1, KW_IN)) Then Ty := ParseType;
      Y := ExpectId;
      If IsKw(KW_IN) Then Adv Else PErr(1003, '''in'' attendu');
      E := ParseExpr;
      If Ty <> Nil Then E := QCall(E, 'Cast', Ty, Nil, Nil, Nil, Nil);
      If QIsKw('on') Then Adv Else PErr(1003, '''on'' attendu');
      K1 := ParseExpr;
      If QIsKw('equals') Then Adv Else PErr(1003, '''equals'' attendu');
      K2 := ParseExpr;
      St1.K := 1; St1.Names[1] := Y; St1.Param := 0;
      K2 := QLam(St1, QBody(St1, K2));
      K1 := QLam(St, QBody(St, K1));
      If QIsKw('into') Then
      Begin
        Adv;
        G := ExpectId;
        E2 := NewNode(NK_NAME, Ln, Cl); E2^.N := G;
        S := QCall(S, 'GroupJoin', Nil, E, K1, K2, QLam2(St, G, QTuple(St, E2, Ln, Cl)));
        QAddVar(St, G, Ln, Cl);
      End
      Else
      Begin
        E2 := NewNode(NK_NAME, Ln, Cl); E2^.N := Y;
        S := QCall(S, 'Join', Nil, E, K1, K2, QLam2(St, Y, QTuple(St, E2, Ln, Cl)));
        QAddVar(St, Y, Ln, Cl);
      End;
    End
    Else If QIsKw('orderby') Then
    Begin
      Adv;
      First := True;
      While True Do
      Begin
        E := ParseExpr;
        Desc := False;
        If QIsKw('descending') Then Begin Desc := True; Adv; End
        Else If QIsKw('ascending') Then Adv;
        If First Then
        Begin
          If Desc Then S := QCall(S, 'OrderByDescending', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil)
          Else S := QCall(S, 'OrderBy', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil);
        End
        Else
        Begin
          If Desc Then S := QCall(S, 'ThenByDescending', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil)
          Else S := QCall(S, 'ThenBy', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil);
        End;
        First := False;
        If IsOp(OP_COMMA) Then Adv Else Break;
      End;
    End
    Else If QIsKw('select') Then
    Begin
      Adv;
      E := ParseExpr;
      S := QCall(S, 'Select', Nil, QLam(St, QBody(St, E)), Nil, Nil, Nil);
      Done := True;
    End
    Else If QIsKw('group') Then
    Begin
      Adv;
      E := ParseExpr;
      If QIsKw('by') Then Adv Else PErr(1003, '''by'' attendu');
      K1 := ParseExpr;
      S := QCall(S, 'GroupBy', Nil, QLam(St, QBody(St, K1)), QLam(St, QBody(St, E)), Nil, Nil);
      Done := True;
    End
    Else
    Begin
      PErr(742, 'Clause de requ' + #136 + 'te attendue (select ou group)');
      Break;
    End;
    { continuation : ... into y }
    If Done And QIsKw('into') Then
    Begin
      Adv;
      St.K := 0; St.Param := 0;
      QAddVar(St, ExpectId, Ln, Cl);
      Done := False;
    End;
  End;
  ParseQuery := S;
End;

Function ParseExpr : PNode;
Var L, E : PNode; Op, Len, Ln, Cl : LongInt;
Begin
  If QueryAhead Then Begin ParseExpr := ParseQuery; Exit; End;
  L := ParseBinary(1);
  If IsOp(OP_QUEST) Then
  Begin
    E := MkNode(NK_COND);
    Adv;
    E^.A := L;
    E^.B := ParseExpr;
    Expect(OP_COLON);
    E^.C := ParseExpr;
    ParseExpr := E;
    Exit;
  End;
  If IsAssignOp(Op, Len) Then
  Begin
    Ln := CurLn; Cl := CurCl;
    TP := TP + Len;
    E := NewNode(NK_ASSIGN, Ln, Cl);
    E^.Op := Op;
    E^.A := L;
    If (Op = OP_ASSIGN) And IsOp(OP_LBRACE) Then E^.B := ParseArrayInit
    Else E^.B := ParseExpr;
    ParseExpr := E;
    Exit;
  End;
  If IsKw(KW_SWITCH) Then L := ParseSwitchExpr(L);
  If IsIdN(N_WITH) And IsOpAt(1, OP_LBRACE) Then
  Begin
    E := MkNode(NK_WITHX);
    Adv;
    E^.A := L;
    E^.B := ParseInitializer;
    L := E;
  End;
  ParseExpr := L;
End;

{ ---------------------------------------------------------------- }
{ Motifs                                                           }
{ ---------------------------------------------------------------- }

Function ParsePatternOr : PNode; Forward;

Function ParsePropPattern : PNode;
Var R, S, Tl : PNode;
Begin
  R := MkNode(NK_PPROP);
  Expect(OP_LBRACE);
  Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    S := MkNode(NK_PSUB);
    S^.N := ExpectId;
    While IsOp(OP_DOT) Do
    Begin
      { (: A.B: p :) : sous-motif imbrique }
      Adv;
      S^.A := MkNode(NK_NAME);
      S^.A^.N := ExpectId;
    End;
    Expect(OP_COLON);
    S^.B := ParsePatternOr;
    ListAdd(R^.L, Tl, S);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(OP_RBRACE);
  If IsId And Not IsIdN(N_AND) And Not IsIdN(N_OR) And Not IsIdN(N_WHEN) Then
  Begin
    R^.N := Toks^[TP].V; Adv;
  End;
  ParsePropPattern := R;
End;

Function ParsePatternPrim : PNode;
Var R, T, P : PNode; Save : LongInt;
Begin
  If IsOp(OP_LPAR) Then
  Begin
    Save := TP;
    Adv;
    R := ParsePatternOr;
    If IsOp(OP_RPAR) Then
    Begin
      Adv;
      ParsePatternPrim := R;
      Exit;
    End;
    TP := Save;
  End;
  If IsOp(OP_LT) Or IsOp(OP_LE) Or IsOp(OP_GT) Or IsOp(OP_GE) Or IsOp(OP_EQ) Or IsOp(OP_NE) Then
  Begin
    R := MkNode(NK_PREL);
    R^.Op := Toks^[TP].V;
    Adv;
    R^.A := ParseBinary(15);
    ParsePatternPrim := R;
    Exit;
  End;
  If IsOp(OP_LBRACE) Then Begin ParsePatternPrim := ParsePropPattern; Exit; End;
  If IsIdN(N_VAR) And IsIdAt(1) Then
  Begin
    R := MkNode(NK_PTYPE); R^.Op := 1;
    Adv;
    R^.N := Toks^[TP].V; Adv;
    ParsePatternPrim := R;
    Exit;
  End;
  If IsId And (Toks^[TP].V = NameId('_')) And Not IsOpAt(1, OP_DOT) Then
  Begin
    R := MkNode(NK_PDISCARD);
    Adv;
    ParsePatternPrim := R;
    Exit;
  End;
  { Type designation, ou Type (: ... :) }
  Save := TP;
  Inc(PQuiet);
  T := ParseTypeQ(True);
  Dec(PQuiet);
  If T <> Nil Then
  Begin
    If IsId And Not IsIdN(N_AND) And Not IsIdN(N_OR) And Not IsIdN(N_WHEN) Then
    Begin
      R := MkNode(NK_PTYPE);
      R^.T := T;
      R^.N := Toks^[TP].V; Adv;
      ParsePatternPrim := R;
      Exit;
    End;
    If IsOp(OP_LBRACE) Then
    Begin
      P := ParsePropPattern;
      P^.T := T;
      ParsePatternPrim := P;
      Exit;
    End;
    { type seul (predefini ou tableau) : motif de type }
    If (T^.Op <> TS_NAME) Then
    Begin
      R := MkNode(NK_PTYPE);
      R^.T := T;
      ParsePatternPrim := R;
      Exit;
    End;
  End;
  TP := Save;
  R := MkNode(NK_PCONST);
  R^.A := ParseBinary(15);
  ParsePatternPrim := R;
End;

Function ParsePatternNot : PNode;
Var R : PNode;
Begin
  If IsIdN(N_NOT) Then
  Begin
    R := MkNode(NK_PNOT);
    Adv;
    R^.A := ParsePatternNot;
    ParsePatternNot := R;
    Exit;
  End;
  ParsePatternNot := ParsePatternPrim;
End;

Function ParsePatternAnd : PNode;
Var L, R : PNode;
Begin
  L := ParsePatternNot;
  While IsIdN(N_AND) Do
  Begin
    R := MkNode(NK_PAND);
    Adv;
    R^.A := L;
    R^.B := ParsePatternNot;
    L := R;
  End;
  ParsePatternAnd := L;
End;

Function ParsePatternOr : PNode;
Var L, R : PNode;
Begin
  L := ParsePatternAnd;
  While IsIdN(N_OR) Do
  Begin
    R := MkNode(NK_POR);
    Adv;
    R^.A := L;
    R^.B := ParsePatternAnd;
    L := R;
  End;
  ParsePatternOr := L;
End;

Function ParsePattern : PNode;
Begin
  ParsePattern := ParsePatternOr;
End;

{ ---------------------------------------------------------------- }
{ Instructions                                                     }
{ ---------------------------------------------------------------- }

Function ParseBlock : PNode;
Var R, Tl, S : PNode;
Begin
  R := MkNode(NK_BLOCK);
  Expect(OP_LBRACE);
  Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    S := ParseStatement;
    ListAdd(R^.L, Tl, S);
  End;
  Expect(OP_RBRACE);
  ParseBlock := R;
End;

{ declaration de variables apres le type : a = 1, b }
Function ParseDeclarators(Ty : PNode; Flags : LongInt) : PNode;
Var R, V, Tl : PNode;
Begin
  R := NewNode(NK_LOCALS, Ty^.Ln, Ty^.Cl);
  R^.T := Ty; R^.Op := Flags;
  Tl := Nil;
  While True Do
  Begin
    V := MkNode(NK_VDECL);
    V^.N := ExpectId;
    If IsOp(OP_LBRACK) Then
    Begin
      PErr(270, 'La taille d''un tableau ne peut pas figurer dans une d' + #130 + 'claration de variable');
      While Not IsOp(OP_RBRACK) And (Toks^[TP].K <> TK_EOF) Do Adv;
      Adv;
    End;
    If IsOp(OP_ASSIGN) Then
    Begin
      Adv;
      If IsKw(KW_REF) Then Adv;
      If IsOp(OP_LBRACE) Then V^.A := ParseArrayInit Else V^.A := ParseExpr;
    End;
    ListAdd(R^.L, Tl, V);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  ParseDeclarators := R;
End;

{ debut d'une declaration locale ? (rend le type et avance, sinon Nil) }
Function TryLocalDeclType : PNode;
Var Save : LongInt; T : PNode;
Begin
  TryLocalDeclType := Nil;
  If Not (IsId Or ((Toks^[TP].K = TK_KW) And IsPredefKw(Toks^[TP].V)) Or IsOp(OP_LPAR)) Then Exit;
  Save := TP;
  Inc(PQuiet);
  T := ParseTypeQ(True);
  Dec(PQuiet);
  If (T <> Nil) And IsId And (IsOpAt(1, OP_ASSIGN) Or IsOpAt(1, OP_SEMI) Or IsOpAt(1, OP_COMMA) Or
     IsOpAt(1, OP_LPAR) Or IsOpAt(1, OP_LT) Or IsOpAt(1, OP_LBRACK) Or IsKwAt(1, KW_IN) Or IsOpAt(1, OP_RPAR)) Then
  Begin
    TryLocalDeclType := T;
    Exit;
  End;
  TP := Save;
End;

Function ParseMethodRest(Ret : PNode; Name : LongInt; Mods : LongInt; Ln, Cl : LongInt) : PNode; Forward;

Function ParseEmbedded : PNode;
Begin
  ParseEmbedded := ParseStatement;
End;

Function ParseSwitchStmt : PNode;
Var R, Sec, Lb, St, TlS, TlL, TlSt : PNode;
Begin
  R := MkNode(NK_SWITCH);
  Adv;
  Expect(OP_LPAR);
  R^.A := ParseExpr;
  Expect(OP_RPAR);
  Expect(OP_LBRACE);
  TlS := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    Sec := MkNode(NK_SECTION);
    TlL := Nil; TlSt := Nil;
    While IsKw(KW_CASE) Or (IsKw(KW_DEFAULT) And IsOpAt(1, OP_COLON)) Do
    Begin
      If IsKw(KW_DEFAULT) Then
      Begin
        Lb := MkNode(NK_DEFCASE);
        Adv; Adv;
      End
      Else
      Begin
        Lb := MkNode(NK_CASE);
        Adv;
        Lb^.A := ParsePattern;
        If IsIdN(N_WHEN) Then Begin Adv; Lb^.C := ParseExpr; End;
        Expect(OP_COLON);
      End;
      ListAdd(Sec^.L, TlL, Lb);
    End;
    If Sec^.L = Nil Then
    Begin
      PErr(1513, '} attendu');
      Adv;
      Continue;
    End;
    While Not IsKw(KW_CASE) And Not (IsKw(KW_DEFAULT) And IsOpAt(1, OP_COLON)) And
          Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
    Begin
      St := ParseStatement;
      ListAdd(Sec^.D, TlSt, St);
    End;
    ListAdd(R^.L, TlS, Sec);
  End;
  Expect(OP_RBRACE);
  ParseSwitchStmt := R;
End;

Function ParseStatement : PNode;
Var R, T, E, Tl, C : PNode; Ln, Cl, V, Save : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  If Toks^[TP].K = TK_EOF Then
  Begin
    PErr(1513, '} attendu');
    ParseStatement := MkNode(NK_EMPTY);
    Exit;
  End;
  If (PrgMem <> Nil) And (Ln Mod 50 = 0) Then PrgLine(Ln);
  If IsOp(OP_LBRACE) Then Begin ParseStatement := ParseBlock; Exit; End;
  If IsOp(OP_SEMI) Then Begin Adv; ParseStatement := MkNode(NK_EMPTY); Exit; End;
  { etiquette }
  If IsId And IsOpAt(1, OP_COLON) And Not IsOpAt(1, OP_DCOLON) Then
  Begin
    R := MkNode(NK_LABELED);
    R^.N := Toks^[TP].V;
    Adv; Adv;
    R^.A := ParseStatement;
    ParseStatement := R;
    Exit;
  End;
  If Toks^[TP].K = TK_KW Then
  Begin
    V := Toks^[TP].V;
    Case V Of
      KW_IF :
        Begin
          R := MkNode(NK_IF); Adv;
          Expect(OP_LPAR); R^.A := ParseExpr; Expect(OP_RPAR);
          R^.B := ParseEmbedded;
          If IsKw(KW_ELSE) Then Begin Adv; R^.C := ParseEmbedded; End;
          ParseStatement := R; Exit;
        End;
      KW_WHILE :
        Begin
          R := MkNode(NK_WHILE); Adv;
          Expect(OP_LPAR); R^.A := ParseExpr; Expect(OP_RPAR);
          R^.B := ParseEmbedded;
          ParseStatement := R; Exit;
        End;
      KW_DO :
        Begin
          R := MkNode(NK_DO); Adv;
          R^.B := ParseEmbedded;
          If IsKw(KW_WHILE) Then Adv Else PErr(1003, 'while attendu');
          Expect(OP_LPAR); R^.A := ParseExpr; Expect(OP_RPAR);
          Expect(OP_SEMI);
          ParseStatement := R; Exit;
        End;
      KW_FOR :
        Begin
          R := MkNode(NK_FOR); Adv;
          Expect(OP_LPAR);
          If Not IsOp(OP_SEMI) Then
          Begin
            T := TryLocalDeclType;
            If T <> Nil Then R^.L := ParseDeclarators(T, 0)
            Else
            Begin
              Tl := Nil;
              While True Do
              Begin
                E := MkNode(NK_EXPRST);
                E^.A := ParseExpr;
                ListAdd(R^.L, Tl, E);
                If IsOp(OP_COMMA) Then Adv Else Break;
              End;
            End;
          End;
          Expect(OP_SEMI);
          If Not IsOp(OP_SEMI) Then R^.A := ParseExpr;
          Expect(OP_SEMI);
          Tl := Nil;
          While Not IsOp(OP_RPAR) And (Toks^[TP].K <> TK_EOF) Do
          Begin
            E := MkNode(NK_EXPRST);
            E^.A := ParseExpr;
            ListAdd(R^.C, Tl, E);
            If IsOp(OP_COMMA) Then Adv Else Break;
          End;
          Expect(OP_RPAR);
          R^.B := ParseEmbedded;
          ParseStatement := R; Exit;
        End;
      KW_FOREACH :
        Begin
          R := MkNode(NK_FOREACH); Adv;
          Expect(OP_LPAR);
          If IsIdN(N_VAR) And IsOpAt(1, OP_LPAR) Then
          Begin
            { foreach (var (a, b) in ...) }
            Adv; Adv;
            R^.D := MkNode(NK_TUPLE); Tl := Nil;
            While Not IsOp(OP_RPAR) And (Toks^[TP].K <> TK_EOF) Do
            Begin
              E := MkNode(NK_DECLX); E^.N := ExpectId;
              ListAdd(R^.D^.L, Tl, E);
              If IsOp(OP_COMMA) Then Adv Else Break;
            End;
            Expect(OP_RPAR);
            R^.T := Nil;
          End
          Else If IsOp(OP_LPAR) Then
          Begin
            { foreach ((int a, string b) in ...) }
            Adv;
            R^.D := MkNode(NK_TUPLE); Tl := Nil;
            While Not IsOp(OP_RPAR) And (Toks^[TP].K <> TK_EOF) Do
            Begin
              E := MkNode(NK_DECLX); E^.T := ParseType; E^.N := ExpectId;
              ListAdd(R^.D^.L, Tl, E);
              If IsOp(OP_COMMA) Then Adv Else Break;
            End;
            Expect(OP_RPAR);
          End
          Else
          Begin
            If IsKw(KW_REF) Then Adv;
            R^.T := ParseType;
            R^.N := ExpectId;
          End;
          If IsKw(KW_IN) Then Adv Else PErr(1515, '''in'' attendu');
          R^.A := ParseExpr;
          Expect(OP_RPAR);
          R^.B := ParseEmbedded;
          ParseStatement := R; Exit;
        End;
      KW_SWITCH : Begin ParseStatement := ParseSwitchStmt; Exit; End;
      KW_BREAK : Begin R := MkNode(NK_BREAK); Adv; Expect(OP_SEMI); ParseStatement := R; Exit; End;
      KW_CONTINUE : Begin R := MkNode(NK_CONTINUE); Adv; Expect(OP_SEMI); ParseStatement := R; Exit; End;
      KW_RETURN :
        Begin
          R := MkNode(NK_RETURN); Adv;
          If IsKw(KW_REF) Then Adv;
          If Not IsOp(OP_SEMI) Then R^.A := ParseExpr;
          Expect(OP_SEMI);
          ParseStatement := R; Exit;
        End;
      KW_GOTO :
        Begin
          R := MkNode(NK_GOTO); Adv;
          If IsKw(KW_CASE) Then
          Begin
            Adv; R^.Op := 1; R^.A := ParseExpr;
          End
          Else If IsKw(KW_DEFAULT) Then Begin Adv; R^.Op := 2; End
          Else R^.N := ExpectId;
          Expect(OP_SEMI);
          ParseStatement := R; Exit;
        End;
      KW_THROW :
        Begin
          R := MkNode(NK_THROW); Adv;
          If Not IsOp(OP_SEMI) Then R^.A := ParseExpr;
          Expect(OP_SEMI);
          ParseStatement := R; Exit;
        End;
      KW_TRY :
        Begin
          R := MkNode(NK_TRY); Adv;
          R^.A := ParseBlock;
          Tl := Nil;
          While IsKw(KW_CATCH) Do
          Begin
            C := MkNode(NK_CATCH); Adv;
            If IsOp(OP_LPAR) Then
            Begin
              Adv;
              C^.T := ParseType;
              If IsId Then Begin C^.N := Toks^[TP].V; Adv; End;
              Expect(OP_RPAR);
            End;
            If IsIdN(N_WHEN) Then
            Begin
              Adv; Expect(OP_LPAR); C^.C := ParseExpr; Expect(OP_RPAR);
            End;
            C^.A := ParseBlock;
            ListAdd(R^.L, Tl, C);
          End;
          If IsKw(KW_FINALLY) Then Begin Adv; R^.B := ParseBlock; End;
          If (R^.L = Nil) And (R^.B = Nil) Then PErr(1524, 'catch ou finally attendu');
          ParseStatement := R; Exit;
        End;
      KW_CHECKED, KW_UNCHECKED :
        If IsOpAt(1, OP_LBRACE) Then
        Begin
          R := MkNode(NK_CHECKEDST);
          If V = KW_CHECKED Then R^.Op := 1;
          Adv;
          R^.A := ParseBlock;
          ParseStatement := R; Exit;
        End;
      KW_UNSAFE :
        If IsOpAt(1, OP_LBRACE) Then
        Begin
          If Not Opt.Unsafe Then PErr(227, 'Le code unsafe exige l''option /unsafe');
          R := MkNode(NK_UNSAFEST); Adv;
          R^.A := ParseBlock;
          ParseStatement := R; Exit;
        End;
      KW_LOCK :
        Begin
          R := MkNode(NK_LOCK); Adv;
          Expect(OP_LPAR); R^.A := ParseExpr; Expect(OP_RPAR);
          R^.B := ParseEmbedded;
          ParseStatement := R; Exit;
        End;
      KW_USING :
        Begin
          R := MkNode(NK_USINGST); Adv;
          If IsOp(OP_LPAR) Then
          Begin
            Adv;
            T := TryLocalDeclType;
            If T <> Nil Then R^.A := ParseDeclarators(T, 0)
            Else
            Begin
              E := MkNode(NK_EXPRST); E^.A := ParseExpr; R^.A := E;
            End;
            Expect(OP_RPAR);
            R^.B := ParseEmbedded;
          End
          Else
          Begin
            { using var x = ... ; (declaration, jusqu'a la fin du bloc) }
            T := TryLocalDeclType;
            If T = Nil Then T := ParseType;
            R^.A := ParseDeclarators(T, 4);
            R^.Op := 1;
            Expect(OP_SEMI);
          End;
          ParseStatement := R; Exit;
        End;
      KW_CONST :
        Begin
          Adv;
          T := ParseType;
          R := ParseDeclarators(T, 1);
          Expect(OP_SEMI);
          ParseStatement := R; Exit;
        End;
      KW_STATIC, KW_EXTERN :
        Begin
          { fonction locale static }
          Save := TP;
          While IsKw(KW_STATIC) Or IsKw(KW_EXTERN) Or IsKw(KW_UNSAFE) Or IsIdN(N_ASYNC) Do Adv;
          T := TryLocalDeclType;
          If (T <> Nil) And IsOpAt(1, OP_LPAR) Or ((T <> Nil) And IsOpAt(1, OP_LT)) Then
          Begin
            V := ExpectId;
            R := MkNode(NK_LOCALFUNC);
            R^.A := ParseMethodRest(T, V, MF_STATIC, Ln, Cl);
            ParseStatement := R; Exit;
          End;
          TP := Save;
        End;
    End;
  End;
  If IsId And (Toks^[TP].V = N_YIELD) And (IsKwAt(1, KW_RETURN) Or IsKwAt(1, KW_BREAK)) Then
  Begin
    Adv;
    If IsKw(KW_RETURN) Then
    Begin
      R := MkNode(NK_YIELDRET); Adv;
      R^.A := ParseExpr;
    End
    Else Begin R := MkNode(NK_YIELDBRK); Adv; End;
    Expect(OP_SEMI);
    ParseStatement := R; Exit;
  End;
  { async T f() / ref locaux }
  If IsIdN(N_ASYNC) And (IsIdAt(1) Or (TKind(1) = TK_KW)) Then Adv;
  If IsKw(KW_REF) And Not IsOpAt(1, OP_LPAR) Then Adv;
  { declaration locale, fonction locale ou deconstruction var (a, b) = ... }
  If IsIdN(N_VAR) And IsOpAt(1, OP_LPAR) Then
  Begin
    Save := TP;
    Adv; Adv;
    E := MkNode(NK_TUPLE); Tl := Nil;
    While IsId Do
    Begin
      C := MkNode(NK_DECLX); C^.N := Toks^[TP].V; Adv;
      ListAdd(E^.L, Tl, C);
      If IsOp(OP_COMMA) Then Adv Else Break;
    End;
    If IsOp(OP_RPAR) And IsOpAt(1, OP_ASSIGN) Then
    Begin
      Adv;
      R := MkNode(NK_ASSIGN); R^.Op := OP_ASSIGN;
      Adv;
      R^.A := E;
      R^.B := ParseExpr;
      Expect(OP_SEMI);
      C := NewNode(NK_EXPRST, Ln, Cl); C^.A := R;
      ParseStatement := C; Exit;
    End;
    TP := Save;
  End;
  T := TryLocalDeclType;
  If T <> Nil Then
  Begin
    If IsOpAt(1, OP_LPAR) Or IsOpAt(1, OP_LT) Then
    Begin
      V := ExpectId;
      R := MkNode(NK_LOCALFUNC);
      R^.A := ParseMethodRest(T, V, 0, Ln, Cl);
      ParseStatement := R; Exit;
    End;
    R := ParseDeclarators(T, 0);
    Expect(OP_SEMI);
    ParseStatement := R; Exit;
  End;
  R := MkNode(NK_EXPRST);
  R^.A := ParseExpr;
  If Not IsOp(OP_SEMI) Then
  Begin
    PErr(1002, '; attendu');
    { resynchronisation }
    While Not IsOp(OP_SEMI) And Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) And
          (Toks^[TP].Ln = Ln) Do Adv;
    If IsOp(OP_SEMI) Then Adv;
  End
  Else Adv;
  ParseStatement := R;
End;

{ ---------------------------------------------------------------- }
{ Declarations                                                     }
{ ---------------------------------------------------------------- }

Function ParseAttributes : PNode;
Var H, Tl, A : PNode;
Begin
  H := Nil; Tl := Nil;
  While IsOp(OP_LBRACK) Do
  Begin
    Adv;
    { cible : [assembly: ...], [return: ...] }
    If (IsId Or (Toks^[TP].K = TK_KW)) And IsOpAt(1, OP_COLON) Then Begin Adv; Adv; End;
    While True Do
    Begin
      A := MkNode(NK_ATTR);
      A^.T := ParseTypeBase(False);
      If A^.T <> Nil Then A^.N := A^.T^.N;
      If IsOp(OP_LPAR) Then
      Begin
        Adv;
        A^.L := ParseArgList(OP_RPAR);
      End;
      ListAdd(H, Tl, A);
      If IsOp(OP_COMMA) Then Adv Else Break;
    End;
    Expect(OP_RBRACK);
  End;
  ParseAttributes := H;
End;

Function ParseModifiers : LongInt;
Var M : LongInt; Done : Boolean;
Begin
  M := 0;
  Done := False;
  While Not Done Do
  Begin
    If Toks^[TP].K = TK_KW Then
    Begin
      Case Toks^[TP].V Of
        KW_PUBLIC : M := M Or MF_PUBLIC;
        KW_PRIVATE : M := M Or MF_PRIVATE;
        KW_PROTECTED : M := M Or MF_PROTECTED;
        KW_INTERNAL : M := M Or MF_INTERNAL;
        KW_STATIC : M := M Or MF_STATIC;
        KW_ABSTRACT : M := M Or MF_ABSTRACT;
        KW_VIRTUAL : M := M Or MF_VIRTUAL;
        KW_OVERRIDE : M := M Or MF_OVERRIDE;
        KW_SEALED : M := M Or MF_SEALED;
        KW_NEW : If IsOpAt(1, OP_LPAR) Or IsOpAt(1, OP_LBRACK) Or IsOpAt(1, OP_LBRACE) Then Done := True
                 Else M := M Or MF_NEW;
        KW_READONLY : M := M Or MF_READONLY;
        KW_CONST : M := M Or MF_CONST;
        KW_EXTERN : M := M Or MF_EXTERN;
        KW_UNSAFE : M := M Or MF_UNSAFE;
        KW_VOLATILE : M := M Or MF_VOLATILE;
        KW_REF : If IsKwAt(1, KW_STRUCT) Or IsKwAt(1, KW_READONLY) Or (IsIdAt(1) And (TVal(1) = N_PARTIAL)) Then M := M Or MF_REF
                 Else Done := True;
      Else
        Done := True;
      End;
    End
    Else If Toks^[TP].K = TK_ID Then
    Begin
      If (Toks^[TP].V = N_PARTIAL) And (IsKwAt(1, KW_CLASS) Or IsKwAt(1, KW_STRUCT) Or
         IsKwAt(1, KW_INTERFACE) Or IsKwAt(1, KW_VOID) Or IsIdAt(1)) And Not IsOpAt(1, OP_LPAR) Then
        M := M Or MF_PARTIAL
      Else If (Toks^[TP].V = N_ASYNC) And Not IsOpAt(1, OP_LPAR) And Not IsOpAt(1, OP_ASSIGN) And
         Not IsOpAt(1, OP_SEMI) And (IsIdAt(1) Or (TKind(1) = TK_KW)) Then
        M := M Or MF_ASYNC
      Else If (Toks^[TP].V = N_REQUIRED) And (IsIdAt(1) Or (TKind(1) = TK_KW)) And Not IsOpAt(1, OP_LPAR) Then
        M := M Or MF_REQUIRED
      Else If (Toks^[TP].V = N_FILE) And (IsKwAt(1, KW_CLASS) Or IsKwAt(1, KW_STRUCT)) Then
        M := M Or MF_FILE
      Else Done := True;
    End
    Else Done := True;
    If Not Done Then Adv;
  End;
  ParseModifiers := M;
End;

Function ParseParams(Close : LongInt) : PNode;
Var H, Tl, P : PNode;
Begin
  H := Nil; Tl := Nil;
  While Not IsOp(Close) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    ParseAttributes;
    P := MkNode(NK_PARAM);
    While True Do
    Begin
      If IsKw(KW_REF) Then Begin P^.Op := PM_REF; Adv; End
      Else If IsKw(KW_OUT) Then Begin P^.Op := PM_OUT; Adv; End
      Else If IsKw(KW_IN) Then Begin P^.Op := PM_IN; Adv; End
      Else If IsKw(KW_PARAMS) Then Begin P^.Op := PM_PARAMS; Adv; End
      Else If IsKw(KW_THIS) Then Begin P^.F := P^.F Or 1; Adv; End
      Else If IsKw(KW_READONLY) Then Adv
      Else If IsIdN(N_SCOPED) And (IsIdAt(1) Or (TKind(1) = TK_KW)) And Not IsOpAt(1, OP_COMMA) Then Adv
      Else Break;
    End;
    P^.T := ParseType;
    P^.N := ExpectId;
    If IsOp(OP_ASSIGN) Then
    Begin
      Adv;
      P^.A := ParseExpr;
    End;
    ListAdd(H, Tl, P);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(Close);
  ParseParams := H;
End;

Function ParseTypeParams : PNode;
Var H, Tl, P : PNode;
Begin
  H := Nil; Tl := Nil;
  If IsOp(OP_LT) Then
  Begin
    Adv;
    While Not IsOp(OP_GT) And (Toks^[TP].K <> TK_EOF) Do
    Begin
      ParseAttributes;
      If IsKw(KW_IN) Or IsKw(KW_OUT) Then Adv;
      P := MkNode(NK_TPARAM);
      P^.N := ExpectId;
      ListAdd(H, Tl, P);
      If IsOp(OP_COMMA) Then Adv Else Break;
    End;
    Expect(OP_GT);
  End;
  ParseTypeParams := H;
End;

{ where T : class, new() ... (ignores) }
Procedure SkipConstraints;
Begin
  While IsIdN(N_WHERE) Do
  Begin
    Adv;
    While Not IsOp(OP_LBRACE) And Not IsOp(OP_SEMI) And Not IsOp(OP_LAMBDA) And
          Not IsIdN(N_WHERE) And (Toks^[TP].K <> TK_EOF) Do
    Begin
      If IsOp(OP_LPAR) Then Begin Adv; If IsOp(OP_RPAR) Then Adv; End
      Else Adv;
    End;
  End;
End;

Function ParseBody(N : PNode) : PNode;
Begin
  { corps : bloc, => expression ; ou ; }
  If IsOp(OP_LBRACE) Then N^.A := ParseBlock
  Else If IsOp(OP_LAMBDA) Then
  Begin
    Adv;
    N^.B := ParseExpr;
    N^.F := N^.F Or MF_EXPRBODY;
    Expect(OP_SEMI);
  End
  Else Expect(OP_SEMI);
  ParseBody := N;
End;

Function ParseMethodRest(Ret : PNode; Name : LongInt; Mods : LongInt; Ln, Cl : LongInt) : PNode;
Var M : PNode;
Begin
  M := NewNode(NK_METHOD, Ln, Cl);
  M^.T := Ret; M^.N := Name; M^.F := Mods;
  M^.C := ParseTypeParams;
  Expect(OP_LPAR);
  M^.L := ParseParams(OP_RPAR);
  SkipConstraints;
  ParseMethodRest := ParseBody(M);
End;

Function ParseAccessors(P : PNode) : PNode;
Var A : PNode; M : LongInt;
Begin
  Expect(OP_LBRACE);
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    ParseAttributes;
    M := ParseModifiers;
    A := MkNode(NK_ACCESSOR);
    A^.F := M;
    If IsIdN(N_GET) Then A^.Op := 1
    Else If IsIdN(N_SET) Then A^.Op := 2
    Else If IsIdN(N_INIT) Then A^.Op := 3
    Else If IsIdN(N_ADD) Then A^.Op := 4
    Else If IsIdN(N_REMOVE) Then A^.Op := 5
    Else
    Begin
      PErr(1014, 'Accesseur get, set ou init attendu');
      Adv;
      Continue;
    End;
    Adv;
    ParseBody(A);
    If (A^.Op = 1) Or (A^.Op = 4) Then P^.A := A Else P^.B := A;
  End;
  Expect(OP_RBRACE);
  ParseAccessors := P;
End;

Function ParseEnumBody(T : PNode) : PNode;
Var E, Tl : PNode;
Begin
  Expect(OP_LBRACE);
  Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    ParseAttributes;
    E := MkNode(NK_ENUMMEM);
    E^.N := ExpectId;
    If IsOp(OP_ASSIGN) Then Begin Adv; E^.A := ParseExpr; End;
    ListAdd(T^.L, Tl, E);
    If IsOp(OP_COMMA) Then Adv Else Break;
  End;
  Expect(OP_RBRACE);
  If IsOp(OP_SEMI) Then Adv;
  ParseEnumBody := T;
End;

{ membres synthetises d'un record : ToString, Equals, GetHashCode, ==, !=.
  Le texte C# est genere, decoupe en jetons a la suite du fichier, puis
  analyse comme des membres ordinaires (positions : celles du record). }
Procedure RecordSynth(T : PNode; Kind : LongInt);
Var B : TBuf; Nm : Array[0..63] Of LongInt; NN, I, SaveTP, Start : LongInt;
    A, D : PNode; SaveBuf : TBuf; SelfT, Q : String; IsSt : Boolean;
    HasTS, HasEq, HasHash, HasPM : Boolean; Tl, M : PNode;

  Procedure AddN(N : LongInt);
  Var J : LongInt;
  Begin
    If NN >= 64 Then Exit;
    For J := 0 To NN - 1 Do If Nm[J] = N Then Exit;
    Nm[NN] := N; Inc(NN);
  End;

  Procedure W(Const S : String);
  Begin
    BufStr(B, S); BufB(B, 10);
  End;

Begin
  IsSt := Kind = TD_RECSTRUCT;
  NN := 0;
  A := T^.A;
  While A <> Nil Do Begin AddN(A^.N); A := A^.Nx; End;
  HasTS := False; HasEq := False; HasHash := False; HasPM := False;
  D := T^.L;
  While D <> Nil Do
  Begin
    If (D^.K = NK_PROP) And (D^.F And MF_PUBLIC <> 0) And (D^.F And MF_STATIC = 0) Then AddN(D^.N)
    Else If (D^.K = NK_FIELD) And (D^.F And MF_PUBLIC <> 0) And (D^.F And (MF_STATIC Or MF_CONST) = 0) Then
    Begin
      A := D^.L;
      While A <> Nil Do Begin AddN(A^.N); A := A^.Nx; End;
    End
    Else If D^.K = NK_METHOD Then
    Begin
      If D^.N = NameId('ToString') Then HasTS := True;
      If (D^.N = NameId('Equals')) And (D^.A <> Nil) And Not ((D^.A^.T <> Nil) And (D^.A^.T^.Op = TS_PRED)) Then HasEq := True;
      If D^.N = NameId('GetHashCode') Then HasHash := True;
      If D^.N = NameId('PrintMembers') Then HasPM := True;
    End;
    D := D^.Nx;
  End;
  SelfT := NameOf(T^.N);
  If T^.B <> Nil Then
  Begin
    SelfT := SelfT + '<';
    A := T^.B;
    While A <> Nil Do
    Begin
      SelfT := SelfT + NameOf(A^.N);
      If A^.Nx <> Nil Then SelfT := SelfT + ', ';
      A := A^.Nx;
    End;
    SelfT := SelfT + '>';
  End;
  BufInit(B);
  If Not HasTS Then
  Begin
    W('public override string ToString() { System.Text.StringBuilder sb = new System.Text.StringBuilder(); sb.Append("' + NameOf(T^.N) + '");');
    W('sb.Append(" { "); if (__PrintMembers(sb)) sb.Append(" "); sb.Append("}"); return sb.ToString(); }');
  End;
  If IsSt Then W('private bool __PrintMembers(System.Text.StringBuilder sb) {')
  Else W('public override bool __PrintMembers(object sbo) { System.Text.StringBuilder sb = (System.Text.StringBuilder)sbo;');
  If HasPM Then W('return PrintMembers(sb); }')
  Else
  Begin
    If Not IsSt Then
    Begin
      If NN = 0 Then W('return base.__PrintMembers(sb);')
      Else W('if (base.__PrintMembers(sb)) sb.Append(", ");');
    End;
    For I := 0 To NN - 1 Do
    Begin
      If I > 0 Then W('sb.Append(", ");');
      W('sb.Append("' + NameOf(Nm[I]) + ' = "); sb.Append((object)this.' + NameOf(Nm[I]) + ');');
    End;
    If IsSt Or (NN > 0) Then
    Begin
      If NN > 0 Then W('return true;') Else W('return false;');
    End;
    W('}');
  End;
  If IsSt Then
  Begin
    If Not HasEq Then
    Begin
      Q := 'public bool Equals(' + SelfT + ' other) { return true';
      W(Q);
      For I := 0 To NN - 1 Do W(' && __Rt.Eq(this.' + NameOf(Nm[I]) + ', other.' + NameOf(Nm[I]) + ')');
      W('; }');
    End;
    W('public override bool Equals(object obj) { return obj is ' + SelfT + ' && Equals((' + SelfT + ')obj); }');
    If Not HasHash Then
    Begin
      W('public override int GetHashCode() { int h = 0;');
      For I := 0 To NN - 1 Do W('h = h * 31 + __Rt.Hash(this.' + NameOf(Nm[I]) + ');');
      W('return h; }');
    End;
    W('public static bool operator ==(' + SelfT + ' a, ' + SelfT + ' b) { return a.Equals(b); }');
    W('public static bool operator !=(' + SelfT + ' a, ' + SelfT + ' b) { return !a.Equals(b); }');
  End
  Else
  Begin
    W('public override bool __RecEq(object o) { ' + SelfT + ' other = (' + SelfT + ')o; return base.__RecEq(o)');
    For I := 0 To NN - 1 Do W(' && __Rt.Eq(this.' + NameOf(Nm[I]) + ', other.' + NameOf(Nm[I]) + ')');
    W('; }');
    If Not HasEq Then
    Begin
      W('public virtual bool Equals(' + SelfT + ' other) { return (object)this == (object)other || ((object)other != null');
      W(' && __Rt.TIOf(this) == __Rt.TIOf(other) && __RecEq(other)); }');
    End;
    W('public override bool Equals(object obj) { return Equals(obj as ' + SelfT + '); }');
    W('public override int __RecHash() { int h = base.__RecHash();');
    For I := 0 To NN - 1 Do W('h = h * 31 + __Rt.Hash(this.' + NameOf(Nm[I]) + ');');
    W('return h; }');
    If Not HasHash Then W('public override int GetHashCode() { return __RecHash(); }');
    W('public static bool operator ==(' + SelfT + ' a, ' + SelfT + ' b) { return (object)a == (object)b || ((object)a != null && a.Equals(b)); }');
    W('public static bool operator !=(' + SelfT + ' a, ' + SelfT + ' b) { return !(a == b); }');
  End;
  { jetons a la suite du tableau, analyse, puis retour au fichier }
  SaveBuf := LxBuf;
  LxBuf := B;
  Start := TokCnt;
  LxPos := 0; LxLn := 1; LxLS := 0; LxLineStart := False; LxSpace := True;
  While LxPos < LxBuf.Len Do
  Begin
    I := LxCh(0);
    If (I = 10) Or (I = 32) Then Begin Inc(LxPos); LxSpace := True; Continue; End;
    LexToken;
  End;
  TokAdd(TK_EOF, 0, T^.Ln, T^.Cl);
  For I := Start To TokCnt - 1 Do Begin Toks^[I].Ln := T^.Ln; Toks^[I].Cl := T^.Cl; End;
  LxBuf := SaveBuf;
  SaveTP := TP;
  TP := Start;
  Tl := T^.L;
  If Tl <> Nil Then While Tl^.Nx <> Nil Do Tl := Tl^.Nx;
  While Toks^[TP].K <> TK_EOF Do
  Begin
    M := ParseMember(Kind, T^.N, False);
    If M <> Nil Then ListAdd(T^.L, Tl, M);
  End;
  TP := SaveTP;
  FreeMem(B.P, B.Cap);
End;

Function ParseTypeDecl(Mods : LongInt; Attrs : PNode) : PNode;
Var T, M, Tl, B : PNode; Kind : LongInt;
Begin
  T := MkNode(NK_TYPEDECL);
  T^.F := Mods; T^.At := Attrs;
  Kind := 0;
  If IsKw(KW_CLASS) Then Kind := TD_CLASS
  Else If IsKw(KW_STRUCT) Then Kind := TD_STRUCT
  Else If IsKw(KW_INTERFACE) Then Kind := TD_INTERFACE
  Else If IsKw(KW_ENUM) Then Kind := TD_ENUM
  Else If IsKw(KW_DELEGATE) Then Kind := TD_DELEGATE
  Else If IsIdN(N_RECORD) Then
  Begin
    Kind := TD_RECORD;
    If IsKwAt(1, KW_STRUCT) Then Begin Kind := TD_RECSTRUCT; Adv; End
    Else If IsKwAt(1, KW_CLASS) Then Adv;
  End;
  T^.Op := Kind;
  Adv;
  If Kind = TD_DELEGATE Then
  Begin
    T^.T := ParseType;
    T^.N := ExpectId;
    T^.B := ParseTypeParams;
    Expect(OP_LPAR);
    T^.A := ParseParams(OP_RPAR);
    SkipConstraints;
    Expect(OP_SEMI);
    ParseTypeDecl := T;
    Exit;
  End;
  T^.N := ExpectId;
  T^.B := ParseTypeParams;
  If ((Kind = TD_RECORD) Or (Kind = TD_RECSTRUCT) Or (Kind = TD_CLASS) Or (Kind = TD_STRUCT)) And IsOp(OP_LPAR) Then
  Begin
    { constructeur principal }
    Adv;
    T^.A := ParseParams(OP_RPAR);
    T^.IV := 1;
  End;
  If IsOp(OP_COLON) Then
  Begin
    Adv;
    Tl := Nil;
    If Kind = TD_ENUM Then T^.T := ParseType
    Else
      While True Do
      Begin
        B := ParseType;
        If IsOp(OP_LPAR) Then
        Begin
          { record B(x) : arguments du constructeur de base }
          Adv;
          T^.D := MkNode(NK_CTORINIT);
          T^.D^.Op := 2;
          T^.D^.L := ParseArgList(OP_RPAR);
        End;
        ListAdd(T^.C, Tl, B);
        If IsOp(OP_COMMA) Then Adv Else Break;
      End;
  End;
  SkipConstraints;
  If Kind = TD_ENUM Then
  Begin
    ParseTypeDecl := ParseEnumBody(T);
    Exit;
  End;
  If ((Kind = TD_RECORD) Or (Kind = TD_RECSTRUCT)) And IsOp(OP_SEMI) Then
  Begin
    Adv;
    RecordSynth(T, Kind);
    ParseTypeDecl := T;
    Exit;
  End;
  Expect(OP_LBRACE);
  Tl := Nil;
  While Not IsOp(OP_RBRACE) And (Toks^[TP].K <> TK_EOF) Do
  Begin
    M := ParseMember(Kind, T^.N, False);
    If M <> Nil Then ListAdd(T^.L, Tl, M);
  End;
  Expect(OP_RBRACE);
  If IsOp(OP_SEMI) Then Adv;
  If (Kind = TD_RECORD) Or (Kind = TD_RECSTRUCT) Then RecordSynth(T, Kind);
  ParseTypeDecl := T;
End;

{ membre d'une classe (ou du niveau du fichier si TopLevel) }
{ I<...>. en tete : implementation explicite d'une interface generique }
Function GenericDotAhead : Boolean;
Var I, D : LongInt;
Begin
  GenericDotAhead := False;
  I := 1; D := 0;
  While I < 64 Do
  Begin
    If IsOpAt(I, OP_LT) Then Inc(D)
    Else If IsOpAt(I, OP_GT) Then
    Begin
      Dec(D);
      If D = 0 Then Begin GenericDotAhead := IsOpAt(I + 1, OP_DOT); Exit; End;
    End
    Else If IsOpAt(I, OP_SEMI) Or IsOpAt(I, OP_LPAR) Or IsOpAt(I, OP_LBRACE) Or IsOpAt(I, OP_ASSIGN) Then Exit;
    Inc(I);
  End;
End;

Function ParseMember(TypeKind : LongInt; TypeName : LongInt; TopLevel : Boolean) : PNode;
Var Attrs, R, Ty, Iface, St : PNode; Mods, Ln, Cl, Name, Save, Op : LongInt;
Begin
  ParseMember := Nil;
  Ln := CurLn; Cl := CurCl;
  If (PrgMem <> Nil) And (Ln Mod 50 = 0) Then PrgLine(Ln);
  Attrs := ParseAttributes;
  Save := TP;
  Mods := ParseModifiers;
  If TopLevel Then Mods := Mods Or MF_GLOBAL;
  { types imbriques }
  If IsKw(KW_CLASS) Or IsKw(KW_STRUCT) Or IsKw(KW_INTERFACE) Or IsKw(KW_ENUM) Or
     (IsKw(KW_DELEGATE) And Not IsOpAt(1, OP_LPAR) And Not IsOpAt(1, OP_LBRACE)) Or
     (IsIdN(N_RECORD) And (IsIdAt(1) Or IsKwAt(1, KW_STRUCT) Or IsKwAt(1, KW_CLASS))) Then
  Begin
    ParseMember := ParseTypeDecl(Mods And Not MF_GLOBAL, Attrs);
    Exit;
  End;
  If IsOp(OP_SEMI) Then Begin Adv; Exit; End;
  { constructeur, destructeur }
  If IsOp(OP_TILDE) Then
  Begin
    Adv;
    R := NewNode(NK_DTOR, Ln, Cl);
    R^.N := ExpectId;
    Expect(OP_LPAR); Expect(OP_RPAR);
    ParseMember := ParseBody(R);
    Exit;
  End;
  If Not TopLevel And IsId And (Toks^[TP].V = TypeName) And IsOpAt(1, OP_LPAR) Then
  Begin
    R := NewNode(NK_CTOR, Ln, Cl);
    R^.N := Toks^[TP].V; R^.F := Mods; R^.At := Attrs;
    Adv; Adv;
    R^.L := ParseParams(OP_RPAR);
    If IsOp(OP_COLON) Then
    Begin
      Adv;
      R^.B := MkNode(NK_CTORINIT);
      If IsKw(KW_THIS) Then R^.B^.Op := 1
      Else If IsKw(KW_BASE) Then R^.B^.Op := 2
      Else PErr(1018, 'Mot cl' + #130 + ' this ou base attendu');
      Adv;
      Expect(OP_LPAR);
      R^.B^.L := ParseArgList(OP_RPAR);
    End;
    ParseMember := ParseBody(R);
    Exit;
  End;
  { conversions : implicit/explicit operator T(...) }
  If IsKw(KW_IMPLICIT) Or IsKw(KW_EXPLICIT) Then
  Begin
    R := NewNode(NK_OPDECL, Ln, Cl);
    If IsKw(KW_IMPLICIT) Then R^.IV := 1 Else R^.IV := 2;
    Adv;
    If IsKw(KW_OPERATOR) Then Adv Else PErr(1003, 'operator attendu');
    R^.T := ParseType;
    R^.F := Mods; R^.At := Attrs;
    Expect(OP_LPAR);
    R^.L := ParseParams(OP_RPAR);
    ParseMember := ParseBody(R);
    Exit;
  End;
  { evenement }
  If IsKw(KW_EVENT) Then
  Begin
    Adv;
    R := NewNode(NK_EVENT, Ln, Cl);
    R^.F := Mods; R^.At := Attrs;
    R^.T := ParseType;
    If IsId And IsOpAt(1, OP_LBRACE) Then
    Begin
      R^.N := ExpectId;
      ParseAccessors(R);
    End
    Else
    Begin
      R^.L := ParseDeclarators(R^.T, 0)^.L;
      Expect(OP_SEMI);
    End;
    ParseMember := R;
    Exit;
  End;
  { niveau du fichier : instruction ou declaration ? }
  If TopLevel And (Mods = MF_GLOBAL) And (Attrs = Nil) Then
  Begin
    Ty := TryLocalDeclType;
    If Ty = Nil Then
    Begin
      { instruction de haut niveau }
      PFileHasStmts := True;
      R := NewNode(NK_GLOBALST, Ln, Cl);
      R^.A := ParseStatement;
      ParseMember := R;
      Exit;
    End;
    TP := Save;
  End;
  If IsIdN(N_VAR) And TopLevel And IsIdAt(1) And IsOpAt(2, OP_ASSIGN) Then
  Begin
    { var x = ... au niveau du fichier }
    Ty := ParseType;
  End
  Else
  Begin
    If IsKw(KW_REF) Then Adv;
    Ty := ParseType;
  End;
  { operateur }
  If IsKw(KW_OPERATOR) Then
  Begin
    Adv;
    R := NewNode(NK_OPDECL, Ln, Cl);
    R^.T := Ty; R^.F := Mods; R^.At := Attrs;
    If Toks^[TP].K = TK_OP Then
    Begin
      Op := Toks^[TP].V;
      { >> }
      If (Op = OP_GT) And IsOpAt(1, OP_GT) Then Begin Op := OP_SHR; Adv; End;
      R^.Op := Op;
      Adv;
    End
    Else If IsKw(KW_TRUE) Or IsKw(KW_FALSE) Then
    Begin
      If IsKw(KW_TRUE) Then R^.Op := 100 Else R^.Op := 101;
      Adv;
    End
    Else PErr(1019, 'Op' + #130 + 'rateur surchargeable attendu');
    Expect(OP_LPAR);
    R^.L := ParseParams(OP_RPAR);
    ParseMember := ParseBody(R);
    Exit;
  End;
  { indexeur : T this[...] }
  If IsKw(KW_THIS) Then
  Begin
    Adv;
    R := NewNode(NK_PROP, Ln, Cl);
    R^.T := Ty; R^.N := N_ITEM; R^.F := Mods; R^.At := Attrs; R^.Op := 2;
    Expect(OP_LBRACK);
    R^.L := ParseParams(OP_RBRACK);
    If IsOp(OP_LAMBDA) Then
    Begin
      Adv;
      R^.A := MkNode(NK_ACCESSOR); R^.A^.Op := 1;
      R^.A^.B := ParseExpr; R^.A^.F := MF_EXPRBODY;
      Expect(OP_SEMI);
    End
    Else ParseAccessors(R);
    ParseMember := R;
    Exit;
  End;
  { implementation explicite d'interface : T IFace.Methode(...) }
  Iface := Nil;
  If IsId And (IsOpAt(1, OP_DOT) Or (IsOpAt(1, OP_LT) And GenericDotAhead)) Then
  Begin
    Save := TP;
    Iface := ParseTypeBase(True);
    { le dernier composant est le nom du membre }
    If (Iface <> Nil) And (Iface^.Op = TS_NAME) And (Iface^.A <> Nil) Then
    Begin
      Name := Iface^.N;
      Iface := Iface^.A;
      If IsKw(KW_THIS) Then
      Begin
        Adv;
        R := NewNode(NK_PROP, Ln, Cl);
        R^.T := Ty; R^.N := N_ITEM; R^.F := Mods; R^.At := Attrs; R^.Op := 2; R^.D := Iface;
        Expect(OP_LBRACK);
        R^.L := ParseParams(OP_RBRACK);
        ParseAccessors(R);
        ParseMember := R;
        Exit;
      End;
    End
    Else
    Begin
      TP := Save;
      Iface := Nil;
      Name := ExpectId;
    End;
  End
  Else Name := ExpectId;
  If IsOp(OP_LPAR) Or IsOp(OP_LT) Then
  Begin
    R := ParseMethodRest(Ty, Name, Mods, Ln, Cl);
    R^.D := Iface; R^.At := Attrs;
    ParseMember := R;
    Exit;
  End;
  If IsOp(OP_LBRACE) Or (IsOp(OP_LAMBDA)) Then
  Begin
    { propriete }
    R := NewNode(NK_PROP, Ln, Cl);
    R^.T := Ty; R^.N := Name; R^.F := Mods; R^.At := Attrs; R^.D := Iface;
    If IsOp(OP_LAMBDA) Then
    Begin
      Adv;
      R^.A := MkNode(NK_ACCESSOR); R^.A^.Op := 1;
      R^.A^.B := ParseExpr; R^.A^.F := MF_EXPRBODY;
      Expect(OP_SEMI);
    End
    Else
    Begin
      ParseAccessors(R);
      If IsOp(OP_ASSIGN) Then
      Begin
        Adv;
        R^.C := ParseExpr;
        Expect(OP_SEMI);
      End;
    End;
    ParseMember := R;
    Exit;
  End;
  { champ(s) }
  R := NewNode(NK_FIELD, Ln, Cl);
  R^.T := Ty; R^.F := Mods; R^.At := Attrs;
  TP := TP - 1;
  R^.L := ParseDeclarators(Ty, 0)^.L;
  Expect(OP_SEMI);
  ParseMember := R;
  If TopLevel Then
  Begin
    { variable globale : initialisee a sa place dans les instructions }
    St := NewNode(NK_GLOBALST, Ln, Cl);
    St^.Op := 1;
    St^.A := R;
    R^.Nx := St;
  End;
End;

Function ParseUsing : PNode;
Var R, T : PNode; S : String;
Begin
  R := MkNode(NK_USING);
  Adv;  { using }
  If IsKw(KW_STATIC) Then Begin R^.Op := 1; Adv; End;
  If IsId And IsOpAt(1, OP_ASSIGN) Then
  Begin
    R^.Op := 2;
    R^.IV := Toks^[TP].V;
    Adv; Adv;
    R^.T := ParseType;
    Expect(OP_SEMI);
    ParseUsing := R;
    Exit;
  End;
  If R^.Op = 1 Then
  Begin
    R^.T := ParseType;
    Expect(OP_SEMI);
    ParseUsing := R;
    Exit;
  End;
  S := '';
  If IsIdN(N_GLOBAL) And IsOpAt(1, OP_DCOLON) Then Begin Adv; Adv; End;
  While True Do
  Begin
    S := S + NameOf(ExpectId);
    If IsOp(OP_DOT) Then Begin S := S + '.'; Adv; End Else Break;
  End;
  R^.N := NameId(S);
  Expect(OP_SEMI);
  ParseUsing := R;
End;

Function ParseNamespaceBody(R : PNode; FileScoped : Boolean) : PNode; Forward;

Function ParseNamespace : PNode;
Var R : PNode; S : String;
Begin
  R := MkNode(NK_NS);
  Adv;
  S := '';
  While True Do
  Begin
    S := S + NameOf(ExpectId);
    If IsOp(OP_DOT) Then Begin S := S + '.'; Adv; End Else Break;
  End;
  R^.N := NameId(S);
  If IsOp(OP_SEMI) Then
  Begin
    Adv;
    ParseNamespace := ParseNamespaceBody(R, True);
  End
  Else
  Begin
    Expect(OP_LBRACE);
    ParseNamespaceBody(R, False);
    Expect(OP_RBRACE);
    ParseNamespace := R;
  End;
End;

Function ParseNamespaceBody(R : PNode; FileScoped : Boolean) : PNode;
Var Tl, M : PNode;
Begin
  Tl := Nil;
  While (Toks^[TP].K <> TK_EOF) And Not (Not FileScoped And IsOp(OP_RBRACE)) Do
  Begin
    If IsKw(KW_USING) And Not IsOpAt(1, OP_LPAR) Then M := ParseUsing
    Else If IsKw(KW_NAMESPACE) Then M := ParseNamespace
    Else
    Begin
      M := ParseMember(0, 0, True);
    End;
    If M <> Nil Then ListAdd(R^.L, Tl, M);
  End;
  ParseNamespaceBody := R;
End;

{ fichier entier (a partir du jeton TP) }
Function ParseUnit(FileNo : LongInt) : PNode;
Var R : PNode;
Begin
  R := MkNode(NK_UNIT);
  R^.Y := FileNo;
  PFileHasStmts := False;
  ParseNamespaceBody(R, True);
  If PFileHasStmts Then R^.Op := 1;
  Adv;  { EOF du fichier }
  ParseUnit := R;
End;

{ ==================================================================== }
{ Partie 5 - Types, membres, espaces de noms                           }
{ ==================================================================== }

Const
  TY_VOID = 1; TY_BOOL = 2; TY_CHAR = 3; TY_SBYTE = 4; TY_BYTE = 5;
  TY_SHORT = 6; TY_USHORT = 7; TY_INT = 8; TY_UINT = 9; TY_LONG = 10;
  TY_ULONG = 11; TY_FLOAT = 12; TY_DOUBLE = 13; TY_STRING = 14;
  TY_OBJECT = 15; TY_NULL = 16; TY_CLASS = 17; TY_STRUCT = 18; TY_IFACE = 19;
  TY_ENUM = 20; TY_DELEGATE = 21; TY_ARRAY = 22; TY_TPARAM = 23;
  TY_ERROR = 24; TY_LAMBDA = 25; TY_MGROUP = 26;

  TF_STATIC = 1; TF_ABSTRACT = 2; TF_SEALED = 4; TF_LIB = 8; TF_FLAGS = 16;
  TF_GENDEF = 32; TF_RECORD = 64; TF_DISPLAY = 128; TF_HASCCTOR = 256;
  TF_EXPLCCTOR = 512; TF_GLOBAL = 1024; TF_HASTP = 2048; TF_USED = 4096;
  TF_REFSTRUCT = 8192;

  MK_FIELD = 1; MK_METHOD = 2; MK_PROP = 3; MK_CTOR = 4; MK_CONST = 5;
  MK_EVENT = 6;

  CK_NONE = 0; CK_INT = 1; CK_REAL = 2; CK_STR = 3; CK_NULL = 4;

Type
  PMember = ^TMember;
  TParamRec = Record
    Ty, Mode, Name : LongInt;
    Def : PNode;
  End;
  TParamArr = Array[0..1023] Of TParamRec;
  PParamArr = ^TParamArr;
  TConst = Record
    K : LongInt;
    I : Int64;
    D : Double;
    S : LongInt;
  End;
  PCtx = ^TCtx;
  TCtx = Record
    Ns : LongInt;          { nom complet de l'espace de noms (numero de nom) }
    Parent : PCtx;
    Usings : PNode;        { noeuds NK_USING, chaines par le champ D }
    FileNo : LongInt;
  End;
  PInst = ^TInst;
  TInst = Record
    Args : PLongArr;
    N, Func : LongInt;
    Next : PInst;
  End;
  TMember = Record
    Kind, Name, Owner, Flags, Ty : LongInt;
    Decl, Init, Body : PNode;
    NP : LongInt;
    P : PParamArr;
    NTP, TPBase : LongInt;
    TPNode : PNode;
    Ofs : LongInt;
    CV : TConst;
    CState : LongInt;
    VSlot, ISlot : LongInt;
    Getter, Setter, Field, Prop, Over : PMember;
    Func : LongInt;
    Insts : PInst;
    Iface, OpKind, Intr, Dll, Entry : LongInt;
    Next : PMember;
    Ctx : PCtx;
    Used, IsExt, ExprBody, AutoProp : Boolean;
    CtorInit : PNode;
  End;
  TMemberArr = Array[0..$FFFFF] Of PMember;
  PMemberArr = ^TMemberArr;
  PType = ^TType;
  TType = Record
    Kind, Name, Ns, Outer, Flags : LongInt;
    Decl : PNode;
    Ctx : PCtx;
    GenDef, NTA : LongInt;
    TA : PLongArr;
    NOwnTP : LongInt;      { parametres propres (sans ceux du type englobant) }
    Base, NIf : LongInt;
    Ifs : PLongArr;
    Mem, MemTail : PMember;
    State : LongInt;
    Size, Align : LongInt;
    Elem, Rank : LongInt;
    NVT, VTCap, IfCap : LongInt;
    VT : PMemberArr;
    VTData, TIData : LongInt;
    NeedVT : Boolean;
    CCFunc, CCFlag : LongInt;
    HashNext, InstNext, ArrNext : LongInt;
    NIMeth : LongInt;
    NameStr : LongInt;
    TupNames : PNode;
    VTF : PLongArr;        { fonctions des cases de la table virtuelle }
    IMap : PLongArr;       { par interface : fonctions de sa table }
    VTDone : Boolean;
  End;
  TTypeArr = Array[0..$FFFFF] Of PType;
  PTypeArr = ^TTypeArr;
  PTEnv = ^TTEnv;
  TTEnv = Record
    N : LongInt;
    Names, Types : PLongArr;
    Parent : PTEnv;
  End;

Var
  Ty : PTypeArr;
  TyCnt, TyCap : LongInt;
  TyHead : Array[0..NAME_HASH - 1] Of LongInt;
  TVoid, TBool, TChar, TSByte, TByte, TShort, TUShort, TInt, TUInt, TLong,
  TULong, TFloat, TDouble, TString, TObject, TNull, TError, TLambda, TMGroup : LongInt;
  TValueType, TEnumBase, TArrayBase, TDelegate, TException, TGlobal, TRt,
  TType_, TNullableDef, TIEnumDef, TIEnumtorDef, TListDef, TIDisposable,
  TFuncDefs, TActionDefs, TSZArrEnum, TValueTupleDefs, TMath : LongInt;
  NsList : PLongArr;
  NsCnt, NsCap : LongInt;
  GlobalDecl : PNode;
  GlobalCtxs : PPtrArr;
  GlobCnt, GlobCap : LongInt;
  TopStmts : PNode;        { instructions de haut niveau (NK_GLOBALST) }
  TopStmtFile : LongInt;
  CtxRoot : Array[0..MAX_FILES] Of PCtx;
  ImplicitUsings : PNode;

Function TypeNew(Kind : LongInt) : LongInt;
Var P : PType;
Begin
  Inc(TyCnt);
  If TyCnt >= TyCap Then Grow(Pointer(Ty), TyCap, TyCnt + 1, SizeOf(PType));
  New(P);
  FillChar(P^, SizeOf(TType), 0);
  P^.Kind := Kind;
  P^.VTData := -1; P^.TIData := -1; P^.CCFlag := -1;
  P^.Size := 4; P^.Align := 4;
  Ty^[TyCnt] := P;
  TypeNew := TyCnt;
End;

Procedure TypeHashAdd(T : LongInt);
Var H : LongInt;
Begin
  H := Ty^[T]^.Name And (NAME_HASH - 1);
  Ty^[T]^.HashNext := TyHead[H];
  TyHead[H] := T;
End;

Function IsValueType(T : LongInt) : Boolean;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin IsValueType := False; Exit; End;
  Case Ty^[T]^.Kind Of
    TY_BOOL, TY_CHAR, TY_SBYTE, TY_BYTE, TY_SHORT, TY_USHORT, TY_INT, TY_UINT,
    TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE, TY_STRUCT, TY_ENUM : IsValueType := True;
  Else IsValueType := False;
  End;
End;

Function IsRefType(T : LongInt) : Boolean;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin IsRefType := False; Exit; End;
  Case Ty^[T]^.Kind Of
    TY_STRING, TY_OBJECT, TY_CLASS, TY_IFACE, TY_DELEGATE, TY_ARRAY, TY_NULL : IsRefType := True;
  Else IsRefType := False;
  End;
End;

Function IsIntegral(T : LongInt) : Boolean;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin IsIntegral := False; Exit; End;
  IsIntegral := Ty^[T]^.Kind In [TY_CHAR, TY_SBYTE, TY_BYTE, TY_SHORT, TY_USHORT,
    TY_INT, TY_UINT, TY_LONG, TY_ULONG];
End;

Function IsNumeric(T : LongInt) : Boolean;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin IsNumeric := False; Exit; End;
  IsNumeric := Ty^[T]^.Kind In [TY_CHAR, TY_SBYTE, TY_BYTE, TY_SHORT, TY_USHORT,
    TY_INT, TY_UINT, TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE];
End;

Function IsFloatT(T : LongInt) : Boolean;
Begin
  IsFloatT := (T = TFloat) Or (T = TDouble);
End;

Function IsUnsignedT(T : LongInt) : Boolean;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin IsUnsignedT := False; Exit; End;
  IsUnsignedT := Ty^[T]^.Kind In [TY_BYTE, TY_USHORT, TY_UINT, TY_ULONG, TY_CHAR];
End;

Function Is64(T : LongInt) : Boolean;
Begin
  Is64 := (T = TLong) Or (T = TULong);
End;

Function IsNullableT(T : LongInt) : Boolean;
Begin
  IsNullableT := (T > 0) And (T <= TyCnt) And (TNullableDef > 0) And (Ty^[T]^.GenDef = TNullableDef);
End;

Function NullableArg(T : LongInt) : LongInt;
Begin
  NullableArg := Ty^[T]^.TA^[0];
End;

Function IsGenInst(T, Def : LongInt) : Boolean;
Begin
  IsGenInst := (Def > 0) And (T > 0) And (Ty^[T]^.GenDef = Def);
End;

{ ---------------- noms de types (messages) ---------------- }

Function TypeName(T : LongInt) : String;
Var P : PType; S : String; I : LongInt;
Begin
  If (T <= 0) Or (T > TyCnt) Then Begin TypeName := '?'; Exit; End;
  P := Ty^[T];
  Case P^.Kind Of
    TY_VOID : S := 'void';
    TY_BOOL : S := 'bool';
    TY_CHAR : S := 'char';
    TY_SBYTE : S := 'sbyte';
    TY_BYTE : S := 'byte';
    TY_SHORT : S := 'short';
    TY_USHORT : S := 'ushort';
    TY_INT : S := 'int';
    TY_UINT : S := 'uint';
    TY_LONG : S := 'long';
    TY_ULONG : S := 'ulong';
    TY_FLOAT : S := 'float';
    TY_DOUBLE : S := 'double';
    TY_STRING : S := 'string';
    TY_OBJECT : S := 'object';
    TY_NULL : S := '<null>';
    TY_ERROR : S := '?';
    TY_LAMBDA : S := 'expression lambda';
    TY_MGROUP : S := 'groupe de m' + #130 + 'thodes';
    TY_ARRAY :
      Begin
        S := TypeName(P^.Elem) + '[';
        For I := 2 To P^.Rank Do S := S + ',';
        S := S + ']';
      End;
  Else
    If IsNullableT(T) Then S := TypeName(P^.TA^[0]) + '?'
    Else
    Begin
      S := NameOf(P^.Name);
      If (P^.Outer > 0) And (P^.Kind <> TY_TPARAM) Then S := TypeName(P^.Outer) + '.' + S;
      If (P^.NTA > 0) And (P^.TA <> Nil) And (P^.NOwnTP > 0) Then
      Begin
        S := S + '<';
        For I := P^.NTA - P^.NOwnTP To P^.NTA - 1 Do
        Begin
          If I > P^.NTA - P^.NOwnTP Then S := S + ', ';
          S := S + TypeName(P^.TA^[I]);
        End;
        S := S + '>';
      End;
    End;
  End;
  TypeName := S;
End;

{ nom .NET : System.Collections.Generic.List`1[System.Int32] }
Function TypeFullName(T : LongInt; Full : Boolean) : String;
Var P : PType; S : String; I : LongInt;
Begin
  P := Ty^[T];
  Case P^.Kind Of
    TY_BOOL : S := 'Boolean';
    TY_CHAR : S := 'Char';
    TY_SBYTE : S := 'SByte';
    TY_BYTE : S := 'Byte';
    TY_SHORT : S := 'Int16';
    TY_USHORT : S := 'UInt16';
    TY_INT : S := 'Int32';
    TY_UINT : S := 'UInt32';
    TY_LONG : S := 'Int64';
    TY_ULONG : S := 'UInt64';
    TY_FLOAT : S := 'Single';
    TY_DOUBLE : S := 'Double';
    TY_STRING : S := 'String';
    TY_OBJECT : S := 'Object';
    TY_VOID : S := 'Void';
    TY_ARRAY :
      Begin
        S := TypeFullName(P^.Elem, Full) + '[';
        For I := 2 To P^.Rank Do S := S + ',';
        TypeFullName := S + ']';
        Exit;
      End;
  Else
    S := NameOf(P^.Name);
    If P^.NOwnTP > 0 Then S := S + '`' + IStr(P^.NOwnTP);
  End;
  If P^.Kind In [TY_BOOL..TY_OBJECT, TY_VOID] Then
  Begin
    If Full Then S := 'System.' + S;
  End
  Else If Full Then
  Begin
    If P^.Outer > 0 Then S := TypeFullName(P^.Outer, True) + '+' + S
    Else If P^.Ns > 0 Then S := NameOf(P^.Ns) + '.' + S;
    If (P^.NTA > 0) And (P^.TA <> Nil) Then
    Begin
      S := S + '[';
      For I := 0 To P^.NTA - 1 Do
      Begin
        If I > 0 Then S := S + ',';
        S := S + TypeFullName(P^.TA^[I], True);
      End;
      S := S + ']';
    End;
  End;
  TypeFullName := S;
End;

{ ---------------- espaces de noms ---------------- }

Procedure NsAdd(N : LongInt);
Var I : LongInt; S : String;
Begin
  For I := 0 To NsCnt - 1 Do If NsList^[I] = N Then Exit;
  If NsCnt >= NsCap Then Grow(Pointer(NsList), NsCap, NsCnt + 1, 4);
  NsList^[NsCnt] := N;
  Inc(NsCnt);
  S := NameOf(N);
  For I := Length(S) DownTo 1 Do
    If S[I] = '.' Then
    Begin
      NsAdd(NameId(Copy(S, 1, I - 1)));
      Break;
    End;
End;

Function NsExists(N : LongInt) : Boolean;
Var I : LongInt;
Begin
  NsExists := False;
  For I := 0 To NsCnt - 1 Do If NsList^[I] = N Then Begin NsExists := True; Exit; End;
End;

Function NsCombine(A, B : LongInt) : LongInt;
Begin
  If A = 0 Then NsCombine := B Else NsCombine := NameId(NameOf(A) + '.' + NameOf(B));
End;

Function NewCtx(Ns : LongInt; Parent : PCtx; FileNo : LongInt) : PCtx;
Var C : PCtx;
Begin
  New(C);
  C^.Ns := Ns; C^.Parent := Parent; C^.Usings := Nil; C^.FileNo := FileNo;
  NewCtx := C;
End;

{ ---------------- types predefinis ---------------- }

Function PrimNew(Kind, Size : LongInt; Const Nm : String) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(Kind);
  Ty^[T]^.Size := Size;
  If Size >= 4 Then Ty^[T]^.Align := 4 Else Ty^[T]^.Align := Size;
  If Size = 8 Then Ty^[T]^.Align := 8;
  Ty^[T]^.Name := NameId(Nm);
  Ty^[T]^.Ns := NameId('System');
  Ty^[T]^.State := 5;
  PrimNew := T;
End;

Procedure TypesInit;
Begin
  TVoid := PrimNew(TY_VOID, 0, 'Void');
  TBool := PrimNew(TY_BOOL, 1, 'Boolean');
  TChar := PrimNew(TY_CHAR, 2, 'Char');
  TSByte := PrimNew(TY_SBYTE, 1, 'SByte');
  TByte := PrimNew(TY_BYTE, 1, 'Byte');
  TShort := PrimNew(TY_SHORT, 2, 'Int16');
  TUShort := PrimNew(TY_USHORT, 2, 'UInt16');
  TInt := PrimNew(TY_INT, 4, 'Int32');
  TUInt := PrimNew(TY_UINT, 4, 'UInt32');
  TLong := PrimNew(TY_LONG, 8, 'Int64');
  TULong := PrimNew(TY_ULONG, 8, 'UInt64');
  TFloat := PrimNew(TY_FLOAT, 4, 'Single');
  TDouble := PrimNew(TY_DOUBLE, 8, 'Double');
  TString := PrimNew(TY_STRING, 4, 'String');
  TObject := PrimNew(TY_OBJECT, 4, 'Object');
  TNull := PrimNew(TY_NULL, 4, '<null>');
  TError := PrimNew(TY_ERROR, 4, '?');
  TLambda := PrimNew(TY_LAMBDA, 4, 'lambda');
  TMGroup := PrimNew(TY_MGROUP, 4, 'methodes');
  Ty^[TString]^.State := 0;
  Ty^[TObject]^.State := 0;
  Ty^[TString]^.Size := 8;
  Ty^[TObject]^.Size := 4;
  Ty^[TString]^.Flags := TF_SEALED;
  NsAdd(NameId('System'));
End;

Function PrimByName(N : LongInt) : LongInt;
Var S : String;
Begin
  S := NameOf(N);
  PrimByName := 0;
  If S = 'Object' Then PrimByName := TObject
  Else If S = 'String' Then PrimByName := TString
  Else If S = 'Boolean' Then PrimByName := TBool
  Else If S = 'Char' Then PrimByName := TChar
  Else If S = 'SByte' Then PrimByName := TSByte
  Else If S = 'Byte' Then PrimByName := TByte
  Else If S = 'Int16' Then PrimByName := TShort
  Else If S = 'UInt16' Then PrimByName := TUShort
  Else If S = 'Int32' Then PrimByName := TInt
  Else If S = 'UInt32' Then PrimByName := TUInt
  Else If S = 'Int64' Then PrimByName := TLong
  Else If S = 'UInt64' Then PrimByName := TULong
  Else If S = 'Single' Then PrimByName := TFloat
  Else If S = 'Double' Then PrimByName := TDouble;
End;

Function PredefType(Kw : LongInt) : LongInt;
Begin
  Case Kw Of
    KW_BOOL : PredefType := TBool;
    KW_BYTE : PredefType := TByte;
    KW_SBYTE : PredefType := TSByte;
    KW_CHAR : PredefType := TChar;
    KW_DECIMAL : PredefType := TDouble;
    KW_DOUBLE : PredefType := TDouble;
    KW_FLOAT : PredefType := TFloat;
    KW_INT : PredefType := TInt;
    KW_UINT : PredefType := TUInt;
    KW_LONG : PredefType := TLong;
    KW_ULONG : PredefType := TULong;
    KW_OBJECT : PredefType := TObject;
    KW_SHORT : PredefType := TShort;
    KW_USHORT : PredefType := TUShort;
    KW_STRING : PredefType := TString;
    KW_VOID : PredefType := TVoid;
  Else PredefType := TError;
  End;
End;

{ ---------------- tableaux et instanciations ---------------- }

Var
  ArrHead : LongInt;

Function ArrayOf(E, Rank : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := ArrHead;
  While T > 0 Do
  Begin
    If (Ty^[T]^.Elem = E) And (Ty^[T]^.Rank = Rank) Then Begin ArrayOf := T; Exit; End;
    T := Ty^[T]^.ArrNext;
  End;
  T := TypeNew(TY_ARRAY);
  Ty^[T]^.Elem := E; Ty^[T]^.Rank := Rank;
  Ty^[T]^.Base := TArrayBase;
  Ty^[T]^.ArrNext := ArrHead;
  Ty^[T]^.Flags := TF_SEALED;
  Ty^[T]^.State := 5;
  Ty^[T]^.Name := NameId('Array');
  If (E > 0) And (Ty^[E]^.Flags And TF_HASTP <> 0) Then Ty^[T]^.Flags := Ty^[T]^.Flags Or TF_HASTP;
  If E = TError Then Ty^[T]^.Flags := Ty^[T]^.Flags Or TF_HASTP;
  ArrHead := T;
  ArrayOf := T;
End;

Function Instantiate(Def : LongInt; N : LongInt; Args : PLongArr) : LongInt;
Var T, I : LongInt; Ok : Boolean; P : PType;
Begin
  T := Ty^[Def]^.InstNext;
  While T > 0 Do
  Begin
    Ok := True;
    For I := 0 To N - 1 Do If Ty^[T]^.TA^[I] <> Args^[I] Then Begin Ok := False; Break; End;
    If Ok Then Begin Instantiate := T; Exit; End;
    T := Ty^[T]^.ArrNext;
  End;
  T := TypeNew(Ty^[Def]^.Kind);
  P := Ty^[T];
  P^.Name := Ty^[Def]^.Name; P^.Ns := Ty^[Def]^.Ns; P^.Outer := Ty^[Def]^.Outer;
  P^.Flags := Ty^[Def]^.Flags And Not TF_GENDEF;
  P^.Decl := Ty^[Def]^.Decl; P^.Ctx := Ty^[Def]^.Ctx;
  P^.GenDef := Def; P^.NTA := N; P^.NOwnTP := Ty^[Def]^.NOwnTP;
  GetMem(P^.TA, N * 4 + 4);
  For I := 0 To N - 1 Do
  Begin
    P^.TA^[I] := Args^[I];
    If (Args^[I] > 0) And ((Ty^[Args^[I]]^.Kind = TY_TPARAM) Or (Ty^[Args^[I]]^.Flags And TF_HASTP <> 0)) Then
      P^.Flags := P^.Flags Or TF_HASTP;
  End;
  { l'enveloppe englobante est elle-meme instanciee }
  If (P^.Outer > 0) And (N > P^.NOwnTP) And (Ty^[P^.Outer]^.Flags And TF_GENDEF <> 0) Then
    P^.Outer := Instantiate(Ty^[Def]^.Outer, N - P^.NOwnTP, Args);
  P^.ArrNext := Ty^[Def]^.InstNext;
  Ty^[Def]^.InstNext := T;
  Instantiate := T;
End;

Function Instantiate1(Def, A : LongInt) : LongInt;
Var Arr : Array[0..0] Of LongInt;
Begin
  Arr[0] := A;
  Instantiate1 := Instantiate(Def, 1, PLongArr(@Arr));
End;

Function Instantiate2(Def, A, B : LongInt) : LongInt;
Var Arr : Array[0..1] Of LongInt;
Begin
  Arr[0] := A; Arr[1] := B;
  Instantiate2 := Instantiate(Def, 2, PLongArr(@Arr));
End;

Function NullableOf(T : LongInt) : LongInt;
Begin
  If (TNullableDef = 0) Or IsNullableT(T) Then NullableOf := T
  Else NullableOf := Instantiate1(TNullableDef, T);
End;

{ ---------------- declarations (passe 1) ---------------- }

{ recherche d'un type par nom simple : Outer = 0 et Ns, ou type englobant }
Function FindTypeIn(Ns, Outer, Name, Arity : LongInt) : LongInt;
Var T : LongInt; P : PType;
Begin
  T := TyHead[Name And (NAME_HASH - 1)];
  While T > 0 Do
  Begin
    P := Ty^[T];
    If (P^.Name = Name) And (P^.GenDef = 0) And (P^.Kind <> TY_TPARAM) And (P^.Kind <> TY_ARRAY) And
       (P^.NOwnTP = Arity) And (P^.Outer = Outer) And ((Outer > 0) Or (P^.Ns = Ns)) Then
    Begin
      FindTypeIn := T;
      Exit;
    End;
    T := P^.HashNext;
  End;
  FindTypeIn := 0;
End;

Procedure DeclareType(D : PNode; Ctx : PCtx; Outer : LongInt); Forward;

Var
  GlobTail, TopTail : PNode;

{ copie d'un membre global : membres du type global ou instructions de haut niveau }
Procedure GlobAppend(M : PNode);
Var C : PNode;
Begin
  C := NewNode(M^.K, M^.Ln, M^.Cl);
  C^ := M^;
  C^.Nx := Nil;
  If M^.K = NK_GLOBALST Then
  Begin
    { le champ d'une variable globale est suivi (Nx) de son instruction :
      copie sans Nx pour ne pas former de cycle }
    If (M^.Op = 1) And (M^.A <> Nil) Then
    Begin
      C^.A := NewNode(M^.A^.K, M^.A^.Ln, M^.A^.Cl);
      C^.A^ := M^.A^;
      C^.A^.Nx := Nil;
    End;
    If TopTail = Nil Then TopStmts := C Else TopTail^.Nx := C;
    TopTail := C;
  End
  Else
  Begin
    If GlobTail = Nil Then GlobalDecl := C Else GlobTail^.Nx := C;
    GlobTail := C;
  End;
End;

Procedure DeclareMembers(L : PNode; Ctx : PCtx; Outer : LongInt);
Var M, U : PNode; C : PCtx;
Begin
  M := L;
  While M <> Nil Do
  Begin
    Case M^.K Of
      NK_USING :
        Begin
          M^.D := Ctx^.Usings;
          Ctx^.Usings := M;
        End;
      NK_NS :
        Begin
          C := NewCtx(NsCombine(Ctx^.Ns, M^.N), Ctx, Ctx^.FileNo);
          NsAdd(C^.Ns);
          DeclareMembers(M^.L, C, 0);
        End;
      NK_TYPEDECL : DeclareType(M, Ctx, Outer);
      NK_METHOD, NK_FIELD, NK_PROP, NK_GLOBALST :
        If Outer = 0 Then
        Begin
          { membre global (Zero C#) }
          If GlobCnt >= GlobCap Then Grow(Pointer(GlobalCtxs), GlobCap, GlobCnt + 1, SizeOf(Pointer));
          GlobalCtxs^[GlobCnt] := Ctx;
          M^.X := Ctx;
          Inc(GlobCnt);
          GlobAppend(M);
          If M^.K = NK_GLOBALST Then
          Begin
            If (TopStmtFile <> 0) And (TopStmtFile <> Ctx^.FileNo) And (M^.Op = 0) Then
              ErrorAt(M^.Ln, M^.Cl, 8802, 'Une seule unit' + #130 + ' de compilation peut avoir des instructions de niveau sup' + #130 + 'rieur')
            Else If M^.Op = 0 Then TopStmtFile := Ctx^.FileNo;
          End;
        End;
    End;
    M := M^.Nx;
  End;
End;

Procedure DeclareType(D : PNode; Ctx : PCtx; Outer : LongInt);
Var T, K, Old, NTP, OuterTP : LongInt; P : PType; M, L, A : PNode; Pr : LongInt;
Begin
  Case D^.Op Of
    TD_CLASS, TD_RECORD : K := TY_CLASS;
    TD_STRUCT, TD_RECSTRUCT : K := TY_STRUCT;
    TD_INTERFACE : K := TY_IFACE;
    TD_ENUM : K := TY_ENUM;
    TD_DELEGATE : K := TY_DELEGATE;
  Else K := TY_CLASS;
  End;
  NTP := ListLen(D^.B);
  OuterTP := 0;
  If Outer > 0 Then OuterTP := Ty^[Outer]^.NTA;
  { types predefinis decrits par la bibliotheque }
  If (Outer = 0) And (Ctx^.FileNo = 0) And (Ctx^.Ns = N_SYSTEM) And (NTP = 0) Then
  Begin
    Pr := PrimByName(D^.N);
    If Pr > 0 Then
    Begin
      Ty^[Pr]^.Decl := D; Ty^[Pr]^.Ctx := Ctx;
      Ty^[Pr]^.Flags := Ty^[Pr]^.Flags Or TF_LIB;
      { membres (Parse, ToString...) a construire a la demande }
      If (Ty^[Pr]^.Kind <> TY_STRING) And (Ty^[Pr]^.Kind <> TY_OBJECT) Then Ty^[Pr]^.State := 0;
      TypeHashAdd(Pr);
      D^.X := Pointer(Ty^[Pr]);
      D^.Y := Pr;
      M := D^.L;
      While M <> Nil Do
      Begin
        If M^.K = NK_TYPEDECL Then DeclareType(M, Ctx, Pr);
        M := M^.Nx;
      End;
      Exit;
    End;
  End;
  { classe partielle : fusion }
  Old := FindTypeIn(Ctx^.Ns, Outer, D^.N, NTP);
  If (Old > 0) And (Ty^[Old]^.Decl <> Nil) And (D^.F And MF_PARTIAL <> 0) And
     (Ty^[Old]^.Decl^.F And MF_PARTIAL <> 0) Then
  Begin
    L := Ty^[Old]^.Decl;
    If L^.L = Nil Then L^.L := D^.L
    Else
    Begin
      A := L^.L;
      While A^.Nx <> Nil Do A := A^.Nx;
      A^.Nx := D^.L;
    End;
    If L^.C = Nil Then L^.C := D^.C;
    D^.Y := Old;
    M := D^.L;
    While M <> Nil Do
    Begin
      If M^.K = NK_TYPEDECL Then DeclareType(M, Ctx, Old);
      M := M^.Nx;
    End;
    Exit;
  End;
  If Old > 0 Then
    ErrorAt(D^.Ln, D^.Cl, 101, 'L''espace de noms contient d' + #130 + 'j' + #133 + ' une d' + #130 + 'finition pour ''' + NameOf(D^.N) + '''');
  T := TypeNew(K);
  P := Ty^[T];
  P^.Name := D^.N;
  If Outer > 0 Then P^.Ns := Ty^[Outer]^.Ns Else P^.Ns := Ctx^.Ns;
  P^.Outer := Outer;
  P^.Decl := D; P^.Ctx := Ctx;
  P^.NOwnTP := NTP;
  P^.NTA := NTP + OuterTP;
  If P^.NTA > 0 Then P^.Flags := P^.Flags Or TF_GENDEF;
  If D^.F And MF_STATIC <> 0 Then P^.Flags := P^.Flags Or TF_STATIC Or TF_SEALED Or TF_ABSTRACT;
  If D^.F And MF_ABSTRACT <> 0 Then P^.Flags := P^.Flags Or TF_ABSTRACT;
  If D^.F And MF_SEALED <> 0 Then P^.Flags := P^.Flags Or TF_SEALED;
  If (D^.Op = TD_RECORD) Or (D^.Op = TD_RECSTRUCT) Then P^.Flags := P^.Flags Or TF_RECORD;
  If Ctx^.FileNo = 0 Then P^.Flags := P^.Flags Or TF_LIB;
  If D^.F And MF_REF <> 0 Then P^.Flags := P^.Flags Or TF_REFSTRUCT;
  If (K = TY_STRUCT) Or (K = TY_ENUM) Then P^.Flags := P^.Flags Or TF_SEALED;
  If K = TY_DELEGATE Then P^.Flags := P^.Flags Or TF_SEALED;
  D^.Y := T;
  TypeHashAdd(T);
  M := D^.L;
  While M <> Nil Do
  Begin
    If M^.K = NK_TYPEDECL Then DeclareType(M, Ctx, T);
    M := M^.Nx;
  End;
End;

Procedure DeclareUnit(U : PNode);
Var C : PCtx;
Begin
  C := NewCtx(0, Nil, U^.Y);
  CtxRoot[U^.Y] := C;
  DeclareMembers(U^.L, C, 0);
End;

{ type de bibliotheque par nom complet (System.Collections.Generic.List, arite) }
Function LibType(Const Ns, Nm : String; Arity : LongInt) : LongInt;
Begin
  LibType := FindTypeIn(NameId(Ns), 0, NameId(Nm), Arity);
End;

{ ==================================================================== }
{ Partie 6 - Resolution des types et construction des membres          }
{ ==================================================================== }

Var
  DataB : TBuf;            { donnees initialisees (objet 2) }
  BssSize : LongInt;       { donnees a zero, apres DataB }
  CurTypeCtx : LongInt;    { type courant pour la resolution des noms de types }
  DecimalWarned : Boolean;

Function BssAlloc(Size, Align : LongInt) : LongInt;
Begin
  If Align < 1 Then Align := 1;
  If Align > 8 Then Align := 8;
  BssSize := (BssSize + Align - 1) And Not (Align - 1);
  BssAlloc := BssSize;
  BssSize := BssSize + Size;
End;

Function NewEnv(N : LongInt; Parent : PTEnv) : PTEnv;
Var E : PTEnv;
Begin
  New(E);
  E^.N := N; E^.Parent := Parent;
  GetMem(E^.Names, N * 4 + 4);
  GetMem(E^.Types, N * 4 + 4);
  NewEnv := E;
End;

Function EnvLookup(E : PTEnv; Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  EnvLookup := 0;
  While E <> Nil Do
  Begin
    For I := 0 To E^.N - 1 Do
      If E^.Names^[I] = Name Then Begin EnvLookup := E^.Types^[I]; Exit; End;
    E := E^.Parent;
  End;
End;

{ noms des parametres de type effectifs d'un type (englobants d'abord) }
Procedure TypeParamNames(T : LongInt; Var Names : Array Of LongInt; Var N : LongInt);
Var D, P : PNode; Def : LongInt;
Begin
  Def := T;
  If Ty^[T]^.GenDef > 0 Then Def := Ty^[T]^.GenDef;
  If Ty^[Def]^.Outer > 0 Then TypeParamNames(Ty^[Def]^.Outer, Names, N);
  D := Ty^[Def]^.Decl;
  If D = Nil Then Exit;
  P := D^.B;
  While P <> Nil Do
  Begin
    If N <= High(Names) Then Names[N] := P^.N;
    Inc(N);
    P := P^.Nx;
  End;
End;

{ environnement des parametres de type d'un type (instancie) }
Function TypeEnv(T : LongInt) : PTEnv;
Var Nm : Array[0..31] Of LongInt; N, I : LongInt; E : PTEnv;
Begin
  TypeEnv := Nil;
  If (T <= 0) Or (Ty^[T]^.NTA = 0) Or (Ty^[T]^.TA = Nil) Then Exit;
  N := 0;
  TypeParamNames(T, Nm, N);
  If N > Ty^[T]^.NTA Then N := Ty^[T]^.NTA;
  E := NewEnv(N, Nil);
  For I := 0 To N - 1 Do
  Begin
    E^.Names^[I] := Nm[I];
    E^.Types^[I] := Ty^[T]^.TA^[I];
  End;
  TypeEnv := E;
End;

Procedure EnsureType(T, Level : LongInt); Forward;
Function ResolveType(N : PNode; Ctx : PCtx; Env : PTEnv) : LongInt; Forward;

{ type imbrique Name dans T (ou ses bases) }
Function FindNested(T, Name, Arity : LongInt) : LongInt;
Var Def, R, B, I, NA : LongInt; Args : Array[0..31] Of LongInt;
Begin
  FindNested := 0;
  While T > 0 Do
  Begin
    Def := T;
    If Ty^[T]^.GenDef > 0 Then Def := Ty^[T]^.GenDef;
    R := FindTypeIn(0, Def, Name, Arity);
    If R > 0 Then
    Begin
      If (Ty^[R]^.NTA > 0) And (Arity = 0) And (Ty^[T]^.NTA > 0) And (Ty^[T]^.TA <> Nil) Then
      Begin
        { imbrique non generique d'un type generique instancie }
        NA := Ty^[T]^.NTA;
        For I := 0 To NA - 1 Do Args[I] := Ty^[T]^.TA^[I];
        R := Instantiate(R, NA, PLongArr(@Args));
      End;
      FindNested := R;
      Exit;
    End;
    If (Ty^[T]^.Kind = TY_CLASS) Or (Ty^[T]^.Kind = TY_STRUCT) Then
    Begin
      EnsureType(T, 2);
      B := Ty^[T]^.Base;
      If B = T Then Break;
      T := B;
    End
    Else Break;
  End;
End;

{ recherche d'un nom de type simple dans le contexte }
Function LookupType(Name, Arity : LongInt; Ctx : PCtx; Env : PTEnv; Var IsGenOuter : Boolean) : LongInt;
Var R, T : LongInt; C : PCtx; U : PNode; Found : LongInt;
Begin
  LookupType := 0;
  IsGenOuter := False;
  If Arity = 0 Then
  Begin
    R := EnvLookup(Env, Name);
    If R > 0 Then Begin LookupType := R; Exit; End;
  End;
  { types imbriques du type courant et des types englobants }
  T := CurTypeCtx;
  While T > 0 Do
  Begin
    R := FindNested(T, Name, Arity);
    If R > 0 Then Begin LookupType := R; IsGenOuter := True; Exit; End;
    If (Ty^[T]^.Decl <> Nil) And (Ty^[T]^.Decl^.N = Name) And (Arity = Ty^[T]^.NOwnTP) And (Arity = 0) Then
    Begin
      LookupType := T; Exit;
    End;
    T := Ty^[T]^.Outer;
  End;
  C := Ctx;
  While C <> Nil Do
  Begin
    R := FindTypeIn(C^.Ns, 0, Name, Arity);
    If R > 0 Then Begin LookupType := R; Exit; End;
    { alias et using de ce niveau }
    U := C^.Usings;
    Found := 0;
    While U <> Nil Do
    Begin
      If (U^.Op = 2) And (U^.IV = Name) And (Arity = 0) Then
      Begin
        LookupType := ResolveType(U^.T, C^.Parent, Nil);
        Exit;
      End;
      If U^.Op = 0 Then
      Begin
        R := FindTypeIn(U^.N, 0, Name, Arity);
        If (R > 0) And (Found = 0) Then Found := R;
      End;
      U := U^.D;
    End;
    If Found > 0 Then Begin LookupType := Found; Exit; End;
    C := C^.Parent;
  End;
  { using implicites }
  U := ImplicitUsings;
  While U <> Nil Do
  Begin
    R := FindTypeIn(U^.N, 0, Name, Arity);
    If R > 0 Then Begin LookupType := R; Exit; End;
    U := U^.D;
  End;
  { classe globale (Zero C#) : types imbriques }
  If (TGlobal > 0) And (CurTypeCtx <> TGlobal) Then
  Begin
    R := FindTypeIn(0, TGlobal, Name, Arity);
    If R > 0 Then Begin LookupType := R; Exit; End;
  End;
End;

Var
  TupleArity : LongInt;

Function ResolveType(N : PNode; Ctx : PCtx; Env : PTEnv) : LongInt;
Var T, Q, Ar, I, R : LongInt; A : PNode; Args : Array[0..31] Of LongInt;
    IsOuter : Boolean; S : String;
Begin
  ResolveType := TError;
  If N = Nil Then Exit;
  Case N^.Op Of
    TS_PRED :
      Begin
        If (N^.IV = KW_DECIMAL) And Not DecimalWarned Then
        Begin
          WarnAt(1, N^.Ln, N^.Cl, 9002, 'decimal est calcul' + #130 + ' en double par Zero C#');
          DecimalWarned := True;
        End;
        ResolveType := PredefType(N^.IV);
      End;
    TS_ARRAY :
      Begin
        T := ResolveType(N^.A, Ctx, Env);
        ResolveType := ArrayOf(T, N^.IV);
      End;
    TS_NULL :
      Begin
        T := ResolveType(N^.A, Ctx, Env);
        If IsValueType(T) Then ResolveType := NullableOf(T) Else ResolveType := T;
      End;
    TS_PTR :
      Begin
        ErrorAt(N^.Ln, N^.Cl, 214, 'Les pointeurs ne sont pas pris en charge par Zero C#');
      End;
    TS_TUPLE :
      Begin
        Ar := ListLen(N^.L);
        If (Ar > 7) Or (TValueTupleDefs = 0) Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 9005, 'Tuple trop grand');
          Exit;
        End;
        A := N^.L; I := 0;
        While A <> Nil Do Begin Args[I] := ResolveType(A, Ctx, Env); Inc(I); A := A^.Nx; End;
        Q := FindTypeIn(N_SYSTEM, 0, NameId('ValueTuple'), Ar);
        If Q = 0 Then Exit;
        R := Instantiate(Q, Ar, PLongArr(@Args));
        If (Ty^[R]^.TupNames = Nil) Or (Ty^[R]^.TupNames^.F = 1) Then
        Begin
          A := N^.L;
          While (A <> Nil) And (A^.Y = 0) Do A := A^.Nx;
          If A <> Nil Then Ty^[R]^.TupNames := N^.L;
        End;
        ResolveType := R;
      End;
    TS_NAME :
      Begin
        Ar := ListLen(N^.L);
        If N^.A <> Nil Then
        Begin
          { qualifie : A.B }
          S := '';
          A := N^.A;
          { espace de noms ? }
          T := 0;
          If (A^.Op = TS_NAME) And (A^.L = Nil) Then
          Begin
            { construire le nom pointe de la gauche }
            S := NameOf(A^.N);
            Q := 0;
            A := A^.A;
            While (A <> Nil) And (A^.Op = TS_NAME) And (A^.L = Nil) Do
            Begin
              S := NameOf(A^.N) + '.' + S;
              A := A^.A;
            End;
            If (A = Nil) And NsExists(NameId(S)) Then
            Begin
              T := FindTypeIn(NameId(S), 0, N^.N, Ar);
              If T = 0 Then
              Begin
                ErrorAt(N^.Ln, N^.Cl, 234, 'Le type ou le nom d''espace de noms ''' + NameOf(N^.N) +
                  ''' n''existe pas dans l''espace de noms ''' + S + '''');
                Exit;
              End;
            End;
          End;
          If T = 0 Then
          Begin
            Q := ResolveType(N^.A, Ctx, Env);
            If Q = TError Then Exit;
            T := FindNested(Q, N^.N, Ar);
            If T = 0 Then
            Begin
              ErrorAt(N^.Ln, N^.Cl, 426, 'Le nom de type ''' + NameOf(N^.N) + ''' n''existe pas dans le type ''' + TypeName(Q) + '''');
              Exit;
            End;
            If Ar = 0 Then Begin ResolveType := T; Exit; End;
            { generique imbrique : arguments du type englobant d'abord }
            For I := 0 To Ty^[Q]^.NTA - 1 Do Args[I] := Ty^[Q]^.TA^[I];
            R := Ty^[Q]^.NTA;
            A := N^.L;
            While A <> Nil Do Begin Args[R] := ResolveType(A, Ctx, Env); Inc(R); A := A^.Nx; End;
            If Ty^[T]^.GenDef > 0 Then T := Ty^[T]^.GenDef;
            ResolveType := Instantiate(T, R, PLongArr(@Args));
            Exit;
          End;
          { Espace.De.Noms.Type<...> }
          If Ar = 0 Then Begin ResolveType := T; Exit; End;
          R := 0;
          A := N^.L;
          While A <> Nil Do Begin Args[R] := ResolveType(A, Ctx, Env); Inc(R); A := A^.Nx; End;
          ResolveType := Instantiate(T, R, PLongArr(@Args));
        End
        Else
        Begin
          If (N^.N = N_DYNAMIC) And (Ar = 0) Then Begin ResolveType := TObject; Exit; End;
          T := LookupType(N^.N, Ar, Ctx, Env, IsOuter);
          If T = 0 Then
          Begin
            If (N^.N = N_NINT) Or (N^.N = N_NUINT) Then Begin ResolveType := TInt; Exit; End;
            ErrorAt(N^.Ln, N^.Cl, 246, 'Le type ou le nom d''espace de noms ''' + NameOf(N^.N) +
              ''' est introuvable (une directive using ou une r' + #130 + 'f' + #130 + 'rence manque-t-elle ?)');
            Exit;
          End;
          If Ar = 0 Then
          Begin
            If (Ty^[T]^.Flags And TF_GENDEF <> 0) And (Ty^[T]^.NOwnTP = 0) And (CurTypeCtx > 0) Then
            Begin
              { type imbrique non generique d'un generique : instancie avec les arguments du type courant }
              Q := CurTypeCtx;
              While (Q > 0) And (Ty^[Q]^.TA = Nil) Do Q := Ty^[Q]^.Outer;
              If Q > 0 Then
              Begin
                For I := 0 To Ty^[T]^.NTA - 1 Do Args[I] := Ty^[Q]^.TA^[I];
                T := Instantiate(T, Ty^[T]^.NTA, PLongArr(@Args));
              End;
            End;
            ResolveType := T;
            Exit;
          End;
          { generique : arguments du type englobant (si imbrique) puis propres }
          R := 0;
          If (Ty^[T]^.Outer > 0) And (Ty^[T]^.NTA > Ar) Then
          Begin
            Q := CurTypeCtx;
            While (Q > 0) And (Ty^[Q]^.TA = Nil) Do Q := Ty^[Q]^.Outer;
            If Q > 0 Then
              For I := 0 To Ty^[T]^.NTA - Ar - 1 Do Begin Args[R] := Ty^[Q]^.TA^[I]; Inc(R); End;
          End;
          A := N^.L;
          While A <> Nil Do
          Begin
            If A^.Op = 0 Then Args[R] := TError Else Args[R] := ResolveType(A, Ctx, Env);
            Inc(R);
            A := A^.Nx;
          End;
          If R <> Ty^[T]^.NTA Then
          Begin
            ErrorAt(N^.Ln, N^.Cl, 305, 'Le type g' + #130 + 'n' + #130 + 'rique ''' + NameOf(N^.N) + ''' exige ' + IStr(Ty^[T]^.NTA) + ' arguments de type');
            Exit;
          End;
          ResolveType := Instantiate(T, R, PLongArr(@Args));
        End;
      End;
  End;
End;

{ ---------------- substitution des parametres de type ---------------- }

Function SubstType(T : LongInt; E : PTEnv) : LongInt;
Var P : PType; I, R : LongInt; Args : Array[0..31] Of LongInt; Ch : Boolean;
Begin
  SubstType := T;
  If (T <= 0) Or (E = Nil) Then Exit;
  P := Ty^[T];
  If P^.Kind = TY_TPARAM Then
  Begin
    R := EnvLookup(E, -T);
    If R > 0 Then SubstType := R;
    Exit;
  End;
  If P^.Flags And TF_HASTP = 0 Then Exit;
  If P^.Kind = TY_ARRAY Then
  Begin
    SubstType := ArrayOf(SubstType(P^.Elem, E), P^.Rank);
    Exit;
  End;
  If (P^.GenDef > 0) And (P^.TA <> Nil) Then
  Begin
    Ch := False;
    For I := 0 To P^.NTA - 1 Do
    Begin
      Args[I] := SubstType(P^.TA^[I], E);
      If Args[I] <> P^.TA^[I] Then Ch := True;
    End;
    If Ch Then SubstType := Instantiate(P^.GenDef, P^.NTA, PLongArr(@Args));
  End;
End;

{ ---------------- membres ---------------- }

Function NewMember(Kind, Name, Owner : LongInt) : PMember;
Var M : PMember;
Begin
  New(M);
  FillChar(M^, SizeOf(TMember), 0);
  M^.Kind := Kind; M^.Name := Name; M^.Owner := Owner;
  M^.VSlot := -1; M^.ISlot := -1;
  NewMember := M;
End;

Procedure AddMember(T : LongInt; M : PMember);
Begin
  If Ty^[T]^.Mem = Nil Then Ty^[T]^.Mem := M Else Ty^[T]^.MemTail^.Next := M;
  Ty^[T]^.MemTail := M;
End;

Function HasAttr(At : PNode; Const Nm : String) : PNode;
Var S : String;
Begin
  HasAttr := Nil;
  While At <> Nil Do
  Begin
    S := NameOf(At^.N);
    If (S = Nm) Or (S = Nm + 'Attribute') Then Begin HasAttr := At; Exit; End;
    At := At^.Nx;
  End;
End;

{ parametres d'une methode }
Procedure BuildParams(M : PMember; L : PNode; Ctx : PCtx; Env : PTEnv);
Var N, I : LongInt; P : PNode;
Begin
  N := ListLen(L);
  M^.NP := N;
  If N > 0 Then GetMem(M^.P, N * SizeOf(TParamRec)) Else M^.P := Nil;
  P := L; I := 0;
  While P <> Nil Do
  Begin
    M^.P^[I].Name := P^.N;
    M^.P^[I].Mode := P^.Op;
    M^.P^[I].Def := P^.A;
    If P^.T <> Nil Then M^.P^[I].Ty := ResolveType(P^.T, Ctx, Env)
    Else M^.P^[I].Ty := TError;
    If (I = 0) And (P^.F And 1 <> 0) Then M^.IsExt := True;
    If (P^.Op = PM_PARAMS) And (Ty^[M^.P^[I].Ty]^.Kind <> TY_ARRAY) Then
      ErrorAt(P^.Ln, P^.Cl, 225, 'Le param' + #138 + 'tre params doit ' + #136 + 'tre un tableau');
    Inc(I);
    P := P^.Nx;
  End;
End;

{ parametres de type d'une methode generique : marques TY_TPARAM }
Function MethodTypeParams(M : PMember; TP : PNode; Env : PTEnv) : PTEnv;
Var N, I, T : LongInt; E : PTEnv; P : PNode;
Begin
  N := ListLen(TP);
  M^.NTP := N;
  M^.TPNode := TP;
  If N = 0 Then Begin MethodTypeParams := Env; Exit; End;
  E := NewEnv(N, Env);
  P := TP;
  For I := 0 To N - 1 Do
  Begin
    T := TypeNew(TY_TPARAM);
    Ty^[T]^.Name := P^.N;
    Ty^[T]^.Elem := I;
    Ty^[T]^.Flags := TF_HASTP;
    Ty^[T]^.State := 5;
    If I = 0 Then M^.TPBase := T;
    E^.Names^[I] := P^.N;
    E^.Types^[I] := T;
    P := P^.Nx;
  End;
  MethodTypeParams := E;
End;

Function OpMethodName(Op : LongInt; IV : Int64; NP : LongInt) : LongInt;
Var S : String;
Begin
  If IV = 1 Then S := 'op_Implicit'
  Else If IV = 2 Then S := 'op_Explicit'
  Else
    Case Op Of
      OP_PLUS : If NP = 1 Then S := 'op_UnaryPlus' Else S := 'op_Addition';
      OP_MINUS : If NP = 1 Then S := 'op_UnaryNegation' Else S := 'op_Subtraction';
      OP_STAR : S := 'op_Multiply';
      OP_SLASH : S := 'op_Division';
      OP_PERCENT : S := 'op_Modulus';
      OP_AMP : S := 'op_BitwiseAnd';
      OP_BAR : S := 'op_BitwiseOr';
      OP_CARET : S := 'op_ExclusiveOr';
      OP_NOT : S := 'op_LogicalNot';
      OP_TILDE : S := 'op_OnesComplement';
      OP_EQ : S := 'op_Equality';
      OP_NE : S := 'op_Inequality';
      OP_LT : S := 'op_LessThan';
      OP_GT : S := 'op_GreaterThan';
      OP_LE : S := 'op_LessThanOrEqual';
      OP_GE : S := 'op_GreaterThanOrEqual';
      OP_SHL : S := 'op_LeftShift';
      OP_SHR : S := 'op_RightShift';
      OP_INC : S := 'op_Increment';
      OP_DEC : S := 'op_Decrement';
      100 : S := 'op_True';
      101 : S := 'op_False';
    Else S := 'op_' + IStr(Op);
    End;
  OpMethodName := NameId(S);
End;

Function StrLitOfNode(N : PNode) : LongInt;
Begin
  StrLitOfNode := 0;
  If (N <> Nil) And (N^.K = NK_STR) Then StrLitOfNode := N^.N;
End;

Procedure ApplyDllImport(M : PMember; At : PNode);
Var A, Arg : PNode;
Begin
  A := HasAttr(At, 'DllImport');
  If A = Nil Then Exit;
  Arg := A^.L;
  While Arg <> Nil Do
  Begin
    If Arg^.N = 0 Then
    Begin
      If StrLitOfNode(Arg^.A) > 0 Then M^.Dll := NameId(UpStr(SLitStr(StrLitOfNode(Arg^.A))));
    End
    Else If NameOf(Arg^.N) = 'EntryPoint' Then
    Begin
      If StrLitOfNode(Arg^.A) > 0 Then M^.Entry := NameId(SLitStr(StrLitOfNode(Arg^.A)));
    End;
    Arg := Arg^.Nx;
  End;
  { l'egalite apres EntryPoint est un NK_ASSIGN dans une liste d'arguments d'attribut }
  Arg := A^.L;
  While Arg <> Nil Do
  Begin
    If (Arg^.A <> Nil) And (Arg^.A^.K = NK_ASSIGN) And (Arg^.A^.A^.K = NK_NAME) And
       (NameOf(Arg^.A^.A^.N) = 'EntryPoint') And (StrLitOfNode(Arg^.A^.B) > 0) Then
      M^.Entry := NameId(SLitStr(StrLitOfNode(Arg^.A^.B)));
    Arg := Arg^.Nx;
  End;
  If M^.Entry = 0 Then M^.Entry := M^.Name;
  If M^.Dll = 0 Then M^.Dll := NameId('DOSCALLS');
  If Opt.Platform = PL_DOS Then
    ErrorAt(A^.Ln, A^.Cl, 9021, 'DllImport n''existe pas sous MS-DOS (cible /platform:dos) : ' + NameOf(M^.Dll) + '.' + NameOf(M^.Entry));
End;

Function IntrinsicId(M : PMember) : LongInt; Forward;

Procedure BuildMethod(T : LongInt; D : PNode; Ctx : PCtx; Env : PTEnv; Flags : LongInt);
Var M : PMember; E : PTEnv;
Begin
  M := NewMember(MK_METHOD, D^.N, T);
  M^.Decl := D; M^.Ctx := Ctx;
  M^.Flags := D^.F Or Flags;
  E := MethodTypeParams(M, D^.C, Env);
  M^.Ty := ResolveType(D^.T, Ctx, E);
  BuildParams(M, D^.L, Ctx, E);
  If D^.F And MF_EXPRBODY <> 0 Then Begin M^.Body := D^.B; M^.ExprBody := True; End
  Else M^.Body := D^.A;
  If D^.D <> Nil Then M^.Iface := ResolveType(D^.D, Ctx, Env);
  If Ty^[T]^.Kind = TY_IFACE Then
  Begin
    If (M^.Flags And MF_STATIC = 0) Then
    Begin
      M^.Flags := M^.Flags Or MF_VIRTUAL;
      If M^.Body = Nil Then M^.Flags := M^.Flags Or MF_ABSTRACT;
    End;
  End;
  If D^.K = NK_OPDECL Then
  Begin
    M^.OpKind := D^.Op;
    If D^.IV <> 0 Then M^.OpKind := 1000 + D^.IV;
    M^.Name := OpMethodName(D^.Op, D^.IV, M^.NP);
    M^.Flags := M^.Flags Or MF_STATIC;
  End;
  If M^.Flags And MF_EXTERN <> 0 Then
  Begin
    ApplyDllImport(M, D^.At);
    If M^.Dll = 0 Then M^.Intr := IntrinsicId(M);
  End;
  If (M^.Flags And MF_GLOBAL <> 0) Then M^.Flags := M^.Flags Or MF_STATIC;
  AddMember(T, M);
End;

{ accesseur de propriete : get_X / set_X }
Function BuildAccessor(T : LongInt; P : PMember; A : PNode; IsSet : Boolean; Ctx : PCtx; Env : PTEnv) : PMember;
Var M : PMember; I, N : LongInt; Nm : String;
Begin
  If IsSet Then Nm := 'set_' Else Nm := 'get_';
  M := NewMember(MK_METHOD, NameId(Nm + NameOf(P^.Name)), T);
  M^.Decl := A; M^.Ctx := Ctx; M^.Prop := P;
  M^.Flags := P^.Flags;
  If (A <> Nil) And (A^.F And (MF_PRIVATE Or MF_PROTECTED Or MF_INTERNAL) <> 0) Then
    M^.Flags := (M^.Flags And Not MF_PUBLIC) Or (A^.F And (MF_PRIVATE Or MF_PROTECTED Or MF_INTERNAL));
  If IsSet Then M^.Ty := TVoid Else M^.Ty := P^.Ty;
  N := P^.NP;
  If IsSet Then M^.NP := N + 1 Else M^.NP := N;
  If M^.NP > 0 Then GetMem(M^.P, M^.NP * SizeOf(TParamRec));
  For I := 0 To N - 1 Do M^.P^[I] := P^.P^[I];
  If IsSet Then
  Begin
    M^.P^[N].Name := N_VALUE; M^.P^[N].Ty := P^.Ty; M^.P^[N].Mode := PM_VAL; M^.P^[N].Def := Nil;
  End;
  If A <> Nil Then
  Begin
    If A^.F And MF_EXPRBODY <> 0 Then Begin M^.Body := A^.B; M^.ExprBody := True; End
    Else M^.Body := A^.A;
  End;
  M^.Iface := P^.Iface;
  AddMember(T, M);
  BuildAccessor := M;
End;

Procedure BuildProperty(T : LongInt; D : PNode; Ctx : PCtx; Env : PTEnv; Flags : LongInt);
Var P, F : PMember; IsAuto : Boolean;
Begin
  P := NewMember(MK_PROP, D^.N, T);
  P^.Decl := D; P^.Ctx := Ctx;
  P^.Flags := D^.F Or Flags;
  If (P^.Flags And MF_GLOBAL <> 0) Then P^.Flags := P^.Flags Or MF_STATIC;
  P^.Ty := ResolveType(D^.T, Ctx, Env);
  BuildParams(P, D^.L, Ctx, Env);
  If D^.D <> Nil Then P^.Iface := ResolveType(D^.D, Ctx, Env);
  If Ty^[T]^.Kind = TY_IFACE Then
  Begin
    If (P^.Flags And MF_STATIC = 0) Then
    Begin
      P^.Flags := P^.Flags Or MF_VIRTUAL;
      If ((D^.A = Nil) Or ((D^.A^.A = Nil) And (D^.A^.B = Nil))) And
         ((D^.B = Nil) Or ((D^.B^.A = Nil) And (D^.B^.B = Nil))) Then P^.Flags := P^.Flags Or MF_ABSTRACT;
    End;
  End;
  AddMember(T, P);
  { propriete automatique : aucun corps, ni abstraite, ni d'interface, ni extern }
  IsAuto := (Ty^[T]^.Kind <> TY_IFACE) And (P^.Flags And (MF_ABSTRACT Or MF_EXTERN) = 0) And (D^.Op <> 2) And
    ((D^.A = Nil) Or ((D^.A^.A = Nil) And (D^.A^.B = Nil))) And
    ((D^.B = Nil) Or ((D^.B^.A = Nil) And (D^.B^.B = Nil))) And ((D^.A <> Nil) Or (D^.B <> Nil));
  If IsAuto Then
  Begin
    F := NewMember(MK_FIELD, NameId('<' + NameOf(D^.N) + '>k__BackingField'), T);
    F^.Ty := P^.Ty; F^.Flags := P^.Flags And MF_STATIC; F^.Init := D^.C; F^.Ctx := Ctx;
    F^.Decl := D;
    If D^.B = Nil Then F^.Flags := F^.Flags Or MF_READONLY;
    AddMember(T, F);
    P^.Field := F;
    P^.AutoProp := True;
  End
  Else If D^.C <> Nil Then
    ErrorAt(D^.Ln, D^.Cl, 8050, 'Seules les propri' + #130 + 't' + #130 + 's automatiques peuvent avoir des initialiseurs');
  If D^.A <> Nil Then
  Begin
    P^.Getter := BuildAccessor(T, P, D^.A, False, Ctx, Env);
    P^.Getter^.AutoProp := IsAuto; P^.Getter^.Field := P^.Field;
  End;
  If D^.B <> Nil Then
  Begin
    P^.Setter := BuildAccessor(T, P, D^.B, True, Ctx, Env);
    P^.Setter^.AutoProp := IsAuto; P^.Setter^.Field := P^.Field;
    If D^.B^.Op = 3 Then P^.Setter^.Flags := P^.Setter^.Flags Or MF_REQUIRED;  { init }
  End
  Else If IsAuto Then
  Begin
    { propriete en lecture seule : affectable dans le constructeur par le champ }
  End;
End;

Procedure BuildEvent(T : LongInt; D : PNode; Ctx : PCtx; Env : PTEnv);
Var E, F, A : PMember; V : PNode; EvTy : LongInt;
Begin
  EvTy := ResolveType(D^.T, Ctx, Env);
  If D^.L <> Nil Then
  Begin
    V := D^.L;
    While V <> Nil Do
    Begin
      E := NewMember(MK_EVENT, V^.N, T);
      E^.Decl := D; E^.Ctx := Ctx; E^.Flags := D^.F; E^.Ty := EvTy;
      F := NewMember(MK_FIELD, V^.N, T);
      F^.Ty := EvTy; F^.Flags := D^.F And MF_STATIC; F^.Init := V^.A; F^.Ctx := Ctx;
      F^.Decl := V;
      E^.Field := F;
      AddMember(T, F);
      AddMember(T, E);
      V := V^.Nx;
    End;
  End
  Else
  Begin
    E := NewMember(MK_EVENT, D^.N, T);
    E^.Decl := D; E^.Ctx := Ctx; E^.Flags := D^.F; E^.Ty := EvTy;
    AddMember(T, E);
    If D^.A <> Nil Then
    Begin
      A := NewMember(MK_METHOD, NameId('add_' + NameOf(D^.N)), T);
      A^.Decl := D^.A; A^.Ctx := Ctx; A^.Flags := D^.F; A^.Ty := TVoid; A^.Body := D^.A^.A;
      A^.NP := 1; GetMem(A^.P, SizeOf(TParamRec));
      A^.P^[0].Name := N_VALUE; A^.P^[0].Ty := EvTy; A^.P^[0].Mode := 0; A^.P^[0].Def := Nil;
      AddMember(T, A);
      E^.Getter := A;
    End;
    If D^.B <> Nil Then
    Begin
      A := NewMember(MK_METHOD, NameId('remove_' + NameOf(D^.N)), T);
      A^.Decl := D^.B; A^.Ctx := Ctx; A^.Flags := D^.F; A^.Ty := TVoid; A^.Body := D^.B^.A;
      A^.NP := 1; GetMem(A^.P, SizeOf(TParamRec));
      A^.P^[0].Name := N_VALUE; A^.P^[0].Ty := EvTy; A^.P^[0].Mode := 0; A^.P^[0].Def := Nil;
      AddMember(T, A);
      E^.Setter := A;
    End;
  End;
End;

Procedure BuildMembersOf(T : LongInt; L : PNode; Ctx : PCtx; Env : PTEnv);
Var D, V : PNode; M : PMember; Fl : LongInt; C : PCtx;
Begin
  D := L;
  While D <> Nil Do
  Begin
    C := Ctx;
    If (T = TGlobal) And (D^.X <> Nil) Then C := PCtx(D^.X);
    Case D^.K Of
      NK_FIELD :
        Begin
          V := D^.L;
          While V <> Nil Do
          Begin
            If D^.F And MF_CONST <> 0 Then M := NewMember(MK_CONST, V^.N, T)
            Else M := NewMember(MK_FIELD, V^.N, T);
            M^.Decl := V; M^.Ctx := C; M^.Init := V^.A;
            M^.Flags := D^.F;
            If D^.F And (MF_CONST Or MF_GLOBAL) <> 0 Then M^.Flags := M^.Flags Or MF_STATIC;
            If (D^.T^.Op = TS_NAME) And (D^.T^.N = N_VAR) And (D^.T^.A = Nil) And
               (FindTypeIn(0, 0, N_VAR, 0) = 0) Then
            Begin
              { var global : type deduit de l'initialiseur (plus tard) }
              M^.Ty := 0;
              If V^.A = Nil Then
                ErrorAt(V^.Ln, V^.Cl, 818, 'Les variables implicitement typ' + #130 + 'es doivent ' + #136 + 'tre initialis' + #130 + 'es');
            End
            Else M^.Ty := ResolveType(D^.T, C, Env);
            AddMember(T, M);
            V := V^.Nx;
          End;
        End;
      NK_METHOD : BuildMethod(T, D, C, Env, 0);
      NK_OPDECL : BuildMethod(T, D, C, Env, 0);
      NK_PROP : BuildProperty(T, D, C, Env, 0);
      NK_EVENT : BuildEvent(T, D, C, Env);
      NK_CTOR :
        Begin
          If D^.F And MF_STATIC <> 0 Then
          Begin
            M := NewMember(MK_METHOD, N_CCTOR, T);
            Ty^[T]^.Flags := Ty^[T]^.Flags Or TF_EXPLCCTOR Or TF_HASCCTOR;
          End
          Else M := NewMember(MK_CTOR, N_CTOR, T);
          M^.Decl := D; M^.Ctx := C; M^.Flags := D^.F; M^.Ty := TVoid;
          BuildParams(M, D^.L, C, Env);
          If D^.F And MF_EXPRBODY <> 0 Then Begin M^.Body := D^.B; M^.ExprBody := True; End
          Else M^.Body := D^.A;
          M^.CtorInit := D^.B;
          If D^.F And MF_EXPRBODY <> 0 Then M^.CtorInit := Nil;
          AddMember(T, M);
        End;
      NK_DTOR : ;
      NK_ENUMMEM :
        Begin
          M := NewMember(MK_CONST, D^.N, T);
          M^.Decl := D; M^.Ctx := C; M^.Init := D^.A; M^.Ty := T;
          M^.Flags := MF_PUBLIC Or MF_STATIC;
          AddMember(T, M);
        End;
    End;
    D := D^.Nx;
  End;
End;

{ ---------------- en-tete : base et interfaces ---------------- }

Procedure AddIface(T, I : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Ty^[T]^.NIf - 1 Do If Ty^[T]^.Ifs^[K] = I Then Exit;
  Grow(Pointer(Ty^[T]^.Ifs), Ty^[T]^.IfCap, Ty^[T]^.NIf + 1, 4);
  Ty^[T]^.Ifs^[Ty^[T]^.NIf] := I;
  Inc(Ty^[T]^.NIf);
End;

Procedure BuildHeader(T : LongInt);
Var P : PType; D, B : PNode; Env : PTEnv; BT, K, Save : LongInt;
Begin
  P := Ty^[T];
  D := P^.Decl;
  Save := CurTypeCtx;
  CurTypeCtx := T;
  Env := TypeEnv(T);
  Case P^.Kind Of
    TY_CLASS : If T <> TObject Then P^.Base := TObject;
    TY_STRING : P^.Base := TObject;
    TY_STRUCT, TY_BOOL..TY_DOUBLE : P^.Base := TValueType;
    TY_ENUM : P^.Base := TEnumBase;
    TY_DELEGATE : P^.Base := TDelegate;
    TY_ARRAY : P^.Base := TArrayBase;
  End;
  If (D <> Nil) And (D^.K = NK_TYPEDECL) Then
  Begin
    B := D^.C;
    If P^.Kind = TY_ENUM Then
    Begin
      If D^.T <> Nil Then P^.Elem := ResolveType(D^.T, P^.Ctx, Env) Else P^.Elem := TInt;
    End
    Else
      While B <> Nil Do
      Begin
        BT := ResolveType(B, P^.Ctx, Env);
        If BT <> TError Then
        Begin
          EnsureType(BT, 2);
          If Ty^[BT]^.Kind = TY_IFACE Then
          Begin
            AddIface(T, BT);
            For K := 0 To Ty^[BT]^.NIf - 1 Do AddIface(T, Ty^[BT]^.Ifs^[K]);
          End
          Else If (P^.Kind = TY_CLASS) And ((Ty^[BT]^.Kind = TY_CLASS) Or (BT = TObject)) Then
          Begin
            If Ty^[BT]^.Flags And TF_SEALED <> 0 Then
              ErrorAt(B^.Ln, B^.Cl, 509, '''' + TypeName(T) + ''' : impossible de d' + #130 + 'river du type sealed ''' + TypeName(BT) + '''');
            P^.Base := BT;
          End
          Else ErrorAt(B^.Ln, B^.Cl, 527, 'Le type ''' + TypeName(BT) + ''' n''est pas une interface');
        End;
        B := B^.Nx;
      End;
  End;
  If (P^.Base > 0) And (P^.Base <> T) Then
  Begin
    EnsureType(P^.Base, 2);
    For K := 0 To Ty^[P^.Base]^.NIf - 1 Do AddIface(T, Ty^[P^.Base]^.Ifs^[K]);
  End;
  CurTypeCtx := Save;
End;

{ ---------------- membres d'un type ---------------- }

Procedure BuildMembers(T : LongInt);
Var P : PType; D : PNode; Env : PTEnv; M : PMember; Save : LongInt; A : PNode; I : LongInt;
Begin
  P := Ty^[T];
  D := P^.Decl;
  If D = Nil Then Exit;
  Save := CurTypeCtx;
  CurTypeCtx := T;
  Env := TypeEnv(T);
  If D^.K = NK_TYPEDECL Then
  Begin
    If HasAttr(D^.At, 'Flags') <> Nil Then P^.Flags := P^.Flags Or TF_FLAGS;
    If P^.Kind = TY_DELEGATE Then
    Begin
      M := NewMember(MK_METHOD, N_INVOKE, T);
      M^.Decl := D; M^.Ctx := P^.Ctx;
      M^.Flags := MF_PUBLIC;
      M^.Ty := ResolveType(D^.T, P^.Ctx, Env);
      BuildParams(M, D^.A, P^.Ctx, Env);
      AddMember(T, M);
    End
    Else
    Begin
      { record : proprietes du constructeur principal }
      If (D^.IV = 1) And (P^.Flags And TF_RECORD <> 0) Then
      Begin
        A := D^.A;
        While A <> Nil Do
        Begin
          M := NewMember(MK_PROP, A^.N, T);
          M^.Ty := ResolveType(A^.T, P^.Ctx, Env);
          M^.Flags := MF_PUBLIC; M^.Ctx := P^.Ctx; M^.AutoProp := True;
          AddMember(T, M);
          M^.Field := NewMember(MK_FIELD, NameId('<' + NameOf(A^.N) + '>k__BackingField'), T);
          M^.Field^.Ty := M^.Ty; M^.Field^.Ctx := P^.Ctx;
          AddMember(T, M^.Field);
          M^.Getter := BuildAccessor(T, M, Nil, False, P^.Ctx, Env);
          M^.Getter^.AutoProp := True; M^.Getter^.Field := M^.Field;
          M^.Setter := BuildAccessor(T, M, Nil, True, P^.Ctx, Env);
          M^.Setter^.AutoProp := True; M^.Setter^.Field := M^.Field;
          A := A^.Nx;
        End;
      End;
      BuildMembersOf(T, D^.L, P^.Ctx, Env);
      { constructeur principal }
      If (D^.IV = 1) Then
      Begin
        M := NewMember(MK_CTOR, N_CTOR, T);
        M^.Decl := D; M^.Ctx := P^.Ctx; M^.Flags := MF_PUBLIC; M^.Ty := TVoid;
        BuildParams(M, D^.A, P^.Ctx, Env);
        M^.CtorInit := D^.D;
        M^.Body := Nil;
        M^.Intr := -1;   { constructeur principal : affecte les proprietes }
        AddMember(T, M);
      End;
    End;
  End;
  CurTypeCtx := Save;
End;

{ ---------------- recherche des membres ---------------- }

Function TypeBase(T : LongInt) : LongInt;
Begin
  EnsureType(T, 2);
  TypeBase := Ty^[T]^.Base;
End;

Function IsSubclass(T, B : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsSubclass := False;
  K := 0;
  While (T > 0) And (K < 100) Do
  Begin
    If T = B Then Begin IsSubclass := True; Exit; End;
    EnsureType(T, 2);
    If Ty^[T]^.Base = T Then Exit;
    T := Ty^[T]^.Base;
    Inc(K);
  End;
End;

Function Implements(T, I : LongInt) : Boolean;
Var K : LongInt;
Begin
  Implements := False;
  If T = I Then Begin Implements := True; Exit; End;
  EnsureType(T, 2);
  For K := 0 To Ty^[T]^.NIf - 1 Do
    If Ty^[T]^.Ifs^[K] = I Then Begin Implements := True; Exit; End;
End;

{ ---------------- disposition ---------------- }

Function TypeSize(T : LongInt) : LongInt;
Begin
  If IsValueType(T) Then
  Begin
    EnsureType(T, 5);
    TypeSize := Ty^[T]^.Size;
  End
  Else If T = TVoid Then TypeSize := 0
  Else TypeSize := 4;
End;

Function TypeAlign(T : LongInt) : LongInt;
Begin
  If IsValueType(T) Then
  Begin
    EnsureType(T, 5);
    TypeAlign := Ty^[T]^.Align;
  End
  Else TypeAlign := 4;
End;

{ taille sur la pile (multiple de 4) }
Function StackSize(T : LongInt) : LongInt;
Begin
  StackSize := (TypeSize(T) + 3) And Not 3;
End;

Procedure BuildLayout(T : LongInt);
Var P : PType; M : PMember; Ofs, A, S, MaxA : LongInt;
Begin
  P := Ty^[T];
  If P^.Kind In [TY_BOOL..TY_DOUBLE] Then
  Begin
    { type predefini (taille fixe) : champs statiques de sa structure (double.NaN...) }
    M := P^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Kind = MK_FIELD) And (M^.Ty > 0) And (M^.Flags And MF_STATIC <> 0) Then
        M^.Ofs := BssAlloc(TypeSize(M^.Ty), TypeAlign(M^.Ty));
      M := M^.Next;
    End;
    Exit;
  End;
  Case P^.Kind Of
    TY_ENUM :
      Begin
        If P^.Elem = 0 Then P^.Elem := TInt;
        P^.Size := Ty^[P^.Elem]^.Size;
        P^.Align := Ty^[P^.Elem]^.Align;
      End;
    TY_STRUCT, TY_CLASS, TY_DELEGATE, TY_STRING, TY_OBJECT, TY_IFACE :
      Begin
        If P^.Kind = TY_STRUCT Then Begin Ofs := 0; MaxA := 1; End
        Else If (P^.Base > 0) And (P^.Base <> T) Then
        Begin
          EnsureType(P^.Base, 5);
          Ofs := Ty^[P^.Base]^.Size; MaxA := 4;
        End
        Else Begin Ofs := 4; MaxA := 4; End;
        If T = TString Then Ofs := 8;
        M := P^.Mem;
        While M <> Nil Do
        Begin
          If (M^.Kind = MK_FIELD) And (M^.Ty > 0) Then
          Begin
            S := TypeSize(M^.Ty);
            A := TypeAlign(M^.Ty);
            If M^.Flags And MF_STATIC <> 0 Then
              M^.Ofs := BssAlloc(S, A)
            Else
            Begin
              If A > MaxA Then MaxA := A;
              Ofs := (Ofs + A - 1) And Not (A - 1);
              M^.Ofs := Ofs;
              Ofs := Ofs + S;
            End;
          End;
          M := M^.Next;
        End;
        If P^.Kind = TY_STRUCT Then
        Begin
          If Ofs = 0 Then Ofs := 1;
          Ofs := (Ofs + MaxA - 1) And Not (MaxA - 1);
          P^.Size := Ofs;
          P^.Align := MaxA;
        End
        Else
        Begin
          If T = TString Then P^.Size := 8
          Else P^.Size := (Ofs + 3) And Not 3;
        End;
      End;
  End;
End;

Procedure BuildVTable(T : LongInt); Forward;

Procedure EnsureType(T, Level : LongInt);
Var P : PType;
Begin
  If (T <= 0) Or (T > TyCnt) Then Exit;
  P := Ty^[T];
  If P^.State >= Level Then Exit;
  If P^.Kind In [TY_TPARAM, TY_ERROR, TY_NULL, TY_LAMBDA, TY_MGROUP, TY_VOID] Then Begin P^.State := 6; Exit; End;
  If P^.Flags And TF_HASTP <> 0 Then
  Begin
    { type ouvert (contient un parametre de type) : en-tete seulement }
    If (P^.State < 2) And (Level >= 2) Then
    Begin
      P^.State := 1;
      If P^.Decl <> Nil Then BuildHeader(T);
      P^.State := 2;
    End;
    If Level <= 2 Then Exit;
    If (P^.State < 4) And (P^.Kind <> TY_ARRAY) Then
    Begin
      P^.State := 3;
      BuildMembers(T);
      P^.State := 4;
    End;
    Exit;
  End;
  If (P^.State < 2) And (Level >= 1) Then
  Begin
    If P^.State = 1 Then Exit;   { en cours : cycle }
    P^.State := 1;
    If P^.Kind = TY_ARRAY Then P^.Base := TArrayBase
    Else BuildHeader(T);
    P^.State := 2;
  End;
  If (P^.State < 4) And (Level >= 3) Then
  Begin
    If P^.State = 3 Then Exit;
    P^.State := 3;
    If P^.Kind <> TY_ARRAY Then BuildMembers(T);
    P^.State := 4;
  End;
  If (P^.State < 5) And (Level >= 5) Then
  Begin
    P^.State := 5;
    If P^.Kind <> TY_ARRAY Then BuildLayout(T);
  End;
  If (P^.State < 6) And (Level >= 6) Then
  Begin
    P^.State := 6;
    BuildVTable(T);
  End;
End;

{ premier membre de ce nom dans T seul }
Function FindOwnMember(T, Name : LongInt) : PMember;
Var M : PMember;
Begin
  EnsureType(T, 4);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If M^.Name = Name Then Begin FindOwnMember := M; Exit; End;
    M := M^.Next;
  End;
  FindOwnMember := Nil;
End;

{ membre (non methode) de ce nom dans T et ses bases (et interfaces de base) }
Function FindMember(T, Name : LongInt) : PMember;
Var M : PMember; K, B : LongInt;
Begin
  FindMember := Nil;
  B := T; K := 0;
  While (B > 0) And (K < 64) Do
  Begin
    M := FindOwnMember(B, Name);
    If M <> Nil Then Begin FindMember := M; Exit; End;
    EnsureType(B, 2);
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base;
    Inc(K);
  End;
  If (T > 0) And (Ty^[T]^.Kind = TY_IFACE) Then
  Begin
    For K := 0 To Ty^[T]^.NIf - 1 Do
    Begin
      M := FindOwnMember(Ty^[T]^.Ifs^[K], Name);
      If M <> Nil Then Begin FindMember := M; Exit; End;
    End;
    M := FindOwnMember(TObject, Name);
    If M <> Nil Then FindMember := M;
  End;
End;

{ ---------------- tables virtuelles ---------------- }

Function SameSig(A, B : PMember) : Boolean;
Var I : LongInt;
Begin
  SameSig := False;
  If (A^.NP <> B^.NP) Or (A^.NTP <> B^.NTP) Then Exit;
  For I := 0 To A^.NP - 1 Do
  Begin
    If A^.P^[I].Mode <> B^.P^[I].Mode Then
      If Not (((A^.P^[I].Mode = PM_REF) Or (A^.P^[I].Mode = PM_OUT)) And ((B^.P^[I].Mode = PM_REF) Or (B^.P^[I].Mode = PM_OUT))) Then
        If Not ((A^.P^[I].Mode In [PM_VAL, PM_PARAMS]) And (B^.P^[I].Mode In [PM_VAL, PM_PARAMS])) Then Exit;
    If A^.P^[I].Ty <> B^.P^[I].Ty Then
    Begin
      { parametres de type de methodes generiques : meme position }
      If (Ty^[A^.P^[I].Ty]^.Kind = TY_TPARAM) And (Ty^[B^.P^[I].Ty]^.Kind = TY_TPARAM) And
         (Ty^[A^.P^[I].Ty]^.Elem = Ty^[B^.P^[I].Ty]^.Elem) Then Continue;
      Exit;
    End;
  End;
  SameSig := True;
End;

Procedure VTAdd(T : LongInt; M : PMember);
Var P : PType;
Begin
  P := Ty^[T];
  Grow(Pointer(P^.VT), P^.VTCap, P^.NVT + 1, SizeOf(PMember));
  P^.VT^[P^.NVT] := M;
  M^.VSlot := P^.NVT;
  Inc(P^.NVT);
End;

Procedure BuildVTable(T : LongInt);
Var P, BP : PType; M, B : PMember; I, Cap : LongInt; Found : Boolean;
Begin
  P := Ty^[T];
  EnsureType(T, 5);
  If P^.Kind = TY_IFACE Then
  Begin
    { numerotation des methodes de l'interface }
    I := 0;
    M := P^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Kind = MK_METHOD) And (M^.Flags And MF_STATIC = 0) Then Begin M^.ISlot := I; Inc(I); End;
      M := M^.Next;
    End;
    P^.NIMeth := I;
    Exit;
  End;
  If (P^.Base > 0) And (P^.Base <> T) Then
  Begin
    EnsureType(P^.Base, 6);
    BP := Ty^[P^.Base];
    P^.NVT := 0; P^.VTCap := 0; P^.VT := Nil;
    Cap := 0;
    Grow(Pointer(P^.VT), Cap, BP^.NVT + 8, SizeOf(PMember));
    P^.VTCap := Cap;
    For I := 0 To BP^.NVT - 1 Do P^.VT^[I] := BP^.VT^[I];
    P^.NVT := BP^.NVT;
  End;
  M := P^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_METHOD) And (M^.Flags And MF_STATIC = 0) And (M^.Iface = 0) Then
    Begin
      If M^.Flags And MF_OVERRIDE <> 0 Then
      Begin
        Found := False;
        For I := P^.NVT - 1 DownTo 0 Do
        Begin
          B := P^.VT^[I];
          If (B^.Name = M^.Name) And SameSig(B, M) Then
          Begin
            P^.VT^[I] := M;
            M^.VSlot := I;
            M^.Over := B;
            Found := True;
            If B^.Flags And MF_SEALED <> 0 Then
              ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 239, '''' + NameOf(M^.Name) + ''' : impossible de substituer le membre sealed h' + #130 + 'rit' + #130);
            Break;
          End;
        End;
        If Not Found And (M^.Decl <> Nil) Then
          ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 115, '''' + TypeName(T) + '.' + NameOf(M^.Name) +
            ''' : aucun membre appropri' + #130 + ' n''a ' + #130 + 't' + #130 + ' trouv' + #130 + ' pour la substitution');
      End
      Else If M^.Flags And (MF_VIRTUAL Or MF_ABSTRACT) <> 0 Then
      Begin
        If (M^.Flags And MF_ABSTRACT <> 0) And (P^.Flags And TF_ABSTRACT = 0) And (M^.Decl <> Nil) Then
          ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 513, '''' + NameOf(M^.Name) + ''' est abstrait mais il est contenu dans la classe non abstraite ''' + TypeName(T) + '''');
        VTAdd(T, M);
      End;
    End;
    M := M^.Next;
  End;
  { classe concrete : pas de methode abstraite restante }
  If (P^.Kind = TY_CLASS) And (P^.Flags And TF_ABSTRACT = 0) And (P^.Decl <> Nil) And (P^.Flags And TF_HASTP = 0) Then
    For I := 0 To P^.NVT - 1 Do
      If (P^.VT^[I]^.Flags And MF_ABSTRACT <> 0) Then
        ErrorAt(P^.Decl^.Ln, P^.Decl^.Cl, 534, '''' + TypeName(T) + ''' n''impl' + #130 + 'mente pas le membre abstrait h' + #130 + 'rit ''' +
          TypeName(P^.VT^[I]^.Owner) + '.' + NameOf(P^.VT^[I]^.Name) + '''');
End;

{ ==================================================================== }
{ Partie 7 - Representation intermediaire (IR), fonctions, donnees     }
{ ==================================================================== }
{ IR : machine a pile. Les valeurs de la pile d'evaluation sont des     }
{ mots de 32 bits : I4 (un mot), I8 et R8 (deux mots, mot de poids      }
{ faible a l'adresse basse), structures (N octets, N multiple de 4).    }
{ Le generateur 80386 (partie 9) traduit chaque operation ; le         }
{ generateur 8086 (partie 9 bis, /platform:dos) traduit la meme liste. }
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
  FK_METHOD = 1; FK_LAMBDA = 2; FK_LOCALFN = 3; FK_STATICTHUNK = 4;
  FK_UNBOX = 5; FK_DELINVOKE = 6; FK_CCTOR = 7; FK_ENTRY = 8; FK_IMPORT = 9;
  FK_IFACETHUNK = 10; FK_RT = 11;

Type
  TFunc = Record
    Kind, Owner : LongInt;
    M : PMember;
    NMTA : LongInt;
    MTA : PLongArr;
    Node : PNode;
    Scope : Pointer;
    DelTy, Target, Imp : LongInt;
    Code, CodeEnd : LongInt;
    Done, Queued : Boolean;
    Name : String[63];
    DispDepth : LongInt;
    ThisTy : LongInt;
    Env, Ctx : Pointer;
    OStatic : Boolean;
    OuterFn : LongInt;
    RetBuf : Boolean;
    ArgBytes : LongInt;
    Frame, RetVK, RetSize : LongInt;
    HasThis : Boolean;
    IterET : LongInt;     { lambda corps d'iterateur : type des elements }
  End;
  PFunc = ^TFunc;
  TFuncArr = Array[0..$FFFFF] Of PFunc;
  PFuncArr = ^TFuncArr;

Var
  Fn : PFuncArr;
  FnCnt, FnCap : LongInt;
  WorkPos : LongInt;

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
  FX_VT = 7;        { adresse de la table virtuelle d'un type }
  FX_TI = 8;        { adresse des informations d'un type }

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
  BufD(DataB, 0);
End;

{ ---------------- chaines constantes (objets String dans les donnees) ---------------- }

Var
  StrObjOfs : PLongArr;     { par litteral : deplacement de l'objet (ou -1) }
  StrObjCap : LongInt;

Function SameLit(A, B : LongInt) : Boolean;
Var I : LongInt;
Begin
  SameLit := False;
  If SLitLen^[A] <> SLitLen^[B] Then Exit;
  For I := 0 To SLitLen^[A] - 1 Do
    If SPool^[SLitStart^[A] + I] <> SPool^[SLitStart^[B] + I] Then Exit;
  SameLit := True;
End;

{ objet String d'un litteral : [table][longueur][UTF-16][0] }
Function StrObject(K : LongInt) : LongInt;
Var I, N, Ofs : LongInt;
Begin
  If SLitCnt + 1 > StrObjCap Then
  Begin
    I := StrObjCap;
    Grow(Pointer(StrObjOfs), StrObjCap, SLitCnt + 1, 4);
    While I < StrObjCap Do Begin StrObjOfs^[I] := -1; Inc(I); End;
  End;
  If StrObjOfs^[K] >= 0 Then Begin StrObject := StrObjOfs^[K]; Exit; End;
  { doublon d'un litteral deja place ? }
  For I := 1 To SLitCnt Do
    If (I <> K) And (I < StrObjCap) And (StrObjOfs^[I] >= 0) And SameLit(I, K) Then
    Begin
      StrObjOfs^[K] := StrObjOfs^[I];
      StrObject := StrObjOfs^[I];
      Exit;
    End;
  BufAlign(DataB, 8);
  Ofs := DataB.Len;
  DataRef(FX_VT, TString);
  N := SLitLen^[K];
  BufD(DataB, N);
  For I := 0 To N - 1 Do BufW(DataB, SPool^[SLitStart^[K] + I]);
  BufW(DataB, 0);
  StrObjOfs^[K] := Ofs;
  StrObject := Ofs;
End;

Function StrObjectOf(Const S : String) : LongInt;
Begin
  StrObjectOf := StrObject(SLitOf(S));
End;

{ ==================================================================== }
{ Partie 8 - Analyse semantique et production de l'IR                  }
{ 8a : portees, variables locales, constantes, conversions             }
{ ==================================================================== }

Const
  LK_LOCAL = 1; LK_PARAM = 2; LK_REFPARAM = 3; LK_CONST = 5;
  SC_DISP = $20000;    { bit de Y : la portee porte une fermeture }

Type
  PScope = ^TScope;
  PLocal = ^TLocal;
  TLocal = Record
    Name, Ty, Kind, Ofs : LongInt;
    Capt : Boolean;          { dans l'objet de fermeture de sa portee }
    Sc : PScope;
    CV : TConst;
    Used, Assigned, InitConst, NoWarn : Boolean;
    Ln, Cl : LongInt;
    Next : PLocal;
  End;
  TScope = Record
    Parent : PScope;
    Locs : PLocal;
    Fn : LongInt;            { fonction proprietaire }
    Disp : Boolean;
    DispTy, DispOfs, DispDepth : LongInt;
    Root : Boolean;          { portee racine d'une fonction }
    LocFns : Pointer;        { fonctions locales declarees ici }
  End;

  { cible de break / continue / goto }
  TJump = Record
    BreakL, ContL, TryLvl : LongInt;
    IsSwitch : Boolean;
    SwSect : PNode;
    SwLabels : PLongArr;
    SwSubj : PNode;
  End;

Var
  CurFn : LongInt;           { fonction en cours }
  TyEpoch : LongInt;         { change quand les types des noms peuvent changer (lambdas) }
  CurM : PMember;            { methode en cours (ou Nil) }
  CurOwner : LongInt;        { type proprietaire }
  CurEnv : PTEnv;
  CurCtx : PCtx;
  CurStatic : Boolean;
  CurRet : LongInt;          { type de retour }
  CurRetOfs : LongInt;       { variable de la valeur de retour }
  CurExitL : LongInt;
  CurScope : PScope;
  CurFrame : LongInt;        { taille du cadre (octets sous EBP) }
  CurArgBytes : LongInt;
  CurChecked : Boolean;
  CurThisOfs : LongInt;      { position de this : [EBP+8] ou [EBP+12] }
  CurThisDepth : LongInt;    { profondeur de la fermeture designee par this (lambda) }
  CurIsLambda : Boolean;
  CurIterList : LongInt;     { (inutilise : ancien iterateur par liste) }
  CurIterET : LongInt;       { corps d'iterateur (coroutine) : type des elements }
  IterNewET : LongInt;       { lambda d'iterateur en cours de creation }
  CurIterTy : LongInt;
  InferRet : Boolean;        { essai : deduire le type de retour d'une lambda }
  InferRetTy : LongInt;
  TryLvl : LongInt;          { profondeur des try englobants }
  TryOfs : Array[0..63] Of LongInt;
  TryFin : Array[0..63] Of LongInt;   { etiquette du finally (0 : aucun) }
  Jumps : Array[0..127] Of TJump;
  JumpCnt : LongInt;
  GotoLabels : PNode;        { etiquettes de la fonction }
  ClosMark : PLongArr;
  ClosCap, ClosGen : LongInt;
  NeedThisDisp : Boolean;
  LabelNames : Array[0..255] Of LongInt;
  LabelIds : Array[0..255] Of LongInt;
  LabelCnt2 : LongInt;
  ExcVar : LongInt;          { BSS : exception courante }
  HandlerTopB : LongInt;     { BSS : sommet de la chaine des gestionnaires }

Function TKd(T : LongInt) : LongInt;
Begin
  If (T > 0) And (T <= TyCnt) Then TKd := Ty^[T]^.Kind Else TKd := 0;
End;

Function MemKind(T : LongInt) : LongInt;
Begin
  If (T > 0) And (Ty^[T]^.Kind = TY_ENUM) Then
  Begin
    EnsureType(T, 5);
    T := Ty^[T]^.Elem;
  End;
  If T <= 0 Then Begin MemKind := M_I4; Exit; End;
  Case Ty^[T]^.Kind Of
    TY_BOOL, TY_BYTE : MemKind := M_U1;
    TY_SBYTE : MemKind := M_I1;
    TY_SHORT : MemKind := M_I2;
    TY_CHAR, TY_USHORT : MemKind := M_U2;
    TY_LONG, TY_ULONG : MemKind := M_I8;
    TY_FLOAT : MemKind := M_R4;
    TY_DOUBLE : MemKind := M_R8;
    TY_STRUCT : MemKind := M_ST;
  Else MemKind := M_I4;
  End;
End;

Function VKOf(T : LongInt) : LongInt;
Begin
  If (T <= 0) Or (T = TVoid) Then Begin VKOf := VK_NONE; Exit; End;
  Case MemKind(T) Of
    M_I8 : VKOf := VK_I8;
    M_R4, M_R8 : VKOf := VK_R8;
    M_ST : VKOf := VK_ST;
  Else VKOf := VK_I4;
  End;
End;

{ taille sur la pile d'evaluation }
Function VSize(T : LongInt) : LongInt;
Begin
  Case VKOf(T) Of
    VK_NONE : VSize := 0;
    VK_I8, VK_R8 : VSize := 8;
    VK_ST : VSize := StackSize(T);
  Else VSize := 4;
  End;
End;

Function UnderT(T : LongInt) : LongInt;
Begin
  If (T > 0) And (Ty^[T]^.Kind = TY_ENUM) Then Begin EnsureType(T, 5); UnderT := Ty^[T]^.Elem; End
  Else UnderT := T;
End;

{ ---------------- emission de base ---------------- }

Procedure EmLd(Ofs, T : LongInt);
Begin
  Emit(IR_LDLOC, Ofs, MemKind(T), TypeSize(T));
End;

Procedure EmSt(Ofs, T : LongInt);
Begin
  Emit(IR_STLOC, Ofs, MemKind(T), TypeSize(T));
End;

Procedure EmLdInd(Ofs, T : LongInt);
Begin
  Emit(IR_LDIND, Ofs, MemKind(T), TypeSize(T));
End;

Procedure EmStInd(Ofs, T : LongInt);
Begin
  Emit(IR_STIND, Ofs, MemKind(T), TypeSize(T));
End;

Procedure EmPop(T : LongInt);
Begin
  If VSize(T) > 0 Then Emit(IR_POP, VSize(T), 0, 0);
End;

Procedure EmDup(T : LongInt);
Begin
  If VSize(T) > 0 Then Emit(IR_DUP, VSize(T), 0, 0);
End;

{ nouvelle variable du cadre }
Function FrameAlloc(Size : LongInt) : LongInt;
Begin
  Size := (Size + 3) And Not 3;
  If Size = 0 Then Size := 4;
  CurFrame := CurFrame + Size;
  FrameAlloc := -CurFrame;
End;

Function TempOf(T : LongInt) : LongInt;
Begin
  TempOf := FrameAlloc(TypeSize(T));
End;

Procedure EmPushStr(Const S : String);
Begin
  If NoEmit = 0 Then Emit(IR_PUSHDATA, StrObjectOf(S), 0, 0);
End;

Procedure EmPushLit(K : LongInt);
Begin
  If NoEmit = 0 Then Emit(IR_PUSHDATA, StrObject(K), 0, 0);
End;

{ ---------------- portees ---------------- }

Function ScopeOpen(Node : PNode) : PScope;
Var S : PScope;
Begin
  New(S);
  FillChar(S^, SizeOf(TScope), 0);
  S^.Parent := CurScope;
  S^.Fn := CurFn;
  If CurScope <> Nil Then S^.DispDepth := CurScope^.DispDepth;
  CurScope := S;
  ScopeOpen := S;
End;

Procedure WarnUnused(S : PScope);
Var L : PLocal;
Begin
  L := S^.Locs;
  While L <> Nil Do
  Begin
    If (L^.Kind = LK_LOCAL) And Not L^.Used And Not L^.Capt And Not L^.NoWarn And (L^.Name <> NameId('_')) Then
    Begin
      If Not L^.Assigned Then
        WarnAt(3, L^.Ln, L^.Cl, 168, 'La variable ''' + NameOf(L^.Name) + ''' est d' + #130 + 'clar' + #130 + 'e, mais jamais utilis' + #130 + 'e')
      Else If L^.InitConst Then
        WarnAt(3, L^.Ln, L^.Cl, 219, 'La variable ''' + NameOf(L^.Name) + ''' est assign' + #130 + 'e, mais sa valeur n''est jamais utilis' + #130 + 'e');
    End;
    L := L^.Next;
  End;
End;

Procedure ScopeClose;
Begin
  If (NoEmit = 0) And (Suppress = 0) Then WarnUnused(CurScope);
  CurScope := CurScope^.Parent;
End;

{ fermeture : la portee recoit un objet ; Parent : fermeture englobante }
Procedure LoadDispFrom(S : PScope; TargetDepth : LongInt); Forward;

Procedure ScopeMakeDisp(S : PScope);
Var T : LongInt;
Begin
  T := TypeNew(TY_CLASS);
  Ty^[T]^.Name := NameId('<>c__DisplayClass');
  Ty^[T]^.Flags := TF_DISPLAY Or TF_SEALED;
  Ty^[T]^.Size := 4;
  Ty^[T]^.State := 6;
  S^.Disp := True;
  S^.DispTy := T;
  S^.DispOfs := FrameAlloc(4);
  If S^.Parent <> Nil Then S^.DispDepth := S^.Parent^.DispDepth + 1 Else S^.DispDepth := CurThisDepth + 1;
  { allocation : [parent][champs] }
  Emit(IR_ALLOCD, T, 0, 0);
  If S^.DispDepth > 1 Then
  Begin
    Emit(IR_DUP, 4, 0, 0);
    If S^.Parent <> Nil Then LoadDispFrom(S^.Parent, S^.DispDepth - 1)
    Else LoadDispFrom(Nil, S^.DispDepth - 1);
    Emit(IR_STIND, 0, M_I4, 4);
  End;
  Emit(IR_STLOC, S^.DispOfs, M_I4, 4);
End;

{ place un champ dans la fermeture de S }
Function DispField(S : PScope; T : LongInt) : LongInt;
Var P : PType; A, Sz : LongInt;
Begin
  P := Ty^[S^.DispTy];
  Sz := TypeSize(T); A := TypeAlign(T);
  If A < 4 Then A := 4;
  P^.Size := (P^.Size + A - 1) And Not (A - 1);
  DispField := P^.Size;
  P^.Size := P^.Size + ((Sz + 3) And Not 3);
End;

{ empile le pointeur de la fermeture de profondeur TargetDepth, vue depuis S }
Procedure LoadDispFrom(S : PScope; TargetDepth : LongInt);
Var D : LongInt;
Begin
  While (S <> Nil) And (S^.Fn = CurFn) And Not (S^.Disp And (S^.DispDepth >= TargetDepth)) Do S := S^.Parent;
  If (S <> Nil) And (S^.Fn = CurFn) And S^.Disp Then
  Begin
    Emit(IR_LDLOC, S^.DispOfs, M_I4, 4);
    D := S^.DispDepth;
  End
  Else
  Begin
    { this de la lambda : fermeture de creation }
    Emit(IR_LDLOC, CurThisOfs, M_I4, 4);
    D := CurThisDepth;
  End;
  While D > TargetDepth Do
  Begin
    Emit(IR_LDIND, 0, M_I4, 4);
    Dec(D);
  End;
End;

Function NameClosed(N : LongInt) : Boolean;
Begin
  NameClosed := (ClosMark <> Nil) And (N > 0) And (N < ClosCap) And (ClosMark^[N] = ClosGen);
End;

Function DeclareLocal(Name, T, Ln, Cl : LongInt) : PLocal;
Var L, Q : PLocal; S : PScope;
Begin
  { redeclaration dans la meme fonction }
  S := CurScope;
  While (S <> Nil) And (S^.Fn = CurFn) And (NoEmit = 0) Do
  Begin
    Q := S^.Locs;
    While Q <> Nil Do
    Begin
      If (Q^.Name = Name) And (Name <> NameId('_')) Then
      Begin
        If S = CurScope Then
          ErrorAt(Ln, Cl, 128, 'Une variable locale nomm' + #130 + 'e ''' + NameOf(Name) + ''' est d' + #130 + 'j' + #133 + ' d' + #130 + 'finie dans cette port' + #130 + 'e')
        Else
          ErrorAt(Ln, Cl, 136, 'Une variable locale nomm' + #130 + 'e ''' + NameOf(Name) + ''' ne peut pas ' + #136 + 'tre d' + #130 + 'clar' + #130 + 'e dans cette port' + #130 + 'e');
        S := Nil;
        Break;
      End;
      Q := Q^.Next;
    End;
    If S = Nil Then Break;
    S := S^.Parent;
  End;
  New(L);
  FillChar(L^, SizeOf(TLocal), 0);
  L^.Name := Name; L^.Ty := T; L^.Kind := LK_LOCAL;
  L^.Ln := Ln; L^.Cl := Cl;
  L^.Sc := CurScope;
  If NameClosed(Name) And CurScope^.Disp Then
  Begin
    L^.Capt := True;
    L^.Ofs := DispField(CurScope, T);
  End
  Else L^.Ofs := FrameAlloc(TypeSize(T));
  L^.Next := CurScope^.Locs;
  CurScope^.Locs := L;
  DeclareLocal := L;
End;

Function FindLocal(Name : LongInt) : PLocal;
Var S : PScope; L : PLocal;
Begin
  FindLocal := Nil;
  S := CurScope;
  While S <> Nil Do
  Begin
    L := S^.Locs;
    While L <> Nil Do
    Begin
      If L^.Name = Name Then Begin FindLocal := L; Exit; End;
      L := L^.Next;
    End;
    S := S^.Parent;
  End;
End;

{ adresse d'une variable capturee : pointeur de fermeture + champ }
Procedure EmCaptAddr(L : PLocal);
Begin
  LoadDispFrom(CurScope, L^.Sc^.DispDepth);
  If L^.Ofs <> 0 Then Emit(IR_ADDI, L^.Ofs, 0, 0);
End;

Procedure EmLoadLocal(L : PLocal);
Begin
  If L^.Kind = LK_CONST Then Exit;
  If L^.Capt Then
  Begin
    LoadDispFrom(CurScope, L^.Sc^.DispDepth);
    EmLdInd(L^.Ofs, L^.Ty);
  End
  Else If L^.Kind = LK_REFPARAM Then
  Begin
    Emit(IR_LDLOC, L^.Ofs, M_I4, 4);
    EmLdInd(0, L^.Ty);
  End
  Else EmLd(L^.Ofs, L^.Ty);
End;

Procedure EmAddrLocal(L : PLocal);
Begin
  If L^.Capt Then EmCaptAddr(L)
  Else If L^.Kind = LK_REFPARAM Then Emit(IR_LDLOC, L^.Ofs, M_I4, 4)
  Else Emit(IR_LDLOCA, L^.Ofs, 0, 0);
End;

{ ---------------- recherche des noms captures (pre-passe) ---------------- }

Procedure ClosMarkName(N : LongInt);
Var I : LongInt;
Begin
  If N <= 0 Then Exit;
  If N >= ClosCap Then
  Begin
    I := ClosCap;
    Grow(Pointer(ClosMark), ClosCap, N + 1024, 4);
    While I < ClosCap Do Begin ClosMark^[I] := 0; Inc(I); End;
  End;
  ClosMark^[N] := ClosGen;
End;

Procedure ClosCollect(N : PNode; InLambda : Boolean);
Var P : PNode;
Begin
  While N <> Nil Do
  Begin
    If InLambda And (N^.K = NK_NAME) Then ClosMarkName(N^.N);
    If InLambda And ((N^.K = NK_THIS) Or (N^.K = NK_BASE)) Then NeedThisDisp := True;
    If (N^.K = NK_LAMBDA) Or (N^.K = NK_LOCALFUNC) Then
    Begin
      If N^.K = NK_LOCALFUNC Then
      Begin
        P := N^.A;
        If P <> Nil Then
        Begin
          ClosCollect(P^.A, True); ClosCollect(P^.B, True);
          ClosCollect(P^.L, True);
        End;
      End
      Else
      Begin
        ClosCollect(N^.A, True); ClosCollect(N^.B, True);
        ClosCollect(N^.L, True);
      End;
      If (N^.K = NK_LAMBDA) And (N^.Op = 0) Then NeedThisDisp := True;
      If N^.K = NK_LOCALFUNC Then NeedThisDisp := True;
    End
    Else If N^.K <> NK_TYPE Then
    Begin
      ClosCollect(N^.A, InLambda); ClosCollect(N^.B, InLambda);
      ClosCollect(N^.C, InLambda); ClosCollect(N^.D, InLambda);
      ClosCollect(N^.L, InLambda);
    End;
    N := N^.Nx;
  End;
End;

{ marque les portees qui declarent un nom capture }
Procedure ClosScopes(N : PNode; Sc : PNode);
Var Own : PNode;
Begin
  While N <> Nil Do
  Begin
    Own := Sc;
    Case N^.K Of
      NK_BLOCK, NK_FOR, NK_FOREACH, NK_USINGST, NK_CATCH, NK_SECTION : Own := N;
    End;
    Case N^.K Of
      NK_VDECL, NK_DECLX, NK_PTYPE, NK_PPROP :
        If NameClosed(N^.N) And (Sc <> Nil) Then Sc^.Y := Sc^.Y Or SC_DISP;
      NK_FOREACH, NK_CATCH :
        If NameClosed(N^.N) Then N^.Y := N^.Y Or SC_DISP;
    End;
    If (N^.K <> NK_LAMBDA) And (N^.K <> NK_LOCALFUNC) And (N^.K <> NK_TYPE) Then
    Begin
      ClosScopes(N^.A, Own); ClosScopes(N^.B, Own); ClosScopes(N^.C, Own);
      ClosScopes(N^.D, Own); ClosScopes(N^.L, Own);
    End;
    N := N^.Nx;
  End;
End;

{ ---------------- constantes ---------------- }

Function ConstStr(Const C : TConst) : String;
Var S : String;
Begin
  Case C.K Of
    CK_INT : ConstStr := I64Str(C.I);
    CK_REAL : Begin Str(C.D : 0 : 6, S); ConstStr := S; End;
    CK_STR : ConstStr := SLitStr(C.S);
  Else ConstStr := 'null';
  End;
End;

Function LitConcat(A, B : LongInt) : LongInt;
Var I : LongInt;
Begin
  SCurLen := 0;
  For I := 0 To SLitLen^[A] - 1 Do
    If SCurLen < 4096 Then Begin SCur[SCurLen] := SPool^[SLitStart^[A] + I]; Inc(SCurLen); End;
  For I := 0 To SLitLen^[B] - 1 Do
    If SCurLen < 4096 Then Begin SCur[SCurLen] := SPool^[SLitStart^[B] + I]; Inc(SCurLen); End;
  LitConcat := SLitAdd;
End;

{ valeur entiere ramenee a la taille du type }
Function FitInt(V : Int64; T : LongInt) : Int64;
Begin
  T := UnderT(T);
  If T = TInt Then FitInt := LongInt(V)
  Else If T = TUInt Then FitInt := V And $FFFFFFFF
  Else If T = TShort Then FitInt := SmallInt(V)
  Else If (T = TUShort) Or (T = TChar) Then FitInt := V And $FFFF
  Else If T = TSByte Then FitInt := ShortInt(V)
  Else If (T = TByte) Or (T = TBool) Then FitInt := V And $FF
  Else FitInt := V;
End;

{ Trunc vers Int64 : le Trunc d'OS2PC ne rend que 32 bits (valeur
  indefinie au-dela) ; on decoupe en deux moities de 32 bits }
Function SafeTrunc(D : Double) : Int64;
Var Neg : Boolean; H, L : LongInt; R : Double; V : Int64;
Begin
  SafeTrunc := 0;
  If Not ((D < 9.2E18) And (D > -9.2E18)) Then Exit;
  Neg := D < 0; If Neg Then D := -D;
  H := Trunc(D / 4294967296.0);
  R := D - H * 4294967296.0;
  If R >= 2147483648.0 Then
  Begin
    L := Trunc(R - 2147483648.0);
    V := (Int64(H) Shl 32) + 2147483648 + L;
  End
  Else
  Begin
    L := Trunc(R);
    V := (Int64(H) Shl 32) + L;
  End;
  If Neg Then V := -V;
  SafeTrunc := V;
End;
{ ==================================================================== }
{ 8b : evaluation des constantes, relations entre types, conversions   }
{ ==================================================================== }

Function ResolveTypeHere(N : PNode) : LongInt;
Var S : LongInt; R : LongInt;
Begin
  S := CurTypeCtx;
  CurTypeCtx := CurOwner;
  If (CurOwner > 0) And (Ty^[CurOwner]^.Flags And TF_DISPLAY <> 0) Then CurTypeCtx := 0;
  R := ResolveType(N, CurCtx, CurEnv);
  CurTypeCtx := S;
  ResolveTypeHere := R;
End;

Function LookupTypeQuiet(N : PNode) : LongInt;
Begin
  Inc(Suppress);
  LookupTypeQuiet := ResolveTypeHere(N);
  Dec(Suppress);
End;

Function ConstOfMember(M : PMember; Var C : TConst) : Boolean; Forward;
Function NameAsType(N : PNode) : LongInt; Forward;

Function IsTrueConst(Const C : TConst) : Boolean;
Begin
  IsTrueConst := (C.K = CK_INT) And (C.I <> 0);
End;

{ type d'un litteral entier selon sa valeur et son suffixe }
Function IntLitType(V : Int64; Suf : LongInt) : LongInt;
Begin
  Case Suf Of
    1 : If (V >= 0) And (V <= $FFFFFFFF) Then IntLitType := TUInt Else IntLitType := TULong;
    2 : If V < 0 Then IntLitType := TULong Else IntLitType := TLong;
    3 : IntLitType := TULong;
  Else
    If (V >= -2147483648) And (V <= 2147483647) Then IntLitType := TInt
    Else If (V >= 0) And (V <= $FFFFFFFF) Then IntLitType := TUInt
    Else If V >= 0 Then IntLitType := TLong
    Else IntLitType := TULong;
  End;
End;

{ promotion numerique binaire }
Function NumPromote(A, B : LongInt) : LongInt;
Begin
  A := UnderT(A); B := UnderT(B);
  If (A = TDouble) Or (B = TDouble) Then NumPromote := TDouble
  Else If (A = TFloat) Or (B = TFloat) Then NumPromote := TFloat
  Else If (A = TULong) Or (B = TULong) Then NumPromote := TULong
  Else If (A = TLong) Or (B = TLong) Then NumPromote := TLong
  Else If ((A = TUInt) And ((TKd(B) In [TY_SBYTE, TY_SHORT, TY_INT]))) Or ((B = TUInt) And ((TKd(A) In [TY_SBYTE, TY_SHORT, TY_INT]))) Then NumPromote := TLong
  Else If (A = TUInt) Or (B = TUInt) Then NumPromote := TUInt
  Else NumPromote := TInt;
End;

Function EvalConst(N : PNode; Var C : TConst; Var T : LongInt) : Boolean; Forward;

{ constante entiere positive ou nulle (convertible en uint/ulong) }
Function NonNegConst(N : PNode) : Boolean;
Var C : TConst; T : LongInt;
Begin
  NonNegConst := False;
  If N = Nil Then Exit;
  If EvalConst(N, C, T) Then NonNegConst := (C.K = CK_INT) And (C.I >= 0) And IsIntegral(UnderT(T));
End;

{ promotion binaire ; uint op constante int >= 0 reste uint (C#) }
Function NumPromoteN(A, B : PNode; LT, RT : LongInt) : LongInt;
Var LU, RU : LongInt;
Begin
  LU := UnderT(LT); RU := UnderT(RT);
  If ((LU = TUInt) And (TKd(RU) In [TY_SBYTE, TY_SHORT, TY_INT]) Or
      (LU = TULong) And (TKd(RU) In [TY_SBYTE, TY_SHORT, TY_INT, TY_LONG])) And NonNegConst(B) Then RU := LU
  Else If ((RU = TUInt) And (TKd(LU) In [TY_SBYTE, TY_SHORT, TY_INT]) Or
      (RU = TULong) And (TKd(LU) In [TY_SBYTE, TY_SHORT, TY_INT, TY_LONG])) And NonNegConst(A) Then LU := RU;
  NumPromoteN := NumPromote(LU, RU);
End;

Function EvalConst(N : PNode; Var C : TConst; Var T : LongInt) : Boolean;
Var A, B : TConst; TA, TB, R, K : LongInt; L : PLocal; M : PMember; Ok : Boolean;
    X, Y : Int64; D1, D2 : Double;
Begin
  EvalConst := False;
  If N = Nil Then Exit;
  FillChar(C, SizeOf(C), 0);
  Case N^.K Of
    NK_INT :
      Begin
        C.K := CK_INT; C.I := N^.IV; T := IntLitType(N^.IV, N^.Op);
        EvalConst := True;
      End;
    NK_REAL :
      Begin
        C.K := CK_REAL; C.D := N^.FV;
        If N^.Op = 1 Then T := TFloat Else T := TDouble;
        EvalConst := True;
      End;
    NK_CHR : Begin C.K := CK_INT; C.I := N^.IV; T := TChar; EvalConst := True; End;
    NK_BOOL : Begin C.K := CK_INT; C.I := N^.IV; T := TBool; EvalConst := True; End;
    NK_STR : Begin C.K := CK_STR; C.S := N^.N; T := TString; EvalConst := True; End;
    NK_NULL : Begin C.K := CK_NULL; T := TNull; EvalConst := True; End;
    NK_NAME :
      Begin
        If N^.L <> Nil Then Exit;
        L := FindLocal(N^.N);
        If L <> Nil Then
        Begin
          If L^.Kind = LK_CONST Then Begin C := L^.CV; T := L^.Ty; L^.Used := True; EvalConst := True; End;
          Exit;
        End;
        M := Nil;
        R := CurOwner;
        While (R > 0) And (M = Nil) Do
        Begin
          M := FindMember(R, N^.N);
          If (M <> Nil) And (M^.Kind <> MK_CONST) Then Begin M := Nil; Break; End;
          R := Ty^[R]^.Outer;
        End;
        If (M = Nil) And (TGlobal > 0) And (CurOwner <> TGlobal) Then
        Begin
          M := FindOwnMember(TGlobal, N^.N);
          If (M <> Nil) And (M^.Kind <> MK_CONST) Then M := Nil;
        End;
        If (M <> Nil) And ConstOfMember(M, C) Then Begin T := M^.Ty; EvalConst := True; End;
      End;
    NK_MEMBER :
      Begin
        If (N^.Op <> 0) Or (N^.L <> Nil) Then Exit;
        R := NameAsType(N^.A);
        If R <= 0 Then Exit;
        M := FindMember(R, N^.N);
        If (M <> Nil) And (M^.Kind = MK_CONST) And ConstOfMember(M, C) Then
        Begin
          T := M^.Ty; EvalConst := True;
        End;
      End;
    NK_CHECKEDX : EvalConst := EvalConst(N^.A, C, T);
    NK_SIZEOF :
      Begin
        R := LookupTypeQuiet(N^.T);
        If IsValueType(R) Then Begin C.K := CK_INT; C.I := TypeSize(R); T := TInt; EvalConst := True; End;
      End;
    NK_NAMEOF :
      Begin
        If N^.A^.K = NK_NAME Then K := N^.A^.N
        Else If N^.A^.K = NK_MEMBER Then K := N^.A^.N
        Else If (N^.A^.K = NK_TYPEREF) And (N^.A^.T <> Nil) Then K := N^.A^.T^.N
        Else Exit;
        SCurLen := 0;
        For R := 1 To Length(NameOf(K)) Do Begin SCur[SCurLen] := Ord(NameOf(K)[R]); Inc(SCurLen); End;
        C.K := CK_STR; C.S := SLitAdd; T := TString; EvalConst := True;
      End;
    NK_DEFAULT :
      Begin
        R := LookupTypeQuiet(N^.T);
        If IsNumeric(R) Or (R = TBool) Or (Ty^[R]^.Kind = TY_ENUM) Then Begin C.K := CK_INT; T := R; EvalConst := True; End;
        If IsFloatT(R) Then C.K := CK_REAL;
      End;
    NK_COND :
      Begin
        If Not EvalConst(N^.A, A, TA) Then Exit;
        If IsTrueConst(A) Then EvalConst := EvalConst(N^.B, C, T) Else EvalConst := EvalConst(N^.C, C, T);
      End;
    NK_CAST :
      Begin
        If Not EvalConst(N^.A, A, TA) Then Exit;
        R := LookupTypeQuiet(N^.T);
        If (R = TString) And (A.K = CK_STR) Then Begin C := A; T := R; EvalConst := True; Exit; End;
        If Not (IsNumeric(UnderT(R)) Or (R = TBool)) Then Exit;
        If Not (A.K In [CK_INT, CK_REAL]) Then Exit;
        If IsFloatT(R) Then
        Begin
          C.K := CK_REAL;
          If A.K = CK_INT Then
          Begin
            If IsUnsignedT(TA) And (A.I < 0) Then C.D := A.I + 18446744073709551616.0 Else C.D := A.I;
          End
          Else C.D := A.D;
          If R = TFloat Then C.D := Single(C.D);
        End
        Else
        Begin
          C.K := CK_INT;
          If A.K = CK_REAL Then C.I := FitInt(SafeTrunc(A.D), R) Else C.I := FitInt(A.I, R);
        End;
        T := R; EvalConst := True;
      End;
    NK_UNARY :
      Begin
        If Not EvalConst(N^.A, A, TA) Then Exit;
        Case N^.Op Of
          OP_PLUS : Begin C := A; T := TA; If IsIntegral(UnderT(TA)) And (UnderT(TA) <> TLong) And (UnderT(TA) <> TULong) And (UnderT(TA) <> TUInt) Then T := TInt; EvalConst := A.K In [CK_INT, CK_REAL]; End;
          OP_MINUS :
            Begin
              If A.K = CK_REAL Then Begin C.K := CK_REAL; C.D := -A.D; T := TA; EvalConst := True; End
              Else If A.K = CK_INT Then
              Begin
                C.K := CK_INT; C.I := -A.I;
                T := NumPromote(TA, TInt);
                If (TA = TUInt) Then T := TLong;
                If (N^.A^.K = NK_INT) Then
                Begin
                  T := IntLitType(C.I, N^.A^.Op);
                  { -2147483648L, -3000000000 : long }
                  If (C.I < 0) And (T = TULong) And (N^.A^.Op <> 1) And (N^.A^.Op <> 3) Then T := TLong;
                End;
                If (N^.A^.K = NK_INT) And (N^.A^.IV = Int64($8000000000000000)) Then T := TLong;
                C.I := FitInt(C.I, T);
                EvalConst := True;
              End;
            End;
          OP_NOT : If (A.K = CK_INT) And (TA = TBool) Then Begin C.K := CK_INT; C.I := 1 - A.I; T := TBool; EvalConst := True; End;
          OP_TILDE :
            If A.K = CK_INT Then
            Begin
              C.K := CK_INT; T := NumPromote(TA, TInt);
              If Ty^[TA]^.Kind = TY_ENUM Then T := TA;
              C.I := FitInt(Not A.I, T); EvalConst := True;
            End;
        End;
      End;
    NK_BIN :
      Begin
        If Not EvalConst(N^.A, A, TA) Then Exit;
        If Not EvalConst(N^.B, B, TB) Then Exit;
        Ok := True;
        If (N^.Op = OP_PLUS) And ((A.K = CK_STR) Or (B.K = CK_STR)) Then
        Begin
          If (A.K = CK_STR) And (B.K = CK_STR) Then
          Begin
            C.K := CK_STR; C.S := LitConcat(A.S, B.S); T := TString; EvalConst := True;
          End;
          Exit;
        End;
        If (A.K = CK_STR) And (B.K = CK_STR) And (N^.Op In [OP_EQ, OP_NE]) Then
        Begin
          C.K := CK_INT; T := TBool;
          C.I := Ord(SLitStr(A.S) = SLitStr(B.S));
          If N^.Op = OP_NE Then C.I := 1 - C.I;
          EvalConst := True; Exit;
        End;
        If Not (A.K In [CK_INT, CK_REAL]) Or Not (B.K In [CK_INT, CK_REAL]) Then Exit;
        If (TA = TBool) Or (TB = TBool) Then
        Begin
          If (TA <> TBool) Or (TB <> TBool) Then Exit;
          C.K := CK_INT; T := TBool;
          Case N^.Op Of
            OP_ANDAND, OP_AMP : C.I := A.I And B.I;
            OP_OROR, OP_BAR : C.I := A.I Or B.I;
            OP_CARET : C.I := A.I Xor B.I;
            OP_EQ : C.I := Ord(A.I = B.I);
            OP_NE : C.I := Ord(A.I <> B.I);
          Else Exit;
          End;
          EvalConst := True; Exit;
        End;
        If N^.Op In [OP_SHL, OP_SHR, OP_SHRU] Then
        Begin
          If (A.K <> CK_INT) Or (B.K <> CK_INT) Then Exit;
          T := NumPromote(TA, TInt);
          If Not Is64(T) Then T := UnderT(T);
          C.K := CK_INT;
          If Is64(T) Then K := B.I And 63 Else K := B.I And 31;
          X := A.I;
          If Not Is64(T) Then X := FitInt(X, T);
          Case N^.Op Of
            OP_SHL : C.I := FitInt(X Shl K, T);
            OP_SHR : If IsUnsignedT(T) Then C.I := FitInt(QWord(X) Shr K, T)
                     Else If X >= 0 Then C.I := X Shr K Else C.I := Not ((Not X) Shr K);
            OP_SHRU : If Is64(T) Then C.I := QWord(X) Shr K Else C.I := FitInt((X And $FFFFFFFF) Shr K, T);
          End;
          EvalConst := True; Exit;
        End;
        If (Ty^[TA]^.Kind = TY_ENUM) Or (Ty^[TB]^.Kind = TY_ENUM) Then
        Begin
          If Not (N^.Op In [OP_BAR, OP_AMP, OP_CARET, OP_EQ, OP_NE, OP_LT, OP_GT, OP_LE, OP_GE, OP_PLUS, OP_MINUS]) Then Exit;
          If Ty^[TA]^.Kind = TY_ENUM Then T := TA Else T := TB;
        End
        Else T := NumPromote(TA, TB);
        If IsFloatT(T) Then
        Begin
          If A.K = CK_INT Then D1 := A.I Else D1 := A.D;
          If B.K = CK_INT Then D2 := B.I Else D2 := B.D;
          C.K := CK_REAL;
          Case N^.Op Of
            OP_PLUS : C.D := D1 + D2;
            OP_MINUS : C.D := D1 - D2;
            OP_STAR : If (Abs(D1) < 1E150) And (Abs(D2) < 1E150) Then C.D := D1 * D2 Else Exit;
            OP_SLASH : If D2 <> 0 Then C.D := D1 / D2 Else Exit;
            OP_EQ, OP_NE, OP_LT, OP_GT, OP_LE, OP_GE :
              Begin
                C.K := CK_INT;
                Case N^.Op Of
                  OP_EQ : C.I := Ord(D1 = D2); OP_NE : C.I := Ord(D1 <> D2);
                  OP_LT : C.I := Ord(D1 < D2); OP_GT : C.I := Ord(D1 > D2);
                  OP_LE : C.I := Ord(D1 <= D2); OP_GE : C.I := Ord(D1 >= D2);
                End;
                T := TBool;
              End;
          Else Exit;
          End;
          If (T = TFloat) And (C.K = CK_REAL) Then C.D := Single(C.D);
          EvalConst := True; Exit;
        End;
        X := A.I; Y := B.I;
        C.K := CK_INT;
        Case N^.Op Of
          OP_PLUS : C.I := X + Y;
          OP_MINUS : C.I := X - Y;
          OP_STAR : C.I := X * Y;
          OP_SLASH, OP_PERCENT :
            Begin
              If Y = 0 Then
              Begin
                ErrorAt(N^.Ln, N^.Cl, 20, 'Division par une constante nulle');
                Exit;
              End;
              If IsUnsignedT(UnderT(T)) And Is64(T) Then
              Begin
                If N^.Op = OP_SLASH Then C.I := QWord(X) Div QWord(Y) Else C.I := QWord(X) Mod QWord(Y);
              End
              Else If N^.Op = OP_SLASH Then C.I := X Div Y Else C.I := X Mod Y;
            End;
          OP_AMP : C.I := X And Y;
          OP_BAR : C.I := X Or Y;
          OP_CARET : C.I := X Xor Y;
          OP_EQ, OP_NE, OP_LT, OP_GT, OP_LE, OP_GE :
            Begin
              If IsUnsignedT(UnderT(T)) And Is64(T) Then
                Case N^.Op Of
                  OP_LT : C.I := Ord(QWord(X) < QWord(Y)); OP_GT : C.I := Ord(QWord(X) > QWord(Y));
                  OP_LE : C.I := Ord(QWord(X) <= QWord(Y)); OP_GE : C.I := Ord(QWord(X) >= QWord(Y));
                  OP_EQ : C.I := Ord(X = Y); OP_NE : C.I := Ord(X <> Y);
                End
              Else
                Case N^.Op Of
                  OP_EQ : C.I := Ord(X = Y); OP_NE : C.I := Ord(X <> Y);
                  OP_LT : C.I := Ord(X < Y); OP_GT : C.I := Ord(X > Y);
                  OP_LE : C.I := Ord(X <= Y); OP_GE : C.I := Ord(X >= Y);
                End;
              T := TBool;
              EvalConst := True; Exit;
            End;
        Else Exit;
        End;
        R := C.I;
        C.I := FitInt(C.I, T);
        EvalConst := Ok;
      End;
  End;
End;

{ valeur d'une constante membre (const, enum) }
Function ConstOfMember(M : PMember; Var C : TConst) : Boolean;
Var T, SOwner, SFn : LongInt; SCtx : PCtx; SEnv : PTEnv; SScope : PScope; Prev : PMember; Ok : Boolean;
Begin
  ConstOfMember := False;
  If M^.Kind <> MK_CONST Then Exit;
  If M^.CState = 2 Then Begin C := M^.CV; ConstOfMember := True; Exit; End;
  If M^.CState = 1 Then
  Begin
    If M^.Decl <> Nil Then ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 110, 'L''' + #130 + 'valuation de la valeur constante de ''' + NameOf(M^.Name) + ''' implique une d' + #130 + 'finition circulaire');
    Exit;
  End;
  M^.CState := 1;
  SOwner := CurOwner; SCtx := CurCtx; SEnv := CurEnv; SScope := CurScope; SFn := CurFn;
  CurOwner := M^.Owner; CurCtx := M^.Ctx; CurEnv := TypeEnv(M^.Owner); CurScope := Nil; CurFn := -1;
  FillChar(C, SizeOf(C), 0);
  Ok := True;
  If Ty^[M^.Owner]^.Kind = TY_ENUM Then
  Begin
    EnsureType(M^.Owner, 5);
    C.K := CK_INT;
    If M^.Init <> Nil Then
    Begin
      Ok := EvalConst(M^.Init, C, T);
      If Not Ok Then ErrorAt(M^.Init^.Ln, M^.Init^.Cl, 133, 'L''expression assign' + #130 + 'e doit ' + #136 + 'tre constante');
      C.K := CK_INT;
    End
    Else
    Begin
      { membre precedent + 1 }
      Prev := Nil;
      T := 0;
      M^.CState := 2; M^.CV.K := CK_INT;
      SFn := SFn;
      Prev := Ty^[M^.Owner]^.Mem;
      While (Prev <> Nil) And (Prev^.Next <> M) Do Prev := Prev^.Next;
      If (Prev <> Nil) And (Prev^.Kind = MK_CONST) And (Prev <> M) Then
      Begin
        M^.CState := 1;
        If ConstOfMember(Prev, C) Then C.I := C.I + 1;
      End
      Else C.I := 0;
    End;
    C.I := FitInt(C.I, Ty^[M^.Owner]^.Elem);
  End
  Else
  Begin
    If (M^.Init = Nil) Or Not EvalConst(M^.Init, C, T) Then
    Begin
      Ok := False;
      If M^.Init <> Nil Then ErrorAt(M^.Init^.Ln, M^.Init^.Cl, 133, 'L''expression assign' + #130 + 'e ' + #133 + ' ''' + NameOf(M^.Name) + ''' doit ' + #136 + 'tre constante');
    End
    Else
    Begin
      { conversion vers le type declare }
      If IsFloatT(M^.Ty) And (C.K = CK_INT) Then Begin C.K := CK_REAL; C.D := C.I; End
      Else If IsIntegral(UnderT(M^.Ty)) And (C.K = CK_INT) Then C.I := FitInt(C.I, M^.Ty);
    End;
  End;
  CurOwner := SOwner; CurCtx := SCtx; CurEnv := SEnv; CurScope := SScope; CurFn := SFn;
  M^.CV := C;
  M^.CState := 2;
  ConstOfMember := Ok;
End;

{ ---------------- relations entre types ---------------- }

Function IsDelegateT(T : LongInt) : Boolean;
Begin
  IsDelegateT := (T > 0) And (Ty^[T]^.Kind = TY_DELEGATE);
End;

Function IsClassLike(T : LongInt) : Boolean;
Begin
  IsClassLike := (T > 0) And (Ty^[T]^.Kind In [TY_CLASS, TY_STRING, TY_OBJECT, TY_DELEGATE, TY_ARRAY]);
End;

{ conversion de reference implicite From -> Dst }
Function RefConv(From, Dst : LongInt) : Boolean;
Var K : LongInt;
Begin
  RefConv := False;
  If From = Dst Then Begin RefConv := True; Exit; End;
  If Not IsRefType(From) Then Exit;
  If From = TNull Then Begin RefConv := IsRefType(Dst) Or IsNullableT(Dst) Or (Ty^[Dst]^.Kind = TY_TPARAM); Exit; End;
  If Dst = TObject Then Begin RefConv := True; Exit; End;
  If Not IsRefType(Dst) Then Exit;
  If Ty^[Dst]^.Kind = TY_IFACE Then
  Begin
    If Implements(From, Dst) Then Begin RefConv := True; Exit; End;
    { covariance IEnumerable<Derive> -> IEnumerable<Base> }
    If (Ty^[Dst]^.GenDef > 0) And (Ty^[Dst]^.GenDef = TIEnumDef) Then
    Begin
      EnsureType(From, 2);
      For K := 0 To Ty^[From]^.NIf - 1 Do
        If (Ty^[Ty^[From]^.Ifs^[K]]^.GenDef = TIEnumDef) And
           RefConv(Ty^[Ty^[From]^.Ifs^[K]]^.TA^[0], Ty^[Dst]^.TA^[0]) And IsRefType(Ty^[Dst]^.TA^[0]) Then
        Begin
          RefConv := True; Exit;
        End;
      If (Ty^[From]^.GenDef = TIEnumDef) And RefConv(Ty^[From]^.TA^[0], Ty^[Dst]^.TA^[0]) And IsRefType(Ty^[Dst]^.TA^[0]) Then
      Begin
        RefConv := True; Exit;
      End;
    End;
    Exit;
  End;
  If (Ty^[From]^.Kind = TY_ARRAY) And (Ty^[Dst]^.Kind = TY_ARRAY) Then
  Begin
    RefConv := (Ty^[From]^.Rank = Ty^[Dst]^.Rank) And IsRefType(Ty^[From]^.Elem) And RefConv(Ty^[From]^.Elem, Ty^[Dst]^.Elem);
    Exit;
  End;
  RefConv := IsSubclass(From, Dst);
End;

{ conversion numerique implicite }
Function NumConv(From, Dst : LongInt) : Boolean;
Begin
  NumConv := False;
  If From = Dst Then Begin NumConv := True; Exit; End;
  Case Ty^[From]^.Kind Of
    TY_SBYTE : NumConv := (TKd(Dst) In [TY_SHORT, TY_INT, TY_LONG, TY_FLOAT, TY_DOUBLE]);
    TY_BYTE : NumConv := (TKd(Dst) In [TY_SHORT, TY_USHORT, TY_INT, TY_UINT, TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE]);
    TY_SHORT : NumConv := (TKd(Dst) In [TY_INT, TY_LONG, TY_FLOAT, TY_DOUBLE]);
    TY_USHORT : NumConv := (TKd(Dst) In [TY_INT, TY_UINT, TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE]);
    TY_INT : NumConv := (TKd(Dst) In [TY_LONG, TY_FLOAT, TY_DOUBLE]);
    TY_UINT : NumConv := (TKd(Dst) In [TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE]);
    TY_LONG, TY_ULONG : NumConv := (TKd(Dst) In [TY_FLOAT, TY_DOUBLE]);
    TY_CHAR : NumConv := (TKd(Dst) In [TY_USHORT, TY_INT, TY_UINT, TY_LONG, TY_ULONG, TY_FLOAT, TY_DOUBLE]);
    TY_FLOAT : NumConv := Dst = TDouble;
  End;
End;

{ constante entiere representable dans Dst }
Function ConstFits(V : Int64; Dst : LongInt) : Boolean;
Begin
  Case Ty^[Dst]^.Kind Of
    TY_SBYTE : ConstFits := (V >= -128) And (V <= 127);
    TY_BYTE : ConstFits := (V >= 0) And (V <= 255);
    TY_SHORT : ConstFits := (V >= -32768) And (V <= 32767);
    TY_USHORT, TY_CHAR : ConstFits := (V >= 0) And (V <= 65535);
    TY_INT : ConstFits := (V >= -2147483648) And (V <= 2147483647);
    TY_UINT : ConstFits := (V >= 0) And (V <= $FFFFFFFF);
    TY_LONG : ConstFits := True;
    TY_ULONG : ConstFits := V >= 0;
  Else ConstFits := False;
  End;
End;

Const
  CV_NONE = 0; CV_ID = 1; CV_NUM = 2; CV_REF = 3; CV_BOX = 4; CV_NULLWRAP = 5;
  CV_USER = 6; CV_ARRVIEW = 7; CV_NULLZ = 8; CV_LIFT = 9;
  CV_XNUM = 10; CV_XREF = 11; CV_UNBOX = 12; CV_XUSER = 13; CV_XNULL = 14; CV_XLIFT = 15;

Var
  ConvUser : PMember;      { operateur de conversion choisi }

Function UserConv(From, Dst : LongInt; Explicit : Boolean) : PMember; Forward;

Function IsArrViewTarget(From, Dst : LongInt) : Boolean;
Var D : LongInt;
Begin
  IsArrViewTarget := False;
  If (Ty^[From]^.Kind <> TY_ARRAY) Or (Ty^[From]^.Rank <> 1) Or (Ty^[Dst]^.Kind <> TY_IFACE) Then Exit;
  If (Ty^[Dst]^.NTA <> 1) Or (Ty^[Dst]^.TA^[0] <> Ty^[From]^.Elem) Then
  Begin
    { IEnumerable non generique }
    IsArrViewTarget := (Ty^[Dst]^.NTA = 0) And (NameOf(Ty^[Dst]^.Name) = 'IEnumerable');
    Exit;
  End;
  D := Ty^[Dst]^.GenDef;
  IsArrViewTarget := (D = TIEnumDef) Or (NameOf(Ty^[D]^.Name) = 'IList') Or (NameOf(Ty^[D]^.Name) = 'ICollection') Or
    (NameOf(Ty^[D]^.Name) = 'IReadOnlyList') Or (NameOf(Ty^[D]^.Name) = 'IReadOnlyCollection');
End;

{ conversion implicite (CV_NONE si aucune) }
Function ImplConv(From, Dst : LongInt) : LongInt;
Var M : PMember;
Begin
  ImplConv := CV_NONE;
  If (From <= 0) Or (Dst <= 0) Then Exit;
  If From = Dst Then Begin ImplConv := CV_ID; Exit; End;
  If (From = TError) Or (Dst = TError) Then Begin ImplConv := CV_ID; Exit; End;
  If (Ty^[From]^.Kind = TY_TPARAM) Or (Ty^[Dst]^.Kind = TY_TPARAM) Then Exit;
  If IsNumeric(From) And IsNumeric(Dst) And NumConv(From, Dst) Then Begin ImplConv := CV_NUM; Exit; End;
  If From = TNull Then
  Begin
    If IsNullableT(Dst) Then ImplConv := CV_NULLZ
    Else If IsRefType(Dst) Then ImplConv := CV_REF;
    Exit;
  End;
  If IsNullableT(Dst) Then
  Begin
    If ImplConv(From, NullableArg(Dst)) In [CV_ID, CV_NUM] Then Begin ImplConv := CV_NULLWRAP; Exit; End;
    If IsNullableT(From) And (ImplConv(NullableArg(From), NullableArg(Dst)) = CV_NUM) Then Begin ImplConv := CV_LIFT; Exit; End;
  End;
  If IsRefType(From) And IsRefType(Dst) Then
  Begin
    If RefConv(From, Dst) Then Begin ImplConv := CV_REF; Exit; End;
    If IsArrViewTarget(From, Dst) Then Begin ImplConv := CV_ARRVIEW; Exit; End;
  End;
  If IsValueType(From) And IsRefType(Dst) Then
  Begin
    If (Dst = TObject) Or (Dst = TValueType) Or ((Dst = TEnumBase) And (Ty^[From]^.Kind = TY_ENUM)) Or
       ((Ty^[Dst]^.Kind = TY_IFACE) And Implements(From, Dst)) Then
    Begin
      ImplConv := CV_BOX; Exit;
    End;
  End;
  If IsNullableT(From) And ((Dst = TObject) Or ((Ty^[Dst]^.Kind = TY_IFACE) And Implements(NullableArg(From), Dst))) Then
  Begin
    ImplConv := CV_BOX; Exit;
  End;
  M := UserConv(From, Dst, False);
  If M <> Nil Then Begin ConvUser := M; ImplConv := CV_USER; End;
End;

{ conversion explicite }
Function ExplConv(From, Dst : LongInt) : LongInt;
Var K : LongInt; M : PMember;
Begin
  K := ImplConv(From, Dst);
  If K <> CV_NONE Then Begin ExplConv := K; Exit; End;
  ExplConv := CV_NONE;
  If (Ty^[From]^.Kind = TY_TPARAM) Or (Ty^[Dst]^.Kind = TY_TPARAM) Then Exit;
  If (IsNumeric(UnderT(From)) Or (Ty^[From]^.Kind = TY_ENUM)) And (IsNumeric(UnderT(Dst)) Or (Ty^[Dst]^.Kind = TY_ENUM)) Then
  Begin
    ExplConv := CV_XNUM; Exit;
  End;
  If IsNullableT(From) And Not IsNullableT(Dst) And (ExplConv(NullableArg(From), Dst) In [CV_ID, CV_NUM, CV_XNUM]) Then
  Begin
    ExplConv := CV_XNULL; Exit;
  End;
  If IsNullableT(Dst) And IsNullableT(From) Then Begin ExplConv := CV_XLIFT; Exit; End;
  If IsNullableT(Dst) And (ExplConv(From, NullableArg(Dst)) = CV_XNUM) Then Begin ExplConv := CV_XLIFT; Exit; End;
  If IsRefType(From) And IsValueType(Dst) Then
  Begin
    If (From = TObject) Or (From = TValueType) Or (From = TEnumBase) Or (Ty^[From]^.Kind = TY_IFACE) Then
    Begin
      ExplConv := CV_UNBOX; Exit;
    End;
  End;
  If IsRefType(From) And IsNullableT(Dst) And ((From = TObject) Or (Ty^[From]^.Kind = TY_IFACE)) Then
  Begin
    ExplConv := CV_UNBOX; Exit;
  End;
  If IsRefType(From) And IsRefType(Dst) Then
  Begin
    If RefConv(Dst, From) Or (Ty^[Dst]^.Kind = TY_IFACE) Or (Ty^[From]^.Kind = TY_IFACE) Then
    Begin
      ExplConv := CV_XREF; Exit;
    End;
  End;
  M := UserConv(From, Dst, True);
  If M <> Nil Then Begin ConvUser := M; ExplConv := CV_XUSER; End;
End;

{ operateur de conversion defini par l'utilisateur }
Function UserConvIn(T, From, Dst : LongInt; Explicit : Boolean) : PMember;
Var M : PMember; K : LongInt;
Begin
  UserConvIn := Nil;
  If (T <= 0) Or Not (Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT]) Then Exit;
  EnsureType(T, 4);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_METHOD) And ((M^.OpKind = 1001) Or (Explicit And (M^.OpKind = 1002))) And (M^.NP = 1) Then
    Begin
      If (M^.P^[0].Ty = From) And (M^.Ty = Dst) Then Begin UserConvIn := M; Exit; End;
      K := ImplConv(From, M^.P^[0].Ty);
      If (K In [CV_ID, CV_NUM, CV_REF]) And ((M^.Ty = Dst) Or (ImplConv(M^.Ty, Dst) In [CV_NUM, CV_REF])) Then
      Begin
        UserConvIn := M; Exit;
      End;
    End;
    M := M^.Next;
  End;
End;

Var
  UserConvDepth : LongInt;

Function UserConv(From, Dst : LongInt; Explicit : Boolean) : PMember;
Var M : PMember;
Begin
  UserConv := Nil;
  If UserConvDepth > 0 Then Exit;
  Inc(UserConvDepth);
  M := UserConvIn(From, From, Dst, Explicit);
  If M = Nil Then M := UserConvIn(Dst, From, Dst, Explicit);
  If (M = Nil) And IsNullableT(From) Then M := UserConvIn(NullableArg(From), From, Dst, Explicit);
  Dec(UserConvDepth);
  UserConv := M;
End;

{ T1 meilleure cible que T2 pour une conversion }
Function BetterTarget(T1, T2 : LongInt) : Boolean;
Begin
  BetterTarget := False;
  If T1 = T2 Then Exit;
  If (ImplConv(T1, T2) <> CV_NONE) And (ImplConv(T2, T1) = CV_NONE) Then Begin BetterTarget := True; Exit; End;
  If (T1 = TSByte) And ((TKd(T2) In [TY_BYTE, TY_USHORT, TY_UINT, TY_ULONG])) Then BetterTarget := True;
  If (T1 = TShort) And ((TKd(T2) In [TY_USHORT, TY_UINT, TY_ULONG])) Then BetterTarget := True;
  If (T1 = TInt) And ((TKd(T2) In [TY_UINT, TY_ULONG])) Then BetterTarget := True;
  If (T1 = TLong) And (T2 = TULong) Then BetterTarget := True;
End;

{ ---------------- production des conversions ---------------- }

Function CKOf(T : LongInt) : LongInt;
Begin
  Case Ty^[UnderT(T)]^.Kind Of
    TY_SBYTE : CKOf := C_I1;
    TY_BYTE, TY_BOOL : CKOf := C_U1;
    TY_SHORT : CKOf := C_I2;
    TY_USHORT, TY_CHAR : CKOf := C_U2;
    TY_INT : CKOf := C_I4;
    TY_UINT : CKOf := C_U4;
    TY_LONG : CKOf := C_I8;
    TY_ULONG : CKOf := C_U8;
    TY_FLOAT : CKOf := C_R4;
    TY_DOUBLE : CKOf := C_R8;
  Else CKOf := C_I4;
  End;
End;

Procedure EmNumConv(From, Dst : LongInt; Checked : Boolean);
Var A, B : LongInt;
Begin
  A := CKOf(From); B := CKOf(Dst);
  If A = B Then Exit;
  { elargissements sans effet }
  If (A In [C_I1, C_U1, C_I2, C_U2, C_I4]) And (B = C_I4) Then Exit;
  If (A In [C_U1, C_U2, C_U4]) And (B = C_U4) Then Exit;
  If (A In [C_U1, C_U2]) And (B = C_U2) Then Exit;
  If (A In [C_I8, C_U8]) And (B In [C_I8, C_U8]) And Not Checked Then Exit;
  If (A In [C_I4, C_U4]) And (B In [C_I4, C_U4]) And Not Checked Then Exit;
  If (A = C_R4) And (B = C_R8) Then Exit;
  Emit(IR_CONV, A, B, Ord(Checked));
End;

Procedure EmZero(T : LongInt);
Var I : LongInt;
Begin
  I := VSize(T);
  While I > 0 Do Begin Emit(IR_PUSHI, 0, 0, 0); Dec(I, 4); End;
End;

Function FindMethod(T, Name, NP : LongInt) : PMember; Forward;
Procedure EmCallM(M : PMember; NMTA : LongInt; MTA : PLongArr; Virt : Boolean); Forward;
Procedure EmNewObj(T : LongInt; Ctor : PMember); Forward;
Function FindRtMethod(Const Nm : String) : PMember; Forward;
Procedure EmBox(T : LongInt); Forward;

{ valeur Nullable<T> : place une valeur T en pile dans un T? }
Procedure EmWrapNullable(NT : LongInt);
Var Tmp, Inner, VO : LongInt; F : PMember;
Begin
  Inner := NullableArg(NT);
  EnsureType(NT, 5);
  Tmp := TempOf(NT);
  F := FindMember(NT, NameId('value'));
  If F <> Nil Then VO := F^.Ofs Else VO := 4;
  EmSt(Tmp + VO, Inner);
  Emit(IR_PUSHI, 1, 0, 0);
  Emit(IR_STLOC, Tmp, M_U1, 1);
  EmLd(Tmp, NT);
End;

{ convertit la valeur en pile de From vers Dst ; K = sorte de conversion }
Procedure EmConvK(From, Dst, K : LongInt; Checked : Boolean);
Var M : PMember; Tmp, Lb, Lb2 : LongInt;
Begin
  Case K Of
    CV_ID, CV_REF : ;
    CV_NUM : EmNumConv(From, Dst, False);
    CV_XNUM : EmNumConv(From, Dst, Checked);
    CV_BOX : EmBox(From);
    CV_NULLZ : Begin EmPop(From); EmZero(Dst); End;
    CV_NULLWRAP :
      Begin
        EmConvK(From, NullableArg(Dst), ImplConv(From, NullableArg(Dst)), False);
        EmWrapNullable(Dst);
      End;
    CV_LIFT, CV_XLIFT :
      Begin
        If Not IsNullableT(From) Then
        Begin
          EmConvK(From, NullableArg(Dst), CV_XNUM, Checked);
          EmWrapNullable(Dst);
        End
        Else
        Begin
          { a.HasValue ? (T2)a.Value : null }
          Tmp := TempOf(From);
          EmSt(Tmp, From);
          Lb := NewLabel; Lb2 := NewLabel;
          Emit(IR_LDLOC, Tmp, M_U1, 1);
          Emit(IR_JF, Lb, 0, 0);
          EnsureType(From, 5);
          M := FindMember(From, NameId('value'));
          EmLd(Tmp + M^.Ofs, NullableArg(From));
          EmNumConv(NullableArg(From), NullableArg(Dst), Checked);
          EmWrapNullable(Dst);
          Emit(IR_JMP, Lb2, 0, 0);
          EmitLabel(Lb);
          EmZero(Dst);
          EmitLabel(Lb2);
        End;
      End;
    CV_XNULL :
      Begin
        Tmp := TempOf(From);
        EmSt(Tmp, From);
        Emit(IR_LDLOCA, Tmp, 0, 0);
        M := FindMethod(From, NameId('get_Value'), 0);
        If M <> Nil Then EmCallM(M, 0, Nil, False);
        EmConvK(NullableArg(From), Dst, ExplConv(NullableArg(From), Dst), Checked);
      End;
    CV_USER, CV_XUSER :
      Begin
        M := ConvUser;
        If M = Nil Then Exit;
        If M^.P^[0].Ty <> From Then EmConvK(From, M^.P^[0].Ty, ExplConv(From, M^.P^[0].Ty), Checked);
        EmCallM(M, 0, Nil, False);
        If M^.Ty <> Dst Then EmConvK(M^.Ty, Dst, ExplConv(M^.Ty, Dst), Checked);
      End;
    CV_ARRVIEW :
      Begin
        M := FindRtMethod('ArrView');
        If M <> Nil Then
        Begin
          { __Rt.ArrView<T>(T[]) }
          Tmp := Ty^[From]^.Elem;
          EmCallM(M, 1, PLongArr(@Tmp), False);
        End;
      End;
    CV_XREF :
      Begin
        M := FindRtMethod('CastClass');
        Emit(IR_PUSHTI, Dst, 0, 0);
        If M <> Nil Then EmCallM(M, 0, Nil, False);
      End;
    CV_UNBOX :
      Begin
        If IsNullableT(Dst) Then
        Begin
          Tmp := TempOf(From);
          EmSt(Tmp, From);
          Lb := NewLabel; Lb2 := NewLabel;
          EmLd(Tmp, From);
          Emit(IR_JF, Lb, 0, 0);
          EmLd(Tmp, From);
          Emit(IR_UNBOXCHK, NullableArg(Dst), 0, 0);
          EmLdInd(4, NullableArg(Dst));
          EmWrapNullable(Dst);
          Emit(IR_JMP, Lb2, 0, 0);
          EmitLabel(Lb);
          EmZero(Dst);
          EmitLabel(Lb2);
        End
        Else
        Begin
          Emit(IR_UNBOXCHK, Dst, 0, 0);
          EmLdInd(4, Dst);
        End;
      End;
  End;
End;
{ ==================================================================== }
{ 8c : fonctions a compiler, noms, membres, appels, surcharges         }
{ ==================================================================== }

{ ---------------- fonctions (file de travail) ---------------- }

Function FuncFor(M : PMember; NMTA : LongInt; MTA : PLongArr) : LongInt;
Var I, F : LongInt; P : PInst; Ok : Boolean;
Begin
  FuncFor := 0;
  If NoEmit > 0 Then Exit;
  If NMTA = 0 Then
  Begin
    If M^.Func > 0 Then Begin FuncFor := M^.Func; Exit; End;
  End
  Else
  Begin
    P := M^.Insts;
    While P <> Nil Do
    Begin
      Ok := True;
      For I := 0 To NMTA - 1 Do If P^.Args^[I] <> MTA^[I] Then Begin Ok := False; Break; End;
      If Ok Then Begin FuncFor := P^.Func; Exit; End;
      P := P^.Next;
    End;
  End;
  F := FuncNew(FK_METHOD);
  Fn^[F]^.M := M;
  Fn^[F]^.Owner := M^.Owner;
  Fn^[F]^.NMTA := NMTA;
  If NMTA > 0 Then
  Begin
    GetMem(Fn^[F]^.MTA, NMTA * 4);
    For I := 0 To NMTA - 1 Do Fn^[F]^.MTA^[I] := MTA^[I];
    New(P);
    P^.N := NMTA; P^.Args := Fn^[F]^.MTA; P^.Func := F; P^.Next := M^.Insts;
    M^.Insts := P;
  End
  Else M^.Func := F;
  Fn^[F]^.Name := Copy(TypeName(M^.Owner) + '.' + NameOf(M^.Name), 1, 63);
  M^.Used := True;
  FuncFor := F;
End;

{ environnement d'une methode generique instanciee }
Function MethodEnv(M : PMember; NMTA : LongInt; MTA : PLongArr; Parent : PTEnv) : PTEnv;
Var E : PTEnv; I : LongInt; P : PNode;
Begin
  If (NMTA = 0) Or (M^.NTP = 0) Then Begin MethodEnv := Parent; Exit; End;
  E := NewEnv(2 * NMTA, Parent);
  P := M^.TPNode;
  For I := 0 To NMTA - 1 Do
  Begin
    E^.Names^[I] := -(M^.TPBase + I);
    E^.Types^[I] := MTA^[I];
    If P <> Nil Then Begin E^.Names^[NMTA + I] := P^.N; P := P^.Nx; End
    Else E^.Names^[NMTA + I] := -1;
    E^.Types^[NMTA + I] := MTA^[I];
  End;
  MethodEnv := E;
End;

{ ---------------- descripteur d'expression ---------------- }

Const
  RK_NONE = 0; RK_VALUE = 1; RK_LOCAL = 2; RK_FIELD = 3; RK_PROP = 4;
  RK_MGROUP = 5; RK_TYPE = 6; RK_NS = 7; RK_ELEM = 8; RK_CONST = 9;
  RK_EVENT = 10; RK_ADDR = 11; RK_ELEMM = 12;
  MAXARGS = 64;

Type
  TRes = Record
    K, Ty : LongInt;
    L : PLocal;
    M : PMember;
    RKind : LongInt;          { recepteur : 0 aucun, 1 local, 2 temporaire }
    RL : PLocal;
    RTmp, RTy : LongInt;
    IsBase, IsStatic : Boolean;
    NArgs : LongInt;
    ArgTmp, ArgTy : Array[0..7] Of LongInt;
    Name, GTy, Ns : LongInt;
    TArgs : PNode;
    Node : PNode;
    CV : TConst;
    Ext : Boolean;            { groupe : methodes d'extension possibles }
    NullCond : Boolean;
  End;

  TArgInfo = Record
    N : PNode;
    Name, Mode, Ty : LongInt;
    IsC : Boolean;
    CV : TConst;
  End;
  TArgList = Array[0..MAXARGS - 1] Of TArgInfo;

Var
  ExtList : PPtrArr;
  ExtCnt, ExtCap : LongInt;
  ExtBuilt : Boolean;

Function GenExpr(N : PNode; Want : LongInt) : LongInt; Forward;
Function GenConv(N : PNode; T : LongInt) : LongInt; Forward;
Procedure GenVoid(N : PNode); Forward;
Procedure ResolveExpr(N : PNode; Var R : TRes; Want : LongInt); Forward;
Procedure LoadRes(Var R : TRes); Forward;
Procedure GenLambdaTo(N : PNode; DT : LongInt); Forward;
Function LambdaCompatible(N : PNode; DT : LongInt) : Boolean; Forward;
Function LambdaRetType(N : PNode; DT : LongInt) : LongInt; Forward;
Function DelegateInvoke(DT : LongInt) : PMember; Forward;
Procedure GenMGroupTo(Var R : TRes; DT : LongInt; N : PNode); Forward;
Function MGroupCompatible(Var R : TRes; DT : LongInt) : PMember; Forward;
Function NeedCctor(T : LongInt) : Boolean; Forward;
Procedure GenStmt(N : PNode); Forward;
Function FindLocalFn(Name : LongInt; Var Depth : LongInt) : PMember; Forward;

Function TypeOfX(N : PNode; Want : LongInt) : LongInt;
Var SF, SL : LongInt; SLocs : PLocal; SScope : PScope; T : LongInt;
Begin
  { deja calcule (meme noeud, meme contexte) : evite le cout exponentiel des
    chaines a + b + c + ... }
  If (Want = 0) And (N^.TE = TyEpoch) And (N^.TC > 0) Then Begin TypeOfX := N^.TC; Exit; End;
  Inc(NoEmit); Inc(Suppress);
  SF := CurFrame; SL := LabelCnt; SScope := CurScope;
  SLocs := Nil;
  If CurScope <> Nil Then SLocs := CurScope^.Locs;
  T := GenExpr(N, Want);
  CurFrame := SF; LabelCnt := SL; CurScope := SScope;
  If CurScope <> Nil Then CurScope^.Locs := SLocs;
  Dec(NoEmit); Dec(Suppress);
  If (Want = 0) And (T > 0) And (T <> TError) Then Begin N^.TC := T; N^.TE := TyEpoch; End;
  TypeOfX := T;
End;

{ l'expression declare-t-elle une variable (out var, motif) ? }
Function HasDeclX(N : PNode) : Boolean;
Var P : PNode;
Begin
  HasDeclX := False;
  If N = Nil Then Exit;
  If N^.K In [NK_DECLX, NK_PTYPE, NK_PVAR, NK_IS] Then Begin HasDeclX := True; Exit; End;
  If N^.K = NK_LAMBDA Then Exit;
  If HasDeclX(N^.A) Or HasDeclX(N^.B) Or HasDeclX(N^.C) Then Begin HasDeclX := True; Exit; End;
  P := N^.L;
  While P <> Nil Do
  Begin
    If HasDeclX(P) Then Begin HasDeclX := True; Exit; End;
    P := P^.Nx;
  End;
End;

{ types de A puis de B dans une meme passe a blanc : B voit les variables
  declarees dans A (d.TryGetValue(k, out var v) + v) }
Function TypeOfX2(A, B : PNode; WantB : LongInt; Var TA : LongInt) : LongInt;
Var SF, SL : LongInt; SLocs : PLocal; SScope : PScope; T : LongInt;
Begin
  Inc(NoEmit); Inc(Suppress);
  SF := CurFrame; SL := LabelCnt; SScope := CurScope;
  SLocs := Nil;
  If CurScope <> Nil Then SLocs := CurScope^.Locs;
  TA := GenExpr(A, 0);
  If WantB < 0 Then WantB := TA;
  T := GenExpr(B, WantB);
  CurFrame := SF; LabelCnt := SL; CurScope := SScope;
  If CurScope <> Nil Then CurScope^.Locs := SLocs;
  Dec(NoEmit); Dec(Suppress);
  TypeOfX2 := T;
End;

Procedure EmGuard(T : LongInt);
Begin
  { dans T : inutile dans son constructeur statique et ses methodes statiques
    (gardees a l'appel) ; necessaire dans le code d'instance (constructeur de
    base atteint par new Derivee()) }
  If (T = CurOwner) And (CurM <> Nil) And ((CurM^.Name = N_CCTOR) Or (CurStatic And Not CurIsLambda)) Then Exit;
  If (T > 0) And NeedCctor(T) Then Emit(IR_GUARD, T, 0, 0);
End;

{ ---------------- recherche des membres ---------------- }

Function FindMethod(T, Name, NP : LongInt) : PMember;
Var M : PMember; B, K : LongInt;
Begin
  FindMethod := Nil;
  B := T; K := 0;
  While (B > 0) And (K < 64) Do
  Begin
    EnsureType(B, 4);
    M := Ty^[B]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Name = Name) And (M^.Kind In [MK_METHOD, MK_CTOR]) And ((NP < 0) Or (M^.NP = NP)) Then
      Begin
        FindMethod := M; Exit;
      End;
      M := M^.Next;
    End;
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base; Inc(K);
  End;
  If (T > 0) And (Ty^[T]^.Kind = TY_IFACE) Then
    For K := 0 To Ty^[T]^.NIf - 1 Do
      If Ty^[T]^.Ifs^[K] <> T Then
      Begin
        M := FindMethod(Ty^[T]^.Ifs^[K], Name, NP);
        If M <> Nil Then Begin FindMethod := M; Exit; End;
      End;
End;

Function FindRtMethod(Const Nm : String) : PMember;
Var M : PMember;
Begin
  M := Nil;
  If TRt > 0 Then M := FindMethod(TRt, NameId(Nm), -1);
  If M = Nil Then Fatal('Bibliotheque : __Rt.' + Nm + ' introuvable');
  FindRtMethod := M;
End;

Function TypeOfName(Const Ns, Nm : String) : LongInt;
Begin
  TypeOfName := LibType(Ns, Nm, 0);
End;

Function NsKnown(N : LongInt) : Boolean;
Begin
  NsKnown := NsExists(N);
End;

{ type designe par une expression (nom, membre) ou 0 }
Function DottedName(N : PNode) : LongInt; Forward;

Function InstWithArgs(Def : LongInt; L : PNode) : LongInt;
Var A : Array[0..15] Of LongInt; I : LongInt;
Begin
  I := 0;
  While (L <> Nil) And (I < 16) Do
  Begin
    A[I] := ResolveTypeHere(L);
    Inc(I);
    L := L^.Nx;
  End;
  InstWithArgs := Instantiate(Def, I, PLongArr(@A));
End;

Function NameAsType(N : PNode) : LongInt;
Var T, NsN : LongInt; Tn : PNode;
Begin
  NameAsType := 0;
  If N = Nil Then Exit;
  Case N^.K Of
    NK_TYPEREF : NameAsType := LookupTypeQuiet(N^.T);
    NK_NAME :
      Begin
        If (N^.L = Nil) And (FindLocal(N^.N) <> Nil) Then Exit;
        Tn := NewNode(NK_TYPE, N^.Ln, N^.Cl);
        Tn^.Op := TS_NAME; Tn^.N := N^.N; Tn^.L := N^.L;
        Inc(Suppress);
        T := ResolveTypeHere(Tn);
        Dec(Suppress);
        If (T > 0) And (T <> TError) Then NameAsType := T;
      End;
    NK_MEMBER :
      Begin
        If N^.Op <> 0 Then Exit;
        If (N^.A^.K = NK_NAME) And (N^.A^.L = Nil) And (FindLocal(N^.A^.N) <> Nil) Then Exit;
        T := NameAsType(N^.A);
        If T > 0 Then
        Begin
          T := FindNested(T, N^.N, ListLen(N^.L));
          If (T > 0) And (N^.L <> Nil) Then T := InstWithArgs(T, N^.L);
          NameAsType := T;
          Exit;
        End;
        NsN := DottedName(N^.A);
        If (NsN > 0) And NsExists(NsN) Then
        Begin
          T := FindTypeIn(NsN, 0, N^.N, ListLen(N^.L));
          If (T > 0) And (N^.L <> Nil) Then T := InstWithArgs(T, N^.L);
          NameAsType := T;
        End;
      End;
  End;
End;

{ nom complet pointe d'une expression a.b.c (ou 0) }
Function DottedName(N : PNode) : LongInt;
Var A : LongInt;
Begin
  DottedName := 0;
  If N^.K = NK_NAME Then Begin If N^.L = Nil Then DottedName := N^.N; Exit; End;
  If (N^.K = NK_MEMBER) And (N^.L = Nil) And (N^.Op = 0) Then
  Begin
    A := DottedName(N^.A);
    If A > 0 Then DottedName := NsCombine(A, N^.N);
  End;
End;

{ ---------------- recepteur ---------------- }

Procedure EmRecv(Var R : TRes);
Begin
  Case R.RKind Of
    1 : If IsValueType(R.RTy) Then EmAddrLocal(R.RL) Else EmLoadLocal(R.RL);
    2 : Emit(IR_LDLOC, R.RTmp, M_I4, 4);
    3 : If R.RTmp > 0 Then LoadDispFrom(CurScope, R.RTmp) Else Emit(IR_PUSHI, 0, 0, 0);
  End;
End;

{ recepteur, avec controle de null (reference autre que this) }
Procedure EmRecvNC(Var R : TRes);
Begin
  EmRecv(R);
  If (R.RKind In [1, 2]) And Not IsValueType(R.RTy) Then
    If Not ((R.RKind = 1) And (R.RL^.Name = KW_THIS)) Then Emit(IR_NULLCHK, 0, 0, 0);
End;

{ evalue l'expression N comme recepteur (reference, ou adresse pour une structure) }
Procedure MakeRecv(N : PNode; Var R : TRes);
Var S : TRes; T : LongInt;
Begin
  FillChar(S, SizeOf(S), 0);
  ResolveExpr(N, S, 0);
  T := S.Ty;
  R.RTy := T;
  If (S.K = RK_LOCAL) And ((S.L^.Kind <> LK_CONST)) Then
  Begin
    R.RKind := 1; R.RL := S.L;
    S.L^.Used := True;
    Exit;
  End;
  If IsValueType(T) Then
  Begin
    { adresse d'une structure }
    If (S.K = RK_FIELD) And (S.M <> Nil) And (S.M^.Flags And MF_STATIC = 0) Then
    Begin
      EmRecv(S);
      If (S.RKind > 0) And Not IsValueType(S.RTy) Then Emit(IR_NULLCHK, 0, 0, 0);
      If S.M^.Ofs <> 0 Then Emit(IR_ADDI, S.M^.Ofs, 0, 0);
    End
    Else If (S.K = RK_FIELD) And (S.M <> Nil) Then
    Begin
      EmGuard(S.M^.Owner);
      Emit(IR_PUSHBSS, S.M^.Ofs, 0, 0);
    End
    Else If S.K = RK_ELEM Then
    Begin
      Emit(IR_LDLOC, S.RTmp, M_I4, 4);
      Emit(IR_LDLOC, S.ArgTmp[0], M_I4, 4);
      Emit(IR_ELEMA, TypeSize(T), 1, 0);
    End
    Else
    Begin
      LoadRes(S);
      R.RTmp := TempOf(T);
      EmSt(R.RTmp, T);
      Emit(IR_LDLOCA, R.RTmp, 0, 0);
    End;
    R.RTmp := FrameAlloc(4);
    Emit(IR_STLOC, R.RTmp, M_I4, 4);
    R.RKind := 2;
    Exit;
  End;
  If S.K = RK_VALUE Then
  Begin
    R.RTmp := FrameAlloc(4);
    Emit(IR_STLOC, R.RTmp, M_I4, 4);
    R.RKind := 2;
    Exit;
  End;
  LoadRes(S);
  R.RTmp := FrameAlloc(4);
  Emit(IR_STLOC, R.RTmp, M_I4, 4);
  R.RKind := 2;
End;

{ ---------------- resolution des noms ---------------- }

Procedure SetMember(Var R : TRes; M : PMember);
Begin
  R.M := M;
  R.Ty := M^.Ty;
  R.IsStatic := M^.Flags And MF_STATIC <> 0;
  Case M^.Kind Of
    MK_FIELD : R.K := RK_FIELD;
    MK_CONST : Begin R.K := RK_CONST; If Not ConstOfMember(M, R.CV) Then R.CV.K := CK_INT; End;
    MK_PROP : R.K := RK_PROP;
    MK_EVENT : Begin R.K := RK_EVENT; If M^.Field <> Nil Then Begin R.K := RK_FIELD; R.M := M^.Field; End; End;
    MK_METHOD, MK_CTOR : Begin R.K := RK_MGROUP; R.Name := M^.Name; R.GTy := M^.Owner; R.Ty := TMGroup; End;
  End;
End;

{ recepteur implicite this }
Procedure ImplicitThis(Var R : TRes; N : PNode);
Var L : PLocal;
Begin
  L := FindLocal(KW_THIS);
  If L = Nil Then
  Begin
    If Not CurStatic Then Exit;
    ErrorAt(N^.Ln, N^.Cl, 120, 'Une r' + #130 + 'f' + #130 + 'rence d''objet est requise pour le membre non statique ''' + NameOf(N^.N) + '''');
    Exit;
  End;
  L^.Used := True;
  R.RKind := 1; R.RL := L; R.RTy := L^.Ty;
End;

{ usings static du contexte : type contenant le membre Name }
Function UsingStaticFind(Name : LongInt) : PMember;
Var C : PCtx; U : PNode; T : LongInt; M : PMember;
Begin
  UsingStaticFind := Nil;
  C := CurCtx;
  While C <> Nil Do
  Begin
    U := C^.Usings;
    While U <> Nil Do
    Begin
      If U^.Op = 1 Then
      Begin
        T := LookupTypeQuiet(U^.T);
        If T > 0 Then
        Begin
          M := FindMember(T, Name);
          If M <> Nil Then Begin UsingStaticFind := M; Exit; End;
        End;
      End;
      U := U^.D;
    End;
    C := C^.Parent;
  End;
End;

Procedure ResolveName(N : PNode; Var R : TRes);
Var L : PLocal; M : PMember; T, D : LongInt;
Begin
  { variable locale }
  If N^.L = Nil Then
  Begin
    L := FindLocal(N^.N);
    If L <> Nil Then
    Begin
      R.K := RK_LOCAL; R.L := L; R.Ty := L^.Ty;
      If L^.Kind = LK_CONST Then Begin R.K := RK_CONST; R.CV := L^.CV; L^.Used := True; End;
      Exit;
    End;
  End;
  { fonction locale }
  M := FindLocalFn(N^.N, D);
  If M <> Nil Then
  Begin
    R.K := RK_MGROUP; R.Name := M^.Name; R.GTy := M^.Owner; R.Ty := TMGroup;
    R.RKind := 3; R.RTmp := D; R.RTy := M^.Owner;
    Exit;
  End;
  { membre du type courant et des types englobants }
  T := CurOwner;
  While T > 0 Do
  Begin
    If Ty^[T]^.Flags And TF_DISPLAY = 0 Then
    Begin
      M := FindMember(T, N^.N);
      If M = Nil Then M := FindMethod(T, N^.N, -1);
      If M <> Nil Then
      Begin
        SetMember(R, M);
        R.TArgs := N^.L;
        If R.K = RK_MGROUP Then
        Begin
          R.GTy := T;
          If Not CurStatic Then ImplicitThis(R, N);
          If T <> CurOwner Then R.RKind := 0;
          Exit;
        End;
        If Not R.IsStatic And (R.K <> RK_CONST) Then
        Begin
          If T <> CurOwner Then
            If Not IsSubclass(CurOwner, T) Then
            Begin
              ErrorAt(N^.Ln, N^.Cl, 38, 'Impossible d''acc' + #130 + 'der ' + #133 + ' un membre non statique du type externe ''' + TypeName(T) + '''');
              Exit;
            End;
          ImplicitThis(R, N);
        End;
        Exit;
      End;
    End;
    T := Ty^[T]^.Outer;
  End;
  { membres globaux (Zero C#) }
  If (TGlobal > 0) Then
  Begin
    M := FindOwnMember(TGlobal, N^.N);
    If (M <> Nil) And Opt.Strict And (CurOwner <> TGlobal) Then
      ErrorAt(N^.Ln, N^.Cl, 8801, 'Impossible d''utiliser ''' + NameOf(N^.N) + ''' (d' + #130 + 'clar' + #130 + ' dans les instructions de niveau sup' + #130 + 'rieur) dans ce contexte');
    If M <> Nil Then
    Begin
      SetMember(R, M);
      R.TArgs := N^.L;
      If R.K = RK_MGROUP Then R.GTy := TGlobal;
      If (M^.Kind = MK_FIELD) And (M^.Ty = 0) Then R.Ty := 0;
      Exit;
    End;
  End;
  M := UsingStaticFind(N^.N);
  If M <> Nil Then
  Begin
    SetMember(R, M);
    R.TArgs := N^.L;
    If R.K = RK_MGROUP Then R.GTy := M^.Owner;
    Exit;
  End;
  { type }
  D := NameAsType(N);
  If D > 0 Then Begin R.K := RK_TYPE; R.Ty := D; Exit; End;
  { espace de noms }
  If NsKnown(N^.N) Then Begin R.K := RK_NS; R.Ns := N^.N; Exit; End;
  { methode d'extension appelee sans recepteur : non ; erreur }
  ErrorAt(N^.Ln, N^.Cl, 103, 'Le nom ''' + NameOf(N^.N) + ''' n''existe pas dans le contexte actuel');
  R.K := RK_VALUE; R.Ty := TError;
End;

Procedure ResolveMember(N : PNode; Var R : TRes);
Var S : TRes; M : PMember; T, NsN, K : LongInt; Tn : PNode; Lb : LongInt;
Begin
  FillChar(S, SizeOf(S), 0);
  { a.b.c : espace de noms ou type }
  If N^.A^.K In [NK_NAME, NK_MEMBER, NK_TYPEREF] Then
  Begin
    If (N^.A^.K = NK_NAME) And (N^.A^.L = Nil) And (FindLocal(N^.A^.N) <> Nil) Then
    Begin
      MakeRecv(N^.A, R);
    End
    Else
    Begin
      NsN := DottedName(N^.A);
      ResolveExpr(N^.A, S, 0);
      If S.K = RK_NS Then
      Begin
        NsN := NsCombine(S.Ns, N^.N);
        T := FindTypeIn(S.Ns, 0, N^.N, ListLen(N^.L));
        If T > 0 Then
        Begin
          If N^.L <> Nil Then
          Begin
            Tn := NewNode(NK_TYPE, N^.Ln, N^.Cl);
            Tn^.Op := TS_NAME; Tn^.N := N^.N; Tn^.L := N^.L;
            Tn^.A := NewNode(NK_TYPE, N^.Ln, N^.Cl);
            Tn^.A^.Op := TS_NAME; Tn^.A^.N := S.Ns;
            T := ResolveTypeHere(Tn);
          End;
          R.K := RK_TYPE; R.Ty := T; Exit;
        End;
        If NsKnown(NsN) Then Begin R.K := RK_NS; R.Ns := NsN; Exit; End;
        ErrorAt(N^.Ln, N^.Cl, 234, 'Le nom de type ou d''espace de noms ''' + NameOf(N^.N) + ''' n''existe pas dans l''espace de noms ''' + NameOf(S.Ns) + '''');
        R.K := RK_VALUE; R.Ty := TError; Exit;
      End;
      If S.K = RK_TYPE Then
      Begin
        T := S.Ty;
        { type imbrique }
        K := FindNested(T, N^.N, ListLen(N^.L));
        If K > 0 Then
        Begin
          If N^.L <> Nil Then
          Begin
            Tn := NewNode(NK_TYPE, N^.Ln, N^.Cl);
            Tn^.Op := TS_NAME; Tn^.N := N^.N; Tn^.L := N^.L;
            Inc(Suppress);
            K := ResolveTypeHere(Tn);
            Dec(Suppress);
          End;
          R.K := RK_TYPE; R.Ty := K; Exit;
        End;
        M := FindMember(T, N^.N);
        If M = Nil Then M := FindMethod(T, N^.N, -1);
        If M = Nil Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 117, '''' + TypeName(T) + ''' ne contient pas de d' + #130 + 'finition pour ''' + NameOf(N^.N) + '''');
          R.K := RK_VALUE; R.Ty := TError; Exit;
        End;
        SetMember(R, M);
        R.TArgs := N^.L;
        R.RKind := 0;
        If R.K = RK_MGROUP Then R.GTy := T
        Else If Not R.IsStatic And (R.K <> RK_CONST) Then
          ErrorAt(N^.Ln, N^.Cl, 120, 'Une r' + #130 + 'f' + #130 + 'rence d''objet est requise pour le membre non statique ''' + TypeName(T) + '.' + NameOf(N^.N) + '''');
        Exit;
      End;
      { valeur : recepteur }
      If S.K = RK_LOCAL Then
      Begin
        R.RKind := 1; R.RL := S.L; R.RTy := S.Ty; S.L^.Used := True;
      End
      Else
      Begin
        { recalcul : MakeRecv evalue de nouveau ; on utilise S }
        If IsValueType(S.Ty) And (S.K In [RK_FIELD, RK_ELEM]) Then
        Begin
          { adresse }
          If S.K = RK_FIELD Then
          Begin
            If S.IsStatic Then Begin EmGuard(S.M^.Owner); Emit(IR_PUSHBSS, S.M^.Ofs, 0, 0); End
            Else
            Begin
              EmRecv(S);
              If (S.RKind > 0) And Not IsValueType(S.RTy) Then Emit(IR_NULLCHK, 0, 0, 0);
              If S.M^.Ofs <> 0 Then Emit(IR_ADDI, S.M^.Ofs, 0, 0);
            End;
          End
          Else
          Begin
            Emit(IR_LDLOC, S.RTmp, M_I4, 4);
            Emit(IR_LDLOC, S.ArgTmp[0], M_I4, 4);
            Emit(IR_ELEMA, TypeSize(S.Ty), 1, 0);
          End;
        End
        Else
        Begin
          LoadRes(S);
          If IsValueType(S.Ty) Then
          Begin
            R.RTmp := TempOf(S.Ty);
            EmSt(R.RTmp, S.Ty);
            Emit(IR_LDLOCA, R.RTmp, 0, 0);
          End;
        End;
        R.RTmp := FrameAlloc(4);
        Emit(IR_STLOC, R.RTmp, M_I4, 4);
        R.RKind := 2; R.RTy := S.Ty;
      End;
    End;
  End
  Else
    MakeRecv(N^.A, R);
  T := R.RTy;
  If (T = TError) Or (T <= 0) Then Begin R.K := RK_VALUE; R.Ty := TError; R.RKind := 0; Exit; End;
  { ?. : si nul, resultat nul }
  If N^.Op = 1 Then R.NullCond := True;
  If IsNullableT(T) And (N^.Op = 1) Then
  Begin
    { a?.b sur T? : membre de T }
  End;
  If Ty^[T]^.Kind = TY_TPARAM Then
  Begin
    R.K := RK_VALUE; R.Ty := TError; Exit;
  End;
  If (Ty^[T]^.Kind = TY_ARRAY) And (N^.N = N_LENGTH) Then
  Begin
    R.K := RK_VALUE; R.Ty := TInt;
    EmRecv(R);
    Emit(IR_ARRLEN, 0, 0, 0);
    R.RKind := 0;
    Exit;
  End;
  M := FindMember(T, N^.N);
  If (M = Nil) And (Ty^[T]^.TupNames <> Nil) Then
  Begin
    { element nomme d'un tuple : ItemN }
    Tn := Ty^[T]^.TupNames; K := 1;
    While (Tn <> Nil) And (Tn^.Y <> N^.N) Do Begin Tn := Tn^.Nx; Inc(K); End;
    If Tn <> Nil Then M := FindMember(T, NameId('Item' + IStr(K)));
  End;
  If (M = Nil) Or (M^.Kind In [MK_METHOD, MK_CTOR]) Then
  Begin
    M := FindMethod(T, N^.N, -1);
    If (M = Nil) And (Ty^[T]^.Kind = TY_IFACE) Then M := FindMethod(TObject, N^.N, -1);
    If (M = Nil) And (Ty^[T]^.Kind = TY_ARRAY) And (N^.N = N_LENGTH) Then
    Begin
      R.K := RK_VALUE; R.Ty := TInt;
      EmRecv(R);
      Emit(IR_ARRLEN, 0, 0, 0);
      R.RKind := 0;
      Exit;
    End;
    If M = Nil Then
    Begin
      { methode d'extension ? }
      R.K := RK_MGROUP; R.Name := N^.N; R.GTy := 0; R.Ext := True; R.Ty := TMGroup;
      R.TArgs := N^.L;
      Exit;
    End;
  End;
  SetMember(R, M);
  R.TArgs := N^.L;
  If R.K = RK_MGROUP Then
  Begin
    R.GTy := T; R.Ext := True;
  End
  Else If R.IsStatic And (R.K <> RK_CONST) Then
    ErrorAt(N^.Ln, N^.Cl, 176, 'Le membre ''' + TypeName(M^.Owner) + '.' + NameOf(M^.Name) + ''' est statique : utilisez le nom du type');
End;

{ ---------------- chargement / rangement ---------------- }

Procedure EmCallGetter(Var R : TRes);
Var G : PMember;
Begin
  G := R.M^.Getter;
  If G = Nil Then
  Begin
    ErrorAt(0, 0, 154, 'La propri' + #130 + 't' + #130 + ' ''' + NameOf(R.M^.Name) + ''' ne peut pas ' + #136 + 'tre lue');
    Exit;
  End;
  If Not R.IsStatic Then EmRecvNC(R)
  Else EmGuard(R.M^.Owner);
  EmCallM(G, 0, Nil, Not R.IsBase);
End;

{ adresse d'un element de tableau a plusieurs dimensions }
Procedure EmElemMAddr(Var R : TRes);
Var I : LongInt;
Begin
  Emit(IR_LDLOC, R.RTmp, M_I4, 4);
  For I := 0 To R.NArgs - 1 Do Emit(IR_LDLOC, R.ArgTmp[I], M_I4, 4);
  Emit(IR_ELEMAM, TypeSize(R.Ty), R.NArgs, 0);
End;

Procedure LoadRes(Var R : TRes);
Var I : LongInt; M, SM : PMember;
Begin
  Case R.K Of
    RK_VALUE : ;
    RK_LOCAL :
      Begin
        R.L^.Used := True;
        EmLoadLocal(R.L);
      End;
    RK_CONST :
      Begin
        Case R.CV.K Of
          CK_INT : If Is64(UnderT(R.Ty)) Then Emit(IR_PUSHL, LongInt(R.CV.I), LongInt(R.CV.I Shr 32), 0)
                   Else Emit(IR_PUSHI, LongInt(R.CV.I), 0, 0);
          CK_REAL :
            Begin
              Emit(IR_PUSHR, 0, 0, 0);
              If NoEmit = 0 Then Move(R.CV.D, IR^[IRCnt - 1].A, 8);
            End;
          CK_STR : EmPushLit(R.CV.S);
          CK_NULL : Emit(IR_PUSHI, 0, 0, 0);
        End;
      End;
    RK_FIELD :
      Begin
        M := R.M;
        If M^.Flags And MF_STATIC <> 0 Then
        Begin
          EmGuard(M^.Owner);
          If (M^.Ty = 0) Then
          Begin
            R.Ty := TError; Exit;
          End;
          Emit(IR_LDBSS, M^.Ofs, MemKind(M^.Ty), TypeSize(M^.Ty));
        End
        Else
        Begin
          EnsureType(M^.Owner, 5);
          EmRecv(R);
          If Not IsValueType(R.RTy) And Not ((R.RKind = 1) And (R.RL^.Name = KW_THIS)) Then Emit(IR_NULLCHK, 0, 0, 0);
          EmLdInd(M^.Ofs, M^.Ty);
        End;
      End;
    RK_PROP :
      Begin
        If R.M^.NP > 0 Then
        Begin
          { indexeur : arguments puis recepteur (this en dernier) }
          If R.M^.Getter = Nil Then Exit;
          For I := 0 To R.NArgs - 1 Do EmLd(R.ArgTmp[I], R.ArgTy[I]);
          If Not R.IsStatic Then EmRecvNC(R);
          EmCallM(R.M^.Getter, 0, Nil, Not R.IsBase);
        End
        Else If R.M^.AutoProp And (R.M^.Field <> Nil) And (R.M^.Flags And (MF_VIRTUAL Or MF_ABSTRACT Or MF_OVERRIDE) = 0) And
                (Ty^[R.M^.Owner]^.Kind <> TY_IFACE) Then
        Begin
          SM := R.M;
          R.K := RK_FIELD; R.M := R.M^.Field;
          LoadRes(R);
          R.K := RK_PROP; R.M := SM;
        End
        Else EmCallGetter(R);
      End;
    RK_ELEM :
      Begin
        Emit(IR_LDLOC, R.RTmp, M_I4, 4);
        Emit(IR_LDLOC, R.ArgTmp[0], M_I4, 4);
        Emit(IR_ELEMA, TypeSize(R.Ty), 1, 0);
        EmLdInd(0, R.Ty);
      End;
    RK_ELEMM :
      Begin
        EmElemMAddr(R);
        EmLdInd(0, R.Ty);
      End;
    RK_ADDR :
      Begin
        Emit(IR_LDLOC, R.RTmp, M_I4, 4);
        EmLdInd(0, R.Ty);
      End;
    RK_EVENT : EmCallGetter(R);
    RK_TYPE :
      Begin
        ErrorAt(0, 0, 119, '''' + TypeName(R.Ty) + ''' est un type, ce qui n''est pas valide dans ce contexte');
        R.Ty := TError;
      End;
    RK_NS :
      Begin
        ErrorAt(0, 0, 118, '''' + NameOf(R.Ns) + ''' est un espace de noms mais est utilis' + #130 + ' comme une variable');
        R.Ty := TError;
      End;
  End;
End;

{ adresse (pour ref/out et les structures) ; Faux si non adressable }
Function AddrRes(Var R : TRes) : Boolean;
Var M : PMember;
Begin
  AddrRes := True;
  Case R.K Of
    RK_LOCAL : Begin R.L^.Used := True; R.L^.Assigned := True; EmAddrLocal(R.L); End;
    RK_FIELD :
      Begin
        M := R.M;
        If M^.Flags And MF_STATIC <> 0 Then Begin EmGuard(M^.Owner); Emit(IR_PUSHBSS, M^.Ofs, 0, 0); End
        Else
        Begin
          EnsureType(M^.Owner, 5);
          EmRecv(R);
          If Not IsValueType(R.RTy) Then Emit(IR_NULLCHK, 0, 0, 0);
          If M^.Ofs <> 0 Then Emit(IR_ADDI, M^.Ofs, 0, 0);
        End;
      End;
    RK_ELEM :
      Begin
        Emit(IR_LDLOC, R.RTmp, M_I4, 4);
        Emit(IR_LDLOC, R.ArgTmp[0], M_I4, 4);
        Emit(IR_ELEMA, TypeSize(R.Ty), 1, 0);
      End;
    RK_ELEMM : EmElemMAddr(R);
    RK_ADDR : Emit(IR_LDLOC, R.RTmp, M_I4, 4);
  Else AddrRes := False;
  End;
End;
{ ==================================================================== }
{ 8d : appels de methodes, resolution des surcharges, inference         }
{ ==================================================================== }

Var
  CallRetTmp : LongInt;

Function IntrRet(M : PMember; NMTA : LongInt; MTA : PLongArr) : LongInt;
Begin
  If NMTA > 0 Then IntrRet := SubstType(M^.Ty, MethodEnv(M, NMTA, MTA, Nil)) Else IntrRet := M^.Ty;
End;

Procedure EmIntrinsic(M : PMember; NMTA : LongInt; MTA : PLongArr); Forward;

{ octets d'arguments d'une methode (sans this) }
Function ArgBytesOf(M : PMember; Env : PTEnv) : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To M^.NP - 1 Do
    If M^.P^[I].Mode In [PM_REF, PM_OUT, PM_IN] Then Inc(S, 4)
    Else Inc(S, VSize(SubstType(M^.P^[I].Ty, Env)));
  ArgBytesOf := S;
End;

Function IsVirtualM(M : PMember) : Boolean;
Begin
  IsVirtualM := (M^.Flags And (MF_VIRTUAL Or MF_ABSTRACT Or MF_OVERRIDE) <> 0) And (M^.Flags And MF_STATIC = 0);
End;

{ appel : arguments et this deja empiles }
Procedure EmCallM(M : PMember; NMTA : LongInt; MTA : PLongArr; Virt : Boolean);
Var Ret, VK, F, Tmp, ThisOfs, I : LongInt; Env : PTEnv; O : LongInt;
Begin
  If M^.Intr > 0 Then Begin EmIntrinsic(M, NMTA, MTA); Exit; End;
  Env := MethodEnv(M, NMTA, MTA, Nil);
  Ret := SubstType(M^.Ty, Env);
  VK := VKOf(Ret);
  If M^.Dll > 0 Then
  Begin
    { DllImport : arguments de 32 bits }
    Emit4(IR_CALLIMP, ImportIndex(M^.Dll, M^.Entry), M^.NP, Ord(M^.Dll = NameId('KERNEL32')) Or Ord(M^.Dll = NameId('USER32')), VK);
    Exit;
  End;
  O := M^.Owner;
  EnsureType(O, 6);
  Tmp := 0;
  ThisOfs := 0;
  If VK = VK_ST Then
  Begin
    Tmp := TempOf(Ret);
    Emit(IR_LDLOCA, Tmp, 0, 0);
    ThisOfs := 4;
  End;
  If (M^.Flags And MF_STATIC = 0) And Virt And (Ty^[O]^.Kind = TY_IFACE) And (M^.ISlot >= 0) Then
    Emit4(IR_CALLI, O, M^.ISlot, VK, ThisOfs)
  Else If Virt And IsVirtualM(M) And (M^.VSlot >= 0) And Not IsValueType(O) And (Ty^[O]^.Kind <> TY_IFACE) Then
    Emit4(IR_CALLV, M^.VSlot, VK, 0, ThisOfs)
  Else
  Begin
    If (M^.Flags And MF_ABSTRACT <> 0) Then
      ErrorAt(0, 0, 205, 'Impossible d''appeler directement un membre abstrait ''' + NameOf(M^.Name) + '''');
    F := FuncFor(M, NMTA, MTA);
    Emit(IR_CALL, F, VK, VSize(Ret));
  End;
  If VK = VK_ST Then EmLd(Tmp, Ret);
End;

{ ---------------- objets, tableaux, boites ---------------- }

Procedure EmBox(T : LongInt);
Var Tmp, Lb, Lb2 : LongInt; M : PMember;
Begin
  If IsNullableT(T) Then
  Begin
    Tmp := TempOf(T);
    EmSt(Tmp, T);
    Lb := NewLabel; Lb2 := NewLabel;
    Emit(IR_LDLOC, Tmp, M_U1, 1);
    Emit(IR_JF, Lb, 0, 0);
    M := FindMember(T, NameId('value'));
    EmLd(Tmp + M^.Ofs, NullableArg(T));
    EmBox(NullableArg(T));
    Emit(IR_JMP, Lb2, 0, 0);
    EmitLabel(Lb);
    Emit(IR_PUSHI, 0, 0, 0);
    EmitLabel(Lb2);
    Exit;
  End;
  EnsureType(T, 6);
  Ty^[T]^.NeedVT := True;
  Emit(IR_BOX, T, TypeSize(T), 0);
End;

Function FindCtors(T : LongInt) : PMember;
Var M : PMember; D : PMember;
Begin
  EnsureType(T, 4);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If M^.Kind = MK_CTOR Then Begin FindCtors := M; Exit; End;
    M := M^.Next;
  End;
  { constructeur par defaut }
  D := NewMember(MK_CTOR, N_CTOR, T);
  D^.Flags := MF_PUBLIC; D^.Ty := TVoid; D^.Ctx := Ty^[T]^.Ctx;
  If Ty^[T]^.Flags And TF_ABSTRACT <> 0 Then D^.Flags := MF_PROTECTED;
  AddMember(T, D);
  FindCtors := D;
End;

{ objet neuf : la reference est empilee (constructeur deja appele par l'appelant) }
Procedure EmNewObj(T : LongInt; Ctor : PMember);
Begin
  EnsureType(T, 6);
  Ty^[T]^.NeedVT := True;
  EmGuard(T);
  Emit(IR_NEWOBJ, T, 0, 0);
End;

Function ElemOfArr(T : LongInt) : LongInt;
Begin
  ElemOfArr := Ty^[T]^.Elem;
End;

{ nouveau tableau a une dimension : la longueur est en pile }
Procedure EmNewArr(AT : LongInt);
Begin
  EnsureType(AT, 6);
  Ty^[AT]^.NeedVT := True;
  Emit(IR_NEWARR, AT, TypeSize(Ty^[AT]^.Elem), 0);
End;

{ ---------------- inference des types generiques ---------------- }

Type
  TInfer = Record
    N, Base : LongInt;
    T : Array[0..15] Of LongInt;
  End;

Function InferAll(Var I : TInfer) : Boolean;
Var K : LongInt;
Begin
  InferAll := True;
  For K := 0 To I.N - 1 Do If I.T[K] <= 0 Then InferAll := False;
End;

Function MentionsTP(T : LongInt; Var I : TInfer) : Boolean;
Var K : LongInt;
Begin
  MentionsTP := False;
  If T <= 0 Then Exit;
  If (Ty^[T]^.Kind = TY_TPARAM) And (T >= I.Base) And (T < I.Base + I.N) Then Begin MentionsTP := True; Exit; End;
  If Ty^[T]^.Flags And TF_HASTP = 0 Then Exit;
  If Ty^[T]^.Kind = TY_ARRAY Then Begin MentionsTP := MentionsTP(Ty^[T]^.Elem, I); Exit; End;
  For K := 0 To Ty^[T]^.NTA - 1 Do If MentionsTP(Ty^[T]^.TA^[K], I) Then Begin MentionsTP := True; Exit; End;
End;

Function SubstInfer(T : LongInt; Var I : TInfer) : LongInt;
Var E : PTEnv; K : LongInt;
Begin
  E := NewEnv(I.N, Nil);
  For K := 0 To I.N - 1 Do
  Begin
    E^.Names^[K] := -(I.Base + K);
    If I.T[K] > 0 Then E^.Types^[K] := I.T[K] Else E^.Types^[K] := I.Base + K;
  End;
  SubstInfer := SubstType(T, E);
End;

Procedure Infer(P, A : LongInt; Var I : TInfer);
Var K, B, D : LongInt;
Begin
  If (P <= 0) Or (A <= 0) Or (A = TNull) Or (A = TError) Then Exit;
  If (Ty^[P]^.Kind = TY_TPARAM) And (P >= I.Base) And (P < I.Base + I.N) Then
  Begin
    K := P - I.Base;
    If I.T[K] <= 0 Then I.T[K] := A
    Else If (I.T[K] <> A) And (ImplConv(I.T[K], A) In [CV_NUM, CV_REF]) Then I.T[K] := A;
    Exit;
  End;
  If Ty^[P]^.Flags And TF_HASTP = 0 Then Exit;
  If Ty^[P]^.Kind = TY_ARRAY Then
  Begin
    If Ty^[A]^.Kind = TY_ARRAY Then Infer(Ty^[P]^.Elem, Ty^[A]^.Elem, I);
    Exit;
  End;
  D := Ty^[P]^.GenDef;
  If D <= 0 Then Exit;
  If IsNullableT(P) And Not IsNullableT(A) Then Begin Infer(Ty^[P]^.TA^[0], A, I); Exit; End;
  { A, ses bases, ses interfaces }
  B := A;
  While B > 0 Do
  Begin
    If Ty^[B]^.GenDef = D Then
    Begin
      For K := 0 To Ty^[P]^.NTA - 1 Do Infer(Ty^[P]^.TA^[K], Ty^[B]^.TA^[K], I);
      Exit;
    End;
    EnsureType(B, 2);
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base;
  End;
  EnsureType(A, 2);
  If Ty^[A]^.Kind = TY_ARRAY Then
  Begin
    { T[] vu comme IEnumerable<T> }
    If Ty^[P]^.NTA = 1 Then Infer(Ty^[P]^.TA^[0], Ty^[A]^.Elem, I);
    Exit;
  End;
  For K := 0 To Ty^[A]^.NIf - 1 Do
    If Ty^[Ty^[A]^.Ifs^[K]]^.GenDef = D Then
    Begin
      B := Ty^[A]^.Ifs^[K];
      For D := 0 To Ty^[P]^.NTA - 1 Do Infer(Ty^[P]^.TA^[D], Ty^[B]^.TA^[D], I);
      Exit;
    End;
End;

{ ---------------- surcharges ---------------- }

Type
  TCand = Record
    M : PMember;
    Map : Array[0..MAXARGS - 1] Of LongInt;   { argument de chaque parametre (-1 : defaut) }
    Expanded : Boolean;
    NMTA : LongInt;
    MTA : Array[0..15] Of LongInt;
    ExtRecv : Boolean;
    Score : LongInt;
  End;

Type
  PCallCtx = ^TCallCtx;
  TCallCtx = Record
    Args : TArgList;
    NArgs : LongInt;
    Cands : Array[0..63] Of TCand;
    NCands : LongInt;
  End;

Var
  CC : PCallCtx;

Function ParamTy(Var C : TCand; I : LongInt) : LongInt;
Var Inf : TInfer; K : LongInt;
Begin
  If C.NMTA = 0 Then Begin ParamTy := C.M^.P^[I].Ty; Exit; End;
  Inf.N := C.NMTA; Inf.Base := C.M^.TPBase;
  For K := 0 To C.NMTA - 1 Do Inf.T[K] := C.MTA[K];
  ParamTy := SubstInfer(C.M^.P^[I].Ty, Inf);
End;

{ argument A convertible en T }
Function ArgFits(Var A : TArgInfo; T : LongInt) : Boolean;
Var K : LongInt; R : TRes;
Begin
  ArgFits := False;
  If A.Ty = TLambda Then
  Begin
    ArgFits := IsDelegateT(T) And LambdaCompatible(A.N, T);
    Exit;
  End;
  If A.Ty = TMGroup Then
  Begin
    If Not IsDelegateT(T) Then Exit;
    FillChar(R, SizeOf(R), 0);
    Inc(NoEmit); Inc(Suppress);
    ResolveExpr(A.N, R, 0);
    Dec(NoEmit); Dec(Suppress);
    ArgFits := (R.K = RK_MGROUP) And (MGroupCompatible(R, T) <> Nil);
    Exit;
  End;
  K := ImplConv(A.Ty, T);
  If K <> CV_NONE Then Begin ArgFits := True; Exit; End;
  { constante entiere implicite }
  If A.IsC And (A.CV.K = CK_INT) And IsIntegral(A.Ty) And IsIntegral(T) And ConstFits(A.CV.I, T) And
     (UnderT(A.Ty) = A.Ty) Then ArgFits := True;
  If A.IsC And (A.CV.K = CK_INT) And (A.CV.I = 0) And (Ty^[T]^.Kind = TY_ENUM) And IsIntegral(A.Ty) Then ArgFits := True;
  If (A.N <> Nil) And (A.Ty > 0) Then
    If (Ty^[A.Ty]^.Kind = TY_ARRAY) And (A.N^.K = NK_ARRINIT) Then ArgFits := Ty^[T]^.Kind In [TY_ARRAY, TY_CLASS, TY_IFACE];
End;

{ essai d'un candidat ; Faux s'il ne convient pas }
Function TryCand(Var C : TCand; HasRecvArg : Boolean; TArgs : PNode) : Boolean;
Var I, J, NP, Fixed, PI : LongInt; Used : Array[0..MAXARGS - 1] Of Boolean; M : PMember;
    Inf : TInfer; T, DT : LongInt; Inv : PMember; Pass : LongInt; Tn : PNode;
Begin
  TryCand := False;
  M := C.M;
  NP := M^.NP;
  If NP > MAXARGS Then Exit;
  For I := 0 To NP - 1 Do C.Map[I] := -1;
  For I := 0 To CC^.NArgs - 1 Do Used[I] := False;
  C.Expanded := False;
  { arguments positionnels }
  PI := 0;
  For I := 0 To CC^.NArgs - 1 Do
  Begin
    If CC^.Args[I].Name <> 0 Then Break;
    If PI >= NP Then Exit;
    If (M^.P^[PI].Mode = PM_PARAMS) And (PI = NP - 1) Then
    Begin
      { params : forme normale si un seul argument convertible en tableau, sinon etendue }
      If (I = CC^.NArgs - 1) And (CC^.Args[I].Ty <> TNull) And (Ty^[CC^.Args[I].Ty]^.Kind = TY_ARRAY) Then
      Begin
        C.Map[PI] := I; Used[I] := True; Inc(PI);
      End
      Else If (I = CC^.NArgs - 1) And (CC^.Args[I].Ty = TNull) Then
      Begin
        C.Map[PI] := I; Used[I] := True; Inc(PI);
      End
      Else
      Begin
        C.Expanded := True;
        C.Map[PI] := I;
        For J := I To CC^.NArgs - 1 Do Used[J] := True;
        PI := NP;
      End;
      Break;
    End;
    C.Map[PI] := I; Used[I] := True;
    Inc(PI);
  End;
  { arguments nommes }
  For I := 0 To CC^.NArgs - 1 Do
    If Not Used[I] Then
    Begin
      If CC^.Args[I].Name = 0 Then Exit;
      J := 0;
      While (J < NP) And (M^.P^[J].Name <> CC^.Args[I].Name) Do Inc(J);
      If (J >= NP) Or (C.Map[J] >= 0) Then Exit;
      C.Map[J] := I; Used[I] := True;
    End;
  { parametres sans argument : valeur par defaut ou params vide }
  For I := 0 To NP - 1 Do
    If C.Map[I] < 0 Then
    Begin
      If (M^.P^[I].Mode = PM_PARAMS) Then C.Expanded := True
      Else If M^.P^[I].Def = Nil Then Exit;
    End;
  { modes ref/out }
  For I := 0 To NP - 1 Do
    If (C.Map[I] >= 0) And Not (C.Expanded And (I = NP - 1)) Then
    Begin
      J := CC^.Args[C.Map[I]].Mode;
      If (M^.P^[I].Mode In [PM_REF, PM_OUT]) <> (J In [PM_REF, PM_OUT]) Then Exit;
    End;
  { types generiques }
  C.NMTA := M^.NTP;
  If M^.NTP > 0 Then
  Begin
    If M^.NTP > 16 Then Exit;
    Inf.N := M^.NTP; Inf.Base := M^.TPBase;
    For I := 0 To 15 Do Inf.T[I] := 0;
    If TArgs <> Nil Then
    Begin
      If ListLen(TArgs) <> M^.NTP Then Exit;
      Tn := TArgs;
      For I := 0 To M^.NTP - 1 Do Begin Inf.T[I] := ResolveTypeHere(Tn); Tn := Tn^.Nx; End;
    End
    Else
    Begin
      For Pass := 0 To 2 Do
        For I := 0 To NP - 1 Do
          If C.Map[I] >= 0 Then
          Begin
            T := M^.P^[I].Ty;
            If C.Expanded And (I = NP - 1) Then
            Begin
              If Ty^[T]^.Kind = TY_ARRAY Then T := Ty^[T]^.Elem;
              For J := C.Map[I] To CC^.NArgs - 1 Do
                If (CC^.Args[J].Ty <> TLambda) And (CC^.Args[J].Ty <> TMGroup) Then Infer(T, CC^.Args[J].Ty, Inf);
            End
            Else If CC^.Args[C.Map[I]].Ty = TLambda Then
            Begin
              { lambda : types des parametres connus -> type de retour }
              If (Pass > 0) And IsDelegateT(T) And MentionsTP(T, Inf) Then
              Begin
                DT := SubstInfer(T, Inf);
                Inv := DelegateInvoke(DT);
                If Inv <> Nil Then
                Begin
                  J := 0;
                  For PI := 0 To Inv^.NP - 1 Do If MentionsTP(Inv^.P^[PI].Ty, Inf) Then J := 1;
                  If (J = 0) And MentionsTP(Inv^.Ty, Inf) Then
                  Begin
                    DT := LambdaRetType(CC^.Args[C.Map[I]].N, DT);
                    If (DT > 0) And (DT <> TVoid) And (DT <> TError) Then
                      Infer(DelegateInvoke(T)^.Ty, DT, Inf);
                  End;
                End;
              End;
            End
            Else If CC^.Args[C.Map[I]].Ty <> TMGroup Then Infer(T, CC^.Args[C.Map[I]].Ty, Inf);
          End;
    End;
    If Not InferAll(Inf) Then Exit;
    For I := 0 To M^.NTP - 1 Do C.MTA[I] := Inf.T[I];
  End;
  { convertibilite }
  For I := 0 To NP - 1 Do
    If C.Map[I] >= 0 Then
    Begin
      T := ParamTy(C, I);
      If C.Expanded And (I = NP - 1) Then
      Begin
        If Ty^[T]^.Kind <> TY_ARRAY Then Exit;
        For J := C.Map[I] To CC^.NArgs - 1 Do
          If Not ArgFits(CC^.Args[J], Ty^[T]^.Elem) Then Exit;
      End
      Else If M^.P^[I].Mode In [PM_REF, PM_OUT] Then
      Begin
        If (CC^.Args[C.Map[I]].Ty <> T) And (CC^.Args[C.Map[I]].N^.K <> NK_DECLX) And (T <> TError) Then Exit;
      End
      Else If Not ArgFits(CC^.Args[C.Map[I]], T) Then Exit;
    End;
  TryCand := True;
End;

{ C1 meilleur que C2 }
Function BetterCand(Var C1, C2 : TCand) : Boolean;
Var I, T1, T2, A : LongInt; B1, B2 : Boolean;
Begin
  B1 := False; B2 := False;
  For I := 0 To C1.M^.NP - 1 Do
    If (C1.Map[I] >= 0) And (I < C2.M^.NP) Then
    Begin
      A := C1.Map[I];
      T1 := ParamTy(C1, I);
      If C1.Expanded And (I = C1.M^.NP - 1) Then T1 := Ty^[T1]^.Elem;
      T2 := 0;
      For A := 0 To C2.M^.NP - 1 Do If C2.Map[A] = C1.Map[I] Then T2 := ParamTy(C2, A);
      If (T2 > 0) And C2.Expanded And (C2.Map[C2.M^.NP - 1] = C1.Map[I]) Then T2 := Ty^[T2]^.Elem;
      A := C1.Map[I];
      If (T2 <= 0) Or (T1 = T2) Then Continue;
      If CC^.Args[A].Ty = T1 Then B1 := True
      Else If CC^.Args[A].Ty = T2 Then B2 := True
      Else If BetterTarget(T1, T2) Then B1 := True
      Else If BetterTarget(T2, T1) Then B2 := True
      Else If (CC^.Args[A].Ty = TLambda) And IsDelegateT(T1) And IsDelegateT(T2) Then
      Begin
        { lambda : retour non void prefere }
        If (DelegateInvoke(T1)^.Ty <> TVoid) And (DelegateInvoke(T2)^.Ty = TVoid) And (LambdaRetType(CC^.Args[A].N, T1) <> TVoid) Then B1 := True;
        If (DelegateInvoke(T2)^.Ty <> TVoid) And (DelegateInvoke(T1)^.Ty = TVoid) And (LambdaRetType(CC^.Args[A].N, T2) <> TVoid) Then B2 := True;
      End;
    End;
  If B1 And Not B2 Then Begin BetterCand := True; Exit; End;
  If B2 And Not B1 Then Begin BetterCand := False; Exit; End;
  { egalite : non generique, forme normale, moins de defauts, plus derive }
  If (C1.M^.NTP = 0) <> (C2.M^.NTP = 0) Then Begin BetterCand := C1.M^.NTP = 0; Exit; End;
  If C1.Expanded <> C2.Expanded Then Begin BetterCand := Not C1.Expanded; Exit; End;
  If C1.M^.NP <> C2.M^.NP Then Begin BetterCand := C1.M^.NP < C2.M^.NP; Exit; End;
  If (C1.M^.Owner <> C2.M^.Owner) And IsSubclass(C1.M^.Owner, C2.M^.Owner) Then Begin BetterCand := True; Exit; End;
  BetterCand := False;
End;

{ informations sur les arguments d'un appel }
Procedure ArgsFrom(L : PNode; RecvTy : LongInt);
Var A : PNode; T : LongInt;
Begin
  CC^.NArgs := 0;
  If RecvTy > 0 Then
  Begin
    FillChar(CC^.Args[0], SizeOf(TArgInfo), 0);
    CC^.Args[0].Ty := RecvTy;
    CC^.NArgs := 1;
  End;
  A := L;
  While (A <> Nil) And (CC^.NArgs < MAXARGS) Do
  Begin
    FillChar(CC^.Args[CC^.NArgs], SizeOf(TArgInfo), 0);
    CC^.Args[CC^.NArgs].N := A^.A;
    CC^.Args[CC^.NArgs].Name := A^.N;
    CC^.Args[CC^.NArgs].Mode := A^.Op;
    If A^.A = Nil Then CC^.Args[CC^.NArgs].Ty := TError
    Else If A^.A^.K = NK_LAMBDA Then CC^.Args[CC^.NArgs].Ty := TLambda
    Else If A^.A^.K = NK_DECLX Then
    Begin
      If A^.A^.T <> Nil Then
      Begin
        If (A^.A^.T^.Op = TS_NAME) And (A^.A^.T^.N = N_VAR) Then CC^.Args[CC^.NArgs].Ty := TError
        Else CC^.Args[CC^.NArgs].Ty := ResolveTypeHere(A^.A^.T);
      End
      Else CC^.Args[CC^.NArgs].Ty := TError;
    End
    Else
    Begin
      CC^.Args[CC^.NArgs].IsC := EvalConst(A^.A, CC^.Args[CC^.NArgs].CV, T);
      If CC^.Args[CC^.NArgs].IsC Then CC^.Args[CC^.NArgs].Ty := T
      Else CC^.Args[CC^.NArgs].Ty := TypeOfX(A^.A, 0);
    End;
    Inc(CC^.NArgs);
    A := A^.Nx;
  End;
End;

{ ---------------- liste des candidats ---------------- }


Procedure AddCand(M : PMember);
Var I : LongInt;
Begin
  If CC^.NCands >= 64 Then Exit;
  { methode substituee deja presente }
  For I := 0 To CC^.NCands - 1 Do
    If (CC^.Cands[I].M^.Name = M^.Name) And SameSig(CC^.Cands[I].M, M) And (CC^.Cands[I].M^.Owner <> M^.Owner) And
       (IsVirtualM(M) Or (CC^.Cands[I].M^.Flags And MF_NEW <> 0) Or (Ty^[M^.Owner]^.Kind = TY_IFACE)) Then Exit;
  FillChar(CC^.Cands[CC^.NCands], SizeOf(TCand), 0);
  CC^.Cands[CC^.NCands].M := M;
  CC^.Cands[CC^.NCands].NMTA := 0;
  CC^.Cands[CC^.NCands].ExtRecv := False;
  Inc(CC^.NCands);
End;

Procedure CollectMethods(T, Name : LongInt; WantStatic, WantInst : Boolean);
Var M : PMember; B, K, I : LongInt;
Begin
  B := T; K := 0;
  While (B > 0) And (K < 64) Do
  Begin
    EnsureType(B, 4);
    M := Ty^[B]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Name = Name) And (M^.Kind = MK_METHOD) Then
        If ((M^.Flags And MF_STATIC <> 0) And WantStatic) Or ((M^.Flags And MF_STATIC = 0) And WantInst) Then AddCand(M);
      M := M^.Next;
    End;
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base; Inc(K);
  End;
  If (T > 0) And (Ty^[T]^.Kind = TY_IFACE) Then
  Begin
    For I := 0 To Ty^[T]^.NIf - 1 Do
    Begin
      M := Ty^[Ty^[T]^.Ifs^[I]]^.Mem;
      EnsureType(Ty^[T]^.Ifs^[I], 4);
      M := Ty^[Ty^[T]^.Ifs^[I]]^.Mem;
      While M <> Nil Do
      Begin
        If (M^.Name = Name) And (M^.Kind = MK_METHOD) And (M^.Flags And MF_STATIC = 0) Then AddCand(M);
        M := M^.Next;
      End;
    End;
    CollectMethods(TObject, Name, False, True);
  End;
End;

Procedure BuildExtList;
Var T : LongInt; M : PMember;
Begin
  ExtBuilt := True;
  For T := 1 To TyCnt Do
    If (Ty^[T]^.Flags And TF_STATIC <> 0) And (Ty^[T]^.Decl <> Nil) And (Ty^[T]^.GenDef = 0) And
       (Ty^[T]^.Flags And TF_GENDEF = 0) And (Ty^[T]^.Kind = TY_CLASS) Then
    Begin
      EnsureType(T, 4);
      M := Ty^[T]^.Mem;
      While M <> Nil Do
      Begin
        If (M^.Kind = MK_METHOD) And M^.IsExt Then
        Begin
          Grow(Pointer(ExtList), ExtCap, ExtCnt + 1, SizeOf(Pointer));
          ExtList^[ExtCnt] := M;
          Inc(ExtCnt);
        End;
        M := M^.Next;
      End;
    End;
End;

Procedure CollectExt(Name : LongInt);
Var I : LongInt;
Begin
  If Not ExtBuilt Then BuildExtList;
  For I := 0 To ExtCnt - 1 Do
    If PMember(ExtList^[I])^.Name = Name Then
    Begin
      AddCand(PMember(ExtList^[I]));
      If CC^.NCands > 0 Then CC^.Cands[CC^.NCands - 1].ExtRecv := True;
    End;
End;

{ choisit le meilleur candidat applicable ; -1 si aucun }
Function PickCand(TArgs : PNode) : LongInt;
Var I, Best : LongInt; Ok : Array[0..63] Of Boolean;
Begin
  Best := -1;
  For I := 0 To CC^.NCands - 1 Do
  Begin
    Ok[I] := TryCand(CC^.Cands[I], CC^.Cands[I].ExtRecv, TArgs);
    If Ok[I] Then
    Begin
      If Best < 0 Then Best := I
      Else If BetterCand(CC^.Cands[I], CC^.Cands[Best]) Then Best := I;
    End;
  End;
  PickCand := Best;
End;

{ ---------------- production des arguments ---------------- }

Procedure GenDefaultArg(P : PNode; T : LongInt);
Var C : TConst; CT : LongInt;
Begin
  If (P = Nil) Then Begin EmZero(T); Exit; End;
  If (P^.K = NK_DEFLIT) Or (P^.K = NK_DEFAULT) Or ((P^.K = NK_NULL) And IsNullableT(T)) Then
  Begin
    EmZero(T); Exit;
  End;
  If EvalConst(P, C, CT) Then GenConv(P, T)
  Else GenConv(P, T);
End;

Procedure GenArgAddr(A : PNode; T : LongInt);
Var R : TRes; L : PLocal; VT : LongInt;
Begin
  If A^.K = NK_DECLX Then
  Begin
    { out var x / out T x }
    VT := T;
    If (A^.T <> Nil) And Not ((A^.T^.Op = TS_NAME) And (A^.T^.N = N_VAR)) Then VT := ResolveTypeHere(A^.T);
    If A^.N = NameId('_') Then
    Begin
      Emit(IR_LDLOCA, TempOf(VT), 0, 0);
      Exit;
    End;
    L := DeclareLocal(A^.N, VT, A^.Ln, A^.Cl);
    L^.Assigned := True;
    EmAddrLocal(L);
    Exit;
  End;
  FillChar(R, SizeOf(R), 0);
  ResolveExpr(A, R, 0);
  If (R.K = RK_LOCAL) Then R.L^.Assigned := True;
  If Not AddrRes(R) Then
  Begin
    ErrorAt(A^.Ln, A^.Cl, 1510, 'Une valeur ref ou out doit ' + #136 + 'tre une variable assignable');
    Emit(IR_PUSHI, 0, 0, 0);
  End;
End;

{ empile les arguments du candidat C (sans le recepteur d'extension) }
Procedure GenArgs(Var C : TCand; First : LongInt);
Var I, J, T, NP, Cnt, ET, Tmp : LongInt; M : PMember; A : TArgList; NA : LongInt;
Begin
  M := C.M;
  NP := M^.NP;
  { copie : les appels imbriques reutilisent Args }
  NA := CC^.NArgs;
  For I := 0 To NA - 1 Do A[I] := CC^.Args[I];
  For I := First To NP - 1 Do
  Begin
    T := ParamTy(C, I);
    If C.Expanded And (I = NP - 1) Then
    Begin
      { tableau params }
      ET := Ty^[T]^.Elem;
      Cnt := 0;
      If C.Map[I] >= 0 Then Cnt := NA - C.Map[I];
      Emit(IR_PUSHI, Cnt, 0, 0);
      EmNewArr(T);
      If Cnt > 0 Then
      Begin
        Tmp := FrameAlloc(4);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        For J := 0 To Cnt - 1 Do
        Begin
          Emit(IR_LDLOC, Tmp, M_I4, 4);
          Emit(IR_PUSHI, J, 0, 0);
          Emit(IR_ELEMA, TypeSize(ET), 0, 0);
          GenConv(A[C.Map[I] + J].N, ET);
          EmStInd(0, ET);
        End;
        Emit(IR_LDLOC, Tmp, M_I4, 4);
      End;
    End
    Else If C.Map[I] < 0 Then GenDefaultArg(M^.P^[I].Def, T)
    Else If M^.P^[I].Mode In [PM_REF, PM_OUT] Then GenArgAddr(A[C.Map[I]].N, T)
    Else If M^.P^[I].Mode = PM_IN Then
    Begin
      { in : adresse d'une copie }
      Tmp := TempOf(T);
      GenConv(A[C.Map[I]].N, T);
      EmSt(Tmp, T);
      Emit(IR_LDLOCA, Tmp, 0, 0);
    End
    Else GenConv(A[C.Map[I]].N, T);
  End;
End;

Function CandRet(Var C : TCand) : LongInt;
Var Inf : TInfer; K : LongInt;
Begin
  If C.NMTA = 0 Then Begin CandRet := C.M^.Ty; Exit; End;
  Inf.N := C.NMTA; Inf.Base := C.M^.TPBase;
  For K := 0 To C.NMTA - 1 Do Inf.T[K] := C.MTA[K];
  CandRet := SubstInfer(C.M^.Ty, Inf);
End;

Procedure ReportNoOverload(N : PNode; Name : LongInt);
Var S : String; I : LongInt;
Begin
  If CC^.NCands = 0 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 1061, 'Aucune d' + #130 + 'finition pour ''' + NameOf(Name) + ''' n''a ' + #130 + 't' + #130 + ' trouv' + #130 + 'e');
    Exit;
  End;
  S := '';
  For I := 0 To CC^.NArgs - 1 Do
  Begin
    If I > 0 Then S := S + ', ';
    If CC^.Args[I].Ty = TLambda Then S := S + 'lambda' Else S := S + TypeName(CC^.Args[I].Ty);
  End;
  If CC^.NCands = 1 Then
    ErrorAt(N^.Ln, N^.Cl, 1503, 'Arguments incompatibles pour ''' + NameOf(Name) + '''(' + S + ')')
  Else
    ErrorAt(N^.Ln, N^.Cl, 1501, 'Aucune surcharge de ''' + NameOf(Name) + ''' ne prend ces arguments (' + S + ')');
End;
{ ==================================================================== }
{ 8e : resolution des expressions designatrices, rangement, appels,    }
{      constructeurs, delegues et lambdas                              }
{ ==================================================================== }

{ les contextes d'appel (gros) sont recycles : pile de contextes libres }
Var
  CCFree : Array[0..255] Of PCallCtx;
  CCFreeN : LongInt;

Procedure PushCC(Var Save : PCallCtx);
Begin
  Save := CC;
  If CCFreeN > 0 Then Begin Dec(CCFreeN); CC := CCFree[CCFreeN]; End
  Else New(CC);
  CC^.NArgs := 0; CC^.NCands := 0;
End;

Procedure PopCC(Save : PCallCtx);
Begin
  If CCFreeN < 256 Then Begin CCFree[CCFreeN] := CC; Inc(CCFreeN); End
  Else Dispose(CC);
  CC := Save;
End;

Function DlgOfs(Const Nm : String) : LongInt;
Var M : PMember;
Begin
  M := FindMember(TDelegate, NameId(Nm));
  EnsureType(TDelegate, 5);
  If M <> Nil Then DlgOfs := M^.Ofs Else DlgOfs := 4;
End;

Function DelegateInvoke(DT : LongInt) : PMember;
Begin
  DelegateInvoke := Nil;
  If Not IsDelegateT(DT) Then Exit;
  DelegateInvoke := FindOwnMember(DT, N_INVOKE);
End;

{ indice converti en int ; ^k : longueur - k (tableau dans ArrTmp) }
Procedure GenIndex(A : PNode; ArrTmp : LongInt);
Var T : LongInt;
Begin
  If (A^.K = NK_FROMEND) And (ArrTmp <> 0) Then
  Begin
    Emit(IR_LDLOC, ArrTmp, M_I4, 4);
    Emit(IR_ARRLEN, 0, 0, 0);
    GenConv(A^.A, TInt);
    Emit(IR_BIN, BO_SUB, OK_I4, 0);
    Exit;
  End;
  T := TypeOfX(A, 0);
  If (T = TLong) Or (T = TULong) Or (T = TUInt) Then
  Begin
    GenExpr(A, 0);
    EmNumConv(T, TInt, True);
  End
  Else GenConv(A, TInt);
End;

Procedure ResolveIndex(N : PNode; Var R : TRes);
Var T, I, K : LongInt; P : PMember; A : PNode; S : PCallCtx; C : TCand; Best : LongInt; B : LongInt;
Begin
  MakeRecv(N^.A, R);
  T := R.RTy;
  If N^.Op = 1 Then R.NullCond := True;
  If (T <= 0) Or (T = TError) Then Begin R.K := RK_VALUE; R.Ty := TError; Exit; End;
  If Ty^[T]^.Kind = TY_ARRAY Then
  Begin
    R.Ty := Ty^[T]^.Elem;
    K := ListLen(N^.L);
    If K <> Ty^[T]^.Rank Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 22, 'Nombre d''indices incorrect dans [], ' + IStr(Ty^[T]^.Rank) + ' attendu(s)');
      R.K := RK_VALUE; R.Ty := TError; Exit;
    End;
    { le tableau dans un temporaire }
    If R.RKind = 1 Then
    Begin
      EmRecv(R);
      R.RTmp := FrameAlloc(4);
      Emit(IR_STLOC, R.RTmp, M_I4, 4);
      R.RKind := 2;
    End;
    A := N^.L;
    For I := 0 To K - 1 Do
    Begin
      If I >= 8 Then Break;
      GenIndex(A^.A, R.RTmp);
      R.ArgTmp[I] := FrameAlloc(4);
      R.ArgTy[I] := TInt;
      Emit(IR_STLOC, R.ArgTmp[I], M_I4, 4);
      A := A^.Nx;
    End;
    R.NArgs := K;
    If K = 1 Then R.K := RK_ELEM Else R.K := RK_ELEMM;
    Exit;
  End;
  { indexeur : propriete Item }
  PushCC(S);
  B := T;
  While (B > 0) And (CC^.NCands < 60) Do
  Begin
    EnsureType(B, 4);
    P := Ty^[B]^.Mem;
    While P <> Nil Do
    Begin
      If (P^.Kind = MK_PROP) And (P^.NP > 0) Then AddCand(P);
      P := P^.Next;
    End;
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base;
  End;
  If Ty^[T]^.Kind = TY_IFACE Then
    For I := 0 To Ty^[T]^.NIf - 1 Do
    Begin
      EnsureType(Ty^[T]^.Ifs^[I], 4);
      P := Ty^[Ty^[T]^.Ifs^[I]]^.Mem;
      While P <> Nil Do
      Begin
        If (P^.Kind = MK_PROP) And (P^.NP > 0) Then AddCand(P);
        P := P^.Next;
      End;
    End;
  ArgsFrom(N^.L, 0);
  Best := PickCand(Nil);
  If Best < 0 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 21, 'Impossible d''appliquer l''indexation avec [] ' + #133 + ' une expression de type ''' + TypeName(T) + '''');
    PopCC(S);
    R.K := RK_VALUE; R.Ty := TError;
    Exit;
  End;
  C := CC^.Cands[Best];
  P := C.M;
  R.K := RK_PROP; R.M := P; R.Ty := P^.Ty;
  R.IsStatic := False;
  R.NArgs := P^.NP;
  A := N^.L;
  For I := 0 To P^.NP - 1 Do
  Begin
    If I >= 8 Then Break;
    R.ArgTy[I] := P^.P^[I].Ty;
    R.ArgTmp[I] := TempOf(P^.P^[I].Ty);
    If C.Map[I] >= 0 Then GenConv(CC^.Args[C.Map[I]].N, P^.P^[I].Ty)
    Else GenDefaultArg(P^.P^[I].Def, P^.P^[I].Ty);
    EmSt(R.ArgTmp[I], P^.P^[I].Ty);
  End;
  PopCC(S);
End;

Procedure ResolveExpr(N : PNode; Var R : TRes; Want : LongInt);
Var L : PLocal;
Begin
  FillChar(R, SizeOf(R), 0);
  R.Node := N;
  Case N^.K Of
    NK_NAME : ResolveName(N, R);
    NK_MEMBER :
      Begin
        If N^.A^.K = NK_BASE Then
        Begin
          L := FindLocal(KW_THIS);
          If L = Nil Then
          Begin
            ErrorAt(N^.Ln, N^.Cl, 1511, 'Le mot cl' + #130 + ' ''base'' n''est pas disponible dans une m' + #130 + 'thode statique');
            R.K := RK_VALUE; R.Ty := TError; Exit;
          End;
          L^.Used := True;
          R.RKind := 1; R.RL := L; R.RTy := TypeBase(CurOwner); R.IsBase := True;
          FillChar(R.CV, SizeOf(R.CV), 0);
          { membre de la base }
          If FindMember(R.RTy, N^.N) <> Nil Then SetMember(R, FindMember(R.RTy, N^.N))
          Else If FindMethod(R.RTy, N^.N, -1) <> Nil Then SetMember(R, FindMethod(R.RTy, N^.N, -1))
          Else
          Begin
            ErrorAt(N^.Ln, N^.Cl, 117, '''' + TypeName(R.RTy) + ''' ne contient pas de d' + #130 + 'finition pour ''' + NameOf(N^.N) + '''');
            R.K := RK_VALUE; R.Ty := TError; Exit;
          End;
          R.IsBase := True;
          If R.K = RK_MGROUP Then R.GTy := R.RTy;
          R.RKind := 1; R.RL := L;
          Exit;
        End;
        ResolveMember(N, R);
      End;
    NK_THIS, NK_BASE :
      Begin
        L := FindLocal(KW_THIS);
        If L = Nil Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 26, 'Le mot cl' + #130 + ' ''this'' n''est pas valide dans une m' + #130 + 'thode statique');
          R.K := RK_VALUE; R.Ty := TError; Exit;
        End;
        L^.Used := True;
        R.K := RK_LOCAL; R.L := L; R.Ty := L^.Ty;
      End;
    NK_INDEX : ResolveIndex(N, R);
    NK_REFX : ResolveExpr(N^.A, R, Want);
    NK_TYPEREF : Begin R.K := RK_TYPE; R.Ty := ResolveTypeHere(N^.T); End;
  Else
    R.K := RK_VALUE;
    R.Ty := GenExpr(N, Want);
  End;
End;

{ ---------------- rangement ---------------- }

{ range la valeur (noeud V, ou temporaire VTmp si V = Nil) dans R ;
  Keep : laisse la valeur rangee en pile }
Procedure StoreRes(Var R : TRes; V : PNode; VTmp : LongInt; Keep : Boolean);
Var T, I : LongInt; M : PMember; L : PLocal;

  Procedure Val;
  Begin
    If V <> Nil Then GenConv(V, T) Else EmLd(VTmp, T);
  End;

Begin
  T := R.Ty;
  If Keep And (V <> Nil) Then
  Begin
    VTmp := TempOf(T);
    GenConv(V, T);
    EmSt(VTmp, T);
    V := Nil;
  End;
  Case R.K Of
    RK_LOCAL :
      Begin
        L := R.L;
        L^.Assigned := True;
        If L^.Kind = LK_CONST Then ErrorAt(R.Node^.Ln, R.Node^.Cl, 131, 'La partie gauche d''une assignation doit ' + #136 + 'tre une variable');
        If L^.Capt Then Begin EmCaptAddr(L); Val; EmStInd(L^.Ofs And 0, T); End
        Else If L^.Kind = LK_REFPARAM Then Begin Emit(IR_LDLOC, L^.Ofs, M_I4, 4); Val; EmStInd(0, T); End
        Else Begin Val; EmSt(L^.Ofs, T); End;
      End;
    RK_FIELD :
      Begin
        M := R.M;
        If M^.Flags And MF_STATIC <> 0 Then
        Begin
          EmGuard(M^.Owner);
          If M^.Ty = 0 Then Exit;
          Val;
          Emit(IR_STBSS, M^.Ofs, MemKind(T), TypeSize(T));
        End
        Else
        Begin
          EnsureType(M^.Owner, 5);
          EmRecv(R);
          If Not IsValueType(R.RTy) And Not ((R.RKind = 1) And (R.RL^.Name = KW_THIS)) Then Emit(IR_NULLCHK, 0, 0, 0);
          Val;
          EmStInd(M^.Ofs, T);
        End;
      End;
    RK_ELEM, RK_ELEMM, RK_ADDR :
      Begin
        AddrRes(R);
        Val;
        EmStInd(0, T);
      End;
    RK_PROP :
      Begin
        M := R.M;
        If (M^.NP = 0) And M^.AutoProp And (M^.Field <> Nil) And (M^.Flags And (MF_VIRTUAL Or MF_ABSTRACT Or MF_OVERRIDE) = 0) And
           (Ty^[M^.Owner]^.Kind <> TY_IFACE) Then
        Begin
          R.K := RK_FIELD; R.M := M^.Field;
          StoreRes(R, V, VTmp, False);
          R.K := RK_PROP; R.M := M;
        End
        Else If M^.Setter = Nil Then
          ErrorAt(R.Node^.Ln, R.Node^.Cl, 200, 'La propri' + #130 + 't' + #130 + ' ''' + NameOf(M^.Name) + ''' ne peut pas ' + #136 + 'tre assign' + #130 + 'e (lecture seule)')
        Else
        Begin
          For I := 0 To R.NArgs - 1 Do EmLd(R.ArgTmp[I], R.ArgTy[I]);
          Val;
          If Not R.IsStatic Then EmRecvNC(R) Else EmGuard(M^.Owner);
          EmCallM(M^.Setter, 0, Nil, Not R.IsBase);
        End;
      End;
    RK_VALUE, RK_CONST, RK_MGROUP, RK_TYPE, RK_NS, RK_EVENT :
      Begin
        If R.Ty <> TError Then
          ErrorAt(R.Node^.Ln, R.Node^.Cl, 131, 'La partie gauche d''une assignation doit ' + #136 + 'tre une variable, une propri' + #130 + 't' + #130 + ' ou un indexeur');
        If V <> Nil Then GenVoid(V);
      End;
  End;
  If Keep Then EmLd(VTmp, T);
End;

{ ---------------- appels de methodes ---------------- }

Function ValueRecvNeedsBox(Var R : TRes; M : PMember) : Boolean;
Begin
  ValueRecvNeedsBox := IsValueType(R.RTy) And Not IsValueType(M^.Owner) And (M^.Flags And MF_STATIC = 0);
End;

{ charge la valeur du recepteur (et non son adresse) }
Procedure EmRecvValue(Var R : TRes);
Begin
  If R.RKind = 1 Then EmLoadLocal(R.RL)
  Else If R.RKind = 2 Then
  Begin
    Emit(IR_LDLOC, R.RTmp, M_I4, 4);
    If IsValueType(R.RTy) Then EmLdInd(0, R.RTy);
  End;
End;

{ appelle le groupe de methodes R avec les arguments ArgL ; rend le type du resultat }
Function GenInvoke(Var R : TRes; ArgL : PNode; N : PNode) : LongInt;
Var S : PCallCtx; Best, Ret, I : LongInt; C : TCand; M : PMember; Ext, Inst, Stat : Boolean;
    Lb, Lb2, Rt, NOwn : LongInt;
Begin
  GenInvoke := TError;
  PushCC(S);
  Ext := False;
  If R.GTy > 0 Then
  Begin
    Inst := (R.RKind > 0);
    Stat := (R.RKind = 0) Or (R.Node^.K = NK_NAME);
    If R.Node^.K = NK_NAME Then Inst := True;
    CollectMethods(R.GTy, R.Name, Stat, Inst);
  End;
  ArgsFrom(ArgL, 0);
  Best := -1;
  If CC^.NCands > 0 Then Best := PickCand(R.TArgs);
  NOwn := CC^.NCands;
  If (Best < 0) And R.Ext And (R.RKind > 0) Then
  Begin
    CC^.NCands := 0;
    CollectExt(R.Name);
    If CC^.NCands > 0 Then
    Begin
      ArgsFrom(ArgL, R.RTy);
      Best := PickCand(R.TArgs);
      Ext := True;
    End;
  End;
  If (Best < 0) And (NOwn > 0) And (CC^.NCands = 0) Then
  Begin
    { message sur les methodes propres (pas les extensions essayees ensuite) }
    CollectMethods(R.GTy, R.Name, Stat, Inst);
    ArgsFrom(ArgL, 0);
  End;
  If Best < 0 Then
  Begin
    If (CC^.NCands = 0) And (NOwn = 0) And (R.RTy > 0) Then
      ErrorAt(N^.Ln, N^.Cl, 1061, '''' + TypeName(R.RTy) + ''' ne contient pas de d' + #130 + 'finition pour ''' + NameOf(R.Name) + '''')
    Else ReportNoOverload(N, R.Name);
    PopCC(S);
    Exit;
  End;
  C := CC^.Cands[Best];
  M := C.M;
  Ret := CandRet(C);
  If (M^.Flags And MF_STATIC = 0) And (R.RKind = 0) And Not Ext Then
    ErrorAt(N^.Ln, N^.Cl, 120, 'Une r' + #130 + 'f' + #130 + 'rence d''objet est requise pour le membre non statique ''' + NameOf(M^.Name) + '''');
  Lb := 0; Lb2 := 0;
  If R.NullCond And (R.RKind > 0) And Not IsValueType(R.RTy) Then
  Begin
    Lb := NewLabel; Lb2 := NewLabel;
    EmRecv(R);
    Emit(IR_JF, Lb, 0, 0);
  End;
  If Ext Then
  Begin
    { recepteur = premier argument }
    EmRecvValue(R);
    Rt := ParamTy(C, 0);
    EmConvK(R.RTy, Rt, ImplConv(R.RTy, Rt), False);
    GenArgs(C, 1);
    EmCallM(M, C.NMTA, PLongArr(@C.MTA), False);
  End
  Else If M^.Flags And MF_STATIC <> 0 Then
  Begin
    GenArgs(C, 0);
    EmGuard(M^.Owner);
    EmCallM(M, C.NMTA, PLongArr(@C.MTA), False);
  End
  Else
  Begin
    GenArgs(C, 0);
    If ValueRecvNeedsBox(R, M) Then
    Begin
      EmRecvValue(R);
      EmBox(R.RTy);
    End
    Else
    Begin
      EmRecv(R);
      If Not IsValueType(R.RTy) And Not ((R.RKind = 1) And (R.RL^.Name = KW_THIS)) And (R.RKind <> 3) Then Emit(IR_NULLCHK, 0, 0, 0);
    End;
    EmCallM(M, C.NMTA, PLongArr(@C.MTA), Not R.IsBase And Not IsValueType(R.RTy));
  End;
  If Lb > 0 Then
  Begin
    If (Ret <> TVoid) And IsValueType(Ret) And Not IsNullableT(Ret) Then
    Begin
      EmWrapNullable(NullableOf(Ret));
      Ret := NullableOf(Ret);
    End;
    Emit(IR_JMP, Lb2, 0, 0);
    EmitLabel(Lb);
    If Ret <> TVoid Then EmZero(Ret);
    EmitLabel(Lb2);
  End;
  PopCC(S);
  GenInvoke := Ret;
End;

{ invocation d'un delegue : valeur du delegue dans R }
Function GenDelegateCall(Var R : TRes; ArgL : PNode; N : PNode) : LongInt;
Var S : PCallCtx; Inv : PMember; Best, Tmp, Lb, Lb2, Ret : LongInt; C : TCand;
Begin
  GenDelegateCall := TError;
  Inv := DelegateInvoke(R.Ty);
  If Inv = Nil Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 149, 'Nom de m' + #130 + 'thode attendu');
    Exit;
  End;
  LoadRes(R);
  Tmp := FrameAlloc(4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  PushCC(S);
  AddCand(Inv);
  ArgsFrom(ArgL, 0);
  Best := PickCand(Nil);
  If Best < 0 Then
  Begin
    ReportNoOverload(N, N_INVOKE);
    PopCC(S);
    Exit;
  End;
  C := CC^.Cands[Best];
  Ret := Inv^.Ty;
  Lb := 0; Lb2 := 0;
  If R.NullCond Then
  Begin
    Lb := NewLabel; Lb2 := NewLabel;
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_JF, Lb, 0, 0);
  End;
  GenArgs(C, 0);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
  Emit(IR_NULLCHK, 0, 0, 0);
  EmCallM(Inv, 0, Nil, False);
  If Lb > 0 Then
  Begin
    If (Ret <> TVoid) And IsValueType(Ret) And Not IsNullableT(Ret) Then
    Begin
      EmWrapNullable(NullableOf(Ret));
      Ret := NullableOf(Ret);
    End;
    Emit(IR_JMP, Lb2, 0, 0);
    EmitLabel(Lb);
    If Ret <> TVoid Then EmZero(Ret);
    EmitLabel(Lb2);
  End;
  PopCC(S);
  GenDelegateCall := Ret;
End;

Function GenCall(N : PNode; Want : LongInt) : LongInt;
Var R : TRes; A : PNode;
Begin
  A := N^.A;
  FillChar(R, SizeOf(R), 0);
  If (A^.K = NK_NAME) And (A^.N = N_NAMEOF) Then
  Begin
    GenCall := GenExpr(N, Want);
    Exit;
  End;
  If A^.K In [NK_NAME, NK_MEMBER] Then ResolveExpr(A, R, 0)
  Else
  Begin
    R.K := RK_VALUE; R.Node := A;
    R.Ty := TypeOfX(A, 0);
    If IsDelegateT(R.Ty) Then
    Begin
      R.K := RK_VALUE;
      R.Ty := GenExpr(A, 0);
      GenCall := GenDelegateCall(R, N^.L, N);
      Exit;
    End;
    R.Ty := GenExpr(A, 0);
    ErrorAt(N^.Ln, N^.Cl, 149, 'Nom de m' + #130 + 'thode attendu');
    GenCall := TError;
    Exit;
  End;
  If R.K = RK_MGROUP Then
  Begin
    GenCall := GenInvoke(R, N^.L, N);
    Exit;
  End;
  If (R.K In [RK_LOCAL, RK_FIELD, RK_PROP, RK_VALUE, RK_ELEM, RK_EVENT]) And IsDelegateT(R.Ty) Then
  Begin
    GenCall := GenDelegateCall(R, N^.L, N);
    Exit;
  End;
  { contexte d'appel : seuls les membres invocables comptent (liste.Count(f)
    est la methode d'extension, pas la propriete) }
  If (R.K In [RK_PROP, RK_FIELD]) And (A^.K = NK_MEMBER) And (R.RKind > 0) And (R.Ty <> TError) Then
  Begin
    R.K := RK_MGROUP; R.Name := A^.N; R.GTy := R.RTy; R.Ext := True; R.TArgs := A^.L; R.Ty := TMGroup;
    GenCall := GenInvoke(R, N^.L, N);
    Exit;
  End;
  If R.Ty <> TError Then
    ErrorAt(N^.Ln, N^.Cl, 1955, 'Un membre non invocable ne peut pas ' + #136 + 'tre utilis' + #130 + ' comme une m' + #130 + 'thode');
  GenCall := TError;
End;

{ appel d'une methode Name sur un recepteur deja range dans R (RKind/RTy) }
Function GenCallOn(Var R : TRes; Name : LongInt; ArgL : PNode; N : PNode) : LongInt;
Begin
  R.K := RK_MGROUP; R.Name := Name; R.GTy := R.RTy; R.Ext := True; R.Node := N; R.TArgs := Nil;
  GenCallOn := GenInvoke(R, ArgL, N);
End;

Function MkArg(E : PNode) : PNode;
Var A : PNode;
Begin
  A := NewNode(NK_ARG, E^.Ln, E^.Cl);
  A^.A := E;
  MkArg := A;
End;

{ ---------------- constructeurs ---------------- }

Procedure GenInitializer(Var R : TRes; B : PNode); Forward;

Function PickCtor(T : LongInt; ArgL : PNode; N : PNode; Var C : TCand) : Boolean;
Var M : PMember; Best : LongInt;
Begin
  PickCtor := False;
  FindCtors(T);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If M^.Kind = MK_CTOR Then AddCand(M);
    M := M^.Next;
  End;
  ArgsFrom(ArgL, 0);
  Best := PickCand(Nil);
  If Best < 0 Then
  Begin
    If (CC^.NArgs = 0) And IsValueType(T) Then Exit;
    ErrorAt(N^.Ln, N^.Cl, 1729, '''' + TypeName(T) + ''' ne contient pas de constructeur qui accepte ces arguments');
    Exit;
  End;
  C := CC^.Cands[Best];
  PickCtor := True;
End;

Function GenNewT(N : PNode; T : LongInt) : LongInt;
Var S : PCallCtx; C : TCand; Tmp : LongInt; R : TRes; Ok : Boolean; Inv : PMember; Tn, Mn, Cn : PNode;
Begin
  GenNewT := T;
  If T = TError Then Exit;
  EnsureType(T, 6);
  If Ty^[T]^.Kind = TY_DELEGATE Then
  Begin
    If N^.L <> Nil Then GenConv(N^.L^.A, T) Else EmZero(T);
    Exit;
  End;
  If (Ty^[T]^.Kind = TY_IFACE) Or (Ty^[T]^.Flags And TF_ABSTRACT <> 0) And (Ty^[T]^.Kind = TY_CLASS) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 144, 'Impossible de cr' + #130 + 'er une instance du type abstrait ou de l''interface ''' + TypeName(T) + '''');
    Exit;
  End;
  If Ty^[T]^.Kind = TY_TPARAM Then Exit;
  If (T = TString) And (N^.T <> Nil) Then
  Begin
    { new string(...) : String.__New(...) (taille variable) }
    Tn := NewNode(NK_TYPEREF, N^.Ln, N^.Cl); Tn^.T := N^.T;
    Mn := NewNode(NK_MEMBER, N^.Ln, N^.Cl); Mn^.A := Tn; Mn^.N := NameId('__New');
    Cn := NewNode(NK_CALL, N^.Ln, N^.Cl); Cn^.A := Mn; Cn^.L := N^.L;
    GenNewT := GenExpr(Cn, TString);
    Exit;
  End;
  PushCC(S);
  FillChar(R, SizeOf(R), 0);
  If IsValueType(T) Then
  Begin
    Tmp := TempOf(T);
    EmZero(T);
    EmSt(Tmp, T);
    Ok := PickCtor(T, N^.L, N, C);
    If Ok And (C.M^.NP + CC^.NArgs > 0) Or (Ok And (C.M^.Body <> Nil)) Then
    Begin
      GenArgs(C, 0);
      Emit(IR_LDLOCA, Tmp, 0, 0);
      EmCallM(C.M, 0, Nil, False);
    End;
    R.RKind := 2; R.RTy := T;
    R.RTmp := FrameAlloc(4);
    Emit(IR_LDLOCA, Tmp, 0, 0);
    Emit(IR_STLOC, R.RTmp, M_I4, 4);
    PopCC(S);
    If N^.B <> Nil Then GenInitializer(R, N^.B);
    EmLd(Tmp, T);
    Exit;
  End;
  Ok := PickCtor(T, N^.L, N, C);
  Tmp := FrameAlloc(4);
  EmNewObj(T, Nil);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  If Ok Then
  Begin
    GenArgs(C, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    EmCallM(C.M, 0, Nil, False);
  End;
  PopCC(S);
  If N^.B <> Nil Then
  Begin
    R.RKind := 2; R.RTy := T; R.RTmp := Tmp;
    GenInitializer(R, N^.B);
  End;
  Emit(IR_LDLOC, Tmp, M_I4, 4);
End;

{ x with (: P = v :) : copie (structure, ou MemberwiseClone d'un record) puis initialiseur }
Function GenWith(N : PNode) : LongInt;
Var T, Tmp : LongInt; R : TRes; M : PMember;
Begin
  T := GenExpr(N^.A, 0);
  GenWith := T;
  If T = TError Then Exit;
  FillChar(R, SizeOf(R), 0);
  If IsValueType(T) Then
  Begin
    Tmp := TempOf(T);
    EmSt(Tmp, T);
    R.RKind := 2; R.RTy := T;
    R.RTmp := FrameAlloc(4);
    Emit(IR_LDLOCA, Tmp, 0, 0);
    Emit(IR_STLOC, R.RTmp, M_I4, 4);
    If N^.B <> Nil Then GenInitializer(R, N^.B);
    EmLd(Tmp, T);
    Exit;
  End;
  Emit(IR_NULLCHK, 0, 0, 0);
  M := FindMethod(TObject, NameId('MemberwiseClone'), 0);
  If M = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 9009, 'MemberwiseClone introuvable'); Exit; End;
  EmCallM(M, 0, Nil, False);
  Tmp := FrameAlloc(4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  R.RKind := 2; R.RTy := T; R.RTmp := Tmp;
  If N^.B <> Nil Then GenInitializer(R, N^.B);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
End;

{ initialiseurs d'objet / de collection sur le recepteur R }
Procedure GenInitializer(Var R : TRes; B : PNode);
Var E, Ax : PNode; S : TRes; M : PMember; T : LongInt; Tl : PNode;
Begin
  E := B^.L;
  While E <> Nil Do
  Begin
    If B^.K = NK_OBJINIT Then
    Begin
      S := R;
      S.Node := E;
      If E^.A^.K = NK_INDEX Then
      Begin
        { [cle] = valeur : indexeur }
        S.K := RK_PROP;
        Ax := NewNode(NK_INDEX, E^.Ln, E^.Cl);
        Ax^.A := NewNode(NK_THIS, E^.Ln, E^.Cl);
        Ax^.L := E^.A^.L;
        { recepteur : temporaire de R }
        FillChar(S, SizeOf(S), 0);
        S.RKind := R.RKind; S.RL := R.RL; S.RTmp := R.RTmp; S.RTy := R.RTy; S.Node := E;
        T := R.RTy;
        M := FindMember(T, N_ITEM);
        If (M <> Nil) And (M^.Kind = MK_PROP) Then
        Begin
          S.K := RK_PROP; S.M := M; S.Ty := M^.Ty; S.NArgs := M^.NP;
          Tl := E^.A^.L;
          For T := 0 To M^.NP - 1 Do
          Begin
            If (Tl = Nil) Or (T >= 8) Then Break;
            S.ArgTy[T] := M^.P^[T].Ty;
            S.ArgTmp[T] := TempOf(M^.P^[T].Ty);
            GenConv(Tl^.A, M^.P^[T].Ty);
            EmSt(S.ArgTmp[T], M^.P^[T].Ty);
            Tl := Tl^.Nx;
          End;
          StoreRes(S, E^.B, 0, False);
        End
        Else ErrorAt(E^.Ln, E^.Cl, 21, 'Indexeur introuvable');
      End
      Else
      Begin
        M := FindMember(R.RTy, E^.A^.N);
        If M = Nil Then
        Begin
          ErrorAt(E^.Ln, E^.Cl, 117, '''' + TypeName(R.RTy) + ''' ne contient pas de d' + #130 + 'finition pour ''' + NameOf(E^.A^.N) + '''');
        End
        Else
        Begin
          SetMember(S, M);
          S.RKind := R.RKind; S.RL := R.RL; S.RTmp := R.RTmp; S.RTy := R.RTy; S.Node := E;
          If (E^.B <> Nil) And (E^.B^.K In [NK_OBJINIT, NK_COLINIT]) Then
          Begin
            { Prop = (: ... :) : initialise l'objet existant }
            LoadRes(S);
            S.RTy := S.Ty;
            S.RTmp := FrameAlloc(4);
            Emit(IR_STLOC, S.RTmp, M_I4, 4);
            S.RKind := 2;
            GenInitializer(S, E^.B);
          End
          Else StoreRes(S, E^.B, 0, False);
        End;
      End;
    End
    Else
    Begin
      { collection : Add(e) ou Add(k, v) }
      S := R;
      If E^.K = NK_ARRINIT Then
      Begin
        Tl := Nil; Ax := Nil;
        T := 0;
        B^.Y := B^.Y;
        Ax := E^.L;
        Tl := Nil;
        S.TArgs := Nil;
        { liste d'arguments }
        M := Nil;
        Tl := Nil;
        While Ax <> Nil Do
        Begin
          If Tl = Nil Then Begin Tl := MkArg(Ax); S.Node := Tl; End
          Else Begin S.Node^.Nx := MkArg(Ax); S.Node := S.Node^.Nx; End;
          Ax := Ax^.Nx;
        End;
        S.Node := E;
        T := GenCallOn(S, NameId('Add'), Tl, E);
      End
      Else T := GenCallOn(S, NameId('Add'), MkArg(E), E);
      EmPop(T);
    End;
    E := E^.Nx;
  End;
End;

Function GenNew(N : PNode; Want : LongInt) : LongInt;
Var T : LongInt;
Begin
  If N^.Op = 1 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 9005, 'Les types anonymes ne sont pas pris en charge par Zero C# (phase 1)');
    GenNew := TError;
    Exit;
  End;
  If N^.T = Nil Then
  Begin
    { new() : type cible }
    If (Want <= 0) Or (Want = TError) Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 8754, 'Aucun type cible pour new()');
      GenNew := TError;
      Exit;
    End;
    T := Want;
  End
  Else T := ResolveTypeHere(N^.T);
  GenNew := GenNewT(N, T);
End;

{ ---------------- tableaux ---------------- }

Function ArrInitLen(L : PNode) : LongInt;
Begin
  ArrInitLen := ListLen(L);
End;

Procedure GenArrInitInto(AT : LongInt; I : PNode); Forward;

{ remplit le tableau (dans Tmp) avec les elements de l'initialiseur I }
Procedure GenArrFill(Tmp, AT : LongInt; I : PNode);
Var E : PNode; K, ET : LongInt;
Begin
  ET := Ty^[AT]^.Elem;
  E := I^.L; K := 0;
  While E <> Nil Do
  Begin
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_PUSHI, K, 0, 0);
    Emit(IR_ELEMA, TypeSize(ET), 0, 0);
    If (E^.K = NK_ARRINIT) And (Ty^[ET]^.Kind = TY_ARRAY) Then
    Begin
      { tableau en escalier : sous-tableau }
      Emit(IR_PUSHI, ListLen(E^.L), 0, 0);
      EmNewArr(ET);
      GenArrInitInto(ET, E);
    End
    Else GenConv(E, ET);
    EmStInd(0, ET);
    Inc(K);
    E := E^.Nx;
  End;
End;

{ tableau neuf (deja alloue en pile) rempli par I ; laisse la reference }
Procedure GenArrInitInto(AT : LongInt; I : PNode);
Var Tmp : LongInt;
Begin
  Tmp := FrameAlloc(4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  GenArrFill(Tmp, AT, I);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
End;

{ dimensions d'un initialiseur multidimensionnel }
Procedure MultiDims(I : PNode; Rank : LongInt; Var D : Array Of LongInt);
Var K : LongInt;
Begin
  For K := 0 To Rank - 1 Do
  Begin
    If I = Nil Then D[K] := 0 Else D[K] := ListLen(I^.L);
    If I <> Nil Then I := I^.L;
  End;
End;

Procedure GenMultiFill(Tmp, AT : LongInt; I : PNode; Rank, Depth : LongInt; Var Idx : Array Of LongInt);
Var E : PNode; K, ET : LongInt;
Begin
  ET := Ty^[AT]^.Elem;
  E := I^.L; K := 0;
  While E <> Nil Do
  Begin
    Idx[Depth] := K;
    If Depth < Rank - 1 Then GenMultiFill(Tmp, AT, E, Rank, Depth + 1, Idx)
    Else
    Begin
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      For ET := 0 To Rank - 1 Do Emit(IR_PUSHI, Idx[ET], 0, 0);
      ET := Ty^[AT]^.Elem;
      Emit(IR_ELEMAM, TypeSize(ET), Rank, 0);
      GenConv(E, ET);
      EmStInd(0, ET);
    End;
    Inc(K);
    E := E^.Nx;
  End;
End;

Function GenNewArr(N : PNode; Want : LongInt) : LongInt;
Var ET, AT, Rank, K, Tmp : LongInt; D : PNode; Dims : Array[0..7] Of LongInt; Idx : Array[0..7] Of LongInt;
    E : PNode; Best : LongInt;
Begin
  Rank := N^.Op;
  If Rank < 1 Then Rank := 1;
  If N^.T <> Nil Then ET := ResolveTypeHere(N^.T)
  Else
  Begin
    { new[] (: ... :) : type le plus general des elements }
    ET := 0;
    If (Want > 0) And (Ty^[Want]^.Kind = TY_ARRAY) Then ET := Ty^[Want]^.Elem
    Else
    Begin
      E := N^.B^.L;
      While (E <> Nil) And (Rank = 1) Do
      Begin
        Best := TypeOfX(E, 0);
        If ET = 0 Then ET := Best
        Else If (Best <> ET) And (ImplConv(ET, Best) <> CV_NONE) Then ET := Best;
        E := E^.Nx;
      End;
      If ET = 0 Then ET := TObject;
      If ET = TNull Then ET := TObject;
    End;
  End;
  AT := ArrayOf(ET, Rank);
  GenNewArr := AT;
  If Rank = 1 Then
  Begin
    If N^.L <> Nil Then GenIndex(N^.L, 0)
    Else If N^.B <> Nil Then Emit(IR_PUSHI, ListLen(N^.B^.L), 0, 0)
    Else Emit(IR_PUSHI, 0, 0, 0);
    EmNewArr(AT);
    If N^.B <> Nil Then GenArrInitInto(AT, N^.B);
    Exit;
  End;
  { plusieurs dimensions }
  If N^.L <> Nil Then
  Begin
    D := N^.L; K := 0;
    While (D <> Nil) And (K < 8) Do Begin GenIndex(D, 0); Inc(K); D := D^.Nx; End;
  End
  Else
  Begin
    MultiDims(N^.B, Rank, Dims);
    For K := 0 To Rank - 1 Do Emit(IR_PUSHI, Dims[K], 0, 0);
  End;
  EnsureType(AT, 6);
  Ty^[AT]^.NeedVT := True;
  Emit(IR_NEWARRM, AT, TypeSize(ET), Rank);
  If N^.B <> Nil Then
  Begin
    Tmp := FrameAlloc(4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    GenMultiFill(Tmp, AT, N^.B, Rank, 0, Idx);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
  End;
End;

{ (: a, b :) avec type cible (declaration de tableau, expression de collection) }
Function GenArrInit(N : PNode; Want : LongInt) : LongInt;
Var AT, ET, Tmp : LongInt; R : TRes; E : PNode;
Begin
  AT := Want;
  If (AT <= 0) Or (AT = TError) Then
  Begin
    If N^.Op = 1 Then
    Begin
      ET := TInt;
      If N^.L <> Nil Then ET := TypeOfX(N^.L, 0);
      AT := ArrayOf(ET, 1);
    End
    Else
    Begin
      ErrorAt(N^.Ln, N^.Cl, 622, 'Un initialiseur de tableau ne peut ' + #136 + 'tre utilis' + #130 + ' que pour un tableau');
      GenArrInit := TError;
      Exit;
    End;
  End;
  If Ty^[AT]^.Kind = TY_ARRAY Then
  Begin
    If Ty^[AT]^.Rank = 1 Then
    Begin
      Emit(IR_PUSHI, ListLen(N^.L), 0, 0);
      EmNewArr(AT);
      GenArrInitInto(AT, N);
    End
    Else
    Begin
      N^.Op := Ty^[AT]^.Rank;
      E := NewNode(NK_NEWARR, N^.Ln, N^.Cl);
      E^.Op := Ty^[AT]^.Rank; E^.B := N;
      E^.T := Nil;
      GenNewArr(E, AT);
    End;
    GenArrInit := AT;
    Exit;
  End;
  { expression de collection vers List<T> ou autre collection : new T() + Add }
  If Ty^[AT]^.Kind = TY_IFACE Then
  Begin
    If (Ty^[AT]^.NTA = 1) Then
    Begin
      ET := Ty^[AT]^.TA^[0];
      Emit(IR_PUSHI, ListLen(N^.L), 0, 0);
      AT := ArrayOf(ET, 1);
      EmNewArr(AT);
      GenArrInitInto(AT, N);
      EmConvK(AT, Want, ImplConv(AT, Want), False);
      GenArrInit := Want;
      Exit;
    End;
  End;
  E := NewNode(NK_NEW, N^.Ln, N^.Cl);
  E^.B := NewNode(NK_COLINIT, N^.Ln, N^.Cl);
  E^.B^.L := N^.L;
  GenArrInit := GenNewT(E, AT);
End;
{ ==================================================================== }
{ 8f : expressions (operateurs, chaines, motifs, lambdas)              }
{ ==================================================================== }

Procedure GenAssign(N : PNode; Keep : Boolean); Forward;
Procedure GenIncDec(N : PNode; Keep : Boolean); Forward;
Procedure GenPattern(P : PNode; VTmp, VT, FailL : LongInt); Forward;

Function TempNode(Ofs, T : LongInt; Src : PNode) : PNode;
Var N : PNode;
Begin
  N := NewNode(NK_TEMPV, Src^.Ln, Src^.Cl);
  N^.Op := Ofs; N^.Y := T;
  TempNode := N;
End;

Function BinNode(Op : LongInt; A, B : PNode) : PNode;
Var N : PNode;
Begin
  N := NewNode(NK_BIN, A^.Ln, A^.Cl);
  N^.Op := Op; N^.A := A; N^.B := B;
  BinNode := N;
End;

Procedure EmConstAs(Var C : TConst; T : LongInt);
Var D : Double; S : Single; V : Int64; X : LongInt;
Begin
  If IsNullableT(T) Then
  Begin
    If C.K = CK_NULL Then Begin EmZero(T); Exit; End;
    EmConstAs(C, NullableArg(T));
    EmWrapNullable(T);
    Exit;
  End;
  Case C.K Of
    CK_NULL : EmZero(T);
    CK_STR : EmPushLit(C.S);
    CK_INT, CK_REAL :
      If IsFloatT(T) Then
      Begin
        If C.K = CK_INT Then D := C.I Else D := C.D;
        If T = TFloat Then Begin S := D; D := S; End;
        Emit(IR_PUSHR, 0, 0, 0);
        If NoEmit = 0 Then Move(D, IR^[IRCnt - 1].A, 8);
      End
      Else If (T = TObject) Or (Ty^[T]^.Kind = TY_IFACE) Or (T = TValueType) Then
      Begin
        { boite }
        If C.K = CK_REAL Then Begin EmConstAs(C, TDouble); EmBox(TDouble); End
        Else Begin EmConstAs(C, TInt); EmBox(TInt); End;
      End
      Else
      Begin
        If C.K = CK_REAL Then V := SafeTrunc(C.D) Else V := C.I;
        V := FitInt(V, T);
        If Is64(UnderT(T)) Then Emit(IR_PUSHL, LongInt(V), LongInt(V Shr 32), 0)
        Else Begin X := LongInt(V); Emit(IR_PUSHI, X, 0, 0); End;
      End;
  End;
End;

Procedure ErrConv(N : PNode; From, Dst : LongInt);
Begin
  If (From = TError) Or (Dst = TError) Or (From <= 0) Or (Dst <= 0) Then Exit;
  If ExplConv(From, Dst) <> CV_NONE Then
    ErrorAt(N^.Ln, N^.Cl, 266, 'Impossible de convertir implicitement le type ''' + TypeName(From) + ''' en ''' + TypeName(Dst) +
      '''. Une conversion explicite existe')
  Else
    ErrorAt(N^.Ln, N^.Cl, 29, 'Impossible de convertir implicitement le type ''' + TypeName(From) + ''' en ''' + TypeName(Dst) + '''');
End;

Function GenConv(N : PNode; T : LongInt) : LongInt;
Var C : TConst; CT, S, K : LongInt; Ok : Boolean;
Begin
  GenConv := T;
  If N = Nil Then Begin EmZero(T); Exit; End;
  If (T <= 0) Or (T = TError) Or (T = TVoid) Then
  Begin
    S := GenExpr(N, 0);
    If T = TVoid Then EmPop(S);
    GenConv := S;
    Exit;
  End;
  If (N^.K = NK_LAMBDA) And IsDelegateT(T) Then Begin GenLambdaTo(N, T); Exit; End;
  If (N^.K In [NK_INT, NK_REAL, NK_CHR, NK_STR, NK_BOOL, NK_NULL, NK_BIN, NK_UNARY, NK_NAME, NK_MEMBER, NK_CAST,
      NK_SIZEOF, NK_NAMEOF, NK_COND, NK_CHECKEDX]) And EvalConst(N, C, CT) Then
  Begin
    Ok := False;
    K := ImplConv(CT, T);
    If K <> CV_NONE Then Ok := True
    Else If (C.K = CK_INT) And IsIntegral(CT) And (UnderT(CT) = CT) And IsIntegral(UnderT(T)) And (UnderT(T) = T) And ConstFits(C.I, T) Then Ok := True
    Else If (C.K = CK_INT) And (C.I = 0) And (Ty^[T]^.Kind = TY_ENUM) And IsIntegral(CT) And (UnderT(CT) = CT) Then Ok := True
    Else If (C.K = CK_REAL) And (T = TFloat) And (CT = TDouble) And (N^.K = NK_REAL) And (N^.Op = 3) Then Ok := True;
    If Not Ok Then
    Begin
      ErrConv(N, CT, T);
      EmZero(T);
      Exit;
    End;
    If K In [CV_USER, CV_ARRVIEW] Then
    Begin
      EmConstAs(C, CT);
      EmConvK(CT, T, K, False);
      Exit;
    End;
    If IsRefType(T) And (C.K In [CK_INT, CK_REAL]) And (K = CV_BOX) Then
    Begin
      EmConstAs(C, CT);
      EmBox(CT);
      Exit;
    End;
    If (Ty^[CT]^.Kind = TY_ENUM) And IsRefType(T) Then
    Begin
      EmConstAs(C, CT);
      EmBox(CT);
      Exit;
    End;
    EmConstAs(C, T);
    Exit;
  End;
  S := GenExpr(N, T);
  If S = T Then Exit;
  If (S = TMGroup) Or (S = TLambda) Then Exit;
  K := ImplConv(S, T);
  If K = CV_NONE Then
  Begin
    ErrConv(N, S, T);
    Exit;
  End;
  EmConvK(S, T, K, False);
End;

Procedure GenVoid(N : PNode);
Var T : LongInt;
Begin
  Case N^.K Of
    NK_ASSIGN : Begin GenAssign(N, False); Exit; End;
    NK_PREINC, NK_POSTINC : Begin GenIncDec(N, False); Exit; End;
  End;
  T := GenExpr(N, 0);
  EmPop(T);
End;

{ ---------------- chaines ---------------- }

Function OwnMethod(T, Name, NP : LongInt; P0 : LongInt) : PMember;
Var M : PMember;
Begin
  OwnMethod := Nil;
  If T <= 0 Then Exit;
  EnsureType(T, 4);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Name = Name) And (M^.Kind = MK_METHOD) And (M^.NP = NP) And (M^.Flags And MF_STATIC = 0) And
       ((NP = 0) Or (M^.P^[0].Ty = P0)) Then
    Begin
      OwnMethod := M; Exit;
    End;
    M := M^.Next;
  End;
End;

{ convertit la valeur en pile (type T) en chaine }
Procedure EmToString(T : LongInt);
Var M : PMember; Tmp : LongInt;
Begin
  If T = TString Then Exit;
  If (T = TNull) Then Begin Emit(IR_POP, 4, 0, 0); EmPushStr(''); Exit; End;
  If IsValueType(T) And (Ty^[T]^.Kind <> TY_ENUM) Then
  Begin
    M := OwnMethod(T, N_TOSTRING, 0, 0);
    If M <> Nil Then
    Begin
      Tmp := TempOf(T);
      EmSt(Tmp, T);
      Emit(IR_LDLOCA, Tmp, 0, 0);
      EmCallM(M, 0, Nil, False);
      Exit;
    End;
  End;
  If IsValueType(T) Or IsNullableT(T) Then EmBox(T);
  EmCallM(FindRtMethod('ToStr'), 0, Nil, False);
End;

{ valeur formatee : ToString(format) }
Procedure EmToStringFmt(T, FmtLit : LongInt);
Var M : PMember; Tmp : LongInt;
Begin
  If IsValueType(T) And (Ty^[T]^.Kind <> TY_ENUM) Then
  Begin
    M := OwnMethod(T, N_TOSTRING, 1, TString);
    If M <> Nil Then
    Begin
      Tmp := TempOf(T);
      EmSt(Tmp, T);
      EmPushLit(FmtLit);
      Emit(IR_LDLOCA, Tmp, 0, 0);
      EmCallM(M, 0, Nil, False);
      Exit;
    End;
  End;
  If IsValueType(T) Or IsNullableT(T) Then EmBox(T);
  EmPushLit(FmtLit);
  EmCallM(FindRtMethod('FmtObj'), 0, Nil, False);
End;

Procedure EmConcat2;
Begin
  EmCallM(FindRtMethod('Concat2'), 0, Nil, False);
End;

Function GenInterp(N : PNode) : LongInt;
Var P : PNode; First : Boolean; T : LongInt; C : TConst; CT : LongInt;
Begin
  GenInterp := TString;
  P := N^.L;
  First := True;
  If P = Nil Then Begin EmPushStr(''); Exit; End;
  While P <> Nil Do
  Begin
    If P^.K = NK_STR Then EmPushLit(P^.N)
    Else
    Begin
      T := GenExpr(P^.A, 0);
      If P^.N <> 0 Then EmToStringFmt(T, P^.N) Else EmToString(T);
      If P^.B <> Nil Then
      Begin
        GenConv(P^.B, TInt);
        EmCallM(FindRtMethod('Align'), 0, Nil, False);
      End;
    End;
    If Not First Then EmConcat2;
    First := False;
    P := P^.Nx;
  End;
  If N^.L^.Nx = Nil Then
    If N^.L^.K <> NK_STR Then
    Begin
      { un seul trou : chaine non nulle }
    End;
End;

{ ---------------- operateurs ---------------- }

Function OKOf(T : LongInt) : LongInt;
Begin
  Case Ty^[UnderT(T)]^.Kind Of
    TY_UINT : OKOf := OK_U4;
    TY_LONG : OKOf := OK_I8;
    TY_ULONG : OKOf := OK_U8;
    TY_FLOAT, TY_DOUBLE : OKOf := OK_R8;
    TY_BYTE, TY_USHORT, TY_CHAR, TY_BOOL : OKOf := OK_U4;
  Else OKOf := OK_I4;
  End;
End;

Function BinOpCode(Op : LongInt) : LongInt;
Begin
  Case Op Of
    OP_PLUS, OP_PLUSEQ : BinOpCode := BO_ADD;
    OP_MINUS, OP_MINUSEQ : BinOpCode := BO_SUB;
    OP_STAR, OP_STAREQ : BinOpCode := BO_MUL;
    OP_SLASH, OP_SLASHEQ : BinOpCode := BO_DIV;
    OP_PERCENT, OP_PERCENTEQ : BinOpCode := BO_REM;
    OP_AMP, OP_AMPEQ : BinOpCode := BO_AND;
    OP_BAR, OP_BAREQ : BinOpCode := BO_OR;
    OP_CARET, OP_CARETEQ : BinOpCode := BO_XOR;
    OP_SHL, OP_SHLEQ : BinOpCode := BO_SHL;
    OP_SHR, OP_SHREQ, OP_SHRU, OP_SHRUEQ : BinOpCode := BO_SHR;
  Else BinOpCode := 0;
  End;
End;

Function CCOf(Op : LongInt) : LongInt;
Begin
  Case Op Of
    OP_EQ : CCOf := CC_EQ; OP_NE : CCOf := CC_NE; OP_LT : CCOf := CC_LT;
    OP_LE : CCOf := CC_LE; OP_GT : CCOf := CC_GT; OP_GE : CCOf := CC_GE;
  Else CCOf := 0;
  End;
End;

Function BaseOp(Op : LongInt) : LongInt;
Begin
  Case Op Of
    OP_PLUSEQ : BaseOp := OP_PLUS; OP_MINUSEQ : BaseOp := OP_MINUS; OP_STAREQ : BaseOp := OP_STAR;
    OP_SLASHEQ : BaseOp := OP_SLASH; OP_PERCENTEQ : BaseOp := OP_PERCENT; OP_AMPEQ : BaseOp := OP_AMP;
    OP_BAREQ : BaseOp := OP_BAR; OP_CARETEQ : BaseOp := OP_CARET; OP_SHLEQ : BaseOp := OP_SHL;
    OP_SHREQ : BaseOp := OP_SHR; OP_SHRUEQ : BaseOp := OP_SHRU;
  Else BaseOp := Op;
  End;
End;

Function IsCmpOp(Op : LongInt) : Boolean;
Begin
  IsCmpOp := Op In [OP_EQ, OP_NE, OP_LT, OP_LE, OP_GT, OP_GE];
End;

{ operateur defini par l'utilisateur pour (LT op RT) ; Nil si aucun }
Function FindUserOp(Op, LT, RT : LongInt; A, B : PNode; Var C : TCand) : Boolean;
Var Nm, T, Best, K : LongInt; M : PMember; S : PCallCtx; Ts : Array[0..1] Of LongInt;
Begin
  FindUserOp := False;
  If (Op = OP_ANDAND) Or (Op = OP_OROR) Then Exit;
  Nm := OpMethodName(Op, 0, 2);
  Ts[0] := LT; Ts[1] := RT;
  If IsNullableT(LT) Then Ts[0] := NullableArg(LT);
  If IsNullableT(RT) Then Ts[1] := NullableArg(RT);
  PushCC(S);
  For K := 0 To 1 Do
  Begin
    T := Ts[K];
    If (T > 0) And (Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT, TY_STRING]) And ((K = 0) Or (Ts[1] <> Ts[0])) Then
    Begin
      While T > 0 Do
      Begin
        EnsureType(T, 4);
        M := Ty^[T]^.Mem;
        While M <> Nil Do
        Begin
          If (M^.Name = Nm) And (M^.Kind = MK_METHOD) And (M^.NP = 2) Then AddCand(M);
          M := M^.Next;
        End;
        If (Ty^[T]^.Base = T) Or (Ty^[T]^.Base = TObject) Or (Ty^[T]^.Base <= 0) Then Break;
        T := Ty^[T]^.Base;
      End;
    End;
  End;
  If CC^.NCands > 0 Then
  Begin
    CC^.NArgs := 2;
    FillChar(CC^.Args[0], 2 * SizeOf(TArgInfo), 0);
    CC^.Args[0].N := A; CC^.Args[0].Ty := LT;
    CC^.Args[1].N := B; CC^.Args[1].Ty := RT;
    If B <> Nil Then CC^.Args[1].IsC := EvalConst(B, CC^.Args[1].CV, K);
    If A <> Nil Then CC^.Args[0].IsC := EvalConst(A, CC^.Args[0].CV, K);
    Best := PickCand(Nil);
    If Best >= 0 Then
    Begin
      C := CC^.Cands[Best];
      FindUserOp := True;
    End;
  End;
  PopCC(S);
End;

{ branchement conditionnel : saute a L si la condition vaut JumpIf }
Procedure GenBranch(N : PNode; L : LongInt; JumpIf : Boolean); Forward;

Function NullLit(N : PNode) : Boolean;
Begin
  NullLit := (N <> Nil) And ((N^.K = NK_NULL) Or ((N^.K = NK_DEFLIT)));
End;

{ comparaison d'un Nullable a null : HasValue }
Procedure EmHasValue(T : LongInt);
Var Tmp : LongInt;
Begin
  Tmp := TempOf(T);
  EmSt(Tmp, T);
  Emit(IR_LDLOC, Tmp, M_U1, 1);
End;

Function GenNullableBin(N : PNode; Op, LT, RT : LongInt) : LongInt;
Var NT, Inner, TA, TB, VO, Lb, Lb2, RTy, Res : LongInt; Ni : PNode; F : PMember;
Begin
  { a op b avec au moins un Nullable : operation levee }
  If IsNullableT(LT) Then Inner := NullableArg(LT) Else Inner := LT;
  If IsNullableT(RT) Then
  Begin
    If IsNumeric(UnderT(Inner)) And IsNumeric(UnderT(NullableArg(RT))) Then Inner := NumPromote(Inner, NullableArg(RT))
    Else Inner := NullableArg(RT);
  End
  Else If IsNumeric(UnderT(Inner)) And IsNumeric(UnderT(RT)) Then Inner := NumPromote(Inner, RT);
  If Op In [OP_AMP, OP_BAR, OP_CARET] Then
    If (UnderT(LT) = TBool) Or (IsNullableT(LT) And (NullableArg(LT) = TBool)) Then Inner := TBool;
  NT := NullableOf(Inner);
  EnsureType(NT, 5);
  F := FindMember(NT, NameId('value'));
  VO := F^.Ofs;
  TA := TempOf(NT); TB := TempOf(NT);
  GenConv(N^.A, NT); EmSt(TA, NT);
  GenConv(N^.B, NT); EmSt(TB, NT);
  Lb := NewLabel; Lb2 := NewLabel;
  If IsCmpOp(Op) Then
  Begin
    Res := TBool;
    If Op In [OP_EQ, OP_NE] Then
    Begin
      { egaux si les deux sont nuls, ou les deux valeurs egales }
      Emit(IR_LDLOC, TA, M_U1, 1);
      Emit(IR_LDLOC, TB, M_U1, 1);
      Emit(IR_JCMP, Lb, CC_NE, OK_I4);      { presence differente : faux (EQ) }
      Emit(IR_LDLOC, TA, M_U1, 1);
      Emit(IR_JF, Lb2, 0, 0);                { deux nuls : vrai (EQ) }
      Ni := BinNode(OP_EQ, TempNode(TA + VO, Inner, N), TempNode(TB + VO, Inner, N));
      GenBranch(Ni, Lb, False);
      EmitLabel(Lb2);
      If Op = OP_EQ Then Emit(IR_PUSHI, 1, 0, 0) Else Emit(IR_PUSHI, 0, 0, 0);
      Lb2 := NewLabel;
      Emit(IR_JMP, Lb2, 0, 0);
      EmitLabel(Lb);
      If Op = OP_EQ Then Emit(IR_PUSHI, 0, 0, 0) Else Emit(IR_PUSHI, 1, 0, 0);
      EmitLabel(Lb2);
    End
    Else
    Begin
      Emit(IR_LDLOC, TA, M_U1, 1); Emit(IR_JF, Lb, 0, 0);
      Emit(IR_LDLOC, TB, M_U1, 1); Emit(IR_JF, Lb, 0, 0);
      Ni := BinNode(Op, TempNode(TA + VO, Inner, N), TempNode(TB + VO, Inner, N));
      GenBranch(Ni, Lb, False);
      Emit(IR_PUSHI, 1, 0, 0);
      Emit(IR_JMP, Lb2, 0, 0);
      EmitLabel(Lb);
      Emit(IR_PUSHI, 0, 0, 0);
      EmitLabel(Lb2);
    End;
  End
  Else
  Begin
    Emit(IR_LDLOC, TA, M_U1, 1); Emit(IR_JF, Lb, 0, 0);
    Emit(IR_LDLOC, TB, M_U1, 1); Emit(IR_JF, Lb, 0, 0);
    Ni := BinNode(Op, TempNode(TA + VO, Inner, N), TempNode(TB + VO, Inner, N));
    RTy := GenExpr(Ni, 0);
    If RTy <> Inner Then EmConvK(RTy, Inner, ExplConv(RTy, Inner), False);
    EmWrapNullable(NT);
    Emit(IR_JMP, Lb2, 0, 0);
    EmitLabel(Lb);
    EmZero(NT);
    EmitLabel(Lb2);
    Res := NT;
  End;
  GenNullableBin := Res;
End;

Function DelegateCombine(Op : LongInt) : PMember;
Begin
  If Op = OP_MINUS Then DelegateCombine := FindMethod(TDelegate, NameId('Remove'), 2)
  Else DelegateCombine := FindMethod(TDelegate, NameId('Combine'), 2);
End;

{ operateur binaire, l'operande gauche (type LT) etant deja en pile si LeftDone }
Function GenBinOp(N : PNode; Op : LongInt; A, B : PNode; LT : LongInt; LeftDone : Boolean) : LongInt;
Var RT, T, Code, K, Tmp : LongInt; C : TCand; CA, CB : TConst; Ok : Boolean; M : PMember;
Begin
  GenBinOp := TError;
  If Not LeftDone And (LT = 0) And (B^.K <> NK_LAMBDA) And HasDeclX(A) Then RT := TypeOfX2(A, B, 0, LT)
  Else
  Begin
    If Not LeftDone And (LT = 0) Then LT := TypeOfX(A, 0);
    If B^.K = NK_LAMBDA Then RT := LT Else RT := TypeOfX(B, LT);
  End;
  If (LT = TError) Or (RT = TError) Then
  Begin
    If Not LeftDone Then GenVoid(A) Else EmPop(LT);
    GenVoid(B);
    Exit;
  End;
  { concatenation }
  If (Op = OP_PLUS) And ((LT = TString) Or (RT = TString)) And Not (IsDelegateT(LT)) Then
  Begin
    If Not LeftDone Then LT := GenExpr(A, 0);
    EmToString(LT);
    RT := GenExpr(B, 0);
    EmToString(RT);
    EmConcat2;
    GenBinOp := TString;
    Exit;
  End;
  { delegues : combinaison }
  If (Op In [OP_PLUS, OP_MINUS]) And IsDelegateT(LT) Then
  Begin
    If Not LeftDone Then GenExpr(A, 0);
    GenConv(B, LT);
    EmCallM(DelegateCombine(Op), 0, Nil, False);
    GenBinOp := LT;
    Exit;
  End;
  { operateurs definis par l'utilisateur }
  If (Ty^[UnderT(LT)]^.Kind In [TY_CLASS, TY_STRUCT, TY_STRING]) Or (Ty^[UnderT(RT)]^.Kind In [TY_CLASS, TY_STRUCT, TY_STRING]) Or
     (IsNullableT(LT) And (Ty^[NullableArg(LT)]^.Kind = TY_STRUCT)) Then
  Begin
    If Not (IsNullableT(LT) Or IsNullableT(RT)) Or (Ty^[UnderT(LT)]^.Kind = TY_STRUCT) Then
      If FindUserOp(Op, LT, RT, A, B, C) Then
      Begin
        If LeftDone Then
        Begin
          { gauche deja en pile }
          EmConvK(LT, ParamTy(C, 0), ImplConv(LT, ParamTy(C, 0)), False);
          GenConv(B, ParamTy(C, 1));
        End
        Else
        Begin
          GenConv(A, ParamTy(C, 0));
          GenConv(B, ParamTy(C, 1));
        End;
        EmCallM(C.M, 0, Nil, False);
        GenBinOp := C.M^.Ty;
        Exit;
      End;
  End;
  { Nullable leve }
  If (IsNullableT(LT) Or IsNullableT(RT)) And Not LeftDone And Not NullLit(A) And Not NullLit(B) Then
  Begin
    GenBinOp := GenNullableBin(N, Op, LT, RT);
    Exit;
  End;
  { egalite de references, null }
  If (Op In [OP_EQ, OP_NE]) And (IsRefType(LT) Or IsRefType(RT) Or IsNullableT(LT) Or IsNullableT(RT)) And
     Not (IsNumeric(LT) And IsNumeric(RT)) Then
  Begin
    If IsNullableT(LT) And (RT = TNull) Then
    Begin
      If Not LeftDone Then GenExpr(A, 0);
      EmHasValue(LT);
      If Op = OP_EQ Then Emit(IR_BOOLNOT, 0, 0, 0);
      GenBinOp := TBool; Exit;
    End;
    If IsNullableT(RT) And (LT = TNull) Then
    Begin
      If Not LeftDone Then GenVoid(A) Else EmPop(LT);
      GenExpr(B, 0);
      EmHasValue(RT);
      If Op = OP_EQ Then Emit(IR_BOOLNOT, 0, 0, 0);
      GenBinOp := TBool; Exit;
    End;
    If IsValueType(LT) And (RT = TNull) Then
    Begin
      If Not LeftDone Then GenVoid(A) Else EmPop(LT);
      GenVoid(B);
      Emit(IR_PUSHI, Ord(Op = OP_NE), 0, 0);
      GenBinOp := TBool; Exit;
    End;
    If Not LeftDone Then GenExpr(A, 0);
    GenExpr(B, 0);
    If (ImplConv(LT, RT) = CV_NONE) And (ImplConv(RT, LT) = CV_NONE) And (LT <> TNull) And (RT <> TNull) Then
      WarnAt(2, N^.Ln, N^.Cl, 252, 'Comparaison de r' + #130 + 'f' + #130 + 'rences possiblement involontaire');
    Emit(IR_CMP, CCOf(Op), OK_I4, 0);
    GenBinOp := TBool;
    Exit;
  End;
  { booleens }
  If (UnderT(LT) = TBool) And (UnderT(RT) = TBool) Then
  Begin
    If Not LeftDone Then GenExpr(A, 0);
    GenConv(B, TBool);
    Case Op Of
      OP_AMP : Emit(IR_BIN, BO_AND, OK_I4, 0);
      OP_BAR : Emit(IR_BIN, BO_OR, OK_I4, 0);
      OP_CARET, OP_NE : Emit(IR_BIN, BO_XOR, OK_I4, 0);
      OP_EQ : Emit(IR_CMP, CC_EQ, OK_I4, 0);
    Else
      ErrorAt(N^.Ln, N^.Cl, 19, 'Impossible d''appliquer l''op' + #130 + 'rateur ''' + OP_NAMES[Op] + ''' ' + #133 + ' des op' + #130 + 'randes de type bool');
    End;
    GenBinOp := TBool;
    Exit;
  End;
  { enumerations }
  If (Ty^[LT]^.Kind = TY_ENUM) Or (Ty^[RT]^.Kind = TY_ENUM) Then
  Begin
    If Ty^[LT]^.Kind = TY_ENUM Then T := LT Else T := RT;
    If Not LeftDone Then GenConv(A, T) Else If LT <> T Then EmConvK(LT, T, ExplConv(LT, T), False);
    If (Op In [OP_PLUS, OP_MINUS]) And (Ty^[RT]^.Kind <> TY_ENUM) Then GenConv(B, UnderT(T))
    Else GenConv(B, T);
    If IsCmpOp(Op) Then
    Begin
      Emit(IR_CMP, CCOf(Op), OKOf(T), 0);
      GenBinOp := TBool;
    End
    Else
    Begin
      Code := BinOpCode(Op);
      Emit(IR_BIN, Code, OKOf(T), 0);
      If (Op = OP_MINUS) And (Ty^[LT]^.Kind = TY_ENUM) And (Ty^[RT]^.Kind = TY_ENUM) Then GenBinOp := UnderT(T)
      Else GenBinOp := T;
    End;
    Exit;
  End;
  If Not (IsNumeric(LT) And IsNumeric(RT)) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 19, 'Impossible d''appliquer l''op' + #130 + 'rateur ''' + OP_NAMES[Op] + ''' aux op' + #130 + 'randes de type ''' +
      TypeName(LT) + ''' et ''' + TypeName(RT) + '''');
    If Not LeftDone Then GenVoid(A) Else EmPop(LT);
    GenVoid(B);
    Emit(IR_PUSHI, 0, 0, 0);
    GenBinOp := TError;
    Exit;
  End;
  { decalages : type de l'operande gauche promu }
  If Op In [OP_SHL, OP_SHR, OP_SHRU] Then
  Begin
    T := NumPromote(LT, TInt);
    If IsFloatT(T) Then ErrorAt(N^.Ln, N^.Cl, 19, 'D' + #130 + 'calage impossible sur un r' + #130 + 'el');
    If Not LeftDone Then GenConv(A, T) Else EmConvK(LT, T, ImplConv(LT, T), False);
    GenConv(B, TInt);
    K := OKOf(T);
    If (Op = OP_SHRU) Then
    Begin
      If K = OK_I4 Then K := OK_U4 Else If K = OK_I8 Then K := OK_U8;
    End;
    Emit(IR_BIN, BO_SHL + Ord(Op <> OP_SHL), K, 0);
    GenBinOp := T;
    Exit;
  End;
  T := NumPromoteN(A, B, LT, RT);
  { constante entiere et ulong : int positif accepte }
  If Not LeftDone Then GenConv(A, T) Else EmConvK(LT, T, ImplConv(LT, T), False);
  If ((T = TULong) Or (T = TUInt)) And (RT <> T) Then
  Begin
    Ok := EvalConst(B, CB, K);
    If Ok And (CB.K = CK_INT) And (CB.I >= 0) Then EmConstAs(CB, T) Else GenConv(B, T);
  End
  Else GenConv(B, T);
  If IsCmpOp(Op) Then
  Begin
    Emit(IR_CMP, CCOf(Op), OKOf(T), 0);
    GenBinOp := TBool;
    Exit;
  End;
  Code := BinOpCode(Op);
  If Code = 0 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 19, 'Op' + #130 + 'rateur ''' + OP_NAMES[Op] + ''' non valide ici');
    GenBinOp := T; Exit;
  End;
  If IsFloatT(T) And (Code In [BO_AND, BO_OR, BO_XOR]) Then
    ErrorAt(N^.Ln, N^.Cl, 19, 'Impossible d''appliquer l''op' + #130 + 'rateur ''' + OP_NAMES[Op] + ''' ' + #133 + ' des r' + #130 + 'els');
  Emit(IR_BIN, Code, OKOf(T), Ord(CurChecked And (Code In [BO_ADD, BO_SUB, BO_MUL])));
  GenBinOp := T;
End;

Function GenBinary(N : PNode) : LongInt;
Var L1, L2, T, Tmp, RT : LongInt;
Begin
  Case N^.Op Of
    OP_ANDAND, OP_OROR :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        GenBranch(N, L1, False);
        Emit(IR_PUSHI, 1, 0, 0);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        Emit(IR_PUSHI, 0, 0, 0);
        EmitLabel(L2);
        GenBinary := TBool;
      End;
    OP_QQ :
      Begin
        { a ?? b }
        T := TypeOfX(N^.A, 0);
        L1 := NewLabel; L2 := NewLabel;
        If IsNullableT(T) Then
        Begin
          Tmp := TempOf(T);
          GenExpr(N^.A, 0);
          EmSt(Tmp, T);
          RT := TypeOfX(N^.B, NullableArg(T));
          If RT <> T Then RT := NullableArg(T);
          Emit(IR_LDLOC, Tmp, M_U1, 1);
          Emit(IR_JF, L1, 0, 0);
          If RT = T Then EmLd(Tmp, T)
          Else EmLd(Tmp + FindMember(T, NameId('value'))^.Ofs, RT);
          Emit(IR_JMP, L2, 0, 0);
          EmitLabel(L1);
          GenConv(N^.B, RT);
          EmitLabel(L2);
          GenBinary := RT;
          Exit;
        End;
        GenExpr(N^.A, 0);
        Emit(IR_DUP, 4, 0, 0);
        Emit(IR_JT, L2, 0, 0);
        Emit(IR_POP, 4, 0, 0);
        If T = TNull Then T := TypeOfX(N^.B, 0);
        GenConv(N^.B, T);
        EmitLabel(L2);
        GenBinary := T;
      End;
  Else
    GenBinary := GenBinOp(N, N^.Op, N^.A, N^.B, 0, False);
  End;
End;

Procedure GenBranch(N : PNode; L : LongInt; JumpIf : Boolean);
Var C : TConst; T, LT, RT, Lx, PT, Tmp : LongInt; Cand : TCand; Simple : Boolean;
Begin
  If EvalConst(N, C, T) And (C.K = CK_INT) Then
  Begin
    If (C.I <> 0) = JumpIf Then Emit(IR_JMP, L, 0, 0);
    Exit;
  End;
  Case N^.K Of
    NK_UNARY :
      If N^.Op = OP_NOT Then Begin GenBranch(N^.A, L, Not JumpIf); Exit; End;
    NK_BIN :
      Case N^.Op Of
        OP_ANDAND :
          Begin
            If JumpIf Then
            Begin
              Lx := NewLabel;
              GenBranch(N^.A, Lx, False);
              GenBranch(N^.B, L, True);
              EmitLabel(Lx);
            End
            Else
            Begin
              GenBranch(N^.A, L, False);
              GenBranch(N^.B, L, False);
            End;
            Exit;
          End;
        OP_OROR :
          Begin
            If JumpIf Then
            Begin
              GenBranch(N^.A, L, True);
              GenBranch(N^.B, L, True);
            End
            Else
            Begin
              Lx := NewLabel;
              GenBranch(N^.A, Lx, True);
              GenBranch(N^.B, L, False);
              EmitLabel(Lx);
            End;
            Exit;
          End;
        OP_EQ, OP_NE, OP_LT, OP_LE, OP_GT, OP_GE :
          Begin
            If HasDeclX(N^.A) Then RT := TypeOfX2(N^.A, N^.B, 0, LT)
            Else Begin LT := TypeOfX(N^.A, 0); RT := TypeOfX(N^.B, 0); End;
            Simple := IsNumeric(UnderT(LT)) And IsNumeric(UnderT(RT)) And Not IsNullableT(LT) And Not IsNullableT(RT) And
              ((Ty^[LT]^.Kind <> TY_ENUM) Or (Ty^[RT]^.Kind <> TY_ENUM) Or (LT = RT));
            If Simple Then
            Begin
              If (Ty^[LT]^.Kind = TY_ENUM) Then PT := LT
              Else If (Ty^[RT]^.Kind = TY_ENUM) Then PT := RT
              Else PT := NumPromoteN(N^.A, N^.B, LT, RT);
              GenConv(N^.A, PT);
              GenConv(N^.B, PT);
              T := CCOf(N^.Op);
              If Not JumpIf Then
                Case T Of
                  CC_EQ : T := CC_NE; CC_NE : T := CC_EQ; CC_LT : T := CC_GE;
                  CC_GE : T := CC_LT; CC_GT : T := CC_LE; CC_LE : T := CC_GT;
                End;
              { reels : NaN rend toute comparaison fausse ; le generateur en tient compte }
              If IsFloatT(PT) And Not JumpIf Then Emit4(IR_JCMP, L, T, OKOf(PT), 1)
              Else Emit(IR_JCMP, L, T, OKOf(PT));
              Exit;
            End;
          End;
      End;
    NK_IS :
      Begin
        Lx := NewLabel;
        T := TypeOfX(N^.A, 0);
        Tmp := TempOf(T);
        GenExpr(N^.A, 0);
        EmSt(Tmp, T);
        If JumpIf Then
        Begin
          GenPattern(N^.B, Tmp, T, Lx);
          Emit(IR_JMP, L, 0, 0);
          EmitLabel(Lx);
        End
        Else GenPattern(N^.B, Tmp, T, L);
        Exit;
      End;
  End;
  GenConv(N, TBool);
  If JumpIf Then Emit(IR_JT, L, 0, 0) Else Emit(IR_JF, L, 0, 0);
End;

{ ---------------- unaires, ++/--, affectations ---------------- }

Function GenUnary(N : PNode) : LongInt;
Var T, R : LongInt; C : TCand; S : PCallCtx; M : PMember; Best : LongInt;
Begin
  T := TypeOfX(N^.A, 0);
  { operateur utilisateur }
  If Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT] Then
  Begin
    PushCC(S);
    M := Ty^[T]^.Mem;
    EnsureType(T, 4);
    M := Ty^[T]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Name = OpMethodName(N^.Op, 0, 1)) And (M^.NP = 1) Then AddCand(M);
      M := M^.Next;
    End;
    If CC^.NCands > 0 Then
    Begin
      CC^.NArgs := 1;
      FillChar(CC^.Args[0], SizeOf(TArgInfo), 0);
      CC^.Args[0].N := N^.A; CC^.Args[0].Ty := T;
      Best := PickCand(Nil);
      If Best >= 0 Then
      Begin
        C := CC^.Cands[Best];
        GenConv(N^.A, ParamTy(C, 0));
        EmCallM(C.M, 0, Nil, False);
        GenUnary := C.M^.Ty;
        PopCC(S);
        Exit;
      End;
    End;
    PopCC(S);
  End;
  Case N^.Op Of
    OP_NOT :
      Begin
        GenConv(N^.A, TBool);
        Emit(IR_BOOLNOT, 0, 0, 0);
        GenUnary := TBool;
      End;
    OP_MINUS, OP_PLUS, OP_TILDE :
      Begin
        If IsNullableT(T) Then
        Begin
          GenUnary := GenNullableBin(BinNode(OP_MINUS, NewNode(NK_INT, N^.Ln, N^.Cl), N^.A), OP_MINUS, TInt, T);
          Exit;
        End;
        If Not IsNumeric(UnderT(T)) Then
        Begin
          If T <> TError Then
            ErrorAt(N^.Ln, N^.Cl, 23, 'Impossible d''appliquer l''op' + #130 + 'rateur ''' + OP_NAMES[N^.Op] + ''' ' + #133 + ' un op' + #130 + 'rande de type ''' + TypeName(T) + '''');
          GenExpr(N^.A, 0);
          GenUnary := T;
          Exit;
        End;
        If Ty^[T]^.Kind = TY_ENUM Then R := T
        Else
        Begin
          R := NumPromote(T, TInt);
          If (N^.Op = OP_MINUS) And (R = TUInt) Then R := TLong;
        End;
        GenConv(N^.A, R);
        If N^.Op = OP_MINUS Then Emit(IR_UN, UO_NEG, OKOf(R), Ord(CurChecked))
        Else If N^.Op = OP_TILDE Then Emit(IR_UN, UO_NOT, OKOf(R), 0);
        GenUnary := R;
      End;
  Else
    GenUnary := GenExpr(N^.A, 0);
  End;
End;

{ ++ et -- }
Procedure GenIncDec(N : PNode; Keep : Boolean);
Var R : TRes; T, Old, NewT, Op : LongInt; One : PNode; S : PCallCtx; M : PMember;
Begin
  ResolveExpr(N^.A, R, 0);
  T := R.Ty;
  If (T = TError) Or (T <= 0) Then Exit;
  If N^.Op = OP_INC Then Op := OP_PLUS Else Op := OP_MINUS;
  LoadRes(R);
  Old := 0;
  If Keep And (N^.K = NK_POSTINC) Then
  Begin
    Old := TempOf(T);
    EmDup(T);
    EmSt(Old, T);
  End;
  One := NewNode(NK_INT, N^.Ln, N^.Cl);
  One^.IV := 1;
  M := Nil;
  If Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT] Then
  Begin
    M := FindMethod(T, OpMethodName(N^.Op, 0, 1), 1);
    If M <> Nil Then Begin EmCallM(M, 0, Nil, False); NewT := M^.Ty; End;
  End;
  If M = Nil Then
  Begin
    If Ty^[T]^.Kind = TY_ENUM Then
    Begin
      GenConv(One, UnderT(T));
      Emit(IR_BIN, BinOpCode(Op), OKOf(T), 0);
      NewT := T;
    End
    Else NewT := GenBinOp(N, Op, Nil, One, T, True);
  End;
  If NewT <> T Then EmConvK(NewT, T, ExplConv(NewT, T), CurChecked);
  NewT := TempOf(T);
  EmSt(NewT, T);
  StoreRes(R, Nil, NewT, False);
  If Keep Then
  Begin
    If Old <> 0 Then EmLd(Old, T) Else EmLd(NewT, T);
  End;
End;

Procedure GenDeconstruct(N : PNode; Keep : Boolean); Forward;

Procedure GenAssign(N : PNode; Keep : Boolean);
Var R : TRes; T, Op, Tmp, Lb, RT : LongInt; M : PMember;
Begin
  Op := N^.Op;
  If (Op = OP_ASSIGN) And (N^.A^.K = NK_TUPLE) Then Begin GenDeconstruct(N, Keep); Exit; End;
  If (Op = OP_ASSIGN) And (N^.A^.K = NK_NAME) And (N^.A^.N = NameId('_')) And (FindLocal(N^.A^.N) = Nil) Then
  Begin
    { rejet }
    T := GenExpr(N^.B, 0);
    If Not Keep Then EmPop(T);
    Exit;
  End;
  ResolveExpr(N^.A, R, 0);
  T := R.Ty;
  If (R.K = RK_FIELD) And (R.M^.Ty = 0) Then
  Begin
    { variable globale var : type deduit }
    R.M^.Ty := TypeOfX(N^.B, 0);
    EnsureType(R.M^.Owner, 5);
    R.M^.Ofs := BssAlloc(TypeSize(R.M^.Ty), TypeAlign(R.M^.Ty));
    T := R.M^.Ty; R.Ty := T;
  End;
  If Op = OP_ASSIGN Then
  Begin
    If (R.K = RK_LOCAL) And (NoEmit = 0) Then
    Begin
      { x = x : CS1717 }
      If (N^.B^.K = NK_NAME) And (N^.B^.N = R.L^.Name) And (N^.A^.K = NK_NAME) Then
        WarnAt(3, N^.Ln, N^.Cl, 1717, 'Assignation ' + #133 + ' la m' + #136 + 'me variable : vouliez-vous assigner autre chose ?');
    End;
    StoreRes(R, N^.B, 0, Keep);
    Exit;
  End;
  If T = TError Then Begin GenVoid(N^.B); Exit; End;
  { evenement : add / remove }
  If R.K = RK_EVENT Then
  Begin
    M := R.M;
    GenConv(N^.B, M^.Ty);
    If Not R.IsStatic Then EmRecvNC(R);
    If Op = OP_PLUSEQ Then EmCallM(M^.Getter, 0, Nil, True) Else EmCallM(M^.Setter, 0, Nil, True);
    Exit;
  End;
  If Op = OP_QQEQ Then
  Begin
    Lb := NewLabel;
    LoadRes(R);
    If IsNullableT(T) Then EmHasValue(T);
    Emit(IR_JT, Lb, 0, 0);
    StoreRes(R, N^.B, 0, False);
    EmitLabel(Lb);
    If Keep Then LoadRes(R);
    Exit;
  End;
  { a op= b }
  LoadRes(R);
  RT := GenBinOp(N, BaseOp(Op), Nil, N^.B, T, True);
  If RT <> T Then EmConvK(RT, T, ExplConv(RT, T), CurChecked);
  Tmp := TempOf(T);
  EmSt(Tmp, T);
  StoreRes(R, Nil, Tmp, Keep);
End;

{ (a, b) = expr }
Procedure GenDeconstruct(N : PNode; Keep : Boolean);
Var E, V : PNode; Tmps : Array[0..15] Of LongInt; Tys : Array[0..15] Of LongInt; K, I, T, Tmp : LongInt;
    R : TRes; L : PLocal; F, M : PMember; B, Lp : LongInt;
Begin
  K := 0;
  If N^.B^.K = NK_TUPLE Then
  Begin
    V := N^.B^.L;
    While (V <> Nil) And (K < 16) Do
    Begin
      Tys[K] := GenExpr(V, 0);
      Tmps[K] := TempOf(Tys[K]);
      EmSt(Tmps[K], Tys[K]);
      Inc(K);
      V := V^.Nx;
    End;
  End
  Else
  Begin
    T := GenExpr(N^.B, 0);
    Tmp := TempOf(T);
    EmSt(Tmp, T);
    If T = TError Then Exit;
    If FindMember(T, NameId('Item1')) = Nil Then
    Begin
      { methode Deconstruct(out a, out b...) }
      E := N^.A^.L; I := 0;
      While E <> Nil Do Begin Inc(I); E := E^.Nx; End;
      F := Nil; B := T; Lp := 0;
      While (B > 0) And (F = Nil) And (Lp < 64) Do
      Begin
        EnsureType(B, 4);
        M := Ty^[B]^.Mem;
        While M <> Nil Do
        Begin
          If (M^.Name = NameId('Deconstruct')) And (M^.Kind = MK_METHOD) And (M^.NP = I) And (M^.Flags And MF_STATIC = 0) Then
          Begin F := M; Break; End;
          M := M^.Next;
        End;
        If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
        B := Ty^[B]^.Base; Inc(Lp);
      End;
      If (F = Nil) Or (I > 16) Then Begin ErrorAt(N^.Ln, N^.Cl, 8129, 'D' + #130 + 'construction impossible : pas de m' + #130 + 'thode Deconstruct ' + #133 + ' ' + IStr(I) + ' param' + #138 + 'tre(s)'); Exit; End;
      For K := 0 To I - 1 Do
      Begin
        Tys[K] := F^.P^[K].Ty;
        Tmps[K] := TempOf(Tys[K]);
        Emit(IR_LDLOCA, Tmps[K], 0, 0);
      End;
      K := I;
      If IsValueType(T) Then Emit(IR_LDLOCA, Tmp, 0, 0)
      Else Begin EmLd(Tmp, T); Emit(IR_NULLCHK, 0, 0, 0); End;
      EmCallM(F, 0, Nil, True);
    End
    Else
    Begin
    E := N^.A^.L;
    While (E <> Nil) And (K < 16) Do
    Begin
      F := FindMember(T, NameId('Item' + IStr(K + 1)));
      If F = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 8129, 'D' + #130 + 'construction impossible'); Exit; End;
      Tys[K] := F^.Ty;
      Tmps[K] := Tmp + F^.Ofs;
      Inc(K);
      E := E^.Nx;
    End;
    End;
  End;
  E := N^.A^.L; I := 0;
  While (E <> Nil) And (I < K) Do
  Begin
    If E^.K = NK_DECLX Then
    Begin
      T := Tys[I];
      If (E^.T <> Nil) And Not ((E^.T^.Op = TS_NAME) And (E^.T^.N = N_VAR)) Then T := ResolveTypeHere(E^.T);
      If E^.N <> NameId('_') Then
      Begin
        L := DeclareLocal(E^.N, T, E^.Ln, E^.Cl);
        L^.Assigned := True;
        FillChar(R, SizeOf(R), 0);
        R.K := RK_LOCAL; R.L := L; R.Ty := T; R.Node := E;
        If T <> Tys[I] Then
        Begin
          EmLd(Tmps[I], Tys[I]);
          EmConvK(Tys[I], T, ImplConv(Tys[I], T), False);
          Tmp := TempOf(T); EmSt(Tmp, T);
          StoreRes(R, Nil, Tmp, False);
        End
        Else StoreRes(R, Nil, Tmps[I], False);
      End;
    End
    Else If Not ((E^.K = NK_NAME) And (E^.N = NameId('_'))) Then
    Begin
      ResolveExpr(E, R, 0);
      If R.Ty <> Tys[I] Then
      Begin
        EmLd(Tmps[I], Tys[I]);
        EmConvK(Tys[I], R.Ty, ImplConv(Tys[I], R.Ty), False);
        Tmp := TempOf(R.Ty); EmSt(Tmp, R.Ty);
        StoreRes(R, Nil, Tmp, False);
      End
      Else StoreRes(R, Nil, Tmps[I], False);
    End;
    Inc(I);
    E := E^.Nx;
  End;
  If Keep Then Emit(IR_PUSHI, 0, 0, 0);
End;
{ ==================================================================== }
{ 8g : conversions explicites, motifs, lambdas, GenExpr                }
{ ==================================================================== }

Procedure GenThrowVal(T : LongInt; N : PNode);
Begin
  If (T <> TError) And Not RefConv(T, TException) Then
    ErrorAt(N^.Ln, N^.Cl, 155, 'Le type lev' + #130 + ' doit d' + #130 + 'river de System.Exception');
  EmCallM(FindRtMethod('Throw'), 0, Nil, False);
End;

Function GenCast(N : PNode) : LongInt;
Var T, S, K : LongInt;
Begin
  T := ResolveTypeHere(N^.T);
  GenCast := T;
  If (N^.A^.K = NK_LAMBDA) And IsDelegateT(T) Then Begin GenLambdaTo(N^.A, T); Exit; End;
  S := GenExpr(N^.A, T);
  If (S = T) Or (S = TError) Or (T = TError) Then Exit;
  If S = TMGroup Then Exit;
  K := ExplConv(S, T);
  If K = CV_NONE Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 30, 'Impossible de convertir le type ''' + TypeName(S) + ''' en ''' + TypeName(T) + '''');
    Exit;
  End;
  EmConvK(S, T, K, CurChecked);
End;

{ test de type : valeur (reference) en pile -> booleen }
Procedure EmIsInst(T : LongInt);
Begin
  EnsureType(T, 6);
  Ty^[T]^.NeedVT := True;
  Emit(IR_PUSHTI, T, 0, 0);
  EmCallM(FindRtMethod('IsInst'), 0, Nil, False);
End;

Function GenAs(N : PNode) : LongInt;
Var T, S, Tmp, Lb, Lb2 : LongInt;
Begin
  T := ResolveTypeHere(N^.T);
  GenAs := T;
  S := GenExpr(N^.A, 0);
  If IsValueType(S) Then EmBox(S);
  If IsNullableT(T) Then
  Begin
    Tmp := FrameAlloc(4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Lb := NewLabel; Lb2 := NewLabel;
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    EmIsInst(NullableArg(T));
    Emit(IR_JF, Lb, 0, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    EmLdInd(4, NullableArg(T));
    EmWrapNullable(T);
    Emit(IR_JMP, Lb2, 0, 0);
    EmitLabel(Lb);
    EmZero(T);
    EmitLabel(Lb2);
    Exit;
  End;
  If Not IsRefType(T) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 77, 'L''op' + #130 + 'rateur as doit ' + #136 + 'tre utilis' + #130 + ' avec un type r' + #130 + 'f' + #130 + 'rence ou nullable');
    Exit;
  End;
  If RefConv(S, T) Then Exit;
  Emit(IR_PUSHTI, T, 0, 0);
  EnsureType(T, 6);
  Ty^[T]^.NeedVT := True;
  EmCallM(FindRtMethod('AsClass'), 0, Nil, False);
End;

{ ---------------- motifs ---------------- }

Procedure DeclPatVar(Name, T, Tmp, VT : LongInt; P : PNode);
Var L : PLocal; R : TRes; X : LongInt;
Begin
  If (Name = 0) Or (Name = NameId('_')) Then Exit;
  L := DeclareLocal(Name, T, P^.Ln, P^.Cl);
  L^.Assigned := True;
  FillChar(R, SizeOf(R), 0);
  R.K := RK_LOCAL; R.L := L; R.Ty := T; R.Node := P;
  If T = VT Then StoreRes(R, Nil, Tmp, False)
  Else
  Begin
    { valeur convertie (deja verifiee) }
    EmLd(Tmp, VT);
    If IsValueType(T) And Not IsValueType(VT) Then EmLdInd(4, T)
    Else If IsNullableT(VT) And (T = NullableArg(VT)) Then
    Begin
      EmPop(VT);
      EmLd(Tmp + FindMember(VT, NameId('value'))^.Ofs, T);
    End;
    X := TempOf(T);
    EmSt(X, T);
    StoreRes(R, Nil, X, False);
  End;
End;

{ test de type pour un motif : saute a FailL si la valeur (Tmp, VT) n'est pas un T }
Procedure PatTypeTest(T, Tmp, VT, FailL : LongInt);
Begin
  If T = VT Then
  Begin
    If IsRefType(VT) Then Begin EmLd(Tmp, VT); Emit(IR_JF, FailL, 0, 0); End;
    Exit;
  End;
  If IsNullableT(VT) And (T = NullableArg(VT)) Then
  Begin
    Emit(IR_LDLOC, Tmp, M_U1, 1);
    Emit(IR_JF, FailL, 0, 0);
    Exit;
  End;
  If IsValueType(VT) Then
  Begin
    { valeur : le type statique decide }
    If Not ((T = TObject) Or (ImplConv(VT, T) In [CV_ID, CV_BOX])) Then Emit(IR_JMP, FailL, 0, 0);
    Exit;
  End;
  EmLd(Tmp, VT);
  If RefConv(VT, T) Then
  Begin
    Emit(IR_JF, FailL, 0, 0);
    Exit;
  End;
  EmIsInst(T);
  Emit(IR_JF, FailL, 0, 0);
End;

Procedure GenPattern(P : PNode; VTmp, VT, FailL : LongInt);
Var T, Lok, L2, Tmp, Tmp2, MT : LongInt; C : TConst; CT : LongInt; S : PNode; R : TRes; E : PNode;
Begin
  Case P^.K Of
    NK_PDISCARD : ;
    NK_PVAR : DeclPatVar(P^.N, VT, VTmp, VT, P);
    NK_PTYPE :
      Begin
        If P^.Op = 1 Then Begin DeclPatVar(P^.N, VT, VTmp, VT, P); Exit; End;
        T := ResolveTypeHere(P^.T);
        PatTypeTest(T, VTmp, VT, FailL);
        If P^.N <> 0 Then
        Begin
          If IsValueType(VT) And (T <> VT) And Not IsNullableT(VT) Then
          Begin
            { valeur vers interface / object : boite }
            Tmp := TempOf(T);
            EmLd(VTmp, VT); EmBox(VT); EmSt(Tmp, T);
            DeclPatVar(P^.N, T, Tmp, T, P);
          End
          Else DeclPatVar(P^.N, T, VTmp, VT, P);
        End;
      End;
    NK_PCONST :
      Begin
        { un nom de type ? }
        If (P^.A^.K In [NK_NAME, NK_MEMBER]) And Not EvalConst(P^.A, C, CT) Then
        Begin
          T := NameAsType(P^.A);
          If T > 0 Then
          Begin
            PatTypeTest(T, VTmp, VT, FailL);
            Exit;
          End;
        End;
        If P^.A^.K = NK_NULL Then
        Begin
          If IsNullableT(VT) Then Begin Emit(IR_LDLOC, VTmp, M_U1, 1); Emit(IR_JT, FailL, 0, 0); End
          Else If IsRefType(VT) Then Begin EmLd(VTmp, VT); Emit(IR_JT, FailL, 0, 0); End
          Else Emit(IR_JMP, FailL, 0, 0);
          Exit;
        End;
        If ((VT = TObject) Or (Ty^[VT]^.Kind = TY_IFACE)) And EvalConst(P^.A, C, CT) And (CT <> TString) Then
        Begin
          { object is 5 : type puis valeur }
          PatTypeTest(CT, VTmp, VT, FailL);
          Tmp := TempOf(CT);
          EmLd(VTmp, VT); EmLdInd(4, CT); EmSt(Tmp, CT);
          GenBranch(BinNode(OP_EQ, TempNode(Tmp, CT, P), P^.A), FailL, False);
          Exit;
        End;
        If (VT = TObject) And EvalConst(P^.A, C, CT) And (CT = TString) Then
        Begin
          PatTypeTest(TString, VTmp, VT, FailL);
          GenBranch(BinNode(OP_EQ, TempNode(VTmp, TString, P), P^.A), FailL, False);
          Exit;
        End;
        GenBranch(BinNode(OP_EQ, TempNode(VTmp, VT, P), P^.A), FailL, False);
      End;
    NK_PREL :
      Begin
        If IsNullableT(VT) Then
        Begin
          Emit(IR_LDLOC, VTmp, M_U1, 1); Emit(IR_JF, FailL, 0, 0);
          GenBranch(BinNode(P^.Op, TempNode(VTmp + FindMember(VT, NameId('value'))^.Ofs, NullableArg(VT), P), P^.A), FailL, False);
          Exit;
        End;
        If (VT = TObject) And EvalConst(P^.A, C, CT) Then
        Begin
          PatTypeTest(CT, VTmp, VT, FailL);
          Tmp := TempOf(CT);
          EmLd(VTmp, VT); EmLdInd(4, CT); EmSt(Tmp, CT);
          GenBranch(BinNode(P^.Op, TempNode(Tmp, CT, P), P^.A), FailL, False);
          Exit;
        End;
        GenBranch(BinNode(P^.Op, TempNode(VTmp, VT, P), P^.A), FailL, False);
      End;
    NK_PAND :
      Begin
        GenPattern(P^.A, VTmp, VT, FailL);
        GenPattern(P^.B, VTmp, VT, FailL);
      End;
    NK_POR :
      Begin
        Lok := NewLabel; L2 := NewLabel;
        GenPattern(P^.A, VTmp, VT, L2);
        Emit(IR_JMP, Lok, 0, 0);
        EmitLabel(L2);
        GenPattern(P^.B, VTmp, VT, FailL);
        EmitLabel(Lok);
      End;
    NK_PNOT :
      Begin
        L2 := NewLabel;
        GenPattern(P^.A, VTmp, VT, L2);
        Emit(IR_JMP, FailL, 0, 0);
        EmitLabel(L2);
      End;
    NK_PPROP :
      Begin
        T := VT;
        Tmp := VTmp;
        If P^.T <> Nil Then
        Begin
          T := ResolveTypeHere(P^.T);
          PatTypeTest(T, VTmp, VT, FailL);
          If T <> VT Then
          Begin
            Tmp := TempOf(T);
            EmLd(VTmp, VT);
            If IsValueType(T) Then EmLdInd(4, T);
            EmSt(Tmp, T);
          End;
        End
        Else If IsRefType(VT) Then
        Begin
          EmLd(VTmp, VT); Emit(IR_JF, FailL, 0, 0);
        End;
        S := P^.L;
        While S <> Nil Do
        Begin
          E := NewNode(NK_MEMBER, S^.Ln, S^.Cl);
          E^.A := TempNode(Tmp, T, S);
          E^.N := S^.N;
          If S^.A <> Nil Then
          Begin
            { A.B : p }
            E^.A := NewNode(NK_MEMBER, S^.Ln, S^.Cl);
            E^.A^.A := TempNode(Tmp, T, S); E^.A^.N := S^.N;
            E^.N := S^.A^.N;
          End;
          MT := TypeOfX(E, 0);
          Tmp2 := TempOf(MT);
          GenExpr(E, 0);
          EmSt(Tmp2, MT);
          GenPattern(S^.B, Tmp2, MT, FailL);
          S := S^.Nx;
        End;
        If P^.N <> 0 Then DeclPatVar(P^.N, T, Tmp, T, P);
      End;
  End;
End;

Function GenIs(N : PNode) : LongInt;
Var L1, L2 : LongInt;
Begin
  L1 := NewLabel; L2 := NewLabel;
  GenBranch(N, L1, False);
  Emit(IR_PUSHI, 1, 0, 0);
  Emit(IR_JMP, L2, 0, 0);
  EmitLabel(L1);
  Emit(IR_PUSHI, 0, 0, 0);
  EmitLabel(L2);
  GenIs := TBool;
End;

Function ArmsType(L : PNode; Want : LongInt) : LongInt;
Var T, A : LongInt;
Begin
  T := 0;
  While L <> Nil Do
  Begin
    If L^.A^.K <> NK_THROWX Then
    Begin
      A := TypeOfX(L^.A, Want);
      If (T = 0) Or (T = TNull) Then T := A
      Else If (A <> T) And (A <> TNull) And (ImplConv(T, A) <> CV_NONE) And (ImplConv(A, T) = CV_NONE) Then T := A;
    End;
    L := L^.Nx;
  End;
  If (T = 0) Or (T = TNull) Then T := TObject;
  ArmsType := T;
End;

Function GenSwitchX(N : PNode; Want : LongInt) : LongInt;
Var ST, Tmp, RT, Lend, Lnext : LongInt; A : PNode;
Begin
  ST := TypeOfX(N^.A, 0);
  Tmp := TempOf(ST);
  GenExpr(N^.A, 0);
  EmSt(Tmp, ST);
  If (Want > 0) And (Want <> TError) Then RT := Want Else RT := ArmsType(N^.L, 0);
  Lend := NewLabel;
  A := N^.L;
  While A <> Nil Do
  Begin
    Lnext := NewLabel;
    ScopeOpen(Nil);
    GenPattern(A^.B, Tmp, ST, Lnext);
    If A^.C <> Nil Then GenBranch(A^.C, Lnext, False);
    If A^.A^.K = NK_THROWX Then GenExpr(A^.A, RT)
    Else
    Begin
      GenConv(A^.A, RT);
      Emit(IR_JMP, Lend, 0, 0);
    End;
    ScopeClose;
    EmitLabel(Lnext);
    A := A^.Nx;
  End;
  EmCallM(FindRtMethod('ThrowSwitch'), 0, Nil, False);
  EmZero(RT);
  EmitLabel(Lend);
  GenSwitchX := RT;
End;

Function GenCond(N : PNode; Want : LongInt) : LongInt;
Var TA, TB, T, L1, L2 : LongInt;
Begin
  { les branches voient les variables declarees dans la condition (out var) }
  If N^.B^.K = NK_THROWX Then TA := 0 Else If HasDeclX(N^.A) Then TA := TypeOfX2(N^.A, N^.B, Want, T) Else TA := TypeOfX(N^.B, Want);
  If N^.C^.K = NK_THROWX Then TB := 0 Else If HasDeclX(N^.A) Then TB := TypeOfX2(N^.A, N^.C, Want, T) Else TB := TypeOfX(N^.C, Want);
  If TA = 0 Then T := TB
  Else If TB = 0 Then T := TA
  Else If TA = TB Then T := TA
  Else If (TA = TNull) And IsValueType(TB) Then T := NullableOf(TB)
  Else If (TB = TNull) And IsValueType(TA) Then T := NullableOf(TA)
  Else If TA = TNull Then T := TB
  Else If TB = TNull Then T := TA
  Else If ImplConv(TA, TB) <> CV_NONE Then T := TB
  Else If ImplConv(TB, TA) <> CV_NONE Then T := TA
  Else If (Want > 0) And (Want <> TError) Then T := Want
  Else
  Begin
    ErrorAt(N^.Ln, N^.Cl, 173, 'Le type de l''expression conditionnelle ne peut pas ' + #136 + 'tre d' + #130 + 'termin' + #130 +
      ' : pas de conversion entre ''' + TypeName(TA) + ''' et ''' + TypeName(TB) + '''');
    T := TA;
  End;
  If (TA = TLambda) And (Want > 0) Then T := Want;
  If (T = TLambda) Or (T = TMGroup) Then T := Want;
  If (Want > 0) And IsRefType(Want) And IsRefType(T) And (T <> Want) And (ImplConv(T, Want) <> CV_NONE) Then T := Want;
  L1 := NewLabel; L2 := NewLabel;
  GenBranch(N^.A, L1, False);
  GenConv(N^.B, T);
  Emit(IR_JMP, L2, 0, 0);
  EmitLabel(L1);
  GenConv(N^.C, T);
  EmitLabel(L2);
  GenCond := T;
End;

{ ---------------- lambdas et groupes de methodes ---------------- }

Function CurDispDepth : LongInt;
Begin
  If CurScope <> Nil Then CurDispDepth := CurScope^.DispDepth Else CurDispDepth := CurThisDepth;
End;

Procedure EmDelegate(DT, FnIdx : LongInt; TargetFromStack : Boolean);
Var Tmp, TT : LongInt;
Begin
  { la cible eventuelle est en pile }
  TT := 0;
  If TargetFromStack Then
  Begin
    TT := FrameAlloc(4);
    Emit(IR_STLOC, TT, M_I4, 4);
  End;
  Tmp := FrameAlloc(4);
  EmNewObj(DT, Nil);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  If TargetFromStack Then
  Begin
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_LDLOC, TT, M_I4, 4);
    Emit(IR_STIND, DlgOfs('_target'), M_I4, 4);
  End;
  Emit(IR_LDLOC, Tmp, M_I4, 4);
  Emit(IR_PUSHFN, FnIdx, 0, 0);
  Emit(IR_STIND, DlgOfs('_fn'), M_I4, 4);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
End;

Procedure GenLambdaTo(N : PNode; DT : LongInt);
Var Inv : PMember; F, D : LongInt;
Begin
  Inv := DelegateInvoke(DT);
  If Inv = Nil Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 1660, 'Impossible de convertir une expression lambda en type ''' + TypeName(DT) + ''' : ce n''est pas un d' + #130 + 'l' + #130 + 'gu' + #130);
    Exit;
  End;
  If (N^.Y <> 1) And (ListLen(N^.L) <> Inv^.NP) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 1593, 'Le d' + #130 + 'l' + #130 + 'gu' + #130 + ' ''' + TypeName(DT) + ''' ne prend pas ' + IStr(ListLen(N^.L)) + ' arguments');
    Exit;
  End;
  If NoEmit > 0 Then Exit;
  F := FuncNew(FK_LAMBDA);
  Fn^[F]^.Node := N;
  Fn^[F]^.DelTy := DT;
  Fn^[F]^.Scope := CurScope;
  D := CurDispDepth;
  Fn^[F]^.DispDepth := D;
  Fn^[F]^.Owner := CurOwner;
  Fn^[F]^.Env := CurEnv;
  Fn^[F]^.Ctx := CurCtx;
  Fn^[F]^.OStatic := CurStatic;
  Fn^[F]^.OuterFn := CurFn;
  Fn^[F]^.M := Inv;
  Fn^[F]^.Name := 'lambda@' + Copy(Fn^[CurFn]^.Name, 1, 50);
  If N^.F And $4000 <> 0 Then
  Begin
    Fn^[F]^.IterET := IterNewET;
    Fn^[F]^.Name := 'iter@' + Copy(Fn^[CurFn]^.Name, 1, 50);
  End;
  EnsureType(DT, 6);
  If D > 0 Then
  Begin
    LoadDispFrom(CurScope, D);
    EmDelegate(DT, F, True);
  End
  Else EmDelegate(DT, F, False);
End;

{ type de retour d'une lambda pour le delegue DT (essai) }
Function LambdaRetType(N : PNode; DT : LongInt) : LongInt;
Var Inv : PMember; SScope : PScope; SFrame, SRet, SInfer, SLab, I : LongInt; SInf : Boolean; P : PNode; T : LongInt;
    SLocs : PLocal; L : PLocal;
Begin
  LambdaRetType := TError;
  Inv := DelegateInvoke(DT);
  If Inv = Nil Then Exit;
  SScope := CurScope; SFrame := CurFrame; SRet := CurRet; SInf := InferRet; SInfer := InferRetTy; SLab := LabelCnt;
  Inc(NoEmit); Inc(Suppress);
  Inc(TyEpoch);
  ScopeOpen(Nil);
  P := N^.L; I := 0;
  While (P <> Nil) And (I < Inv^.NP) Do
  Begin
    If P^.T <> Nil Then T := ResolveTypeHere(P^.T) Else T := Inv^.P^[I].Ty;
    L := DeclareLocal(P^.N, T, P^.Ln, P^.Cl);
    L^.Assigned := True;
    Inc(I); P := P^.Nx;
  End;
  If N^.A <> Nil Then T := GenExpr(N^.A, 0)
  Else
  Begin
    InferRet := True; InferRetTy := 0;
    CurRet := TError;
    GenStmt(N^.B);
    T := InferRetTy;
    If T = 0 Then T := TVoid;
  End;
  CurScope := SScope; CurFrame := SFrame; CurRet := SRet; InferRet := SInf; InferRetTy := SInfer; LabelCnt := SLab;
  Dec(NoEmit); Dec(Suppress);
  Inc(TyEpoch);
  LambdaRetType := T;
End;

Function LambdaCompatible(N : PNode; DT : LongInt) : Boolean;
Var Inv : PMember; P : PNode; I, T, R : LongInt;
Begin
  LambdaCompatible := False;
  Inv := DelegateInvoke(DT);
  If Inv = Nil Then Exit;
  If (N^.Y <> 1) And (ListLen(N^.L) <> Inv^.NP) Then Exit;
  P := N^.L; I := 0;
  While P <> Nil Do
  Begin
    If P^.T <> Nil Then
    Begin
      T := ResolveTypeHere(P^.T);
      If (T <> Inv^.P^[I].Ty) And (Ty^[Inv^.P^[I].Ty]^.Kind <> TY_TPARAM) Then Exit;
    End;
    Inc(I); P := P^.Nx;
  End;
  If (Inv^.Ty <> TVoid) And (Ty^[Inv^.Ty]^.Flags And TF_HASTP = 0) And (Ty^[Inv^.Ty]^.Kind <> TY_TPARAM) Then
  Begin
    { le delegue doit recevoir une valeur }
    For I := 0 To Inv^.NP - 1 Do If Ty^[Inv^.P^[I].Ty]^.Flags And TF_HASTP <> 0 Then Begin LambdaCompatible := True; Exit; End;
    R := LambdaRetType(N, DT);
    If (R = TVoid) Then Exit;
    If (R <> TError) And (R <> Inv^.Ty) And (ImplConv(R, Inv^.Ty) = CV_NONE) And (R <> TLambda) Then
      If Not ((N^.A <> Nil) And IsIntegral(R) And IsIntegral(Inv^.Ty)) Then Exit;
  End
  Else If Inv^.Ty <> TVoid Then
  Begin
    R := 0;
    For I := 0 To Inv^.NP - 1 Do If Ty^[Inv^.P^[I].Ty]^.Flags And TF_HASTP <> 0 Then R := 1;
    If R = 0 Then
      If LambdaRetType(N, DT) = TVoid Then Exit;
  End;
  LambdaCompatible := True;
End;

Function MGroupCompatible(Var R : TRes; DT : LongInt) : PMember;
Var Inv, M : PMember; B, I, K : LongInt; Ok : Boolean;
Begin
  MGroupCompatible := Nil;
  Inv := DelegateInvoke(DT);
  If Inv = Nil Then Exit;
  B := R.GTy;
  K := 0;
  While (B > 0) And (K < 64) Do
  Begin
    EnsureType(B, 4);
    M := Ty^[B]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Name = R.Name) And (M^.Kind = MK_METHOD) And (M^.NP = Inv^.NP) And (M^.NTP = 0) Then
      Begin
        Ok := (M^.Ty = Inv^.Ty) Or (RefConv(M^.Ty, Inv^.Ty) And IsRefType(M^.Ty));
        For I := 0 To M^.NP - 1 Do
          If (M^.P^[I].Ty <> Inv^.P^[I].Ty) And Not (IsRefType(Inv^.P^[I].Ty) And RefConv(Inv^.P^[I].Ty, M^.P^[I].Ty)) Then Ok := False;
        If Ok Then Begin MGroupCompatible := M; Exit; End;
      End;
      M := M^.Next;
    End;
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base; Inc(K);
  End;
End;

Function StaticThunk(M : PMember) : LongInt;
Var F, T : LongInt;
Begin
  T := FuncFor(M, 0, Nil);
  For F := 1 To FnCnt Do
    If (Fn^[F]^.Kind = FK_STATICTHUNK) And (Fn^[F]^.Target = T) Then Begin StaticThunk := F; Exit; End;
  F := FuncNew(FK_STATICTHUNK);
  Fn^[F]^.Target := T;
  Fn^[F]^.M := M;
  Fn^[F]^.Name := Copy('thunk@' + Fn^[T]^.Name, 1, 63);
  Fn^[F]^.RetBuf := VKOf(M^.Ty) = VK_ST;
  StaticThunk := F;
End;

Procedure GenMGroupTo(Var R : TRes; DT : LongInt; N : PNode);
Var M : PMember; Tmp : LongInt;
Begin
  M := MGroupCompatible(R, DT);
  If M = Nil Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 123, 'Aucune surcharge de ''' + NameOf(R.Name) + ''' ne correspond au d' + #130 + 'l' + #130 + 'gu' + #130 + ' ''' + TypeName(DT) + '''');
    Exit;
  End;
  If NoEmit > 0 Then Exit;
  If M^.Flags And MF_STATIC <> 0 Then
  Begin
    EmGuard(M^.Owner);
    EmDelegate(DT, StaticThunk(M), False);
    Exit;
  End;
  If R.RKind = 0 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 120, 'Une r' + #130 + 'f' + #130 + 'rence d''objet est requise pour ''' + NameOf(M^.Name) + '''');
    Exit;
  End;
  If IsValueType(R.RTy) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 9006, 'D' + #130 + 'l' + #130 + 'gu' + #130 + ' sur une m' + #130 + 'thode de structure : non pris en charge');
    Exit;
  End;
  EmRecv(R);
  EnsureType(M^.Owner, 6);
  If IsVirtualM(M) And (M^.VSlot >= 0) And (Ty^[M^.Owner]^.Kind <> TY_IFACE) Then
  Begin
    { fonction lue dans la table virtuelle de la cible }
    Tmp := FrameAlloc(4);
    EmDelegate(DT, FuncFor(M, 0, Nil), True);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    EmRecv(R);
    Emit(IR_LDIND, 0, M_I4, 4);
    Emit(IR_LDIND, 4 + 4 * M^.VSlot, M_I4, 4);
    Emit(IR_STIND, DlgOfs('_fn'), M_I4, 4);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Exit;
  End;
  EmDelegate(DT, FuncFor(M, 0, Nil), True);
End;

{ ---------------- typeof, default ---------------- }

Function GenTypeOf(T : LongInt) : LongInt;
Begin
  EnsureType(T, 6);
  Ty^[T]^.NeedVT := True;
  Emit(IR_PUSHTI, T, 0, 0);
  EmCallM(FindRtMethod('TypeFromTI'), 0, Nil, False);
  GenTypeOf := FindRtMethod('TypeFromTI')^.Ty;
End;

{ ---------------- tuples ---------------- }

Function GenTuple(N : PNode; Want : LongInt) : LongInt;
Var A : PNode; K, I, T : LongInt; Ts : Array[0..7] Of LongInt; Def : LongInt; E : PNode;
    Nm, Tl, Dn, X : PNode; Any, Expl : Boolean;
Begin
  K := ListLen(N^.L);
  GenTuple := TError;
  If (K < 2) Or (K > 7) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 9007, 'Tuple de ' + IStr(K) + ' ' + #130 + 'l' + #130 + 'ments non pris en charge');
    Exit;
  End;
  A := N^.L; I := 0;
  While A <> Nil Do
  Begin
    If (Want > 0) And (Ty^[Want]^.NTA = K) And (Ty^[Want]^.GenDef > 0) Then Ts[I] := Ty^[Want]^.TA^[I]
    Else Ts[I] := TypeOfX(A, 0);
    If Ts[I] = TNull Then Ts[I] := TObject;
    Inc(I); A := A^.Nx;
  End;
  Def := LibType('System', 'ValueTuple', K);
  If Def = 0 Then Exit;
  T := Instantiate(Def, K, PLongArr(@Ts));
  If (Ty^[T]^.TupNames = Nil) Or ((Ty^[T]^.TupNames^.F = 1) And (N^.D <> Nil)) Then
  Begin
    { noms d'elements : explicites (a: 1) ou deduits des noms de variables }
    Nm := Nil; Tl := Nil; Any := False; A := N^.L; Dn := N^.D; Expl := False;
    While A <> Nil Do
    Begin
      X := NewNode(NK_TYPE, A^.Ln, A^.Cl);
      If (Dn <> Nil) And (Dn^.Y <> 0) Then Begin X^.Y := Dn^.Y; Expl := True; End
      Else If (A^.K = NK_NAME) And (A^.L = Nil) Then X^.Y := A^.N
      Else If A^.K = NK_MEMBER Then X^.Y := A^.N;
      If X^.Y <> 0 Then Any := True;
      If Nm = Nil Then Nm := X Else Tl^.Nx := X;
      Tl := X;
      A := A^.Nx;
      If Dn <> Nil Then Dn := Dn^.Nx;
    End;
    If Any And ((Ty^[T]^.TupNames = Nil) Or Expl) Then
    Begin
      If Not Expl Then Nm^.F := 1;
      Ty^[T]^.TupNames := Nm;
    End;
  End;
  E := NewNode(NK_NEW, N^.Ln, N^.Cl);
  E^.T := Nil;
  A := N^.L;
  While A <> Nil Do
  Begin
    If E^.L = Nil Then E^.L := MkArg(A) Else ListAt(E^.L, ListLen(E^.L) - 1)^.Nx := MkArg(A);
    A := A^.Nx;
  End;
  GenTuple := GenNewT(E, T);
End;

{ iterateur : __Rt.MkIter<T>(corps) ou __Rt.MkIterE<T>(corps) }
Function GenIterNew(N : PNode) : LongInt;
Var ET, Act, Save : LongInt; IsE : Boolean; M : PMember; Args : Array[0..0] Of LongInt;
Begin
  GenIterNew := TError;
  ET := TObject;
  If (CurRet > 0) And (Ty^[CurRet]^.NTA = 1) Then ET := Ty^[CurRet]^.TA^[0];
  IsE := (CurRet > 0) And (Ty^[CurRet]^.Kind = TY_IFACE) And (NameOf(Ty^[CurRet]^.Name) = 'IEnumerator');
  If (CurRet <= 0) Or (Ty^[CurRet]^.Kind <> TY_IFACE) Or
     ((NameOf(Ty^[CurRet]^.Name) <> 'IEnumerator') And (NameOf(Ty^[CurRet]^.Name) <> 'IEnumerable')) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 1624, 'Le corps de ''' + Fn^[CurFn]^.Name + ''' ne peut pas ' + #136 + 'tre un bloc it' + #130 + 'rateur : ''' + TypeName(CurRet) + ''' n''est pas un type d''interface it' + #130 + 'rateur');
    Exit;
  End;
  Act := LibType('System', 'Action', 0);
  Save := IterNewET;
  IterNewET := ET;
  GenLambdaTo(N^.A, Act);
  IterNewET := Save;
  Args[0] := ET;
  If IsE Then M := FindRtMethod('MkIterE') Else M := FindRtMethod('MkIter');
  EmCallM(M, 1, @Args, False);
  GenIterNew := IntrRet(M, 1, @Args);
End;

{ ---------------- GenExpr ---------------- }

Function GenExpr(N : PNode; Want : LongInt) : LongInt;
Var C : TConst; T, Lb, Lb2 : LongInt; R : TRes; Save : Boolean;
Begin
  GenExpr := TError;
  If N = Nil Then Exit;
  If (NoEmit = 0) And (N^.Ln > 0) And (N^.Ln <> LastLine) Then
  Begin
    LastLine := N^.Ln;
    Emit(IR_LINE, N^.Ln, N^.Cl Shr 16, 0);
  End;
  If (N^.K In [NK_INT, NK_REAL, NK_CHR, NK_STR, NK_BOOL, NK_BIN, NK_UNARY, NK_NAME, NK_MEMBER, NK_CAST,
      NK_SIZEOF, NK_NAMEOF, NK_DEFAULT, NK_COND, NK_CHECKEDX]) And EvalConst(N, C, T) Then
  Begin
    If (N^.K = NK_REAL) And (N^.Op = 3) Then
      WarnAt(1, N^.Ln, N^.Cl, 9002, 'decimal est trait' + #130 + ' comme double par Zero C#');
    EmConstAs(C, T);
    GenExpr := T;
    Exit;
  End;
  Case N^.K Of
    NK_NULL : Begin Emit(IR_PUSHI, 0, 0, 0); GenExpr := TNull; End;
    NK_TEMPV : Begin EmLd(N^.Op, N^.Y); GenExpr := N^.Y; End;
    NK_NAME, NK_MEMBER, NK_INDEX, NK_THIS, NK_BASE :
      Begin
        ResolveExpr(N, R, Want);
        If R.K = RK_MGROUP Then
        Begin
          If IsDelegateT(Want) Then Begin GenMGroupTo(R, Want, N); GenExpr := Want; Exit; End;
          If NoEmit = 0 Then
            ErrorAt(N^.Ln, N^.Cl, 428, 'Impossible de convertir le groupe de m' + #130 + 'thodes ''' + NameOf(R.Name) + ''' en un type non d' + #130 + 'l' + #130 + 'gu' + #130);
          GenExpr := TMGroup;
          Exit;
        End;
        If R.K = RK_TYPE Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 119, '''' + TypeName(R.Ty) + ''' est un type, ce qui n''est pas valide dans ce contexte');
          Exit;
        End;
        If R.K = RK_NS Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 118, '''' + NameOf(R.Ns) + ''' est un espace de noms mais est utilis' + #130 + ' comme une variable');
          Exit;
        End;
        If (R.K = RK_LOCAL) And Not R.L^.Assigned And (R.L^.Kind = LK_LOCAL) And (NoEmit = 0) And Not R.L^.Capt Then
          ErrorAt(N^.Ln, N^.Cl, 165, 'Utilisation de la variable locale non assign' + #130 + 'e ''' + NameOf(R.L^.Name) + '''');
        If (R.K = RK_FIELD) And (R.M^.Ty = 0) And (R.M^.Init <> Nil) Then
        Begin
          { variable globale var : type d'apres l'initialiseur }
          R.M^.Ty := TypeOfX(R.M^.Init, 0);
          R.M^.Ofs := BssAlloc(TypeSize(R.M^.Ty), TypeAlign(R.M^.Ty));
          R.Ty := R.M^.Ty;
        End;
        If R.NullCond And (R.RKind > 0) And Not IsValueType(R.RTy) Then
        Begin
          Lb := NewLabel; Lb2 := NewLabel;
          EmRecv(R);
          Emit(IR_JF, Lb, 0, 0);
          LoadRes(R);
          T := R.Ty;
          If IsValueType(T) And Not IsNullableT(T) Then Begin EmWrapNullable(NullableOf(T)); T := NullableOf(T); End;
          Emit(IR_JMP, Lb2, 0, 0);
          EmitLabel(Lb);
          EmZero(T);
          EmitLabel(Lb2);
          GenExpr := T;
          Exit;
        End;
        LoadRes(R);
        GenExpr := R.Ty;
      End;
    NK_CALL : GenExpr := GenCall(N, Want);
    NK_NEW : GenExpr := GenNew(N, Want);
    NK_NEWARR : GenExpr := GenNewArr(N, Want);
    NK_ARRINIT : GenExpr := GenArrInit(N, Want);
    NK_ASSIGN :
      Begin
        GenAssign(N, True);
        If N^.A^.K = NK_TUPLE Then GenExpr := TInt
        Else GenExpr := TypeOfX(N^.A, 0);
      End;
    NK_PREINC, NK_POSTINC :
      Begin
        GenIncDec(N, True);
        GenExpr := TypeOfX(N^.A, 0);
      End;
    NK_BIN : GenExpr := GenBinary(N);
    NK_UNARY : GenExpr := GenUnary(N);
    NK_COND : GenExpr := GenCond(N, Want);
    NK_CAST : GenExpr := GenCast(N);
    NK_IS : GenExpr := GenIs(N);
    NK_AS : GenExpr := GenAs(N);
    NK_TYPEOF : GenExpr := GenTypeOf(ResolveTypeHere(N^.T));
    NK_SIZEOF :
      Begin
        T := ResolveTypeHere(N^.T);
        Emit(IR_PUSHI, TypeSize(T), 0, 0);
        GenExpr := TInt;
      End;
    NK_DEFAULT :
      Begin
        T := ResolveTypeHere(N^.T);
        EmZero(T);
        GenExpr := T;
      End;
    NK_DEFLIT :
      Begin
        If (Want > 0) And (Want <> TError) Then Begin EmZero(Want); GenExpr := Want; End
        Else Begin Emit(IR_PUSHI, 0, 0, 0); GenExpr := TNull; End;
      End;
    NK_LAMBDA :
      Begin
        If IsDelegateT(Want) Then Begin GenLambdaTo(N, Want); GenExpr := Want; End
        Else If NoEmit > 0 Then GenExpr := TLambda
        Else
        Begin
          If Want = 0 Then
          Begin
            ErrorAt(N^.Ln, N^.Cl, 8917, 'Le type de d' + #130 + 'l' + #130 + 'gu' + #130 + ' de la lambda ne peut pas ' + #136 + 'tre d' + #130 + 'duit');
          End
          Else ErrorAt(N^.Ln, N^.Cl, 1660, 'Impossible de convertir une expression lambda en type ''' + TypeName(Want) + '''');
        End;
      End;
    NK_INTERP : GenExpr := GenInterp(N);
    NK_CHECKEDX :
      Begin
        Save := CurChecked;
        CurChecked := N^.Op = 1;
        GenExpr := GenExpr(N^.A, Want);
        CurChecked := Save;
      End;
    NK_THROWX :
      Begin
        T := GenExpr(N^.A, 0);
        GenThrowVal(T, N);
        If (Want > 0) And (Want <> TError) Then EmZero(Want);
        GenExpr := Want;
      End;
    NK_SWITCHX : GenExpr := GenSwitchX(N, Want);
    NK_TUPLE : GenExpr := GenTuple(N, Want);
    NK_REFX : GenExpr := GenExpr(N^.A, Want);
    NK_NAMEOF : Begin EmPushStr(''); GenExpr := TString; End;
    NK_DECLX :
      ErrorAt(N^.Ln, N^.Cl, 8185, 'Une d' + #130 + 'claration n''est pas autoris' + #130 + 'e dans ce contexte');
    NK_FROMEND, NK_RANGE :
      ErrorAt(N^.Ln, N^.Cl, 9008, 'Les index ^ et les plages .. ne sont accept' + #130 + 's que dans [] sur un tableau (Zero C#)');
    NK_WITHX : GenExpr := GenWith(N);
    NK_ITERNEW : GenExpr := GenIterNew(N);
  Else
    ErrorAt(N^.Ln, N^.Cl, 9010, 'Expression non prise en charge');
  End;
End;
{ ==================================================================== }
{ 8h : instructions                                                    }
{ ==================================================================== }

Type
  PLocFn = ^TLocFn;
  TLocFn = Record
    Name : LongInt;
    M : PMember;
    Depth : LongInt;
    Next : PLocFn;
  End;

Var
  CatchTmp : Array[0..63] Of LongInt;
  CatchCnt : LongInt;
  UsingCnt : LongInt;
  TopMainFn : LongInt;      { fonction des instructions de haut niveau }

Function FindLocalFn(Name : LongInt; Var Depth : LongInt) : PMember;
Var S : PScope; P : PLocFn;
Begin
  FindLocalFn := Nil;
  S := CurScope;
  While S <> Nil Do
  Begin
    P := PLocFn(S^.LocFns);
    While P <> Nil Do
    Begin
      If P^.Name = Name Then Begin FindLocalFn := P^.M; Depth := P^.Depth; Exit; End;
      P := P^.Next;
    End;
    S := S^.Parent;
  End;
End;

{ declare les fonctions locales d'une liste d'instructions }
Procedure DeclareLocalFns(L : PNode);
Var D : PNode; M : PMember; T, F : LongInt; P : PLocFn; Env : PTEnv;
Begin
  If NoEmit > 0 Then Exit;
  While L <> Nil Do
  Begin
    If (L^.K = NK_LOCALFUNC) And (L^.A <> Nil) Then
    Begin
      D := L^.A;
      T := TypeNew(TY_CLASS);
      Ty^[T]^.Name := D^.N;
      Ty^[T]^.Flags := TF_DISPLAY Or TF_SEALED;
      Ty^[T]^.State := 6; Ty^[T]^.Size := 4;
      M := NewMember(MK_METHOD, D^.N, T);
      M^.Decl := D; M^.Ctx := CurCtx; M^.Flags := MF_PRIVATE;
      If D^.C <> Nil Then
        ErrorAt(D^.Ln, D^.Cl, 9011, 'Fonction locale g' + #130 + 'n' + #130 + 'rique non prise en charge par Zero C# (phase 1)');
      M^.Ty := ResolveTypeHere(D^.T);
      Env := CurEnv;
      BuildParams(M, D^.L, CurCtx, Env);
      { les types des parametres sont resolus dans le contexte courant }
      If D^.F And MF_EXPRBODY <> 0 Then Begin M^.Body := D^.B; M^.ExprBody := True; End Else M^.Body := D^.A;
      AddMember(T, M);
      F := FuncNew(FK_LOCALFN);
      Fn^[F]^.M := M;
      Fn^[F]^.Node := D;
      Fn^[F]^.Scope := CurScope;
      Fn^[F]^.DispDepth := CurScope^.DispDepth;
      Fn^[F]^.Owner := CurOwner;
      Fn^[F]^.Env := CurEnv; Fn^[F]^.Ctx := CurCtx;
      Fn^[F]^.OStatic := CurStatic;
      Fn^[F]^.OuterFn := CurFn;
      Fn^[F]^.Name := Copy(Fn^[CurFn]^.Name + '>' + NameOf(D^.N), 1, 63);
      M^.Func := F;
      New(P);
      P^.Name := D^.N; P^.M := M; P^.Depth := CurScope^.DispDepth;
      P^.Next := PLocFn(CurScope^.LocFns);
      CurScope^.LocFns := P;
    End;
    L := L^.Nx;
  End;
End;

{ ouvre une portee pour le noeud Node (fermeture si marquee) }
Function OpenFor(Node : PNode) : PScope;
Var S : PScope;
Begin
  S := ScopeOpen(Node);
  If (Node <> Nil) And (Node^.Y And SC_DISP <> 0) And (NoEmit = 0) Then ScopeMakeDisp(S);
  If (Node <> Nil) And (Node^.Y And SC_DISP <> 0) And (NoEmit > 0) Then
  Begin
    S^.Disp := True;
    S^.DispTy := TypeNew(TY_CLASS);
    Ty^[S^.DispTy]^.Flags := TF_DISPLAY; Ty^[S^.DispTy]^.State := 6; Ty^[S^.DispTy]^.Size := 4;
    S^.DispOfs := FrameAlloc(4);
    S^.DispDepth := S^.DispDepth + 1;
  End;
  OpenFor := S;
End;

{ ---------------- sauts hors des try ---------------- }

Procedure UnwindTo(Lvl : LongInt);
Var I : LongInt;
Begin
  For I := TryLvl - 1 DownTo Lvl Do
  Begin
    Emit(IR_TRYLEAVE, TryOfs[I], 0, 0);
    If TryFin[I] <> 0 Then Emit(IR_CALLFIN, TryFin[I], 0, 0);
  End;
End;

Procedure PushJump(BreakL, ContL : LongInt);
Begin
  If JumpCnt >= 127 Then Exit;
  FillChar(Jumps[JumpCnt], SizeOf(TJump), 0);
  Jumps[JumpCnt].BreakL := BreakL;
  Jumps[JumpCnt].ContL := ContL;
  Jumps[JumpCnt].TryLvl := TryLvl;
  Inc(JumpCnt);
End;

Procedure PopJump;
Begin
  Dec(JumpCnt);
End;

Function LabelOf(Name : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To LabelCnt2 - 1 Do If LabelNames[I] = Name Then Begin LabelOf := LabelIds[I]; Exit; End;
  If LabelCnt2 < 256 Then
  Begin
    LabelNames[LabelCnt2] := Name;
    LabelIds[LabelCnt2] := NewLabel;
    Inc(LabelCnt2);
  End;
  LabelOf := LabelIds[LabelCnt2 - 1];
End;

{ ---------------- declarations locales ---------------- }

Function IsVarType(T : PNode) : Boolean;
Begin
  IsVarType := (T <> Nil) And (T^.Op = TS_NAME) And (T^.N = N_VAR) And (T^.A = Nil) And (T^.L = Nil);
End;

Procedure GenLocals(N : PNode);
Var V : PNode; T, VT : LongInt; L : PLocal; R : TRes; C : TConst; CT : LongInt;
Begin
  If IsVarType(N^.T) Then T := 0 Else T := ResolveTypeHere(N^.T);
  V := N^.L;
  While V <> Nil Do
  Begin
    VT := T;
    If N^.Op And 1 <> 0 Then
    Begin
      { const local }
      New(L);
      FillChar(L^, SizeOf(TLocal), 0);
      L^.Name := V^.N; L^.Kind := LK_CONST; L^.Ty := T; L^.Ln := V^.Ln; L^.Cl := V^.Cl; L^.Sc := CurScope;
      L^.NoWarn := True;
      If (V^.A = Nil) Or Not EvalConst(V^.A, C, CT) Then
        ErrorAt(V^.Ln, V^.Cl, 133, 'L''expression assign' + #130 + 'e ' + #133 + ' ''' + NameOf(V^.N) + ''' doit ' + #136 + 'tre constante')
      Else
      Begin
        If T = 0 Then Begin T := CT; L^.Ty := CT; End;
        If IsFloatT(T) And (C.K = CK_INT) Then Begin C.K := CK_REAL; C.D := C.I; End
        Else If IsIntegral(UnderT(T)) And (C.K = CK_INT) Then C.I := FitInt(C.I, T);
        L^.CV := C;
      End;
      L^.Next := CurScope^.Locs; CurScope^.Locs := L;
      V := V^.Nx;
      Continue;
    End;
    If VT = 0 Then
    Begin
      If V^.A = Nil Then
      Begin
        ErrorAt(V^.Ln, V^.Cl, 818, 'Les variables implicitement typ' + #130 + 'es doivent ' + #136 + 'tre initialis' + #130 + 'es');
        VT := TError;
      End
      Else
      Begin
        VT := TypeOfX(V^.A, 0);
        If VT = TNull Then Begin ErrorAt(V^.Ln, V^.Cl, 815, 'Impossible d''assigner <null> ' + #133 + ' une variable implicitement typ' + #130 + 'e'); VT := TError; End;
        If (VT = TLambda) Or (VT = TMGroup) Then
        Begin
          ErrorAt(V^.Ln, V^.Cl, 815, 'Impossible d''assigner une lambda ou un groupe de m' + #130 + 'thodes ' + #133 + ' une variable implicitement typ' + #130 + 'e');
          VT := TError;
        End;
        If VT = TVoid Then Begin ErrorAt(V^.Ln, V^.Cl, 815, 'Impossible d''assigner void ' + #133 + ' une variable implicitement typ' + #130 + 'e'); VT := TError; End;
      End;
    End;
    L := DeclareLocal(V^.N, VT, V^.Ln, V^.Cl);
    If N^.Op And 4 <> 0 Then L^.NoWarn := True;
    If V^.A <> Nil Then
    Begin
      FillChar(R, SizeOf(R), 0);
      R.K := RK_LOCAL; R.L := L; R.Ty := VT; R.Node := V;
      StoreRes(R, V^.A, 0, False);
      L^.InitConst := EvalConst(V^.A, C, CT);
      L^.Assigned := True;
    End
    Else If L^.Capt Or (CurIsLambda And False) Then L^.Assigned := True;
    V := V^.Nx;
  End;
End;

{ variable globale des instructions de haut niveau : affectation a sa place }
Procedure GenGlobalInit(F : PNode);
Var V : PNode; M : PMember; R : TRes;
Begin
  V := F^.L;
  While V <> Nil Do
  Begin
    M := FindOwnMember(TGlobal, V^.N);
    If (M <> Nil) And (M^.Kind = MK_FIELD) And (V^.A <> Nil) Then
    Begin
      If M^.Ty = 0 Then
      Begin
        M^.Ty := TypeOfX(V^.A, 0);
        M^.Ofs := BssAlloc(TypeSize(M^.Ty), TypeAlign(M^.Ty));
      End;
      FillChar(R, SizeOf(R), 0);
      SetMember(R, M);
      R.Node := V;
      StoreRes(R, V^.A, 0, False);
    End;
    V := V^.Nx;
  End;
End;

{ ---------------- try ---------------- }

Procedure GenTryCatch(Body : PNode; Catches : PNode);
Var Rec, Lh, Lend, Tmp, Lnext, T : LongInt; C : PNode; L : PLocal; R : TRes; S : PScope;
Begin
  Rec := FrameAlloc(16);
  Lh := NewLabel; Lend := NewLabel;
  Emit(IR_TRYENTER, Rec, Lh, 0);
  TryOfs[TryLvl] := Rec; TryFin[TryLvl] := 0; Inc(TryLvl);
  GenStmt(Body);
  Dec(TryLvl);
  Emit(IR_TRYLEAVE, Rec, 0, 0);
  Emit(IR_JMP, Lend, 0, 0);
  EmitLabel(Lh);
  Emit(IR_CATCH, 0, 0, 0);
  Tmp := FrameAlloc(4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  C := Catches;
  While C <> Nil Do
  Begin
    Lnext := NewLabel;
    If C^.T <> Nil Then T := ResolveTypeHere(C^.T) Else T := TException;
    If (T <> TException) And (T <> TObject) And (T <> TError) Then
    Begin
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      EmIsInst(T);
      Emit(IR_JF, Lnext, 0, 0);
    End;
    S := OpenFor(C);
    If C^.N <> 0 Then
    Begin
      L := DeclareLocal(C^.N, T, C^.Ln, C^.Cl);
      L^.Assigned := True; L^.NoWarn := True;
      FillChar(R, SizeOf(R), 0);
      R.K := RK_LOCAL; R.L := L; R.Ty := T; R.Node := C;
      StoreRes(R, Nil, Tmp, False);
    End;
    If C^.C <> Nil Then GenBranch(C^.C, Lnext, False);
    If CatchCnt < 64 Then Begin CatchTmp[CatchCnt] := Tmp; Inc(CatchCnt); End;
    GenStmt(C^.A);
    Dec(CatchCnt);
    ScopeClose;
    Emit(IR_JMP, Lend, 0, 0);
    EmitLabel(Lnext);
    C := C^.Nx;
  End;
  { aucune clause : relance }
  Emit(IR_LDLOC, Tmp, M_I4, 4);
  EmCallM(FindRtMethod('Rethrow'), 0, Nil, False);
  EmitLabel(Lend);
End;

{ try (: Body :) finally (: Fin :) ; Body peut etre un try/catch (Catches) }
Procedure GenTryFinally(Body, Catches, Fin : PNode);
Var Rec, Lh, Lend, Lfin, Tmp : LongInt;
Begin
  Rec := FrameAlloc(16);
  Lh := NewLabel; Lend := NewLabel; Lfin := NewLabel;
  Emit(IR_TRYENTER, Rec, Lh, 0);
  TryOfs[TryLvl] := Rec; TryFin[TryLvl] := Lfin; Inc(TryLvl);
  If Catches <> Nil Then GenTryCatch(Body, Catches) Else GenStmt(Body);
  Dec(TryLvl);
  Emit(IR_TRYLEAVE, Rec, 0, 0);
  Emit(IR_CALLFIN, Lfin, 0, 0);
  Emit(IR_JMP, Lend, 0, 0);
  { exception : finally puis relance }
  EmitLabel(Lh);
  Emit(IR_CATCH, 0, 0, 0);
  Tmp := FrameAlloc(4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  Emit(IR_CALLFIN, Lfin, 0, 0);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
  EmCallM(FindRtMethod('Rethrow'), 0, Nil, False);
  { sous-programme finally }
  EmitLabel(Lfin);
  GenStmt(Fin);
  Emit(IR_RETFIN, 0, 0, 0);
  EmitLabel(Lend);
End;

{ using : ressource dans la variable Name du type T }
Procedure GenUsingBody(L : PLocal; Body : PNode; BodyList : Boolean; N : PNode);
Var Fin, Cond, Call, Nm : PNode;
Begin
  Nm := NewNode(NK_NAME, N^.Ln, N^.Cl); Nm^.N := L^.Name;
  Call := NewNode(NK_CALL, N^.Ln, N^.Cl);
  Call^.A := NewNode(NK_MEMBER, N^.Ln, N^.Cl);
  Call^.A^.A := Nm; Call^.A^.N := N_DISPOSE;
  Fin := NewNode(NK_EXPRST, N^.Ln, N^.Cl); Fin^.A := Call;
  If IsRefType(L^.Ty) Then
  Begin
    Cond := NewNode(NK_IF, N^.Ln, N^.Cl);
    Cond^.A := BinNode(OP_NE, Nm, NewNode(NK_NULL, N^.Ln, N^.Cl));
    Cond^.B := Fin;
    Fin := Cond;
  End;
  L^.Used := True;
  GenTryFinally(Body, Nil, Fin);
End;

{ ---------------- boucles ---------------- }

Procedure GenForeach(N : PNode);
Var CT, ET, ArrT, IdxT, Lt, Lc, Lb, EnT, CurT, Tmp : LongInt; S, SB : PScope; L : PLocal; R, RE : TRes;
    M : PMember; E, D : PNode; VT, I : LongInt; Disp : Boolean; Rec, Lh, Lend, Lfin : LongInt;

  Procedure DeclLoopVar(ValTmp, ValTy : LongInt);
  Var R2 : TRes; F : PMember; K, X : LongInt; D2 : PNode; Nm : LongInt;
  Begin
    If N^.D <> Nil Then
    Begin
      { foreach (var (a, b) in ...) }
      D2 := N^.D^.L; K := 0;
      While D2 <> Nil Do
      Begin
        F := FindMember(ValTy, NameId('Item' + IStr(K + 1)));
        If F = Nil Then
        Begin
          If K = 0 Then Nm := NameId('Key') Else Nm := NameId('Value');
          F := FindMember(ValTy, Nm);
        End;
        If F <> Nil Then
        Begin
          FillChar(R2, SizeOf(R2), 0);
          If F^.Kind = MK_PROP Then
          Begin
            R2.K := RK_PROP; R2.M := F; R2.Ty := F^.Ty;
            R2.RKind := 2; R2.RTy := ValTy; R2.RTmp := FrameAlloc(4);
            Emit(IR_LDLOCA, ValTmp, 0, 0);
            Emit(IR_STLOC, R2.RTmp, M_I4, 4);
            LoadRes(R2);
          End
          Else EmLd(ValTmp + F^.Ofs, F^.Ty);
          X := TempOf(F^.Ty);
          EmSt(X, F^.Ty);
          L := DeclareLocal(D2^.N, F^.Ty, D2^.Ln, D2^.Cl);
          L^.Assigned := True;
          FillChar(R2, SizeOf(R2), 0);
          R2.K := RK_LOCAL; R2.L := L; R2.Ty := F^.Ty; R2.Node := D2;
          StoreRes(R2, Nil, X, False);
        End;
        Inc(K);
        D2 := D2^.Nx;
      End;
      Exit;
    End;
    If IsVarType(N^.T) Then VT := ValTy Else VT := ResolveTypeHere(N^.T);
    L := DeclareLocal(N^.N, VT, N^.Ln, N^.Cl);
    L^.Assigned := True; L^.NoWarn := True;
    FillChar(R2, SizeOf(R2), 0);
    R2.K := RK_LOCAL; R2.L := L; R2.Ty := VT; R2.Node := N;
    If VT <> ValTy Then
    Begin
      EmLd(ValTmp, ValTy);
      EmConvK(ValTy, VT, ExplConv(ValTy, VT), False);
      X := TempOf(VT); EmSt(X, VT);
      StoreRes(R2, Nil, X, False);
    End
    Else StoreRes(R2, Nil, ValTmp, False);
  End;

Begin
  CT := TypeOfX(N^.A, 0);
  If CT = TError Then Begin GenVoid(N^.A); Exit; End;
  Lt := NewLabel; Lc := NewLabel; Lb := NewLabel;
  S := ScopeOpen(Nil);
  If (Ty^[CT]^.Kind = TY_ARRAY) Or (CT = TString) Then
  Begin
    ArrT := FrameAlloc(4);
    GenExpr(N^.A, 0);
    Emit(IR_STLOC, ArrT, M_I4, 4);
    IdxT := FrameAlloc(4);
    Emit(IR_PUSHI, 0, 0, 0);
    Emit(IR_STLOC, IdxT, M_I4, 4);
    If CT = TString Then ET := TChar Else ET := Ty^[CT]^.Elem;
    EmitLabel(Lt);
    Emit(IR_LDLOC, IdxT, M_I4, 4);
    Emit(IR_LDLOC, ArrT, M_I4, 4);
    If CT = TString Then Emit(IR_NULLCHK, 0, 0, 0);
    Emit(IR_ARRLEN, 0, 0, 0);
    Emit(IR_JCMP, Lb, CC_GE, OK_I4);
    Tmp := TempOf(ET);
    Emit(IR_LDLOC, ArrT, M_I4, 4);
    If (CT = TString) Then
    Begin
      Emit(IR_LDLOC, IdxT, M_I4, 4);
      Emit(IR_INTR, 50, 0, 0);       { caractere : [s + 8 + 2 i] }
    End
    Else If Ty^[CT]^.Rank = 1 Then
    Begin
      Emit(IR_LDLOC, IdxT, M_I4, 4);
      Emit(IR_ELEMA, TypeSize(ET), 0, 0);
      EmLdInd(0, ET);
    End
    Else
    Begin
      { tableau multidimensionnel : parcours lineaire }
      Emit(IR_ADDI, 12 + 4 * Ty^[CT]^.Rank - 8, 0, 0);
      Emit(IR_LDLOC, IdxT, M_I4, 4);
      Emit(IR_ELEMA, TypeSize(ET), 2, 0);
      EmLdInd(0, ET);
    End;
    EmSt(Tmp, ET);
    SB := OpenFor(N);
    DeclLoopVar(Tmp, ET);
    PushJump(Lb, Lc);
    GenStmt(N^.B);
    PopJump;
    ScopeClose;
    EmitLabel(Lc);
    Emit(IR_LDLOC, IdxT, M_I4, 4);
    Emit(IR_ADDI, 1, 0, 0);
    Emit(IR_STLOC, IdxT, M_I4, 4);
    Emit(IR_JMP, Lt, 0, 0);
    EmitLabel(Lb);
    ScopeClose;
    Exit;
  End;
  { GetEnumerator / MoveNext / Current }
  FillChar(R, SizeOf(R), 0);
  R.RTmp := FrameAlloc(4);
  GenExpr(N^.A, 0);
  If IsValueType(CT) Then
  Begin
    Tmp := TempOf(CT);
    EmSt(Tmp, CT);
    Emit(IR_LDLOCA, Tmp, 0, 0);
  End;
  Emit(IR_STLOC, R.RTmp, M_I4, 4);
  R.RKind := 2; R.RTy := CT; R.Node := N^.A;
  EnT := GenCallOn(R, N_GETENUM, Nil, N^.A);
  If (EnT = TError) Or (EnT <= 0) Then
  Begin
    ScopeClose;
    Exit;
  End;
  FillChar(RE, SizeOf(RE), 0);
  RE.RTmp := FrameAlloc(4);
  If IsValueType(EnT) Then
  Begin
    Tmp := TempOf(EnT);
    EmSt(Tmp, EnT);
    Emit(IR_LDLOCA, Tmp, 0, 0);
  End;
  Emit(IR_STLOC, RE.RTmp, M_I4, 4);
  RE.RKind := 2; RE.RTy := EnT; RE.Node := N^.A;
  M := FindMember(EnT, N_CURRENT);
  If (M = Nil) Or (M^.Kind <> MK_PROP) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 1579, 'foreach : ''' + TypeName(EnT) + ''' ne contient pas de propri' + #130 + 't' + #130 + ' Current');
    ScopeClose;
    Exit;
  End;
  ET := M^.Ty;
  { enumerateur IDisposable : try (: boucle :) finally (: Dispose :) }
  Disp := (FindMethod(EnT, N_DISPOSE, 0) <> Nil);
  If Disp Then
  Begin
    Rec := FrameAlloc(16);
    Lh := NewLabel; Lend := NewLabel; Lfin := NewLabel;
    Emit(IR_TRYENTER, Rec, Lh, 0);
    TryOfs[TryLvl] := Rec; TryFin[TryLvl] := Lfin; Inc(TryLvl);
  End;
  EmitLabel(Lt);
  CurT := GenCallOn(RE, N_MOVENEXT, Nil, N^.A);
  Emit(IR_JF, Lb, 0, 0);
  FillChar(R, SizeOf(R), 0);
  R.K := RK_PROP; R.M := M; R.Ty := ET; R.RKind := 2; R.RTmp := RE.RTmp; R.RTy := EnT; R.Node := N;
  LoadRes(R);
  Tmp := TempOf(ET);
  EmSt(Tmp, ET);
  SB := OpenFor(N);
  DeclLoopVar(Tmp, ET);
  PushJump(Lb, Lt);
  GenStmt(N^.B);
  PopJump;
  ScopeClose;
  Emit(IR_JMP, Lt, 0, 0);
  EmitLabel(Lb);
  If Disp Then
  Begin
    Dec(TryLvl);
    Emit(IR_TRYLEAVE, Rec, 0, 0);
    Emit(IR_CALLFIN, Lfin, 0, 0);
    Emit(IR_JMP, Lend, 0, 0);
    EmitLabel(Lh);
    Emit(IR_CATCH, 0, 0, 0);
    Tmp := FrameAlloc(4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Emit(IR_CALLFIN, Lfin, 0, 0);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    EmCallM(FindRtMethod('Rethrow'), 0, Nil, False);
    EmitLabel(Lfin);
    CurT := GenCallOn(RE, N_DISPOSE, Nil, N^.A);
    EmPop(CurT);
    Emit(IR_RETFIN, 0, 0, 0);
    EmitLabel(Lend);
  End;
  ScopeClose;
End;

{ ---------------- switch ---------------- }

Procedure GenSwitch(N : PNode);
Var ST, Tmp, Lb, Ldef, K, I, Lnext, Lbody : LongInt; Sec, Lab : PNode; Scs : Array[0..255] Of PScope;
    Bodies : Array[0..255] Of LongInt; C : TConst; CT : LongInt; SaveSc : PScope; Gov : Boolean;
Begin
  ST := TypeOfX(N^.A, 0);
  Tmp := TempOf(ST);
  GenExpr(N^.A, 0);
  EmSt(Tmp, ST);
  Lb := NewLabel; Ldef := 0;
  SaveSc := CurScope;
  { tests }
  Sec := N^.L; K := 0;
  While (Sec <> Nil) And (K < 256) Do
  Begin
    Bodies[K] := NewLabel;
    Scs[K] := OpenFor(Sec);
    Lab := Sec^.L;
    While Lab <> Nil Do
    Begin
      If Lab^.K = NK_DEFCASE Then Ldef := Bodies[K]
      Else
      Begin
        Lnext := NewLabel;
        GenPattern(Lab^.A, Tmp, ST, Lnext);
        If Lab^.C <> Nil Then GenBranch(Lab^.C, Lnext, False);
        Emit(IR_JMP, Bodies[K], 0, 0);
        EmitLabel(Lnext);
      End;
      Lab := Lab^.Nx;
    End;
    CurScope := SaveSc;
    Inc(K);
    Sec := Sec^.Nx;
  End;
  If Ldef <> 0 Then Emit(IR_JMP, Ldef, 0, 0) Else Emit(IR_JMP, Lb, 0, 0);
  { corps }
  PushJump(Lb, 0);
  Jumps[JumpCnt - 1].IsSwitch := True;
  Jumps[JumpCnt - 1].SwSect := N^.L;
  Jumps[JumpCnt - 1].SwSubj := N;
  GetMem(Jumps[JumpCnt - 1].SwLabels, (K + 1) * 4);
  For I := 0 To K - 1 Do Jumps[JumpCnt - 1].SwLabels^[I] := Bodies[I];
  Jumps[JumpCnt - 1].SwLabels^[K] := Ldef;
  { continue traverse le switch vers la boucle englobante }
  If JumpCnt >= 2 Then Jumps[JumpCnt - 1].ContL := Jumps[JumpCnt - 2].ContL;
  Sec := N^.L; I := 0;
  While (Sec <> Nil) And (I < K) Do
  Begin
    EmitLabel(Bodies[I]);
    CurScope := Scs[I];
    DeclareLocalFns(Sec^.D);
    Lab := Sec^.D;
    While Lab <> Nil Do Begin GenStmt(Lab); Lab := Lab^.Nx; End;
    ScopeClose;
    CurScope := SaveSc;
    Emit(IR_JMP, Lb, 0, 0);
    Inc(I);
    Sec := Sec^.Nx;
  End;
  PopJump;
  EmitLabel(Lb);
End;

{ goto case X : section dont une etiquette constante vaut X }
Procedure GenGotoCase(N : PNode);
Var J, I : LongInt; Sec, Lab : PNode; C, C2 : TConst; T, T2 : LongInt;
Begin
  J := JumpCnt - 1;
  While (J >= 0) And Not Jumps[J].IsSwitch Do Dec(J);
  If J < 0 Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 153, 'Une instruction goto case n''est valide que dans un switch');
    Exit;
  End;
  If N^.Op = 2 Then
  Begin
    I := ListLen(Jumps[J].SwSect);
    If Jumps[J].SwLabels^[I] = 0 Then ErrorAt(N^.Ln, N^.Cl, 159, 'Aucune ' + #130 + 'tiquette default dans le switch')
    Else Begin UnwindTo(Jumps[J].TryLvl); Emit(IR_JMP, Jumps[J].SwLabels^[I], 0, 0); End;
    Exit;
  End;
  If Not EvalConst(N^.A, C, T) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 150, 'Une valeur constante est attendue');
    Exit;
  End;
  Sec := Jumps[J].SwSect; I := 0;
  While Sec <> Nil Do
  Begin
    Lab := Sec^.L;
    While Lab <> Nil Do
    Begin
      If (Lab^.K = NK_CASE) And (Lab^.A^.K = NK_PCONST) And EvalConst(Lab^.A^.A, C2, T2) Then
        If (C2.K = C.K) And (((C.K = CK_INT) And (C.I = C2.I)) Or ((C.K = CK_STR) And (SLitStr(C.S) = SLitStr(C2.S)))) Then
        Begin
          UnwindTo(Jumps[J].TryLvl);
          Emit(IR_JMP, Jumps[J].SwLabels^[I], 0, 0);
          Exit;
        End;
      Lab := Lab^.Nx;
    End;
    Inc(I);
    Sec := Sec^.Nx;
  End;
  ErrorAt(N^.Ln, N^.Cl, 159, 'L''' + #130 + 'tiquette ''case ' + ConstStr(C) + ':'' est introuvable');
End;

{ ---------------- instructions ---------------- }

Procedure GenBlockList(L : PNode);
Var S, Rest : PNode; Ul : PLocal; U : PNode; V : PNode; Blk : PNode;
Begin
  DeclareLocalFns(L);
  S := L;
  While S <> Nil Do
  Begin
    If (S^.K = NK_USINGST) And (S^.Op = 1) Then
    Begin
      { using var x = ... ; : le reste du bloc est protege }
      GenLocals(S^.A);
      Blk := NewNode(NK_BLOCK, S^.Ln, S^.Cl);
      Blk^.L := S^.Nx;
      V := S^.A^.L;
      Ul := FindLocal(V^.N);
      If Ul <> Nil Then GenUsingBody(Ul, Blk, True, S)
      Else GenStmt(Blk);
      Exit;
    End;
    GenStmt(S);
    S := S^.Nx;
  End;
End;

Procedure GenStmt(N : PNode);
Var L1, L2, L3, J, T : LongInt; S : PScope; C : TConst; Save : Boolean; R : TRes; Ul : PLocal;
    Nm : LongInt; E : PNode; SaveCtx : PCtx; Args1 : Array[0..0] Of LongInt;
Begin
  If N = Nil Then Exit;
  If (NoEmit = 0) And (N^.Ln > 0) And (N^.Ln <> LastLine) Then
  Begin
    LastLine := N^.Ln;
    Emit(IR_LINE, N^.Ln, N^.Cl Shr 16, 0);
  End;
  Case N^.K Of
    NK_BLOCK :
      Begin
        S := OpenFor(N);
        GenBlockList(N^.L);
        ScopeClose;
      End;
    NK_EMPTY, NK_LOCALFUNC : ;
    NK_EXPRST : GenVoid(N^.A);
    NK_LOCALS : GenLocals(N);
    NK_GLOBALST :
      Begin
        SaveCtx := CurCtx;
        If N^.X <> Nil Then CurCtx := PCtx(N^.X);
        If N^.Op = 1 Then GenGlobalInit(N^.A) Else GenStmt(N^.A);
        CurCtx := SaveCtx;
      End;
    NK_IF :
      Begin
        L1 := NewLabel;
        GenBranch(N^.A, L1, False);
        GenStmt(N^.B);
        If N^.C <> Nil Then
        Begin
          L2 := NewLabel;
          Emit(IR_JMP, L2, 0, 0);
          EmitLabel(L1);
          GenStmt(N^.C);
          EmitLabel(L2);
        End
        Else EmitLabel(L1);
      End;
    NK_WHILE :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        EmitLabel(L1);
        GenBranch(N^.A, L2, False);
        PushJump(L2, L1);
        GenStmt(N^.B);
        PopJump;
        Emit(IR_JMP, L1, 0, 0);
        EmitLabel(L2);
      End;
    NK_DO :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        EmitLabel(L1);
        PushJump(L2, L3);
        GenStmt(N^.B);
        PopJump;
        EmitLabel(L3);
        GenBranch(N^.A, L1, True);
        EmitLabel(L2);
      End;
    NK_FOR :
      Begin
        S := OpenFor(N);
        E := N^.L;
        If (E <> Nil) And (E^.K = NK_LOCALS) Then GenLocals(E)
        Else While E <> Nil Do Begin GenStmt(E); E := E^.Nx; End;
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        EmitLabel(L1);
        If N^.A <> Nil Then GenBranch(N^.A, L2, False);
        PushJump(L2, L3);
        GenStmt(N^.B);
        PopJump;
        EmitLabel(L3);
        E := N^.C;
        While E <> Nil Do Begin GenStmt(E); E := E^.Nx; End;
        Emit(IR_JMP, L1, 0, 0);
        EmitLabel(L2);
        ScopeClose;
      End;
    NK_FOREACH : GenForeach(N);
    NK_SWITCH : GenSwitch(N);
    NK_BREAK :
      Begin
        If JumpCnt = 0 Then ErrorAt(N^.Ln, N^.Cl, 139, 'Aucune boucle englobante dont il faut sortir')
        Else
        Begin
          UnwindTo(Jumps[JumpCnt - 1].TryLvl);
          Emit(IR_JMP, Jumps[JumpCnt - 1].BreakL, 0, 0);
        End;
      End;
    NK_CONTINUE :
      Begin
        J := JumpCnt - 1;
        While (J >= 0) And (Jumps[J].ContL = 0) Do Dec(J);
        If J < 0 Then ErrorAt(N^.Ln, N^.Cl, 139, 'Aucune boucle englobante pour continue')
        Else
        Begin
          UnwindTo(Jumps[J].TryLvl);
          Emit(IR_JMP, Jumps[J].ContL, 0, 0);
        End;
      End;
    NK_RETURN :
      Begin
        If InferRet Then
        Begin
          If N^.A <> Nil Then
          Begin
            T := TypeOfX(N^.A, 0);
            If (InferRetTy = 0) Or (InferRetTy = TNull) Then InferRetTy := T
            Else If (T <> InferRetTy) And (T <> TNull) And (ImplConv(InferRetTy, T) <> CV_NONE) And (ImplConv(T, InferRetTy) = CV_NONE) Then InferRetTy := T;
          End;
          Exit;
        End;
        If CurIterET <> 0 Then
        Begin
          If N^.A <> Nil Then ErrorAt(N^.Ln, N^.Cl, 1622, 'Impossible de retourner une valeur dans un it' + #130 + 'rateur : utilisez yield return');
          UnwindTo(0);
          Emit(IR_JMP, CurExitL, 0, 0);
          Exit;
        End;
        If N^.A <> Nil Then
        Begin
          If CurRet = TVoid Then
          Begin
            ErrorAt(N^.Ln, N^.Cl, 127, 'Comme la m' + #130 + 'thode retourne void, un mot cl' + #130 + ' return ne doit pas ' + #136 + 'tre suivi d''une expression');
            GenVoid(N^.A);
          End
          Else
          Begin
            GenConv(N^.A, CurRet);
            EmSt(CurRetOfs, CurRet);
          End;
        End
        Else If (CurRet <> TVoid) And (CurRet <> TError) Then
          ErrorAt(N^.Ln, N^.Cl, 126, 'Un objet d''un type convertible en ''' + TypeName(CurRet) + ''' est requis');
        UnwindTo(0);
        Emit(IR_JMP, CurExitL, 0, 0);
      End;
    NK_YIELDRET :
      Begin
        If InferRet Then Exit;
        If CurIterET = 0 Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 1624, 'yield return exige un type de retour IEnumerable<T>');
          Exit;
        End;
        { __Rt.IterYield<T>(valeur) : range Current et rend la main }
        GenConv(N^.A, CurIterET);
        Args1[0] := CurIterET;
        EmCallM(FindRtMethod('IterYield'), 1, @Args1, False);
      End;
    NK_YIELDBRK :
      Begin
        If InferRet Then Exit;
        UnwindTo(0);
        Emit(IR_JMP, CurExitL, 0, 0);
      End;
    NK_GOTO :
      Begin
        If N^.Op = 0 Then Emit(IR_JMP, LabelOf(N^.N), 0, 0)
        Else GenGotoCase(N);
      End;
    NK_LABELED :
      Begin
        EmitLabel(LabelOf(N^.N));
        GenStmt(N^.A);
      End;
    NK_THROW :
      Begin
        If N^.A <> Nil Then GenThrowVal(GenExpr(N^.A, 0), N)
        Else If CatchCnt = 0 Then
          ErrorAt(N^.Ln, N^.Cl, 156, 'Une instruction throw sans argument n''est pas autoris' + #130 + 'e hors d''une clause catch')
        Else
        Begin
          Emit(IR_LDLOC, CatchTmp[CatchCnt - 1], M_I4, 4);
          EmCallM(FindRtMethod('Rethrow'), 0, Nil, False);
        End;
      End;
    NK_TRY :
      Begin
        If N^.B <> Nil Then GenTryFinally(N^.A, N^.L, N^.B)
        Else GenTryCatch(N^.A, N^.L);
      End;
    NK_USINGST :
      Begin
        S := OpenFor(N);
        If N^.A^.K = NK_LOCALS Then
        Begin
          GenLocals(N^.A);
          Ul := FindLocal(N^.A^.L^.N);
        End
        Else
        Begin
          T := TypeOfX(N^.A^.A, 0);
          Inc(UsingCnt);
          Nm := NameId('<using>' + IStr(UsingCnt));
          Ul := DeclareLocal(Nm, T, N^.Ln, N^.Cl);
          FillChar(R, SizeOf(R), 0);
          R.K := RK_LOCAL; R.L := Ul; R.Ty := T; R.Node := N;
          StoreRes(R, N^.A^.A, 0, False);
        End;
        If Ul <> Nil Then GenUsingBody(Ul, N^.B, False, N) Else GenStmt(N^.B);
        ScopeClose;
      End;
    NK_LOCK :
      Begin
        GenVoid(N^.A);
        GenStmt(N^.B);
      End;
    NK_CHECKEDST :
      Begin
        Save := CurChecked;
        CurChecked := N^.Op = 1;
        GenStmt(N^.A);
        CurChecked := Save;
      End;
    NK_UNSAFEST : GenStmt(N^.A);
  Else
    ErrorAt(N^.Ln, N^.Cl, 9012, 'Instruction non prise en charge');
  End;
End;

{ ---------------- analyse de fin atteignable ---------------- }

Function HasBreak(N : PNode; Depth : LongInt) : Boolean;
Begin
  HasBreak := False;
  While N <> Nil Do
  Begin
    Case N^.K Of
      NK_BREAK : If Depth = 0 Then Begin HasBreak := True; Exit; End;
      NK_WHILE, NK_DO, NK_FOR, NK_FOREACH, NK_SWITCH :
        If HasBreak(N^.B, Depth + 1) Or HasBreak(N^.L, Depth + 1) Then Begin HasBreak := True; Exit; End;
      NK_LAMBDA, NK_LOCALFUNC : ;
    Else
      If HasBreak(N^.A, Depth) Or HasBreak(N^.B, Depth) Or HasBreak(N^.C, Depth) Or HasBreak(N^.D, Depth) Or
         ((N^.K In [NK_BLOCK, NK_SECTION, NK_TRY]) And HasBreak(N^.L, Depth)) Then Begin HasBreak := True; Exit; End;
    End;
    N := N^.Nx;
  End;
End;

Function EndsAlways(N : PNode) : Boolean;
Var C : TConst; T : LongInt; S, St : PNode; HasDef, All : Boolean;
Begin
  EndsAlways := False;
  If N = Nil Then Exit;
  Case N^.K Of
    NK_RETURN, NK_THROW, NK_GOTO, NK_YIELDBRK : EndsAlways := True;
    NK_BLOCK :
      Begin
        S := N^.L;
        While S <> Nil Do
        Begin
          If EndsAlways(S) Then Begin EndsAlways := True; Exit; End;
          S := S^.Nx;
        End;
      End;
    NK_IF : EndsAlways := (N^.C <> Nil) And EndsAlways(N^.B) And EndsAlways(N^.C);
    NK_WHILE : EndsAlways := EvalConst(N^.A, C, T) And (C.K = CK_INT) And (C.I <> 0) And Not HasBreak(N^.B, 0);
    NK_DO : EndsAlways := (EvalConst(N^.A, C, T) And (C.K = CK_INT) And (C.I <> 0) And Not HasBreak(N^.B, 0)) Or
                          (EndsAlways(N^.B) And Not HasBreak(N^.B, 0));
    NK_FOR : EndsAlways := (N^.A = Nil) And Not HasBreak(N^.B, 0);
    NK_LABELED, NK_CHECKEDST, NK_UNSAFEST : EndsAlways := EndsAlways(N^.A);
    NK_LOCK, NK_USINGST : EndsAlways := EndsAlways(N^.B);
    NK_TRY :
      Begin
        If (N^.B <> Nil) And EndsAlways(N^.B) Then Begin EndsAlways := True; Exit; End;
        If Not EndsAlways(N^.A) Then Exit;
        S := N^.L;
        While S <> Nil Do
        Begin
          If Not EndsAlways(S^.A) Then Exit;
          S := S^.Nx;
        End;
        EndsAlways := True;
      End;
    NK_SWITCH :
      Begin
        HasDef := False; All := True;
        S := N^.L;
        While S <> Nil Do
        Begin
          St := S^.L;
          While St <> Nil Do Begin If St^.K = NK_DEFCASE Then HasDef := True; St := St^.Nx; End;
          If HasBreak(S^.D, 0) Then All := False;
          St := S^.D;
          T := 0;
          While St <> Nil Do Begin If EndsAlways(St) Then T := 1; St := St^.Nx; End;
          If T = 0 Then All := False;
          S := S^.Nx;
        End;
        EndsAlways := HasDef And All;
      End;
    NK_EXPRST : EndsAlways := (N^.A <> Nil) And (N^.A^.K = NK_THROWX);
  End;
End;

Function HasYield(N : PNode) : Boolean;
Begin
  HasYield := False;
  While N <> Nil Do
  Begin
    If (N^.K = NK_YIELDRET) Or (N^.K = NK_YIELDBRK) Then Begin HasYield := True; Exit; End;
    If Not (N^.K In [NK_LAMBDA, NK_LOCALFUNC, NK_GLOBALST, NK_FIELD]) Then
      If HasYield(N^.A) Or HasYield(N^.B) Or HasYield(N^.C) Or HasYield(N^.D) Or HasYield(N^.L) Then Begin HasYield := True; Exit; End;
    N := N^.Nx;
  End;
End;
{ ==================================================================== }
{ 8i : fonctions intrinseques, constructeurs de type, compilation      }
{      d'une fonction, point d'entree                                  }
{ ==================================================================== }

{ Fonctions intrinseques : methodes extern de la bibliotheque sans
  DllImport. Le generateur les remplace par quelques instructions.
  Effet sur la pile d'evaluation (S = sommet) :
   1 Peek(a):int          2 Poke(a,v)          3 PeekW(a):int (16 bits)
   4 PokeW(a,v)           5 PeekB(a):int       6 PokeB(a,v)
   7 AddrOf(object):int   (rien)               8 ObjAt<T>(int):T (rien)
   9 MemMove(dst,src,n)  10 Alloc(n):int       11 ThrowRaw(object)
  12 StrAlloc(n):string  13 GetEbp():int       14 StartupInfo(k):int
  15 Sqrt 16 Sin 17 Cos 18 Tan 19 Atan 20 Atan2(y,x) 21 Exp 22 Log
  23 Floor 24 Ceiling 25 RoundEven 26 Truncate 27 FAbs (double -> double)
  28 Eq<T> 29 Hash<T> 30 Cmp<T> 31 BoxAny<T> 32 UnboxAny<T> 33 SizeOf<T>
  34 IsValueType<T> (developpees ici)
  35 DoubleBits(double):long  36 BitsDouble(long):double (rien)
  37 MemSet(dst,val,n)   38 TypeHandle<T>():int  39 TIOf(object):int
  40 Hash8(long):int     41 CmpI4  42 CmpU4  43 CmpI8  44 CmpU8  45 CmpR8
  46 CallFn(fn, arg):int (appel indirect d'une fonction a un argument)
  47 Halt(code)          48 StackTrace():int (adresse de retour)
  49 Pow(x,y)            50 StrChar(s,i):char
  51 IsNaN(double):bool  52 Fmod(x,y)
  53 SetHeap(debut,fin)   54 StartupAddr(k):int (adresse de la case k)
  55 CoSwitch(sauve,pile) : bascule de pile (coroutines des iterateurs) :
     empile EBP EBX ESI EDI [HandlerTop], range ESP en [sauve], charge
     ESP = pile, depile dans l'ordre inverse et revient (ret)
  56 ScaleRound(v,k):long : arrondi au plus proche de v * 10^k calcule
     en precision etendue (64 bits de mantisse ; sert a l'ecriture
     des nombres : la precision double perd le dernier chiffre)
  57 ScaleX(m,k):double : m (long) * 10^k en precision etendue, un seul
     arrondi vers double (lecture des nombres : double.Parse)
}

Const
  INX_PEEK = 1; INX_POKE = 2; INX_PEEKW = 3; INX_POKEW = 4; INX_PEEKB = 5;
  INX_POKEB = 6; INX_ADDROF = 7; INX_OBJAT = 8; INX_MEMMOVE = 9; INX_ALLOC = 10;
  INX_THROWRAW = 11; INX_STRALLOC = 12; INX_GETEBP = 13; INX_STARTUP = 14;
  INX_SQRT = 15; INX_ATAN2 = 20; INX_FABS = 27;
  INX_EQ = 28; INX_HASH = 29; INX_CMP = 30; INX_BOXANY = 31; INX_UNBOXANY = 32;
  INX_SIZEOF = 33; INX_ISVALUE = 34; INX_DBITS = 35; INX_BITSD = 36;
  INX_MEMSET = 37; INX_TYPEHANDLE = 38; INX_TIOF = 39; INX_HASH8 = 40;
  INX_CMPI4 = 41; INX_CMPU4 = 42; INX_CMPI8 = 43; INX_CMPU8 = 44; INX_CMPR8 = 45;
  INX_CALLFN = 46; INX_HALT = 47; INX_RETADDR = 48; INX_POW = 49;
  INX_STRCHAR = 50; INX_ISNAN = 51; INX_FMOD = 52; INX_SETHEAP = 53; INX_STARTADDR = 54; INX_COSWITCH = 55;
  INX_SCALER = 56; INX_SCALEX = 57; INX_INTR86 = 58;
  INX_LAST = 58;

  INX_NAMES : Array[1..INX_LAST] Of String[12] = (
    'Peek', 'Poke', 'PeekW', 'PokeW', 'PeekB', 'PokeB', 'AddrOf', 'ObjAt',
    'MemMove', 'Alloc', 'ThrowRaw', 'StrAlloc', 'GetEbp', 'StartupInfo',
    'Sqrt', 'Sin', 'Cos', 'Tan', 'Atan', 'Atan2', 'Exp', 'Log', 'Floor',
    'Ceiling', 'RoundEven', 'Truncate', 'FAbs', 'Eq', 'Hash', 'Cmp',
    'BoxAny', 'UnboxAny', 'SizeOf', 'IsValueType', 'DoubleBits', 'BitsDouble',
    'MemSet', 'TypeHandle', 'TIOf', 'Hash8', 'CmpI4', 'CmpU4', 'CmpI8',
    'CmpU8', 'CmpR8', 'CallFn', 'Halt', 'RetAddr', 'Pow', 'StrChar', 'IsNaN',
    'Fmod', 'SetHeap', 'StartupAddr', 'CoSwitch', 'ScaleRound', 'ScaleX', 'Intr');

Function IntrinsicId(M : PMember) : LongInt;
Var I : LongInt; S : String;
Begin
  S := NameOf(M^.Name);
  For I := 1 To INX_LAST Do
    If INX_NAMES[I] = S Then Begin IntrinsicId := I; Exit; End;
  IntrinsicId := 0;
  If M^.Decl <> Nil Then
    ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 9013, 'M' + #130 + 'thode extern sans DllImport inconnue : ''' + S + '''');
End;

Procedure EmCallRt(Const Nm : String);
Begin
  EmCallM(FindRtMethod(Nm), 0, Nil, False);
End;

{ methode propre au type T : Name(P0) (P0 = 0 : sans parametre) }
Function OwnTyped(T, Name, P0 : LongInt) : PMember;
Var M : PMember;
Begin
  OwnTyped := Nil;
  EnsureType(T, 4);
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_METHOD) And (M^.Name = Name) And (M^.Flags And MF_STATIC = 0) And (M^.NTP = 0) Then
    Begin
      If (P0 = 0) And (M^.NP = 0) Then Begin OwnTyped := M; Exit; End;
      If (P0 <> 0) And (M^.NP = 1) And (M^.P^[0].Ty = P0) And (M^.P^[0].Mode = PM_VAL) Then Begin OwnTyped := M; Exit; End;
    End;
    M := M^.Next;
  End;
End;

Procedure EmIntrinsic(M : PMember; NMTA : LongInt; MTA : PLongArr);
Var Id, T, Ta, Tb, K : LongInt; X : PMember;
Begin
  Id := M^.Intr;
  T := 0;
  If NMTA > 0 Then T := MTA^[0];
  If (T > 0) And (Ty^[T]^.Kind = TY_ENUM) And (Id In [INX_EQ, INX_HASH, INX_CMP]) Then T := UnderT(T);
  Case Id Of
    INX_EQ :
      Begin
        K := VKOf(T);
        If T = TString Then EmCallRt('StrEq')
        Else If IsValueType(T) And (K = VK_I4) Then Emit(IR_CMP, CC_EQ, OK_I4, 0)
        Else If K = VK_I8 Then Emit(IR_CMP, CC_EQ, OK_I8, 0)
        Else If K = VK_R8 Then Emit(IR_CMP, CC_EQ, OK_R8, 0)
        Else If IsValueType(T) Then
        Begin
          X := OwnTyped(T, N_EQUALS, T);
          Tb := TempOf(T); EmSt(Tb, T);
          Ta := TempOf(T); EmSt(Ta, T);
          If X <> Nil Then
          Begin
            EmLd(Tb, T);
            Emit(IR_LDLOCA, Ta, 0, 0);
            EmCallM(X, 0, Nil, False);
          End
          Else
          Begin
            EmLd(Ta, T); EmBox(T);
            EmLd(Tb, T); EmBox(T);
            EmCallRt('EqObj');
          End;
        End
        Else EmCallRt('EqObj');
      End;
    INX_HASH :
      Begin
        K := VKOf(T);
        If T = TString Then EmCallRt('StrHash')
        Else If IsValueType(T) And (K = VK_I4) Then
        Begin
          If T = TBool Then Emit(IR_CONV, C_I4, C_U1, 0);
        End
        Else If (K = VK_I8) Or (K = VK_R8) Then Emit(IR_INTR, INX_HASH8, 0, 0)
        Else If IsValueType(T) Then
        Begin
          X := OwnTyped(T, N_GETHASHCODE, 0);
          If X <> Nil Then
          Begin
            Ta := TempOf(T); EmSt(Ta, T);
            Emit(IR_LDLOCA, Ta, 0, 0);
            EmCallM(X, 0, Nil, False);
          End
          Else
          Begin
            EmBox(T);
            EmCallRt('HashObj');
          End;
        End
        Else EmCallRt('HashObj');
      End;
    INX_CMP :
      Begin
        K := VKOf(T);
        If T = TString Then EmCallRt('StrCmp')
        Else If IsValueType(T) And (K = VK_I4) Then
        Begin
          If (T = TUInt) Then Emit(IR_INTR, INX_CMPU4, 0, 0) Else Emit(IR_INTR, INX_CMPI4, 0, 0);
        End
        Else If K = VK_I8 Then
        Begin
          If T = TULong Then Emit(IR_INTR, INX_CMPU8, 0, 0) Else Emit(IR_INTR, INX_CMPI8, 0, 0);
        End
        Else If K = VK_R8 Then Emit(IR_INTR, INX_CMPR8, 0, 0)
        Else
        Begin
          X := OwnTyped(T, NameId('CompareTo'), T);
          If X = Nil Then
          Begin
            X := FindMethod(T, NameId('CompareTo'), 1);
            If (X <> Nil) And (X^.P^[0].Ty <> T) Then X := Nil;
          End;
          Tb := TempOf(T); EmSt(Tb, T);
          Ta := TempOf(T); EmSt(Ta, T);
          If X <> Nil Then
          Begin
            EmLd(Tb, T);
            If IsValueType(T) Then Emit(IR_LDLOCA, Ta, 0, 0) Else EmLd(Ta, T);
            EmCallM(X, 0, Nil, IsVirtualM(X));
          End
          Else
          Begin
            EmLd(Ta, T); If IsValueType(T) Then EmBox(T);
            EmLd(Tb, T); If IsValueType(T) Then EmBox(T);
            EmCallRt('CmpObj');
          End;
        End;
      End;
    INX_BOXANY : If IsValueType(T) Then EmBox(T);
    INX_UNBOXANY :
      If IsValueType(T) Then
      Begin
        If IsNullableT(T) Then EmConvK(TObject, T, CV_UNBOX, False)
        Else
        Begin
          Emit(IR_UNBOXCHK, T, 0, 0);
          EmLdInd(4, T);
        End;
      End;
    INX_SIZEOF : Emit(IR_PUSHI, TypeSize(T), 0, 0);
    INX_ISVALUE : Emit(IR_PUSHI, Ord(IsValueType(T)), 0, 0);
    INX_TYPEHANDLE :
      Begin
        EnsureType(T, 6);
        Ty^[T]^.NeedVT := True;
        Emit(IR_PUSHTI, T, 0, 0);
      End;
    INX_ADDROF, INX_OBJAT, INX_DBITS, INX_BITSD : ;
    INX_STRALLOC :
      Begin
        Ty^[TString]^.NeedVT := True;
        Emit(IR_INTR, Id, 0, 0);
      End;
  Else
    If Id > 0 Then Emit(IR_INTR, Id, 0, 0);
  End;
End;

{ ---------------- constructeurs de type ---------------- }

Function HasStaticInit(T : LongInt) : Boolean;
Var M : PMember;
Begin
  HasStaticInit := False;
  If Ty^[T]^.Flags And TF_EXPLCCTOR <> 0 Then Begin HasStaticInit := True; Exit; End;
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_FIELD) And (M^.Flags And MF_STATIC <> 0) And (M^.Init <> Nil) And
       Not ((M^.Decl <> Nil) And (M^.Decl^.Y And $40000 <> 0)) Then
    Begin
      HasStaticInit := True; Exit;
    End;
    M := M^.Next;
  End;
End;

Function NeedCctor(T : LongInt) : Boolean;
Var F : LongInt;
Begin
  NeedCctor := False;
  If (T <= 0) Or (T > TyCnt) Then Exit;
  If Ty^[T]^.CCFunc > 0 Then Begin NeedCctor := True; Exit; End;
  If Ty^[T]^.CCFunc < 0 Then Exit;
  If Not (Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT, TY_BOOL..TY_DOUBLE, TY_STRING]) Or (Ty^[T]^.Flags And TF_HASTP <> 0) Then
  Begin
    Ty^[T]^.CCFunc := -1; Exit;
  End;
  EnsureType(T, 5);
  If Not HasStaticInit(T) Then Begin Ty^[T]^.CCFunc := -1; Exit; End;
  F := FuncNew(FK_CCTOR);
  Fn^[F]^.Owner := T;
  Fn^[F]^.Name := Copy(TypeName(T) + '..cctor', 1, 63);
  Ty^[T]^.CCFunc := F;
  Ty^[T]^.CCFlag := BssAlloc(1, 1);
  NeedCctor := True;
End;

{ ---------------- compilation d'une fonction ---------------- }

Var
  CurRetBufOfs : LongInt;

{ parametre : variable locale a deplacement positif }
Function DeclParam(Name, T, Mode, Ofs : LongInt) : PLocal;
Var L : PLocal;
Begin
  New(L);
  FillChar(L^, SizeOf(TLocal), 0);
  L^.Name := Name; L^.Ty := T; L^.Ofs := Ofs;
  If Mode In [PM_REF, PM_OUT, PM_IN] Then L^.Kind := LK_REFPARAM Else L^.Kind := LK_PARAM;
  L^.Assigned := True; L^.NoWarn := True;
  L^.Sc := CurScope;
  L^.Next := CurScope^.Locs;
  CurScope^.Locs := L;
  DeclParam := L;
End;

{ portee racine : parametres (fermeture si l'un d'eux est capture) }
Procedure SetupFrame(HasThis : Boolean; ThisTy : LongInt; NP : LongInt; P : PParamArr; Env : PTEnv;
                     Names : PNode; RetBuf, IsLam : Boolean);
Var Ofs, I, T, Md, Nm : LongInt; Ls : Array[0..63] Of PLocal; L : PLocal; NeedDisp : Boolean;
    Pn : PNode; Ofss : Array[0..63] Of LongInt;
Begin
  CurScope := ScopeOpen(Nil);
  CurScope^.Root := True;
  Ofs := 8;
  CurRetBufOfs := 0;
  If RetBuf Then Begin CurRetBufOfs := 8; Ofs := 12; End;
  CurThisOfs := Ofs;
  If HasThis Then Ofs := Ofs + 4;
  If NP > 64 Then NP := 64;
  { du dernier au premier }
  For I := NP - 1 DownTo 0 Do
  Begin
    T := SubstType(P^[I].Ty, Env);
    Md := P^[I].Mode;
    Ofss[I] := Ofs;
    If Md In [PM_REF, PM_OUT, PM_IN] Then Ofs := Ofs + 4 Else Ofs := Ofs + VSize(T);
  End;
  CurArgBytes := Ofs - 8;
  NeedDisp := HasThis And NeedThisDisp And Not IsLam;
  Pn := Names;
  For I := 0 To NP - 1 Do
  Begin
    If Pn <> Nil Then Begin Nm := Pn^.N; Pn := Pn^.Nx; End Else Nm := P^[I].Name;
    Ls[I] := DeclParam(Nm, SubstType(P^[I].Ty, Env), P^[I].Mode, Ofss[I]);
    If NameClosed(Nm) Then NeedDisp := True;
    { float : l'appelant empile un double (8 octets) ; on le range en
      float dans la case pour que son adresse designe bien un float }
    If (Ls[I]^.Kind = LK_PARAM) And (MemKind(Ls[I]^.Ty) = M_R4) Then
    Begin
      Emit(IR_LDLOC, Ofss[I], M_R8, 8);
      EmSt(Ofss[I], Ls[I]^.Ty);
    End;
  End;
  If HasThis And Not IsLam Then
  Begin
    If IsValueType(ThisTy) Then L := DeclParam(KW_THIS, ThisTy, PM_REF, CurThisOfs)
    Else L := DeclParam(KW_THIS, ThisTy, PM_VAL, CurThisOfs);
    L^.Used := True;
  End;
  If NeedDisp Then
  Begin
    ScopeMakeDisp(CurScope);
    L := CurScope^.Locs;
    While L <> Nil Do
    Begin
      If (L^.Name = KW_THIS) And NeedThisDisp And Not IsValueType(L^.Ty) Or ((L^.Name <> KW_THIS) And NameClosed(L^.Name)) Then
      Begin
        If L^.Kind = LK_REFPARAM Then
        Begin
          If L^.Name <> KW_THIS Then
            ErrorAt(LastErrLn, 0, 1628, 'Impossible d''utiliser le param' + #138 + 'tre ref, out ou in ''' + NameOf(L^.Name) + ''' dans une m' + #130 + 'thode anonyme ou une fonction locale');
        End
        Else
        Begin
          I := DispField(CurScope, L^.Ty);
          Emit(IR_LDLOC, CurScope^.DispOfs, M_I4, 4);
          EmLd(L^.Ofs, L^.Ty);
          EmStInd(I, L^.Ty);
          L^.Capt := True;
          L^.Ofs := I;
        End;
      End;
      L := L^.Next;
    End;
  End;
End;

Procedure ResetFnCtx;
Begin
  CurFrame := 0; TryLvl := 0; JumpCnt := 0; LabelCnt2 := 0; CatchCnt := 0;
  LastLine := 0; CurIterList := 0; CurIterTy := 0; CurIterET := 0; InferRet := False;
  CurChecked := Opt.Checked; CurScope := Nil; CurThisDepth := 0; CurIsLambda := False;
  NeedThisDisp := False; CurRetOfs := 0; CurM := Nil;
  IRCnt := 0;
End;

{ pre-passe des fermetures pour un corps }
Procedure ClosPrepare(Body, Expr, Params : PNode);
Begin
  Inc(ClosGen);
  NeedThisDisp := False;
  ClosCollect(Body, False);
  ClosCollect(Expr, False);
  ClosScopes(Body, Nil);
  ClosScopes(Expr, Nil);
End;

{ retour : valeur dans CurRetOfs ; struct : copie dans le tampon de l'appelant }
Procedure EmitEpilogue;
Var D : LongInt;
Begin
  EmitLabel(CurExitL);
  If (CurRet <> TVoid) And (CurRet <> TError) And (VKOf(CurRet) = VK_ST) Then
  Begin
    Emit(IR_LDLOC, CurRetBufOfs, M_I4, 4);
    EmLd(CurRetOfs, CurRet);
    EmStInd(0, CurRet);
  End;
  If (CurRet = TVoid) Or (CurRet = TError) Then Emit(IR_RET, CurArgBytes, VK_NONE, 0)
  Else If MemKind(CurRet) = M_R4 Then
  Begin
    { float : rendu en double dans EDX:EAX, comme sur la pile d'evaluation }
    D := FrameAlloc(8);
    EmLd(CurRetOfs, CurRet);
    Emit(IR_STLOC, D, M_R8, 8);
    Emit(IR_RET, CurArgBytes, VK_R8, D);
  End
  Else Emit(IR_RET, CurArgBytes, VKOf(CurRet), CurRetOfs);
End;

{ corps : bloc ou expression }
Procedure GenBody(Body : PNode; IsExpr : Boolean; Ln, Cl : LongInt; IsLambda : Boolean);
Var T, ET : LongInt; Args : Array[0..0] Of LongInt; M : PMember;
Begin
  If Body = Nil Then Exit;
  If IsExpr Then
  Begin
    If (CurRet = TVoid) Then GenVoid(Body)
    Else
    Begin
      GenConv(Body, CurRet);
      EmSt(CurRetOfs, CurRet);
    End;
    Exit;
  End;
  { yield hors d'une methode (lambda, methode anonyme) }
  If (CurIterET = 0) And HasYield(Body) Then
  Begin
    ErrorAt(Ln, Cl, 1621, 'L''instruction yield ne peut pas ' + #136 + 'tre utilis' + #130 + 'e dans une m' + #130 + 'thode anonyme ou une expression lambda');
    Exit;
  End;
  GenStmt(Body);
  If (CurRet <> TVoid) And (CurRet <> TError) And Not EndsAlways(Body) Then
  Begin
    If IsLambda Then
      ErrorAt(Ln, Cl, 1643, 'Les chemins du code ne retournent pas tous une valeur dans l''expression lambda')
    Else
      ErrorAt(Ln, Cl, 161, '''' + Fn^[CurFn]^.Name + ''' : tous les chemins de code ne retournent pas une valeur');
  End;
End;

{ initialiseurs des champs d'instance }
Procedure GenFieldInits(T : LongInt);
Var M : PMember; R : TRes; SCtx : PCtx;
Begin
  SCtx := CurCtx;
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_FIELD) And (M^.Flags And MF_STATIC = 0) And (M^.Init <> Nil) Then
    Begin
      If M^.Ctx <> Nil Then CurCtx := M^.Ctx;
      FillChar(R, SizeOf(R), 0);
      SetMember(R, M);
      ImplicitThis(R, M^.Init);
      R.Node := M^.Init;
      StoreRes(R, M^.Init, 0, False);
      CurCtx := SCtx;
    End;
    M := M^.Next;
  End;
End;

{ appel de this(...) ou base(...) }
Procedure GenCtorCall(T : LongInt; ArgL : PNode; N : PNode);
Var S : PCallCtx; C : TCand; L : PLocal;
Begin
  PushCC(S);
  If PickCtor(T, ArgL, N, C) Then
  Begin
    GenArgs(C, 0);
    L := FindLocal(KW_THIS);
    If IsValueType(T) Then EmAddrLocal(L) Else EmLoadLocal(L);
    EmCallM(C.M, 0, Nil, False);
  End;
  PopCC(S);
End;

Procedure GenCtorBody(M : PMember);
Var T, B, I : LongInt; CI : PNode; P, F : PMember; L : PLocal; R : TRes; Nm : PNode;
Begin
  T := M^.Owner;
  CI := M^.CtorInit;
  If (CI <> Nil) And (CI^.Op = 1) Then
  Begin
    { this(...) : pas d'initialiseurs }
    GenCtorCall(T, CI^.L, CI);
  End
  Else
  Begin
    GenFieldInits(T);
    B := Ty^[T]^.Base;
    If (Ty^[T]^.Kind = TY_CLASS) And (B > 0) And (B <> TObject) And (B <> T) Then
    Begin
      If CI <> Nil Then GenCtorCall(B, CI^.L, CI)
      Else GenCtorCall(B, Nil, M^.Decl);
    End
    Else If (CI <> Nil) And (CI^.Op = 2) And (CI^.L <> Nil) Then
      ErrorAt(CI^.Ln, CI^.Cl, 1729, '''object'' ne contient pas de constructeur qui accepte des arguments');
  End;
  If M^.Intr = -1 Then
  Begin
    { constructeur principal : parametres -> proprietes / champs }
    For I := 0 To M^.NP - 1 Do
    Begin
      P := FindOwnMember(T, M^.P^[I].Name);
      If P = Nil Then Continue;
      If (P^.Kind = MK_PROP) And (P^.Field <> Nil) Then F := P^.Field
      Else If P^.Kind = MK_FIELD Then F := P
      Else Continue;
      L := FindLocal(M^.P^[I].Name);
      If L = Nil Then Continue;
      L^.Used := True;
      FillChar(R, SizeOf(R), 0);
      SetMember(R, F);
      Nm := NewNode(NK_NAME, 0, 0);
      Nm^.N := L^.Name;
      ImplicitThis(R, Nm);
      R.Node := Nm;
      StoreRes(R, Nil, L^.Ofs, False);
    End;
  End;
  GenBody(M^.Body, M^.ExprBody, 0, 0, False);
End;

Procedure GenCctorBody(T : LongInt);
Var M, X : PMember; R : TRes; SCtx : PCtx;
Begin
  { le drapeau d'abord : un acces pendant l'initialisation ne relance rien }
  Emit(IR_PUSHI, 1, 0, 0);
  Emit(IR_STBSS, Ty^[T]^.CCFlag, M_U1, 1);
  SCtx := CurCtx;
  X := Nil;
  M := Ty^[T]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_FIELD) And (M^.Flags And MF_STATIC <> 0) And (M^.Init <> Nil) And
       Not ((M^.Decl <> Nil) And (M^.Decl^.Y And $40000 <> 0)) Then
    Begin
      If M^.Ctx <> Nil Then CurCtx := M^.Ctx;
      If M^.Ty = 0 Then
      Begin
        M^.Ty := TypeOfX(M^.Init, 0);
        M^.Ofs := BssAlloc(TypeSize(M^.Ty), TypeAlign(M^.Ty));
      End;
      FillChar(R, SizeOf(R), 0);
      SetMember(R, M);
      R.Node := M^.Init;
      StoreRes(R, M^.Init, 0, False);
      CurCtx := SCtx;
    End;
    If (M^.Kind = MK_METHOD) And (M^.Name = N_CCTOR) Then X := M;
    M := M^.Next;
  End;
  If X <> Nil Then
  Begin
    CurM := X;
    If X^.Ctx <> Nil Then CurCtx := X^.Ctx;
    GenBody(X^.Body, X^.ExprBody, 0, 0, False);
  End;
End;

{ corps de Invoke d'un delegue : chaine _next puis appel de _fn }
Procedure GenInvokeBody(M : PMember);
Var Ln, I, VK, Tmp : LongInt; L : PLocal; Ls : Array[0..63] Of PLocal; F : LongInt;

  Procedure PushArgs;
  Var J : LongInt;
  Begin
    For J := 0 To M^.NP - 1 Do
    Begin
      If J > 63 Then Break;
      If Ls[J]^.Kind = LK_REFPARAM Then Emit(IR_LDLOC, Ls[J]^.Ofs, M_I4, 4)
      Else EmLd(Ls[J]^.Ofs, Ls[J]^.Ty);
    End;
  End;

Begin
  For I := 0 To M^.NP - 1 Do
    If I <= 63 Then Ls[I] := FindLocal(M^.P^[I].Name);
  VK := VKOf(CurRet);
  If CurRet = TVoid Then VK := VK_NONE;
  F := FuncFor(M, 0, Nil);
  Ln := NewLabel;
  Emit(IR_LDLOC, CurThisOfs, M_I4, 4);
  Emit(IR_LDIND, DlgOfs('_next'), M_I4, 4);
  Emit(IR_JF, Ln, 0, 0);
  PushArgs;
  Emit(IR_LDLOC, CurThisOfs, M_I4, 4);
  Emit(IR_LDIND, DlgOfs('_next'), M_I4, 4);
  If VK = VK_ST Then
  Begin
    Tmp := TempOf(CurRet);
    Emit(IR_LDLOCA, Tmp, 0, 0);
  End;
  Emit(IR_CALL, F, VK, VSize(CurRet));
  If (VK <> VK_NONE) And (VK <> VK_ST) Then EmPop(CurRet);
  EmitLabel(Ln);
  PushArgs;
  Emit(IR_LDLOC, CurThisOfs, M_I4, 4);
  Emit(IR_LDIND, DlgOfs('_target'), M_I4, 4);
  If VK = VK_ST Then Emit(IR_LDLOCA, CurRetOfs, 0, 0);
  Emit(IR_LDLOC, CurThisOfs, M_I4, 4);
  Emit(IR_LDIND, DlgOfs('_fn'), M_I4, 4);
  Emit(IR_CALLP, VK, VSize(CurRet), 0);
  If (VK <> VK_NONE) And (VK <> VK_ST) Then EmSt(CurRetOfs, CurRet);
End;

Procedure BackendFunc(F : LongInt); Forward;

{ corps d'iterateur (yield) : return __Rt.MkIter<T>(() => (: corps :)) ;
  le corps s'execute en coroutine, sur sa propre pile (voir __IterBase) }
Function IterWrap(Body : PNode) : PNode;
Var Lam, X, R, B : PNode;
Begin
  Lam := NewNode(NK_LAMBDA, Body^.Ln, Body^.Cl);
  Lam^.B := Body; Lam^.F := $4000;
  X := NewNode(NK_ITERNEW, Body^.Ln, Body^.Cl);
  X^.A := Lam;
  R := NewNode(NK_RETURN, Body^.Ln, Body^.Cl);
  R^.A := X;
  B := NewNode(NK_BLOCK, Body^.Ln, Body^.Cl);
  B^.L := R;
  IterWrap := B;
End;

Procedure CompileFunc(F : LongInt);
Var P : PFunc; M : PMember; Env : PTEnv; HasThis, IsCtor : Boolean; T : LongInt; N : PNode;
    Body : PNode; IsExpr : Boolean; Inv : PMember; Ln, Cl : LongInt; RB : Boolean;
Begin
  P := Fn^[F];
  If P^.Done Then Exit;
  P^.Done := True;
  ResetFnCtx;
  Inc(TyEpoch);
  CurFn := F;
  M := P^.M;
  CurM := M;
  If P^.Kind In [FK_STATICTHUNK, FK_UNBOX, FK_IFACETHUNK, FK_IMPORT, FK_RT] Then
  Begin
    BackendFunc(F);
    Exit;
  End;
  CurExitL := NewLabel;
  Ln := 0; Cl := 0;
  Case P^.Kind Of
    FK_METHOD :
      Begin
        CurOwner := M^.Owner;
        CurCtx := M^.Ctx;
        If CurCtx = Nil Then CurCtx := Ty^[CurOwner]^.Ctx;
        Env := MethodEnv(M, P^.NMTA, P^.MTA, TypeEnv(CurOwner));
        CurEnv := Env;
        CurStatic := M^.Flags And MF_STATIC <> 0;
        HasThis := Not CurStatic;
        IsCtor := M^.Kind = MK_CTOR;
        If IsCtor Then CurRet := TVoid Else CurRet := SubstType(M^.Ty, Env);
        RB := (CurRet <> TVoid) And (VKOf(CurRet) = VK_ST);
        P^.RetBuf := RB;
        If M^.Decl <> Nil Then Begin Ln := M^.Decl^.Ln; Cl := M^.Decl^.Cl; End;
        If (M^.Body <> Nil) And Not M^.ExprBody And HasYield(M^.Body) Then M^.Body := IterWrap(M^.Body);
        Body := M^.Body; IsExpr := M^.ExprBody;
        ClosPrepare(Body, Nil, Nil);
        If M^.Decl <> Nil Then ClosCollect(M^.Decl^.B, False);
        CurThisDepth := 0;
        SetupFrame(HasThis, CurOwner, M^.NP, M^.P, Env, Nil, RB, False);
        If CurRet <> TVoid Then CurRetOfs := TempOf(CurRet);
        If (Ty^[CurOwner]^.Kind = TY_DELEGATE) And (M^.Name = N_INVOKE) Then GenInvokeBody(M)
        Else If IsCtor Then GenCtorBody(M)
        Else If M^.AutoProp And (M^.Field <> Nil) Then
        Begin
          { accesseur de propriete automatique }
          If M^.Ty = TVoid Then
          Begin
            If M^.Field^.Flags And MF_STATIC <> 0 Then
            Begin
              EmLd(FindLocal(N_VALUE)^.Ofs, M^.Field^.Ty);
              Emit(IR_STBSS, M^.Field^.Ofs, MemKind(M^.Field^.Ty), TypeSize(M^.Field^.Ty));
            End
            Else
            Begin
              EmAddrLocal(FindLocal(KW_THIS));
              If IsValueType(CurOwner) Then Begin End;
              EmLd(FindLocal(N_VALUE)^.Ofs, M^.Field^.Ty);
              EmStInd(M^.Field^.Ofs, M^.Field^.Ty);
            End;
          End
          Else
          Begin
            If M^.Field^.Flags And MF_STATIC <> 0 Then
              Emit(IR_LDBSS, M^.Field^.Ofs, MemKind(M^.Field^.Ty), TypeSize(M^.Field^.Ty))
            Else
            Begin
              EmAddrLocal(FindLocal(KW_THIS));
              EmLdInd(M^.Field^.Ofs, M^.Field^.Ty);
            End;
            EmSt(CurRetOfs, CurRet);
          End;
        End
        Else If (M^.Body = Nil) Then
        Begin
          If (M^.Flags And MF_ABSTRACT = 0) And (M^.Decl <> Nil) And (M^.Kind = MK_METHOD) And (M^.Flags And MF_EXTERN = 0) And
             (Ty^[CurOwner]^.Kind <> TY_IFACE) And (M^.Flags And MF_PARTIAL = 0) Then
            ErrorAt(Ln, Cl, 501, '''' + P^.Name + ''' doit d' + #130 + 'clarer un corps, car il n''est pas marqu' + #130 + ' abstract, extern ou partial');
        End
        Else GenBody(Body, IsExpr, Ln, Cl, False);
        EmitEpilogue;
      End;
    FK_LAMBDA, FK_LOCALFN :
      Begin
        CurOwner := P^.Owner;
        CurCtx := PCtx(P^.Ctx);
        CurEnv := PTEnv(P^.Env);
        CurStatic := P^.OStatic;
        CurIsLambda := True;
        N := P^.Node;
        Ln := N^.Ln; Cl := N^.Cl;
        CurThisDepth := P^.DispDepth;
        If P^.Kind = FK_LAMBDA Then
        Begin
          Inv := M;
          CurRet := Inv^.Ty;
          RB := (CurRet <> TVoid) And (VKOf(CurRet) = VK_ST);
          P^.RetBuf := RB;
          If N^.A <> Nil Then Begin Body := N^.A; IsExpr := True; End Else Begin Body := N^.B; IsExpr := False; End;
          ClosPrepare(Body, Nil, Nil);
          CurScope := PScope(P^.Scope);
          SetupFrame(True, TObject, Inv^.NP, Inv^.P, Nil, N^.L, RB, True);
          CurIterET := P^.IterET;
          { types explicites des parametres }
          CurScope^.Fn := F;
        End
        Else
        Begin
          CurRet := M^.Ty;
          RB := (CurRet <> TVoid) And (VKOf(CurRet) = VK_ST);
          P^.RetBuf := RB;
          If (M^.Body <> Nil) And Not M^.ExprBody And HasYield(M^.Body) Then M^.Body := IterWrap(M^.Body);
          Body := M^.Body; IsExpr := M^.ExprBody;
          ClosPrepare(Body, Nil, Nil);
          CurScope := PScope(P^.Scope);
          SetupFrame(True, TObject, M^.NP, M^.P, Nil, Nil, RB, True);
        End;
        If CurRet <> TVoid Then CurRetOfs := TempOf(CurRet);
        GenBody(Body, IsExpr, Ln, Cl, True);
        EmitEpilogue;
      End;
    FK_CCTOR :
      Begin
        CurOwner := P^.Owner;
        CurCtx := Ty^[CurOwner]^.Ctx;
        CurEnv := TypeEnv(CurOwner);
        CurStatic := True;
        CurRet := TVoid;
        ClosPrepare(Nil, Nil, Nil);
        SetupFrame(False, 0, 0, Nil, Nil, Nil, False, False);
        GenCctorBody(CurOwner);
        EmitEpilogue;
      End;
    FK_ENTRY :
      Begin
        CurOwner := P^.Owner;
        CurStatic := True;
        CurRet := TVoid;
        ClosPrepare(Nil, Nil, Nil);
        SetupFrame(False, 0, 0, Nil, Nil, Nil, False, False);
        Emit(IR_ENTRYOS, 0, 0, 0);
        EmCallRt('Init');
        T := P^.M^.Owner;
        If NeedCctor(T) Then Emit(IR_GUARD, T, 0, 0);
        If P^.M^.NP = 1 Then EmCallRt('GetArgs');
        Emit(IR_CALL, FuncFor(P^.M, 0, Nil), VKOf(P^.M^.Ty), 4);
        If P^.M^.Ty = TVoid Then Emit(IR_PUSHI, 0, 0, 0);
        EmCallRt('Exit');
        EmitEpilogue;
      End;
  End;
  CurScope := Nil;
  P^.Frame := CurFrame;
  P^.ArgBytes := CurArgBytes;
  P^.HasThis := HasThis;
  If CurRet = TVoid Then P^.RetVK := VK_NONE Else P^.RetVK := VKOf(CurRet);
  BackendFunc(F);
End;
{ ==================================================================== }
{ 8j : programme : type global, point d'entree, tables virtuelles,     }
{      boucle de compilation des fonctions                             }
{ ==================================================================== }

Var
  EntryFn : LongInt;       { fonction d'entree (FK_ENTRY) }
  MainM : PMember;

Function HasRetExpr(N : PNode) : Boolean;
Begin
  HasRetExpr := False;
  While N <> Nil Do
  Begin
    If (N^.K = NK_RETURN) And (N^.A <> Nil) Then Begin HasRetExpr := True; Exit; End;
    If Not (N^.K In [NK_LAMBDA, NK_LOCALFUNC, NK_METHOD, NK_FIELD, NK_GLOBALST]) Then
      If HasRetExpr(N^.A) Or HasRetExpr(N^.B) Or HasRetExpr(N^.C) Or HasRetExpr(N^.D) Or HasRetExpr(N^.L) Then
      Begin
        HasRetExpr := True; Exit;
      End;
    N := N^.Nx;
  End;
End;

{ type des membres globaux (extension Zero C#) et Main des instructions de haut niveau }
Procedure BuildGlobalType;
Var D, S, V, B, P : PNode; M : PMember;
Begin
  If (GlobalDecl = Nil) And (TopStmtFile = 0) Then Exit;
  TGlobal := TypeNew(TY_CLASS);
  Ty^[TGlobal]^.Name := NameId('<global>');
  Ty^[TGlobal]^.Flags := TF_STATIC Or TF_SEALED Or TF_ABSTRACT Or TF_GLOBAL;
  D := NewNode(NK_TYPEDECL, 0, 0);
  D^.Op := TD_CLASS; D^.F := MF_STATIC;
  D^.L := GlobalDecl;
  D^.Y := TGlobal;
  Ty^[TGlobal]^.Decl := D;
  If GlobCnt > 0 Then Ty^[TGlobal]^.Ctx := PCtx(GlobalCtxs^[0]) Else Ty^[TGlobal]^.Ctx := CtxRoot[1];
  If TopStmtFile <> 0 Then
  Begin
    { les variables globales sont initialisees a leur place dans Main }
    S := TopStmts;
    While S <> Nil Do
    Begin
      If (S^.Op = 1) And (S^.A <> Nil) Then
      Begin
        V := S^.A^.L;
        While V <> Nil Do Begin V^.Y := V^.Y Or $40000; V := V^.Nx; End;
      End;
      S := S^.Nx;
    End;
    EnsureType(TGlobal, 4);
    M := NewMember(MK_METHOD, NameId('<Main>$'), TGlobal);
    M^.Flags := MF_STATIC Or MF_PRIVATE;
    B := NewNode(NK_BLOCK, 1, TopStmtFile Shl 16);
    B^.L := TopStmts;
    M^.Body := B;
    M^.Decl := B;
    M^.Ctx := CtxRoot[TopStmtFile];
    If HasRetExpr(TopStmts) Then M^.Ty := TInt Else M^.Ty := TVoid;
    M^.NP := 1;
    GetMem(M^.P, SizeOf(TParamRec));
    M^.P^[0].Name := N_ARGS;
    M^.P^[0].Ty := ArrayOf(TString, 1);
    M^.P^[0].Mode := PM_VAL;
    M^.P^[0].Def := Nil;
    AddMember(TGlobal, M);
  End;
End;

{ variables globales declarees avec var : type deduit avant la compilation }
Procedure InferGlobals;
Var M : PMember;
Begin
  If TGlobal = 0 Then Exit;
  EnsureType(TGlobal, 5);
  M := Ty^[TGlobal]^.Mem;
  While M <> Nil Do
  Begin
    If (M^.Kind = MK_FIELD) And (M^.Ty = 0) And (M^.Init <> Nil) Then
    Begin
      ResetFnCtx;
      CurFn := 0;
      CurOwner := TGlobal; CurCtx := M^.Ctx; CurEnv := Nil; CurStatic := True;
      CurScope := ScopeOpen(Nil);
      M^.Ty := TypeOfX(M^.Init, 0);
      If (M^.Ty = TNull) Or (M^.Ty = TVoid) Or (M^.Ty = TLambda) Or (M^.Ty = TMGroup) Then
      Begin
        ErrorAt(M^.Decl^.Ln, M^.Decl^.Cl, 815, 'Impossible de d' + #130 + 'duire le type de la variable globale ''' + NameOf(M^.Name) + '''');
        M^.Ty := TError;
      End;
      M^.Ofs := BssAlloc(TypeSize(M^.Ty), TypeAlign(M^.Ty));
      CurScope := Nil;
    End;
    M := M^.Next;
  End;
End;

Function IsMainSig(M : PMember) : Boolean;
Begin
  IsMainSig := False;
  If (M^.Kind <> MK_METHOD) Or (M^.Flags And MF_STATIC = 0) Or (M^.NTP > 0) Then Exit;
  If (M^.Ty <> TVoid) And (M^.Ty <> TInt) Then Exit;
  If M^.NP = 0 Then Begin IsMainSig := True; Exit; End;
  If (M^.NP = 1) And (M^.P^[0].Ty = ArrayOf(TString, 1)) And (M^.P^[0].Mode In [PM_VAL, PM_PARAMS]) Then IsMainSig := True;
End;

Procedure SelectEntry;
Var T, Cnt : LongInt; M, Found, Top : PMember; Want : String;
Begin
  Found := Nil; Cnt := 0; Top := Nil;
  If TGlobal > 0 Then Top := FindOwnMember(TGlobal, NameId('<Main>$'));
  Want := Opt.MainClass;
  For T := 1 To TyCnt Do
  Begin
    If (Ty^[T]^.Flags And (TF_LIB Or TF_HASTP Or TF_GENDEF) <> 0) Or (Ty^[T]^.Decl = Nil) Then Continue;
    If Not (Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT]) Then Continue;
    If (Want <> '') And (UpStr(TypeName(T)) <> UpStr(Want)) And (UpStr(TypeFullName(T, True)) <> UpStr(Want)) Then Continue;
    EnsureType(T, 4);
    M := Ty^[T]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Name = N_MAIN) And IsMainSig(M) Then
      Begin
        If Found = Nil Then Found := M
        Else If Cnt = 1 Then
          ErrorNoPos(17, 'Le programme a plusieurs points d''entr' + #130 + 'e d' + #130 + 'finis (' + TypeName(Found^.Owner) + '.Main et ' + TypeName(T) + '.Main) : utilisez /main');
        Inc(Cnt);
      End
      Else If (M^.Name = N_MAIN) And (M^.Kind = MK_METHOD) And (M^.Flags And MF_STATIC <> 0) And (M^.Decl <> Nil) Then
        WarnAt(4, M^.Decl^.Ln, M^.Decl^.Cl, 28, '''' + TypeName(T) + '.Main'' a une signature incorrecte pour ' + #136 + 'tre un point d''entr' + #130 + 'e');
      M := M^.Next;
    End;
  End;
  If Top <> Nil Then
  Begin
    If (Found <> Nil) And (Found^.Decl <> Nil) Then
      WarnAt(4, Found^.Decl^.Ln, Found^.Decl^.Cl, 7022, 'Le point d''entr' + #130 + 'e est constitu' + #130 + ' des instructions de niveau sup' + #130 + 'rieur, et non de ''' + TypeName(Found^.Owner) + '.Main''');
    Found := Top;
  End;
  If Found = Nil Then
  Begin
    If Want <> '' Then
      ErrorNoPos(1555, 'Impossible de trouver ''' + Want + ''' sp' + #130 + 'cifi' + #130 + ' pour la m' + #130 + 'thode Main')
    Else
      ErrorNoPos(5001, 'Le programme ne contient pas de m' + #130 + 'thode ''Main'' statique adapt' + #130 + 'e ' + #133 + ' un point d''entr' + #130 + 'e');
    Exit;
  End;
  MainM := Found;
  EntryFn := FuncNew(FK_ENTRY);
  Fn^[EntryFn]^.M := Found;
  Fn^[EntryFn]^.Owner := Found^.Owner;
  Fn^[EntryFn]^.Name := '<entree>';
End;

{ ---------------- tables virtuelles et d'interfaces ---------------- }

Function UnboxThunk(F : LongInt; M : PMember) : LongInt;
Var I, K : LongInt;
Begin
  For I := 1 To FnCnt Do
    If (Fn^[I]^.Kind = FK_UNBOX) And (Fn^[I]^.Target = F) Then Begin UnboxThunk := I; Exit; End;
  K := FuncNew(FK_UNBOX);
  Fn^[K]^.Target := F;
  Fn^[K]^.M := M;
  Fn^[K]^.RetBuf := (M^.Ty <> TVoid) And (VKOf(M^.Ty) = VK_ST);
  Fn^[K]^.Name := Copy('unbox@' + Fn^[F]^.Name, 1, 63);
  UnboxThunk := K;
End;

Function SlotFunc(T : LongInt; M : PMember) : LongInt;
Var F : LongInt;
Begin
  SlotFunc := 0;
  If (M = Nil) Or (M^.Flags And MF_ABSTRACT <> 0) Then Exit;
  If M^.NTP > 0 Then Exit;   { methode virtuelle generique : appel direct seulement }
  If (M^.Body = Nil) And Not M^.AutoProp And (M^.Intr = 0) And (M^.Kind = MK_METHOD) And
     Not ((Ty^[M^.Owner]^.Kind = TY_DELEGATE)) Then
  Begin
    If M^.Flags And MF_EXTERN = 0 Then Exit;
  End;
  F := FuncFor(M, 0, Nil);
  If IsValueType(M^.Owner) And (M^.Flags And MF_STATIC = 0) Then F := UnboxThunk(F, M);
  SlotFunc := F;
End;

Function ImplFor(T : LongInt; IM : PMember) : PMember;
Var B, K, Pass : LongInt; M : PMember;
Begin
  ImplFor := Nil;
  B := T; K := 0;
  While (B > 0) And (K < 64) Do
  Begin
    EnsureType(B, 4);
    For Pass := 0 To 1 Do
    Begin
      M := Ty^[B]^.Mem;
      While M <> Nil Do
      Begin
        If (M^.Kind = MK_METHOD) And (M^.Flags And MF_STATIC = 0) And (M^.Name = IM^.Name) And SameSig(M, IM) Then
        Begin
          If ((Pass = 0) And (M^.Iface = IM^.Owner)) Or ((Pass = 1) And (M^.Iface = 0)) Then
          Begin
            { methode virtuelle : la version de T }
            If IsVirtualM(M) And (M^.VSlot >= 0) And (M^.VSlot < Ty^[T]^.NVT) And (Ty^[T]^.Kind = TY_CLASS) Then
              M := Ty^[T]^.VT^[M^.VSlot];
            ImplFor := M;
            Exit;
          End;
        End;
        M := M^.Next;
      End;
    End;
    If (Ty^[B]^.Base = B) Or (Ty^[B]^.Base = 0) Then Break;
    B := Ty^[B]^.Base; Inc(K);
  End;
  { methode par defaut de l'interface }
  If IM^.Body <> Nil Then ImplFor := IM;
End;

{ fonctions des tables d'un type utilise comme objet }
Procedure ResolveVT(T : LongInt; Report : Boolean);
Var P : PType; I, K, N, J : LongInt; IM, M : PMember; It : LongInt; D : PNode;
Begin
  P := Ty^[T];
  P^.VTDone := True;
  If P^.Flags And TF_HASTP <> 0 Then Exit;
  EnsureType(T, 6);
  If P^.Kind = TY_IFACE Then Exit;
  If P^.NVT > 0 Then
  Begin
    GetMem(P^.VTF, P^.NVT * 4);
    For I := 0 To P^.NVT - 1 Do P^.VTF^[I] := SlotFunc(T, P^.VT^[I]);
  End;
  N := 0;
  For K := 0 To P^.NIf - 1 Do
  Begin
    EnsureType(P^.Ifs^[K], 6);
    N := N + Ty^[P^.Ifs^[K]]^.NIMeth;
  End;
  If N > 0 Then GetMem(P^.IMap, N * 4);
  J := 0;
  For K := 0 To P^.NIf - 1 Do
  Begin
    It := P^.Ifs^[K];
    IM := Ty^[It]^.Mem;
    While IM <> Nil Do
    Begin
      If (IM^.Kind = MK_METHOD) And (IM^.Flags And MF_STATIC = 0) And (IM^.ISlot >= 0) Then
      Begin
        M := ImplFor(T, IM);
        If M = Nil Then
        Begin
          P^.IMap^[J + IM^.ISlot] := 0;
          If Report And (P^.Decl <> Nil) And (P^.Flags And TF_ABSTRACT = 0) Then
          Begin
            D := P^.Decl;
            ErrorAt(D^.Ln, D^.Cl, 535, '''' + TypeName(T) + ''' n''impl' + #130 + 'mente pas le membre d''interface ''' +
              TypeName(It) + '.' + NameOf(IM^.Name) + '''');
          End;
        End
        Else P^.IMap^[J + IM^.ISlot] := SlotFunc(T, M);
      End;
      IM := IM^.Next;
    End;
    J := J + Ty^[It]^.NIMeth;
  End;
End;

{ ---------------- boucle de compilation ---------------- }

Procedure CompileAll;
Var T, I : LongInt; Changed : Boolean; M : PMember;
Begin
  Ty^[TString]^.NeedVT := True;
  If TException > 0 Then Ty^[TException]^.NeedVT := True;
  { toutes les methodes des types du programme (pour signaler toutes les erreurs) }
  For T := 1 To TyCnt Do
  Begin
    If (Ty^[T]^.Flags And (TF_LIB Or TF_HASTP Or TF_GENDEF) <> 0) Or (Ty^[T]^.Decl = Nil) Then Continue;
    If Not (Ty^[T]^.Kind In [TY_CLASS, TY_STRUCT, TY_IFACE, TY_ENUM, TY_DELEGATE]) Then Continue;
    If Ty^[T]^.Flags And TF_DISPLAY <> 0 Then Continue;
    EnsureType(T, 6);
    If Ty^[T]^.Kind <> TY_IFACE Then ResolveVT(T, True);
    M := Ty^[T]^.Mem;
    While M <> Nil Do
    Begin
      If (M^.Kind In [MK_METHOD, MK_CTOR]) And (M^.NTP = 0) And (M^.Name <> N_CCTOR) And (M^.Intr <= 0) And (M^.Dll = 0) And
         ((M^.Body <> Nil) Or M^.AutoProp Or (M^.Kind = MK_CTOR)) And (Ty^[T]^.Kind <> TY_DELEGATE) Then
        FuncFor(M, 0, Nil);
      M := M^.Next;
    End;
    NeedCctor(T);
  End;
  Repeat
    While (WorkPos < FnCnt) And Not ErrLimitHit Do
    Begin
      Inc(WorkPos);
      CompileFunc(WorkPos);
      { 50 a 79 % : fonctions compilees sur fonctions connues (la file grandit) }
      If (WorkPos And 15) = 0 Then PrgSet(4, 50 + WorkPos * 29 Div (FnCnt + 1));
    End;
    Changed := False;
    For T := 1 To TyCnt Do
      If Ty^[T]^.NeedVT And Not Ty^[T]^.VTDone Then
      Begin
        ResolveVT(T, False);
        Changed := True;
      End;
    { constructeurs de type demandes }
    For T := 1 To TyCnt Do
      If (Ty^[T]^.CCFunc > 0) And Not Fn^[Ty^[T]^.CCFunc]^.Done And (Ty^[T]^.CCFunc <= WorkPos) Then
        Changed := True;
  Until Not Changed And (WorkPos >= FnCnt) Or ErrLimitHit;
End;
{ ==================================================================== }
{ Partie 9 - Generateur de code 80386 (IR -> code machine)             }
{ ==================================================================== }
{ La pile d'evaluation de l'IR est la pile du processeur : chaque      }
{ valeur de 32 bits est un mot empile, une valeur de 64 bits (long,    }
{ double) deux mots (poids faible a l'adresse basse), une structure    }
{ sa taille arrondie a 4. Les float sont des double sur la pile.       }
{ EAX, ECX, EDX, EBX, ESI, EDI sont libres entre deux instructions IR. }
{ Les routines d'execution (allocation, levee d'exception, recherche   }
{ d'interface, arithmetique 64 bits) sont des fonctions FK_RT ecrites  }
{ ici en code machine ; les exceptions du systeme (null, indice,       }
{ division par zero, debordement, conversion) appellent des methodes   }
{ C# de __Rt (ThrowNull...) qui creent l'objet et le levent.           }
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
  CallFn(FuncFor(FindRtMethod(Nm), 0, Nil));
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
    INX_STRALLOC :
      Begin
        PopR(R_ECX); PushR(R_ECX);
        CB($8D); CB($4C); CB($09); CB(10);          { lea ecx, [ecx+ecx+10] }
        CallRt(RT_ALLOC);
        PopR(R_ECX);
        MovMR(R_EAX, 4, R_ECX);
        CB($C7); CB($00); AddFix(False, CodeB.Len, FX_VT, TString); CD(0);   { mov dword [eax], vt }
        PushR(R_EAX);
      End;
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
    INX_TIOF : Begin PopR(R_EAX); MovRM(R_EAX, R_EAX, 0); PushM(R_EAX, 0); End;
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
    INX_STRCHAR :
      Begin
        PopR(R_ECX); PopR(R_EAX);
        NullChkR(R_EAX);
        AluRM(7, R_ECX, R_EAX, 4);
        ThrowIfNot(X_B, 'ThrowIndex');
        CB($0F); CB($B7); CB($44); CB($48); CB(8);   { movzx eax, word [eax+ecx*2+8] }
        PushR(R_EAX);
      End;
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
    IR_PUSHVT : PushFix(FX_VT, I.A, 0);
    IR_PUSHTI : PushFix(FX_TI, I.A, 0);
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
    IR_BIN : GenBin(I.A, I.B, I.C);
    IR_UN : GenUn(I.A, I.B, I.C);
    IR_CMP : CmpValue(I.A, I.B);
    IR_CONV : GenConvX(I.A, I.B, I.C);
    IR_BOOLNOT : AluMI(6, R_ESP, 0, 1);
    IR_CALL : Begin CallFn(I.A); PushResult(I.B); End;
    IR_CALLV :
      Begin
        MovRM(R_EAX, R_ESP, I.D);
        NullChkR(R_EAX);
        MovRM(R_EAX, R_EAX, 0);
        OpM($FF, 2, R_EAX, 4 + 4 * I.A);
        PushResult(I.B);
      End;
    IR_CALLI :
      Begin
        MovRM(R_EAX, R_ESP, I.D);
        NullChkR(R_EAX);
        PushFix(FX_TI, I.A, 0);
        PushR(R_EAX);
        CallRt(RT_IFLOOKUP);
        OpM($FF, 2, R_EAX, 4 * I.B);
        PushResult(I.C);
      End;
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
    IR_ELEMA :
      Begin
        PopR(R_ECX); PopR(R_EAX);
        If I.B = 1 Then
        Begin
          NullChkR(R_EAX);
          AluRM(7, R_ECX, R_EAX, 4);
          ThrowIfNot(X_B, 'ThrowIndex');
        End;
        Case I.A Of
          1 : Begin CB($8D); CB($44); CB($08); CB(8); End;     { lea eax, [eax+ecx+8] }
          2 : Begin CB($8D); CB($44); CB($48); CB(8); End;
          4 : Begin CB($8D); CB($44); CB($88); CB(8); End;
          8 : Begin CB($8D); CB($44); CB($C8); CB(8); End;
        Else
          CB($69); CB($C9); CD(I.A);                          { imul ecx, ecx, n }
          CB($8D); CB($44); CB($08); CB(8);
        End;
        PushR(R_EAX);
      End;
    IR_ARRLEN : Begin PopR(R_EAX); NullChkR(R_EAX); PushM(R_EAX, 4); End;
    IR_NEWOBJ :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        MovRI(R_ECX, Ty^[I.A]^.Size);
        CallRt(RT_ALLOC);
        CB($C7); CB($00); AddFix(False, CodeB.Len, FX_VT, I.A); CD(0);
        PushR(R_EAX);
      End;
    IR_NEWARR :
      Begin
        Ty^[I.A]^.NeedVT := True;
        PopR(R_ECX);
        TestRR(R_ECX, R_ECX);
        ThrowIfNot(X_NS, 'ThrowOverflow');
        PushR(R_ECX);
        If I.B <> 1 Then Begin CB($69); CB($C9); CD(I.B); End;
        AluRI(0, R_ECX, 8);
        CallRt(RT_ALLOC);
        PopR(R_ECX);
        MovMR(R_EAX, 4, R_ECX);
        CB($C7); CB($00); AddFix(False, CodeB.Len, FX_VT, I.A); CD(0);
        PushR(R_EAX);
      End;
    IR_NEWARRM :
      Begin
        Ty^[I.A]^.NeedVT := True;
        N := I.C;
        MovRI(R_EAX, 1);
        For K := 0 To N - 1 Do
        Begin
          MovRM(R_ECX, R_ESP, 4 * K);
          TestRR(R_ECX, R_ECX);
          ThrowIfNot(X_NS, 'ThrowOverflow');
          Op2M($AF, R_EAX, R_ESP, 4 * K);     { imul eax, [esp+4k] }
        End;
        PushR(R_EAX);
        MovRR(R_ECX, R_EAX);
        If I.B <> 1 Then Begin CB($69); CB($C9); CD(I.B); End;
        AluRI(0, R_ECX, 12 + 4 * N);
        CallRt(RT_ALLOC);
        PopR(R_ECX);
        MovMR(R_EAX, 4, R_ECX);
        CB($C7); CB($40); CB(8); CD(N);       { mov dword [eax+8], rang }
        For K := 0 To N - 1 Do
        Begin
          MovRM(R_ECX, R_ESP, 4 * (N - 1 - K));
          MovMR(R_EAX, 12 + 4 * K, R_ECX);
        End;
        AddEsp(4 * N);
        CB($C7); CB($00); AddFix(False, CodeB.Len, FX_VT, I.A); CD(0);
        PushR(R_EAX);
      End;
    IR_ELEMAM :
      Begin
        N := I.B;
        MovRM(R_EBX, R_ESP, 4 * N);
        NullChkR(R_EBX);
        OpRR($31, R_EAX, R_EAX);
        For K := 0 To N - 1 Do
        Begin
          MovRM(R_ECX, R_ESP, 4 * (N - 1 - K));
          AluRM(7, R_ECX, R_EBX, 12 + 4 * K);
          ThrowIfNot(X_B, 'ThrowIndex');
          Op2M($AF, R_EAX, R_EBX, 12 + 4 * K);
          AluRR(0, R_EAX, R_ECX);
        End;
        If I.A <> 1 Then Begin CB($69); CB($C0); CD(I.A); End;   { imul eax, eax, n }
        AluRR(0, R_EAX, R_EBX);
        AluRI(0, R_EAX, 12 + 4 * N);
        AddEsp(4 * (N + 1));
        PushR(R_EAX);
      End;
    IR_BOX :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        Sz := I.B;
        MovRI(R_ECX, 4 + Sz);
        CallRt(RT_ALLOC);
        CB($C7); CB($00); AddFix(False, CodeB.Len, FX_VT, I.A); CD(0);
        MovRR(R_EBX, R_EAX);
        If MemKind(I.A) = M_R4 Then
        Begin
          Fld8(R_ESP, 0); Fstp4(R_EBX, 4); AddEsp(8);
        End
        Else
        Begin
          CopyBlock(R_EBX, 4, R_ESP, 0, Sz);
          AddEsp(VSize(I.A));
        End;
        PushR(R_EBX);
      End;
    IR_UNBOXCHK :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        MovRM(R_EAX, R_ESP, 0);
        NullChkR(R_EAX);
        CB($81); CB($38); AddFix(False, CodeB.Len, FX_VT, I.A); CD(0);   { cmp dword [eax], vt }
        ThrowIfNot(X_E, 'ThrowCast');
      End;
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
    IR_GUARD :
      Begin
        If NeedCctor(I.A) Then
        Begin
          F := Ty^[I.A]^.CCFunc;
          CB($80); ModAbs(7, FX_BSS, 0, Ty^[I.A]^.CCFlag); CB(0);   { cmp byte [flag], 0 }
          CB($75); CB(5);
          CallFn(F);
        End;
      End;
    IR_ALLOCD :
      Begin
        MovRI(R_ECX, Ty^[I.A]^.Size);
        CallRt(RT_ALLOC);
        PushR(R_EAX);
      End;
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
    IR_NEWOBJ, IR_BOX, IR_PUSHVT, IR_PUSHTI, IR_UNBOXCHK, IR_GUARD, IR_ALLOCD, IR_NEWARR :
      S := S + TypeName(I.A);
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
{ Partie 9 bis - Generateur de code 8086 (cible DOS, MZ 16 bits)       }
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
Procedure VtStore(T : LongInt);
Begin
  OpX($C7, 0, SG_ES, BA_BX, 0); FixW(FXW_LO + FX_VT, T);
  OpX($C7, 0, SG_ES, BA_BX, 2); FixW(FXW_HI + FX_VT, T);
End;

Procedure CallFar(F : LongInt);
Begin
  CB($9A);
  AddFix(False, CodeB.Len, FX_FUNC, F);
  CD(0);
End;

Procedure CallRt86(Id : LongInt); Begin CallFar(RtFunc(Id)); End;
Procedure CallLib86(Const Nm : String); Begin CallFar(FuncFor(FindRtMethod(Nm), 0, Nil)); End;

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
    INX_STRALLOC :
      Begin
        Pop32(A_AX, A_DX);
        Push32(A_AX, A_DX);
        Shl1(A_AX); CB($D1); CB($D2);            { rcl dx, 1 }
        AluI16(0, A_AX, 10); AluI16(2, A_DX, 0);
        CallRt86(RT_ALLOC);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        Pop32(A_AX, A_DX);
        OpX($89, A_AX, SG_ES, BA_BX, 4);
        OpX($89, A_DX, SG_ES, BA_BX, 6);
        VtStore(TString);
        CB($06); Psh(A_BX);                     { push es ; push bx }
      End;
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
    INX_TIOF :
      Begin
        Pp(A_BX); CB($07);
        OpX($C4, A_BX, SG_ES, BA_BX, 0);        { les bx, es:[bx] }
        PshM(SG_ES, BA_BX, 2); PshM(SG_ES, BA_BX, 0);
      End;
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
    INX_STRCHAR :
      Begin
        Pop32(A_CX, A_DX);
        Pp(A_BX); CB($07);
        NullChkES;
        Mov16(A_AX, A_CX); Mov16(A_SI, A_DX);
        OpX($2B, A_AX, SG_ES, BA_BX, 4); OpX($1B, A_SI, SG_ES, BA_BX, 6);
        ThrowIfNot86(X_B, 'ThrowIndex');
        Shl1(A_CX); Alu16(0, A_BX, A_CX);
        OpX($8B, A_AX, SG_ES, BA_BX, 8);
        Xor0(A_DX);
        Push32(A_AX, A_DX);
      End;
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
    IR_PUSHVT : PushFar(FX_VT, I.A);
    IR_PUSHTI : PushFar(FX_TI, I.A);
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
    IR_BIN : GenBin86(I.A, I.B, I.C);
    IR_UN : GenUn86(I.A, I.B, I.C);
    IR_CMP : CmpValue86(I.A, I.B);
    IR_CONV : GenConv86(I.A, I.B, I.C);
    IR_BOOLNOT : Begin SpSi; AluMI16(6, SG_SS, BA_SI, 0, 1); End;
    IR_CALL : Begin CallFar(I.A); PushResult86(I.B); End;
    IR_CALLV :
      Begin
        SpSi;
        OpS($C4, A_BX, I.D);                    { les bx, this }
        NullChkES;
        OpX($C4, A_BX, SG_ES, BA_BX, 0);        { table virtuelle }
        OpX($FF, 3, SG_ES, BA_BX, 4 + 4 * I.A); { call far es:[bx+...] }
        PushResult86(I.B);
      End;
    IR_CALLI :
      Begin
        SpSi;
        OpS($C4, A_BX, I.D);
        NullChkES;
        PushFar(FX_TI, I.A);
        CB($06); Psh(A_BX);
        CallRt86(RT_IFLOOKUP);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        OpX($FF, 3, SG_ES, BA_BX, 4 * I.B);
        PushResult86(I.C);
      End;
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
    IR_ELEMA :
      Begin
        Pop32(A_CX, A_DX);
        Pp(A_BX); CB($07);
        If I.B = 1 Then
        Begin
          NullChkES;
          Mov16(A_AX, A_CX); Mov16(A_SI, A_DX);
          OpX($2B, A_AX, SG_ES, BA_BX, 4); OpX($1B, A_SI, SG_ES, BA_BX, 6);
          ThrowIfNot86(X_B, 'ThrowIndex');
        End;
        Case I.A Of
          1 : ;
          2 : Shl1(A_CX);
          4 : Begin Shl1(A_CX); Shl1(A_CX); End;
          8 : Begin Shl1(A_CX); Shl1(A_CX); Shl1(A_CX); End;
        Else
          MovI16(A_AX, I.A);
          CB($F7); CB($E1);                     { mul cx }
          Mov16(A_CX, A_AX);
        End;
        Alu16(0, A_BX, A_CX);
        AluI16(0, A_BX, 8);
        CB($06); Psh(A_BX);
      End;
    IR_ARRLEN :
      Begin
        Pp(A_BX); CB($07);
        NullChkES;
        PshM(SG_ES, BA_BX, 6); PshM(SG_ES, BA_BX, 4);
      End;
    IR_NEWOBJ :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        MovI16(A_AX, Ty^[I.A]^.Size); MovI16(A_DX, 0);
        CallRt86(RT_ALLOC);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        VtStore(I.A);
        CB($06); Psh(A_BX);
      End;
    IR_NEWARR :
      Begin
        Ty^[I.A]^.NeedVT := True;
        Pop32(A_AX, A_DX);
        Test16(A_DX, A_DX);
        ThrowIfNot86(X_NS, 'ThrowOverflow');
        Push32(A_AX, A_DX);
        L1 := NewLabel;
        Test16(A_DX, A_DX);
        Jcc86(X_NE, L1);                        { plus de 65535 elements : trop grand }
        If I.B <> 1 Then Begin MovI16(A_CX, I.B); CB($F7); CB($E1); End;
        AluI16(0, A_AX, 8); AluI16(2, A_DX, 0);
        LabDef(L1);
        CallRt86(RT_ALLOC);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        Pop32(A_AX, A_DX);
        OpX($89, A_AX, SG_ES, BA_BX, 4);
        OpX($89, A_DX, SG_ES, BA_BX, 6);
        VtStore(I.A);
        CB($06); Psh(A_BX);
      End;
    IR_NEWARRM :
      Begin
        Ty^[I.A]^.NeedVT := True;
        N := I.C;
        MovI16(A_AX, 1);
        For K := 0 To N - 1 Do
        Begin
          SpSi;
          OpS($8B, A_DX, 4 * K + 2);
          Test16(A_DX, A_DX);
          ThrowIfNot86(X_NS, 'ThrowOverflow');
          Test16(A_DX, A_DX);
          ThrowIfNot86(X_E, 'ThrowTooBig');
          OpS($F7, 4, 4 * K);                   { mul word ss:[si+4k] }
          Test16(A_DX, A_DX);
          ThrowIfNot86(X_E, 'ThrowTooBig');
        End;
        MovI16(A_DX, 0);
        Push32(A_AX, A_DX);
        If I.B <> 1 Then Begin MovI16(A_CX, I.B); CB($F7); CB($E1); End;
        AluI16(0, A_AX, 12 + 4 * N); AluI16(2, A_DX, 0);
        CallRt86(RT_ALLOC);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        Pop32(A_AX, A_DX);
        OpX($89, A_AX, SG_ES, BA_BX, 4);
        OpX($89, A_DX, SG_ES, BA_BX, 6);
        OpX($C7, 0, SG_ES, BA_BX, 8); CW(N);
        OpX($C7, 0, SG_ES, BA_BX, 10); CW(0);
        SpSi;
        For K := 0 To N - 1 Do
        Begin
          OpS($8B, A_AX, 4 * (N - 1 - K));
          OpX($89, A_AX, SG_ES, BA_BX, 12 + 4 * K);
          OpS($8B, A_AX, 4 * (N - 1 - K) + 2);
          OpX($89, A_AX, SG_ES, BA_BX, 14 + 4 * K);
        End;
        AddSp(4 * N);
        VtStore(I.A);
        CB($06); Psh(A_BX);
      End;
    IR_ELEMAM :
      Begin
        N := I.B;
        SpSi;
        OpS($C4, A_BX, 4 * N);
        NullChkES;
        Xor0(A_AX);
        For K := 0 To N - 1 Do
        Begin
          OpS($8B, A_CX, 4 * (N - 1 - K));
          OpS($8B, A_DX, 4 * (N - 1 - K) + 2);
          Test16(A_DX, A_DX);
          ThrowIfNot86(X_E, 'ThrowIndex');
          OpX($3B, A_CX, SG_ES, BA_BX, 12 + 4 * K);
          ThrowIfNot86(X_B, 'ThrowIndex');
          OpX($F7, 4, SG_ES, BA_BX, 12 + 4 * K);   { mul word es:[bx+dim] }
          Alu16(0, A_AX, A_CX);
        End;
        If I.A <> 1 Then Begin MovI16(A_CX, I.A); CB($F7); CB($E1); End;
        AluI16(0, A_AX, 12 + 4 * N);
        Alu16(0, A_BX, A_AX);
        AddSp(4 * (N + 1));
        CB($06); Psh(A_BX);
      End;
    IR_BOX :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        Sz := I.B;
        MovI16(A_AX, 4 + Sz); MovI16(A_DX, 0);
        CallRt86(RT_ALLOC);
        MovSegR(SG_ES, A_DX); Mov16(A_BX, A_AX);
        VtStore(I.A);
        SpSi;
        If MemKind(I.A) = M_R4 Then
        Begin
          FOpM($DD, 0, SG_SS, BA_SI, 0);
          FOpM($D9, 3, SG_ES, BA_BX, 4);
          FWt;
          AddSp(8);
        End
        Else
        Begin
          Copy86(SG_SS, BA_SI, 0, SG_ES, BA_BX, 4, Sz);
          AddSp(VSize(I.A));
        End;
        CB($06); Psh(A_BX);
      End;
    IR_UNBOXCHK :
      Begin
        EnsureType(I.A, 6);
        Ty^[I.A]^.NeedVT := True;
        SpSi;
        OpS($C4, A_BX, 0);
        NullChkES;
        OpX($81, 7, SG_ES, BA_BX, 0); FixW(FXW_LO + FX_VT, I.A);   { 5 octets }
        CB($75); CB(8);
        OpX($81, 7, SG_ES, BA_BX, 2); FixW(FXW_HI + FX_VT, I.A);   { 6 octets }
        CB($74); CB(5);
        CallLib86('ThrowCast');
      End;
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
    IR_GUARD :
      If NeedCctor(I.A) Then
      Begin
        F := Ty^[I.A]^.CCFunc;
        OpZ($80, 7, Ty^[I.A]^.CCFlag); CB(0);  { cmp byte [flag], 0 }
        CB($75); CB(5);
        CallFar(F);
      End;
    IR_ALLOCD :
      Begin
        MovI16(A_AX, Ty^[I.A]^.Size); MovI16(A_DX, 0);
        CallRt86(RT_ALLOC);
        Push32(A_AX, A_DX);
      End;
    IR_CALLIMP : ErrorNoPos(9021, 'DllImport n''existe pas sous MS-DOS (cible /platform:dos)');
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
    FK_STATICTHUNK :
      Begin
        Pop32(A_AX, A_DX);                        { retour long }
        If P^.RetBuf Then Pop32(A_CX, A_BX);
        Pp(A_SI); Pp(A_SI);                       { this }
        If P^.RetBuf Then Push32(A_CX, A_BX);
        Push32(A_AX, A_DX);
        CB($EA); AddFix(False, CodeB.Len, FX_FUNC, P^.Target); CD(0);
      End;
    FK_UNBOX :
      Begin
        SpSi;
        If P^.RetBuf Then AluMI16(0, SG_SS, BA_SI, 8, 4) Else AluMI16(0, SG_SS, BA_SI, 4, 4);
        CB($EA); AddFix(False, CodeB.Len, FX_FUNC, P^.Target); CD(0);
      End;
  Else
    If P^.Frame > 60000 Then ErrorNoPos(9022, 'Variables locales trop grandes pour MS-DOS dans ' + P^.Name);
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
    ErrorNoPos(9022, 'Fonction trop grande pour MS-DOS (64 Ko au plus) : ' + P^.Name);
  IRCnt := 0;
End;
{ ==================================================================== }
{ Partie 9 ter - Traduction d'une fonction (80386 ou 8086)             }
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
    FK_STATICTHUNK :
      Begin
        PopR(R_EAX);
        If P^.RetBuf Then PopR(R_EDX);
        PopR(R_ECX);
        If P^.RetBuf Then PushR(R_EDX);
        PushR(R_EAX);
        CB($E9); AddFix(False, CodeB.Len, FX_REL32, P^.Target); CD(0);
      End;
    FK_UNBOX :
      Begin
        If P^.RetBuf Then AluMI(0, R_ESP, 8, 4) Else AluMI(0, R_ESP, 4, 4);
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
{ Partie 10 - Tables des types, edition des liens, fichiers LX et PE   }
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

Procedure ReqTI(T : LongInt);
Var I : LongInt;
Begin
  If (T <= 0) Or (T > TyCnt) Then Exit;
  If T >= TIReqCap Then
  Begin
    I := TIReqCap;
    Grow(Pointer(TIReq), TIReqCap, T + 64, 4);
    While I < TIReqCap Do Begin TIReq^[I] := 0; Inc(I); End;
  End;
  If TIReq^[T] = 0 Then TIReq^[T] := 1;
End;

{ reference a un objet chaine deja place dans DataB }
Procedure DataObjRef(O : LongInt);
Begin
  AddFix(True, DataB.Len, FX_DATA, 0);
  BufD(DataB, O);
End;

{ attention : StrObjectOf peut ajouter l'objet chaine a DataB ; dans une
  table contigue, creer les chaines avant (DataObjRef) }
Procedure DataStrRef(Const S : String);
Var O : LongInt;
Begin
  O := StrObjectOf(S);
  DataObjRef(O);
End;

{ une table d'informations de type (et la table virtuelle si l'objet existe) }
Procedure EmitTI(T : LongInt);
Var P : PType; Fl, I, K, J, It, NMap, MapOfs, Ofs, Cnt : LongInt; Tabs : Array[0..255] Of LongInt;
    M : PMember; C : TConst; NamesOfs, SFull, SShort : LongInt;
Begin
  P := Ty^[T];
  EnsureType(T, 6);
  { tables des interfaces }
  MapOfs := 0;
  If P^.VTDone And (P^.IMap <> Nil) And (P^.NIf > 0) Then
  Begin
    J := 0;
    For K := 0 To P^.NIf - 1 Do
    Begin
      If K > 255 Then Break;
      It := P^.Ifs^[K];
      BufAlign(DataB, 4);
      Tabs[K] := DataB.Len;
      For I := 0 To Ty^[It]^.NIMeth - 1 Do
        If P^.IMap^[J + I] > 0 Then DataRef(FX_FUNC, P^.IMap^[J + I]) Else BufD(DataB, 0);
      If Ty^[It]^.NIMeth = 0 Then BufD(DataB, 0);
      J := J + Ty^[It]^.NIMeth;
    End;
    BufAlign(DataB, 4);
    MapOfs := DataB.Len;
    For K := 0 To P^.NIf - 1 Do
    Begin
      If K > 255 Then Break;
      DataRef(FX_TI, P^.Ifs^[K]);
      AddFix(True, DataB.Len, FX_DATA, 0); BufD(DataB, Tabs[K]);
    End;
    BufD(DataB, 0); BufD(DataB, 0);
  End;
  { noms d'une enumeration }
  NamesOfs := 0;
  If P^.Kind = TY_ENUM Then
  Begin
    Cnt := 0;
    M := P^.Mem;
    While M <> Nil Do
    Begin
      If M^.Kind = MK_CONST Then Begin Inc(Cnt); Ofs := StrObjectOf(NameOf(M^.Name)); End;
      M := M^.Next;
    End;
    BufAlign(DataB, 4);
    NamesOfs := DataB.Len;
    BufD(DataB, Cnt);
    M := P^.Mem;
    While M <> Nil Do
    Begin
      If M^.Kind = MK_CONST Then
      Begin
        DataObjRef(StrObjectOf(NameOf(M^.Name)));
        FillChar(C, SizeOf(C), 0);
        If ConstOfMember(M, C) And (C.K = CK_INT) Then
        Begin
          BufD(DataB, LongInt(C.I And $FFFFFFFF));
          BufD(DataB, LongInt(C.I Shr 32));
        End
        Else Begin BufD(DataB, 0); BufD(DataB, 0); End;
      End;
      M := M^.Next;
    End;
  End;
  { table virtuelle }
  If P^.NeedVT And (P^.Kind <> TY_IFACE) Then
  Begin
    If Not P^.VTDone Then ResolveVT(T, False);
    BufAlign(DataB, 4);
    P^.VTData := DataB.Len;
    DataRef(FX_TI, T);
    For I := 0 To P^.NVT - 1 Do
      If (P^.VTF <> Nil) And (P^.VTF^[I] > 0) Then DataRef(FX_FUNC, P^.VTF^[I]) Else BufD(DataB, 0);
  End;
  { informations (chaines creees avant : la table est contigue) }
  SFull := StrObjectOf(TypeFullName(T, True));
  SShort := StrObjectOf(TypeFullName(T, False));
  BufAlign(DataB, 4);
  P^.TIData := DataB.Len;
  If (P^.Base > 0) And (P^.Base <> T) And (P^.Kind <> TY_IFACE) Then DataRef(FX_TI, P^.Base) Else BufD(DataB, 0);
  DataObjRef(SFull);
  If IsValueType(T) Then BufD(DataB, TypeSize(T)) Else BufD(DataB, P^.Size);
  Fl := 0;
  If IsValueType(T) Then Fl := Fl Or 1;
  If P^.Kind = TY_ARRAY Then Fl := Fl Or 2;
  If P^.Kind = TY_IFACE Then Fl := Fl Or 4;
  If P^.Kind = TY_ENUM Then Fl := Fl Or 8;
  If P^.Kind = TY_DELEGATE Then Fl := Fl Or 16;
  If T = TString Then Fl := Fl Or 32;
  If IsNullableT(T) Then Fl := Fl Or 64;
  If P^.Flags And TF_FLAGS <> 0 Then Fl := Fl Or 128;
  BufD(DataB, Fl);
  If MapOfs > 0 Then Begin AddFix(True, DataB.Len, FX_DATA, 0); BufD(DataB, MapOfs); End Else BufD(DataB, 0);
  If (P^.Kind = TY_ARRAY) Or (P^.Kind = TY_ENUM) Then DataRef(FX_TI, P^.Elem)
  Else If IsNullableT(T) Then DataRef(FX_TI, NullableArg(T))
  Else BufD(DataB, 0);
  If P^.Kind = TY_ARRAY Then BufD(DataB, TypeSize(P^.Elem)) Else BufD(DataB, 0);
  If NamesOfs > 0 Then Begin AddFix(True, DataB.Len, FX_DATA, 0); BufD(DataB, NamesOfs); End Else BufD(DataB, 0);
  If P^.VTData >= 0 Then DataRef(FX_VT, T) Else BufD(DataB, 0);
  DataObjRef(SShort);
  BufD(DataB, P^.Rank);
  BufD(DataB, T);
End;

{ toutes les tables demandees par les corrections (jusqu'au point fixe) }
Procedure EmitTypeTables;
Var I, T : LongInt; Again : Boolean;
Begin
  FixScan := 0;
  Repeat
    Again := False;
    While FixScan < FixCnt Do
    Begin
      If ((Fix^[FixScan].Kind And 31) = FX_VT) Or ((Fix^[FixScan].Kind And 31) = FX_TI) Then
      Begin
        T := Fix^[FixScan].Target;
        ReqTI(T);
        If (Fix^[FixScan].Kind And 31) = FX_VT Then Ty^[T]^.NeedVT := True;
      End;
      Inc(FixScan);
    End;
    For T := 1 To TyCnt Do
      If Ty^[T]^.NeedVT Then ReqTI(T);
    For T := 1 To TIReqCap - 1 Do
      If (T <= TyCnt) And (TIReq^[T] = 1) Then
      Begin
        TIReq^[T] := 2;
        EmitTI(T);
        Again := True;
      End;
  Until Not Again And (FixScan >= FixCnt);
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
    FX_VT :
      Begin
        If Ty^[T]^.VTData < 0 Then Fatal('table virtuelle absente : ' + TypeName(T));
        FixTarget := DataVA + Ty^[T]^.VTData + Stored;
      End;
    FX_TI :
      Begin
        If Ty^[T]^.TIData < 0 Then Fatal('informations de type absentes : ' + TypeName(T));
        FixTarget := DataVA + Ty^[T]^.TIData + Stored;
      End;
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('CSC: importations absentes d''OS/2 :' + NoLx);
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
    FX_DATA, FX_VT, FX_TI :
      Begin
        Lin := MzDataOfs + Stored;
        If Kind = FX_VT Then
        Begin
          If Ty^[T]^.VTData < 0 Then Fatal('table virtuelle absente : ' + TypeName(T));
          Lin := Lin + Ty^[T]^.VTData;
        End
        Else If Kind = FX_TI Then
        Begin
          If Ty^[T]^.TIData < 0 Then Fatal('informations de type absentes : ' + TypeName(T));
          Lin := Lin + Ty^[T]^.TIData;
        End;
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
    ErrorNoPos(9023, 'Trop de variables statiques pour MS-DOS : ' + IStr(BssSize) + ' octets (64 Ko au plus)');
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
    ErrorNoPos(9024, 'Programme trop gros pour MS-DOS : ' + IStr(HeapSeg * 16) + ' octets sans le tas (576 Ko au plus)');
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
    ErrorNoPos(9024, 'Programme trop gros pour MS-DOS : ' + IStr(MzRelCnt) + ' relocations (65535 au plus)');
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
{ Partie 50 - Bibliotheque integree, ecrite en C#                      }
{ ==================================================================== }
{ Compilee avec chaque programme (seules les methodes atteintes        }
{ produisent du code). Source : lib.cs du compilateur, 7340 lignes,      }
{ en morceaux de 240 caracteres au plus (lignes separees par #10).     }

Const
  ZLIB_COUNT = 1342;
  ZLIB_LINES : Array[1..ZLIB_COUNT] Of String[240] = (
    #10#10#10#10#10#10'namespace System'#10'{'#10'public class Object'#10'{'#10'public Object() { }'#10'public virtual string ToString() { return GetType().FullName; }'#10'public virtual bool Equals(object obj) { return __Rt.AddrOf(this) == __Rt.AddrOf(obj); }'#10,
    'public virtual int GetHashCode() { return __Rt.AddrOf(this) >> 3; }'#10'public Type GetType() { return __Rt.TypeFromTI(__Rt.TIOf(this)); }'#10'public static bool ReferenceEquals(object a, object b) { return __Rt.AddrOf(a) == __Rt.AddrOf(b); }'#10,
    'public static bool Equals(object a, object b) { return __Rt.EqObj(a, b); }'#10#10'public virtual bool __PrintMembers(object sb) { return false; }'#10'public virtual bool __RecEq(object o) { return true; }'#10'public virtual int __RecHash() { return 0; }'#10,
    'protected object MemberwiseClone()'#10'{'#10'int ti = __Rt.TIOf(this);'#10'int n = __Rt.Peek(ti + 8);'#10'int p = __Rt.Alloc(n);'#10'__Rt.MemMove(p, __Rt.AddrOf(this), n);'#10'return __Rt.ObjAt<object>(p);'#10'}'#10'}'#10#10'public abstract class ValueType'#10'{'#10,
    'public override string ToString() { return GetType().FullName; }'#10'public override bool Equals(object obj)'#10'{'#10'if (obj == null) return false;'#10'int ti = __Rt.TIOf(this);'#10'if (ti != __Rt.TIOf(obj)) return false;'#10'int n = __Rt.Peek(ti + 8);'#10,
    'int a = __Rt.AddrOf(this) + 4, b = __Rt.AddrOf(obj) + 4;'#10'for (int i = 0; i < n; i++)'#10'if (__Rt.PeekB(a + i) != __Rt.PeekB(b + i)) return false;'#10'return true;'#10'}'#10'public override int GetHashCode()'#10'{'#10'int n = __Rt.Peek(__Rt.TIOf(this) + 8);'#10,
    'int a = __Rt.AddrOf(this) + 4, h = 0;'#10'for (int i = 0; i < n; i++) h = h * 31 + __Rt.PeekB(a + i);'#10'return h;'#10'}'#10'}'#10#10'public class Attribute { }'#10'public sealed class FlagsAttribute : Attribute { }'#10,
    'public sealed class ObsoleteAttribute : Attribute { public ObsoleteAttribute() { } public ObsoleteAttribute(string m) { } public ObsoleteAttribute(string m, bool e) { } }'#10'public sealed class SerializableAttribute : Attribute { }'#10,
    'public sealed class STAThreadAttribute : Attribute { }'#10#10'public interface IDisposable { void Dispose(); }'#10'public interface IFormatProvider { }'#10'public interface IFormattable { string ToString(string format, IFormatProvider formatProvider); }'#10,
    'public interface IComparable { int CompareTo(object obj); }'#10'public interface IComparable<T> { int CompareTo(T other); }'#10'public interface IEquatable<T> { bool Equals(T other); }'#10'public interface ICloneable { object Clone(); }'#10#10,
    'public delegate void Action();'#10'public delegate void Action<T>(T obj);'#10'public delegate void Action<T1, T2>(T1 arg1, T2 arg2);'#10'public delegate void Action<T1, T2, T3>(T1 arg1, T2 arg2, T3 arg3);'#10,
    'public delegate void Action<T1, T2, T3, T4>(T1 arg1, T2 arg2, T3 arg3, T4 arg4);'#10'public delegate TResult Func<TResult>();'#10'public delegate TResult Func<T, TResult>(T arg);'#10'public delegate TResult Func<T1, T2, TResult>(T1 arg1, T2 arg2);'#10,
    'public delegate TResult Func<T1, T2, T3, TResult>(T1 arg1, T2 arg2, T3 arg3);'#10'public delegate TResult Func<T1, T2, T3, T4, TResult>(T1 arg1, T2 arg2, T3 arg3, T4 arg4);'#10'public delegate bool Predicate<T>(T obj);'#10,
    'public delegate int Comparison<T>(T x, T y);'#10'public delegate TOutput Converter<TInput, TOutput>(TInput input);'#10'public delegate void EventHandler(object sender, EventArgs e);'#10,
    'public delegate void EventHandler<TEventArgs>(object sender, TEventArgs e);'#10#10'public class EventArgs'#10'{'#10'public static readonly EventArgs Empty = new EventArgs();'#10'public EventArgs() { }'#10'}'#10#10#10'public abstract class Delegate'#10'{'#10,
    'internal object _target;'#10'internal int _fn;'#10'internal Delegate _next;'#10'public object Target { get { return _target; } }'#10'internal Delegate CloneD()'#10'{'#10'int ti = __Rt.TIOf(this);'#10'int n = __Rt.Peek(ti + 8);'#10'int p = __Rt.Alloc(n);'#10,
    '__Rt.MemMove(p, __Rt.AddrOf(this), n);'#10'return __Rt.ObjAt<Delegate>(p);'#10'}'#10'public static Delegate Combine(Delegate a, Delegate b)'#10'{'#10'if (a == null) return b;'#10'if (b == null) return a;'#10'Delegate r = b.CloneD();'#10'r._next = Combine(a, b._next);'#10,
    'return r;'#10'}'#10'public static Delegate Remove(Delegate src, Delegate value)'#10'{'#10'if (src == null) return null;'#10'if (value == null) return src;'#10,
    'if (__Rt.AddrOf(src._target) == __Rt.AddrOf(value._target) && src._fn == value._fn && value._next == null)'#10'return src._next;'#10'if (src._next == null) return src;'#10'Delegate n = Remove(src._next, value);'#10,
    'if (__Rt.AddrOf(n) == __Rt.AddrOf(src._next)) return src;'#10'Delegate r = src.CloneD();'#10'r._next = n;'#10'return r;'#10'}'#10'public override bool Equals(object obj)'#10'{'#10'Delegate d = obj as Delegate;'#10'if (d == null) return false;'#10,
    'return __Rt.AddrOf(d._target) == __Rt.AddrOf(_target) && d._fn == _fn;'#10'}'#10'public override int GetHashCode() { return _fn; }'#10'public static bool operator ==(Delegate a, Delegate b)'#10'{'#10'if (__Rt.AddrOf(a) == 0) return __Rt.AddrOf(b) == 0;'#10,
    'return a.Equals(b);'#10'}'#10'public static bool operator !=(Delegate a, Delegate b) { return !(a == b); }'#10'}'#10'public abstract class MulticastDelegate : Delegate { }'#10#10'public struct Void { }'#10#10#10#10#10'public class Type'#10'{'#10'internal int _ti;'#10,
    'internal Type(int ti) { _ti = ti; }'#10'public string FullName { get { return __Rt.ObjAt<string>(__Rt.Peek(_ti + 4)); } }'#10'public string Name { get { return __Rt.ObjAt<string>(__Rt.Peek(_ti + 36)); } }'#10'public string Namespace'#10'{'#10'get'#10'{'#10,
    'string f = FullName;'#10'int i = f.LastIndexOf(''.'');'#10'return i < 0 ? "" : f.Substring(0, i);'#10'}'#10'}'#10'public Type BaseType { get { int b = __Rt.Peek(_ti); return b == 0 ? null : new Type(b); } }'#10,
    'public bool IsValueType { get { return (__Rt.Peek(_ti + 12) & 1) != 0; } }'#10'public bool IsArray { get { return (__Rt.Peek(_ti + 12) & 2) != 0; } }'#10'public bool IsInterface { get { return (__Rt.Peek(_ti + 12) & 4) != 0; } }'#10,
    'public bool IsEnum { get { return (__Rt.Peek(_ti + 12) & 8) != 0; } }'#10'public bool IsClass { get { return (__Rt.Peek(_ti + 12) & 7) == 0; } }'#10,
    'public Type GetElementType() { int e = __Rt.Peek(_ti + 20); return e == 0 || !IsArray ? null : new Type(e); }'#10'public int GetArrayRank() { return __Rt.Peek(_ti + 40); }'#10'public bool IsAssignableFrom(Type c)'#10'{'#10'if (c == null) return false;'#10,
    'for (int t = c._ti; t != 0; t = __Rt.Peek(t))'#10'{'#10'if (t == _ti) return true;'#10'int m = __Rt.Peek(t + 16);'#10'if (m != 0)'#10'for (; __Rt.Peek(m) != 0; m += 8) if (__Rt.Peek(m) == _ti) return true;'#10'}'#10'return false;'#10'}'#10,
    'public bool IsInstanceOfType(object o) { return o != null && __Rt.IsInst(o, _ti); }'#10'public override string ToString() { return FullName; }'#10'public override bool Equals(object obj) { Type t = obj as Type; return t != null && t._ti == _ti; }'#10,
    'public override int GetHashCode() { return _ti; }'#10'public static bool operator ==(Type a, Type b)'#10'{'#10'if (__Rt.AddrOf(a) == 0) return __Rt.AddrOf(b) == 0;'#10'if (__Rt.AddrOf(b) == 0) return false;'#10'return a._ti == b._ti;'#10'}'#10,
    'public static bool operator !=(Type a, Type b) { return !(a == b); }'#10'}'#10#10#10#10#10'public class Exception'#10'{'#10'internal string _message;'#10'internal Exception _inner;'#10'internal int _addr;'#10'public Exception() { }'#10,
    'public Exception(string message) { _message = message; }'#10'public Exception(string message, Exception innerException) { _message = message; _inner = innerException; }'#10,
    'public virtual string Message { get { return _message != null ? _message : DefaultMessage(); } }'#10'internal virtual string DefaultMessage() { return "Une exception de type ''" + GetType().FullName + "'' a \u00e9t\u00e9 lev\u00e9e."; }'#10,
    'public Exception InnerException { get { return _inner; } }'#10'public virtual string StackTrace { get { return _addr == 0 ? null : "   \u00e0 l''adresse " + __Rt.Hex(_addr, 8) + "h"; } }'#10,
    'public virtual string Source { get { return "programme"; } }'#10'public Exception GetBaseException() { Exception e = this; while (e._inner != null) e = e._inner; return e; }'#10'public override string ToString()'#10'{'#10'string s = GetType().FullName;'#10,
    'string m = Message;'#10'if (m != null && m.Length > 0) s = s + ": " + m;'#10'if (_inner != null) s = s + " ---> " + _inner.ToString();'#10'string st = StackTrace;'#10'if (st != null) s = s + Environment.NewLine + st;'#10'return s;'#10'}'#10'}'#10,
    'public class SystemException : Exception'#10'{'#10'public SystemException() { }'#10'public SystemException(string message) : base(message) { }'#10'public SystemException(string message, Exception inner) : base(message, inner) { }'#10'}'#10,
    'public class ApplicationException : Exception'#10'{'#10'public ApplicationException() { }'#10'public ApplicationException(string message) : base(message) { }'#10'public ApplicationException(string message, Exception inner) : base(message, inner) { }'#10'}'#10,
    'public class NullReferenceException : SystemException'#10'{'#10'public NullReferenceException() { }'#10'public NullReferenceException(string message) : base(message) { }'#10,
    'internal override string DefaultMessage() { return "La r\u00e9f\u00e9rence d''objet n''est pas d\u00e9finie \u00e0 une instance d''un objet."; }'#10'}'#10'public class IndexOutOfRangeException : SystemException'#10'{'#10'public IndexOutOfRangeException() { }'#10,
    'public IndexOutOfRangeException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "L''index se trouve en dehors des limites du tableau."; }'#10'}'#10'public class ArithmeticException : SystemException'#10'{'#10,
    'public ArithmeticException() { }'#10'public ArithmeticException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "Erreur arithm\u00e9tique."; }'#10'}'#10'public class DivideByZeroException : ArithmeticException'#10'{'#10,
    'public DivideByZeroException() { }'#10'public DivideByZeroException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "Tentative de division par z\u00e9ro."; }'#10'}'#10,
    'public class OverflowException : ArithmeticException'#10'{'#10'public OverflowException() { }'#10'public OverflowException(string message) : base(message) { }'#10,
    'internal override string DefaultMessage() { return "L''op\u00e9ration arithm\u00e9tique a provoqu\u00e9 un d\u00e9passement de capacit\u00e9."; }'#10'}'#10'public class InvalidCastException : SystemException'#10'{'#10'public InvalidCastException() { }'#10,
    'public InvalidCastException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "Le cast sp\u00e9cifi\u00e9 n''est pas valide."; }'#10'}'#10'public class FormatException : SystemException'#10'{'#10,
    'public FormatException() { }'#10'public FormatException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "Le format de la cha\u00eene d''entr\u00e9e est incorrect."; }'#10'}'#10,
    'public class ArgumentException : SystemException'#10'{'#10'internal string _param;'#10'public ArgumentException() { }'#10'public ArgumentException(string message) : base(message) { }'#10,
    'public ArgumentException(string message, string paramName) : base(message) { _param = paramName; }'#10'public ArgumentException(string message, Exception inner) : base(message, inner) { }'#10,
    'public virtual string ParamName { get { return _param; } }'#10'internal override string DefaultMessage() { return "La valeur est hors limites."; }'#10'public override string Message'#10'{'#10'get'#10'{'#10'string m = base.Message;'#10,
    'if (_param != null) m = m + " (Parameter ''" + _param + "'')";'#10'return m;'#10'}'#10'}'#10'}'#10'public class ArgumentNullException : ArgumentException'#10'{'#10'public ArgumentNullException() { }'#10,
    'public ArgumentNullException(string paramName) : base(null, paramName) { }'#10'public ArgumentNullException(string paramName, string message) : base(message, paramName) { }'#10,
    'internal override string DefaultMessage() { return "La valeur ne peut pas \u00eatre null."; }'#10'}'#10'public class ArgumentOutOfRangeException : ArgumentException'#10'{'#10'public ArgumentOutOfRangeException() { }'#10,
    'public ArgumentOutOfRangeException(string paramName) : base(null, paramName) { }'#10'public ArgumentOutOfRangeException(string paramName, string message) : base(message, paramName) { }'#10,
    'internal override string DefaultMessage() { return "L''argument sp\u00e9cifi\u00e9 n''\u00e9tait pas dans les limites de la plage des valeurs valides."; }'#10'}'#10'public class InvalidOperationException : SystemException'#10'{'#10,
    'public InvalidOperationException() { }'#10'public InvalidOperationException(string message) : base(message) { }'#10'public InvalidOperationException(string message, Exception inner) : base(message, inner) { }'#10,
    'internal override string DefaultMessage() { return "L''op\u00e9ration n''est pas valide en raison de l''\u00e9tat actuel de l''objet."; }'#10'}'#10'public class ObjectDisposedException : InvalidOperationException'#10'{'#10,
    'public ObjectDisposedException(string objectName) : base("Impossible d''acc\u00e9der \u00e0 un objet supprim\u00e9 (" + objectName + ").") { }'#10'}'#10'public class NotImplementedException : SystemException'#10'{'#10'public NotImplementedException() { }'#10,
    'public NotImplementedException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "La m\u00e9thode ou l''op\u00e9ration n''est pas impl\u00e9ment\u00e9e."; }'#10'}'#10,
    'public class NotSupportedException : SystemException'#10'{'#10'public NotSupportedException() { }'#10'public NotSupportedException(string message) : base(message) { }'#10,
    'internal override string DefaultMessage() { return "La m\u00e9thode sp\u00e9cifi\u00e9e n''est pas prise en charge."; }'#10'}'#10'public class OutOfMemoryException : SystemException'#10'{'#10'public OutOfMemoryException() { }'#10,
    'public OutOfMemoryException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "M\u00e9moire insuffisante pour continuer l''ex\u00e9cution du programme."; }'#10'}'#10,
    'public class StackOverflowException : SystemException { }'#10'public class TimeoutException : SystemException'#10'{'#10'public TimeoutException() { }'#10'public TimeoutException(string message) : base(message) { }'#10'}'#10,
    'public class PlatformNotSupportedException : NotSupportedException'#10'{'#10'public PlatformNotSupportedException() { }'#10'public PlatformNotSupportedException(string message) : base(message) { }'#10'}'#10'public class RankException : SystemException'#10'{'#10,
    'public RankException() { }'#10'public RankException(string message) : base(message) { }'#10'}'#10'public class ArrayTypeMismatchException : SystemException'#10'{'#10'public ArrayTypeMismatchException() { }'#10,
    'public ArrayTypeMismatchException(string message) : base(message) { }'#10'}'#10'}'#10#10'namespace System.Collections.Generic'#10'{'#10'public class KeyNotFoundException : SystemException'#10'{'#10'public KeyNotFoundException() { }'#10,
    'public KeyNotFoundException(string message) : base(message) { }'#10'internal override string DefaultMessage() { return "La cl\u00e9 donn\u00e9e est absente du dictionnaire."; }'#10'}'#10'}'#10#10'namespace System.IO'#10'{'#10,
    'public class IOException : SystemException'#10'{'#10'public IOException() { }'#10'public IOException(string message) : base(message) { }'#10'public IOException(string message, Exception inner) : base(message, inner) { }'#10,
    'internal override string DefaultMessage() { return "Erreur d''entr\u00e9e/sortie."; }'#10'}'#10'public class FileNotFoundException : IOException'#10'{'#10'internal string _file;'#10'public FileNotFoundException() { }'#10,
    'public FileNotFoundException(string message) : base(message) { }'#10'public FileNotFoundException(string message, string fileName) : base(message) { _file = fileName; }'#10'public string FileName { get { return _file; } }'#10,
    'internal override string DefaultMessage() { return "Impossible de trouver le fichier sp\u00e9cifi\u00e9."; }'#10'}'#10'public class DirectoryNotFoundException : IOException'#10'{'#10'public DirectoryNotFoundException() { }'#10,
    'public DirectoryNotFoundException(string message) : base(message) { }'#10'}'#10'public class EndOfStreamException : IOException'#10'{'#10'public EndOfStreamException() { }'#10'public EndOfStreamException(string message) : base(message) { }'#10'}'#10'}'#10#10#10#10#10,
    'namespace System'#10'{'#10'internal static class __Rt'#10'{'#10#10'internal static extern int Peek(int a);'#10'internal static extern void Poke(int a, int v);'#10'internal static extern int PeekW(int a);'#10'internal static extern void PokeW(int a, int v);'#10,
    'internal static extern int PeekB(int a);'#10'internal static extern void PokeB(int a, int v);'#10'internal static extern int AddrOf(object o);'#10'internal static extern T ObjAt<T>(int a);'#10'internal static extern void MemMove(int dst, int src, int n);'#10,
    'internal static extern int Alloc(int n);'#10'internal static extern void ThrowRaw(object e);'#10'internal static extern string StrAlloc(int n);'#10'internal static extern int GetEbp();'#10'internal static extern int StartupInfo(int k);'#10,
    'internal static extern double Sqrt(double x);'#10'#if ZCS_DOS || ZCS_SOFTMATH'#10#10'internal static double Sin(double x) { return __M87.Sin(x); }'#10'internal static double Cos(double x) { return __M87.Cos(x); }'#10,
    'internal static double Tan(double x) { return __M87.Tan(x); }'#10'internal static double Atan(double x) { return __M87.Atan(x); }'#10'internal static double Atan2(double y, double x) { return __M87.Atan2(y, x); }'#10,
    'internal static double Exp(double x) { return __M87.Exp(x); }'#10'#else'#10'internal static extern double Sin(double x);'#10'internal static extern double Cos(double x);'#10'internal static extern double Tan(double x);'#10,
    'internal static extern double Atan(double x);'#10'internal static extern double Atan2(double y, double x);'#10'internal static extern double Exp(double x);'#10'#endif'#10'internal static extern double Log(double x);'#10,
    'internal static extern double Floor(double x);'#10'internal static extern double Ceiling(double x);'#10'internal static extern double RoundEven(double x);'#10'internal static extern double Truncate(double x);'#10,
    'internal static extern double FAbs(double x);'#10'internal static extern bool Eq<T>(T a, T b);'#10'internal static extern int Hash<T>(T a);'#10'internal static extern int Cmp<T>(T a, T b);'#10'internal static extern object BoxAny<T>(T a);'#10,
    'internal static extern T UnboxAny<T>(object o);'#10'internal static extern int SizeOf<T>();'#10'internal static extern bool IsValueType<T>();'#10'internal static extern long DoubleBits(double d);'#10'internal static extern double BitsDouble(long l);'#10,
    'internal static extern void MemSet(int dst, int v, int n);'#10'internal static extern int TypeHandle<T>();'#10'internal static extern int TIOf(object o);'#10'internal static extern int Hash8(long v);'#10'internal static extern int CmpI4(int a, int b);'#10,
    'internal static extern int CmpU4(uint a, uint b);'#10'internal static extern int CmpI8(long a, long b);'#10'internal static extern int CmpU8(ulong a, ulong b);'#10'internal static extern int CmpR8(double a, double b);'#10,
    'internal static extern int RetAddr();'#10'internal static extern char StrChar(string s, int i);'#10'internal static extern bool IsNaN(double d);'#10'internal static extern double Fmod(double x, double y);'#10,
    'internal static extern void SetHeap(int start, int end);'#10'internal static extern int StartupAddr(int k);'#10'internal static extern void CoSwitch(int save, int to);'#10'internal static extern long ScaleRound(double v, int k);'#10,
    'internal static extern double ScaleX(long m, int k);'#10'#if ZCS_DOS'#10'internal static extern void Intr(int no, int regs);'#10'#endif'#10#10'internal const int HeapChunk = 1048576;'#10'internal static string[] _args;'#10#10#10,
    'internal static void Init() { __Os.Init(); }'#10'internal static void Exit(int code)'#10'{'#10'Console.Flush();'#10'__Os.Exit(code);'#10'}'#10'internal static void MoreHeap(int size)'#10'{'#10'#if ZCS_DOS'#10#10,
    '__Os.WriteNoAlloc("Exception non g\u00e9r\u00e9e : System.OutOfMemoryException : m\u00e9moire insuffisante\r\n");'#10'__Os.Exit(1);'#10'#else'#10'int n = size + 64;'#10'if (n < HeapChunk) n = HeapChunk;'#10'int p = __Os.AllocMem(n);'#10'if (p == 0)'#10'{'#10,
    '__Os.WriteNoAlloc("Exception non g\u00e9r\u00e9e : System.OutOfMemoryException : m\u00e9moire insuffisante\r\n");'#10'__Os.Exit(1);'#10'}'#10'MemSet(p, 0, n);'#10'p = (p + 7) & ~7;'#10'SetHeap(p, p + n - 8);'#10'#endif'#10'}'#10#10,
    'internal static void ThrowTooBig() { Throw(new OutOfMemoryException("Objet trop grand pour MS-DOS (64 Ko au plus)")); }'#10'internal static void StackOverflow()'#10'{'#10'Console.Flush();'#10,
    '__Os.WriteNoAlloc("Exception non g\u00e9r\u00e9e : System.StackOverflowException : d\u00e9bordement de la pile\r\n");'#10'__Os.Exit(1);'#10'}'#10'internal static int MulOvf4(int a, int b)'#10'{'#10'long r = (long)a * b;'#10,
    'if (r < int.MinValue || r > int.MaxValue) ThrowOverflow();'#10'return (int)r;'#10'}'#10'internal static uint MulOvfU4(uint a, uint b)'#10'{'#10'ulong r = (ulong)a * b;'#10'if (r > 0xFFFFFFFFUL) ThrowOverflow();'#10'return (uint)r;'#10'}'#10,
    'internal static long MulOvf8(long a, long b)'#10'{'#10'if (a == 0 || b == 0) return 0;'#10'long r = a * b;'#10'if ((a == -1 && b == long.MinValue) || (b == -1 && a == long.MinValue) || r / b != a) ThrowOverflow();'#10'return r;'#10'}'#10#10,
    'internal static ulong UDivMod8(ulong a, ulong b, bool rem)'#10'{'#10'if (b == 0) ThrowDivZero();'#10'if ((a >> 32) == 0 && (b >> 32) == 0)'#10'{'#10'uint x = (uint)a, y = (uint)b;'#10'return rem ? x % y : x / y;'#10'}'#10'if (b > a) return rem ? a : 0UL;'#10,
    'ulong r = 0, q = 0;'#10'for (int i = 0; i < 64; i++)'#10'{'#10'bool c = (long)r < 0;'#10'r = (r << 1) | (a >> 63);'#10'a <<= 1;'#10'q <<= 1;'#10'if (c || r >= b) { r -= b; q |= 1UL; }'#10'}'#10'return rem ? r : q;'#10'}'#10,
    'internal static ulong UDiv8(ulong a, ulong b) { return UDivMod8(a, b, false); }'#10'internal static ulong URem8(ulong a, ulong b) { return UDivMod8(a, b, true); }'#10'internal static long Div8(long a, long b)'#10'{'#10'if (b == -1) return -a;'#10,
    'ulong q = UDivMod8(a < 0 ? (ulong)(-a) : (ulong)a, b < 0 ? (ulong)(-b) : (ulong)b, false);'#10'return (a < 0) != (b < 0) ? -(long)q : (long)q;'#10'}'#10'internal static long Rem8(long a, long b)'#10'{'#10'if (b == -1) return 0;'#10,
    'ulong r = UDivMod8(a < 0 ? (ulong)(-a) : (ulong)a, b < 0 ? (ulong)(-b) : (ulong)b, true);'#10'return a < 0 ? -(long)r : (long)r;'#10'}'#10'internal static string[] GetArgs()'#10'{'#10'if (_args == null) _args = __Os.ParseArgs(false);'#10'return _args;'#10'}'#10#10#10,
    'internal static void Unhandled(Exception e)'#10'{'#10'Console.Flush();'#10'string m = e == null ? "" : e.Message;'#10'__Os.WriteErr("Exception non g\u00e9r\u00e9e : " + (e == null ? "System.Exception" : e.GetType().FullName) + " : " + m);'#10'__Os.Exit(1);'#10'}'#10,
    'internal static void Throw(Exception e)'#10'{'#10'if (AddrOf(e) == 0) e = new NullReferenceException();'#10'if (e._addr == 0) e._addr = RetAddr();'#10'ThrowRaw(e);'#10'}'#10'internal static void Rethrow(object e) { ThrowRaw(e); }'#10,
    'internal static void ThrowNull() { Throw(new NullReferenceException()); }'#10'internal static void ThrowIndex() { Throw(new IndexOutOfRangeException()); }'#10'internal static void ThrowDivZero() { Throw(new DivideByZeroException()); }'#10,
    'internal static void ThrowOverflow() { Throw(new OverflowException()); }'#10'internal static void ThrowCast() { Throw(new InvalidCastException()); }'#10,
    'internal static void ThrowSwitch() { Throw(new InvalidOperationException("Aucune branche de l''expression switch ne correspond \u00e0 la valeur.")); }'#10#10#10'internal static bool IsInst(object o, int ti)'#10'{'#10'if (AddrOf(o) == 0) return false;'#10,
    'int t = TIOf(o);'#10'if (t == ti) return true;'#10'if ((Peek(ti + 12) & 4) != 0)'#10'{'#10'for (; t != 0; t = Peek(t))'#10'{'#10'int m = Peek(t + 16);'#10'if (m != 0)'#10'for (; Peek(m) != 0; m += 8) if (Peek(m) == ti) return true;'#10'}'#10'return false;'#10'}'#10,
    'for (t = Peek(t); t != 0; t = Peek(t)) if (t == ti) return true;'#10#10'int f = Peek(TIOf(o) + 12);'#10'if ((f & 2) != 0 && (Peek(ti + 12) & 2) != 0 && Peek(ti + 40) == Peek(TIOf(o) + 40))'#10'{'#10'int e1 = Peek(TIOf(o) + 20), e2 = Peek(ti + 20);'#10,
    'if ((Peek(e1 + 12) & 1) == 0 && (Peek(e2 + 12) & 1) == 0)'#10'return new Type(e2).IsAssignableFrom(new Type(e1));'#10'}'#10'return false;'#10'}'#10'internal static object CastClass(object o, int ti)'#10'{'#10'if (AddrOf(o) == 0) return o;'#10'if (!IsInst(o, ti))'#10,
    'Throw(new InvalidCastException("Impossible d''effectuer un cast d''un objet de type ''" + o.GetType().FullName + "'' en type ''" + new Type(ti).FullName + "''."));'#10'return o;'#10'}'#10,
    'internal static object AsClass(object o, int ti) { return IsInst(o, ti) ? o : null; }'#10'internal static Type TypeFromTI(int ti) { return ti == 0 ? null : new Type(ti); }'#10#10#10'internal static string ToStr(object o)'#10'{'#10,
    'if (AddrOf(o) == 0) return "";'#10'string s = o.ToString();'#10'return AddrOf(s) == 0 ? "" : s;'#10'}'#10'internal static string FmtObj(object o, string f)'#10'{'#10'if (AddrOf(o) == 0) return "";'#10'IFormattable x = o as IFormattable;'#10,
    'if (x != null) return x.ToString(f, null);'#10'return o.ToString();'#10'}'#10'internal static string Concat2(string a, string b)'#10'{'#10'int na = AddrOf(a) == 0 ? 0 : a.Length;'#10'int nb = AddrOf(b) == 0 ? 0 : b.Length;'#10'if (nb == 0) return na == 0 ? "" : a;'#10,
    'if (na == 0) return b;'#10'string r = StrAlloc(na + nb);'#10'int p = AddrOf(r) + 8;'#10'MemMove(p, AddrOf(a) + 8, na * 2);'#10'MemMove(p + na * 2, AddrOf(b) + 8, nb * 2);'#10'return r;'#10'}'#10'internal static string Align(string s, int w)'#10'{'#10,
    'if (w > 0) return s.PadLeft(w);'#10'if (w < 0) return s.PadRight(-w);'#10'return s;'#10'}'#10'internal static bool StrEq(string a, string b)'#10'{'#10'int pa = AddrOf(a), pb = AddrOf(b);'#10'if (pa == pb) return true;'#10'if (pa == 0 || pb == 0) return false;'#10,
    'int n = Peek(pa + 4);'#10'if (n != Peek(pb + 4)) return false;'#10'pa += 8; pb += 8;'#10'int i = 0;'#10'for (; i + 1 < n; i += 2)'#10'if (Peek(pa + i * 2) != Peek(pb + i * 2)) return false;'#10'if (i < n && PeekW(pa + i * 2) != PeekW(pb + i * 2)) return false;'#10,
    'return true;'#10'}'#10'internal static int StrHash(string s)'#10'{'#10'int p = AddrOf(s);'#10'if (p == 0) return 0;'#10'int n = Peek(p + 4), h = 5381;'#10'p += 8;'#10'for (int i = 0; i < n; i++) h = h * 33 + PeekW(p + i * 2);'#10'return h;'#10'}'#10,
    'internal static int StrCmp(string a, string b)'#10'{'#10'int pa = AddrOf(a), pb = AddrOf(b);'#10'if (pa == pb) return 0;'#10'if (pa == 0) return -1;'#10'if (pb == 0) return 1;'#10'int na = Peek(pa + 4), nb = Peek(pb + 4);'#10'int n = na < nb ? na : nb;'#10,
    'for (int i = 0; i < n; i++)'#10'{'#10'int ca = PeekW(pa + 8 + i * 2), cb = PeekW(pb + 8 + i * 2);'#10'if (ca != cb) return ca < cb ? -1 : 1;'#10'}'#10'return na == nb ? 0 : (na < nb ? -1 : 1);'#10'}'#10'internal static bool EqObj(object a, object b)'#10'{'#10,
    'if (AddrOf(a) == AddrOf(b)) return true;'#10'if (AddrOf(a) == 0 || AddrOf(b) == 0) return false;'#10'return a.Equals(b);'#10'}'#10'internal static int HashObj(object a) { return AddrOf(a) == 0 ? 0 : a.GetHashCode(); }'#10,
    'internal static int CmpObj(object a, object b)'#10'{'#10'if (AddrOf(a) == 0) return AddrOf(b) == 0 ? 0 : -1;'#10'if (AddrOf(b) == 0) return 1;'#10'IComparable c = a as IComparable;'#10'if (c != null) return c.CompareTo(b);'#10,
    'Throw(new InvalidOperationException("Impossible de comparer deux \u00e9l\u00e9ments : ''" + a.GetType().FullName + "'' n''impl\u00e9mente pas IComparable."));'#10'return 0;'#10'}'#10'internal static string Hex(int v, int digits)'#10'{'#10'string s = "";'#10,
    'for (int i = 0; i < digits; i++)'#10'{'#10's = "0123456789ABCDEF"[v & 15] + s;'#10'v = v >> 4;'#10'}'#10'return s;'#10'}'#10#10#10'internal static System.Collections.Generic.IList<T> ArrView<T>(T[] a) { return new System.Collections.Generic.__ArrayView<T>(a); }'#10,
    'internal static System.Collections.Generic.List<T> NewList<T>() { return new System.Collections.Generic.List<T>(); }'#10,
    'internal static System.Collections.Generic.IEnumerator<T> ListEnum<T>(System.Collections.Generic.List<T> l) { return l.GetEnumerator(); }'#10#10,
    'internal static System.Collections.Generic.IEnumerable<T> MkIter<T>(Action body) { return new System.Collections.Generic.__Iter<T>(body); }'#10,
    'internal static System.Collections.Generic.IEnumerator<T> MkIterE<T>(Action body) { return new System.Collections.Generic.__Iter<T>(body); }'#10'internal static void IterYield<T>(T v)'#10'{'#10,
    'System.Collections.Generic.__Iter<T> it = (System.Collections.Generic.__Iter<T>)System.Collections.Generic.__IterBase.Cur;'#10'it._cur = v;'#10'it.Suspend();'#10'}'#10'}'#10'}'#10#10#10#10#10#10#10'#if ZCS_DOS || ZCS_SOFTMATH'#10'namespace System'#10'{'#10'internal static class __M87'#10'{'#10,
    'const double S1 = -1.66666666666666324348e-01, S2 = 8.33333333332248946124e-03,'#10'S3 = -1.98412698298579493134e-04, S4 = 2.75573137070700676789e-06,'#10'S5 = -2.50507602534068634195e-08, S6 = 1.58969099521155010221e-10;'#10,
    'const double C1 = 4.16666666666666019037e-02, C2 = -1.38888888888741095749e-03,'#10'C3 = 2.48015872894767294178e-05, C4 = -2.75573143513906633035e-07,'#10'C5 = 2.08757232129817482790e-09, C6 = -1.13596475577881948265e-11;'#10,
    'const double InvPio2 = 6.36619772367581382433e-01, Pio2_1 = 1.57079632673412561417e+00,'#10'Pio2_1t = 6.07710050650619224932e-11, Pio2_2 = 6.07710050630396597660e-11,'#10'Pio2_2t = 2.02226624879595063154e-21, Pio2_3 = 2.02226624871116645580e-21,'#10,
    'Pio2_3t = 8.47842766036889956997e-32;'#10'const double Pio4 = 7.85398163397448278999e-01;'#10#10'static double _y0, _y1;'#10#10'static double KSin(double x, double y, int iy)'#10'{'#10'double z = x * x;'#10'double v = z * x;'#10,
    'double r = S2 + z * (S3 + z * (S4 + z * (S5 + z * S6)));'#10'if (iy == 0) return x + v * (S1 + z * r);'#10'return x - ((z * (0.5 * y - v * r) - y) - v * S1);'#10'}'#10'static double KCos(double x, double y)'#10'{'#10'double z = x * x;'#10'double w = z * z;'#10,
    'double r = z * (C1 + z * (C2 + z * C3)) + w * w * (C4 + z * (C5 + z * C6));'#10'double hz = 0.5 * z;'#10'w = 1.0 - hz;'#10'return w + (((1.0 - w) - hz) + (z * r - x * y));'#10'}'#10#10'static int RemPio2(double x)'#10'{'#10'double fn = __Rt.RoundEven(x * InvPio2);'#10,
    'int n = (int)(long)fn;'#10'double r = x - fn * Pio2_1;'#10'double t = r;'#10'double w = fn * Pio2_2;'#10'r = t - w;'#10'w = fn * Pio2_2t - ((t - r) - w);'#10't = r;'#10'w = fn * Pio2_3;'#10'r = t - w;'#10'w = fn * Pio2_3t - ((t - r) - w);'#10'_y0 = r - w;'#10'_y1 = (r - _y0) - w;'#10,
    'return n;'#10'}'#10'static bool Bad(double x) { return __Rt.IsNaN(x) || x - x != 0; }'#10#10'internal static double Sin(double x)'#10'{'#10'if (Bad(x)) return 0.0 / 0.0;'#10'if (__Rt.FAbs(x) <= Pio4) return KSin(x, 0, 0);'#10'int n = RemPio2(x) & 3;'#10,
    'if (n == 0) return KSin(_y0, _y1, 1);'#10'if (n == 1) return KCos(_y0, _y1);'#10'if (n == 2) return -KSin(_y0, _y1, 1);'#10'return -KCos(_y0, _y1);'#10'}'#10'internal static double Cos(double x)'#10'{'#10'if (Bad(x)) return 0.0 / 0.0;'#10,
    'if (__Rt.FAbs(x) <= Pio4) return KCos(x, 0);'#10'int n = RemPio2(x) & 3;'#10'if (n == 0) return KCos(_y0, _y1);'#10'if (n == 1) return -KSin(_y0, _y1, 1);'#10'if (n == 2) return -KCos(_y0, _y1);'#10'return KSin(_y0, _y1, 1);'#10'}'#10,
    'internal static double Tan(double x)'#10'{'#10'if (Bad(x)) return 0.0 / 0.0;'#10'if (__Rt.FAbs(x) <= Pio4) return KSin(x, 0, 0) / KCos(x, 0);'#10'int n = RemPio2(x) & 1;'#10'double s = KSin(_y0, _y1, 1), c = KCos(_y0, _y1);'#10'return n == 0 ? s / c : -c / s;'#10'}'#10#10,
    'static readonly double[] AtanHi = { 4.63647609000806093515e-01, 7.85398163397448278999e-01, 9.82793723247329054082e-01, 1.57079632679489655800e+00 };'#10,
    'static readonly double[] AtanLo = { 2.26987774529616870924e-17, 3.06161699786838301793e-17, 1.39033110312309984516e-17, 6.12323399573676603587e-17 };'#10'const double AT0 = 3.33333333333329318027e-01, AT1 = -1.99999999998764832476e-01,'#10,
    'AT2 = 1.42857142725034663711e-01, AT3 = -1.11111104054623557880e-01,'#10'AT4 = 9.09088713343650656196e-02, AT5 = -7.69187620504482999495e-02,'#10'AT6 = 6.66107313738753120669e-02, AT7 = -5.83357013379057348645e-02,'#10,
    'AT8 = 4.97687799461593236017e-02, AT9 = -3.65315727442169155270e-02,'#10'AT10 = 1.62858201153657823623e-02;'#10#10'internal static double Atan(double x)'#10'{'#10'if (__Rt.IsNaN(x)) return x;'#10'bool neg = x < 0;'#10'double ax = __Rt.FAbs(x);'#10'int id;'#10,
    'if (ax >= 7.378697629483821e19) return neg ? -(AtanHi[3] + AtanLo[3]) : AtanHi[3] + AtanLo[3];'#10'if (ax < 0.4375)'#10'{'#10'if (ax < 7.450580596923828e-09) return x;'#10'id = -1;'#10'}'#10'else'#10'{'#10'if (ax < 1.1875)'#10'{'#10,
    'if (ax < 0.6875) { id = 0; x = (2.0 * ax - 1.0) / (2.0 + ax); }'#10'else { id = 1; x = (ax - 1.0) / (ax + 1.0); }'#10'}'#10'else'#10'{'#10'if (ax < 2.4375) { id = 2; x = (ax - 1.5) / (1.0 + 1.5 * ax); }'#10'else { id = 3; x = -1.0 / ax; }'#10'}'#10'}'#10'double z = x * x;'#10,
    'double w = z * z;'#10'double s1 = z * (AT0 + w * (AT2 + w * (AT4 + w * (AT6 + w * (AT8 + w * AT10)))));'#10'double s2 = w * (AT1 + w * (AT3 + w * (AT5 + w * (AT7 + w * AT9))));'#10'if (id < 0) return x - x * (s1 + s2);'#10,
    'z = AtanHi[id] - ((x * (s1 + s2) - AtanLo[id]) - x);'#10'return neg ? -z : z;'#10'}'#10#10'const double PiO4 = 7.8539816339744827900e-01, PiO2 = 1.5707963267948965580e+00,'#10'Pi = 3.1415926535897931160e+00, PiLo = 1.2246467991473531772e-16;'#10#10,
    'internal static double Atan2(double y, double x)'#10'{'#10'if (__Rt.IsNaN(x) || __Rt.IsNaN(y)) return 0.0 / 0.0;'#10'if (x == 1.0) return Atan(y);'#10'bool sy = __Rt.DoubleBits(y) < 0, sx = __Rt.DoubleBits(x) < 0;'#10'int m = (sy ? 1 : 0) + (sx ? 2 : 0);'#10,
    'if (y == 0)'#10'{'#10'if (m < 2) return y;'#10'return m == 2 ? Pi : -Pi;'#10'}'#10'if (x == 0) return sy ? -PiO2 : PiO2;'#10'bool xinf = x - x != 0, yinf = y - y != 0;'#10'if (xinf)'#10'{'#10'if (yinf)'#10'{'#10'if (m == 0) return PiO4;'#10'if (m == 1) return -PiO4;'#10,
    'if (m == 2) return 3.0 * PiO4;'#10'return -3.0 * PiO4;'#10'}'#10'if (m == 0) return 0.0;'#10'if (m == 1) return -0.0;'#10'if (m == 2) return Pi;'#10'return -Pi;'#10'}'#10'if (yinf) return sy ? -PiO2 : PiO2;'#10'double q = __Rt.FAbs(y / x), z;'#10,
    'if (q > 1.152921504606847e18) z = PiO2 + 0.5 * PiLo;'#10'else if (sx && q < 8.673617379884035e-19) z = 0.0;'#10'else z = Atan(q);'#10'if (m == 0) return z;'#10'if (m == 1) return -z;'#10'if (m == 2) return Pi - (z - PiLo);'#10'return (z - PiLo) - Pi;'#10'}'#10#10,
    'const double Ln2Hi = 6.93147180369123816490e-01, Ln2Lo = 1.90821492927058770002e-10,'#10'InvLn2 = 1.44269504088896338700e+00,'#10'P1 = 1.66666666666666019037e-01, P2 = -2.77777777770155933842e-03,'#10,
    'P3 = 6.61375632143793436117e-05, P4 = -1.65339022054652515390e-06,'#10'P5 = 4.13813679705723846039e-08;'#10#10'static double Pow2(int k) { return __Rt.BitsDouble((long)(k + 1023) << 52); }'#10#10'internal static double Exp(double x)'#10'{'#10,
    'if (__Rt.IsNaN(x)) return x;'#10'if (x > 7.09782712893383973096e+02) return 1.0 / 0.0;'#10'if (x < -7.45133219101941108420e+02) return 0.0;'#10'double ax = __Rt.FAbs(x), hi = 0, lo = 0;'#10'int k = 0;'#10'if (ax > 0.5 * Ln2Hi)'#10'{'#10'if (ax < 1.5 * Ln2Hi)'#10'{'#10,
    'if (x >= 0) { hi = x - Ln2Hi; lo = Ln2Lo; k = 1; }'#10'else { hi = x + Ln2Hi; lo = -Ln2Lo; k = -1; }'#10'}'#10'else'#10'{'#10'k = (int)(InvLn2 * x + (x < 0 ? -0.5 : 0.5));'#10'double t = k;'#10'hi = x - t * Ln2Hi;'#10'lo = t * Ln2Lo;'#10'}'#10'x = hi - lo;'#10'}'#10,
    'else if (ax < 3.725290298461914e-09) return 1.0 + x;'#10'double t2 = x * x;'#10'double c = x - t2 * (P1 + t2 * (P2 + t2 * (P3 + t2 * (P4 + t2 * P5))));'#10'if (k == 0) return 1.0 - ((x * c) / (c - 2.0) - x);'#10,
    'double y = 1.0 - ((lo - (x * c) / (2.0 - c)) - hi);'#10'if (k >= -1021) return y * Pow2(k);'#10'return y * Pow2(k + 1000) * Pow2(-1000);'#10'}'#10'}'#10'}'#10'#endif'#10#10#10#10#10#10'namespace System'#10'{'#10'using System.Runtime.InteropServices;'#10#10'internal static class __Os'#10'{'#10,
    '#if ZCS_OS2'#10'[DllImport("DOSCALLS")] static extern int DosWrite(int h, int buf, int n, int pActual);'#10'[DllImport("DOSCALLS")] static extern int DosRead(int h, int buf, int n, int pActual);'#10,
    '[DllImport("DOSCALLS")] static extern int DosOpen(int name, int phf, int pAction, int size, int attr, int flags, int mode, int eaop);'#10'[DllImport("DOSCALLS")] static extern int DosClose(int h);'#10,
    '[DllImport("DOSCALLS")] static extern int DosDelete(int name);'#10'[DllImport("DOSCALLS")] static extern int DosCreateDir(int name, int eaop);'#10'[DllImport("DOSCALLS")] static extern int DosDeleteDir(int name);'#10,
    '[DllImport("DOSCALLS")] static extern int DosQueryPathInfo(int name, int level, int buf, int cb);'#10'[DllImport("DOSCALLS")] static extern int DosQueryCurrentDisk(int pDisk, int pLogical);'#10,
    '[DllImport("DOSCALLS")] static extern int DosQueryCurrentDir(int disk, int buf, int pcb);'#10'[DllImport("DOSCALLS")] static extern int DosSetCurrentDir(int name);'#10'[DllImport("DOSCALLS")] static extern int DosSetDefaultDisk(int disk);'#10,
    '[DllImport("DOSCALLS")] static extern int DosSetFilePtr(int h, int ofs, int method, int pActual);'#10'[DllImport("DOSCALLS")] static extern int DosAllocMem(int ppb, int cb, int flags);'#10,
    '[DllImport("DOSCALLS")] static extern int DosExit(int action, int code);'#10'[DllImport("DOSCALLS")] static extern int DosSleep(int ms);'#10'[DllImport("DOSCALLS")] static extern int DosGetDateTime(int pdt);'#10,
    '[DllImport("DOSCALLS")] static extern int DosQuerySysInfo(int first, int last, int buf, int cb);'#10'[DllImport("DOSCALLS")] static extern int DosFindFirst(int spec, int phdir, int attr, int buf, int cb, int pCount, int level);'#10,
    '[DllImport("DOSCALLS")] static extern int DosFindNext(int hdir, int buf, int cb, int pCount);'#10'[DllImport("DOSCALLS")] static extern int DosFindClose(int hdir);'#10'[DllImport("DOSCALLS")] static extern int DosScanEnv(int name, int pValue);'#10,
    '[DllImport("DOSCALLS")] static extern int DosMove(int oldName, int newName);'#10'[DllImport("DOSCALLS")] static extern int DosCopy(int oldName, int newName, int opt);'#10'[DllImport("DOSCALLS")] static extern int DosBeep(int freq, int dur);'#10'#endif'#10,
    '#if ZCS_WIN32'#10'[DllImport("KERNEL32")] static extern int GetStdHandle(int n);'#10'[DllImport("KERNEL32")] static extern int WriteFile(int h, int buf, int n, int pWritten, int ov);'#10,
    '[DllImport("KERNEL32")] static extern int ReadFile(int h, int buf, int n, int pRead, int ov);'#10'[DllImport("KERNEL32")] static extern int CreateFileA(int name, int access, int share, int sec, int disp, int flags, int tmpl);'#10,
    '[DllImport("KERNEL32")] static extern int CloseHandle(int h);'#10'[DllImport("KERNEL32")] static extern int DeleteFileA(int name);'#10'[DllImport("KERNEL32")] static extern int CreateDirectoryA(int name, int sec);'#10,
    '[DllImport("KERNEL32")] static extern int RemoveDirectoryA(int name);'#10'[DllImport("KERNEL32")] static extern int GetFileAttributesA(int name);'#10'[DllImport("KERNEL32")] static extern int GetCurrentDirectoryA(int n, int buf);'#10,
    '[DllImport("KERNEL32")] static extern int SetCurrentDirectoryA(int name);'#10'[DllImport("KERNEL32")] static extern int SetFilePointer(int h, int lo, int pHi, int method);'#10'[DllImport("KERNEL32")] static extern int GetProcessHeap();'#10,
    '[DllImport("KERNEL32")] static extern int HeapAlloc(int heap, int flags, int n);'#10'[DllImport("KERNEL32")] static extern void ExitProcess(int code);'#10'[DllImport("KERNEL32")] static extern int GetTickCount();'#10,
    '[DllImport("KERNEL32", EntryPoint = "Sleep")] static extern void WSleep(int ms);'#10'[DllImport("KERNEL32")] static extern void GetLocalTime(int p);'#10'[DllImport("KERNEL32")] static extern int GetCommandLineA();'#10,
    '[DllImport("KERNEL32")] static extern int GetEnvironmentVariableA(int name, int buf, int n);'#10'[DllImport("KERNEL32")] static extern int FindFirstFileA(int spec, int data);'#10,
    '[DllImport("KERNEL32")] static extern int FindNextFileA(int h, int data);'#10'[DllImport("KERNEL32")] static extern int FindClose(int h);'#10'[DllImport("KERNEL32")] static extern int MoveFileA(int oldName, int newName);'#10,
    '[DllImport("KERNEL32")] static extern int SetConsoleTextAttribute(int h, int attr);'#10'[DllImport("KERNEL32")] static extern int SetConsoleCursorPosition(int h, int coord);'#10,
    '[DllImport("KERNEL32")] static extern int GetConsoleScreenBufferInfo(int h, int info);'#10'[DllImport("KERNEL32")] static extern int FillConsoleOutputCharacterA(int h, int c, int n, int coord, int pDone);'#10,
    '[DllImport("KERNEL32")] static extern int FillConsoleOutputAttribute(int h, int a, int n, int coord, int pDone);'#10'static int _hout, _hin, _herr;'#10'#endif'#10#10'#if ZCS_DOS'#10#10#10'static int[] _r;'#10'static int _psp, _ds, _attr = 7;'#10'static bool _conOut;'#10,
    'static int RW(int k) { return __Rt.PeekW(__Rt.AddrOf(_r) + 8 + 2 * k); }'#10'static void SetRW(int k, int v) { __Rt.PokeW(__Rt.AddrOf(_r) + 8 + 2 * k, v); }'#10'static void Regs(int ax, int bx, int cx, int dx)'#10'{'#10,
    'SetRW(0, ax); SetRW(1, bx); SetRW(2, cx); SetRW(3, dx);'#10'SetRW(4, 0); SetRW(5, 0); SetRW(6, _ds); SetRW(7, _ds);'#10'}'#10#10'static void SetPtr(int kOff, int kSeg, int p) { SetRW(kOff, p & 0xFFFF); SetRW(kSeg, (int)((uint)p >> 16)); }'#10,
    'static bool Int(int no) { __Rt.Intr(no, __Rt.AddrOf(_r) + 8); return (RW(8) & 1) == 0; }'#10#10'static bool Dos(int ax, int bx, int cx, int p)'#10'{'#10'Regs(ax, bx, cx, 0);'#10'SetPtr(3, 6, p);'#10'bool ok = Int(0x21);'#10'LastError = ok ? 0 : RW(0);'#10'return ok;'#10'}'#10,
    'static void Bios(int no, int ax, int bx, int cx, int dx) { Regs(ax, bx, cx, dx); Int(no); }'#10'#endif'#10'internal static int LastError;'#10'static byte[] _io;'#10#10'internal static int Scr(int k) { return __Rt.StartupAddr(k); }'#10,
    'internal static int BufAddr(byte[] b) { return __Rt.AddrOf(b) + 8; }'#10#10#10'internal static byte[] Z(string s)'#10'{'#10'int n = s.Length;'#10'byte[] b = new byte[n + 1];'#10'for (int i = 0; i < n; i++) b[i] = (byte)Console.ToCp850(s[i]);'#10'return b;'#10'}'#10,
    'internal static string FromZ(int p)'#10'{'#10'if (p == 0) return null;'#10'int n = 0;'#10'while (__Rt.PeekB(p + n) != 0) n++;'#10'return FromBytes(p, n);'#10'}'#10'internal static string FromBytes(int p, int n)'#10'{'#10'string s = __Rt.StrAlloc(n);'#10,
    'int d = __Rt.AddrOf(s) + 8;'#10'for (int i = 0; i < n; i++) __Rt.PokeW(d + i * 2, Console.FromCp850(__Rt.PeekB(p + i)));'#10'return s;'#10'}'#10#10'internal static void Init()'#10'{'#10'_io = new byte[4096];'#10'#if ZCS_DOS'#10'_r = new int[5];'#10,
    '_ds = (int)((uint)__Rt.StartupAddr(0) >> 16);'#10'_psp = __Rt.StartupInfo(0);'#10#10'_conOut = Dos(0x4400, 1, 0, 0) && (RW(3) & 0x82) == 0x82;'#10'#endif'#10'#if ZCS_WIN32'#10'_hout = GetStdHandle(-11);'#10'_hin = GetStdHandle(-10);'#10'_herr = GetStdHandle(-12);'#10,
    '#endif'#10'}'#10#10'internal static void Exit(int code)'#10'{'#10'#if ZCS_DOS'#10'Regs(0x4C00 | (code & 0xFF), 0, 0, 0);'#10'Int(0x21);'#10'#endif'#10'#if ZCS_OS2'#10'DosExit(1, code);'#10'#endif'#10'#if ZCS_WIN32'#10'ExitProcess(code);'#10'#endif'#10'}'#10#10'internal static int AllocMem(int n)'#10'{'#10,
    '#if ZCS_DOS'#10'return 0;'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(4), 0);'#10'if (DosAllocMem(Scr(4), n, 0x13) != 0) return 0;'#10'return __Rt.Peek(Scr(4));'#10'#endif'#10'#if ZCS_WIN32'#10'return HeapAlloc(GetProcessHeap(), 8, n);'#10'#endif'#10'}'#10#10#10,
    'internal static int WriteRaw(int h, int buf, int n)'#10'{'#10'#if ZCS_DOS'#10'if (h == 1 && _conOut && _attr != 7)'#10'{'#10#10'for (int i = 0; i < n; i++)'#10'{'#10'int c = __Rt.PeekB(buf + i);'#10'if (c >= 32) Bios(0x10, 0x0900 | c, _attr, 1, 0);'#10,
    'Bios(0x10, 0x0E00 | c, 0, 0, 0);'#10'}'#10'return n;'#10'}'#10'if (!Dos(0x4000, h, n, buf)) return -1;'#10'return RW(0);'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(5), 0);'#10'LastError = DosWrite(h, buf, n, Scr(5));'#10'return LastError != 0 ? -1 : __Rt.Peek(Scr(5));'#10'#endif'#10,
    '#if ZCS_WIN32'#10'if (h == 1) h = _hout; else if (h == 2) h = _herr; else if (h == 0) h = _hin;'#10'__Rt.Poke(Scr(5), 0);'#10'if (WriteFile(h, buf, n, Scr(5), 0) == 0) { LastError = 5; return -1; }'#10'return __Rt.Peek(Scr(5));'#10'#endif'#10'}'#10,
    'internal static int ReadRaw(int h, int buf, int n)'#10'{'#10'#if ZCS_DOS'#10'if (!Dos(0x3F00, h, n, buf)) return -1;'#10'return RW(0);'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(5), 0);'#10'LastError = DosRead(h, buf, n, Scr(5));'#10,
    'return LastError != 0 ? -1 : __Rt.Peek(Scr(5));'#10'#endif'#10'#if ZCS_WIN32'#10'if (h == 1) h = _hout; else if (h == 2) h = _herr; else if (h == 0) h = _hin;'#10'__Rt.Poke(Scr(5), 0);'#10'if (ReadFile(h, buf, n, Scr(5), 0) == 0) { LastError = 5; return -1; }'#10,
    'return __Rt.Peek(Scr(5));'#10'#endif'#10'}'#10#10'internal static void WriteNoAlloc(string s)'#10'{'#10'for (int i = 0; i < s.Length; i++)'#10'{'#10'__Rt.Poke(Scr(15), Console.ToCp850(s[i]));'#10'WriteRaw(1, Scr(15), 1);'#10'}'#10'}'#10'internal static void WriteErr(string s)'#10'{'#10,
    'byte[] b = Z(s + "\r\n");'#10'WriteRaw(1, BufAddr(b), b.Length - 1);'#10'}'#10#10#10'internal static int Open(string path, int mode)'#10'{'#10'byte[] z = Z(path);'#10'#if ZCS_DOS'#10'int p = BufAddr(z);'#10'bool ok;'#10'if (mode == 0) ok = Dos(0x3D00, 0, 0, p);'#10,
    'else if (mode == 1) ok = Dos(0x3C00, 0, 0, p);'#10'else'#10'{'#10'ok = Dos(mode == 2 ? 0x3D01 : 0x3D02, 0, 0, p);'#10'if (!ok) ok = Dos(0x3C00, 0, 0, p);'#10'}'#10'if (!ok) return -1;'#10'int h = RW(0);'#10'if (mode == 2) Seek(h, 0, 2);'#10'return h;'#10'#endif'#10'#if ZCS_OS2'#10,
    'int flags, acc;'#10'if (mode == 0) { flags = 0x01; acc = 0x40; }'#10'else if (mode == 1) { flags = 0x12; acc = 0x41; }'#10'else if (mode == 2) { flags = 0x11; acc = 0x41; }'#10'else { flags = 0x11; acc = 0x42; }'#10'__Rt.Poke(Scr(6), 0);'#10,
    'LastError = DosOpen(BufAddr(z), Scr(6), Scr(7), 0, 0, flags, acc, 0);'#10'if (LastError != 0) return -1;'#10'int h = __Rt.Peek(Scr(6));'#10'if (mode == 2) DosSetFilePtr(h, 0, 2, Scr(7));'#10'return h;'#10'#endif'#10'#if ZCS_WIN32'#10'int acc, disp;'#10,
    'if (mode == 0) { acc = unchecked((int)0x80000000); disp = 3; }'#10'else if (mode == 1) { acc = 0x40000000; disp = 2; }'#10'else if (mode == 2) { acc = 0x40000000; disp = 4; }'#10'else { acc = unchecked((int)0xC0000000); disp = 4; }'#10,
    'int h = CreateFileA(BufAddr(z), acc, 3, 0, disp, 0x80, 0);'#10'if (h == -1) { LastError = 2; return -1; }'#10'LastError = 0;'#10'if (mode == 2) SetFilePointer(h, 0, 0, 2);'#10'return h;'#10'#endif'#10'}'#10'internal static void Close(int h)'#10'{'#10'#if ZCS_DOS'#10,
    'Dos(0x3E00, h, 0, 0);'#10'#endif'#10'#if ZCS_OS2'#10'DosClose(h);'#10'#endif'#10'#if ZCS_WIN32'#10'CloseHandle(h);'#10'#endif'#10'}'#10'internal static int Seek(int h, int ofs, int origin)'#10'{'#10'#if ZCS_DOS'#10'Regs(0x4200 | origin, h, (int)((uint)ofs >> 16), ofs & 0xFFFF);'#10,
    'if (!Int(0x21)) return -1;'#10'return (RW(3) << 16) | RW(0);'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(7), 0);'#10'if (DosSetFilePtr(h, ofs, origin, Scr(7)) != 0) return -1;'#10'return __Rt.Peek(Scr(7));'#10'#endif'#10'#if ZCS_WIN32'#10,
    'return SetFilePointer(h, ofs, 0, origin);'#10'#endif'#10'}'#10'internal static int FileSize(int h)'#10'{'#10'int cur = Seek(h, 0, 1);'#10'int end = Seek(h, 0, 2);'#10'Seek(h, cur, 0);'#10'return end;'#10'}'#10'internal static bool Delete(string path)'#10'{'#10'byte[] z = Z(path);'#10,
    '#if ZCS_DOS'#10'return Dos(0x4100, 0, 0, BufAddr(z));'#10'#endif'#10'#if ZCS_OS2'#10'return DosDelete(BufAddr(z)) == 0;'#10'#endif'#10'#if ZCS_WIN32'#10'return DeleteFileA(BufAddr(z)) != 0;'#10'#endif'#10'}'#10'internal static bool Move(string a, string b)'#10'{'#10,
    'byte[] za = Z(a), zb = Z(b);'#10'#if ZCS_DOS'#10'Regs(0x5600, 0, 0, 0);'#10'SetPtr(3, 6, BufAddr(za));'#10'SetPtr(5, 7, BufAddr(zb));'#10'return Int(0x21);'#10'#endif'#10'#if ZCS_OS2'#10'return DosMove(BufAddr(za), BufAddr(zb)) == 0;'#10'#endif'#10'#if ZCS_WIN32'#10,
    'return MoveFileA(BufAddr(za), BufAddr(zb)) != 0;'#10'#endif'#10'}'#10#10'internal static int Attr(string path)'#10'{'#10'byte[] z = Z(path);'#10'#if ZCS_DOS'#10'if (!Dos(0x4300, 0, 0, BufAddr(z))) return -1;'#10'return RW(2);'#10'#endif'#10'#if ZCS_OS2'#10,
    'if (DosQueryPathInfo(BufAddr(z), 1, BufAddr(_io), 24) != 0) return -1;'#10'return __Rt.Peek(BufAddr(_io) + 20);'#10'#endif'#10'#if ZCS_WIN32'#10'return GetFileAttributesA(BufAddr(z));'#10'#endif'#10'}'#10'internal static bool MkDir(string path)'#10'{'#10'byte[] z = Z(path);'#10,
    '#if ZCS_DOS'#10'return Dos(0x3900, 0, 0, BufAddr(z));'#10'#endif'#10'#if ZCS_OS2'#10'return DosCreateDir(BufAddr(z), 0) == 0;'#10'#endif'#10'#if ZCS_WIN32'#10'return CreateDirectoryA(BufAddr(z), 0) != 0;'#10'#endif'#10'}'#10'internal static bool RmDir(string path)'#10'{'#10,
    'byte[] z = Z(path);'#10'#if ZCS_DOS'#10'return Dos(0x3A00, 0, 0, BufAddr(z));'#10'#endif'#10'#if ZCS_OS2'#10'return DosDeleteDir(BufAddr(z)) == 0;'#10'#endif'#10'#if ZCS_WIN32'#10'return RemoveDirectoryA(BufAddr(z)) != 0;'#10'#endif'#10'}'#10'internal static string CurDir()'#10'{'#10,
    '#if ZCS_DOS'#10'Regs(0x1900, 0, 0, 0);'#10'Int(0x21);'#10'int d = RW(0) & 0xFF;'#10'Regs(0x4700, 0, 0, 0);'#10'SetPtr(4, 6, BufAddr(_io));'#10'if (!Int(0x21)) _io[0] = 0;'#10'return ((char)(''A'' + d)).ToString() + ":\\" + FromZ(BufAddr(_io));'#10'#endif'#10'#if ZCS_OS2'#10,
    '__Rt.Poke(Scr(8), 0);'#10'DosQueryCurrentDisk(Scr(8), Scr(9));'#10'int d = __Rt.Peek(Scr(8));'#10'__Rt.Poke(Scr(10), 300);'#10'if (DosQueryCurrentDir(0, BufAddr(_io), Scr(10)) != 0) _io[0] = 0;'#10'string s = FromZ(BufAddr(_io));'#10,
    'return ((char)(''A'' + d - 1)).ToString() + ":\\" + s;'#10'#endif'#10'#if ZCS_WIN32'#10'int n = GetCurrentDirectoryA(300, BufAddr(_io));'#10'return FromBytes(BufAddr(_io), n);'#10'#endif'#10'}'#10'internal static bool ChDir(string path)'#10'{'#10'#if ZCS_DOS'#10,
    'if (path.Length >= 2 && path[1] == '':'')'#10'{'#10'char c = char.ToUpper(path[0]);'#10'Regs(0x0E00, 0, 0, c - ''A'');'#10'Int(0x21);'#10'path = path.Substring(2);'#10'if (path.Length == 0) return true;'#10'}'#10'byte[] zd = Z(path);'#10'return Dos(0x3B00, 0, 0, BufAddr(zd));'#10,
    '#endif'#10'#if ZCS_OS2'#10'if (path.Length >= 2 && path[1] == '':'')'#10'{'#10'char c = char.ToUpper(path[0]);'#10'DosSetDefaultDisk(c - ''A'' + 1);'#10'path = path.Substring(2);'#10'if (path.Length == 0) return true;'#10'}'#10'byte[] z = Z(path);'#10,
    'return DosSetCurrentDir(BufAddr(z)) == 0;'#10'#endif'#10'#if ZCS_WIN32'#10'byte[] z = Z(path);'#10'return SetCurrentDirectoryA(BufAddr(z)) != 0;'#10'#endif'#10'}'#10#10#10'internal static System.Collections.Generic.List<string> Find(string spec, bool dirs)'#10'{'#10,
    'System.Collections.Generic.List<string> r = new System.Collections.Generic.List<string>();'#10'byte[] z = Z(spec);'#10'#if ZCS_DOS'#10'Dos(0x1A00, 0, 0, BufAddr(_io));'#10'if (Dos(0x4E00, 0, dirs ? 0x16 : 0x06, BufAddr(z)))'#10'{'#10'while (true)'#10'{'#10,
    'int p = BufAddr(_io);'#10'int a = __Rt.PeekB(p + 21);'#10'string nm = FromZ(p + 30);'#10'if (((a & 0x10) != 0) == dirs && nm != "." && nm != "..") r.Add(nm);'#10'if (!Dos(0x4F00, 0, 0, 0)) break;'#10'}'#10'}'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(11), -1);'#10,
    '__Rt.Poke(Scr(12), 1);'#10'int attr = dirs ? 0x37 : 0x27;'#10'if (DosFindFirst(BufAddr(z), Scr(11), attr, BufAddr(_io), 4096, Scr(12), 1) != 0) return r;'#10'int hd = __Rt.Peek(Scr(11));'#10'while (true)'#10'{'#10'int p = BufAddr(_io);'#10'int a = __Rt.Peek(p + 24);'#10,
    'string nm = FromBytes(p + 29, __Rt.PeekB(p + 28));'#10'if (((a & 0x10) != 0) == dirs && nm != "." && nm != "..") r.Add(nm);'#10'__Rt.Poke(Scr(12), 1);'#10'if (DosFindNext(hd, BufAddr(_io), 4096, Scr(12)) != 0) break;'#10'}'#10'DosFindClose(hd);'#10'#endif'#10,
    '#if ZCS_WIN32'#10'int h = FindFirstFileA(BufAddr(z), BufAddr(_io));'#10'if (h == -1) return r;'#10'while (true)'#10'{'#10'int p = BufAddr(_io);'#10'int a = __Rt.Peek(p);'#10'string nm = FromZ(p + 44);'#10,
    'if (((a & 0x10) != 0) == dirs && nm != "." && nm != "..") r.Add(nm);'#10'if (FindNextFileA(h, BufAddr(_io)) == 0) break;'#10'}'#10'FindClose(h);'#10'#endif'#10'return r;'#10'}'#10#10'internal static int Ticks()'#10'{'#10'#if ZCS_DOS'#10#10'Regs(0, 0, 0, 0);'#10'Int(0x1A);'#10,
    'int t = (RW(2) << 16) | RW(3);'#10'return t * 55 - t / 20;'#10'#endif'#10'#if ZCS_OS2'#10'DosQuerySysInfo(14, 14, Scr(13), 4);'#10'return __Rt.Peek(Scr(13));'#10'#endif'#10'#if ZCS_WIN32'#10'return GetTickCount();'#10'#endif'#10'}'#10'internal static void Sleep(int ms)'#10'{'#10'#if ZCS_DOS'#10,
    'int end = Ticks() + ms;'#10'while (Ticks() < end) Bios(0x2F, 0x1680, 0, 0, 0);'#10'#endif'#10'#if ZCS_OS2'#10'DosSleep(ms);'#10'#endif'#10'#if ZCS_WIN32'#10'WSleep(ms);'#10'#endif'#10'}'#10'internal static void Beep(int freq, int dur)'#10'{'#10'#if ZCS_DOS'#10'Regs(0x0200, 0, 0, 7);'#10,
    'Int(0x21);'#10'#endif'#10'#if ZCS_OS2'#10'DosBeep(freq, dur);'#10'#endif'#10'#if ZCS_WIN32'#10'byte[] b = new byte[1];'#10'b[0] = 7;'#10'WriteRaw(1, BufAddr(b), 1);'#10'#endif'#10'}'#10#10'internal static void Now(int[] t)'#10'{'#10'int p = BufAddr(_io);'#10'#if ZCS_DOS'#10'Regs(0x2A00, 0, 0, 0);'#10,
    'Int(0x21);'#10't[0] = RW(2); t[1] = RW(3) >> 8; t[2] = RW(3) & 0xFF; t[7] = RW(0) & 0xFF;'#10'Regs(0x2C00, 0, 0, 0);'#10'Int(0x21);'#10't[3] = RW(2) >> 8; t[4] = RW(2) & 0xFF; t[5] = RW(3) >> 8; t[6] = (RW(3) & 0xFF) * 10;'#10'#endif'#10'#if ZCS_OS2'#10,
    'DosGetDateTime(p);'#10't[0] = __Rt.PeekW(p + 6); t[1] = __Rt.PeekB(p + 5); t[2] = __Rt.PeekB(p + 4);'#10't[3] = __Rt.PeekB(p); t[4] = __Rt.PeekB(p + 1); t[5] = __Rt.PeekB(p + 2);'#10't[6] = __Rt.PeekB(p + 3) * 10; t[7] = __Rt.PeekB(p + 10);'#10'#endif'#10,
    '#if ZCS_WIN32'#10'GetLocalTime(p);'#10't[0] = __Rt.PeekW(p); t[1] = __Rt.PeekW(p + 2); t[7] = __Rt.PeekW(p + 4); t[2] = __Rt.PeekW(p + 6);'#10't[3] = __Rt.PeekW(p + 8); t[4] = __Rt.PeekW(p + 10); t[5] = __Rt.PeekW(p + 12); t[6] = __Rt.PeekW(p + 14);'#10,
    '#endif'#10'}'#10'internal static string GetEnv(string name)'#10'{'#10'byte[] z = Z(name);'#10'#if ZCS_DOS'#10'int e = __Rt.PeekW(_psp + 0x2C) << 16;'#10'string u = name.ToUpper();'#10'while (__Rt.PeekB(e) != 0)'#10'{'#10'string s = FromZ(e);'#10'int k = s.IndexOf(''='');'#10,
    'if (k > 0 && s.Substring(0, k).ToUpper() == u) return s.Substring(k + 1);'#10'e += s.Length + 1;'#10'}'#10'return null;'#10'#endif'#10'#if ZCS_OS2'#10'__Rt.Poke(Scr(14), 0);'#10'if (DosScanEnv(BufAddr(z), Scr(14)) != 0) return null;'#10'return FromZ(__Rt.Peek(Scr(14)));'#10,
    '#endif'#10'#if ZCS_WIN32'#10'int n = GetEnvironmentVariableA(BufAddr(z), BufAddr(_io), 4096);'#10'if (n == 0 || n > 4096) return null;'#10'return FromBytes(BufAddr(_io), n);'#10'#endif'#10'}'#10'internal static string CommandLine()'#10'{'#10'#if ZCS_DOS'#10#10,
    'int e = __Rt.PeekW(_psp + 0x2C) << 16;'#10'while (__Rt.PeekB(e) != 0) { while (__Rt.PeekB(e) != 0) e++; e++; }'#10'string prog = __Rt.PeekW(e + 1) >= 1 ? FromZ(e + 3) : "PROGRAMME";'#10'string a = FromBytes(_psp + 0x81, __Rt.PeekB(_psp + 0x80));'#10,
    'return a.Length > 0 && a[0] != '' '' ? prog + " " + a : prog + a;'#10'#endif'#10'#if ZCS_OS2'#10'int p = __Rt.StartupInfo(0);'#10'if (p == 0) return "";'#10'string prog = FromZ(p);'#10'while (__Rt.PeekB(p) != 0) p++;'#10'string a = FromZ(p + 1);'#10'if (a == null) a = "";'#10,
    'return a.Length > 0 && a[0] != '' '' ? prog + " " + a : prog + a;'#10'#endif'#10'#if ZCS_WIN32'#10'return FromZ(GetCommandLineA());'#10'#endif'#10'}'#10#10'internal static string[] ParseArgs(bool withProg)'#10'{'#10'string s = CommandLine();'#10,
    'System.Collections.Generic.List<string> l = new System.Collections.Generic.List<string>();'#10'int i = 0, n = s.Length;'#10'while (true)'#10'{'#10'while (i < n && (s[i] == '' '' || s[i] == ''\t'')) i++;'#10'if (i >= n) break;'#10,
    'System.Text.StringBuilder b = new System.Text.StringBuilder();'#10'bool q = false;'#10'while (i < n && (q || (s[i] != '' '' && s[i] != ''\t'')))'#10'{'#10'if (s[i] == ''"'') q = !q;'#10'else b.Append(s[i]);'#10'i++;'#10'}'#10'l.Add(b.ToString());'#10'}'#10,
    'if (!withProg && l.Count > 0) l.RemoveAt(0);'#10'return l.ToArray();'#10'}'#10#10#10'internal static void SetColor(int fg, int bg)'#10'{'#10'#if ZCS_DOS'#10'_attr = ((bg & 7) << 4) | (fg & 15);'#10'#endif'#10'#if ZCS_WIN32'#10'SetConsoleTextAttribute(_hout, (bg << 4) | fg);'#10,
    '#endif'#10'#if ZCS_OS2'#10'int[] map = { 0, 4, 2, 6, 1, 5, 3, 7 };'#10'string s = "\u001b[0";'#10'if ((fg & 8) != 0) s = s + ";1";'#10's = s + ";" + (30 + map[fg & 7]).ToString() + ";" + (40 + map[bg & 7]).ToString() + "m";'#10'Console.WriteRawStr(s);'#10'#endif'#10'}'#10,
    'internal static void GotoXY(int x, int y)'#10'{'#10'#if ZCS_DOS'#10'Bios(0x10, 0x0200, 0, 0, (y << 8) | (x & 0xFF));'#10'#endif'#10'#if ZCS_WIN32'#10'SetConsoleCursorPosition(_hout, (y << 16) | (x & 0xFFFF));'#10'#endif'#10'#if ZCS_OS2'#10,
    'Console.WriteRawStr("\u001b[" + (y + 1).ToString() + ";" + (x + 1).ToString() + "H");'#10'#endif'#10'}'#10'internal static void ClearScreen(int attr)'#10'{'#10'#if ZCS_DOS'#10'int rows = __Rt.PeekB(0x00400084);'#10'if (rows < 24) rows = 24;'#10,
    'int cols = __Rt.PeekW(0x0040004A);'#10'if (cols < 40) cols = 80;'#10'Bios(0x10, 0x0600, (attr & 0x7F) << 8, 0, (rows << 8) | (cols - 1));'#10'GotoXY(0, 0);'#10'#endif'#10'#if ZCS_WIN32'#10'int n = 80 * 50;'#10'if (GetConsoleScreenBufferInfo(_hout, BufAddr(_io)) != 0)'#10,
    'n = __Rt.PeekW(BufAddr(_io)) * __Rt.PeekW(BufAddr(_io) + 2);'#10'FillConsoleOutputCharacterA(_hout, 32, n, 0, Scr(15));'#10'FillConsoleOutputAttribute(_hout, attr, n, 0, Scr(15));'#10'SetConsoleCursorPosition(_hout, 0);'#10'#endif'#10'#if ZCS_OS2'#10,
    'Console.WriteRawStr("\u001b[2J\u001b[H");'#10'#endif'#10'}'#10'}'#10'}'#10#10'namespace System.Runtime.InteropServices'#10'{'#10'public sealed class DllImportAttribute : Attribute'#10'{'#10'public string EntryPoint;'#10'public DllImportAttribute(string dllName) { }'#10'}'#10'}'#10#10#10#10#10,
    'namespace System'#10'{'#10'using System.Collections.Generic;'#10#10'public enum StringComparison { CurrentCulture = 0, CurrentCultureIgnoreCase = 1, InvariantCulture = 2, InvariantCultureIgnoreCase = 3, Ordinal = 4, OrdinalIgnoreCase = 5 }'#10,
    '[Flags] public enum StringSplitOptions { None = 0, RemoveEmptyEntries = 1, TrimEntries = 2 }'#10#10'public sealed class String : IComparable, IComparable<string>, IEquatable<string>, IEnumerable<char>'#10'{'#10'public const string Empty = "";'#10,
    'public int Length { get { return __Rt.Peek(__Rt.AddrOf(this) + 4); } }'#10'public char this[int index] { get { return __Rt.StrChar(this, index); } }'#10#10'internal int Ptr { get { return __Rt.AddrOf(this) + 8; } }'#10,
    'internal static string Alloc(int n) { return __Rt.StrAlloc(n); }'#10'internal static string Sub(string s, int start, int n)'#10'{'#10'if (n <= 0) return "";'#10'string r = __Rt.StrAlloc(n);'#10'__Rt.MemMove(r.Ptr, s.Ptr + start * 2, n * 2);'#10'return r;'#10'}'#10#10#10,
    'public static string __New(char c, int count)'#10'{'#10'if (count < 0) throw new ArgumentOutOfRangeException("count");'#10'string r = __Rt.StrAlloc(count);'#10'int p = r.Ptr;'#10'for (int i = 0; i < count; i++) __Rt.PokeW(p + i * 2, c);'#10'return r;'#10'}'#10,
    'public static string __New(char[] value)'#10'{'#10'if (value == null) return "";'#10'return __New(value, 0, value.Length);'#10'}'#10'public static string __New(char[] value, int startIndex, int length)'#10'{'#10,
    'if (startIndex < 0 || length < 0 || startIndex + length > value.Length) throw new ArgumentOutOfRangeException("startIndex");'#10'string r = __Rt.StrAlloc(length);'#10'__Rt.MemMove(r.Ptr, __Rt.AddrOf(value) + 8 + startIndex * 2, length * 2);'#10,
    'return r;'#10'}'#10#10'public override string ToString() { return this; }'#10'public string ToString(IFormatProvider p) { return this; }'#10'public override bool Equals(object obj)'#10'{'#10'string s = obj as string;'#10,
    'return __Rt.AddrOf(s) != 0 && __Rt.StrEq(this, s);'#10'}'#10'public bool Equals(string value) { return __Rt.StrEq(this, value); }'#10,
    'public bool Equals(string value, StringComparison comparisonType) { return Compare(this, value, comparisonType) == 0; }'#10'public static bool Equals(string a, string b) { return __Rt.StrEq(a, b); }'#10,
    'public static bool Equals(string a, string b, StringComparison comparisonType) { return Compare(a, b, comparisonType) == 0; }'#10'public override int GetHashCode() { return __Rt.StrHash(this); }'#10,
    'public static bool operator ==(string a, string b) { return __Rt.StrEq(a, b); }'#10'public static bool operator !=(string a, string b) { return !__Rt.StrEq(a, b); }'#10'public int CompareTo(object obj) { return Compare(this, obj as string); }'#10,
    'public int CompareTo(string other) { return Compare(this, other); }'#10'public static int CompareOrdinal(string a, string b) { return __Rt.StrCmp(a, b); }'#10'public static int Compare(string a, string b) { return Compare(a, b, false); }'#10,
    'public static int Compare(string a, string b, bool ignoreCase)'#10'{'#10'if (__Rt.AddrOf(a) == __Rt.AddrOf(b)) return 0;'#10'if (__Rt.AddrOf(a) == 0) return -1;'#10'if (__Rt.AddrOf(b) == 0) return 1;'#10'int n = a.Length < b.Length ? a.Length : b.Length;'#10,
    'for (int i = 0; i < n; i++)'#10'{'#10'int ka = Char.SortKey(a[i], ignoreCase), kb = Char.SortKey(b[i], ignoreCase);'#10'if (ka != kb) return ka < kb ? -1 : 1;'#10'}'#10'if (a.Length != b.Length) return a.Length < b.Length ? -1 : 1;'#10'if (!ignoreCase)'#10,
    'for (int i = 0; i < n; i++)'#10'if (a[i] != b[i]) return Char.IsLower(a[i]) ? -1 : 1;'#10'return 0;'#10'}'#10'public static int Compare(string a, string b, StringComparison comparisonType)'#10'{'#10,
    'if (comparisonType == StringComparison.Ordinal) return __Rt.StrCmp(a, b);'#10'if (comparisonType == StringComparison.OrdinalIgnoreCase)'#10'{'#10'if (__Rt.AddrOf(a) == 0 || __Rt.AddrOf(b) == 0) return __Rt.StrCmp(a, b);'#10,
    'return __Rt.StrCmp(a.ToUpperInvariant(), b.ToUpperInvariant());'#10'}'#10'return Compare(a, b, comparisonType == StringComparison.CurrentCultureIgnoreCase || comparisonType == StringComparison.InvariantCultureIgnoreCase);'#10'}'#10,
    'public static int Compare(string a, int ia, string b, int ib, int length)'#10'{'#10'return Compare(a.Substring(ia, Math.Min(length, a.Length - ia)), b.Substring(ib, Math.Min(length, b.Length - ib)));'#10'}'#10#10,
    'public static bool IsNullOrEmpty(string value) { return __Rt.AddrOf(value) == 0 || value.Length == 0; }'#10'public static bool IsNullOrWhiteSpace(string value)'#10'{'#10'if (__Rt.AddrOf(value) == 0) return true;'#10,
    'for (int i = 0; i < value.Length; i++) if (!Char.IsWhiteSpace(value[i])) return false;'#10'return true;'#10'}'#10#10'public static string Concat(string a, string b) { return __Rt.Concat2(a, b); }'#10,
    'public static string Concat(string a, string b, string c) { return __Rt.Concat2(__Rt.Concat2(a, b), c); }'#10'public static string Concat(string a, string b, string c, string d) { return __Rt.Concat2(__Rt.Concat2(a, b), __Rt.Concat2(c, d)); }'#10,
    'public static string Concat(object a) { return __Rt.ToStr(a); }'#10'public static string Concat(object a, object b) { return __Rt.Concat2(__Rt.ToStr(a), __Rt.ToStr(b)); }'#10,
    'public static string Concat(object a, object b, object c) { return Concat(__Rt.ToStr(a), __Rt.ToStr(b), __Rt.ToStr(c)); }'#10'public static string Concat(params string[] values)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10,
    'for (int i = 0; i < values.Length; i++) sb.Append(values[i]);'#10'return sb.ToString();'#10'}'#10'public static string Concat(params object[] values)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10,
    'for (int i = 0; i < values.Length; i++) sb.Append(__Rt.ToStr(values[i]));'#10'return sb.ToString();'#10'}'#10'public static string Concat<T>(IEnumerable<T> values)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10,
    'foreach (T v in values) sb.Append(__Rt.ToStr(__Rt.BoxAny<T>(v)));'#10'return sb.ToString();'#10'}'#10#10'public static string Join(string separator, params string[] value)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10,
    'for (int i = 0; i < value.Length; i++)'#10'{'#10'if (i > 0) sb.Append(separator);'#10'sb.Append(value[i]);'#10'}'#10'return sb.ToString();'#10'}'#10'public static string Join(char separator, params string[] value) { return Join(separator.ToString(), value); }'#10,
    'public static string Join(string separator, params object[] values)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'for (int i = 0; i < values.Length; i++)'#10'{'#10'if (i > 0) sb.Append(separator);'#10,
    'sb.Append(__Rt.ToStr(values[i]));'#10'}'#10'return sb.ToString();'#10'}'#10'public static string Join<T>(string separator, IEnumerable<T> values)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'bool first = true;'#10'foreach (T v in values)'#10,
    '{'#10'if (!first) sb.Append(separator);'#10'first = false;'#10'sb.Append(__Rt.ToStr(__Rt.BoxAny<T>(v)));'#10'}'#10'return sb.ToString();'#10'}'#10'public static string Join<T>(char separator, IEnumerable<T> values) { return Join<T>(separator.ToString(), values); }'#10#10,
    'public static string Format(string format, object arg0) { return __Fmt.Format(format, new object[] { arg0 }); }'#10,
    'public static string Format(string format, object arg0, object arg1) { return __Fmt.Format(format, new object[] { arg0, arg1 }); }'#10,
    'public static string Format(string format, object arg0, object arg1, object arg2) { return __Fmt.Format(format, new object[] { arg0, arg1, arg2 }); }'#10,
    'public static string Format(string format, params object[] args) { return __Fmt.Format(format, args); }'#10'public static string Format(IFormatProvider provider, string format, params object[] args) { return __Fmt.Format(format, args); }'#10#10,
    'public static string Copy(string str) { return Sub(str, 0, str.Length); }'#10'public object Clone() { return this; }'#10#10'public char[] ToCharArray()'#10'{'#10'char[] r = new char[Length];'#10'__Rt.MemMove(__Rt.AddrOf(r) + 8, Ptr, Length * 2);'#10'return r;'#10'}'#10,
    'public char[] ToCharArray(int startIndex, int length)'#10'{'#10'char[] r = new char[length];'#10'for (int i = 0; i < length; i++) r[i] = this[startIndex + i];'#10'return r;'#10'}'#10,
    'public void CopyTo(int sourceIndex, char[] destination, int destinationIndex, int count)'#10'{'#10'for (int i = 0; i < count; i++) destination[destinationIndex + i] = this[sourceIndex + i];'#10'}'#10#10'public string Substring(int startIndex)'#10'{'#10,
    'if (startIndex < 0 || startIndex > Length) throw new ArgumentOutOfRangeException("startIndex", "L''index de d\u00e9but ne peut pas \u00eatre sup\u00e9rieur \u00e0 la longueur de la cha\u00eene.");'#10,
    'return Sub(this, startIndex, Length - startIndex);'#10'}'#10'public string Substring(int startIndex, int length)'#10'{'#10,
    'if (startIndex < 0 || length < 0 || startIndex + length > Length) throw new ArgumentOutOfRangeException("length", "L''index et la longueur doivent faire r\u00e9f\u00e9rence \u00e0 un emplacement situ\u00e9 dans la cha\u00eene.");'#10,
    'return Sub(this, startIndex, length);'#10'}'#10#10'public int IndexOf(char value) { return IndexOf(value, 0); }'#10'public int IndexOf(char value, int startIndex)'#10'{'#10'int n = Length, p = Ptr;'#10,
    'for (int i = startIndex; i < n; i++) if (__Rt.PeekW(p + i * 2) == value) return i;'#10'return -1;'#10'}'#10'public int IndexOf(char value, int startIndex, int count)'#10'{'#10'int n = startIndex + count, p = Ptr;'#10,
    'for (int i = startIndex; i < n; i++) if (__Rt.PeekW(p + i * 2) == value) return i;'#10'return -1;'#10'}'#10'public int IndexOf(string value) { return IndexOf(value, 0); }'#10'public int IndexOf(string value, int startIndex)'#10'{'#10,
    'if (__Rt.AddrOf(value) == 0) throw new ArgumentNullException("value");'#10'int n = Length, m = value.Length;'#10'for (int i = startIndex; i + m <= n; i++)'#10'{'#10'int j = 0;'#10'while (j < m && this[i + j] == value[j]) j++;'#10'if (j == m) return i;'#10'}'#10,
    'return -1;'#10'}'#10'public int IndexOf(string value, StringComparison comparisonType)'#10'{'#10,
    'if (comparisonType == StringComparison.OrdinalIgnoreCase || comparisonType == StringComparison.CurrentCultureIgnoreCase || comparisonType == StringComparison.InvariantCultureIgnoreCase)'#10,
    'return ToUpperInvariant().IndexOf(value.ToUpperInvariant());'#10'return IndexOf(value);'#10'}'#10'public int IndexOfAny(char[] anyOf) { return IndexOfAny(anyOf, 0); }'#10'public int IndexOfAny(char[] anyOf, int startIndex)'#10'{'#10,
    'for (int i = startIndex; i < Length; i++)'#10'for (int k = 0; k < anyOf.Length; k++) if (this[i] == anyOf[k]) return i;'#10'return -1;'#10'}'#10'public int LastIndexOf(char value)'#10'{'#10'for (int i = Length - 1; i >= 0; i--) if (this[i] == value) return i;'#10,
    'return -1;'#10'}'#10'public int LastIndexOf(char value, int startIndex)'#10'{'#10'for (int i = startIndex; i >= 0; i--) if (this[i] == value) return i;'#10'return -1;'#10'}'#10'public int LastIndexOf(string value)'#10'{'#10'int n = Length, m = value.Length;'#10,
    'for (int i = n - m; i >= 0; i--)'#10'{'#10'int j = 0;'#10'while (j < m && this[i + j] == value[j]) j++;'#10'if (j == m) return i;'#10'}'#10'return -1;'#10'}'#10'public int LastIndexOfAny(char[] anyOf)'#10'{'#10'for (int i = Length - 1; i >= 0; i--)'#10,
    'for (int k = 0; k < anyOf.Length; k++) if (this[i] == anyOf[k]) return i;'#10'return -1;'#10'}'#10'public bool Contains(string value) { return IndexOf(value) >= 0; }'#10'public bool Contains(char value) { return IndexOf(value) >= 0; }'#10,
    'public bool Contains(string value, StringComparison comparisonType) { return IndexOf(value, comparisonType) >= 0; }'#10'public bool StartsWith(string value)'#10'{'#10'if (value.Length > Length) return false;'#10,
    'for (int i = 0; i < value.Length; i++) if (this[i] != value[i]) return false;'#10'return true;'#10'}'#10'public bool StartsWith(char value) { return Length > 0 && this[0] == value; }'#10,
    'public bool StartsWith(string value, StringComparison comparisonType)'#10'{'#10'if (value.Length > Length) return false;'#10'return Compare(Substring(0, value.Length), value, comparisonType) == 0;'#10'}'#10'public bool EndsWith(string value)'#10'{'#10,
    'int d = Length - value.Length;'#10'if (d < 0) return false;'#10'for (int i = 0; i < value.Length; i++) if (this[d + i] != value[i]) return false;'#10'return true;'#10'}'#10'public bool EndsWith(char value) { return Length > 0 && this[Length - 1] == value; }'#10,
    'public bool EndsWith(string value, StringComparison comparisonType)'#10'{'#10'int d = Length - value.Length;'#10'if (d < 0) return false;'#10'return Compare(Substring(d), value, comparisonType) == 0;'#10'}'#10#10'public string ToUpper()'#10'{'#10,
    'string r = Sub(this, 0, Length);'#10'int p = r.Ptr;'#10'for (int i = 0; i < Length; i++) __Rt.PokeW(p + i * 2, Char.ToUpper(this[i]));'#10'return r;'#10'}'#10'public string ToLower()'#10'{'#10'string r = Sub(this, 0, Length);'#10'int p = r.Ptr;'#10,
    'for (int i = 0; i < Length; i++) __Rt.PokeW(p + i * 2, Char.ToLower(this[i]));'#10'return r;'#10'}'#10'public string ToUpperInvariant() { return ToUpper(); }'#10'public string ToLowerInvariant() { return ToLower(); }'#10#10,
    'public string Trim() { return TrimEnd().TrimStart(); }'#10'public string TrimStart()'#10'{'#10'int i = 0;'#10'while (i < Length && Char.IsWhiteSpace(this[i])) i++;'#10'return i == 0 ? this : Sub(this, i, Length - i);'#10'}'#10'public string TrimEnd()'#10'{'#10,
    'int n = Length;'#10'while (n > 0 && Char.IsWhiteSpace(this[n - 1])) n--;'#10'return n == Length ? this : Sub(this, 0, n);'#10'}'#10'internal static bool In(char c, char[] set)'#10'{'#10'for (int k = 0; k < set.Length; k++) if (set[k] == c) return true;'#10,
    'return false;'#10'}'#10'public string Trim(params char[] trimChars)'#10'{'#10'if (trimChars == null || trimChars.Length == 0) return Trim();'#10'return TrimEnd(trimChars).TrimStart(trimChars);'#10'}'#10,
    'public string Trim(char trimChar) { return Trim(new char[] { trimChar }); }'#10'public string TrimStart(params char[] trimChars)'#10'{'#10'if (trimChars == null || trimChars.Length == 0) return TrimStart();'#10'int i = 0;'#10,
    'while (i < Length && In(this[i], trimChars)) i++;'#10'return Sub(this, i, Length - i);'#10'}'#10'public string TrimStart(char trimChar) { return TrimStart(new char[] { trimChar }); }'#10'public string TrimEnd(params char[] trimChars)'#10'{'#10,
    'if (trimChars == null || trimChars.Length == 0) return TrimEnd();'#10'int n = Length;'#10'while (n > 0 && In(this[n - 1], trimChars)) n--;'#10'return Sub(this, 0, n);'#10'}'#10'public string TrimEnd(char trimChar) { return TrimEnd(new char[] { trimChar }); }'#10#10,
    'public string PadLeft(int totalWidth) { return PadLeft(totalWidth, '' ''); }'#10'public string PadLeft(int totalWidth, char paddingChar)'#10'{'#10'int n = totalWidth - Length;'#10'if (n <= 0) return this;'#10'return __Rt.Concat2(__New(paddingChar, n), this);'#10'}'#10,
    'public string PadRight(int totalWidth) { return PadRight(totalWidth, '' ''); }'#10'public string PadRight(int totalWidth, char paddingChar)'#10'{'#10'int n = totalWidth - Length;'#10'if (n <= 0) return this;'#10'return __Rt.Concat2(this, __New(paddingChar, n));'#10,
    '}'#10#10'public string Insert(int startIndex, string value)'#10'{'#10'if (startIndex < 0 || startIndex > Length) throw new ArgumentOutOfRangeException("startIndex");'#10,
    'return Concat(Sub(this, 0, startIndex), value, Sub(this, startIndex, Length - startIndex));'#10'}'#10'public string Remove(int startIndex) { return Substring(0, startIndex); }'#10'public string Remove(int startIndex, int count)'#10'{'#10,
    'if (startIndex < 0 || count < 0 || startIndex + count > Length) throw new ArgumentOutOfRangeException("count");'#10'return __Rt.Concat2(Sub(this, 0, startIndex), Sub(this, startIndex + count, Length - startIndex - count));'#10'}'#10,
    'public string Replace(char oldChar, char newChar)'#10'{'#10'string r = Sub(this, 0, Length);'#10'int p = r.Ptr;'#10'for (int i = 0; i < Length; i++) if (this[i] == oldChar) __Rt.PokeW(p + i * 2, newChar);'#10'return r;'#10'}'#10,
    'public string Replace(string oldValue, string newValue)'#10'{'#10'if (__Rt.AddrOf(oldValue) == 0) throw new ArgumentNullException("oldValue");'#10,
    'if (oldValue.Length == 0) throw new ArgumentException("La cha\u00eene ne peut pas \u00eatre de longueur nulle.", "oldValue");'#10'if (__Rt.AddrOf(newValue) == 0) newValue = "";'#10'int i = IndexOf(oldValue);'#10'if (i < 0) return this;'#10,
    'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int start = 0;'#10'while (i >= 0)'#10'{'#10'sb.Append(this, start, i - start);'#10'sb.Append(newValue);'#10'start = i + oldValue.Length;'#10'i = IndexOf(oldValue, start);'#10'}'#10,
    'sb.Append(this, start, Length - start);'#10'return sb.ToString();'#10'}'#10#10'public string[] Split(params char[] separator) { return Split(separator, int.MaxValue, StringSplitOptions.None); }'#10,
    'public string[] Split(char separator, StringSplitOptions options) { return Split(new char[] { separator }, int.MaxValue, options); }'#10,
    'public string[] Split(char separator, int count, StringSplitOptions options) { return Split(new char[] { separator }, count, options); }'#10,
    'public string[] Split(char[] separator, StringSplitOptions options) { return Split(separator, int.MaxValue, options); }'#10'public string[] Split(char[] separator, int count) { return Split(separator, count, StringSplitOptions.None); }'#10,
    'public string[] Split(char[] separator, int count, StringSplitOptions options)'#10'{'#10'List<string> l = new List<string>();'#10'int start = 0;'#10'bool ws = separator == null || separator.Length == 0;'#10'for (int i = 0; i <= Length; i++)'#10'{'#10,
    'if (l.Count == count - 1) { AddPart(l, Sub(this, start, Length - start), options); break; }'#10'if (i == Length || (ws ? Char.IsWhiteSpace(this[i]) : In(this[i], separator)))'#10'{'#10'AddPart(l, Sub(this, start, i - start), options);'#10'start = i + 1;'#10'}'#10,
    '}'#10'return l.ToArray();'#10'}'#10'public string[] Split(string separator, StringSplitOptions options = StringSplitOptions.None)'#10'{'#10'return Split(new string[] { separator }, options);'#10'}'#10,
    'public string[] Split(string[] separator, StringSplitOptions options)'#10'{'#10'List<string> l = new List<string>();'#10'int start = 0, i = 0;'#10'while (i <= Length)'#10'{'#10'int hit = -1;'#10'if (i < Length)'#10'for (int k = 0; k < separator.Length; k++)'#10'{'#10,
    'string s = separator[k];'#10'if (s.Length > 0 && i + s.Length <= Length && String.CompareOrdinal(Sub(this, i, s.Length), s) == 0) { hit = s.Length; break; }'#10'}'#10'if (i == Length || hit > 0)'#10'{'#10'AddPart(l, Sub(this, start, i - start), options);'#10,
    'if (i == Length) break;'#10'i += hit;'#10'start = i;'#10'}'#10'else i++;'#10'}'#10'return l.ToArray();'#10'}'#10'static void AddPart(List<string> l, string s, StringSplitOptions o)'#10'{'#10'if ((o & StringSplitOptions.TrimEntries) != 0) s = s.Trim();'#10,
    'if ((o & StringSplitOptions.RemoveEmptyEntries) != 0 && s.Length == 0) return;'#10'l.Add(s);'#10'}'#10#10'public IEnumerator<char> GetEnumerator() { return new __StrEnum(this); }'#10'public CharEnumerator GetCharEnumerator() { return null; }'#10'}'#10,
    'public sealed class CharEnumerator { }'#10#10'internal sealed class __StrEnum : IEnumerator<char>'#10'{'#10'string _s; int _i;'#10'internal __StrEnum(string s) { _s = s; _i = -1; }'#10'public bool MoveNext() { _i++; return _i < _s.Length; }'#10,
    'public char Current { get { return _s[_i]; } }'#10'public void Reset() { _i = -1; }'#10'public void Dispose() { }'#10'}'#10#10#10#10#10'internal static class __Fmt'#10'{'#10'internal static string Format(string format, object[] args)'#10'{'#10,
    'if (__Rt.AddrOf(format) == 0) throw new ArgumentNullException("format");'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int n = format.Length, i = 0;'#10'while (i < n)'#10'{'#10'char c = format[i];'#10'if (c == ''{'')'#10'{'#10,
    'if (i + 1 < n && format[i + 1] == ''{'') { sb.Append(''{''); i += 2; continue; }'#10'i++;'#10'int idx = 0, digits = 0;'#10'while (i < n && format[i] >= ''0'' && format[i] <= ''9'') { idx = idx * 10 + (format[i] - ''0''); i++; digits++; }'#10,
    'if (digits == 0) throw new FormatException();'#10'while (i < n && format[i] == '' '') i++;'#10'int align = 0;'#10'if (i < n && format[i] == '','')'#10'{'#10'i++;'#10'while (i < n && format[i] == '' '') i++;'#10'bool neg = false;'#10,
    'if (i < n && format[i] == ''-'') { neg = true; i++; }'#10'while (i < n && format[i] >= ''0'' && format[i] <= ''9'') { align = align * 10 + (format[i] - ''0''); i++; }'#10'if (neg) align = -align;'#10'while (i < n && format[i] == '' '') i++;'#10'}'#10'string f = null;'#10,
    'if (i < n && format[i] == '':'')'#10'{'#10'i++;'#10'int st = i;'#10'while (i < n && format[i] != ''}'') i++;'#10'f = format.Substring(st, i - st);'#10'}'#10'if (i >= n || format[i] != ''}'') throw new FormatException("Cha\u00eene de format incorrecte.");'#10'i++;'#10,
    'if (args == null || idx >= args.Length) throw new FormatException("L''index (de base z\u00e9ro) doit \u00eatre sup\u00e9rieur ou \u00e9gal \u00e0 z\u00e9ro et inf\u00e9rieur \u00e0 la taille de la liste d''arguments.");'#10,
    'string s = f == null ? __Rt.ToStr(args[idx]) : __Rt.FmtObj(args[idx], f);'#10'if (align > 0) s = s.PadLeft(align);'#10'else if (align < 0) s = s.PadRight(-align);'#10'sb.Append(s);'#10'}'#10'else if (c == ''}'')'#10'{'#10,
    'if (i + 1 < n && format[i + 1] == ''}'') { sb.Append(''}''); i += 2; continue; }'#10'throw new FormatException("Cha\u00eene de format incorrecte.");'#10'}'#10'else { sb.Append(c); i++; }'#10'}'#10'return sb.ToString();'#10'}'#10'}'#10'}'#10#10'namespace System.Text'#10'{'#10,
    'public sealed class StringBuilder'#10'{'#10'internal char[] _buf;'#10'internal int _len;'#10'public StringBuilder() { _buf = new char[16]; }'#10'public StringBuilder(int capacity) { _buf = new char[capacity < 16 ? 16 : capacity]; }'#10,
    'public StringBuilder(string value) { _buf = new char[16]; Append(value); }'#10'public StringBuilder(string value, int capacity) { _buf = new char[capacity < 16 ? 16 : capacity]; Append(value); }'#10'public int Length'#10'{'#10'get { return _len; }'#10'set'#10'{'#10,
    'if (value < 0) throw new ArgumentOutOfRangeException("value");'#10'Grow(value);'#10'for (int i = _len; i < value; i++) _buf[i] = ''\0'';'#10'_len = value;'#10'}'#10'}'#10'public int Capacity { get { return _buf.Length; } set { Grow(value); } }'#10,
    'public char this[int index]'#10'{'#10'get { if (index < 0 || index >= _len) throw new IndexOutOfRangeException(); return _buf[index]; }'#10'set { if (index < 0 || index >= _len) throw new IndexOutOfRangeException(); _buf[index] = value; }'#10'}'#10,
    'void Grow(int need)'#10'{'#10'if (need <= _buf.Length) return;'#10'int n = _buf.Length * 2;'#10'if (n < need) n = need;'#10'char[] b = new char[n];'#10'__Rt.MemMove(__Rt.AddrOf(b) + 8, __Rt.AddrOf(_buf) + 8, _len * 2);'#10'_buf = b;'#10'}'#10,
    'public StringBuilder Append(string value)'#10'{'#10'if (__Rt.AddrOf(value) == 0) return this;'#10'int n = value.Length;'#10'Grow(_len + n);'#10'__Rt.MemMove(__Rt.AddrOf(_buf) + 8 + _len * 2, __Rt.AddrOf(value) + 8, n * 2);'#10'_len += n;'#10'return this;'#10'}'#10,
    'public StringBuilder Append(string value, int startIndex, int count)'#10'{'#10'if (count <= 0) return this;'#10'Grow(_len + count);'#10'__Rt.MemMove(__Rt.AddrOf(_buf) + 8 + _len * 2, __Rt.AddrOf(value) + 8 + startIndex * 2, count * 2);'#10'_len += count;'#10,
    'return this;'#10'}'#10'public StringBuilder Append(char value)'#10'{'#10'if (_len >= _buf.Length) Grow(_len + 1);'#10'_buf[_len] = value;'#10'_len++;'#10'return this;'#10'}'#10'public StringBuilder Append(char value, int repeatCount)'#10'{'#10,
    'for (int i = 0; i < repeatCount; i++) Append(value);'#10'return this;'#10'}'#10'public StringBuilder Append(char[] value)'#10'{'#10'if (value != null) for (int i = 0; i < value.Length; i++) Append(value[i]);'#10'return this;'#10'}'#10,
    'public StringBuilder Append(object value) { return Append(__Rt.ToStr(value)); }'#10'public StringBuilder Append(int value) { return Append(value.ToString()); }'#10'public StringBuilder Append(long value) { return Append(value.ToString()); }'#10,
    'public StringBuilder Append(double value) { return Append(value.ToString()); }'#10'public StringBuilder Append(bool value) { return Append(value.ToString()); }'#10'public StringBuilder AppendLine() { return Append(Environment.NewLine); }'#10,
    'public StringBuilder AppendLine(string value) { Append(value); return Append(Environment.NewLine); }'#10'public StringBuilder AppendFormat(string format, object arg0) { return Append(__Fmt.Format(format, new object[] { arg0 })); }'#10,
    'public StringBuilder AppendFormat(string format, object arg0, object arg1) { return Append(__Fmt.Format(format, new object[] { arg0, arg1 })); }'#10,
    'public StringBuilder AppendFormat(string format, object arg0, object arg1, object arg2) { return Append(__Fmt.Format(format, new object[] { arg0, arg1, arg2 })); }'#10,
    'public StringBuilder AppendFormat(string format, params object[] args) { return Append(__Fmt.Format(format, args)); }'#10,
    'public StringBuilder AppendJoin(string separator, params object[] values) { return Append(String.Join(separator, values)); }'#10'public StringBuilder Insert(int index, string value)'#10'{'#10,
    'if (index < 0 || index > _len) throw new ArgumentOutOfRangeException("index");'#10'if (__Rt.AddrOf(value) == 0) return this;'#10'int n = value.Length;'#10'Grow(_len + n);'#10'int p = __Rt.AddrOf(_buf) + 8;'#10,
    '__Rt.MemMove(p + (index + n) * 2, p + index * 2, (_len - index) * 2);'#10'__Rt.MemMove(p + index * 2, __Rt.AddrOf(value) + 8, n * 2);'#10'_len += n;'#10'return this;'#10'}'#10,
    'public StringBuilder Insert(int index, char value) { return Insert(index, value.ToString()); }'#10'public StringBuilder Insert(int index, object value) { return Insert(index, __Rt.ToStr(value)); }'#10,
    'public StringBuilder Remove(int startIndex, int length)'#10'{'#10'if (startIndex < 0 || length < 0 || startIndex + length > _len) throw new ArgumentOutOfRangeException("length");'#10'int p = __Rt.AddrOf(_buf) + 8;'#10,
    '__Rt.MemMove(p + startIndex * 2, p + (startIndex + length) * 2, (_len - startIndex - length) * 2);'#10'_len -= length;'#10'return this;'#10'}'#10'public StringBuilder Replace(string oldValue, string newValue)'#10'{'#10,
    'string s = ToString().Replace(oldValue, newValue);'#10'_len = 0;'#10'return Append(s);'#10'}'#10'public StringBuilder Replace(char oldChar, char newChar)'#10'{'#10'for (int i = 0; i < _len; i++) if (_buf[i] == oldChar) _buf[i] = newChar;'#10'return this;'#10'}'#10,
    'public StringBuilder Clear() { _len = 0; return this; }'#10'public override string ToString()'#10'{'#10'string r = __Rt.StrAlloc(_len);'#10'__Rt.MemMove(__Rt.AddrOf(r) + 8, __Rt.AddrOf(_buf) + 8, _len * 2);'#10'return r;'#10'}'#10,
    'public string ToString(int startIndex, int length) { return ToString().Substring(startIndex, length); }'#10'}'#10'}'#10#10#10#10#10'namespace System'#10'{'#10,
    'public enum MidpointRounding { ToEven = 0, AwayFromZero = 1, ToZero = 2, ToNegativeInfinity = 3, ToPositiveInfinity = 4 }'#10#10'public struct Boolean : IComparable, IComparable<bool>, IEquatable<bool>'#10'{'#10'public const string TrueString = "True";'#10,
    'public const string FalseString = "False";'#10'public override string ToString() { return this ? "True" : "False"; }'#10'public string ToString(IFormatProvider p) { return ToString(); }'#10,
    'public override bool Equals(object obj) { return obj is bool && (bool)obj == this; }'#10'public bool Equals(bool obj) { return obj == this; }'#10'public override int GetHashCode() { return this ? 1 : 0; }'#10,
    'public int CompareTo(bool value) { return this == value ? 0 : (this ? 1 : -1); }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((bool)obj); }'#10'public static bool Parse(string value)'#10'{'#10'bool r;'#10,
    'if (!TryParse(value, out r)) throw new FormatException("La cha\u00eene n''a pas \u00e9t\u00e9 reconnue comme valeur Boolean valide.");'#10'return r;'#10'}'#10'public static bool TryParse(string value, out bool result)'#10'{'#10'result = false;'#10,
    'if (value == null) return false;'#10'string s = value.Trim().ToLower();'#10'if (s == "true") { result = true; return true; }'#10'return s == "false";'#10'}'#10'}'#10#10'public struct Char : IComparable, IComparable<char>, IEquatable<char>'#10'{'#10,
    'public const char MaxValue = ''\uffff'';'#10'public const char MinValue = ''\0'';'#10'public override string ToString() { string s = __Rt.StrAlloc(1); __Rt.PokeW(__Rt.AddrOf(s) + 8, this); return s; }'#10,
    'public string ToString(IFormatProvider p) { return ToString(); }'#10'public static string ToString(char c) { return c.ToString(); }'#10'public override bool Equals(object obj) { return obj is char && (char)obj == this; }'#10,
    'public bool Equals(char obj) { return obj == this; }'#10'public override int GetHashCode() { return this; }'#10'public int CompareTo(char value) { return this - value; }'#10,
    'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((char)obj); }'#10'public static char Parse(string s)'#10'{'#10'if (s == null) throw new ArgumentNullException("s");'#10,
    'if (s.Length != 1) throw new FormatException("La cha\u00eene doit avoir une longueur d''un seul caract\u00e8re.");'#10'return s[0];'#10'}'#10'public static bool TryParse(string s, out char result)'#10'{'#10'result = ''\0'';'#10,
    'if (s == null || s.Length != 1) return false;'#10'result = s[0];'#10'return true;'#10'}'#10'public static bool IsDigit(char c) { return c >= ''0'' && c <= ''9''; }'#10'public static bool IsDigit(string s, int index) { return IsDigit(s[index]); }'#10,
    'public static bool IsNumber(char c) { return IsDigit(c) || c == ''\u00b2'' || c == ''\u00b3'' || c == ''\u00b9'' || c == ''\u00bc'' || c == ''\u00bd'' || c == ''\u00be''; }'#10'public static bool IsAsciiDigit(char c) { return c >= ''0'' && c <= ''9''; }'#10,
    'public static bool IsAsciiLetter(char c) { return (c >= ''A'' && c <= ''Z'') || (c >= ''a'' && c <= ''z''); }'#10'public static bool IsAscii(char c) { return c < 128; }'#10,
    'public static bool IsAsciiHexDigit(char c) { return IsDigit(c) || (c >= ''A'' && c <= ''F'') || (c >= ''a'' && c <= ''f''); }'#10'public static bool IsLetter(char c)'#10'{'#10'if (c < 128) return (c >= ''A'' && c <= ''Z'') || (c >= ''a'' && c <= ''z'');'#10,
    'if (c < 0xC0) return c == 0xAA || c == 0xB5 || c == 0xBA;'#10'if (c == 0xD7 || c == 0xF7) return false;'#10'if (c <= 0x24F) return true;'#10'if (c >= 0x370 && c <= 0x3FF) return c >= 0x386 && c != 0x387;'#10,
    'if (c >= 0x400 && c <= 0x52F) return c < 0x482 || c >= 0x48A;'#10'if (c >= 0x4E00 && c <= 0x9FFF) return true;'#10'return c >= 0x1E00 && c <= 0x1FFF;'#10'}'#10'public static bool IsLetter(string s, int index) { return IsLetter(s[index]); }'#10,
    'public static bool IsLetterOrDigit(char c) { return IsLetter(c) || IsDigit(c); }'#10'public static bool IsLetterOrDigit(string s, int index) { return IsLetterOrDigit(s[index]); }'#10,
    'public static bool IsWhiteSpace(char c) { return c == '' '' || (c >= ''\t'' && c <= ''\r'') || c == ''\u00a0'' || c == ''\u0085'' || c == ''\u2028'' || c == ''\u2029'' || c == ''\u3000'' || (c >= ''\u2000'' && c <= ''\u200a''); }'#10,
    'public static bool IsWhiteSpace(string s, int index) { return IsWhiteSpace(s[index]); }'#10'public static bool IsUpper(char c) { return ToLower(c) != c || (c >= ''A'' && c <= ''Z''); }'#10,
    'public static bool IsUpper(string s, int index) { return IsUpper(s[index]); }'#10'public static bool IsLower(char c) { return ToUpper(c) != c || c == ''\u00df''; }'#10'public static bool IsLower(string s, int index) { return IsLower(s[index]); }'#10,
    'public static bool IsControl(char c) { return c < 32 || (c >= 127 && c < 160); }'#10'public static bool IsPunctuation(char c)'#10'{'#10,
    'if (c < 128) return (c >= ''!'' && c <= ''#'') || (c >= ''%'' && c <= ''*'') || (c >= '','' && c <= ''/'') || c == '':'' || c == '';'' || c == ''?'' || c == ''@'' || (c >= ''['' && c <= '']'') || c == ''_'' || c == ''{'' || c == ''}'';'#10,
    'return c == 0xA1 || c == 0xA7 || c == 0xAB || c == 0xB6 || c == 0xB7 || c == 0xBB || c == 0xBF || (c >= 0x2010 && c <= 0x2027);'#10'}'#10'public static bool IsPunctuation(string s, int index) { return IsPunctuation(s[index]); }'#10,
    'public static bool IsSymbol(char c) { return c == ''$'' || c == ''+'' || c == ''<'' || c == ''='' || c == ''>'' || c == ''^'' || c == ''`'' || c == ''|'' || c == ''~'' || (c >= 0xA2 && c <= 0xA9 && c != 0xA7) || c == 0xAC || c == 0xAE || c == 0xAF || c == 0x',
    'B0 || c == 0xB1 || c == 0xB4 || c == 0xB8 || c == 0xD7 || c == 0xF7; }'#10'public static bool IsSeparator(char c) { return c == '' '' || c == ''\u00a0'' || (c >= ''\u2000'' && c <= ''\u200a'') || c == ''\u2028'' || c == ''\u2029'' || c == ''\u3000''; }'#10,
    'public static bool IsSurrogate(char c) { return c >= 0xD800 && c <= 0xDFFF; }'#10'public static bool IsHighSurrogate(char c) { return c >= 0xD800 && c <= 0xDBFF; }'#10,
    'public static bool IsLowSurrogate(char c) { return c >= 0xDC00 && c <= 0xDFFF; }'#10'public static double GetNumericValue(char c) { return IsDigit(c) ? c - ''0'' : -1.0; }'#10'public static char ToUpper(char c)'#10'{'#10,
    'if (c < 128) return c >= ''a'' && c <= ''z'' ? (char)(c - 32) : c;'#10'if (c >= 0xE0 && c <= 0xFE && c != 0xF7) return (char)(c - 32);'#10'if (c == 0xFF) return ''\u0178'';'#10'if (c == 0xB5) return ''\u039c'';'#10'if (c >= 0x100 && c <= 0x17F)'#10'{'#10,
    'if (c >= 0x139 && c <= 0x148 || c >= 0x179 && c <= 0x17E) return (c & 1) == 0 ? (char)(c - 1) : c;'#10'if (c == 0x131) return ''I'';'#10'return (c & 1) == 1 && c != 0x138 && c != 0x149 ? (char)(c - 1) : c;'#10'}'#10,
    'if (c >= 0x3B1 && c <= 0x3C9 && c != 0x3C2) return (char)(c - 32);'#10'if (c >= 0x430 && c <= 0x44F) return (char)(c - 32);'#10'if (c >= 0x450 && c <= 0x45F) return (char)(c - 80);'#10'return c;'#10'}'#10'public static char ToLower(char c)'#10'{'#10,
    'if (c < 128) return c >= ''A'' && c <= ''Z'' ? (char)(c + 32) : c;'#10'if (c >= 0xC0 && c <= 0xDE && c != 0xD7) return (char)(c + 32);'#10'if (c == 0x178) return ''\u00ff'';'#10'if (c >= 0x100 && c <= 0x17F)'#10'{'#10,
    'if (c >= 0x139 && c <= 0x148 || c >= 0x179 && c <= 0x17E) return (c & 1) == 1 ? (char)(c + 1) : c;'#10'if (c == 0x130) return ''i'';'#10'return (c & 1) == 0 && c != 0x138 ? (char)(c + 1) : c;'#10'}'#10'if (c >= 0x391 && c <= 0x3A9) return (char)(c + 32);'#10,
    'if (c >= 0x410 && c <= 0x42F) return (char)(c + 32);'#10'if (c >= 0x400 && c <= 0x40F) return (char)(c + 80);'#10'return c;'#10'}'#10'public static char ToUpperInvariant(char c) { return ToUpper(c); }'#10,
    'public static char ToLowerInvariant(char c) { return ToLower(c); }'#10#10'const string Base = "AAAAAAACEEEEIIIIDNOOOOO*OUUUUYTsaaaaaaaceeeeiiiidnooooo/ouuuuyty";'#10'internal static int SortKey(char c, bool ignoreCase)'#10'{'#10'int k = c;'#10'int acc = 0;'#10,
    'if (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) { acc = c - 0xBF; k = Base[c - 0xC0]; }'#10'if (IsLetter((char)k) && k < 128)'#10'{'#10'int l = ToLower((char)k);'#10'return 0x10000 + l * 128 + acc;'#10'}'#10'if (c >= ''0'' && c <= ''9'') return 0x8000 + c;'#10,
    'return k;'#10'}'#10'}'#10#10#10#10#10'internal static class __Num'#10'{'#10'internal static double Pow10(int n)'#10'{'#10'double r = 1.0;'#10'if (n >= 0)'#10'{'#10'while (n >= 22) { r *= 1e22; n -= 22; }'#10,
    'double[] t = { 1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21 };'#10'return r * t[n];'#10'}'#10'return 1.0 / Pow10(-n);'#10'}'#10'internal static double Scale(double v, int k)'#10'{'#10,
    'while (k > 22) { v *= 1e22; k -= 22; }'#10'while (k < -22) { v /= 1e22; k += 22; }'#10'if (k >= 0) return v * Pow10(k);'#10'return v / Pow10(-k);'#10'}'#10'internal static string U32(uint v)'#10'{'#10'if (v == 0) return "0";'#10'char[] b = new char[10];'#10'int i = 10;'#10,
    'while (v != 0) { i--; b[i] = (char)(''0'' + v % 10); v = v / 10; }'#10'return new string(b, i, 10 - i);'#10'}'#10'internal static string I32(int v)'#10'{'#10'if (v >= 0) return U32((uint)v);'#10'if (v == int.MinValue) return "-2147483648";'#10,
    'return __Rt.Concat2("-", U32((uint)(-v)));'#10'}'#10'internal static string U64(ulong v)'#10'{'#10'if (v <= 0xFFFFFFFF) return U32((uint)v);'#10'char[] b = new char[20];'#10'int i = 20;'#10,
    'while (v > 0xFFFFFFFF) { i--; b[i] = (char)(''0'' + (int)(v % 10)); v = v / 10; }'#10'uint w = (uint)v;'#10'while (w != 0) { i--; b[i] = (char)(''0'' + w % 10); w = w / 10; }'#10'return new string(b, i, 20 - i);'#10'}'#10'internal static string I64(long v)'#10'{'#10,
    'if (v >= 0) return U64((ulong)v);'#10'if (v == long.MinValue) return "-9223372036854775808";'#10'return __Rt.Concat2("-", U64((ulong)(-v)));'#10'}'#10'internal static string Hex(ulong v, int bits, int width, bool upper)'#10'{'#10,
    'string d = upper ? "0123456789ABCDEF" : "0123456789abcdef";'#10'if (bits < 64) v = v & ((1UL << bits) - 1);'#10'char[] b = new char[16];'#10'int i = 16;'#10'do { i--; b[i] = d[(int)(v & 15)]; v = v >> 4; } while (v != 0);'#10,
    'string s = new string(b, i, 16 - i);'#10'return width > s.Length ? s.PadLeft(width, ''0'') : s;'#10'}'#10'internal static string Group(string digits)'#10'{'#10'int n = digits.Length;'#10'if (n <= 3) return digits;'#10,
    'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'for (int i = 0; i < n; i++)'#10'{'#10'if (i > 0 && (n - i) % 3 == 0) sb.Append('','');'#10'sb.Append(digits[i]);'#10'}'#10'return sb.ToString();'#10'}'#10#10,
    'internal static string FmtInt(long v, bool unsigned, int bits, string f)'#10'{'#10'if (f == null || f.Length == 0) return unsigned ? U64((ulong)v) : I64(v);'#10'char c = f[0];'#10'int prec = -1;'#10'if (f.Length > 1)'#10'{'#10'prec = 0;'#10,
    'for (int i = 1; i < f.Length; i++)'#10'{'#10'if (f[i] < ''0'' || f[i] > ''9'') return Custom(unsigned ? (double)(ulong)v : (double)v, f);'#10'prec = prec * 10 + (f[i] - ''0'');'#10'}'#10'}'#10'if (c == ''X'' || c == ''x'') return Hex((ulong)v, bits, prec, c == ''X'');'#10,
    'if (c == ''D'' || c == ''d'')'#10'{'#10'bool neg = !unsigned && v < 0;'#10'string s = unsigned ? U64((ulong)v) : U64(neg ? (ulong)(-v) : (ulong)v);'#10'if (prec > s.Length) s = s.PadLeft(prec, ''0'');'#10'return neg ? "-" + s : s;'#10'}'#10,
    'if (c == ''G'' || c == ''g'') return unsigned ? U64((ulong)v) : I64(v);'#10'if (c == ''N'' || c == ''n'' || c == ''F'' || c == ''f'' || c == ''E'' || c == ''e'' || c == ''P'' || c == ''p'' || c == ''C'' || c == ''c'' || c == ''R'' || c == ''r'')'#10,
    'return FmtDbl(unsigned ? (double)(ulong)v : (double)v, f, 15);'#10'return Custom(unsigned ? (double)(ulong)v : (double)v, f);'#10'}'#10#10#10#10#10#10'internal static string Digits(double v, int prec, out int e)'#10'{'#10'int p2 = 17;'#10'if (prec > p2) prec = p2;'#10,
    'e = (int)__Rt.Floor(__Rt.Log(v) * 0.43429448190325182765);'#10'long lim = (long)Pow10(p2);'#10#10#10'long m = __Rt.ScaleRound(v, p2 - 1 - e);'#10'if (m >= lim) { e++; m = __Rt.ScaleRound(v, p2 - 1 - e); }'#10,
    'else if (m < lim / 10) { e--; m = __Rt.ScaleRound(v, p2 - 1 - e); }'#10'if (m >= lim) { m = m / 10; e++; }'#10'if (prec < p2)'#10'{'#10'long div = (long)Pow10(p2 - prec);'#10'long q = m / div;'#10'if ((m % div) * 2 >= div) q++;'#10'm = q;'#10,
    'if (m >= (long)Pow10(prec)) { m = m / 10; e++; }'#10'}'#10'string s = U64((ulong)m);'#10'int n = s.Length;'#10'while (n > 1 && s[n - 1] == ''0'') n--;'#10'return s.Substring(0, n);'#10'}'#10'internal static string Special(double v)'#10'{'#10'if (__Rt.IsNaN(v)) return "NaN";'#10,
    'if (v > 1.7976931348623157e308) return "Infinity";'#10'if (v < -1.7976931348623157e308) return "-Infinity";'#10'return null;'#10'}'#10'internal static string Exp(int e, int minDigits, bool upper, bool plus)'#10'{'#10'string s = upper ? "E" : "e";'#10,
    'if (e < 0) { s = s + "-"; e = -e; }'#10'else if (plus) s = s + "+";'#10'string d = U32((uint)e);'#10'while (d.Length < minDigits) d = "0" + d;'#10'return s + d;'#10'}'#10#10'internal static string General(double v, int prec, bool upper)'#10'{'#10'string sp = Special(v);'#10,
    'if (sp != null) return sp;'#10'if (v == 0) return "0";'#10'bool neg = v < 0;'#10'if (neg) v = -v;'#10'int e;'#10'string d = Digits(v, prec, out e);'#10'string r;'#10'if (e > -5 && e < prec)'#10'{'#10'if (e >= 0)'#10'{'#10,
    'if (d.Length <= e + 1) r = d + new string(''0'', e + 1 - d.Length);'#10'else r = d.Substring(0, e + 1) + "." + d.Substring(e + 1);'#10'}'#10'else r = "0." + new string(''0'', -e - 1) + d;'#10'}'#10'else'#10'{'#10'r = d.Substring(0, 1);'#10,
    'if (d.Length > 1) r = r + "." + d.Substring(1);'#10'r = r + Exp(e, 2, upper, true);'#10'}'#10'return neg ? "-" + r : r;'#10'}'#10#10'internal static string Fixed(double v, int dec, bool group)'#10'{'#10'string sp = Special(v);'#10'if (sp != null) return sp;'#10,
    'bool neg = v < 0;'#10'if (neg) v = -v;'#10'string ip, fp = "";'#10'if (v == 0) { ip = "0"; fp = new string(''0'', dec); }'#10'else'#10'{'#10#10'int e;'#10'string d = Digits(v, 15, out e);'#10'int keep = e + 1 + dec;'#10'char[] b = new char[keep > 0 ? keep + 1 : 1];'#10'int n = 0;'#10,
    'if (keep > 0)'#10'{'#10'b[0] = ''0'';'#10'for (int i = 0; i < keep; i++) b[i + 1] = i < d.Length ? d[i] : ''0'';'#10'n = keep + 1;'#10'if (keep < d.Length && d[keep] >= ''5'')'#10'{'#10'int j = keep;'#10'while (b[j] == ''9'') { b[j] = ''0''; j--; }'#10'b[j]++;'#10'}'#10'}'#10,
    'else if (keep == 0 && d[0] >= ''5'') { b[0] = ''1''; n = 1; }'#10'string all = n > 0 ? new string(b, 0, n) : "0";'#10#10'if (keep < 0 || (keep == 0 && n == 0)) all = "0";'#10'if (keep == 0 && n == 1) all = "1";'#10'while (all.Length < dec + 1) all = "0" + all;'#10,
    'ip = all.Substring(0, all.Length - dec);'#10'fp = all.Substring(all.Length - dec);'#10'int z = 0;'#10'while (z < ip.Length - 1 && ip[z] == ''0'') z++;'#10'ip = ip.Substring(z);'#10'}'#10'if (group) ip = Group(ip);'#10'string res = dec > 0 ? ip + "." + fp : ip;'#10'if (neg)'#10,
    '{'#10'bool zero = true;'#10'for (int i = 0; i < res.Length; i++) if (res[i] >= ''1'' && res[i] <= ''9'') zero = false;'#10'if (!zero) res = "-" + res;'#10'}'#10'return res;'#10'}'#10'internal static string Sci(double v, int dec, bool upper)'#10'{'#10'string sp = Special(v);'#10,
    'if (sp != null) return sp;'#10'bool neg = v < 0;'#10'if (neg) v = -v;'#10'string r;'#10'if (v == 0) r = (dec > 0 ? "0." + new string(''0'', dec) : "0") + Exp(0, 3, upper, true);'#10'else'#10'{'#10'int e;'#10'string d = Digits(v, dec + 1, out e);'#10,
    'if (d.Length < dec + 1) d = d + new string(''0'', dec + 1 - d.Length);'#10'r = d.Substring(0, 1);'#10'if (dec > 0) r = r + "." + d.Substring(1);'#10'r = r + Exp(e, 3, upper, true);'#10'}'#10'return neg ? "-" + r : r;'#10'}'#10,
    'internal static string FmtDbl(double v, string f, int defPrec)'#10'{'#10'if (f == null || f.Length == 0) return General(v, defPrec, true);'#10'char c = f[0];'#10'int prec = -1;'#10'if (f.Length > 1)'#10'{'#10'prec = 0;'#10'for (int i = 1; i < f.Length; i++)'#10'{'#10,
    'if (f[i] < ''0'' || f[i] > ''9'') return Custom(v, f);'#10'prec = prec * 10 + (f[i] - ''0'');'#10'}'#10'}'#10'switch (c)'#10'{'#10'case ''G'': case ''g'': return General(v, prec <= 0 ? defPrec : prec, c == ''G'');'#10'case ''R'': case ''r'': return General(v, 17, true);'#10,
    'case ''F'': case ''f'': return Fixed(v, prec < 0 ? 2 : prec, false);'#10'case ''N'': case ''n'': return Fixed(v, prec < 0 ? 2 : prec, true);'#10'case ''E'': case ''e'': return Sci(v, prec < 0 ? 6 : prec, c == ''E'');'#10,
    'case ''P'': case ''p'': return Fixed(v * 100, prec < 0 ? 2 : prec, true) + " %";'#10'case ''C'': case ''c'':'#10'{'#10#10'string m = Fixed(v, prec < 0 ? 2 : prec, true);'#10'return m.Length > 0 && m[0] == ''-'' ? "(\u00a4" + m.Substring(1) + ")" : "\u00a4" + m;'#10'}'#10'}'#10,
    'return Custom(v, f);'#10'}'#10#10'internal static string Custom(double v, string f)'#10'{'#10'string sp = Special(v);'#10'if (sp != null) return sp;'#10'int semi = f.IndexOf('';'');'#10'if (semi >= 0)'#10'{'#10'string[] parts = f.Split('';'');'#10,
    'if (v < 0 && parts.Length > 1 && parts[1].Length > 0) return Custom(-v, parts[1]);'#10'if (v == 0 && parts.Length > 2 && parts[2].Length > 0) return Custom(v, parts[2]);'#10'f = parts[0];'#10'}'#10'int intZeros = 0, decZeros = 0, decHash = 0;'#10,
    'bool group = false, pct = false, inDec = false, sawDigit = false, sci = false;'#10'for (int i = 0; i < f.Length; i++)'#10'{'#10'char c = f[i];'#10'if (c == ''\'''' || c == ''"'') { i++; while (i < f.Length && f[i] != c) i++; continue; }'#10,
    'if (c == ''\\'') { i++; continue; }'#10'if (c == ''E'' || c == ''e'') { if (sawDigit) sci = true; continue; }'#10'if (c == ''0'') { sawDigit = true; if (inDec) decZeros++; else intZeros++; }'#10'else if (c == ''#'') { sawDigit = true; if (inDec) decHash++; }'#10,
    'else if (c == ''.'') inDec = true;'#10'else if (c == '','' && !inDec && sawDigit) group = true;'#10'else if (c == ''%'') pct = true;'#10'}'#10'if (!sawDigit) return f;'#10'if (sci) return Sci(v, decZeros + decHash, true);'#10'if (pct) v = v * 100;'#10'bool neg = v < 0;'#10,
    'string num = Fixed(neg ? -v : v, decZeros + decHash, false);'#10'string ip = num, fp = "";'#10'int dot = num.IndexOf(''.'');'#10'if (dot >= 0) { ip = num.Substring(0, dot); fp = num.Substring(dot + 1); }'#10'int keep = fp.Length;'#10,
    'while (keep > decZeros && fp[keep - 1] == ''0'') keep--;'#10'fp = fp.Substring(0, keep);'#10'if (ip == "0" && intZeros == 0) ip = "";'#10'if (ip.Length < intZeros) ip = new string(''0'', intZeros - ip.Length) + ip;'#10'if (group) ip = Group(ip);'#10,
    'string body = fp.Length > 0 ? ip + "." + fp : ip;'#10'if (body.Length == 0) body = "0";'#10#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'bool placed = false;'#10'for (int i = 0; i < f.Length; i++)'#10'{'#10'char c = f[i];'#10,
    'if (c == ''\'''' || c == ''"'') { i++; while (i < f.Length && f[i] != c) { sb.Append(f[i]); i++; } continue; }'#10'if (c == ''\\'') { i++; if (i < f.Length) sb.Append(f[i]); continue; }'#10'if (c == ''0'' || c == ''#'' || c == ''.'' || c == '','')'#10'{'#10,
    'if (!placed) { sb.Append(body); placed = true; }'#10'continue;'#10'}'#10'sb.Append(c);'#10'}'#10'string r = sb.ToString();'#10'bool zero = true;'#10'for (int i = 0; i < body.Length; i++) if (body[i] >= ''1'' && body[i] <= ''9'') zero = false;'#10,
    'return neg && !zero ? "-" + r : r;'#10'}'#10#10#10'internal static bool ParseLong(string s, out long r, bool unsigned, bool hex)'#10'{'#10'r = 0;'#10'if (s == null) return false;'#10'int i = 0, n = s.Length;'#10'while (i < n && Char.IsWhiteSpace(s[i])) i++;'#10,
    'while (n > i && Char.IsWhiteSpace(s[n - 1])) n--;'#10'bool neg = false;'#10'if (!hex && i < n && (s[i] == ''-'' || s[i] == ''+'')) { neg = s[i] == ''-''; i++; }'#10'if (i >= n) return false;'#10'ulong v = 0;'#10'for (; i < n; i++)'#10'{'#10'char c = s[i];'#10'int d;'#10,
    'if (c >= ''0'' && c <= ''9'') d = c - ''0'';'#10'else if (hex && c >= ''a'' && c <= ''f'') d = c - ''a'' + 10;'#10'else if (hex && c >= ''A'' && c <= ''F'') d = c - ''A'' + 10;'#10'else return false;'#10'ulong b = hex ? 16UL : 10UL;'#10,
    'if (v > (0xFFFFFFFFFFFFFFFFUL - (ulong)d) / b) { r = neg ? -1 : 1; return false; }'#10'v = v * b + (ulong)d;'#10'}'#10'if (hex || unsigned) { if (neg && v != 0) { r = -1; return false; } r = (long)v; return true; }'#10,
    'if (neg) { if (v > 9223372036854775808UL) { r = -1; return false; } r = -(long)v; }'#10'else { if (v > 9223372036854775807UL) { r = 1; return false; } r = (long)v; }'#10'return true;'#10'}'#10#10,
    'internal static long ParseInt(string s, long min, long max, string tn)'#10'{'#10'if (s == null) throw new ArgumentNullException("s");'#10'long v;'#10'bool ok = ParseLong(s, out v, min == 0, false);'#10,
    'if (!ok && v == 0) throw new FormatException("Le format de la cha\u00eene d''entr\u00e9e ''" + s + "'' est incorrect.");'#10,
    'if (!ok || v < min || v > max) throw new OverflowException("La valeur \u00e9tait trop grande ou trop petite pour un " + tn + ".");'#10'return v;'#10'}'#10'internal static bool TryInt(string s, long min, long max, out long v)'#10'{'#10,
    'if (!ParseLong(s, out v, min == 0, false) || v < min || v > max) { v = 0; return false; }'#10'return true;'#10'}'#10'internal static bool TryDouble(string s, out double r)'#10'{'#10'r = 0;'#10'if (s == null) return false;'#10's = s.Trim();'#10'int i = 0, n = s.Length;'#10,
    'if (n == 0) return false;'#10'bool neg = false;'#10'if (s[0] == ''-'' || s[0] == ''+'') { neg = s[0] == ''-''; i++; }'#10'string rest = s.Substring(i).ToLower();'#10,
    'if (rest == "infinity" || rest == "\u221e") { double one = 1.0; r = one / 0.0; if (neg) r = -r; return true; }'#10'if (rest == "nan") { r = 0.0 / 0.0; return true; }'#10'long m = 0;'#10'int exp = 0, digits = 0;'#10'bool any = false, dot = false;'#10,
    'for (; i < n; i++)'#10'{'#10'char c = s[i];'#10'if (c >= ''0'' && c <= ''9'')'#10'{'#10'any = true;'#10'if (digits < 18) { m = m * 10 + (c - ''0''); if (m != 0) digits++; if (dot) exp--; }'#10'else if (!dot) exp++;'#10'}'#10'else if ((c == ''.'' || c == '','') && !dot) dot = true;'#10,
    'else if (c == '','' && !dot) { }'#10'else break;'#10'}'#10'if (!any) return false;'#10'if (i < n && (s[i] == ''e'' || s[i] == ''E''))'#10'{'#10'i++;'#10'bool en = false;'#10'if (i < n && (s[i] == ''-'' || s[i] == ''+'')) { en = s[i] == ''-''; i++; }'#10'if (i >= n) return false;'#10,
    'int ev = 0;'#10'for (; i < n; i++)'#10'{'#10'if (s[i] < ''0'' || s[i] > ''9'') return false;'#10'if (ev < 10000) ev = ev * 10 + (s[i] - ''0'');'#10'}'#10'exp += en ? -ev : ev;'#10'}'#10'if (i < n) return false;'#10#10'double d = m == 0 ? 0.0 : __Rt.ScaleX(m, exp);'#10'r = neg ? -d : d;'#10,
    'return true;'#10'}'#10'internal static double ParseDouble(string s)'#10'{'#10'if (s == null) throw new ArgumentNullException("s");'#10'double r;'#10,
    'if (!TryDouble(s, out r)) throw new FormatException("Le format de la cha\u00eene d''entr\u00e9e ''" + s + "'' est incorrect.");'#10'return r;'#10'}'#10'}'#10#10'public struct SByte : IComparable, IComparable<sbyte>, IEquatable<sbyte>, IFormattable'#10'{'#10,
    'public const sbyte MaxValue = 127;'#10'public const sbyte MinValue = -128;'#10'public override string ToString() { return __Num.I32(this); }'#10'public string ToString(string format) { return __Num.FmtInt(this, false, 8, format); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is sbyte && (sbyte)obj == this; }'#10'public bool Equals(sbyte obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return this; }'#10'public int CompareTo(sbyte value) { return this - value; }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((sbyte)obj); }'#10,
    'public static sbyte Parse(string s) { return (sbyte)__Num.ParseInt(s, -128, 127, "SByte"); }'#10'public static bool TryParse(string s, out sbyte result) { long v; bool ok = __Num.TryInt(s, -128, 127, out v); result = (sbyte)v; return ok; }'#10'}'#10,
    'public struct Byte : IComparable, IComparable<byte>, IEquatable<byte>, IFormattable'#10'{'#10'public const byte MaxValue = 255;'#10'public const byte MinValue = 0;'#10'public override string ToString() { return __Num.I32(this); }'#10,
    'public string ToString(string format) { return __Num.FmtInt(this, true, 8, format); }'#10'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10,
    'public override bool Equals(object obj) { return obj is byte && (byte)obj == this; }'#10'public bool Equals(byte obj) { return obj == this; }'#10'public override int GetHashCode() { return this; }'#10,
    'public int CompareTo(byte value) { return this - value; }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((byte)obj); }'#10'public static byte Parse(string s) { return (byte)__Num.ParseInt(s, 0, 255, "Byte"); }'#10,
    'public static bool TryParse(string s, out byte result) { long v; bool ok = __Num.TryInt(s, 0, 255, out v); result = (byte)v; return ok; }'#10'}'#10'public struct Int16 : IComparable, IComparable<short>, IEquatable<short>, IFormattable'#10'{'#10,
    'public const short MaxValue = 32767;'#10'public const short MinValue = -32768;'#10'public override string ToString() { return __Num.I32(this); }'#10'public string ToString(string format) { return __Num.FmtInt(this, false, 16, format); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is short && (short)obj == this; }'#10'public bool Equals(short obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return this; }'#10'public int CompareTo(short value) { return this - value; }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((short)obj); }'#10,
    'public static short Parse(string s) { return (short)__Num.ParseInt(s, -32768, 32767, "Int16"); }'#10,
    'public static bool TryParse(string s, out short result) { long v; bool ok = __Num.TryInt(s, -32768, 32767, out v); result = (short)v; return ok; }'#10'}'#10'public struct UInt16 : IComparable, IComparable<ushort>, IEquatable<ushort>, IFormattable'#10,
    '{'#10'public const ushort MaxValue = 65535;'#10'public const ushort MinValue = 0;'#10'public override string ToString() { return __Num.I32(this); }'#10'public string ToString(string format) { return __Num.FmtInt(this, true, 16, format); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is ushort && (ushort)obj == this; }'#10'public bool Equals(ushort obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return this; }'#10'public int CompareTo(ushort value) { return this - value; }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((ushort)obj); }'#10,
    'public static ushort Parse(string s) { return (ushort)__Num.ParseInt(s, 0, 65535, "UInt16"); }'#10'public static bool TryParse(string s, out ushort result) { long v; bool ok = __Num.TryInt(s, 0, 65535, out v); result = (ushort)v; return ok; }'#10,
    '}'#10'public struct Int32 : IComparable, IComparable<int>, IEquatable<int>, IFormattable'#10'{'#10'public const int MaxValue = 2147483647;'#10'public const int MinValue = -2147483648;'#10'public override string ToString() { return __Num.I32(this); }'#10,
    'public string ToString(string format) { return __Num.FmtInt(this, false, 32, format); }'#10'public string ToString(IFormatProvider p) { return __Num.I32(this); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is int && (int)obj == this; }'#10'public bool Equals(int obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return this; }'#10'public int CompareTo(int value) { return this < value ? -1 : (this > value ? 1 : 0); }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((int)obj); }'#10,
    'public static int Parse(string s) { return (int)__Num.ParseInt(s, -2147483648, 2147483647, "Int32"); }'#10'public static int Parse(string s, IFormatProvider p) { return Parse(s); }'#10,
    'public static int Parse(string s, System.Globalization.NumberStyles style)'#10'{'#10'if ((style & System.Globalization.NumberStyles.HexNumber) == System.Globalization.NumberStyles.HexNumber)'#10'{'#10'long v;'#10,
    'if (!__Num.ParseLong(s, out v, true, true) || v > 0xFFFFFFFFL) throw new FormatException();'#10'return (int)v;'#10'}'#10'return Parse(s);'#10'}'#10,
    'public static bool TryParse(string s, out int result) { long v; bool ok = __Num.TryInt(s, -2147483648, 2147483647, out v); result = (int)v; return ok; }'#10,
    'public static bool TryParse(string s, System.Globalization.NumberStyles style, IFormatProvider p, out int result) { return TryParse(s, out result); }'#10'public static int Max(int a, int b) { return a > b ? a : b; }'#10,
    'public static int Min(int a, int b) { return a < b ? a : b; }'#10'public static int Abs(int a) { return Math.Abs(a); }'#10'}'#10'public struct UInt32 : IComparable, IComparable<uint>, IEquatable<uint>, IFormattable'#10'{'#10,
    'public const uint MaxValue = 4294967295;'#10'public const uint MinValue = 0;'#10'public override string ToString() { return __Num.U32(this); }'#10'public string ToString(string format) { return __Num.FmtInt(this, true, 32, format); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is uint && (uint)obj == this; }'#10'public bool Equals(uint obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return (int)this; }'#10'public int CompareTo(uint value) { return this < value ? -1 : (this > value ? 1 : 0); }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((uint)obj); }'#10,
    'public static uint Parse(string s) { return (uint)__Num.ParseInt(s, 0, 4294967295, "UInt32"); }'#10,
    'public static bool TryParse(string s, out uint result) { long v; bool ok = __Num.TryInt(s, 0, 4294967295, out v); result = (uint)v; return ok; }'#10'}'#10'public struct Int64 : IComparable, IComparable<long>, IEquatable<long>, IFormattable'#10'{'#10,
    'public const long MaxValue = 9223372036854775807;'#10'public const long MinValue = -9223372036854775808;'#10'public override string ToString() { return __Num.I64(this); }'#10,
    'public string ToString(string format) { return __Num.FmtInt(this, false, 64, format); }'#10'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10,
    'public override bool Equals(object obj) { return obj is long && (long)obj == this; }'#10'public bool Equals(long obj) { return obj == this; }'#10'public override int GetHashCode() { return __Rt.Hash8(this); }'#10,
    'public int CompareTo(long value) { return this < value ? -1 : (this > value ? 1 : 0); }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((long)obj); }'#10'public static long Parse(string s)'#10'{'#10'long v;'#10,
    'if (s == null) throw new ArgumentNullException("s");'#10'if (!__Num.ParseLong(s, out v, false, false))'#10'{'#10'if (v == 0) throw new FormatException("Le format de la cha\u00eene d''entr\u00e9e ''" + s + "'' est incorrect.");'#10,
    'throw new OverflowException("La valeur \u00e9tait trop grande ou trop petite pour un Int64.");'#10'}'#10'return v;'#10'}'#10,
    'public static bool TryParse(string s, out long result) { bool ok = __Num.ParseLong(s, out result, false, false); if (!ok) result = 0; return ok; }'#10'}'#10'public struct UInt64 : IComparable, IComparable<ulong>, IEquatable<ulong>, IFormattable'#10'{'#10,
    'public const ulong MaxValue = 18446744073709551615;'#10'public const ulong MinValue = 0;'#10'public override string ToString() { return __Num.U64(this); }'#10'public string ToString(string format) { return __Num.FmtInt((long)this, true, 64, format); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public override bool Equals(object obj) { return obj is ulong && (ulong)obj == this; }'#10'public bool Equals(ulong obj) { return obj == this; }'#10,
    'public override int GetHashCode() { return __Rt.Hash8((long)this); }'#10'public int CompareTo(ulong value) { return this < value ? -1 : (this > value ? 1 : 0); }'#10,
    'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((ulong)obj); }'#10'public static ulong Parse(string s)'#10'{'#10'long v;'#10'if (s == null) throw new ArgumentNullException("s");'#10'if (!__Num.ParseLong(s, out v, true, false))'#10'{'#10,
    'if (v == 0) throw new FormatException("Le format de la cha\u00eene d''entr\u00e9e ''" + s + "'' est incorrect.");'#10'throw new OverflowException("La valeur \u00e9tait trop grande ou trop petite pour un UInt64.");'#10'}'#10'return (ulong)v;'#10'}'#10,
    'public static bool TryParse(string s, out ulong result) { long v; bool ok = __Num.ParseLong(s, out v, true, false); result = ok ? (ulong)v : 0; return ok; }'#10'}'#10,
    'public struct Single : IComparable, IComparable<float>, IEquatable<float>, IFormattable'#10'{'#10'public const float MaxValue = 3.40282347E+38f;'#10'public const float MinValue = -3.40282347E+38f;'#10'public const float Epsilon = 1.401298E-45f;'#10,
    'public static readonly float PositiveInfinity = 1.0f / 0.0f;'#10'public static readonly float NegativeInfinity = -1.0f / 0.0f;'#10'public static readonly float NaN = 0.0f / 0.0f;'#10,
    'public override string ToString() { return __Num.General(this, 7, true); }'#10'public string ToString(string format) { return __Num.FmtDbl(this, format, 7); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public string ToString(IFormatProvider p) { return ToString(); }'#10'public override bool Equals(object obj) { return obj is float && (float)obj == this; }'#10,
    'public bool Equals(float obj) { return obj == this; }'#10'public override int GetHashCode() { return __Rt.Hash8(__Rt.DoubleBits(this)); }'#10'public int CompareTo(float value) { return __Rt.CmpR8(this, value); }'#10,
    'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((float)obj); }'#10'public static bool IsNaN(float f) { return __Rt.IsNaN(f); }'#10,
    'public static bool IsInfinity(float f) { return !__Rt.IsNaN(f) && (f > 3.40282347E+38f || f < -3.40282347E+38f); }'#10'public static bool IsPositiveInfinity(float f) { return f > 3.40282347E+38f; }'#10,
    'public static bool IsNegativeInfinity(float f) { return f < -3.40282347E+38f; }'#10'public static bool IsFinite(float f) { return !IsNaN(f) && !IsInfinity(f); }'#10'public static float Parse(string s) { return (float)__Num.ParseDouble(s); }'#10,
    'public static float Parse(string s, IFormatProvider p) { return (float)__Num.ParseDouble(s); }'#10'public static bool TryParse(string s, out float result) { double d; bool ok = __Num.TryDouble(s, out d); result = (float)d; return ok; }'#10'}'#10,
    'public struct Double : IComparable, IComparable<double>, IEquatable<double>, IFormattable'#10'{'#10'public const double MaxValue = 1.7976931348623157E+308;'#10'public const double MinValue = -1.7976931348623157E+308;'#10,
    'public const double Epsilon = 4.94065645841247E-324;'#10'public static readonly double PositiveInfinity = 1.0 / 0.0;'#10'public static readonly double NegativeInfinity = -1.0 / 0.0;'#10'public static readonly double NaN = 0.0 / 0.0;'#10,
    'public override string ToString() { return __Num.General(this, 15, true); }'#10'public string ToString(string format) { return __Num.FmtDbl(this, format, 15); }'#10,
    'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public string ToString(IFormatProvider p) { return ToString(); }'#10'public override bool Equals(object obj) { return obj is double && (double)obj == this; }'#10,
    'public bool Equals(double obj) { return obj == this || (__Rt.IsNaN(obj) && __Rt.IsNaN(this)); }'#10'public override int GetHashCode() { return __Rt.Hash8(__Rt.DoubleBits(this)); }'#10,
    'public int CompareTo(double value) { return __Rt.CmpR8(this, value); }'#10'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((double)obj); }'#10'public static bool IsNaN(double d) { return __Rt.IsNaN(d); }'#10,
    'public static bool IsInfinity(double d) { return !__Rt.IsNaN(d) && (d > MaxValue || d < MinValue); }'#10'public static bool IsPositiveInfinity(double d) { return d > MaxValue; }'#10,
    'public static bool IsNegativeInfinity(double d) { return d < MinValue; }'#10'public static bool IsFinite(double d) { return !IsNaN(d) && !IsInfinity(d); }'#10'public static double Parse(string s) { return __Num.ParseDouble(s); }'#10,
    'public static double Parse(string s, IFormatProvider p) { return __Num.ParseDouble(s); }'#10'public static bool TryParse(string s, out double result) { return __Num.TryDouble(s, out result); }'#10,
    'public static bool TryParse(string s, System.Globalization.NumberStyles style, IFormatProvider p, out double result) { return __Num.TryDouble(s, out result); }'#10'}'#10#10#10#10#10'public static class Math'#10'{'#10,
    'public const double PI = 3.14159265358979323846;'#10'public const double E = 2.7182818284590452354;'#10'public const double Tau = 6.283185307179586476925;'#10,
    'public static int Abs(int value) { if (value < 0) { if (value == int.MinValue) throw new OverflowException("La n\u00e9gation de la valeur minimale d''un nombre en compl\u00e9ment \u00e0 deux n''est pas valide."); return -value; } return value',
    '; }'#10'public static long Abs(long value) { if (value < 0) { if (value == long.MinValue) throw new OverflowException(); return -value; } return value; }'#10'public static short Abs(short value) { return (short)(value < 0 ? -value : value); }'#10,
    'public static sbyte Abs(sbyte value) { return (sbyte)(value < 0 ? -value : value); }'#10'public static double Abs(double value) { return __Rt.FAbs(value); }'#10'public static float Abs(float value) { return (float)__Rt.FAbs(value); }'#10,
    'public static int Max(int a, int b) { return a > b ? a : b; }'#10'public static long Max(long a, long b) { return a > b ? a : b; }'#10'public static uint Max(uint a, uint b) { return a > b ? a : b; }'#10,
    'public static ulong Max(ulong a, ulong b) { return a > b ? a : b; }'#10'public static double Max(double a, double b) { if (__Rt.IsNaN(a)) return a; return a > b ? a : b; }'#10'public static float Max(float a, float b) { return a > b ? a : b; }'#10,
    'public static byte Max(byte a, byte b) { return a > b ? a : b; }'#10'public static short Max(short a, short b) { return a > b ? a : b; }'#10'public static int Min(int a, int b) { return a < b ? a : b; }'#10,
    'public static long Min(long a, long b) { return a < b ? a : b; }'#10'public static uint Min(uint a, uint b) { return a < b ? a : b; }'#10'public static ulong Min(ulong a, ulong b) { return a < b ? a : b; }'#10,
    'public static double Min(double a, double b) { if (__Rt.IsNaN(a)) return a; return a < b ? a : b; }'#10'public static float Min(float a, float b) { return a < b ? a : b; }'#10'public static byte Min(byte a, byte b) { return a < b ? a : b; }'#10,
    'public static short Min(short a, short b) { return a < b ? a : b; }'#10'public static int Clamp(int value, int min, int max) { if (min > max) throw new ArgumentException("min > max"); return value < min ? min : (value > max ? max : value); }'#10,
    'public static long Clamp(long value, long min, long max) { return value < min ? min : (value > max ? max : value); }'#10,
    'public static double Clamp(double value, double min, double max) { return value < min ? min : (value > max ? max : value); }'#10,
    'public static float Clamp(float value, float min, float max) { return value < min ? min : (value > max ? max : value); }'#10'public static int Sign(int value) { return value < 0 ? -1 : (value > 0 ? 1 : 0); }'#10,
    'public static int Sign(long value) { return value < 0 ? -1 : (value > 0 ? 1 : 0); }'#10'public static int Sign(double value)'#10'{'#10'if (__Rt.IsNaN(value)) throw new ArithmeticException("La fonction n''accepte pas les valeurs NaN.");'#10,
    'return value < 0 ? -1 : (value > 0 ? 1 : 0);'#10'}'#10'public static int Sign(float value) { return Sign((double)value); }'#10'public static double Sqrt(double d) { return d < 0 ? 0.0 / 0.0 : __Rt.Sqrt(d); }'#10,
    'public static double Cbrt(double d) { if (d == 0) return d; double r = Pow(Abs(d), 1.0 / 3.0); r = r - (r * r * r - Abs(d)) / (3 * r * r); return d < 0 ? -r : r; }'#10'public static double Sin(double a) { return __Rt.Sin(a); }'#10,
    'public static double Cos(double a) { return __Rt.Cos(a); }'#10'public static double Tan(double a) { return __Rt.Tan(a); }'#10'public static double Atan(double d) { return __Rt.Atan(d); }'#10,
    'public static double Atan2(double y, double x) { return __Rt.Atan2(y, x); }'#10'public static double Asin(double d) { if (d < -1 || d > 1) return 0.0 / 0.0; return __Rt.Atan2(d, __Rt.Sqrt(1 - d * d)); }'#10,
    'public static double Acos(double d) { if (d < -1 || d > 1) return 0.0 / 0.0; return __Rt.Atan2(__Rt.Sqrt(1 - d * d), d); }'#10'public static double Sinh(double x) { double e = Exp(x); return (e - 1 / e) / 2; }'#10,
    'public static double Cosh(double x) { double e = Exp(x); return (e + 1 / e) / 2; }'#10'public static double Tanh(double x) { if (x > 20) return 1; if (x < -20) return -1; double e = Exp(2 * x); return (e - 1) / (e + 1); }'#10,
    'public static double Exp(double d)'#10'{'#10'if (__Rt.IsNaN(d)) return d;'#10'if (d > 709.8) return 1.0 / 0.0;'#10'if (d < -745.2) return 0;'#10'return __Rt.Exp(d);'#10'}'#10'public static double Log(double d)'#10'{'#10'if (__Rt.IsNaN(d) || d < 0) return 0.0 / 0.0;'#10,
    'if (d == 0) return -1.0 / 0.0;'#10'return __Rt.Log(d);'#10'}'#10'public static double Log(double a, double newBase) { return Log(a) / Log(newBase); }'#10'public static double Log10(double d) { return Log(d) * 0.43429448190325182765; }'#10,
    'public static double Log2(double d) { return Log(d) * 1.44269504088896340736; }'#10'public static double Pow(double x, double y)'#10'{'#10'if (y == 0) return 1;'#10'if (__Rt.IsNaN(x) || __Rt.IsNaN(y)) return 0.0 / 0.0;'#10,
    'if (y == __Rt.Truncate(y) && __Rt.FAbs(y) < 2147483647.0)'#10'{'#10'long n = (long)y;'#10'bool inv = n < 0;'#10'if (inv) n = -n;'#10'double r = 1, b = x;'#10'while (n != 0)'#10'{'#10'if ((n & 1) != 0) r *= b;'#10'b *= b;'#10'n >>= 1;'#10'}'#10'return inv ? 1 / r : r;'#10'}'#10,
    'if (x < 0) return 0.0 / 0.0;'#10'if (x == 0) return y > 0 ? 0 : 1.0 / 0.0;'#10'if (y == 0.5 && x > 0) return __Rt.Sqrt(x);'#10'return Exp(y * __Rt.Log(x));'#10'}'#10'public static double Floor(double d) { return __Rt.Floor(d); }'#10,
    'public static double Ceiling(double a) { return __Rt.Ceiling(a); }'#10'public static double Truncate(double d) { return __Rt.Truncate(d); }'#10'public static double Round(double a) { return __Rt.RoundEven(a); }'#10,
    'public static double Round(double value, MidpointRounding mode)'#10'{'#10'switch (mode)'#10'{'#10'case MidpointRounding.AwayFromZero:'#10'{'#10'double f = __Rt.Floor(__Rt.FAbs(value) + 0.5);'#10'return value < 0 ? -f : f;'#10'}'#10,
    'case MidpointRounding.ToZero: return __Rt.Truncate(value);'#10'case MidpointRounding.ToNegativeInfinity: return __Rt.Floor(value);'#10'case MidpointRounding.ToPositiveInfinity: return __Rt.Ceiling(value);'#10'}'#10'return __Rt.RoundEven(value);'#10'}'#10,
    'public static double Round(double value, int digits) { return Round(value, digits, MidpointRounding.ToEven); }'#10'public static double Round(double value, int digits, MidpointRounding mode)'#10'{'#10,
    'if (digits < 0 || digits > 15) throw new ArgumentOutOfRangeException("digits");'#10'if (__Rt.FAbs(value) >= 1e16) return value;'#10'double p = __Num.Pow10(digits);'#10'double s = value * p;'#10'double r = Round(s, mode);'#10'return r / p;'#10'}'#10,
    'public static float Round(float x) { return (float)__Rt.RoundEven(x); }'#10'public static double IEEERemainder(double x, double y) { return x - y * __Rt.RoundEven(x / y); }'#10'public static long BigMul(int a, int b) { return (long)a * b; }'#10,
    'public static int DivRem(int a, int b, out int result) { result = a % b; return a / b; }'#10'public static long DivRem(long a, long b, out long result) { result = a % b; return a / b; }'#10,
    'public static double FusedMultiplyAdd(double x, double y, double z) { return x * y + z; }'#10'public static double CopySign(double x, double y) { double a = __Rt.FAbs(x); return y < 0 ? -a : a; }'#10,
    'public static double MaxMagnitude(double x, double y) { return __Rt.FAbs(x) >= __Rt.FAbs(y) ? x : y; }'#10'public static double MinMagnitude(double x, double y) { return __Rt.FAbs(x) <= __Rt.FAbs(y) ? x : y; }'#10'}'#10'public static class MathF'#10'{'#10,
    'public const float PI = 3.14159265f;'#10'public const float E = 2.71828183f;'#10'public static float Sqrt(float x) { return (float)Math.Sqrt(x); }'#10'public static float Sin(float x) { return (float)Math.Sin(x); }'#10,
    'public static float Cos(float x) { return (float)Math.Cos(x); }'#10'public static float Tan(float x) { return (float)Math.Tan(x); }'#10'public static float Atan2(float y, float x) { return (float)Math.Atan2(y, x); }'#10,
    'public static float Abs(float x) { return Math.Abs(x); }'#10'public static float Pow(float x, float y) { return (float)Math.Pow(x, y); }'#10'public static float Floor(float x) { return (float)Math.Floor(x); }'#10,
    'public static float Ceiling(float x) { return (float)Math.Ceiling(x); }'#10'public static float Round(float x) { return (float)Math.Round(x); }'#10'public static float Max(float a, float b) { return a > b ? a : b; }'#10,
    'public static float Min(float a, float b) { return a < b ? a : b; }'#10'}'#10#10#10#10#10'public class Random'#10'{'#10'int[] _seed;'#10'int _inext, _inextp;'#10'public Random() : this(Environment.TickCount) { }'#10'public Random(int Seed)'#10'{'#10'_seed = new int[56];'#10,
    'int subtraction = (Seed == int.MinValue) ? int.MaxValue : Math.Abs(Seed);'#10'int mj = 161803398 - subtraction;'#10'_seed[55] = mj;'#10'int mk = 1;'#10'for (int i = 1; i < 55; i++)'#10'{'#10'int ii = (21 * i) % 55;'#10'_seed[ii] = mk;'#10'mk = mj - mk;'#10,
    'if (mk < 0) mk += int.MaxValue;'#10'mj = _seed[ii];'#10'}'#10'for (int k = 1; k < 5; k++)'#10'for (int i = 1; i < 56; i++)'#10'{'#10'_seed[i] -= _seed[1 + (i + 30) % 55];'#10'if (_seed[i] < 0) _seed[i] += int.MaxValue;'#10'}'#10'_inext = 0;'#10'_inextp = 21;'#10'}'#10,
    'int InternalSample()'#10'{'#10'int a = _inext, b = _inextp;'#10'if (++a >= 56) a = 1;'#10'if (++b >= 56) b = 1;'#10'int r = _seed[a] - _seed[b];'#10'if (r == int.MaxValue) r--;'#10'if (r < 0) r += int.MaxValue;'#10'_seed[a] = r;'#10'_inext = a;'#10'_inextp = b;'#10'return r;'#10'}'#10,
    'protected virtual double Sample() { return InternalSample() * (1.0 / int.MaxValue); }'#10'double LargeSample()'#10'{'#10'int r = InternalSample();'#10'if (InternalSample() % 2 == 0) r = -r;'#10'double d = r;'#10'd += int.MaxValue - 1;'#10'd /= 2.0 * int.MaxValue - 1;'#10,
    'return d;'#10'}'#10'public virtual int Next() { return InternalSample(); }'#10'public virtual int Next(int maxValue)'#10'{'#10'if (maxValue < 0) throw new ArgumentOutOfRangeException("maxValue");'#10'return (int)(Sample() * maxValue);'#10'}'#10,
    'public virtual int Next(int minValue, int maxValue)'#10'{'#10'if (minValue > maxValue) throw new ArgumentOutOfRangeException("minValue");'#10'long range = (long)maxValue - minValue;'#10'if (range <= int.MaxValue) return (int)(Sample() * range) + minValue;'#10,
    'return (int)((long)(LargeSample() * range) + minValue);'#10'}'#10'public virtual long NextInt64(long minValue, long maxValue) { return minValue + (long)(Sample() * (maxValue - minValue)); }'#10'public virtual double NextDouble() { return Sample(); }'#10,
    'public virtual float NextSingle() { return (float)Sample(); }'#10'public virtual void NextBytes(byte[] buffer)'#10'{'#10'for (int i = 0; i < buffer.Length; i++) buffer[i] = (byte)(InternalSample() % 256);'#10'}'#10,
    'public static Random Shared { get { if (_shared == null) _shared = new Random(); return _shared; } }'#10'static Random _shared;'#10'}'#10#10#10#10#10'public static class Convert'#10'{'#10,
    'public static int ToInt32(string value) { return value == null ? 0 : int.Parse(value); }'#10'public static int ToInt32(string value, int fromBase)'#10'{'#10'if (fromBase == 10) return ToInt32(value);'#10'long r = 0;'#10'string s = value.Trim().ToLower();'#10,
    'if (fromBase == 16 && s.StartsWith("0x")) s = s.Substring(2);'#10'for (int i = 0; i < s.Length; i++)'#10'{'#10'int d = s[i] >= ''a'' ? s[i] - ''a'' + 10 : s[i] - ''0'';'#10'if (d < 0 || d >= fromBase) throw new FormatException();'#10'r = r * fromBase + d;'#10'}'#10,
    'return (int)r;'#10'}'#10'public static int ToInt32(double value)'#10'{'#10'double r = Math.Round(value);'#10'if (r > 2147483647.0 || r < -2147483648.0) throw new OverflowException("La valeur \u00e9tait trop grande ou trop petite pour un Int32.");'#10,
    'return (int)r;'#10'}'#10'public static int ToInt32(float value) { return ToInt32((double)value); }'#10'public static int ToInt32(long value) { if (value > int.MaxValue || value < int.MinValue) throw new OverflowException(); return (int)value; }'#10,
    'public static int ToInt32(int value) { return value; }'#10'public static int ToInt32(bool value) { return value ? 1 : 0; }'#10'public static int ToInt32(char value) { return value; }'#10'public static int ToInt32(object value)'#10'{'#10,
    'if (value == null) return 0;'#10'if (value is int) return (int)value;'#10'if (value is string) return int.Parse((string)value);'#10'if (value is double) return ToInt32((double)value);'#10'if (value is long) return ToInt32((long)value);'#10,
    'if (value is bool) return (bool)value ? 1 : 0;'#10'if (value is char) return (char)value;'#10'throw new InvalidCastException();'#10'}'#10'public static long ToInt64(string value) { return value == null ? 0 : long.Parse(value); }'#10,
    'public static long ToInt64(double value) { return (long)Math.Round(value); }'#10'public static long ToInt64(int value) { return value; }'#10'public static short ToInt16(string value) { return value == null ? (short)0 : short.Parse(value); }'#10,
    'public static byte ToByte(string value) { return value == null ? (byte)0 : byte.Parse(value); }'#10'public static byte ToByte(int value) { if (value < 0 || value > 255) throw new OverflowException(); return (byte)value; }'#10,
    'public static uint ToUInt32(string value) { return value == null ? 0 : uint.Parse(value); }'#10'public static double ToDouble(string value) { return value == null ? 0 : double.Parse(value); }'#10,
    'public static double ToDouble(int value) { return value; }'#10'public static double ToDouble(long value) { return value; }'#10'public static double ToDouble(float value) { return value; }'#10'public static double ToDouble(object value)'#10'{'#10,
    'if (value == null) return 0;'#10'if (value is double) return (double)value;'#10'if (value is int) return (int)value;'#10'if (value is string) return double.Parse((string)value);'#10'if (value is long) return (long)value;'#10,
    'if (value is float) return (float)value;'#10'throw new InvalidCastException();'#10'}'#10'public static float ToSingle(string value) { return value == null ? 0 : float.Parse(value); }'#10,
    'public static double ToDecimal(string value) { return value == null ? 0 : double.Parse(value); }'#10'public static double ToDecimal(double value) { return value; }'#10'public static double ToDecimal(int value) { return value; }'#10,
    'public static bool ToBoolean(string value) { return value != null && bool.Parse(value); }'#10'public static bool ToBoolean(int value) { return value != 0; }'#10'public static bool ToBoolean(double value) { return value != 0; }'#10,
    'public static char ToChar(int value) { return (char)value; }'#10'public static char ToChar(string value) { return char.Parse(value); }'#10'public static string ToString(int value) { return value.ToString(); }'#10,
    'public static string ToString(long value) { return value.ToString(); }'#10'public static string ToString(double value) { return value.ToString(); }'#10'public static string ToString(bool value) { return value.ToString(); }'#10,
    'public static string ToString(char value) { return value.ToString(); }'#10'public static string ToString(object value) { return __Rt.ToStr(value); }'#10,
    'public static string ToString(int value, int toBase) { return ToString((long)value & 0xFFFFFFFFL, toBase, value < 0 && toBase == 10); }'#10'public static string ToString(long value, int toBase) { return ToString(value, toBase, false); }'#10,
    'static string ToString(long value, int toBase, bool neg10)'#10'{'#10'if (toBase == 10) return neg10 ? ((int)value).ToString() : value.ToString();'#10'if (value == 0) return "0";'#10'ulong v = (ulong)value;'#10'string d = "0123456789abcdef";'#10,
    'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'while (v != 0) { sb.Insert(0, d[(int)(v % (ulong)toBase)]); v = v / (ulong)toBase; }'#10'return sb.ToString();'#10'}'#10'public static string ToBase64String(byte[] inArray)'#10'{'#10,
    'string t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int i = 0, n = inArray.Length;'#10'while (i + 2 < n)'#10'{'#10,
    'int v = (inArray[i] << 16) | (inArray[i + 1] << 8) | inArray[i + 2];'#10'sb.Append(t[(v >> 18) & 63]); sb.Append(t[(v >> 12) & 63]); sb.Append(t[(v >> 6) & 63]); sb.Append(t[v & 63]);'#10'i += 3;'#10'}'#10'if (i < n)'#10'{'#10'int v = inArray[i] << 16;'#10,
    'if (i + 1 < n) v |= inArray[i + 1] << 8;'#10'sb.Append(t[(v >> 18) & 63]); sb.Append(t[(v >> 12) & 63]);'#10'sb.Append(i + 1 < n ? t[(v >> 6) & 63] : ''='');'#10'sb.Append(''='');'#10'}'#10'return sb.ToString();'#10'}'#10'public static byte[] FromBase64String(string s)'#10'{'#10,
    'string t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";'#10'System.Collections.Generic.List<byte> r = new System.Collections.Generic.List<byte>();'#10'int acc = 0, bits = 0;'#10'for (int i = 0; i < s.Length; i++)'#10'{'#10,
    'int v = t.IndexOf(s[i]);'#10'if (v < 0) continue;'#10'acc = (acc << 6) | v;'#10'bits += 6;'#10'if (bits >= 8) { bits -= 8; r.Add((byte)((acc >> bits) & 255)); }'#10'}'#10'return r.ToArray();'#10'}'#10'}'#10#10'public static class BitConverter'#10'{'#10,
    'public const bool IsLittleEndian = true;'#10'public static byte[] GetBytes(int value) { byte[] b = new byte[4]; for (int i = 0; i < 4; i++) b[i] = (byte)(value >> (8 * i)); return b; }'#10,
    'public static byte[] GetBytes(short value) { byte[] b = new byte[2]; b[0] = (byte)value; b[1] = (byte)(value >> 8); return b; }'#10,
    'public static byte[] GetBytes(long value) { byte[] b = new byte[8]; for (int i = 0; i < 8; i++) b[i] = (byte)(value >> (8 * i)); return b; }'#10'public static byte[] GetBytes(double value) { return GetBytes(__Rt.DoubleBits(value)); }'#10,
    'public static byte[] GetBytes(bool value) { byte[] b = new byte[1]; b[0] = value ? (byte)1 : (byte)0; return b; }'#10,
    'public static int ToInt32(byte[] value, int startIndex) { return value[startIndex] | (value[startIndex + 1] << 8) | (value[startIndex + 2] << 16) | (value[startIndex + 3] << 24); }'#10,
    'public static short ToInt16(byte[] value, int startIndex) { return (short)(value[startIndex] | (value[startIndex + 1] << 8)); }'#10,
    'public static long ToInt64(byte[] value, int startIndex) { return (uint)ToInt32(value, startIndex) | ((long)ToInt32(value, startIndex + 4) << 32); }'#10,
    'public static double ToDouble(byte[] value, int startIndex) { return __Rt.BitsDouble(ToInt64(value, startIndex)); }'#10'public static long DoubleToInt64Bits(double value) { return __Rt.DoubleBits(value); }'#10,
    'public static double Int64BitsToDouble(long value) { return __Rt.BitsDouble(value); }'#10'public static string ToString(byte[] value)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'for (int i = 0; i < value.Length; i++)'#10'{'#10,
    'if (i > 0) sb.Append(''-'');'#10'sb.Append(__Num.Hex(value[i], 8, 2, true));'#10'}'#10'return sb.ToString();'#10'}'#10'}'#10'}'#10#10'namespace System.Globalization'#10'{'#10'[Flags]'#10,
    'public enum NumberStyles { None = 0, AllowLeadingWhite = 1, AllowTrailingWhite = 2, AllowLeadingSign = 4, Integer = 7, AllowDecimalPoint = 32, AllowThousands = 64, AllowExponent = 128, AllowHexSpecifier = 512, HexNumber = 515, Number = 111,',
    ' Float = 167, Any = 511 }'#10'public class CultureInfo : IFormatProvider'#10'{'#10'string _name;'#10'public CultureInfo(string name) { _name = name; }'#10'public string Name { get { return _name; } }'#10,
    'public static CultureInfo InvariantCulture { get { return new CultureInfo(""); } }'#10'public static CultureInfo CurrentCulture { get { return new CultureInfo("fr-CA"); } set { } }'#10'}'#10'}'#10#10#10#10#10'namespace System'#10'{'#10'using System.IO;'#10#10,
    'public enum ConsoleColor { Black = 0, DarkBlue = 1, DarkGreen = 2, DarkCyan = 3, DarkRed = 4, DarkMagenta = 5, DarkYellow = 6, Gray = 7, DarkGray = 8, Blue = 9, Green = 10, Cyan = 11, Red = 12, Magenta = 13, Yellow = 14, White = 15 }'#10#10,
    'public enum ConsoleKey'#10'{'#10'None = 0, Backspace = 8, Tab = 9, Clear = 12, Enter = 13, Pause = 19, Escape = 27, Spacebar = 32,'#10'PageUp = 33, PageDown = 34, End = 35, Home = 36, LeftArrow = 37, UpArrow = 38, RightArrow = 39, DownArrow = 40,'#10,
    'Insert = 45, Delete = 46,'#10'D0 = 48, D1 = 49, D2 = 50, D3 = 51, D4 = 52, D5 = 53, D6 = 54, D7 = 55, D8 = 56, D9 = 57,'#10'A = 65, B = 66, C = 67, D = 68, E = 69, F = 70, G = 71, H = 72, I = 73, J = 74, K = 75, L = 76, M = 77,'#10,
    'N = 78, O = 79, P = 80, Q = 81, R = 82, S = 83, T = 84, U = 85, V = 86, W = 87, X = 88, Y = 89, Z = 90,'#10'F1 = 112, F2 = 113, F3 = 114, F4 = 115, F5 = 116, F6 = 117, F7 = 118, F8 = 119, F9 = 120, F10 = 121, F11 = 122, F12 = 123,'#10,
    'Add = 107, Subtract = 109, Multiply = 106, Divide = 111, OemPlus = 187, OemComma = 188, OemMinus = 189, OemPeriod = 190'#10'}'#10'[Flags] public enum ConsoleModifiers { None = 0, Alt = 1, Shift = 2, Control = 4 }'#10#10'public struct ConsoleKeyInfo'#10'{'#10,
    'char _c; ConsoleKey _k; ConsoleModifiers _m;'#10'public ConsoleKeyInfo(char keyChar, ConsoleKey key, bool shift, bool alt, bool control)'#10'{'#10'_c = keyChar; _k = key;'#10'_m = ConsoleModifiers.None;'#10'if (shift) _m |= ConsoleModifiers.Shift;'#10,
    'if (alt) _m |= ConsoleModifiers.Alt;'#10'if (control) _m |= ConsoleModifiers.Control;'#10'}'#10'public char KeyChar { get { return _c; } }'#10'public ConsoleKey Key { get { return _k; } }'#10'public ConsoleModifiers Modifiers { get { return _m; } }'#10'}'#10#10,
    'public static class Console'#10'{'#10'const string Cp850 ='#10,
    '"\u00c7\u00fc\u00e9\u00e2\u00e4\u00e0\u00e5\u00e7\u00ea\u00eb\u00e8\u00ef\u00ee\u00ec\u00c4\u00c5\u00c9\u00e6\u00c6\u00f4\u00f6\u00f2\u00fb\u00f9\u00ff\u00d6\u00dc\u00f8\u00a3\u00d8\u00d7\u0192" +'#10,
    '"\u00e1\u00ed\u00f3\u00fa\u00f1\u00d1\u00aa\u00ba\u00bf\u00ae\u00ac\u00bd\u00bc\u00a1\u00ab\u00bb\u2591\u2592\u2593\u2502\u2524\u00c1\u00c2\u00c0\u00a9\u2563\u2551\u2557\u255d\u00a2\u00a5\u2510" +'#10,
    '"\u2514\u2534\u252c\u251c\u2500\u253c\u00e3\u00c3\u255a\u2554\u2569\u2566\u2560\u2550\u256c\u00a4\u00f0\u00d0\u00ca\u00cb\u00c8\u0131\u00cd\u00ce\u00cf\u2518\u250c\u2588\u2584\u00a6\u00cc\u2580" +'#10,
    '"\u00d3\u00df\u00d4\u00d2\u00f5\u00d5\u00b5\u00fe\u00de\u00da\u00db\u00d9\u00fd\u00dd\u00af\u00b4\u00ad\u00b1\u2017\u00be\u00b6\u00a7\u00f7\u00b8\u00b0\u00a8\u00b7\u00b9\u00b3\u00b2\u25a0\u00a0";'#10#10'static byte[] _out;'#10'static int _outLen;'#10,
    'static byte[] _in;'#10'static int _inPos, _inLen;'#10'static int _col, _row;'#10'static int _fg, _bg;'#10'static bool _colorSet;'#10'static TextWriter _writer, _errWriter;'#10'static TextReader _reader;'#10'static string _title;'#10#10'internal static int ToCp850(char c)'#10'{'#10,
    'if (c < 128) return c;'#10'for (int i = 0; i < 128; i++) if (Cp850[i] == c) return 128 + i;'#10'if (c == ''\u2019'' || c == ''\u2018'') return ''\'''';'#10'if (c == ''\u201c'' || c == ''\u201d'') return ''"'';'#10'if (c == ''\u2013'' || c == ''\u2014'') return ''-'';'#10,
    'if (c == ''\u2026'') return ''.'';'#10'if (c == ''\u20ac'') return ''E'';'#10'return ''?'';'#10'}'#10'internal static char FromCp850(int b)'#10'{'#10'if (b < 128) return (char)b;'#10'return Cp850[b - 128];'#10'}'#10#10'internal static void Flush()'#10'{'#10'if (_outLen > 0)'#10'{'#10,
    '__Os.WriteRaw(1, __Rt.AddrOf(_out) + 8, _outLen);'#10'_outLen = 0;'#10'}'#10'}'#10'static void Ensure()'#10'{'#10'if (_out == null) { _out = new byte[1024]; _fg = 7; _bg = 0; }'#10'}'#10'static void PutByte(int b)'#10'{'#10'if (_out == null) Ensure();'#10,
    'if (_outLen >= 1024) Flush();'#10'_out[_outLen] = (byte)b;'#10'_outLen++;'#10'}'#10'internal static void WriteRawStr(string s)'#10'{'#10'for (int i = 0; i < s.Length; i++) PutByte(s[i]);'#10'}'#10'static void Put(string s)'#10'{'#10'if (__Rt.AddrOf(s) == 0) return;'#10,
    'int n = s.Length;'#10'for (int i = 0; i < n; i++)'#10'{'#10'char c = s[i];'#10'if (c == ''\n'')'#10'{'#10#10'if (i == 0 || s[i - 1] != ''\r'') PutByte(13);'#10'PutByte(10);'#10'_col = 0; _row++;'#10'}'#10'else if (c == ''\r'') { PutByte(13); _col = 0; }'#10,
    'else if (c == ''\b'') { PutByte(8); if (_col > 0) _col--; }'#10'else { PutByte(ToCp850(c)); _col++; if (_col >= 80) { _col = 0; _row++; } }'#10'}'#10'}'#10'static void PutDone() { Flush(); }'#10#10'public static void Write(string value) { Put(value); PutDone(); }'#10,
    'public static void Write(object value) { Put(__Rt.ToStr(value)); PutDone(); }'#10'public static void Write(int value) { Put(__Num.I32(value)); PutDone(); }'#10'public static void Write(uint value) { Put(__Num.U32(value)); PutDone(); }'#10,
    'public static void Write(long value) { Put(__Num.I64(value)); PutDone(); }'#10'public static void Write(ulong value) { Put(__Num.U64(value)); PutDone(); }'#10'public static void Write(double value) { Put(value.ToString()); PutDone(); }'#10,
    'public static void Write(float value) { Put(value.ToString()); PutDone(); }'#10'public static void Write(bool value) { Put(value ? "True" : "False"); PutDone(); }'#10'public static void Write(char value) { Put(value.ToString()); PutDone(); }'#10,
    'public static void Write(char[] buffer) { Put(new string(buffer)); PutDone(); }'#10'public static void Write(char[] buffer, int index, int count) { Put(new string(buffer, index, count)); PutDone(); }'#10,
    'public static void Write(string format, object arg0) { Put(__Fmt.Format(format, new object[] { arg0 })); PutDone(); }'#10,
    'public static void Write(string format, object arg0, object arg1) { Put(__Fmt.Format(format, new object[] { arg0, arg1 })); PutDone(); }'#10,
    'public static void Write(string format, object arg0, object arg1, object arg2) { Put(__Fmt.Format(format, new object[] { arg0, arg1, arg2 })); PutDone(); }'#10,
    'public static void Write(string format, params object[] arg) { Put(__Fmt.Format(format, arg)); PutDone(); }'#10#10'public static void WriteLine() { Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(string value) { Put(value); Put("\n"); PutDone(); }'#10'public static void WriteLine(object value) { Put(__Rt.ToStr(value)); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(int value) { Put(__Num.I32(value)); Put("\n"); PutDone(); }'#10'public static void WriteLine(uint value) { Put(__Num.U32(value)); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(long value) { Put(__Num.I64(value)); Put("\n"); PutDone(); }'#10'public static void WriteLine(ulong value) { Put(__Num.U64(value)); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(double value) { Put(value.ToString()); Put("\n"); PutDone(); }'#10'public static void WriteLine(float value) { Put(value.ToString()); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(bool value) { Put(value ? "True" : "False"); Put("\n"); PutDone(); }'#10'public static void WriteLine(char value) { Put(value.ToString()); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(char[] buffer) { Put(new string(buffer)); Put("\n"); PutDone(); }'#10'public static void WriteLine(string format, object arg0) { Put(__Fmt.Format(format, new object[] { arg0 })); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(string format, object arg0, object arg1) { Put(__Fmt.Format(format, new object[] { arg0, arg1 })); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(string format, object arg0, object arg1, object arg2) { Put(__Fmt.Format(format, new object[] { arg0, arg1, arg2 })); Put("\n"); PutDone(); }'#10,
    'public static void WriteLine(string format, params object[] arg) { Put(__Fmt.Format(format, arg)); Put("\n"); PutDone(); }'#10#10#10'static int GetByte()'#10'{'#10'if (_in == null) _in = new byte[512];'#10'if (_inEof) return -1;'#10'if (_inPos >= _inLen)'#10'{'#10,
    'Flush();'#10'_inPos = 0;'#10'_inLen = __Os.ReadRaw(0, __Rt.AddrOf(_in) + 8, 512);'#10'if (_inLen <= 0) { _inLen = 0; return -1; }'#10'}'#10'int b = _in[_inPos];'#10'_inPos++;'#10#10'if (b == 26) { _inEof = true; return -1; }'#10'return b;'#10'}'#10'static bool _inEof;'#10,
    'public static int Read()'#10'{'#10'int b = GetByte();'#10'if (b == 13) { b = GetByte(); }'#10'return b < 0 ? -1 : FromCp850(b);'#10'}'#10'public static string ReadLine()'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int b = GetByte();'#10,
    'if (b < 0) return null;'#10'while (b >= 0 && b != 10)'#10'{'#10'if (b != 13) sb.Append(FromCp850(b));'#10'b = GetByte();'#10'}'#10'_col = 0; _row++;'#10'return sb.ToString();'#10'}'#10'public static ConsoleKeyInfo ReadKey() { return ReadKey(false); }'#10,
    'public static ConsoleKeyInfo ReadKey(bool intercept)'#10'{'#10'int b = GetByte();'#10'if (b == 13) { int n = _inPos < _inLen ? _in[_inPos] : 0; if (n == 10) _inPos++; b = 13; }'#10'if (b == 10) b = 13;'#10'if (b < 0) b = 13;'#10'char c = FromCp850(b);'#10,
    'ConsoleKey k = ConsoleKey.None;'#10'char u = Char.ToUpper(c);'#10'if (u >= ''A'' && u <= ''Z'') k = (ConsoleKey)u;'#10'else if (c >= ''0'' && c <= ''9'') k = (ConsoleKey)c;'#10'else if (b == 13) k = ConsoleKey.Enter;'#10'else if (b == 27) k = ConsoleKey.Escape;'#10,
    'else if (b == 32) k = ConsoleKey.Spacebar;'#10'else if (b == 8) k = ConsoleKey.Backspace;'#10'else if (b == 9) k = ConsoleKey.Tab;'#10'else if (c == ''+'') k = ConsoleKey.Add;'#10'else if (c == ''-'') k = ConsoleKey.Subtract;'#10,
    'return new ConsoleKeyInfo(c, k, c != u ? false : (u >= ''A'' && u <= ''Z''), false, b < 27 && b != 13 && b != 8 && b != 9);'#10'}'#10'public static bool KeyAvailable { get { return _inPos < _inLen; } }'#10#10#10'public static void Clear()'#10'{'#10'Flush();'#10,
    '__Os.ClearScreen((_bg << 4) | _fg);'#10'_col = 0; _row = 0;'#10'}'#10'public static void SetCursorPosition(int left, int top)'#10'{'#10'if (left < 0 || top < 0) throw new ArgumentOutOfRangeException("left");'#10'Flush();'#10'__Os.GotoXY(left, top);'#10,
    '_col = left; _row = top;'#10'}'#10'public static int CursorLeft { get { return _col; } set { SetCursorPosition(value, _row); } }'#10'public static int CursorTop { get { return _row; } set { SetCursorPosition(_col, value); } }'#10,
    'public static (int Left, int Top) GetCursorPosition() { return (_col, _row); }'#10'public static bool CursorVisible { get { return true; } set { } }'#10'public static int WindowWidth { get { return 80; } set { } }'#10,
    'public static int WindowHeight { get { return 25; } set { } }'#10'public static int BufferWidth { get { return 80; } set { } }'#10'public static int BufferHeight { get { return 25; } set { } }'#10,
    'public static int LargestWindowWidth { get { return 80; } }'#10'public static int LargestWindowHeight { get { return 25; } }'#10'public static ConsoleColor ForegroundColor'#10'{'#10,
    'get { if (_out == null) return ConsoleColor.Gray; return (ConsoleColor)_fg; }'#10'set { Ensure(); Flush(); _fg = (int)value & 15; __Os.SetColor(_fg, _bg); Flush(); }'#10'}'#10'public static ConsoleColor BackgroundColor'#10'{'#10,
    'get { if (_out == null) return ConsoleColor.Black; return (ConsoleColor)_bg; }'#10'set { Ensure(); Flush(); _bg = (int)value & 15; __Os.SetColor(_fg, _bg); Flush(); }'#10'}'#10'public static void ResetColor()'#10'{'#10'Ensure();'#10'Flush();'#10'_fg = 7; _bg = 0;'#10,
    '#if ZCS_OS2'#10'WriteRawStr("\u001b[0m");'#10'Flush();'#10'#endif'#10'#if ZCS_WIN32 || ZCS_DOS'#10'__Os.SetColor(7, 0);'#10'#endif'#10'}'#10'public static void Beep() { Flush(); __Os.Beep(800, 200); }'#10,
    'public static void Beep(int frequency, int duration) { Flush(); __Os.Beep(frequency, duration); }'#10'public static string Title { get { return _title == null ? "" : _title; } set { _title = value; } }'#10,
    'public static System.Text.Encoding OutputEncoding { get { return System.Text.Encoding.Default; } set { } }'#10'public static System.Text.Encoding InputEncoding { get { return System.Text.Encoding.Default; } set { } }'#10,
    'public static bool TreatControlCAsInput { get { return false; } set { } }'#10#10'public static TextWriter Out { get { if (_writer == null) _writer = new __ConsoleWriter(); return _writer; } }'#10,
    'public static TextWriter Error { get { if (_errWriter == null) _errWriter = new __ConsoleWriter(); return _errWriter; } }'#10'public static TextReader In { get { if (_reader == null) _reader = new __ConsoleReader(); return _reader; } }'#10,
    'public static void SetOut(TextWriter w) { _writer = w; }'#10'}'#10#10'internal sealed class __ConsoleWriter : TextWriter'#10'{'#10'public override void Write(char value) { Console.Write(value); }'#10,
    'public override void Write(string value) { Console.Write(value); }'#10'public override void WriteLine(string value) { Console.WriteLine(value); }'#10'public override void Flush() { Console.Flush(); }'#10'}'#10,
    'internal sealed class __ConsoleReader : TextReader'#10'{'#10'public override int Read() { return Console.Read(); }'#10'public override string ReadLine() { return Console.ReadLine(); }'#10'public override int Peek() { return -1; }'#10'}'#10'}'#10#10,
    'namespace System.Text'#10'{'#10'public class Encoding'#10'{'#10'int _cp;'#10'internal Encoding(int cp) { _cp = cp; }'#10'public static Encoding Default { get { return new Encoding(850); } }'#10'public static Encoding ASCII { get { return new Encoding(20127); } }'#10,
    'public static Encoding UTF8 { get { return new Encoding(65001); } }'#10'public static Encoding Unicode { get { return new Encoding(1200); } }'#10'public static Encoding Latin1 { get { return new Encoding(28591); } }'#10,
    'public static Encoding GetEncoding(int codepage) { return new Encoding(codepage); }'#10'public int CodePage { get { return _cp; } }'#10,
    'public string WebName { get { return _cp == 65001 ? "utf-8" : (_cp == 850 ? "ibm850" : (_cp == 1200 ? "utf-16" : "us-ascii")); } }'#10'public byte[] GetBytes(string s)'#10'{'#10,
    'System.Collections.Generic.List<byte> r = new System.Collections.Generic.List<byte>();'#10'for (int i = 0; i < s.Length; i++)'#10'{'#10'int c = s[i];'#10'if (_cp == 65001)'#10'{'#10'if (c < 0x80) r.Add((byte)c);'#10,
    'else if (c < 0x800) { r.Add((byte)(0xC0 | (c >> 6))); r.Add((byte)(0x80 | (c & 63))); }'#10'else { r.Add((byte)(0xE0 | (c >> 12))); r.Add((byte)(0x80 | ((c >> 6) & 63))); r.Add((byte)(0x80 | (c & 63))); }'#10'}'#10,
    'else if (_cp == 1200) { r.Add((byte)c); r.Add((byte)(c >> 8)); }'#10'else if (_cp == 28591) r.Add(c < 256 ? (byte)c : (byte)''?'');'#10'else if (_cp == 20127) r.Add(c < 128 ? (byte)c : (byte)''?'');'#10'else r.Add((byte)Console.ToCp850((char)c));'#10'}'#10,
    'return r.ToArray();'#10'}'#10'public string GetString(byte[] b) { return GetString(b, 0, b.Length); }'#10'public string GetString(byte[] b, int index, int count)'#10'{'#10'StringBuilder sb = new StringBuilder();'#10'int i = index, n = index + count;'#10'while (i < n)'#10,
    '{'#10'int c = b[i];'#10'if (_cp == 65001 && c >= 0xC0 && i + 1 < n)'#10'{'#10'if (c < 0xE0) { sb.Append((char)(((c & 31) << 6) | (b[i + 1] & 63))); i += 2; continue; }'#10,
    'if (i + 2 < n) { sb.Append((char)(((c & 15) << 12) | ((b[i + 1] & 63) << 6) | (b[i + 2] & 63))); i += 3; continue; }'#10'}'#10'if (_cp == 1200 && i + 1 < n) { sb.Append((char)(c | (b[i + 1] << 8))); i += 2; continue; }'#10,
    'if (_cp == 850) sb.Append(Console.FromCp850(c));'#10'else sb.Append((char)c);'#10'i++;'#10'}'#10'return sb.ToString();'#10'}'#10'public int GetByteCount(string s) { return GetBytes(s).Length; }'#10'}'#10'}'#10#10#10#10#10'namespace System.Collections'#10'{'#10'public interface IEnumerator'#10'{'#10,
    'bool MoveNext();'#10'object Current { get; }'#10'void Reset();'#10'}'#10'public interface IEnumerable { IEnumerator GetEnumerator(); }'#10'public interface ICollection : IEnumerable { int Count { get; } }'#10'public interface IList : ICollection { }'#10,
    'public interface IComparer { int Compare(object x, object y); }'#10'public interface IEqualityComparer { bool Equals(object x, object y); int GetHashCode(object obj); }'#10,
    'public class ArrayList : System.Collections.Generic.List<object> { public ArrayList() { } }'#10'public class Hashtable : System.Collections.Generic.Dictionary<object, object> { public Hashtable() { } }'#10'}'#10#10'namespace System.Collections.Generic'#10'{'#10,
    'using System.Collections;'#10#10'public interface IEnumerator<T> : IDisposable, IEnumerator { new T Current { get; } }'#10'public interface IEnumerable<T> : IEnumerable { new IEnumerator<T> GetEnumerator(); }'#10,
    'public interface IReadOnlyCollection<T> : IEnumerable<T> { int Count { get; } }'#10'public interface IReadOnlyList<T> : IReadOnlyCollection<T> { T this[int index] { get; } }'#10'public interface ICollection<T> : IEnumerable<T>'#10'{'#10'int Count { get; }'#10,
    'bool IsReadOnly { get; }'#10'void Add(T item);'#10'void Clear();'#10'bool Contains(T item);'#10'void CopyTo(T[] array, int arrayIndex);'#10'bool Remove(T item);'#10'}'#10'public interface IList<T> : ICollection<T>'#10'{'#10'T this[int index] { get; set; }'#10,
    'int IndexOf(T item);'#10'void Insert(int index, T item);'#10'void RemoveAt(int index);'#10'}'#10'public interface ISet<T> : ICollection<T> { }'#10'public interface IReadOnlyDictionary<TKey, TValue> : IReadOnlyCollection<KeyValuePair<TKey, TValue>>'#10'{'#10,
    'TValue this[TKey key] { get; }'#10'bool ContainsKey(TKey key);'#10'bool TryGetValue(TKey key, out TValue value);'#10'}'#10'public interface IDictionary<TKey, TValue> : ICollection<KeyValuePair<TKey, TValue>>'#10'{'#10'TValue this[TKey key] { get; set; }'#10,
    'bool ContainsKey(TKey key);'#10'bool TryGetValue(TKey key, out TValue value);'#10'void Add(TKey key, TValue value);'#10'bool Remove(TKey key);'#10'}'#10'public interface IComparer<T> { int Compare(T x, T y); }'#10,
    'public interface IEqualityComparer<T> { bool Equals(T x, T y); int GetHashCode(T obj); }'#10#10'public abstract class Comparer<T> : IComparer<T>'#10'{'#10'public abstract int Compare(T x, T y);'#10,
    'public static Comparer<T> Default { get { return new __DefComparer<T>(); } }'#10'public static Comparer<T> Create(Comparison<T> comparison) { return new __FnComparer<T>(comparison); }'#10'}'#10,
    'internal sealed class __DefComparer<T> : Comparer<T> { public override int Compare(T x, T y) { return __Rt.Cmp<T>(x, y); } }'#10'internal sealed class __FnComparer<T> : Comparer<T>'#10'{'#10'Comparison<T> _c;'#10,
    'internal __FnComparer(Comparison<T> c) { _c = c; }'#10'public override int Compare(T x, T y) { return _c(x, y); }'#10'}'#10'public abstract class EqualityComparer<T> : IEqualityComparer<T>'#10'{'#10'public abstract bool Equals(T x, T y);'#10,
    'public abstract int GetHashCode(T obj);'#10'public static EqualityComparer<T> Default { get { return new __DefEq<T>(); } }'#10'}'#10'internal sealed class __DefEq<T> : EqualityComparer<T>'#10'{'#10,
    'public override bool Equals(T x, T y) { return __Rt.Eq<T>(x, y); }'#10'public override int GetHashCode(T obj) { return __Rt.Hash<T>(obj); }'#10'}'#10#10#10'internal static class __Sort<T>'#10'{'#10'internal static void Sort(T[] a, int lo, int n, Comparison<T> c)'#10,
    '{'#10'if (n < 2) return;'#10'int depth = 0;'#10'for (uint v = (uint)n; v > 1; v >>= 1) depth++;'#10'Intro(a, lo, lo + n - 1, 2 * (depth + 1), c);'#10'}'#10'static void Swap(T[] a, int i, int j) { T t = a[i]; a[i] = a[j]; a[j] = t; }'#10,
    'static void SwapIfGreater(T[] a, int i, int j, Comparison<T> c) { if (i != j && c(a[i], a[j]) > 0) Swap(a, i, j); }'#10'static void Intro(T[] a, int lo, int hi, int depth, Comparison<T> c)'#10'{'#10'while (hi > lo)'#10'{'#10'int size = hi - lo + 1;'#10,
    'if (size <= 16)'#10'{'#10'if (size == 2) { SwapIfGreater(a, lo, hi, c); return; }'#10'if (size == 3) { SwapIfGreater(a, lo, hi - 1, c); SwapIfGreater(a, lo, hi, c); SwapIfGreater(a, hi - 1, hi, c); return; }'#10'for (int i = lo; i < hi; i++)'#10'{'#10'int j = i;'#10,
    'T t = a[i + 1];'#10'while (j >= lo && c(t, a[j]) < 0) { a[j + 1] = a[j]; j--; }'#10'a[j + 1] = t;'#10'}'#10'return;'#10'}'#10'if (depth == 0) { Heap(a, lo, hi, c); return; }'#10'depth--;'#10'int mid = lo + ((hi - lo) >> 1);'#10,
    'SwapIfGreater(a, lo, mid, c); SwapIfGreater(a, lo, hi, c); SwapIfGreater(a, mid, hi, c);'#10'T pivot = a[mid];'#10'Swap(a, mid, hi - 1);'#10'int left = lo, right = hi - 1;'#10'while (left < right)'#10'{'#10'while (c(a[++left], pivot) < 0) { }'#10,
    'while (c(pivot, a[--right]) < 0) { }'#10'if (left >= right) break;'#10'Swap(a, left, right);'#10'}'#10'if (left != hi - 1) Swap(a, left, hi - 1);'#10'Intro(a, left + 1, hi, depth, c);'#10'hi = left - 1;'#10'}'#10'}'#10'static void Heap(T[] a, int lo, int hi, Comparison<T> c)'#10,
    '{'#10'int n = hi - lo + 1;'#10'for (int i = n >> 1; i >= 1; i--) Down(a, i, n, lo, c);'#10'for (int i = n; i > 1; i--) { Swap(a, lo, lo + i - 1); Down(a, 1, i - 1, lo, c); }'#10'}'#10'static void Down(T[] a, int i, int n, int lo, Comparison<T> c)'#10'{'#10,
    'T d = a[lo + i - 1];'#10'while (i <= n >> 1)'#10'{'#10'int child = 2 * i;'#10'if (child < n && c(a[lo + child - 1], a[lo + child]) < 0) child++;'#10'if (!(c(d, a[lo + child - 1]) < 0)) break;'#10'a[lo + i - 1] = a[lo + child - 1];'#10'i = child;'#10'}'#10'a[lo + i - 1] = d;'#10,
    '}'#10'internal static int Default(T x, T y) { return __Rt.Cmp<T>(x, y); }'#10#10'internal static void Stable(T[] a, int n, Comparison<T> c)'#10'{'#10'if (n < 2) return;'#10'T[] tmp = new T[n];'#10'for (int w = 1; w < n; w *= 2)'#10'{'#10,
    'for (int lo = 0; lo < n - w; lo += 2 * w)'#10'{'#10'int mid = lo + w, hi = Math.Min(lo + 2 * w, n);'#10'int i = lo, j = mid, k = lo;'#10'while (i < mid && j < hi) { if (c(a[j], a[i]) < 0) tmp[k++] = a[j++]; else tmp[k++] = a[i++]; }'#10,
    'while (i < mid) tmp[k++] = a[i++];'#10'while (j < hi) tmp[k++] = a[j++];'#10'for (k = lo; k < hi; k++) a[k] = tmp[k];'#10'}'#10'}'#10'}'#10'}'#10#10#10'internal sealed class __ArrayView<T> : IList<T>, IReadOnlyList<T>'#10'{'#10'internal T[] _a;'#10,
    'internal __ArrayView(T[] a) { _a = a; }'#10'public int Count { get { return _a.Length; } }'#10'public bool IsReadOnly { get { return false; } }'#10'public T this[int index] { get { return _a[index]; } set { _a[index] = value; } }'#10,
    'public void Add(T item) { throw new NotSupportedException("La collection est de taille fixe."); }'#10'public void Clear() { throw new NotSupportedException("La collection est de taille fixe."); }'#10,
    'public bool Contains(T item) { return Array.IndexOf<T>(_a, item) >= 0; }'#10'public void CopyTo(T[] array, int arrayIndex) { Array.Copy(_a, 0, array, arrayIndex, _a.Length); }'#10,
    'public bool Remove(T item) { throw new NotSupportedException("La collection est de taille fixe."); }'#10'public int IndexOf(T item) { return Array.IndexOf<T>(_a, item); }'#10,
    'public void Insert(int index, T item) { throw new NotSupportedException("La collection est de taille fixe."); }'#10'public void RemoveAt(int index) { throw new NotSupportedException("La collection est de taille fixe."); }'#10,
    'public IEnumerator<T> GetEnumerator() { return new __ArrEnum<T>(_a, _a.Length); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10'internal sealed class __ArrEnum<T> : IEnumerator<T>'#10'{'#10'T[] _a; int _n, _i;'#10,
    'internal __ArrEnum(T[] a, int n) { _a = a; _n = n; _i = -1; }'#10'public bool MoveNext() { _i++; return _i < _n; }'#10'public T Current { get { return _a[_i]; } }'#10'object IEnumerator.Current { get { return __Rt.BoxAny<T>(_a[_i]); } }'#10,
    'public void Reset() { _i = -1; }'#10'public void Dispose() { }'#10'}'#10#10'public struct KeyValuePair<TKey, TValue>'#10'{'#10'TKey key;'#10'TValue value;'#10'public KeyValuePair(TKey key, TValue value) { this.key = key; this.value = value; }'#10,
    'public TKey Key { get { return key; } }'#10'public TValue Value { get { return value; } }'#10'public void Deconstruct(out TKey k, out TValue v) { k = key; v = value; }'#10,
    'public override string ToString() { return "[" + __Rt.ToStr(__Rt.BoxAny<TKey>(key)) + ", " + __Rt.ToStr(__Rt.BoxAny<TValue>(value)) + "]"; }'#10'}'#10'public static class KeyValuePair'#10'{'#10,
    'public static KeyValuePair<TKey, TValue> Create<TKey, TValue>(TKey key, TValue value) { return new KeyValuePair<TKey, TValue>(key, value); }'#10'}'#10#10#10'public class List<T> : IList<T>, IReadOnlyList<T>'#10'{'#10'internal T[] _items;'#10'internal int _size;'#10,
    'public List() { _items = new T[4]; }'#10'public List(int capacity) { _items = new T[capacity < 4 ? 4 : capacity]; }'#10'public List(IEnumerable<T> collection)'#10'{'#10'_items = new T[4];'#10'AddRange(collection);'#10'}'#10'public int Count { get { return _size; } }'#10,
    'public bool IsReadOnly { get { return false; } }'#10'public int Capacity'#10'{'#10'get { return _items.Length; }'#10'set { if (value > _items.Length) Grow(value); }'#10'}'#10'public T this[int index]'#10'{'#10'get'#10'{'#10,
    'if ((uint)index >= (uint)_size) throw new ArgumentOutOfRangeException("index", "L''index \u00e9tait hors limites. Il ne doit pas \u00eatre n\u00e9gatif et doit \u00eatre inf\u00e9rieur \u00e0 la taille de la collection.");'#10,
    'return _items[index];'#10'}'#10'set'#10'{'#10,
    'if ((uint)index >= (uint)_size) throw new ArgumentOutOfRangeException("index", "L''index \u00e9tait hors limites. Il ne doit pas \u00eatre n\u00e9gatif et doit \u00eatre inf\u00e9rieur \u00e0 la taille de la collection.");'#10,
    '_items[index] = value;'#10'}'#10'}'#10'void Grow(int need)'#10'{'#10'int n = _items.Length * 2;'#10'if (n < need) n = need;'#10'if (n < 4) n = 4;'#10'T[] a = new T[n];'#10'for (int i = 0; i < _size; i++) a[i] = _items[i];'#10'_items = a;'#10'}'#10'public void Add(T item)'#10'{'#10,
    'if (_size == _items.Length) Grow(_size + 1);'#10'_items[_size] = item;'#10'_size++;'#10'}'#10'public void AddRange(IEnumerable<T> collection)'#10'{'#10'if (collection == null) throw new ArgumentNullException("collection");'#10'foreach (T x in collection) Add(x);'#10'}'#10,
    'public void Insert(int index, T item)'#10'{'#10'if ((uint)index > (uint)_size) throw new ArgumentOutOfRangeException("index");'#10'if (_size == _items.Length) Grow(_size + 1);'#10'for (int i = _size; i > index; i--) _items[i] = _items[i - 1];'#10,
    '_items[index] = item;'#10'_size++;'#10'}'#10'public void InsertRange(int index, IEnumerable<T> collection)'#10'{'#10'List<T> l = new List<T>(collection);'#10'for (int i = 0; i < l.Count; i++) Insert(index + i, l[i]);'#10'}'#10'public bool Remove(T item)'#10'{'#10,
    'int i = IndexOf(item);'#10'if (i < 0) return false;'#10'RemoveAt(i);'#10'return true;'#10'}'#10'public void RemoveAt(int index)'#10'{'#10'if ((uint)index >= (uint)_size) throw new ArgumentOutOfRangeException("index");'#10'_size--;'#10,
    'for (int i = index; i < _size; i++) _items[i] = _items[i + 1];'#10'_items[_size] = default(T);'#10'}'#10'public void RemoveRange(int index, int count)'#10'{'#10,
    'if (index < 0 || count < 0 || index + count > _size) throw new ArgumentOutOfRangeException("count");'#10'for (int i = index; i + count < _size; i++) _items[i] = _items[i + count];'#10,
    'for (int i = _size - count; i < _size; i++) _items[i] = default(T);'#10'_size -= count;'#10'}'#10'public int RemoveAll(Predicate<T> match)'#10'{'#10'int j = 0;'#10'for (int i = 0; i < _size; i++)'#10'if (!match(_items[i])) { _items[j] = _items[i]; j++; }'#10,
    'int r = _size - j;'#10'for (int i = j; i < _size; i++) _items[i] = default(T);'#10'_size = j;'#10'return r;'#10'}'#10'public void Clear()'#10'{'#10'for (int i = 0; i < _size; i++) _items[i] = default(T);'#10'_size = 0;'#10'}'#10,
    'public bool Contains(T item) { return IndexOf(item) >= 0; }'#10'public int IndexOf(T item)'#10'{'#10'for (int i = 0; i < _size; i++) if (__Rt.Eq<T>(_items[i], item)) return i;'#10'return -1;'#10'}'#10'public int IndexOf(T item, int index)'#10'{'#10,
    'for (int i = index; i < _size; i++) if (__Rt.Eq<T>(_items[i], item)) return i;'#10'return -1;'#10'}'#10'public int LastIndexOf(T item)'#10'{'#10'for (int i = _size - 1; i >= 0; i--) if (__Rt.Eq<T>(_items[i], item)) return i;'#10'return -1;'#10'}'#10,
    'public bool Exists(Predicate<T> match) { return FindIndex(match) >= 0; }'#10'public T Find(Predicate<T> match)'#10'{'#10'for (int i = 0; i < _size; i++) if (match(_items[i])) return _items[i];'#10'return default(T);'#10'}'#10'public T FindLast(Predicate<T> match)'#10,
    '{'#10'for (int i = _size - 1; i >= 0; i--) if (match(_items[i])) return _items[i];'#10'return default(T);'#10'}'#10'public List<T> FindAll(Predicate<T> match)'#10'{'#10'List<T> r = new List<T>();'#10,
    'for (int i = 0; i < _size; i++) if (match(_items[i])) r.Add(_items[i]);'#10'return r;'#10'}'#10'public int FindIndex(Predicate<T> match)'#10'{'#10'for (int i = 0; i < _size; i++) if (match(_items[i])) return i;'#10'return -1;'#10'}'#10,
    'public int FindIndex(int startIndex, Predicate<T> match)'#10'{'#10'for (int i = startIndex; i < _size; i++) if (match(_items[i])) return i;'#10'return -1;'#10'}'#10'public int FindLastIndex(Predicate<T> match)'#10'{'#10,
    'for (int i = _size - 1; i >= 0; i--) if (match(_items[i])) return i;'#10'return -1;'#10'}'#10'public bool TrueForAll(Predicate<T> match)'#10'{'#10'for (int i = 0; i < _size; i++) if (!match(_items[i])) return false;'#10'return true;'#10'}'#10,
    'public void ForEach(Action<T> action)'#10'{'#10'for (int i = 0; i < _size; i++) action(_items[i]);'#10'}'#10'public List<TOutput> ConvertAll<TOutput>(Converter<T, TOutput> converter)'#10'{'#10'List<TOutput> r = new List<TOutput>(_size);'#10,
    'for (int i = 0; i < _size; i++) r.Add(converter(_items[i]));'#10'return r;'#10'}'#10'public List<T> GetRange(int index, int count)'#10'{'#10'if (index < 0 || count < 0 || index + count > _size) throw new ArgumentOutOfRangeException("count");'#10,
    'List<T> r = new List<T>(count);'#10'for (int i = 0; i < count; i++) r.Add(_items[index + i]);'#10'return r;'#10'}'#10'public void Sort() { __Sort<T>.Sort(_items, 0, _size, __Sort<T>.Default); }'#10,
    'public void Sort(Comparison<T> comparison) { __Sort<T>.Sort(_items, 0, _size, comparison); }'#10'public void Sort(IComparer<T> comparer)'#10'{'#10'if (comparer == null) { Sort(); return; }'#10'__Sort<T>.Sort(_items, 0, _size, comparer.Compare);'#10'}'#10,
    'public void Sort(int index, int count, IComparer<T> comparer)'#10'{'#10'if (comparer == null) __Sort<T>.Sort(_items, index, count, __Sort<T>.Default);'#10'else __Sort<T>.Sort(_items, index, count, comparer.Compare);'#10'}'#10'public int BinarySearch(T item)'#10'{'#10,
    'int lo = 0, hi = _size - 1;'#10'while (lo <= hi)'#10'{'#10'int m = lo + ((hi - lo) >> 1);'#10'int c = __Rt.Cmp<T>(_items[m], item);'#10'if (c == 0) return m;'#10'if (c < 0) lo = m + 1; else hi = m - 1;'#10'}'#10'return ~lo;'#10'}'#10'public void Reverse()'#10'{'#10,
    'for (int i = 0, j = _size - 1; i < j; i++, j--) { T t = _items[i]; _items[i] = _items[j]; _items[j] = t; }'#10'}'#10'public void Reverse(int index, int count)'#10'{'#10,
    'for (int i = index, j = index + count - 1; i < j; i++, j--) { T t = _items[i]; _items[i] = _items[j]; _items[j] = t; }'#10'}'#10'public T[] ToArray()'#10'{'#10'T[] a = new T[_size];'#10'for (int i = 0; i < _size; i++) a[i] = _items[i];'#10'return a;'#10'}'#10,
    'public void CopyTo(T[] array) { CopyTo(array, 0); }'#10'public void CopyTo(T[] array, int arrayIndex)'#10'{'#10'for (int i = 0; i < _size; i++) array[arrayIndex + i] = _items[i];'#10'}'#10'public void TrimExcess() { }'#10,
    'public IReadOnlyList<T> AsReadOnly() { return this; }'#10'public IEnumerator<T> GetEnumerator() { return new __ArrEnum<T>(_items, _size); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10#10#10,
    'public class Dictionary<TKey, TValue> : IDictionary<TKey, TValue>, IReadOnlyDictionary<TKey, TValue>'#10'{'#10'int[] _buckets;'#10'int[] _next;'#10'int[] _hash;'#10'TKey[] _keys;'#10'TValue[] _values;'#10'int _count, _free, _freeCount;'#10'IEqualityComparer<TKey> _cmp;'#10#10,
    'public Dictionary() { Init(3); }'#10'public Dictionary(int capacity) { Init(capacity < 3 ? 3 : capacity); }'#10'public Dictionary(IEqualityComparer<TKey> comparer) { Init(3); _cmp = comparer; }'#10,
    'public Dictionary(int capacity, IEqualityComparer<TKey> comparer) { Init(capacity < 3 ? 3 : capacity); _cmp = comparer; }'#10'public Dictionary(IDictionary<TKey, TValue> dictionary)'#10'{'#10'Init(3);'#10,
    'foreach (KeyValuePair<TKey, TValue> p in dictionary) Add(p.Key, p.Value);'#10'}'#10'public Dictionary(IEnumerable<KeyValuePair<TKey, TValue>> collection)'#10'{'#10'Init(3);'#10'foreach (KeyValuePair<TKey, TValue> p in collection) Add(p.Key, p.Value);'#10'}'#10,
    'void Init(int n)'#10'{'#10'_buckets = new int[n];'#10'_next = new int[n];'#10'_hash = new int[n];'#10'_keys = new TKey[n];'#10'_values = new TValue[n];'#10'for (int i = 0; i < n; i++) _buckets[i] = -1;'#10'_free = -1;'#10'}'#10'int HashOf(TKey key)'#10'{'#10,
    'if (_cmp != null) return _cmp.GetHashCode(key) & 0x7FFFFFFF;'#10'return __Rt.Hash<TKey>(key) & 0x7FFFFFFF;'#10'}'#10'bool KeyEq(TKey a, TKey b)'#10'{'#10'if (_cmp != null) return _cmp.Equals(a, b);'#10'return __Rt.Eq<TKey>(a, b);'#10'}'#10'int Find(TKey key)'#10'{'#10,
    'if (!__Rt.IsValueType<TKey>() && __Rt.AddrOf(__Rt.BoxAny<TKey>(key)) == 0) throw new ArgumentNullException("key");'#10'int h = HashOf(key);'#10'for (int i = _buckets[h % _buckets.Length]; i >= 0; i = _next[i])'#10,
    'if (_hash[i] == h && KeyEq(_keys[i], key)) return i;'#10'return -1;'#10'}'#10'void Resize()'#10'{'#10'int n = _keys.Length * 2 + 1;'#10'int[] nx = new int[n]; int[] hs = new int[n];'#10'TKey[] ks = new TKey[n]; TValue[] vs = new TValue[n];'#10,
    'for (int i = 0; i < _count; i++) { hs[i] = _hash[i]; ks[i] = _keys[i]; vs[i] = _values[i]; }'#10'_buckets = new int[n];'#10'for (int i = 0; i < n; i++) _buckets[i] = -1;'#10'for (int i = 0; i < _count; i++)'#10'if (hs[i] >= 0)'#10'{'#10'int b = hs[i] % n;'#10,
    'nx[i] = _buckets[b];'#10'_buckets[b] = i;'#10'}'#10'_next = nx; _hash = hs; _keys = ks; _values = vs;'#10'}'#10'bool Insert(TKey key, TValue value, int mode)'#10'{'#10'int i = Find(key);'#10'if (i >= 0)'#10'{'#10,
    'if (mode == 1) throw new ArgumentException("Un \u00e9l\u00e9ment avec la m\u00eame cl\u00e9 a d\u00e9j\u00e0 \u00e9t\u00e9 ajout\u00e9. Key: " + __Rt.ToStr(__Rt.BoxAny<TKey>(key)));'#10'if (mode == 2) return false;'#10'_values[i] = value;'#10,
    'return true;'#10'}'#10'int h = HashOf(key);'#10'int idx;'#10'if (_freeCount > 0) { idx = _free; _free = _next[idx]; _freeCount--; }'#10'else'#10'{'#10'if (_count == _keys.Length) Resize();'#10'idx = _count;'#10'_count++;'#10'}'#10'int b = h % _buckets.Length;'#10'_hash[idx] = h;'#10,
    '_next[idx] = _buckets[b];'#10'_keys[idx] = key;'#10'_values[idx] = value;'#10'_buckets[b] = idx;'#10'return true;'#10'}'#10'public void Add(TKey key, TValue value) { Insert(key, value, 1); }'#10,
    'public void Add(KeyValuePair<TKey, TValue> item) { Insert(item.Key, item.Value, 1); }'#10'public bool TryAdd(TKey key, TValue value) { return Insert(key, value, 2); }'#10'public TValue this[TKey key]'#10'{'#10'get'#10'{'#10'int i = Find(key);'#10,
    'if (i < 0) throw new KeyNotFoundException("La cl\u00e9 ''" + __Rt.ToStr(__Rt.BoxAny<TKey>(key)) + "'' est absente du dictionnaire.");'#10'return _values[i];'#10'}'#10'set { Insert(key, value, 0); }'#10'}'#10'public bool TryGetValue(TKey key, out TValue value)'#10'{'#10,
    'int i = Find(key);'#10'if (i < 0) { value = default(TValue); return false; }'#10'value = _values[i];'#10'return true;'#10'}'#10'public TValue GetValueOrDefault(TKey key) { int i = Find(key); return i < 0 ? default(TValue) : _values[i]; }'#10,
    'public TValue GetValueOrDefault(TKey key, TValue defaultValue) { int i = Find(key); return i < 0 ? defaultValue : _values[i]; }'#10'public bool ContainsKey(TKey key) { return Find(key) >= 0; }'#10'public bool ContainsValue(TValue value)'#10'{'#10,
    'for (int i = 0; i < _count; i++) if (_hash[i] >= 0 && __Rt.Eq<TValue>(_values[i], value)) return true;'#10'return false;'#10'}'#10'public bool Contains(KeyValuePair<TKey, TValue> item)'#10'{'#10'int i = Find(item.Key);'#10,
    'return i >= 0 && __Rt.Eq<TValue>(_values[i], item.Value);'#10'}'#10'public bool Remove(TKey key)'#10'{'#10'int h = HashOf(key);'#10'int b = h % _buckets.Length, last = -1;'#10'for (int i = _buckets[b]; i >= 0; last = i, i = _next[i])'#10,
    'if (_hash[i] == h && KeyEq(_keys[i], key))'#10'{'#10'if (last < 0) _buckets[b] = _next[i]; else _next[last] = _next[i];'#10'_hash[i] = -1;'#10'_next[i] = _free;'#10'_keys[i] = default(TKey);'#10'_values[i] = default(TValue);'#10'_free = i;'#10'_freeCount++;'#10'return true;'#10,
    '}'#10'return false;'#10'}'#10'public bool Remove(TKey key, out TValue value)'#10'{'#10'int i = Find(key);'#10'if (i < 0) { value = default(TValue); return false; }'#10'value = _values[i];'#10'return Remove(key);'#10'}'#10,
    'public bool Remove(KeyValuePair<TKey, TValue> item) { return Contains(item) && Remove(item.Key); }'#10'public void Clear()'#10'{'#10'for (int i = 0; i < _buckets.Length; i++) _buckets[i] = -1;'#10,
    'for (int i = 0; i < _count; i++) { _keys[i] = default(TKey); _values[i] = default(TValue); }'#10'_count = 0; _free = -1; _freeCount = 0;'#10'}'#10'public int Count { get { return _count - _freeCount; } }'#10,
    'public bool IsReadOnly { get { return false; } }'#10'public List<TKey> Keys'#10'{'#10'get'#10'{'#10'List<TKey> l = new List<TKey>(Count);'#10'for (int i = 0; i < _count; i++) if (_hash[i] >= 0) l.Add(_keys[i]);'#10'return l;'#10'}'#10'}'#10'public List<TValue> Values'#10'{'#10'get'#10'{'#10,
    'List<TValue> l = new List<TValue>(Count);'#10'for (int i = 0; i < _count; i++) if (_hash[i] >= 0) l.Add(_values[i]);'#10'return l;'#10'}'#10'}'#10'public void CopyTo(KeyValuePair<TKey, TValue>[] array, int arrayIndex)'#10'{'#10,
    'for (int i = 0; i < _count; i++) if (_hash[i] >= 0) array[arrayIndex++] = new KeyValuePair<TKey, TValue>(_keys[i], _values[i]);'#10'}'#10'public IEnumerator<KeyValuePair<TKey, TValue>> GetEnumerator()'#10'{'#10,
    'KeyValuePair<TKey, TValue>[] a = new KeyValuePair<TKey, TValue>[Count];'#10'CopyTo(a, 0);'#10'return new __ArrEnum<KeyValuePair<TKey, TValue>>(a, a.Length);'#10'}'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10#10,
    'public class SortedDictionary<TKey, TValue> : IDictionary<TKey, TValue>'#10'{'#10'List<TKey> _k = new List<TKey>();'#10'List<TValue> _v = new List<TValue>();'#10'IComparer<TKey> _cmp;'#10'public SortedDictionary() { }'#10,
    'public SortedDictionary(IComparer<TKey> comparer) { _cmp = comparer; }'#10'int Cmp(TKey a, TKey b) { return _cmp != null ? _cmp.Compare(a, b) : __Rt.Cmp<TKey>(a, b); }'#10'int Search(TKey key)'#10'{'#10'int lo = 0, hi = _k.Count - 1;'#10'while (lo <= hi)'#10'{'#10,
    'int m = lo + ((hi - lo) >> 1);'#10'int c = Cmp(_k[m], key);'#10'if (c == 0) return m;'#10'if (c < 0) lo = m + 1; else hi = m - 1;'#10'}'#10'return ~lo;'#10'}'#10'public void Add(TKey key, TValue value)'#10'{'#10'int i = Search(key);'#10,
    'if (i >= 0) throw new ArgumentException("Un \u00e9l\u00e9ment avec la m\u00eame cl\u00e9 a d\u00e9j\u00e0 \u00e9t\u00e9 ajout\u00e9.");'#10'_k.Insert(~i, key); _v.Insert(~i, value);'#10'}'#10,
    'public void Add(KeyValuePair<TKey, TValue> item) { Add(item.Key, item.Value); }'#10'public TValue this[TKey key]'#10'{'#10'get { int i = Search(key); if (i < 0) throw new KeyNotFoundException(); return _v[i]; }'#10,
    'set { int i = Search(key); if (i >= 0) _v[i] = value; else { _k.Insert(~i, key); _v.Insert(~i, value); } }'#10'}'#10'public bool TryGetValue(TKey key, out TValue value)'#10'{'#10'int i = Search(key);'#10'if (i < 0) { value = default(TValue); return false; }'#10,
    'value = _v[i]; return true;'#10'}'#10'public bool ContainsKey(TKey key) { return Search(key) >= 0; }'#10'public bool ContainsValue(TValue value) { return _v.Contains(value); }'#10,
    'public bool Contains(KeyValuePair<TKey, TValue> item) { int i = Search(item.Key); return i >= 0 && __Rt.Eq<TValue>(_v[i], item.Value); }'#10,
    'public bool Remove(TKey key) { int i = Search(key); if (i < 0) return false; _k.RemoveAt(i); _v.RemoveAt(i); return true; }'#10'public bool Remove(KeyValuePair<TKey, TValue> item) { return Contains(item) && Remove(item.Key); }'#10,
    'public void Clear() { _k.Clear(); _v.Clear(); }'#10'public int Count { get { return _k.Count; } }'#10'public bool IsReadOnly { get { return false; } }'#10'public List<TKey> Keys { get { return new List<TKey>(_k); } }'#10,
    'public List<TValue> Values { get { return new List<TValue>(_v); } }'#10'public void CopyTo(KeyValuePair<TKey, TValue>[] array, int arrayIndex)'#10'{'#10,
    'for (int i = 0; i < _k.Count; i++) array[arrayIndex + i] = new KeyValuePair<TKey, TValue>(_k[i], _v[i]);'#10'}'#10'public IEnumerator<KeyValuePair<TKey, TValue>> GetEnumerator()'#10'{'#10,
    'KeyValuePair<TKey, TValue>[] a = new KeyValuePair<TKey, TValue>[_k.Count];'#10'CopyTo(a, 0);'#10'return new __ArrEnum<KeyValuePair<TKey, TValue>>(a, a.Length);'#10'}'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10,
    'public class SortedList<TKey, TValue> : SortedDictionary<TKey, TValue> { public SortedList() { } }'#10#10#10'public class HashSet<T> : ICollection<T>, ISet<T>, IReadOnlyCollection<T>'#10'{'#10'Dictionary<T, bool> _d;'#10,
    'public HashSet() { _d = new Dictionary<T, bool>(); }'#10'public HashSet(IEqualityComparer<T> comparer) { _d = new Dictionary<T, bool>(comparer); }'#10,
    'public HashSet(IEnumerable<T> collection) { _d = new Dictionary<T, bool>(); UnionWith(collection); }'#10'public int Count { get { return _d.Count; } }'#10'public bool IsReadOnly { get { return false; } }'#10,
    'public bool Add(T item) { return _d.TryAdd(item, true); }'#10'void ICollection<T>.Add(T item) { _d.TryAdd(item, true); }'#10'public bool Contains(T item) { return _d.ContainsKey(item); }'#10'public bool Remove(T item) { return _d.Remove(item); }'#10,
    'public void Clear() { _d.Clear(); }'#10'public void UnionWith(IEnumerable<T> other) { foreach (T x in other) _d.TryAdd(x, true); }'#10'public void IntersectWith(IEnumerable<T> other)'#10'{'#10'HashSet<T> o = new HashSet<T>(other);'#10,
    'foreach (T x in _d.Keys) if (!o.Contains(x)) _d.Remove(x);'#10'}'#10'public void ExceptWith(IEnumerable<T> other) { foreach (T x in other) _d.Remove(x); }'#10'public void SymmetricExceptWith(IEnumerable<T> other)'#10'{'#10,
    'foreach (T x in new HashSet<T>(other)) if (!_d.Remove(x)) _d.Add(x, true);'#10'}'#10'public bool IsSubsetOf(IEnumerable<T> other)'#10'{'#10'HashSet<T> o = new HashSet<T>(other);'#10'foreach (T x in _d.Keys) if (!o.Contains(x)) return false;'#10'return true;'#10'}'#10,
    'public bool IsSupersetOf(IEnumerable<T> other)'#10'{'#10'foreach (T x in other) if (!Contains(x)) return false;'#10'return true;'#10'}'#10'public bool Overlaps(IEnumerable<T> other)'#10'{'#10'foreach (T x in other) if (Contains(x)) return true;'#10'return false;'#10'}'#10,
    'public bool SetEquals(IEnumerable<T> other)'#10'{'#10'HashSet<T> o = new HashSet<T>(other);'#10'return o.Count == Count && IsSubsetOf(o);'#10'}'#10'public int RemoveWhere(Predicate<T> match)'#10'{'#10'int n = 0;'#10,
    'foreach (T x in _d.Keys) if (match(x)) { _d.Remove(x); n++; }'#10'return n;'#10'}'#10'public void CopyTo(T[] array, int arrayIndex) { _d.Keys.CopyTo(array, arrayIndex); }'#10'public void CopyTo(T[] array) { _d.Keys.CopyTo(array, 0); }'#10,
    'public IEnumerator<T> GetEnumerator() { return _d.Keys.GetEnumerator(); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10'public class SortedSet<T> : HashSet<T>'#10'{'#10'public SortedSet() { }'#10,
    'public SortedSet(IEnumerable<T> collection) : base(collection) { }'#10'public new IEnumerator<T> GetEnumerator()'#10'{'#10'List<T> l = new List<T>(this.ToListH());'#10'l.Sort();'#10'return l.GetEnumerator();'#10'}'#10,
    'internal List<T> ToListH() { List<T> l = new List<T>(); foreach (T x in (HashSet<T>)this) l.Add(x); return l; }'#10'public T Min { get { List<T> l = ToListH(); l.Sort(); return l[0]; } }'#10,
    'public T Max { get { List<T> l = ToListH(); l.Sort(); return l[l.Count - 1]; } }'#10'}'#10#10#10'public class Queue<T> : IEnumerable<T>, IReadOnlyCollection<T>'#10'{'#10'T[] _a = new T[8];'#10'int _head, _count;'#10'public Queue() { }'#10,
    'public Queue(int capacity) { _a = new T[capacity < 4 ? 4 : capacity]; }'#10'public Queue(IEnumerable<T> collection) { foreach (T x in collection) Enqueue(x); }'#10'public int Count { get { return _count; } }'#10'public void Enqueue(T item)'#10'{'#10,
    'if (_count == _a.Length)'#10'{'#10'T[] b = new T[_a.Length * 2];'#10'for (int i = 0; i < _count; i++) b[i] = _a[(_head + i) % _a.Length];'#10'_a = b; _head = 0;'#10'}'#10'_a[(_head + _count) % _a.Length] = item;'#10'_count++;'#10'}'#10'public T Dequeue()'#10'{'#10,
    'if (_count == 0) throw new InvalidOperationException("La file d''attente est vide.");'#10'T r = _a[_head];'#10'_a[_head] = default(T);'#10'_head = (_head + 1) % _a.Length;'#10'_count--;'#10'return r;'#10'}'#10'public bool TryDequeue(out T result)'#10'{'#10,
    'if (_count == 0) { result = default(T); return false; }'#10'result = Dequeue(); return true;'#10'}'#10'public T Peek()'#10'{'#10'if (_count == 0) throw new InvalidOperationException("La file d''attente est vide.");'#10'return _a[_head];'#10'}'#10,
    'public bool TryPeek(out T result)'#10'{'#10'if (_count == 0) { result = default(T); return false; }'#10'result = _a[_head]; return true;'#10'}'#10'public bool Contains(T item)'#10'{'#10,
    'for (int i = 0; i < _count; i++) if (__Rt.Eq<T>(_a[(_head + i) % _a.Length], item)) return true;'#10'return false;'#10'}'#10'public void Clear() { _a = new T[8]; _head = 0; _count = 0; }'#10'public T[] ToArray()'#10'{'#10'T[] r = new T[_count];'#10,
    'for (int i = 0; i < _count; i++) r[i] = _a[(_head + i) % _a.Length];'#10'return r;'#10'}'#10'public IEnumerator<T> GetEnumerator() { T[] r = ToArray(); return new __ArrEnum<T>(r, r.Length); }'#10,
    'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10#10'public class Stack<T> : IEnumerable<T>, IReadOnlyCollection<T>'#10'{'#10'T[] _a = new T[8];'#10'int _count;'#10'public Stack() { }'#10,
    'public Stack(int capacity) { _a = new T[capacity < 4 ? 4 : capacity]; }'#10'public Stack(IEnumerable<T> collection) { foreach (T x in collection) Push(x); }'#10'public int Count { get { return _count; } }'#10'public void Push(T item)'#10'{'#10,
    'if (_count == _a.Length)'#10'{'#10'T[] b = new T[_a.Length * 2];'#10'for (int i = 0; i < _count; i++) b[i] = _a[i];'#10'_a = b;'#10'}'#10'_a[_count] = item;'#10'_count++;'#10'}'#10'public T Pop()'#10'{'#10'if (_count == 0) throw new InvalidOperationException("La pile est vide.");'#10,
    '_count--;'#10'T r = _a[_count];'#10'_a[_count] = default(T);'#10'return r;'#10'}'#10'public bool TryPop(out T result)'#10'{'#10'if (_count == 0) { result = default(T); return false; }'#10'result = Pop(); return true;'#10'}'#10'public T Peek()'#10'{'#10,
    'if (_count == 0) throw new InvalidOperationException("La pile est vide.");'#10'return _a[_count - 1];'#10'}'#10'public bool TryPeek(out T result)'#10'{'#10'if (_count == 0) { result = default(T); return false; }'#10'result = _a[_count - 1]; return true;'#10'}'#10,
    'public bool Contains(T item)'#10'{'#10'for (int i = 0; i < _count; i++) if (__Rt.Eq<T>(_a[i], item)) return true;'#10'return false;'#10'}'#10'public void Clear() { _a = new T[8]; _count = 0; }'#10'public T[] ToArray()'#10'{'#10'T[] r = new T[_count];'#10,
    'for (int i = 0; i < _count; i++) r[i] = _a[_count - 1 - i];'#10'return r;'#10'}'#10'public IEnumerator<T> GetEnumerator() { T[] r = ToArray(); return new __ArrEnum<T>(r, r.Length); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10,
    '}'#10#10'public sealed class LinkedListNode<T>'#10'{'#10'internal LinkedList<T> _list;'#10'internal LinkedListNode<T> _next, _prev;'#10'internal T _value;'#10'public LinkedListNode(T value) { _value = value; }'#10,
    'public T Value { get { return _value; } set { _value = value; } }'#10'public LinkedListNode<T> Next { get { return _next; } }'#10'public LinkedListNode<T> Previous { get { return _prev; } }'#10'public LinkedList<T> List { get { return _list; } }'#10'}'#10,
    'public class LinkedList<T> : IEnumerable<T>, IReadOnlyCollection<T>'#10'{'#10'LinkedListNode<T> _first, _last;'#10'int _count;'#10'public LinkedList() { }'#10'public LinkedList(IEnumerable<T> collection) { foreach (T x in collection) AddLast(x); }'#10,
    'public int Count { get { return _count; } }'#10'public LinkedListNode<T> First { get { return _first; } }'#10'public LinkedListNode<T> Last { get { return _last; } }'#10,
    'public LinkedListNode<T> AddLast(T value) { LinkedListNode<T> n = new LinkedListNode<T>(value); AddLast(n); return n; }'#10'public void AddLast(LinkedListNode<T> n)'#10'{'#10'n._list = this; n._prev = _last; n._next = null;'#10,
    'if (_last == null) _first = n; else _last._next = n;'#10'_last = n; _count++;'#10'}'#10'public LinkedListNode<T> AddFirst(T value) { LinkedListNode<T> n = new LinkedListNode<T>(value); AddFirst(n); return n; }'#10'public void AddFirst(LinkedListNode<T> n)'#10,
    '{'#10'n._list = this; n._next = _first; n._prev = null;'#10'if (_first == null) _last = n; else _first._prev = n;'#10'_first = n; _count++;'#10'}'#10'public LinkedListNode<T> AddAfter(LinkedListNode<T> node, T value)'#10'{'#10,
    'if (node == _last) return AddLast(value);'#10'LinkedListNode<T> n = new LinkedListNode<T>(value);'#10'n._list = this; n._prev = node; n._next = node._next;'#10'node._next._prev = n; node._next = n; _count++;'#10'return n;'#10'}'#10,
    'public LinkedListNode<T> AddBefore(LinkedListNode<T> node, T value)'#10'{'#10'if (node == _first) return AddFirst(value);'#10'return AddAfter(node._prev, value);'#10'}'#10'public void Remove(LinkedListNode<T> n)'#10'{'#10,
    'if (n._prev == null) _first = n._next; else n._prev._next = n._next;'#10'if (n._next == null) _last = n._prev; else n._next._prev = n._prev;'#10'n._list = null; n._next = null; n._prev = null; _count--;'#10'}'#10,
    'public bool Remove(T value) { LinkedListNode<T> n = Find(value); if (n == null) return false; Remove(n); return true; }'#10,
    'public void RemoveFirst() { if (_first == null) throw new InvalidOperationException("La liste cha\u00een\u00e9e est vide."); Remove(_first); }'#10,
    'public void RemoveLast() { if (_last == null) throw new InvalidOperationException("La liste cha\u00een\u00e9e est vide."); Remove(_last); }'#10'public LinkedListNode<T> Find(T value)'#10'{'#10,
    'for (LinkedListNode<T> n = _first; n != null; n = n._next) if (__Rt.Eq<T>(n._value, value)) return n;'#10'return null;'#10'}'#10'public bool Contains(T value) { return Find(value) != null; }'#10,
    'public void Clear() { _first = null; _last = null; _count = 0; }'#10'public IEnumerator<T> GetEnumerator()'#10'{'#10'T[] a = new T[_count];'#10'int i = 0;'#10'for (LinkedListNode<T> n = _first; n != null; n = n._next) a[i++] = n._value;'#10,
    'return new __ArrEnum<T>(a, a.Length);'#10'}'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10'}'#10#10'namespace System'#10'{'#10'using System.Collections;'#10'using System.Collections.Generic;'#10#10#10#10#10'public abstract class Array : IEnumerable'#10'{'#10,
    'public int Length { get { return __Rt.Peek(__Rt.AddrOf(this) + 4); } }'#10'public long LongLength { get { return Length; } }'#10'public int Rank { get { int r = __Rt.Peek(__Rt.TIOf(this) + 40); return r < 1 ? 1 : r; } }'#10,
    'public int GetLength(int dimension)'#10'{'#10'int r = Rank;'#10'if (dimension < 0 || dimension >= r) throw new IndexOutOfRangeException();'#10'if (r == 1) return Length;'#10'return __Rt.Peek(__Rt.AddrOf(this) + 12 + 4 * dimension);'#10'}'#10,
    'public long GetLongLength(int dimension) { return GetLength(dimension); }'#10'public int GetLowerBound(int dimension) { return 0; }'#10'public int GetUpperBound(int dimension) { return GetLength(dimension) - 1; }'#10,
    'internal int ElemSize { get { return __Rt.Peek(__Rt.TIOf(this) + 24); } }'#10'internal int DataPtr { get { int r = Rank; return __Rt.AddrOf(this) + (r == 1 ? 8 : 12 + 4 * r); } }'#10'public object Clone()'#10'{'#10,
    'int n = DataPtr - __Rt.AddrOf(this) + Length * ElemSize;'#10'int p = __Rt.Alloc(n);'#10'__Rt.MemMove(p, __Rt.AddrOf(this), n);'#10'return __Rt.ObjAt<object>(p);'#10'}'#10'public IEnumerator GetEnumerator() { return new __ObjArrEnum(this); }'#10,
    'public object GetValue(int index) { return __ObjArrEnum.Get(this, index); }'#10#10'public static T[] Empty<T>() { return new T[0]; }'#10'public static void Sort<T>(T[] array)'#10'{'#10'if (array == null) throw new ArgumentNullException("array");'#10,
    '__Sort<T>.Sort(array, 0, array.Length, __Sort<T>.Default);'#10'}'#10'public static void Sort<T>(T[] array, Comparison<T> comparison) { __Sort<T>.Sort(array, 0, array.Length, comparison); }'#10,
    'public static void Sort<T>(T[] array, IComparer<T> comparer)'#10'{'#10'if (comparer == null) Sort<T>(array);'#10'else __Sort<T>.Sort(array, 0, array.Length, comparer.Compare);'#10'}'#10,
    'public static void Sort<T>(T[] array, int index, int length) { __Sort<T>.Sort(array, index, length, __Sort<T>.Default); }'#10'public static void Sort<TKey, TValue>(TKey[] keys, TValue[] items)'#10'{'#10'int n = keys.Length;'#10,
    'KeyValuePair<TKey, TValue>[] p = new KeyValuePair<TKey, TValue>[n];'#10'for (int i = 0; i < n; i++) p[i] = new KeyValuePair<TKey, TValue>(keys[i], items[i]);'#10,
    '__Sort<KeyValuePair<TKey, TValue>>.Sort(p, 0, n, (a, b) => __Rt.Cmp<TKey>(a.Key, b.Key));'#10'for (int i = 0; i < n; i++) { keys[i] = p[i].Key; items[i] = p[i].Value; }'#10'}'#10,
    'public static void Reverse<T>(T[] array) { Reverse<T>(array, 0, array.Length); }'#10'public static void Reverse<T>(T[] array, int index, int length)'#10'{'#10,
    'for (int i = index, j = index + length - 1; i < j; i++, j--) { T t = array[i]; array[i] = array[j]; array[j] = t; }'#10'}'#10'public static int IndexOf<T>(T[] array, T value)'#10'{'#10,
    'for (int i = 0; i < array.Length; i++) if (__Rt.Eq<T>(array[i], value)) return i;'#10'return -1;'#10'}'#10'public static int IndexOf<T>(T[] array, T value, int startIndex)'#10'{'#10,
    'for (int i = startIndex; i < array.Length; i++) if (__Rt.Eq<T>(array[i], value)) return i;'#10'return -1;'#10'}'#10'public static int LastIndexOf<T>(T[] array, T value)'#10'{'#10,
    'for (int i = array.Length - 1; i >= 0; i--) if (__Rt.Eq<T>(array[i], value)) return i;'#10'return -1;'#10'}'#10'public static void Copy(Array sourceArray, Array destinationArray, int length) { Copy(sourceArray, 0, destinationArray, 0, length); }'#10,
    'public static void Copy(Array sourceArray, int sourceIndex, Array destinationArray, int destinationIndex, int length)'#10'{'#10'if (sourceArray == null) throw new ArgumentNullException("sourceArray");'#10,
    'if (destinationArray == null) throw new ArgumentNullException("destinationArray");'#10,
    'if (length < 0 || sourceIndex < 0 || destinationIndex < 0 || sourceIndex + length > sourceArray.Length || destinationIndex + length > destinationArray.Length)'#10,
    'throw new ArgumentException("La longueur du tableau source ou de destination n''est pas suffisante.");'#10'int es = sourceArray.ElemSize;'#10'if (es != destinationArray.ElemSize) throw new ArrayTypeMismatchException();'#10,
    '__Rt.MemMove(destinationArray.DataPtr + destinationIndex * es, sourceArray.DataPtr + sourceIndex * es, length * es);'#10'}'#10,
    'public static void ConstrainedCopy(Array sourceArray, int sourceIndex, Array destinationArray, int destinationIndex, int length) { Copy(sourceArray, sourceIndex, destinationArray, destinationIndex, length); }'#10,
    'public void CopyTo(Array array, int index) { Copy(this, 0, array, index, Length); }'#10'public static void Resize<T>(ref T[] array, int newSize)'#10'{'#10'if (newSize < 0) throw new ArgumentOutOfRangeException("newSize");'#10'T[] a = new T[newSize];'#10,
    'if (array != null)'#10'for (int i = 0; i < array.Length && i < newSize; i++) a[i] = array[i];'#10'array = a;'#10'}'#10'public static void Clear(Array array) { Clear(array, 0, array.Length); }'#10'public static void Clear(Array array, int index, int length)'#10'{'#10,
    'if (index < 0 || length < 0 || index + length > array.Length) throw new IndexOutOfRangeException();'#10'int es = array.ElemSize;'#10'__Rt.MemSet(array.DataPtr + index * es, 0, length * es);'#10'}'#10,
    'public static void Fill<T>(T[] array, T value) { for (int i = 0; i < array.Length; i++) array[i] = value; }'#10,
    'public static void Fill<T>(T[] array, T value, int startIndex, int count) { for (int i = 0; i < count; i++) array[startIndex + i] = value; }'#10,
    'public static bool Exists<T>(T[] array, Predicate<T> match) { return FindIndex<T>(array, match) >= 0; }'#10'public static T Find<T>(T[] array, Predicate<T> match)'#10'{'#10'for (int i = 0; i < array.Length; i++) if (match(array[i])) return array[i];'#10,
    'return default(T);'#10'}'#10'public static T FindLast<T>(T[] array, Predicate<T> match)'#10'{'#10'for (int i = array.Length - 1; i >= 0; i--) if (match(array[i])) return array[i];'#10'return default(T);'#10'}'#10,
    'public static T[] FindAll<T>(T[] array, Predicate<T> match)'#10'{'#10'List<T> l = new List<T>();'#10'for (int i = 0; i < array.Length; i++) if (match(array[i])) l.Add(array[i]);'#10'return l.ToArray();'#10'}'#10,
    'public static int FindIndex<T>(T[] array, Predicate<T> match)'#10'{'#10'for (int i = 0; i < array.Length; i++) if (match(array[i])) return i;'#10'return -1;'#10'}'#10'public static int FindLastIndex<T>(T[] array, Predicate<T> match)'#10'{'#10,
    'for (int i = array.Length - 1; i >= 0; i--) if (match(array[i])) return i;'#10'return -1;'#10'}'#10'public static bool TrueForAll<T>(T[] array, Predicate<T> match)'#10'{'#10'for (int i = 0; i < array.Length; i++) if (!match(array[i])) return false;'#10,
    'return true;'#10'}'#10'public static void ForEach<T>(T[] array, Action<T> action) { for (int i = 0; i < array.Length; i++) action(array[i]); }'#10,
    'public static TOutput[] ConvertAll<TInput, TOutput>(TInput[] array, Converter<TInput, TOutput> converter)'#10'{'#10'TOutput[] r = new TOutput[array.Length];'#10'for (int i = 0; i < array.Length; i++) r[i] = converter(array[i]);'#10'return r;'#10'}'#10,
    'public static int BinarySearch<T>(T[] array, T value)'#10'{'#10'int lo = 0, hi = array.Length - 1;'#10'while (lo <= hi)'#10'{'#10'int m = lo + ((hi - lo) >> 1);'#10'int c = __Rt.Cmp<T>(array[m], value);'#10'if (c == 0) return m;'#10,
    'if (c < 0) lo = m + 1; else hi = m - 1;'#10'}'#10'return ~lo;'#10'}'#10'public static System.Collections.ObjectModel.ReadOnlyCollection<T> AsReadOnly<T>(T[] array) { return new System.Collections.ObjectModel.ReadOnlyCollection<T>(array); }'#10'}'#10,
    'internal sealed class __ObjArrEnum : IEnumerator'#10'{'#10'Array _a; int _i;'#10'internal __ObjArrEnum(Array a) { _a = a; _i = -1; }'#10'public bool MoveNext() { _i++; return _i < _a.Length; }'#10'public object Current { get { return Get(_a, _i); } }'#10,
    'public void Reset() { _i = -1; }'#10'internal static object Get(Array a, int i)'#10'{'#10'if ((uint)i >= (uint)a.Length) throw new IndexOutOfRangeException();'#10'int ti = __Rt.TIOf(a);'#10'int et = __Rt.Peek(ti + 20), es = __Rt.Peek(ti + 24);'#10,
    'int p = a.DataPtr + i * es;'#10'if ((__Rt.Peek(et + 12) & 1) == 0) return __Rt.ObjAt<object>(__Rt.Peek(p));'#10'int vt = __Rt.Peek(et + 32);'#10'int o = __Rt.Alloc(4 + es);'#10'__Rt.Poke(o, vt);'#10'__Rt.MemMove(o + 4, p, es);'#10'return __Rt.ObjAt<object>(o);'#10'}'#10,
    '}'#10#10#10'public struct Nullable<T> where T : struct'#10'{'#10'internal bool hasValue;'#10'internal T value;'#10'public Nullable(T value) { this.hasValue = true; this.value = value; }'#10'public bool HasValue { get { return hasValue; } }'#10'public T Value'#10'{'#10'get'#10'{'#10,
    'if (!hasValue) throw new InvalidOperationException("L''objet Nullable doit avoir une valeur.");'#10'return value;'#10'}'#10'}'#10'public T GetValueOrDefault() { return value; }'#10,
    'public T GetValueOrDefault(T defaultValue) { return hasValue ? value : defaultValue; }'#10'public override string ToString() { return hasValue ? __Rt.ToStr(__Rt.BoxAny<T>(value)) : ""; }'#10'public override bool Equals(object other)'#10'{'#10,
    'if (!hasValue) return other == null;'#10'if (other == null) return false;'#10'return __Rt.BoxAny<T>(value).Equals(other);'#10'}'#10'public override int GetHashCode() { return hasValue ? __Rt.Hash<T>(value) : 0; }'#10'}'#10#10'public struct ValueTuple<T1, T2>'#10'{'#10,
    'public T1 Item1;'#10'public T2 Item2;'#10'public ValueTuple(T1 item1, T2 item2) { Item1 = item1; Item2 = item2; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ")"; }'#10,
    'public override bool Equals(object obj) { return obj is ValueTuple<T1, T2> && Eq((ValueTuple<T1, T2>)obj); }'#10'internal bool Eq(ValueTuple<T1, T2> o) { return __Rt.Eq<T1>(Item1, o.Item1) && __Rt.Eq<T2>(Item2, o.Item2); }'#10,
    'public override int GetHashCode() { return __Rt.Hash<T1>(Item1) * 31 + __Rt.Hash<T2>(Item2); }'#10'public static bool operator ==(ValueTuple<T1, T2> a, ValueTuple<T1, T2> b) { return a.Eq(b); }'#10,
    'public static bool operator !=(ValueTuple<T1, T2> a, ValueTuple<T1, T2> b) { return !a.Eq(b); }'#10'}'#10'public struct ValueTuple<T1, T2, T3>'#10'{'#10'public T1 Item1;'#10'public T2 Item2;'#10'public T3 Item3;'#10,
    'public ValueTuple(T1 item1, T2 item2, T3 item3) { Item1 = item1; Item2 = item2; Item3 = item3; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ", " + __Rt.ToStr(__Rt.BoxAny<T3>(Item3)) + ")"; }'#10,
    'public override bool Equals(object obj) { return obj is ValueTuple<T1, T2, T3> && Eq((ValueTuple<T1, T2, T3>)obj); }'#10,
    'internal bool Eq(ValueTuple<T1, T2, T3> o) { return __Rt.Eq<T1>(Item1, o.Item1) && __Rt.Eq<T2>(Item2, o.Item2) && __Rt.Eq<T3>(Item3, o.Item3); }'#10,
    'public override int GetHashCode() { return (__Rt.Hash<T1>(Item1) * 31 + __Rt.Hash<T2>(Item2)) * 31 + __Rt.Hash<T3>(Item3); }'#10'public static bool operator ==(ValueTuple<T1, T2, T3> a, ValueTuple<T1, T2, T3> b) { return a.Eq(b); }'#10,
    'public static bool operator !=(ValueTuple<T1, T2, T3> a, ValueTuple<T1, T2, T3> b) { return !a.Eq(b); }'#10'}'#10'public struct ValueTuple<T1, T2, T3, T4>'#10'{'#10'public T1 Item1;'#10'public T2 Item2;'#10'public T3 Item3;'#10'public T4 Item4;'#10,
    'public ValueTuple(T1 item1, T2 item2, T3 item3, T4 item4) { Item1 = item1; Item2 = item2; Item3 = item3; Item4 = item4; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ", " + __Rt.ToStr(__Rt.BoxAny<T3>(Item3)) + ", " + __Rt.ToStr(__Rt.BoxAny<T4>(Item4)) + ")"; }'#10,
    'public override bool Equals(object obj) { return obj is ValueTuple<T1, T2, T3, T4> && Eq((ValueTuple<T1, T2, T3, T4>)obj); }'#10,
    'internal bool Eq(ValueTuple<T1, T2, T3, T4> o) { return __Rt.Eq<T1>(Item1, o.Item1) && __Rt.Eq<T2>(Item2, o.Item2) && __Rt.Eq<T3>(Item3, o.Item3) && __Rt.Eq<T4>(Item4, o.Item4); }'#10,
    'public override int GetHashCode() { return ((__Rt.Hash<T1>(Item1) * 31 + __Rt.Hash<T2>(Item2)) * 31 + __Rt.Hash<T3>(Item3)) * 31 + __Rt.Hash<T4>(Item4); }'#10,
    'public static bool operator ==(ValueTuple<T1, T2, T3, T4> a, ValueTuple<T1, T2, T3, T4> b) { return a.Eq(b); }'#10'public static bool operator !=(ValueTuple<T1, T2, T3, T4> a, ValueTuple<T1, T2, T3, T4> b) { return !a.Eq(b); }'#10'}'#10,
    'public struct ValueTuple<T1, T2, T3, T4, T5>'#10'{'#10'public T1 Item1;'#10'public T2 Item2;'#10'public T3 Item3;'#10'public T4 Item4;'#10'public T5 Item5;'#10,
    'public ValueTuple(T1 item1, T2 item2, T3 item3, T4 item4, T5 item5) { Item1 = item1; Item2 = item2; Item3 = item3; Item4 = item4; Item5 = item5; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ", " + __Rt.ToStr(__Rt.BoxAny<T3>(Item3)) + ", " + __Rt.ToStr(__Rt.BoxAny<T4>(Item4)) + ", " + __Rt.ToStr(__Rt',
    '.BoxAny<T5>(Item5)) + ")"; }'#10'}'#10'public struct ValueTuple<T1, T2, T3, T4, T5, T6>'#10'{'#10'public T1 Item1;'#10'public T2 Item2;'#10'public T3 Item3;'#10'public T4 Item4;'#10'public T5 Item5;'#10'public T6 Item6;'#10,
    'public ValueTuple(T1 item1, T2 item2, T3 item3, T4 item4, T5 item5, T6 item6) { Item1 = item1; Item2 = item2; Item3 = item3; Item4 = item4; Item5 = item5; Item6 = item6; }'#10'}'#10'public struct ValueTuple<T1, T2, T3, T4, T5, T6, T7>'#10'{'#10,
    'public T1 Item1;'#10'public T2 Item2;'#10'public T3 Item3;'#10'public T4 Item4;'#10'public T5 Item5;'#10'public T6 Item6;'#10'public T7 Item7;'#10,
    'public ValueTuple(T1 item1, T2 item2, T3 item3, T4 item4, T5 item5, T6 item6, T7 item7) { Item1 = item1; Item2 = item2; Item3 = item3; Item4 = item4; Item5 = item5; Item6 = item6; Item7 = item7; }'#10'}'#10#10'public class Tuple<T1, T2>'#10'{'#10,
    'public T1 Item1 { get; }'#10'public T2 Item2 { get; }'#10'public Tuple(T1 item1, T2 item2) { Item1 = item1; Item2 = item2; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ")"; }'#10'}'#10'public class Tuple<T1, T2, T3>'#10'{'#10'public T1 Item1 { get; }'#10'public T2 Item2 { get; }'#10,
    'public T3 Item3 { get; }'#10'public Tuple(T1 item1, T2 item2, T3 item3) { Item1 = item1; Item2 = item2; Item3 = item3; }'#10,
    'public override string ToString() { return "(" + __Rt.ToStr(__Rt.BoxAny<T1>(Item1)) + ", " + __Rt.ToStr(__Rt.BoxAny<T2>(Item2)) + ", " + __Rt.ToStr(__Rt.BoxAny<T3>(Item3)) + ")"; }'#10'}'#10'public static class Tuple'#10'{'#10,
    'public static Tuple<T1, T2> Create<T1, T2>(T1 item1, T2 item2) { return new Tuple<T1, T2>(item1, item2); }'#10,
    'public static Tuple<T1, T2, T3> Create<T1, T2, T3>(T1 item1, T2 item2, T3 item3) { return new Tuple<T1, T2, T3>(item1, item2, item3); }'#10'}'#10'}'#10#10'namespace System.Collections.ObjectModel'#10'{'#10'using System.Collections.Generic;'#10,
    'public class ReadOnlyCollection<T> : IReadOnlyList<T>'#10'{'#10'IList<T> _l;'#10'public ReadOnlyCollection(IList<T> list) { _l = list; }'#10'public int Count { get { return _l.Count; } }'#10'public T this[int index] { get { return _l[index]; } }'#10,
    'public bool Contains(T value) { return _l.Contains(value); }'#10'public int IndexOf(T value) { return _l.IndexOf(value); }'#10'public IEnumerator<T> GetEnumerator() { return _l.GetEnumerator(); }'#10,
    'System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() { return _l.GetEnumerator(); }'#10'}'#10'public class Collection<T> : List<T> { public Collection() { } }'#10,
    'public class ObservableCollection<T> : List<T> { public ObservableCollection() { } }'#10'}'#10#10#10#10#10#10#10#10#10'namespace System.Collections.Generic'#10'{'#10'using System.Collections;'#10#10'internal sealed class __IterAbort : Exception { }'#10#10,
    'internal abstract class __IterBase'#10'{'#10'internal static __IterBase Cur;'#10'#if ZCS_DOS'#10'const int StackSize = 16384;'#10'#else'#10'const int StackSize = 65536;'#10'#endif'#10'static int _free;'#10#10'internal int _ctx;'#10#10'internal int _state;'#10'internal bool _abort;'#10,
    'internal Exception _exc;'#10'internal Action _body;'#10#10'void Run()'#10'{'#10'try { _body(); }'#10'catch (__IterAbort) { }'#10'catch (Exception e) { _exc = e; }'#10'_state = 3;'#10'__Rt.CoSwitch(_ctx, __Rt.Peek(_ctx + 4));'#10'}'#10'void Start()'#10'{'#10'int s;'#10,
    'if (_free != 0) { s = _free; _free = __Rt.Peek(s); }'#10'else s = __Rt.Alloc(StackSize);'#10'_ctx = __Rt.Alloc(12);'#10'__Rt.Poke(_ctx + 8, s);'#10'int top = s + StackSize - 32;'#10'Action a = Run;'#10'for (int i = 0; i < 5; i++) __Rt.Poke(top + 4 * i, 0);'#10,
    '__Rt.Poke(top + 20, __Rt.Peek(__Rt.AddrOf(a) + 8));'#10'__Rt.Poke(top + 24, 0);'#10'__Rt.Poke(top + 28, __Rt.AddrOf(this));'#10'__Rt.Poke(_ctx, top);'#10'}'#10'void Free()'#10'{'#10'if (_ctx == 0) return;'#10'int s = __Rt.Peek(_ctx + 8);'#10'__Rt.Poke(s, _free);'#10'_free = s;'#10,
    '_ctx = 0;'#10'}'#10'internal bool Resume()'#10'{'#10'if (_state == 3) return false;'#10'if (_state == 2) throw new InvalidOperationException("L''it\u00e9rateur est d\u00e9j\u00e0 en cours d''ex\u00e9cution.");'#10'if (_state == 0) Start();'#10'__IterBase prev = Cur;'#10,
    'Cur = this;'#10'_state = 2;'#10'__Rt.CoSwitch(_ctx + 4, __Rt.Peek(_ctx));'#10'Cur = prev;'#10'if (_state == 3)'#10'{'#10'Free();'#10'if (_exc != null) { Exception e = _exc; _exc = null; __Rt.Rethrow(e); }'#10'return false;'#10'}'#10'_state = 1;'#10'return true;'#10'}'#10,
    'internal void Suspend()'#10'{'#10'__Rt.CoSwitch(_ctx, __Rt.Peek(_ctx + 4));'#10'if (_abort) throw new __IterAbort();'#10'}'#10'internal void Stop()'#10'{'#10'if (_state == 1) { _abort = true; Resume(); }'#10'else if (_state == 0) _state = 3;'#10'}'#10'}'#10#10,
    'internal sealed class __Iter<T> : __IterBase, IEnumerable<T>, IEnumerator<T>'#10'{'#10'internal T _cur;'#10'bool _given;'#10'internal __Iter(Action body) { _body = body; }'#10'public IEnumerator<T> GetEnumerator()'#10'{'#10,
    'if (!_given && _state == 0) { _given = true; return this; }'#10'__Iter<T> it = new __Iter<T>(_body);'#10'it._given = true;'#10'return it;'#10'}'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'public T Current { get { return _cur; } }'#10,
    'object IEnumerator.Current { get { return _cur; } }'#10'public bool MoveNext() { return Resume(); }'#10'public void Reset() { throw new NotSupportedException(); }'#10'public void Dispose() { Stop(); }'#10'}'#10'}'#10#10#10#10#10#10'namespace System.Linq'#10'{'#10,
    'using System.Collections;'#10'using System.Collections.Generic;'#10#10'public interface IOrderedEnumerable<T> : IEnumerable<T>'#10'{'#10'IOrderedEnumerable<T> CreateOrdered(Comparison<T> c, bool descending);'#10'}'#10,
    'internal sealed class __Ordered<T> : IOrderedEnumerable<T>'#10'{'#10'List<T> _src;'#10'List<Comparison<T>> _cmps = new List<Comparison<T>>();'#10'internal __Ordered(IEnumerable<T> src, Comparison<T> c) { _src = new List<T>(src); _cmps.Add(c); }'#10,
    'public IOrderedEnumerable<T> CreateOrdered(Comparison<T> c, bool descending)'#10'{'#10'__Ordered<T> o = new __Ordered<T>(_src, _cmps[0]);'#10'for (int i = 1; i < _cmps.Count; i++) o._cmps.Add(_cmps[i]);'#10,
    'if (descending) o._cmps.Add((a, b) => c(b, a)); else o._cmps.Add(c);'#10'return o;'#10'}'#10'int Compare(T a, T b)'#10'{'#10'for (int i = 0; i < _cmps.Count; i++)'#10'{'#10'int r = _cmps[i](a, b);'#10'if (r != 0) return r;'#10'}'#10'return 0;'#10'}'#10,
    'public IEnumerator<T> GetEnumerator()'#10'{'#10'T[] a = _src.ToArray();'#10'__Sort<T>.Stable(a, a.Length, Compare);'#10'return new __ArrEnum<T>(a, a.Length);'#10'}'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10#10,
    'public interface IGrouping<TKey, TElement> : IEnumerable<TElement> { TKey Key { get; } }'#10'internal sealed class __Grouping<TKey, TElement> : IGrouping<TKey, TElement>'#10'{'#10'internal TKey _key;'#10,
    'internal List<TElement> _items = new List<TElement>();'#10'internal __Grouping(TKey key) { _key = key; }'#10'public TKey Key { get { return _key; } }'#10'public int Count() { return _items.Count; }'#10,
    'public IEnumerator<TElement> GetEnumerator() { return _items.GetEnumerator(); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10'public interface ILookup<TKey, TElement> : IEnumerable<IGrouping<TKey, TElement>>'#10'{'#10,
    'IEnumerable<TElement> this[TKey key] { get; }'#10'bool Contains(TKey key);'#10'}'#10'internal sealed class __Lookup<TKey, TElement> : ILookup<TKey, TElement>'#10'{'#10,
    'internal Dictionary<TKey, __Grouping<TKey, TElement>> _d = new Dictionary<TKey, __Grouping<TKey, TElement>>();'#10'internal List<IGrouping<TKey, TElement>> _l = new List<IGrouping<TKey, TElement>>();'#10'public IEnumerable<TElement> this[TKey key]'#10,
    '{'#10'get'#10'{'#10'__Grouping<TKey, TElement> g;'#10'if (_d.TryGetValue(key, out g)) return g._items;'#10'return new List<TElement>();'#10'}'#10'}'#10'public bool Contains(TKey key) { return _d.ContainsKey(key); }'#10'public int Count { get { return _l.Count; } }'#10,
    'public IEnumerator<IGrouping<TKey, TElement>> GetEnumerator() { return _l.GetEnumerator(); }'#10'IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }'#10'}'#10#10'public static class Enumerable'#10'{'#10,
    'static void NotNull(object o, string n) { if (o == null) throw new ArgumentNullException(n); }'#10'static InvalidOperationException NoElem() { return new InvalidOperationException("La s\u00e9quence ne contient aucun \u00e9l\u00e9ment."); }'#10#10#10,
    'public static IEnumerable<TSource> Where<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'NotNull(source, "source"); NotNull(predicate, "predicate");'#10'return WhereIt(source, predicate);'#10'}'#10,
    'static IEnumerable<TSource> WhereIt<TSource>(IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) if (predicate(x)) yield return x;'#10'}'#10,
    'public static IEnumerable<TSource> Where<TSource>(this IEnumerable<TSource> source, Func<TSource, int, bool> predicate)'#10'{'#10'NotNull(source, "source"); NotNull(predicate, "predicate");'#10'return WhereIt2(source, predicate);'#10'}'#10,
    'static IEnumerable<TSource> WhereIt2<TSource>(IEnumerable<TSource> source, Func<TSource, int, bool> predicate)'#10'{'#10'int i = 0;'#10'foreach (TSource x in source) { if (predicate(x, i)) yield return x; i++; }'#10'}'#10,
    'public static IEnumerable<TResult> Select<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, TResult> selector)'#10'{'#10'NotNull(source, "source"); NotNull(selector, "selector");'#10'return SelectIt(source, selector);'#10'}'#10,
    'static IEnumerable<TResult> SelectIt<TSource, TResult>(IEnumerable<TSource> source, Func<TSource, TResult> selector)'#10'{'#10'foreach (TSource x in source) yield return selector(x);'#10'}'#10,
    'public static IEnumerable<TResult> Select<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, int, TResult> selector)'#10'{'#10'NotNull(source, "source"); NotNull(selector, "selector");'#10'return SelectIt2(source, selector);'#10'}'#10,
    'static IEnumerable<TResult> SelectIt2<TSource, TResult>(IEnumerable<TSource> source, Func<TSource, int, TResult> selector)'#10'{'#10'int i = 0;'#10'foreach (TSource x in source) { yield return selector(x, i); i++; }'#10'}'#10,
    'public static IEnumerable<TResult> SelectMany<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, IEnumerable<TResult>> selector)'#10'{'#10'NotNull(source, "source"); NotNull(selector, "selector");'#10,
    'return SelectManyIt(source, selector);'#10'}'#10'static IEnumerable<TResult> SelectManyIt<TSource, TResult>(IEnumerable<TSource> source, Func<TSource, IEnumerable<TResult>> selector)'#10'{'#10,
    'foreach (TSource x in source) foreach (TResult y in selector(x)) yield return y;'#10'}'#10,
    'public static IEnumerable<TResult> SelectMany<TSource, TCollection, TResult>(this IEnumerable<TSource> source, Func<TSource, IEnumerable<TCollection>> collectionSelector, Func<TSource, TCollection, TResult> resultSelector)'#10'{'#10,
    'NotNull(source, "source");'#10'return SelectManyIt3(source, collectionSelector, resultSelector);'#10'}'#10,
    'static IEnumerable<TResult> SelectManyIt3<TSource, TCollection, TResult>(IEnumerable<TSource> source, Func<TSource, IEnumerable<TCollection>> collectionSelector, Func<TSource, TCollection, TResult> resultSelector)'#10'{'#10,
    'foreach (TSource x in source) foreach (TCollection y in collectionSelector(x)) yield return resultSelector(x, y);'#10'}'#10,
    'public static IEnumerable<TResult> SelectMany<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, int, IEnumerable<TResult>> selector)'#10'{'#10'NotNull(source, "source");'#10'return SelectManyIt2(source, selector);'#10'}'#10,
    'static IEnumerable<TResult> SelectManyIt2<TSource, TResult>(IEnumerable<TSource> source, Func<TSource, int, IEnumerable<TResult>> selector)'#10'{'#10'int i = 0;'#10,
    'foreach (TSource x in source) { foreach (TResult y in selector(x, i)) yield return y; i++; }'#10'}'#10'public static IEnumerable<TResult> Cast<TResult>(this IEnumerable source)'#10'{'#10'NotNull(source, "source");'#10'return CastIt<TResult>(source);'#10'}'#10,
    'static IEnumerable<TResult> CastIt<TResult>(IEnumerable source)'#10'{'#10'foreach (object x in source) yield return (TResult)x;'#10'}'#10'public static IEnumerable<TResult> OfType<TResult>(this IEnumerable source)'#10'{'#10'NotNull(source, "source");'#10,
    'return OfTypeIt<TResult>(source);'#10'}'#10'static IEnumerable<TResult> OfTypeIt<TResult>(IEnumerable source)'#10'{'#10'foreach (object x in source) if (x is TResult) yield return (TResult)x;'#10'}'#10,
    'public static IOrderedEnumerable<TSource> OrderBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'return new __Ordered<TSource>(source, (a, b) => __Rt.Cmp<TKey>(keySelector(a), keySelector(b)));'#10'}'#10,
    'public static IOrderedEnumerable<TSource> OrderBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, IComparer<TKey> comparer)'#10'{'#10,
    'return new __Ordered<TSource>(source, (a, b) => comparer.Compare(keySelector(a), keySelector(b)));'#10'}'#10,
    'public static IOrderedEnumerable<TSource> OrderByDescending<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10,
    'return new __Ordered<TSource>(source, (a, b) => __Rt.Cmp<TKey>(keySelector(b), keySelector(a)));'#10'}'#10,
    'public static IOrderedEnumerable<TSource> OrderByDescending<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, IComparer<TKey> comparer)'#10'{'#10,
    'return new __Ordered<TSource>(source, (a, b) => comparer.Compare(keySelector(b), keySelector(a)));'#10'}'#10'public static IOrderedEnumerable<T> Order<T>(this IEnumerable<T> source) { return new __Ordered<T>(source, (a, b) => __Rt.Cmp<T>(a, b)); }'#10,
    'public static IOrderedEnumerable<T> OrderDescending<T>(this IEnumerable<T> source) { return new __Ordered<T>(source, (a, b) => __Rt.Cmp<T>(b, a)); }'#10,
    'public static IOrderedEnumerable<TSource> ThenBy<TSource, TKey>(this IOrderedEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'return source.CreateOrdered((a, b) => __Rt.Cmp<TKey>(keySelector(a), keySelector(b)), false);'#10'}'#10,
    'public static IOrderedEnumerable<TSource> ThenByDescending<TSource, TKey>(this IOrderedEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10,
    'return source.CreateOrdered((a, b) => __Rt.Cmp<TKey>(keySelector(a), keySelector(b)), true);'#10'}'#10'public static IEnumerable<TSource> Reverse<TSource>(this IEnumerable<TSource> source)'#10'{'#10'List<TSource> r = new List<TSource>(source);'#10,
    'r.Reverse();'#10'return r;'#10'}'#10'public static IEnumerable<TSource> Take<TSource>(this IEnumerable<TSource> source, int count)'#10'{'#10'NotNull(source, "source");'#10'return TakeIt(source, count);'#10'}'#10,
    'static IEnumerable<TSource> TakeIt<TSource>(IEnumerable<TSource> source, int count)'#10'{'#10'if (count <= 0) yield break;'#10'int n = 0;'#10'foreach (TSource x in source) { yield return x; if (++n >= count) break; }'#10'}'#10,
    'public static IEnumerable<TSource> TakeLast<TSource>(this IEnumerable<TSource> source, int count)'#10'{'#10'List<TSource> l = new List<TSource>(source);'#10'int s = l.Count - count;'#10'return l.GetRange(s < 0 ? 0 : s, s < 0 ? l.Count : count);'#10'}'#10,
    'public static IEnumerable<TSource> TakeWhile<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'NotNull(source, "source");'#10'return TakeWhileIt(source, predicate);'#10'}'#10,
    'static IEnumerable<TSource> TakeWhileIt<TSource>(IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) { if (!predicate(x)) break; yield return x; }'#10'}'#10,
    'public static IEnumerable<TSource> Skip<TSource>(this IEnumerable<TSource> source, int count)'#10'{'#10'NotNull(source, "source");'#10'return SkipIt(source, count);'#10'}'#10'static IEnumerable<TSource> SkipIt<TSource>(IEnumerable<TSource> source, int count)'#10,
    '{'#10'int i = 0;'#10'foreach (TSource x in source) { if (i >= count) yield return x; i++; }'#10'}'#10'public static IEnumerable<TSource> SkipLast<TSource>(this IEnumerable<TSource> source, int count)'#10'{'#10'List<TSource> l = new List<TSource>(source);'#10,
    'int n = l.Count - count;'#10'return l.GetRange(0, n < 0 ? 0 : n);'#10'}'#10'public static IEnumerable<TSource> SkipWhile<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'NotNull(source, "source");'#10,
    'return SkipWhileIt(source, predicate);'#10'}'#10'static IEnumerable<TSource> SkipWhileIt<TSource>(IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'bool skipping = true;'#10'foreach (TSource x in source)'#10'{'#10,
    'if (skipping && predicate(x)) continue;'#10'skipping = false;'#10'yield return x;'#10'}'#10'}'#10'public static IEnumerable<TSource> Distinct<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10'return DistinctIt(source);'#10'}'#10,
    'static IEnumerable<TSource> DistinctIt<TSource>(IEnumerable<TSource> source)'#10'{'#10'HashSet<TSource> seen = new HashSet<TSource>();'#10'foreach (TSource x in source) if (seen.Add(x)) yield return x;'#10'}'#10,
    'public static IEnumerable<TSource> DistinctBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'NotNull(source, "source");'#10'return DistinctByIt(source, keySelector);'#10'}'#10,
    'static IEnumerable<TSource> DistinctByIt<TSource, TKey>(IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'HashSet<TKey> seen = new HashSet<TKey>();'#10'foreach (TSource x in source) if (seen.Add(keySelector(x))) yield return x;'#10'}'#10,
    'public static IEnumerable<TSource> Union<TSource>(this IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10'List<TSource> l = new List<TSource>(first);'#10'l.AddRange(second);'#10'return l.Distinct();'#10'}'#10,
    'public static IEnumerable<TSource> Intersect<TSource>(this IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10'HashSet<TSource> s = new HashSet<TSource>(second);'#10'HashSet<TSource> seen = new HashSet<TSource>();'#10,
    'List<TSource> r = new List<TSource>();'#10'foreach (TSource x in first) if (s.Contains(x) && seen.Add(x)) r.Add(x);'#10'return r;'#10'}'#10'public static IEnumerable<TSource> Except<TSource>(this IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10,
    'HashSet<TSource> s = new HashSet<TSource>(second);'#10'List<TSource> r = new List<TSource>();'#10'foreach (TSource x in first) if (s.Add(x)) r.Add(x);'#10'return r;'#10'}'#10,
    'public static IEnumerable<TSource> Concat<TSource>(this IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10'NotNull(first, "first"); NotNull(second, "second");'#10'return ConcatIt(first, second);'#10'}'#10,
    'static IEnumerable<TSource> ConcatIt<TSource>(IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10'foreach (TSource x in first) yield return x;'#10'foreach (TSource x in second) yield return x;'#10'}'#10,
    'public static IEnumerable<TSource> Append<TSource>(this IEnumerable<TSource> source, TSource element)'#10'{'#10'NotNull(source, "source");'#10'return AppendIt(source, element);'#10'}'#10,
    'static IEnumerable<TSource> AppendIt<TSource>(IEnumerable<TSource> source, TSource element)'#10'{'#10'foreach (TSource x in source) yield return x;'#10'yield return element;'#10'}'#10,
    'public static IEnumerable<TSource> Prepend<TSource>(this IEnumerable<TSource> source, TSource element)'#10'{'#10'NotNull(source, "source");'#10'return PrependIt(source, element);'#10'}'#10,
    'static IEnumerable<TSource> PrependIt<TSource>(IEnumerable<TSource> source, TSource element)'#10'{'#10'yield return element;'#10'foreach (TSource x in source) yield return x;'#10'}'#10,
    'public static IEnumerable<TResult> Zip<TFirst, TSecond, TResult>(this IEnumerable<TFirst> first, IEnumerable<TSecond> second, Func<TFirst, TSecond, TResult> resultSelector)'#10'{'#10'NotNull(first, "first"); NotNull(second, "second");'#10,
    'return ZipIt(first, second, resultSelector);'#10'}'#10'static IEnumerable<TResult> ZipIt<TFirst, TSecond, TResult>(IEnumerable<TFirst> first, IEnumerable<TSecond> second, Func<TFirst, TSecond, TResult> resultSelector)'#10'{'#10,
    'using (IEnumerator<TFirst> a = first.GetEnumerator())'#10'using (IEnumerator<TSecond> b = second.GetEnumerator())'#10'{'#10'while (a.MoveNext() && b.MoveNext()) yield return resultSelector(a.Current, b.Current);'#10'}'#10'}'#10,
    'public static IEnumerable<(TFirst, TSecond)> Zip<TFirst, TSecond>(this IEnumerable<TFirst> first, IEnumerable<TSecond> second)'#10'{'#10'return Zip(first, second, (a, b) => (a, b));'#10'}'#10,
    'public static IEnumerable<IGrouping<TKey, TSource>> GroupBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'return ToLookup(source, keySelector);'#10'}'#10,
    'public static IEnumerable<IGrouping<TKey, TElement>> GroupBy<TSource, TKey, TElement>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, Func<TSource, TElement> elementSelector)'#10'{'#10,
    'return ToLookup(source, keySelector, elementSelector);'#10'}'#10,
    'public static IEnumerable<TResult> GroupBy<TSource, TKey, TResult>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, Func<TKey, IEnumerable<TSource>, TResult> resultSelector)'#10'{'#10'List<TResult> r = new List<TResult>();'#10,
    'foreach (IGrouping<TKey, TSource> g in ToLookup(source, keySelector)) r.Add(resultSelector(g.Key, g));'#10'return r;'#10'}'#10,
    'public static ILookup<TKey, TSource> ToLookup<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'return ToLookup(source, keySelector, x => x);'#10'}'#10,
    'public static ILookup<TKey, TElement> ToLookup<TSource, TKey, TElement>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, Func<TSource, TElement> elementSelector)'#10'{'#10,
    '__Lookup<TKey, TElement> lk = new __Lookup<TKey, TElement>();'#10'foreach (TSource x in source)'#10'{'#10'TKey k = keySelector(x);'#10'__Grouping<TKey, TElement> g;'#10'if (!lk._d.TryGetValue(k, out g))'#10'{'#10'g = new __Grouping<TKey, TElement>(k);'#10,
    'lk._d.Add(k, g);'#10'lk._l.Add(g);'#10'}'#10'g._items.Add(elementSelector(x));'#10'}'#10'return lk;'#10'}'#10,
    'public static IEnumerable<TResult> Join<TOuter, TInner, TKey, TResult>(this IEnumerable<TOuter> outer, IEnumerable<TInner> inner, Func<TOuter, TKey> outerKeySelector, Func<TInner, TKey> innerKeySelector, Func<TOuter, TInner, TResult> result',
    'Selector)'#10'{'#10'ILookup<TKey, TInner> lk = ToLookup(inner, innerKeySelector);'#10'List<TResult> r = new List<TResult>();'#10'foreach (TOuter o in outer) foreach (TInner i in lk[outerKeySelector(o)]) r.Add(resultSelector(o, i));'#10'return r;'#10'}'#10,
    'public static IEnumerable<TResult> GroupJoin<TOuter, TInner, TKey, TResult>(this IEnumerable<TOuter> outer, IEnumerable<TInner> inner, Func<TOuter, TKey> outerKeySelector, Func<TInner, TKey> innerKeySelector, Func<TOuter, IEnumerable<TInner',
    '>, TResult> resultSelector)'#10'{'#10'ILookup<TKey, TInner> lk = ToLookup(inner, innerKeySelector);'#10'List<TResult> r = new List<TResult>();'#10'foreach (TOuter o in outer) r.Add(resultSelector(o, lk[outerKeySelector(o)]));'#10'return r;'#10'}'#10,
    'public static IEnumerable<TSource[]> Chunk<TSource>(this IEnumerable<TSource> source, int size)'#10'{'#10'List<TSource[]> r = new List<TSource[]>();'#10'List<TSource> cur = new List<TSource>();'#10'foreach (TSource x in source)'#10'{'#10'cur.Add(x);'#10,
    'if (cur.Count == size) { r.Add(cur.ToArray()); cur.Clear(); }'#10'}'#10'if (cur.Count > 0) r.Add(cur.ToArray());'#10'return r;'#10'}'#10'public static IEnumerable<TSource> DefaultIfEmpty<TSource>(this IEnumerable<TSource> source)'#10'{'#10,
    'List<TSource> l = new List<TSource>(source);'#10'if (l.Count == 0) l.Add(default(TSource));'#10'return l;'#10'}'#10#10#10'public static TSource First<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10,
    'foreach (TSource x in source) return x;'#10'throw NoElem();'#10'}'#10'public static TSource First<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) if (predicate(x)) return x;'#10,
    'throw new InvalidOperationException("La s\u00e9quence ne contient aucun \u00e9l\u00e9ment correspondant.");'#10'}'#10'public static TSource FirstOrDefault<TSource>(this IEnumerable<TSource> source)'#10'{'#10'foreach (TSource x in source) return x;'#10,
    'return default(TSource);'#10'}'#10'public static TSource FirstOrDefault<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) if (predicate(x)) return x;'#10'return default(TSource);'#10'}'#10,
    'public static TSource FirstOrDefault<TSource>(this IEnumerable<TSource> source, TSource defaultValue)'#10'{'#10'foreach (TSource x in source) return x;'#10'return defaultValue;'#10'}'#10'public static TSource Last<TSource>(this IEnumerable<TSource> source)'#10'{'#10,
    'bool any = false;'#10'TSource r = default(TSource);'#10'foreach (TSource x in source) { r = x; any = true; }'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10'public static TSource Last<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10,
    '{'#10'bool any = false;'#10'TSource r = default(TSource);'#10'foreach (TSource x in source) if (predicate(x)) { r = x; any = true; }'#10'if (!any) throw new InvalidOperationException("La s\u00e9quence ne contient aucun \u00e9l\u00e9ment correspondant.");'#10,
    'return r;'#10'}'#10'public static TSource LastOrDefault<TSource>(this IEnumerable<TSource> source)'#10'{'#10'TSource r = default(TSource);'#10'foreach (TSource x in source) r = x;'#10'return r;'#10'}'#10,
    'public static TSource LastOrDefault<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'TSource r = default(TSource);'#10'foreach (TSource x in source) if (predicate(x)) r = x;'#10'return r;'#10'}'#10,
    'public static TSource Single<TSource>(this IEnumerable<TSource> source)'#10'{'#10'List<TSource> l = new List<TSource>(source);'#10'if (l.Count == 0) throw NoElem();'#10,
    'if (l.Count > 1) throw new InvalidOperationException("La s\u00e9quence contient plusieurs \u00e9l\u00e9ments.");'#10'return l[0];'#10'}'#10,
    'public static TSource Single<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate) { return Single(Where(source, predicate)); }'#10'public static TSource SingleOrDefault<TSource>(this IEnumerable<TSource> source)'#10'{'#10,
    'List<TSource> l = new List<TSource>(source);'#10'if (l.Count > 1) throw new InvalidOperationException("La s\u00e9quence contient plusieurs \u00e9l\u00e9ments.");'#10'return l.Count == 0 ? default(TSource) : l[0];'#10'}'#10,
    'public static TSource SingleOrDefault<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate) { return SingleOrDefault(Where(source, predicate)); }'#10,
    'public static TSource ElementAt<TSource>(this IEnumerable<TSource> source, int index)'#10'{'#10'int i = 0;'#10'foreach (TSource x in source) { if (i == index) return x; i++; }'#10'throw new ArgumentOutOfRangeException("index");'#10'}'#10,
    'public static TSource ElementAtOrDefault<TSource>(this IEnumerable<TSource> source, int index)'#10'{'#10'int i = 0;'#10'foreach (TSource x in source) { if (i == index) return x; i++; }'#10'return default(TSource);'#10'}'#10#10#10,
    'public static bool Any<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10'foreach (TSource x in source) return true;'#10'return false;'#10'}'#10,
    'public static bool Any<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) if (predicate(x)) return true;'#10'return false;'#10'}'#10,
    'public static bool All<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'foreach (TSource x in source) if (!predicate(x)) return false;'#10'return true;'#10'}'#10,
    'public static bool Contains<TSource>(this IEnumerable<TSource> source, TSource value)'#10'{'#10'foreach (TSource x in source) if (__Rt.Eq<TSource>(x, value)) return true;'#10'return false;'#10'}'#10,
    'public static bool SequenceEqual<TSource>(this IEnumerable<TSource> first, IEnumerable<TSource> second)'#10'{'#10'List<TSource> a = new List<TSource>(first), b = new List<TSource>(second);'#10'if (a.Count != b.Count) return false;'#10,
    'for (int i = 0; i < a.Count; i++) if (!__Rt.Eq<TSource>(a[i], b[i])) return false;'#10'return true;'#10'}'#10'public static int Count<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10,
    'ICollection<TSource> c = source as ICollection<TSource>;'#10'if (c != null) return c.Count;'#10'int n = 0;'#10'foreach (TSource x in source) n++;'#10'return n;'#10'}'#10,
    'public static int Count<TSource>(this IEnumerable<TSource> source, Func<TSource, bool> predicate)'#10'{'#10'int n = 0;'#10'foreach (TSource x in source) if (predicate(x)) n++;'#10'return n;'#10'}'#10,
    'public static long LongCount<TSource>(this IEnumerable<TSource> source) { return Count(source); }'#10'public static int Sum(this IEnumerable<int> source) { int s = 0; foreach (int x in source) s = checked(s + x); return s; }'#10,
    'public static long Sum(this IEnumerable<long> source) { long s = 0; foreach (long x in source) s += x; return s; }'#10'public static double Sum(this IEnumerable<double> source) { double s = 0; foreach (double x in source) s += x; return s; }'#10,
    'public static float Sum(this IEnumerable<float> source) { double s = 0; foreach (float x in source) s += x; return (float)s; }'#10,
    'public static int Sum<TSource>(this IEnumerable<TSource> source, Func<TSource, int> selector) { int s = 0; foreach (TSource x in source) s = checked(s + selector(x)); return s; }'#10,
    'public static long Sum<TSource>(this IEnumerable<TSource> source, Func<TSource, long> selector) { long s = 0; foreach (TSource x in source) s += selector(x); return s; }'#10,
    'public static double Sum<TSource>(this IEnumerable<TSource> source, Func<TSource, double> selector) { double s = 0; foreach (TSource x in source) s += selector(x); return s; }'#10,
    'public static float Sum<TSource>(this IEnumerable<TSource> source, Func<TSource, float> selector) { double s = 0; foreach (TSource x in source) s += selector(x); return (float)s; }'#10'public static double Average(this IEnumerable<int> source)'#10,
    '{'#10'long s = 0; int n = 0;'#10'foreach (int x in source) { s += x; n++; }'#10'if (n == 0) throw NoElem();'#10'return (double)s / n;'#10'}'#10'public static double Average(this IEnumerable<long> source)'#10'{'#10'double s = 0; int n = 0;'#10,
    'foreach (long x in source) { s += x; n++; }'#10'if (n == 0) throw NoElem();'#10'return s / n;'#10'}'#10'public static double Average(this IEnumerable<double> source)'#10'{'#10'double s = 0; int n = 0;'#10'foreach (double x in source) { s += x; n++; }'#10,
    'if (n == 0) throw NoElem();'#10'return s / n;'#10'}'#10'public static double Average<TSource>(this IEnumerable<TSource> source, Func<TSource, int> selector) { return Average(Select(source, selector)); }'#10,
    'public static double Average<TSource>(this IEnumerable<TSource> source, Func<TSource, double> selector) { return Average(Select(source, selector)); }'#10,
    'public static double Average<TSource>(this IEnumerable<TSource> source, Func<TSource, long> selector) { return Average(Select(source, selector)); }'#10'public static TSource Min<TSource>(this IEnumerable<TSource> source)'#10'{'#10'bool any = false;'#10,
    'TSource r = default(TSource);'#10'foreach (TSource x in source)'#10'if (!any || __Rt.Cmp<TSource>(x, r) < 0) { r = x; any = true; }'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10'public static TSource Max<TSource>(this IEnumerable<TSource> source)'#10'{'#10,
    'bool any = false;'#10'TSource r = default(TSource);'#10'foreach (TSource x in source)'#10'if (!any || __Rt.Cmp<TSource>(x, r) > 0) { r = x; any = true; }'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10,
    'public static TResult Min<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, TResult> selector) { return Min(Select(source, selector)); }'#10,
    'public static TResult Max<TSource, TResult>(this IEnumerable<TSource> source, Func<TSource, TResult> selector) { return Max(Select(source, selector)); }'#10,
    'public static TSource MinBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'bool any = false;'#10'TSource r = default(TSource);'#10'TKey rk = default(TKey);'#10'foreach (TSource x in source)'#10'{'#10,
    'TKey k = keySelector(x);'#10'if (!any || __Rt.Cmp<TKey>(k, rk) < 0) { r = x; rk = k; any = true; }'#10'}'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10,
    'public static TSource MaxBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'bool any = false;'#10'TSource r = default(TSource);'#10'TKey rk = default(TKey);'#10'foreach (TSource x in source)'#10'{'#10,
    'TKey k = keySelector(x);'#10'if (!any || __Rt.Cmp<TKey>(k, rk) > 0) { r = x; rk = k; any = true; }'#10'}'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10,
    'public static TSource Aggregate<TSource>(this IEnumerable<TSource> source, Func<TSource, TSource, TSource> func)'#10'{'#10'bool any = false;'#10'TSource r = default(TSource);'#10'foreach (TSource x in source)'#10'{'#10'if (!any) { r = x; any = true; }'#10,
    'else r = func(r, x);'#10'}'#10'if (!any) throw NoElem();'#10'return r;'#10'}'#10'public static TAccumulate Aggregate<TSource, TAccumulate>(this IEnumerable<TSource> source, TAccumulate seed, Func<TAccumulate, TSource, TAccumulate> func)'#10'{'#10,
    'TAccumulate r = seed;'#10'foreach (TSource x in source) r = func(r, x);'#10'return r;'#10'}'#10,
    'public static TResult Aggregate<TSource, TAccumulate, TResult>(this IEnumerable<TSource> source, TAccumulate seed, Func<TAccumulate, TSource, TAccumulate> func, Func<TAccumulate, TResult> resultSelector)'#10'{'#10'TAccumulate r = seed;'#10,
    'foreach (TSource x in source) r = func(r, x);'#10'return resultSelector(r);'#10'}'#10#10#10'public static List<TSource> ToList<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10'return new List<TSource>(source);'#10'}'#10,
    'public static TSource[] ToArray<TSource>(this IEnumerable<TSource> source)'#10'{'#10'NotNull(source, "source");'#10'return new List<TSource>(source).ToArray();'#10'}'#10,
    'public static HashSet<TSource> ToHashSet<TSource>(this IEnumerable<TSource> source) { return new HashSet<TSource>(source); }'#10,
    'public static Dictionary<TKey, TSource> ToDictionary<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector)'#10'{'#10'Dictionary<TKey, TSource> d = new Dictionary<TKey, TSource>();'#10,
    'foreach (TSource x in source) d.Add(keySelector(x), x);'#10'return d;'#10'}'#10,
    'public static Dictionary<TKey, TElement> ToDictionary<TSource, TKey, TElement>(this IEnumerable<TSource> source, Func<TSource, TKey> keySelector, Func<TSource, TElement> elementSelector)'#10'{'#10,
    'Dictionary<TKey, TElement> d = new Dictionary<TKey, TElement>();'#10'foreach (TSource x in source) d.Add(keySelector(x), elementSelector(x));'#10'return d;'#10'}'#10,
    'public static IEnumerable<TSource> AsEnumerable<TSource>(this IEnumerable<TSource> source) { return source; }'#10#10#10'public static IEnumerable<int> Range(int start, int count)'#10'{'#10,
    'if (count < 0 || (long)start + count - 1 > int.MaxValue) throw new ArgumentOutOfRangeException("count");'#10'return RangeIt(start, count);'#10'}'#10'static IEnumerable<int> RangeIt(int start, int count)'#10'{'#10,
    'for (int i = 0; i < count; i++) yield return start + i;'#10'}'#10'public static IEnumerable<TResult> Repeat<TResult>(TResult element, int count)'#10'{'#10'if (count < 0) throw new ArgumentOutOfRangeException("count");'#10'return RepeatIt(element, count);'#10'}'#10,
    'static IEnumerable<TResult> RepeatIt<TResult>(TResult element, int count)'#10'{'#10'for (int i = 0; i < count; i++) yield return element;'#10'}'#10'public static IEnumerable<TResult> Empty<TResult>() { return new List<TResult>(); }'#10'}'#10'}'#10#10#10#10#10#10,
    'namespace System.IO'#10'{'#10'using System.Collections.Generic;'#10'using System.Text;'#10#10'public enum FileMode { CreateNew = 1, Create = 2, Open = 3, OpenOrCreate = 4, Truncate = 5, Append = 6 }'#10,
    'public enum FileAccess { Read = 1, Write = 2, ReadWrite = 3 }'#10'public enum FileShare { None = 0, Read = 1, Write = 2, ReadWrite = 3 }'#10'public enum SeekOrigin { Begin = 0, Current = 1, End = 2 }'#10,
    'public enum SearchOption { TopDirectoryOnly = 0, AllDirectories = 1 }'#10'[Flags] public enum FileAttributes { ReadOnly = 1, Hidden = 2, System = 4, Directory = 16, Archive = 32, Normal = 128 }'#10#10'public abstract class Stream : IDisposable'#10'{'#10,
    'public abstract int Read(byte[] buffer, int offset, int count);'#10'public abstract void Write(byte[] buffer, int offset, int count);'#10'public virtual int ReadByte() { byte[] b = new byte[1]; return Read(b, 0, 1) == 1 ? b[0] : -1; }'#10,
    'public virtual void WriteByte(byte value) { byte[] b = new byte[1]; b[0] = value; Write(b, 0, 1); }'#10'public virtual long Length { get { return 0; } }'#10'public virtual long Position { get { return 0; } set { } }'#10,
    'public virtual bool CanRead { get { return true; } }'#10'public virtual bool CanWrite { get { return true; } }'#10'public virtual bool CanSeek { get { return false; } }'#10'public virtual long Seek(long offset, SeekOrigin origin) { return 0; }'#10,
    'public virtual void Flush() { }'#10'public virtual void Close() { }'#10'public void Dispose() { Close(); }'#10'public void CopyTo(Stream destination)'#10'{'#10'byte[] b = new byte[4096];'#10'int n;'#10'while ((n = Read(b, 0, 4096)) > 0) destination.Write(b, 0, n);'#10'}'#10,
    '}'#10#10'public class FileStream : Stream'#10'{'#10'int _h;'#10'string _name;'#10'bool _canRead, _canWrite;'#10'public FileStream(string path, FileMode mode) : this(path, mode, mode == FileMode.Append ? FileAccess.Write : FileAccess.ReadWrite) { }'#10,
    'public FileStream(string path, FileMode mode, FileAccess access) : this(path, mode, access, FileShare.Read) { }'#10'public FileStream(string path, FileMode mode, FileAccess access, FileShare share)'#10'{'#10,
    'if (path == null) throw new ArgumentNullException("path");'#10'_name = path;'#10'bool exists = File.Exists(path);'#10'if (mode == FileMode.CreateNew && exists) throw new IOException("Le fichier ''" + path + "'' existe d\u00e9j\u00e0.");'#10,
    'if ((mode == FileMode.Open || mode == FileMode.Truncate) && !exists) throw new FileNotFoundException("Impossible de trouver le fichier ''" + path + "''.", path);'#10'int m;'#10'if (mode == FileMode.Append) m = 2;'#10,
    'else if (mode == FileMode.Create || mode == FileMode.CreateNew || mode == FileMode.Truncate) m = 1;'#10'else if (access == FileAccess.Read) m = 0;'#10'else m = 3;'#10'_h = __Os.Open(path, m);'#10,
    'if (_h == -1) throw new IOException("Impossible d''ouvrir le fichier ''" + path + "''.");'#10'_canRead = (access & FileAccess.Read) != 0;'#10'_canWrite = (access & FileAccess.Write) != 0;'#10'}'#10'public string Name { get { return _name; } }'#10,
    'public override bool CanRead { get { return _canRead; } }'#10'public override bool CanWrite { get { return _canWrite; } }'#10'public override bool CanSeek { get { return true; } }'#10'public override int Read(byte[] buffer, int offset, int count)'#10'{'#10,
    'if (_h == -1) throw new ObjectDisposedException(_name);'#10'if (offset < 0 || count < 0 || offset + count > buffer.Length) throw new ArgumentOutOfRangeException("count");'#10'int n = __Os.ReadRaw(_h, __Rt.AddrOf(buffer) + 8 + offset, count);'#10,
    'if (n < 0) throw new IOException("Erreur de lecture dans ''" + _name + "''.");'#10'return n;'#10'}'#10'public override void Write(byte[] buffer, int offset, int count)'#10'{'#10'if (_h == -1) throw new ObjectDisposedException(_name);'#10,
    'if (offset < 0 || count < 0 || offset + count > buffer.Length) throw new ArgumentOutOfRangeException("count");'#10'if (count == 0) return;'#10'int n = __Os.WriteRaw(_h, __Rt.AddrOf(buffer) + 8 + offset, count);'#10,
    'if (n != count) throw new IOException("Erreur d''\u00e9criture dans ''" + _name + "'' (disque plein ?).");'#10'}'#10'public override long Length { get { return __Os.FileSize(_h); } }'#10,
    'public override long Position { get { return __Os.Seek(_h, 0, 1); } set { __Os.Seek(_h, (int)value, 0); } }'#10'public override long Seek(long offset, SeekOrigin origin) { return __Os.Seek(_h, (int)offset, (int)origin); }'#10,
    'public override void Close() { if (_h != -1) { __Os.Close(_h); _h = -1; } }'#10'}'#10#10'public class MemoryStream : Stream'#10'{'#10'List<byte> _b = new List<byte>();'#10'int _pos;'#10'public MemoryStream() { }'#10,
    'public MemoryStream(byte[] buffer) { _b.AddRange(buffer); }'#10'public override int Read(byte[] buffer, int offset, int count)'#10'{'#10'int n = 0;'#10'while (n < count && _pos < _b.Count) { buffer[offset + n] = _b[_pos]; n++; _pos++; }'#10'return n;'#10'}'#10,
    'public override void Write(byte[] buffer, int offset, int count)'#10'{'#10'for (int i = 0; i < count; i++)'#10'{'#10'if (_pos < _b.Count) _b[_pos] = buffer[offset + i]; else _b.Add(buffer[offset + i]);'#10'_pos++;'#10'}'#10'}'#10,
    'public override long Length { get { return _b.Count; } }'#10'public override long Position { get { return _pos; } set { _pos = (int)value; } }'#10'public override bool CanSeek { get { return true; } }'#10,
    'public override long Seek(long offset, SeekOrigin origin)'#10'{'#10'if (origin == SeekOrigin.Begin) _pos = (int)offset;'#10'else if (origin == SeekOrigin.Current) _pos += (int)offset;'#10'else _pos = _b.Count + (int)offset;'#10'return _pos;'#10'}'#10,
    'public byte[] ToArray() { return _b.ToArray(); }'#10'}'#10#10'public abstract class TextWriter : IDisposable'#10'{'#10'public virtual string NewLine { get { return "\r\n"; } set { } }'#10'public abstract void Write(char value);'#10,
    'public virtual void Write(string value) { if (value != null) for (int i = 0; i < value.Length; i++) Write(value[i]); }'#10'public virtual void Write(object value) { Write(__Rt.ToStr(value)); }'#10,
    'public virtual void Write(int value) { Write(__Num.I32(value)); }'#10'public virtual void Write(long value) { Write(__Num.I64(value)); }'#10'public virtual void Write(double value) { Write(value.ToString()); }'#10,
    'public virtual void Write(bool value) { Write(value ? "True" : "False"); }'#10'public virtual void Write(char[] buffer) { Write(new string(buffer)); }'#10,
    'public void Write(string format, object arg0) { Write(__Fmt.Format(format, new object[] { arg0 })); }'#10'public void Write(string format, object arg0, object arg1) { Write(__Fmt.Format(format, new object[] { arg0, arg1 })); }'#10,
    'public void Write(string format, params object[] arg) { Write(__Fmt.Format(format, arg)); }'#10'public virtual void WriteLine() { Write(NewLine); }'#10'public virtual void WriteLine(string value) { Write(value); Write(NewLine); }'#10,
    'public virtual void WriteLine(object value) { WriteLine(__Rt.ToStr(value)); }'#10'public virtual void WriteLine(int value) { WriteLine(__Num.I32(value)); }'#10'public virtual void WriteLine(long value) { WriteLine(__Num.I64(value)); }'#10,
    'public virtual void WriteLine(double value) { WriteLine(value.ToString()); }'#10'public virtual void WriteLine(bool value) { WriteLine(value ? "True" : "False"); }'#10'public virtual void WriteLine(char value) { WriteLine(value.ToString()); }'#10,
    'public void WriteLine(string format, object arg0) { WriteLine(__Fmt.Format(format, new object[] { arg0 })); }'#10'public void WriteLine(string format, object arg0, object arg1) { WriteLine(__Fmt.Format(format, new object[] { arg0, arg1 })); }'#10,
    'public void WriteLine(string format, params object[] arg) { WriteLine(__Fmt.Format(format, arg)); }'#10'public virtual void Flush() { }'#10'public virtual void Close() { Flush(); }'#10'public void Dispose() { Close(); }'#10'}'#10#10,
    'public abstract class TextReader : IDisposable'#10'{'#10'public abstract int Read();'#10'public abstract int Peek();'#10'public virtual string ReadLine()'#10'{'#10'int c = Read();'#10'if (c < 0) return null;'#10'StringBuilder sb = new StringBuilder();'#10,
    'while (c >= 0 && c != ''\n'')'#10'{'#10'if (c != ''\r'') sb.Append((char)c);'#10'c = Read();'#10'}'#10'return sb.ToString();'#10'}'#10'public virtual string ReadToEnd()'#10'{'#10'StringBuilder sb = new StringBuilder();'#10'int c;'#10'while ((c = Read()) >= 0) sb.Append((char)c);'#10,
    'return sb.ToString();'#10'}'#10'public virtual void Close() { }'#10'public void Dispose() { Close(); }'#10'}'#10#10'public class StreamWriter : TextWriter'#10'{'#10'Stream _s;'#10'byte[] _buf = new byte[4096];'#10'int _n;'#10'bool _utf8;'#10'public bool AutoFlush;'#10,
    'public StreamWriter(string path) : this(path, false) { }'#10'public StreamWriter(string path, bool append) { _s = new FileStream(path, append ? FileMode.Append : FileMode.Create, FileAccess.Write); }'#10,
    'public StreamWriter(string path, bool append, Encoding encoding) : this(path, append) { _utf8 = encoding != null && encoding.CodePage == 65001; }'#10'public StreamWriter(Stream stream) { _s = stream; }'#10,
    'public Stream BaseStream { get { return _s; } }'#10'void PutB(int b)'#10'{'#10'if (_n >= 4096) FlushBuf();'#10'_buf[_n] = (byte)b;'#10'_n++;'#10'}'#10'void FlushBuf() { if (_n > 0) { _s.Write(_buf, 0, _n); _n = 0; } }'#10'public override void Write(char value)'#10'{'#10,
    'if (_s == null) throw new ObjectDisposedException("StreamWriter");'#10'if (_utf8 && value >= 128)'#10'{'#10'int c = value;'#10'if (c < 0x800) { PutB(0xC0 | (c >> 6)); PutB(0x80 | (c & 63)); }'#10,
    'else { PutB(0xE0 | (c >> 12)); PutB(0x80 | ((c >> 6) & 63)); PutB(0x80 | (c & 63)); }'#10'return;'#10'}'#10'PutB(System.Console.ToCp850(value));'#10'}'#10'public override void Flush() { FlushBuf(); _s.Flush(); }'#10'public override void Close()'#10'{'#10,
    'if (_s != null) { FlushBuf(); _s.Close(); _s = null; }'#10'}'#10'}'#10#10'public class StreamReader : TextReader'#10'{'#10'Stream _s;'#10'byte[] _buf = new byte[4096];'#10'int _pos, _len;'#10'bool _eof;'#10'int _peek = -1;'#10'bool _utf8;'#10'public StreamReader(string path)'#10'{'#10,
    'if (!File.Exists(path)) throw new FileNotFoundException("Impossible de trouver le fichier ''" + Path.GetFullPath(path) + "''.", path);'#10'_s = new FileStream(path, FileMode.Open, FileAccess.Read);'#10'Detect();'#10'}'#10,
    'public StreamReader(string path, Encoding encoding) : this(path) { }'#10'public StreamReader(Stream stream) { _s = stream; Detect(); }'#10'public Stream BaseStream { get { return _s; } }'#10'public bool EndOfStream { get { return Peek() < 0; } }'#10,
    'void Detect()'#10'{'#10'Fill();'#10'if (_len >= 3 && _buf[0] == 0xEF && _buf[1] == 0xBB && _buf[2] == 0xBF) { _utf8 = true; _pos = 3; return; }'#10#10'bool hi = false, ok = true;'#10'for (int i = 0; i < _len && ok; i++)'#10'{'#10'int b = _buf[i];'#10,
    'if (b < 0x80) continue;'#10'hi = true;'#10'int k = b >= 0xF0 ? 3 : (b >= 0xE0 ? 2 : (b >= 0xC2 ? 1 : -1));'#10'if (k < 0) { ok = false; break; }'#10'for (int j = 1; j <= k; j++)'#10'if (i + j < _len && (_buf[i + j] & 0xC0) != 0x80) ok = false;'#10'i += k;'#10'}'#10,
    '_utf8 = hi && ok;'#10'}'#10'void Fill()'#10'{'#10'if (_eof) return;'#10'_len = _s.Read(_buf, 0, 4096);'#10'_pos = 0;'#10'if (_len <= 0) { _len = 0; _eof = true; }'#10'}'#10'int GetB()'#10'{'#10'if (_pos >= _len) { Fill(); if (_eof) return -1; }'#10'int b = _buf[_pos];'#10'_pos++;'#10'return b;'#10,
    '}'#10'int Decode()'#10'{'#10'int b = GetB();'#10'if (b < 0x80) return b;'#10'if (!_utf8) return System.Console.FromCp850(b);'#10'if (b >= 0xE0) { int b1 = GetB(), b2 = GetB(); return ((b & 15) << 12) | ((b1 & 63) << 6) | (b2 & 63); }'#10'int c1 = GetB();'#10,
    'return ((b & 31) << 6) | (c1 & 63);'#10'}'#10'public override int Read()'#10'{'#10'if (_s == null) throw new ObjectDisposedException("StreamReader");'#10'if (_peek >= 0) { int r = _peek; _peek = -1; return r; }'#10'return Decode();'#10'}'#10'public override int Peek()'#10'{'#10,
    'if (_peek < 0) _peek = Decode();'#10'return _peek;'#10'}'#10'public override void Close() { if (_s != null) { _s.Close(); _s = null; } }'#10'}'#10#10'public class StringWriter : TextWriter'#10'{'#10'StringBuilder _sb = new StringBuilder();'#10'public StringWriter() { }'#10,
    'public StringWriter(StringBuilder sb) { _sb = sb; }'#10'public override void Write(char value) { _sb.Append(value); }'#10'public override void Write(string value) { _sb.Append(value); }'#10'public override string ToString() { return _sb.ToString(); }'#10,
    'public StringBuilder GetStringBuilder() { return _sb; }'#10'}'#10'public class StringReader : TextReader'#10'{'#10'string _s; int _i;'#10'public StringReader(string s) { _s = s; }'#10'public override int Read() { return _i < _s.Length ? _s[_i++] : -1; }'#10,
    'public override int Peek() { return _i < _s.Length ? _s[_i] : -1; }'#10'}'#10#10'public static class File'#10'{'#10'public static bool Exists(string path)'#10'{'#10'if (path == null || path.Length == 0) return false;'#10'int a = __Os.Attr(path);'#10,
    'return a != -1 && (a & 0x10) == 0;'#10'}'#10'public static string ReadAllText(string path)'#10'{'#10'StreamReader r = new StreamReader(path);'#10'string s = r.ReadToEnd();'#10'r.Close();'#10'return s;'#10'}'#10,
    'public static string ReadAllText(string path, Encoding encoding) { return ReadAllText(path); }'#10'public static string[] ReadAllLines(string path)'#10'{'#10'List<string> l = new List<string>();'#10'StreamReader r = new StreamReader(path);'#10'string s;'#10,
    'while ((s = r.ReadLine()) != null) l.Add(s);'#10'r.Close();'#10'return l.ToArray();'#10'}'#10'public static string[] ReadAllLines(string path, Encoding encoding) { return ReadAllLines(path); }'#10,
    'public static IEnumerable<string> ReadLines(string path) { return ReadAllLines(path); }'#10'public static byte[] ReadAllBytes(string path)'#10'{'#10,
    'if (!Exists(path)) throw new FileNotFoundException("Impossible de trouver le fichier ''" + Path.GetFullPath(path) + "''.", path);'#10'FileStream f = new FileStream(path, FileMode.Open, FileAccess.Read);'#10'int n = (int)f.Length;'#10,
    'byte[] b = new byte[n];'#10'int got = 0;'#10'while (got < n)'#10'{'#10'int k = f.Read(b, got, n - got);'#10'if (k <= 0) break;'#10'got += k;'#10'}'#10'f.Close();'#10'return b;'#10'}'#10'public static void WriteAllText(string path, string contents)'#10'{'#10,
    'StreamWriter w = new StreamWriter(path, false);'#10'w.Write(contents);'#10'w.Close();'#10'}'#10'public static void WriteAllText(string path, string contents, Encoding encoding)'#10'{'#10'StreamWriter w = new StreamWriter(path, false, encoding);'#10'w.Write(contents);'#10,
    'w.Close();'#10'}'#10'public static void WriteAllLines(string path, IEnumerable<string> contents)'#10'{'#10'StreamWriter w = new StreamWriter(path, false);'#10'foreach (string s in contents) w.WriteLine(s);'#10'w.Close();'#10'}'#10,
    'public static void WriteAllLines(string path, string[] contents)'#10'{'#10'StreamWriter w = new StreamWriter(path, false);'#10'for (int i = 0; i < contents.Length; i++) w.WriteLine(contents[i]);'#10'w.Close();'#10'}'#10,
    'public static void WriteAllBytes(string path, byte[] bytes)'#10'{'#10'FileStream f = new FileStream(path, FileMode.Create, FileAccess.Write);'#10'f.Write(bytes, 0, bytes.Length);'#10'f.Close();'#10'}'#10,
    'public static void AppendAllText(string path, string contents)'#10'{'#10'StreamWriter w = new StreamWriter(path, true);'#10'w.Write(contents);'#10'w.Close();'#10'}'#10'public static void AppendAllLines(string path, IEnumerable<string> contents)'#10'{'#10,
    'StreamWriter w = new StreamWriter(path, true);'#10'foreach (string s in contents) w.WriteLine(s);'#10'w.Close();'#10'}'#10'public static StreamWriter AppendText(string path) { return new StreamWriter(path, true); }'#10,
    'public static StreamWriter CreateText(string path) { return new StreamWriter(path, false); }'#10'public static StreamReader OpenText(string path) { return new StreamReader(path); }'#10,
    'public static FileStream Create(string path) { return new FileStream(path, FileMode.Create, FileAccess.ReadWrite); }'#10'public static FileStream OpenRead(string path) { return new FileStream(path, FileMode.Open, FileAccess.Read); }'#10,
    'public static FileStream OpenWrite(string path) { return new FileStream(path, FileMode.OpenOrCreate, FileAccess.Write); }'#10'public static FileStream Open(string path, FileMode mode) { return new FileStream(path, mode); }'#10,
    'public static void Delete(string path)'#10'{'#10'if (path == null) throw new ArgumentNullException("path");'#10'if (Exists(path) && !__Os.Delete(path)) throw new IOException("Impossible de supprimer le fichier ''" + path + "''.");'#10'}'#10,
    'public static void Copy(string sourceFileName, string destFileName) { Copy(sourceFileName, destFileName, false); }'#10'public static void Copy(string sourceFileName, string destFileName, bool overwrite)'#10'{'#10,
    'if (!overwrite && Exists(destFileName)) throw new IOException("Le fichier ''" + destFileName + "'' existe d\u00e9j\u00e0.");'#10'WriteAllBytes(destFileName, ReadAllBytes(sourceFileName));'#10'}'#10,
    'public static void Move(string sourceFileName, string destFileName)'#10'{'#10'if (!Exists(sourceFileName)) throw new FileNotFoundException("Impossible de trouver le fichier ''" + sourceFileName + "''.", sourceFileName);'#10,
    'if (!__Os.Move(sourceFileName, destFileName)) throw new IOException("Impossible de d\u00e9placer le fichier ''" + sourceFileName + "''.");'#10'}'#10'public static FileAttributes GetAttributes(string path)'#10'{'#10'int a = __Os.Attr(path);'#10,
    'if (a == -1) throw new FileNotFoundException("Impossible de trouver le fichier ''" + path + "''.", path);'#10'return (FileAttributes)a;'#10'}'#10'}'#10#10'public static class Directory'#10'{'#10'public static bool Exists(string path)'#10'{'#10,
    'if (path == null || path.Length == 0) return false;'#10'if (path.Length == 3 && path[1] == '':'' && (path[2] == ''\\'' || path[2] == ''/'')) return true;'#10'int a = __Os.Attr(path.TrimEnd(''\\'', ''/''));'#10'return a != -1 && (a & 0x10) != 0;'#10'}'#10,
    'public static DirectoryInfo CreateDirectory(string path)'#10'{'#10'string p = path.TrimEnd(''\\'', ''/'');'#10'if (!Exists(p))'#10'{'#10'string parent = Path.GetDirectoryName(p);'#10'if (parent != null && parent.Length > 0 && !Exists(parent)) CreateDirectory(parent);'#10,
    'if (!__Os.MkDir(p)) throw new IOException("Impossible de cr\u00e9er le r\u00e9pertoire ''" + path + "''.");'#10'}'#10'return new DirectoryInfo(p);'#10'}'#10'public static void Delete(string path)'#10'{'#10,
    'if (!__Os.RmDir(path.TrimEnd(''\\'', ''/''))) throw new IOException("Impossible de supprimer le r\u00e9pertoire ''" + path + "''.");'#10'}'#10'public static void Delete(string path, bool recursive)'#10'{'#10'if (recursive)'#10'{'#10,
    'foreach (string f in GetFiles(path)) File.Delete(f);'#10'foreach (string d in GetDirectories(path)) Delete(d, true);'#10'}'#10'Delete(path);'#10'}'#10'static string[] List(string path, string pattern, bool dirs, SearchOption option)'#10'{'#10,
    'string dir = path.Length == 0 ? "." : path;'#10'string sep = dir.EndsWith("\\") || dir.EndsWith("/") ? "" : "\\";'#10'List<string> r = new List<string>();'#10'foreach (string n in __Os.Find(dir + sep + pattern, dirs)) r.Add(dir + sep + n);'#10,
    'if (option == SearchOption.AllDirectories)'#10'foreach (string d in __Os.Find(dir + sep + "*", true))'#10'r.AddRange(List(dir + sep + d, pattern, dirs, option));'#10'return r.ToArray();'#10'}'#10,
    'public static string[] GetFiles(string path) { return List(path, "*", false, SearchOption.TopDirectoryOnly); }'#10,
    'public static string[] GetFiles(string path, string searchPattern) { return List(path, searchPattern, false, SearchOption.TopDirectoryOnly); }'#10,
    'public static string[] GetFiles(string path, string searchPattern, SearchOption searchOption) { return List(path, searchPattern, false, searchOption); }'#10,
    'public static string[] GetDirectories(string path) { return List(path, "*", true, SearchOption.TopDirectoryOnly); }'#10,
    'public static string[] GetDirectories(string path, string searchPattern) { return List(path, searchPattern, true, SearchOption.TopDirectoryOnly); }'#10'public static IEnumerable<string> EnumerateFiles(string path) { return GetFiles(path); }'#10,
    'public static IEnumerable<string> EnumerateFiles(string path, string searchPattern) { return GetFiles(path, searchPattern); }'#10'public static IEnumerable<string> EnumerateDirectories(string path) { return GetDirectories(path); }'#10,
    'public static string GetCurrentDirectory() { return __Os.CurDir(); }'#10'public static void SetCurrentDirectory(string path)'#10'{'#10,
    'if (!__Os.ChDir(path)) throw new DirectoryNotFoundException("Impossible de trouver une partie du chemin ''" + path + "''.");'#10'}'#10'public static void Move(string sourceDirName, string destDirName)'#10'{'#10,
    'if (!__Os.Move(sourceDirName, destDirName)) throw new IOException("Impossible de d\u00e9placer le r\u00e9pertoire ''" + sourceDirName + "''.");'#10'}'#10'}'#10#10'public class FileSystemInfo'#10'{'#10'internal string _path;'#10,
    'public string FullName { get { return Path.GetFullPath(_path); } }'#10'public string Name { get { return Path.GetFileName(_path.TrimEnd(''\\'', ''/'')); } }'#10'public virtual bool Exists { get { return __Os.Attr(_path) != -1; } }'#10,
    'public string Extension { get { return Path.GetExtension(_path); } }'#10'public override string ToString() { return _path; }'#10'}'#10'public class FileInfo : FileSystemInfo'#10'{'#10'public FileInfo(string fileName) { _path = fileName; }'#10'public long Length'#10'{'#10,
    'get'#10'{'#10'FileStream f = new FileStream(_path, FileMode.Open, FileAccess.Read);'#10'long n = f.Length;'#10'f.Close();'#10'return n;'#10'}'#10'}'#10'public string DirectoryName { get { return Path.GetDirectoryName(FullName); } }'#10,
    'public override bool Exists { get { return File.Exists(_path); } }'#10'public void Delete() { File.Delete(_path); }'#10'}'#10'public class DirectoryInfo : FileSystemInfo'#10'{'#10'public DirectoryInfo(string path) { _path = path; }'#10,
    'public override bool Exists { get { return Directory.Exists(_path); } }'#10'public void Create() { Directory.CreateDirectory(_path); }'#10'public FileInfo[] GetFiles() { return GetFiles("*"); }'#10'public FileInfo[] GetFiles(string pattern)'#10'{'#10,
    'string[] f = Directory.GetFiles(_path, pattern);'#10'FileInfo[] r = new FileInfo[f.Length];'#10'for (int i = 0; i < f.Length; i++) r[i] = new FileInfo(f[i]);'#10'return r;'#10'}'#10'public DirectoryInfo[] GetDirectories()'#10'{'#10,
    'string[] f = Directory.GetDirectories(_path);'#10'DirectoryInfo[] r = new DirectoryInfo[f.Length];'#10'for (int i = 0; i < f.Length; i++) r[i] = new DirectoryInfo(f[i]);'#10'return r;'#10'}'#10'}'#10#10'public static class Path'#10'{'#10,
    'public const char DirectorySeparatorChar = ''\\'';'#10'public const char AltDirectorySeparatorChar = ''/'';'#10'public const char VolumeSeparatorChar = '':'';'#10'public const char PathSeparator = '';'';'#10,
    'static bool IsSep(char c) { return c == ''\\'' || c == ''/''; }'#10'public static string Combine(string path1, string path2)'#10'{'#10'if (path2 == null || path1 == null) throw new ArgumentNullException(path1 == null ? "path1" : "path2");'#10,
    'if (path2.Length == 0) return path1;'#10'if (path1.Length == 0 || IsPathRooted(path2)) return path2;'#10'if (IsSep(path1[path1.Length - 1]) || path1[path1.Length - 1] == '':'') return path1 + path2;'#10'return path1 + "\\" + path2;'#10'}'#10,
    'public static string Combine(string path1, string path2, string path3) { return Combine(Combine(path1, path2), path3); }'#10,
    'public static string Combine(string path1, string path2, string path3, string path4) { return Combine(Combine(Combine(path1, path2), path3), path4); }'#10'public static string Combine(params string[] paths)'#10'{'#10'string r = "";'#10,
    'for (int i = 0; i < paths.Length; i++) r = Combine(r, paths[i]);'#10'return r;'#10'}'#10'public static string Join(string path1, string path2)'#10'{'#10'if (path1.Length == 0) return path2;'#10'if (path2.Length == 0) return path1;'#10,
    'if (IsSep(path1[path1.Length - 1]) || IsSep(path2[0])) return path1 + path2;'#10'return path1 + "\\" + path2;'#10'}'#10'public static bool IsPathRooted(string path)'#10'{'#10'if (path == null || path.Length == 0) return false;'#10,
    'return IsSep(path[0]) || (path.Length >= 2 && path[1] == '':'');'#10'}'#10'public static bool IsPathFullyQualified(string path) { return path.Length >= 3 && path[1] == '':'' && IsSep(path[2]); }'#10'public static string GetFileName(string path)'#10'{'#10,
    'if (path == null) return null;'#10'for (int i = path.Length - 1; i >= 0; i--)'#10'if (IsSep(path[i]) || path[i] == '':'') return path.Substring(i + 1);'#10'return path;'#10'}'#10'public static string GetFileNameWithoutExtension(string path)'#10'{'#10,
    'string f = GetFileName(path);'#10'if (f == null) return null;'#10'int i = f.LastIndexOf(''.'');'#10'return i < 0 ? f : f.Substring(0, i);'#10'}'#10'public static string GetExtension(string path)'#10'{'#10'if (path == null) return null;'#10,
    'for (int i = path.Length - 1; i >= 0; i--)'#10'{'#10'char c = path[i];'#10'if (c == ''.'') return i == path.Length - 1 ? "" : path.Substring(i);'#10'if (IsSep(c) || c == '':'') break;'#10'}'#10'return "";'#10'}'#10,
    'public static bool HasExtension(string path) { return GetExtension(path).Length > 0; }'#10'public static string ChangeExtension(string path, string extension)'#10'{'#10'if (path == null) return null;'#10'string e = GetExtension(path);'#10,
    'string b = path.Substring(0, path.Length - e.Length);'#10'if (extension == null) return b;'#10'if (extension.Length > 0 && extension[0] != ''.'') extension = "." + extension;'#10'return b + extension;'#10'}'#10'public static string GetDirectoryName(string path)'#10,
    '{'#10'if (path == null) return null;'#10'for (int i = path.Length - 1; i >= 0; i--)'#10'if (IsSep(path[i]))'#10'{'#10'if (i == 0) return path.Substring(0, 1);'#10'if (i == 2 && path[1] == '':'') return path.Substring(0, 3);'#10'return path.Substring(0, i);'#10'}'#10,
    'else if (path[i] == '':'') return path.Length == i + 1 ? null : path.Substring(0, i + 1);'#10'return "";'#10'}'#10'public static string GetPathRoot(string path)'#10'{'#10'if (path.Length >= 3 && path[1] == '':'' && IsSep(path[2])) return path.Substring(0, 3);'#10,
    'if (path.Length >= 2 && path[1] == '':'') return path.Substring(0, 2);'#10'if (path.Length >= 1 && IsSep(path[0])) return "\\";'#10'return "";'#10'}'#10'public static string GetFullPath(string path)'#10'{'#10,
    'if (path == null) throw new ArgumentNullException("path");'#10'string p = path.Replace(''/'', ''\\'');'#10'string cur = __Os.CurDir();'#10'if (p.Length >= 2 && p[1] == '':'')'#10'{'#10,
    'if (p.Length == 2 || p[2] != ''\\'') p = p.Substring(0, 2) + "\\" + p.Substring(2);'#10'}'#10'else if (p.Length > 0 && p[0] == ''\\'') p = cur.Substring(0, 2) + p;'#10'else p = cur.TrimEnd(''\\'') + "\\" + p;'#10#10'string[] parts = p.Split(''\\'');'#10,
    'List<string> r = new List<string>();'#10'for (int i = 0; i < parts.Length; i++)'#10'{'#10'string s = parts[i];'#10'if (s == "." || (s.Length == 0 && i > 0 && i < parts.Length - 1)) continue;'#10,
    'if (s == "..") { if (r.Count > 1) r.RemoveAt(r.Count - 1); continue; }'#10'r.Add(s);'#10'}'#10'string res = String.Join("\\", r.ToArray());'#10'if (res.Length == 2) res = res + "\\";'#10'return res;'#10'}'#10'public static string GetTempPath()'#10'{'#10,
    'string t = __Os.GetEnv("TEMP");'#10'if (t == null) t = __Os.GetEnv("TMP");'#10'if (t == null) t = "C:\\";'#10'if (!t.EndsWith("\\")) t = t + "\\";'#10'return t;'#10'}'#10'public static string GetTempFileName()'#10'{'#10,
    'string p = GetTempPath() + "ZCS" + (Environment.TickCount % 100000).ToString() + ".TMP";'#10'File.WriteAllText(p, "");'#10'return p;'#10'}'#10,
    'public static char[] GetInvalidFileNameChars() { return new char[] { ''"'', ''<'', ''>'', ''|'', '':'', ''*'', ''?'', ''\\'', ''/'' }; }'#10'public static char[] GetInvalidPathChars() { return new char[] { ''"'', ''<'', ''>'', ''|'' }; }'#10'}'#10'}'#10#10#10#10'namespace System'#10'{'#10,
    'using System.Collections.Generic;'#10#10'public abstract class Enum : ValueType, IComparable, IFormattable'#10'{'#10'internal long Raw()'#10'{'#10'int ti = __Rt.TIOf(this);'#10'return __Enum.Read(__Rt.AddrOf(this) + 4, __Rt.Peek(ti + 20));'#10'}'#10,
    'public override string ToString() { return __Enum.Name(__Rt.TIOf(this), Raw()); }'#10'public string ToString(string format)'#10'{'#10'if (format == null || format.Length == 0 || format == "G" || format == "g") return ToString();'#10,
    'if (format == "D" || format == "d") return Raw().ToString();'#10'if (format == "X" || format == "x") { int sz = __Rt.Peek(__Rt.Peek(__Rt.TIOf(this) + 20) + 8); return __Num.Hex((ulong)Raw(), 8 * sz, 2 * sz, true); }'#10,
    'if (format == "F" || format == "f") return __Enum.Name(__Rt.TIOf(this), Raw(), true);'#10'throw new FormatException();'#10'}'#10'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10,
    'public override bool Equals(object obj) { return obj != null && __Rt.TIOf(obj) == __Rt.TIOf(this) && ((Enum)obj).Raw() == Raw(); }'#10'public override int GetHashCode() { return (int)Raw(); }'#10,
    'public int CompareTo(object target) { return target == null ? 1 : __Rt.CmpI8(Raw(), ((Enum)target).Raw()); }'#10'public bool HasFlag(Enum flag) { long f = flag.Raw(); return (Raw() & f) == f; }'#10,
    'public static string GetName(Type enumType, object value) { return __Enum.Name(enumType._ti, ((Enum)value).Raw()); }'#10'public static string[] GetNames(Type enumType)'#10'{'#10'int t = __Rt.Peek(enumType._ti + 28);'#10'int n = t == 0 ? 0 : __Rt.Peek(t);'#10,
    'string[] r = new string[n];'#10'for (int i = 0; i < n; i++) r[i] = __Rt.ObjAt<string>(__Rt.Peek(t + 4 + 12 * i));'#10'return r;'#10'}'#10'public static string[] GetNames<TEnum>() { return GetNames(typeof(TEnum)); }'#10,
    'public static Array GetValues(Type enumType)'#10'{'#10'int ti = enumType._ti;'#10'int t = __Rt.Peek(ti + 28);'#10'int n = t == 0 ? 0 : __Rt.Peek(t);'#10'object[] r = new object[n];'#10,
    'for (int i = 0; i < n; i++) r[i] = __Enum.Box(ti, __Rt.Peek(t + 8 + 12 * i) | ((long)__Rt.Peek(t + 12 + 12 * i) << 32));'#10'return r;'#10'}'#10'public static TEnum[] GetValues<TEnum>()'#10'{'#10'int ti = __Rt.TypeHandle<TEnum>();'#10'int t = __Rt.Peek(ti + 28);'#10,
    'int n = t == 0 ? 0 : __Rt.Peek(t);'#10'TEnum[] r = new TEnum[n];'#10'for (int i = 0; i < n; i++) r[i] = __Rt.UnboxAny<TEnum>(__Enum.Box(ti, (uint)__Rt.Peek(t + 8 + 12 * i) | ((long)__Rt.Peek(t + 12 + 12 * i) << 32)));'#10'return r;'#10'}'#10,
    'public static bool IsDefined(Type enumType, object value)'#10'{'#10'long v;'#10'if (value is string) return __Enum.Lookup(enumType._ti, (string)value, false, out v);'#10'if (value is int) v = (int)value; else v = ((Enum)value).Raw();'#10,
    'int t = __Rt.Peek(enumType._ti + 28);'#10'int n = t == 0 ? 0 : __Rt.Peek(t);'#10'for (int i = 0; i < n; i++) if ((uint)__Rt.Peek(t + 8 + 12 * i) == (uint)v) return true;'#10'return false;'#10'}'#10,
    'public static object Parse(Type enumType, string value) { return Parse(enumType, value, false); }'#10'public static object Parse(Type enumType, string value, bool ignoreCase)'#10'{'#10'long v;'#10,
    'if (!__Enum.Lookup(enumType._ti, value, ignoreCase, out v))'#10'throw new ArgumentException("La valeur demand\u00e9e ''" + value + "'' est introuvable.");'#10'return __Enum.Box(enumType._ti, v);'#10'}'#10,
    'public static TEnum Parse<TEnum>(string value) { return (TEnum)Parse(typeof(TEnum), value, false); }'#10'public static TEnum Parse<TEnum>(string value, bool ignoreCase) { return (TEnum)Parse(typeof(TEnum), value, ignoreCase); }'#10,
    'public static bool TryParse<TEnum>(string value, out TEnum result) { return TryParse<TEnum>(value, false, out result); }'#10'public static bool TryParse<TEnum>(string value, bool ignoreCase, out TEnum result)'#10'{'#10'long v;'#10,
    'int ti = __Rt.TypeHandle<TEnum>();'#10'if (value == null || !__Enum.Lookup(ti, value, ignoreCase, out v)) { result = default(TEnum); return false; }'#10'result = __Rt.UnboxAny<TEnum>(__Enum.Box(ti, v));'#10'return true;'#10'}'#10,
    'public static Type GetUnderlyingType(Type enumType) { return new Type(__Rt.Peek(enumType._ti + 20)); }'#10'}'#10#10'internal static class __Enum'#10'{'#10'internal static long Read(int p, int uti)'#10'{'#10'int sz = __Rt.Peek(uti + 8);'#10,
    'string un = __Rt.ObjAt<string>(__Rt.Peek(uti + 36));'#10'bool uns = un[0] == ''B'' || un[0] == ''U'';'#10'if (sz == 1) return uns ? __Rt.PeekB(p) : (sbyte)__Rt.PeekB(p);'#10'if (sz == 2) return uns ? __Rt.PeekW(p) : (short)__Rt.PeekW(p);'#10,
    'if (sz == 8) return (uint)__Rt.Peek(p) | ((long)__Rt.Peek(p + 4) << 32);'#10'return uns ? (long)(uint)__Rt.Peek(p) : __Rt.Peek(p);'#10'}'#10'internal static object Box(int ti, long v)'#10'{'#10'int sz = __Rt.Peek(__Rt.Peek(ti + 20) + 8);'#10,
    'int o = __Rt.Alloc(4 + (sz < 4 ? 4 : sz));'#10'__Rt.Poke(o, __Rt.Peek(ti + 32));'#10'__Rt.Poke(o + 4, (int)v);'#10'if (sz == 8) __Rt.Poke(o + 8, (int)(v >> 32));'#10'return __Rt.ObjAt<object>(o);'#10'}'#10,
    'internal static string Name(int ti, long v) { return Name(ti, v, (__Rt.Peek(ti + 12) & 128) != 0); }'#10'internal static string Name(int ti, long v, bool flags)'#10'{'#10'int t = __Rt.Peek(ti + 28);'#10'int n = t == 0 ? 0 : __Rt.Peek(t);'#10,
    'for (int i = 0; i < n; i++)'#10'{'#10'long e = (uint)__Rt.Peek(t + 8 + 12 * i) | ((long)__Rt.Peek(t + 12 + 12 * i) << 32);'#10'if (e == v) return __Rt.ObjAt<string>(__Rt.Peek(t + 4 + 12 * i));'#10'}'#10'if (flags && v != 0)'#10'{'#10'long rest = v;'#10'string s = "";'#10,
    'for (int i = n - 1; i >= 0; i--)'#10'{'#10'long e = (uint)__Rt.Peek(t + 8 + 12 * i) | ((long)__Rt.Peek(t + 12 + 12 * i) << 32);'#10'if (e != 0 && (rest & e) == e)'#10'{'#10,
    's = s.Length == 0 ? __Rt.ObjAt<string>(__Rt.Peek(t + 4 + 12 * i)) : __Rt.ObjAt<string>(__Rt.Peek(t + 4 + 12 * i)) + ", " + s;'#10'rest = rest & ~e;'#10'}'#10'}'#10'if (rest == 0) return s;'#10'}'#10'return v.ToString();'#10'}'#10,
    'internal static bool Lookup(int ti, string s, bool ic, out long v)'#10'{'#10'v = 0;'#10's = s.Trim();'#10'if (s.Length > 0 && (char.IsDigit(s[0]) || s[0] == ''-'')) return long.TryParse(s, out v);'#10'int t = __Rt.Peek(ti + 28);'#10,
    'int n = t == 0 ? 0 : __Rt.Peek(t);'#10'string[] parts = s.Split('','');'#10'for (int k = 0; k < parts.Length; k++)'#10'{'#10'string p = parts[k].Trim();'#10'bool found = false;'#10'for (int i = 0; i < n; i++)'#10'{'#10,
    'string nm = __Rt.ObjAt<string>(__Rt.Peek(t + 4 + 12 * i));'#10'if (ic ? String.Compare(nm, p, StringComparison.OrdinalIgnoreCase) == 0 : nm == p)'#10'{'#10'v |= (uint)__Rt.Peek(t + 8 + 12 * i) | ((long)__Rt.Peek(t + 12 + 12 * i) << 32);'#10'found = true;'#10,
    'break;'#10'}'#10'}'#10'if (!found) return false;'#10'}'#10'return true;'#10'}'#10'}'#10#10#10'public enum PlatformID { Win32S = 0, Win32Windows = 1, Win32NT = 2, WinCE = 3, Unix = 4, Xbox = 5, MacOSX = 6, Other = 7 }'#10'public sealed class Version'#10'{'#10,
    'public int Major, Minor, Build, Revision;'#10'public Version(int major, int minor) { Major = major; Minor = minor; Build = -1; Revision = -1; }'#10,
    'public Version(int major, int minor, int build) { Major = major; Minor = minor; Build = build; Revision = -1; }'#10'public override string ToString()'#10'{'#10'string s = Major.ToString() + "." + Minor.ToString();'#10,
    'if (Build >= 0) s = s + "." + Build.ToString();'#10'if (Revision >= 0) s = s + "." + Revision.ToString();'#10'return s;'#10'}'#10'}'#10'public sealed class OperatingSystem'#10'{'#10'PlatformID _p; Version _v; string _s;'#10,
    'internal OperatingSystem(PlatformID p, Version v, string s) { _p = p; _v = v; _s = s; }'#10'public PlatformID Platform { get { return _p; } }'#10'public Version Version { get { return _v; } }'#10'public string VersionString { get { return _s; } }'#10,
    'public override string ToString() { return _s; }'#10'}'#10#10'public static class Environment'#10'{'#10'public const string NewLine = "\r\n";'#10'static int _exitCode;'#10'public static void Exit(int exitCode) { __Rt.Exit(exitCode); }'#10,
    'public static void FailFast(string message) { Console.WriteLine(message); __Rt.Exit(1); }'#10'public static int ExitCode { get { return _exitCode; } set { _exitCode = value; } }'#10,
    'public static string[] GetCommandLineArgs() { return __Os.ParseArgs(true); }'#10'public static string CommandLine { get { return __Os.CommandLine(); } }'#10'public static int TickCount { get { return __Os.Ticks(); } }'#10,
    'public static long TickCount64 { get { return (uint)__Os.Ticks(); } }'#10'public static string CurrentDirectory'#10'{'#10'get { return __Os.CurDir(); }'#10'set { System.IO.Directory.SetCurrentDirectory(value); }'#10'}'#10'public static OperatingSystem OSVersion'#10'{'#10,
    'get'#10'{'#10'#if ZCS_OS2'#10'return new OperatingSystem(PlatformID.Other, new Version(20, 45), "OS/2 20.45 (OS2-Zero)");'#10'#endif'#10'#if ZCS_WIN32'#10'return new OperatingSystem(PlatformID.Win32NT, new Version(4, 0), "Microsoft Windows NT 4.0 (Win32)");'#10,
    '#endif'#10'#if ZCS_DOS'#10'return new OperatingSystem(PlatformID.Other, new Version(5, 0), "MS-DOS 5.0 (8086)");'#10'#endif'#10'}'#10'}'#10'public static Version Version { get { return new Version(1, 0); } }'#10,
    'public static string MachineName { get { string s = __Os.GetEnv("HOSTNAME"); return s == null ? "OS2-ZERO" : s; } }'#10,
    'public static string UserName { get { string s = __Os.GetEnv("USER"); if (s == null) s = __Os.GetEnv("USERNAME"); return s == null ? "utilisateur" : s; } }'#10'public static string UserDomainName { get { return MachineName; } }'#10,
    'public static int ProcessorCount { get { return 1; } }'#10'public static bool Is64BitOperatingSystem { get { return false; } }'#10'public static bool Is64BitProcess { get { return false; } }'#10'public static int ProcessId { get { return 1; } }'#10,
    'public static string SystemDirectory { get { return "C:\\OS2\\SYSTEM"; } }'#10'public static long WorkingSet { get { return 0; } }'#10'public static string StackTrace { get { return ""; } }'#10,
    'public static string GetEnvironmentVariable(string variable) { return __Os.GetEnv(variable); }'#10'public static void SetEnvironmentVariable(string variable, string value) { }'#10,
    'public static string GetFolderPath(SpecialFolder folder) { return "C:\\"; }'#10'public static string ExpandEnvironmentVariables(string name)'#10'{'#10'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int i = 0;'#10'while (i < name.Length)'#10'{'#10,
    'int j = name[i] == ''%'' ? name.IndexOf(''%'', i + 1) : -1;'#10'if (j > i)'#10'{'#10'string v = __Os.GetEnv(name.Substring(i + 1, j - i - 1));'#10'sb.Append(v == null ? name.Substring(i, j - i + 1) : v);'#10'i = j + 1;'#10'}'#10'else { sb.Append(name[i]); i++; }'#10'}'#10,
    'return sb.ToString();'#10'}'#10'public enum SpecialFolder { Desktop = 0, MyDocuments = 5, ApplicationData = 26, LocalApplicationData = 28, UserProfile = 40 }'#10'}'#10#10'public static class GC'#10'{'#10'public static void Collect() { }'#10,
    'public static void Collect(int generation) { }'#10'public static long GetTotalMemory(bool forceFullCollection) { return 0; }'#10'public static void WaitForPendingFinalizers() { }'#10'public static void SuppressFinalize(object obj) { }'#10,
    'public static void KeepAlive(object obj) { }'#10'}'#10#10#10'public struct TimeSpan : IComparable, IComparable<TimeSpan>, IEquatable<TimeSpan>, IFormattable'#10'{'#10'public const long TicksPerMillisecond = 10000;'#10'public const long TicksPerSecond = 10000000;'#10,
    'public const long TicksPerMinute = 600000000;'#10'public const long TicksPerHour = 36000000000;'#10'public const long TicksPerDay = 864000000000;'#10'long _ticks;'#10'public TimeSpan(long ticks) { _ticks = ticks; }'#10,
    'public TimeSpan(int hours, int minutes, int seconds) { _ticks = ((long)hours * 3600 + (long)minutes * 60 + seconds) * TicksPerSecond; }'#10,
    'public TimeSpan(int days, int hours, int minutes, int seconds) { _ticks = (((long)days * 24 + hours) * 3600 + (long)minutes * 60 + seconds) * TicksPerSecond; }'#10,
    'public TimeSpan(int days, int hours, int minutes, int seconds, int milliseconds) { _ticks = ((((long)days * 24 + hours) * 3600 + (long)minutes * 60 + seconds) * 1000 + milliseconds) * TicksPerMillisecond; }'#10,
    'public static TimeSpan Zero { get { return new TimeSpan(0); } }'#10'public static TimeSpan MaxValue { get { return new TimeSpan(long.MaxValue); } }'#10'public static TimeSpan MinValue { get { return new TimeSpan(long.MinValue); } }'#10,
    'public long Ticks { get { return _ticks; } }'#10'public int Days { get { return (int)(_ticks / TicksPerDay); } }'#10'public int Hours { get { return (int)((_ticks / TicksPerHour) % 24); } }'#10,
    'public int Minutes { get { return (int)((_ticks / TicksPerMinute) % 60); } }'#10'public int Seconds { get { return (int)((_ticks / TicksPerSecond) % 60); } }'#10,
    'public int Milliseconds { get { return (int)((_ticks / TicksPerMillisecond) % 1000); } }'#10'public double TotalDays { get { return (double)_ticks / TicksPerDay; } }'#10'public double TotalHours { get { return (double)_ticks / TicksPerHour; } }'#10,
    'public double TotalMinutes { get { return (double)_ticks / TicksPerMinute; } }'#10'public double TotalSeconds { get { return (double)_ticks / TicksPerSecond; } }'#10,
    'public double TotalMilliseconds { get { return (double)_ticks / TicksPerMillisecond; } }'#10'public static TimeSpan FromDays(double value) { return new TimeSpan((long)(value * TicksPerDay)); }'#10,
    'public static TimeSpan FromHours(double value) { return new TimeSpan((long)(value * TicksPerHour)); }'#10'public static TimeSpan FromMinutes(double value) { return new TimeSpan((long)(value * TicksPerMinute)); }'#10,
    'public static TimeSpan FromSeconds(double value) { return new TimeSpan((long)(value * TicksPerSecond)); }'#10'public static TimeSpan FromMilliseconds(double value) { return new TimeSpan((long)(value * TicksPerMillisecond)); }'#10,
    'public static TimeSpan FromTicks(long value) { return new TimeSpan(value); }'#10'public TimeSpan Add(TimeSpan ts) { return new TimeSpan(_ticks + ts._ticks); }'#10'public TimeSpan Subtract(TimeSpan ts) { return new TimeSpan(_ticks - ts._ticks); }'#10,
    'public TimeSpan Negate() { return new TimeSpan(-_ticks); }'#10'public TimeSpan Duration() { return new TimeSpan(_ticks < 0 ? -_ticks : _ticks); }'#10,
    'public static TimeSpan operator +(TimeSpan a, TimeSpan b) { return new TimeSpan(a._ticks + b._ticks); }'#10'public static TimeSpan operator -(TimeSpan a, TimeSpan b) { return new TimeSpan(a._ticks - b._ticks); }'#10,
    'public static TimeSpan operator -(TimeSpan a) { return new TimeSpan(-a._ticks); }'#10'public static TimeSpan operator *(TimeSpan a, double f) { return new TimeSpan((long)(a._ticks * f)); }'#10,
    'public static TimeSpan operator /(TimeSpan a, double f) { return new TimeSpan((long)(a._ticks / f)); }'#10'public static bool operator ==(TimeSpan a, TimeSpan b) { return a._ticks == b._ticks; }'#10,
    'public static bool operator !=(TimeSpan a, TimeSpan b) { return a._ticks != b._ticks; }'#10'public static bool operator <(TimeSpan a, TimeSpan b) { return a._ticks < b._ticks; }'#10,
    'public static bool operator >(TimeSpan a, TimeSpan b) { return a._ticks > b._ticks; }'#10'public static bool operator <=(TimeSpan a, TimeSpan b) { return a._ticks <= b._ticks; }'#10,
    'public static bool operator >=(TimeSpan a, TimeSpan b) { return a._ticks >= b._ticks; }'#10'public int CompareTo(TimeSpan other) { return __Rt.CmpI8(_ticks, other._ticks); }'#10,
    'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((TimeSpan)obj); }'#10'public bool Equals(TimeSpan other) { return _ticks == other._ticks; }'#10,
    'public override bool Equals(object obj) { return obj is TimeSpan && ((TimeSpan)obj)._ticks == _ticks; }'#10'public override int GetHashCode() { return __Rt.Hash8(_ticks); }'#10,
    'static string D2(int v) { return v < 10 ? "0" + v.ToString() : v.ToString(); }'#10'public override string ToString()'#10'{'#10'long t = _ticks;'#10'string s = "";'#10'if (t < 0) { s = "-"; t = -t; }'#10'long d = t / TicksPerDay;'#10,
    'if (d > 0) s = s + d.ToString() + ".";'#10's = s + D2((int)((t / TicksPerHour) % 24)) + ":" + D2((int)((t / TicksPerMinute) % 60)) + ":" + D2((int)((t / TicksPerSecond) % 60));'#10'long f = t % TicksPerSecond;'#10,
    'if (f != 0) s = s + "." + f.ToString().PadLeft(7, ''0'');'#10'return s;'#10'}'#10'public string ToString(string format)'#10'{'#10'if (format == null || format == "c" || format == "g" || format == "G") return ToString();'#10'long t = _ticks < 0 ? -_ticks : _ticks;'#10,
    'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int i = 0;'#10'while (i < format.Length)'#10'{'#10'char c = format[i];'#10'int n = 1;'#10'while (i + n < format.Length && format[i + n] == c) n++;'#10,
    'if (c == ''d'') sb.Append((t / TicksPerDay).ToString().PadLeft(n, ''0''));'#10'else if (c == ''h'') sb.Append(((t / TicksPerHour) % 24).ToString().PadLeft(n, ''0''));'#10,
    'else if (c == ''m'') sb.Append(((t / TicksPerMinute) % 60).ToString().PadLeft(n, ''0''));'#10'else if (c == ''s'') sb.Append(((t / TicksPerSecond) % 60).ToString().PadLeft(n, ''0''));'#10,
    'else if (c == ''f'') sb.Append(((t % TicksPerSecond) / __Pow10L(7 - n)).ToString().PadLeft(n, ''0''));'#10'else if (c == ''\\'' && i + 1 < format.Length) { sb.Append(format[i + 1]); n = 2; }'#10,
    'else if (c == ''\'''') { int j = format.IndexOf(''\'''', i + 1); if (j < 0) j = format.Length; sb.Append(format.Substring(i + 1, j - i - 1)); n = j - i + 1; }'#10'else sb.Append(c);'#10'i += n;'#10'}'#10'return sb.ToString();'#10'}'#10,
    'static long __Pow10L(int n) { long r = 1; for (int i = 0; i < n; i++) r *= 10; return r; }'#10'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10'public static TimeSpan Parse(string s)'#10'{'#10,
    'string[] p = s.Trim().Split('':'');'#10'if (p.Length < 2) throw new FormatException();'#10'int d = 0, h;'#10'string hp = p[0];'#10'int dot = hp.IndexOf(''.'');'#10'if (dot >= 0) { d = int.Parse(hp.Substring(0, dot)); hp = hp.Substring(dot + 1); }'#10,
    'h = int.Parse(hp);'#10'int m = int.Parse(p[1]);'#10'double sec = p.Length > 2 ? double.Parse(p[2]) : 0;'#10'return new TimeSpan((((long)d * 24 + h) * 60 + m) * TicksPerMinute + (long)(sec * TicksPerSecond));'#10'}'#10'}'#10#10,
    'public enum DayOfWeek { Sunday = 0, Monday = 1, Tuesday = 2, Wednesday = 3, Thursday = 4, Friday = 5, Saturday = 6 }'#10'public enum DateTimeKind { Unspecified = 0, Utc = 1, Local = 2 }'#10#10,
    'public struct DateTime : IComparable, IComparable<DateTime>, IEquatable<DateTime>, IFormattable'#10'{'#10'long _ticks;'#10'static readonly int[] DaysToMonth365 = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365 };'#10,
    'static readonly int[] DaysToMonth366 = { 0, 31, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335, 366 };'#10'public DateTime(long ticks) { _ticks = ticks; }'#10'public DateTime(long ticks, DateTimeKind kind) { _ticks = ticks; }'#10,
    'public DateTime(int year, int month, int day) { _ticks = DateToTicks(year, month, day); }'#10'public DateTime(int year, int month, int day, int hour, int minute, int second)'#10'{'#10,
    '_ticks = DateToTicks(year, month, day) + ((long)hour * 3600 + minute * 60 + second) * TimeSpan.TicksPerSecond;'#10'}'#10'public DateTime(int year, int month, int day, int hour, int minute, int second, int millisecond)'#10'{'#10,
    '_ticks = DateToTicks(year, month, day) + (((long)hour * 3600 + minute * 60 + second) * 1000 + millisecond) * TimeSpan.TicksPerMillisecond;'#10'}'#10'static long DateToTicks(int year, int month, int day)'#10'{'#10,
    'if (year < 1 || year > 9999 || month < 1 || month > 12) throw new ArgumentOutOfRangeException("year", "Les param\u00e8tres Year, Month et Day d\u00e9crivent un DateTime non repr\u00e9sentable.");'#10,
    'int[] days = IsLeapYear(year) ? DaysToMonth366 : DaysToMonth365;'#10,
    'if (day < 1 || day > days[month] - days[month - 1]) throw new ArgumentOutOfRangeException("day", "Les param\u00e8tres Year, Month et Day d\u00e9crivent un DateTime non repr\u00e9sentable.");'#10'int y = year - 1;'#10,
    'long n = (long)y * 365 + y / 4 - y / 100 + y / 400 + days[month - 1] + day - 1;'#10'return n * TimeSpan.TicksPerDay;'#10'}'#10'public static bool IsLeapYear(int year) { return (year % 4 == 0) && (year % 100 != 0 || year % 400 == 0); }'#10,
    'public static int DaysInMonth(int year, int month)'#10'{'#10'int[] days = IsLeapYear(year) ? DaysToMonth366 : DaysToMonth365;'#10'return days[month] - days[month - 1];'#10'}'#10#10'int GetDatePart(int part)'#10'{'#10'int n = (int)(_ticks / TimeSpan.TicksPerDay);'#10,
    'int y400 = n / 146097;'#10'n -= y400 * 146097;'#10'int y100 = n / 36524;'#10'if (y100 == 4) y100 = 3;'#10'n -= y100 * 36524;'#10'int y4 = n / 1461;'#10'n -= y4 * 1461;'#10'int y1 = n / 365;'#10'if (y1 == 4) y1 = 3;'#10,
    'if (part == 0) return y400 * 400 + y100 * 100 + y4 * 4 + y1 + 1;'#10'n -= y1 * 365;'#10'if (part == 1) return n + 1;'#10'int[] days = (y1 == 3 && (y4 != 24 || y100 == 3)) ? DaysToMonth366 : DaysToMonth365;'#10'int m = (n >> 5) + 1;'#10,
    'while (n >= days[m]) m++;'#10'if (part == 2) return m;'#10'return n - days[m - 1] + 1;'#10'}'#10'public static DateTime Now'#10'{'#10'get'#10'{'#10'int[] t = new int[8];'#10'__Os.Now(t);'#10,
    'return new DateTime(t[0], t[1] < 1 ? 1 : t[1], t[2] < 1 ? 1 : t[2], t[3], t[4], t[5], t[6]);'#10'}'#10'}'#10'public static DateTime UtcNow { get { return Now; } }'#10'public static DateTime Today { get { return Now.Date; } }'#10,
    'public static DateTime MinValue { get { return new DateTime(0); } }'#10'public static DateTime MaxValue { get { return new DateTime(3155378975999999999); } }'#10'public long Ticks { get { return _ticks; } }'#10,
    'public DateTime Date { get { return new DateTime(_ticks - _ticks % TimeSpan.TicksPerDay); } }'#10'public TimeSpan TimeOfDay { get { return new TimeSpan(_ticks % TimeSpan.TicksPerDay); } }'#10'public int Year { get { return GetDatePart(0); } }'#10,
    'public int Month { get { return GetDatePart(2); } }'#10'public int Day { get { return GetDatePart(3); } }'#10'public int DayOfYear { get { return GetDatePart(1); } }'#10,
    'public DayOfWeek DayOfWeek { get { return (DayOfWeek)((int)((_ticks / TimeSpan.TicksPerDay + 1) % 7)); } }'#10'public int Hour { get { return (int)((_ticks / TimeSpan.TicksPerHour) % 24); } }'#10,
    'public int Minute { get { return (int)((_ticks / TimeSpan.TicksPerMinute) % 60); } }'#10'public int Second { get { return (int)((_ticks / TimeSpan.TicksPerSecond) % 60); } }'#10,
    'public int Millisecond { get { return (int)((_ticks / TimeSpan.TicksPerMillisecond) % 1000); } }'#10'public DateTimeKind Kind { get { return DateTimeKind.Local; } }'#10'public DateTime AddTicks(long value) { return new DateTime(_ticks + value); }'#10,
    'public DateTime Add(TimeSpan value) { return new DateTime(_ticks + value.Ticks); }'#10'public DateTime Subtract(TimeSpan value) { return new DateTime(_ticks - value.Ticks); }'#10,
    'public TimeSpan Subtract(DateTime value) { return new TimeSpan(_ticks - value._ticks); }'#10'public DateTime AddMilliseconds(double value) { return new DateTime(_ticks + (long)(value * TimeSpan.TicksPerMillisecond)); }'#10,
    'public DateTime AddSeconds(double value) { return new DateTime(_ticks + (long)(value * TimeSpan.TicksPerSecond)); }'#10'public DateTime AddMinutes(double value) { return new DateTime(_ticks + (long)(value * TimeSpan.TicksPerMinute)); }'#10,
    'public DateTime AddHours(double value) { return new DateTime(_ticks + (long)(value * TimeSpan.TicksPerHour)); }'#10'public DateTime AddDays(double value) { return new DateTime(_ticks + (long)(value * TimeSpan.TicksPerDay)); }'#10,
    'public DateTime AddMonths(int months)'#10'{'#10'int y = Year, m = Month - 1 + months, d = Day;'#10'y += m >= 0 ? m / 12 : (m - 11) / 12;'#10'm = ((m % 12) + 12) % 12 + 1;'#10'int dim = DaysInMonth(y, m);'#10'if (d > dim) d = dim;'#10,
    'return new DateTime(DateToTicks(y, m, d) + _ticks % TimeSpan.TicksPerDay);'#10'}'#10'public DateTime AddYears(int value) { return AddMonths(value * 12); }'#10,
    'public static TimeSpan operator -(DateTime a, DateTime b) { return new TimeSpan(a._ticks - b._ticks); }'#10'public static DateTime operator -(DateTime a, TimeSpan b) { return new DateTime(a._ticks - b.Ticks); }'#10,
    'public static DateTime operator +(DateTime a, TimeSpan b) { return new DateTime(a._ticks + b.Ticks); }'#10'public static bool operator ==(DateTime a, DateTime b) { return a._ticks == b._ticks; }'#10,
    'public static bool operator !=(DateTime a, DateTime b) { return a._ticks != b._ticks; }'#10'public static bool operator <(DateTime a, DateTime b) { return a._ticks < b._ticks; }'#10,
    'public static bool operator >(DateTime a, DateTime b) { return a._ticks > b._ticks; }'#10'public static bool operator <=(DateTime a, DateTime b) { return a._ticks <= b._ticks; }'#10,
    'public static bool operator >=(DateTime a, DateTime b) { return a._ticks >= b._ticks; }'#10'public int CompareTo(DateTime value) { return __Rt.CmpI8(_ticks, value._ticks); }'#10,
    'public int CompareTo(object obj) { return obj == null ? 1 : CompareTo((DateTime)obj); }'#10'public static int Compare(DateTime a, DateTime b) { return __Rt.CmpI8(a._ticks, b._ticks); }'#10,
    'public bool Equals(DateTime other) { return _ticks == other._ticks; }'#10'public override bool Equals(object obj) { return obj is DateTime && ((DateTime)obj)._ticks == _ticks; }'#10'public override int GetHashCode() { return __Rt.Hash8(_ticks); }'#10#10,
    'static readonly string[] MonthNames = { "janvier", "f\u00e9vrier", "mars", "avril", "mai", "juin", "juillet", "ao\u00fbt", "septembre", "octobre", "novembre", "d\u00e9cembre" };'#10,
    'static readonly string[] DayNames = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" };'#10'static string Pad(int v, int n) { return v.ToString().PadLeft(n, ''0''); }'#10,
    'public override string ToString() { return ToString("G"); }'#10'public string ToString(IFormatProvider p) { return ToString("G"); }'#10'public string ToString(string format, IFormatProvider p) { return ToString(format); }'#10,
    'public string ToString(string format)'#10'{'#10'if (format == null || format.Length == 0) format = "G";'#10'if (format.Length == 1)'#10'{'#10'switch (format[0])'#10'{'#10'case ''d'': format = "dd/MM/yyyy"; break;'#10'case ''D'': format = "dddd d MMMM yyyy"; break;'#10,
    'case ''t'': format = "HH:mm"; break;'#10'case ''T'': format = "HH:mm:ss"; break;'#10'case ''f'': format = "dddd d MMMM yyyy HH:mm"; break;'#10'case ''F'': format = "dddd d MMMM yyyy HH:mm:ss"; break;'#10'case ''g'': format = "dd/MM/yyyy HH:mm"; break;'#10,
    'case ''G'': format = "dd/MM/yyyy HH:mm:ss"; break;'#10'case ''s'': format = "yyyy''-''MM''-''dd''T''HH'':''mm'':''ss"; break;'#10'case ''u'': format = "yyyy''-''MM''-''dd HH'':''mm'':''ss''Z''"; break;'#10,
    'case ''o'': case ''O'': format = "yyyy''-''MM''-''dd''T''HH'':''mm'':''ss''.''fffffff"; break;'#10'case ''M'': case ''m'': format = "d MMMM"; break;'#10'case ''Y'': case ''y'': format = "MMMM yyyy"; break;'#10'}'#10'}'#10,
    'System.Text.StringBuilder sb = new System.Text.StringBuilder();'#10'int i = 0;'#10'while (i < format.Length)'#10'{'#10'char c = format[i];'#10'int n = 1;'#10'while (i + n < format.Length && format[i + n] == c) n++;'#10'switch (c)'#10'{'#10,
    'case ''y'': if (n == 2) sb.Append(Pad(Year % 100, 2)); else sb.Append(Pad(Year, n < 4 ? 1 : n)); break;'#10'case ''M'':'#10'if (n >= 4) sb.Append(MonthNames[Month - 1]);'#10,
    'else if (n == 3) sb.Append(MonthNames[Month - 1].Substring(0, Math.Min(4, MonthNames[Month - 1].Length)) + (MonthNames[Month - 1].Length > 4 ? "." : ""));'#10'else sb.Append(Pad(Month, n));'#10'break;'#10'case ''d'':'#10,
    'if (n >= 4) sb.Append(DayNames[(int)DayOfWeek]);'#10'else if (n == 3) sb.Append(DayNames[(int)DayOfWeek].Substring(0, 3) + ".");'#10'else sb.Append(Pad(Day, n));'#10'break;'#10'case ''H'': sb.Append(Pad(Hour, n > 2 ? 2 : n)); break;'#10,
    'case ''h'': { int h = Hour % 12; if (h == 0) h = 12; sb.Append(Pad(h, n > 2 ? 2 : n)); break; }'#10'case ''m'': sb.Append(Pad(Minute, n > 2 ? 2 : n)); break;'#10'case ''s'': sb.Append(Pad(Second, n > 2 ? 2 : n)); break;'#10'case ''f'': case ''F'':'#10'{'#10,
    'long fr = _ticks % TimeSpan.TicksPerSecond;'#10'long dv = 1;'#10'for (int k = n; k < 7; k++) dv *= 10;'#10'sb.Append((fr / dv).ToString().PadLeft(n, ''0''));'#10'break;'#10'}'#10'case ''t'': sb.Append(Hour < 12 ? (n == 1 ? "A" : "AM") : (n == 1 ? "P" : "PM")); break;'#10,
    'case ''\'''': case ''"'':'#10'{'#10'int j = format.IndexOf(c, i + 1);'#10'if (j < 0) j = format.Length;'#10'sb.Append(format.Substring(i + 1, j - i - 1));'#10'n = j - i + 1;'#10'break;'#10'}'#10'case ''\\'': if (i + 1 < format.Length) sb.Append(format[i + 1]); n = 2; break;'#10,
    'default: sb.Append(c, n); break;'#10'}'#10'i += n;'#10'}'#10'return sb.ToString();'#10'}'#10'public string ToShortDateString() { return ToString("d"); }'#10'public string ToLongDateString() { return ToString("D"); }'#10,
    'public string ToShortTimeString() { return ToString("t"); }'#10'public string ToLongTimeString() { return ToString("T"); }'#10'public DateTime ToLocalTime() { return this; }'#10'public DateTime ToUniversalTime() { return this; }'#10,
    'public static DateTime Parse(string s)'#10'{'#10'DateTime r;'#10'if (!TryParse(s, out r)) throw new FormatException("La cha\u00eene ''" + s + "'' n''a pas \u00e9t\u00e9 reconnue en tant que DateTime valide.");'#10'return r;'#10'}'#10,
    'public static bool TryParse(string s, out DateTime result)'#10'{'#10'result = new DateTime(0);'#10'if (s == null) return false;'#10's = s.Trim();'#10'string dp = s, tp = "";'#10'int sp = s.IndexOf('' '');'#10'if (sp < 0) sp = s.IndexOf(''T'');'#10,
    'if (sp > 0) { dp = s.Substring(0, sp); tp = s.Substring(sp + 1).Trim(); }'#10'int y, m, d;'#10'string[] a = dp.Split(''-'', ''/'', ''.'');'#10'if (a.Length != 3) return false;'#10'int x0, x1, x2;'#10,
    'if (!int.TryParse(a[0], out x0) || !int.TryParse(a[1], out x1) || !int.TryParse(a[2], out x2)) return false;'#10'if (a[0].Length == 4) { y = x0; m = x1; d = x2; } else { d = x0; m = x1; y = x2; }'#10'int h = 0, mi = 0, se = 0;'#10'if (tp.Length > 0)'#10'{'#10,
    'string[] t = tp.Split('':'');'#10'if (!int.TryParse(t[0], out h)) return false;'#10'if (t.Length > 1 && !int.TryParse(t[1], out mi)) return false;'#10'if (t.Length > 2) { double ds; if (!double.TryParse(t[2], out ds)) return false; se = (int)ds; }'#10'}'#10,
    'if (y < 1 || y > 9999 || m < 1 || m > 12 || d < 1 || d > DaysInMonth(y, m)) return false;'#10'result = new DateTime(y, m, d, h, mi, se);'#10'return true;'#10'}'#10'}'#10#10'public struct Guid'#10'{'#10'int _a, _b, _c, _d;'#10'public static Guid NewGuid()'#10'{'#10,
    'Random r = new Random(Environment.TickCount ^ (int)DateTime.Now.Ticks);'#10'Guid g = new Guid();'#10'g._a = r.Next() ^ (r.Next() << 1); g._b = (r.Next() & ~0xF000) | 0x4000; g._c = r.Next(); g._d = r.Next() ^ (r.Next() << 1);'#10'return g;'#10'}'#10,
    'public static Guid Empty { get { return new Guid(); } }'#10'public override string ToString()'#10'{'#10,
    'string h = __Num.Hex((uint)_a, 32, 8, false) + __Num.Hex((uint)_b, 32, 8, false) + __Num.Hex((uint)_c, 32, 8, false) + __Num.Hex((uint)_d, 32, 8, false);'#10,
    'return h.Substring(0, 8) + "-" + h.Substring(8, 4) + "-" + h.Substring(12, 4) + "-" + h.Substring(16, 4) + "-" + h.Substring(20, 12);'#10'}'#10'}'#10#10'public class Lazy<T>'#10'{'#10'Func<T> _f; T _v; bool _done;'#10,
    'public Lazy(Func<T> valueFactory) { _f = valueFactory; }'#10'public T Value { get { if (!_done) { _v = _f(); _done = true; } return _v; } }'#10'public bool IsValueCreated { get { return _done; } }'#10'}'#10'}'#10#10'namespace System.Diagnostics'#10'{'#10,
    'public class Stopwatch'#10'{'#10'long _start, _elapsed;'#10'bool _running;'#10'public static readonly long Frequency = 1000;'#10'public static readonly bool IsHighResolution = false;'#10'public Stopwatch() { }'#10,
    'public static Stopwatch StartNew() { Stopwatch s = new Stopwatch(); s.Start(); return s; }'#10'public static long GetTimestamp() { return (uint)__Os.Ticks(); }'#10'long Now() { return (uint)__Os.Ticks(); }'#10,
    'public void Start() { if (!_running) { _start = Now(); _running = true; } }'#10'public void Stop() { if (_running) { _elapsed += Now() - _start; _running = false; } }'#10'public void Reset() { _elapsed = 0; _running = false; }'#10,
    'public void Restart() { _elapsed = 0; _start = Now(); _running = true; }'#10'public bool IsRunning { get { return _running; } }'#10'public long ElapsedMilliseconds { get { return _running ? _elapsed + Now() - _start : _elapsed; } }'#10,
    'public long ElapsedTicks { get { return ElapsedMilliseconds; } }'#10'public TimeSpan Elapsed { get { return new TimeSpan(ElapsedMilliseconds * TimeSpan.TicksPerMillisecond); } }'#10'}'#10'public static class Debug'#10'{'#10,
    'public static void WriteLine(string message) { }'#10'public static void WriteLine(object value) { }'#10'public static void Write(string message) { }'#10,
    'public static void Assert(bool condition) { if (!condition) throw new InvalidOperationException("\u00c9chec de l''assertion."); }'#10,
    'public static void Assert(bool condition, string message) { if (!condition) throw new InvalidOperationException("\u00c9chec de l''assertion : " + message); }'#10'}'#10'public static class Trace'#10'{'#10'public static void WriteLine(string message) { }'#10'}'#10'}'#10,
    #10'namespace System.Threading'#10'{'#10'public sealed class Thread'#10'{'#10'public static void Sleep(int millisecondsTimeout) { if (millisecondsTimeout > 0) { System.Console.Flush(); __Os.Sleep(millisecondsTimeout); } }'#10,
    'public static void Sleep(TimeSpan timeout) { Sleep((int)timeout.TotalMilliseconds); }'#10'public static Thread CurrentThread { get { return new Thread(); } }'#10'public int ManagedThreadId { get { return 1; } }'#10,
    'public string Name { get { return "principal"; } set { } }'#10'public bool IsBackground { get { return false; } set { } }'#10'}'#10'public static class Interlocked'#10'{'#10'public static int Increment(ref int location) { location++; return location; }'#10,
    'public static int Decrement(ref int location) { location--; return location; }'#10'public static long Increment(ref long location) { location++; return location; }'#10,
    'public static int Add(ref int location, int value) { location += value; return location; }'#10'public static int Exchange(ref int location, int value) { int o = location; location = value; return o; }'#10,
    'public static int CompareExchange(ref int location, int value, int comparand) { int o = location; if (o == comparand) location = value; return o; }'#10'}'#10'public static class Monitor'#10'{'#10'public static void Enter(object obj) { }'#10,
    'public static void Exit(object obj) { }'#10'}'#10'}'#10#10'namespace System.Threading.Tasks'#10'{'#10'public class Task'#10'{'#10'public static Task CompletedTask { get { return new Task(); } }'#10'public void Wait() { }'#10,
    'public static Task Delay(int millisecondsDelay) { System.Threading.Thread.Sleep(millisecondsDelay); return new Task(); }'#10'public static Task Run(Action action) { action(); return new Task(); }'#10'}'#10'}'#10);

{ ==================================================================== }
{ Partie 98 - Ligne de commande, aide                                  }
{ ==================================================================== }

Var
  CmdErr : Boolean;
  FileArgs : Array[1..MAX_FILES] Of String[127];
  FileArgCnt : LongInt;

Procedure CmdError(Code : LongInt; Const Msg : String);
Var C : String;
Begin
  C := IStr(Code);
  While Length(C) < 4 Do C := '0' + C;
  OutLine('CSC: erreur CS' + C + ': ' + Msg);
  CmdErr := True;
End;

Procedure Banner;
Begin
  OutLine('Zero C# version ' + ZCS_VERSION + ' pour OS2-Zero - compatible C#');
End;

Procedure HelpLine(Const S : String);
Begin
  OutLine(S);
End;

Procedure HelpOptions;
Begin
  HelpLine('Usage : CSC [options] fichier.cs ...   (jokers *.cs, @fichier.rsp)');
  HelpLine('Les options commencent par / ou -, sans distinction de casse.');
  HelpLine('');
  HelpLine('                       - SORTIE -');
  HelpLine(' /out:<fichier>        (/o:) nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : 1er source .EXE)');
  HelpLine(' /platform:os2         (/p:os2, /os2) LX 32 bits, OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /platform:win32       (/p:win32, /win32) PE 32 bits, Windows et OS2-Zero');
  HelpLine(' /platform:dos         (/p:dos, /dos) MZ 8086 pour MS-DOS (CSC /help:dos)');
  HelpLine(' /target:exe           (/t:exe) programme console (seule cible possible)');
  HelpLine(' /main:<type>          (/m:) classe qui contient le Main ' + #133 + ' utiliser');
  HelpLine(' /stack:<octets>       taille de la pile (d' + #130 + 'faut 1 Mo ; DOS : 64 Ko)');
  HelpLine(' /heap:<octets>        taille d''un bloc du tas (d' + #130 + 'faut 1 Mo ; sauf DOS)');
  HelpLine('');
  HelpLine('                       - CODE -');
  HelpLine(' /define:A;B           (/d:) symboles du pr' + #130 + 'processeur');
  HelpLine(' /optimize[+|-]        (/o+ /o-) optimisations');
  HelpLine(' /debug[+|-]           informations de d' + #130 + 'bogage (d' + #130 + 'finit DEBUG)');
  HelpLine(' /checked[+|-]         contr' + #147 + 'le des d' + #130 + 'bordements arithm' + #130 + 'tiques');
  HelpLine(' /unsafe[+|-]          accept' + #130 + ', sans effet (pas de pointeurs)');
  HelpLine(' /strict               refuse les extensions de Zero C# (fonctions globales)');
  HelpLine('');
  HelpLine('                       - MESSAGES -');
  HelpLine(' /warn:<0..4>          (/w:) niveau des avertissements (d' + #130 + 'faut 4)');
  HelpLine(' /nowarn:CS0168,...    avertissements ' + #133 + ' taire');
  HelpLine(' /warnaserror[+|-]     les avertissements deviennent des erreurs');
  HelpLine(' /errorlimit:<n>       arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /fullpaths            chemins complets dans les messages');
  HelpLine(' /nologo               sans le titre');
  HelpLine(' /quiet                (/q) seulement les erreurs et le bilan');
  HelpLine(' /verbose              (/v) d' + #130 + 'tails des ' + #130 + 'tapes');
  HelpLine(' /time                 dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine('');
  HelpLine('                       - FICHIERS PRODUITS -');
  HelpLine(' /listing              liste .LST : lignes du source, IR et code machine');
  HelpLine(' /asm                  liste .ASM du code produit');
  HelpLine(' /map                  carte .MAP des fonctions et des types');
  HelpLine(' /syntaxonly           analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine('');
  HelpLine('                       - DIVERS -');
  HelpLine(' /prg                  progression dans \SHAREMEM\ZCSC.PRG (Zero C# Dev.)');
  HelpLine(' /listlib              liste des membres de la biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e');
  HelpLine(' /version              version');
  HelpLine(' /test                 essais internes du compilateur');
  HelpLine(' /help, /?, /h         cette aide ; /help:<sujet> pour les sujets options,');
  HelpLine('                       langage, extensions, bibliotheques et dos');
End;

Procedure HelpLangage;
Begin
  HelpLine('Zero C# est compatible C# (C# 7 ' + #133 + ' 12 pour l''essentiel), sans respecter');
  HelpLine('forc' + #130 + 'ment toutes les r' + #138 + 'gles de C#. Pris en charge :');
  HelpLine(' - espaces de noms, using, using static, alias ; Main (void/int, string[] args)');
  HelpLine('   et instructions de niveau sup' + #130 + 'rieur ;');
  HelpLine(' - types : bool, char (16 bits), sbyte..ulong, float, double (x87), decimal');
  HelpLine('   (trait' + #130 + ' comme double, avertissement CS9002), string (UTF-16), object, var,');
  HelpLine('   tableaux (multidimensionnels, en escalier), enum ([Flags]), struct, class,');
  HelpLine('   interface, delegate, record, Nullable (T?), tuples ;');
  HelpLine(' - classes : champs, const, readonly, constructeurs (this(), base()),');
  HelpLine('   constructeurs statiques, propri' + #130 + 't' + #130 + 's, indexeurs, h' + #130 + 'ritage, virtual,');
  HelpLine('   override, abstract, sealed, new, interfaces, is/as, op' + #130 + 'rateurs et');
  HelpLine('   conversions d' + #130 + 'finis, classes statiques, m' + #130 + 'thodes d''extension ;');
  HelpLine(' - ref, out, in, params, arguments facultatifs et nomm' + #130 + 's, fonctions locales,');
  HelpLine('   membres ' + #133 + ' corps d''expression ;');
  HelpLine(' - if, while, do, for, foreach, switch (motifs, goto case), expressions switch,');
  HelpLine('   goto, try/catch (when)/finally, throw, using, lock, checked, ?:, ??, ??=,');
  HelpLine('   ?., ?[], nameof, sizeof, typeof, cha' + #140 + 'nes interpol' + #130 + 'es ($"{x,5:F2}") ;');
  HelpLine(' - g' + #130 + 'n' + #130 + 'riques (par expansion), d' + #130 + 'l' + #130 + 'gu' + #130 + 's, lambdas et fermetures,');
  HelpLine('   m' + #130 + 'thodes anonymes, ' + #130 + 'v' + #130 + 'nements, it' + #130 + 'rateurs (yield, pas ' + #133 + ' pas) ;');
  HelpLine(' - exceptions du syst' + #138 + 'me (NullReference, IndexOutOfRange, DivideByZero...).');
  HelpLine('Non pris en charge : async/await, fils, dynamic, pointeurs, types anonymes,');
  HelpLine('r' + #130 + 'flexion. La m' + #130 + 'moire est allou' + #130 + 'e sans ramasse-miettes (lib' + #130 + 'r' + #130 + 'e ' + #133 + ' la fin).');
End;

Procedure HelpExtensions;
Begin
  HelpLine('Extensions de Zero C# (refus' + #130 + 'es par /strict, erreurs CS9xxx) :');
  HelpLine('');
  HelpLine(' Fonctions et variables hors des classes, dans le fichier ou un espace de');
  HelpLine(' noms. Elles sont globales : visibles de tout le programme, sans pr' + #130 + 'fixe.');
  HelpLine('');
  HelpLine('   int Carre(int x) => x * x;');
  HelpLine('   int compteur = 0;');
  HelpLine('   void Main()');
  HelpLine('   {');
  HelpLine('     compteur++;');
  HelpLine('     Console.WriteLine(Carre(compteur + 1));');
  HelpLine('   }');
  HelpLine('');
  HelpLine(' Un Main global (void Main(), int Main(), avec ou sans string[] args) est le');
  HelpLine(' point d''entr' + #130 + 'e. Avec des instructions de niveau sup' + #130 + 'rieur, les variables');
  HelpLine(' d' + #130 + 'clar' + #130 + 'es au niveau du fichier sont aussi globales, et initialis' + #130 + 'es');
  HelpLine(' ' + #133 + ' leur place.');
  HelpLine(' Les m' + #130 + 'thodes de ces fichiers sont des fonctions globales (et non des');
  HelpLine(' fonctions locales de Main comme en C#).');
  HelpLine('');
  HelpLine(' Symboles pr' + #130 + 'd' + #130 + 'finis : ZEROCS, ZCS_OS2 / ZCS_WIN32 / ZCS_DOS selon la cible,');
  HelpLine(' DEBUG avec /debug+.');
End;

Procedure HelpBiblio;
Begin
  HelpLine('Biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e (CSC /listlib pour la liste compl' + #138 + 'te) :');
  HelpLine(' System : Console, Math, Random, String, StringBuilder (System.Text), Char,');
  HelpLine('   Convert, BitConverter, Array, Environment, DateTime, TimeSpan, Nullable,');
  HelpLine('   exceptions, Int32.Parse/TryParse, ToString(format) ;');
  HelpLine(' System.Collections.Generic : List<T>, Dictionary<K,V>, HashSet<T>,');
  HelpLine('   Queue<T>, Stack<T>, KeyValuePair<K,V> ;');
  HelpLine(' System.Linq : Where, Select, OrderBy(Descending), First(OrDefault), Last,');
  HelpLine('   Any, All, Count, Sum, Min, Max, Average, ToList, ToArray, Distinct, Take,');
  HelpLine('   Skip, Contains, Reverse (calcul diff' + #130 + 'r' + #130 + ' ' + #133 + ' l''' + #130 + 'num' + #130 + 'ration) ;');
  HelpLine(' System.IO : File, Directory, Path, StreamReader, StreamWriter ;');
  HelpLine(' System.Diagnostics : Stopwatch ; System.Threading : Thread.Sleep.');
  HelpLine('La biblioth' + #138 + 'que est ' + #130 + 'crite en C# dans CSC et compil' + #130 + 'e avec le programme :');
  HelpLine('seules les m' + #130 + 'thodes utilis' + #130 + 'es produisent du code.');
End;

Procedure HelpDos;
Begin
  HelpLine('Cible MS-DOS (/platform:dos) : ex' + #130 + 'cutable MZ en mode r' + #130 + 'el, code 8086 (le 386');
  HelpLine('n''est pas n' + #130 + 'cessaire), sans aucun outil externe, pour MS-DOS 3.0 ou');
  HelpLine('mieux et dans la machine virtuelle DOS d''OS2-Zero.');
  HelpLine(' - Mod' + #138 + 'le m' + #130 + 'moire : chaque fonction a son segment de code (appels longs),');
  HelpLine('   r' + #130 + 'f' + #130 + 'rences en pointeurs longs segment:d' + #130 + 'calage, variables statiques dans');
  HelpLine('   un segment de 64 Ko, pile de 64 Ko au plus (/stack), tas en paragraphes DOS');
  HelpLine('   jusqu''' + #133 + ' la fin de la m' + #130 + 'moire conventionnelle (640 Ko).');
  HelpLine(' - Un objet, une cha' + #140 + 'ne ou un tableau fait au plus 64 Ko : au-del' + #133 + ',');
  HelpLine('   OutOfMemoryException "Objet trop grand pour MS-DOS".');
  HelpLine(' - double et float : coprocesseur 8087 (ou mieux) obligatoire, v' + #130 + 'rifi' + #130 + ' au');
  HelpLine('   d' + #130 + 'marrage seulement si le programme calcule en virgule flottante.');
  HelpLine('   Sin, Cos, Tan, Atan, Exp sont calcul' + #130 + 's en C# (instructions du 8087 seules).');
  HelpLine(' - Pile d''un it' + #130 + 'rateur (yield) : 16 Ko ; d' + #130 + 'bordement de pile d' + #130 + 'tect' + #130 + ' :');
  HelpLine('   StackOverflowException plut' + #147 + 't qu''un plantage.');
  HelpLine(' - [DllImport] refus' + #130 + ' (CS9021) ; trop de variables statiques (CS9023),');
  HelpLine('   fonction trop grande (CS9022), programme trop grand pour 640 Ko (CS9024).');
  HelpLine(' - Fichiers : noms courts 8.3 ; console par int 21h (couleurs par le BIOS).');
End;

Procedure ShowHelp(Const Topic : String);
Var T : String;
Begin
  T := LoStr(Topic);
  If T = 'langage' Then HelpLangage
  Else If T = 'extensions' Then HelpExtensions
  Else If (T = 'bibliotheques') Or (T = 'bibliotheque') Then HelpBiblio
  Else If T = 'dos' Then HelpDos
  Else
  Begin
    HelpOptions;
    If T = '' Then
    Begin
      HelpLine('');
      HelpLine('Zero C# est compatible C# mais ne respecte pas forc' + #130 + 'ment toutes ses r' + #138 + 'gles.');
    End;
  End;
End;

{ ---------------- analyse des arguments ---------------- }

Function HasWild(Const S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

Procedure AddFileArg(Const S : String);
Var R : SearchRec; D : String;
Begin
  If HasWild(S) Then
  Begin
    D := FileDir(S);
    FindFirst(S, AnyFile, R);
    While DosError = 0 Do
    Begin
      If (R.Attr And Directory) = 0 Then
        If FileArgCnt < MAX_FILES - 1 Then
        Begin
          Inc(FileArgCnt);
          FileArgs[FileArgCnt] := D + R.Name;
        End;
      FindNext(R);
    End;
    Exit;
  End;
  If FileArgCnt < MAX_FILES - 1 Then
  Begin
    Inc(FileArgCnt);
    FileArgs[FileArgCnt] := S;
  End;
End;

Function OptVal(Const A : String; Var V : String) : Boolean;
Var P : LongInt;
Begin
  P := Pos(':', A);
  If P = 0 Then Begin OptVal := False; V := ''; Exit; End;
  V := Copy(A, P + 1, 255);
  OptVal := True;
End;

Function ParseNum(Const S : String; Var V : LongInt) : Boolean;
Var C : Integer; X : LongInt;
Begin
  Val(S, X, C);
  ParseNum := (C = 0) And (S <> '');
  If C = 0 Then V := X;
End;

Procedure SetPlatform(Const V : String);
Var S : String;
Begin
  S := LoStr(V);
  If S = 'os2' Then Opt.Platform := PL_OS2
  Else If (S = 'win32') Or (S = 'x86') Or (S = 'windows') Then Opt.Platform := PL_WIN32
  Else If S = 'dos' Then Opt.Platform := PL_DOS
  Else CmdError(1672, 'Plate-forme inconnue ''' + V + ''' (os2, win32 ou dos)');
End;

Procedure AddDefines(Const V : String);
Var I : LongInt; S : String;
Begin
  S := '';
  For I := 1 To Length(V) + 1 Do
    If (I > Length(V)) Or (V[I] = ';') Or (V[I] = ',') Then
    Begin
      If S <> '' Then Opt.Defines := Opt.Defines + S + ';';
      S := '';
    End
    Else If V[I] <> ' ' Then S := S + V[I];
End;

Procedure AddNoWarn(Const V : String);
Var I : LongInt; S : String;
Begin
  S := '';
  For I := 1 To Length(V) + 1 Do
    If (I > Length(V)) Or (V[I] = ';') Or (V[I] = ',') Then
    Begin
      If S <> '' Then
      Begin
        S := UpStr(S);
        If Copy(S, 1, 2) <> 'CS' Then S := 'CS' + S;
        While Length(S) < 6 Do S := 'CS0' + Copy(S, 3, 255);
        Opt.NoWarn := Opt.NoWarn + S + ';';
      End;
      S := '';
    End
    Else If V[I] <> ' ' Then S := S + V[I];
End;

{ +/- final : Def si absent }
Function PlusMinus(Const A, Name : String; Var B : Boolean) : Boolean;
Begin
  PlusMinus := False;
  If A = Name Then Begin B := True; PlusMinus := True; End
  Else If A = Name + '+' Then Begin B := True; PlusMinus := True; End
  Else If A = Name + '-' Then Begin B := False; PlusMinus := True; End;
End;

Procedure ParseArg(Const Arg : String); Forward;

Procedure ParseRsp(Const Nm : String);
Var B : TBuf; I : LongInt; S, Nm2 : String; InQ : Boolean; C : Char;
Begin
  If Not LoadFile(Nm, B) Then
  Begin
    CmdError(2011, 'Impossible d''ouvrir le fichier de r' + #130 + 'ponse ''' + Nm + '''');
    Exit;
  End;
  I := 0;
  While I < B.Len Do
  Begin
    { une ligne }
    S := '';
    While (I < B.Len) And (B.P^[I] <> 10) Do
    Begin
      If (B.P^[I] <> 13) And (Length(S) < 255) Then S := S + Chr(B.P^[I]);
      Inc(I);
    End;
    Inc(I);
    While (S <> '') And (S[1] In [' ', #9]) Do Delete(S, 1, 1);
    If (S = '') Or (S[1] = '#') Then Continue;
    { mots separes par des blancs (guillemets permis) }
    While S <> '' Do
    Begin
      While (S <> '') And (S[1] In [' ', #9]) Do Delete(S, 1, 1);
      If S = '' Then Break;
      InQ := False; C := ' ';
      Nm2 := '';
      While S <> '' Do
      Begin
        C := S[1];
        If C = '"' Then InQ := Not InQ
        Else If (C In [' ', #9]) And Not InQ Then Break
        Else Nm2 := Nm2 + C;
        Delete(S, 1, 1);
      End;
      If Nm2 <> '' Then ParseArg(Nm2);
    End;
  End;
End;

Function IsOptionArg(Const A : String) : Boolean;
Var N : String; I : LongInt;
Begin
  IsOptionArg := False;
  If A = '' Then Exit;
  If A[1] = '-' Then Begin IsOptionArg := True; Exit; End;
  If A[1] <> '/' Then Exit;
  { sous Unix, /chemin/fichier.cs est un fichier }
  N := '';
  I := 2;
  While (I <= Length(A)) And Not (A[I] In [':', '+', '-', '/', '.']) Do Begin N := N + A[I]; Inc(I); End;
  If (I <= Length(A)) And (A[I] In ['/', '.']) Then Exit;
  IsOptionArg := True;
End;

Procedure ParseArg(Const Arg : String);
Var A, L, V : String; N : LongInt; B : Boolean;
Begin
  If Arg = '' Then Exit;
  If Arg[1] = '@' Then Begin ParseRsp(Copy(Arg, 2, 255)); Exit; End;
  If Not IsOptionArg(Arg) Then Begin AddFileArg(Arg); Exit; End;
  A := Copy(Arg, 2, 255);
  L := LoStr(A);
  If Pos(':', L) > 0 Then L := Copy(L, 1, Pos(':', L) - 1);
  OptVal(A, V);
  If (L = 'out') Or (L = 'o') And (Pos(':', A) > 0) Then
  Begin
    If V = '' Then CmdError(2005, 'Nom de fichier absent pour l''option /out') Else Opt.OutFile := V;
  End
  Else If (L = 'platform') Or (L = 'p') Then SetPlatform(V)
  Else If L = 'os2' Then Opt.Platform := PL_OS2
  Else If L = 'win32' Then Opt.Platform := PL_WIN32
  Else If L = 'dos' Then Opt.Platform := PL_DOS
  Else If (L = 'target') Or (L = 't') Then
  Begin
    V := LoStr(V);
    If (V <> 'exe') And (V <> 'console') Then
    Begin
      If (V = 'library') Or (V = 'dll') Or (V = 'module') Or (V = 'winexe') Then
        CmdError(9020, 'La cible ''' + V + ''' n''est pas prise en charge par Zero C# : seule /target:exe est possible')
      Else
        CmdError(2019, 'Cible inconnue ''' + V + ''' : seule /target:exe est possible');
    End;
  End
  Else If (L = 'main') Or (L = 'm') Then Opt.MainClass := V
  Else If (L = 'define') Or (L = 'd') Then AddDefines(V)
  Else If PlusMinus(LoStr(A), 'optimize', B) Or PlusMinus(LoStr(A), 'o', B) Then Opt.Optimize := B
  Else If PlusMinus(LoStr(A), 'debug', B) Then Opt.Debug := B
  Else If Copy(LoStr(A), 1, 6) = 'debug:' Then Opt.Debug := True
  Else If PlusMinus(LoStr(A), 'checked', B) Then Opt.Checked := B
  Else If PlusMinus(LoStr(A), 'unsafe', B) Then Opt.Unsafe := B
  Else If PlusMinus(LoStr(A), 'strict', B) Then Opt.Strict := B
  Else If (L = 'warn') Or (L = 'w') Then
  Begin
    If Not ParseNum(V, N) Or (N < 0) Or (N > 4) Then CmdError(1900, 'Le niveau d''avertissement doit ' + #136 + 'tre compris entre 0 et 4')
    Else Opt.WarnLevel := N;
  End
  Else If L = 'nowarn' Then AddNoWarn(V)
  Else If PlusMinus(LoStr(A), 'warnaserror', B) Then Opt.WarnAsError := B
  Else If L = 'errorlimit' Then
  Begin
    If Not ParseNum(V, N) Or (N < 0) Then CmdError(2006, 'Valeur incorrecte pour /errorlimit') Else Opt.ErrorLimit := N;
  End
  Else If L = 'fullpaths' Then Opt.FullPaths := True
  Else If L = 'nologo' Then Opt.NoLogo := True
  Else If (L = 'quiet') Or (L = 'q') Then Opt.Quiet := True
  Else If (L = 'verbose') Or (L = 'v') Then Opt.Verbose := True
  Else If L = 'time' Then Opt.ShowTime := True
  Else If L = 'listing' Then Opt.Listing := True
  Else If L = 'asm' Then Opt.AsmOut := True
  Else If L = 'map' Then Opt.MapFile := True
  Else If L = 'stack' Then
  Begin
    If Not ParseNum(V, N) Or (N < 4096) Then CmdError(2006, 'Valeur incorrecte pour /stack') Else Opt.StackSize := N;
  End
  Else If L = 'heap' Then
  Begin
    If Not ParseNum(V, N) Or (N < 4096) Then CmdError(2006, 'Valeur incorrecte pour /heap') Else Opt.HeapSize := N;
  End
  Else If L = 'syntaxonly' Then Opt.SyntaxOnly := True
  Else If L = 'prg' Then Opt.Prg := True
  Else If L = 'listlib' Then Opt.ListLib := True
  Else If L = 'version' Then Opt.Version := True
  Else If (L = 'help') Or (L = '?') Or (L = 'h') Then Begin Opt.Help := True; Opt.HelpTopic := V; End
  Else If L = 'test' Then Opt.Test := True
  Else If L = 'noconfig' Then
  Else If (L = 'nostdlib') Then Opt.NoStdLib := True
  Else If (L = 'utf8output') Or (L = 'langversion') Or (L = 'nullable') Or (L = 'deterministic') Then
  Else CmdError(2007, 'Option non reconnue : ''' + Arg + '''');
End;

Procedure ParseCmdLine;
Var I : LongInt;
Begin
  FillChar(Opt, SizeOf(Opt), 0);
  Opt.Platform := PL_OS2;
  Opt.WarnLevel := 4;
  Opt.ErrorLimit := 100;
  Opt.StackSize := 1048576;
  Opt.HeapSize := 1048576;
  Opt.Defines := ';';
  Opt.NoWarn := ';';
  Opt.Optimize := True;
  FileArgCnt := 0;
  For I := 1 To ParamCount Do ParseArg(ParamStr(I));
End;
{ ==================================================================== }
{ Partie 99 - Programme principal : enchainement des etapes            }
{ ==================================================================== }
{ 1 ligne de commande ; 2 bibliotheque (fichier 0) puis sources :      }
{ lexeur, analyseur ; 3 declarations, types de la bibliotheque,        }
{ membres globaux, point d'entree ; 4 compilation des fonctions        }
{ atteintes (IR puis code 80386) ; 5 tables des types ; 6 ecriture du  }
{ LX ou du PE, listes .LST/.ASM/.MAP ; 7 bilan et code de sortie.      }
{ ==================================================================== }

Var
  SrcBuf : Array[0..MAX_FILES] Of TBuf;
  SrcLnStart : Array[0..MAX_FILES] Of PLongArr;
  Units : Array[0..MAX_FILES] Of PNode;
  TimeStart, TimeStep : LongInt;
  ExeSize : LongInt;

{ ---------------- temps ---------------- }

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

{ ---------------- sources ---------------- }

Procedure LoadLibrarySource;
Var I : LongInt;
Begin
  BufInit(SrcBuf[0]);
  For I := 1 To ZLIB_COUNT Do BufStr(SrcBuf[0], ZLIB_LINES[I]);
  SrcName[0] := '<biblioth' + #138 + 'que>';
End;

Procedure LexParse(FileNo : LongInt);
Begin
  LxBuf := SrcBuf[FileNo];
  TP := TokCnt;
  LexFile(FileNo);
  Units[FileNo] := ParseUnit(FileNo);
End;

{ ligne Ln du fichier F (pour les listes) }
Function SrcLineText(F, Ln : LongInt) : String;
Var I, N, A, B : LongInt; S : String; P : PLongArr;
Begin
  SrcLineText := '';
  If (F < 0) Or (F > SrcCnt) Or (SrcBuf[F].Len = 0) Then Exit;
  If SrcLnStart[F] = Nil Then
  Begin
    N := 2;
    For I := 0 To SrcBuf[F].Len - 1 Do If SrcBuf[F].P^[I] = 10 Then Inc(N);
    GetMem(P, (N + 1) * 4);
    P^[0] := N - 1;
    P^[1] := 0; N := 1;
    For I := 0 To SrcBuf[F].Len - 1 Do
      If SrcBuf[F].P^[I] = 10 Then Begin Inc(N); P^[N] := I + 1; End;
    P^[0] := N;
    SrcLnStart[F] := P;
  End;
  P := SrcLnStart[F];
  If (Ln < 1) Or (Ln > P^[0]) Then Exit;
  A := P^[Ln];
  If Ln < P^[0] Then B := P^[Ln + 1] - 1 Else B := SrcBuf[F].Len;
  S := '';
  For I := A To B - 1 Do
  Begin
    If Length(S) >= 200 Then Break;
    N := SrcBuf[F].P^[I];
    If (N = 13) Or (N = 10) Then Continue;
    If N = 9 Then S := S + '  '
    Else If N < 128 Then S := S + Chr(N)
    Else If N >= $C0 Then S := S + '?';
  End;
  SrcLineText := S;
End;

{ ---------------- liste .LST / .ASM ---------------- }

Procedure WriteListing(Const Nm : String; WithSrc : Boolean);
Var O : TBuf; I, J, Ln, F, K : LongInt; S, T : String;
Begin
  BufInit(O);
  BufStr(O, '; Zero C# ' + ZCS_VERSION + ' - liste de ' + FileBase(Opt.OutFile)); BufB(O, 13); BufB(O, 10);
  BufStr(O, '; code ' + HexStr8(CodeVA) + 'h, donn' + #130 + 'es ' + HexStr8(DataVA) + 'h'); BufB(O, 13); BufB(O, 10);
  I := 0;
  While I < ListB.Len Do
  Begin
    J := I;
    While (J < ListB.Len) And (ListB.P^[J] <> 13) Do Inc(J);
    If (J - I > 2) And (ListB.P^[I] = Ord('@')) And (ListB.P^[I + 1] = Ord('L')) Then
    Begin
      If WithSrc Then
      Begin
        Ln := 0; F := 0; K := I + 2;
        While (K < J) And (ListB.P^[K] <> Ord(',')) Do Begin Ln := Ln * 10 + ListB.P^[K] - 48; Inc(K); End;
        Inc(K);
        While K < J Do Begin F := F * 10 + ListB.P^[K] - 48; Inc(K); End;
        If F > 0 Then
        Begin
          T := SrcLineText(F, Ln);
          S := '; ' + FileBase(SrcName[F]) + '(' + IStr(Ln) + ') ' + T;
          BufStr(O, S); BufB(O, 13); BufB(O, 10);
        End;
      End;
    End
    Else
    Begin
      For K := I To J - 1 Do BufB(O, ListB.P^[K]);
      BufB(O, 13); BufB(O, 10);
    End;
    I := J + 2;
  End;
  If Not SaveFile(Nm, O) Then ErrorNoPos(16, 'Impossible d''' + #130 + 'crire le fichier ''' + Nm + '''');
  FreeMem(O.P, O.Cap);
End;

{ ---------------- carte .MAP ---------------- }

Procedure WriteMap(Const Nm : String);
Var O : TBuf; Idx : PLongArr; N, I, J, K, Gap, T : LongInt;

  Procedure L(Const S : String);
  Begin
    BufStr(O, S); BufB(O, 13); BufB(O, 10);
  End;

Begin
  BufInit(O);
  L('Zero C# ' + ZCS_VERSION + ' - carte de ' + FileBase(Opt.OutFile));
  L('');
  If Opt.Platform = PL_OS2 Then L('Format LX (OS/2), DOSCALLS.DLL')
  Else If Opt.Platform = PL_DOS Then L('Format MZ (MS-DOS, 8086), adresses relatives au d' + #130 + 'but de l''image')
  Else L('Format PE (Win32), KERNEL32.DLL');
  L('Code    ' + HexStr8(CodeVA) + 'h  ' + IStr(CodeB.Len) + ' octets');
  L('Donn' + #130 + 'es ' + HexStr8(DataVA) + 'h  ' + IStr(DataB.Len) + ' octets');
  L('Z' + #130 + 'ro    ' + HexStr8(BssVA) + 'h  ' + IStr(BssSize) + ' octets');
  L('Entr' + #130 + 'e  ' + HexStr8(CodeVA + EntryCode) + 'h');
  L('');
  L('Fonctions (par adresse) :');
  GetMem(Idx, (FnCnt + 1) * 4);
  N := 0;
  For I := 1 To FnCnt Do If Fn^[I]^.Code >= 0 Then Begin Idx^[N] := I; Inc(N); End;
  Gap := N Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To N - 1 Do
    Begin
      T := Idx^[I]; J := I;
      While (J >= Gap) And (Fn^[Idx^[J - Gap]]^.Code > Fn^[T]^.Code) Do
      Begin
        Idx^[J] := Idx^[J - Gap]; Dec(J, Gap);
      End;
      Idx^[J] := T;
    End;
    Gap := Gap Div 2;
  End;
  For I := 0 To N - 1 Do
  Begin
    K := Idx^[I];
    L('  ' + HexStr8(CodeVA + Fn^[K]^.Code) + '  ' + HexStrN(Fn^[K]^.CodeEnd - Fn^[K]^.Code, 5) + '  ' + Fn^[K]^.Name);
  End;
  FreeMem(Idx, (FnCnt + 1) * 4);
  L('');
  L('Types (informations, table virtuelle) :');
  For T := 1 To TyCnt Do
    If Ty^[T]^.TIData >= 0 Then
    Begin
      If Ty^[T]^.VTData >= 0 Then
        L('  ' + HexStr8(DataVA + Ty^[T]^.TIData) + '  ' + HexStr8(DataVA + Ty^[T]^.VTData) + '  ' + TypeFullName(T, True))
      Else
        L('  ' + HexStr8(DataVA + Ty^[T]^.TIData) + '  --------  ' + TypeFullName(T, True));
    End;
  If ImpCnt > 0 Then
  Begin
    L('');
    L('Importations :');
    For I := 0 To ImpCnt - 1 Do L('  ' + NameOf(ImpDll^[I]) + '.' + NameOf(ImpName^[I]));
  End;
  If Not SaveFile(Nm, O) Then ErrorNoPos(16, 'Impossible d''' + #130 + 'crire le fichier ''' + Nm + '''');
  FreeMem(O.P, O.Cap);
End;

{ ---------------- /listlib ---------------- }

Function NsPrefix(T : LongInt) : String;
Begin
  If (Ty^[T]^.Outer = 0) And (Ty^[T]^.Ns <> 0) Then NsPrefix := NameOf(Ty^[T]^.Ns) + '.' Else NsPrefix := '';
End;

Procedure ListLibrary;
Var T, I, Cnt : LongInt; M : PMember; S, TN, Nm : String;
Begin
  Cnt := 0;
  For T := 1 To TyCnt Do
  Begin
    If (Ty^[T]^.Flags And TF_LIB = 0) Or (Ty^[T]^.Decl = Nil) Or (Ty^[T]^.GenDef <> 0) Then Continue;
    If Ty^[T]^.Kind In [TY_ARRAY, TY_TPARAM] Then Continue;
    TN := TypeName(T);
    If (Copy(TN, 1, 1) = '_') Or (Copy(TN, 1, 1) = '<') Then Continue;
    If (Ty^[T]^.Decl^.F And MF_PUBLIC = 0) And (Ty^[T]^.Kind <> TY_BOOL) And Not (Ty^[T]^.Kind In [TY_BOOL..TY_OBJECT]) Then Continue;
    EnsureType(T, 4);
    TN := NsPrefix(T) + TN;
    M := Ty^[T]^.Mem;
    If M = Nil Then Begin OutLine(TN); Inc(Cnt); End;
    While M <> Nil Do
    Begin
      If (M^.Flags And MF_PUBLIC <> 0) And (M^.Prop = Nil) Then
      Begin
        Nm := NameOf(M^.Name);
        If M^.Kind = MK_CTOR Then
        Begin
          If M^.Flags And MF_STATIC <> 0 Then Nm := ''
          Else Nm := TN;
        End
        Else Nm := TN + '.' + Nm;
        If Nm <> '' Then
        Begin
          S := Nm;
          If M^.Kind In [MK_METHOD, MK_CTOR] Then
          Begin
            If M^.NTP > 0 Then S := S + '<..>';
            S := S + '(';
            For I := 0 To M^.NP - 1 Do
            Begin
              If I > 0 Then S := S + ', ';
              Case M^.P^[I].Mode Of
                PM_REF : S := S + 'ref ';
                PM_OUT : S := S + 'out ';
                PM_PARAMS : S := S + 'params ';
              End;
              S := S + TypeName(M^.P^[I].Ty);
            End;
            S := S + ')';
          End;
          OutLine(S);
          Inc(Cnt);
        End;
      End;
      M := M^.Next;
    End;
  End;
  OutLine(IStr(Cnt) + ' membre(s)');
End;

{ ---------------- types et noms de la bibliotheque ---------------- }

Procedure ImplicitUsing(Const Ns : String);
Var U : PNode; N : LongInt;
Begin
  N := NameId(Ns);
  If Not NsExists(N) Then Exit;
  U := NewNode(NK_USING, 0, 0);
  U^.N := N;
  U^.D := ImplicitUsings;
  ImplicitUsings := U;
End;

Procedure BindLibrary;
Begin
  TValueType := LibType('System', 'ValueType', 0);
  TEnumBase := LibType('System', 'Enum', 0);
  TArrayBase := LibType('System', 'Array', 0);
  TDelegate := LibType('System', 'Delegate', 0);
  TException := LibType('System', 'Exception', 0);
  TRt := LibType('System', '__Rt', 0);
  TType_ := LibType('System', 'Type', 0);
  TMath := LibType('System', 'Math', 0);
  TNullableDef := LibType('System', 'Nullable', 1);
  TIDisposable := LibType('System', 'IDisposable', 0);
  TIEnumDef := LibType('System.Collections.Generic', 'IEnumerable', 1);
  TIEnumtorDef := LibType('System.Collections.Generic', 'IEnumerator', 1);
  TListDef := LibType('System.Collections.Generic', 'List', 1);
  TFuncDefs := LibType('System', 'Func', 1);
  TActionDefs := LibType('System', 'Action', 0);
  TValueTupleDefs := LibType('System', 'ValueTuple', 2);
  If Opt.NoStdLib Then Exit;
  If (TValueType = 0) Or (TArrayBase = 0) Or (TDelegate = 0) Or (TException = 0) Or (TRt = 0) Then
    Fatal('biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e incompl' + #138 + 'te');
  If Not Opt.NoImplicitUsings Then
  Begin
    ImplicitUsing('System.Threading.Tasks');
    ImplicitUsing('System.Threading');
    ImplicitUsing('System.Net.Http');
    ImplicitUsing('System.Linq');
    ImplicitUsing('System.IO');
    ImplicitUsing('System.Collections.Generic');
    ImplicitUsing('System');
  End;
End;

{ /strict : les membres hors classe sont une extension de Zero C# }
Procedure StrictCheck;
Var D : PNode;
Begin
  If Not Opt.Strict Then Exit;
  D := GlobalDecl;
  While D <> Nil Do
  Begin
    { avec des instructions de niveau superieur (C# 9) dans le meme
      fichier, ce sont des variables et fonctions locales : admises }
    If Not ((TopStmtFile <> 0) And (D^.X <> Nil) And (PCtx(D^.X)^.FileNo = TopStmtFile)) Then
    ErrorAt(D^.Ln, D^.Cl, 9001, 'Les fonctions et variables hors classe sont une extension de Zero C# (refus' + #130 + 'e par /strict)');
    D := D^.Nx;
  End;
End;

{ /fullpaths : chemin complet d'un fichier relatif (repertoire courant) }
Function AbsPath(Const N : String) : String;
Var D : String;
Begin
  AbsPath := N;
  If Not Opt.FullPaths Or (N = '') Then Exit;
  If (N[1] = '\') Or (N[1] = '/') Or ((Length(N) > 1) And (N[2] = ':')) Then Exit;
  GetDir(0, D);
  If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then
  Begin
    If Pos('/', D) > 0 Then D := D + '/' Else D := D + '\';
  End;
  AbsPath := D + N;
End;

{ ---------------- essais internes (/test) ---------------- }

Var
  TestOk, TestBad : LongInt;

Procedure Check(Cond : Boolean; Const Nm : String);
Begin
  If Cond Then Inc(TestOk)
  Else
  Begin
    Inc(TestBad);
    OutLine('  ' + #130 + 'chec : ' + Nm);
  End;
End;

Const
  TEST_SRC_COUNT = 14;
  TEST_SRC : Array[1..TEST_SRC_COUNT] Of String[90] = (
    'using System;',
    'int Carre(int x) => x * x;',
    'class Point { public int X, Y; public Point(int x, int y) { X = x; Y = y; } }',
    'class Prog {',
    '  static void Main() {',
    '    var p = new Point(3, 4);',
    '    int[] t = { 1, 2, 3 };',
    '    long s = 0; foreach (var v in t) s += Carre(v);',
    '    string m = $"{p.X},{p.Y} -> {s}";',
    '    try { throw new InvalidOperationException("x"); }',
    '    catch (Exception e) { m += e.Message; }',
    '    Console.WriteLine(m);',
    '  }',
    '}');

Procedure RunTests;
Var B : TBuf; I, E0 : LongInt; Q : Boolean;
Begin
  TestOk := 0; TestBad := 0;
  OutLine('Essais internes de Zero C# ' + ZCS_VERSION);
  { utilitaires }
  Check(IStr(-12345) = '-12345', 'IStr');
  Check(I64Str(-9223372036854775807 - 1) = '-9223372036854775808', 'I64Str');
  Check(GroupStr(12345) = '12 345', 'GroupStr');
  Check(GroupStr(1234567) = '1 234 567', 'GroupStr 2');
  Check(HexStr8(LongInt($DEADBEEF)) = 'DEADBEEF', 'HexStr8');
  Check(UpStr('abc.cs') = 'ABC.CS', 'UpStr');
  Check(FileBase('C:\PROJETS\BONJOUR.CS') = 'BONJOUR.CS', 'FileBase');
  Check(ChangeExt('C:\A.B\BONJOUR.CS', '.EXE') = 'C:\A.B\BONJOUR.EXE', 'ChangeExt');
  Check(ChangeExt('C:\A.B\BONJOUR', '.EXE') = 'C:\A.B\BONJOUR.EXE', 'ChangeExt 2');
  Check(UniTo850($E9) = 130, 'UniTo850 e aigu');
  Check(UniTo850($E0) = 133, 'UniTo850 a grave');
  Check(UniTo850($20AC) = Ord('?'), 'UniTo850 euro');
  Check(NameId('Console') = NameId('Console'), 'NameId');
  Check(NameOf(NameId('WriteLine')) = 'WriteLine', 'NameOf');
  Check(DosOrdinal('DosWrite') = 282, 'ordinal DosWrite');
  Check(DosOrdinal('DosExit') = 234, 'ordinal DosExit');
  Check(AlignUp(5, 4) = 8, 'AlignUp');
  Check(PosText(12, 5 + 200 * 65536) = 'CSC', 'PosText sans fichier');
  { compilation complete d'un petit programme (en memoire), cible OS/2 }
  Opt.Defines := Opt.Defines + 'ZEROCS;ZCS_OS2;';
  LoadLibrarySource;
  SrcCnt := 1;
  SrcName[1] := 'ESSAI.CS';
  BufInit(SrcBuf[1]);
  For I := 1 To TEST_SRC_COUNT Do Begin BufStr(SrcBuf[1], TEST_SRC[I]); BufB(SrcBuf[1], 10); End;
  E0 := ErrCnt;
  LexParse(0);
  Check(ErrCnt = E0, 'analyse de la biblioth' + #138 + 'que');
  LexParse(1);
  Check(ErrCnt = E0, 'analyse du programme d''essai');
  Check(TokCnt > 100, 'jetons');
  DeclareUnit(Units[0]);
  DeclareUnit(Units[1]);
  BindLibrary;
  Check(TRt > 0, 'type __Rt');
  BuildGlobalType;
  Check(TGlobal > 0, 'type global');
  InferGlobals;
  SelectEntry;
  Check(EntryFn > 0, 'point d''entr' + #130 + 'e');
  Q := ErrCnt = E0;
  If Q Then
  Begin
    CompileAll;
    Check(ErrCnt = E0, 'compilation des fonctions');
    Check(CodeB.Len > 256, 'code produit');
    If ErrCnt = E0 Then
    Begin
      EntryCode := Fn^[EntryFn]^.Code;
      EmitTypeTables;
      WriteLX('ESSAI');
      Check((OutB.Len > 1024) And (OutB.P^[$80] = Ord('L')) And (OutB.P^[$81] = Ord('X')), 'fichier LX');
    End;
  End;
  OutLine('CSC /TEST : ' + IStr(TestOk) + ' r' + #130 + 'ussi(s), ' + IStr(TestBad) + ' ' + #130 + 'chec(s)');
  If TestBad > 0 Then Halt(EXIT_ERRORS) Else Halt(EXIT_OK);
End;

{ ---------------- compilation ---------------- }

Procedure Bilan(Ok : Boolean);
Var S : String;
Begin
  S := IStr(ErrCnt) + ' erreur(s), ' + IStr(WarnCnt) + ' avertissement(s), ';
  If Ok Then
  Begin
    If Opt.SyntaxOnly Then S := S + 'analyse seulement, '
    Else If Opt.FullPaths Then S := S + Opt.OutFile + ' (' + GroupStr(ExeSize) + ' octets), '
    Else S := S + FileBase(Opt.OutFile) + ' (' + GroupStr(ExeSize) + ' octets), ';
    OutLine('Compilation r' + #130 + 'ussie : ' + S + Copy(SecStr(SinceCs(TimeStart)), 1, 255));
  End
  Else
    OutLine('Compilation ' + #130 + 'chou' + #130 + 'e : ' + S + SecStr(SinceCs(TimeStart)));
End;

Procedure Finish(Ok : Boolean);
Begin
  If Ok Then PrgSet(7, 100) Else PrgSet(8, 100);
  Bilan(Ok);
  If Ok Then Halt(EXIT_OK) Else Halt(EXIT_ERRORS);
End;

Procedure Compile;
Var I, Lines : LongInt; Base : String; Ok : Boolean;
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
  { symboles predefinis }
  Opt.Defines := Opt.Defines + 'ZEROCS;';
  Case Opt.Platform Of
    PL_OS2 : Opt.Defines := Opt.Defines + 'ZCS_OS2;';
    PL_WIN32 : Opt.Defines := Opt.Defines + 'ZCS_WIN32;';
    PL_DOS : Opt.Defines := Opt.Defines + 'ZCS_DOS;';
  End;
  If Opt.Debug Then Opt.Defines := Opt.Defines + 'DEBUG;TRACE;';
  If Opt.OutFile = '' Then Opt.OutFile := ChangeExt(FileBase(SrcName[1]), '.EXE');
  { lecture et analyse }
  PrgSet(1, 0);
  LoadLibrarySource;
  If Not Opt.NoStdLib Then
  Begin
    { etape 5 : bibliotheques integrees (0 a 20 %) }
    PrgFile(0, SrcCnt, BufLines(SrcBuf[0]), 'Biblioth' + #138 + 'ques');
    PrgSet(5, 0);
    LexParse(0);
  End
  Else Units[0] := Nil;
  Lines := 0;
  For I := 1 To SrcCnt Do
  Begin
    PrgSet(1, 20 + (I - 1) * 15 Div SrcCnt);
    If Not LoadFile(SrcName[I], SrcBuf[I]) Then
    Begin
      ErrorNoPos(2001, 'Fichier source introuvable : ' + SrcName[I]);
      Continue;
    End;
    NormalizeSource(SrcBuf[I]);
    PrgFile(I, SrcCnt, BufLines(SrcBuf[I]), FileBase(SrcName[I]));
    PrgSet(2, 20 + (I - 1) * 15 Div SrcCnt);
    Verbose('Analyse de ' + SrcName[I]);
    LexParse(I);
    Lines := Lines + SrcLines[I];
    If PrgMem <> Nil Then PrgMem^[3] := SrcLines[I];
    PrgLine(SrcLines[I]);
  End;
  StepDone('analyse');
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  { declarations }
  PrgSet(3, 35);
  If Units[0] <> Nil Then DeclareUnit(Units[0]);
  For I := 1 To SrcCnt Do If Units[I] <> Nil Then DeclareUnit(Units[I]);
  BindLibrary;
  StrictCheck;
  BuildGlobalType;
  InferGlobals;
  SelectEntry;
  StepDone('d' + #130 + 'clarations');
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  { compilation des fonctions }
  PrgSet(4, 50);
  Verbose('G' + #130 + 'n' + #130 + 'ration du code');
  CompileAll;
  StepDone('code');
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  If Opt.SyntaxOnly Then Finish(True);
  { tables et fichier }
  PrgSet(5, 80);
  EntryCode := Fn^[EntryFn]^.Code;
  EmitTypeTables;
  PrgSet(6, 90);
  Base := UpStr(FileBase(Opt.OutFile));
  I := Pos('.', Base);
  If I > 0 Then Base := Copy(Base, 1, I - 1);
  If Opt.Platform = PL_WIN32 Then WritePE
  Else If Opt.Platform = PL_DOS Then
  Begin
    WriteMZ;
    If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  End
  Else WriteLX(Base);
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions');
  ExeSize := OutB.Len;
  DelFile(Opt.OutFile);
  Ok := SaveFile(Opt.OutFile, OutB);
  If Not Ok Then
  Begin
    ErrorNoPos(16, 'Impossible d''' + #130 + 'crire le fichier de sortie ''' + Opt.OutFile + '''');
    PrgSet(8, 100);
    Bilan(False);
    Halt(EXIT_INTERNAL);
  End;
  If Opt.Listing Then WriteListing(ChangeExt(Opt.OutFile, '.LST'), True);
  If Opt.AsmOut Then WriteListing(ChangeExt(Opt.OutFile, '.ASM'), False);
  If Opt.MapFile Then WriteMap(ChangeExt(Opt.OutFile, '.MAP'));
  StepDone('fichier');
  Finish(ErrCnt = 0);
End;

Var
  MainI : LongInt;

Begin
  For MainI := 0 To MAX_FILES Do
  Begin
    SrcBuf[MainI].P := Nil; SrcBuf[MainI].Len := 0; SrcBuf[MainI].Cap := 0;
    SrcLnStart[MainI] := Nil; Units[MainI] := Nil;
  End;
  CmdErr := False;
  ParseCmdLine;
  If Not Opt.NoLogo And Not Opt.Quiet And Not Opt.Version Then Banner;
  If CmdErr Then Halt(EXIT_CMDLINE);
  If Opt.Version Then Begin OutLine('Zero C# ' + ZCS_VERSION); Halt(EXIT_OK); End;
  If Opt.Help Then Begin ShowHelp(Opt.HelpTopic); Halt(EXIT_OK); End;
  LexInitNames;
  TypesInit;
  If Opt.Test Then RunTests;
  If Opt.ListLib Then
  Begin
    LoadLibrarySource;
    SrcCnt := 0;
    LexParse(0);
    DeclareUnit(Units[0]);
    BindLibrary;
    ListLibrary;
    Halt(EXIT_OK);
  End;
  If FileArgCnt = 0 Then
  Begin
    CmdError(2008, 'Aucun fichier source sp' + #130 + 'cifi' + #130 + ' (CSC /? pour l''aide)');
    Halt(EXIT_CMDLINE);
  End;
  If FileArgCnt > MAX_FILES - 1 Then
  Begin
    CmdError(2008, 'Trop de fichiers sources');
    Halt(EXIT_CMDLINE);
  End;
  SrcCnt := FileArgCnt;
  For MainI := 1 To FileArgCnt Do SrcName[MainI] := AbsPath(FileArgs[MainI]);
  Compile;
End.
